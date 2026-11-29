class CartItemsController < ApplicationController
  before_action :set_cart_item, only: [:update, :destroy]

  def create
    product = Product.find(params[:product_id])

    item = Current.user.cart_items.find_or_initialize_by(
      product: product
    )

    item.quantity = (item.persisted? ? item.quantity : 0) + 1

    if item.save
      redirect_to cart_path,
                  notice: "Product added to your cart.",
                  status: :see_other
    else
      redirect_to cart_path,
                  alert: item.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  def update
    quantity = Integer(params[:quantity], exception: false)

    if quantity && @cart_item.update(quantity: quantity)
      redirect_to cart_path,
                  notice: "Cart updated successfully.",
                  status: :see_other
    else
      redirect_to cart_path,
                  alert: "Invalid quantity or insufficient stock.",
                  status: :see_other
    end
  end

  def destroy
    @cart_item.destroy!

    redirect_to cart_path,
                notice: "Product removed from your cart.",
                status: :see_other
  end

  private

  def set_cart_item
    @cart_item = Current.user.cart_items.find(params[:id])
  end
end