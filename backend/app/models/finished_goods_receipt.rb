class FinishedGoodsReceipt < ApplicationRecord
  belongs_to :production_batch
  belongs_to :finished_good, class_name: "Item"
  belongs_to :unit
  has_many :stock_movements, dependent: :nullify

  STATUSES = %w[qc_pending completed rejected cancelled].freeze

  validates :receipt_number, presence: true, uniqueness: { case_sensitive: false }
  validates :target_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :actual_quantity, numericality: { greater_than: 0 }
  validates :production_rejected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :qc_passed_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :qc_rejected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }
  validate :qc_quantities_cannot_exceed_actual_quantity

  before_validation :assign_receipt_number, on: :create
  before_validation :assign_defaults, on: :create

  scope :ordered, -> { order(created_at: :desc) }
  scope :qc_queue, -> { where(status: "qc_pending") }

  def self.next_receipt_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("receipt_number LIKE ?", "FGR-#{date_part}-%").count + 1
    format("FGR-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def apply_final_qc!(passed_quantity:, rejected_quantity:, location:, notes: nil)
    errors.clear
    errors.add(:base, "Only QC pending receipt can be inspected") unless status == "qc_pending"

    passed = BigDecimal(passed_quantity.to_s.presence || "0")
    rejected = BigDecimal(rejected_quantity.to_s.presence || "0")
    total = passed + rejected

    errors.add(:base, "QC quantity must be greater than zero") if total <= 0
    errors.add(:base, "QC quantity cannot exceed actual output quantity") if total > actual_quantity.to_d
    errors.add(:base, "Destination location is required for passed quantity") if passed.positive? && location.blank?
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      inventory = nil

      if passed.positive?
        inventory = Inventory.find_or_initialize_by(
          item: finished_good,
          location: location,
          lot_number: lot_number,
          expiry_date: expiry_date,
          status: "active"
        )
        inventory.inventory_type = "finished_good"
        inventory.available_quantity = inventory.available_quantity.to_d + passed
        inventory.reserved_quantity ||= 0
        inventory.damaged_quantity ||= 0
        inventory.save!

        StockMovement.create!(
          movement_type: "final_qc_pass",
          item: finished_good,
          unit: unit,
          inventory: inventory,
          destination_location: location,
          finished_goods_receipt: self,
          quantity: passed,
          lot_number: lot_number,
          expiry_date: expiry_date,
          reference_type: "FinishedGoodsReceipt",
          reference_id: id,
          notes: "Final QC passed for #{receipt_number}"
        )
      end

      if rejected.positive?
        StockMovement.create!(
          movement_type: "final_qc_reject",
          item: finished_good,
          unit: unit,
          finished_goods_receipt: self,
          quantity: rejected,
          lot_number: lot_number,
          expiry_date: expiry_date,
          reference_type: "FinishedGoodsReceipt",
          reference_id: id,
          notes: "Final QC rejected for #{receipt_number}"
        )
      end

      update!(
        qc_passed_quantity: passed,
        qc_rejected_quantity: rejected,
        qc_completed_at: Time.current,
        status: passed.positive? ? "completed" : "rejected",
        notes: [self.notes, notes].compact_blank.join("\n")
      )

      production_batch.update!(status: "completed") if production_batch.status != "cancelled"
      production_batch.production_request.update!(status: "completed") if production_batch.production_request.status != "cancelled"
    end
  end

  private

  def assign_receipt_number
    self.receipt_number = self.class.next_receipt_number if receipt_number.blank?
  end

  def assign_defaults
    self.unit ||= finished_good&.unit
    self.received_at ||= Time.current
  end

  def qc_quantities_cannot_exceed_actual_quantity
    return if actual_quantity.blank?

    total_qc_quantity = qc_passed_quantity.to_d + qc_rejected_quantity.to_d
    return if total_qc_quantity <= actual_quantity.to_d

    errors.add(:base, "QC quantities cannot exceed actual output quantity")
  end
end
