class MaterialIssueItem < ApplicationRecord
  belongs_to :material_issue
  belongs_to :production_request_material
  belongs_to :item
  belongs_to :unit
  belongs_to :inventory
  belongs_to :source_location, class_name: "Location"

  STATUSES = %w[pending issued cancelled].freeze

  validates :required_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :issue_quantity, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }

  scope :ordered, -> { joins(:item).order("items.sku ASC", :expiry_date, :created_at) }
end
