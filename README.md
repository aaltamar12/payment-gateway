# Payment Gateway

Rails-based payment abstraction layer supporting Stripe and Wompi. Routes charges by currency, verifies webhook signatures, and handles idempotency for safe retries.

## Features
- Stripe and Wompi adapters with a shared interface
- Currency-based provider routing (USD/EUR -> Stripe, COP -> Wompi)
- Webhook signature verification for both providers
- Idempotency key support — safe to retry any charge
- RSpec request specs with VCR cassettes

## Running Locally

```bash
bundle install
cp .env.example .env
bin/rails db:create db:migrate
bin/rails server
```

## Running Tests

```bash
bundle exec rspec
```

## Environment Variables

| Variable | Description |
|---|---|
| `DATABASE_URL` | PostgreSQL connection string |
| `STRIPE_SECRET_KEY` | Stripe secret API key |
| `STRIPE_WEBHOOK_SECRET` | Stripe webhook signing secret |
| `WOMPI_PRIVATE_KEY` | Wompi private key |
| `WOMPI_WEBHOOK_SECRET` | Wompi webhook events secret |
