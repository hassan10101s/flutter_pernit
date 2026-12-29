import 'generated/app_localizations.dart';

bool _arabic(AppLocalizations l10n) => l10n.localeName.startsWith('ar');

String? domainErrorMessage(AppLocalizations l10n, String? code) {
  final pair = _domainMessages[code];
  return pair == null ? null : (_arabic(l10n) ? pair.$1 : pair.$2);
}

bool genericValidationMessage(String value) {
  final text = value.trim().toLowerCase().replaceFirst(RegExp(r'[.!]$'), '');
  return const {
    'validation failed',
    'data validation',
    'data validation failed',
    'invalid data',
    'validation error',
  }.contains(text);
}

String fieldLabel(AppLocalizations l10n, String path) {
  final segments = path.split('.');
  final labels = <String>[];
  for (final segment in segments) {
    final match = RegExp(r'^([^\[]*)(?:\[(\d+)\])?$').firstMatch(segment);
    final key = match?.group(1) ?? segment;
    if (key.isNotEmpty && key != 'non_field_errors' && key != '__all__') {
      final english = key.replaceAll('_', ' ');
      labels.add(_arabic(l10n) ? (_fieldArabic[key] ?? english) : english);
    }
    final index = int.tryParse(match?.group(2) ?? '');
    if (index != null) {
      labels.add(_arabic(l10n) ? 'صف ${index + 1}' : 'row ${index + 1}');
    }
  }
  return labels.join(' · ');
}

String validationReason(AppLocalizations l10n, String message, String? code) {
  final domain =
      domainErrorMessage(l10n, message.trim()) ??
      domainErrorMessage(l10n, code);
  if (domain != null) return domain;
  if (!_arabic(l10n)) return message;
  final lower = message.toLowerCase().trim();
  final normalizedCode = code == null || code.isEmpty || code == 'invalid'
      ? _inferCode(lower)
      : code;
  final numbers = RegExp(
    r'[-+]?\d+(?:\.\d+)?',
  ).allMatches(message).map((m) => m.group(0)!).toList();
  final limit = numbers.isEmpty ? null : numbers.first;
  return switch (normalizedCode) {
    'required' => 'هذا الحقل مطلوب',
    'blank' => 'لا يمكن ترك الحقل فارغًا',
    'null' => 'حدد قيمة لهذا الحقل',
    'invalid_choice' => 'اختر قيمة من الخيارات المتاحة',
    'does_not_exist' => 'العنصر المحدد غير موجود أو لم يعد متاحًا',
    'incorrect_type' => 'اختر عنصرًا صالحًا',
    'unique' => 'هذه القيمة مسجلة بالفعل',
    'unique_together' => 'هذه المجموعة من القيم موجودة بالفعل',
    'min_value' =>
      limit == null ? 'القيمة أقل من الحد المسموح' : 'الحد الأدنى $limit',
    'max_value' =>
      limit == null ? 'القيمة تتجاوز الحد المسموح' : 'الحد الأقصى $limit',
    'min_length' =>
      limit == null ? 'القيمة أقصر من المطلوب' : 'أدخل على الأقل $limit حرفًا',
    'max_length' =>
      limit == null ? 'القيمة أطول من المسموح' : 'الحد الأقصى $limit حرفًا',
    'max_digits' =>
      limit == null
          ? 'عدد الأرقام كبير جدًا'
          : 'الحد الأقصى $limit رقمًا إجمالًا',
    'max_decimal_places' =>
      limit == null
          ? 'عدد المنازل العشرية كبير جدًا'
          : 'الحد الأقصى $limit منازل عشرية',
    'max_whole_digits' =>
      limit == null
          ? 'عدد الأرقام قبل العلامة العشرية كبير جدًا'
          : 'الحد الأقصى $limit رقمًا قبل العلامة العشرية',
    'not_a_list' => 'أدخل قائمة صحيحة',
    'empty' => 'أضف عنصرًا واحدًا على الأقل',
    'invalid_image' => 'اختر صورة صالحة',
    'no_file' || 'invalid_file' => 'أرفق ملفًا صالحًا',
    'invalid_number' => 'أدخل رقمًا صحيحًا',
    'invalid_date' => 'أدخل تاريخًا صحيحًا',
    _ => _customArabicMessages[lower] ?? message,
  };
}

