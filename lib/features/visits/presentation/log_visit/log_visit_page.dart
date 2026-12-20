import 'dart:async';
import 'dart:io';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_radius.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/utils/visit_formatters.dart';
import 'package:field_log/features/visits/data/photos/visit_photo_store.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_log/features/visits/presentation/log_visit/bloc/log_visit_cubit.dart';
import 'package:field_log/features/visits/presentation/log_visit/bloc/log_visit_state.dart';
import 'package:field_log/features/visits/presentation/log_visit/widgets/outcome_selector.dart';
import 'package:field_log/features/visits/presentation/log_visit/widgets/photo_source_sheet.dart';
import 'package:field_log/shared/widgets/app_date_picker.dart';
import 'package:field_log/shared/widgets/app_icon.dart';
import 'package:field_log/shared/widgets/app_primary_button.dart';
import 'package:field_log/shared/widgets/app_text_field.dart';
import 'package:field_log/shared/widgets/confirm_dialog.dart';

class LogVisitPage extends StatelessWidget {
  const LogVisitPage({this.existing, super.key});

  final Visit? existing;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LogVisitCubit(
        repository: context.read<VisitRepository>(),
        existing: existing,
      ),
      child: _LogVisitView(existing: existing),
    );
  }
}

class _LogVisitView extends StatefulWidget {
  const _LogVisitView({this.existing});

  final Visit? existing;

  @override
  State<_LogVisitView> createState() => _LogVisitViewState();
}

class _LogVisitViewState extends State<_LogVisitView> {
  late final TextEditingController _shop = TextEditingController(
    text: widget.existing?.shopName.value ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.existing?.note?.value ?? '',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<LogVisitCubit>().recoverLostPhoto());
      }
    });
  }

  @override
  void dispose() {
    _shop.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null || !mounted) {
      return;
    }
    await context.read<LogVisitCubit>().addPhoto(source);
  }

  Future<void> _handlePhotoIssue(PhotoPickIssue issue) async {
    context.read<LogVisitCubit>().clearPhotoIssue();
    if (issue.kind == PhotoPickIssueKind.failed) {
      AdaptiveSnackBar.show(
        context,
        message: AppStrings.photoPickFailed,
        type: AdaptiveSnackBarType.error,
      );
      return;
    }
    final isGallery = issue.source == ImageSource.gallery;
    final openSettings = await showConfirmDialog(
      context: context,
      title: AppStrings.photoPermissionTitle,
      message: isGallery
          ? AppStrings.galleryPermissionMessage
          : AppStrings.cameraPermissionMessage,
      confirmLabel: issue.kind == PhotoPickIssueKind.blocked
          ? AppStrings.openSettings
          : AppStrings.retry,
      cancelLabel: AppStrings.cancel,
      destructive: false,
    );
    if (!openSettings || !mounted) {
      return;
    }
    if (issue.kind == PhotoPickIssueKind.blocked) {
      await openAppSettings();
      return;
    }
    if (issue.source != null) {
      await context.read<LogVisitCubit>().addPhoto(issue.source!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LogVisitCubit, LogVisitState>(
      listenWhen: (prev, next) =>
          prev.status != next.status || prev.photoIssue != next.photoIssue,
      listener: (context, state) {
        if (state.status is LogVisitSaved) {
          Navigator.of(context).pop(true);
        } else if (state.status is LogVisitSaveFailed) {
          AdaptiveSnackBar.show(
            context,
            message: AppStrings.saveFailed,
            type: AdaptiveSnackBarType.error,
          );
        } else if (state.photoIssue != null) {
          unawaited(_handlePhotoIssue(state.photoIssue!));
        }
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) {
            return;
          }
          final state = context.read<LogVisitCubit>().state;
          if (!state.isDirty && widget.existing == null) {
            if (context.mounted) {
              Navigator.of(context).pop();
            }
            return;
          }
          final discard = await showConfirmDialog(
            context: context,
            title: AppStrings.discardTitle,
            message: AppStrings.discardMessage,
          );
          if (discard && context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: AdaptiveScaffold(
          appBar: AdaptiveAppBar(
            title: widget.existing == null
                ? AppStrings.logVisitTitle
                : AppStrings.editVisitTitle,
            useNativeToolbar: true,
          ),
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: BlocBuilder<LogVisitCubit, LogVisitState>(
              builder: (context, state) {
                final isSubmitting = state.status is LogVisitSubmitting;
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: AppSpacing.screenPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _FieldLabel(
                              icon: AppIcons.store,
                              label: '${AppStrings.shopNameLabel} *',
                            ),
                            AppTextField(
                              label: AppStrings.shopNameLabel,
                              hint: AppStrings.shopNameHint,
                              controller: _shop,
                              onChanged: context
                                  .read<LogVisitCubit>()
                                  .shopNameChanged,
                              errorText: state.shopNameError,
                              textInputAction: TextInputAction.next,
                            ),
                            AppSpacing.sectionGap,
                            _FieldLabel(
                              icon: AppIcons.calendar,
                              label: AppStrings.visitDateLabel,
                            ),
                            VisitDateField(
                              label: VisitFormatters.dayHeader(state.visitDate),
                              onTap: () async {
                                final picked = await showAppDatePicker(
                                  context: context,
                                  initialDate: state.visitDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 1),
                                  ),
                                );
                                if (picked != null && context.mounted) {
                                  context
                                      .read<LogVisitCubit>()
                                      .visitDateChanged(picked);
                                }
                              },
                            ),
                            AppSpacing.sectionGap,
                            _FieldLabel(
                              icon: AppIcons.check,
                              label: AppStrings.outcomeLabel,
                            ),
                            OutcomeSelector(
                              selected: state.outcome,
                              errorText: state.outcomeError,
                              onSelected: context
                                  .read<LogVisitCubit>()
                                  .outcomeSelected,
                            ),
                            AppSpacing.sectionGap,
                            _FieldLabel(
                              icon: AppIcons.edit,
                              label: AppStrings.noteLabel,
                            ),
                            AppTextField(
                              label: AppStrings.noteLabel,
                              hint: AppStrings.noteHint,
                              controller: _note,
                              onChanged: context
                                  .read<LogVisitCubit>()
                                  .noteChanged,
                              errorText: state.noteError,
                              maxLines: 4,
                            ),
                            AppSpacing.sectionGap,
                            _FieldLabel(
                              icon: AppIcons.camera,
                              label: AppStrings.photosLabel,
                            ),
                            AdaptiveButton(
                              onPressed:
                                  state.photoPaths.length >=
                                      VisitPhotoStore.maxPhotos
                                  ? null
                                  : _addPhoto,
                              label: AppStrings.addPhoto,
                              style: AdaptiveButtonStyle.bordered,
                            ),
                            if (state.photoPaths.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final path in state.photoPaths)
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: AppRadius.sm,
                                          child: Image.file(
                                            File(path),
                                            width: 84,
                                            height: 84,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          top: 0,
                                          child: GestureDetector(
                                            onTap: () => context
                                                .read<LogVisitCubit>()
                                                .removePhoto(path),
                                            child: const Padding(
                                              padding: EdgeInsets.all(4),
                                              child: AppIcon(
                                                icon: AppIcons.close,
                                                size: 16,
                                                color: AppColors.onCta,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: AppPrimaryButton(
                        label: widget.existing == null
                            ? AppStrings.saveVisit
                            : AppStrings.updateVisit,
                        isLoading: isSubmitting,
                        onPressed: isSubmitting
                            ? null
                            : () => context.read<LogVisitCubit>().submit(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.label});

  final AppIconGlyph icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          AppIcon(icon: icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
