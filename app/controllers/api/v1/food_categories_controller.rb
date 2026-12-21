class Api::V1::FoodCategoriesController < ApplicationController
   def index
  categories = FoodCategory.order(:name)
  render json: categories.as_json(only: %i[id name])
end
end