String? _inferCode(String text) {
  if (text.contains('this field is required')) return 'required';
  if (text.contains('may not be blank') || text.contains('cannot be blank')) {
    return 'blank';
  }
  if (text.contains('may not be null')) return 'null';
  if (text.contains('not a valid choice')) return 'invalid_choice';
  if (text.contains('object does not exist') || text.contains('invalid pk')) {
    return 'does_not_exist';
  }
  if (text.contains('must be unique') || text.contains('already exists')) {
    return 'unique';
  }
  if (text.contains('greater than or equal to') ||
      text.contains('at least') && text.contains('value')) {
    return 'min_value';
  }
  if (text.contains('less than or equal to')) return 'max_value';
  if (text.contains('no more than') && text.contains('decimal places')) {
    return 'max_decimal_places';
  }
  if (text.contains('no more than') && text.contains('digits in total')) {
    return 'max_digits';
  }
  if (text.contains('no more than') && text.contains('characters')) {
    return 'max_length';
  }
  if (text.contains('at least') && text.contains('characters')) {
    return 'min_length';
  }
  if (text.contains('a valid integer') || text.contains('a valid number')) {
    return 'invalid_number';
  }
  if (text.contains('date has wrong format') ||
      text.contains('date/time has wrong format')) {
    return 'invalid_date';
  }
  return null;
}

const _customArabicMessages = {
  'this field is not used for the selected discharge type.':
      'هذا الحقل غير مطلوب لنوع التفريغ المختار',
  'silo capacity must be greater than zero.':
      'سعة الصومعة يجب أن تكون أكبر من صفر',
  'accepted lines cannot contain rejected packages.':
      'القرار قبول كامل، لذلك يجب أن يكون عدد العبوات المرفوضة صفرًا',
  'rejected lines cannot contain accepted packages.':
      'القرار رفض كامل، لذلك يجب أن يكون عدد العبوات المقبولة صفرًا',
  'enter the number of accepted packages.': 'أدخل عدد العبوات المقبولة',
  'enter the number of rejected packages.': 'أدخل عدد العبوات المرفوضة',
  'accepted and rejected package counts must equal the affected count.':
      'مجموع العبوات المقبولة والمرفوضة يجب أن يساوي العدد المتأثر بالقرار',
  'confirm the operation before saving.': 'أكد العملية قبل الحفظ',

  'a follow-up note is required.': 'أدخل ملاحظة المتابعة',
  'calculated at the weighbridge.':
      'هذه القيمة تُحسب تلقائيًا عند تسجيل وزن الميزان',
  'quantity must be greater than zero.': 'الكمية يجب أن تكون أكبر من صفر',
  'package_weight_kg must be greater than zero.':
      'وزن العبوة يجب أن يكون أكبر من صفر',
  'max_capacity_kg must be greater than zero.':
      'سعة الصومعة يجب أن تكون أكبر من صفر',
  'the selected formula must belong to the selected product.':
      'اختر تركيبة تابعة للمنتج المحدد',
  'the selected warehouse must accept finished goods.':
      'اختر مخزنًا للمنتجات النهائية',
  'the warehouse must be a production_wip warehouse.':
      'اختر مخزنًا مخصصًا للإنتاج',
  'select the physical source silo for bulk stock.':
      'حدد صومعة مصدر الخامة السائبة',
  'the source silo must belong to the selected source warehouse.':
      'يجب أن تكون صومعة المصدر تابعة للمخزن المختار',
  'quantity is required for packaged and bulk delivery.':
      'أدخل كمية الخامة المطلوب شحنها',
  'bag_count and actual_quantity are required for rework delivery.':
      'أدخل عدد العبوات والكمية الفعلية للريورك',
  'bulk warehouse withdrawal does not accept an image.':
      'أزل صورة الميزان عند السحب من صومعة السائب',
};

