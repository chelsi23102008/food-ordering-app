class OfferRestaurant < ApplicationRecord
  belongs_to :restaurant, inverse_of: :offer_restaurants
  belongs_to :offer, inverse_of: :offer_restaurants
  has_many :orders, inverse_of: :offer_restaurant

  validates :offer_id, uniqueness: { scope: :restaurant_id }
end
