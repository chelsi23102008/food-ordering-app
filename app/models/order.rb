class Order < ApplicationRecord
  STATUS_TRANSITIONS = {
    "pending" => %w[confirmed cancelled],
    "confirmed" => %w[preparing cancelled],
    "preparing" => %w[out_for_delivery cancelled],
    "out_for_delivery" => %w[delivered]
  }.freeze

  PAYMENT_TRANSITIONS = {
    "pending" => %w[paid failed],
    "failed" => %w[pending paid],
    "paid" => %w[refunded]
  }.freeze

  belongs_to :restaurant, inverse_of: :orders
  belongs_to :user, inverse_of: :orders
  belongs_to :offer_restaurant, optional: true, inverse_of: :orders
  has_many :order_items, inverse_of: :order

  enum :status, {
    pending: "pending",
    confirmed: "confirmed",
    preparing: "preparing",
    out_for_delivery: "out_for_delivery",
    delivered: "delivered",
    cancelled: "cancelled"
  }, validate: true

  enum :payment_method, { upi: "upi", card: "card", cod: "cod" }, prefix: true, validate: true
  enum :payment_status, {
    pending: "pending",
    paid: "paid",
    failed: "failed",
    refunded: "refunded"
  }, prefix: true, validate: true

  attr_readonly :delivery_address_snapshot

  validates :order_number, :delivery_address_snapshot, presence: true
  validates :order_number, uniqueness: true, allow_blank: true
  validates :subtotal_minor, numericality: { only_integer: true, greater_than: 0 }
  validates :discount_minor, :total_minor, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: [ "pending" ], message: "must start as pending" }, on: :create
  validates :payment_status, inclusion: { in: [ "pending" ], message: "must start as pending" }, on: :create
  validate :amounts_balance
  validate :offer_belongs_to_restaurant
  validate :status_transition_is_valid, on: :update, if: :will_save_change_to_status?
  validate :payment_transition_is_valid, on: :update, if: :will_save_change_to_payment_status?
  validate :prepaid_order_is_paid_before_confirmation, on: :update, if: :will_save_change_to_status?

  private

  def amounts_balance
    return if subtotal_minor.nil? || discount_minor.nil? || total_minor == subtotal_minor - discount_minor

    errors.add(:total_minor, :incorrect, message: "must equal subtotal minus discount")
  end

  def offer_belongs_to_restaurant
    return if offer_restaurant.nil? || offer_restaurant.restaurant == restaurant

    errors.add(:offer_restaurant, :wrong_restaurant, message: "must belong to the order's restaurant")
  end

  def status_transition_is_valid
    return if STATUS_TRANSITIONS.fetch(status_in_database, []).include?(status)

    errors.add(:status, :invalid_transition, message: "cannot transition from #{status_in_database} to #{status}")
  end

  def payment_transition_is_valid
    return if PAYMENT_TRANSITIONS.fetch(payment_status_in_database, []).include?(payment_status)

    errors.add(:payment_status, :invalid_transition,
               message: "cannot transition from #{payment_status_in_database} to #{payment_status}")
  end

  def prepaid_order_is_paid_before_confirmation
    return unless confirmed? && !payment_method_cod? && !payment_status_paid?

    errors.add(:status, :unpaid, message: "cannot confirm a prepaid order before payment")
  end
end
