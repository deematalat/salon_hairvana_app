# Subscription Downgrade Implementation

## Overview
This document outlines the implementation of subscription downgrade functionality that handles credit adjustments and immediate plan changes.

## Key Features Implemented

### 1. API Response Handling
The implementation now supports the downgrade API response format:
```json
{
  "success": true,
  "message": "Please complete payment to downgrade your subscription. Changes will take effect immediately after payment.",
  "data": {
    "upgradeType": "downgrade",
    "currentPlan": {
      "id": "00000000-0000-0000-0000-000000000002",
      "name": "Standard", 
      "price": "49.99"
    },
    "nextPlan": {
      "id": "00000000-0000-0000-0000-000000000001",
      "name": "Basic",
      "price": "19.99"
    },
    "downgradeAdjustment": 30.000000000000004,
    "billingCycle": "monthly",
    "nextStep": "Create payment intent using POST /backend/api/v0/salon/subscription/payment/create-downgrade-intent",
    "paymentRequestData": {
      "planId": "00000000-0000-0000-0000-000000000001",
      "billingCycle": "monthly",
      "upgradeType": "downgrade", 
      "currentSubscriptionId": "433ef3ed-5a7a-46cf-b2d3-d59ee23c117b",
      "downgradeAdjustment": 30.000000000000004,
      "currentAmount": "49.99",
      "newAmount": "19.99"
    }
  }
}
```

### 2. Enhanced Data Models

#### SubscriptionUpgradeData Updates
- Added `downgradeAdjustment` field alongside `upgradeCost`
- Helper methods: `isUpgrade`, `isDowngrade`, `costOrAdjustment`
- Proper JSON serialization/deserialization for both scenarios

#### PaymentRequestData Updates  
- Support for both `upgradeCost` and `downgradeAdjustment`
- Dynamic handling based on `upgradeType`

### 3. API Integration

#### New Endpoints
- `POST /subscription/payment/create-downgrade-intent` - Creates payment intent for downgrade
- `POST /subscription/payment/confirm-downgrade` - Confirms downgrade completion

#### Repository Methods
- `createDowngradePaymentIntent()` - Handles downgrade payment intent creation
- `confirmDowngradePayment()` - Confirms downgrade with backend

### 4. UI Enhancements

#### UpgradeSubscriptionScreen
- **Conditional UI**: Shows different content for upgrades vs downgrades
- **Downgrade Breakdown**: Special UI section for downgrade adjustments
- **Credit Information**: Clear messaging about credit applications
- **Button Text**: Changes from "Continue to Payment" to "Confirm Downgrade"

#### UpgradePaymentScreen
- **Dynamic Processing**: Calls appropriate API based on upgrade type
- **Payment Summary**: Shows credit applied for downgrades
- **Button Text**: "Confirm Downgrade - $X Credit" for downgrades
- **Payment Terms**: Different terms for downgrades vs upgrades

### 5. Payment Flow Differences

#### Upgrade Flow
1. User pays additional amount
2. New features available immediately
3. Future billing at new rate

#### Downgrade Flow  
1. User receives credit adjustment
2. Downgrade takes effect immediately
3. Future billing at lower rate

### 6. Credit Handling

#### Downgrade Adjustments
- Calculated as: `currentAmount - newAmount`
- Displayed as negative amount (credit)
- Applied immediately upon confirmation
- No additional payment required from user

#### Visual Indicators
- Orange color scheme for downgrade credits
- Clear credit messaging in UI
- Information boxes explaining the process

## API Endpoints

### Downgrade Initiation
```
POST /api/v0/salon/subscription/downgrade
Body: {
  "planId": "target-plan-id",
  "billingCycle": "monthly|yearly"
}
```

### Downgrade Payment Intent
```
POST /api/v0/salon/subscription/payment/create-downgrade-intent  
Body: {
  "planId": "target-plan-id",
  "billingCycle": "monthly",
  "upgradeType": "downgrade",
  "currentSubscriptionId": "current-sub-id",
  "downgradeAdjustment": 30.00,
  "currentAmount": "49.99",
  "newAmount": "19.99"
}
```

### Downgrade Confirmation
```
POST /api/v0/salon/subscription/payment/confirm-downgrade
Body: {
  "paymentId": "payment-id",
  "paymentIntentId": "stripe-payment-intent-id", 
  "status": "succeeded"
}
```

## User Experience

### Downgrade Process
1. **Selection**: User selects lower-tier plan
2. **Billing Cycle**: User chooses monthly/yearly billing
3. **Review**: User sees downgrade details and credit adjustment
4. **Confirmation**: User confirms the downgrade (no payment required)
5. **Processing**: System applies credit and activates new plan
6. **Success**: User sees confirmation of downgrade completion

### Key Messaging
- **Clear Credit Display**: "-$30.00 Credit Applied"
- **Immediate Effect**: "Downgrade takes effect immediately"
- **Billing Change**: "Future billing at new lower rate"
- **No Payment**: No payment sheet for downgrades, just confirmation

## Error Handling

### Downgrade-Specific Errors
- Invalid downgrade (e.g., to higher-tier plan)
- Credit calculation errors
- Plan activation failures
- Billing adjustment issues

### User Feedback
- Clear error messages for failed downgrades
- Retry options where appropriate
- Support contact information for complex issues

## Testing Scenarios

### Downgrade Test Cases
1. **Standard to Basic**: Test $30 credit adjustment
2. **Premium to Standard**: Test larger credit amounts
3. **Yearly to Monthly**: Test billing cycle changes with downgrades
4. **Network Failures**: Test error handling during downgrade
5. **Invalid Plans**: Test downgrade to non-existent or higher-tier plans

### Expected Behavior
- Immediate plan feature changes
- Correct credit calculations
- Proper billing cycle updates
- Accurate usage limit adjustments

## Configuration

### API Config Updates
```dart
// Added to ApiConfig
static const String createDowngradeIntent = '$subscriptions/payment/create-downgrade-intent';
static const String confirmDowngrade = '$subscriptions/payment/confirm-downgrade';
```

### Backend Requirements
- Downgrade API endpoints must be implemented
- Credit calculation logic on server
- Plan activation and billing adjustments
- Proper webhook handling for status updates

## Benefits

### User Benefits
- **Immediate Savings**: Credit applied right away
- **Flexible Plans**: Easy plan changes without penalties
- **Transparent Pricing**: Clear cost breakdowns
- **No Hidden Fees**: What you see is what you get

### Business Benefits
- **Customer Retention**: Easy downgrades prevent cancellations
- **Cash Flow**: Predictable billing adjustments
- **Support Reduction**: Self-service plan changes
- **User Satisfaction**: Transparent and fair pricing

## Future Enhancements

### Potential Improvements
1. **Prorated Credits**: More sophisticated proration calculations
2. **Downgrade Scheduling**: Allow downgrades at end of billing period
3. **Plan Recommendations**: Suggest optimal plans based on usage
4. **Credit History**: Track all credit applications and adjustments
5. **Downgrade Limits**: Prevent frequent plan changes

## Implementation Summary

The downgrade functionality provides a complete, user-friendly experience for reducing subscription tiers while handling credit adjustments transparently. The implementation maintains consistency with the upgrade flow while providing appropriate UI and messaging for the different nature of downgrades.

Key differentiators:
- ✅ Credit-based rather than payment-based
- ✅ Immediate effect rather than end-of-period
- ✅ Different UI messaging and colors
- ✅ Separate API endpoints and confirmation flow
- ✅ Comprehensive error handling and user feedback