const _fieldArabic = <String, String>{
  'accepted_bags': 'عدد العبوات المقبولة',
  'rejected_bags': 'عدد العبوات المرفوضة',
  'affected_remaining_bags': 'عدد العبوات المتأثرة بالقرار',
  'batch_id': 'دفعة المنتج',
  'line_decision': 'قرار الجودة',
  'rejection_reason': 'سبب الرفض',
  'override_reason': 'مبرر القبول الاستثنائي',
  'disposition': 'التصرف في المرفوض',

  'name': 'الاسم',
  'code': 'الكود',
  'short_code': 'الكود المختصر',
  'product': 'المنتج',
  'product_id': 'المنتج',
  'product_name': 'المنتج',
  'formula': 'التركيبة',
  'formula_id': 'التركيبة',
  'production_line': 'خط الإنتاج',
  'production_order': 'أمر الإنتاج',
  'order_id': 'أمر الإنتاج',
  'warehouse': 'المخزن',
  'warehouse_id': 'المخزن',
  'warehouse_finished_goods': 'مخزن المنتج النهائي',
  'production_wip_warehouse': 'مخزن الإنتاج',
  'source_warehouse': 'مخزن المصدر',
  'destination_warehouse': 'مخزن الوجهة',
  'storage_silo': 'صومعة التخزين',
  'source_storage_silo': 'صومعة المصدر',
  'silo': 'الصومعة',
  'destination_silo': 'صومعة الوجهة',
  'silo_id': 'الصومعة',
  'raw_material': 'الخامة',
  'raw_material_id': 'الخامة',
  'material_requirement': 'متطلب الخامة',
  'received_raw_material': 'دفعة استلام الخام',
  'received_raw_material_id': 'دفعة استلام الخام',
  'received_batch': 'دفعة الاستلام',
  'purchase_order_line': 'بند أمر الشراء',
  'purchase_order': 'أمر الشراء',
  'sales_order': 'أمر البيع',
  'customer': 'العميل',
  'supplier': 'المورد',
  'quantity': 'الكمية',
  'quantity_kg': 'الكمية',
  'quantity_from_supplier': 'كمية المورد',
  'measured_quantity': 'الوزن الفعلي',
  'actual_quantity': 'الكمية الفعلية',
  'accepted_quantity': 'الكمية المقبولة',
  'rejected_quantity': 'الكمية المرفوضة',
  'quarantine_quantity': 'كمية الحجر',
  'quantity_tons': 'الكمية بالطن',
  'planned_quantity': 'الكمية المخططة',
  'planned_quantity_kg': 'الكمية المخططة',
  'total_tons': 'الكمية الإجمالية',
  'total_ordered': 'الكمية المطلوبة',
  'total_loaded': 'الكمية المحملة',
  'unit': 'الوحدة',
  'entered_unit': 'وحدة الإدخال',
  'input_unit': 'وحدة الصومعة',
  'base_unit': 'الوحدة الأساسية',
  'planned_unit': 'وحدة الكمية المخططة',
  'max_capacity_kg': 'سعة الصومعة',
  'capacity_kg': 'سعة الصومعة',
  'package_weight_kg': 'وزن العبوة',
  'package_spec': 'مواصفة العبوة',
  'package_id': 'مواصفة العبوة',
  'package_kg': 'وزن العبوة',
  'bag_count': 'عدد العبوات',
  'count': 'عدد العبوات',
  'actual_weight_kg': 'الوزن الفعلي',
  'weight_image': 'صورة الميزان',
  'measured_image': 'صورة الميزان',
  'image': 'الصورة',
  'photo': 'الصورة',
  'batch_code': 'رقم الدفعة',
  'lot_no': 'رقم التشغيلة',
  'supplier_lot_no': 'رقم تشغيلة المورد',
  'receipt_id': 'إذن الاستلام',
  'expiry_date': 'تاريخ الصلاحية',
  'scheduled_start': 'موعد بدء الإنتاج',
  'invoice_date': 'تاريخ الفاتورة',
  'expected_date': 'تاريخ الوصول المتوقع',
  'delivery_date': 'تاريخ التسليم',
  'date': 'التاريخ',
  'driver_name': 'اسم السائق',
  'vehicle_no': 'رقم المركبة',
  'vehicle': 'المركبة',
  'handling_mode': 'طريقة التخزين',
  'output_mode': 'نوع مخرجات الإنتاج',
  'mode': 'نوع العملية',
  'status': 'الحالة',
  'percentage': 'النسبة',
  'batch_size_kg': 'حجم الدفعة',
  'ingredients': 'مكونات التركيبة',
  'items': 'البنود',
  'lines': 'البنود',
  'details': 'التفاصيل',
  'batch_lines': 'دفعات الجودة',
  'price': 'السعر',
  'unit_price': 'سعر الوحدة',
  'price_per_ton': 'سعر الطن',
  'tax_percentage': 'نسبة الضريبة',
  'amount': 'المبلغ',
  'reference': 'المرجع',
  'notes': 'الملاحظات',
  'comments': 'ملاحظات الجودة',
  'reason': 'السبب',
  'variance_reason': 'سبب فرق الإنتاج',
  'rework_lot': 'دفعة الريورك',
  'username': 'اسم المستخدم',
  'password': 'كلمة المرور',
  'email': 'البريد الإلكتروني',
  'phone': 'رقم الهاتف',
  'category': 'التصنيف',
  'parameter': 'معيار التحليل',
  'value': 'نتيجة التحليل',
  'revision': 'نسخة الرصيد',
  'confirmed': 'التأكيد',
  'non_field_errors': '',
};

