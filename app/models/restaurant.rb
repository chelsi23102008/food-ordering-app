class Restaurant < ApplicationRecord
  belongs_to :owner, class_name: "User", inverse_of: :restaurants
  has_many :food_items, inverse_of: :restaurant
  has_many :offer_restaurants, inverse_of: :restaurant
  has_many :offers, through: :offer_restaurants
  has_many :orders, inverse_of: :restaurant

  validates :name, :location, presence: true
  validates :latitude, numericality: { in: -90..90 }
  validates :longitude, numericality: { in: -180..180 }
  validate :owner_has_restaurant_owner_role

  private

  def owner_has_restaurant_owner_role
    return if owner.nil? || owner.restaurant_owner?

    errors.add(:owner, :not_restaurant_owner, message: "must have the restaurant owner role")
  end
end
