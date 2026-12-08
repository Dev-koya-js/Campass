# frozen_string_literal: true

require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  include ActiveSupport::Testing::TimeHelpers

  test "returns a token for a confirmed user and accepts it on me" do
    user = confirmed_user

    post session_path, params: {
      session: { email: " Student@U-Tokyo.ac.jp ", password: "password" }
    }, as: :json

    assert_response :success
    assert_equal user.email, response.parsed_body["email"]
    token = response.parsed_body["token"]
    assert token.present?

    get me_path, headers: { "Authorization" => "Bearer #{token}" }

    assert_response :success
    assert_equal user.email, response.parsed_body["email"]
  end

  test "returns the same error for an unknown email and a wrong password" do
    confirmed_user

    post session_path, params: {
      session: { email: "student@u-tokyo.ac.jp", password: "wrong" }
    }, as: :json
    wrong_password = response.parsed_body

    assert_response :unauthorized

    post session_path, params: {
      session: { email: "missing@u-tokyo.ac.jp", password: "password" }
    }, as: :json

    assert_response :unauthorized
    assert_equal wrong_password, response.parsed_body
    assert_equal [ "is invalid" ], response.parsed_body.dig("errors", "session")
  end

  test "rejects an unconfirmed user" do
    User.create!(email: "student@u-tokyo.ac.jp", password: "password")

    post session_path, params: {
      session: { email: "student@u-tokyo.ac.jp", password: "password" }
    }, as: :json

    assert_response :forbidden
    assert_equal [ "must be confirmed" ], response.parsed_body.dig("errors", "email")
    assert_nil response.parsed_body["token"]
  end

  test "rejects an expired token and a token from before a password change" do
    user = confirmed_user
    token = user.generate_token_for(:login)

    travel User::LOGIN_PERIOD + 1.second do
      get me_path, headers: { "Authorization" => "Bearer #{token}" }
    end

    assert_response :unauthorized

    user.update!(password: "new-password")
    get me_path, headers: { "Authorization" => "Bearer #{token}" }

    assert_response :unauthorized
    assert_equal [ "is invalid or has expired" ], response.parsed_body.dig("errors", "token")
  end

  test "rejects a missing token" do
    get me_path

    assert_response :unauthorized
  end

  private

  def confirmed_user
    User.create!(email: "student@u-tokyo.ac.jp", password: "password", confirmed_at: Time.current)
  end
end