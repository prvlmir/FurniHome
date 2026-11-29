require "test_helper"

class FurnihomeTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Integration Customer",
      email_address: "integration@example.com",
      password: "Test12345",
      password_confirmation: "Test12345"
    )

    @category = Category.create!(
      name: "Integration Furniture"
    )

    @product = Product.create!(
      category: @category,
      name: "Integration Sofa",
      description: "Furniture for automated testing.",
      price: 10000,
      stock: 5
    )

    post session_url, params: {
      email_address: @user.email_address,
      password: "Test12345"
    }
  end

  test "customer registration" do
    delete session_url

    assert_difference("User.count", 1) do
      post signup_url, params: {
        user: {
          name: "New Customer",
          email_address: "new@example.com",
          password: "Test12345",
          password_confirmation: "Test12345"
        }
      }
    end

    assert_redirected_to new_session_url
  end

  test "add product to shopping cart" do
    assert_difference("CartItem.count", 1) do
      post cart_items_url, params: {
        product_id: @product.id
      }
    end

    assert_redirected_to cart_url

    item = @user.cart_items.find_by!(product: @product)

    assert_equal 1, item.quantity
    assert_equal 10000, item.subtotal
  end

  test "update cart quantity" do
    item = @user.cart_items.create!(
      product: @product,
      quantity: 1
    )

    patch cart_item_url(item), params: {
      quantity: 3
    }

    assert_redirected_to cart_url
    assert_equal 3, item.reload.quantity
    assert_equal 30000, item.subtotal
  end

  test "cart quantity cannot exceed stock" do
    item = @user.cart_items.create!(
      product: @product,
      quantity: 1
    )

    patch cart_item_url(item), params: {
      quantity: 100
    }

    assert_equal 1, item.reload.quantity
    assert_redirected_to cart_url
  end

  test "remove product from cart" do
    item = @user.cart_items.create!(
      product: @product,
      quantity: 1
    )

    assert_difference("CartItem.count", -1) do
      delete cart_item_url(item)
    end

    assert_redirected_to cart_url
  end

  test "checkout calculates total and updates stock" do
    @user.cart_items.create!(
      product: @product,
      quantity: 2
    )

    assert_difference("Order.count", 1) do
      post orders_url, params: {
        order: {
          full_name: "Integration Customer",
          phone: "+380000000000",
          address: "Test Street 10",
          delivery_method: "Nova Poshta",
          payment_method: "Cash on Delivery"
        }
      }
    end

    order = @user.orders.last

    assert_equal 20300, order.total
    assert_equal 300, order.delivery_fee
    assert_equal "Pending", order.status
    assert_equal 3, @product.reload.stock
    assert_equal 0, @user.cart_items.count

    assert_redirected_to order_url(order)
  end

  test "customer can submit product review" do
    assert_difference("Review.count", 1) do
      post product_reviews_url(@product), params: {
        review: {
          rating: 5,
          comment: "Excellent furniture quality!"
        }
      }
    end

    assert_equal 5.0, @product.average_rating
    assert_redirected_to product_url(@product)
  end

  test "customer cannot submit duplicate review" do
    @product.reviews.create!(
      user: @user,
      rating: 5,
      comment: "My first review."
    )

    assert_no_difference("Review.count") do
      post product_reviews_url(@product), params: {
        review: {
          rating: 3,
          comment: "My second review."
        }
      }
    end
  end

  test "customer can send contact message" do
    assert_difference("ContactMessage.count", 1) do
      post contact_url, params: {
        contact_message: {
          name: "Integration Customer",
          email: "integration@example.com",
          subject: "Delivery question",
          message: "How long does furniture delivery take?"
        }
      }
    end

    assert_redirected_to contact_url
  end

  test "customer cannot access admin dashboard" do
    get admin_products_url

    assert_redirected_to root_url
  end
end