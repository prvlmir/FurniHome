require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @product = products(:one)
  end

  test "should display product catalog" do
    get products_url
    assert_response :success
  end

  test "should display product details" do
    get product_url(@product)
    assert_response :success
    assert_select "h1", @product.name
  end

  test "should filter products by category" do
    get products_url, params: {
      category_id: @product.category_id
    }

    assert_response :success
  end

  test "should search products by name" do
    get products_url, params: {
      search: @product.name
    }

    assert_response :success
    assert_select ".product-card h3", text: @product.name
  end
end