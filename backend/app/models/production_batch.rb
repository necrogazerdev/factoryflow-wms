class ProductionBatch < ApplicationRecord
  belongs_to :production_request
  belongs_to :material_issue, optional: true
  belongs_to :recipe
  belongs_to :finished_good, class_name: "Item"
  has_many :production_batch_materials, dependent: :destroy
  has_one :finished_goods_receipt, dependent: :destroy

  STATUSES = %w[material_issued in_progress finished qc_pending completed cancelled].freeze

  validates :batch_number, presence: true, uniqueness: { case_sensitive: false }
  validates :target_quantity, numericality: { greater_than: 0 }
  validates :actual_output_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :rejected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }

  before_validation :assign_batch_number, on: :create

  scope :ordered, -> { order(created_at: :desc) }

  def self.next_batch_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("batch_number LIKE ?", "PB-#{date_part}-%").count + 1
    format("PB-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def sync_materials_from_issue!
    return if material_issue.blank?

    transaction do
      production_batch_materials.destroy_all

      material_issue.material_issue_items.includes(:item, :unit).ordered.each do |issue_item|
        production_batch_materials.create!(
          material_issue_item: issue_item,
          item: issue_item.item,
          unit: issue_item.unit,
          quantity_used: issue_item.issue_quantity,
          lot_number: issue_item.lot_number,
          expiry_date: issue_item.expiry_date,
          notes: "Issued from #{material_issue.issue_number}"
        )
      end
    end
  end

  def start!
    errors.clear
    errors.add(:base, "Only material issued batch can be started") unless status == "material_issued"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    update!(status: "in_progress", start_date: start_date || Date.current)
  end

  def complete_production!(actual_quantity:, rejected_quantity:, lot_number:, expiry_date:, notes: nil)
    errors.clear
    errors.add(:base, "Only in progress or material issued batch can be completed") unless %w[in_progress material_issued].include?(status)

    actual = BigDecimal(actual_quantity.to_s.presence || "0")
    rejected = BigDecimal(rejected_quantity.to_s.presence || "0")

    errors.add(:base, "Actual output quantity must be greater than zero") if actual <= 0
    errors.add(:base, "Rejected quantity cannot be negative") if rejected.negative?
    errors.add(:base, "Lot number is required") if lot_number.blank?
    errors.add(:base, "Expiry date is required") if expiry_date.blank?
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      update!(
        actual_output_quantity: actual,
        rejected_quantity: rejected,
        status: "qc_pending",
        end_date: Date.current,
        notes: [self.notes, notes].compact_blank.join("\n")
      )

      receipt = finished_goods_receipt || build_finished_goods_receipt(
        finished_good: finished_good,
        unit: finished_good.unit,
        target_quantity: target_quantity,
        actual_quantity: actual,
        production_rejected_quantity: rejected,
        lot_number: lot_number,
        expiry_date: expiry_date,
        status: "qc_pending",
        notes: "Created from production batch #{batch_number}"
      )

      receipt.assign_attributes(
        finished_good: finished_good,
        unit: finished_good.unit,
        target_quantity: target_quantity,
        actual_quantity: actual,
        production_rejected_quantity: rejected,
        lot_number: lot_number,
        expiry_date: expiry_date,
        status: "qc_pending",
        received_at: Time.current
      )
      receipt.save!

      StockMovement.create!(
        movement_type: "production_output",
        item: finished_good,
        unit: finished_good.unit,
        finished_goods_receipt: receipt,
        quantity: actual,
        lot_number: lot_number,
        expiry_date: expiry_date,
        reference_type: "FinishedGoodsReceipt",
        reference_id: receipt.id,
        notes: "Production output from batch #{batch_number} moved to Final QC Hold"
      )

      receipt
    end
  end

  def cancel!
    errors.clear
    errors.add(:base, "Completed batch cannot be cancelled") if status == "completed"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    update!(status: "cancelled")
  end

  private

  def assign_batch_number
    self.batch_number = self.class.next_batch_number if batch_number.blank?
  end
end
