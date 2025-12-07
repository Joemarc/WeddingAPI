# frozen_string_literal: true

class StripeWebhookService
  def initialize(event)
    @event = event
  end

  def process
    case @event.type
    when "checkout.session.completed"
      handle_checkout_completed
    when "customer.subscription.created", "customer.subscription.updated"
      handle_subscription_updated
    when "customer.subscription.deleted"
      handle_subscription_deleted
    when "invoice.payment_succeeded"
      handle_invoice_paid
    when "invoice.payment_failed"
      handle_invoice_failed
    when "payment_intent.succeeded"
      handle_payment_succeeded
    when "payment_intent.payment_failed"
      handle_payment_failed
    end
  end

  private

  def handle_checkout_completed
    session = @event.data.object
    plan_type = session.metadata&.plan_type
    user_id = session.metadata&.user_id

    case plan_type
    when StripeCheckoutService::B2C_PREMIUM
      handle_b2c_premium_upgrade(session, user_id)
    when StripeCheckoutService::B2B_PRO, StripeCheckoutService::B2B_PRO_PLUS
      # Subscription is handled by subscription.created webhook
      Rails.logger.info "B2B subscription checkout completed for user #{user_id}"
    else
      # Legacy: handle old site-level payments
      handle_legacy_site_payment(session)
    end
  end

  def handle_b2c_premium_upgrade(session, user_id)
    user = User.find_by(id: user_id)
    return unless user

    # Upgrade user to premium plan
    user.upgrade_plan!("premium")
    user.update!(subscription_status: "active")

    UserMailer.upgrade_confirmed(user).deliver_later if user.email.present?
    Rails.logger.info "User #{user.id} upgraded to Premium"
  end

  def handle_legacy_site_payment(session)
    site_id = session.metadata&.site_id
    return unless site_id.present?

    site = Site.find_by(id: site_id)
    return unless site

    site.update!(
      is_paid: true,
      stripe_payment_id: session.payment_intent
    )

    UserMailer.payment_confirmed(site).deliver_later
  end

  def handle_subscription_updated
    subscription = @event.data.object
    user_id = subscription.metadata&.user_id
    plan_type = subscription.metadata&.plan_type

    user = User.find_by(id: user_id)
    return unless user

    # Map Stripe subscription status to our status
    status = case subscription.status
    when "active" then "active"
    when "trialing" then "trialing"
    when "past_due" then "past_due"
    when "canceled", "unpaid" then "canceled"
    else "none"
    end

    # Determine plan from plan_type
    plan = case plan_type
    when StripeCheckoutService::B2B_PRO_PLUS then "pro_plus"
    else "pro"
    end

    user.upgrade_plan!(plan)
    user.update!(
      subscription_status: status,
      stripe_subscription_id: subscription.id,
      subscription_ends_at: subscription.current_period_end ? Time.at(subscription.current_period_end) : nil,
      trial_ends_at: subscription.trial_end ? Time.at(subscription.trial_end) : nil
    )

    Rails.logger.info "User #{user.id} subscription updated: #{plan} (#{status})"
  end

  def handle_subscription_deleted
    subscription = @event.data.object
    user_id = subscription.metadata&.user_id

    user = User.find_by(id: user_id)
    return unless user

    # Downgrade B2B user - keep pro features until subscription_ends_at
    user.update!(
      subscription_status: "canceled",
      subscription_ends_at: subscription.current_period_end ? Time.at(subscription.current_period_end) : Time.current
    )

    UserMailer.subscription_canceled(user).deliver_later if user.email.present?
    Rails.logger.info "User #{user.id} subscription canceled"
  end

  def handle_invoice_paid
    invoice = @event.data.object
    subscription_id = invoice.subscription

    return unless subscription_id

    # Find user by subscription ID
    user = User.find_by(stripe_subscription_id: subscription_id)
    return unless user

    # Ensure subscription is active
    user.update!(subscription_status: "active") if user.subscription_past_due?

    Rails.logger.info "Invoice paid for user #{user.id}"
  end

  def handle_invoice_failed
    invoice = @event.data.object
    subscription_id = invoice.subscription

    return unless subscription_id

    user = User.find_by(stripe_subscription_id: subscription_id)
    return unless user

    user.update!(subscription_status: "past_due")

    UserMailer.payment_failed(user).deliver_later if user.email.present?
    Rails.logger.info "Invoice payment failed for user #{user.id}"
  end

  def handle_payment_succeeded
    # Handle successful payment intent if needed
  end

  def handle_payment_failed
    # Handle failed payment if needed
  end
end
