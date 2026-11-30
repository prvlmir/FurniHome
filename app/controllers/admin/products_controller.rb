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

    if save_product
      redirect_to admin_products_path,
                  notice: "Product successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    @product.assign_attributes(product_params)

    if save_product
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

  def save_product
    return false unless @product.valid?

    image = params[:product][:image_file]

    if image.present?
      return false unless upload_image(image)
    end

    @product.save
  end

  def upload_image(image)
    unless image.is_a?(ActionDispatch::Http::UploadedFile)
      @product.errors.add(:base, "Invalid image file.")
      return false
    end

    allowed_types = [
      "image/jpeg",
      "image/png",
      "image/webp"
    ]

    actual_type = Marcel::MimeType.for(image.tempfile)

    unless allowed_types.include?(actual_type)
      @product.errors.add(
        :base,
        "Please upload a JPG, PNG or WEBP image."
      )
      return false
    end

    if image.size > 5.megabytes
      @product.errors.add(
        :base,
        "Image size must not exceed 5 MB."
      )
      return false
    end

    image.tempfile.rewind

    result = Cloudinary::Uploader.upload(
      image.tempfile.path,
      resource_type: "image",
      allowed_formats: ["jpg", "jpeg", "png", "webp"],
      overwrite: false
    )

    @product.image_url = result.fetch("secure_url")

    true
  rescue StandardError => e
    Rails.logger.error("Image upload failed: #{e.class}")

    @product.errors.add(
      :base,
      "Unable to upload image. Please try again."
    )

    false
  end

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
      :name,
      :description,
      :price,
      :stock,
      :category_id
    )
  end
end