# frozen_string_literal: true

class RsvpNotificationService
  def initialize(guest)
    @guest = guest
    @site = guest.site
  end

  def notify
    RsvpMailer.rsvp_received(@guest).deliver_later
    RsvpMailer.notify_couple(@guest).deliver_later
  end
end
