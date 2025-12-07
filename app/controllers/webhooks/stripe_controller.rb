# frozen_string_literal: true

module Webhooks
  class StripeController < ApplicationController
    skip_before_action :authenticate_user!

    def create
      payload = request.body.read
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]

      begin
        event = Stripe::Webhook.construct_event(
          payload, sig_header, ENV.fetch("STRIPE_WEBHOOK_SECRET", nil)
        )
      rescue JSON::ParserError
        render json: { error: "Invalid payload" }, status: :bad_request
        return
      rescue Stripe::SignatureVerificationError
        render json: { error: "Invalid signature" }, status: :bad_request
        return
      end

      StripeWebhookService.new(event).process

      head :ok
    end
  end
end
