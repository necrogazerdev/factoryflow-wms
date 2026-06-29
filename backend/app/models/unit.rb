class Unit < ApplicationRecord
  has_many :items, dependent: :restrict_with_error
  has_many :receiving_items, dependent: :restrict_with_error
  has_many :stock_movements, dependent: :restrict_with_error

  STATUSES = %w[active inactive].freeze

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_code

  scope :ordered, -> { order(:name) }
  scope :active, -> { where(status: "active") }

  private

  def normalize_code
    self.code = code.to_s.strip.downcase if code.present?
  end
end
