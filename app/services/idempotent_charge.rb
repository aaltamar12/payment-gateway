class IdempotentCharge
  attr_reader :idempotency_key, :params

  def initialize(idempotency_key:, **params)
    @idempotency_key = idempotency_key.presence || raise(ArgumentError, "idempotency_key is required")
    @params = params
  end

  def call
    existing = Charge.find_by(idempotency_key: idempotency_key)
    return { charge: existing, created: false } if existing

    provider = resolve_provider(params[:currency])
    result = provider.charge(**params)

    charge = Charge.create!(
      idempotency_key: idempotency_key,
      provider_charge_id: result.id,
      amount_cents: params[:amount],
      currency: params[:currency],
      status: result.status,
      provider: provider.name
    )

    { charge: charge, created: true }
  end

  private

  def resolve_provider(currency)
    case currency&.downcase
    when "usd", "eur" then Payments::StripeAdapter.new
    when "cop"        then Payments::WompiAdapter.new
    else raise ArgumentError, "Unsupported currency: #{currency}"
    end
  end
end
