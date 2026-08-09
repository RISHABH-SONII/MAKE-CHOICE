import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class AppInterceptors extends Interceptor {
  final Dio dio;

  AppInterceptors(this.dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final authHeader = options.headers['Authorization'] ?? options.headers['authorization'];
    if (authHeader != null && authHeader.toString().isNotEmpty) {
      options.headers['x-access-token'] = authHeader;
    }
    super.onRequest(options, handler);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        handler.reject(DeadlineExceededException(err.requestOptions));
        return;
      case DioExceptionType.badResponse:
        switch (err.response?.statusCode) {
          case 400:
            String? message = "";
            String? errorMessage = "";
            try {
              message = err.response!.data["message"] ?? '';
              errorMessage = err.response!.data["data"]['Error'] ?? '';
            } catch (e) {
              debugPrint("Failed to parse 400 error response: $e");
            }

            if (message != null && message.isNotEmpty) {
              MyUtils.showToast(message: "${message}.Please choose new concern");
              handler.reject(DioException(message: message, requestOptions: err.requestOptions, error: errorMessage));
            } else {
              handler.reject(DioException(message: "", error: errorMessage, requestOptions: err.requestOptions));
            }
            return;
          case 422:
            String? message = "";
            try {
              message = err.response!.data["message"] ?? '';
            } catch (e) {
              message = "";
            }

            if (message != null && message.isNotEmpty) {
              handler.reject(DioException(message: message, requestOptions: err.requestOptions));
            } else {
              handler.reject(DioException(message: "", requestOptions: err.requestOptions));
            }
            return;

          case 401:
            String? message = "";

            try {
              message = err.response!.data["message"] ?? '';
            } catch (e) {
              debugPrint("Failed to parse 401 error response: $e");
            }

            final isLoginRequest = err.requestOptions.path.contains("auth/login");
            if (!isLoginRequest) {
              await SecureStorage().deleteSecureData("isLogin");
              await SecureStorage().deleteSecureData("token");
              Get.offAllNamed(Routes.login);
              MyUtils.showToast(message: (message != null && message.isNotEmpty) ? message : "Session Expire. Please Login Again.");
            }

            handler.reject(DioException(
              message: message,
              requestOptions: err.requestOptions,
              response: err.response,
              type: DioExceptionType.badResponse,
            ));
            return;
          case 404:
            handler.reject(NotFoundException(err.requestOptions, response: err.response));
            return;
          case 409:
            handler.reject(ConflictException(err.requestOptions, response: err.response));
            return;
          case 500:
            handler.reject(InternalServerErrorException(err.requestOptions));
            return;
        }
        break;
      case DioExceptionType.cancel:
        break;

      case DioExceptionType.badCertificate:
        // TODO: Handle this case.
        break;
      case DioExceptionType.connectionError:
        print("Network Error");
        handler.reject(DioException(message: "check internet conection", requestOptions: err.requestOptions));
        return;
      case DioExceptionType.unknown:
        handler.reject(NoInternetConnectionException(err.requestOptions));
        return;
    }

    return handler.next(err);
  }
}

class BadRequestException extends DioException {
  BadRequestException(RequestOptions r, String? message) : super(requestOptions: r);

  @override
  String toString() {
    if (message != null && message!.isNotEmpty) {
      return message!;
    }
    return message.toString();
  }
}

class InternalServerErrorException extends DioException {
  InternalServerErrorException(RequestOptions r) : super(requestOptions: r) {
    _showServerErrorDialog();
  }

  void _showServerErrorDialog() {
    Get.defaultDialog(
      title: "Server Error",
      titleStyle: AppFonts.Nunnito.copyWith(fontSize: 14),
      middleText: "An internal server error occurred. Please try again later.",
      middleTextStyle: AppFonts.Nunnito.copyWith(fontSize: 12),
      textConfirm: "OK",
      onConfirm: () {
        Get.offAllNamed(Routes.dashboard); // Navigate to dashboard
      },
    );
  }

  @override
  String toString() {
    return "Internal server error";
  }
}

class ConflictException extends DioException {
  ConflictException(RequestOptions r, {Response? response}) : super(requestOptions: r, response: response);

  @override
  String toString() {
    return "Found Conflicts";
  }
}

class UnauthorizedException extends DioException {
  UnauthorizedException(RequestOptions r) : super(requestOptions: r);

  @override
  String toString() {
    return "Unauthorized Exception";
  }
}

class NotFoundException extends DioException {
  NotFoundException(RequestOptions r, {Response? response}) : super(requestOptions: r, response: response);

  @override
  String toString() {
    return "Request Not Found";
  }
}

class NoInternetConnectionException extends DioException {
  NoInternetConnectionException(RequestOptions r) : super(requestOptions: r) {
    ValidationUtils.showNoInternetDialog();
  }

  @override
  String toString() {
    return "No Internet";
  }
}

class DeadlineExceededException extends DioException {
  DeadlineExceededException(RequestOptions r) : super(requestOptions: r) {
    _showTimeoutDialog();
  }

  void _showTimeoutDialog() {
    Get.defaultDialog(
      barrierDismissible: false,
      title: "Timeout Error",
      titleStyle: AppFonts.Nunnito.copyWith(fontSize: 18),
      middleText: "Receive timeout. Please try again later.",
      middleTextStyle: AppFonts.Nunnito.copyWith(fontSize: 14),
      textConfirm: "OK",
      onConfirm: () {
        Get.back(); // Navigate to dashboard
      },
    );
  }

  @override
  String toString() {
    return "Receive Timeout";
  }
}
