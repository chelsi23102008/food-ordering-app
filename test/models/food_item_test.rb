require "test_helper"

class FoodItemTest < ActiveSupport::TestCase
  setup do
    owner = User.create!(
      email: "food-item-owner@example.test",
      auth_subject: "auth0|food-item-owner-for-model-test",
      role: :restaurant_owner
    )
    @restaurant = Restaurant.create!(
      owner: owner,
      name: "Green Bowl",
      location: "Panaji",
      latitude: 15.4909,
      longitude: 73.8278
    )
    @category = food_categories(:one)
    @food_item = FoodItem.new(
      restaurant: @restaurant,
      category: @category,
      name: "Paneer Bowl",
      dietary_type: :veg,
      regular_price_minor: 25_000
    )
  end

  test "associates an item with its restaurant and category" do
    @food_item.save!
    @food_item.reload

    assert_equal @restaurant, @food_item.restaurant
    assert_equal @category, @food_item.category
    assert_includes @restaurant.food_items, @food_item
    assert_includes @category.food_items, @food_item
  end

  test "defaults to available with no tags" do
    @food_item.save!
    @food_item.reload

    assert @food_item.available?
    assert_empty @food_item.tags
  end

  test "requires a name, restaurant, and category" do
    @food_item.assign_attributes(name: " ", restaurant: nil, category: nil)

    assert_not @food_item.valid?
    assert @food_item.errors.of_kind?(:name, :blank)
    assert @food_item.errors[:restaurant].any?
    assert @food_item.errors[:category].any?
  end

  test "stores rupee prices that include paise" do
    @food_item.update!(regular_price_minor: 25_050)

    assert_equal 25_050, @food_item.reload.regular_price_minor
  end

  test "requires a positive whole number of paise" do
    [ 0, -1, 1.5 ].each do |invalid_price|
      @food_item.regular_price_minor = invalid_price

      assert_not @food_item.valid?
      assert @food_item.errors[:regular_price_minor].any?
    end
  end

  test "rejects an unsupported dietary type" do
    @food_item.dietary_type = "other"

    assert_not @food_item.valid?
    assert @food_item.errors.of_kind?(:dietary_type, :inclusion)
  end

  test "stores supported tags and rejects unknown ones" do
    @food_item.update!(tags: %w[gluten_free no_added_sugar])

    assert_equal %w[gluten_free no_added_sugar], @food_item.reload.tags

    @food_item.tags = %w[gluten_free unknown]

    assert_not @food_item.valid?
    assert @food_item.errors.of_kind?(:tags, :invalid)
  end

  test "requires nutrition data to be a JSON object when provided" do
    @food_item.nutritional_value = [ 12, 4 ]

    assert_not @food_item.valid?
    assert @food_item.errors.of_kind?(:nutritional_value, :invalid)
  end

  test "keeps saved nutrition fixed while other fields can change" do
    nutrition = { "per_100_g" => { "protein_g" => 12 } }
    @food_item.update!(nutritional_value: nutrition)
    @food_item.update!(regular_price_minor: 26_000)

    @food_item.reload.nutritional_value.fetch("per_100_g")["protein_g"] = 14

    assert_not @food_item.save
    assert @food_item.errors.of_kind?(:nutritional_value, :readonly)
    assert_equal nutrition, @food_item.reload.nutritional_value
    assert_equal 26_000, @food_item.regular_price_minor
  end

  test "database rejects a zero price when Rails validations are skipped" do
    attributes = @food_item.attributes.slice("restaurant_id", "category_id", "name", "dietary_type")

    error = assert_raises(ActiveRecord::StatementInvalid) do
      FoodItem.transaction(requires_new: true) do
        FoodItem.insert_all!([ attributes.merge("regular_price_minor" => 0) ])
      end
    end

    assert_kind_of PG::CheckViolation, error.cause
    assert_includes error.cause.message, "food_items_positive_regular_price"
  end
end
