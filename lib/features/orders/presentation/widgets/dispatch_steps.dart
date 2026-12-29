import '../../../../design_system/widgets/pernit_progress_stepper.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';

typedef ScalePhoto = (String, Uint8List);

class DispatchSteps extends StatelessWidget {
  final int step;
  const DispatchSteps(this.step, {super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = [l.whArrive, l.whLoad, l.whWeigh, l.whExit];
    const icons = [
      Icons.local_shipping_outlined,
      Icons.warehouse_outlined,
      Icons.scale_outlined,
      Icons.exit_to_app_rounded,
    ];
    return PernitProgressStepper(
      activeIndex: step.clamp(0, labels.length - 1),
      states: List.generate(
        labels.length,
        (i) => i < step
            ? PernitStepState.completed
            : i == step
            ? PernitStepState.activeGreen
            : PernitStepState.future,
      ),
      steps: List.generate(
        labels.length,
        (i) => PernitStepInfo(
          label: labels[i],
          icon: icons[i],
          detail: i < step
              ? l.cardStepperCompleted
              : i == step
              ? l.cardStepperProcessing
              : l.cardStepperPending,
        ),
      ),
    );
  }
}

class ScalePhotoField extends StatefulWidget {
  final ValueChanged<ScalePhoto> onChanged;
  final ScalePhoto? value;
  const ScalePhotoField({super.key, required this.onChanged, this.value});
  @override
  State<ScalePhotoField> createState() => _ScalePhotoFieldState();
}

class _ScalePhotoFieldState extends State<ScalePhotoField> {
  final _picker = ImagePicker();
  bool _picking = false;
  Future<void> _choosePhoto(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _picking = true);
    try {
      final camera = switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      };
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: Theme.of(context).colorScheme.surface,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (camera)
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(l10n.rawInventoryTakePhoto),
                  onTap: () => Navigator.pop(sheet, ImageSource.camera),
                ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.rawInventoryChoosePhoto),
                onTap: () => Navigator.pop(sheet, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source == null || !mounted) return;
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (file.name.trim().isEmpty || bytes.isEmpty) {
        if (context.mounted) {
          PernitFeedback.error(context, l10n.bulkRawSalePhotoError);
        }
        return;
      }
      widget.onChanged((file.name, bytes));
    } on Exception {
      if (context.mounted) {
        PernitFeedback.error(context, l10n.bulkRawSalePhotoError);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      children: [
        if (widget.value case (_, final bytes))
          Image.memory(
            bytes,
            height: 104,
            cacheHeight: (104 * MediaQuery.devicePixelRatioOf(context)).ceil(),
            errorBuilder: (_, _, _) => Text(l.bulkRawSalePhotoError),
          ),
        PernitButton(
          variant: PernitButtonVariant.outlined,
          onPressed: _picking ? null : () => _choosePhoto(context),
          icon: Icons.add_a_photo_outlined,
          label: widget.value == null
              ? l.bulkRawSalePhoto
              : l.bulkRawSaleChangePhoto,
        ),
      ],
    );
  }
}
