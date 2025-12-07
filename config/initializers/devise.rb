# frozen_string_literal: true

Devise.setup do |config|
  # ==> Mailer Configuration
  config.mailer_sender = ENV.fetch("MAILER_SENDER", "noreply@example.com")

  # ==> ORM configuration
  require "devise/orm/active_record"

  # ==> Configuration for any authentication mechanism
  config.case_insensitive_keys = [ :email ]
  config.strip_whitespace_keys = [ :email ]

  # ==> Configuration for :database_authenticatable
  config.skip_session_storage = [ :http_auth, :params_auth ]
  config.stretches = Rails.env.test? ? 1 : 12

  # ==> Configuration for :recoverable
  config.reconfirmable = false
  config.reset_password_within = 6.hours

  # ==> Configuration for :validatable
  config.password_length = 8..128
  config.email_regexp = /\A[^@\s]+@[^@\s]+\z/

  # ==> Configuration for :lockable
  config.lock_strategy = :failed_attempts
  config.unlock_keys = [ :email ]
  config.unlock_strategy = :both
  config.maximum_attempts = 10
  config.unlock_in = 1.hour

  # ==> Navigation configuration
  config.sign_out_via = :delete
  config.navigational_formats = []

  # ==> JWT Configuration
  config.jwt do |jwt|
    jwt.secret = ENV.fetch("DEVISE_JWT_SECRET_KEY", Rails.application.credentials.secret_key_base)
    jwt.dispatch_requests = [
      [ "POST", %r{^/api/v1/auth/login$} ]
    ]
    jwt.revocation_requests = [
      [ "DELETE", %r{^/api/v1/auth/logout$} ]
    ]
    jwt.expiration_time = 7.days.to_i
  end

  # ==> Warden configuration
  config.warden do |manager|
    manager.failure_app = ->(env) {
      [
        401,
        { "Content-Type" => "application/json" },
        [ { error: "You need to sign in or sign up before continuing." }.to_json ]
      ]
    }
  end
end
