# frozen_string_literal: true

require "test_helper"

class UserTest < ActiveSupport::TestCase
  include ActiveSupport::Testing::TimeHelpers
  test "stores a lowercased address and the organizational domain" do
    user = User.create!(email: " Student@g.ecc.u-tokyo.ac.jp ", password: "password")

    assert_equal "student@g.ecc.u-tokyo.ac.jp", user.email
    assert_equal "u-tokyo.ac.jp", user.university_domain
    assert_nil user.confirmed_at
  end

  test "uses the email domain when the address is already the organizational domain" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")

    assert_equal "u-tokyo.ac.jp", user.university_domain
  end

  test "maps confirmed non-ac.jp student addresses to the exception domain" do
    {
      "student@aoyama.jp" => "aoyama.jp",
      "student@chiba-u.jp" => "chiba-u.jp",
      "student@jindai.jp" => "jindai.jp",
      "student@keio.jp" => "keio.jp",
      "student@senshu-u.jp" => "senshu-u.jp",
      "student@toyo.jp" => "toyo.jp",
      "student@fuji.waseda.jp" => "waseda.jp",
      "student@ynu.jp" => "ynu.jp"
    }.each do |email, domain|
      user = User.create!(email: email, password: "password")

      assert_equal domain, user.university_domain, email
    end
  end

  test "keeps an ac.jp address separate from the same university's exception domain" do
    user = User.create!(email: "student@aoyama.ac.jp", password: "password")

    assert_equal "aoyama.ac.jp", user.university_domain
  end

  test "rejects a domain that only resembles an exception" do
    user = User.new(email: "student@not-toyo.jp", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:email], "must be a university email address"
  end

  test "derives the university from the email when a domain is supplied directly" do
    user = User.create!(
      email: "student@u-tokyo.ac.jp",
      password: "password",
      university_domain: "waseda.jp"
    )

    assert_equal "u-tokyo.ac.jp", user.university_domain
  end

  test "rejects an address outside accepted university domains" do
    user = User.new(email: "student@gmail.com", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:email], "must be a university email address"
  end

  test "rejects an address that has no organization under ac.jp" do
    user = User.new(email: "student@ac.jp", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:email], "must be a university email address"
  end

  test "rejects a duplicate address regardless of case" do
    User.create!(email: "student@u-tokyo.ac.jp", password: "password")
    duplicate = User.new(email: "STUDENT@u-tokyo.ac.jp", password: "password")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "requires a password" do
    user = User.new(email: "student@u-tokyo.ac.jp")

    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "issues a confirmation token and the time it was sent" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")
    user.issue_confirmation_token
    user.save!

    assert user.confirmation_token.present?
    assert_in_delta Time.current, user.confirmation_sent_at, 1
    assert_nil user.confirmed_at
  end

  test "confirms a matching token within 24 hours and clears it" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")
    user.issue_confirmation_token
    user.save!
    token = user.confirmation_token

    travel_to user.confirmation_sent_at + User::CONFIRMATION_PERIOD - 1.second do
      confirmed = User.confirm_by_token(token)

      assert_equal user, confirmed
      assert_not_nil confirmed.confirmed_at
      assert_nil confirmed.confirmation_token
    end

    assert_nil User.confirm_by_token(token)
  end

  test "rejects a token once 24 hours have passed" do
    sent_at = Time.current.change(usec: 0)
    user = nil
    token = nil

    travel_to sent_at do
      user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")
      user.issue_confirmation_token
      user.save!
      token = user.confirmation_token
    end

    travel_to sent_at + User::CONFIRMATION_PERIOD do
      assert_nil User.confirm_by_token(token)
    end

    assert_nil user.reload.confirmed_at
    assert_equal token, user.confirmation_token
  end

  test "rejects a blank or unknown confirmation token" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")
    user.issue_confirmation_token
    user.save!

    assert_nil User.confirm_by_token(nil)
    assert_nil User.confirm_by_token("")
    assert_nil User.confirm_by_token("not-the-token")
    assert_nil user.reload.confirmed_at
  end

  test "authenticates a password against the normalized email" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password", confirmed_at: Time.current)

    assert_equal user, User.authenticate_by_email(" Student@U-Tokyo.ac.jp ", "password")
    assert_nil User.authenticate_by_email("student@u-tokyo.ac.jp", "wrong")
    assert_nil User.authenticate_by_email("missing@u-tokyo.ac.jp", "password")
  end

  test "password match still finds an unconfirmed user" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")

    found = User.authenticate_by_email("student@u-tokyo.ac.jp", "password")

    assert_equal user, found
    assert_not found.confirmed?
  end

  test "resolves a login token within 7 days" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password", confirmed_at: Time.current)
    token = user.generate_token_for(:login)

    travel User::LOGIN_PERIOD - 1.second do
      assert_equal user, User.find_by_token_for(:login, token)
    end
  end

  test "rejects a login token once 7 days have passed" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password", confirmed_at: Time.current)
    token = user.generate_token_for(:login)

    travel User::LOGIN_PERIOD + 1.second do
      assert_nil User.find_by_token_for(:login, token)
    end
  end

  test "rejects a login token after the password changes" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password", confirmed_at: Time.current)
    token = user.generate_token_for(:login)

    user.update!(password: "new-password")

    assert_nil User.find_by_token_for(:login, token)
    assert_equal user, User.find_by_token_for(:login, user.generate_token_for(:login))
  end
end
