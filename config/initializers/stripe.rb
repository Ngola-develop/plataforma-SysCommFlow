Rails.configuration.stripe = {
  publishable_key: ENV['STRIPE_PUBLISHABLE_KEY'] || 'pk_test_demo_key',
  secret_key: ENV['STRIPE_SECRET_KEY'] || 'sk_test_demo_key',
  webhook_secret: ENV['STRIPE_WEBHOOK_SECRET'] || 'whsec_demo_secret'
}

Stripe.api_key = Rails.configuration.stripe[:secret_key]
