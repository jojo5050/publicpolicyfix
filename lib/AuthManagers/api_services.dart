
import 'dart:io';
import 'dart:convert' as convert;

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../ConstantManager/constants.dart';
import '../Utils/localstorage.dart';
import '../Utils/navigation_service.dart';

mixin ApiServices{

  static final Map<String, String> _requestHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',

  };

  Future<Dio> getDio() async {
    Dio dio;
    String baseUrl = Constants.baseUrl;

    BaseOptions options = BaseOptions(
      baseUrl: baseUrl,
      headers: _requestHeaders,
      connectTimeout: const Duration(milliseconds: 200000),
      receiveTimeout: const Duration(milliseconds: 200000),
    );

    dio = Dio(options);
    (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
        (HttpClient client) {
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ),
    );

    return dio;
  }

  Future<Response?> apiPostRequests(
      String endPoint, Map<String, dynamic> credentials,
      {Map<String, dynamic>? header}) async {
    try {
      header ??= {};
      Dio dio = await getDio();
      Response response = await dio.post(endPoint,
          data: credentials,
          options: Options(headers: {
            "Authorization": "Bearer " + await getAuthToken(),
            ...header
          }));
      return response;
    } on DioError catch (e) {
      debugPrint("e.toString()");
      print(e.toString());

      return e.response;
    }
  }

  Future<Response?> apiGetRequests(String endPoint) async {
    try {
      Dio dio = await getDio();
      Response response = await dio.get(endPoint,
          options: Options(
              headers: {"Authorization": "Bearer " + await getAuthToken()}));

      return response;
    } on DioError catch (e) {
      return catchError(e);
    }
  }

  Future<Response?> apiDeleteRequests(String endPoint) async {
    try {
      Dio dio = await getDio();
      Response response = await dio.delete(endPoint,
          options: Options(
              headers: {"Authorization": "Bearer " + await getAuthToken()}));
      return response;
    } on DioError catch (e) {
      return catchError(e);
    }
  }

  Future<Response?> apiImageUpload(String endPoint, FormData formdata) async {
    try {
      Dio dio = await getDio();
      final response = await dio.post(endPoint,
          data: formdata,
          options: Options(
              headers: {"Authorization": "Bearer " + await getAuthToken()}));
      return response;
    } on DioError catch (e) {
      return catchError(e);
    }
  }

  Future<Map<String, dynamic>?> apiUploadPutRequests(
      String endPoint, FormData credentials) async {
    try {
      // print(credentials.files);
      Dio dio = await getDio();
      final response = await dio.post(endPoint,
          data: credentials,
          options: Options(
              headers: {"Authorization": "Bearer " + await getAuthToken()}));
      return convert.json.decode(response.toString());
    } on DioError catch (e) {
      print(e);
      return catchError(e);
    }
  }

  catchError(DioError e) {
    if (e.message.toString().contains("SocketException")) {
      throw ({
        "status": "error",
        "message": "Network Error! Check your internet connection."
      });
    }

    if (e.message.toString().contains("timed out")) {
      throw ({"status": "error", "message": "Connection timeout."});
    }

    if (e.message.toString().contains("CONNECT_TIMEOUT")) {
      return {"status": "error", "message": "Connection timeout."};
    }

    if (e.message.runtimeType.toString() == "String") {
      return {"status": "error", "message": e.message};
    }

    if (e.response?.statusCode == 422) {
      return {
        "status": "error",
        "message": e.response?.data?["data"],
      };
    }

    if (e.response != null) {
      checkForExpiredToken(e);

      return {
        "status": "error",
        "message": e.response?.data,
      };
    } else {
      return {
        "status": "error",
        "message": "Error connecting to network!",
      };
    }
  }

  Future<String> getAuthToken() async {
    String? accessToken = await LocalStorage().fetch("token");

    if (accessToken != null) {
      return accessToken;
    }

    return "";
  }

  checkForExpiredToken(DioError e) {
    if (e.response != null &&
        e.response!.data.runtimeType.toString().toLowerCase().contains("map")) {
      if (e.response!.data["message"]
          .toString()
          .toLowerCase()
          .contains("unauthenticated")) {
        GetIt locator = GetIt.instance;
        final NavigationService navigationService =
        locator<NavigationService>();
        navigationService.logOut();
      }
    }
  }
}