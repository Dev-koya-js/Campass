# frozen_string_literal: true

class SessionsController < ApplicationController
  def create
    user = User.authenticate_by_email(session_params[:email], session_params[:password])

    if user.nil?
      render json: { errors: { session: [ "is invalid" ] } }, status: :unauthorized
    elsif !user.confirmed?
      render json: { errors: { email: [ "must be confirmed" ] } }, status: :forbidden
    else
      render json: { email: user.email, token: user.generate_token_for(:login) }
    end
  end

  def show
    user = current_user

    if user
      render json: { email: user.email }
    else
      render json: { errors: { token: [ "is invalid or has expired" ] } }, status: :unauthorized
    end
  end

  private

  def session_params
    params.require(:session).permit(:email, :password)
  end
end
