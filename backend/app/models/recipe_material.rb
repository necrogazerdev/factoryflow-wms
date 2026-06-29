class RecipeMaterial < ApplicationRecord
  belongs_to :recipe
  belongs_to :material_item, class_name: "Item"
  belongs_to :unit
  has_many :production_request_materials, dependent: :nullify

  MATERIAL_ROLES = %w[main_ingredient liquid_base sweetener flavoring packaging label carton].freeze
  ALLOWED_ITEM_TYPES = %w[raw_material packaging_material semi_finished_good].freeze

  validates :quantity, numericality: { greater_than: 0 }
  validates :material_role, inclusion: { in: MATERIAL_ROLES }
  validates :material_item_id, uniqueness: { scope: :recipe_id }
  validate :material_item_must_be_consumable
  validate :unit_should_match_material_item

  before_validation :assign_default_unit

  scope :ordered, -> { joins(:material_item).order("items.sku ASC") }

  private

  def assign_default_unit
    self.unit ||= material_item&.unit
  end

  def material_item_must_be_consumable
    return if material_item.blank?
    return if ALLOWED_ITEM_TYPES.include?(material_item.item_type)

    errors.add(:material_item, "must be raw material, packaging material, or semi finished good")
  end

  def unit_should_match_material_item
    return if material_item.blank? || unit.blank?
    return if material_item.unit_id == unit_id

    errors.add(:unit, "must match material item's base unit for MVP calculation")
  end
end
