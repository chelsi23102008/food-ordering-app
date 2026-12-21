require "test_helper"

class OfferTest < ActiveSupport::TestCase
  test "defaults to active and can be shared by restaurants" do
    offer = offers(:lunch_deal)
    offer.restaurants << restaurants(:spice_kitchen)

    assert offer.active?
    assert_includes offer.restaurants, restaurants(:green_bowl)
    assert_includes offer.restaurants, restaurants(:spice_kitchen)
  end

  test "rejects a blank name and invalid discount terms" do
    offer = Offer.new(name: " ", discount_percent: 101, minimum_checkout_minor: -1, max_discount_minor: 0)

    assert_not offer.valid?
    assert offer.errors.of_kind?(:name, :blank)
    assert offer.errors[:discount_percent].any?
    assert offer.errors[:minimum_checkout_minor].any?
    assert offer.errors[:max_discount_minor].any?
  end

  test "accepts a zero checkout minimum" do
    offer = Offer.new(name: "Small discount", discount_percent: 1, minimum_checkout_minor: 0, max_discount_minor: 100)

    assert offer.valid?
  end
end
