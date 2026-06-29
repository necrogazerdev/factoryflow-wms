class ProductionRequest < ApplicationRecord
  belongs_to :recipe
  belongs_to :finished_good, class_name: "Item"
  has_many :production_request_materials, dependent: :destroy

  STATUSES = %w[draft waiting_material ready approved in_progress completed cancelled].freeze

  validates :request_number, presence: true, uniqueness: { case_sensitive: false }
  validates :target_quantity, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }
  validates :requested_date, presence: true
  validate :finished_good_must_match_recipe

  before_validation :assign_request_number, on: :create
  before_validation :assign_requested_date, on: :create
  before_validation :assign_finished_good_from_recipe

  scope :ordered, -> { order(created_at: :desc) }

  def self.next_request_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("request_number LIKE ?", "PR-#{date_part}-%").count + 1
    format("PR-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def refresh_material_requirements!
    transaction do
      production_request_materials.destroy_all

      recipe.recipe_materials.includes(:material_item, :unit).find_each do |recipe_material|
        required_quantity = calculate_required_quantity(recipe_material)
        available_quantity = available_quantity_for(recipe_material.material_item)
        shortage_quantity = [required_quantity - available_quantity, 0].max

        production_request_materials.create!(
          recipe_material: recipe_material,
          item: recipe_material.material_item,
          unit: recipe_material.unit,
          required_quantity: required_quantity,
          available_quantity: available_quantity,
          shortage_quantity: shortage_quantity,
          status: shortage_quantity.positive? ? "shortage" : "available"
        )
      end

      refresh_material_status!
    end
  end

  def refresh_material_status!
    return if %w[approved in_progress completed cancelled].include?(status)

    next_status = production_request_materials.any? { |material| material.shortage_quantity.to_d.positive? } ? "waiting_material" : "ready"
    update!(status: next_status)
  end

  def approve!
    refresh_material_requirements! if production_request_materials.empty?

    if production_request_materials.any? { |material| material.shortage_quantity.to_d.positive? }
      errors.add(:base, "Cannot approve production request while materials are shortage")
      raise ActiveRecord::RecordInvalid.new(self)
    end

    update!(status: "approved")
  end

  def cancel!
    update!(status: "cancelled")
  end

  def total_required_materials
    production_request_materials.size
  end

  def has_shortage?
    production_request_materials.any? { |material| material.shortage_quantity.to_d.positive? }
  end

  private

  def calculate_required_quantity(recipe_material)
    multiplier = target_quantity.to_d / recipe.output_quantity.to_d
    (recipe_material.quantity.to_d * multiplier).round(3)
  end

  def available_quantity_for(item)
    Inventory.active.where(item: item).sum(:available_quantity).to_d
  end

  def assign_request_number
    self.request_number = self.class.next_request_number if request_number.blank?
  end

  def assign_requested_date
    self.requested_date ||= Date.current
  end

  def assign_finished_good_from_recipe
    self.finished_good ||= recipe&.finished_good
  end

  def finished_good_must_match_recipe
    return if recipe.blank? || finished_good.blank?
    return if recipe.finished_good_id == finished_good_id

    errors.add(:finished_good, "must match selected recipe output")
  end
end
