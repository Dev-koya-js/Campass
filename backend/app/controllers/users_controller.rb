# frozen_string_literal: true

class UsersController < ApplicationController
  def create
    user = User.new(user_params)
    user.issue_confirmation_token
    user.valid?
    user.errors.add(:password_confirmation, :blank) if user.password_confirmation.blank?

    if user.errors.empty? && user.save
      UserMailer.confirmation(user).deliver_now
      render json: { email: user.email }, status: :created
    else
      render json: { errors: user.errors.messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
