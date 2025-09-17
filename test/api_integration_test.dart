import 'package:flutter_test/flutter_test.dart';
import 'package:salon_hairvana_app/core/models/auth_models.dart' as auth_models;
import 'package:salon_hairvana_app/core/config/api_config.dart';
import 'package:salon_hairvana_app/features/clients/domain/entities/client.dart';
import 'package:salon_hairvana_app/features/earnings/domain/entities/earnings_summary.dart';
import 'package:salon_hairvana_app/features/earnings/domain/entities/monthly_revenue.dart';
import 'package:salon_hairvana_app/features/earnings/domain/entities/transaction_history.dart';

void main() {
  group('API Integration Tests', () {
    test('API Config should have correct base URL', () {
      expect(ApiConfig.baseUrl, 'https://hairvana.uplancerps.com/backend/api/v0');
    });

    test('LoginRequest should serialize correctly', () {
      final request = auth_models.LoginRequest(
        email: 'test@example.com',
        password: 'password123',
      );
      
      final json = request.toJson();
      expect(json['email'], 'test@example.com');
      expect(json['password'], 'password123');
    });

    test('LoginResponse should deserialize correctly', () {
      final json = {
        'success': true,
        'token': 'test_token_123',
        'user': {
          'id': 'user_123',
          'name': 'Test User',
          'email': 'test@example.com',
        },
      };
      
      final response = auth_models.LoginResponse.fromJson(json);
      expect(response.success, true);
      expect(response.token, 'test_token_123');
      expect(response.user.name, 'Test User');
      expect(response.user.email, 'test@example.com');
    });

    test('User should serialize and deserialize correctly', () {
      final user = auth_models.User(
        id: 'user_123',
        name: 'Test User',
        email: 'test@example.com',
      );
      
      final json = user.toJson();
      expect(json['id'], 'user_123');
      expect(json['name'], 'Test User');
      expect(json['email'], 'test@example.com');
      
      final deserializedUser = auth_models.User.fromJson(json);
      expect(deserializedUser.id, user.id);
      expect(deserializedUser.name, user.name);
      expect(deserializedUser.email, user.email);
    });

    test('Client API endpoint should be correctly configured', () {
      expect(ApiConfig.getClientsBySalon, '/salon/clients');
    });

    test('Client should deserialize correctly from API response', () {
      final json = {
        'id': 'client_123',
        'initials': 'JD',
        'name': 'John Doe',
        'email': 'john@example.com',
        'phone': '+1234567890',
        'avatar': 'https://example.com/avatar.jpg',
        'last_visit': '2024-01-15',
        'total_visits': 5,
      };
      
      final client = Client.fromJson(json);
      expect(client.id, 'client_123');
      expect(client.initials, 'JD');
      expect(client.name, 'John Doe');
      expect(client.email, 'john@example.com');
      expect(client.phone, '+1234567890');
      expect(client.avatar, 'https://example.com/avatar.jpg');
      expect(client.lastVisit, '2024-01-15');
      expect(client.totalVisits, 5);
    });

    test('Client should handle missing optional fields', () {
      final json = {
        'id': 'client_456',
        'initials': 'JS',
        'name': 'Jane Smith',
        'email': 'jane@example.com',
        'phone': '+0987654321',
        'last_visit': '2024-01-10',
        'total_visits': 3,
      };
      
      final client = Client.fromJson(json);
      expect(client.id, 'client_456');
      expect(client.name, 'Jane Smith');
      expect(client.avatar, null); // Should handle null avatar
      expect(client.totalVisits, 3);
    });

    test('Earnings API endpoint should be correctly configured', () {
      expect(ApiConfig.getEarningsSummary, '/salon/earnings');
    });

    test('EarningsSummary should deserialize correctly from API response', () {
      final json = {
        'totalEarnings': '90.00',
        'totalAppointments': 5,
        'completedAppointments': 1,
        'pendingPayments': 0,
      };
      
      final summary = EarningsSummary.fromJson(json);
      expect(summary.totalEarnings, '90.00');
      expect(summary.totalAppointments, 5);
      expect(summary.completedAppointments, 1);
      expect(summary.pendingPayments, 0);
    });

    test('EarningsBySalon should deserialize correctly from API response', () {
      final json = {
        'salonId': 'fbbad5c1-3031-42d0-8222-8bf381a2bd38',
        'salonName': 'hairluxe',
        'totalEarnings': 90,
        'totalAppointments': 5,
        'completedAppointments': 1,
      };
      
      final earningsBySalon = EarningsBySalon.fromJson(json);
      expect(earningsBySalon.salonId, 'fbbad5c1-3031-42d0-8222-8bf381a2bd38');
      expect(earningsBySalon.salonName, 'hairluxe');
      expect(earningsBySalon.totalEarnings, 90.0);
      expect(earningsBySalon.totalAppointments, 5);
      expect(earningsBySalon.completedAppointments, 1);
    });

    test('RecentAppointment should deserialize correctly from API response', () {
      final json = {
        'id': '4303c969-67ed-4773-a033-13286b9a3e65',
        'salonName': 'hairluxe',
        'startAt': '2025-08-10T14:00:00.000Z',
        'status': 'booked',
        'totalPrice': '65.00',
        'paymentStatus': 'paid',
      };
      
      final appointment = RecentAppointment.fromJson(json);
      expect(appointment.id, '4303c969-67ed-4773-a033-13286b9a3e65');
      expect(appointment.salonName, 'hairluxe');
      expect(appointment.startAt, '2025-08-10T14:00:00.000Z');
      expect(appointment.status, 'booked');
      expect(appointment.totalPrice, '65.00');
      expect(appointment.paymentStatus, 'paid');
    });

    test('EarningsSummaryResponse should deserialize complete API response', () {
      final json = {
        'summary': {
          'totalEarnings': '90.00',
          'totalAppointments': 5,
          'completedAppointments': 1,
          'pendingPayments': 0,
        },
        'earningsBySalon': [
          {
            'salonId': 'fbbad5c1-3031-42d0-8222-8bf381a2bd38',
            'salonName': 'hairluxe',
            'totalEarnings': 90,
            'totalAppointments': 5,
            'completedAppointments': 1,
          }
        ],
        'recentAppointments': [
          {
            'id': '4303c969-67ed-4773-a033-13286b9a3e65',
            'salonName': 'hairluxe',
            'startAt': '2025-08-10T14:00:00.000Z',
            'status': 'booked',
            'totalPrice': '65.00',
            'paymentStatus': 'paid',
          }
        ]
      };
      
      final response = EarningsSummaryResponse.fromJson(json);
      expect(response.summary.totalEarnings, '90.00');
      expect(response.earningsBySalon.length, 1);
      expect(response.earningsBySalon.first.salonName, 'hairluxe');
      expect(response.recentAppointments.length, 1);
      expect(response.recentAppointments.first.id, '4303c969-67ed-4773-a033-13286b9a3e65');
    });

    test('Monthly Revenue API endpoint should be correctly configured', () {
      expect(ApiConfig.getMonthlyRevenue, '/salon');
    });

    test('MonthlyRevenue should deserialize correctly from API response', () {
      final json = {
        'salonId': 'aa2f90a1-2b54-4613-9bb3-2e7278d92b94',
        'year': 2025,
        'month': 9,
        'totalRevenue': 0,
        'totalTransactions': 0,
        'averageTransactionValue': 0,
        'revenueBreakdown': []
      };
      
      final monthlyRevenue = MonthlyRevenue.fromJson(json);
      expect(monthlyRevenue.salonId, 'aa2f90a1-2b54-4613-9bb3-2e7278d92b94');
      expect(monthlyRevenue.year, 2025);
      expect(monthlyRevenue.month, 9);
      expect(monthlyRevenue.totalRevenue, 0.0);
      expect(monthlyRevenue.totalTransactions, 0);
      expect(monthlyRevenue.averageTransactionValue, 0.0);
      expect(monthlyRevenue.revenueBreakdown.length, 0);
    });

    test('RevenueBreakdown should deserialize correctly from API response', () {
      final json = {
        'serviceName': 'Hair Cut',
        'amount': 50.0,
        'count': 5,
      };
      
      final breakdown = RevenueBreakdown.fromJson(json);
      expect(breakdown.serviceName, 'Hair Cut');
      expect(breakdown.amount, 50.0);
      expect(breakdown.count, 5);
    });

    test('MonthlyRevenue should handle revenue breakdown with multiple services', () {
      final json = {
        'salonId': 'aa2f90a1-2b54-4613-9bb3-2e7278d92b94',
        'year': 2025,
        'month': 9,
        'totalRevenue': 150.0,
        'totalTransactions': 3,
        'averageTransactionValue': 50.0,
        'revenueBreakdown': [
          {
            'serviceName': 'Hair Cut',
            'amount': 100.0,
            'count': 2,
          },
          {
            'serviceName': 'Hair Color',
            'amount': 50.0,
            'count': 1,
          }
        ]
      };
      
      final monthlyRevenue = MonthlyRevenue.fromJson(json);
      expect(monthlyRevenue.totalRevenue, 150.0);
      expect(monthlyRevenue.totalTransactions, 3);
      expect(monthlyRevenue.averageTransactionValue, 50.0);
      expect(monthlyRevenue.revenueBreakdown.length, 2);
      expect(monthlyRevenue.revenueBreakdown.first.serviceName, 'Hair Cut');
      expect(monthlyRevenue.revenueBreakdown.first.amount, 100.0);
      expect(monthlyRevenue.revenueBreakdown.last.serviceName, 'Hair Color');
      expect(monthlyRevenue.revenueBreakdown.last.amount, 50.0);
    });

    test('Transaction History API endpoint should be correctly configured', () {
      expect(ApiConfig.getTransactionHistory, '/salon');
    });

    test('TransactionHistory should deserialize correctly from API response', () {
      final json = {
        'salonId': 'aa2f90a1-2b54-4613-9bb3-2e7278d92b94',
        'transactions': [],
        'pagination': {
          'page': 1,
          'limit': 10,
          'total': 0,
          'totalPages': 0
        },
        'summary': {
          'totalAmount': 0,
          'totalTransactions': 0,
          'averageAmount': 0
        }
      };
      
      final transactionHistory = TransactionHistory.fromJson(json);
      expect(transactionHistory.salonId, 'aa2f90a1-2b54-4613-9bb3-2e7278d92b94');
      expect(transactionHistory.transactions.length, 0);
      expect(transactionHistory.pagination.page, 1);
      expect(transactionHistory.pagination.limit, 10);
      expect(transactionHistory.pagination.total, 0);
      expect(transactionHistory.pagination.totalPages, 0);
      expect(transactionHistory.summary.totalAmount, 0.0);
      expect(transactionHistory.summary.totalTransactions, 0);
      expect(transactionHistory.summary.averageAmount, 0.0);
    });

    test('Pagination should deserialize correctly from API response', () {
      final json = {
        'page': 2,
        'limit': 20,
        'total': 50,
        'totalPages': 3
      };
      
      final pagination = Pagination.fromJson(json);
      expect(pagination.page, 2);
      expect(pagination.limit, 20);
      expect(pagination.total, 50);
      expect(pagination.totalPages, 3);
    });

    test('TransactionSummary should deserialize correctly from API response', () {
      final json = {
        'totalAmount': 150.0,
        'totalTransactions': 5,
        'averageAmount': 30.0
      };
      
      final summary = TransactionSummary.fromJson(json);
      expect(summary.totalAmount, 150.0);
      expect(summary.totalTransactions, 5);
      expect(summary.averageAmount, 30.0);
    });

    test('Transaction should deserialize correctly from API response', () {
      final json = {
        'id': 'txn_123',
        'amount': '50.00',
        'method': 'card',
        'status': 'completed',
        'transaction_id': 'stripe_txn_456',
        'payment_date': '2024-01-15T10:30:00Z',
        'refund_amount': '0.00',
        'refund_reason': null,
        'created_at': '2024-01-15T10:30:00Z',
        'appointment': {
          'id': 'apt_789',
          'user_id': 'user_123',
          'salon_id': 'salon_456',
          'staff_id': 'staff_789',
          'start_at': '2024-01-15T10:00:00Z',
          'end_at': '2024-01-15T11:00:00Z',
          'status': 'completed',
          'notes': 'Regular haircut',
          'total_price': '50.00',
          'duration': 60,
          'special_requests': null,
          'cancellation_reason': null,
          'cancelled_at': null,
          'cancelled_by': null,
          'createdAt': '2024-01-10T09:00:00Z',
          'updatedAt': '2024-01-15T11:00:00Z',
          'user': {
            'id': 'user_123',
            'name': 'John Doe',
            'email': 'john@example.com',
            'phone': '+1234567890',
            'avatar': null
          },
          'staff': {
            'id': 'staff_789',
            'name': 'Jane Smith',
            'avatar': null
          },
          'services': [
            {
              'id': 'service_123',
              'name': 'Hair Cut',
              'price': '50.00',
              'duration': 60,
              'appointment_services': {
                'createdAt': '2024-01-10T09:00:00Z',
                'updatedAt': '2024-01-10T09:00:00Z',
                'service_id': 'service_123',
                'appointment_id': 'apt_789'
              }
            }
          ]
        }
      };
      
      final transaction = Transaction.fromJson(json);
      expect(transaction.id, 'txn_123');
      expect(transaction.amount, 50.0);
      expect(transaction.method, 'card');
      expect(transaction.status, 'completed');
      expect(transaction.transactionId, 'stripe_txn_456');
      expect(transaction.paymentDate, '2024-01-15T10:30:00Z');
      expect(transaction.refundAmount, 0.0);
      expect(transaction.refundReason, null);
      expect(transaction.createdAt, '2024-01-15T10:30:00Z');
      expect(transaction.appointment.id, 'apt_789');
      expect(transaction.appointment.user.name, 'John Doe');
      expect(transaction.appointment.staff.name, 'Jane Smith');
      expect(transaction.appointment.services.length, 1);
      expect(transaction.appointment.services.first.name, 'Hair Cut');
    });
  });
} 