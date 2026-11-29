class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy

  DELIVERY_FEES = {
    "Self Pickup" => 0,
    "Nova Poshta" => 300,
    "Courier Delivery" => 500
  }.freeze

  PAYMENT_METHODS = [
    "Cash on Delivery",
    "Online Payment (Demo)"
  ].freeze

  STATUSES = [
    "Pending",
    "Confirmed",
    "Shipped",
    "Delivered",
    "Cancelled"
  ].freeze

  validates :full_name, :phone, presence: true

  validates :address, presence: true,
            unless: -> { delivery_method == "Self Pickup" }

  validates :delivery_method,
            inclusion: { in: DELIVERY_FEES.keys }

  validates :payment_method,
            inclusion: { in: PAYMENT_METHODS }

  validates :status, inclusion: { in: STATUSES }

  validates :total, :delivery_fee,
            numericality: { greater_than_or_equal_to: 0 }

  def next_statuses
    case status
    when "Pending"
      ["Confirmed", "Cancelled"]
    when "Confirmed"
      ["Shipped", "Cancelled"]
    when "Shipped"
      ["Delivered"]
    else
      []
    end
  end
end