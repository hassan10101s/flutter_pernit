import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pernit ERP'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to the Pernit ERP workspace.'**
  String get loginSubtitle;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get usernameHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loggingInButton.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get loggingInButton;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required.'**
  String get usernameRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @failureNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get failureNetwork;

  /// No description provided for @failureUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The username or password is incorrect.'**
  String get failureUnauthorized;

  /// No description provided for @failureSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get failureSessionExpired;

  /// No description provided for @failureForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this area.'**
  String get failureForbidden;

  /// No description provided for @failureValidation.
  ///
  /// In en, this message translates to:
  /// **'Please review the highlighted fields.'**
  String get failureValidation;

  /// No description provided for @failureServer.
  ///
  /// In en, this message translates to:
  /// **'The server could not complete the request.'**
  String get failureServer;

  /// No description provided for @failureTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get failureTimeout;

  /// No description provided for @failureConfigurationMissing.
  ///
  /// In en, this message translates to:
  /// **'The API URL is not configured for this build.'**
  String get failureConfigurationMissing;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested resource was not found.'**
  String get failureNotFound;

  /// No description provided for @failureConflict.
  ///
  /// In en, this message translates to:
  /// **'This operation conflicts with the current state. Please refresh and try again.'**
  String get failureConflict;

  /// No description provided for @failureUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get failureUnknown;

  /// No description provided for @failureRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get failureRetry;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pernit ERP'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'The workspace is ready for the next module.'**
  String get homeEmptySubtitle;

  /// No description provided for @homeLogoutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get homeLogoutTooltip;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Groups: {groups}'**
  String homeGroupLabel(String groups);

  /// No description provided for @homeNoGroups.
  ///
  /// In en, this message translates to:
  /// **'No groups assigned'**
  String get homeNoGroups;

  /// No description provided for @menuOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get menuOverview;

  /// No description provided for @menuInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get menuInventory;

  /// No description provided for @menuQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get menuQuality;

  /// No description provided for @menuProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get menuProduction;

  /// No description provided for @menuCommercial.
  ///
  /// In en, this message translates to:
  /// **'Raw entry'**
  String get menuCommercial;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationTitle;

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationMarkAllRead;

  /// No description provided for @notificationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationEmpty;

  /// No description provided for @notificationMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notificationMarkRead;

  /// No description provided for @notificationJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationJustNow;

  /// No description provided for @notificationReference.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get notificationReference;

  /// No description provided for @notificationRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get notificationRetry;

  /// No description provided for @notificationButton.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationButton;

  /// No description provided for @notificationMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String notificationMinutesAgo(int count);

  /// No description provided for @notificationHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String notificationHoursAgo(int count);

  /// No description provided for @notificationDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String notificationDaysAgo(int count);

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get overviewTitle;

  /// No description provided for @overviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Available sections are based on the user groups returned by login.'**
  String get overviewSubtitle;

  /// No description provided for @modulePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'{module} screen placeholder'**
  String modulePlaceholder(String module);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Core setup items stay here and are shown only to admin groups.'**
  String get settingsSubtitle;

  /// No description provided for @settingsUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsUnits;

  /// No description provided for @settingsSop.
  ///
  /// In en, this message translates to:
  /// **'SOP'**
  String get settingsSop;

  /// No description provided for @settingsSopDetails.
  ///
  /// In en, this message translates to:
  /// **'SOP details'**
  String get settingsSopDetails;

  /// No description provided for @settingsWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Warehouses'**
  String get settingsWarehouses;

  /// No description provided for @settingsUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get settingsUsers;

  /// No description provided for @settingsProfiles.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get settingsProfiles;

  /// No description provided for @settingsProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get settingsProducts;

  /// No description provided for @settingsRawMaterials.
  ///
  /// In en, this message translates to:
  /// **'Raw materials'**
  String get settingsRawMaterials;

  /// No description provided for @settingsProductCategories.
  ///
  /// In en, this message translates to:
  /// **'Product categories'**
  String get settingsProductCategories;

  /// No description provided for @settingsRawMaterialCategories.
  ///
  /// In en, this message translates to:
  /// **'Raw material categories'**
  String get settingsRawMaterialCategories;

  /// No description provided for @settingsFormulas.
  ///
  /// In en, this message translates to:
  /// **'Formulas'**
  String get settingsFormulas;

  /// No description provided for @settingsFormulaDetails.
  ///
  /// In en, this message translates to:
  /// **'Formula details'**
  String get settingsFormulaDetails;

  /// No description provided for @settingsProductionRules.
  ///
  /// In en, this message translates to:
  /// **'Production rules'**
  String get settingsProductionRules;

  /// No description provided for @settingsLabParameters.
  ///
  /// In en, this message translates to:
  /// **'Lab parameters'**
  String get settingsLabParameters;

  /// No description provided for @settingsPhysicalLabs.
  ///
  /// In en, this message translates to:
  /// **'Physical labs'**
  String get settingsPhysicalLabs;

  /// No description provided for @settingsAnalysisParameters.
  ///
  /// In en, this message translates to:
  /// **'Analysis parameters'**
  String get settingsAnalysisParameters;

  /// No description provided for @settingsReferenceMethods.
  ///
  /// In en, this message translates to:
  /// **'Reference methods'**
  String get settingsReferenceMethods;

  /// No description provided for @settingsPredictiveResults.
  ///
  /// In en, this message translates to:
  /// **'Predictive results'**
  String get settingsPredictiveResults;

  /// No description provided for @settingsSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get settingsSuppliers;

  /// No description provided for @settingsCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get settingsCustomers;

  /// No description provided for @settingsAdminOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'This area is visible for System Admin/Admin only.'**
  String get settingsAdminOnlyNote;

  /// No description provided for @settingsBasicsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Core setup'**
  String get settingsBasicsSectionTitle;

  /// No description provided for @settingsBasicsSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Foundational setup screens that define reusable ERP reference data.'**
  String get settingsBasicsSectionSubtitle;

  /// No description provided for @settingsUnitsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsUnitsSectionTitle;

  /// No description provided for @settingsUnitsSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement units used by products, raw materials, lab ranges, and formulas.'**
  String get settingsUnitsSectionSubtitle;

  /// No description provided for @screenRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Current records'**
  String get screenRecordsTitle;

  /// No description provided for @screenActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get screenActionsTitle;

  /// No description provided for @screenAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get screenAddAction;

  /// No description provided for @screenEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get screenEditAction;

  /// No description provided for @screenDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get screenDeleteAction;

  /// No description provided for @screenCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get screenCloseAction;

  /// No description provided for @screenCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get screenCancelAction;

  /// No description provided for @screenSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get screenSaveAction;

  /// No description provided for @screenNameField.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get screenNameField;

  /// No description provided for @screenCodeField.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get screenCodeField;

  /// No description provided for @screenDetailsField.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get screenDetailsField;

  /// No description provided for @screenNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records are available yet.'**
  String get screenNoRecords;

  /// No description provided for @screenDialogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review the current {screen} records, then add, edit, or delete from the action column.'**
  String screenDialogSubtitle(String screen);

  /// No description provided for @screenAddDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {screen}'**
  String screenAddDialogTitle(String screen);

  /// No description provided for @screenEditDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {screen}'**
  String screenEditDialogTitle(String screen);

  /// No description provided for @screenDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get screenDeleteConfirmTitle;

  /// No description provided for @screenDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete {record}? This action requires confirmation.'**
  String screenDeleteConfirmMessage(String record);

  /// No description provided for @qualityScreensSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quality screens are separated so each inspection, sample, and result flow can be reviewed alone.'**
  String get qualityScreensSubtitle;

  /// No description provided for @qualityLabSamplesRawMaterials.
  ///
  /// In en, this message translates to:
  /// **'Raw material lab samples'**
  String get qualityLabSamplesRawMaterials;

  /// No description provided for @qualityLabResultsRawMaterials.
  ///
  /// In en, this message translates to:
  /// **'Raw material lab results'**
  String get qualityLabResultsRawMaterials;

  /// No description provided for @qualityPhysicalLabResultsRawMaterials.
  ///
  /// In en, this message translates to:
  /// **'Raw material physical lab results'**
  String get qualityPhysicalLabResultsRawMaterials;

  /// No description provided for @qualityChecksRawMaterials.
  ///
  /// In en, this message translates to:
  /// **'Raw material quality checks'**
  String get qualityChecksRawMaterials;

  /// No description provided for @qualityChecksProduction.
  ///
  /// In en, this message translates to:
  /// **'Production quality checks'**
  String get qualityChecksProduction;

  /// No description provided for @qualityHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the quality workflow type to manage.'**
  String get qualityHubSubtitle;

  /// No description provided for @qualityRawMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw material quality'**
  String get qualityRawMaterialsTitle;

  /// No description provided for @qualityRawMaterialsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Inspect received raw materials from sampling through quality decisions.'**
  String get qualityRawMaterialsSubtitle;

  /// No description provided for @qualityProductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Production quality'**
  String get qualityProductionTitle;

  /// No description provided for @qualityProductionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage production samples, lab results, and quality decisions.'**
  String get qualityProductionSubtitle;

  /// No description provided for @prodQualitySamplesTab.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get prodQualitySamplesTab;

  /// No description provided for @prodQualityResultsTab.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get prodQualityResultsTab;

  /// No description provided for @prodQualityChecksTab.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get prodQualityChecksTab;

  /// No description provided for @prodQualityCreateSample.
  ///
  /// In en, this message translates to:
  /// **'Create sample'**
  String get prodQualityCreateSample;

  /// No description provided for @prodQualityCreateResult.
  ///
  /// In en, this message translates to:
  /// **'Create result'**
  String get prodQualityCreateResult;

  /// No description provided for @prodQualitySamplesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No production samples available.'**
  String get prodQualitySamplesEmpty;

  /// No description provided for @prodQualityResultsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No production lab results available.'**
  String get prodQualityResultsEmpty;

  /// No description provided for @prodQualityChecksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No production quality decisions available.'**
  String get prodQualityChecksEmpty;

  /// No description provided for @prodQualityNoOrdersNeedSample.
  ///
  /// In en, this message translates to:
  /// **'No production orders currently need a sample.'**
  String get prodQualityNoOrdersNeedSample;

  /// No description provided for @prodQualityPendingDecisionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed samples are waiting for a quality decision.'**
  String get prodQualityPendingDecisionsEmpty;

  /// No description provided for @prodQualityNeedsSampleFilter.
  ///
  /// In en, this message translates to:
  /// **'Needs sample'**
  String get prodQualityNeedsSampleFilter;

  /// No description provided for @prodQualitySampledFilter.
  ///
  /// In en, this message translates to:
  /// **'Sampled'**
  String get prodQualitySampledFilter;

  /// No description provided for @prodQualityDecisionPendingFilter.
  ///
  /// In en, this message translates to:
  /// **'Pending decision'**
  String get prodQualityDecisionPendingFilter;

  /// No description provided for @prodQualityDecisionHistoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Previous decisions'**
  String get prodQualityDecisionHistoryFilter;

  /// No description provided for @prodQualityDecisionStatusFilter.
  ///
  /// In en, this message translates to:
  /// **'Decision status'**
  String get prodQualityDecisionStatusFilter;

  /// No description provided for @prodQualityDecisionWaitingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis is complete and this sample is waiting for a quality decision.'**
  String get prodQualityDecisionWaitingSubtitle;

  /// No description provided for @prodQualityCreateSampleAction.
  ///
  /// In en, this message translates to:
  /// **'Create sample'**
  String get prodQualityCreateSampleAction;

  /// No description provided for @prodQualityMeasuredValue.
  ///
  /// In en, this message translates to:
  /// **'Measured value'**
  String get prodQualityMeasuredValue;

  /// No description provided for @prodQualityMeasuredValueHint.
  ///
  /// In en, this message translates to:
  /// **'Enter measured value'**
  String get prodQualityMeasuredValueHint;

  /// No description provided for @prodQualityCreateResultAction.
  ///
  /// In en, this message translates to:
  /// **'Create result'**
  String get prodQualityCreateResultAction;

  /// No description provided for @prodQualitySampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample #{id}'**
  String prodQualitySampleLabel(int id);

  /// No description provided for @prodQualityCheckLabel.
  ///
  /// In en, this message translates to:
  /// **'Decision #{id}'**
  String prodQualityCheckLabel(int id);

  /// No description provided for @prodQualityProductionOrder.
  ///
  /// In en, this message translates to:
  /// **'Production order'**
  String get prodQualityProductionOrder;

  /// No description provided for @prodQualityProductionOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Search by order number'**
  String get prodQualityProductionOrderHint;

  /// No description provided for @prodQualityQuantityTaken.
  ///
  /// In en, this message translates to:
  /// **'Quantity taken'**
  String get prodQualityQuantityTaken;

  /// No description provided for @prodQualityQuantityTakenHint.
  ///
  /// In en, this message translates to:
  /// **'Optional sample quantity'**
  String get prodQualityQuantityTakenHint;

  /// No description provided for @prodQualityNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No production orders found'**
  String get prodQualityNoOrders;

  /// No description provided for @prodQualitySampleLabelSelect.
  ///
  /// In en, this message translates to:
  /// **'Select sample'**
  String get prodQualitySampleLabelSelect;

  /// No description provided for @prodQualitySampleSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by order code'**
  String get prodQualitySampleSearchHint;

  /// No description provided for @prodQualityNoSamples.
  ///
  /// In en, this message translates to:
  /// **'No samples available'**
  String get prodQualityNoSamples;

  /// No description provided for @prodQualityParameter.
  ///
  /// In en, this message translates to:
  /// **'Analysis parameter'**
  String get prodQualityParameter;

  /// No description provided for @prodQualityParameterHint.
  ///
  /// In en, this message translates to:
  /// **'Search by parameter name'**
  String get prodQualityParameterHint;

  /// No description provided for @prodQualityNoParameters.
  ///
  /// In en, this message translates to:
  /// **'No analysis parameters found'**
  String get prodQualityNoParameters;

  /// No description provided for @prodQualityStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get prodQualityStatusPending;

  /// No description provided for @prodQualityStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get prodQualityStatusCompleted;

  /// No description provided for @prodQualityStatusInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get prodQualityStatusInvalid;

  /// No description provided for @prodQualityStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get prodQualityStatusAccepted;

  /// No description provided for @prodQualityStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get prodQualityStatusRejected;

  /// No description provided for @prodQualityStatusRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get prodQualityStatusRelease;

  /// No description provided for @prodQualityStatusQuarantine.
  ///
  /// In en, this message translates to:
  /// **'Quarantine'**
  String get prodQualityStatusQuarantine;

  /// No description provided for @productionScreensSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Production screens are separated so orders, details, and lab follow-up stay clear.'**
  String get productionScreensSubtitle;

  /// No description provided for @productionOrders.
  ///
  /// In en, this message translates to:
  /// **'Production orders'**
  String get productionOrders;

  /// No description provided for @productionOrderDetails.
  ///
  /// In en, this message translates to:
  /// **'Production order details'**
  String get productionOrderDetails;

  /// No description provided for @productionLabSamples.
  ///
  /// In en, this message translates to:
  /// **'Production lab samples'**
  String get productionLabSamples;

  /// No description provided for @productionLabResults.
  ///
  /// In en, this message translates to:
  /// **'Production lab results'**
  String get productionLabResults;

  /// No description provided for @productionReserveMaterials.
  ///
  /// In en, this message translates to:
  /// **'Reserve materials'**
  String get productionReserveMaterials;

  /// No description provided for @rawWorkflowBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch #{id}'**
  String rawWorkflowBatch(int id);

  /// No description provided for @rawWorkflowSupplierWeight.
  ///
  /// In en, this message translates to:
  /// **'Supplier weight'**
  String get rawWorkflowSupplierWeight;

  /// No description provided for @rawWorkflowWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get rawWorkflowWarehouse;

  /// No description provided for @rawWorkflowLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get rawWorkflowLoadMore;

  /// No description provided for @rawWorkflowRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get rawWorkflowRefresh;

  /// No description provided for @rawQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw material quality'**
  String get rawQualityTitle;

  /// No description provided for @rawQualitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow each received batch from sampling through the final quality decision.'**
  String get rawQualitySubtitle;

  /// No description provided for @rawQualityQueueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} batches in the quality workflow'**
  String rawQualityQueueCount(int count);

  /// No description provided for @rawQualityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No batches currently require quality work.'**
  String get rawQualityEmpty;

  /// No description provided for @rawQualityTakeSample.
  ///
  /// In en, this message translates to:
  /// **'Take sample'**
  String get rawQualityTakeSample;

  /// No description provided for @rawQualityEnterAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Enter analyses'**
  String get rawQualityEnterAnalysis;

  /// No description provided for @rawQualityReviewAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Review analyses'**
  String get rawQualityReviewAnalysis;

  /// No description provided for @rawQualityAwaitingInventory.
  ///
  /// In en, this message translates to:
  /// **'Approved — awaiting inventory'**
  String get rawQualityAwaitingInventory;

  /// No description provided for @rawQualityRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rawQualityRejected;

  /// No description provided for @rawQualityTakingSample.
  ///
  /// In en, this message translates to:
  /// **'Taking sample…'**
  String get rawQualityTakingSample;

  /// No description provided for @rawQualitySampleSuccess.
  ///
  /// In en, this message translates to:
  /// **'The sample was created successfully.'**
  String get rawQualitySampleSuccess;

  /// No description provided for @rawQualitySamplingTab.
  ///
  /// In en, this message translates to:
  /// **'Sampling'**
  String get rawQualitySamplingTab;

  /// No description provided for @rawQualityAnalysisTab.
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get rawQualityAnalysisTab;

  /// No description provided for @rawQualityDecisionTab.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get rawQualityDecisionTab;

  /// No description provided for @rawQualitySamplingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} batches available for sampling'**
  String rawQualitySamplingCount(int count);

  /// No description provided for @rawQualitySamplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} samples'**
  String rawQualitySamplesCount(int count);

  /// No description provided for @rawQualityDecisionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} batches ready for a decision'**
  String rawQualityDecisionCount(int count);

  /// No description provided for @rawQualitySamplingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No received batches are available for sampling.'**
  String get rawQualitySamplingEmpty;

  /// No description provided for @rawQualityAnalysisEmpty.
  ///
  /// In en, this message translates to:
  /// **'No samples are available for analysis.'**
  String get rawQualityAnalysisEmpty;

  /// No description provided for @rawQualityDecisionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No batches are ready for a quality decision.'**
  String get rawQualityDecisionEmpty;

  /// No description provided for @rawQualitySampleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} samples taken'**
  String rawQualitySampleCount(int count);

  /// No description provided for @rawQualityTakeAnotherSample.
  ///
  /// In en, this message translates to:
  /// **'Take sample'**
  String get rawQualityTakeAnotherSample;

  /// No description provided for @rawQualityEditAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Edit analysis'**
  String get rawQualityEditAnalysis;

  /// No description provided for @rawAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete sample analysis'**
  String get rawAnalysisTitle;

  /// No description provided for @rawAnalysisSampleNumber.
  ///
  /// In en, this message translates to:
  /// **'Sample {number}'**
  String rawAnalysisSampleNumber(String number);

  /// No description provided for @rawAnalysisChemical.
  ///
  /// In en, this message translates to:
  /// **'Chemical analyses'**
  String get rawAnalysisChemical;

  /// No description provided for @rawAnalysisPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical analyses'**
  String get rawAnalysisPhysical;

  /// No description provided for @rawAnalysisValue.
  ///
  /// In en, this message translates to:
  /// **'Measured value'**
  String get rawAnalysisValue;

  /// No description provided for @rawAnalysisSop.
  ///
  /// In en, this message translates to:
  /// **'SOP'**
  String get rawAnalysisSop;

  /// No description provided for @rawAnalysisSelectSop.
  ///
  /// In en, this message translates to:
  /// **'Select SOP'**
  String get rawAnalysisSelectSop;

  /// No description provided for @rawAnalysisNormalRange.
  ///
  /// In en, this message translates to:
  /// **'Normal: {min} – {max}'**
  String rawAnalysisNormalRange(String min, String max);

  /// No description provided for @rawAnalysisReference.
  ///
  /// In en, this message translates to:
  /// **'Reference: {value}'**
  String rawAnalysisReference(String value);

  /// No description provided for @rawAnalysisRejectReference.
  ///
  /// In en, this message translates to:
  /// **'Reject when: {value}'**
  String rawAnalysisRejectReference(String value);

  /// No description provided for @rawAnalysisRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one analysis result.'**
  String get rawAnalysisRequired;

  /// No description provided for @rawAnalysisInvalidValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid numeric result.'**
  String get rawAnalysisInvalidValue;

  /// No description provided for @rawAnalysisAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one result before saving.'**
  String get rawAnalysisAtLeastOne;

  /// No description provided for @rawAnalysisSopNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'SOP is not configured for this parameter'**
  String get rawAnalysisSopNotConfigured;

  /// No description provided for @rawAnalysisSaveAll.
  ///
  /// In en, this message translates to:
  /// **'Save analyses'**
  String get rawAnalysisSaveAll;

  /// No description provided for @rawAnalysisSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'The sample analyses were saved.'**
  String get rawAnalysisSaveSuccess;

  /// No description provided for @rawAnalysisResultsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} analysis results'**
  String rawAnalysisResultsSummary(int count);

  /// No description provided for @rawQualityDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quality decision'**
  String get rawQualityDecisionTitle;

  /// No description provided for @rawQualityDecisionHint.
  ///
  /// In en, this message translates to:
  /// **'Optional decision notes'**
  String get rawQualityDecisionHint;

  /// No description provided for @rawQualityAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept batch'**
  String get rawQualityAccept;

  /// No description provided for @rawQualityReject.
  ///
  /// In en, this message translates to:
  /// **'Reject batch'**
  String get rawQualityReject;

  /// No description provided for @rawQualityAcceptConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accept this batch and send it to inventory for final weighing?'**
  String get rawQualityAcceptConfirm;

  /// No description provided for @rawQualityRejectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reject this batch? It will not be available for inventory entry.'**
  String get rawQualityRejectConfirm;

  /// No description provided for @rawQualityDecisionSuccess.
  ///
  /// In en, this message translates to:
  /// **'The quality decision was saved.'**
  String get rawQualityDecisionSuccess;

  /// No description provided for @rawInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Approved raw material intake'**
  String get rawInventoryTitle;

  /// No description provided for @rawInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only quality-approved batches appear here. Enter the actual scale weight to close receiving.'**
  String get rawInventorySubtitle;

  /// No description provided for @rawInventoryQueueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} approved batches awaiting final weight'**
  String rawInventoryQueueCount(int count);

  /// No description provided for @rawInventoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No approved batches are waiting for inventory entry.'**
  String get rawInventoryEmpty;

  /// No description provided for @rawInventoryEnterStock.
  ///
  /// In en, this message translates to:
  /// **'Enter into inventory'**
  String get rawInventoryEnterStock;

  /// No description provided for @rawInventoryActualWeight.
  ///
  /// In en, this message translates to:
  /// **'Actual scale weight'**
  String get rawInventoryActualWeight;

  /// No description provided for @rawInventoryWeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an actual weight greater than zero.'**
  String get rawInventoryWeightRequired;

  /// No description provided for @rawInventoryVariance.
  ///
  /// In en, this message translates to:
  /// **'Difference from supplier: {value}'**
  String rawInventoryVariance(String value);

  /// No description provided for @rawInventoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm actual weight and add this batch to inventory?'**
  String get rawInventoryConfirm;

  /// No description provided for @rawInventorySuccess.
  ///
  /// In en, this message translates to:
  /// **'The batch was closed and added to inventory using the actual scale weight.'**
  String get rawInventorySuccess;

  /// No description provided for @rawInventoryCurrentTab.
  ///
  /// In en, this message translates to:
  /// **'Current stock'**
  String get rawInventoryCurrentTab;

  /// No description provided for @rawInventoryReceivingTab.
  ///
  /// In en, this message translates to:
  /// **'Raw receiving'**
  String get rawInventoryReceivingTab;

  /// No description provided for @rawInventoryFinishedProductTab.
  ///
  /// In en, this message translates to:
  /// **'Finished product'**
  String get rawInventoryFinishedProductTab;

  /// No description provided for @rawInventoryCurrentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} raw material stock records'**
  String rawInventoryCurrentCount(int count);

  /// No description provided for @rawInventoryProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} finished product stock records'**
  String rawInventoryProductCount(int count);

  /// No description provided for @rawInventoryCurrentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No raw material stock is available.'**
  String get rawInventoryCurrentEmpty;

  /// No description provided for @rawInventoryItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String rawInventoryItemsCount(int count);

  /// No description provided for @rawInventoryReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved: {value}'**
  String rawInventoryReserved(String value);

  /// No description provided for @rawInventoryScaleImage.
  ///
  /// In en, this message translates to:
  /// **'Scale image (required)'**
  String get rawInventoryScaleImage;

  /// No description provided for @rawInventoryScaleImageHint.
  ///
  /// In en, this message translates to:
  /// **'Add a clear image of the measured weight'**
  String get rawInventoryScaleImageHint;

  /// No description provided for @rawInventoryImageRequired.
  ///
  /// In en, this message translates to:
  /// **'A scale image is required before inventory entry.'**
  String get rawInventoryImageRequired;

  /// No description provided for @rawInventoryTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get rawInventoryTakePhoto;

  /// No description provided for @rawInventoryChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get rawInventoryChoosePhoto;

  /// No description provided for @rawInventoryAddProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Add finished product stock'**
  String get rawInventoryAddProductTitle;

  /// No description provided for @rawInventoryProduct.
  ///
  /// In en, this message translates to:
  /// **'Finished product'**
  String get rawInventoryProduct;

  /// No description provided for @rawInventoryProductQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity to add'**
  String get rawInventoryProductQuantity;

  /// No description provided for @rawInventoryAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add to stock'**
  String get rawInventoryAddProduct;

  /// No description provided for @rawInventoryProductRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a product and warehouse, then enter a quantity greater than zero.'**
  String get rawInventoryProductRequired;

  /// No description provided for @rawInventoryAddProductConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm adding this finished product quantity to the selected warehouse?'**
  String get rawInventoryAddProductConfirm;

  /// No description provided for @rawInventoryProductSuccess.
  ///
  /// In en, this message translates to:
  /// **'Finished product stock was added.'**
  String get rawInventoryProductSuccess;

  /// No description provided for @rawInventoryProductEmpty.
  ///
  /// In en, this message translates to:
  /// **'No finished product stock is currently recorded.'**
  String get rawInventoryProductEmpty;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @entryTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw material entry'**
  String get entryTitle;

  /// No description provided for @entrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register received raw materials with API-backed parameter data.'**
  String get entrySubtitle;

  /// No description provided for @entryForm.
  ///
  /// In en, this message translates to:
  /// **'Entry details'**
  String get entryForm;

  /// No description provided for @entryRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'Raw material'**
  String get entryRawMaterial;

  /// No description provided for @entryRawMaterialHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a raw material'**
  String get entryRawMaterialHint;

  /// No description provided for @rawMaterialHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a raw material'**
  String get rawMaterialHint;

  /// No description provided for @entryPurchaseOrderDetail.
  ///
  /// In en, this message translates to:
  /// **'Purchase order detail'**
  String get entryPurchaseOrderDetail;

  /// No description provided for @entryPurchaseOrderDetailHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a purchase order line'**
  String get entryPurchaseOrderDetailHint;

  /// No description provided for @entryWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get entryWarehouse;

  /// No description provided for @entryWarehouseHint.
  ///
  /// In en, this message translates to:
  /// **'Choose receiving warehouse'**
  String get entryWarehouseHint;

  /// No description provided for @entryDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get entryDriver;

  /// No description provided for @entryDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Choose or type driver name'**
  String get entryDriverHint;

  /// No description provided for @entryVehicleNo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle no.'**
  String get entryVehicleNo;

  /// No description provided for @entryVehicleNoHint.
  ///
  /// In en, this message translates to:
  /// **'Truck plate'**
  String get entryVehicleNoHint;

  /// No description provided for @entryQuantity.
  ///
  /// In en, this message translates to:
  /// **'Supplier quantity'**
  String get entryQuantity;

  /// No description provided for @entryQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get entryQuantityHint;

  /// No description provided for @entryLotNo.
  ///
  /// In en, this message translates to:
  /// **'Lot no.'**
  String get entryLotNo;

  /// No description provided for @entryLotNoHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get entryLotNoHint;

  /// No description provided for @entryExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get entryExpiryDate;

  /// No description provided for @entryExpiryDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get entryExpiryDateHint;

  /// No description provided for @entrySubmit.
  ///
  /// In en, this message translates to:
  /// **'Create entry'**
  String get entrySubmit;

  /// No description provided for @entryRefreshLookups.
  ///
  /// In en, this message translates to:
  /// **'Refresh lookup data'**
  String get entryRefreshLookups;

  /// No description provided for @entryRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Choose the purchase line, raw material, warehouse, and supplier weight.'**
  String get entryRequiredFields;

  /// No description provided for @entryInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date must use YYYY-MM-DD.'**
  String get entryInvalidDate;

  /// No description provided for @entryAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get entryAllStatuses;

  /// No description provided for @entryPendingFilter.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get entryPendingFilter;

  /// No description provided for @entryApprovedFilter.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get entryApprovedFilter;

  /// No description provided for @entryRejectedFilter.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get entryRejectedFilter;

  /// No description provided for @entryLast24Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 24 h'**
  String get entryLast24Hours;

  /// No description provided for @entryYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get entryYesterday;

  /// No description provided for @entryCustomDate.
  ///
  /// In en, this message translates to:
  /// **'Custom Date'**
  String get entryCustomDate;

  /// No description provided for @entryIntake.
  ///
  /// In en, this message translates to:
  /// **'In-Take'**
  String get entryIntake;

  /// No description provided for @entryProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get entryProduction;

  /// No description provided for @entryQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get entryQuality;

  /// No description provided for @entrySupplierWeight.
  ///
  /// In en, this message translates to:
  /// **'Supplier Weight'**
  String get entrySupplierWeight;

  /// No description provided for @entryIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get entryIdLabel;

  /// No description provided for @entryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get entryDateLabel;

  /// No description provided for @entryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No received materials'**
  String get entryEmptyTitle;

  /// No description provided for @entryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No entries match the selected status yet.'**
  String get entryEmptyMessage;

  /// No description provided for @entryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load entries'**
  String get entryErrorTitle;

  /// No description provided for @entryRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get entryRetry;

  /// No description provided for @entrySubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Raw material entry created.'**
  String get entrySubmitSuccess;

  /// No description provided for @entryTotalEntries.
  ///
  /// In en, this message translates to:
  /// **'Total entries'**
  String get entryTotalEntries;

  /// No description provided for @entryWaitingQuality.
  ///
  /// In en, this message translates to:
  /// **'In quality'**
  String get entryWaitingQuality;

  /// No description provided for @entryStocked.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get entryStocked;

  /// No description provided for @entryRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get entryRejected;

  /// No description provided for @entrySupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get entrySupplier;

  /// No description provided for @entryNoSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get entryNoSupplier;

  /// No description provided for @entryNoWarehouse.
  ///
  /// In en, this message translates to:
  /// **'No warehouse'**
  String get entryNoWarehouse;

  /// No description provided for @entryAcceptedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get entryAcceptedQuantity;

  /// No description provided for @entryAvailableQuantity.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get entryAvailableQuantity;

  /// No description provided for @entryMeasuredQuantity.
  ///
  /// In en, this message translates to:
  /// **'Measured'**
  String get entryMeasuredQuantity;

  /// No description provided for @entrySampled.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get entrySampled;

  /// No description provided for @entryLabDone.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get entryLabDone;

  /// No description provided for @entryQcDone.
  ///
  /// In en, this message translates to:
  /// **'QC'**
  String get entryQcDone;

  /// No description provided for @entryStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get entryStock;

  /// No description provided for @entryMetaSeparator.
  ///
  /// In en, this message translates to:
  /// **': '**
  String get entryMetaSeparator;

  /// No description provided for @entryIdPrefix.
  ///
  /// In en, this message translates to:
  /// **'#{code}'**
  String entryIdPrefix(String code);

  /// No description provided for @entryDateFormat.
  ///
  /// In en, this message translates to:
  /// **'{label}{separator}{date}'**
  String entryDateFormat(String label, String separator, String date);

  /// No description provided for @entryIdFormat.
  ///
  /// In en, this message translates to:
  /// **'{label}{separator}#{code}'**
  String entryIdFormat(String label, String separator, String code);

  /// No description provided for @entryQuantityValue.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit}'**
  String entryQuantityValue(String value, String unit);

  /// No description provided for @cardStepperArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get cardStepperArrived;

  /// No description provided for @cardStepperSampled.
  ///
  /// In en, this message translates to:
  /// **'Sampled'**
  String get cardStepperSampled;

  /// No description provided for @cardStepperLab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get cardStepperLab;

  /// No description provided for @cardStepperQc.
  ///
  /// In en, this message translates to:
  /// **'QC'**
  String get cardStepperQc;

  /// No description provided for @cardStepperDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get cardStepperDecision;

  /// No description provided for @cardStepperRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get cardStepperRejected;

  /// No description provided for @cardStepperApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get cardStepperApproved;

  /// No description provided for @cardStepperPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get cardStepperPending;

  /// No description provided for @cardStepperProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get cardStepperProcessing;

  /// No description provided for @cardStepperBy.
  ///
  /// In en, this message translates to:
  /// **'By: {name}'**
  String cardStepperBy(String name);

  /// No description provided for @cardStepperDetailArrived.
  ///
  /// In en, this message translates to:
  /// **'By: {driver}'**
  String cardStepperDetailArrived(String driver);

  /// No description provided for @inventoryLastLoaded.
  ///
  /// In en, this message translates to:
  /// **'Last loaded'**
  String get inventoryLastLoaded;

  /// No description provided for @inventoryDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get inventoryDownloadPdf;

  /// No description provided for @inventoryTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get inventoryTotal;

  /// No description provided for @inventoryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get inventoryAvailable;

  /// No description provided for @inventoryReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get inventoryReserved;

  /// No description provided for @inventoryPdfItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get inventoryPdfItem;

  /// No description provided for @inventoryPdfWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get inventoryPdfWarehouse;

  /// No description provided for @inventoryPdfTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get inventoryPdfTotal;

  /// No description provided for @inventoryPdfAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get inventoryPdfAvailable;

  /// No description provided for @inventoryPdfReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get inventoryPdfReserved;

  /// No description provided for @inventoryPdfUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get inventoryPdfUnit;

  /// No description provided for @inventoryPdfLastLoaded.
  ///
  /// In en, this message translates to:
  /// **'Last loaded'**
  String get inventoryPdfLastLoaded;

  /// No description provided for @inventoryPdfItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get inventoryPdfItems;

  /// No description provided for @separatorDot.
  ///
  /// In en, this message translates to:
  /// **' • '**
  String get separatorDot;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logging out'**
  String get logoutTitle;

  /// No description provided for @inventoryTruncatedWarning.
  ///
  /// In en, this message translates to:
  /// **'Showing first {count} items due to maximum limit'**
  String inventoryTruncatedWarning(Object count);

  /// No description provided for @inventoryPdfTruncatedNote.
  ///
  /// In en, this message translates to:
  /// **'Note: report may be incomplete (limited to {count} items)'**
  String inventoryPdfTruncatedNote(Object count);

  /// No description provided for @prodQualityResolvingProduct.
  ///
  /// In en, this message translates to:
  /// **'Resolving product...'**
  String get prodQualityResolvingProduct;

  /// No description provided for @prodQualityNoParametersForProduct.
  ///
  /// In en, this message translates to:
  /// **'No analysis parameters match this sample\'s product. Cannot submit result.'**
  String get prodQualityNoParametersForProduct;

  /// No description provided for @inventoryPdfExportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to export PDF. Please try again.'**
  String get inventoryPdfExportError;

  /// No description provided for @commercialHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage purchases, sales, and raw material entry.'**
  String get commercialHubSubtitle;

  /// No description provided for @rawMaterialEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw material entry'**
  String get rawMaterialEntryTitle;

  /// No description provided for @rawMaterialEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register received raw materials.'**
  String get rawMaterialEntrySubtitle;

  /// No description provided for @purchaseOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get purchaseOrdersTitle;

  /// No description provided for @purchaseOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and manage purchase orders.'**
  String get purchaseOrdersSubtitle;

  /// No description provided for @salesOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales orders'**
  String get salesOrdersTitle;

  /// No description provided for @salesOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and manage sales orders.'**
  String get salesOrdersSubtitle;

  /// No description provided for @purchaseOrderCreate.
  ///
  /// In en, this message translates to:
  /// **'Create purchase order'**
  String get purchaseOrderCreate;

  /// No description provided for @purchaseOrderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit purchase order'**
  String get purchaseOrderEdit;

  /// No description provided for @purchaseOrderSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseOrderSupplier;

  /// No description provided for @purchaseOrderSupplierHint.
  ///
  /// In en, this message translates to:
  /// **'Search by supplier name'**
  String get purchaseOrderSupplierHint;

  /// No description provided for @purchaseOrderExpectedDate.
  ///
  /// In en, this message translates to:
  /// **'Expected date'**
  String get purchaseOrderExpectedDate;

  /// No description provided for @purchaseOrderExpectedDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get purchaseOrderExpectedDateHint;

  /// No description provided for @purchaseOrderNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get purchaseOrderNotes;

  /// No description provided for @purchaseOrderNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional notes'**
  String get purchaseOrderNotesHint;

  /// No description provided for @purchaseOrderSave.
  ///
  /// In en, this message translates to:
  /// **'Save order'**
  String get purchaseOrderSave;

  /// No description provided for @purchaseOrderDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this purchase order?'**
  String get purchaseOrderDeleteConfirm;

  /// No description provided for @purchaseOrderNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No purchase orders.'**
  String get purchaseOrderNoOrders;

  /// No description provided for @purchaseOrderDetailCreate.
  ///
  /// In en, this message translates to:
  /// **'Add line item'**
  String get purchaseOrderDetailCreate;

  /// No description provided for @purchaseOrderDetailEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit line item'**
  String get purchaseOrderDetailEdit;

  /// No description provided for @purchaseOrderDetailRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'Raw material'**
  String get purchaseOrderDetailRawMaterial;

  /// No description provided for @purchaseOrderDetailRawMaterialHint.
  ///
  /// In en, this message translates to:
  /// **'Search raw material'**
  String get purchaseOrderDetailRawMaterialHint;

  /// No description provided for @purchaseOrderDetailQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get purchaseOrderDetailQuantity;

  /// No description provided for @purchaseOrderDetailQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get purchaseOrderDetailQuantityHint;

  /// No description provided for @purchaseOrderDetailUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get purchaseOrderDetailUnit;

  /// No description provided for @purchaseOrderDetailUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Select unit'**
  String get purchaseOrderDetailUnitHint;

  /// No description provided for @purchaseOrderDetailPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get purchaseOrderDetailPriceUnit;

  /// No description provided for @purchaseOrderDetailPriceUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Enter unit price'**
  String get purchaseOrderDetailPriceUnitHint;

  /// No description provided for @purchaseOrderDetailDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this line item?'**
  String get purchaseOrderDetailDeleteConfirm;

  /// No description provided for @purchaseOrderDetailNoItems.
  ///
  /// In en, this message translates to:
  /// **'No line items.'**
  String get purchaseOrderDetailNoItems;

  /// No description provided for @purchaseOrderReceivedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get purchaseOrderReceivedQuantity;

  /// No description provided for @purchaseOrderAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get purchaseOrderAvailable;

  /// No description provided for @salesOrderCreate.
  ///
  /// In en, this message translates to:
  /// **'Create sales order'**
  String get salesOrderCreate;

  /// No description provided for @salesOrderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit sales order'**
  String get salesOrderEdit;

  /// No description provided for @salesOrderCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get salesOrderCustomer;

  /// No description provided for @salesOrderCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'Search by customer name'**
  String get salesOrderCustomerHint;

  /// No description provided for @salesOrderWarehouseSource.
  ///
  /// In en, this message translates to:
  /// **'Source warehouse'**
  String get salesOrderWarehouseSource;

  /// No description provided for @salesOrderWarehouseSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Select warehouse'**
  String get salesOrderWarehouseSourceHint;

  /// No description provided for @salesOrderDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery date'**
  String get salesOrderDeliveryDate;

  /// No description provided for @salesOrderDeliveryDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get salesOrderDeliveryDateHint;

  /// No description provided for @salesOrderOrderNo.
  ///
  /// In en, this message translates to:
  /// **'Order no.'**
  String get salesOrderOrderNo;

  /// No description provided for @salesOrderOrderNoHint.
  ///
  /// In en, this message translates to:
  /// **'Enter order number'**
  String get salesOrderOrderNoHint;

  /// No description provided for @salesOrderNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get salesOrderNotes;

  /// No description provided for @salesOrderNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional notes'**
  String get salesOrderNotesHint;

  /// No description provided for @salesOrderTotalOrdered.
  ///
  /// In en, this message translates to:
  /// **'Total ordered'**
  String get salesOrderTotalOrdered;

  /// No description provided for @salesOrderTotalLoaded.
  ///
  /// In en, this message translates to:
  /// **'Total loaded'**
  String get salesOrderTotalLoaded;

  /// No description provided for @salesOrderSave.
  ///
  /// In en, this message translates to:
  /// **'Save order'**
  String get salesOrderSave;

  /// No description provided for @salesOrderDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this sales order?'**
  String get salesOrderDeleteConfirm;

  /// No description provided for @salesOrderNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No sales orders.'**
  String get salesOrderNoOrders;

  /// No description provided for @salesOrderDetailCreate.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get salesOrderDetailCreate;

  /// No description provided for @salesOrderDetailEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get salesOrderDetailEdit;

  /// No description provided for @salesOrderDetailProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get salesOrderDetailProduct;

  /// No description provided for @salesOrderDetailProductHint.
  ///
  /// In en, this message translates to:
  /// **'Search product'**
  String get salesOrderDetailProductHint;

  /// No description provided for @salesOrderDetailQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get salesOrderDetailQuantity;

  /// No description provided for @salesOrderDetailQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get salesOrderDetailQuantityHint;

  /// No description provided for @salesOrderDetailPriceUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get salesOrderDetailPriceUnit;

  /// No description provided for @salesOrderDetailPriceUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Enter unit price'**
  String get salesOrderDetailPriceUnitHint;

  /// No description provided for @salesOrderDetailDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this line item?'**
  String get salesOrderDetailDeleteConfirm;

  /// No description provided for @salesOrderDetailNoItems.
  ///
  /// In en, this message translates to:
  /// **'No line items.'**
  String get salesOrderDetailNoItems;

  /// No description provided for @salesOrderLoadedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get salesOrderLoadedQuantity;

  /// No description provided for @salesOrderStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get salesOrderStatusTitle;

  /// No description provided for @salesOrderStatusCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get salesOrderStatusCurrent;

  /// No description provided for @salesOrderStatusUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update status'**
  String get salesOrderStatusUpdate;

  /// No description provided for @salesOrderStatusConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change status to {status}?'**
  String salesOrderStatusConfirm(String status);

  /// No description provided for @salesOrderStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Status updated.'**
  String get salesOrderStatusSuccess;

  /// No description provided for @orderStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get orderStatusDraft;

  /// No description provided for @orderStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get orderStatusConfirmed;

  /// No description provided for @orderStatusLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get orderStatusLoading;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get orderStatusPartial;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get orderStatusPlanned;

  /// No description provided for @orderStatusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get orderStatusReserved;

  /// No description provided for @orderStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get orderStatusInProgress;

  /// No description provided for @productionOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Production orders'**
  String get productionOrdersTitle;

  /// No description provided for @productionOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage production orders.'**
  String get productionOrdersSubtitle;

  /// No description provided for @productionMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Production materials'**
  String get productionMaterialsTitle;

  /// No description provided for @productionCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Current production'**
  String get productionCurrentTitle;

  /// No description provided for @productionStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Status & actions'**
  String get productionStatusTitle;

  /// No description provided for @productionCreateOrder.
  ///
  /// In en, this message translates to:
  /// **'Create order'**
  String get productionCreateOrder;

  /// No description provided for @productionEditOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get productionEditOrder;

  /// No description provided for @productionProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productionProductName;

  /// No description provided for @productionProductNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter product name'**
  String get productionProductNameHint;

  /// No description provided for @productionFormula.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get productionFormula;

  /// No description provided for @productionFormulaHint.
  ///
  /// In en, this message translates to:
  /// **'Search formula'**
  String get productionFormulaHint;

  /// No description provided for @productionTotalTons.
  ///
  /// In en, this message translates to:
  /// **'Total tons'**
  String get productionTotalTons;

  /// No description provided for @productionTotalTonsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter total tons'**
  String get productionTotalTonsHint;

  /// No description provided for @productionScheduledStart.
  ///
  /// In en, this message translates to:
  /// **'Scheduled start'**
  String get productionScheduledStart;

  /// No description provided for @productionScheduledStartHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get productionScheduledStartHint;

  /// No description provided for @productionWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Finished goods warehouse'**
  String get productionWarehouse;

  /// No description provided for @productionWarehouseHint.
  ///
  /// In en, this message translates to:
  /// **'Select warehouse'**
  String get productionWarehouseHint;

  /// No description provided for @productionOrderNo.
  ///
  /// In en, this message translates to:
  /// **'Order no.'**
  String get productionOrderNo;

  /// No description provided for @productionOrderDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this production order?'**
  String get productionOrderDeleteConfirm;

  /// No description provided for @productionNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No production orders.'**
  String get productionNoOrders;

  /// No description provided for @productionMaterialCreate.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get productionMaterialCreate;

  /// No description provided for @productionMaterialEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit material'**
  String get productionMaterialEdit;

  /// No description provided for @productionMaterialRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'Raw material'**
  String get productionMaterialRawMaterial;

  /// No description provided for @productionMaterialRawMaterialHint.
  ///
  /// In en, this message translates to:
  /// **'Search received raw material'**
  String get productionMaterialRawMaterialHint;

  /// No description provided for @productionMaterialQuantityTons.
  ///
  /// In en, this message translates to:
  /// **'Quantity (tons)'**
  String get productionMaterialQuantityTons;

  /// No description provided for @productionMaterialQuantityTonsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter tons'**
  String get productionMaterialQuantityTonsHint;

  /// No description provided for @productionMaterialDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this material?'**
  String get productionMaterialDeleteConfirm;

  /// No description provided for @productionNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials for this order.'**
  String get productionNoMaterials;

  /// No description provided for @productionStatusCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get productionStatusCurrent;

  /// No description provided for @productionStatusUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update status'**
  String get productionStatusUpdate;

  /// No description provided for @productionStatusConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change status to {status}?'**
  String productionStatusConfirm(String status);

  /// No description provided for @productionStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Status updated.'**
  String get productionStatusSuccess;

  /// No description provided for @productionReserveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm material reservation?'**
  String get productionReserveConfirm;

  /// No description provided for @productionReserveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Materials reserved.'**
  String get productionReserveSuccess;

  /// No description provided for @productionCurrentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active production orders.'**
  String get productionCurrentEmpty;

  /// No description provided for @prodStatusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get prodStatusPlanned;

  /// No description provided for @prodStatusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get prodStatusReserved;

  /// No description provided for @prodStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get prodStatusInProgress;

  /// No description provided for @prodStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get prodStatusCompleted;

  /// No description provided for @prodStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get prodStatusCancelled;

  /// No description provided for @inventoryRawWarehouseTab.
  ///
  /// In en, this message translates to:
  /// **'Raw warehouse'**
  String get inventoryRawWarehouseTab;

  /// No description provided for @inventoryProductWarehouseTab.
  ///
  /// In en, this message translates to:
  /// **'Product warehouse'**
  String get inventoryProductWarehouseTab;

  /// No description provided for @rawInventoryManualMovementTab.
  ///
  /// In en, this message translates to:
  /// **'Manual movement'**
  String get rawInventoryManualMovementTab;

  /// No description provided for @productInventoryStockTab.
  ///
  /// In en, this message translates to:
  /// **'Product stock'**
  String get productInventoryStockTab;

  /// No description provided for @productInventoryReceiveTab.
  ///
  /// In en, this message translates to:
  /// **'Receive from production'**
  String get productInventoryReceiveTab;

  /// No description provided for @productInventoryManualMovementTab.
  ///
  /// In en, this message translates to:
  /// **'Manual movement'**
  String get productInventoryManualMovementTab;

  /// No description provided for @inventoryMovementHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock movement history'**
  String get inventoryMovementHistoryTitle;

  /// No description provided for @inventoryMovementManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual stock movement'**
  String get inventoryMovementManualTitle;

  /// No description provided for @inventoryMovementIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get inventoryMovementIn;

  /// No description provided for @inventoryMovementOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get inventoryMovementOut;

  /// No description provided for @inventoryMovementType.
  ///
  /// In en, this message translates to:
  /// **'Movement type'**
  String get inventoryMovementType;

  /// No description provided for @inventoryMovementQuantity.
  ///
  /// In en, this message translates to:
  /// **'Movement quantity'**
  String get inventoryMovementQuantity;

  /// No description provided for @inventoryMovementConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm this manual stock movement?'**
  String get inventoryMovementConfirm;

  /// No description provided for @inventoryMovementSuccess.
  ///
  /// In en, this message translates to:
  /// **'Stock movement was saved.'**
  String get inventoryMovementSuccess;

  /// No description provided for @inventoryMovementSelectStock.
  ///
  /// In en, this message translates to:
  /// **'Select a stock item first.'**
  String get inventoryMovementSelectStock;

  /// No description provided for @inventoryMovementRequired.
  ///
  /// In en, this message translates to:
  /// **'Select an item, choose movement type, and enter a quantity greater than zero.'**
  String get inventoryMovementRequired;

  /// No description provided for @inventoryMovementEmpty.
  ///
  /// In en, this message translates to:
  /// **'No movements recorded for this item.'**
  String get inventoryMovementEmpty;

  /// No description provided for @inventoryMovementUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get inventoryMovementUser;

  /// No description provided for @inventoryMovementTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get inventoryMovementTime;

  /// No description provided for @inventoryMovementReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get inventoryMovementReference;

  /// No description provided for @inventoryMovementManualReference.
  ///
  /// In en, this message translates to:
  /// **'Manual movement'**
  String get inventoryMovementManualReference;

  /// No description provided for @inventoryMovementLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more movements'**
  String get inventoryMovementLoadMore;

  /// No description provided for @productReceiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No accepted production quality decisions are waiting for warehouse receipt.'**
  String get productReceiveEmpty;

  /// No description provided for @productReceiveAction.
  ///
  /// In en, this message translates to:
  /// **'Receive into stock'**
  String get productReceiveAction;

  /// No description provided for @productReceiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Receive {quantity} into finished-goods stock?'**
  String productReceiveConfirm(String quantity);

  /// No description provided for @productReceiveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Finished goods were received into stock.'**
  String get productReceiveSuccess;

  /// No description provided for @productReceiveRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining to receive: {quantity}'**
  String productReceiveRemaining(String quantity);

  /// No description provided for @productReceiveWarehouseMissing.
  ///
  /// In en, this message translates to:
  /// **'Select a finished-goods warehouse before receiving.'**
  String get productReceiveWarehouseMissing;

  /// No description provided for @productReceiveAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'This production order has no remaining quantity to receive.'**
  String get productReceiveAlreadyDone;

  /// No description provided for @productReceiveDetailLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading production receive details...'**
  String get productReceiveDetailLoading;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get commonFilter;

  /// No description provided for @commonAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get commonAllStatuses;

  /// No description provided for @commonCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred.'**
  String get commonError;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results.'**
  String get commonNoResults;

  /// No description provided for @commonFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get commonFieldRequired;

  /// No description provided for @orderSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by order number or name...'**
  String get orderSearchHint;

  /// No description provided for @orderStatusFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get orderStatusFilter;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
