class Location < ApplicationRecord
  belongs_to :warehouse

  STATUSES = %w[active inactive].freeze

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :warehouse_id, case_sensitive: false }
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_code

  scope :ordered, -> { joins(:warehouse).includes(:warehouse).order("warehouses.code ASC", "locations.code ASC") }

  def full_code
    [warehouse&.code, code].compact.join("-")
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present?
  end
end
