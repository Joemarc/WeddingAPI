# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAILER_SENDER", "noreply@example.com") }
  layout "mailer"
end
