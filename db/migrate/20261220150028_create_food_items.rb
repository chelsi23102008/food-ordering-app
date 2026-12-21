class CreateFoodItems < ActiveRecord::Migration[8.1]
  def change
    create_enum :food_dietary_type, %w[veg egg non_veg]
    create_enum :food_tag, %w[
      gluten_free dairy_free nut_free soy_free lactose_free contains_allergens
      sugar_free no_added_sugar low_fat fat_free trans_fat_free low_sodium unsalted
      no_preservatives no_artificial_colors_or_flavors clean_label
    ]

    create_table :food_items do |t|
      t.references :restaurant, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: { to_table: :food_categories }
      t.text :name, null: false
      t.text :description
      t.enum :dietary_type, enum_type: :food_dietary_type, null: false
      t.boolean :available, null: false, default: true
      t.bigint :regular_price_minor, null: false
      t.jsonb :nutritional_value
      t.enum :tags, enum_type: :food_tag, array: true, null: false, default: []
      t.timestamps

      t.check_constraint "regular_price_minor > 0", name: "food_items_positive_regular_price"
      t.check_constraint "jsonb_typeof(nutritional_value) = 'object'", name: "food_items_nutrition_object"
    end
  end
end
