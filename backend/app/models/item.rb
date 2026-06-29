class Item < ApplicationRecord
  belongs_to :item_category
  belongs_to :unit
  has_many :receiving_items, dependent: :restrict_with_error
  has_many :quality_checks, dependent: :restrict_with_error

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
  scope :receivable, -> { where(item_type: %w[raw_material packaging_material]) }

  private

  def normalize_sku
    self.sku = sku.to_s.strip.upcase if sku.present?
  end
end
