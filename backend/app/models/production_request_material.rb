class ProductionRequestMaterial < ApplicationRecord
  belongs_to :production_request
  belongs_to :recipe_material, optional: true
  belongs_to :item
  belongs_to :unit

  STATUSES = %w[available shortage].freeze

  validates :required_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :available_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :shortage_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }

  scope :ordered, -> { joins(:item).order("items.sku ASC") }
end
