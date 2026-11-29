class CartItem < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :quantity, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validates :product_id, uniqueness: { scope: :user_id }

  validate :available_stock

  def subtotal
    product.price * quantity
  end

  private

  def available_stock
    if product && quantity && quantity > product.stock
      errors.add(:quantity, "exceeds available stock")
    end
  end
end