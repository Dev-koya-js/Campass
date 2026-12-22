# frozen_string_literal: true

require "test_helper"

class ConfirmationsControllerTest < ActionDispatch::IntegrationTest
  include ActiveSupport::Testing::TimeHelpers

  test "confirms a user from the token in the link" do
    user = registered_user
    token = user.confirmation_token

    get confirmation_path(token: token)

    assert_response :success
    assert_equal user.email, response.parsed_body["email"]
    user.reload
    assert_not_nil user.confirmed_at
    assert_nil user.confirmation_token

    get confirmation_path(token: token)

    assert_response :unprocessable_entity
    assert_includes response.parsed_body.dig("errors", "token"), "is invalid or has expired"
  end

  test "rejects an expired confirmation link" do
    sent_at = Time.current.change(usec: 0)
    user = nil

    travel_to sent_at do
      user = registered_user
    end

    travel_to sent_at + User::CONFIRMATION_PERIOD do
      get confirmation_path(token: user.confirmation_token)
    end

    assert_response :unprocessable_entity
    assert_nil user.reload.confirmed_at
  end

  private

  def registered_user
    post users_path, params: {
      user: { email: "student@keio.jp", password: "password", password_confirmation: "password" }
    }, as: :json

    User.find_by!(email: "student@keio.jp")
  end
end
