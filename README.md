# Payment Gateway Integration — Stripe & Wompi

Multi-gateway payment abstraction supporting Stripe (global) and Wompi (Colombia).

## Architecture
Gateway-agnostic `Payments::Charge` service — swaps provider based on currency/region without changing calling code.

## Supported Gateways
- **Stripe**: USD, EUR, global
- **Wompi**: COP, Colombia

## Setup
```bash
bundle install
STRIPE_SECRET_KEY=sk_test_xxx WOMPI_PUBLIC_KEY=pub_xxx WOMPI_PRIVATE_KEY=priv_xxx rails s
```
