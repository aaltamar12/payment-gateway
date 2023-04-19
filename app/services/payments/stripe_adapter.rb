module Payments
  class StripeAdapter
    def charge(amount_cents:, currency:, payment_method_id:, description:, metadata: {})
      intent = Stripe::PaymentIntent.create(
        amount: amount_cents,
        currency: currency.downcase,
        payment_method: payment_method_id,
        description: description,
        metadata: metadata,
        confirm: true,
        automatic_payment_methods: { enabled: true, allow_redirects: "never" }
      )

      { gateway: "stripe", gateway_id: intent.id, status: intent.status, amount_cents: amount_cents }
    rescue Stripe::CardError => e
      raise PaymentDeclinedError, e.message
    rescue Stripe::StripeError => e
      raise GatewayError, "Stripe error: #{e.message}"
    end

    def refund(gateway_id:, amount_cents: nil)
      params = { payment_intent: gateway_id }
      params[:amount] = amount_cents if amount_cents
      Stripe::Refund.create(params)
    end
  end
end
