import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/production_line.dart';
import '../bloc/production_line_cubit.dart';

class ProductionLineFormScreen extends StatefulWidget {
  final ProductionLine? line;

  const ProductionLineFormScreen({super.key, this.line});

  @override
  State<ProductionLineFormScreen> createState() => _ProductionLineFormScreenState();
}

class _ProductionLineFormScreenState extends State<ProductionLineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.line != null) {
      _nameController.text = widget.line!.lineName;
      _descController.text = widget.line!.description ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final cubit = context.read<ProductionLineCubit>();
    final draft = ProductionLineDraft(
      lineName: _nameController.text.trim(),
      description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
    );
    Failure? failure;
    if (widget.line != null) {
      failure = await cubit.update(widget.line!.id, draft);
    } else {
      failure = await cubit.create(draft);
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (failure == null) {
      Navigator.of(context).pop();
    } else {
      showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.line != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? l10n.prodLineEdit : l10n.prodLineCreate)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.prodLineName),
                enabled: !_isSubmitting,
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.commonFieldRequired : null,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(labelText: l10n.prodLineDescription),
                enabled: !_isSubmitting,
                maxLines: 3,
              ),
              SizedBox(height: 24.h),
              PernitButton(
                label: isEditing ? l10n.prodLineEdit : l10n.prodLineCreate,
                icon: Icons.save_outlined,
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
