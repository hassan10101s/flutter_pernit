// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get productionCheckAvailability => 'فحص توفر الخامة';

  @override
  String get productionAvailabilityEnough =>
      'الرصيد المشترك يكفي الكمية المتبقية.';

  @override
  String get productionAvailabilityShort =>
      'الرصيد المشترك أقل من الكمية المتبقية.';

  @override
  String productionAvailabilityRequired(String quantity) {
    return 'المتبقي للأمر: $quantity';
  }

  @override
  String productionAvailabilityWarehouse(String quantity) {
    return 'المتاح من المخازن والمرتجع: $quantity';
  }

  @override
  String productionAvailabilitySilo(String quantity) {
    return 'المتاح في صوامع الخط: $quantity';
  }

  @override
  String get productionAvailabilityAdvisory =>
      'الفحص لا يجمّد أي كمية. يُسجّل الاستهلاك عند السحب الفعلي من الصومعة المختارة.';

  @override
  String get prodReworkStock => 'رصيد الريورك';

  @override
  String get prodReworkHint => 'دفعات مرتجع الجودة المخصصة لإعادة التصنيع';

  @override
  String get prodReturnedStock => 'مرتجعات العملاء';

  @override
  String get prodReturnedHint => 'سجل المرتجع بعد دخوله للحجر';

  @override
  String get productionSiloStandaloneLoad => 'شحن الصومعة';

  @override
  String get productionSiloLoadSaved => 'تم تسجيل شحن الصومعة.';

  @override
  String get productionSiloLoadUncertain =>
      'قد تكون الشحنة اتسجّلت. أعد نفس العملية للتأكد من نتيجتها.';

  @override
  String get productionSiloFifoConsumption =>
      'السحب يبدأ من أقدم طبقة صالحة في الصومعة المختارة.';

  @override
  String get externalPurchasePost => 'ترحيل فاتورة مشتريات خارجية';

  @override
  String get externalDebitAccount => 'الحساب المدين';

  @override
  String get externalOperatingExpense => 'مصروفات التشغيل';

  @override
  String get externalRawMaterialAccount => 'مخزون الخامات';

  @override
  String get externalFinishedGoodsAccount => 'مخزون المنتجات التامة';

  @override
  String get externalCostOfSalesAccount => 'تكلفة المبيعات';

  @override
  String get externalPurchasePostNote =>
      'الترحيل يسجّل القيد على الحساب المدين المختار ومستحق المورد. كميات المخزون تظل حسب الحركات المسجلة.';

  @override
  String get pendingPurchaseReceipts => 'استلامات تنتظر فاتورة المورد';

  @override
  String get noPendingPurchaseReceipts =>
      'لا توجد استلامات محرّرة تنتظر فاتورة المورد.';

  @override
  String get confirmPurchaseReceiptInvoice => 'تأكيد فاتورة المورد';

  @override
  String get confirmPurchaseReceiptInvoiceMessage =>
      'ستُرحّل فاتورة المورد بكمية الوزن المعتمدة والسعر والضريبة المدخلين.';

  @override
  String get sourceInvoiceReference => 'رقم الفاتورة الأصلية';

  @override
  String get receiptInvoiceUnitPrice => 'سعر وحدة الشراء';

  @override
  String get externalSalesInvoice => 'تسجيل فاتورة بيع خارجية';

  @override
  String get externalPurchaseInvoice => 'تسجيل فاتورة مشتريات خارجية';

  @override
  String get externalInvoiceDescription => 'وصف الفاتورة';

  @override
  String get externalInvoiceSubtotal =>
      'الإجمالي بعد الخصم وقبل الضريبة (ج.م.)';

  @override
  String get externalInvoiceTax => 'قيمة الضريبة (ج.م.)';

  @override
  String get externalInvoiceSaveDraft => 'حفظ مسودة الفاتورة';

  @override
  String get externalInvoiceLabel => 'فاتورة خارجية';

  @override
  String get saleInvoiceFinishedSource => 'تحميل منتج نهائي';

  @override
  String get saleInvoiceBulkSource => 'بيع خامات سائب';

  @override
  String get rawStorageSiloCreate => 'إضافة صومعة تخزين خامات';

  @override
  String get rawStorageSiloPurpose =>
      'تتبع مخزن خامات وتُستخدم لاستلام وتخزين وبيع الخام السائب.';

  @override
  String get rawStorageSiloWarehouseHint => 'ابحث باسم مخزن الخامات';

  @override
  String get rawStorageSiloNameHint => 'مثال: صومعة التخزين الشمالية';

  @override
  String get rawStorageSiloCapacity => 'السعة (اختياري)';

  @override
  String get rawStorageSiloCapacityError => 'أدخل سعة موجبة وصحيحة بالطن.';

  @override
  String get rawStorageSiloSaved =>
      'تمت إضافة صومعة التخزين، وأصبحت متاحة لاختيارها في استلام الخام السائب.';

  @override
  String get productionSiloSettingsTitle => 'صوامع خامات خطوط الإنتاج';

  @override
  String get productionSiloPurpose =>
      'تتبع خطوط الإنتاج وتغذّي أوامر الإنتاج بالخامات.';

  @override
  String get rawReceivingNoStorageSilos =>
      'مفيش صوامع خامات مسجّلة. أضف صومعة من الإعدادات واضغط إعادة المحاولة.';

  @override
  String get bulkRawSaleTitle => 'طلب بيع خامات سائبة';

  @override
  String get bulkRawSaleSource => 'العميل ومصدر السحب';

  @override
  String get bulkRawSaleMaterial => 'الخامة';

  @override
  String get bulkRawSaleSilo => 'صومعة السحب';

  @override
  String get bulkSourceBlocked =>
      'التحميل موقوف. راجع نوع الخامة والرصيد المتاح في الصومعة والمخزن.';

  @override
  String get bulkRawSaleWarehouseWide => 'المخزن بالكامل';

  @override
  String get bulkRawSaleSilosRetry => 'إعادة تحميل الصوامع';

  @override
  String get bulkRawSaleLoad => 'الكمية المطلوبة والنقل';

  @override
  String get bulkRawSaleVehicle => 'رقم السيارة';

  @override
  String get bulkRawSaleDriver => 'اسم السائق';

  @override
  String get bulkRawSaleReason => 'سبب البيع';

  @override
  String get bulkRawSalePhoto => 'إرفاق صورة الميزان';

  @override
  String get bulkRawSaleChangePhoto => 'تغيير صورة الميزان';

  @override
  String get bulkRawSalePhotoRequired => 'أرفق صورة توضح قراءة الميزان.';

  @override
  String get bulkRawSalePhotoError =>
      'تعذّر فتح الصورة. اختر صورة واضحة بصيغة JPEG أو PNG.';

  @override
  String get bulkRawSaleTon => 'طن';

  @override
  String get bulkRawSaleKg => 'كجم';

  @override
  String get bulkRawSaleQuantityInvalid =>
      'أدخل وزنًا موجبًا بدقة جرام على الأقل.';

  @override
  String get bulkRawSaleCheckFields => 'راجع بيانات البيع المطلوبة.';

  @override
  String get bulkRawSaleSubmit => 'مراجعة الطلب';

  @override
  String get bulkRawSaleReview => 'مراجعة طلب البيع';

  @override
  String get bulkRawSaleConfirm =>
      'سيُرسل الطلب للمخزن لتسجيل الوصول والتحميل والوزن والخروج.';

  @override
  String get bulkRawSaleConfirmButton => 'إرسال للمخزن';

  @override
  String get bulkRawSaleUncertain =>
      'قد تكون العملية اتسجّلت. أعد المحاولة بنفس البيانات للتأكد من نتيجتها قبل تسجيل بيع جديد.';

  @override
  String get bulkRawSaleRecorded => 'رقم طلب البيع';

  @override
  String get bulkRawSaleCompleted => 'بانتظار وصول السيارة';

  @override
  String get bulkRawSaleInvoice => 'مسودة فاتورة البيع';

  @override
  String get bulkRawSaleInvoiceHint =>
      'افتح الفاتورة المرتبطة لإدخال الأسعار وترحيلها حسب صلاحيات الحسابات.';

  @override
  String get bulkRawSaleOpenInvoice => 'فتح الفاتورة';

  @override
  String get bulkRawSaleInsufficientStock =>
      'الرصيد المؤهل للبيع السائب في المصدر المحدد لا يكفي للوزن المدخل.';

  @override
  String get appTitle => 'بيرنت ERP';

  @override
  String get loginTitle => 'أهلًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لشركتك';

  @override
  String get allSections => 'كل الأقسام';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get usernameHint => 'أدخل اسم المستخدم';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loggingInButton => 'جار تسجيل الدخول';

  @override
  String get usernameRequired => 'اسم المستخدم مطلوب.';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة.';

  @override
  String get failureNetwork => 'تحقق من اتصال الإنترنت ثم حاول مرة أخرى.';

  @override
  String get failureUnauthorized => 'اسم المستخدم أو كلمة المرور غير صحيحة.';

  @override
  String get productionExpired => 'انتهت الصلاحية';

  @override
  String get failureSessionExpired =>
      'انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get failureForbidden => 'ليس لديك صلاحية للوصول إلى هذه المنطقة.';

  @override
  String get failureValidation => 'راجع الحقول المحددة.';

  @override
  String get failureServer => 'تعذر على الخادم إكمال الطلب.';

  @override
  String get failureTimeout => 'استغرق الطلب وقتًا طويلًا. حاول مرة أخرى.';

  @override
  String get failureConfigurationMissing =>
      'رابط واجهة البرمجة غير مضبوط لهذا الإصدار.';

  @override
  String get failureNotFound => 'المورد المطلوب غير موجود.';

  @override
  String get failureConflict =>
      'تتعارض هذه العملية مع الحالة الحالية. يرجى التحديث والمحاولة مرة أخرى.';

  @override
  String get failureReceivingQualityAcceptanceRequired =>
      'يلزم قبول الجودة قبل تسجيل المخزن أو الوزن.';

  @override
  String get failureReceivingStepOutOfOrder =>
      'أكمل خطوة الاستلام السابقة أولًا.';

  @override
  String get failureVehicleReleaseBlocked =>
      'لا يمكن خروج المركبة قبل اكتمال قبول الجودة والمخزن والوزن وصورة الميزان ودخول المخزون.';

  @override
  String get failureReceivingLockedAfterVehicleExit =>
      'تم قفل هذا الاستلام لأن المركبة خرجت بالفعل.';

  @override
  String get failureUnknown => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get failureRetry => 'إعادة المحاولة';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeEmptyTitle => 'بيرنت ERP';

  @override
  String get homeEmptySubtitle => 'مساحة العمل جاهزة لإضافة الوحدة التالية.';

  @override
  String get homeLogoutTooltip => 'تسجيل الخروج';

  @override
  String homeGreeting(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String homeGroupLabel(String groups) {
    return 'المجموعات: $groups';
  }

  @override
  String get homeNoGroups => 'لا توجد مجموعات';

  @override
  String get menuOverview => 'الرئيسية';

  @override
  String get menuInventory => 'المخزن';

  @override
  String get menuQuality => 'الجودة';

  @override
  String get menuProduction => 'الإنتاج';

  @override
  String get menuCommercial => 'تسجيل دخول / خروج';

  @override
  String get menuSettings => 'الإعدادات';

  @override
  String get notificationTitle => 'الإشعارات';

  @override
  String get notificationMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationEmpty => 'لا توجد إشعارات';

  @override
  String get notificationMarkRead => 'تحديد كمقروء';

  @override
  String get notificationJustNow => 'الآن';

  @override
  String get notificationReference => 'عرض التفاصيل';

  @override
  String get notificationRetry => 'إعادة المحاولة';

  @override
  String get notificationButton => 'الإشعارات';

  @override
  String notificationMinutesAgo(int count) {
    return 'قبل $count د';
  }

  @override
  String notificationHoursAgo(int count) {
    return 'قبل $count س';
  }

  @override
  String notificationDaysAgo(int count) {
    return 'قبل $count ي';
  }

  @override
  String get overviewTitle => 'مساحة العمل';

  @override
  String get overviewSubtitle =>
      'الأقسام المتاحة تعتمد على المجموعات الراجعة من تسجيل الدخول.';

  @override
  String modulePlaceholder(String module) {
    return 'واجهة $module التجريبية';
  }

  @override
  String get settingsTitle => 'إعدادات المدير';

  @override
  String get settingsSubtitle =>
      'العناصر الأساسية مثل الوحدات وSOP تبقى هنا وتظهر للمدير فقط.';

  @override
  String get settingsUnits => 'الوحدات';

  @override
  String get settingsSop => 'SOP';

  @override
  String get settingsSopDetails => 'تفاصيل SOP';

  @override
  String get settingsWarehouses => 'المخازن';

  @override
  String get settingsUsers => 'المستخدمون';

  @override
  String get settingsProfiles => 'الملفات الشخصية';

  @override
  String get settingsProducts => 'المنتجات';

  @override
  String get settingsRawMaterials => 'المواد الخام';

  @override
  String get settingsProductCategories => 'تصنيفات المنتجات';

  @override
  String get settingsRawMaterialCategories => 'تصنيفات المواد الخام';

  @override
  String get settingsFormulas => 'التركيبات';

  @override
  String get settingsFormulaDetails => 'تفاصيل التركيبات';

  @override
  String get settingsProductionRules => 'قواعد الإنتاج';

  @override
  String get settingsLabParameters => 'معاملات المعمل';

  @override
  String get settingsPhysicalLabs => 'المعامل الفيزيائية';

  @override
  String get settingsAnalysisParameters => 'معاملات التحليل';

  @override
  String get settingsReferenceMethods => 'طرق المرجع';

  @override
  String get settingsPredictiveResults => 'النتائج التنبؤية';

  @override
  String get settingsSuppliers => 'الموردون';

  @override
  String get settingsCustomers => 'العملاء';

  @override
  String get settingsAdminOnlyNote =>
      'هذه المنطقة تظهر فقط لمجموعات System Admin/Admin.';

  @override
  String get settingsBasicsSectionTitle => 'الإعدادات الأساسية';

  @override
  String get settingsBasicsSectionSubtitle =>
      'شاشات الإعداد التي تحدد بيانات ERP المرجعية القابلة لإعادة الاستخدام.';

  @override
  String get settingsUnitsSectionTitle => 'الوحدات';

  @override
  String get settingsUnitsSectionSubtitle =>
      'وحدات القياس المستخدمة في المنتجات والمواد الخام ونطاقات المعمل والتركيبات.';

  @override
  String get screenRecordsTitle => 'السجلات الحالية';

  @override
  String get screenActionsTitle => 'الإجراءات';

  @override
  String get screenAddAction => 'إضافة';

  @override
  String get screenEditAction => 'تعديل';

  @override
  String get screenDeleteAction => 'حذف';

  @override
  String get screenCloseAction => 'إغلاق';

  @override
  String get screenCancelAction => 'إلغاء';

  @override
  String get screenSaveAction => 'حفظ';

  @override
  String get screenNameField => 'الاسم';

  @override
  String get screenCodeField => 'الكود';

  @override
  String get screenDetailsField => 'التفاصيل';

  @override
  String get screenNoRecords => 'لا توجد سجلات متاحة بعد.';

  @override
  String get screenSearchHint => 'ابحث في السجلات...';

  @override
  String get screenSearchNoResults => 'لا توجد سجلات مطابقة لبحثك.';

  @override
  String screenDialogSubtitle(String screen) {
    return 'راجع سجلات $screen الحالية ثم أضف أو عدل أو احذف من عمود الإجراءات.';
  }

  @override
  String screenAddDialogTitle(String screen) {
    return 'إضافة $screen';
  }

  @override
  String screenEditDialogTitle(String screen) {
    return 'تعديل $screen';
  }

  @override
  String get screenDeleteConfirmTitle => 'حذف السجل';

  @override
  String screenDeleteConfirmMessage(String record) {
    return 'حذف $record؟ هذا الإجراء يحتاج تأكيد.';
  }

  @override
  String get qualityScreensSubtitle =>
      'شاشات الجودة مفصولة لمراجعة كل تدفق فحص وعينة ونتيجة على حدة.';

  @override
  String get qualityLabSamplesRawMaterials => 'عينات المعمل للمواد الخام';

  @override
  String get qualityLabResultsRawMaterials => 'نتائج المعمل للمواد الخام';

  @override
  String get qualityPhysicalLabResultsRawMaterials =>
      'نتائج المعمل الفيزيائي للمواد الخام';

  @override
  String get qualityChecksRawMaterials => 'قرارات جودة المواد الخام';

  @override
  String get qualityChecksProduction => 'قرارات جودة الإنتاج';

  @override
  String get qualityHubSubtitle => 'اختر مسار الجودة الذي تريد إدارته.';

  @override
  String get qualityRawMaterialsTitle => 'جودة الخامات';

  @override
  String get qualityRawMaterialsSubtitle =>
      'افحص الخامات الواردة من أخذ العينة حتى قرار الجودة.';

  @override
  String get qualityProductionTitle => 'جودة الإنتاج';

  @override
  String get qualityProductionSubtitle =>
      'إدارة عينات الإنتاج ونتائج المعمل وقرارات الجودة.';

  @override
  String get analysisApproval => 'اعتماد التحليل';

  @override
  String get sampleSummary => 'تفاصيل العينة';

  @override
  String get batchFollowUp => 'الحجز والريورك';

  @override
  String get sampleRepeat => 'سحب عينة أخرى';

  @override
  String get qualityMissingLog => 'غير مسجل';

  @override
  String get analysisLockNotice => 'بعد الاعتماد لا يمكن تعديل نتائج العينة.';

  @override
  String get qProduction => 'الإنتاج';

  @override
  String get qHeld => 'المحجوز';

  @override
  String get qDifferences => 'الفروقات';

  @override
  String get qScale => 'الميزان';

  @override
  String get qCount => 'العبوات';

  @override
  String get qOnHold => 'بانتظار التصرف';

  @override
  String get qEmpty => 'لا توجد حالات في هذه القائمة';

  @override
  String get qExpected => 'الوزن المخطط (كجم)';

  @override
  String get qActual => 'وزن الميزان (كجم)';

  @override
  String get qDifference => 'فرق الوزن (كجم)';

  @override
  String get qProduced => 'شكائر الإنتاج';

  @override
  String get qAccepted => 'الشكائر المعتمدة';

  @override
  String get qCountDiff => 'الفرق عن المعتمد';

  @override
  String get qRecount => 'العدد الفعلي بعد المراجعة';

  @override
  String get qReviewCount => 'مراجعة العدد';

  @override
  String get qStop => 'إيقاف الخروج';

  @override
  String get qStopped => 'الخروج موقوف لحين فحص العينة';

  @override
  String get qPackingIssue => 'مشكلة في التعبئة، الخروج موقوف';

  @override
  String get qWeighSample => 'تسجيل وزن عينة الجودة';

  @override
  String get qSampleBags => 'عدد شكائر العينة';

  @override
  String get qSampleWeight => 'وزن العينة بالكامل (كجم)';

  @override
  String get qSampleHint =>
      'هيتحدد السماح بالخروج أو استمرار الإيقاف حسب متوسط وزن الشيكارة وحدود السماح.';

  @override
  String get qNote => 'ملاحظات الجودة';

  @override
  String get qTolerance => 'الوزن ضمن حدود السماح';

  @override
  String get qScaleIssue =>
      'وزن العينة مطابق، راجع الميزان والفارغ. تم السماح بالخروج.';

  @override
  String get qReviewFailed =>
      'تعذّر حفظ القرار. حدّث الحالة وراجع الكميات والصلاحيات.';

  @override
  String get qRequired => 'هذا الحقل مطلوب';

  @override
  String get qInvalid => 'أدخل رقمًا صحيحًا';

  @override
  String get lineSamples => 'عينات الخط';

  @override
  String get qualityRecords => 'سجل الجودة';

  @override
  String get replaceSample => 'إلغاء العينة';

  @override
  String get sampleReason => 'سبب إلغاء العينة';

  @override
  String get newLineSample => 'أخذ عينة من الخط';

  @override
  String get sampleEdit => 'تعديل النتيجة';

  @override
  String get packingRelease => 'قرار التعبئة';

  @override
  String get lineAnalysisDone => 'اكتمل تحليل الخط';

  @override
  String get reviewResults => 'مراجعة التحاليل';

  @override
  String get prodQualitySamplesTab => 'العينات';

  @override
  String get prodQualityResultsTab => 'النتائج';

  @override
  String get prodQualityChecksTab => 'القرارات';

  @override
  String get prodQualityCreateSample => 'إنشاء عينة';

  @override
  String get prodQualityCreateResult => 'إنشاء نتيجة';

  @override
  String get prodQualitySamplesEmpty => 'لا توجد عينات إنتاج متاحة.';

  @override
  String get prodQualityResultsEmpty => 'لا توجد نتائج معمل إنتاج متاحة.';

  @override
  String get prodQualityChecksEmpty => 'لا توجد قرارات جودة إنتاج متاحة.';

  @override
  String get prodQualityNoOrdersNeedSample =>
      'لا توجد أوامر إنتاج تحتاج إلى عينة الآن.';

  @override
  String get prodQualityNoBatchesNeedSample =>
      'لا توجد دفعات إنتاج بانتظار أخذ عينة الآن.';

  @override
  String prodQualityBatchBags(String count) {
    return 'إجمالي العبوات: $count';
  }

  @override
  String prodQualityBatchOrder(String order) {
    return 'أمر الإنتاج: $order';
  }

  @override
  String get prodQualityPendingDecisionsEmpty =>
      'لا توجد عينات مكتملة تنتظر قرار الجودة.';

  @override
  String get prodQualityNeedsSampleFilter => 'بحاجة إلى عينة';

  @override
  String get prodQualitySampledFilter => 'تم أخذ العينة';

  @override
  String get prodQualityDecisionPendingFilter => 'في انتظار القرار';

  @override
  String get prodQualityDecisionHistoryFilter => 'قرارات سابقة';

  @override
  String get prodQualityDecisionStatusFilter => 'حالة القرار';

  @override
  String get prodQualityDecisionWaitingSubtitle =>
      'تم إدخال التحاليل وهذه العينة تنتظر قرار الجودة.';

  @override
  String get prodQualityCreateSampleAction => 'إنشاء عينة';

  @override
  String get prodQualityMeasuredValue => 'القيمة المقاسة';

  @override
  String get prodQualityMeasuredValueHint => 'أدخل القيمة المقاسة';

  @override
  String get prodQualityCreateResultAction => 'إنشاء نتيجة';

  @override
  String prodQualitySampleLabel(int id) {
    return 'عينة #$id';
  }

  @override
  String prodQualityCheckLabel(int id) {
    return 'قرار #$id';
  }

  @override
  String get prodQualityProductionOrder => 'أمر إنتاج';

  @override
  String get prodQualityProductionOrderHint => 'ابحث برقم الأمر';

  @override
  String get prodQualityQuantityTaken => 'الكمية المأخوذة';

  @override
  String get prodQualityQuantityTakenHint => 'كمية العينة اختياري';

  @override
  String get prodQualityNoOrders => 'لا توجد أوامر إنتاج';

  @override
  String get prodQualitySampleLabelSelect => 'اختر عينة';

  @override
  String get prodQualitySampleSearchHint => 'ابحث بكود الأمر';

  @override
  String get prodQualityNoSamples => 'لا توجد عينات متاحة';

  @override
  String get prodQualityParameter => 'برامتر التحليل';

  @override
  String get prodQualityParameterHint => 'ابحث باسم البرامتر';

  @override
  String get prodQualityNoParameters => 'لا توجد برامترات تحليل';

  @override
  String get prodQualityStatusPending => 'قيد الانتظار';

  @override
  String get prodQualityStatusCompleted => 'مكتمل';

  @override
  String get prodQualityStatusInvalid => 'غير صالح';

  @override
  String get prodQualityStatusAccepted => 'مقبول';

  @override
  String get prodQualityStatusRejected => 'مرفوض';

  @override
  String get prodQualityStatusRelease => 'صرف';

  @override
  String get prodQualityStatusQuarantine => 'حجر';

  @override
  String get productionScreensSubtitle =>
      'شاشات الإنتاج مفصولة لبقاء الأوامر والتفاصيل ومتابعة المعمل واضحة.';

  @override
  String get productionOrders => 'أوامر الإنتاج';

  @override
  String get productionOrderDetails => 'تفاصيل أوامر الإنتاج';

  @override
  String get productionLabSamples => 'عينات معمل الإنتاج';

  @override
  String get productionLabResults => 'نتائج معمل الإنتاج';

  @override
  String get productionReserveMaterials => 'حجز المواد';

  @override
  String rawWorkflowBatch(int id) {
    return 'دفعة #$id';
  }

  @override
  String get rawWorkflowSupplierWeight => 'وزن المورد';

  @override
  String get rawWorkflowWarehouse => 'المخزن';

  @override
  String get rawWorkflowLoadMore => 'تحميل المزيد';

  @override
  String get rawWorkflowRefresh => 'تحديث';

  @override
  String get rawQualityTitle => 'جودة الخامات';

  @override
  String get rawQualitySubtitle =>
      'تابع كل دفعة مستلمة من أخذ العينة حتى قرار الجودة النهائي.';

  @override
  String rawQualityQueueCount(int count) {
    return '$count دفعة داخل مسار الجودة';
  }

  @override
  String get rawQualityEmpty => 'لا توجد دفعات تحتاج إجراء من الجودة حاليًا.';

  @override
  String get rawQualityTakeSample => 'أخذ عينة';

  @override
  String get rawQualityEnterAnalysis => 'إدخال التحاليل';

  @override
  String get rawQualityReviewAnalysis => 'مراجعة التحاليل';

  @override
  String get rawQualityAwaitingInventory => 'مقبولة — بانتظار المخزن';

  @override
  String get rawWorkflowPostQuality => 'ما بعد الجودة';

  @override
  String get rawWorkflowAwaitingWeight => 'بانتظار وزن الميزان';

  @override
  String get rawWorkflowWeightRecorded => 'تم تسجيل وزن الميزان';

  @override
  String get rawWorkflowInventoryReceipt => 'استلام المخزون';

  @override
  String get rawWorkflowInventoryReceived => 'تم الاستلام بالمخزون';

  @override
  String get rawWorkflowNotApplicable => 'غير مطلوب';

  @override
  String get rawQualityRejected => 'مرفوضة';

  @override
  String get rawQualityCompleted => 'اكتملت الجودة';

  @override
  String get rawQualityEditDecision => 'تعديل قرار الجودة';

  @override
  String get rawQualityTakingSample => 'جارٍ أخذ العينة…';

  @override
  String get rawQualitySampleSuccess => 'تم إنشاء العينة بنجاح.';

  @override
  String get rawQualitySamplingTab => 'أخذ العينات';

  @override
  String get rawQualityAnalysisTab => 'إدخال التحاليل';

  @override
  String get rawQualityDecisionTab => 'قرار الجودة';

  @override
  String rawQualitySamplingCount(int count) {
    return '$count دفعة متاحة لأخذ العينات';
  }

  @override
  String rawQualitySamplesCount(int count) {
    return '$count عينة';
  }

  @override
  String rawQualityDecisionCount(int count) {
    return '$count دفعة جاهزة للقرار';
  }

  @override
  String get rawQualitySamplingEmpty =>
      'لا توجد دفعات مستلمة متاحة لأخذ العينات.';

  @override
  String get rawQualityAnalysisEmpty => 'لا توجد عينات متاحة لإدخال التحاليل.';

  @override
  String get rawQualityDecisionEmpty => 'لا توجد دفعات جاهزة لقرار الجودة.';

  @override
  String rawQualitySampleCount(int count) {
    return 'تم أخذ $count عينة';
  }

  @override
  String rawQualitySampleCountConfirmation(int count) {
    return 'عدد العينات الحالية: $count';
  }

  @override
  String get rawQualityTakeAnotherSamplePrompt => 'هل تريد أخذ عينة أخرى؟';

  @override
  String get rawQualityTakeAnotherSample => 'أخذ عينة';

  @override
  String get rawQualityEditAnalysis => 'تعديل التحليل';

  @override
  String get rawAnalysisTitle => 'استكمال تحاليل العينة';

  @override
  String rawAnalysisSampleNumber(String number) {
    return 'العينة $number';
  }

  @override
  String get rawAnalysisChemical => 'التحاليل الكيميائية';

  @override
  String get rawAnalysisPhysical => 'التحاليل الفيزيائية';

  @override
  String get rawAnalysisValue => 'القيمة المقاسة';

  @override
  String get rawAnalysisSop => 'إجراء التشغيل SOP';

  @override
  String get rawAnalysisSelectSop => 'اختر SOP';

  @override
  String rawAnalysisNormalRange(String min, String max) {
    return 'الطبيعي: $min – $max';
  }

  @override
  String rawAnalysisReference(String value) {
    return 'المرجع: $value';
  }

  @override
  String rawAnalysisRejectReference(String value) {
    return 'الرفض عند: $value';
  }

  @override
  String get rawAnalysisRequired => 'أدخل نتيجة تحليل واحدة على الأقل.';

  @override
  String get rawAnalysisInvalidValue => 'أدخل قيمة رقمية صحيحة.';

  @override
  String get rawAnalysisAtLeastOne => 'أدخل نتيجة واحدة على الأقل قبل الحفظ.';

  @override
  String get rawAnalysisSopNotConfigured => 'لم يتم تحديد SOP لهذا البرامتر';

  @override
  String get rawAnalysisSaveAll => 'حفظ التحاليل';

  @override
  String get rawAnalysisSaveSuccess => 'تم حفظ تحاليل العينة.';

  @override
  String rawAnalysisResultsSummary(int count) {
    return '$count نتيجة تحليل';
  }

  @override
  String get rawQualityDecisionTitle => 'قرار الجودة';

  @override
  String get rawQualityDecisionHint => 'ملاحظات القرار — اختياري';

  @override
  String get rawQualityAccept => 'قبول الدفعة';

  @override
  String get rawQualityReject => 'رفض الدفعة';

  @override
  String get rawQualityPartialReject => 'رفض جزئي';

  @override
  String get rawQualityFollowUp => 'قبول مع متابعة';

  @override
  String get rawQualityAcceptConfirm =>
      'قبول هذه الدفعة وإرسالها للمخزن لتسجيل الوزن النهائي؟';

  @override
  String get rawQualityRejectConfirm =>
      'رفض هذه الدفعة؟ لن تظهر ضمن الدفعات المتاحة للإدخال بالمخزن.';

  @override
  String get rawQualityPartialRejectConfirm =>
      'رفض جزئي لهذه الدفعة؟ لن يتاح الجزء المرفوض للإدخال بالمخزن.';

  @override
  String get rawQualityFollowUpConfirm => 'قبول هذه الدفعة مع إجراء متابعة؟';

  @override
  String get rawQualityDecisionSuccess => 'تم حفظ قرار الجودة.';

  @override
  String get rawInventoryTitle => 'استلام الخامات';

  @override
  String get rawInventorySubtitle =>
      'بعد قبول الجودة، سجّل المخزن والـ Lot ثم وزن الميزان الفعلي، وبعدها حرّر المركبة.';

  @override
  String rawInventoryQueueCount(int count) {
    return '$count استلام خام داخل دورة العمل';
  }

  @override
  String get rawInventoryEmpty =>
      'لا توجد استلامات خام بانتظار استكمال دورة الاستلام.';

  @override
  String get rawInventoryEnterStock => 'إدخال المخزن';

  @override
  String get rawInventoryActualWeight => 'وزن الميزان الفعلي';

  @override
  String get rawInventoryWeightRequired => 'أدخل وزنًا فعليًا أكبر من صفر.';

  @override
  String rawInventoryVariance(String value) {
    return 'الفرق عن وزن المورد: $value';
  }

  @override
  String get rawInventoryConfirm =>
      'هل تريد تأكيد وزن الميزان الفعلي؟ ستُقفل القيمة والصورة بعد خروج السيارة.';

  @override
  String get rawInventorySuccess =>
      'تم تسجيل وزن الميزان ودخول الكمية المقبولة إلى المخزون المتاح. حرّر المركبة لإنهاء الدورة.';

  @override
  String get rawReceivingAwaitingWeight => 'بانتظار الوزن';

  @override
  String get rawReceivingAwaitingStorage => 'مقبولة — بانتظار بيانات المخزن';

  @override
  String get rawReceivingWaitingPrevious =>
      'بانتظار اكتمال الخطوة الإلزامية السابقة';

  @override
  String get rawWorkflowActor => 'المستخدم';

  @override
  String get rawReceivingAwaitingRelease => 'بانتظار خروج السيارة';

  @override
  String get rawReceivingComplete => 'اكتمل الاستلام';

  @override
  String get rawReceivingRecordWeight => 'تسجيل وزن الميزان';

  @override
  String get rawReceivingRecordStorage => 'تسجيل التخزين';

  @override
  String get rawReceivingStorageSilo => 'صومعة التخزين';

  @override
  String get rawReceivingStorageSiloHint => 'اختر صومعة التخزين';

  @override
  String get rawReceivingSiloRequired => 'اختر صومعة التخزين للخامات السائبة.';

  @override
  String get rawReceivingStorageConfirm =>
      'هل تريد تأكيد موقع التخزين ورقم تشغيلة المورد؟';

  @override
  String get rawReceivingStorageSuccess =>
      'تم تسجيل موقع التخزين ورقم تشغيلة المورد.';

  @override
  String get rawWorkflowStorageRecorded => 'تم تسجيل المخزن';

  @override
  String get rawReceivingReleaseVehicle => 'خروج السيارة';

  @override
  String get rawReceivingReleaseConfirmTitle => 'خروج السيارة';

  @override
  String get rawReceivingReleaseConfirmMessage =>
      'هل تريد تأكيد خروج السيارة؟ ستُقفل بيانات المخزن ووزن الميزان بعد هذه العملية.';

  @override
  String get rawReceivingReleaseSuccess =>
      'تم خروج السيارة واكتمال دورة الاستلام.';

  @override
  String get rawSilosTab => 'الصوامع';

  @override
  String get rawSilosEmpty => 'لا توجد صوامع تخزين خامات';

  @override
  String get rawLayerBlocked => 'غير متاح للسحب';

  @override
  String get rawInventoryCurrentTab => 'المخزون الحالي';

  @override
  String get rawInventoryReceivingTab => 'استقبال الخام';

  @override
  String get rawInventoryFinishedProductTab => 'منتج نهائي';

  @override
  String rawInventoryCurrentCount(int count) {
    return '$count سجل مخزون خامات';
  }

  @override
  String rawInventoryProductCount(int count) {
    return '$count سجل مخزون منتج نهائي';
  }

  @override
  String get rawInventoryCurrentEmpty => 'لا يوجد مخزون خامات مسجل حاليًا.';

  @override
  String rawInventoryItemsCount(int count) {
    return '$count صنف';
  }

  @override
  String rawInventoryReserved(String value) {
    return 'المحجوز: $value';
  }

  @override
  String get rawInventoryScaleImage => 'صورة الميزان (إجباري)';

  @override
  String get rawInventoryScaleImageHint => 'أضف صورة واضحة للوزن المقاس';

  @override
  String get rawInventoryImageRequired =>
      'صورة الميزان مطلوبة قبل إدخال الخام إلى المخزن.';

  @override
  String get rawInventoryTakePhoto => 'التقاط صورة';

  @override
  String get rawInventoryChoosePhoto => 'اختيار من المعرض';

  @override
  String get rawInventoryAddProductTitle => 'إضافة مخزون منتج نهائي';

  @override
  String get rawInventoryProduct => 'المنتج النهائي';

  @override
  String get rawInventoryProductQuantity => 'الكمية المضافة';

  @override
  String get rawInventoryAddProduct => 'إضافة للمخزون';

  @override
  String get rawInventoryProductRequired =>
      'اختر المنتج والمخزن ثم أدخل كمية أكبر من صفر.';

  @override
  String get rawInventoryAddProductConfirm =>
      'تأكيد إضافة كمية المنتج النهائي إلى المخزن المحدد؟';

  @override
  String get rawInventoryProductSuccess => 'تمت إضافة مخزون المنتج النهائي.';

  @override
  String get rawInventoryProductEmpty =>
      'لا يوجد مخزون منتجات نهائية مسجل حاليًا.';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get entryTitle => 'تسجيل دخول / خروج';

  @override
  String get entrySubtitle =>
      'تسجيل الخامات الواردة وربط كل بيان بمصدره من النظام.';

  @override
  String get entryForm => 'بيانات الدخول';

  @override
  String get entryRawMaterial => 'الخامة';

  @override
  String get entryRawMaterialHint => 'اختر الخامة من البيانات';

  @override
  String get rawMaterialHint => 'اختر الخامة من البيانات';

  @override
  String get entryPurchaseOrderDetail => 'تفصيل أمر الشراء';

  @override
  String get entryPurchaseOrderDetailHint => 'اختر بند أمر الشراء';

  @override
  String get entryWarehouse => 'المخزن';

  @override
  String get entryHandlingMode => 'شكل الاستلام';

  @override
  String get entryHandlingPackaged => 'معبأ';

  @override
  String get entryHandlingBulk => 'سائب';

  @override
  String get entryWarehouseHint => 'اختر مخزن الاستلام';

  @override
  String get entryDriver => 'السائق';

  @override
  String get entryDriverHint => 'اختر أو اكتب اسم السائق';

  @override
  String get entryVehicleNo => 'رقم السيارة';

  @override
  String get entryVehicleNoHint => 'مثال: أ ب ج 123';

  @override
  String get entryQuantity => 'كمية المورد';

  @override
  String get entryQuantityHint => 'أدخل الكمية';

  @override
  String get entryLotNo => 'رقم اللوط';

  @override
  String get entryLotNoHint => 'اختياري';

  @override
  String get entryExpiryDate => 'تاريخ الصلاحية';

  @override
  String get entryExpiryDateHint => 'YYYY-MM-DD';

  @override
  String get entrySubmit => 'تسجيل دخول الخامة';

  @override
  String get entryRefreshLookups => 'تحديث بيانات الاختيار';

  @override
  String get entryRequiredFields =>
      'اختر بند أمر الشراء والخامة والمخزن وأدخل وزن المورد.';

  @override
  String get entryInvalidDate => 'تاريخ الصلاحية يجب أن يكون بصيغة YYYY-MM-DD.';

  @override
  String get entryAllStatuses => 'الكل';

  @override
  String get entryPendingFilter => 'قيد الانتظار';

  @override
  String get entryApprovedFilter => 'معتمدة';

  @override
  String get entryRejectedFilter => 'مرفوضة';

  @override
  String get entryLast24Hours => 'آخر 24 ساعة';

  @override
  String get entryAllDates => 'كل التواريخ';

  @override
  String get entryYesterday => 'أمس';

  @override
  String get entryCustomDate => 'تاريخ مخصص';

  @override
  String get entryIntake => 'الاستلام';

  @override
  String get entryProduction => 'الإنتاج';

  @override
  String get entryQuality => 'الجودة';

  @override
  String get entrySupplierWeight => 'وزن المورد';

  @override
  String get entryIdLabel => 'المعرف';

  @override
  String get entryDateLabel => 'التاريخ';

  @override
  String get entryEmptyTitle => 'لا توجد خامات واردة';

  @override
  String get entryEmptyMessage => 'لا توجد سجلات مطابقة للحالة الحالية.';

  @override
  String get entryErrorTitle => 'تعذر تحميل دخول الخامات';

  @override
  String get entryRetry => 'إعادة المحاولة';

  @override
  String get entrySubmitSuccess => 'تم تسجيل دخول الخامة.';

  @override
  String get entryTotalEntries => 'إجمالي السجلات';

  @override
  String get entryWaitingQuality => 'في الجودة';

  @override
  String get entryStocked => 'دخل المخزن';

  @override
  String get entryRejected => 'مرفوض';

  @override
  String get entrySupplier => 'المورد';

  @override
  String get entryNoSupplier => 'بدون مورد';

  @override
  String get entryNoWarehouse => 'بدون مخزن';

  @override
  String get entryAcceptedQuantity => 'مقبول';

  @override
  String get entryAvailableQuantity => 'متاح';

  @override
  String entryPoDetailSummary(String supplier, String available) {
    return '$supplier • $available';
  }

  @override
  String entryQuantityExceedsAvailable(String available) {
    return 'الكمية تتجاوز الكمية المتاحة في أمر الشراء ($available). أدخل كمية حتى الحد المتاح.';
  }

  @override
  String get entryMeasuredQuantity => 'مقاس';

  @override
  String get entrySampled => 'عينة';

  @override
  String get entryLabDone => 'المعمل';

  @override
  String get entryQcDone => 'جودة';

  @override
  String get entryStock => 'مخزن';

  @override
  String get entryMetaSeparator => ': ';

  @override
  String entryIdPrefix(String code) {
    return '#$code';
  }

  @override
  String entryDateFormat(String label, String separator, String date) {
    return '$label$separator$date';
  }

  @override
  String entryIdFormat(String label, String separator, String code) {
    return '$label$separator#$code';
  }

  @override
  String entryQuantityValue(String value, String unit) {
    return '$value $unit';
  }

  @override
  String get cardStepperArrived => 'وصلت';

  @override
  String get cardStepperSampled => 'تم أخذ عينة';

  @override
  String get cardStepperLab => 'المعمل';

  @override
  String get cardStepperQc => 'جودة';

  @override
  String get cardStepperDecision => 'القرار';

  @override
  String get cardStepperVehicleExit => 'خروج السيارة';

  @override
  String get cardStepperRejected => 'مرفوضة';

  @override
  String get cardStepperApproved => 'معتمدة';

  @override
  String get cardStepperCompleted => 'تمت';

  @override
  String get cardStepperPending => 'قيد الانتظار';

  @override
  String get cardStepperProcessing => 'قيد المعالجة';

  @override
  String cardStepperBy(String name) {
    return 'بواسطة: $name';
  }

  @override
  String cardStepperDetailArrived(String driver) {
    return 'بواسطة: $driver';
  }

  @override
  String get inventoryLastLoaded => 'آخر تحميل';

  @override
  String get inventoryDownloadPdf => 'تنزيل PDF';

  @override
  String get inventoryTotal => 'الإجمالي';

  @override
  String get inventoryAvailable => 'المتاح';

  @override
  String get inventoryReserved => 'المحجوز';

  @override
  String get inventoryPdfItem => 'الصنف';

  @override
  String get inventoryPdfWarehouse => 'المخزن';

  @override
  String get inventoryPdfTotal => 'الإجمالي';

  @override
  String get inventoryPdfAvailable => 'المتاح';

  @override
  String get inventoryPdfReserved => 'المحجوز';

  @override
  String get inventoryPdfUnit => 'الوحدة';

  @override
  String get inventoryPdfLastLoaded => 'آخر تحميل';

  @override
  String get inventoryPdfItems => 'العناصر';

  @override
  String get separatorDot => ' • ';

  @override
  String get logoutTitle => 'تسجيل الخروج';

  @override
  String inventoryTruncatedWarning(Object count) {
    return 'تم عرض أول $count عنصر بسبب الحد الأقصى';
  }

  @override
  String inventoryPdfTruncatedNote(Object count) {
    return 'ملاحظة: التقرير قد لا يكون كاملاً (محدود بـ $count عنصر)';
  }

  @override
  String get prodQualityResolvingProduct => 'جارٍ تحديد المنتج...';

  @override
  String get prodQualityNoParametersForProduct =>
      'لا توجد بارامترات تحليل تطابق منتج هذه العينة. لا يمكن إرسال النتيجة.';

  @override
  String get inventoryPdfExportError => 'فشل تصدير PDF. حاول مرة أخرى.';

  @override
  String get commercialHubSubtitle =>
      'إدارة المشتريات والمبيعات ودخول الخامات.';

  @override
  String get rawMaterialEntryTitle => 'تسجيل دخول / خروج';

  @override
  String get rawMaterialEntrySubtitle => 'تسجيل الخامات الواردة.';

  @override
  String get purchaseOrdersTitle => 'أوامر الشراء';

  @override
  String get purchaseOrdersSubtitle => 'إنشاء وإدارة أوامر الشراء.';

  @override
  String get salesOrdersTitle => 'أوامر البيع';

  @override
  String get salesOrdersSubtitle => 'إنشاء وإدارة أوامر البيع.';

  @override
  String get purchaseOrderCreate => 'إنشاء أمر شراء';

  @override
  String get purchaseOrderEdit => 'تعديل أمر شراء';

  @override
  String get purchaseOrderSupplier => 'المورد';

  @override
  String get purchaseOrderSupplierHint => 'ابحث باسم المورد';

  @override
  String get purchaseOrderExpectedDate => 'التاريخ المتوقع';

  @override
  String get purchaseOrderExpectedDateHint => 'YYYY-MM-DD';

  @override
  String get purchaseOrderNotes => 'ملاحظات';

  @override
  String get purchaseOrderNotesHint => 'ملاحظات اختيارية';

  @override
  String get purchaseOrderSave => 'حفظ الأمر';

  @override
  String get purchaseOrderDeleteConfirm => 'حذف أمر الشراء هذا؟';

  @override
  String get purchaseOrderNoOrders => 'لا توجد أوامر شراء.';

  @override
  String get purchaseOrderAll => 'الكل';

  @override
  String get purchaseOrderOpen => 'مفتوح';

  @override
  String get purchaseOrderClosed => 'مغلق';

  @override
  String get purchaseOrderStatus => 'الحالة التجارية';

  @override
  String get purchaseOrderStatusDraft => 'مسودة';

  @override
  String get purchaseOrderStatusOrdered => 'تم الطلب';

  @override
  String get purchaseOrderStatusReceived => 'تم الاستلام';

  @override
  String get purchaseOrderStatusCancelled => 'ملغي';

  @override
  String get purchaseOrderClose => 'إغلاق تشغيلي';

  @override
  String get purchaseOrderReopen => 'إعادة الفتح';

  @override
  String get purchaseOrderCloseReason => 'سبب الإغلاق (اختياري)';

  @override
  String get purchaseOrderReopenReason => 'سبب إعادة الفتح (اختياري)';

  @override
  String get purchaseOrderCloseConfirm =>
      'هل تريد إغلاق أمر الشراء؟ لن يكون متاحًا لاستلام خامات جديدة.';

  @override
  String get purchaseOrderReopenConfirm =>
      'هل تريد إعادة فتح أمر الشراء للاستلام التشغيلي؟';

  @override
  String get purchaseOrderClosedReadOnly =>
      'أمر الشراء مغلق تشغيليًا، وخطوطه متاحة للقراءة فقط.';

  @override
  String get purchaseOrderCloseSuccess => 'تم إغلاق أمر الشراء.';

  @override
  String get purchaseOrderReopenSuccess => 'تمت إعادة فتح أمر الشراء.';

  @override
  String get purchaseOrderTotalQuantity => 'إجمالي الكمية';

  @override
  String get purchaseOrderTotalAmount => 'إجمالي القيمة';

  @override
  String get purchaseOrderCreatedBy => 'أنشأه';

  @override
  String get purchaseOrderAdvancedFilters => 'فلاتر متقدمة';

  @override
  String get purchaseOrderCreatedAfter => 'تاريخ الإنشاء من';

  @override
  String get purchaseOrderCreatedBefore => 'تاريخ الإنشاء إلى';

  @override
  String get purchaseOrderExpectedAfter => 'التوريد المتوقع من';

  @override
  String get purchaseOrderExpectedBefore => 'التوريد المتوقع إلى';

  @override
  String get purchaseOrderClearFilters => 'مسح الفلاتر المتقدمة';

  @override
  String get purchaseOrderDetailCreate => 'إضافة بند';

  @override
  String get purchaseOrderDetailEdit => 'تعديل بند';

  @override
  String get purchaseOrderDetailRawMaterial => 'الخامة';

  @override
  String get purchaseOrderDetailRawMaterialHint => 'ابحث عن خامة';

  @override
  String get purchaseOrderDetailQuantity => 'الكمية';

  @override
  String get purchaseOrderDetailQuantityHint => 'أدخل الكمية';

  @override
  String get purchaseOrderDetailUnit => 'الوحدة';

  @override
  String get purchaseOrderDetailUnitHint => 'اختر الوحدة';

  @override
  String get purchaseOrderDetailPriceUnit => 'سعر الوحدة';

  @override
  String get purchaseOrderDetailPriceUnitHint => 'أدخل سعر الوحدة';

  @override
  String get purchaseOrderDetailDeleteConfirm => 'حذف هذا البند؟';

  @override
  String get purchaseOrderDetailNoItems => 'لا توجد بنود.';

  @override
  String get purchaseOrderReceivedQuantity => 'المستلم';

  @override
  String get purchaseOrderAvailable => 'المتاح';

  @override
  String get salesOrderCreate => 'إنشاء أمر بيع';

  @override
  String get salesOrderEdit => 'تعديل أمر بيع';

  @override
  String get salesOrderCustomer => 'العميل';

  @override
  String get salesOrderCustomerHint => 'ابحث باسم العميل';

  @override
  String get salesOrderWarehouseSource => 'المخزن المصدر';

  @override
  String get salesOrderWarehouseSourceHint => 'اختر المخزن';

  @override
  String get salesOrderDeliveryDate => 'تاريخ التسليم';

  @override
  String get salesOrderDeliveryDateHint => 'YYYY-MM-DD';

  @override
  String get salesOrderOrderNo => 'رقم الأمر';

  @override
  String get salesOrderOrderNoHint => 'أدخل رقم الأمر';

  @override
  String get salesOrderNotes => 'ملاحظات';

  @override
  String get salesOrderNotesHint => 'ملاحظات اختيارية';

  @override
  String get salesOrderTotalOrdered => 'الإجمالي المطلوب';

  @override
  String get salesOrderTotalLoaded => 'الإجمالي المحمّل';

  @override
  String get salesOrderSave => 'حفظ الأمر';

  @override
  String get salesOrderDeleteConfirm => 'حذف أمر البيع هذا؟';

  @override
  String get salesOrderNoOrders => 'لا توجد أوامر بيع.';

  @override
  String get salesOrderDetailCreate => 'إضافة منتج';

  @override
  String get salesOrderDetailEdit => 'تعديل منتج';

  @override
  String get salesOrderDetailProduct => 'المنتج';

  @override
  String get salesOrderDetailProductHint => 'ابحث عن منتج';

  @override
  String get salesOrderDetailQuantity => 'الكمية';

  @override
  String get salesOrderDetailQuantityHint => 'أدخل الكمية';

  @override
  String get salesOrderDetailPriceUnit => 'سعر الوحدة';

  @override
  String get salesOrderDetailPriceUnitHint => 'أدخل سعر الوحدة';

  @override
  String get salesOrderDetailDeleteConfirm => 'حذف هذا البند؟';

  @override
  String get salesOrderDetailNoItems => 'لا توجد بنود.';

  @override
  String get salesOrderLoadedQuantity => 'المحمّل';

  @override
  String get salesOrderStatusTitle => 'تغيير الحالة';

  @override
  String get salesOrderStatusCurrent => 'الحالة الحالية';

  @override
  String get salesOrderStatusUpdate => 'تحديث الحالة';

  @override
  String salesOrderStatusConfirm(String status) {
    return 'تغيير الحالة إلى $status؟';
  }

  @override
  String get salesOrderStatusSuccess => 'تم تحديث الحالة.';

  @override
  String get orderStatusDraft => 'مسودة';

  @override
  String get orderStatusConfirmed => 'مؤكد';

  @override
  String get orderStatusLoading => 'جار التحميل';

  @override
  String get orderStatusCompleted => 'مكتمل';

  @override
  String get orderStatusPartial => 'جزئي';

  @override
  String get orderStatusCancelled => 'ملغي';

  @override
  String get orderStatusPlanned => 'مخطط';

  @override
  String get orderStatusReserved => 'محجوز';

  @override
  String get orderStatusInProgress => 'قيد التنفيذ';

  @override
  String get productionOrdersTitle => 'أوامر الإنتاج';

  @override
  String get productionOrdersSubtitle => 'إدارة أوامر الإنتاج.';

  @override
  String get productionMaterialsTitle => 'مواد الإنتاج';

  @override
  String get productionCurrentTitle => 'الإنتاج الحالي';

  @override
  String get productionStatusTitle => 'الحالة والإجراءات';

  @override
  String get productionCreateOrder => 'إنشاء أمر';

  @override
  String get productionEditOrder => 'تعديل أمر';

  @override
  String get productionProductName => 'اسم المنتج';

  @override
  String get productionProductNameHint => 'أدخل اسم المنتج';

  @override
  String get productionFormula => 'التركيبة';

  @override
  String get productionFormulaHint => 'ابحث عن تركيبة';

  @override
  String get productionTotalTons => 'إجمالي الأطنان';

  @override
  String get productionTotalTonsHint => 'أدخل إجمالي الأطنان';

  @override
  String get productionScheduledStart => 'البداية المجدولة';

  @override
  String get productionScheduledStartHint => 'YYYY-MM-DD';

  @override
  String get productionWarehouse => 'مخزن المنتج النهائي';

  @override
  String get productionWarehouseHint => 'اختر المخزن';

  @override
  String get productionOrderNo => 'رقم الأمر';

  @override
  String get productionOrderDeleteConfirm => 'حذف أمر الإنتاج هذا؟';

  @override
  String get productionNoOrders => 'لا توجد أوامر إنتاج.';

  @override
  String get productionMaterialCreate => 'إضافة مادة';

  @override
  String get productionMaterialEdit => 'تعديل مادة';

  @override
  String get productionMaterialRawMaterial => 'الخامة';

  @override
  String get productionMaterialRawMaterialHint => 'ابحث عن خامة واردة';

  @override
  String get productionMaterialQuantityTons => 'الكمية (طن)';

  @override
  String get productionMaterialQuantityTonsHint => 'أدخل الأطنان';

  @override
  String get productionMaterialDeleteConfirm => 'حذف هذه المادة؟';

  @override
  String get productionNoMaterials => 'لا توجد مواد لهذا الأمر.';

  @override
  String get productionStatusCurrent => 'الحالة الحالية';

  @override
  String get productionStatusUpdate => 'تحديث الحالة';

  @override
  String productionStatusConfirm(String status) {
    return 'تغيير الحالة إلى $status؟';
  }

  @override
  String get productionStatusSuccess => 'تم تحديث الحالة.';

  @override
  String get productionReserveConfirm => 'تأكيد حجز المواد؟';

  @override
  String get productionReserveSuccess => 'تم حجز المواد.';

  @override
  String get productionCurrentEmpty => 'لا توجد أوامر إنتاج نشطة.';

  @override
  String get prodStatusPlanned => 'مخطط';

  @override
  String get prodStatusReserved => 'محجوز';

  @override
  String get prodStatusInProgress => 'قيد التشغيل';

  @override
  String get prodStatusCompleted => 'مكتمل';

  @override
  String get prodStatusCancelled => 'ملغي';

  @override
  String get inventoryRawWarehouseTab => 'مخزن الخامات';

  @override
  String get inventoryProductWarehouseTab => 'مخزن المنتجات';

  @override
  String get rawInventoryManualMovementTab => 'حركة يدوية';

  @override
  String get productInventoryStockTab => 'المخزون الحالي';

  @override
  String get productInventoryReceiveTab => 'استلام منتج';

  @override
  String get productInventoryManualMovementTab => 'حركة يدوية';

  @override
  String get inventoryMovementHistoryTitle => 'حركة المخزون';

  @override
  String get inventoryMovementManualTitle => 'حركة مخزون يدوية';

  @override
  String get inventoryMovementIn => 'دخول';

  @override
  String get inventoryMovementOut => 'خروج';

  @override
  String get inventoryMovementType => 'نوع الحركة';

  @override
  String get inventoryMovementQuantity => 'كمية الحركة';

  @override
  String get inventoryMovementConfirm => 'تأكيد تسجيل حركة المخزون اليدوية؟';

  @override
  String get inventoryMovementSuccess => 'تم تسجيل حركة المخزون.';

  @override
  String get inventoryMovementSelectStock => 'اختر صنف مخزون أولا.';

  @override
  String get inventoryMovementRequired =>
      'اختر الصنف ونوع الحركة وأدخل كمية أكبر من صفر.';

  @override
  String get inventoryMovementEmpty => 'لا توجد حركات مسجلة لهذا الصنف.';

  @override
  String get inventoryMovementUser => 'المستخدم';

  @override
  String get inventoryMovementTime => 'الوقت';

  @override
  String get inventoryMovementReference => 'المرجع';

  @override
  String get inventoryMovementManualReference => 'حركة يدوية';

  @override
  String get inventoryMovementLoadMore => 'تحميل حركات أكثر';

  @override
  String get productReceiveEmpty =>
      'لا توجد قرارات جودة إنتاج مقبولة تنتظر الاستلام بالمخزن.';

  @override
  String get productReceiveAction => 'استلام بالمخزن';

  @override
  String productReceiveConfirm(String quantity) {
    return 'استلام $quantity في مخزون المنتج النهائي؟';
  }

  @override
  String get productReceiveSuccess => 'تم استلام المنتج النهائي في المخزون.';

  @override
  String productReceiveRemaining(String quantity) {
    return 'المتبقي للاستلام: $quantity';
  }

  @override
  String get productReceiveWarehouseMissing =>
      'اختر مخزن المنتج النهائي قبل الاستلام.';

  @override
  String get productReceiveAlreadyDone =>
      'لا توجد كمية متبقية للاستلام لهذا الأمر.';

  @override
  String get productReceiveDetailLoading =>
      'جار تحميل تفاصيل استلام الإنتاج...';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonFilter => 'تصفية';

  @override
  String get commonAllStatuses => 'جميع الحالات';

  @override
  String get commonCreate => 'إنشاء';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonLoading => 'جار التحميل...';

  @override
  String get commonError => 'حدث خطأ.';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonNoResults => 'لا توجد نتائج.';

  @override
  String get commonFieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get orderSearchHint => 'ابحث برقم الأمر أو الاسم...';

  @override
  String get orderStatusFilter => 'تصفية حسب الحالة';

  @override
  String get catalogProductsTitle => 'المنتجات';

  @override
  String get catalogProductsSubtitle =>
      'إعداد الإنتاج والتركيبات والعبوات والمرتجع والهالك';

  @override
  String get catalogProductCreate => 'إنشاء منتج';

  @override
  String get catalogProductEdit => 'تعديل المنتج';

  @override
  String get catalogProductEmpty => 'لا توجد منتجات مطابقة للبحث الحالي.';

  @override
  String get catalogProductCode => 'كود المنتج';

  @override
  String get catalogProductName => 'اسم المنتج';

  @override
  String get catalogProductCategory => 'تصنيف المنتج';

  @override
  String get catalogBaseUnit => 'الوحدة الأساسية';

  @override
  String get catalogReworkMaterial => 'خامة المرتجع';

  @override
  String get catalogReworkWarehouse => 'مخزن المرتجع';

  @override
  String get catalogWasteWarehouse => 'مخزن الهالك';

  @override
  String get catalogOptionalField => 'اختياري';

  @override
  String get catalogProductionReady => 'جاهز للإنتاج';

  @override
  String get catalogProductionNotReady => 'إعداد الإنتاج غير مكتمل';

  @override
  String get catalogProductSaved => 'تم حفظ المنتج بنجاح.';

  @override
  String get catalogPackagesTitle => 'مواصفات العبوات';

  @override
  String get catalogPackageAdd => 'إضافة عبوة';

  @override
  String get catalogPackageEdit => 'تعديل العبوة';

  @override
  String get catalogPackageName => 'اسم العبوة';

  @override
  String get catalogPackageWeight => 'وزن العبوة (كجم)';

  @override
  String get catalogPackageDefault => 'العبوة الافتراضية';

  @override
  String get catalogPackageActive => 'متاحة للدفعات الجديدة';

  @override
  String get catalogPackageSaved => 'تم حفظ مواصفات العبوة.';

  @override
  String get catalogPackageEmpty => 'لم تتم إضافة مواصفات عبوات.';

  @override
  String get catalogFormulasTitle => 'إصدارات التركيبات';

  @override
  String get catalogFormulasSubtitle =>
      'تركيبات الإنتاج بالكميات والنسب وإصدارات معتمدة';

  @override
  String get catalogFormulaCreate => 'إنشاء تركيبة';

  @override
  String get catalogFormulaEdit => 'تعديل مسودة التركيبة';

  @override
  String get catalogFormulaEmpty => 'لا توجد تركيبات مطابقة للفلاتر الحالية.';

  @override
  String get catalogFormulaProduct => 'المنتج';

  @override
  String get catalogFormulaCode => 'كود التركيبة';

  @override
  String get catalogFormulaName => 'اسم التركيبة';

  @override
  String get catalogFormulaBatchSize => 'حجم الدفعة المرجعي (كجم)';

  @override
  String catalogFormulaVersion(int version) {
    return 'الإصدار $version';
  }

  @override
  String get catalogFormulaIngredients => 'مكونات التركيبة';

  @override
  String get catalogFormulaIngredientQuantity => 'كمية الخامة';

  @override
  String get catalogFormulaIngredientAdd => 'إضافة خامة';

  @override
  String get catalogFormulaRawMaterial => 'الخامة';

  @override
  String get catalogFormulaPercentage => 'النسبة المئوية';

  @override
  String catalogFormulaTotal(String total) {
    return 'الإجمالي: $total';
  }

  @override
  String get catalogFormulaDuplicateMaterial =>
      'لا يمكن تكرار الخامة داخل التركيبة.';

  @override
  String get catalogFormulaApprove => 'اعتماد التركيبة';

  @override
  String get catalogFormulaNewVersion => 'إنشاء إصدار جديد';

  @override
  String get catalogFormulaSetDefault => 'تعيين كافتراضية';

  @override
  String get catalogFormulaDefault => 'افتراضية';

  @override
  String get catalogFormulaSaved => 'تم حفظ التركيبة بنجاح.';

  @override
  String get catalogFormulaActionDone => 'تم تنفيذ إجراء التركيبة بنجاح.';

  @override
  String get catalogStatusDraft => 'مسودة';

  @override
  String get catalogStatusApproved => 'معتمدة';

  @override
  String get catalogStatusRetired => 'متوقفة';

  @override
  String get catalogStatusLegacy => 'قديمة غير مصنفة';

  @override
  String get catalogLookupHint => 'اكتب للبحث';

  @override
  String get catalogLookupEmpty => 'لا توجد خيارات مطابقة.';

  @override
  String get catalogLookupError => 'تعذر تحميل الخيارات.';

  @override
  String get catalogConfirmDelete =>
      'هل تريد حذف هذا العنصر؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get catalogUnsavedProductPackages =>
      'احفظ المنتج أولًا قبل إضافة مواصفات العبوات.';

  @override
  String get catalogFormInvalid => 'أكمل جميع الحقول المطلوبة بقيم صحيحة.';

  @override
  String get catalogLoadMore => 'تحميل المزيد';

  @override
  String get productionWorkflowTitle => 'مساحة عمل الإنتاج';

  @override
  String get productionWorkflowSubtitle =>
      'متطلبات التركيبة وتحميل الصوامع والاستهلاك الفعلي والتشغيل والاستلام';

  @override
  String get productionPlannedQuantity => 'الكمية المخططة';

  @override
  String get productionUnit => 'الوحدة';

  @override
  String get productionLine => 'خط الإنتاج';

  @override
  String get productionSourceSalesOrder => 'أمر البيع المصدر';

  @override
  String get productionNotes => 'ملاحظات';

  @override
  String get productionOrderCreated => 'تم إنشاء أمر الإنتاج.';

  @override
  String get productionRequirements => 'متطلبات خامات التركيبة';

  @override
  String productionRequirementQuantity(String quantity) {
    return 'المطلوب: $quantity كجم';
  }

  @override
  String get productionSiloBalances => 'أرصدة صوامع خامات الإنتاج';

  @override
  String productionSiloBalance(String quantity) {
    return 'المتاح: $quantity كجم';
  }

  @override
  String productionDeliveredTotal(String quantity) {
    return 'المحمّل: $quantity كجم';
  }

  @override
  String productionConsumedTotal(String quantity) {
    return 'المستهلك: $quantity كجم';
  }

  @override
  String productionRuntimeStatus(String status) {
    return 'التشغيل: $status';
  }

  @override
  String get productionEligibleSources => 'مصادر الخامة المؤهلة';

  @override
  String productionSourceAvailable(String quantity) {
    return 'المتاح: $quantity كجم';
  }

  @override
  String get productionSourcePackaged => 'دفعة خام معبأة';

  @override
  String get productionSourceBulk => 'مخزن صب (FIFO)';

  @override
  String get productionSourceRework => 'دفعة مرتجع';

  @override
  String get productionQuantity => 'الكمية المقاسة';

  @override
  String get productionActualQuantity => 'الوزن الفعلي المقاس';

  @override
  String get packShare => 'نصيب الأمر';

  @override
  String get packAllocated => 'تم تسجيل كامل الكمية المتاحة من التشغيل';

  @override
  String get qcQty => 'الكمية المرفوضة';

  @override
  String get qcHint =>
      'رفض جزئي • زِن المقبول فقط. المرفوض يُحسب تلقائيًا من فرق وزن المورد والميزان.';

  @override
  String get qcNote => 'اكتب ملاحظة المتابعة قبل التأكيد';

  @override
  String get qcAlready => 'الوزن مسجل بالفعل. حدّث الدفعة لمراجعة الرصيد.';

  @override
  String get qcAbove =>
      'في الرفض الجزئي يجب أن يكون وزن الميزان أقل من وزن المورد';

  @override
  String get qcLimit =>
      'الوزن يتجاوز سماحية الطن الواحد لأمر الشراء بالكامل. راجع الرصيد والوحدة.';

  @override
  String get qcDifferent =>
      'الصومعة تحتوي على خامة مختلفة. اختر صومعة فارغة أو بنفس الخامة.';

  @override
  String get qcCapacity => 'السعة المتبقية في الصومعة لا تكفي';

  @override
  String get qcRetry =>
      'بيانات الطلب اتغيّرت. حدّث الدفعة وراجع الوزن قبل التأكيد من جديد.';

  @override
  String get qcBusy => 'طلب تسجيل سابق قيد التنفيذ. انتظر ثم حدّث الدفعة.';

  @override
  String get qcTol =>
      'القبول الكامل يسمح بفرق طن واحد بالزيادة أو النقص عن وزن المورد';

  @override
  String get qcActual => 'للمخزون والفاتورة';

  @override
  String get packTitle => 'صوامع التعبئة';

  @override
  String get packHint => 'ملء من أمر تشغيل وتفريغ سائب أو معبأ';

  @override
  String get packInside => 'متبقي في الصوامع';

  @override
  String get packFinish => 'تحرير الخط';

  @override
  String get packFinishHint =>
      'سيُتاح الخط لأمر جديد ويتوقف الملء من هذا الأمر. يظل التفريغ متاحًا حتى إغلاق الأمر. تأكد من تسجيل كل الإنتاج قبل المتابعة.';

  @override
  String get packEmpty => 'الصومعة فارغة';

  @override
  String get packDraw => 'تفريغ';

  @override
  String get packAdd => 'إنشاء صومعة تعبئة';

  @override
  String get packNone => 'لا توجد صوامع تعبئة لهذا المخزن';

  @override
  String get packAvailable => 'متاح للملء من الأمر';

  @override
  String get packSpace => 'السعة المتبقية';

  @override
  String get packNoOrder =>
      'الملء يتطلب أمرًا قيد التشغيل لنفس المنتج والمخزن مع استهلاك مسجّل ورصيد متاح.';

  @override
  String get packMismatch => 'منتج مختلف • أفرغ الصومعة أولًا';

  @override
  String get packQuantity => 'الكمية بالطن';

  @override
  String get packFifo => 'حسب أقدمية الملء';

  @override
  String get packCheck => 'راجع الحركة قبل التأكيد';

  @override
  String get packWarehouse => 'مخزن المنتج النهائي';

  @override
  String get packDone => 'تم تسجيل الحركة وتحديث الرصيد';

  @override
  String get packHistory => 'آخر ١٠٠ حركة';

  @override
  String get packNoSpec => 'لا توجد مواصفة عبوة نشطة لهذا المنتج';

  @override
  String get packWait => 'بانتظار التفريغ أو الإغلاق';

  @override
  String get packInvalid =>
      'راجع الرصيد والسعة والكمية الموجبة بدقة لا تتجاوز جرامًا واحدًا';

  @override
  String get packFull => 'الصومعة ممتلئة';

  @override
  String get packAfter => 'الرصيد بعد الحركة';

  @override
  String get packWeight => 'وزن العبوة';

  @override
  String get packQC => 'يُضاف للمخزن بانتظار فحص الجودة';

  @override
  String get packBulk => 'يُضاف مباشرة إلى رصيد المخزن';

  @override
  String get packConflict =>
      'تعذّر تسجيل الحركة. راجع بيانات الصومعة والأمر بعد التحديث.';

  @override
  String get packNoHistory => 'لا توجد حركات بعد';

  @override
  String get productionBagCount => 'عدد العبوات';

  @override
  String get productionScaleImage => 'صورة الميزان';

  @override
  String get productionSelectScaleImage => 'اختيار صورة الميزان';

  @override
  String get productionDestinationSilo => 'الصومعة المستقبلة';

  @override
  String get productionDeliveryAction => 'تحميل إلى الصومعة';

  @override
  String get productionConsumptionAction => 'تسجيل الاستهلاك الفعلي';

  @override
  String get productionReverseAction => 'عكس الاستهلاك';

  @override
  String get productionReason => 'السبب';

  @override
  String get productionStopCategory => 'تصنيف التوقف';

  @override
  String get productionActionSuccess => 'تم تنفيذ إجراء الإنتاج بنجاح.';

  @override
  String get productionNoEligibleSources =>
      'لا توجد مصادر مؤهلة متاحة لهذا المتطلب.';

  @override
  String get productionDeliveries => 'تحميلات الخامات';

  @override
  String get productionConsumptions => 'الاستهلاكات الفعلية للخامات';

  @override
  String get productionNoDeliveries => 'لم يتم تحميل خامات إلى الصوامع بعد.';

  @override
  String get productionNoConsumptions => 'لم يتم تسجيل استهلاك فعلي بعد.';

  @override
  String get productionWorkflowBlocked => 'هذا الإجراء متوقف حاليًا.';

  @override
  String get productionReceiveBatch => 'استلام دفعة منتج نهائي';

  @override
  String get productionPackageSpec => 'مواصفة العبوة';

  @override
  String get productionChangeFormula => 'تغيير التركيبة';

  @override
  String get productionStart => 'بدء الإنتاج';

  @override
  String get productionStop => 'إيقاف الإنتاج';

  @override
  String get productionResume => 'استئناف الإنتاج';

  @override
  String get productionComplete => 'إكمال الأمر';

  @override
  String get productionCancel => 'إلغاء الأمر';

  @override
  String get productionAbort => 'إجهاض الأمر';

  @override
  String get productionCancelConfirm =>
      'هل تريد إلغاء هذا الأمر الإنتاجي؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get productionCompleteConfirm =>
      'هل تريد وضع هذا الأمر الإنتاجي كمكتمل؟';

  @override
  String get productionStopBreakdown => 'عطل';

  @override
  String get productionStopMaterialShortage => 'نقص خامات';

  @override
  String get productionStopMaintenance => 'صيانة';

  @override
  String get productionStopOperational => 'تشغيلي';

  @override
  String get productionStopQualityWait => 'انتظار الجودة';

  @override
  String get productionStopOther => 'أخرى';

  @override
  String get qualityWorkspaceTitle => 'مساحة قرار جودة المنتج';

  @override
  String get qualityOpenWorkspace => 'فتح مساحة القرار';

  @override
  String get qualityWorkspaceBatches => 'دفعات المنتج تحت حجز الجودة';

  @override
  String get qualityWorkspaceSamples => 'أدلة اختبارات المعمل';

  @override
  String get qualityWorkspaceHistory => 'مراجعات قرار الجودة';

  @override
  String get qualitySamplesSubtitle =>
      'نتائج المعمل المستخدمة لتقييم هذا الطلب';

  @override
  String get qualityBatchesSubtitle => 'الدفعات بانتظار قرار الجودة';

  @override
  String get qualityHistorySubtitle => 'القرارات السابقة ومراجعاتها';

  @override
  String get qualityNoWorkspaceHistory => 'لم يتم إصدار أي قرار بعد.';

  @override
  String get qualityNoDecisionBatches =>
      'تم اتخاذ القرار في جميع الدفعات — لا يوجد ما تبقى للمراجعة.';

  @override
  String get qualityDecisionUnavailable =>
      'لا يمكن إصدار قرار لهذا الطلب حالياً.';

  @override
  String get qualityDecisionLocked =>
      'تعديل القرار مقفول بسبب تخصيص مبيعات قائم.';

  @override
  String get qualityNoWorkspaceBatches =>
      'لا توجد دفعة منتج تحت حجز الجودة حاليًا.';

  @override
  String get qualityNoWorkspaceSamples => 'لا توجد عينة إنتاج لهذا الأمر.';

  @override
  String get qualityBlockers => 'موانع إصدار القرار';

  @override
  String qualityBatchBagsSummary(
    int total,
    int hold,
    int undecided,
    int available,
  ) {
    return 'الإجمالي $total • الحجز $hold • غير المقرر $undecided • المتاح $available';
  }

  @override
  String get qualityCreateDecision => 'إصدار قرار الجودة';

  @override
  String get qualityReviseDecision => 'إنشاء مراجعة للقرار';

  @override
  String get qualityOverallDecision => 'القرار العام';

  @override
  String get qualityDecisionAccepted => 'مقبول';

  @override
  String get qualityDecisionPartial => 'مرفوض جزئيًا';

  @override
  String get qualityDecisionRejected => 'مرفوض';

  @override
  String get qualityDecisionFollowUp => 'مقبول مع متابعة';

  @override
  String get qualityAffectedBags => 'العبوات المتأثرة';

  @override
  String get qualityAcceptedBags => 'العبوات المقبولة';

  @override
  String get qualityRejectedBags => 'العبوات المرفوضة';

  @override
  String get qualityRejectionReason => 'سبب الرفض';

  @override
  String get qualityDisposition => 'مصير العبوات المرفوضة';

  @override
  String get qualityDispositionHold => 'إبقاء تحت الحجز';

  @override
  String get qualityDispositionRework => 'إعادة تشغيل';

  @override
  String get qualityDispositionRepack => 'إعادة تعبئة';

  @override
  String get qualityDispositionWaste => 'هالك / بيع';

  @override
  String get qualityDispositionRelease => 'قبول وإتاحة';

  @override
  String get qualityOverrideReason => 'مبرر تجاوز نتيجة خارج المواصفة';

  @override
  String get qualityComments => 'ملاحظات القرار';

  @override
  String get qualityDecisionSaved => 'تم حفظ قرار الجودة ذريًا.';

  @override
  String get qualityResolveHold => 'حل الحجز';

  @override
  String get qualityQuarantine => 'نقل الدفعة للحجر';

  @override
  String get qualityQuarantineConfirm =>
      'هل تريد نقل العبوات المتاحة من الدفعة إلى الحجر؟';

  @override
  String get qualityTrace => 'تتبّع الدفعة';

  @override
  String get qualityTraceSources => 'مصادر الخامات';

  @override
  String get qualityTraceDecisions => 'قرارات الجودة';

  @override
  String get qualityTraceAllocations => 'تخصيصات العملاء';

  @override
  String qualityRevisionLabel(int revision) {
    return 'المراجعة $revision';
  }

  @override
  String get qualityOutOfSpec => 'خارج المواصفة';

  @override
  String get qualityWithinSpec => 'داخل المواصفة';

  @override
  String get qualityDecisionValidation =>
      'أكمل قرار كل دفعة وتأكد من تطابق أعداد العبوات قبل الحفظ.';

  @override
  String get qualityBlockerNoBatch => 'لا توجد دفعة بها عبوات تحت حجز الجودة.';

  @override
  String get qualityBlockerSampleRequired =>
      'يلزم وجود عينة مكتملة من المعمل واحدة على الأقل.';

  @override
  String get qualityBlockerSalesLock => 'يوجد تخصيص مبيعات يمنع مراجعة القرار.';

  @override
  String get prodQualityCompleteSample => 'إكمال العينة';

  @override
  String get prodQualityCompleteSampleSuccess =>
      'اكتملت العينة وأصبحت جاهزة لقرار الجودة.';

  @override
  String get qualityChemicalResult => 'كيميائي';

  @override
  String get qualityPhysicalResult => 'فيزيائي';

  @override
  String get paymentsTitle => 'المدفوعات';

  @override
  String get paymentsList => 'المدفوعات';

  @override
  String get paymentNo => 'رقم الدفع';

  @override
  String get paymentIncoming => 'تحصيل';

  @override
  String get paymentOutgoing => 'صرف';

  @override
  String get paymentType => 'النوع';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get paymentAmount => 'المبلغ';

  @override
  String get paymentDate => 'التاريخ';

  @override
  String get paymentCreate => 'إضافة دفعة';

  @override
  String get paymentDeleteConfirm => 'حذف هذه الدفعة؟';

  @override
  String get purchaseInvoicesTitle => 'فواتير المشتريات';

  @override
  String get purchaseInvoicesList => 'فواتير المشتريات';

  @override
  String get purchaseInvoiceNo => 'رقم الفاتورة';

  @override
  String get purchaseInvoiceSupplier => 'المورد';

  @override
  String get purchaseInvoiceDetails => 'فاتورة المورد';

  @override
  String get purchaseInvoiceReceipt => 'الاستلام';

  @override
  String get purchaseInvoiceQuantity => 'الكمية';

  @override
  String get purchaseInvoiceMaterial => 'الخامة / الاستلام';

  @override
  String get purchaseInvoiceDate => 'التاريخ';

  @override
  String get purchaseInvoiceAmount => 'الإجمالي';

  @override
  String get purchaseInvoiceCreate => 'إضافة فاتورة';

  @override
  String get purchaseInvoiceDeleteConfirm => 'حذف هذه الفاتورة؟';

  @override
  String get salesInvoicesTitle => 'فواتير المبيعات';

  @override
  String get salesInvoicesList => 'فواتير المبيعات';

  @override
  String get salesInvoiceNo => 'رقم الفاتورة';

  @override
  String get salesInvoiceCustomer => 'العميل';

  @override
  String get salesInvoiceDate => 'التاريخ';

  @override
  String get salesInvoiceAmount => 'الإجمالي';

  @override
  String get salesInvoiceDetails => 'تفاصيل الفاتورة';

  @override
  String get salesInvoiceLines => 'بنود الفاتورة';

  @override
  String get salesInvoiceNoLines => 'لا تحتوي هذه الفاتورة على بنود.';

  @override
  String get salesInvoiceSource => 'المصدر';

  @override
  String get salesInvoicePricing => 'تحديد أسعار الفاتورة';

  @override
  String get salesInvoiceCurrency => 'رمز العملة';

  @override
  String get salesInvoiceExchangeRate => 'سعر الصرف إلى الجنيه المصري';

  @override
  String get salesInvoiceCurrencyInvalid => 'أدخل رمز عملة من ثلاثة أحرف.';

  @override
  String get salesInvoiceExchangeRateInvalid => 'أدخل سعر صرف موجبًا.';

  @override
  String get salesInvoiceDiscountPercentage => 'نسبة الخصم';

  @override
  String get salesInvoiceTaxPercentage => 'نسبة الضريبة';

  @override
  String get salesInvoiceNumberInvalid => 'أدخل رقمًا صالحًا غير سالب.';

  @override
  String salesInvoicePriceForLine(int lineNumber, String description) {
    return 'سعر الطن — البند $lineNumber: $description';
  }

  @override
  String get salesInvoiceLinePriceRequired =>
      'أدخل سعر الوحدة لكل بند في الفاتورة.';

  @override
  String get salesInvoiceSavePrices => 'حفظ الأسعار';

  @override
  String get salesInvoicePriceSaved => 'تم حفظ أسعار الفاتورة.';

  @override
  String get salesInvoicePost => 'ترحيل الفاتورة';

  @override
  String get salesInvoicePostConfirm =>
      'هل تريد ترحيل الفاتورة؟ لا يمكن إعادة تسعير الفاتورة بعد ترحيلها.';

  @override
  String get salesInvoicePosted => 'تم ترحيل الفاتورة بنجاح.';

  @override
  String get salesInvoiceTotals => 'الإجماليات';

  @override
  String get salesInvoiceSubtotal => 'الإجمالي قبل الخصم والضريبة';

  @override
  String get salesInvoiceDiscount => 'الخصم';

  @override
  String get salesInvoiceTax => 'الضريبة';

  @override
  String get salesInvoiceNet => 'الصافي';

  @override
  String get salesInvoiceBaseNet => 'الصافي بالجنيه المصري';

  @override
  String get salesInvoiceQuantityTons => 'الكمية (طن)';

  @override
  String get salesInvoiceUnitPrice => 'سعر الطن';

  @override
  String get salesInvoiceLineNet => 'صافي البند';

  @override
  String get salesInvoiceLineDiscount => 'خصم البند';

  @override
  String get salesInvoiceLineTax => 'ضريبة البند';

  @override
  String get salesInvoiceSubtotalEgp => 'الإجمالي بالجنيه المصري';

  @override
  String get salesInvoiceDiscountEgp => 'الخصم بالجنيه المصري';

  @override
  String get salesInvoiceTaxEgp => 'الضريبة بالجنيه المصري';

  @override
  String get salesInvoiceNotPriced => 'غير مسعّر';

  @override
  String get invoiceStatusPosted => 'مرحّلة';

  @override
  String get invoiceStatusDraft => 'مسودة';

  @override
  String get invoiceStatusCancelled => 'ملغاة';

  @override
  String get emptyPayments => 'لا توجد مدفوعات بعد';

  @override
  String get emptyPurchaseInvoices => 'لا توجد فواتير مشتريات بعد';

  @override
  String get emptySalesInvoices => 'لا توجد فواتير مبيعات بعد';

  @override
  String get silosTitle => 'صوامع خامات الإنتاج';

  @override
  String get silosList => 'الصوامع';

  @override
  String get siloCode => 'الكود';

  @override
  String get siloName => 'الاسم';

  @override
  String get siloQuantity => 'الكمية';

  @override
  String get siloQuantityKg => 'الكمية (كجم)';

  @override
  String get siloProductionLine => 'معرف خط الإنتاج';

  @override
  String get siloProductionLineId => 'خط الإنتاج';

  @override
  String get siloWarehouse => 'معرف مستودع WIP';

  @override
  String get siloWarehouseId => 'مستودع WIP';

  @override
  String get siloCreate => 'إضافة صومعة';

  @override
  String get siloEdit => 'تعديل الصومعة';

  @override
  String get siloDeleteConfirm => 'حذف هذه الصومعة؟';

  @override
  String get emptySilos => 'لا توجد صوامع خامات إنتاج بعد';

  @override
  String get ton => 'طن';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get invalidNumber => 'أدخل رقماً صحيحاً';

  @override
  String get deleteConfirmation => 'تأكيد الحذف';

  @override
  String get deleteSiloMessage => 'حذف الصومعة';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get silosSubtitle => 'إدارة صوامع خامات الإنتاج وطبقات المخزون.';

  @override
  String get siloOverview => 'نظرة عامة';

  @override
  String get siloStockLayers => 'طبقات المخزون';

  @override
  String get siloMovements => 'الحركات';

  @override
  String get siloTransferQuantity => 'كمية التحويل';

  @override
  String get productionNoStockLayers => 'لا توجد طبقات مخزون بعد.';

  @override
  String get productionTransferSilo => 'تحويل بين الصوامع';

  @override
  String get commonReturn => 'إعادة إلى المستودع';

  @override
  String get commonLoadMore => 'تحميل المزيد';

  @override
  String get prodLinesSubtitle => 'إدارة خطوط الإنتاج ومواصفاتها.';

  @override
  String get prodLinesTitle => 'خطوط الإنتاج';

  @override
  String get emptyProdLines => 'لا توجد خطوط إنتاج بعد';

  @override
  String get prodLineName => 'اسم الخط';

  @override
  String get prodLineDescription => 'الوصف';

  @override
  String get prodLineCreate => 'إضافة خط';

  @override
  String get prodLineEdit => 'تعديل الخط';

  @override
  String get deleteLinePrefix => 'حذف الخط';

  @override
  String get productionAdjustStock => 'تسوية المخزون';

  @override
  String get productionAdjustIncrease => 'زيادة';

  @override
  String get productionAdjustDecrease => 'نقص';

  @override
  String get productionAdjustReasonHint => 'مطلوب: اشرح سبب التسوية';

  @override
  String get productionAdjustExceedsAvailable =>
      'الكمية تتجاوز المخزون المتاح.';

  @override
  String get productionBatches => 'الدفعات';

  @override
  String get productionDowntimeHistory => 'سجل التوقفات';

  @override
  String get productionRunning => 'قيد التشغيل';

  @override
  String get productionMinutesShort => 'د';

  @override
  String get productionNoItems => 'لا توجد عناصر.';

  @override
  String get productionRequirementsSubtitle =>
      'المواد المطلوبة وفق الصيغة النشطة';

  @override
  String get productionSiloBalancesSubtitle =>
      'الرصيد المتاح حالياً في صوامع خامات الإنتاج';

  @override
  String get productionBatchesSubtitle => 'الدفعات النهائية المسجلة لهذا الطلب';

  @override
  String get productionDeliveriesSubtitle => 'المواد المحمّلة إلى صومعة';

  @override
  String get productionConsumptionsSubtitle =>
      'الاستهلاك المسجل مقابل المتطلبات';

  @override
  String get productionDowntimeSubtitle => 'توقفات الإنتاج المسجلة';

  @override
  String get productionNoSilos => 'لا توجد أرصدة صوامع لهذا الطلب.';

  @override
  String get productionNoBatches => 'لم يتم استلام أي دفعة نهائية بعد.';

  @override
  String get productionNoDowntimes => 'لم يتم تسجيل أي توقف بعد.';

  @override
  String get siloFill => 'ملء';

  @override
  String get siloWithdraw => 'سحب';

  @override
  String get siloHistory => 'السجل';

  @override
  String get siloSelectOrder => 'اختر أمر الإنتاج';

  @override
  String get siloKg => 'كجم';

  @override
  String get siloCapacityUnknown => 'السعة غير محددة';

  @override
  String get siloReceiptLayer => 'استلام خام';

  @override
  String get siloReworkLayer => 'مرتجع تشغيل';

  @override
  String get salesInvoicePaid => 'المدفوع';

  @override
  String get salesInvoiceOutstanding => 'المتبقي';

  @override
  String get salesInvoiceCredits => 'الإشعارات الدائنة';

  @override
  String get salesInvoiceSharePdf => 'مشاركة الفاتورة PDF';

  @override
  String get salesInvoicePdfError => 'تعذر تصدير الفاتورة.';

  @override
  String get siloReturnWarehouse => 'إرجاع للمخزن';

  @override
  String get paymentCollect => 'تسجيل تحصيل';

  @override
  String get paymentPaySupplier => 'دفع للمورّد';

  @override
  String invoiceMaterials(String names) {
    return 'الخامات: $names';
  }

  @override
  String invoiceProducts(String names) {
    return 'المنتجات: $names';
  }

  @override
  String get accountsOpenInvoice => 'فتح الفاتورة';

  @override
  String get paymentSaveDraft => 'حفظ مسودة الدفعة';

  @override
  String get paymentPost => 'ترحيل الدفعة';

  @override
  String get paymentPostConfirm => 'هل تريد ترحيل هذه الدفعة على الفاتورة؟';

  @override
  String get paymentDraftSaved => 'تم حفظ مسودة الدفعة.';

  @override
  String get paymentPosted => 'تم ترحيل الدفعة.';

  @override
  String get paymentCash => 'نقدي';

  @override
  String get paymentBank => 'بنك';

  @override
  String get paymentCheque => 'شيك';

  @override
  String get paymentPositiveAmount => 'أدخل مبلغ دفعة أكبر من صفر.';

  @override
  String get siloDeliverySource => 'مصدر التحميل';

  @override
  String get productionScaleImageOptional => 'صورة الميزان (اختياري)';

  @override
  String get productionSelectScaleImageOptional =>
      'اختيار صورة الميزان — اختياري، يمكن التحميل بدونها';

  @override
  String siloSourceSupplier(String name) {
    return 'المورّد: $name';
  }

  @override
  String siloSourceDate(String date) {
    return 'تاريخ الاستلام: $date';
  }

  @override
  String siloSourceWarehouse(String name) {
    return 'المخزن: $name';
  }

  @override
  String siloSourceBatch(String code) {
    return 'كود الدفعة: $code';
  }

  @override
  String siloSourceLot(String lot) {
    return 'تشغيلة المورّد: $lot';
  }

  @override
  String siloSourceBags(String count) {
    return 'العبوات المتاحة: $count';
  }

  @override
  String siloAvailableTons(String quantity) {
    return 'المتاح $quantity طن';
  }

  @override
  String siloStockTons(String quantity) {
    return 'الرصيد $quantity طن';
  }

  @override
  String siloRequiredTons(String quantity) {
    return 'المطلوب $quantity طن';
  }

  @override
  String siloCapacityTons(String quantity) {
    return 'السعة $quantity طن';
  }

  @override
  String get siloVisualStock => 'الرصيد الحالي';

  @override
  String get sharedSilo => 'صومعة مشتركة';

  @override
  String get sharedSiloHint =>
      'إظهار رصيد الصومعة والسماح بالاستهلاك منه في كل خطوط الإنتاج.';

  @override
  String get siloVisualCapacity => 'السعة';

  @override
  String get dashboardLive => 'مباشر';

  @override
  String get dashboardLastSnapshot => 'آخر بيانات متاحة';

  @override
  String dashboardUpdated(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String get dashboardReceivingToday => 'شحنات خام اليوم';

  @override
  String get dashboardReceivingPending => 'استلامات تنتظر المتابعة';

  @override
  String get dashboardProductionActive => 'أوامر إنتاج نشطة';

  @override
  String get dashboardProductionCompleted => 'أوامر إنتاج اكتملت اليوم';

  @override
  String get dashboardLabPending => 'عينات معمل معلّقة';

  @override
  String get dashboardLabCompleted => 'عينات أُنجزت اليوم';

  @override
  String get dashboardQualityDecisions => 'قرارات الجودة اليوم';

  @override
  String get dashboardQuarantine => 'خامات في الحجر';

  @override
  String get dashboardSalesToday => 'أوامر البيع اليوم';

  @override
  String get dashboardSalesBulk => 'عمليات بيع خام سائب اليوم';

  @override
  String get dashboardSalesLoading => 'أوامر بيع قيد التحميل';

  @override
  String get dashboardSalesCompleted => 'تحميلات اكتملت اليوم';

  @override
  String get dashboardLoadingDiscrepancies => 'فروق تحميل مفتوحة';

  @override
  String get dashboardCriticalStock => 'أصناف خام عند حد التنبيه';

  @override
  String get dashboardInventoryMovements => 'حركات مخزون خام اليوم';

  @override
  String get dashboardPurchasesToday => 'أوامر الشراء اليوم';

  @override
  String get dashboardPurchasesPending => 'أوامر شراء تحت المتابعة';

  @override
  String get dashboardInvoiceDraft => 'في انتظار الترحيل';

  @override
  String get dashboardInvoiceCollection => 'لها متبقي للتحصيل';

  @override
  String get dashboardInvoicePayment => 'لها متبقي للسداد';

  @override
  String get dashboardFollowUp => 'تحتاج متابعة';

  @override
  String get dashboardOperations => 'التشغيل اليوم';

  @override
  String get dashboardHealth => 'مؤشر صحة التشغيل';

  @override
  String get dashboardActivity => 'آخر النشاط';

  @override
  String get dashboardProductionChart => 'الإنتاج المخطط والفعلي';

  @override
  String get dashboardSupplierChart => 'الرفض حسب المورد';

  @override
  String get dashboardPlanned => 'المخطط';

  @override
  String get dashboardActual => 'الفعلي';

  @override
  String get dashboardRejected => 'الشحنات المرفوضة';

  @override
  String get dashboardNoShortcuts => 'لا توجد أقسام متاحة لهذا الحساب.';

  @override
  String get productionActiveHint => 'الأوامر الجارية والمستلمة جزئيًا';

  @override
  String get prodMode => 'نوع المنتج النهائي';

  @override
  String get prodPacked => 'معبأ';

  @override
  String get prodLoose => 'سائب';

  @override
  String get prodReceiveLoose => 'استلام سائب';

  @override
  String get prodApproved => 'مقبول';

  @override
  String get prodRejected => 'مرفوض';

  @override
  String get prodHold => 'محجور';

  @override
  String get prodHoldStore => 'مخزن الحجر';

  @override
  String get prodMeasured => 'الوزن الفعلي بالكجم (اختياري)';

  @override
  String get prodNoPacks => 'أضف عبوة نشطة للمنتج أولًا';

  @override
  String get prodLossReason => 'سبب اعتماد فاقد أعلى من ٥٪';

  @override
  String get prodGap => 'فرق الوزن';

  @override
  String get prodOutput => 'الناتج المسجل';

  @override
  String get prodInput => 'صافي الاستهلاك';

  @override
  String get prodPlan => 'المخطط';

  @override
  String get prodStopped => 'متوقف';

  @override
  String get prodRun => 'قيد التشغيل';

  @override
  String get prodPartial => 'استلام جزئي';

  @override
  String get prodDone => 'مكتمل';

  @override
  String get prodCancelled => 'ملغى';

  @override
  String get prodAborted => 'تم إنهاؤه مبكرًا';

  @override
  String get prodBusy => 'الخط مشغول بأمر آخر';

  @override
  String get prodStartFirst => 'ابدأ التشغيل لتسجيل الاستهلاك';

  @override
  String get prodConsumeFirst => 'سجّل الاستهلاك الفعلي قبل استلام الناتج';

  @override
  String get prodReview => 'بانتظار تصنيف الجودة';

  @override
  String get prodLimit => 'الإقفال يتطلب استهلاكًا بين ٩٠٪ و١٠٥٪ من المخطط';

  @override
  String get prodRemain => 'المتبقي';

  @override
  String get prodSource => 'صومعة السحب';

  @override
  String get prodPhysical => 'الرصيد الفعلي';

  @override
  String get prodPending => 'أكمل العينة المعلقة أو اكتب سبب استبعادها';

  @override
  String get prodAvailable => 'المتاح للسحب';

  @override
  String get prodNominal => 'الوزن الاسمي';

  @override
  String get prodInvalid => 'راجع الكمية والحقول المطلوبة';

  @override
  String get prodCloseHint => 'يراجع مدير الإنتاج الفرق ويعتمد الإقفال';

  @override
  String get prodEvents => 'سجل التشغيل';

  @override
  String get prodNeedSilo => 'اشحن صومعة على نفس الخط بهذه الخامة أولًا';

  @override
  String get prodLoss => 'الفاقد';

  @override
  String get prodReversible => 'المتاح للعكس';

  @override
  String get invFilterTitle => 'تصفية المخزون';

  @override
  String get invClearAll => 'مسح الكل';

  @override
  String get invSupplierItems => 'أصناف المورد (إجمالي كل الموردين)';

  @override
  String get invWarehouseFilter => 'المخزن';

  @override
  String get invApplyFilters => 'تطبيق';

  @override
  String get invRawSearch => 'بحث في الخامات...';

  @override
  String get invProductSearch => 'بحث في المنتجات...';

  @override
  String get viewApprovedFormula => 'عرض التركيبة المعتمدة';

  @override
  String get viewPreviousFormula => 'عرض إصدار سابق';

  @override
  String get packQualityQueue => 'طلبات التعبئة';

  @override
  String get packQualityEmpty => 'لا توجد دفعات تعبئة بانتظار الجودة';

  @override
  String get loadInvalidTons =>
      'أدخل كمية موجبة لا تتجاوز المتبقي وتساوي عددًا صحيحًا من العبوات';

  @override
  String get loadInvalidKg => 'أدخل وزنًا موجبًا بثلاث منازل عشرية كحد أقصى';

  @override
  String get loadRemainingTons => 'المتبقي بالطن';

  @override
  String get whLoads => 'التحميلات';

  @override
  String get gateRaw => 'الخامات';

  @override
  String get gateProducts => 'المنتجات';

  @override
  String get gateIncoming => 'توريد خامات';

  @override
  String get gateBulk => 'بيع سائب';

  @override
  String get gateWaitStock => 'بانتظار المخزن';

  @override
  String get gateWaitVehicle => 'بانتظار تسجيل الدخول أو الخروج';

  @override
  String get whProducts => 'منتج تام';

  @override
  String get whRaw => 'خامات سائبة';

  @override
  String get whHistory => 'سجل الاستلام';

  @override
  String get whPending => 'بانتظار الاستلام';

  @override
  String get whNumber => 'رقم الاستلام';

  @override
  String get whLot => 'رقم اللوط';

  @override
  String get whAccepted => 'الشكائر المقبولة';

  @override
  String get whReceived => 'الشكائر المستلمة فعليًا';

  @override
  String get whEmpty => 'لا توجد طلبات هنا';

  @override
  String get whArrive => 'وصول';

  @override
  String get whLoad => 'تحميل';

  @override
  String get whWeigh => 'الميزان';

  @override
  String get whExit => 'خروج';

  @override
  String get whArriveAction => 'تسجيل وصول السيارة وتصديق الطلب';

  @override
  String get whSource => 'مكان التحميل';

  @override
  String get whLoadAction => 'تأكيد التحميل من هذا المكان';

  @override
  String get whExitAction => 'تأكيد خروج السيارة وإصدار مسودة الفاتورة';

  @override
  String get whSaveWeight => 'تسجيل الوزن والصورة';

  @override
  String get whNet => 'صافي وزن الميزان بالكيلو';

  @override
  String get whMore => 'المزيد';

  @override
  String get whWaiting => 'بانتظار تنفيذ المخزن';

  @override
  String get whInvalidCount => 'أدخل عدد شكائر صحيحًا أكبر من صفر';

  @override
  String get whComplete => 'تم تسجيل الخروج';

  @override
  String get whAction => 'متابعة التحميل';

  @override
  String get whReceiveAction => 'تأكيد الاستلام';

  @override
  String get whFailed => 'راجع البيانات وحدّث الطلب قبل إعادة المحاولة';
}
