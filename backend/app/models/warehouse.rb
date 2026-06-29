class Warehouse < ApplicationRecord
  has_many :locations, dependent: :restrict_with_error

  STATUSES = %w[active inactive].freeze

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_code

  scope :ordered, -> { order(:name) }

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present?
  end
end
