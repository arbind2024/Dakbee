import 'package:dio/dio.dart';

import '../di/injector.dart';
import '../services/remote/network/api_impl.dart';
import '../utils/data_state.dart';

class AppRepository {
  final ApiImpl _apiImpl = injector<ApiImpl>();

  Future<DataState<Map<String, dynamic>>> adminLogin({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.adminLogin(data: data);
  }

  Future<DataState<Map<String, dynamic>>> signup({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.signup(data: data);
  }

  Future<DataState<Map<String, dynamic>>> addBooking({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.addBooking(data: data);
  }

  Future<DataState<Map<String, dynamic>>> getBookingsByUserId({
    required String userId,
  }) {
    return _apiImpl.getBookingsByUserId(userId: userId);
  }

  Future<DataState<Map<String, dynamic>>> updateBookingStatus({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.updateBookingStatus(data: data);
  }

  Future<DataState<Map<String, dynamic>>> cancelBooking({
    required int bookingId,
    required String remark,
  }) {
    return _apiImpl.cancelBooking(bookingId: bookingId, remark: remark);
  }

  Future<DataState<Map<String, dynamic>>> getWalletByUserId({
    required String userId,
  }) {
    return _apiImpl.getWalletByUserId(userId: userId);
  }

  Future<DataState<Map<String, dynamic>>> adminVerifyOtp({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.adminVerifyOtp(data: data);
  }

  Future<DataState<Map<String, dynamic>>> adminResendOtp({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.adminResendOtp(data: data);
  }

  Future<DataState<Map<String, dynamic>>> adminForgotPassword({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.adminForgotPassword(data: data);
  }

  Future<DataState<Map<String, dynamic>>> adminVerifyResetOtp({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.adminVerifyResetOtp(data: data);
  }

  Future<DataState<Map<String, dynamic>>> adminResetPassword({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.adminResetPassword(data: data);
  }

  Future<DataState<Map<String, dynamic>>> registerVehicle({
    required FormData data,
  }) {
    return _apiImpl.registerVehicle(data: data);
  }

  Future<DataState<Map<String, dynamic>>> searchVehicles({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.searchVehicles(data: data);
  }

  Future<DataState<Map<String, dynamic>>> getVehiclesByUserId({
    required String userId,
  }) {
    return _apiImpl.getVehiclesByUserId(userId: userId);
  }

  Future<DataState<Map<String, dynamic>>> getVehicleById({
    required String vehicleId,
  }) {
    return _apiImpl.getVehicleById(vehicleId: vehicleId);
  }

  Future<DataState<Map<String, dynamic>>> getVehicleMasterData() {
    return _apiImpl.getVehicleMasterData();
  }

  Future<DataState<Map<String, dynamic>>> addVehicleRate({
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.addVehicleRate(data: data);
  }

  Future<DataState<Map<String, dynamic>>> updateVehicleRate({
    required int vehicleId,
    required Map<String, dynamic> data,
  }) {
    return _apiImpl.updateVehicleRate(vehicleId: vehicleId, data: data);
  }

  Future<DataState<Map<String, dynamic>>> getVehicleRatesByOwnerId({
    required String ownerId,
  }) {
    return _apiImpl.getVehicleRatesByOwnerId(ownerId: ownerId);
  }
}
