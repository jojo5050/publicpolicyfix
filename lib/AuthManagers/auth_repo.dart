import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/cupertino.dart';

import 'api_services.dart';

class AuthRepo with ApiServices{
  Future<Response?> register(Map<String, String> credentials) async {
    Response? response = await apiPostRequests("/register", credentials);

    if (response != null) {
      return response;
    }

    return null;
  }

  Future<Response?> login(Map<String, String> credentials) async {
    Response? response = await apiPostRequests("/login", credentials);

    if (response != null) {
      return response;
    }

    return null;
  }

  Future<Response?> getUser() async {
    Response? response = await apiGetRequests("/user/profile");

    if (response != null) {
      return response;
    }

    return null;
  }

  Future<Response?> getPolicyList() async {
    Response? response = await apiGetRequests("/policies");

    if (response != null) {
      return response;
    }

    return null;
  }

  Future<Response?> getMyPolicies() async {
    Response? response = await apiGetRequests("/policies/mine");

    if (response != null) {
      return response;
    }

    return null;
  }



  Future<Response?> submitPolicy({
    required String title,
    required String category,
    required String targetScope,
    required String country,
    String? targetStateText,
    String? targetLgaText,
    required String description,
    File? attachment,
  }) async {
    try {
      var formData = dio.FormData.fromMap({
        'title': title,
        'category': category,
        'target_scope': targetScope,
        'country': country, // Matches the backend 'country' validation rule
        if (targetStateText != null && targetStateText.isNotEmpty) 'target_state_text': targetStateText,
        if (targetLgaText != null && targetLgaText.isNotEmpty) 'target_lga_text': targetLgaText,
        'description': description,
      });

      if (attachment != null) {
        formData.files.add(MapEntry(
          'attachment',
          await dio.MultipartFile.fromFile(attachment.path, filename: attachment.path.split('/').last),
        ));
      }

        final response = await apiImageUpload("/policies", formData);
      return response;
    } catch (e) {
      print("Submit Policy Error: $e");
      return null;
    }
  }

  Future<Response?> getPostCategories() async {
    try {
      Response? response = await apiGetRequests("/posts/categories");
      if (response != null) {
        return response;
      }
    } catch (e) {
      debugPrint("getPostCategories error: $e");
    }
    return null;
  }

  Future<Response?> getPosts({
    String? category,
    String? country,
    String? search,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (country != null && country.isNotEmpty) {
        queryParams['country'] = country;
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final queryString = Uri(queryParameters: queryParams).query;
      Response? response = await apiGetRequests("/posts?$queryString");
      if (response != null) {
        return response;
      }
    } catch (e) {
      debugPrint("getPosts error: $e");
    }
    return null;
  }

  Future<Response?> getPostDetail(String slugOrId) async {
    try {
      Response? response = await apiGetRequests("/posts/$slugOrId");
      if (response != null) {
        return response;
      }
    } catch (e) {
      debugPrint("getPostDetail error: $e");
    }
    return null;
  }



}