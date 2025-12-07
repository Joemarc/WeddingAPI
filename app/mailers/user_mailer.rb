# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def payment_confirmed(site)
    @site = site
    @user = site.user

    mail(
      to: @user.email,
      subject: "Payment confirmed - #{@site.couple_names}"
    )
  end

  def welcome(user)
    @user = user

    mail(
      to: @user.email,
      subject: "Welcome to Wedding SaaS!"
    )
  end
end
