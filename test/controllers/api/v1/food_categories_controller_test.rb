require "test_helper"

class Api::V1::FoodCategoriesControllerTest < ActionDispatch::IntegrationTest
  test "lists food categories by name" do
  get "/api/v1/food_categories"

  assert_response :ok

  categories = JSON.parse(response.body)
  assert_equal %w[Biryani Mandi], categories.map { |category| category.fetch("name") }
  assert_equal %w[id name], categories.first.keys.sort
end
end
