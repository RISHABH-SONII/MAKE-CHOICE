import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class AppInterceptors extends Interceptor {
  final Dio dio;

  AppInterceptors(this.dio);

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw DeadlineExceededException(err.requestOptions);
      case DioExceptionType.badResponse:
        switch (err.response?.statusCode) {
          case 400:
            String? message = "";
            String? errorMessage = "";
            try {
              message = err.response!.data["message"] ?? '';
              errorMessage = err.response!.data["data"]['Error'] ?? '';
            } catch (e) {
              message = message;
            }

            if (message != null && message.isNotEmpty) {
              MyUtils.showToast(message: "${message}.Please choose new concern");
              throw DioException(message: message, requestOptions: err.requestOptions, error: errorMessage);
            } else {
              throw DioException(message: "", error: errorMessage, requestOptions: err.requestOptions);
            }
          case 422:
            String? message = "";
            try {
              message = err.response!.data["message"] ?? '';
            } catch (e) {
              message = "";
            }

            if (message != null && message.isNotEmpty) {
              throw DioException(message: message, requestOptions: err.requestOptions);
            } else {
              throw DioException(message: "", requestOptions: err.requestOptions);
            }

          case 401:
            String? message = "";

            try {
              message = err.response!.data["message"] ?? '';
              if (err.response?.statusMessage == "UNAUTHORIZED") {
                await SecureStorage().deleteSecureData("isLogin");
                await SecureStorage().deleteSecureData("token");
                Get.offAllNamed(Routes.login);
                MyUtils.showToast(message: message ?? "Session Expire. PLease Login Again.");
              }
            } catch (e) {
              message = message;
            }

            if (message != null && message.isNotEmpty) {
              throw DioException(message: message, requestOptions: err.requestOptions);
            } else {
              throw DioException(message: message, requestOptions: err.requestOptions);
            }
          case 404:
            //throw NotFoundException(err.requestOptions);
            String? message = err.response?.data["error"];
            if (message != null) {
              // Show a toast if the conflict error is due to email already existing
              MyUtils.showToast(message: "Info :" + "${message}");
            }
            throw NotFoundException(err.requestOptions);
          case 409:
            String? status = err.response?.data["status"];
            String? message = err.response?.data["message"];
            ;
            if (message != null) {
              // Show a toast if the conflict error is due to email already existing
              MyUtils.showToast(message: "Info :" + "${message}");
            }
            throw ConflictException(err.requestOptions);
          case 500:
            throw InternalServerErrorException(err.requestOptions);
        }
        break;
      case DioExceptionType.cancel:
        break;

      case DioExceptionType.badCertificate:
        // TODO: Handle this case.
        break;
      case DioExceptionType.connectionError:
        print("Network Error");
        throw DioException(message: "check internet conection", requestOptions: err.requestOptions);
        break;
      case DioExceptionType.unknown:
        throw NoInternetConnectionException(err.requestOptions);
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
  ConflictException(RequestOptions r) : super(requestOptions: r) {
    _showConflictDialog();
  }

  void _showConflictDialog() {
    MyUtils.showToast(
      backgroundColor: Colors.white,
      textColor: Colors.black,
      message: "Conflict Exception. PLease try again later.",
    );
    Get.offAllNamed(Routes.dashboard);
  }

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
  NotFoundException(RequestOptions r) : super(requestOptions: r);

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
