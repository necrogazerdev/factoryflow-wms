class MaterialIssue < ApplicationRecord
  belongs_to :production_request
  has_many :material_issue_items, dependent: :destroy
  has_one :production_batch, dependent: :nullify

  STATUSES = %w[draft issued cancelled].freeze

  validates :issue_number, presence: true, uniqueness: { case_sensitive: false }
  validates :status, inclusion: { in: STATUSES }
  validate :production_request_must_be_approved, on: :create

  before_validation :assign_issue_number, on: :create

  scope :ordered, -> { order(created_at: :desc) }

  def self.next_issue_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("issue_number LIKE ?", "MI-#{date_part}-%").count + 1
    format("MI-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  def self.issue_queue
    ProductionRequest.includes(:recipe, :finished_good, production_request_materials: [:item, :unit])
                     .where(status: "approved")
                     .where.not(id: where.not(status: "cancelled").select(:production_request_id))
                     .ordered
  end

  def prepare_items!
    return if material_issue_items.exists?

    errors.clear

    production_request.production_request_materials.includes(:item, :unit).ordered.each do |request_material|
      remaining_quantity = request_material.required_quantity.to_d

      source_inventories_for(request_material.item).each do |inventory|
        break if remaining_quantity <= 0

        issue_quantity = [remaining_quantity, inventory.available_quantity.to_d].min
        next if issue_quantity <= 0

        material_issue_items.build(
          production_request_material: request_material,
          item: request_material.item,
          unit: request_material.unit,
          inventory: inventory,
          source_location: inventory.location,
          required_quantity: request_material.required_quantity,
          issue_quantity: issue_quantity,
          lot_number: inventory.lot_number,
          expiry_date: inventory.expiry_date,
          status: "pending"
        )

        remaining_quantity -= issue_quantity
      end

      if remaining_quantity.positive?
        errors.add(:base, "Insufficient available stock for #{request_material.item.sku}. Short #{remaining_quantity.to_s('F')} #{request_material.unit.code}")
      end
    end

    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    save!
  end

  def issue!
    errors.clear
    errors.add(:base, "Only draft material issue can be issued") unless status == "draft"
    errors.add(:base, "Material issue has no items") if material_issue_items.empty?
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    transaction do
      material_issue_items.includes(:inventory, :item, :unit, :source_location).each do |issue_item|
        inventory = issue_item.inventory.lock!
        issue_quantity = issue_item.issue_quantity.to_d

        if inventory.available_quantity.to_d < issue_quantity
          issue_item.errors.add(:base, "Insufficient available stock for #{issue_item.item.sku}")
          raise ActiveRecord::RecordInvalid.new(issue_item)
        end

        inventory.update!(available_quantity: inventory.available_quantity.to_d - issue_quantity)
        issue_item.update!(status: "issued")

        StockMovement.create!(
          movement_type: "material_issue",
          item: issue_item.item,
          unit: issue_item.unit,
          inventory: inventory,
          source_location: issue_item.source_location,
          quantity: issue_quantity,
          lot_number: issue_item.lot_number,
          expiry_date: issue_item.expiry_date,
          reference_type: "MaterialIssueItem",
          reference_id: issue_item.id,
          notes: "Issued to production request #{production_request.request_number}"
        )
      end

      batch = production_batch || build_production_batch(
        production_request: production_request,
        recipe: production_request.recipe,
        finished_good: production_request.finished_good,
        target_quantity: production_request.target_quantity,
        status: "material_issued",
        start_date: Date.current,
        notes: "Created from material issue #{issue_number}"
      )
      batch.save!
      batch.sync_materials_from_issue!

      update!(status: "issued", issued_at: Time.current)
      production_request.update!(status: "in_progress")

      batch
    end
  end

  def cancel!
    errors.clear
    errors.add(:base, "Issued material issue cannot be cancelled") if status == "issued"
    raise ActiveRecord::RecordInvalid.new(self) if errors.any?

    update!(status: "cancelled")
  end

  private

  def source_inventories_for(item)
    Inventory.active
             .where(item: item)
             .where("available_quantity > 0")
             .order(Arel.sql("expiry_date ASC NULLS LAST"), :created_at)
  end

  def assign_issue_number
    self.issue_number = self.class.next_issue_number if issue_number.blank?
  end

  def production_request_must_be_approved
    return if production_request.blank?
    return if production_request.status == "approved"

    errors.add(:production_request, "must be approved before material issue")
  end
end
