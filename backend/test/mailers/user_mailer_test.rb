# frozen_string_literal: true

require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  test "sends a confirmation link for the issued token" do
    user = User.create!(email: "student@u-tokyo.ac.jp", password: "password")
    user.issue_confirmation_token
    user.save!

    email = UserMailer.confirmation(user)

    assert_emails 1 do
      email.deliver_now
    end

    assert_equal [ "student@u-tokyo.ac.jp" ], email.to
    assert_equal "Confirm your Campass email", email.subject
    assert_includes email.text_part.body.decoded, confirmation_link(user)
    assert_includes email.html_part.body.decoded, confirmation_link(user)
  end

  private

  def confirmation_link(user)
    "http://example.com/confirmation?token=#{user.confirmation_token}"
  end
end
