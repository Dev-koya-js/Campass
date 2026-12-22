# frozen_string_literal: true

class ListingsController < ApplicationController
  before_action :require_login

  def index
    listings = Listing.joins(:user)
      .where(users: { university_domain: current_user.university_domain })
      .order(created_at: :desc)

    render json: listings.map { |listing| listing_json(listing) }
  end

  def create
    listing = current_user.listings.new(listing_params)

    if listing.save
      render json: listing_json(listing), status: :created
    else
      render json: { errors: listing.errors.messages }, status: :unprocessable_entity
    end
  end

  private

  def require_login
    return if current_user

    render json: { errors: { token: [ "is invalid or has expired" ] } }, status: :unauthorized
  end

  def listing_params
    params.require(:listing).permit(:title, :course_name, :condition, :compensation, :price_yen, :compensation_note, :note)
  end

  def listing_json(listing)
    {
      id: listing.id,
      title: listing.title,
      course_name: listing.course_name,
      condition: listing.condition,
      compensation: listing.compensation,
      compensation_note: listing.compensation_note,
      note: listing.note,
      price_yen: listing.price_yen
    }
  end
end
