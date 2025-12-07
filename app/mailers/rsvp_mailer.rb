# frozen_string_literal: true

class RsvpMailer < ApplicationMailer
  def rsvp_received(guest)
    @guest = guest
    @site = guest.site

    return unless @guest.email.present?

    mail(
      to: @guest.email,
      subject: "RSVP Confirmation - #{@site.couple_names}"
    )
  end

  def notify_couple(guest)
    @guest = guest
    @site = guest.site
    @user = @site.user

    mail(
      to: @user.email,
      subject: "New RSVP from #{@guest.full_name}"
    )
  end

  def reminder(guest)
    @guest = guest
    @site = guest.site

    return unless @guest.email.present?

    mail(
      to: @guest.email,
      subject: "RSVP Reminder - #{@site.couple_names}"
    )
  end
end
