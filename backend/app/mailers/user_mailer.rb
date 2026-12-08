# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def confirmation(user)
    @user = user

    mail to: user.email, subject: "Confirm your Campass email"
  end
end
