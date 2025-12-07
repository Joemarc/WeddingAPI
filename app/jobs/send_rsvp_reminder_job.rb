# frozen_string_literal: true

class SendRsvpReminderJob < ApplicationJob
  queue_as :mailers

  def perform(site_id)
    site = Site.find_by(id: site_id)
    return unless site

    site.guests.pending.with_email.find_each do |guest|
      RsvpMailer.reminder(guest).deliver_later
    end
  end
end
