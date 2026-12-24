class ApiUrlsConstant {
  static String baseUrl = 'http://apin.dakbee.com';
  static const String login = '/api/Account/login';
  static const String signup = '/api/Account/signup';
  static const String addBooking = '/api/Booking/AddBooking';
  static const String bookingListByUserId = '/api/Booking/BookingListbyUserId';
  static const String cancelBooking = '/api/Booking/CancelBooking';
  static const String updateBookingStatus =
      '/api/Booking/update-booking-status';
  static const String walletByUserId = '/api/Wallet/GetWalletByUserId';
  static const String adminVerifyOtp = '/api/admin/auth/verify-otp';
  static const String adminResendOtp = '/api/admin/auth/resend-otp';
  static const String adminForgotPassword = '/api/admin/auth/forgot-password';
  static const String adminVerifyResetOtp = '/api/admin/auth/verify-reset-otp';
  static const String adminResetPassword = '/api/admin/auth/reset-password';
  static const String vehicleRegister = '/api/Vehicle/register';
  static const String vehicleSearch = '/api/Vehicle/search-by-location';
  static const String vehiclesByUserId = '/api/Vehicle/GetVehiclesByUserId';
  static const String vehicleById = '/api/Vehicle/GetVehicleById';
  static const String addVehicleRate = '/api/Vehicle/AddVehicleRate';
  static const String updateVehicleRate = '/api/Vehicle/UpdateVehicleRate';
  static const String vehicleRateByOwnerId =
      '/api/Vehicle/GetVehicleRateByOwnerId';
  static const String vehicleMasterData = '/api/Driver/vehicle-types';
}
