# Final Payment Flow - Corrected Based on API Responses

## Complete Flow Based on Actual API Responses

### 1. Downgrade Initiation
**Endpoint:** `POST /api/v0/salon/subscription/downgrade`

**Response:**
```json
{
    "success": true,
    "message": "Please complete payment to downgrade your subscription.",
    "data": {
        "upgradeType": "downgrade",
        "currentPlan": { "id": "...", "name": "Standard", "price": "49.99" },
        "nextPlan": { "id": "...", "name": "Basic", "price": "19.99" },
        "downgradeAdjustment": 30.00,
        "nextStep": "Create payment intent using POST /backend/api/v0/salon/subscription/payment/create-downgrade-intent",
        "paymentRequestData": {
            "planId": "00000000-0000-0000-0000-000000000001",
            "billingCycle": "monthly",
            "upgradeType": "downgrade",
            "currentSubscriptionId": "86ffc1e3-4def-4e45-be9a-4383d5638dfe",
            "downgradeAdjustment": 30.00,
            "currentAmount": "49.99",
            "newAmount": "19.99"
        }
    }
}
```

### 2. Payment Intent Creation
**Upgrade Endpoint:** `POST /api/v0/salon/subscription/payment/create-upgrade-intent`
**Downgrade Endpoint:** `POST /api/v0/salon/subscription/payment/create-downgrade-intent`

**Response:**
```json
{
    "success": true,
    "message": "Payment intent created for downgrade.",
    "data": {
        "paymentId": "655d4af5-3e1a-40b4-b838-a86507135e6c",
        "clientSecret": "pi_3S2X8zEGesvN0Zby1rxHNaBC_secret_...",
        "amount": "99.99",
        "currency": "usd",
        "upgradeType": "downgrade",
        "currentSubscriptionId": "86ffc1e3-4def-4e45-be9a-4383d5638dfe"
    }
}
```

### 3. Stripe Payment Processing
- Use `clientSecret` with Stripe payment sheet
- Stripe handles the actual payment collection

### 4. Payment Confirmation
**Upgrade Endpoint:** `POST /api/v0/salon/subscription/payment/confirm-upgrade-intent`
**Downgrade Endpoint:** `POST /api/v0/salon/subscription/payment/confirm-downgrade-intent`

**Request:**
```json
{
    "paymentId": "655d4af5-3e1a-40b4-b838-a86507135e6c",
    "paymentIntentId": "pi_3S2X8zEGesvN0Zby1rxHNaBC",
    "status": "succeeded"
}
```

## Updated Configuration

### API Endpoints
```dart
// Separate endpoints for each operation
static const String createUpgradeIntent = '$subscriptions/payment/create-upgrade-intent';
static const String createDowngradeIntent = '$subscriptions/payment/create-downgrade-intent';
static const String confirmUpgrade = '$subscriptions/payment/confirm-upgrade-intent';
static const String confirmDowngrade = '$subscriptions/payment/confirm-downgrade-intent';
```

## Expected Debug Output

### For Downgrade Payment Intent Creation:
```
🔍 DEBUG: Creating downgrade payment intent
🔍 DEBUG: URL: https://hairvana.uplancerps.com/backend/api/v0/salon/subscription/payment/create-downgrade-intent
🔍 DEBUG: Request Data: {planId: ..., billingCycle: monthly, upgradeType: downgrade, ...}
```

### For Payment Confirmation:
```
🔍 DEBUG: Confirm Downgrade Request URL: https://hairvana.uplancerps.com/backend/api/v0/salon/subscription/payment/confirm-downgrade-intent
🔍 DEBUG: Payment ID: 655d4af5-3e1a-40b4-b838-a86507135e6c
🔍 DEBUG: Payment Intent ID: pi_3S2X8zEGesvN0Zby1rxHNaBC
🔍 DEBUG: Response Status: 200 ✅
```

## Key Points
1. **Separate endpoints** for upgrade vs downgrade (not unified)
2. **PaymentRequestData** contains all necessary info for payment intent creation
3. **PaymentId** from creation response is crucial for confirmation
4. **Immediate effect** - changes take effect after successful payment confirmation

This should now work correctly for both upgrade and downgrade scenarios!
