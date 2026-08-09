# Configuration Files

This directory contains configuration files for the MakeChoice.org application.

## Stripe Configuration

### Setup Instructions

1. Copy the example file:
   ```bash
   cp stripe.json.example stripe.json
   ```

2. Edit `stripe.json` with your actual Stripe keys:
   - Get your keys from https://dashboard.stripe.com/apikeys
   - Replace `sk_live_YOUR_SECRET_KEY_HERE` with your Secret Key
   - Replace `pk_live_YOUR_PUBLISHABLE_KEY_HERE` with your Publishable Key
   - Replace `whsec_YOUR_WEBHOOK_SECRET_HERE` with your Webhook Secret (if using webhooks)

3. Set secure permissions:
   ```bash
   chmod 600 stripe.json
   chown www-data:www-data stripe.json
   ```

### Security Notes

- **NEVER commit `stripe.json` to git** - it contains sensitive API keys
- The actual `stripe.json` file is in `.gitignore`
- Only commit the `.example` file
- Keep file permissions restrictive (600) so only the web server can read it

### File Structure

```json
{
  "secret_key": "sk_live_...",           // Stripe Secret Key (server-side)
  "publishable_key": "pk_live_...",      // Stripe Publishable Key (client-side)
  "webhook_secret": "whsec_...",         // Webhook signing secret
  "location_price_id": "",               // Optional: for location-based pricing
  "payment_method_types": [              // Accepted payment methods
    "card",
    "us_bank_account",
    "link"
  ],
  "automatic_payment_methods": {
    "enabled": true,
    "allow_redirects": "always"
  }
}
```

### Testing

For testing, use Stripe test keys:
- Test Secret Key: `sk_test_...`
- Test Publishable Key: `pk_test_...`

### Production

For production, use Stripe live keys:
- Live Secret Key: `sk_live_...`
- Live Publishable Key: `pk_live_...`

