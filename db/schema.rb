# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_21_083717) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  # Custom types defined in this database.
  # Note that some types may not work with other database engines. Be careful if changing database.
  create_enum "food_dietary_type", ["veg", "egg", "non_veg"]
  create_enum "food_tag", ["gluten_free", "dairy_free", "nut_free", "soy_free", "lactose_free", "contains_allergens", "sugar_free", "no_added_sugar", "low_fat", "fat_free", "trans_fat_free", "low_sodium", "unsalted", "no_preservatives", "no_artificial_colors_or_flavors", "clean_label"]
  create_enum "order_status", ["pending", "confirmed", "preparing", "out_for_delivery", "delivered", "cancelled"]
  create_enum "payment_method", ["upi", "card", "cod"]
  create_enum "payment_status", ["pending", "paid", "failed", "refunded"]
  create_enum "user_role", ["customer", "restaurant_owner", "admin"]

  create_table "food_categories", force: :cascade do |t|
    t.text "name", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index "lower(name)", name: "index_food_categories_on_lower_name", unique: true
  end

  create_table "food_items", force: :cascade do |t|
    t.bigint "restaurant_id", null: false
    t.bigint "category_id", null: false
    t.text "name", null: false
    t.text "description"
    t.enum "dietary_type", null: false, enum_type: "food_dietary_type"
    t.boolean "available", default: true, null: false
    t.bigint "regular_price_minor", null: false
    t.jsonb "nutritional_value"
    t.enum "tags", default: [], null: false, array: true, enum_type: "food_tag"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_food_items_on_category_id"
    t.index ["restaurant_id"], name: "index_food_items_on_restaurant_id"
    t.check_constraint "jsonb_typeof(nutritional_value) = 'object'::text", name: "food_items_nutrition_object"
    t.check_constraint "regular_price_minor > 0", name: "food_items_positive_regular_price"
  end

  create_table "offer_restaurants", force: :cascade do |t|
    t.bigint "restaurant_id", null: false
    t.bigint "offer_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["offer_id"], name: "index_offer_restaurants_on_offer_id"
    t.index ["restaurant_id", "offer_id"], name: "index_offer_restaurants_on_restaurant_id_and_offer_id", unique: true
  end

  create_table "offers", force: :cascade do |t|
    t.text "name", null: false
    t.integer "discount_percent", limit: 2, null: false
    t.bigint "minimum_checkout_minor", null: false
    t.bigint "max_discount_minor", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.check_constraint "discount_percent >= 1 AND discount_percent <= 100", name: "offers_discount_percent_range"
    t.check_constraint "max_discount_minor > 0", name: "offers_positive_max_discount"
    t.check_constraint "minimum_checkout_minor >= 0", name: "offers_nonnegative_minimum_checkout"
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "food_item_id", null: false
    t.integer "quantity", null: false
    t.bigint "line_subtotal_minor", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["food_item_id"], name: "index_order_items_on_food_item_id"
    t.index ["order_id", "food_item_id"], name: "index_order_items_on_order_id_and_food_item_id", unique: true
    t.check_constraint "line_subtotal_minor > 0", name: "order_items_positive_line_subtotal"
    t.check_constraint "quantity > 0", name: "order_items_positive_quantity"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "restaurant_id", null: false
    t.bigint "offer_restaurant_id"
    t.bigint "user_id", null: false
    t.text "order_number", null: false
    t.text "delivery_address_snapshot", null: false
    t.text "delivery_instructions"
    t.bigint "subtotal_minor", null: false
    t.bigint "discount_minor", default: 0, null: false
    t.bigint "total_minor", null: false
    t.enum "status", default: "pending", null: false, enum_type: "order_status"
    t.enum "payment_method", null: false, enum_type: "payment_method"
    t.enum "payment_status", default: "pending", null: false, enum_type: "payment_status"
    t.datetime "delivered_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["offer_restaurant_id"], name: "index_orders_on_offer_restaurant_id"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["restaurant_id"], name: "index_orders_on_restaurant_id"
    t.index ["user_id"], name: "index_orders_on_user_id"
    t.check_constraint "subtotal_minor > 0 AND discount_minor >= 0 AND total_minor >= 0", name: "orders_valid_amount_ranges"
    t.check_constraint "total_minor = (subtotal_minor - discount_minor)", name: "orders_balanced_amounts"
  end

  create_table "restaurants", force: :cascade do |t|
    t.bigint "owner_id", null: false
    t.text "name", null: false
    t.text "location", null: false
    t.decimal "latitude", precision: 9, scale: 6, null: false
    t.decimal "longitude", precision: 9, scale: 6, null: false
    t.boolean "is_pure_veg", default: false, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id"], name: "index_restaurants_on_owner_id"
  end

  create_table "users", force: :cascade do |t|
    t.text "email", null: false
    t.text "auth_subject", null: false
    t.text "display_name"
    t.enum "role", default: "customer", null: false, enum_type: "user_role"
    t.boolean "pure_veg_only", default: false, null: false
    t.text "delivery_address"
    t.text "contact_name"
    t.text "contact_phone"
    t.decimal "latitude", precision: 9, scale: 6
    t.decimal "longitude", precision: 9, scale: 6
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower(email)", name: "index_users_on_lower_email", unique: true
    t.index ["auth_subject"], name: "index_users_on_auth_subject", unique: true
  end

  add_foreign_key "food_items", "food_categories", column: "category_id"
  add_foreign_key "food_items", "restaurants"
  add_foreign_key "offer_restaurants", "offers"
  add_foreign_key "offer_restaurants", "restaurants"
  add_foreign_key "order_items", "food_items"
  add_foreign_key "order_items", "orders"
  add_foreign_key "orders", "offer_restaurants"
  add_foreign_key "orders", "restaurants"
  add_foreign_key "orders", "users"
  add_foreign_key "restaurants", "users", column: "owner_id"
end
