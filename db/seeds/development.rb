# Development-only sample data. Demo subjects are local identities, not Auth0 login credentials.
usda_ingredients = {
  chickpeas: {
    name: "Cooked chickpeas", fdc_id: 173757, url: "https://www.ars.usda.gov/ARSUserFiles/80400525/Data/SR/SR28/reports/sr28fg16.pdf#page=263",
    energy_kcal: 164, protein_g: 8.86, fiber_g: 7.6
  },
  brown_rice: {
    name: "Cooked long-grain brown rice", fdc_id: 169704, url: "https://www.ars.usda.gov/ARSUserFiles/80400535/Data/SR/SR28/reports/sr28fg20.pdf#page=277",
    energy_kcal: 123, protein_g: 2.74, fiber_g: 1.6
  },
  hard_boiled_egg: {
    name: "Hard-boiled whole egg", fdc_id: 173424, url: "https://www.ars.usda.gov/ARSUserFiles/80400525/Data/SR/SR28/reports/sr28fg01.pdf#page=384",
    energy_kcal: 155, protein_g: 12.58, fiber_g: 0
  }
}

nutrition_per_100_g = lambda do |recipe|
  total_grams = recipe.values.sum.to_f
  amounts = %i[energy_kcal protein_g fiber_g].to_h do |nutrient|
    amount = recipe.sum do |ingredient, cooked_grams|
      usda_ingredients.fetch(ingredient).fetch(nutrient) * cooked_grams / total_grams
    end
    [ nutrient, amount.round(2) ]
  end

  {
    per_100_g: amounts,
    source: "USDA FoodData Central, SR Legacy",
    method: "Recipe estimate weighted by cooked ingredient weight",
    ingredients: recipe.map do |ingredient, cooked_grams|
      usda_ingredients.fetch(ingredient).slice(:name, :fdc_id, :url).merge(cooked_grams: cooked_grams)
    end
  }
end

