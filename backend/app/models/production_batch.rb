class ProductionBatch < ApplicationRecord
  belongs_to :production_request
  belongs_to :material_issue, optional: true
  belongs_to :recipe
  belongs_to :finished_good, class_name: "Item"
  has_many :production_batch_materials, dependent: :destroy

  STATUSES = %w[material_issued in_progress finished qc_pending completed cancelled].freeze

  validates :batch_number, presence: true, uniqueness: { case_sensitive: false }
  validates :target_quantity, numericality: { greater_than: 0 }
  validates :actual_output_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :rejected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }

  before_validation :assign_batch_number, on: :create

  scope :ordered, -> { order(created_at: :desc) }

  def self.next_batch_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("batch_number LIKE ?", "PB-#{date_part}-%").count + 1
    format("PB-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def sync_materials_from_issue!
    return if material_issue.blank?

    transaction do
      production_batch_materials.destroy_all

      material_issue.material_issue_items.includes(:item, :unit).ordered.each do |issue_item|
        production_batch_materials.create!(
          material_issue_item: issue_item,
          item: issue_item.item,
          unit: issue_item.unit,
          quantity_used: issue_item.issue_quantity,
          lot_number: issue_item.lot_number,
          expiry_date: issue_item.expiry_date,
          notes: "Issued from #{material_issue.issue_number}"
        )
      end
    end
  end

  def start!
    errors.clear
    errors.add(:base, "Only material issued batch can be started") unless status == "material_issued"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    update!(status: "in_progress", start_date: start_date || Date.current)
  end

  def cancel!
    errors.clear
    errors.add(:base, "Completed batch cannot be cancelled") if status == "completed"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    update!(status: "cancelled")
  end

  private

  def assign_batch_number
    self.batch_number = self.class.next_batch_number if batch_number.blank?
  end
end
