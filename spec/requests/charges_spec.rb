require "rails_helper"

RSpec.describe "Charges", type: :request do
  describe "POST /charges" do
    let(:valid_params) do
      {
        amount: 5000,
        currency: "usd",
        source: "tok_visa",
        description: "Test charge",
        idempotency_key: SecureRandom.uuid
      }
    end

    context "with valid Stripe params" do
      before do
        allow(Stripe::Charge).to receive(:create).and_return(
          double(id: "ch_test_123", status: "succeeded", amount: 5000, currency: "usd")
        )
      end

      it "creates a charge and returns 201" do
        post "/charges", params: valid_params, as: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["provider_charge_id"]).to eq("ch_test_123")
        expect(json["status"]).to eq("succeeded")
      end
    end

    context "with duplicate idempotency key" do
      let!(:existing) { create(:charge, idempotency_key: valid_params[:idempotency_key]) }

      it "returns the existing charge without creating a new one" do
        expect {
          post "/charges", params: valid_params, as: :json
        }.not_to change(Charge, :count)

        expect(response).to have_http_status(:ok)
      end
    end

    context "with missing required fields" do
      it "returns 422" do
        post "/charges", params: { amount: 1000 }, as: :json
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
