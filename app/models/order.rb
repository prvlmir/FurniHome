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

  before_validation :normalize_phone_number, if: :phone_needs_validation?

  validate :validate_phone_number, if: :phone_needs_validation?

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
  private

    def phone_needs_validation?
      new_record? || will_save_change_to_phone?
    end

    def normalize_phone_number
      return if phone.blank?
      return unless phone.match?(/\A\+?[0-9 ()-]+\z/)

      parsed_phone = Phonelib.parse(phone, "UA")
      self.phone = parsed_phone.full_e164 if parsed_phone.valid?
    end

    def validate_phone_number
      return if phone.blank?

      unless phone.match?(/\A\+[1-9][0-9]{1,14}\z/) && Phonelib.valid?(phone)
        errors.add(:phone, "must be a valid phone number")
      end
    end
end