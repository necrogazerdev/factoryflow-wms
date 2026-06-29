class Recipe < ApplicationRecord
  belongs_to :finished_good, class_name: "Item"
  has_many :recipe_materials, dependent: :destroy
  has_many :production_requests, dependent: :restrict_with_error

  STATUSES = %w[active inactive].freeze

  validates :name, presence: true
  validates :version, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :output_quantity, numericality: { greater_than: 0 }
  validates :finished_good_id, uniqueness: { scope: :version }
  validate :finished_good_must_be_finished_good

  scope :ordered, -> { joins(:finished_good).order("items.sku ASC", version: :asc) }
  scope :active, -> { where(status: "active") }

  def material_count
    recipe_materials.size
  end

  private

  def finished_good_must_be_finished_good
    return if finished_good.blank?
    return if finished_good.item_type == "finished_good"

    errors.add(:finished_good, "must be a finished good item")
  end
end
