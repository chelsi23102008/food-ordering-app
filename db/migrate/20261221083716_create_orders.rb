class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_enum :order_status, %w[pending confirmed preparing out_for_delivery delivered cancelled]
    create_enum :payment_method, %w[upi card cod]
    create_enum :payment_status, %w[pending paid failed refunded]

    create_table :orders do |t|
      t.references :restaurant, null: false, foreign_key: true
      t.references :offer_restaurant, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :order_number, null: false
      t.text :delivery_address_snapshot, null: false
      t.text :delivery_instructions
      t.bigint :subtotal_minor, null: false
      t.bigint :discount_minor, null: false, default: 0
      t.bigint :total_minor, null: false
      t.enum :status, enum_type: :order_status, null: false, default: "pending"
      t.enum :payment_method, enum_type: :payment_method, null: false
      t.enum :payment_status, enum_type: :payment_status, null: false, default: "pending"
      t.timestamptz :delivered_at
      t.timestamps

      t.index :order_number, unique: true
      t.check_constraint "subtotal_minor > 0 AND discount_minor >= 0 AND total_minor >= 0",
                         name: "orders_valid_amount_ranges"
      t.check_constraint "total_minor = subtotal_minor - discount_minor",
                         name: "orders_balanced_amounts"
    end
  end
end
