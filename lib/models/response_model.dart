import 'package:ecomace_app/models/users_model.dart';

class AuthResponseModel {
  final bool status;
  final String message;
  final UserModel? user;
  final String? token;

  const AuthResponseModel({
    required this.status,
    required this.message,
    this.user,
    this.token,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      status: json['status'] as bool,
      message: json['message'] as String,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      token: json['token'] as String?,
    );
  }
}