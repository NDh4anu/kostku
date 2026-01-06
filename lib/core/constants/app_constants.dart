class AppConstants {
  // App Info
  static const String appName = 'KostKu';
  static const String appVersion = '1.0.0';

  // Room Status
  static const String roomStatusAvailable = 'available';
  static const String roomStatusOccupied = 'occupied';
  static const String roomStatusMaintenance = 'maintenance';

  // Payment Status
  static const String paymentStatusPaid = 'paid';
  static const String paymentStatusPending = 'pending';
  static const String paymentStatusOverdue = 'overdue';

  // Room Types
  static const List<String> roomTypes = [
    'Single',
    'Double',
    'Shared',
    'Suite',
    'VIP',
  ];

  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy HH:mm';
  static const String monthYearFormat = 'MMMM yyyy';
  static const String dbDateFormat = 'yyyy-MM-dd';

  // Notification Settings
  static const int paymentReminderDays = 3; // Days before due date

  // Image Settings
  static const int imageQuality = 85;
  static const double maxImageWidth = 1024;
  static const double maxImageHeight = 1024;

  // Location Settings
  static const double checkInRadiusMeters = 100; // 100 meters radius
}
