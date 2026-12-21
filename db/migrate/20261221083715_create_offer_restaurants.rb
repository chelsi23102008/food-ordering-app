class CreateOfferRestaurants < ActiveRecord::Migration[8.1]
  def change
    create_table :offer_restaurants do |t|
      t.references :restaurant, null: false, foreign_key: true, index: false
      t.references :offer, null: false, foreign_key: true
      t.timestamps

      t.index [ :restaurant_id, :offer_id ], unique: true
    end
  end
end
