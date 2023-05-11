class ChargesController < ApplicationController
  def create
    result = IdempotentCharge.new(
      idempotency_key: params.require(:idempotency_key),
      amount: params.require(:amount),
      currency: params.require(:currency),
      source: params.require(:source),
      description: params[:description]
    ).call

    status = result[:created] ? :created : :ok
    render json: ChargeSerializer.new(result[:charge]).as_json, status: status
  rescue ActionController::ParameterMissing => e
    render json: { error: "Missing parameter: #{e.param}" }, status: :unprocessable_entity
  rescue ArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue Stripe::CardError => e
    render json: { error: e.message, code: e.code }, status: :payment_required
  rescue Stripe::StripeError => e
    render json: { error: "Payment provider error" }, status: :bad_gateway
  end
end
