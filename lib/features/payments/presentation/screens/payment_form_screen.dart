import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payment_cubit.dart';

class PaymentFormScreen extends StatefulWidget {
  const PaymentFormScreen({super.key});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _paymentNoController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  PaymentType _paymentType = PaymentType.outgoing;
  PaymentMethod? _paymentMethod;

  @override
  void dispose() {
    _paymentNoController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<PaymentCubit>();
    cubit.create(PaymentDraft(
      paymentNo: _paymentNoController.text.trim(),
      paymentType: _paymentType,
      invoiceType: _paymentType == PaymentType.incoming ? 'sales' : 'purchase',
      amount: _amountController.text.trim(),
      paymentDate: DateTime.now(),
      paymentMethod: _paymentMethod,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentCreate)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _paymentNoController,
                decoration: InputDecoration(labelText: l10n.paymentNo),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: l10n.paymentAmount),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PaymentType>(
                initialValue: _paymentType,
                decoration: InputDecoration(labelText: l10n.paymentType),
                items: PaymentType.values.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t.name),
                )).toList(),
                onChanged: (v) => setState(() => _paymentType = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PaymentMethod?>(
                initialValue: _paymentMethod,
                decoration: InputDecoration(labelText: l10n.paymentMethod),
                items: [null, ...PaymentMethod.values].map((m) => DropdownMenuItem(
                  value: m,
                  child: Text(m?.name ?? ''),
                )).toList(),
                onChanged: (v) => setState(() => _paymentMethod = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: Text(l10n.paymentCreate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
