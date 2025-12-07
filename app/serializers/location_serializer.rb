# frozen_string_literal: true

class LocationSerializer < ActiveModel::Serializer
  attributes :id, :name, :location_type, :address, :city, :postal_code,
             :country, :lat, :lng, :place_id, :description, :image_url,
             :full_address

  def full_address
    object.full_address
  end
end
