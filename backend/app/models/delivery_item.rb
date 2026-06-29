class DeliveryItem < ApplicationRecord
  belongs_to :delivery_order
  belongs_to :item
  belongs_to :unit
  belongs_to :inventory
  belongs_to :location

  STATUSES = %w[pending reserved shipped cancelled].freeze

  validates :requested_quantity, numericality: { greater_than: 0 }
  validates :reserved_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :shipped_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }
  validate :inventory_must_match_item

  before_validation :assign_from_inventory

  scope :ordered, -> { joins(:item).order("items.sku ASC", :created_at) }

  private

  def assign_from_inventory
    return if inventory.blank?

    self.item ||= inventory.item
    self.unit ||= inventory.item&.unit
    self.location ||= inventory.location
    self.lot_number = inventory.lot_number if lot_number.blank?
    self.expiry_date = inventory.expiry_date if expiry_date.blank?
  end

  def inventory_must_match_item
    return if inventory.blank? || item.blank?
    return if inventory.item_id == item_id

    errors.add(:inventory, "must match selected delivery item")
  end
end
