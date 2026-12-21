class FoodCategory < ApplicationRecord
  has_many :food_items, foreign_key: :category_id, inverse_of: :category

  validates :name, presence: true
  validates :name, uniqueness: { case_sensitive: false }
end
