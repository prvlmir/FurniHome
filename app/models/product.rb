class Product < ApplicationRecord
  belongs_to :category
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error
  has_many :reviews, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true

  validates :price, presence: true,
            numericality: { greater_than: 0 }

  validates :stock, presence: true,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0
            }
  def average_rating
    reviews.average(:rating).to_f.round(1)
  end
end