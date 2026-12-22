# frozen_string_literal: true

require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "registers a university address and sends a confirmation link" do
    assert_difference -> { User.count }, 1 do
      assert_emails 1 do
        post users_path, params: {
          user: {
            email: " Student@g.ecc.u-tokyo.ac.jp ",
            password: "password",
            password_confirmation: "password"
          }
        }, as: :json
      end
    end

    assert_response :created

    user = User.find_by!(email: "student@g.ecc.u-tokyo.ac.jp")
    assert_equal "u-tokyo.ac.jp", user.university_domain
    assert_nil user.confirmed_at
    assert user.confirmation_token.present?

    assert_equal user.email, response.parsed_body["email"]
    assert_not_includes response.body, user.confirmation_token

    mail = ActionMailer::Base.deliveries.last
    assert_equal [ user.email ], mail.to
    assert_includes mail.text_part.body.decoded, "http://example.com/confirmation?token=#{user.confirmation_token}"
  end

  test "rejects an address outside accepted university domains" do
    assert_no_difference -> { User.count } do
      assert_no_emails do
        post users_path, params: {
          user: {
            email: "student@gmail.com",
            password: "password",
            password_confirmation: "password"
          }
        }, as: :json
      end
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body.dig("errors", "email"), "must be a university email address"
  end

  test "rejects a registration when the password confirmation does not match" do
    assert_no_difference -> { User.count } do
      assert_no_emails do
        post users_path, params: {
          user: {
            email: "student@g.ecc.u-tokyo.ac.jp",
            password: "password",
            password_confirmation: "different"
          }
        }, as: :json
      end
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body.dig("errors", "password_confirmation"), "doesn't match Password"
  end

  test "rejects a registration when the password confirmation is missing" do
    assert_no_difference -> { User.count } do
      post users_path, params: {
        user: { email: "student@g.ecc.u-tokyo.ac.jp", password: "password" }
      }, as: :json
    end

    assert_response :unprocessable_entity
    assert_includes response.parsed_body.dig("errors", "password_confirmation"), "can't be blank"
  end
end
