class Inventory < ApplicationRecord
  belongs_to :item
  belongs_to :location
  has_one :unit, through: :item
  has_one :warehouse, through: :location
  has_many :stock_movements, dependent: :nullify

  INVENTORY_TYPES = %w[raw_material packaging_material finished_good].freeze
  STATUSES = %w[active inactive damaged].freeze

  validates :inventory_type, inclusion: { in: INVENTORY_TYPES }
  validates :status, inclusion: { in: STATUSES }
  validates :available_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :reserved_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :damaged_quantity, numericality: { greater_than_or_equal_to: 0 }

  scope :ordered, -> { joins(:item).order("items.sku ASC", expiry_date: :asc, created_at: :asc) }
  scope :active, -> { where(status: "active") }
  scope :raw_materials, -> { where(inventory_type: %w[raw_material packaging_material]) }
  scope :finished_goods, -> { where(inventory_type: "finished_good") }

  def total_quantity
    available_quantity + reserved_quantity + damaged_quantity
  end
end
