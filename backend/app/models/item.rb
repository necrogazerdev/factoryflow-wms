class Item < ApplicationRecord
  belongs_to :item_category
  belongs_to :unit

  ITEM_TYPES = %w[raw_material packaging_material semi_finished_good finished_good].freeze
  STATUSES = %w[active inactive].freeze

  validates :sku, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true
  validates :item_type, inclusion: { in: ITEM_TYPES }
  validates :minimum_stock, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_sku

  scope :ordered, -> { order(:sku) }
  scope :by_type, ->(type) { where(item_type: type) if type.present? }

  private

  def normalize_sku
    self.sku = sku.to_s.strip.upcase if sku.present?
  end
end
