class Unit < ApplicationRecord
  has_many :items, dependent: :restrict_with_error
  has_many :receiving_items, dependent: :restrict_with_error

  STATUSES = %w[active inactive].freeze

  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_code

  scope :ordered, -> { order(:name) }

  private

  def normalize_code
    self.code = code.to_s.strip.downcase if code.present?
  end
end
