class ApiConfig {
  // Base API URL
  static const String baseUrl = 'https://hairvana.uplancerps.com/backend/api/v0';
  
  // API Endpoints
  static const String auth = '/salon/owner-auth';
  static const String salonProfile = '/salon/salon-profile';
  static const String appointments = '/salon/appointments';
  static const String ownerProfile='/salon/owner-profile';
  static const String clients = '/salon/clients';
  static const String earnings = '/salon/earnings';
  static const String settings = '/salon/settings';
  static const String hairstyle='/salon/hairstyle';
  static const String stylists = '/salon/stylists';
  static const String services = '/salon/services';
  static const String documents = '/salon/documents';
  
  // Authentication endpoints
  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String verify = '$auth/upload-documents';
  static const String logout = '$auth/logout';
  static const String me = '$ownerProfile/profile';
  static const String avatar='$me/avatar';
  static const String mySalon = '$salonProfile';
  static const String userProfile = '$ownerProfile/profile';
  static const String ownerProfileEndpoint = '$ownerProfile/profile';
  static const String forgotPassword = '$auth/forget-password';
  static const String resetPassword = '$auth/reset-password';
  static const String refreshToken = '$auth/refresh';
  
  // Appointment endpoints
  static const String getAppointments = '$appointments';
  static const String createAppointment = '$appointments';
  static const String updateAppointment = '$appointments';
  static const String deleteAppointment = '$appointments';
  static const String appointmentRequests = '$appointments/requests';
  static const String upcomingAppointments = '$appointments/upcoming';
  static const String pastAppointments = '$appointments/past';
  
  // Client endpoints
  static const String getClients = '$clients';
  static const String getClientsBySalon = '$clients'; // Will append /{salonId}
  static const String createClient = '$clients';
  static const String updateClient = '$clients';
  static const String deleteClient = '$clients';
  static const String clientHistory = '$clients/history';
  
  // Earnings endpoints
  static const String getEarnings = '$earnings';
  static const String getEarningsSummary = '$earnings';
  static const String getMonthlyRevenue = '/salon'; // Will append /{salonId}/monthly-revenue
  static const String getTransactionHistory = '/salon'; // Will append /{salonId}/transaction-history
  // static const String getPaidTransactionsInRange = ''; // Will append /{salonId}/paid-transactions
  // static const String getRevenue = '$earnings/revenue';
  // static const String getTransactions = '$earnings/transactions';
  // static const String exportEarnings = '$earnings/export';
  
  // Settings endpoints
  static const String getSettings = '$settings';
  static const String updateSettings = '$settings';
  static const String updateTheme = '$settings/theme';
  
  // Stylist endpoints
  static const String getStylists = '$stylists';
  static const String createStylist = '$stylists';
  static const String updateStylist = '$stylists';
  static const String deleteStylist = '$stylists';
  
  // Staff endpoints
  static const String getStaff = '/salon/staff';
  static const String getStaffBySalon = '/salon/staff/salon';
  static const String getSpecificStaff = '/salon/staff';
  static const String createStaff = '/salon/staff';
  static const String updateStaff = '/salon/staff';
  static const String deleteStaff = '/salon/staff';
  static const String getStaffStats = '/salon/staff/stats';
  
  // Staff management endpoint
  static const String getAllStaff = '/salon/staff';
  

  
  // Service endpoints
  static const String getServices = '/salon/services/salon'; // Will append /{salonId}/services
  static const String getAllAvailableServices = '/salon/services/all';
  static const String getSpecificService = '/salon/services'; // Will append /{serviceId}
  static const String createService = '/salon/services/salon'; // Will append /{salonId}/service/create
  static const String updateService = '/salon/services/salon'; // Will append /{salonId}/service/{serviceId}
  static const String deleteService = '/salon/services/salon'; // Will append /{salonId}/service/{serviceId}/remove
  static const String addExistingServiceToSalon = '/salon/services/add-to-salon';
  
  // Salon Owner endpoints
  static const String getOwnerSalons = '/salon/salons'; // Use the working endpoint
  static const String createSalon = '/salon/create';
  // hairstyles endpoints
  static const String getHairStyles = '$hairstyle'; // Will append /{salonId}/hairstyles
  static const String createHairstyle = '$hairstyle/create';
  static const String updateHairstyle = '$hairstyle/salon'; // Will append /{salonId}/hairstyle/{hairstyleId}
  static const String deleteHairstyle = '$hairstyle/salon'; // Will append /{salonId}/hairstyle/{hairstyleId}
  // Document endpoints
  static const String uploadDocument = '$documents/upload';
  static const String getDocuments = '$documents';
  static const String deleteDocument = '$documents';
  
  // Address endpoints
  static const String getSalonAddress = '/salon/address';
  static const String createSalonAddress = '/salon/address';
  static const String updateSalonAddress = '/salon/address';
  static const String deleteSalonAddress = '/salon/address';
  
  // Subscription and Payment endpoints
  static const String subscriptions = '/salon/subscription';
  static const String createPayment = '$subscriptions/payment/create-payment';
  static const String confirmPayment = '$subscriptions/payment/confirm-payment';
  static const String subscriptionPlans = '$subscriptions/plans';
  static const String currentSubscription = '$subscriptions/current';
  static const String subscriptionUsage = '$subscriptions/usage';
  static const String billingHistory = '$subscriptions/billing-history';
  
  // Support endpoints
  static const String support = '/salon/support';
  static const String supportStats = '$support/stats';
  static const String supportTickets = '$support/tickets';
  static const String supportTicketById = '$support/tickets'; // Will append /{ticketId}
  static const String supportTicketMessages = '$support/tickets'; // Will append /{ticketId}/messages
  static const String supportCategories = '$support/categories';
  
  // Device endpoints
  static const String devices = '/salon/devices';
  
  // Payment Methods endpoints - DISABLED due to potential 404 errors
  // static const String getPaymentMethods = '/salon/payment-methods';
  // static const String createPaymentMethod = '/salon/payment-methods';
  // static const String deletePaymentMethod = '/salon/payment-methods';
  
  // Upgrade/Downgrade Payment endpoints
  static const String createUpgradeIntent = '$subscriptions/payment/create-upgrade-intent';
  static const String createDowngradeIntent = '$subscriptions/payment/create-downgrade-intent';
  static const String confirmUpgrade = '$confirmPayment';
  static const String confirmDowngrade = '$confirmPayment';
  
  // Stripe Configuration
  static const String stripePublishableKey = 'pk_test_51La6GZEGesvN0ZbycWR9p50nrAwB8Qy0ttWlYy8RfOECNf6bXPOdu0kiDJOqb9TuU3K90Ar9Ty9RHBsAKrNs2dWp007mjVMr5I'; // Replace with actual key
 
  
  // API Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // API Timeout
  static const Duration timeout = Duration(seconds: 30);
  
  // API Response Codes
  static const int success = 200;
  static const int created = 201;
  static const int noContent = 204;
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int serverError = 500;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
} 