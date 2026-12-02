require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "accepts valid Ukrainian phone number" do
    order = Order.new(phone: "+380671234567")
    order.valid?

    assert_empty order.errors[:phone]
  end

  test "accepts valid Polish phone number" do
    order = Order.new(phone: "+48512345678")
    order.valid?

    assert_empty order.errors[:phone]
  end

  test "accepts valid German phone number" do
    order = Order.new(phone: "+4915123456789")
    order.valid?

    assert_empty order.errors[:phone]
  end

  test "normalizes Ukrainian phone number to E164" do
    order = Order.new(phone: "0671234567")
    order.valid?

    assert_empty order.errors[:phone]
    assert_equal "+380671234567", order.phone
  end

  test "normalizes international phone number with spaces" do
    order = Order.new(phone: "+48 512 345 678")
    order.valid?

    assert_empty order.errors[:phone]
    assert_equal "+48512345678", order.phone
  end

  test "rejects phone number containing letters" do
    order = Order.new(phone: "asdasdasd")
    order.valid?

    assert_includes order.errors[:phone],
                    "must be a valid phone number"
  end

  test "rejects phone number that is too short" do
    order = Order.new(phone: "12345")
    order.valid?

    assert_includes order.errors[:phone],
                    "must be a valid phone number"
  end

  test "rejects invalid international phone number" do
    order = Order.new(phone: "+380000000000")
    order.valid?

    assert_includes order.errors[:phone],
                    "must be a valid phone number"
  end

  test "rejects empty phone number" do
    order = Order.new(phone: "")
    order.valid?

    assert_includes order.errors[:phone],
                    "can't be blank"
  end
end