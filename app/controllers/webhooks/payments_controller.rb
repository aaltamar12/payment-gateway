module Webhooks
  class PaymentsController < ActionController::API
    def stripe
      payload    = request.body.read
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
      event = Stripe::Webhook.construct_event(payload, sig_header, Rails.application.credentials.stripe[:webhook_secret])
      StripeWebhookJob.perform_async(event.type, event.data.object.to_h)
      head :ok
    rescue Stripe::SignatureVerificationError
      head :bad_request
    end

    def wompi
      payload = request.body.read
      signature = OpenSSL::HMAC.hexdigest("SHA256", Rails.application.credentials.wompi[:events_secret], payload)
      return head :unauthorized unless ActiveSupport::SecurityUtils.secure_compare(signature, request.env["HTTP_X_WOMPI_SIGNATURE"])
      WompiWebhookJob.perform_async(request.body.read)
      head :ok
    end
  end
end
