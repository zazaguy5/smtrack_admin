import 'dart:convert';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:smtrack_admin/utils/preference.dart';
import 'package:flutter/foundation.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/refresh.dart';
import 'package:smtrack_admin/models/users.dart';
import 'package:smtrack_admin/models/login.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/models/hospitals.dart';
import 'package:smtrack_admin/models/log.dart';
import 'package:smtrack_admin/models/legacy_device.dart';
import 'package:smtrack_admin/utils/route.dart' as custom_route;

class Api {
  Api._internal() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final accessToken = await _tokenStorage.getAccessToken();
        if (accessToken != null) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
        options.baseUrl = BASE_URL;
        options.validateStatus = (status) => status != null && status < 400;
        options.headers["Content-Type"] = "application/json";
        options.connectTimeout = TimerContants.CONNECT_TIMEOUT;
        options.receiveTimeout = TimerContants.RECEIVE_TIMEOUT;
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401 && !error.requestOptions.path.contains('/auth/refresh')) {
          try {
            final newToken = await refreshToken();
            if (newToken != null) {
              final newRequest = error.requestOptions;
              newRequest.headers['Authorization'] = 'Bearer $newToken';
              newRequest.baseUrl = BASE_URL;
              newRequest.validateStatus = (status) => status != null && status < 400;
              newRequest.headers["Content-Type"] = "application/json";
              newRequest.connectTimeout = TimerContants.CONNECT_TIMEOUT;
              newRequest.receiveTimeout = TimerContants.RECEIVE_TIMEOUT;
              final response = await _dio.fetch(newRequest);
              return handler.resolve(response);
            } else {
              await _tokenStorage.clearTokens();
              custom_route.Route.navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
              return;
            }
          } catch (err) {
            await _tokenStorage.clearTokens();
            custom_route.Route.navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
            return;
          }
        }
        return handler.next(error);
      },
    ));
  }
  static final instance = Api._internal();
  // factory constructor: เรียก Api() ที่ไหนก็ได้ instance เดิมเสมอ
  factory Api() => instance;

  final Dio _dio = Dio();
  final ConfigStorage _tokenStorage = ConfigStorage();

  Future<String?> refreshToken() async {
    try {
      final String? refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) {
        throw Exception('No refresh token found');
      }
      final Response response = await _dio.post('/auth/refresh', data: {'token': refreshToken});
      Refresh token = Refresh.fromJson(json.decode(jsonEncode(response.data)));
      await _tokenStorage.saveTokens(token.data!.token!, token.data!.refreshToken!);
      return token.data!.token!;
    } on DioException catch (error) {
      if (kDebugMode) print(error.message);
      throw Exception(error);
    }
  }

  Future<Login> checkLogin(String username, String password) async {
    try {
      final Response response = await _dio.post('/auth/login', data: {'username': username, 'password': password});
      if (response.statusCode == 200) {
        Login user = Login.fromJson(json.decode(jsonEncode(response.data)));
        await _tokenStorage.saveTokens(user.data!.token!, user.data!.refreshToken!);
        await _tokenStorage.saveUser(user.data!.id!, user.data!.role!);
        return user;
      } else {
        throw Exception('Failed to login');
      }
    } on DioException catch (error) {
      if (kDebugMode) print(error.response?.data['message'] ?? error);
      throw Exception(error.response?.data['message'] ?? 'Unknown error occurred');
    }
  }

  Future<UserData?> getUser() async {
    try {
      final userId = await _tokenStorage.getUserId();
      if (userId == null) {
        throw Exception('Failed to get user data');
      }
      final Response response = await _dio.get('/auth/user/$userId');
      if (response.statusCode == 200 && response.data != null) {
        User user = User.fromJson(json.decode(jsonEncode(response.data)));
        return user.data!;
      } else {
        throw Exception('Failed to get user data');
      }
    } on DioException catch (error) {
      if (kDebugMode) print(error.message);
      throw Exception(error);
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      final Response response = await _dio.delete('/auth/user/$userId');
      if (response.statusCode! < 400) {
        return true;
      } else {
        throw Exception('Failed to delete user');
      }
    } on DioException catch (error) {
      throw Exception(error);
    }
  }

  Future<bool> register(String username, String password, String display) async {
    try {
      final Response response = await _dio.post('/auth/register', data: {
        'username': username,
        'password': password,
        'display': display,
        'wardId': 'WID-GUEST',
      });
      if (response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Failed to register');
      }
    } on DioException catch (error) {
      if (kDebugMode) print(error.message);
      throw Exception(error);
    }
  }

  Future<List<DeviceInfo>> getDevice(String ward) async {
    try {
      final Response response = await _dio.get('/log/mobile/$ward', options: Options(validateStatus: (_) => true));
      if (response.statusCode == 200) {
        MobileLog value = MobileLog.fromJson(response.data!);
        return value.data!;
      } else {
        return [];
      }
    } on DioException catch (error) {
      throw Exception(error);
    }
  }

  Future<bool> updateProbe(String probId, Probe probe) async {
    try {
      final Response response = await _dio.put('/devices/probe/$probId', data: probe.toReportPayload());
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to update probe');
      }
    } on Exception catch (error) {
      throw Exception(error);
    }
  }

  Future<bool> updateTempProbe(String probId, Probe probe) async {
    try {
      final Response response = await _dio.put('/devices/probe/$probId', data: probe.toTempPayload());
      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to update probe');
      }
    } on Exception catch (error) {
      throw Exception(error);
    }
  }

  Future<bool> updateDeviceConfig(String probId, Config config) async {
    try {
      final Response responese = await _dio.put('/devices/configs/$probId', data: config.toPayloadJson());
      if (responese.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to update config');
      }
    } on Exception catch (error) {
      throw Exception(error);
    }
  }

  Future<List<DeviceLegacyList>> getLegacyDevice(String ward) async {
    try {
      final Response response = await _dio.get('/legacy/mobile/$ward', options: Options(validateStatus: (_) => true));
      if (response.statusCode == 200) {
        DeviceLegacy value = DeviceLegacy.fromJson(response.data!);
        return value.data!;
      } else {
        return [];
      }
    } on DioException catch (error) {
      throw Exception(error);
    }
  }

  Future<DeviceId?> getDeviceById(String id) async {
    try {
      final Response response = await _dio.get('/devices/device/$id', options: Options(validateStatus: (_) => true));
      if (response.statusCode == 200) {
        Device value = Device.fromJson(response.data!);
        return value.data;
      } else {
        return null;
      }
    } on Exception catch (error) {
      throw Exception(error);
    }
  }

  Future<List<HospitalData>> getHospital() async {
    try {
      final Response response = await _dio.get('/auth/hospital');
      if (response.statusCode == 200) {
        Hospital value = Hospital.fromJson(json.decode(jsonEncode(response.data)));
        return value.data ?? [];
      } else {
        return [];
      }
    } on Exception catch (error) {
      throw Exception(error);
    }
  }

  Future<DeviceId?> getDeviceConfig(String id) async {
    try {
      final Response response = await _dio.get('/devices/configs/$id', options: Options(validateStatus: (_) => true));
      if (response.statusCode == 200) {
        Device value = Device.fromJson(response.data);
        return value.data;
      } else {
        return null;
      }
    } on Exception catch (error) {
      throw Exception(error);
    }
  }
}
