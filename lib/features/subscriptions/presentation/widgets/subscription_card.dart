import 'package:flutter/material.dart';
import '../../domain/entities/salon_subscription.dart';

class SubscriptionCard extends StatelessWidget {
  final SalonSubscription subscription;
  final VoidCallback onSubscribe;

  const SubscriptionCard({
    Key? key,
    required this.subscription,
    required this.onSubscribe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.star,
                              color: Colors.white,
                              size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  subscription.planName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                          fontSize: 18,
                                  ),
                                ),
                                Text(
                        subscription.description,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price
                Row(
                  children: [
                    Text(
                      '\$${subscription.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                Text(
                      '/${subscription.billingPeriod}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                  ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Features
                 Padding(
                   padding: const EdgeInsets.only(bottom: 8),
                   child: Row(
                     children: [
                       Icon(
                         Icons.check,
                         color: Colors.green,
                         size: 16,
                       ),
                       const SizedBox(width: 8),
                       Expanded(
                         child: Text('${subscription.stylistsAllowed} stylists allowed'),
                       ),
                     ],
                   ),
                 ),
                 Padding(
                   padding: const EdgeInsets.only(bottom: 8),
                   child: Row(
                     children: [
                       Icon(
                         Icons.check,
                         color: Colors.green,
                         size: 16,
                       ),
                       const SizedBox(width: 8),
                       Expanded(
                         child: Text('${subscription.servicesLimit} services limit'),
                       ),
                     ],
                   ),
                 ),
                 Padding(
                   padding: const EdgeInsets.only(bottom: 8),
                   child: Row(
                     children: [
                       Icon(
                         Icons.check,
                         color: Colors.green,
                         size: 16,
                       ),
                       const SizedBox(width: 8),
                       Expanded(
                         child: Text('${subscription.bookingSystem} booking system'),
                       ),
                     ],
                   ),
                 ),
                
                const SizedBox(height: 20),

                // Subscribe Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onSubscribe,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      subscription.isFree ? 'Get Started' : 'Subscribe',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 