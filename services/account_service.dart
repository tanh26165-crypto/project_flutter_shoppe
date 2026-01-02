
import 'dart:io';

import 'package:project4/models/dto/Request/change_password_dto.dart';
import 'package:project4/models/entities/address.dart';
import 'package:project4/models/entities/user.dart';
import 'package:project4/services/api_base.dart';
import 'package:project4/services/safe_request.dart';
import 'package:shared_preferences/shared_preferences.dart';



class AccountService{
  final ApiBase api;
   static final AccountService _instance = AccountService._internal(ApiBase());
  factory AccountService() => _instance;

  AccountService._internal(this.api);


Future<User> getProfile() async {
  return await safeRequest<User>((headers) async {
    final res = await api.get(
      "/account",
      headers: headers,
    );

    if (res is! Map<String, dynamic>) {
      throw ApiException(
        statusCode: 500,
        message: "Invalid response format",
      );
    }

    if (res['success'] != true) {
      throw ApiException(
        statusCode: 400,
        message: res['message'] ?? "Get profile failed",
      );
    }

    if (res['data'] == null) {
      throw ApiException(
        statusCode: 404,
        message: "Profile data is empty",
      );
    }

    return User.fromJson(res['data']);
  });
}

  Future<Map<String, dynamic>> updateAddress(Address address) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.post(
        "/account/address/update",
        params: {
          'addressesJson': address.toJson().toString(),
        },
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Update address failed",
        );
      }

      return res;
    });
  }
  Future<Map<String, dynamic>> addAddress(Address address) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      await api.post("/account/address/add", params: {
      "addressesJson": "$address"
    }, headers: headers);
    });
    
  }
   Future<Map<String, dynamic>> changePassword(ChangePasswordDto changePw) async {
     return await safeRequest<Map<String, dynamic>>((headers) async {
       final res = await api.post(
         "/account/changePassword",
         body: {
           changePw.toJson().toString()
         },
         headers: headers,
       );

       if (res is! Map<String, dynamic>) {
         throw ApiException(
           statusCode: 500,
           message: "Invalid response format",
         );
       }

       if (res['success'] != true) {
         throw ApiException(
           statusCode: 400,
           message: res['message'] ?? "Change password failed",
         );
       }

       return res;
     }); 
  }
  Future<Map<String, dynamic>> getAddressById(String id) async {
    return await safeRequest<Map<String, dynamic>>((headers) async {
      final res = await api.get(
        "/account/address/$id",
        headers: headers,
      );

      if (res is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: 500,
          message: "Invalid response format",
        );
      }

      if (res['success'] != true) {
        throw ApiException(
          statusCode: 400,
          message: res['message'] ?? "Get address failed",
        );
      }

      return res;
    });
  }

  Future<void> updateProfile(String name, String phone) async {
    return await safeRequest((headers) async {
    final res = await api.post(
      '/account/update',
      headers: headers,
      params: {
        'fullName': name,
        'phoneNumber': phone,
      },
    );

    if (res['success'] != true) {
      throw Exception(res['message']);
    }
  });
  }

  Future<void> uploadAvatar(File file) async {
    return await safeRequest((headers) async {
    
    await api.upload(
      '/account/avatar',
      fileKey: 'avatar',
      file: file,
      headers: headers,
    );
  }
  );
  }
}