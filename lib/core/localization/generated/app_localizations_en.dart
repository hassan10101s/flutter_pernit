// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get productionCheckAvailability => 'Check availability';

  @override
  String get productionAvailabilityEnough =>
      'The shared stock covers the remaining requirement.';

  @override
  String get productionAvailabilityShort =>
      'Shared stock is below the remaining requirement.';

  @override
  String productionAvailabilityRequired(String quantity) {
    return 'Remaining requirement: $quantity';
  }

  @override
  String productionAvailabilityWarehouse(String quantity) {
    return 'Available from warehouses and rework: $quantity';
  }

  @override
  String productionAvailabilitySilo(String quantity) {
    return 'Available in this line\'s silos: $quantity';
  }

  @override
  String get productionAvailabilityAdvisory =>
      'This check does not hold stock. Actual consumption is recorded from the selected silo.';

  @override
  String get prodReworkStock => 'Rework stock';

  @override
  String get prodReworkHint => 'Quality dispositions ready for rework';

  @override
  String get prodReturnedStock => 'Customer returns';

  @override
  String get prodReturnedHint => 'Returned lots recorded in quarantine';

  @override
  String get productionSiloStandaloneLoad => 'Load silo';

  @override
  String get productionSiloLoadSaved => 'The silo load was recorded.';

  @override
  String get productionSiloLoadUncertain =>
      'The load may have been recorded. Retry the same submission to check its outcome.';

  @override
  String get productionSiloFifoConsumption =>
      'The selected silo is consumed oldest eligible layer first.';

  @override
  String get externalPurchasePost => 'Post external purchase invoice';

  @override
  String get externalDebitAccount => 'Debit account';

  @override
  String get externalOperatingExpense => 'Operating expenses';

  @override
  String get externalRawMaterialAccount => 'Raw material inventory';

  @override
  String get externalFinishedGoodsAccount => 'Finished goods inventory';

  @override
  String get externalCostOfSalesAccount => 'Cost of sales';

  @override
  String get externalPurchasePostNote =>
      'Posting records the chosen debit account and the supplier payable. Stock quantities stay as recorded.';

  @override
  String get pendingPurchaseReceipts => 'Receipts awaiting supplier invoices';

  @override
  String get noPendingPurchaseReceipts =>
      'No released receipts are awaiting a supplier invoice.';

  @override
  String get confirmPurchaseReceiptInvoice => 'Confirm supplier invoice';

  @override
  String get confirmPurchaseReceiptInvoiceMessage =>
      'The supplier invoice will be posted using the verified scale quantity and the price and tax entered here.';

  @override
  String get sourceInvoiceReference => 'Source invoice number';

  @override
  String get receiptInvoiceUnitPrice => 'Price per purchase unit';

  @override
  String get externalSalesInvoice => 'Record external sales invoice';

  @override
  String get externalPurchaseInvoice => 'Record external purchase invoice';

  @override
  String get externalInvoiceDescription => 'Invoice description';

  @override
  String get externalInvoiceSubtotal => 'Subtotal after discounts (EGP)';

  @override
  String get externalInvoiceTax => 'Tax amount (EGP)';

  @override
  String get externalInvoiceSaveDraft => 'Save invoice draft';

  @override
  String get externalInvoiceLabel => 'External invoice';

  @override
  String get saleInvoiceFinishedSource => 'Finished goods dispatch';

  @override
  String get saleInvoiceBulkSource => 'Bulk raw-material sale';

  @override
  String get rawStorageSiloCreate => 'Add a raw-material storage silo';

  @override
  String get rawStorageSiloPurpose =>
      'Belongs to a raw-material warehouse. Used for bulk receiving, storage and sale.';

  @override
  String get rawStorageSiloWarehouseHint => 'Search by warehouse name';

  @override
  String get rawStorageSiloNameHint => 'For example, North storage silo';

  @override
  String get rawStorageSiloCapacity => 'Capacity (optional)';

  @override
  String get rawStorageSiloCapacityError =>
      'Enter a valid positive capacity in tons.';

  @override
  String get rawStorageSiloSaved =>
      'Storage silo added. It can now be selected on bulk receipts.';

  @override
  String get productionSiloSettingsTitle =>
      'Production-line raw-material silos';

  @override
  String get productionSiloPurpose =>
      'Belong to production lines and supply active production orders.';

  @override
  String get rawReceivingNoStorageSilos =>
      'No raw-material silos are registered. Add a silo in Settings and retry.';

  @override
  String get bulkRawSaleTitle => 'Bulk material order';

  @override
  String get bulkRawSaleSource => 'Customer and stock source';

  @override
  String get bulkRawSaleMaterial => 'Raw material';

  @override
  String get bulkRawSaleSilo => 'Source silo';

  @override
  String get bulkSourceBlocked =>
      'Dispatch blocked. Check the silo material and available warehouse and silo stock.';

  @override
  String get bulkRawSaleWarehouseWide => 'Entire warehouse';

  @override
  String get bulkRawSaleSilosRetry => 'Reload source silos';

  @override
  String get bulkRawSaleLoad => 'Requested quantity and transport';

  @override
  String get bulkRawSaleVehicle => 'Vehicle plate number';

  @override
  String get bulkRawSaleDriver => 'Driver name';

  @override
  String get bulkRawSaleReason => 'Reason for sale';

  @override
  String get bulkRawSalePhoto => 'Attach scale photo';

  @override
  String get bulkRawSaleChangePhoto => 'Change scale photo';

  @override
  String get bulkRawSalePhotoRequired => 'Attach a photo of the scale reading.';

  @override
  String get bulkRawSalePhotoError =>
      'Could not open this image. Choose a clear JPEG or PNG.';

  @override
  String get bulkRawSaleTon => 'ton';

  @override
  String get bulkRawSaleKg => 'kg';

  @override
  String get bulkRawSaleQuantityInvalid =>
      'Enter a positive weight in whole grams or larger.';

  @override
  String get bulkRawSaleCheckFields => 'Review the required sale details.';

  @override
  String get bulkRawSaleSubmit => 'Review request';

  @override
  String get bulkRawSaleReview => 'Review sale request';

  @override
  String get bulkRawSaleConfirm =>
      'Send to the warehouse for arrival, loading, weighing and exit.';

  @override
  String get bulkRawSaleConfirmButton => 'Send to warehouse';

  @override
  String get bulkRawSaleUncertain =>
      'The sale may have been recorded. Retry this same submission to confirm its status before entering a new sale.';

  @override
  String get bulkRawSaleRecorded => 'Sale request';

  @override
  String get bulkRawSaleCompleted => 'Awaiting vehicle';

  @override
  String get bulkRawSaleInvoice => 'Draft sales invoice';

  @override
  String get bulkRawSaleInvoiceHint =>
      'Open the linked invoice to enter prices and post it with the accounting permissions.';

  @override
  String get bulkRawSaleOpenInvoice => 'Open invoice';

  @override
  String get bulkRawSaleInsufficientStock =>
      'The selected source has insufficient eligible bulk stock for this weight.';

  @override
  String get appTitle => 'Pernit ERP';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to your company.';

  @override
  String get allSections => 'All sections';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHint => 'Enter your username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get loginButton => 'Log in';

  @override
  String get loggingInButton => 'Signing in';

  @override
  String get usernameRequired => 'Username is required.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get failureNetwork => 'Check your internet connection and try again.';

  @override
  String get failureUnauthorized => 'The username or password is incorrect.';

  @override
  String get productionExpired => 'Expired';

  @override
  String get failureSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get failureForbidden =>
      'You do not have permission to access this area.';

  @override
  String get failureValidation => 'Please review the highlighted fields.';

  @override
  String get failureServer => 'The server could not complete the request.';

  @override
  String get failureTimeout => 'The request took too long. Please try again.';

  @override
  String get failureConfigurationMissing =>
      'The API URL is not configured for this build.';

  @override
  String get failureNotFound => 'The requested resource was not found.';

  @override
  String get failureConflict =>
      'This operation conflicts with the current state. Please refresh and try again.';

  @override
  String get failureReceivingQualityAcceptanceRequired =>
      'Quality acceptance is required before storage or weighing.';

  @override
  String get failureReceivingStepOutOfOrder =>
      'Complete the previous receiving step first.';

  @override
  String get failureVehicleReleaseBlocked =>
      'The vehicle cannot leave until quality acceptance, storage, weighing, image evidence, and inventory posting are complete.';

  @override
  String get failureReceivingLockedAfterVehicleExit =>
      'This receipt is locked because the vehicle has already left.';

  @override
  String get failureUnknown => 'Something went wrong. Please try again.';

  @override
  String get failureRetry => 'Retry';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmptyTitle => 'Pernit ERP';

  @override
  String get homeEmptySubtitle => 'The workspace is ready for the next module.';

  @override
  String get homeLogoutTooltip => 'Log out';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String homeGroupLabel(String groups) {
    return 'Groups: $groups';
  }

  @override
  String get homeNoGroups => 'No groups assigned';

  @override
  String get menuOverview => 'Dashboard';

  @override
  String get menuInventory => 'Inventory';

  @override
  String get menuQuality => 'Quality';

  @override
  String get menuProduction => 'Production';

  @override
  String get menuCommercial => 'Vehicle entry / exit';

  @override
  String get menuSettings => 'Settings';

  @override
  String get notificationTitle => 'Notifications';

  @override
  String get notificationMarkAllRead => 'Mark all read';

  @override
  String get notificationEmpty => 'No notifications';

  @override
  String get notificationMarkRead => 'Mark as read';

  @override
  String get notificationJustNow => 'Just now';

  @override
  String get notificationReference => 'View details';

  @override
  String get notificationRetry => 'Retry';

  @override
  String get notificationButton => 'Notifications';

  @override
  String notificationMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String notificationHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String notificationDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get overviewTitle => 'Workspace';

  @override
  String get overviewSubtitle =>
      'Available sections are based on the user groups returned by login.';

  @override
  String modulePlaceholder(String module) {
    return '$module screen placeholder';
  }

  @override
  String get settingsTitle => 'Admin settings';

  @override
  String get settingsSubtitle =>
      'Core setup items stay here and are shown only to admin groups.';

  @override
  String get settingsUnits => 'Units';

  @override
  String get settingsSop => 'SOP';

  @override
  String get settingsSopDetails => 'SOP details';

  @override
  String get settingsWarehouses => 'Warehouses';

  @override
  String get settingsUsers => 'Users';

  @override
  String get settingsProfiles => 'Profiles';

  @override
  String get settingsProducts => 'Products';

  @override
  String get settingsRawMaterials => 'Raw materials';

  @override
  String get settingsProductCategories => 'Product categories';

  @override
  String get settingsRawMaterialCategories => 'Raw material categories';

  @override
  String get settingsFormulas => 'Formulas';

  @override
  String get settingsFormulaDetails => 'Formula details';

  @override
  String get settingsProductionRules => 'Production rules';

  @override
  String get settingsLabParameters => 'Lab parameters';

  @override
  String get settingsPhysicalLabs => 'Physical labs';

  @override
  String get settingsAnalysisParameters => 'Analysis parameters';

  @override
  String get settingsReferenceMethods => 'Reference methods';

  @override
  String get settingsPredictiveResults => 'Predictive results';

  @override
  String get settingsSuppliers => 'Suppliers';

  @override
  String get settingsCustomers => 'Customers';

  @override
  String get settingsAdminOnlyNote =>
      'This area is visible for System Admin/Admin only.';

  @override
  String get settingsBasicsSectionTitle => 'Core setup';

  @override
  String get settingsBasicsSectionSubtitle =>
      'Foundational setup screens that define reusable ERP reference data.';

  @override
  String get settingsUnitsSectionTitle => 'Units';

  @override
  String get settingsUnitsSectionSubtitle =>
      'Measurement units used by products, raw materials, lab ranges, and formulas.';

  @override
  String get screenRecordsTitle => 'Current records';

  @override
  String get screenActionsTitle => 'Actions';

  @override
  String get screenAddAction => 'Add';

  @override
  String get screenEditAction => 'Edit';

  @override
  String get screenDeleteAction => 'Delete';

  @override
  String get screenCloseAction => 'Close';

  @override
  String get screenCancelAction => 'Cancel';

  @override
  String get screenSaveAction => 'Save';

  @override
  String get screenNameField => 'Name';

  @override
  String get screenCodeField => 'Code';

  @override
  String get screenDetailsField => 'Details';

  @override
  String get screenNoRecords => 'No records are available yet.';

  @override
  String get screenSearchHint => 'Search records...';

  @override
  String get screenSearchNoResults => 'No records match your search.';

  @override
  String screenDialogSubtitle(String screen) {
    return 'Review the current $screen records, then add, edit, or delete from the action column.';
  }

  @override
  String screenAddDialogTitle(String screen) {
    return 'Add $screen';
  }

  @override
  String screenEditDialogTitle(String screen) {
    return 'Edit $screen';
  }

  @override
  String get screenDeleteConfirmTitle => 'Delete record';

  @override
  String screenDeleteConfirmMessage(String record) {
    return 'Delete $record? This action requires confirmation.';
  }

  @override
  String get qualityScreensSubtitle =>
      'Quality screens are separated so each inspection, sample, and result flow can be reviewed alone.';

  @override
  String get qualityLabSamplesRawMaterials => 'Raw material lab samples';

  @override
  String get qualityLabResultsRawMaterials => 'Raw material lab results';

  @override
  String get qualityPhysicalLabResultsRawMaterials =>
      'Raw material physical lab results';

  @override
  String get qualityChecksRawMaterials => 'Raw material quality checks';

  @override
  String get qualityChecksProduction => 'Production quality checks';

  @override
  String get qualityHubSubtitle =>
      'Choose the quality workflow type to manage.';

  @override
  String get qualityRawMaterialsTitle => 'Raw material quality';

  @override
  String get qualityRawMaterialsSubtitle =>
      'Inspect received raw materials from sampling through quality decisions.';

  @override
  String get qualityProductionTitle => 'Production quality';

  @override
  String get qualityProductionSubtitle =>
      'Manage production samples, lab results, and quality decisions.';

  @override
  String get analysisApproval => 'Sign-off';

  @override
  String get sampleSummary => 'Sample details';

  @override
  String get batchFollowUp => 'Hold and rework';

  @override
  String get sampleRepeat => 'Take another sample';

  @override
  String get qualityMissingLog => 'Not recorded';

  @override
  String get analysisLockNotice =>
      'After sign-off, the results of this sample are locked.';

  @override
  String get qProduction => 'Production';

  @override
  String get qHeld => 'Held';

  @override
  String get qDifferences => 'Differences';

  @override
  String get qScale => 'Scale';

  @override
  String get qCount => 'Bags';

  @override
  String get qOnHold => 'On hold';

  @override
  String get qEmpty => 'No cases in this queue';

  @override
  String get qExpected => 'Planned kg';

  @override
  String get qActual => 'Scale kg';

  @override
  String get qDifference => 'Difference in kg';

  @override
  String get qProduced => 'Bags produced';

  @override
  String get qAccepted => 'Bags approved';

  @override
  String get qCountDiff => 'Difference from approved';

  @override
  String get qRecount => 'Verified count';

  @override
  String get qReviewCount => 'Review count';

  @override
  String get qStop => 'Stop dispatch';

  @override
  String get qStopped => 'Dispatch stopped pending sample';

  @override
  String get qPackingIssue => 'Packing issue, dispatch stopped';

  @override
  String get qWeighSample => 'Record QC sample';

  @override
  String get qSampleBags => 'Bags sampled';

  @override
  String get qSampleWeight => 'Total sample weight (kg)';

  @override
  String get qSampleHint =>
      'The average bag weight and tolerance determine whether dispatch is approved or remains blocked.';

  @override
  String get qNote => 'Quality notes';

  @override
  String get qTolerance => 'Within tolerance';

  @override
  String get qScaleIssue =>
      'Sample within range. Check scale and tare. Dispatch approved.';

  @override
  String get qReviewFailed =>
      'Could not save. Refresh and check quantities and permissions.';

  @override
  String get qRequired => 'Required';

  @override
  String get qInvalid => 'Enter a valid number';

  @override
  String get lineSamples => 'Line samples';

  @override
  String get qualityRecords => 'Quality records';

  @override
  String get replaceSample => 'Invalidate sample';

  @override
  String get sampleReason => 'Reason for invalidation';

  @override
  String get newLineSample => 'Take line sample';

  @override
  String get sampleEdit => 'Edit result';

  @override
  String get packingRelease => 'Packing decision';

  @override
  String get lineAnalysisDone => 'Line analysis complete';

  @override
  String get reviewResults => 'Review analyses';

  @override
  String get prodQualitySamplesTab => 'Samples';

  @override
  String get prodQualityResultsTab => 'Results';

  @override
  String get prodQualityChecksTab => 'Decisions';

  @override
  String get prodQualityCreateSample => 'Create sample';

  @override
  String get prodQualityCreateResult => 'Create result';

  @override
  String get prodQualitySamplesEmpty => 'No production samples available.';

  @override
  String get prodQualityResultsEmpty => 'No production lab results available.';

  @override
  String get prodQualityChecksEmpty =>
      'No production quality decisions available.';

  @override
  String get prodQualityNoOrdersNeedSample =>
      'No production orders currently need a sample.';

  @override
  String get prodQualityNoBatchesNeedSample =>
      'No production batches are currently waiting for a sample.';

  @override
  String prodQualityBatchBags(String count) {
    return 'Total bags: $count';
  }

  @override
  String prodQualityBatchOrder(String order) {
    return 'Production order: $order';
  }

  @override
  String get prodQualityPendingDecisionsEmpty =>
      'No completed samples are waiting for a quality decision.';

  @override
  String get prodQualityNeedsSampleFilter => 'Needs sample';

  @override
  String get prodQualitySampledFilter => 'Sampled';

  @override
  String get prodQualityDecisionPendingFilter => 'Pending decision';

  @override
  String get prodQualityDecisionHistoryFilter => 'Previous decisions';

  @override
  String get prodQualityDecisionStatusFilter => 'Decision status';

  @override
  String get prodQualityDecisionWaitingSubtitle =>
      'Analysis is complete and this sample is waiting for a quality decision.';

  @override
  String get prodQualityCreateSampleAction => 'Create sample';

  @override
  String get prodQualityMeasuredValue => 'Measured value';

  @override
  String get prodQualityMeasuredValueHint => 'Enter measured value';

  @override
  String get prodQualityCreateResultAction => 'Create result';

  @override
  String prodQualitySampleLabel(int id) {
    return 'Sample #$id';
  }

  @override
  String prodQualityCheckLabel(int id) {
    return 'Decision #$id';
  }

  @override
  String get prodQualityProductionOrder => 'Production order';

  @override
  String get prodQualityProductionOrderHint => 'Search by order number';

  @override
  String get prodQualityQuantityTaken => 'Quantity taken';

  @override
  String get prodQualityQuantityTakenHint => 'Optional sample quantity';

  @override
  String get prodQualityNoOrders => 'No production orders found';

  @override
  String get prodQualitySampleLabelSelect => 'Select sample';

  @override
  String get prodQualitySampleSearchHint => 'Search by order code';

  @override
  String get prodQualityNoSamples => 'No samples available';

  @override
  String get prodQualityParameter => 'Analysis parameter';

  @override
  String get prodQualityParameterHint => 'Search by parameter name';

  @override
  String get prodQualityNoParameters => 'No analysis parameters found';

  @override
  String get prodQualityStatusPending => 'Pending';

  @override
  String get prodQualityStatusCompleted => 'Completed';

  @override
  String get prodQualityStatusInvalid => 'Invalid';

  @override
  String get prodQualityStatusAccepted => 'Accepted';

  @override
  String get prodQualityStatusRejected => 'Rejected';

  @override
  String get prodQualityStatusRelease => 'Release';

  @override
  String get prodQualityStatusQuarantine => 'Quarantine';

  @override
  String get productionScreensSubtitle =>
      'Production screens are separated so orders, details, and lab follow-up stay clear.';

  @override
  String get productionOrders => 'Production orders';

  @override
  String get productionOrderDetails => 'Production order details';

  @override
  String get productionLabSamples => 'Production lab samples';

  @override
  String get productionLabResults => 'Production lab results';

  @override
  String get productionReserveMaterials => 'Reserve materials';

  @override
  String rawWorkflowBatch(int id) {
    return 'Batch #$id';
  }

  @override
  String get rawWorkflowSupplierWeight => 'Supplier weight';

  @override
  String get rawWorkflowWarehouse => 'Warehouse';

  @override
  String get rawWorkflowLoadMore => 'Load more';

  @override
  String get rawWorkflowRefresh => 'Refresh';

  @override
  String get rawQualityTitle => 'Raw material quality';

  @override
  String get rawQualitySubtitle =>
      'Follow each received batch from sampling through the final quality decision.';

  @override
  String rawQualityQueueCount(int count) {
    return '$count batches in the quality workflow';
  }

  @override
  String get rawQualityEmpty => 'No batches currently require quality work.';

  @override
  String get rawQualityTakeSample => 'Take sample';

  @override
  String get rawQualityEnterAnalysis => 'Enter analyses';

  @override
  String get rawQualityReviewAnalysis => 'Review analyses';

  @override
  String get rawQualityAwaitingInventory => 'Approved — awaiting inventory';

  @override
  String get rawWorkflowPostQuality => 'Post quality';

  @override
  String get rawWorkflowAwaitingWeight => 'Awaiting scale weight';

  @override
  String get rawWorkflowWeightRecorded => 'Scale weight recorded';

  @override
  String get rawWorkflowInventoryReceipt => 'Inventory';

  @override
  String get rawWorkflowInventoryReceived => 'Received into inventory';

  @override
  String get rawWorkflowNotApplicable => 'Not applicable';

  @override
  String get rawQualityRejected => 'Rejected';

  @override
  String get rawQualityCompleted => 'Quality completed';

  @override
  String get rawQualityEditDecision => 'Edit quality decision';

  @override
  String get rawQualityTakingSample => 'Taking sample…';

  @override
  String get rawQualitySampleSuccess => 'The sample was created successfully.';

  @override
  String get rawQualitySamplingTab => 'Sampling';

  @override
  String get rawQualityAnalysisTab => 'Analyses';

  @override
  String get rawQualityDecisionTab => 'Decision';

  @override
  String rawQualitySamplingCount(int count) {
    return '$count batches available for sampling';
  }

  @override
  String rawQualitySamplesCount(int count) {
    return '$count samples';
  }

  @override
  String rawQualityDecisionCount(int count) {
    return '$count batches ready for a decision';
  }

  @override
  String get rawQualitySamplingEmpty =>
      'No received batches are available for sampling.';

  @override
  String get rawQualityAnalysisEmpty =>
      'No samples are available for analysis.';

  @override
  String get rawQualityDecisionEmpty =>
      'No batches are ready for a quality decision.';

  @override
  String rawQualitySampleCount(int count) {
    return '$count samples taken';
  }

  @override
  String rawQualitySampleCountConfirmation(int count) {
    return 'Current sample count: $count';
  }

  @override
  String get rawQualityTakeAnotherSamplePrompt =>
      'Would you like to take another sample?';

  @override
  String get rawQualityTakeAnotherSample => 'Take sample';

  @override
  String get rawQualityEditAnalysis => 'Edit analysis';

  @override
  String get rawAnalysisTitle => 'Complete sample analysis';

  @override
  String rawAnalysisSampleNumber(String number) {
    return 'Sample $number';
  }

  @override
  String get rawAnalysisChemical => 'Chemical analyses';

  @override
  String get rawAnalysisPhysical => 'Physical analyses';

  @override
  String get rawAnalysisValue => 'Measured value';

  @override
  String get rawAnalysisSop => 'SOP';

  @override
  String get rawAnalysisSelectSop => 'Select SOP';

  @override
  String rawAnalysisNormalRange(String min, String max) {
    return 'Normal: $min – $max';
  }

  @override
  String rawAnalysisReference(String value) {
    return 'Reference: $value';
  }

  @override
  String rawAnalysisRejectReference(String value) {
    return 'Reject when: $value';
  }

  @override
  String get rawAnalysisRequired => 'Enter at least one analysis result.';

  @override
  String get rawAnalysisInvalidValue => 'Enter a valid numeric result.';

  @override
  String get rawAnalysisAtLeastOne =>
      'Enter at least one result before saving.';

  @override
  String get rawAnalysisSopNotConfigured =>
      'SOP is not configured for this parameter';

  @override
  String get rawAnalysisSaveAll => 'Save analyses';

  @override
  String get rawAnalysisSaveSuccess => 'The sample analyses were saved.';

  @override
  String rawAnalysisResultsSummary(int count) {
    return '$count analysis results';
  }

  @override
  String get rawQualityDecisionTitle => 'Quality decision';

  @override
  String get rawQualityDecisionHint => 'Optional decision notes';

  @override
  String get rawQualityAccept => 'Accept batch';

  @override
  String get rawQualityReject => 'Reject batch';

  @override
  String get rawQualityPartialReject => 'Partial reject';

  @override
  String get rawQualityFollowUp => 'Accept with follow-up';

  @override
  String get rawQualityAcceptConfirm =>
      'Accept this batch and send it to inventory for final weighing?';

  @override
  String get rawQualityRejectConfirm =>
      'Reject this batch? It will not be available for inventory entry.';

  @override
  String get rawQualityPartialRejectConfirm =>
      'Partially reject this batch? The rejected portion will not be available for inventory entry.';

  @override
  String get rawQualityFollowUpConfirm =>
      'Accept this batch with a follow-up action?';

  @override
  String get rawQualityDecisionSuccess => 'The quality decision was saved.';

  @override
  String get rawInventoryTitle => 'Raw material receiving';

  @override
  String get rawInventorySubtitle =>
      'After quality acceptance, record the warehouse and lot, then the actual scale weight, then release the vehicle.';

  @override
  String rawInventoryQueueCount(int count) {
    return '$count raw receipts in the active workflow';
  }

  @override
  String get rawInventoryEmpty =>
      'No raw receipts are waiting in the receiving workflow.';

  @override
  String get rawInventoryEnterStock => 'Enter into inventory';

  @override
  String get rawInventoryActualWeight => 'Actual scale weight';

  @override
  String get rawInventoryWeightRequired =>
      'Enter an actual weight greater than zero.';

  @override
  String rawInventoryVariance(String value) {
    return 'Difference from supplier: $value';
  }

  @override
  String get rawInventoryConfirm =>
      'Confirm the actual scale weight? The value and image will be locked after the vehicle exits.';

  @override
  String get rawInventorySuccess =>
      'The actual scale weight was recorded and the accepted quantity entered available inventory. Release the vehicle to finish.';

  @override
  String get rawReceivingAwaitingWeight => 'Awaiting weight';

  @override
  String get rawReceivingAwaitingStorage => 'Accepted — awaiting storage data';

  @override
  String get rawReceivingWaitingPrevious =>
      'Waiting for the previous required step';

  @override
  String get rawWorkflowActor => 'User';

  @override
  String get rawReceivingAwaitingRelease => 'Awaiting vehicle exit';

  @override
  String get rawReceivingComplete => 'Receiving complete';

  @override
  String get rawReceivingRecordWeight => 'Record scale weight';

  @override
  String get rawReceivingRecordStorage => 'Record storage';

  @override
  String get rawReceivingStorageSilo => 'Storage silo';

  @override
  String get rawReceivingStorageSiloHint => 'Choose a storage silo';

  @override
  String get rawReceivingSiloRequired =>
      'Choose a storage silo for bulk raw materials.';

  @override
  String get rawReceivingStorageConfirm =>
      'Confirm the storage location and supplier lot?';

  @override
  String get rawReceivingStorageSuccess =>
      'Storage location and supplier lot were recorded.';

  @override
  String get rawWorkflowStorageRecorded => 'Storage recorded';

  @override
  String get rawReceivingReleaseVehicle => 'Vehicle exit';

  @override
  String get rawReceivingReleaseConfirmTitle => 'Vehicle exit';

  @override
  String get rawReceivingReleaseConfirmMessage =>
      'Confirm vehicle exit? Storage and scale-weight data will be locked after this action.';

  @override
  String get rawReceivingReleaseSuccess =>
      'The vehicle exited and the receiving workflow was completed.';

  @override
  String get rawSilosTab => 'Silos';

  @override
  String get rawSilosEmpty => 'No raw material storage silos';

  @override
  String get rawLayerBlocked => 'Unavailable for withdrawal';

  @override
  String get rawInventoryCurrentTab => 'Current stock';

  @override
  String get rawInventoryReceivingTab => 'Raw receiving';

  @override
  String get rawInventoryFinishedProductTab => 'Finished product';

  @override
  String rawInventoryCurrentCount(int count) {
    return '$count raw material stock records';
  }

  @override
  String rawInventoryProductCount(int count) {
    return '$count finished product stock records';
  }

  @override
  String get rawInventoryCurrentEmpty => 'No raw material stock is available.';

  @override
  String rawInventoryItemsCount(int count) {
    return '$count items';
  }

  @override
  String rawInventoryReserved(String value) {
    return 'Reserved: $value';
  }

  @override
  String get rawInventoryScaleImage => 'Scale image (required)';

  @override
  String get rawInventoryScaleImageHint =>
      'Add a clear image of the measured weight';

  @override
  String get rawInventoryImageRequired =>
      'A scale image is required before inventory entry.';

  @override
  String get rawInventoryTakePhoto => 'Take a photo';

  @override
  String get rawInventoryChoosePhoto => 'Choose from gallery';

  @override
  String get rawInventoryAddProductTitle => 'Add finished product stock';

  @override
  String get rawInventoryProduct => 'Finished product';

  @override
  String get rawInventoryProductQuantity => 'Quantity to add';

  @override
  String get rawInventoryAddProduct => 'Add to stock';

  @override
  String get rawInventoryProductRequired =>
      'Select a product and warehouse, then enter a quantity greater than zero.';

  @override
  String get rawInventoryAddProductConfirm =>
      'Confirm adding this finished product quantity to the selected warehouse?';

  @override
  String get rawInventoryProductSuccess => 'Finished product stock was added.';

  @override
  String get rawInventoryProductEmpty =>
      'No finished product stock is currently recorded.';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get entryTitle => 'Vehicle entry / exit';

  @override
  String get entrySubtitle =>
      'Register received raw materials with API-backed parameter data.';

  @override
  String get entryForm => 'Entry details';

  @override
  String get entryRawMaterial => 'Raw material';

  @override
  String get entryRawMaterialHint => 'Choose a raw material';

  @override
  String get rawMaterialHint => 'Choose a raw material';

  @override
  String get entryPurchaseOrderDetail => 'Purchase order detail';

  @override
  String get entryPurchaseOrderDetailHint => 'Choose a purchase order line';

  @override
  String get entryWarehouse => 'Warehouse';

  @override
  String get entryHandlingMode => 'Receipt form';

  @override
  String get entryHandlingPackaged => 'Packaged';

  @override
  String get entryHandlingBulk => 'Bulk';

  @override
  String get entryWarehouseHint => 'Choose receiving warehouse';

  @override
  String get entryDriver => 'Driver';

  @override
  String get entryDriverHint => 'Choose or type driver name';

  @override
  String get entryVehicleNo => 'Vehicle no.';

  @override
  String get entryVehicleNoHint => 'Truck plate';

  @override
  String get entryQuantity => 'Supplier quantity';

  @override
  String get entryQuantityHint => 'Enter quantity';

  @override
  String get entryLotNo => 'Lot no.';

  @override
  String get entryLotNoHint => 'Optional';

  @override
  String get entryExpiryDate => 'Expiry date';

  @override
  String get entryExpiryDateHint => 'YYYY-MM-DD';

  @override
  String get entrySubmit => 'Create entry';

  @override
  String get entryRefreshLookups => 'Refresh lookup data';

  @override
  String get entryRequiredFields =>
      'Choose the purchase line, raw material, warehouse, and supplier weight.';

  @override
  String get entryInvalidDate => 'Expiry date must use YYYY-MM-DD.';

  @override
  String get entryAllStatuses => 'All';

  @override
  String get entryPendingFilter => 'Pending';

  @override
  String get entryApprovedFilter => 'Approved';

  @override
  String get entryRejectedFilter => 'Rejected';

  @override
  String get entryLast24Hours => 'Last 24 h';

  @override
  String get entryAllDates => 'All dates';

  @override
  String get entryYesterday => 'Yesterday';

  @override
  String get entryCustomDate => 'Custom Date';

  @override
  String get entryIntake => 'In-Take';

  @override
  String get entryProduction => 'Production';

  @override
  String get entryQuality => 'Quality';

  @override
  String get entrySupplierWeight => 'Supplier Weight';

  @override
  String get entryIdLabel => 'ID';

  @override
  String get entryDateLabel => 'Date';

  @override
  String get entryEmptyTitle => 'No received materials';

  @override
  String get entryEmptyMessage => 'No entries match the selected status yet.';

  @override
  String get entryErrorTitle => 'Could not load entries';

  @override
  String get entryRetry => 'Retry';

  @override
  String get entrySubmitSuccess => 'Raw material entry created.';

  @override
  String get entryTotalEntries => 'Total entries';

  @override
  String get entryWaitingQuality => 'In quality';

  @override
  String get entryStocked => 'In stock';

  @override
  String get entryRejected => 'Rejected';

  @override
  String get entrySupplier => 'Supplier';

  @override
  String get entryNoSupplier => 'No supplier';

  @override
  String get entryNoWarehouse => 'No warehouse';

  @override
  String get entryAcceptedQuantity => 'Accepted';

  @override
  String get entryAvailableQuantity => 'Available';

  @override
  String entryPoDetailSummary(String supplier, String available) {
    return '$supplier • $available';
  }

  @override
  String entryQuantityExceedsAvailable(String available) {
    return 'Quantity exceeds the available purchase order quantity ($available). Enter a quantity up to the available amount.';
  }

  @override
  String get entryMeasuredQuantity => 'Measured';

  @override
  String get entrySampled => 'Sample';

  @override
  String get entryLabDone => 'Lab';

  @override
  String get entryQcDone => 'QC';

  @override
  String get entryStock => 'Stock';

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
  String get cardStepperArrived => 'Arrived';

  @override
  String get cardStepperSampled => 'Sampled';

  @override
  String get cardStepperLab => 'Lab';

  @override
  String get cardStepperQc => 'QC';

  @override
  String get cardStepperDecision => 'Decision';

  @override
  String get cardStepperVehicleExit => 'Vehicle exit';

  @override
  String get cardStepperRejected => 'Rejected';

  @override
  String get cardStepperApproved => 'Approved';

  @override
  String get cardStepperCompleted => 'Completed';

  @override
  String get cardStepperPending => 'Pending';

  @override
  String get cardStepperProcessing => 'Processing';

  @override
  String cardStepperBy(String name) {
    return 'By: $name';
  }

  @override
  String cardStepperDetailArrived(String driver) {
    return 'By: $driver';
  }

  @override
  String get inventoryLastLoaded => 'Last loaded';

  @override
  String get inventoryDownloadPdf => 'Download PDF';

  @override
  String get inventoryTotal => 'Total';

  @override
  String get inventoryAvailable => 'Available';

  @override
  String get inventoryReserved => 'Reserved';

  @override
  String get inventoryPdfItem => 'Item';

  @override
  String get inventoryPdfWarehouse => 'Warehouse';

  @override
  String get inventoryPdfTotal => 'Total';

  @override
  String get inventoryPdfAvailable => 'Available';

  @override
  String get inventoryPdfReserved => 'Reserved';

  @override
  String get inventoryPdfUnit => 'Unit';

  @override
  String get inventoryPdfLastLoaded => 'Last loaded';

  @override
  String get inventoryPdfItems => 'Items';

  @override
  String get separatorDot => ' • ';

  @override
  String get logoutTitle => 'Logging out';

  @override
  String inventoryTruncatedWarning(Object count) {
    return 'Showing first $count items due to maximum limit';
  }

  @override
  String inventoryPdfTruncatedNote(Object count) {
    return 'Note: report may be incomplete (limited to $count items)';
  }

  @override
  String get prodQualityResolvingProduct => 'Resolving product...';

  @override
  String get prodQualityNoParametersForProduct =>
      'No analysis parameters match this sample\'s product. Cannot submit result.';

  @override
  String get inventoryPdfExportError =>
      'Failed to export PDF. Please try again.';

  @override
  String get commercialHubSubtitle =>
      'Manage purchases, sales, and raw material entry.';

  @override
  String get rawMaterialEntryTitle => 'Vehicle entry / exit';

  @override
  String get rawMaterialEntrySubtitle => 'Register received raw materials.';

  @override
  String get purchaseOrdersTitle => 'Purchase orders';

  @override
  String get purchaseOrdersSubtitle => 'Create and manage purchase orders.';

  @override
  String get salesOrdersTitle => 'Sales orders';

  @override
  String get salesOrdersSubtitle => 'Create and manage sales orders.';

  @override
  String get purchaseOrderCreate => 'Create purchase order';

  @override
  String get purchaseOrderEdit => 'Edit purchase order';

  @override
  String get purchaseOrderSupplier => 'Supplier';

  @override
  String get purchaseOrderSupplierHint => 'Search by supplier name';

  @override
  String get purchaseOrderExpectedDate => 'Expected date';

  @override
  String get purchaseOrderExpectedDateHint => 'YYYY-MM-DD';

  @override
  String get purchaseOrderNotes => 'Notes';

  @override
  String get purchaseOrderNotesHint => 'Optional notes';

  @override
  String get purchaseOrderSave => 'Save order';

  @override
  String get purchaseOrderDeleteConfirm => 'Delete this purchase order?';

  @override
  String get purchaseOrderNoOrders => 'No purchase orders.';

  @override
  String get purchaseOrderAll => 'All';

  @override
  String get purchaseOrderOpen => 'Open';

  @override
  String get purchaseOrderClosed => 'Closed';

  @override
  String get purchaseOrderStatus => 'Commercial status';

  @override
  String get purchaseOrderStatusDraft => 'Draft';

  @override
  String get purchaseOrderStatusOrdered => 'Ordered';

  @override
  String get purchaseOrderStatusReceived => 'Received';

  @override
  String get purchaseOrderStatusCancelled => 'Cancelled';

  @override
  String get purchaseOrderClose => 'Close operationally';

  @override
  String get purchaseOrderReopen => 'Reopen';

  @override
  String get purchaseOrderCloseReason => 'Close reason (optional)';

  @override
  String get purchaseOrderReopenReason => 'Reopen reason (optional)';

  @override
  String get purchaseOrderCloseConfirm =>
      'Close this purchase order? It will no longer be available for new raw-material receipts.';

  @override
  String get purchaseOrderReopenConfirm =>
      'Reopen this purchase order for operational receiving?';

  @override
  String get purchaseOrderClosedReadOnly =>
      'This purchase order is operationally closed. Its lines are read-only.';

  @override
  String get purchaseOrderCloseSuccess => 'The purchase order was closed.';

  @override
  String get purchaseOrderReopenSuccess => 'The purchase order was reopened.';

  @override
  String get purchaseOrderTotalQuantity => 'Total quantity';

  @override
  String get purchaseOrderTotalAmount => 'Total amount';

  @override
  String get purchaseOrderCreatedBy => 'Created by';

  @override
  String get purchaseOrderAdvancedFilters => 'Advanced filters';

  @override
  String get purchaseOrderCreatedAfter => 'Created from';

  @override
  String get purchaseOrderCreatedBefore => 'Created to';

  @override
  String get purchaseOrderExpectedAfter => 'Expected from';

  @override
  String get purchaseOrderExpectedBefore => 'Expected to';

  @override
  String get purchaseOrderClearFilters => 'Clear advanced filters';

  @override
  String get purchaseOrderDetailCreate => 'Add line item';

  @override
  String get purchaseOrderDetailEdit => 'Edit line item';

  @override
  String get purchaseOrderDetailRawMaterial => 'Raw material';

  @override
  String get purchaseOrderDetailRawMaterialHint => 'Search raw material';

  @override
  String get purchaseOrderDetailQuantity => 'Quantity';

  @override
  String get purchaseOrderDetailQuantityHint => 'Enter quantity';

  @override
  String get purchaseOrderDetailUnit => 'Unit';

  @override
  String get purchaseOrderDetailUnitHint => 'Select unit';

  @override
  String get purchaseOrderDetailPriceUnit => 'Unit price';

  @override
  String get purchaseOrderDetailPriceUnitHint => 'Enter unit price';

  @override
  String get purchaseOrderDetailDeleteConfirm => 'Delete this line item?';

  @override
  String get purchaseOrderDetailNoItems => 'No line items.';

  @override
  String get purchaseOrderReceivedQuantity => 'Received';

  @override
  String get purchaseOrderAvailable => 'Available';

  @override
  String get salesOrderCreate => 'Create sales order';

  @override
  String get salesOrderEdit => 'Edit sales order';

  @override
  String get salesOrderCustomer => 'Customer';

  @override
  String get salesOrderCustomerHint => 'Search by customer name';

  @override
  String get salesOrderWarehouseSource => 'Source warehouse';

  @override
  String get salesOrderWarehouseSourceHint => 'Select warehouse';

  @override
  String get salesOrderDeliveryDate => 'Delivery date';

  @override
  String get salesOrderDeliveryDateHint => 'YYYY-MM-DD';

  @override
  String get salesOrderOrderNo => 'Order no.';

  @override
  String get salesOrderOrderNoHint => 'Enter order number';

  @override
  String get salesOrderNotes => 'Notes';

  @override
  String get salesOrderNotesHint => 'Optional notes';

  @override
  String get salesOrderTotalOrdered => 'Total ordered';

  @override
  String get salesOrderTotalLoaded => 'Total loaded';

  @override
  String get salesOrderSave => 'Save order';

  @override
  String get salesOrderDeleteConfirm => 'Delete this sales order?';

  @override
  String get salesOrderNoOrders => 'No sales orders.';

  @override
  String get salesOrderDetailCreate => 'Add product';

  @override
  String get salesOrderDetailEdit => 'Edit product';

  @override
  String get salesOrderDetailProduct => 'Product';

  @override
  String get salesOrderDetailProductHint => 'Search product';

  @override
  String get salesOrderDetailQuantity => 'Quantity';

  @override
  String get salesOrderDetailQuantityHint => 'Enter quantity';

  @override
  String get salesOrderDetailPriceUnit => 'Unit price';

  @override
  String get salesOrderDetailPriceUnitHint => 'Enter unit price';

  @override
  String get salesOrderDetailDeleteConfirm => 'Delete this line item?';

  @override
  String get salesOrderDetailNoItems => 'No line items.';

  @override
  String get salesOrderLoadedQuantity => 'Loaded';

  @override
  String get salesOrderStatusTitle => 'Change status';

  @override
  String get salesOrderStatusCurrent => 'Current status';

  @override
  String get salesOrderStatusUpdate => 'Update status';

  @override
  String salesOrderStatusConfirm(String status) {
    return 'Change status to $status?';
  }

  @override
  String get salesOrderStatusSuccess => 'Status updated.';

  @override
  String get orderStatusDraft => 'Draft';

  @override
  String get orderStatusConfirmed => 'Confirmed';

  @override
  String get orderStatusLoading => 'Loading';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusPartial => 'Partial';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusPlanned => 'Planned';

  @override
  String get orderStatusReserved => 'Reserved';

  @override
  String get orderStatusInProgress => 'In progress';

  @override
  String get productionOrdersTitle => 'Production orders';

  @override
  String get productionOrdersSubtitle => 'Manage production orders.';

  @override
  String get productionMaterialsTitle => 'Production materials';

  @override
  String get productionCurrentTitle => 'Current production';

  @override
  String get productionStatusTitle => 'Status & actions';

  @override
  String get productionCreateOrder => 'Create order';

  @override
  String get productionEditOrder => 'Edit order';

  @override
  String get productionProductName => 'Product name';

  @override
  String get productionProductNameHint => 'Enter product name';

  @override
  String get productionFormula => 'Formula';

  @override
  String get productionFormulaHint => 'Search formula';

  @override
  String get productionTotalTons => 'Total tons';

  @override
  String get productionTotalTonsHint => 'Enter total tons';

  @override
  String get productionScheduledStart => 'Scheduled start';

  @override
  String get productionScheduledStartHint => 'YYYY-MM-DD';

  @override
  String get productionWarehouse => 'Finished goods warehouse';

  @override
  String get productionWarehouseHint => 'Select warehouse';

  @override
  String get productionOrderNo => 'Order no.';

  @override
  String get productionOrderDeleteConfirm => 'Delete this production order?';

  @override
  String get productionNoOrders => 'No production orders.';

  @override
  String get productionMaterialCreate => 'Add material';

  @override
  String get productionMaterialEdit => 'Edit material';

  @override
  String get productionMaterialRawMaterial => 'Raw material';

  @override
  String get productionMaterialRawMaterialHint =>
      'Search received raw material';

  @override
  String get productionMaterialQuantityTons => 'Quantity (tons)';

  @override
  String get productionMaterialQuantityTonsHint => 'Enter tons';

  @override
  String get productionMaterialDeleteConfirm => 'Delete this material?';

  @override
  String get productionNoMaterials => 'No materials for this order.';

  @override
  String get productionStatusCurrent => 'Current status';

  @override
  String get productionStatusUpdate => 'Update status';

  @override
  String productionStatusConfirm(String status) {
    return 'Change status to $status?';
  }

  @override
  String get productionStatusSuccess => 'Status updated.';

  @override
  String get productionReserveConfirm => 'Confirm material reservation?';

  @override
  String get productionReserveSuccess => 'Materials reserved.';

  @override
  String get productionCurrentEmpty => 'No active production orders.';

  @override
  String get prodStatusPlanned => 'Planned';

  @override
  String get prodStatusReserved => 'Reserved';

  @override
  String get prodStatusInProgress => 'In progress';

  @override
  String get prodStatusCompleted => 'Completed';

  @override
  String get prodStatusCancelled => 'Cancelled';

  @override
  String get inventoryRawWarehouseTab => 'Raw warehouse';

  @override
  String get inventoryProductWarehouseTab => 'Product warehouse';

  @override
  String get rawInventoryManualMovementTab => 'Manual movement';

  @override
  String get productInventoryStockTab => 'Current stock';

  @override
  String get productInventoryReceiveTab => 'Receive product';

  @override
  String get productInventoryManualMovementTab => 'Manual movement';

  @override
  String get inventoryMovementHistoryTitle => 'Stock movement history';

  @override
  String get inventoryMovementManualTitle => 'Manual stock movement';

  @override
  String get inventoryMovementIn => 'In';

  @override
  String get inventoryMovementOut => 'Out';

  @override
  String get inventoryMovementType => 'Movement type';

  @override
  String get inventoryMovementQuantity => 'Movement quantity';

  @override
  String get inventoryMovementConfirm => 'Confirm this manual stock movement?';

  @override
  String get inventoryMovementSuccess => 'Stock movement was saved.';

  @override
  String get inventoryMovementSelectStock => 'Select a stock item first.';

  @override
  String get inventoryMovementRequired =>
      'Select an item, choose movement type, and enter a quantity greater than zero.';

  @override
  String get inventoryMovementEmpty => 'No movements recorded for this item.';

  @override
  String get inventoryMovementUser => 'User';

  @override
  String get inventoryMovementTime => 'Time';

  @override
  String get inventoryMovementReference => 'Reference';

  @override
  String get inventoryMovementManualReference => 'Manual movement';

  @override
  String get inventoryMovementLoadMore => 'Load more movements';

  @override
  String get productReceiveEmpty =>
      'No accepted production quality decisions are waiting for warehouse receipt.';

  @override
  String get productReceiveAction => 'Receive into stock';

  @override
  String productReceiveConfirm(String quantity) {
    return 'Receive $quantity into finished-goods stock?';
  }

  @override
  String get productReceiveSuccess =>
      'Finished goods were received into stock.';

  @override
  String productReceiveRemaining(String quantity) {
    return 'Remaining to receive: $quantity';
  }

  @override
  String get productReceiveWarehouseMissing =>
      'Select a finished-goods warehouse before receiving.';

  @override
  String get productReceiveAlreadyDone =>
      'This production order has no remaining quantity to receive.';

  @override
  String get productReceiveDetailLoading =>
      'Loading production receive details...';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonFilter => 'Filter';

  @override
  String get commonAllStatuses => 'All statuses';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonError => 'An error occurred.';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonNoResults => 'No results.';

  @override
  String get commonFieldRequired => 'This field is required.';

  @override
  String get orderSearchHint => 'Search by order number or name...';

  @override
  String get orderStatusFilter => 'Filter by status';

  @override
  String get catalogProductsTitle => 'Products';

  @override
  String get catalogProductsSubtitle =>
      'Production setup, formulas, packages, rework, and waste';

  @override
  String get catalogProductCreate => 'Create product';

  @override
  String get catalogProductEdit => 'Edit product';

  @override
  String get catalogProductEmpty => 'No products match the current search.';

  @override
  String get catalogProductCode => 'Product code';

  @override
  String get catalogProductName => 'Product name';

  @override
  String get catalogProductCategory => 'Product category';

  @override
  String get catalogBaseUnit => 'Base unit';

  @override
  String get catalogReworkMaterial => 'Rework raw material';

  @override
  String get catalogReworkWarehouse => 'Rework warehouse';

  @override
  String get catalogWasteWarehouse => 'Waste warehouse';

  @override
  String get catalogOptionalField => 'Optional';

  @override
  String get catalogProductionReady => 'Production ready';

  @override
  String get catalogProductionNotReady => 'Production setup incomplete';

  @override
  String get catalogProductSaved => 'Product saved successfully.';

  @override
  String get catalogPackagesTitle => 'Package specifications';

  @override
  String get catalogPackageAdd => 'Add package';

  @override
  String get catalogPackageEdit => 'Edit package';

  @override
  String get catalogPackageName => 'Package name';

  @override
  String get catalogPackageWeight => 'Package weight (kg)';

  @override
  String get catalogPackageDefault => 'Default package';

  @override
  String get catalogPackageActive => 'Available for new batches';

  @override
  String get catalogPackageSaved => 'Package specification saved.';

  @override
  String get catalogPackageEmpty =>
      'No package specifications have been added.';

  @override
  String get catalogFormulasTitle => 'Formula versions';

  @override
  String get catalogFormulasSubtitle =>
      'Production recipes by quantity and percentage, with approved versions';

  @override
  String get catalogFormulaCreate => 'Create formula';

  @override
  String get catalogFormulaEdit => 'Edit draft formula';

  @override
  String get catalogFormulaEmpty => 'No formulas match the current filters.';

  @override
  String get catalogFormulaProduct => 'Product';

  @override
  String get catalogFormulaCode => 'Formula code';

  @override
  String get catalogFormulaName => 'Formula name';

  @override
  String get catalogFormulaBatchSize => 'Reference batch size (kg)';

  @override
  String catalogFormulaVersion(int version) {
    return 'Version $version';
  }

  @override
  String get catalogFormulaIngredients => 'Formula ingredients';

  @override
  String get catalogFormulaIngredientQuantity => 'Ingredient quantity';

  @override
  String get catalogFormulaIngredientAdd => 'Add raw material';

  @override
  String get catalogFormulaRawMaterial => 'Raw material';

  @override
  String get catalogFormulaPercentage => 'Percentage';

  @override
  String catalogFormulaTotal(String total) {
    return 'Total: $total';
  }

  @override
  String get catalogFormulaDuplicateMaterial =>
      'Each raw material may appear only once.';

  @override
  String get catalogFormulaApprove => 'Approve formula';

  @override
  String get catalogFormulaNewVersion => 'Create new version';

  @override
  String get catalogFormulaSetDefault => 'Set as default';

  @override
  String get catalogFormulaDefault => 'Default';

  @override
  String get catalogFormulaSaved => 'Formula saved successfully.';

  @override
  String get catalogFormulaActionDone => 'Formula workflow action completed.';

  @override
  String get catalogStatusDraft => 'Draft';

  @override
  String get catalogStatusApproved => 'Approved';

  @override
  String get catalogStatusRetired => 'Retired';

  @override
  String get catalogStatusLegacy => 'Legacy';

  @override
  String get catalogLookupHint => 'Type to search';

  @override
  String get catalogLookupEmpty => 'No matching options.';

  @override
  String get catalogLookupError => 'Could not load options.';

  @override
  String get catalogConfirmDelete =>
      'Delete this item? This action cannot be undone.';

  @override
  String get catalogUnsavedProductPackages =>
      'Save the product before adding package specifications.';

  @override
  String get catalogFormInvalid =>
      'Complete all required fields with valid values.';

  @override
  String get catalogLoadMore => 'Load more';

  @override
  String get productionWorkflowTitle => 'Production workspace';

  @override
  String get productionWorkflowSubtitle =>
      'Formula requirements, silo loading, actual consumption, runtime, and receipt';

  @override
  String get productionPlannedQuantity => 'Planned quantity';

  @override
  String get productionUnit => 'Unit';

  @override
  String get productionLine => 'Production line';

  @override
  String get productionSourceSalesOrder => 'Source sales order';

  @override
  String get productionNotes => 'Notes';

  @override
  String get productionOrderCreated => 'Production order created.';

  @override
  String get productionRequirements => 'Formula material requirements';

  @override
  String productionRequirementQuantity(String quantity) {
    return 'Required: $quantity kg';
  }

  @override
  String get productionSiloBalances => 'Production raw-material silo balances';

  @override
  String productionSiloBalance(String quantity) {
    return 'Available: $quantity kg';
  }

  @override
  String productionDeliveredTotal(String quantity) {
    return 'Delivered: $quantity kg';
  }

  @override
  String productionConsumedTotal(String quantity) {
    return 'Consumed: $quantity kg';
  }

  @override
  String productionRuntimeStatus(String status) {
    return 'Runtime: $status';
  }

  @override
  String get productionEligibleSources => 'Eligible material sources';

  @override
  String productionSourceAvailable(String quantity) {
    return 'Available: $quantity kg';
  }

  @override
  String get productionSourcePackaged => 'Packaged receipt';

  @override
  String get productionSourceBulk => 'Bulk warehouse (FIFO)';

  @override
  String get productionSourceRework => 'Rework lot';

  @override
  String get productionQuantity => 'Measured quantity';

  @override
  String get productionActualQuantity => 'Actual measured weight';

  @override
  String get packShare => 'Order share';

  @override
  String get packAllocated => 'All available output has been recorded';

  @override
  String get qcQty => 'Rejected quantity';

  @override
  String get qcHint =>
      'Partial rejection • weigh only accepted material. The difference from supplier weight is rejected.';

  @override
  String get qcNote => 'Enter a follow-up note before confirming';

  @override
  String get qcAlready =>
      'Weight already posted. Refresh the receipt to check stock.';

  @override
  String get qcAbove =>
      'Partial rejection requires a weight below supplier weight';

  @override
  String get qcLimit =>
      'The purchase order exceeds its one-ton total allowance.';

  @override
  String get qcDifferent =>
      'This silo holds a different material. Choose an empty or matching silo.';

  @override
  String get qcCapacity => 'Not enough free silo capacity';

  @override
  String get qcRetry =>
      'Request changed. Refresh the receipt and check the weight before resubmitting.';

  @override
  String get qcBusy =>
      'An earlier request is processing. Wait and refresh the receipt.';

  @override
  String get qcTol =>
      'Full acceptance allows one ton above or below supplier weight';

  @override
  String get qcActual => 'For stock and invoice';

  @override
  String get packTitle => 'Packing silos';

  @override
  String get packHint =>
      'Fill from production and receive bulk or packaged output';

  @override
  String get packInside => 'In silos';

  @override
  String get packFinish => 'Release line';

  @override
  String get packFinishHint =>
      'End filling and free the line for another order. Discharge remains available. Record all output first.';

  @override
  String get packEmpty => 'Empty silo';

  @override
  String get packDraw => 'Discharge';

  @override
  String get packAdd => 'New packing silo';

  @override
  String get packNone => 'No packing silos for this warehouse';

  @override
  String get packAvailable => 'Available from order';

  @override
  String get packSpace => 'Free capacity';

  @override
  String get packNoOrder =>
      'Filling requires an active order for this product and warehouse with unused consumed material.';

  @override
  String get packMismatch => 'Different product • empty the silo first';

  @override
  String get packQuantity => 'Quantity in tons';

  @override
  String get packFifo => 'Oldest layers first';

  @override
  String get packCheck => 'Review movement';

  @override
  String get packWarehouse => 'Finished goods warehouse';

  @override
  String get packDone => 'Movement recorded and balance updated';

  @override
  String get packHistory => 'Latest 100 movements';

  @override
  String get packNoSpec => 'No active package spec for this product';

  @override
  String get packWait => 'Awaiting discharge or closure';

  @override
  String get packInvalid =>
      'Check stock, capacity and a positive quantity in whole grams';

  @override
  String get packFull => 'Silo full';

  @override
  String get packAfter => 'Balance after movement';

  @override
  String get packWeight => 'Package weight';

  @override
  String get packQC => 'Receive into quality hold';

  @override
  String get packBulk => 'Receive directly into warehouse stock';

  @override
  String get packConflict =>
      'Movement refused. Check refreshed silo and order balances.';

  @override
  String get packNoHistory => 'No movements yet';

  @override
  String get productionBagCount => 'Package count';

  @override
  String get productionScaleImage => 'Scale image';

  @override
  String get productionSelectScaleImage => 'Select scale image';

  @override
  String get productionDestinationSilo => 'Destination silo';

  @override
  String get productionDeliveryAction => 'Load into silo';

  @override
  String get productionConsumptionAction => 'Record actual consumption';

  @override
  String get productionReverseAction => 'Reverse consumption';

  @override
  String get productionReason => 'Reason';

  @override
  String get productionStopCategory => 'Downtime category';

  @override
  String get productionActionSuccess => 'Production action completed.';

  @override
  String get productionNoEligibleSources =>
      'No eligible sources are available for this requirement.';

  @override
  String get productionDeliveries => 'Material deliveries';

  @override
  String get productionConsumptions => 'Actual material consumptions';

  @override
  String get productionNoDeliveries =>
      'No material has been loaded into a silo yet.';

  @override
  String get productionNoConsumptions =>
      'No actual consumption has been recorded yet.';

  @override
  String get productionWorkflowBlocked => 'This action is currently blocked.';

  @override
  String get productionReceiveBatch => 'Receive finished batch';

  @override
  String get productionPackageSpec => 'Package specification';

  @override
  String get productionChangeFormula => 'Change formula';

  @override
  String get productionStart => 'Start production';

  @override
  String get productionStop => 'Stop production';

  @override
  String get productionResume => 'Resume production';

  @override
  String get productionComplete => 'Complete order';

  @override
  String get productionCancel => 'Cancel order';

  @override
  String get productionAbort => 'Abort order';

  @override
  String get productionCancelConfirm =>
      'Cancel this production order? This cannot be undone.';

  @override
  String get productionCompleteConfirm =>
      'Mark this production order as completed?';

  @override
  String get productionStopBreakdown => 'Breakdown';

  @override
  String get productionStopMaterialShortage => 'Material shortage';

  @override
  String get productionStopMaintenance => 'Maintenance';

  @override
  String get productionStopOperational => 'Operational';

  @override
  String get productionStopQualityWait => 'Quality wait';

  @override
  String get productionStopOther => 'Other';

  @override
  String get qualityWorkspaceTitle => 'Quality decision workspace';

  @override
  String get qualityOpenWorkspace => 'Open decision workspace';

  @override
  String get qualityWorkspaceBatches => 'Finished batches on quality hold';

  @override
  String get qualityWorkspaceSamples => 'Laboratory evidence';

  @override
  String get qualityWorkspaceHistory => 'Decision revisions';

  @override
  String get qualitySamplesSubtitle =>
      'Laboratory results used to evaluate this order';

  @override
  String get qualityBatchesSubtitle =>
      'Batches currently waiting for a decision';

  @override
  String get qualityHistorySubtitle => 'Previous decisions and their revisions';

  @override
  String get qualityNoWorkspaceHistory => 'No decision has been issued yet.';

  @override
  String get qualityNoDecisionBatches =>
      'Every batch has already been decided — nothing left to review.';

  @override
  String get qualityDecisionUnavailable =>
      'A decision cannot be issued for this order right now.';

  @override
  String get qualityDecisionLocked =>
      'Decision revisions are locked by a sales allocation.';

  @override
  String get qualityNoWorkspaceBatches =>
      'No finished batch is currently on quality hold.';

  @override
  String get qualityNoWorkspaceSamples =>
      'No production sample is available for this order.';

  @override
  String get qualityBlockers => 'Decision blockers';

  @override
  String qualityBatchBagsSummary(
    int total,
    int hold,
    int undecided,
    int available,
  ) {
    return 'Total $total • hold $hold • undecided $undecided • available $available';
  }

  @override
  String get qualityCreateDecision => 'Issue quality decision';

  @override
  String get qualityReviseDecision => 'Create decision revision';

  @override
  String get qualityOverallDecision => 'Overall decision';

  @override
  String get qualityDecisionAccepted => 'Accepted';

  @override
  String get qualityDecisionPartial => 'Partially rejected';

  @override
  String get qualityDecisionRejected => 'Rejected';

  @override
  String get qualityDecisionFollowUp => 'Accepted with follow-up';

  @override
  String get qualityAffectedBags => 'Affected packages';

  @override
  String get qualityAcceptedBags => 'Accepted packages';

  @override
  String get qualityRejectedBags => 'Rejected packages';

  @override
  String get qualityRejectionReason => 'Rejection reason';

  @override
  String get qualityDisposition => 'Rejected-package disposition';

  @override
  String get qualityDispositionHold => 'Keep on hold';

  @override
  String get qualityDispositionRework => 'Rework';

  @override
  String get qualityDispositionRepack => 'Repack';

  @override
  String get qualityDispositionWaste => 'Waste / sale';

  @override
  String get qualityDispositionRelease => 'Accept and release';

  @override
  String get qualityOverrideReason => 'Out-of-spec override reason';

  @override
  String get qualityComments => 'Decision comments';

  @override
  String get qualityDecisionSaved => 'Quality decision saved atomically.';

  @override
  String get qualityResolveHold => 'Resolve hold';

  @override
  String get qualityQuarantine => 'Quarantine batch';

  @override
  String get qualityQuarantineConfirm =>
      'Move the batch\'s available packages to quarantine?';

  @override
  String get qualityTrace => 'Batch trace';

  @override
  String get qualityTraceSources => 'Raw-material sources';

  @override
  String get qualityTraceDecisions => 'Quality decisions';

  @override
  String get qualityTraceAllocations => 'Customer allocations';

  @override
  String qualityRevisionLabel(int revision) {
    return 'Revision $revision';
  }

  @override
  String get qualityOutOfSpec => 'Outside specification';

  @override
  String get qualityWithinSpec => 'Within specification';

  @override
  String get qualityDecisionValidation =>
      'Complete every batch decision and make package totals match before saving.';

  @override
  String get qualityBlockerNoBatch => 'No batch has quality-hold packages.';

  @override
  String get qualityBlockerSampleRequired =>
      'At least one completed laboratory sample is required.';

  @override
  String get qualityBlockerSalesLock =>
      'A sales allocation locks decision revision.';

  @override
  String get prodQualityCompleteSample => 'Complete sample';

  @override
  String get prodQualityCompleteSampleSuccess =>
      'The sample is complete and ready for a quality decision.';

  @override
  String get qualityChemicalResult => 'Chemical';

  @override
  String get qualityPhysicalResult => 'Physical';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get paymentsList => 'Payments';

  @override
  String get paymentNo => 'Payment No';

  @override
  String get paymentIncoming => 'Incoming';

  @override
  String get paymentOutgoing => 'Outgoing';

  @override
  String get paymentType => 'Type';

  @override
  String get paymentMethod => 'Method';

  @override
  String get paymentAmount => 'Amount';

  @override
  String get paymentDate => 'Date';

  @override
  String get paymentCreate => 'Add Payment';

  @override
  String get paymentDeleteConfirm => 'Delete this payment?';

  @override
  String get purchaseInvoicesTitle => 'Purchase Invoices';

  @override
  String get purchaseInvoicesList => 'Purchase Invoices';

  @override
  String get purchaseInvoiceNo => 'Invoice No';

  @override
  String get purchaseInvoiceSupplier => 'Supplier';

  @override
  String get purchaseInvoiceDetails => 'Supplier invoice';

  @override
  String get purchaseInvoiceReceipt => 'Receipt';

  @override
  String get purchaseInvoiceQuantity => 'Quantity';

  @override
  String get purchaseInvoiceMaterial => 'Material / receipt';

  @override
  String get purchaseInvoiceDate => 'Date';

  @override
  String get purchaseInvoiceAmount => 'Total';

  @override
  String get purchaseInvoiceCreate => 'Add Invoice';

  @override
  String get purchaseInvoiceDeleteConfirm => 'Delete this invoice?';

  @override
  String get salesInvoicesTitle => 'Sales Invoices';

  @override
  String get salesInvoicesList => 'Sales Invoices';

  @override
  String get salesInvoiceNo => 'Invoice No';

  @override
  String get salesInvoiceCustomer => 'Customer';

  @override
  String get salesInvoiceDate => 'Date';

  @override
  String get salesInvoiceAmount => 'Total';

  @override
  String get salesInvoiceDetails => 'Invoice details';

  @override
  String get salesInvoiceLines => 'Invoice lines';

  @override
  String get salesInvoiceNoLines => 'This invoice has no lines.';

  @override
  String get salesInvoiceSource => 'Source';

  @override
  String get salesInvoicePricing => 'Set invoice prices';

  @override
  String get salesInvoiceCurrency => 'Currency code';

  @override
  String get salesInvoiceExchangeRate => 'Exchange rate to EGP';

  @override
  String get salesInvoiceCurrencyInvalid =>
      'Enter a three-letter currency code.';

  @override
  String get salesInvoiceExchangeRateInvalid =>
      'Enter a positive exchange rate.';

  @override
  String get salesInvoiceDiscountPercentage => 'Discount percentage';

  @override
  String get salesInvoiceTaxPercentage => 'Tax percentage';

  @override
  String get salesInvoiceNumberInvalid => 'Enter a valid non-negative number.';

  @override
  String salesInvoicePriceForLine(int lineNumber, String description) {
    return 'Unit price per ton — line $lineNumber: $description';
  }

  @override
  String get salesInvoiceLinePriceRequired =>
      'Enter a unit price for every invoice line.';

  @override
  String get salesInvoiceSavePrices => 'Save prices';

  @override
  String get salesInvoicePriceSaved => 'Invoice prices saved.';

  @override
  String get salesInvoicePost => 'Post invoice';

  @override
  String get salesInvoicePostConfirm =>
      'Post this invoice? A posted invoice cannot be repriced.';

  @override
  String get salesInvoicePosted => 'Invoice posted successfully.';

  @override
  String get salesInvoiceTotals => 'Totals';

  @override
  String get salesInvoiceSubtotal => 'Subtotal';

  @override
  String get salesInvoiceDiscount => 'Discount';

  @override
  String get salesInvoiceTax => 'Tax';

  @override
  String get salesInvoiceNet => 'Net amount';

  @override
  String get salesInvoiceBaseNet => 'Net amount in EGP';

  @override
  String get salesInvoiceQuantityTons => 'Quantity (tons)';

  @override
  String get salesInvoiceUnitPrice => 'Unit price per ton';

  @override
  String get salesInvoiceLineNet => 'Line net amount';

  @override
  String get salesInvoiceLineDiscount => 'Line discount';

  @override
  String get salesInvoiceLineTax => 'Line tax';

  @override
  String get salesInvoiceSubtotalEgp => 'Subtotal in EGP';

  @override
  String get salesInvoiceDiscountEgp => 'Discount in EGP';

  @override
  String get salesInvoiceTaxEgp => 'Tax in EGP';

  @override
  String get salesInvoiceNotPriced => 'Not priced';

  @override
  String get invoiceStatusPosted => 'Posted';

  @override
  String get invoiceStatusDraft => 'Draft';

  @override
  String get invoiceStatusCancelled => 'Cancelled';

  @override
  String get emptyPayments => 'No payments yet';

  @override
  String get emptyPurchaseInvoices => 'No purchase invoices yet';

  @override
  String get emptySalesInvoices => 'No sales invoices yet';

  @override
  String get silosTitle => 'Production Raw-Material Silos';

  @override
  String get silosList => 'Silos';

  @override
  String get siloCode => 'Code';

  @override
  String get siloName => 'Name';

  @override
  String get siloQuantity => 'Quantity';

  @override
  String get siloQuantityKg => 'Quantity (kg)';

  @override
  String get siloProductionLine => 'Production line ID';

  @override
  String get siloProductionLineId => 'Production line';

  @override
  String get siloWarehouse => 'WIP warehouse ID';

  @override
  String get siloWarehouseId => 'WIP warehouse';

  @override
  String get siloCreate => 'Add Silo';

  @override
  String get siloEdit => 'Edit Silo';

  @override
  String get siloDeleteConfirm => 'Delete this silo?';

  @override
  String get emptySilos => 'No production raw-material silos yet';

  @override
  String get ton => 'ton';

  @override
  String get requiredField => 'Required';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get deleteConfirmation => 'Confirm deletion';

  @override
  String get deleteSiloMessage => 'Delete silo';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get silosSubtitle =>
      'Manage production raw-material silos and stock layers.';

  @override
  String get siloOverview => 'Overview';

  @override
  String get siloStockLayers => 'Stock Layers';

  @override
  String get siloMovements => 'Movements';

  @override
  String get siloTransferQuantity => 'Transfer quantity';

  @override
  String get productionNoStockLayers => 'No stock layers yet.';

  @override
  String get productionTransferSilo => 'Transfer between silos';

  @override
  String get commonReturn => 'Return to warehouse';

  @override
  String get commonLoadMore => 'Load more';

  @override
  String get prodLinesSubtitle =>
      'Manage production lines and their specifications.';

  @override
  String get prodLinesTitle => 'Production Lines';

  @override
  String get emptyProdLines => 'No production lines yet';

  @override
  String get prodLineName => 'Line name';

  @override
  String get prodLineDescription => 'Description';

  @override
  String get prodLineCreate => 'Add Line';

  @override
  String get prodLineEdit => 'Edit Line';

  @override
  String get deleteLinePrefix => 'Delete line';

  @override
  String get productionAdjustStock => 'Stock adjustment';

  @override
  String get productionAdjustIncrease => 'Increase';

  @override
  String get productionAdjustDecrease => 'Decrease';

  @override
  String get productionAdjustReasonHint =>
      'Required: explain the reason for adjustment';

  @override
  String get productionAdjustExceedsAvailable =>
      'Quantity exceeds available stock.';

  @override
  String get productionBatches => 'Batches';

  @override
  String get productionDowntimeHistory => 'Downtime history';

  @override
  String get productionRunning => 'Running';

  @override
  String get productionMinutesShort => 'm';

  @override
  String get productionNoItems => 'No items.';

  @override
  String get productionRequirementsSubtitle =>
      'Materials required by the active formula';

  @override
  String get productionSiloBalancesSubtitle =>
      'Stock currently available in production raw-material silos';

  @override
  String get productionBatchesSubtitle =>
      'Finished batches recorded for this order';

  @override
  String get productionDeliveriesSubtitle => 'Materials loaded into a silo';

  @override
  String get productionConsumptionsSubtitle =>
      'Consumption recorded against requirements';

  @override
  String get productionDowntimeSubtitle => 'Recorded production stops';

  @override
  String get productionNoSilos =>
      'No silo balances are available for this order.';

  @override
  String get productionNoBatches => 'No finished batch has been received yet.';

  @override
  String get productionNoDowntimes => 'No downtime has been recorded yet.';

  @override
  String get siloFill => 'Fill';

  @override
  String get siloWithdraw => 'Withdraw';

  @override
  String get siloHistory => 'History';

  @override
  String get siloSelectOrder => 'Choose a production order';

  @override
  String get siloKg => 'kg';

  @override
  String get siloCapacityUnknown => 'Capacity unspecified';

  @override
  String get siloReceiptLayer => 'Raw receipt';

  @override
  String get siloReworkLayer => 'Rework';

  @override
  String get salesInvoicePaid => 'Paid';

  @override
  String get salesInvoiceOutstanding => 'Outstanding';

  @override
  String get salesInvoiceCredits => 'Credit notes';

  @override
  String get salesInvoiceSharePdf => 'Share invoice PDF';

  @override
  String get salesInvoicePdfError => 'Could not export the invoice.';

  @override
  String get siloReturnWarehouse => 'Return to warehouse';

  @override
  String get paymentCollect => 'Record collection';

  @override
  String get paymentPaySupplier => 'Pay supplier';

  @override
  String invoiceMaterials(String names) {
    return 'Materials: $names';
  }

  @override
  String invoiceProducts(String names) {
    return 'Products: $names';
  }

  @override
  String get accountsOpenInvoice => 'Open invoice';

  @override
  String get paymentSaveDraft => 'Save draft payment';

  @override
  String get paymentPost => 'Post payment';

  @override
  String get paymentPostConfirm => 'Post this payment to the invoice?';

  @override
  String get paymentDraftSaved => 'Draft payment saved.';

  @override
  String get paymentPosted => 'Payment posted.';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentBank => 'Bank';

  @override
  String get paymentCheque => 'Cheque';

  @override
  String get paymentPositiveAmount => 'Enter a positive payment amount.';

  @override
  String get siloDeliverySource => 'Loading source';

  @override
  String get productionScaleImageOptional => 'Scale image (optional)';

  @override
  String get productionSelectScaleImageOptional =>
      'Select a scale image — optional, you can load without it';

  @override
  String siloSourceSupplier(String name) {
    return 'Supplier: $name';
  }

  @override
  String siloSourceDate(String date) {
    return 'Receipt date: $date';
  }

  @override
  String siloSourceWarehouse(String name) {
    return 'Warehouse: $name';
  }

  @override
  String siloSourceBatch(String code) {
    return 'Batch code: $code';
  }

  @override
  String siloSourceLot(String lot) {
    return 'Supplier lot: $lot';
  }

  @override
  String siloSourceBags(String count) {
    return 'Available bags: $count';
  }

  @override
  String siloAvailableTons(String quantity) {
    return 'Available $quantity ton';
  }

  @override
  String siloStockTons(String quantity) {
    return 'Stock $quantity ton';
  }

  @override
  String siloRequiredTons(String quantity) {
    return 'Required $quantity ton';
  }

  @override
  String siloCapacityTons(String quantity) {
    return 'Capacity $quantity ton';
  }

  @override
  String get siloVisualStock => 'Current stock';

  @override
  String get sharedSilo => 'Shared silo';

  @override
  String get sharedSiloHint =>
      'Show the same stock and allow consumption on all production lines.';

  @override
  String get siloVisualCapacity => 'Capacity';

  @override
  String get dashboardLive => 'Live';

  @override
  String get dashboardLastSnapshot => 'Last available data';

  @override
  String dashboardUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get dashboardReceivingToday => 'Raw receipts today';

  @override
  String get dashboardReceivingPending => 'Receipts awaiting follow-up';

  @override
  String get dashboardProductionActive => 'Active production orders';

  @override
  String get dashboardProductionCompleted =>
      'Production orders completed today';

  @override
  String get dashboardLabPending => 'Pending lab samples';

  @override
  String get dashboardLabCompleted => 'Lab samples completed today';

  @override
  String get dashboardQualityDecisions => 'Quality decisions today';

  @override
  String get dashboardQuarantine => 'Raw materials in quarantine';

  @override
  String get dashboardSalesToday => 'Sales orders today';

  @override
  String get dashboardSalesBulk => 'Bulk raw-material sales today';

  @override
  String get dashboardSalesLoading => 'Sales orders loading';

  @override
  String get dashboardSalesCompleted => 'Loadings completed today';

  @override
  String get dashboardLoadingDiscrepancies => 'Open loading discrepancies';

  @override
  String get dashboardCriticalStock => 'Raw stock at alert level';

  @override
  String get dashboardInventoryMovements => 'Raw stock movements today';

  @override
  String get dashboardPurchasesToday => 'Purchase orders today';

  @override
  String get dashboardPurchasesPending => 'Purchase orders awaiting follow-up';

  @override
  String get dashboardInvoiceDraft => 'Awaiting posting';

  @override
  String get dashboardInvoiceCollection => 'Balance due from customers';

  @override
  String get dashboardInvoicePayment => 'Balance due to suppliers';

  @override
  String get dashboardFollowUp => 'Needs attention';

  @override
  String get dashboardOperations => 'Operations today';

  @override
  String get dashboardHealth => 'Operational health score';

  @override
  String get dashboardActivity => 'Recent activity';

  @override
  String get dashboardProductionChart => 'Planned and actual production';

  @override
  String get dashboardSupplierChart => 'Rejections by supplier';

  @override
  String get dashboardPlanned => 'Planned';

  @override
  String get dashboardActual => 'Actual';

  @override
  String get dashboardRejected => 'Rejected receipts';

  @override
  String get dashboardNoShortcuts => 'This account has no sections available.';

  @override
  String get productionActiveHint => 'Running and partially received orders';

  @override
  String get prodMode => 'Output type';

  @override
  String get prodPacked => 'Packed';

  @override
  String get prodLoose => 'Bulk';

  @override
  String get prodReceiveLoose => 'Receive bulk';

  @override
  String get prodApproved => 'Accepted';

  @override
  String get prodRejected => 'Rejected';

  @override
  String get prodHold => 'Quarantined';

  @override
  String get prodHoldStore => 'Quarantine warehouse';

  @override
  String get prodMeasured => 'Actual weight in kg (optional)';

  @override
  String get prodNoPacks => 'Add an active package for this product first';

  @override
  String get prodLossReason => 'Approval reason for loss over 5%';

  @override
  String get prodGap => 'Weight difference';

  @override
  String get prodOutput => 'Recorded output';

  @override
  String get prodInput => 'Net consumption';

  @override
  String get prodPlan => 'Planned';

  @override
  String get prodStopped => 'Stopped';

  @override
  String get prodRun => 'Running';

  @override
  String get prodPartial => 'Partially received';

  @override
  String get prodDone => 'Completed';

  @override
  String get prodCancelled => 'Cancelled';

  @override
  String get prodAborted => 'Aborted';

  @override
  String get prodBusy => 'Line occupied by another order';

  @override
  String get prodStartFirst => 'Start the line to record consumption';

  @override
  String get prodConsumeFirst => 'Record consumption before receiving output';

  @override
  String get prodReview => 'Awaiting quality decision';

  @override
  String get prodLimit =>
      'Closing requires consumption between 90% and 105% of plan';

  @override
  String get prodRemain => 'Remaining';

  @override
  String get prodSource => 'Source silo';

  @override
  String get prodPhysical => 'Physical stock';

  @override
  String get prodPending =>
      'Complete the pending sample or enter a reason for excluding it';

  @override
  String get prodAvailable => 'Available to withdraw';

  @override
  String get prodNominal => 'Nominal weight';

  @override
  String get prodInvalid => 'Check quantity and required fields';

  @override
  String get prodCloseHint =>
      'Production manager reviews the difference and closes the order';

  @override
  String get prodEvents => 'Activity log';

  @override
  String get prodNeedSilo =>
      'Load this material into a silo on this line first';

  @override
  String get prodLoss => 'Loss';

  @override
  String get prodReversible => 'Reversible amount';

  @override
  String get invFilterTitle => 'Filter inventory';

  @override
  String get invClearAll => 'Clear all';

  @override
  String get invSupplierItems =>
      'Items supplied by (stock across all suppliers)';

  @override
  String get invWarehouseFilter => 'Warehouse';

  @override
  String get invApplyFilters => 'Apply';

  @override
  String get invRawSearch => 'Search materials…';

  @override
  String get invProductSearch => 'Search products…';

  @override
  String get viewApprovedFormula => 'View approved formula';

  @override
  String get viewPreviousFormula => 'View previous version';

  @override
  String get packQualityQueue => 'Packing requests';

  @override
  String get packQualityEmpty => 'No packed batches awaiting quality review';

  @override
  String get loadInvalidTons =>
      'Enter a positive amount within the balance, in whole packages';

  @override
  String get loadInvalidKg =>
      'Enter a positive weight with up to three decimal places';

  @override
  String get loadRemainingTons => 'Remaining tons';

  @override
  String get whLoads => 'Loads';

  @override
  String get gateRaw => 'Raw materials';

  @override
  String get gateProducts => 'Products';

  @override
  String get gateIncoming => 'Deliveries';

  @override
  String get gateBulk => 'Bulk sales';

  @override
  String get gateWaitStock => 'Waiting for warehouse';

  @override
  String get gateWaitVehicle => 'Waiting for gate entry or exit';

  @override
  String get whProducts => 'Finished goods';

  @override
  String get whRaw => 'Bulk materials';

  @override
  String get whHistory => 'Receipt history';

  @override
  String get whPending => 'Awaiting receipt';

  @override
  String get whNumber => 'Receipt number';

  @override
  String get whLot => 'Lot number';

  @override
  String get whAccepted => 'Approved bags';

  @override
  String get whReceived => 'Bags received';

  @override
  String get whEmpty => 'No requests here';

  @override
  String get whArrive => 'Arrival';

  @override
  String get whLoad => 'Loading';

  @override
  String get whWeigh => 'Scale';

  @override
  String get whExit => 'Exit';

  @override
  String get whArriveAction => 'Record arrival and confirm order';

  @override
  String get whSource => 'Loading source';

  @override
  String get whLoadAction => 'Confirm loading from this source';

  @override
  String get whExitAction => 'Confirm exit and draft invoice';

  @override
  String get whSaveWeight => 'Save weight and photo';

  @override
  String get whNet => 'Net scale weight (kg)';

  @override
  String get whMore => 'More';

  @override
  String get whWaiting => 'Awaiting warehouse';

  @override
  String get whInvalidCount => 'Enter a positive whole bag count';

  @override
  String get whComplete => 'Vehicle dispatched';

  @override
  String get whAction => 'Continue dispatch';

  @override
  String get whReceiveAction => 'Confirm receipt';

  @override
  String get whFailed => 'Check the details and refresh before retrying';
}
