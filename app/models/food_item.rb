class FoodItem < ApplicationRecord
  TAGS = %w[
    gluten_free dairy_free nut_free soy_free lactose_free contains_allergens
    sugar_free no_added_sugar low_fat fat_free trans_fat_free low_sodium unsalted
    no_preservatives no_artificial_colors_or_flavors clean_label
  ].freeze

  belongs_to :restaurant, inverse_of: :food_items
  belongs_to :category, class_name: "FoodCategory", inverse_of: :food_items
  has_many :order_items, inverse_of: :food_item

  enum :dietary_type, {
    veg: "veg",
    egg: "egg",
    non_veg: "non_veg"
  }, validate: true

  validates :name, presence: true
  validates :regular_price_minor, numericality: { only_integer: true, greater_than: 0 }
  validate :tags_are_supported
  validate :nutritional_value_is_an_object
  validate :nutritional_value_is_fixed, on: :update

  private

  def tags_are_supported
    return if tags.is_a?(Array) && (tags - TAGS).empty?

    errors.add(:tags, :invalid, message: "must contain only supported food tags")
  end

  def nutritional_value_is_an_object
    return if nutritional_value.nil? || nutritional_value.is_a?(Hash)

    errors.add(:nutritional_value, :invalid, message: "must be a JSON object")
  end

  def nutritional_value_is_fixed
    return unless will_save_change_to_nutritional_value?

    errors.add(:nutritional_value, :readonly, message: "cannot change after the food item is created")
  end
end
