class Review < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :rating, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 1,
    less_than_or_equal_to: 5
  }

  validates :comment, presence: true,
            length: { minimum: 5, maximum: 1000 }

  validates :user_id, uniqueness: {
    scope: :product_id,
    message: "has already reviewed this product"
  }
end