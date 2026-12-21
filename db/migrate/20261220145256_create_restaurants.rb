class CreateRestaurants < ActiveRecord::Migration[8.1]
  def change
    create_table :restaurants do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.text :name, null: false
      t.text :location, null: false
      t.decimal :latitude, precision: 9, scale: 6, null: false
      t.decimal :longitude, precision: 9, scale: 6, null: false
      t.boolean :is_pure_veg, null: false, default: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end
  end
end
