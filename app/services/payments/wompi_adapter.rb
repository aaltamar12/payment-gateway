module Payments
  class WompiAdapter
    BASE_URL = "https://production.wompi.co/v1".freeze

    def initialize
      @conn = Faraday.new(BASE_URL) do |f|
        f.request :json
        f.response :json
        f.adapter Faraday.default_adapter
      end
    end

    def charge(amount_cents:, currency:, payment_method_id:, description:, metadata: {})
      response = @conn.post("/transactions") do |req|
        req.headers["Authorization"] = "Bearer #{Rails.application.credentials.wompi[:private_key]}"
        req.body = {
          amount_in_cents: amount_cents,
          currency: currency.upcase,
          payment_method: { type: "CARD", token: payment_method_id },
          reference: SecureRandom.uuid,
          customer_data: metadata
        }
      end

      raise GatewayError, response.body["error"]["reason"] unless response.status == 201
      data = response.body["data"]
      { gateway: "wompi", gateway_id: data["id"], status: data["status"], amount_cents: amount_cents }
    end
  end
end
