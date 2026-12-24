import 'package:dio/dio.dart';
import '../../../constants/api_url_constants.dart';
import '../../../helper/network_exception.dart';
import '../../../utils/data_state.dart';
import 'api_services.dart';
import 'dio_client.dart';

class ApiImpl extends ApiServices {
  final Dio _dio = DioClient.instance.dio;

  @override
  Future<DataState<Map<String, dynamic>>> adminLogin({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.login, data, skipAuth: true);
  }

  @override
  Future<DataState<Map<String, dynamic>>> signup({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.signup, data, skipAuth: true);
  }

  @override
  Future<DataState<Map<String, dynamic>>> addBooking({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.addBooking, FormData.fromMap(data));
  }

  @override
  Future<DataState<Map<String, dynamic>>> getBookingsByUserId({
    required String userId,
  }) async {
    try {
      final response = await _dio.get(
        ApiUrlsConstant.bookingListByUserId,
        queryParameters: {'userId': userId},
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> updateBookingStatus({
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _dio.post(
        ApiUrlsConstant.updateBookingStatus,
        data: data,
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> cancelBooking({
    required int bookingId,
    required String remark,
  }) async {
    try {
      final response = await _dio.put(
        ApiUrlsConstant.cancelBooking,
        queryParameters: {'Id': bookingId, 'Remark': remark},
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> getWalletByUserId({
    required String userId,
  }) async {
    try {
      final response = await _dio.get(
        ApiUrlsConstant.walletByUserId,
        queryParameters: {'userId': userId},
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> adminVerifyOtp({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.adminVerifyOtp, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> adminResendOtp({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.adminResendOtp, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> adminForgotPassword({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.adminForgotPassword, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> adminVerifyResetOtp({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.adminVerifyResetOtp, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> adminResetPassword({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.adminResetPassword, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> registerVehicle({
    required FormData data,
  }) async {
    try {
      final response = await _dio.post(
        ApiUrlsConstant.vehicleRegister,
        data: data,
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> searchVehicles({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.vehicleSearch, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> getVehiclesByUserId({
    required String userId,
  }) async {
    try {
      final response = await _dio.get(
        ApiUrlsConstant.vehiclesByUserId,
        queryParameters: {'userId': userId},
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> getVehicleById({
    required String vehicleId,
  }) async {
    try {
      final response = await _dio.get(
        ApiUrlsConstant.vehicleById,
        queryParameters: {'id': vehicleId},
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> addVehicleRate({
    required Map<String, dynamic> data,
  }) {
    return _post(ApiUrlsConstant.addVehicleRate, data);
  }

  @override
  Future<DataState<Map<String, dynamic>>> updateVehicleRate({
    required int vehicleId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _dio.put(
        ApiUrlsConstant.updateVehicleRate,
        queryParameters: {'vehicleId': vehicleId},
        data: data,
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> getVehicleRatesByOwnerId({
    required String ownerId,
  }) async {
    try {
      final response = await _dio.get(
        ApiUrlsConstant.vehicleRateByOwnerId,
        queryParameters: {'id': ownerId},
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  @override
  Future<DataState<Map<String, dynamic>>> getVehicleMasterData() async {
    try {
      final response = await _dio.get(ApiUrlsConstant.vehicleMasterData);
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (error) {
      return DataFailed(error: error.toString());
    }
  }

  Future<DataState<Map<String, dynamic>>> _post(
    String path,
    Object data, {
    bool skipAuth = false,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        options: Options(extra: {'skipAuth': skipAuth}),
      );
      return DataSuccess(_asMap(response.data));
    } on DioException catch (error) {
      final exception = NetworkException.fromDioException(error);
      return DataFailed(
        error: exception.message,
        errorCode: exception.statusCode,
      );
    } catch (_) {
      return const DataFailed(error: 'Something went wrong');
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List) return {'data': data};
    return {};
  }
}
