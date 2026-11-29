class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    @categories = Category.order(:name)

    @featured_products = Product.includes(:category)
                                .where("stock > 0")
                                .order(:id)
                                .limit(4)
  end
end