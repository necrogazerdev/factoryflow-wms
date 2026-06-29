class ReceivingItem < ApplicationRecord
  belongs_to :receiving
  belongs_to :item
  belongs_to :unit
  has_many :quality_checks, dependent: :destroy

  QC_STATUSES = %w[pending passed rejected partial_passed].freeze
  RECEIVABLE_ITEM_TYPES = %w[raw_material packaging_material].freeze

  validates :expected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :received_quantity, numericality: { greater_than: 0 }
  validates :accepted_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :rejected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :qc_status, inclusion: { in: QC_STATUSES }
  validate :item_must_be_receivable
  validate :expiry_required_when_item_tracks_expiry
  validate :lot_required_when_item_tracks_lot

  scope :ordered, -> { joins(:item).order("items.sku ASC") }
  scope :pending_qc, -> { where(qc_status: "pending") }

  def apply_incoming_qc!(accepted_quantity:, rejected_quantity:, notes: nil)
    accepted = BigDecimal(accepted_quantity.to_s)
    rejected = BigDecimal(rejected_quantity.to_s)
    total = accepted + rejected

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
        qc_checked_at: Time.current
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
