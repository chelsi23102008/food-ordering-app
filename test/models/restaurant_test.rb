require "test_helper"

class RestaurantTest < ActiveSupport::TestCase
  setup do
    @owner = User.create!(
      email: "restaurant-owner@example.test",
      auth_subject: "auth0|restaurant-owner-for-model-test",
      role: :restaurant_owner
    )
    @restaurant = Restaurant.new(
      owner: @owner,
      name: "Green Bowl",
      location: "Panaji",
      latitude: 15.4909,
      longitude: 73.8278
    )
  end

  test "associates a restaurant with its owner" do
    @restaurant.save!

    assert_equal @owner, @restaurant.reload.owner
    assert_includes @owner.restaurants, @restaurant
  end

  test "defaults to active and not pure veg" do
    assert @restaurant.active?
    assert_not @restaurant.is_pure_veg?
  end

  test "rejects a customer as an owner" do
    @restaurant.owner = users(:one)

    assert_not @restaurant.valid?
    assert @restaurant.errors.of_kind?(:owner, :not_restaurant_owner)
  end

  test "requires a name and location" do
    @restaurant.assign_attributes(name: " ", location: " ")

    assert_not @restaurant.valid?
    assert @restaurant.errors.of_kind?(:name, :blank)
    assert @restaurant.errors.of_kind?(:location, :blank)
  end

  test "rejects coordinates outside latitude and longitude ranges" do
    @restaurant.assign_attributes(latitude: 91, longitude: 181)

    assert_not @restaurant.valid?
    assert @restaurant.errors[:latitude].any?
    assert @restaurant.errors[:longitude].any?
  end
end
