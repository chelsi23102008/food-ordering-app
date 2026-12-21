class ConvertFoodCategoryTimestampsToTimestamptz < ActiveRecord::Migration[8.1]
  def up
  execute "SET LOCAL TIME ZONE 'UTC'"

  change_column :food_categories, :created_at, :timestamptz, precision: 6
  change_column :food_categories, :updated_at, :timestamptz, precision: 6
end

def down
  execute "SET LOCAL TIME ZONE 'UTC'"

  change_column :food_categories, :created_at, :timestamp, precision: 6
  change_column :food_categories, :updated_at, :timestamp, precision: 6
end
end
