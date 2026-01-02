import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project4/services/api_base.dart';
import 'package:project4/services/safe_request.dart';

class AddressService {
  final ApiBase api; // Thay bằng URL của bạn
   static final AddressService _instance = AddressService._internal(ApiBase());
  factory AddressService() => _instance;

  AddressService._internal(this.api);

  Future<List<Map<String, dynamic>>> getProvinces() async {
    try {
      final data =  await api.get("/ghn/provinces");
      if (data != null) {
        final provinces = data['data'] as List? ?? data as List? ?? [];
        return provinces.map((p) => p as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error loading provinces: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getDistricts(String provinceId) async {
    try {
      final data = await api.post("/ghn/districts", params : {'provinceId': provinceId});

      
      if (data != null) {
        final districts = data['data'] as List? ?? data as List? ?? [];
        return districts.map((d) => d as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error loading districts: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getWards(String districtId) async {
    try {
      final data = await api.post("/ghn/wards", params : {'districtId': districtId});
      if (data != null) {
        final wards = data['data'] as List? ?? data as List? ?? [];
        return wards.map((w) => w as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error loading wards: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addAddress(
    Map<String, dynamic> address,
  ) async {
    try {
      return await safeRequest<Map<String, dynamic>>((headers) async {
        final res = await api.post(
          "/account/address/add",
          params: {
            'addressesJson': jsonEncode(address),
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
            message: res['message'] ?? "Add address failed",
          );
        }

        return res;
      });
    } catch (e) {
      print('Error adding address: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateAddress(
    Map<String, dynamic> address,
  ) async {
    try {
      return await safeRequest<Map<String, dynamic>>((headers) async {
        final res = await api.post(
          "/account/address/update",
          params: {
            'addressesJson': address.toString(),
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
    } catch (e) {
      print('Error updating address: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getAddressById(
    String addressId,
  ) async {
    try {
      return await safeRequest<Map<String, dynamic>>((headers) async {
        final res = await api.get(
          "/account/address/$addressId",
          headers: headers,
        );

        if (res is! Map<String, dynamic>) {
          throw ApiException(
            statusCode: 500,
            message: "Invalid response format",
          );
        }

        return res;
      });
    } catch (e) {
      print('Error fetching address by ID: $e');
      return {};
    }
  }
  
}