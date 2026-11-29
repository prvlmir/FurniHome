class Admin::ContactMessagesController < ApplicationController
  before_action :require_admin

  def index
    @messages = ContactMessage.order(created_at: :desc)
    @unread_count = ContactMessage.where(read_at: nil).count
  end

  def show
    @message = ContactMessage.find(params[:id])
  end

  def update
    @message = ContactMessage.find(params[:id])

    @message.update!(read_at: Time.current) unless @message.read?

    redirect_to admin_contact_message_path(@message),
                notice: "Message marked as read.",
                status: :see_other
  end

  private

  def require_admin
    unless Current.user&.admin?
      redirect_to root_path,
                  alert: "Access denied.",
                  status: :see_other
    end
  end
end