module Payments
  PaymentDeclinedError = Class.new(StandardError)
  GatewayError = Class.new(StandardError)

  class Charge
    GATEWAYS = {
      "COP" => WompiAdapter,
      "USD" => StripeAdapter,
      "EUR" => StripeAdapter
    }.freeze

    def initialize(amount_cents:, currency:, payment_method_id:, description:, metadata: {})
      @amount_cents = amount_cents
      @currency = currency.upcase
      @payment_method_id = payment_method_id
      @description = description
      @metadata = metadata
    end

    def call!
      adapter = resolve_adapter
      result = adapter.charge(
        amount_cents: @amount_cents,
        currency: @currency,
        payment_method_id: @payment_method_id,
        description: @description,
        metadata: @metadata
      )

      Payment.create!(result.merge(description: @description))
    end

    private

    def resolve_adapter
      klass = GATEWAYS[@currency] or raise ArgumentError, "Unsupported currency: #{@currency}"
      klass.new
    end
  end
end
