class ReviewsController < ApplicationController
  def create
    product = Product.find(params[:product_id])

    review = product.reviews.new(review_params)
    review.user = Current.user

    if review.save
      redirect_to product_path(product),
                  notice: "Thank you for your review!",
                  status: :see_other
    else
      redirect_to product_path(product),
                  alert: review.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  def destroy
    review = Current.user.reviews.find(params[:id])
    product = review.product

    review.destroy!

    redirect_to product_path(product),
                notice: "Review successfully deleted.",
                status: :see_other
  end

  private

  def review_params
    params.require(:review).permit(:rating, :comment)
  end
end