# frozen_string_literal: true

require "csv"

class GuestExportService
  HEADERS = %w[
    first_name last_name email phone group
    rsvp_status rsvp_at dietary_requirements notes
    plus_one_allowed plus_one_name table_number
  ].freeze

  def initialize(site)
    @site = site
  end

  def to_csv
    CSV.generate(headers: true) do |csv|
      csv << HEADERS

      @site.guests.includes(:guest_group).alphabetical.each do |guest|
        csv << guest_row(guest)
      end
    end
  end

  private

  def guest_row(guest)
    [
      guest.first_name,
      guest.last_name,
      guest.email,
      guest.phone,
      guest.guest_group&.name,
      guest.rsvp_status,
      guest.rsvp_at&.iso8601,
      guest.dietary_requirements,
      guest.notes,
      guest.plus_one_allowed,
      guest.plus_one_name,
      guest.table_number
    ]
  end
end
