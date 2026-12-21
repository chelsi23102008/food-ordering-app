class User < ApplicationRecord
  has_many :restaurants, foreign_key: :owner_id, inverse_of: :owner
  has_many :orders, inverse_of: :user

    enum :role, {
  customer: "customer",
  restaurant_owner: "restaurant_owner",
  admin: "admin"
}
validates :email, :auth_subject, presence: true
validates :email, uniqueness: { case_sensitive: false }, allow_blank: true
validates :auth_subject, uniqueness: true, allow_blank: true
end
