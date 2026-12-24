import 'package:dio/dio.dart';

import '../../../utils/data_state.dart';

abstract class ApiServices {
  Future<DataState<Map<String, dynamic>>> adminLogin({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> signup({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> addBooking({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> getBookingsByUserId({
    required String userId,
  });

  Future<DataState<Map<String, dynamic>>> updateBookingStatus({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> cancelBooking({
    required int bookingId,
    required String remark,
  });

  Future<DataState<Map<String, dynamic>>> getWalletByUserId({
    required String userId,
  });

  Future<DataState<Map<String, dynamic>>> adminVerifyOtp({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> adminResendOtp({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> adminForgotPassword({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> adminVerifyResetOtp({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> adminResetPassword({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> registerVehicle({
    required FormData data,
  });

  Future<DataState<Map<String, dynamic>>> searchVehicles({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> getVehiclesByUserId({
    required String userId,
  });

  Future<DataState<Map<String, dynamic>>> getVehicleById({
    required String vehicleId,
  });

  Future<DataState<Map<String, dynamic>>> getVehicleMasterData();

  Future<DataState<Map<String, dynamic>>> addVehicleRate({
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> updateVehicleRate({
    required int vehicleId,
    required Map<String, dynamic> data,
  });

  Future<DataState<Map<String, dynamic>>> getVehicleRatesByOwnerId({
    required String ownerId,
  });
}
