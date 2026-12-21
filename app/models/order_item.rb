class OrderItem < ApplicationRecord
  belongs_to :order, inverse_of: :order_items
  belongs_to :food_item, inverse_of: :order_items

  attr_readonly :order_id, :food_item_id, :quantity, :line_subtotal_minor

  validates :quantity, :line_subtotal_minor, numericality: { only_integer: true, greater_than: 0 }
  validates :food_item_id, uniqueness: { scope: :order_id }
  validate :food_item_belongs_to_order_restaurant
  validate :food_item_is_available, on: :create

  private

  def food_item_belongs_to_order_restaurant
    return if order.nil? || food_item.nil? || food_item.restaurant == order.restaurant

    errors.add(:food_item, :wrong_restaurant, message: "must belong to the order's restaurant")
  end

  def food_item_is_available
    return if food_item.nil? || food_item.available?

    errors.add(:food_item, :unavailable, message: "must be available to order")
  end
end
