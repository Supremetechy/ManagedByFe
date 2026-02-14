class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:3000/api';
  static const int apiTimeout = 30; // seconds
  
  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Property Types
  static const List<String> propertyTypes = [
    'Apartment',
    'House',
    'Condo',
    'Townhouse',
    'Commercial',
    'Studio',
  ];
  
  // Maintenance Status
  static const List<String> maintenanceStatuses = [
    'Pending',
    'In Progress',
    'Completed',
    'Cancelled',
  ];
  
  // Maintenance Priority
  static const List<String> maintenancePriorities = [
    'Low',
    'Medium',
    'High',
    'Urgent',
  ];
  
  // Payment Status
  static const List<String> paymentStatuses = [
    'Pending',
    'Paid',
    'Overdue',
    'Cancelled',
  ];
  
  // Lease Status
  static const List<String> leaseStatuses = [
    'Active',
    'Expired',
    'Terminated',
    'Pending',
  ];
}
