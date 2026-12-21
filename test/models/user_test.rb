require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "rejects the same email with different capitalization" do
  existing_user = User.create!(
    email: "khushi@example.test",
    auth_subject: "google-oauth2|khushi-original"
  )

  duplicate = User.new(
    email: existing_user.email.upcase,
    auth_subject: "auth0|khushi-duplicate"
  )

  assert_not duplicate.valid?
  assert duplicate.errors.of_kind?(:email, :taken)
end
test "rejects a duplicate auth subject even when the email is different" do
  existing_user = users(:one)

  duplicate = User.new(
    email: "another-user@example.test",
    auth_subject: existing_user.auth_subject
  )

  assert_not duplicate.valid?
  assert duplicate.errors.of_kind?(:auth_subject, :taken)
end
test "requires an email and an auth subject" do
  user = User.new(email: " ", auth_subject: " ")

  assert_not user.valid?
  assert user.errors.of_kind?(:email, :blank)
  assert user.errors.of_kind?(:auth_subject, :blank)
end

test "defaults to the customer role" do
  assert User.new.customer?
end
end
