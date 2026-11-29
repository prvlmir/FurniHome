class ProductsController < ApplicationController
  allow_unauthenticated_access

  def index
    @categories = Category.order(:name)
    @products = Product.includes(:category).order(:name)

    if params[:category_id].present?
      @products = @products.where(category_id: params[:category_id])
    end

    if params[:search].present?
      query = Product.sanitize_sql_like(params[:search].downcase)

      @products = @products.where(
        "LOWER(products.name) LIKE ?", "%#{query}%"
      )
    end
  end

  def show
    @product = Product.find(params[:id])
    @reviews = @product.reviews.includes(:user)
                      .order(created_at: :desc)
    @review = Review.new
  end
end