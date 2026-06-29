class ReceivingItem < ApplicationRecord
  belongs_to :receiving
  belongs_to :item
  belongs_to :unit
  has_many :quality_checks, dependent: :destroy
  has_many :stock_movements, dependent: :nullify

  QC_STATUSES = %w[pending passed rejected partial_passed].freeze
  PUT_AWAY_STATUSES = %w[pending partial completed not_applicable].freeze
  RECEIVABLE_ITEM_TYPES = %w[raw_material packaging_material].freeze

  validates :expected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :received_quantity, numericality: { greater_than: 0 }
  validates :accepted_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :rejected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :put_away_quantity, numericality: { greater_than_or_equal_to: 0 }, if: -> { has_attribute?(:put_away_quantity) }
  validates :qc_status, inclusion: { in: QC_STATUSES }
  validates :put_away_status, inclusion: { in: PUT_AWAY_STATUSES }, if: -> { has_attribute?(:put_away_status) }
  validate :item_must_be_receivable
  validate :expiry_required_when_item_tracks_expiry
  validate :lot_required_when_item_tracks_lot

  scope :ordered, -> { joins(:item).order("items.sku ASC") }
  scope :pending_qc, -> { where(qc_status: "pending") }
  scope :put_away_queue, -> {
    where(qc_status: %w[passed partial_passed])
      .where.not(put_away_status: "completed")
      .where("accepted_quantity > put_away_quantity")
  }

  def apply_incoming_qc!(accepted_quantity:, rejected_quantity:, notes: nil)
    accepted = BigDecimal(accepted_quantity.to_s)
    rejected = BigDecimal(rejected_quantity.to_s)
    total = accepted + rejected
    errors.clear

    raise ActiveRecord::RecordInvalid.new(self) if accepted.negative? || rejected.negative?
    errors.add(:base, "QC total cannot exceed received quantity") if total > received_quantity
    errors.add(:base, "QC total must be greater than zero") if total <= 0
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      qc_result = determine_qc_status(accepted, rejected)

      update!(
        accepted_quantity: accepted,
        rejected_quantity: rejected,
        qc_status: qc_result,
        rejection_note: notes,
        qc_checked_at: Time.current,
        put_away_status: accepted.positive? ? "pending" : "not_applicable"
      )

      quality_checks.create!(
        qc_number: QualityCheck.next_qc_number,
        qc_type: "incoming",
        result: qc_result,
        receiving: receiving,
        item: item,
        quantity_checked: total,
        quantity_passed: accepted,
        quantity_rejected: rejected,
        notes: notes,
        checked_at: Time.current
      )

      receiving.refresh_qc_status!
    end
  end

  def remaining_put_away_quantity
    accepted_quantity.to_d - put_away_quantity.to_d
  end

  def put_away_completed?
    remaining_put_away_quantity <= 0
  end

  def put_away!(location_id:, quantity:, notes: nil)
    destination = Location.includes(:warehouse).active.find(location_id)
    put_away_qty = BigDecimal(quantity.to_s)
    errors.clear

    errors.add(:base, "Only passed or partial passed items can be put away") unless %w[passed partial_passed].include?(qc_status)
    errors.add(:quantity, "must be greater than zero") if put_away_qty <= 0
    errors.add(:quantity, "cannot exceed remaining accepted quantity") if put_away_qty > remaining_put_away_quantity
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      inventory = Inventory.find_or_initialize_by(
        item: item,
        location: destination,
        lot_number: lot_number,
        expiry_date: expiry_date,
        status: "active"
      )
      inventory.inventory_type = item.item_type
      inventory.available_quantity = inventory.available_quantity.to_d + put_away_qty
      inventory.save!

      new_put_away_quantity = put_away_quantity.to_d + put_away_qty
      new_status = new_put_away_quantity >= accepted_quantity.to_d ? "completed" : "partial"

      update!(
        put_away_quantity: new_put_away_quantity,
        put_away_status: new_status,
        put_away_completed_at: new_status == "completed" ? Time.current : put_away_completed_at
      )

      StockMovement.create!(
        movement_type: "put_away",
        item: item,
        unit: unit,
        inventory: inventory,
        destination_location: destination,
        receiving: receiving,
        receiving_item: self,
        quantity: put_away_qty,
        lot_number: lot_number,
        expiry_date: expiry_date,
        reference_type: "ReceivingItem",
        reference_id: id,
        notes: notes.presence || "Put away from incoming QC accepted quantity"
      )

      receiving.refresh_put_away_status!
    end
  end

  private

  def determine_qc_status(accepted, rejected)
    if accepted.positive? && rejected.positive?
      "partial_passed"
    elsif accepted.positive?
      "passed"
    else
      "rejected"
    end
  end

  def item_must_be_receivable
    return if item.blank?
    return if RECEIVABLE_ITEM_TYPES.include?(item.item_type)

    errors.add(:item, "must be raw material or packaging material for receiving")
  end

  def expiry_required_when_item_tracks_expiry
    return if item.blank?
    return unless item.track_expiry?
    return if expiry_date.present?

    errors.add(:expiry_date, "is required for items that track expiry")
  end

  def lot_required_when_item_tracks_lot
    return if item.blank?
    return unless item.track_lot?
    return if lot_number.present?

    errors.add(:lot_number, "is required for items that track lot")
  end
end
