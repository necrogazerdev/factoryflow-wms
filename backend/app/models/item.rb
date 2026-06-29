class Item < ApplicationRecord
  belongs_to :item_category
  belongs_to :unit
  has_many :receiving_items, dependent: :restrict_with_error
  has_many :quality_checks, dependent: :nullify
  has_many :inventories, dependent: :restrict_with_error
  has_many :stock_movements, dependent: :restrict_with_error
  has_many :recipes, foreign_key: :finished_good_id, dependent: :restrict_with_error
  has_many :recipe_materials, foreign_key: :material_item_id, dependent: :restrict_with_error
  has_many :production_requests, foreign_key: :finished_good_id, dependent: :restrict_with_error

  ITEM_TYPES = %w[raw_material packaging_material semi_finished_good finished_good].freeze
  STATUSES = %w[active inactive].freeze

  validates :sku, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true
  validates :item_type, inclusion: { in: ITEM_TYPES }
  validates :status, inclusion: { in: STATUSES }
  validates :minimum_stock, numericality: { greater_than_or_equal_to: 0 }

  before_validation :normalize_sku

  scope :ordered, -> { order(:sku) }
  scope :active, -> { where(status: "active") }
  scope :receivable, -> { where(item_type: %w[raw_material packaging_material]) }
  scope :finished_goods, -> { where(item_type: "finished_good") }

  private

  def normalize_sku
    self.sku = sku.to_s.strip.upcase if sku.present?
  end
end
