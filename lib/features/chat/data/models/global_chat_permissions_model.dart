class GlobalChatPermissionsModel {
  const GlobalChatPermissionsModel({required this.canSendLinks});

  factory GlobalChatPermissionsModel.fromJson(Map<String, dynamic> json) =>
      GlobalChatPermissionsModel(
        canSendLinks: json['canSendLinks'] as bool? ?? false,
      );

  final bool canSendLinks;
}
