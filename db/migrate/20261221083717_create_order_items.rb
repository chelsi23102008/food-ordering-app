class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true, index: false
      t.references :food_item, null: false, foreign_key: true
      t.integer :quantity, null: false
      t.bigint :line_subtotal_minor, null: false
      t.timestamps

      t.index [ :order_id, :food_item_id ], unique: true
      t.check_constraint "quantity > 0", name: "order_items_positive_quantity"
      t.check_constraint "line_subtotal_minor > 0", name: "order_items_positive_line_subtotal"
    end
  end
end
