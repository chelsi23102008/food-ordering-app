class Offer < ApplicationRecord
  has_many :offer_restaurants, inverse_of: :offer
  has_many :restaurants, through: :offer_restaurants

  validates :name, presence: true
  validates :discount_percent, numericality: { only_integer: true, in: 1..100 }
  validates :minimum_checkout_minor, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :max_discount_minor, numericality: { only_integer: true, greater_than: 0 }
end
