require "test_helper"

class OfferRestaurantTest < ActiveSupport::TestCase
  test "rejects assigning the same offer to the same restaurant twice" do
    assignment = OfferRestaurant.new(restaurant: restaurants(:green_bowl), offer: offers(:lunch_deal))

    assert_not assignment.valid?
    assert assignment.errors.of_kind?(:offer_id, :taken)
  end

  test "database also rejects a duplicate assignment" do
    assignment = offer_restaurants(:green_bowl_lunch_deal)

    assert_raises ActiveRecord::RecordNotUnique do
      OfferRestaurant.transaction(requires_new: true) do
        OfferRestaurant.insert_all!([ { restaurant_id: assignment.restaurant_id, offer_id: assignment.offer_id } ])
      end
    end
  end
end
