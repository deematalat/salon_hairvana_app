# Stripe Payment Integration Setup

This document explains how to configure Stripe payment integration for subscription payments in the Salon Hairvana app.

## Overview

The app now supports Stripe payment integration for handling subscription payments. Users can subscribe to plans and pay using Stripe's secure payment processing.

## Configuration

### 1. Update Stripe Keys

Update the Stripe configuration in `lib/core/config/api_config.dart`:

```dart
// Stripe Configuration
static const String stripePublishableKey = 'pk_live_your_actual_publishable_key_here'; // Replace with your live key
static const String stripeSecretKey = 'sk_live_your_actual_secret_key_here'; // For backend use only
```

**Important:**
- Use test keys (`pk_test_...`) for development
- Use live keys (`pk_live_...`) for production
- Never commit secret keys to version control
- The secret key should only be used on your backend server

### 2. Backend API Integration

The app expects your backend API to support these endpoints:

#### Create Payment Intent
```
POST {{ServerUrl}}/api/v0/salon/subscription/payment/create-payment
```

**Request Body:**
```json
{
  "planId": "plan_id_here",
  "billingCycle": "monthly" // or "yearly"
}
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Payment intent created successfully. Complete payment to activate subscription.",
  "data": {
    "paymentId": "9390e4c1-8062-4eba-8bd5-31bef586c2ee",
    "clientSecret": "pi_3S1TGqEGesvN0Zby15mnQeWb_secret_3COPvyBaC5ePybOb5JiYCzoWV",
    "amount": "199.99",
    "currency": "usd",
    "plan": {
      "id": "00000000-0000-0000-0000-000000000001",
      "name": "Basic",
      "description": "Perfect for small salons getting started"
    },
    "salon": {
      "id": "8b97a844-1c4d-4f8a-8c4d-de9392be896e",
      "name": "kim"
    },
    "billingCycle": "yearly",
    "expiresAt": "2025-08-29T14:57:15.983Z"
  }
}
```

#### Confirm Payment
```
POST {{ServerUrl}}/api/v0/salon/subscription/payment/confirm-payment
```

**Request Body:**
```json
{
  "paymentId": "payment_intent_id",
  "paymentMethodId": "payment_method_id"
}
```

## How It Works

### User Flow

1. **Subscription Selection**: User browses available subscription plans on the subscriptions screen
2. **Plan Selection**: User taps "Subscribe" on their desired plan
3. **Billing Cycle**: User chooses between monthly or yearly billing
4. **Payment Screen**: User is redirected to the subscription payment screen
5. **Payment Processing**: 
   - App creates payment intent via backend API
   - Stripe payment sheet is presented to user
   - User enters payment details securely through Stripe
   - Payment is processed and confirmed
6. **Success**: User receives confirmation and subscription is activated

### Technical Flow

1. **Payment Intent Creation**: 
   ```dart
   final paymentIntent = await usecase.call(
     planId: widget.plan.id,
     billingCycle: widget.billingCycle,
   );
   ```

2. **Stripe Payment Sheet Initialization**:
   ```dart
   await StripeService.initPaymentSheet(
     clientSecret: paymentIntent.clientSecret,
     merchantDisplayName: 'Salon Hairvana',
   );
   ```

3. **Payment Processing**:
   ```dart
   await StripeService.presentPaymentSheet();
   ```

## Security Features

- **Client Secret**: Ensures payment intents can only be completed by the intended client
- **Secure Storage**: Authentication tokens are stored securely
- **HTTPS Only**: All API communications use HTTPS
- **No Card Storage**: Card details are handled entirely by Stripe's secure infrastructure

## Files Modified/Created

### New Files:
- `lib/core/services/stripe_service.dart` - Stripe service wrapper
- `lib/features/payment/domain/usecases/process_subscription_payment.dart` - Subscription payment usecase
- `lib/features/payment/presentation/screens/subscription_payment_screen.dart` - Payment UI screen

### Modified Files:
- `pubspec.yaml` - Added flutter_stripe dependency
- `lib/main.dart` - Initialize Stripe on app startup
- `lib/core/config/api_config.dart` - Added Stripe configuration and API endpoints
- `lib/features/payment/domain/entities/payment_intent.dart` - Updated to match API response
- `lib/features/payment/data/repositories/payment_repository_impl.dart` - Real Stripe integration
- `lib/features/subscriptions/presentation/screens/subscriptions_screen.dart` - Integration with payment flow

## Testing

### Test Card Numbers (Use in development only):
- **Visa**: 4242424242424242
- **Visa (debit)**: 4000056655665556
- **Mastercard**: 5555555555554444
- **American Express**: 378282246310005
- **Declined**: 4000000000000002

### Test Scenarios:
1. Successful payment with valid card
2. Declined payment with test decline card
3. Payment cancellation by user
4. Network error handling
5. Invalid payment method handling

## Troubleshooting

### Common Issues:

1. **Stripe not initialized**: Ensure `StripeService.init()` is called in main.dart
2. **Invalid publishable key**: Verify the key format and that it's the correct key for your environment
3. **Backend API errors**: Check that your backend properly handles the payment intent creation and confirmation
4. **Network issues**: Ensure proper error handling for network failures

### Debug Logs:
Enable debug logging to troubleshoot payment issues:
```dart
// Add to main.dart for debugging
import 'package:flutter/foundation.dart';
if (kDebugMode) {
  print('Stripe initialized: ${StripeService.isInitialized}');
}
```

## Production Checklist

Before going live:
- [ ] Replace test Stripe keys with live keys
- [ ] Test with real payment methods in Stripe test mode
- [ ] Implement proper error handling and user feedback
- [ ] Set up webhook endpoints for payment confirmations
- [ ] Test subscription renewal and cancellation flows
- [ ] Implement proper logging and monitoring
- [ ] Review security configurations







