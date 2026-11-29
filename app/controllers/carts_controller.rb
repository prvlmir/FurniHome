class CartsController < ApplicationController
  def show
    @cart_items = Current.user.cart_items
                         .includes(:product)
                         .order(:id)

    @total = @cart_items.sum(&:subtotal)
  end
end