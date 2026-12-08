# frozen_string_literal: true

class ConfirmationsController < ApplicationController
  def show
    user = User.confirm_by_token(params[:token])

    if user
      render json: { email: user.email }
    else
      render json: { errors: { token: [ "is invalid or has expired" ] } }, status: :unprocessable_entity
    end
  end
end
