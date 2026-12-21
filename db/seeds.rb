if Rails.env.development?
  load File.join(__dir__, "seeds/development.rb")
else
  %w[Mandi Biryani].each do |name|
    FoodCategory.find_or_create_by!(name: name)
  end
end
