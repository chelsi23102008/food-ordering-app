require "test_helper"

class OrderItemTest < ActiveSupport::TestCase
  setup do
    @order = orders(:pending_upi)
    @food_item = food_items(:paneer_bowl)
    @line = @order.order_items.build(food_item: @food_item, quantity: 2, line_subtotal_minor: 50_000)
  end

  test "rejects a nonpositive quantity or subtotal" do
    @line.assign_attributes(quantity: 0, line_subtotal_minor: -1)

    assert_not @line.valid?
    assert @line.errors.of_kind?(:quantity, :greater_than)
    assert @line.errors.of_kind?(:line_subtotal_minor, :greater_than)
  end

  test "rejects a fractional quantity" do
    @line.quantity = 1.5

    assert_not @line.valid?
    assert @line.errors.of_kind?(:quantity, :not_an_integer)
  end

  test "rejects the same food item twice within an order" do
    @line.save!
    duplicate = @line.dup

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:food_item_id, :taken)
  end

  test "rejects a dish from a different restaurant" do
    @line.food_item = food_items(:chicken_mandi)

    assert_not @line.valid?
    assert @line.errors.of_kind?(:food_item, :wrong_restaurant)
  end

  test "rejects an unavailable dish" do
    unavailable_item = FoodItem.find(@food_item.id)
    unavailable_item.update!(available: false)
    @line.food_item = unavailable_item

    assert_not @line.valid?
    assert @line.errors.of_kind?(:food_item, :unavailable)
  end

  test "keeps the line subtotal when the menu price changes" do
    @line.save!
    @food_item.update!(regular_price_minor: 29_000)

    assert_equal 50_000, @line.reload.line_subtotal_minor
    assert_equal @food_item, @line.food_item
    assert_includes @order.order_items, @line
    assert_raises ActiveRecord::ReadonlyAttributeError do
      @line.line_subtotal_minor = 58_000
    end
  end

  test "database protects a food item referenced by an order" do
    @line.save!

    assert_raises ActiveRecord::InvalidForeignKey do
      FoodItem.transaction(requires_new: true) { @food_item.destroy! }
    end
  end
end
