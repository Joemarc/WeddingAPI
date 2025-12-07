# frozen_string_literal: true

class EventSerializer < ActiveModel::Serializer
  attributes :id, :name, :starts_at, :ends_at, :description,
             :dress_code, :position, :duration_in_hours

  belongs_to :location, serializer: LocationSerializer

  def starts_at
    object.starts_at&.iso8601
  end

  def ends_at
    object.ends_at&.iso8601
  end

  def duration_in_hours
    object.duration_in_hours
  end
end
