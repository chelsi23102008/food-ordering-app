class CreateOffers < ActiveRecord::Migration[8.1]
  def change
    create_table :offers do |t|
      t.text :name, null: false
      t.column :discount_percent, :smallint, null: false
      t.bigint :minimum_checkout_minor, null: false
      t.bigint :max_discount_minor, null: false
      t.boolean :active, null: false, default: true
      t.timestamps

      t.check_constraint "discount_percent BETWEEN 1 AND 100", name: "offers_discount_percent_range"
      t.check_constraint "minimum_checkout_minor >= 0", name: "offers_nonnegative_minimum_checkout"
      t.check_constraint "max_discount_minor > 0", name: "offers_positive_max_discount"
    end
  end
end
