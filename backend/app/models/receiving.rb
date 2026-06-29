class Receiving < ApplicationRecord
  belongs_to :supplier
  has_many :receiving_items, dependent: :destroy
  has_many :quality_checks, dependent: :destroy
  has_many :stock_movements, dependent: :nullify

  STATUSES = %w[draft received qc_pending qc_completed partially_accepted rejected completed cancelled].freeze

  validates :receiving_number, presence: true, uniqueness: { case_sensitive: false }
  validates :received_date, presence: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :assign_receiving_number, on: :create
  before_validation :normalize_receiving_number

  scope :ordered, -> { order(received_date: :desc, created_at: :desc) }

  def submit_to_qc!
    return false if cancelled?

    transaction do
      update!(status: "qc_pending")
      receiving_items.where(qc_status: "draft").update_all(qc_status: "pending", updated_at: Time.current)
    end
  end

  def cancelled?
    status == "cancelled"
  end

  def refresh_qc_status!
    return if receiving_items.empty?
    return if receiving_items.exists?(qc_status: "pending")

    statuses = receiving_items.pluck(:qc_status)
    next_status = if statuses.all?("passed")
                    "qc_completed"
                  elsif statuses.all?("rejected")
                    "rejected"
                  else
                    "partially_accepted"
                  end

    update!(status: next_status)
  end

  def refresh_put_away_status!
    return unless %w[qc_completed partially_accepted completed].include?(status)

    receivable_items = receiving_items.select { |item| item.accepted_quantity.to_d.positive? }
    return if receivable_items.empty?

    update!(status: "completed") if receivable_items.all?(&:put_away_completed?)
  end

  private

  def assign_receiving_number
    return if receiving_number.present?

    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = Receiving.where("receiving_number LIKE ?", "RCV-#{date_part}-%").count + 1
    self.receiving_number = format("RCV-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def normalize_receiving_number
    self.receiving_number = receiving_number.to_s.strip.upcase if receiving_number.present?
  end
end
