class Admin::OrdersController < ApplicationController
  before_action :require_admin
  before_action :set_order, only: [:show, :update]

  def index
    @orders = Order.includes(:user).order(created_at: :desc)
  end

  def show
  end

  def update
    new_status = params[:order][:status]
    changed = false

    @order.with_lock do
      if @order.next_statuses.include?(new_status)
        @order.update!(status: new_status)

        if new_status == "Cancelled"
          @order.order_items.each do |item|
            item.product.increment!(:stock, item.quantity)
          end
        end

        changed = true
      end
    end

    if changed
      redirect_to admin_order_path(@order),
                  notice: "Order status updated successfully.",
                  status: :see_other
    else
      redirect_to admin_order_path(@order),
                  alert: "Invalid status transition.",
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

  def set_order
    @order = Order.find(params[:id])
  end
end