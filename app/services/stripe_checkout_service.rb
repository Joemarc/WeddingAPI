# frozen_string_literal: true

class StripeCheckoutService
  # Plan types
  B2C_PREMIUM = "b2c_premium"
  B2B_PRO = "b2b_pro"
  B2B_PRO_PLUS = "b2b_pro_plus"

  def initialize(user, plan_type: nil, site: nil)
    @user = user
    @site = site
    @plan_type = plan_type || determine_plan_type
  end

  # Create a checkout session for upgrading to premium (B2C) or subscribing (B2B)
  def create_session
    ensure_stripe_customer

    case @plan_type
    when B2C_PREMIUM
      create_b2c_premium_session
    when B2B_PRO, B2B_PRO_PLUS
      create_b2b_subscription_session
    else
      raise ArgumentError, "Invalid plan type: #{@plan_type}"
    end
  end

  private

  def determine_plan_type
    if @user.b2c?
      B2C_PREMIUM
    else
      B2B_PRO
    end
  end

  def ensure_stripe_customer
    return if @user.stripe_customer_id.present?

    customer = Stripe::Customer.create(
      email: @user.email,
      name: @user.name,
      metadata: {
        user_id: @user.id,
        role: @user.role
      }
    )
    @user.update!(stripe_customer_id: customer.id)
  end

  # B2C: One-time payment for Premium (69€)
  def create_b2c_premium_session
    Stripe::Checkout::Session.create(
      customer: @user.stripe_customer_id,
      payment_method_types: [ "card" ],
      line_items: [ {
        price: ENV.fetch("STRIPE_B2C_PREMIUM_PRICE_ID"),
        quantity: 1
      } ],
      mode: "payment",
      success_url: b2c_success_url,
      cancel_url: b2c_cancel_url,
      metadata: {
        user_id: @user.id,
        plan_type: B2C_PREMIUM
      }
    )
  end

  # B2B: Subscription for Pro (49€/month) or Pro+ (99€/month)
  def create_b2b_subscription_session
    price_id = @plan_type == B2B_PRO_PLUS ?
      ENV.fetch("STRIPE_B2B_PRO_PLUS_PRICE_ID") :
      ENV.fetch("STRIPE_B2B_PRO_PRICE_ID")

    Stripe::Checkout::Session.create(
      customer: @user.stripe_customer_id,
      payment_method_types: [ "card" ],
      line_items: [ {
        price: price_id,
        quantity: 1
      } ],
      mode: "subscription",
      success_url: b2b_success_url,
      cancel_url: b2b_cancel_url,
      metadata: {
        user_id: @user.id,
        plan_type: @plan_type
      },
      subscription_data: {
        metadata: {
          user_id: @user.id,
          plan_type: @plan_type
        }
      }
    )
  end

  def b2c_success_url
    if @site
      "#{frontend_url}/app/sites/#{@site.id}?upgrade=success"
    else
      "#{frontend_url}/app/dashboard?upgrade=success"
    end
  end

  def b2c_cancel_url
    if @site
      "#{frontend_url}/app/sites/#{@site.id}?upgrade=canceled"
    else
      "#{frontend_url}/app/pricing?upgrade=canceled"
    end
  end

  def b2b_success_url
    "#{frontend_url}/app/dashboard?subscription=success"
  end

  def b2b_cancel_url
    "#{frontend_url}/app/pricing?subscription=canceled"
  end

  def frontend_url
    ENV.fetch("FRONTEND_URL", "http://localhost:5173")
  end
end
