require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @order = orders(:pending_upi)
  end

  test "defaults to pending and allows an order without an offer" do
    assert @order.pending?
    assert @order.payment_status_pending?
    assert @order.payment_method_upi?
    assert_equal 0, @order.discount_minor
    assert_nil @order.offer_restaurant
  end

  test "rejects a duplicate order number" do
    duplicate = @order.dup

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:order_number, :taken)
  end

  test "requires a delivery address snapshot at creation" do
    order = @order.dup
    order.delivery_address_snapshot = " "

    assert_not order.valid?
    assert order.errors.of_kind?(:delivery_address_snapshot, :blank)
  end

  test "keeps the original delivery address when the user moves" do
    @order.user.update!(delivery_address: "50 Hill Road")

    assert_equal "12 Lake Road", @order.reload.delivery_address_snapshot
    assert_raises ActiveRecord::ReadonlyAttributeError do
      @order.delivery_address_snapshot = "50 Hill Road"
    end
  end

  test "rejects unsupported order and payment enum values" do
    @order.assign_attributes(status: "shipped", payment_method: "cash", payment_status: "reversed")

    assert_not @order.valid?
    assert @order.errors.of_kind?(:status, :inclusion)
    assert @order.errors.of_kind?(:payment_method, :inclusion)
    assert @order.errors.of_kind?(:payment_status, :inclusion)
  end

  test "rejects an offer assignment from another restaurant" do
    @order.restaurant = restaurants(:spice_kitchen)
    @order.offer_restaurant = offer_restaurants(:green_bowl_lunch_deal)

    assert_not @order.valid?
    assert @order.errors.of_kind?(:offer_restaurant, :wrong_restaurant)
  end

  test "requires the total to equal subtotal minus discount" do
    @order.discount_minor = 10_000

    assert_not @order.valid?
    assert @order.errors.of_kind?(:total_minor, :incorrect)

    @order.update!(total_minor: 40_000)

    assert_equal 40_000, @order.reload.total_minor
  end

  test "database rejects an inconsistent total when validations are skipped" do
    error = assert_raises ActiveRecord::StatementInvalid do
      Order.transaction(requires_new: true) { @order.update_columns(total_minor: 1) }
    end

    assert_kind_of PG::CheckViolation, error.cause
    assert_includes error.cause.message, "orders_balanced_amounts"
  end

  test "rejects skipping fulfillment steps" do
    assert_not @order.update(status: :delivered)
    assert @order.errors.of_kind?(:status, :invalid_transition)
  end

  test "requires payment before confirming a prepaid order" do
    assert_not @order.update(status: :confirmed)
    assert @order.errors.of_kind?(:status, :unpaid)

    @order.update!(payment_status: :paid, status: :confirmed)

    assert @order.reload.confirmed?
  end

  test "can confirm cash on delivery while payment is pending" do
    order = @order.dup
    order.update!(order_number: "TEST-COD", payment_method: :cod)
    order.update!(status: :confirmed)

    assert order.reload.confirmed?
    assert order.payment_status_pending?
  end

  test "delivered and cancelled are terminal" do
    @order.update!(payment_status: :paid, status: :confirmed)
    @order.update!(status: :preparing)
    @order.update!(status: :out_for_delivery)
    @order.update!(status: :delivered, delivered_at: Time.current)

    assert_not @order.update(status: :cancelled)
    assert @order.errors.of_kind?(:status, :invalid_transition)

    cancelled = @order.dup
    cancelled.update!(order_number: "TEST-CANCEL", status: :pending, payment_status: :pending, delivered_at: nil)
    cancelled.update!(status: :cancelled)

    assert_not cancelled.update(status: :confirmed)
    assert cancelled.errors.of_kind?(:status, :invalid_transition)
  end

  test "supports payment retry and refund transitions" do
    @order.update!(payment_status: :failed)
    @order.update!(payment_status: :pending)
    @order.update!(payment_status: :paid)
    @order.update!(status: :cancelled, payment_status: :refunded)

    assert @order.reload.payment_status_refunded?
    assert_not @order.update(payment_status: :paid)
    assert @order.errors.of_kind?(:payment_status, :invalid_transition)
  end
end
