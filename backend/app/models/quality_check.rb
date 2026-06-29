class QualityCheck < ApplicationRecord
  belongs_to :receiving, optional: true
  belongs_to :receiving_item, optional: true
  belongs_to :item, optional: true

  QC_TYPES = %w[incoming final].freeze
  RESULTS = %w[passed rejected partial_passed].freeze

  validates :qc_number, presence: true, uniqueness: { case_sensitive: false }
  validates :qc_type, inclusion: { in: QC_TYPES }
  validates :result, inclusion: { in: RESULTS }
  validates :checked_at, presence: true
  validates :quantity_checked, numericality: { greater_than_or_equal_to: 0 }
  validates :quantity_passed, numericality: { greater_than_or_equal_to: 0 }
  validates :quantity_rejected, numericality: { greater_than_or_equal_to: 0 }

  scope :ordered, -> { order(checked_at: :desc, created_at: :desc) }
  scope :incoming, -> { where(qc_type: "incoming") }

  def self.next_qc_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("qc_number LIKE ?", "QC-#{date_part}-%").count + 1
    format("QC-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end
end
