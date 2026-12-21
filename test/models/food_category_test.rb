require "test_helper"

class FoodCategoryTest < ActiveSupport::TestCase
  test "rejects a category name made only of spaces" do
  category = FoodCategory.new(name: " ")

  assert_not category.valid?
  assert category.errors.of_kind?(:name, :blank)
end
  test "rejects a duplicate name with different capitalization" do
  FoodCategory.create!(name: "Desserts")
  duplicate = FoodCategory.new(name: "desserts")

  assert_not duplicate.valid?
  assert duplicate.errors.of_kind?(:name, :taken)
end
end
