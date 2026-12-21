class CreateUsers < ActiveRecord::Migration[8.1]
  def change
  create_enum :user_role, %w[customer restaurant_owner admin]

  create_table :users do |t|
    t.text :email, null: false
    t.text :auth_subject, null: false
    t.text :display_name
    t.enum :role, enum_type: :user_role, default: "customer", null: false
    t.boolean :pure_veg_only, default: false, null: false
    t.text :delivery_address
    t.text :contact_name
    t.text :contact_phone
    t.decimal :latitude, precision: 9, scale: 6
    t.decimal :longitude, precision: 9, scale: 6
    t.timestamps
  end

  add_index :users, "lower(email)", unique: true,
            name: "index_users_on_lower_email"
  add_index :users, :auth_subject, unique: true
end
end