ActiveRecord::Base.transaction do
  # Serialise concurrent runs of this seed until the transaction commits.
  ActiveRecord::Base.connection.execute("SELECT pg_advisory_xact_lock(hashtext('food_ordering_development_seed'))")

  categories = %w[Biryani Mandi Bowls Breakfast Sides Desserts].index_with do |name|
    FoodCategory.where("lower(name) = lower(?)", name).first_or_create!(name: name)
  end

  demo_users = {
    khushi: {
      display_name: "Khushi Rao", role: :customer, pure_veg_only: true, contact_name: "Khushi Rao",
      contact_phone: "+910000000001", delivery_address: "Demo Flat 12, Garden Lane, Campal, Panaji",
      latitude: 15.492300, longitude: 73.817800
    },
    arjun: {
      display_name: "Arjun Desai", role: :customer, contact_name: "Arjun Desai",
      contact_phone: "+910000000002", delivery_address: "Demo Flat 8, Market Lane, Fontainhas, Panaji",
      latitude: 15.496500, longitude: 73.832000
    },
    meera: {
      display_name: "Meera Naik", role: :customer, contact_name: "Meera Naik",
      contact_phone: "+910000000003", delivery_address: "Demo House 5, Hill Lane, Miramar, Panaji",
      latitude: 15.479700, longitude: 73.811700
    },
    ananya: { display_name: "Ananya Rao", role: :restaurant_owner },
    imran: { display_name: "Imran Shaikh", role: :restaurant_owner },
    platform_admin: { display_name: "Demo Platform Admin", role: :admin }
  }

  users = demo_users.to_h do |key, attributes|
    user = User.find_or_create_by!(auth_subject: "demo|#{key}") do |record|
      record.assign_attributes(attributes.merge(email: "#{key.to_s.tr('_', '-')}@food-ordering.example.test"))
    end
    [ key, user ]
  end

  restaurants = {
    green_bowl: { owner: :ananya, name: "Green Bowl Kitchen", location: "Campal, Panaji", latitude: 15.491800, longitude: 73.818500, is_pure_veg: true },
    konkan: { owner: :imran, name: "Konkan Table", location: "Fontainhas, Panaji", latitude: 15.495700, longitude: 73.831300, is_pure_veg: false },
    sunrise: { owner: :ananya, name: "Sunrise Tiffin House", location: "Miramar, Panaji", latitude: 15.480800, longitude: 73.812700, is_pure_veg: true }
  }.to_h do |key, attributes|
    owner = users.fetch(attributes.fetch(:owner))
    restaurant = owner.restaurants.find_or_create_by!(name: attributes.fetch(:name)) do |record|
      record.assign_attributes(attributes.except(:owner, :name))
    end
    [ key, restaurant ]
  end

  menus = {
    green_bowl: {
      paneer: { name: "Paneer Bowl", category: "Bowls", dietary_type: :veg, regular_price_minor: 25_050, tags: %w[contains_allergens] },
      veg_biryani: { name: "Vegetable Biryani", category: "Biryani", dietary_type: :veg, regular_price_minor: 21_900, tags: %w[no_added_sugar] },
      brownie: { name: "Ragi Brownie", category: "Desserts", dietary_type: :veg, regular_price_minor: 9_550, tags: %w[contains_allergens] },
      khichdi: { name: "Millet Khichdi", category: "Bowls", dietary_type: :veg, regular_price_minor: 17_900, available: false },
      chickpea_bowl: {
        name: "Chickpea and Brown Rice Bowl", category: "Bowls", dietary_type: :veg, regular_price_minor: 22_500,
        description: "Plain cooked chickpeas and brown rice, without added salt or dressing.",
        tags: %w[unsalted no_added_sugar no_preservatives],
        nutritional_value: nutrition_per_100_g.call(chickpeas: 60, brown_rice: 40)
      }
    },
    konkan: {
      chicken_mandi: { name: "Chicken Mandi", category: "Mandi", dietary_type: :non_veg, regular_price_minor: 38_900 },
      egg_bowl: {
        name: "Boiled Egg and Brown Rice Bowl", category: "Bowls", dietary_type: :egg, regular_price_minor: 22_950,
        description: "Plain cooked brown rice and sliced hard-boiled egg.",
        tags: %w[contains_allergens no_added_sugar],
        nutritional_value: nutrition_per_100_g.call(hard_boiled_egg: 40, brown_rice: 60)
      },
      sol_kadhi: { name: "Sol Kadhi", category: "Sides", dietary_type: :veg, regular_price_minor: 8_500, tags: %w[no_added_sugar] },
      payasam: { name: "Dry Fruit Payasam", category: "Desserts", dietary_type: :veg, regular_price_minor: 10_900, tags: %w[contains_allergens] }
    },
    sunrise: {
      idli: { name: "Ragi Idli", category: "Breakfast", dietary_type: :veg, regular_price_minor: 12_500, tags: %w[no_added_sugar] },
      dosa: { name: "Masala Dosa", category: "Breakfast", dietary_type: :veg, regular_price_minor: 14_950 },
      lemon_rice: { name: "Lemon Rice Bowl", category: "Bowls", dietary_type: :veg, regular_price_minor: 16_900, tags: %w[contains_allergens] },
      chutney: { name: "Coconut Chutney", category: "Sides", dietary_type: :veg, regular_price_minor: 3_900 }
    }
  }

  dishes = {}
  menus.each do |restaurant_key, menu|
    menu.each do |dish_key, attributes|
      dishes[dish_key] = restaurants.fetch(restaurant_key).food_items.find_or_create_by!(name: attributes.fetch(:name)) do |record|
        record.assign_attributes(attributes.except(:name, :category))
        record.category = categories.fetch(attributes.fetch(:category))
      end
    end
  end

  offers = {
    lunch: { name: "Demo Lunch 20% Off", discount_percent: 20, minimum_checkout_minor: 29_900, max_discount_minor: 10_000 },
    breakfast: { name: "Demo Breakfast 15% Off", discount_percent: 15, minimum_checkout_minor: 19_900, max_discount_minor: 7_500 },
    weekend: { name: "Demo Weekend 10% Off", discount_percent: 10, minimum_checkout_minor: 39_900, max_discount_minor: 8_000, active: false }
  }.to_h do |key, attributes|
    offer = Offer.find_or_create_by!(name: attributes.fetch(:name)) { |record| record.assign_attributes(attributes.except(:name)) }
    [ key, offer ]
  end

  assignments = [ [ :green_bowl, :lunch ], [ :konkan, :lunch ], [ :sunrise, :breakfast ], [ :konkan, :weekend ] ].index_with do |(restaurant_key, offer_key)|
    restaurants.fetch(restaurant_key).offer_restaurants.find_or_create_by!(offer: offers.fetch(offer_key))
  end

  demo_orders = {
    "DEMO-1001" => { customer: :khushi, restaurant: :green_bowl, items: { paneer: 2, brownie: 1 }, offer: :lunch, payment: :upi, payment_status: :paid, status: :delivered, age: 2.days },
    "DEMO-1002" => { customer: :arjun, restaurant: :konkan, items: { chicken_mandi: 1, sol_kadhi: 1 }, offer: :lunch, payment: :card, payment_status: :paid, status: :delivered, age: 1.day },
    "DEMO-1003" => { customer: :meera, restaurant: :sunrise, items: { idli: 1, chutney: 1 }, payment: :cod, payment_status: :pending, status: :pending, age: 4.minutes },
    "DEMO-1004" => { customer: :khushi, restaurant: :sunrise, items: { idli: 2, chutney: 1 }, offer: :breakfast, payment: :card, payment_status: :paid, status: :confirmed, age: 8.minutes },
    "DEMO-1005" => { customer: :meera, restaurant: :green_bowl, items: { veg_biryani: 2 }, offer: :lunch, payment: :upi, payment_status: :paid, status: :preparing, age: 16.minutes },
    "DEMO-1006" => { customer: :arjun, restaurant: :konkan, items: { egg_bowl: 1, sol_kadhi: 1 }, payment: :cod, payment_status: :pending, status: :out_for_delivery, age: 30.minutes },
    "DEMO-1007" => { customer: :khushi, restaurant: :green_bowl, items: { paneer: 1 }, payment: :upi, payment_status: :refunded, status: :cancelled, age: 3.hours },
    "DEMO-1008" => { customer: :arjun, restaurant: :konkan, items: { chicken_mandi: 1, egg_bowl: 1 }, payment: :upi, payment_status: :failed, status: :pending, age: 7.minutes }
  }

  fulfillment_milestones = { confirmed: 3, preparing: 10, out_for_delivery: 22, delivered: 38 }
  fulfillment_statuses = fulfillment_milestones.keys

  demo_orders.each do |number, data|
    next if Order.exists?(order_number: number)

    customer = users.fetch(data.fetch(:customer))
    restaurant_key = data.fetch(:restaurant)
    offer_key = data[:offer]
    assignment = offer_key && assignments.fetch([ restaurant_key, offer_key ])
    lines = data.fetch(:items).map do |dish_key, quantity|
      dish = dishes.fetch(dish_key)
      { food_item: dish, quantity: quantity, line_subtotal_minor: dish.regular_price_minor * quantity }
    end
    subtotal = lines.sum { |line| line.fetch(:line_subtotal_minor) }
    offer = assignment&.offer
    discount = 0
    if offer
      raise "Ineligible demo offer on #{number}" unless offer.active? && subtotal >= offer.minimum_checkout_minor

      discount = [ subtotal * offer.discount_percent / 100, offer.max_discount_minor ].min
    end

    placed_at = Time.current - data.fetch(:age)
    order = customer.orders.create!(
      restaurant: restaurants.fetch(restaurant_key), offer_restaurant: assignment, order_number: number,
      delivery_address_snapshot: customer.delivery_address, delivery_instructions: "Ring the doorbell once",
      payment_method: data.fetch(:payment), subtotal_minor: subtotal, discount_minor: discount,
      total_minor: subtotal - discount, created_at: placed_at, updated_at: placed_at
    )
    lines.each { |line| order.order_items.create!(line.merge(created_at: placed_at, updated_at: placed_at)) }

    payment_status = data.fetch(:payment_status)
    order.update!(payment_status: :paid, updated_at: placed_at + 1.minute) if %i[paid refunded].include?(payment_status)
    order.update!(payment_status: :failed, updated_at: placed_at + 1.minute) if payment_status == :failed

    target_status = data.fetch(:status)
    if target_status == :cancelled
      order.update!(status: :cancelled, payment_status: payment_status, updated_at: placed_at + 5.minutes)
    elsif target_status != :pending
      steps = fulfillment_statuses.take(fulfillment_statuses.index(target_status) + 1)
      steps.each do |status|
        occurred_at = placed_at + fulfillment_milestones.fetch(status).minutes
        changes = { status: status, updated_at: occurred_at }
        changes[:delivered_at] = occurred_at if status == :delivered
        order.update!(changes)
      end
    end
  end
end
