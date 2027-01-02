import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/custom_button.dart';

import '../../../../core/widgets/custom_text_form_field.dart';

class InternalGameCancelDialogWidget extends StatefulWidget {
  const InternalGameCancelDialogWidget({super.key});
  @override
  State<InternalGameCancelDialogWidget> createState() =>
      InternalGameCancelDialogWidgetState();
}

class InternalGameCancelDialogWidgetState
    extends State<InternalGameCancelDialogWidget> {
  final reason = TextEditingController();
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('internal_games.cancel'.tr(context: context)),
    content: CustomTextFormField(
      controller: reason,
      hintText: 'internal_games.reason'.tr(context: context),
    ),
    actions: [
      CustomButton(
        text: 'internal_games.cancel'.tr(context: context),
        onTap: () => Navigator.of(context).pop(reason.text),
      ),
    ],
  );
}
