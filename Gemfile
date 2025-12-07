source "https://rubygems.org"

ruby "3.3.5"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.0.2"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

# =============================================================================
# AUTHENTICATION & AUTHORIZATION
# =============================================================================
gem "devise", "~> 4.9"
gem "devise-jwt", "~> 0.11"
gem "pundit", "~> 2.3"

# =============================================================================
# API
# =============================================================================
gem "rack-cors", "~> 2.0"
gem "active_model_serializers", "~> 0.10"
gem "pagy", "~> 6.0"

# =============================================================================
# BACKGROUND JOBS
# =============================================================================
gem "sidekiq", "~> 7.0"
gem "redis", "~> 5.0"

# =============================================================================
# PAYMENTS
# =============================================================================
gem "stripe", "~> 10.0"

# =============================================================================
# STORAGE
# =============================================================================
gem "aws-sdk-s3", "~> 1.0", require: false

# =============================================================================
# EMAIL
# =============================================================================
gem "resend", "~> 0.8"

# =============================================================================
# AI PROVIDERS
# =============================================================================
gem "anthropic", "~> 1.16"
gem "ruby-openai", "~> 7.0"

# =============================================================================
# UTILITIES
# =============================================================================
gem "bcrypt", "~> 3.1"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false

  # Testing
  gem "rspec-rails", "~> 6.0"
  gem "factory_bot_rails", "~> 6.0"
  gem "faker", "~> 3.0"

  # Environment variables
  gem "dotenv-rails", "~> 2.8"
end

