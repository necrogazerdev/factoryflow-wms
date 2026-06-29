class Supplier < ApplicationRecord
  STATUSES = %w[active inactive].freeze

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :normalize_code

  scope :ordered, -> { order(:name) }

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present?
  end
end
