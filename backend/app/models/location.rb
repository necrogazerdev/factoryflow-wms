class Location < ApplicationRecord
  belongs_to :warehouse
  has_many :inventories, dependent: :restrict_with_error
  has_many :destination_stock_movements, class_name: "StockMovement", foreign_key: :destination_location_id, dependent: :nullify
  has_many :source_stock_movements, class_name: "StockMovement", foreign_key: :source_location_id, dependent: :nullify

  STATUSES = %w[active inactive].freeze

  validates :code, presence: true, uniqueness: { scope: :warehouse_id, case_sensitive: false }
  validates :name, presence: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_code

  scope :ordered, -> { joins(:warehouse).order("warehouses.code ASC", :code) }
  scope :active, -> { where(status: "active") }

  def full_code
    [warehouse&.code, code].compact.join("-")
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present?
  end
end
