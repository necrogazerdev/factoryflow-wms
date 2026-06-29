class StockMovement < ApplicationRecord
  belongs_to :item
  belongs_to :unit
  belongs_to :inventory, optional: true
  belongs_to :source_location, class_name: "Location", optional: true
  belongs_to :destination_location, class_name: "Location", optional: true
  belongs_to :receiving, optional: true
  belongs_to :receiving_item, optional: true
  belongs_to :finished_goods_receipt, optional: true
  belongs_to :delivery_order, optional: true
  belongs_to :delivery_item, optional: true

  MOVEMENT_TYPES = %w[
    receiving
    qc_pass
    qc_reject
    put_away
    material_issue
    production_output
    final_qc_pass
    final_qc_reject
    delivery_reserved
    delivery_shipped
    cancelled_reservation
    reserved
    shipped
    adjustment
  ].freeze

  validates :movement_number, presence: true, uniqueness: { case_sensitive: false }
  validates :movement_type, inclusion: { in: MOVEMENT_TYPES }
  validates :quantity, numericality: { greater_than: 0 }
  validates :occurred_at, presence: true

  before_validation :assign_movement_number, on: :create
  before_validation :assign_occurred_at, on: :create

  scope :ordered, -> { order(occurred_at: :desc, created_at: :desc) }

  def self.next_movement_number
    date_part = Time.zone.today.strftime("%Y%m%d")
    sequence = where("movement_number LIKE ?", "SM-#{date_part}-%").count + 1
    format("SM-%<date>s-%<sequence>04d", date: date_part, sequence: sequence)
  end

  private

  def assign_movement_number
    self.movement_number = self.class.next_movement_number if movement_number.blank?
  end

  def assign_occurred_at
    self.occurred_at ||= Time.current
  end
end
