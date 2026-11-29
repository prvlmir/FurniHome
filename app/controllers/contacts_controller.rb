class ContactsController < ApplicationController
  allow_unauthenticated_access

  def new
    @contact_message = ContactMessage.new

    if authenticated?
      @contact_message.name = Current.user.name
      @contact_message.email = Current.user.email_address
    end
  end

  def create
    @contact_message = ContactMessage.new(contact_params)

    if @contact_message.save
      redirect_to contact_path,
                  notice: "Your message has been sent successfully!",
                  status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def contact_params
    params.require(:contact_message).permit(
      :name, :email, :subject, :message
    )
  end
end