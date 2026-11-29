class Admin::ProductsController < ApplicationController
  before_action :require_admin
  before_action :set_product, only: [:edit, :update, :destroy]

    def index
        @products = Product.includes(:category).order(:name)

        @total_products = Product.count
        @total_orders = Order.count
        @total_customers = User.where(admin: false).count
        @unread_messages = ContactMessage.where(read_at: nil).count
    end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)

    if @product.save
      redirect_to admin_products_path,
                  notice: "Product successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to admin_products_path,
                  notice: "Product successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to admin_products_path,
                  notice: "Product successfully deleted.",
                  status: :see_other
    else
      redirect_to admin_products_path,
                  alert: "Unable to delete product.",
                  status: :see_other
    end
  end

  private

  def require_admin
    unless Current.user&.admin?
      redirect_to root_path,
                  alert: "Access denied.",
                  status: :see_other
    end
  end

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :name, :description, :price,
      :stock, :category_id, :image_url
    )
  end
end