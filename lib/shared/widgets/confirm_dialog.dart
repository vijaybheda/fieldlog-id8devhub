import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/core/constants/app_strings.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = AppStrings.discardConfirm,
  String cancelLabel = AppStrings.keepEditing,
  bool destructive = true,
}) async {
  final result = await AdaptiveAlertDialog.showWithResult<bool>(
    context: context,
    title: title,
    message: message,
    actionsBuilder: (dialogContext) => [
      AlertAction(
        title: cancelLabel,
        style: AlertActionStyle.cancel,
        onPressed: () => Navigator.of(dialogContext).pop(false),
      ),
      AlertAction(
        title: confirmLabel,
        style: destructive
            ? AlertActionStyle.destructive
            : AlertActionStyle.primary,
        onPressed: () => Navigator.of(dialogContext).pop(true),
      ),
    ],
  );
  return result ?? false;
}
