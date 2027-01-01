import 'package:json_annotation/json_annotation.dart';

part 'firebase_auth_request_body.g.dart';

@JsonSerializable(includeIfNull: false)
class FirebaseAuthRequestBody {
  const FirebaseAuthRequestBody({
    required this.idToken,
    this.fullName,
    this.restoreAccount = false,
    this.squadPromoCode,
  });

  final String idToken;
  final String? fullName;
  final bool restoreAccount;
  final String? squadPromoCode;

  factory FirebaseAuthRequestBody.fromJson(Map<String, dynamic> json) =>
      _$FirebaseAuthRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$FirebaseAuthRequestBodyToJson(this);
}
