import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../core/network/api_service.dart';
import '../../../core/services/storage_service.dart';

class AuthRepository {
  final ApiService _apiService;
  final StorageService _storageService;
  String? lastErrorCode;

  AuthRepository(this._apiService, this._storageService);

  Future<bool> login(String phone) async {
    lastErrorCode = null;
    try {
      final response = await _apiService.login(phone);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      if (e is DioException &&
          (e.response?.statusCode == 404 ||
              e.response?.statusCode == 403 ||
              (e.response?.data is Map &&
                  e.response?.data['code'] == 'USER_NOT_FOUND'))) {
        lastErrorCode = 'USER_NOT_FOUND';
      }
      return false;
    }
  }

  Future<bool> registerPassenger({required String phone, required String name, String? age}) async {
    try {
      final response = await _apiService.registerPassenger(phone: phone, name: name, age: age);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    try {
      final response = await _apiService.verifyOtp(phone, otp);
      if (response.statusCode == 200) {
        final token = response.data['token'];
        final user = response.data['user'];
        if (token != null) {
          await _storageService.saveToken(token);
        }
        if (user != null) {
          if (user['id'] != null) {
            await _storageService.saveUserId(user['id']);
          }
          if (user['phone'] != null) {
            await _storageService.saveUserPhone(user['phone']);
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getStoredToken() async {
    return await _storageService.getToken();
  }
}
