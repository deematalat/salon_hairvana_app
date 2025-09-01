# Updated Payment Flow Based on API Response

## Key Insights from API Response

From your API response for create-upgrade-intent:

```json
{
    "success": true,
    "message": "Payment intent created for downgrade. Complete payment to downgrade subscription.",
    "data": {
        "paymentId": "655d4af5-3e1a-40b4-b838-a86507135e6c",
        "clientSecret": "pi_3S2X8zEGesvN0Zby1rxHNaBC_secret_3dUYvEUjlpYudtFLA0poZRWkP",
        "upgradeType": "downgrade",
        "currentSubscriptionId": "86ffc1e3-4def-4e45-be9a-4383d5638dfe"
    }
}
```

## Important Discoveries

1. **Unified Endpoint**: Both upgrade and downgrade use the same endpoint `/subscription/payment/create-upgrade-intent`
2. **Payment ID**: The response includes a `paymentId` that's crucial for confirmation
3. **Upgrade Type**: The backend determines if it's upgrade/downgrade via `upgradeType` field
4. **Current Subscription**: The `currentSubscriptionId` links to existing subscription

## Updated Configuration

### API Endpoints
```dart
// Both use the same creation endpoint
static const String createUpgradeIntent = '$subscriptions/payment/create-upgrade-intent';
static const String createDowngradeIntent = '$subscriptions/payment/create-upgrade-intent';

// Unified confirmation endpoint
static const String confirmUpgrade = '$subscriptions/payment/confirm-upgrade-intent';
static const String confirmDowngrade = '$subscriptions/payment/confirm-upgrade-intent';
```

### Confirmation Request
```json
{
  "paymentId": "655d4af5-3e1a-40b4-b838-a86507135e6c",
  "paymentIntentId": "pi_3S2X8zEGesvN0Zby1rxHNaBC",
  "status": "succeeded"
}
```

## Expected Flow

1. **Create Payment Intent** → `/subscription/payment/create-upgrade-intent`
   - Backend determines upgrade vs downgrade
   - Returns `paymentId` and Stripe `clientSecret`

2. **Process Stripe Payment** → Stripe handles payment collection
   - Uses the `clientSecret` from step 1

3. **Confirm Payment** → `/subscription/payment/confirm-upgrade-intent`
   - Uses `paymentId` to identify the specific payment
   - Backend updates subscription based on original intent

## Debug Information

The next test will show:
```
🔍 DEBUG: Confirm Upgrade Request URL: https://hairvana.uplancerps.com/backend/api/v0/salon/subscription/payment/confirm-upgrade-intent
🔍 DEBUG: Payment ID: 655d4af5-3e1a-40b4-b838-a86507135e6c
🔍 DEBUG: Payment Intent ID: pi_3S2X8zEGesvN0Zby1rxHNaBC
🔍 DEBUG: Response Status: 200 (hopefully!)
```

This should resolve the 404 error and complete the payment flow successfully.
