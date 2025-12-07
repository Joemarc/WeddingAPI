# frozen_string_literal: true

class GuestSerializer < ActiveModel::Serializer
  attributes :id, :first_name, :last_name, :full_name, :email, :phone,
             :rsvp_status, :rsvp_at, :dietary_requirements, :notes,
             :plus_one_allowed, :plus_one_name, :table_number,
             :total_guests, :group_name, :site_id, :site_info

  def full_name
    object.full_name
  end

  def rsvp_at
    object.rsvp_at&.iso8601
  end

  def total_guests
    object.total_guests
  end

  def group_name
    object.guest_group&.name
  end

  def site_info
    {
      id: object.site.id,
      slug: object.site.slug,
      couple_names: object.site.couple_names,
      wedding_date: object.site.wedding_date
    }
  end
end
