import 'package:focus_flow_flutter/features/auth/data/models/user_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_response_model.g.dart';

@JsonSerializable()
class AuthResponseModel {
  final String accessToken;
  final String refreshToken;
  final String? tokenType;
  final int id;
  final String email;
  final String fullName;
  final String role;

  const AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    this.tokenType,
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseModelToJson(this);

  UserModel toUser() {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName,
      role: role,
    );
  }
}
