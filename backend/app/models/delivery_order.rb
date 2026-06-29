class DeliveryOrder < ApplicationRecord
  has_many :delivery_items, dependent: :destroy

  STATUSES = %w[draft reserved shipped cancelled].freeze

  validates :delivery_number, presence: true, uniqueness: { case_sensitive: false }
  validates :customer_name, presence: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :assign_delivery_number, on: :create

  scope :ordered, -> { order(created_at: :desc) }

  def self.next_delivery_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("delivery_number LIKE ?", "DO-#{date_part}-%").count + 1
    format("DO-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def reserve!
    errors.clear
    errors.add(:base, "Only draft delivery order can be reserved") unless status == "draft"
    errors.add(:base, "Delivery order has no items") if delivery_items.empty?
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      delivery_items.includes(:inventory, :item, :unit, :location).each do |delivery_item|
        inventory = delivery_item.inventory.lock!
        requested_quantity = delivery_item.requested_quantity.to_d

        if inventory.available_quantity.to_d < requested_quantity
          delivery_item.errors.add(:base, "Insufficient finished goods stock for #{delivery_item.item.sku}")
          raise ActiveRecord::RecordInvalid.new(delivery_item)
        end

        inventory.update!(
          available_quantity: inventory.available_quantity.to_d - requested_quantity,
          reserved_quantity: inventory.reserved_quantity.to_d + requested_quantity
        )

        delivery_item.update!(reserved_quantity: requested_quantity, status: "reserved")

        StockMovement.create!(
          movement_type: "delivery_reserved",
          item: delivery_item.item,
          unit: delivery_item.unit,
          inventory: inventory,
          source_location: delivery_item.location,
          delivery_order: self,
          delivery_item: delivery_item,
          quantity: requested_quantity,
          lot_number: delivery_item.lot_number,
          expiry_date: delivery_item.expiry_date,
          reference_type: "DeliveryItem",
          reference_id: delivery_item.id,
          notes: "Reserved for delivery order #{delivery_number}"
        )
      end

      update!(status: "reserved", reserved_at: Time.current)
    end
  end

  def ship!
    errors.clear
    errors.add(:base, "Only reserved delivery order can be shipped") unless status == "reserved"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      delivery_items.includes(:inventory, :item, :unit, :location).each do |delivery_item|
        inventory = delivery_item.inventory.lock!
        reserved_quantity = delivery_item.reserved_quantity.to_d

        if inventory.reserved_quantity.to_d < reserved_quantity
          delivery_item.errors.add(:base, "Insufficient reserved stock for #{delivery_item.item.sku}")
          raise ActiveRecord::RecordInvalid.new(delivery_item)
        end

        inventory.update!(reserved_quantity: inventory.reserved_quantity.to_d - reserved_quantity)
        delivery_item.update!(shipped_quantity: reserved_quantity, status: "shipped")

        StockMovement.create!(
          movement_type: "delivery_shipped",
          item: delivery_item.item,
          unit: delivery_item.unit,
          inventory: inventory,
          source_location: delivery_item.location,
          delivery_order: self,
          delivery_item: delivery_item,
          quantity: reserved_quantity,
          lot_number: delivery_item.lot_number,
          expiry_date: delivery_item.expiry_date,
          reference_type: "DeliveryItem",
          reference_id: delivery_item.id,
          notes: "Shipped for delivery order #{delivery_number}"
        )
      end

      update!(status: "shipped", shipped_at: Time.current)
    end
  end

  def cancel!
    errors.clear
    errors.add(:base, "Shipped delivery order cannot be cancelled") if status == "shipped"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      if status == "reserved"
        delivery_items.includes(:inventory, :item, :unit, :location).each do |delivery_item|
          inventory = delivery_item.inventory.lock!
          quantity = delivery_item.reserved_quantity.to_d
          next if quantity <= 0

          inventory.update!(
            available_quantity: inventory.available_quantity.to_d + quantity,
            reserved_quantity: inventory.reserved_quantity.to_d - quantity
          )

          StockMovement.create!(
            movement_type: "cancelled_reservation",
            item: delivery_item.item,
            unit: delivery_item.unit,
            inventory: inventory,
            destination_location: delivery_item.location,
            delivery_order: self,
            delivery_item: delivery_item,
            quantity: quantity,
            lot_number: delivery_item.lot_number,
            expiry_date: delivery_item.expiry_date,
            reference_type: "DeliveryItem",
            reference_id: delivery_item.id,
            notes: "Cancelled reservation for delivery order #{delivery_number}"
          )
        end
      end

      delivery_items.update_all(status: "cancelled")
      update!(status: "cancelled")
    end
  end

  private

  def assign_delivery_number
    self.delivery_number = self.class.next_delivery_number if delivery_number.blank?
  end
end