const _domainMessages = <String, (String, String)>{
  'accounting.finished_goods_cost_pending': (
    "تكلفة المنتج النهائي لم تُعتمد بعد. أغلق أمر الإنتاج أولًا.",
    "Finished goods cost is pending. Close the production order first.",
  ),
  'accounting.invoice_already_posted': (
    "الفاتورة مرحّلة بالفعل.",
    "The invoice has already been posted.",
  ),
  'accounting.invoice_not_draft': (
    "الفاتورة ليست في حالة مسودة قابلة للتعديل.",
    "The invoice is not an editable draft.",
  ),
  'accounting.invoice_prices_required': (
    "أدخل أسعار بنود الفاتورة قبل الاعتماد.",
    "Enter prices for the invoice lines before posting.",
  ),
  'accounting.invoice_unit_price_must_be_positive': (
    "سعر الوحدة يجب أن يكون أكبر من صفر.",
    "The invoice unit price must be greater than zero.",
  ),
  'accounting.invalid_purchase_invoice_price_or_tax': (
    "راجع سعر الشراء ونسبة الضريبة.",
    "Check the purchase price and tax percentage.",
  ),
  'accounting.invalid_purchase_price': (
    "أدخل سعر شراء صالحًا.",
    "Enter a valid purchase price.",
  ),
  'accounting.tax_percentage_out_of_range': (
    "نسبة الضريبة خارج النطاق المسموح.",
    "Tax percentage is outside the allowed range.",
  ),
  'accounting.discount_percentage_out_of_range': (
    "نسبة الخصم خارج النطاق المسموح.",
    "Discount percentage is outside the allowed range.",
  ),
  'accounting.invoice_totals_invalid': (
    "إجمالي الفاتورة غير متطابق مع البنود والأسعار والضرائب.",
    "Invoice totals do not match line prices and taxes.",
  ),
  'accounting.invoice_line_prices_must_match_lines': (
    "أدخل سعرًا لكل بند من بنود الفاتورة.",
    "Enter one price for each invoice line.",
  ),
  'accounting.foreign_exchange_rate_required': (
    "أدخل سعر الصرف للعملة الأجنبية.",
    "Enter the foreign currency exchange rate.",
  ),
  'accounting.payment_exceeds_outstanding': (
    "مبلغ الدفعة أكبر من المبلغ المتبقي بالفاتورة.",
    "Payment exceeds the outstanding invoice balance.",
  ),
  'accounting.payment_before_invoice': (
    "تاريخ الدفع يسبق تاريخ الفاتورة.",
    "Payment date is before the invoice date.",
  ),
  'accounting.payment_requires_locally_posted_invoice': (
    "يلزم ترحيل الفاتورة داخل النظام قبل تسجيل الدفع.",
    "Post the invoice locally before recording payment.",
  ),
  'accounting.purchase_receipt_already_invoiced': (
    "تم إصدار فاتورة لهذا الاستلام بالفعل.",
    "This receipt has already been invoiced.",
  ),
  'accounting.purchase_receipt_not_ready': (
    "أكمل خطوات استلام الخامة وتحرير المركبة قبل الفوترة.",
    "Complete receiving and vehicle release before invoicing.",
  ),
  'accounting.purchase_invoice_supplier_mismatch': (
    "المورد المختار لا يطابق المورد في إذن الاستلام.",
    "The selected supplier does not match the receipt supplier.",
  ),
  'accounting.purchase_invoice_receipt_order_mismatch': (
    "الاستلام لا يتبع أمر الشراء المحدد.",
    "The receipt does not belong to the selected purchase order.",
  ),
  'accounting.source_loading_not_completed': (
    "أكمل تحميل وتسليم الطلب قبل إصدار الفاتورة.",
    "Complete the loading and dispatch before invoicing.",
  ),
  'accounting.source_raw_material_sale_not_completed': (
    "أكمل تسجيل بيع الخامة قبل إصدار الفاتورة.",
    "Complete the raw material sale before invoicing.",
  ),
  'accounting.period_closed': (
    "الفترة المحاسبية مغلقة. راجع تاريخ العملية.",
    "The accounting period is closed. Check the transaction date.",
  ),
  'accounting.external_invoice_duplicate': (
    "رقم الفاتورة الخارجية مسجل بالفعل لدى هذا الطرف.",
    "The external invoice is already recorded.",
  ),
  'accounting.return_quantity_exceeds_receipt': (
    "كمية المرتجع أكبر من الكمية المستلمة القابلة للرد.",
    "The return exceeds the remaining returnable receipt quantity.",
  ),
  'accounting.return_quantity_exceeds_shipment': (
    "كمية المرتجع أكبر من الكمية التي تم تسليمها والقابلة للرد.",
    "The return exceeds the remaining returnable shipment quantity.",
  ),
  'accounting.return_reference_already_used': (
    "مرجع المرتجع مسجل بالفعل.",
    "The return reference has already been used.",
  ),
  'packing.output_mismatch': (
    "رصيد الناتج المسجل لا يتطابق مع التفريغ. راجع طبقات الصومعة وحركات الأمر.",
    "Recorded output does not match the discharge. Check silo layers and order movements.",
  ),
  'packing.abort_blocked': (
    "يوجد ناتج مسجل للأمر. راجع وضعه قبل إلغاء التشغيل.",
    "The order has recorded output. Review it before aborting.",
  ),
  'production.package_spec_product_mismatch': (
    "مواصفة العبوة لا تتبع المنتج المحدد.",
    "The package specification does not belong to the selected product.",
  ),
  'production.bag_count_must_be_positive': (
    "أدخل عدد عبوات أكبر من صفر.",
    "Enter a package count greater than zero.",
  ),
  'production.consumption_required': (
    "سجّل الاستهلاك الفعلي للخامات قبل تسجيل ناتج الإنتاج.",
    "Record actual material consumption before receiving output.",
  ),
  'production.quantity_must_be_positive': (
    "أدخل كمية أكبر من صفر.",
    "Enter a quantity greater than zero.",
  ),
  'production.quantity_exceeds_supported_precision': (
    "الكمية كبيرة عن الحد الذي يدعمه النظام.",
    "The quantity exceeds the supported precision.",
  ),
  'production.production_line_required': (
    "حدد خط الإنتاج.",
    "Select a production line.",
  ),
  'production.planned_quantity_must_be_positive': (
    "أدخل كمية مخططة أكبر من صفر.",
    "Enter a positive planned quantity.",
  ),
  'production.order_not_started': (
    "ابدأ أمر الإنتاج قبل تنفيذ هذه العملية.",
    "Start the production order before performing this action.",
  ),
  'production.order_not_planned': (
    "أمر الإنتاج ليس في حالة مخطط قابلة للبدء.",
    "The production order is not in a planned state.",
  ),
  'production.no_finished_goods_batch': (
    "سجّل دفعات المنتج النهائي قبل إغلاق الأمر.",
    "Receive finished goods before completing the production order.",
  ),
  'production.no_finished_goods_warehouse': (
    "حدد مخزن المنتج النهائي للأمر.",
    "Select the finished goods warehouse for the order.",
  ),
  'production.silo_transfer_reason_required': (
    "أدخل سبب التحويل بين الصوامع.",
    "Enter a reason for the silo transfer.",
  ),
  'production.reversal_reason_required': (
    "أدخل سبب عكس حركة الاستهلاك.",
    "Enter a reason for reversing consumption.",
  ),
  'production.stop_reason_required': (
    "أدخل سبب توقف تشغيل خط الإنتاج.",
    "Enter the production downtime reason.",
  ),
  'production.return_warehouse_source_mismatch': (
    "اختر مخزن المصدر الأصلي للخامة المراد إرجاعها.",
    "Select the original source warehouse for the returned material.",
  ),
  'quality.affected_bags_exceed_remaining': (
    "عدد العبوات المتأثرة أكبر من العدد المتبقي لاتخاذ قرار الجودة.",
    "Affected packages exceed the remaining available packages.",
  ),
  'quality.no_undecided_bags': (
    "تم اتخاذ قرار الجودة لكل العبوات في الدفعة.",
    "All packages in the batch have a quality decision.",
  ),
  'quality.no_remaining_quantity': (
    "لا توجد كمية متبقية لهذا الإجراء.",
    "There is no remaining quantity for this action.",
  ),
  'quality.decision_locked': (
    "لا يمكن تغيير قرار الجودة بعد الوزن أو خروج السيارة.",
    "The quality decision is locked after weighing or vehicle exit.",
  ),
  'quality.pending_sample_exclusion_reason_required': (
    "أدخل سبب استبعاد العينة التي لم يكتمل تحليلها.",
    "Enter a reason for excluding the pending sample.",
  ),
  'quality.out_of_spec_override_reason_required': (
    "أدخل مبرر قبول نتائج خارج المواصفة.",
    "Enter the reason for accepting out-of-spec results.",
  ),
  'quality.sample_result_required': (
    "سجّل نتائج التحليل قبل إكمال العينة.",
    "Record test results before completing the sample.",
  ),
  'quality.hold_already_resolved': (
    "تم التصرف في الكمية المحجوزة بالفعل.",
    "The held stock has already been resolved.",
  ),
  'quality.batch_production_order_mismatch': (
    "الدفعة المختارة لا تتبع أمر الإنتاج المحدد.",
    "The selected batch does not belong to the production order.",
  ),
  'quality.batch_expired': (
    "انتهت صلاحية الدفعة المختارة.",
    "The selected batch has expired.",
  ),
  'inventory.raw_material_lot_expired': (
    "انتهت صلاحية دفعة الخامة المختارة.",
    "The selected raw material lot has expired.",
  ),
  'inventory.receipt_handling_mode_required': (
    "اختر طريقة التعامل مع الخامة، سائب أو معبأ.",
    "Select bulk or packaged handling mode.",
  ),
  'inventory.receipt_handling_reconciliation_required': (
    "تحتاج دفعة الاستلام القديمة إلى مراجعة طريقة التخزين قبل السحب.",
    "Reconcile the legacy receipt handling mode before withdrawing stock.",
  ),
  'purchases.order_not_approved_for_receiving': (
    "اعتمد أمر الشراء قبل تسجيل الاستلام.",
    "Approve the purchase order before receiving.",
  ),
  'formula.new_formula_not_approved': (
    "اختر تركيبة معتمدة.",
    "Select an approved formula.",
  ),
  'rework.lot_not_available': (
    "دفعة الريورك غير متاحة للسحب.",
    "The rework lot is unavailable.",
  ),
  'rework.whole_bags_required': (
    "أدخل عددًا صحيحًا من العبوات.",
    "Enter a whole number of packages.",
  ),
  'rework.product_configuration_required': (
    "حدد خامة ومخزن الريورك من إعدادات المنتج.",
    "Configure the rework material and warehouse on the product.",
  ),
  'packing.stale': (
    'رصيد الصومعة اتغير. حدّث الشاشة وراجع الكمية قبل التأكيد.',
    'The silo balance changed. Refresh and check the quantity before confirming.',
  ),
  'packing.not_running': (
    'اختر أمر إنتاج قيد التشغيل.',
    'Select a running production order.',
  ),
  'packing.consumption': (
    'كمية الملء تتجاوز الإنتاج المتاح من الاستهلاك المسجّل.',
    'The fill quantity exceeds the available recorded consumption.',
  ),
  'packing.capacity': (
    'كمية الملء تتجاوز السعة المتبقية للصومعة.',
    'The fill quantity exceeds the remaining silo capacity.',
  ),
  'packing.empty': (
    'الصومعة فارغة، لا توجد كمية للتفريغ.',
    'The silo is empty.',
  ),
  'packing.package': (
    'اختر مواصفة عبوة نشطة وأدخل عدد عبوات صحيح.',
    'Select an active package specification and enter a valid package count.',
  ),
  'packing.stock': (
    'كمية التفريغ تتجاوز الرصيد الموجود في الصومعة.',
    'The discharge quantity exceeds the silo balance.',
  ),
  'packing.product': (
    'منتج الأمر لا يطابق المنتج الموجود بالصومعة.',
    'The order product does not match the silo product.',
  ),
  'packing.confirm': (
    'يجب تأكيد العملية قبل الحفظ.',
    'Confirm the operation before saving.',
  ),
  'packing.required': (
    'سجّل ناتج الإنتاج في صومعة التعبئة أولًا.',
    'Record production output into a packing silo first.',
  ),
  'packing.not_empty': (
    'فرّغ الرصيد المتبقي من الأمر في صوامع التعبئة قبل الإغلاق.',
    'Discharge the order\'s remaining packing-silo stock before closing.',
  ),
  'production.silo_material_mismatch': (
    'الصومعة تحتوي على خامة مختلفة. اختر صومعة متوافقة أو فارغة.',
    'The silo contains a different raw material. Select a matching or empty silo.',
  ),
  'production.silo_stock_kind_mismatch': (
    'اختر صومعة مخصصة للريورك أو صومعة فارغة. لا يمكن خلط الريورك بالخامة الجديدة.',
    'Select a compatible or empty silo for rework. Raw material and rework cannot be mixed.',
  ),
  'production.silo_location_immutable': (
    'خط الإنتاج والمخزن المرتبطان بالصومعة الحالية ثابتان.',
    'The production line and warehouse linked to the existing silo cannot be changed.',
  ),
  'production.silo_capacity_exceeded': (
    'الكمية تتجاوز سعة الصومعة المتبقية.',
    'The quantity exceeds the remaining silo capacity.',
  ),
  'production.silo_insufficient_quantity': (
    'الرصيد المتاح في الصومعة أقل من الكمية المطلوبة.',
    'The available silo balance is below the requested quantity.',
  ),
  'production.silo_wrong_line': (
    'اختر صومعة تابعة لخط الإنتاج المحدد في الأمر.',
    'Select a silo on the order\'s production line.',
  ),
  'production.silo_destination_mismatch': (
    'اختر صومعة أخرى متوافقة على نفس خط الإنتاج.',
    'Select a different compatible silo on the same production line.',
  ),
  'production.line_already_running': (
    'يوجد أمر إنتاج آخر يعمل على هذا الخط. راجع التشغيل الحالي.',
    'Another production order is running on this line.',
  ),
  'production.order_not_running': (
    'ابدأ تشغيل أمر الإنتاج قبل تسجيل الاستهلاك.',
    'Start the production order before recording consumption.',
  ),
  'production.order_not_stopped': (
    'لا يوجد توقف مفتوح لهذا الأمر لاستئنافه.',
    'The order has no open downtime to resume.',
  ),
  'production.insufficient_material': (
    'رصيد الخامة المتاح في المخزن لا يكفي الكمية المطلوبة.',
    'Available warehouse stock is insufficient.',
  ),
  'production.insufficient_bulk_fifo_stock': (
    'رصيد دفعات السائب المؤهلة للسحب غير كافٍ.',
    'Eligible bulk FIFO stock is insufficient.',
  ),
  'production.consumption_exceeds_tolerance': (
    'الكمية تتجاوز حد الاستهلاك المسموح به للأمر.',
    'The quantity exceeds the allowed consumption limit.',
  ),
  'production.consumption_reversal_exceeds_original': (
    'الكمية المطلوب عكسها أكبر من الاستهلاك المتبقي القابل للعكس.',
    'The reversal exceeds the remaining reversible consumption.',
  ),
  'production.consumption_locked': (
    'تم إغلاق الاستهلاك لهذا الأمر. راجع حالته.',
    'Consumption is locked for this order.',
  ),
  'production.material_source_required': (
    'اختر مصدرًا واحدًا للخامة.',
    'Select one material source.',
  ),
  'production.material_source_not_eligible': (
    'المصدر المختار غير متاح للسحب. حدّث الأرصدة واختر مصدرًا صالحًا.',
    'The selected source is ineligible. Refresh stock and choose an eligible source.',
  ),
  'production.material_requirement_mismatch': (
    'متطلب الخامة غير تابع للتركيبة الحالية للأمر.',
    'The material requirement does not belong to the current order formula.',
  ),
  'production.weight_image_required': (
    'أرفق صورة الميزان.',
    'Attach the scale ticket image.',
  ),
  'production.weight_image_invalid': (
    'صورة الميزان غير صالحة. التقط صورة واضحة وحاول مرة أخرى.',
    'The scale image is invalid. Capture a valid image.',
  ),
  'production.unit_not_mass': (
    'اختر وحدة قياس مسموح بها لهذا المسار.',
    'Select a measurement unit supported by this workflow.',
  ),
  'production.formula_percentage_must_sum_to_100': (
    'مجموع نسب مكونات التركيبة يجب أن يساوي 100٪.',
    'Formula ingredient percentages must add up to 100%.',
  ),
  'production.formula_duplicate_raw_material': (
    'الخامة موجودة أكثر من مرة في التركيبة.',
    'The formula contains a duplicate raw material.',
  ),
  'production.loss_approval_reason_required': (
    'أدخل مبرر الفاقد قبل إغلاق أمر الإنتاج.',
    'Enter a reason for the production loss before closing.',
  ),
  'production.undecided_batches_remaining': (
    'أكمل قرارات الجودة لجميع دفعات المنتج قبل الإغلاق.',
    'Complete the quality decisions for all batches before closing.',
  ),
  'inventory.bulk_storage_silo_required': (
    'حدد صومعة التخزين للخامة السائبة.',
    'Select the storage silo for bulk material.',
  ),
  'inventory.raw_storage_silo_has_stock': (
    'يوجد رصيد داخل الصومعة. يلزم تفريغه قبل الحذف.',
    'The silo contains stock and must be emptied before deletion.',
  ),
  'inventory.raw_storage_silo_unavailable': (
    'صومعة التخزين غير متاحة. اختر صومعة نشطة.',
    'The storage silo is unavailable. Select an active silo.',
  ),
  'inventory.purchase_order_line_unavailable': (
    'بند أمر الشراء غير متاح للاستلام أو تم استلام كميته.',
    'The purchase-order line is unavailable or fully received.',
  ),
  'inventory.package_spec_mismatch': (
    'مواصفة العبوة لا تطابق المنتج أو الدفعة المختارة.',
    'The package specification does not match the selected product or batch.',
  ),
  'rework.insufficient_bags': (
    'عدد العبوات المطلوب أكبر من رصيد الريورك المتاح.',
    'The requested package count exceeds available rework.',
  ),
  'rework.bag_count_required': (
    'أدخل عدد عبوات الريورك.',
    'Enter the rework package count.',
  ),
  'quality.decision_version_conflict': (
    'قرار الجودة اتعدل من مستخدم آخر. حدّث البيانات.',
    'The quality decision changed. Refresh the data.',
  ),
  'quality.completed_sample_required': (
    'أكمل تحليل عينة واحدة على الأقل قبل تأكيد قرار الجودة.',
    'Complete at least one sample before confirming quality.',
  ),
  'quality.rejection_reason_required': (
    'أدخل سبب الرفض.',
    'Enter the rejection reason.',
  ),
  'quality.partial_bag_totals_invalid': (
    'مجموع العبوات المقبولة والمرفوضة يجب أن يساوي العدد المتأثر بالقرار.',
    'Accepted and rejected package counts must equal the affected count.',
  ),
  'purchases.order_closed': (
    'أمر الشراء مغلق. راجع حالته قبل تسجيل الحركة.',
    'The purchase order is closed.',
  ),
  'request.throttled': (
    'تم الوصول للحد المسموح من الطلبات. حاول بعد قليل.',
    'Too many requests. Try again shortly.',
  ),
};
