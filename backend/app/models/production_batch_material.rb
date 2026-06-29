class ProductionBatchMaterial < ApplicationRecord
  belongs_to :production_batch
  belongs_to :material_issue_item, optional: true
  belongs_to :item
  belongs_to :unit

  validates :quantity_used, numericality: { greater_than: 0 }

  scope :ordered, -> { joins(:item).order("items.sku ASC", :expiry_date, :created_at) }
end
