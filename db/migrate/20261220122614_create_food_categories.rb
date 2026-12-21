class CreateFoodCategories < ActiveRecord::Migration[8.1]
  def change
  create_table :food_categories do |t|
    t.text :name, null: false
    t.timestamps
  end

  add_index :food_categories, "lower(name)", unique: true,
            name: "index_food_categories_on_lower_name"
end
end
