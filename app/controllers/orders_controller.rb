class OrdersController < ApplicationController
  class CheckoutError < StandardError; end

  before_action :load_cart, only: [:new]

  def index
    @orders = Current.user.orders.order(created_at: :desc)
  end

  def show
    @order = Current.user.orders.find(params[:id])
  end

  def new
    if @cart_items.empty?
      redirect_to cart_path, alert: "Your cart is empty."
      return
    end

    @order = Order.new(full_name: Current.user.name)
  end

  def create
    @order = Current.user.orders.new(order_params)

    @order.status = "Pending"
    @order.delivery_fee = Order::DELIVERY_FEES.fetch(
      @order.delivery_method, 0
    )

    Order.transaction do
      load_cart

      if @cart_items.empty?
        raise CheckoutError, "Your cart is empty."
      end

      @order.total = @subtotal + @order.delivery_fee
      @order.save!

      @cart_items.each do |item|
        product = item.product

        updated = Product.where(id: product.id)
                         .where("stock >= ?", item.quantity)
                         .update_all([
                           "stock = stock - ?, updated_at = ?",
                           item.quantity, Time.current
                         ])

        if updated != 1
          raise CheckoutError,
                "Insufficient stock for #{product.name}."
        end

        @order.order_items.create!(
          product: product,
          product_name: product.name,
          quantity: item.quantity,
          unit_price: product.price
        )
      end

      Current.user.cart_items
                  .where(id: @cart_items.map(&:id))
                  .delete_all
    end

    redirect_to order_path(@order),
                notice: "Your order has been placed successfully!",
                status: :see_other

  rescue CheckoutError => e
    @order.errors.add(:base, e.message)
    load_cart
    render :new, status: :unprocessable_entity

  rescue ActiveRecord::RecordInvalid => e
    unless e.record == @order
      @order.errors.add(:base, e.record.errors.full_messages.to_sentence)
    end

    load_cart
    render :new, status: :unprocessable_entity
  end

  private

  def load_cart
    @cart_items = Current.user.cart_items
                         .includes(:product)
                         .to_a

    @subtotal = @cart_items.sum(&:subtotal)
  end

  def order_params
    params.require(:order).permit(
      :full_name,
      :phone,
      :address,
      :delivery_method,
      :payment_method
    )
  end
end