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

  /// No description provided for @productionCheckAvailability.
  ///
  /// In en, this message translates to:
  /// **'Check availability'**
  String get productionCheckAvailability;

  /// No description provided for @productionAvailabilityEnough.
  ///
  /// In en, this message translates to:
  /// **'The shared stock covers the remaining requirement.'**
  String get productionAvailabilityEnough;

  /// No description provided for @productionAvailabilityShort.
  ///
  /// In en, this message translates to:
  /// **'Shared stock is below the remaining requirement.'**
  String get productionAvailabilityShort;

  /// No description provided for @productionAvailabilityRequired.
  ///
  /// In en, this message translates to:
  /// **'Remaining requirement: {quantity}'**
  String productionAvailabilityRequired(String quantity);

  /// No description provided for @productionAvailabilityWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Available from warehouses and rework: {quantity}'**
  String productionAvailabilityWarehouse(String quantity);

  /// No description provided for @productionAvailabilitySilo.
  ///
  /// In en, this message translates to:
  /// **'Available in this line\'s silos: {quantity}'**
  String productionAvailabilitySilo(String quantity);

  /// No description provided for @productionAvailabilityAdvisory.
  ///
  /// In en, this message translates to:
  /// **'This check does not hold stock. Actual consumption is recorded from the selected silo.'**
  String get productionAvailabilityAdvisory;

  /// No description provided for @prodReworkStock.
  ///
  /// In en, this message translates to:
  /// **'Rework stock'**
  String get prodReworkStock;

  /// No description provided for @prodReworkHint.
  ///
  /// In en, this message translates to:
  /// **'Quality dispositions ready for rework'**
  String get prodReworkHint;

  /// No description provided for @prodReturnedStock.
  ///
  /// In en, this message translates to:
  /// **'Customer returns'**
  String get prodReturnedStock;

  /// No description provided for @prodReturnedHint.
  ///
  /// In en, this message translates to:
  /// **'Returned lots recorded in quarantine'**
  String get prodReturnedHint;

  /// No description provided for @productionSiloStandaloneLoad.
  ///
  /// In en, this message translates to:
  /// **'Load silo'**
  String get productionSiloStandaloneLoad;

  /// No description provided for @productionSiloLoadSaved.
  ///
  /// In en, this message translates to:
  /// **'The silo load was recorded.'**
  String get productionSiloLoadSaved;

  /// No description provided for @productionSiloLoadUncertain.
  ///
  /// In en, this message translates to:
  /// **'The load may have been recorded. Retry the same submission to check its outcome.'**
  String get productionSiloLoadUncertain;

  /// No description provided for @productionSiloFifoConsumption.
  ///
  /// In en, this message translates to:
  /// **'The selected silo is consumed oldest eligible layer first.'**
  String get productionSiloFifoConsumption;

  /// No description provided for @externalPurchasePost.
  ///
  /// In en, this message translates to:
  /// **'Post external purchase invoice'**
  String get externalPurchasePost;

  /// No description provided for @externalDebitAccount.
  ///
  /// In en, this message translates to:
  /// **'Debit account'**
  String get externalDebitAccount;

  /// No description provided for @externalOperatingExpense.
  ///
  /// In en, this message translates to:
  /// **'Operating expenses'**
  String get externalOperatingExpense;

  /// No description provided for @externalRawMaterialAccount.
  ///
  /// In en, this message translates to:
  /// **'Raw material inventory'**
  String get externalRawMaterialAccount;

  /// No description provided for @externalFinishedGoodsAccount.
  ///
  /// In en, this message translates to:
  /// **'Finished goods inventory'**
  String get externalFinishedGoodsAccount;

  /// No description provided for @externalCostOfSalesAccount.
  ///
  /// In en, this message translates to:
  /// **'Cost of sales'**
  String get externalCostOfSalesAccount;

  /// No description provided for @externalPurchasePostNote.
  ///
  /// In en, this message translates to:
  /// **'Posting records the chosen debit account and the supplier payable. Stock quantities stay as recorded.'**
  String get externalPurchasePostNote;

  /// No description provided for @pendingPurchaseReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts awaiting supplier invoices'**
  String get pendingPurchaseReceipts;

  /// No description provided for @noPendingPurchaseReceipts.
  ///
  /// In en, this message translates to:
  /// **'No released receipts are awaiting a supplier invoice.'**
  String get noPendingPurchaseReceipts;

  /// No description provided for @confirmPurchaseReceiptInvoice.
  ///
  /// In en, this message translates to:
  /// **'Confirm supplier invoice'**
  String get confirmPurchaseReceiptInvoice;

  /// No description provided for @confirmPurchaseReceiptInvoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'The supplier invoice will be posted using the verified scale quantity and the price and tax entered here.'**
  String get confirmPurchaseReceiptInvoiceMessage;

  /// No description provided for @sourceInvoiceReference.
  ///
  /// In en, this message translates to:
  /// **'Source invoice number'**
  String get sourceInvoiceReference;

  /// No description provided for @receiptInvoiceUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Price per purchase unit'**
  String get receiptInvoiceUnitPrice;

  /// No description provided for @externalSalesInvoice.
  ///
  /// In en, this message translates to:
  /// **'Record external sales invoice'**
  String get externalSalesInvoice;

  /// No description provided for @externalPurchaseInvoice.
  ///
  /// In en, this message translates to:
  /// **'Record external purchase invoice'**
  String get externalPurchaseInvoice;

  /// No description provided for @externalInvoiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Invoice description'**
  String get externalInvoiceDescription;

  /// No description provided for @externalInvoiceSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal after discounts (EGP)'**
  String get externalInvoiceSubtotal;

  /// No description provided for @externalInvoiceTax.
  ///
  /// In en, this message translates to:
  /// **'Tax amount (EGP)'**
  String get externalInvoiceTax;

  /// No description provided for @externalInvoiceSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save invoice draft'**
  String get externalInvoiceSaveDraft;

  /// No description provided for @externalInvoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'External invoice'**
  String get externalInvoiceLabel;

  /// No description provided for @saleInvoiceFinishedSource.
  ///
  /// In en, this message translates to:
  /// **'Finished goods dispatch'**
  String get saleInvoiceFinishedSource;

  /// No description provided for @saleInvoiceBulkSource.
  ///
  /// In en, this message translates to:
  /// **'Bulk raw-material sale'**
  String get saleInvoiceBulkSource;

  /// No description provided for @rawStorageSiloCreate.
  ///
  /// In en, this message translates to:
  /// **'Add a raw-material storage silo'**
  String get rawStorageSiloCreate;

  /// No description provided for @rawStorageSiloPurpose.
  ///
  /// In en, this message translates to:
  /// **'Belongs to a raw-material warehouse. Used for bulk receiving, storage and sale.'**
  String get rawStorageSiloPurpose;

  /// No description provided for @rawStorageSiloWarehouseHint.
  ///
  /// In en, this message translates to:
  /// **'Search by warehouse name'**
  String get rawStorageSiloWarehouseHint;

  /// No description provided for @rawStorageSiloNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, North storage silo'**
  String get rawStorageSiloNameHint;

  /// No description provided for @rawStorageSiloCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity (optional)'**
  String get rawStorageSiloCapacity;

  /// No description provided for @rawStorageSiloCapacityError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive capacity in tons.'**
  String get rawStorageSiloCapacityError;

  /// No description provided for @rawStorageSiloSaved.
  ///
  /// In en, this message translates to:
  /// **'Storage silo added. It can now be selected on bulk receipts.'**
  String get rawStorageSiloSaved;

  /// No description provided for @productionSiloSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Production-line raw-material silos'**
  String get productionSiloSettingsTitle;

  /// No description provided for @productionSiloPurpose.
  ///
  /// In en, this message translates to:
  /// **'Belong to production lines and supply active production orders.'**
  String get productionSiloPurpose;

  /// No description provided for @rawReceivingNoStorageSilos.
  ///
  /// In en, this message translates to:
  /// **'No raw-material silos are registered. Add a silo in Settings and retry.'**
  String get rawReceivingNoStorageSilos;

  /// No description provided for @bulkRawSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk material order'**
  String get bulkRawSaleTitle;

  /// No description provided for @bulkRawSaleSource.
  ///
  /// In en, this message translates to:
  /// **'Customer and stock source'**
  String get bulkRawSaleSource;

  /// No description provided for @bulkRawSaleMaterial.
  ///
  /// In en, this message translates to:
  /// **'Raw material'**
  String get bulkRawSaleMaterial;

  /// No description provided for @bulkRawSaleSilo.
  ///
  /// In en, this message translates to:
  /// **'Source silo'**
  String get bulkRawSaleSilo;

  /// No description provided for @bulkSourceBlocked.
  ///
  /// In en, this message translates to:
  /// **'Dispatch blocked. Check the silo material and available warehouse and silo stock.'**
  String get bulkSourceBlocked;

  /// No description provided for @bulkRawSaleWarehouseWide.
  ///
  /// In en, this message translates to:
  /// **'Entire warehouse'**
  String get bulkRawSaleWarehouseWide;

  /// No description provided for @bulkRawSaleSilosRetry.
  ///
  /// In en, this message translates to:
  /// **'Reload source silos'**
  String get bulkRawSaleSilosRetry;

  /// No description provided for @bulkRawSaleLoad.
  ///
  /// In en, this message translates to:
  /// **'Requested quantity and transport'**
  String get bulkRawSaleLoad;

  /// No description provided for @bulkRawSaleVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle plate number'**
  String get bulkRawSaleVehicle;

  /// No description provided for @bulkRawSaleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver name'**
  String get bulkRawSaleDriver;

  /// No description provided for @bulkRawSaleReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for sale'**
  String get bulkRawSaleReason;

  /// No description provided for @bulkRawSalePhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach scale photo'**
  String get bulkRawSalePhoto;

  /// No description provided for @bulkRawSaleChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change scale photo'**
  String get bulkRawSaleChangePhoto;

  /// No description provided for @bulkRawSalePhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo of the scale reading.'**
  String get bulkRawSalePhotoRequired;

  /// No description provided for @bulkRawSalePhotoError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this image. Choose a clear JPEG or PNG.'**
  String get bulkRawSalePhotoError;

  /// No description provided for @bulkRawSaleTon.
  ///
  /// In en, this message translates to:
  /// **'ton'**
  String get bulkRawSaleTon;

  /// No description provided for @bulkRawSaleKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get bulkRawSaleKg;

  /// No description provided for @bulkRawSaleQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive weight in whole grams or larger.'**
  String get bulkRawSaleQuantityInvalid;

  /// No description provided for @bulkRawSaleCheckFields.
  ///
  /// In en, this message translates to:
  /// **'Review the required sale details.'**
  String get bulkRawSaleCheckFields;

  /// No description provided for @bulkRawSaleSubmit.
  ///
  /// In en, this message translates to:
  /// **'Review request'**
  String get bulkRawSaleSubmit;

  /// No description provided for @bulkRawSaleReview.
  ///
  /// In en, this message translates to:
  /// **'Review sale request'**
  String get bulkRawSaleReview;

  /// No description provided for @bulkRawSaleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send to the warehouse for arrival, loading, weighing and exit.'**
  String get bulkRawSaleConfirm;

  /// No description provided for @bulkRawSaleConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Send to warehouse'**
  String get bulkRawSaleConfirmButton;

  /// No description provided for @bulkRawSaleUncertain.
  ///
  /// In en, this message translates to:
  /// **'The sale may have been recorded. Retry this same submission to confirm its status before entering a new sale.'**
  String get bulkRawSaleUncertain;

  /// No description provided for @bulkRawSaleRecorded.
  ///
  /// In en, this message translates to:
  /// **'Sale request'**
  String get bulkRawSaleRecorded;

  /// No description provided for @bulkRawSaleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Awaiting vehicle'**
  String get bulkRawSaleCompleted;

  /// No description provided for @bulkRawSaleInvoice.
  ///
  /// In en, this message translates to:
  /// **'Draft sales invoice'**
  String get bulkRawSaleInvoice;

  /// No description provided for @bulkRawSaleInvoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Open the linked invoice to enter prices and post it with the accounting permissions.'**
  String get bulkRawSaleInvoiceHint;

  /// No description provided for @bulkRawSaleOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open invoice'**
  String get bulkRawSaleOpenInvoice;

  /// No description provided for @bulkRawSaleInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'The selected source has insufficient eligible bulk stock for this weight.'**
  String get bulkRawSaleInsufficientStock;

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
  /// **'Sign in to your company.'**
  String get loginSubtitle;

  /// No description provided for @allSections.
  ///
  /// In en, this message translates to:
  /// **'All sections'**
  String get allSections;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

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

  /// No description provided for @productionExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get productionExpired;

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

  /// No description provided for @failureReceivingQualityAcceptanceRequired.
  ///
  /// In en, this message translates to:
  /// **'Quality acceptance is required before storage or weighing.'**
  String get failureReceivingQualityAcceptanceRequired;

  /// No description provided for @failureReceivingStepOutOfOrder.
  ///
  /// In en, this message translates to:
  /// **'Complete the previous receiving step first.'**
  String get failureReceivingStepOutOfOrder;

  /// No description provided for @failureVehicleReleaseBlocked.
  ///
  /// In en, this message translates to:
  /// **'The vehicle cannot leave until quality acceptance, storage, weighing, image evidence, and inventory posting are complete.'**
  String get failureVehicleReleaseBlocked;

  /// No description provided for @failureReceivingLockedAfterVehicleExit.
  ///
  /// In en, this message translates to:
  /// **'This receipt is locked because the vehicle has already left.'**
  String get failureReceivingLockedAfterVehicleExit;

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
  /// **'Dashboard'**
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
  /// **'Vehicle entry / exit'**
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

  /// No description provided for @screenSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search records...'**
  String get screenSearchHint;

  /// No description provided for @screenSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No records match your search.'**
  String get screenSearchNoResults;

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

  /// No description provided for @analysisApproval.
  ///
  /// In en, this message translates to:
  /// **'Sign-off'**
  String get analysisApproval;

  /// No description provided for @sampleSummary.
  ///
  /// In en, this message translates to:
  /// **'Sample details'**
  String get sampleSummary;

  /// No description provided for @batchFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Hold and rework'**
  String get batchFollowUp;

  /// No description provided for @sampleRepeat.
  ///
  /// In en, this message translates to:
  /// **'Take another sample'**
  String get sampleRepeat;

  /// No description provided for @qualityMissingLog.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get qualityMissingLog;

  /// No description provided for @analysisLockNotice.
  ///
  /// In en, this message translates to:
  /// **'After sign-off, the results of this sample are locked.'**
  String get analysisLockNotice;

  /// No description provided for @qProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get qProduction;

  /// No description provided for @qHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get qHeld;

  /// No description provided for @qDifferences.
  ///
  /// In en, this message translates to:
  /// **'Differences'**
  String get qDifferences;

  /// No description provided for @qScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get qScale;

  /// No description provided for @qCount.
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get qCount;

  /// No description provided for @qOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get qOnHold;

  /// No description provided for @qEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cases in this queue'**
  String get qEmpty;

  /// No description provided for @qExpected.
  ///
  /// In en, this message translates to:
  /// **'Planned kg'**
  String get qExpected;

  /// No description provided for @qActual.
  ///
  /// In en, this message translates to:
  /// **'Scale kg'**
  String get qActual;

  /// No description provided for @qDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference in kg'**
  String get qDifference;

  /// No description provided for @qProduced.
  ///
  /// In en, this message translates to:
  /// **'Bags produced'**
  String get qProduced;

  /// No description provided for @qAccepted.
  ///
  /// In en, this message translates to:
  /// **'Bags approved'**
  String get qAccepted;

  /// No description provided for @qCountDiff.
  ///
  /// In en, this message translates to:
  /// **'Difference from approved'**
  String get qCountDiff;

  /// No description provided for @qRecount.
  ///
  /// In en, this message translates to:
  /// **'Verified count'**
  String get qRecount;

  /// No description provided for @qReviewCount.
  ///
  /// In en, this message translates to:
  /// **'Review count'**
  String get qReviewCount;

  /// No description provided for @qStop.
  ///
  /// In en, this message translates to:
  /// **'Stop dispatch'**
  String get qStop;

  /// No description provided for @qStopped.
  ///
  /// In en, this message translates to:
  /// **'Dispatch stopped pending sample'**
  String get qStopped;

  /// No description provided for @qPackingIssue.
  ///
  /// In en, this message translates to:
  /// **'Packing issue, dispatch stopped'**
  String get qPackingIssue;

  /// No description provided for @qWeighSample.
  ///
  /// In en, this message translates to:
  /// **'Record QC sample'**
  String get qWeighSample;

  /// No description provided for @qSampleBags.
  ///
  /// In en, this message translates to:
  /// **'Bags sampled'**
  String get qSampleBags;

  /// No description provided for @qSampleWeight.
  ///
  /// In en, this message translates to:
  /// **'Total sample weight (kg)'**
  String get qSampleWeight;

  /// No description provided for @qSampleHint.
  ///
  /// In en, this message translates to:
  /// **'The average bag weight and tolerance determine whether dispatch is approved or remains blocked.'**
  String get qSampleHint;

  /// No description provided for @qNote.
  ///
  /// In en, this message translates to:
  /// **'Quality notes'**
  String get qNote;

  /// No description provided for @qTolerance.
  ///
  /// In en, this message translates to:
  /// **'Within tolerance'**
  String get qTolerance;

  /// No description provided for @qScaleIssue.
  ///
  /// In en, this message translates to:
  /// **'Sample within range. Check scale and tare. Dispatch approved.'**
  String get qScaleIssue;

  /// No description provided for @qReviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Refresh and check quantities and permissions.'**
  String get qReviewFailed;

  /// No description provided for @qRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get qRequired;

  /// No description provided for @qInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get qInvalid;

  /// No description provided for @lineSamples.
  ///
  /// In en, this message translates to:
  /// **'Line samples'**
  String get lineSamples;

  /// No description provided for @qualityRecords.
  ///
  /// In en, this message translates to:
  /// **'Quality records'**
  String get qualityRecords;

  /// No description provided for @replaceSample.
  ///
  /// In en, this message translates to:
  /// **'Invalidate sample'**
  String get replaceSample;

  /// No description provided for @sampleReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for invalidation'**
  String get sampleReason;

  /// No description provided for @newLineSample.
  ///
  /// In en, this message translates to:
  /// **'Take line sample'**
  String get newLineSample;

  /// No description provided for @sampleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit result'**
  String get sampleEdit;

  /// No description provided for @packingRelease.
  ///
  /// In en, this message translates to:
  /// **'Packing decision'**
  String get packingRelease;

  /// No description provided for @lineAnalysisDone.
  ///
  /// In en, this message translates to:
  /// **'Line analysis complete'**
  String get lineAnalysisDone;

  /// No description provided for @reviewResults.
  ///
  /// In en, this message translates to:
  /// **'Review analyses'**
  String get reviewResults;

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

  /// No description provided for @prodQualityNoBatchesNeedSample.
  ///
  /// In en, this message translates to:
  /// **'No production batches are currently waiting for a sample.'**
  String get prodQualityNoBatchesNeedSample;

  /// No description provided for @prodQualityBatchBags.
  ///
  /// In en, this message translates to:
  /// **'Total bags: {count}'**
  String prodQualityBatchBags(String count);

  /// No description provided for @prodQualityBatchOrder.
  ///
  /// In en, this message translates to:
  /// **'Production order: {order}'**
  String prodQualityBatchOrder(String order);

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

  /// No description provided for @rawWorkflowPostQuality.
  ///
  /// In en, this message translates to:
  /// **'Post quality'**
  String get rawWorkflowPostQuality;

  /// No description provided for @rawWorkflowAwaitingWeight.
  ///
  /// In en, this message translates to:
  /// **'Awaiting scale weight'**
  String get rawWorkflowAwaitingWeight;

  /// No description provided for @rawWorkflowWeightRecorded.
  ///
  /// In en, this message translates to:
  /// **'Scale weight recorded'**
  String get rawWorkflowWeightRecorded;

  /// No description provided for @rawWorkflowInventoryReceipt.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get rawWorkflowInventoryReceipt;

  /// No description provided for @rawWorkflowInventoryReceived.
  ///
  /// In en, this message translates to:
  /// **'Received into inventory'**
  String get rawWorkflowInventoryReceived;

  /// No description provided for @rawWorkflowNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get rawWorkflowNotApplicable;

  /// No description provided for @rawQualityRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rawQualityRejected;

  /// No description provided for @rawQualityCompleted.
  ///
  /// In en, this message translates to:
  /// **'Quality completed'**
  String get rawQualityCompleted;

  /// No description provided for @rawQualityEditDecision.
  ///
  /// In en, this message translates to:
  /// **'Edit quality decision'**
  String get rawQualityEditDecision;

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

  /// No description provided for @rawQualitySampleCountConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Current sample count: {count}'**
  String rawQualitySampleCountConfirmation(int count);

  /// No description provided for @rawQualityTakeAnotherSamplePrompt.
  ///
  /// In en, this message translates to:
  /// **'Would you like to take another sample?'**
  String get rawQualityTakeAnotherSamplePrompt;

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

  /// No description provided for @rawQualityPartialReject.
  ///
  /// In en, this message translates to:
  /// **'Partial reject'**
  String get rawQualityPartialReject;

  /// No description provided for @rawQualityFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Accept with follow-up'**
  String get rawQualityFollowUp;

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

  /// No description provided for @rawQualityPartialRejectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Partially reject this batch? The rejected portion will not be available for inventory entry.'**
  String get rawQualityPartialRejectConfirm;

  /// No description provided for @rawQualityFollowUpConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accept this batch with a follow-up action?'**
  String get rawQualityFollowUpConfirm;

  /// No description provided for @rawQualityDecisionSuccess.
  ///
  /// In en, this message translates to:
  /// **'The quality decision was saved.'**
  String get rawQualityDecisionSuccess;

  /// No description provided for @rawInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Raw material receiving'**
  String get rawInventoryTitle;

  /// No description provided for @rawInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'After quality acceptance, record the warehouse and lot, then the actual scale weight, then release the vehicle.'**
  String get rawInventorySubtitle;

  /// No description provided for @rawInventoryQueueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} raw receipts in the active workflow'**
  String rawInventoryQueueCount(int count);

  /// No description provided for @rawInventoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No raw receipts are waiting in the receiving workflow.'**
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
  /// **'Confirm the actual scale weight? The value and image will be locked after the vehicle exits.'**
  String get rawInventoryConfirm;

  /// No description provided for @rawInventorySuccess.
  ///
  /// In en, this message translates to:
  /// **'The actual scale weight was recorded and the accepted quantity entered available inventory. Release the vehicle to finish.'**
  String get rawInventorySuccess;

  /// No description provided for @rawReceivingAwaitingWeight.
  ///
  /// In en, this message translates to:
  /// **'Awaiting weight'**
  String get rawReceivingAwaitingWeight;

  /// No description provided for @rawReceivingAwaitingStorage.
  ///
  /// In en, this message translates to:
  /// **'Accepted — awaiting storage data'**
  String get rawReceivingAwaitingStorage;

  /// No description provided for @rawReceivingWaitingPrevious.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the previous required step'**
  String get rawReceivingWaitingPrevious;

  /// No description provided for @rawWorkflowActor.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get rawWorkflowActor;

  /// No description provided for @rawReceivingAwaitingRelease.
  ///
  /// In en, this message translates to:
  /// **'Awaiting vehicle exit'**
  String get rawReceivingAwaitingRelease;

  /// No description provided for @rawReceivingComplete.
  ///
  /// In en, this message translates to:
  /// **'Receiving complete'**
  String get rawReceivingComplete;

  /// No description provided for @rawReceivingRecordWeight.
  ///
  /// In en, this message translates to:
  /// **'Record scale weight'**
  String get rawReceivingRecordWeight;

  /// No description provided for @rawReceivingRecordStorage.
  ///
  /// In en, this message translates to:
  /// **'Record storage'**
  String get rawReceivingRecordStorage;

  /// No description provided for @rawReceivingStorageSilo.
  ///
  /// In en, this message translates to:
  /// **'Storage silo'**
  String get rawReceivingStorageSilo;

  /// No description provided for @rawReceivingStorageSiloHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a storage silo'**
  String get rawReceivingStorageSiloHint;

  /// No description provided for @rawReceivingSiloRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a storage silo for bulk raw materials.'**
  String get rawReceivingSiloRequired;

  /// No description provided for @rawReceivingStorageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the storage location and supplier lot?'**
  String get rawReceivingStorageConfirm;

  /// No description provided for @rawReceivingStorageSuccess.
  ///
  /// In en, this message translates to:
  /// **'Storage location and supplier lot were recorded.'**
  String get rawReceivingStorageSuccess;

  /// No description provided for @rawWorkflowStorageRecorded.
  ///
  /// In en, this message translates to:
  /// **'Storage recorded'**
  String get rawWorkflowStorageRecorded;

  /// No description provided for @rawReceivingReleaseVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle exit'**
  String get rawReceivingReleaseVehicle;

  /// No description provided for @rawReceivingReleaseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle exit'**
  String get rawReceivingReleaseConfirmTitle;

  /// No description provided for @rawReceivingReleaseConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Confirm vehicle exit? Storage and scale-weight data will be locked after this action.'**
  String get rawReceivingReleaseConfirmMessage;

  /// No description provided for @rawReceivingReleaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'The vehicle exited and the receiving workflow was completed.'**
  String get rawReceivingReleaseSuccess;

  /// No description provided for @rawSilosTab.
  ///
  /// In en, this message translates to:
  /// **'Silos'**
  String get rawSilosTab;

  /// No description provided for @rawSilosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No raw material storage silos'**
  String get rawSilosEmpty;

  /// No description provided for @rawLayerBlocked.
  ///
  /// In en, this message translates to:
  /// **'Unavailable for withdrawal'**
  String get rawLayerBlocked;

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
  /// **'Vehicle entry / exit'**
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

  /// No description provided for @entryHandlingMode.
  ///
  /// In en, this message translates to:
  /// **'Receipt form'**
  String get entryHandlingMode;

  /// No description provided for @entryHandlingPackaged.
  ///
  /// In en, this message translates to:
  /// **'Packaged'**
  String get entryHandlingPackaged;

  /// No description provided for @entryHandlingBulk.
  ///
  /// In en, this message translates to:
  /// **'Bulk'**
  String get entryHandlingBulk;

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

  /// No description provided for @entryAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get entryAllDates;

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

  /// No description provided for @entryPoDetailSummary.
  ///
  /// In en, this message translates to:
  /// **'{supplier} • {available}'**
  String entryPoDetailSummary(String supplier, String available);

  /// No description provided for @entryQuantityExceedsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Quantity exceeds the available purchase order quantity ({available}). Enter a quantity up to the available amount.'**
  String entryQuantityExceedsAvailable(String available);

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

  /// No description provided for @cardStepperVehicleExit.
  ///
  /// In en, this message translates to:
  /// **'Vehicle exit'**
  String get cardStepperVehicleExit;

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

  /// No description provided for @cardStepperCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get cardStepperCompleted;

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
  /// **'Vehicle entry / exit'**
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

  /// No description provided for @purchaseOrderAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get purchaseOrderAll;

  /// No description provided for @purchaseOrderOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get purchaseOrderOpen;

  /// No description provided for @purchaseOrderClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get purchaseOrderClosed;

  /// No description provided for @purchaseOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Commercial status'**
  String get purchaseOrderStatus;

  /// No description provided for @purchaseOrderStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get purchaseOrderStatusDraft;

  /// No description provided for @purchaseOrderStatusOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get purchaseOrderStatusOrdered;

  /// No description provided for @purchaseOrderStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get purchaseOrderStatusReceived;

  /// No description provided for @purchaseOrderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get purchaseOrderStatusCancelled;

  /// No description provided for @purchaseOrderClose.
  ///
  /// In en, this message translates to:
  /// **'Close operationally'**
  String get purchaseOrderClose;

  /// No description provided for @purchaseOrderReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get purchaseOrderReopen;

  /// No description provided for @purchaseOrderCloseReason.
  ///
  /// In en, this message translates to:
  /// **'Close reason (optional)'**
  String get purchaseOrderCloseReason;

  /// No description provided for @purchaseOrderReopenReason.
  ///
  /// In en, this message translates to:
  /// **'Reopen reason (optional)'**
  String get purchaseOrderReopenReason;

  /// No description provided for @purchaseOrderCloseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Close this purchase order? It will no longer be available for new raw-material receipts.'**
  String get purchaseOrderCloseConfirm;

  /// No description provided for @purchaseOrderReopenConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reopen this purchase order for operational receiving?'**
  String get purchaseOrderReopenConfirm;

  /// No description provided for @purchaseOrderClosedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This purchase order is operationally closed. Its lines are read-only.'**
  String get purchaseOrderClosedReadOnly;

  /// No description provided for @purchaseOrderCloseSuccess.
  ///
  /// In en, this message translates to:
  /// **'The purchase order was closed.'**
  String get purchaseOrderCloseSuccess;

  /// No description provided for @purchaseOrderReopenSuccess.
  ///
  /// In en, this message translates to:
  /// **'The purchase order was reopened.'**
  String get purchaseOrderReopenSuccess;

  /// No description provided for @purchaseOrderTotalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total quantity'**
  String get purchaseOrderTotalQuantity;

  /// No description provided for @purchaseOrderTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get purchaseOrderTotalAmount;

  /// No description provided for @purchaseOrderCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get purchaseOrderCreatedBy;

  /// No description provided for @purchaseOrderAdvancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get purchaseOrderAdvancedFilters;

  /// No description provided for @purchaseOrderCreatedAfter.
  ///
  /// In en, this message translates to:
  /// **'Created from'**
  String get purchaseOrderCreatedAfter;

  /// No description provided for @purchaseOrderCreatedBefore.
  ///
  /// In en, this message translates to:
  /// **'Created to'**
  String get purchaseOrderCreatedBefore;

  /// No description provided for @purchaseOrderExpectedAfter.
  ///
  /// In en, this message translates to:
  /// **'Expected from'**
  String get purchaseOrderExpectedAfter;

  /// No description provided for @purchaseOrderExpectedBefore.
  ///
  /// In en, this message translates to:
  /// **'Expected to'**
  String get purchaseOrderExpectedBefore;

  /// No description provided for @purchaseOrderClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear advanced filters'**
  String get purchaseOrderClearFilters;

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
  /// **'Current stock'**
  String get productInventoryStockTab;

  /// No description provided for @productInventoryReceiveTab.
  ///
  /// In en, this message translates to:
  /// **'Receive product'**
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

  /// No description provided for @catalogProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get catalogProductsTitle;

  /// No description provided for @catalogProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Production setup, formulas, packages, rework, and waste'**
  String get catalogProductsSubtitle;

  /// No description provided for @catalogProductCreate.
  ///
  /// In en, this message translates to:
  /// **'Create product'**
  String get catalogProductCreate;

  /// No description provided for @catalogProductEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get catalogProductEdit;

  /// No description provided for @catalogProductEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products match the current search.'**
  String get catalogProductEmpty;

  /// No description provided for @catalogProductCode.
  ///
  /// In en, this message translates to:
  /// **'Product code'**
  String get catalogProductCode;

  /// No description provided for @catalogProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get catalogProductName;

  /// No description provided for @catalogProductCategory.
  ///
  /// In en, this message translates to:
  /// **'Product category'**
  String get catalogProductCategory;

  /// No description provided for @catalogBaseUnit.
  ///
  /// In en, this message translates to:
  /// **'Base unit'**
  String get catalogBaseUnit;

  /// No description provided for @catalogReworkMaterial.
  ///
  /// In en, this message translates to:
  /// **'Rework raw material'**
  String get catalogReworkMaterial;

  /// No description provided for @catalogReworkWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Rework warehouse'**
  String get catalogReworkWarehouse;

  /// No description provided for @catalogWasteWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Waste warehouse'**
  String get catalogWasteWarehouse;

  /// No description provided for @catalogOptionalField.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get catalogOptionalField;

  /// No description provided for @catalogProductionReady.
  ///
  /// In en, this message translates to:
  /// **'Production ready'**
  String get catalogProductionReady;

  /// No description provided for @catalogProductionNotReady.
  ///
  /// In en, this message translates to:
  /// **'Production setup incomplete'**
  String get catalogProductionNotReady;

  /// No description provided for @catalogProductSaved.
  ///
  /// In en, this message translates to:
  /// **'Product saved successfully.'**
  String get catalogProductSaved;

  /// No description provided for @catalogPackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Package specifications'**
  String get catalogPackagesTitle;

  /// No description provided for @catalogPackageAdd.
  ///
  /// In en, this message translates to:
  /// **'Add package'**
  String get catalogPackageAdd;

  /// No description provided for @catalogPackageEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit package'**
  String get catalogPackageEdit;

  /// No description provided for @catalogPackageName.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get catalogPackageName;

  /// No description provided for @catalogPackageWeight.
  ///
  /// In en, this message translates to:
  /// **'Package weight (kg)'**
  String get catalogPackageWeight;

  /// No description provided for @catalogPackageDefault.
  ///
  /// In en, this message translates to:
  /// **'Default package'**
  String get catalogPackageDefault;

  /// No description provided for @catalogPackageActive.
  ///
  /// In en, this message translates to:
  /// **'Available for new batches'**
  String get catalogPackageActive;

  /// No description provided for @catalogPackageSaved.
  ///
  /// In en, this message translates to:
  /// **'Package specification saved.'**
  String get catalogPackageSaved;

  /// No description provided for @catalogPackageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No package specifications have been added.'**
  String get catalogPackageEmpty;

  /// No description provided for @catalogFormulasTitle.
  ///
  /// In en, this message translates to:
  /// **'Formula versions'**
  String get catalogFormulasTitle;

  /// No description provided for @catalogFormulasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Production recipes by quantity and percentage, with approved versions'**
  String get catalogFormulasSubtitle;

  /// No description provided for @catalogFormulaCreate.
  ///
  /// In en, this message translates to:
  /// **'Create formula'**
  String get catalogFormulaCreate;

  /// No description provided for @catalogFormulaEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit draft formula'**
  String get catalogFormulaEdit;

  /// No description provided for @catalogFormulaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No formulas match the current filters.'**
  String get catalogFormulaEmpty;

  /// No description provided for @catalogFormulaProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get catalogFormulaProduct;

  /// No description provided for @catalogFormulaCode.
  ///
  /// In en, this message translates to:
  /// **'Formula code'**
  String get catalogFormulaCode;

  /// No description provided for @catalogFormulaName.
  ///
  /// In en, this message translates to:
  /// **'Formula name'**
  String get catalogFormulaName;

  /// No description provided for @catalogFormulaBatchSize.
  ///
  /// In en, this message translates to:
  /// **'Reference batch size (kg)'**
  String get catalogFormulaBatchSize;

  /// No description provided for @catalogFormulaVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String catalogFormulaVersion(int version);

  /// No description provided for @catalogFormulaIngredients.
  ///
  /// In en, this message translates to:
  /// **'Formula ingredients'**
  String get catalogFormulaIngredients;

  /// No description provided for @catalogFormulaIngredientQuantity.
  ///
  /// In en, this message translates to:
  /// **'Ingredient quantity'**
  String get catalogFormulaIngredientQuantity;

  /// No description provided for @catalogFormulaIngredientAdd.
  ///
  /// In en, this message translates to:
  /// **'Add raw material'**
  String get catalogFormulaIngredientAdd;

  /// No description provided for @catalogFormulaRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'Raw material'**
  String get catalogFormulaRawMaterial;

  /// No description provided for @catalogFormulaPercentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get catalogFormulaPercentage;

  /// No description provided for @catalogFormulaTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}'**
  String catalogFormulaTotal(String total);

  /// No description provided for @catalogFormulaDuplicateMaterial.
  ///
  /// In en, this message translates to:
  /// **'Each raw material may appear only once.'**
  String get catalogFormulaDuplicateMaterial;

  /// No description provided for @catalogFormulaApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve formula'**
  String get catalogFormulaApprove;

  /// No description provided for @catalogFormulaNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Create new version'**
  String get catalogFormulaNewVersion;

  /// No description provided for @catalogFormulaSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get catalogFormulaSetDefault;

  /// No description provided for @catalogFormulaDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get catalogFormulaDefault;

  /// No description provided for @catalogFormulaSaved.
  ///
  /// In en, this message translates to:
  /// **'Formula saved successfully.'**
  String get catalogFormulaSaved;

  /// No description provided for @catalogFormulaActionDone.
  ///
  /// In en, this message translates to:
  /// **'Formula workflow action completed.'**
  String get catalogFormulaActionDone;

  /// No description provided for @catalogStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get catalogStatusDraft;

  /// No description provided for @catalogStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get catalogStatusApproved;

  /// No description provided for @catalogStatusRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get catalogStatusRetired;

  /// No description provided for @catalogStatusLegacy.
  ///
  /// In en, this message translates to:
  /// **'Legacy'**
  String get catalogStatusLegacy;

  /// No description provided for @catalogLookupHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search'**
  String get catalogLookupHint;

  /// No description provided for @catalogLookupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching options.'**
  String get catalogLookupEmpty;

  /// No description provided for @catalogLookupError.
  ///
  /// In en, this message translates to:
  /// **'Could not load options.'**
  String get catalogLookupError;

  /// No description provided for @catalogConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this item? This action cannot be undone.'**
  String get catalogConfirmDelete;

  /// No description provided for @catalogUnsavedProductPackages.
  ///
  /// In en, this message translates to:
  /// **'Save the product before adding package specifications.'**
  String get catalogUnsavedProductPackages;

  /// No description provided for @catalogFormInvalid.
  ///
  /// In en, this message translates to:
  /// **'Complete all required fields with valid values.'**
  String get catalogFormInvalid;

  /// No description provided for @catalogLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get catalogLoadMore;

  /// No description provided for @productionWorkflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Production workspace'**
  String get productionWorkflowTitle;

  /// No description provided for @productionWorkflowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Formula requirements, silo loading, actual consumption, runtime, and receipt'**
  String get productionWorkflowSubtitle;

  /// No description provided for @productionPlannedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Planned quantity'**
  String get productionPlannedQuantity;

  /// No description provided for @productionUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get productionUnit;

  /// No description provided for @productionLine.
  ///
  /// In en, this message translates to:
  /// **'Production line'**
  String get productionLine;

  /// No description provided for @productionSourceSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Source sales order'**
  String get productionSourceSalesOrder;

  /// No description provided for @productionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get productionNotes;

  /// No description provided for @productionOrderCreated.
  ///
  /// In en, this message translates to:
  /// **'Production order created.'**
  String get productionOrderCreated;

  /// No description provided for @productionRequirements.
  ///
  /// In en, this message translates to:
  /// **'Formula material requirements'**
  String get productionRequirements;

  /// No description provided for @productionRequirementQuantity.
  ///
  /// In en, this message translates to:
  /// **'Required: {quantity} kg'**
  String productionRequirementQuantity(String quantity);

  /// No description provided for @productionSiloBalances.
  ///
  /// In en, this message translates to:
  /// **'Production raw-material silo balances'**
  String get productionSiloBalances;

  /// No description provided for @productionSiloBalance.
  ///
  /// In en, this message translates to:
  /// **'Available: {quantity} kg'**
  String productionSiloBalance(String quantity);

  /// No description provided for @productionDeliveredTotal.
  ///
  /// In en, this message translates to:
  /// **'Delivered: {quantity} kg'**
  String productionDeliveredTotal(String quantity);

  /// No description provided for @productionConsumedTotal.
  ///
  /// In en, this message translates to:
  /// **'Consumed: {quantity} kg'**
  String productionConsumedTotal(String quantity);

  /// No description provided for @productionRuntimeStatus.
  ///
  /// In en, this message translates to:
  /// **'Runtime: {status}'**
  String productionRuntimeStatus(String status);

  /// No description provided for @productionEligibleSources.
  ///
  /// In en, this message translates to:
  /// **'Eligible material sources'**
  String get productionEligibleSources;

  /// No description provided for @productionSourceAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available: {quantity} kg'**
  String productionSourceAvailable(String quantity);

  /// No description provided for @productionSourcePackaged.
  ///
  /// In en, this message translates to:
  /// **'Packaged receipt'**
  String get productionSourcePackaged;

  /// No description provided for @productionSourceBulk.
  ///
  /// In en, this message translates to:
  /// **'Bulk warehouse (FIFO)'**
  String get productionSourceBulk;

  /// No description provided for @productionSourceRework.
  ///
  /// In en, this message translates to:
  /// **'Rework lot'**
  String get productionSourceRework;

  /// No description provided for @productionQuantity.
  ///
  /// In en, this message translates to:
  /// **'Measured quantity'**
  String get productionQuantity;

  /// No description provided for @productionActualQuantity.
  ///
  /// In en, this message translates to:
  /// **'Actual measured weight'**
  String get productionActualQuantity;

  /// No description provided for @packShare.
  ///
  /// In en, this message translates to:
  /// **'Order share'**
  String get packShare;

  /// No description provided for @packAllocated.
  ///
  /// In en, this message translates to:
  /// **'All available output has been recorded'**
  String get packAllocated;

  /// No description provided for @qcQty.
  ///
  /// In en, this message translates to:
  /// **'Rejected quantity'**
  String get qcQty;

  /// No description provided for @qcHint.
  ///
  /// In en, this message translates to:
  /// **'Partial rejection • weigh only accepted material. The difference from supplier weight is rejected.'**
  String get qcHint;

  /// No description provided for @qcNote.
  ///
  /// In en, this message translates to:
  /// **'Enter a follow-up note before confirming'**
  String get qcNote;

  /// No description provided for @qcAlready.
  ///
  /// In en, this message translates to:
  /// **'Weight already posted. Refresh the receipt to check stock.'**
  String get qcAlready;

  /// No description provided for @qcAbove.
  ///
  /// In en, this message translates to:
  /// **'Partial rejection requires a weight below supplier weight'**
  String get qcAbove;

  /// No description provided for @qcLimit.
  ///
  /// In en, this message translates to:
  /// **'The purchase order exceeds its one-ton total allowance.'**
  String get qcLimit;

  /// No description provided for @qcDifferent.
  ///
  /// In en, this message translates to:
  /// **'This silo holds a different material. Choose an empty or matching silo.'**
  String get qcDifferent;

  /// No description provided for @qcCapacity.
  ///
  /// In en, this message translates to:
  /// **'Not enough free silo capacity'**
  String get qcCapacity;

  /// No description provided for @qcRetry.
  ///
  /// In en, this message translates to:
  /// **'Request changed. Refresh the receipt and check the weight before resubmitting.'**
  String get qcRetry;

  /// No description provided for @qcBusy.
  ///
  /// In en, this message translates to:
  /// **'An earlier request is processing. Wait and refresh the receipt.'**
  String get qcBusy;

  /// No description provided for @qcTol.
  ///
  /// In en, this message translates to:
  /// **'Full acceptance allows one ton above or below supplier weight'**
  String get qcTol;

  /// No description provided for @qcActual.
  ///
  /// In en, this message translates to:
  /// **'For stock and invoice'**
  String get qcActual;

  /// No description provided for @packTitle.
  ///
  /// In en, this message translates to:
  /// **'Packing silos'**
  String get packTitle;

  /// No description provided for @packHint.
  ///
  /// In en, this message translates to:
  /// **'Fill from production and receive bulk or packaged output'**
  String get packHint;

  /// No description provided for @packInside.
  ///
  /// In en, this message translates to:
  /// **'In silos'**
  String get packInside;

  /// No description provided for @packFinish.
  ///
  /// In en, this message translates to:
  /// **'Release line'**
  String get packFinish;

  /// No description provided for @packFinishHint.
  ///
  /// In en, this message translates to:
  /// **'End filling and free the line for another order. Discharge remains available. Record all output first.'**
  String get packFinishHint;

  /// No description provided for @packEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty silo'**
  String get packEmpty;

  /// No description provided for @packDraw.
  ///
  /// In en, this message translates to:
  /// **'Discharge'**
  String get packDraw;

  /// No description provided for @packAdd.
  ///
  /// In en, this message translates to:
  /// **'New packing silo'**
  String get packAdd;

  /// No description provided for @packNone.
  ///
  /// In en, this message translates to:
  /// **'No packing silos for this warehouse'**
  String get packNone;

  /// No description provided for @packAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available from order'**
  String get packAvailable;

  /// No description provided for @packSpace.
  ///
  /// In en, this message translates to:
  /// **'Free capacity'**
  String get packSpace;

  /// No description provided for @packNoOrder.
  ///
  /// In en, this message translates to:
  /// **'Filling requires an active order for this product and warehouse with unused consumed material.'**
  String get packNoOrder;

  /// No description provided for @packMismatch.
  ///
  /// In en, this message translates to:
  /// **'Different product • empty the silo first'**
  String get packMismatch;

  /// No description provided for @packQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity in tons'**
  String get packQuantity;

  /// No description provided for @packFifo.
  ///
  /// In en, this message translates to:
  /// **'Oldest layers first'**
  String get packFifo;

  /// No description provided for @packCheck.
  ///
  /// In en, this message translates to:
  /// **'Review movement'**
  String get packCheck;

  /// No description provided for @packWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Finished goods warehouse'**
  String get packWarehouse;

  /// No description provided for @packDone.
  ///
  /// In en, this message translates to:
  /// **'Movement recorded and balance updated'**
  String get packDone;

  /// No description provided for @packHistory.
  ///
  /// In en, this message translates to:
  /// **'Latest 100 movements'**
  String get packHistory;

  /// No description provided for @packNoSpec.
  ///
  /// In en, this message translates to:
  /// **'No active package spec for this product'**
  String get packNoSpec;

  /// No description provided for @packWait.
  ///
  /// In en, this message translates to:
  /// **'Awaiting discharge or closure'**
  String get packWait;

  /// No description provided for @packInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check stock, capacity and a positive quantity in whole grams'**
  String get packInvalid;

  /// No description provided for @packFull.
  ///
  /// In en, this message translates to:
  /// **'Silo full'**
  String get packFull;

  /// No description provided for @packAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after movement'**
  String get packAfter;

  /// No description provided for @packWeight.
  ///
  /// In en, this message translates to:
  /// **'Package weight'**
  String get packWeight;

  /// No description provided for @packQC.
  ///
  /// In en, this message translates to:
  /// **'Receive into quality hold'**
  String get packQC;

  /// No description provided for @packBulk.
  ///
  /// In en, this message translates to:
  /// **'Receive directly into warehouse stock'**
  String get packBulk;

  /// No description provided for @packConflict.
  ///
  /// In en, this message translates to:
  /// **'Movement refused. Check refreshed silo and order balances.'**
  String get packConflict;

  /// No description provided for @packNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No movements yet'**
  String get packNoHistory;

  /// No description provided for @productionBagCount.
  ///
  /// In en, this message translates to:
  /// **'Package count'**
  String get productionBagCount;

  /// No description provided for @productionScaleImage.
  ///
  /// In en, this message translates to:
  /// **'Scale image'**
  String get productionScaleImage;

  /// No description provided for @productionSelectScaleImage.
  ///
  /// In en, this message translates to:
  /// **'Select scale image'**
  String get productionSelectScaleImage;

  /// No description provided for @productionDestinationSilo.
  ///
  /// In en, this message translates to:
  /// **'Destination silo'**
  String get productionDestinationSilo;

  /// No description provided for @productionDeliveryAction.
  ///
  /// In en, this message translates to:
  /// **'Load into silo'**
  String get productionDeliveryAction;

  /// No description provided for @productionConsumptionAction.
  ///
  /// In en, this message translates to:
  /// **'Record actual consumption'**
  String get productionConsumptionAction;

  /// No description provided for @productionReverseAction.
  ///
  /// In en, this message translates to:
  /// **'Reverse consumption'**
  String get productionReverseAction;

  /// No description provided for @productionReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get productionReason;

  /// No description provided for @productionStopCategory.
  ///
  /// In en, this message translates to:
  /// **'Downtime category'**
  String get productionStopCategory;

  /// No description provided for @productionActionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Production action completed.'**
  String get productionActionSuccess;

  /// No description provided for @productionNoEligibleSources.
  ///
  /// In en, this message translates to:
  /// **'No eligible sources are available for this requirement.'**
  String get productionNoEligibleSources;

  /// No description provided for @productionDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Material deliveries'**
  String get productionDeliveries;

  /// No description provided for @productionConsumptions.
  ///
  /// In en, this message translates to:
  /// **'Actual material consumptions'**
  String get productionConsumptions;

  /// No description provided for @productionNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No material has been loaded into a silo yet.'**
  String get productionNoDeliveries;

  /// No description provided for @productionNoConsumptions.
  ///
  /// In en, this message translates to:
  /// **'No actual consumption has been recorded yet.'**
  String get productionNoConsumptions;

  /// No description provided for @productionWorkflowBlocked.
  ///
  /// In en, this message translates to:
  /// **'This action is currently blocked.'**
  String get productionWorkflowBlocked;

  /// No description provided for @productionReceiveBatch.
  ///
  /// In en, this message translates to:
  /// **'Receive finished batch'**
  String get productionReceiveBatch;

  /// No description provided for @productionPackageSpec.
  ///
  /// In en, this message translates to:
  /// **'Package specification'**
  String get productionPackageSpec;

  /// No description provided for @productionChangeFormula.
  ///
  /// In en, this message translates to:
  /// **'Change formula'**
  String get productionChangeFormula;

  /// No description provided for @productionStart.
  ///
  /// In en, this message translates to:
  /// **'Start production'**
  String get productionStart;

  /// No description provided for @productionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop production'**
  String get productionStop;

  /// No description provided for @productionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume production'**
  String get productionResume;

  /// No description provided for @productionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete order'**
  String get productionComplete;

  /// No description provided for @productionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get productionCancel;

  /// No description provided for @productionAbort.
  ///
  /// In en, this message translates to:
  /// **'Abort order'**
  String get productionAbort;

  /// No description provided for @productionCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this production order? This cannot be undone.'**
  String get productionCancelConfirm;

  /// No description provided for @productionCompleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this production order as completed?'**
  String get productionCompleteConfirm;

  /// No description provided for @productionStopBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get productionStopBreakdown;

  /// No description provided for @productionStopMaterialShortage.
  ///
  /// In en, this message translates to:
  /// **'Material shortage'**
  String get productionStopMaterialShortage;

  /// No description provided for @productionStopMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get productionStopMaintenance;

  /// No description provided for @productionStopOperational.
  ///
  /// In en, this message translates to:
  /// **'Operational'**
  String get productionStopOperational;

  /// No description provided for @productionStopQualityWait.
  ///
  /// In en, this message translates to:
  /// **'Quality wait'**
  String get productionStopQualityWait;

  /// No description provided for @productionStopOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get productionStopOther;

  /// No description provided for @qualityWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Quality decision workspace'**
  String get qualityWorkspaceTitle;

  /// No description provided for @qualityOpenWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Open decision workspace'**
  String get qualityOpenWorkspace;

  /// No description provided for @qualityWorkspaceBatches.
  ///
  /// In en, this message translates to:
  /// **'Finished batches on quality hold'**
  String get qualityWorkspaceBatches;

  /// No description provided for @qualityWorkspaceSamples.
  ///
  /// In en, this message translates to:
  /// **'Laboratory evidence'**
  String get qualityWorkspaceSamples;

  /// No description provided for @qualityWorkspaceHistory.
  ///
  /// In en, this message translates to:
  /// **'Decision revisions'**
  String get qualityWorkspaceHistory;

  /// No description provided for @qualitySamplesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Laboratory results used to evaluate this order'**
  String get qualitySamplesSubtitle;

  /// No description provided for @qualityBatchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Batches currently waiting for a decision'**
  String get qualityBatchesSubtitle;

  /// No description provided for @qualityHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Previous decisions and their revisions'**
  String get qualityHistorySubtitle;

  /// No description provided for @qualityNoWorkspaceHistory.
  ///
  /// In en, this message translates to:
  /// **'No decision has been issued yet.'**
  String get qualityNoWorkspaceHistory;

  /// No description provided for @qualityNoDecisionBatches.
  ///
  /// In en, this message translates to:
  /// **'Every batch has already been decided — nothing left to review.'**
  String get qualityNoDecisionBatches;

  /// No description provided for @qualityDecisionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A decision cannot be issued for this order right now.'**
  String get qualityDecisionUnavailable;

  /// No description provided for @qualityDecisionLocked.
  ///
  /// In en, this message translates to:
  /// **'Decision revisions are locked by a sales allocation.'**
  String get qualityDecisionLocked;

  /// No description provided for @qualityNoWorkspaceBatches.
  ///
  /// In en, this message translates to:
  /// **'No finished batch is currently on quality hold.'**
  String get qualityNoWorkspaceBatches;

  /// No description provided for @qualityNoWorkspaceSamples.
  ///
  /// In en, this message translates to:
  /// **'No production sample is available for this order.'**
  String get qualityNoWorkspaceSamples;

  /// No description provided for @qualityBlockers.
  ///
  /// In en, this message translates to:
  /// **'Decision blockers'**
  String get qualityBlockers;

  /// No description provided for @qualityBatchBagsSummary.
  ///
  /// In en, this message translates to:
  /// **'Total {total} • hold {hold} • undecided {undecided} • available {available}'**
  String qualityBatchBagsSummary(
    int total,
    int hold,
    int undecided,
    int available,
  );

  /// No description provided for @qualityCreateDecision.
  ///
  /// In en, this message translates to:
  /// **'Issue quality decision'**
  String get qualityCreateDecision;

  /// No description provided for @qualityReviseDecision.
  ///
  /// In en, this message translates to:
  /// **'Create decision revision'**
  String get qualityReviseDecision;

  /// No description provided for @qualityOverallDecision.
  ///
  /// In en, this message translates to:
  /// **'Overall decision'**
  String get qualityOverallDecision;

  /// No description provided for @qualityDecisionAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get qualityDecisionAccepted;

  /// No description provided for @qualityDecisionPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially rejected'**
  String get qualityDecisionPartial;

  /// No description provided for @qualityDecisionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get qualityDecisionRejected;

  /// No description provided for @qualityDecisionFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Accepted with follow-up'**
  String get qualityDecisionFollowUp;

  /// No description provided for @qualityAffectedBags.
  ///
  /// In en, this message translates to:
  /// **'Affected packages'**
  String get qualityAffectedBags;

  /// No description provided for @qualityAcceptedBags.
  ///
  /// In en, this message translates to:
  /// **'Accepted packages'**
  String get qualityAcceptedBags;

  /// No description provided for @qualityRejectedBags.
  ///
  /// In en, this message translates to:
  /// **'Rejected packages'**
  String get qualityRejectedBags;

  /// No description provided for @qualityRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get qualityRejectionReason;

  /// No description provided for @qualityDisposition.
  ///
  /// In en, this message translates to:
  /// **'Rejected-package disposition'**
  String get qualityDisposition;

  /// No description provided for @qualityDispositionHold.
  ///
  /// In en, this message translates to:
  /// **'Keep on hold'**
  String get qualityDispositionHold;

  /// No description provided for @qualityDispositionRework.
  ///
  /// In en, this message translates to:
  /// **'Rework'**
  String get qualityDispositionRework;

  /// No description provided for @qualityDispositionRepack.
  ///
  /// In en, this message translates to:
  /// **'Repack'**
  String get qualityDispositionRepack;

  /// No description provided for @qualityDispositionWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste / sale'**
  String get qualityDispositionWaste;

  /// No description provided for @qualityDispositionRelease.
  ///
  /// In en, this message translates to:
  /// **'Accept and release'**
  String get qualityDispositionRelease;

  /// No description provided for @qualityOverrideReason.
  ///
  /// In en, this message translates to:
  /// **'Out-of-spec override reason'**
  String get qualityOverrideReason;

  /// No description provided for @qualityComments.
  ///
  /// In en, this message translates to:
  /// **'Decision comments'**
  String get qualityComments;

  /// No description provided for @qualityDecisionSaved.
  ///
  /// In en, this message translates to:
  /// **'Quality decision saved atomically.'**
  String get qualityDecisionSaved;

  /// No description provided for @qualityResolveHold.
  ///
  /// In en, this message translates to:
  /// **'Resolve hold'**
  String get qualityResolveHold;

  /// No description provided for @qualityQuarantine.
  ///
  /// In en, this message translates to:
  /// **'Quarantine batch'**
  String get qualityQuarantine;

  /// No description provided for @qualityQuarantineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move the batch\'s available packages to quarantine?'**
  String get qualityQuarantineConfirm;

  /// No description provided for @qualityTrace.
  ///
  /// In en, this message translates to:
  /// **'Batch trace'**
  String get qualityTrace;

  /// No description provided for @qualityTraceSources.
  ///
  /// In en, this message translates to:
  /// **'Raw-material sources'**
  String get qualityTraceSources;

  /// No description provided for @qualityTraceDecisions.
  ///
  /// In en, this message translates to:
  /// **'Quality decisions'**
  String get qualityTraceDecisions;

  /// No description provided for @qualityTraceAllocations.
  ///
  /// In en, this message translates to:
  /// **'Customer allocations'**
  String get qualityTraceAllocations;

  /// No description provided for @qualityRevisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Revision {revision}'**
  String qualityRevisionLabel(int revision);

  /// No description provided for @qualityOutOfSpec.
  ///
  /// In en, this message translates to:
  /// **'Outside specification'**
  String get qualityOutOfSpec;

  /// No description provided for @qualityWithinSpec.
  ///
  /// In en, this message translates to:
  /// **'Within specification'**
  String get qualityWithinSpec;

  /// No description provided for @qualityDecisionValidation.
  ///
  /// In en, this message translates to:
  /// **'Complete every batch decision and make package totals match before saving.'**
  String get qualityDecisionValidation;

  /// No description provided for @qualityBlockerNoBatch.
  ///
  /// In en, this message translates to:
  /// **'No batch has quality-hold packages.'**
  String get qualityBlockerNoBatch;

  /// No description provided for @qualityBlockerSampleRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one completed laboratory sample is required.'**
  String get qualityBlockerSampleRequired;

  /// No description provided for @qualityBlockerSalesLock.
  ///
  /// In en, this message translates to:
  /// **'A sales allocation locks decision revision.'**
  String get qualityBlockerSalesLock;

  /// No description provided for @prodQualityCompleteSample.
  ///
  /// In en, this message translates to:
  /// **'Complete sample'**
  String get prodQualityCompleteSample;

  /// No description provided for @prodQualityCompleteSampleSuccess.
  ///
  /// In en, this message translates to:
  /// **'The sample is complete and ready for a quality decision.'**
  String get prodQualityCompleteSampleSuccess;

  /// No description provided for @qualityChemicalResult.
  ///
  /// In en, this message translates to:
  /// **'Chemical'**
  String get qualityChemicalResult;

  /// No description provided for @qualityPhysicalResult.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get qualityPhysicalResult;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @paymentsList.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsList;

  /// No description provided for @paymentNo.
  ///
  /// In en, this message translates to:
  /// **'Payment No'**
  String get paymentNo;

  /// No description provided for @paymentIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get paymentIncoming;

  /// No description provided for @paymentOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get paymentOutgoing;

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get paymentType;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get paymentMethod;

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get paymentAmount;

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paymentDate;

  /// No description provided for @paymentCreate.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get paymentCreate;

  /// No description provided for @paymentDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment?'**
  String get paymentDeleteConfirm;

  /// No description provided for @purchaseInvoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Invoices'**
  String get purchaseInvoicesTitle;

  /// No description provided for @purchaseInvoicesList.
  ///
  /// In en, this message translates to:
  /// **'Purchase Invoices'**
  String get purchaseInvoicesList;

  /// No description provided for @purchaseInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice No'**
  String get purchaseInvoiceNo;

  /// No description provided for @purchaseInvoiceSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get purchaseInvoiceSupplier;

  /// No description provided for @purchaseInvoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Supplier invoice'**
  String get purchaseInvoiceDetails;

  /// No description provided for @purchaseInvoiceReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get purchaseInvoiceReceipt;

  /// No description provided for @purchaseInvoiceQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get purchaseInvoiceQuantity;

  /// No description provided for @purchaseInvoiceMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material / receipt'**
  String get purchaseInvoiceMaterial;

  /// No description provided for @purchaseInvoiceDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get purchaseInvoiceDate;

  /// No description provided for @purchaseInvoiceAmount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get purchaseInvoiceAmount;

  /// No description provided for @purchaseInvoiceCreate.
  ///
  /// In en, this message translates to:
  /// **'Add Invoice'**
  String get purchaseInvoiceCreate;

  /// No description provided for @purchaseInvoiceDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this invoice?'**
  String get purchaseInvoiceDeleteConfirm;

  /// No description provided for @salesInvoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Invoices'**
  String get salesInvoicesTitle;

  /// No description provided for @salesInvoicesList.
  ///
  /// In en, this message translates to:
  /// **'Sales Invoices'**
  String get salesInvoicesList;

  /// No description provided for @salesInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice No'**
  String get salesInvoiceNo;

  /// No description provided for @salesInvoiceCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get salesInvoiceCustomer;

  /// No description provided for @salesInvoiceDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get salesInvoiceDate;

  /// No description provided for @salesInvoiceAmount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get salesInvoiceAmount;

  /// No description provided for @salesInvoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice details'**
  String get salesInvoiceDetails;

  /// No description provided for @salesInvoiceLines.
  ///
  /// In en, this message translates to:
  /// **'Invoice lines'**
  String get salesInvoiceLines;

  /// No description provided for @salesInvoiceNoLines.
  ///
  /// In en, this message translates to:
  /// **'This invoice has no lines.'**
  String get salesInvoiceNoLines;

  /// No description provided for @salesInvoiceSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get salesInvoiceSource;

  /// No description provided for @salesInvoicePricing.
  ///
  /// In en, this message translates to:
  /// **'Set invoice prices'**
  String get salesInvoicePricing;

  /// No description provided for @salesInvoiceCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get salesInvoiceCurrency;

  /// No description provided for @salesInvoiceExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate to EGP'**
  String get salesInvoiceExchangeRate;

  /// No description provided for @salesInvoiceCurrencyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a three-letter currency code.'**
  String get salesInvoiceCurrencyInvalid;

  /// No description provided for @salesInvoiceExchangeRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive exchange rate.'**
  String get salesInvoiceExchangeRateInvalid;

  /// No description provided for @salesInvoiceDiscountPercentage.
  ///
  /// In en, this message translates to:
  /// **'Discount percentage'**
  String get salesInvoiceDiscountPercentage;

  /// No description provided for @salesInvoiceTaxPercentage.
  ///
  /// In en, this message translates to:
  /// **'Tax percentage'**
  String get salesInvoiceTaxPercentage;

  /// No description provided for @salesInvoiceNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative number.'**
  String get salesInvoiceNumberInvalid;

  /// No description provided for @salesInvoicePriceForLine.
  ///
  /// In en, this message translates to:
  /// **'Unit price per ton — line {lineNumber}: {description}'**
  String salesInvoicePriceForLine(int lineNumber, String description);

  /// No description provided for @salesInvoiceLinePriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a unit price for every invoice line.'**
  String get salesInvoiceLinePriceRequired;

  /// No description provided for @salesInvoiceSavePrices.
  ///
  /// In en, this message translates to:
  /// **'Save prices'**
  String get salesInvoiceSavePrices;

  /// No description provided for @salesInvoicePriceSaved.
  ///
  /// In en, this message translates to:
  /// **'Invoice prices saved.'**
  String get salesInvoicePriceSaved;

  /// No description provided for @salesInvoicePost.
  ///
  /// In en, this message translates to:
  /// **'Post invoice'**
  String get salesInvoicePost;

  /// No description provided for @salesInvoicePostConfirm.
  ///
  /// In en, this message translates to:
  /// **'Post this invoice? A posted invoice cannot be repriced.'**
  String get salesInvoicePostConfirm;

  /// No description provided for @salesInvoicePosted.
  ///
  /// In en, this message translates to:
  /// **'Invoice posted successfully.'**
  String get salesInvoicePosted;

  /// No description provided for @salesInvoiceTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get salesInvoiceTotals;

  /// No description provided for @salesInvoiceSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get salesInvoiceSubtotal;

  /// No description provided for @salesInvoiceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get salesInvoiceDiscount;

  /// No description provided for @salesInvoiceTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get salesInvoiceTax;

  /// No description provided for @salesInvoiceNet.
  ///
  /// In en, this message translates to:
  /// **'Net amount'**
  String get salesInvoiceNet;

  /// No description provided for @salesInvoiceBaseNet.
  ///
  /// In en, this message translates to:
  /// **'Net amount in EGP'**
  String get salesInvoiceBaseNet;

  /// No description provided for @salesInvoiceQuantityTons.
  ///
  /// In en, this message translates to:
  /// **'Quantity (tons)'**
  String get salesInvoiceQuantityTons;

  /// No description provided for @salesInvoiceUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price per ton'**
  String get salesInvoiceUnitPrice;

  /// No description provided for @salesInvoiceLineNet.
  ///
  /// In en, this message translates to:
  /// **'Line net amount'**
  String get salesInvoiceLineNet;

  /// No description provided for @salesInvoiceLineDiscount.
  ///
  /// In en, this message translates to:
  /// **'Line discount'**
  String get salesInvoiceLineDiscount;

  /// No description provided for @salesInvoiceLineTax.
  ///
  /// In en, this message translates to:
  /// **'Line tax'**
  String get salesInvoiceLineTax;

  /// No description provided for @salesInvoiceSubtotalEgp.
  ///
  /// In en, this message translates to:
  /// **'Subtotal in EGP'**
  String get salesInvoiceSubtotalEgp;

  /// No description provided for @salesInvoiceDiscountEgp.
  ///
  /// In en, this message translates to:
  /// **'Discount in EGP'**
  String get salesInvoiceDiscountEgp;

  /// No description provided for @salesInvoiceTaxEgp.
  ///
  /// In en, this message translates to:
  /// **'Tax in EGP'**
  String get salesInvoiceTaxEgp;

  /// No description provided for @salesInvoiceNotPriced.
  ///
  /// In en, this message translates to:
  /// **'Not priced'**
  String get salesInvoiceNotPriced;

  /// No description provided for @invoiceStatusPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get invoiceStatusPosted;

  /// No description provided for @invoiceStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get invoiceStatusDraft;

  /// No description provided for @invoiceStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get invoiceStatusCancelled;

  /// No description provided for @emptyPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get emptyPayments;

  /// No description provided for @emptyPurchaseInvoices.
  ///
  /// In en, this message translates to:
  /// **'No purchase invoices yet'**
  String get emptyPurchaseInvoices;

  /// No description provided for @emptySalesInvoices.
  ///
  /// In en, this message translates to:
  /// **'No sales invoices yet'**
  String get emptySalesInvoices;

  /// No description provided for @silosTitle.
  ///
  /// In en, this message translates to:
  /// **'Production Raw-Material Silos'**
  String get silosTitle;

  /// No description provided for @silosList.
  ///
  /// In en, this message translates to:
  /// **'Silos'**
  String get silosList;

  /// No description provided for @siloCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get siloCode;

  /// No description provided for @siloName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get siloName;

  /// No description provided for @siloQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get siloQuantity;

  /// No description provided for @siloQuantityKg.
  ///
  /// In en, this message translates to:
  /// **'Quantity (kg)'**
  String get siloQuantityKg;

  /// No description provided for @siloProductionLine.
  ///
  /// In en, this message translates to:
  /// **'Production line ID'**
  String get siloProductionLine;

  /// No description provided for @siloProductionLineId.
  ///
  /// In en, this message translates to:
  /// **'Production line'**
  String get siloProductionLineId;

  /// No description provided for @siloWarehouse.
  ///
  /// In en, this message translates to:
  /// **'WIP warehouse ID'**
  String get siloWarehouse;

  /// No description provided for @siloWarehouseId.
  ///
  /// In en, this message translates to:
  /// **'WIP warehouse'**
  String get siloWarehouseId;

  /// No description provided for @siloCreate.
  ///
  /// In en, this message translates to:
  /// **'Add Silo'**
  String get siloCreate;

  /// No description provided for @siloEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Silo'**
  String get siloEdit;

  /// No description provided for @siloDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this silo?'**
  String get siloDeleteConfirm;

  /// No description provided for @emptySilos.
  ///
  /// In en, this message translates to:
  /// **'No production raw-material silos yet'**
  String get emptySilos;

  /// No description provided for @ton.
  ///
  /// In en, this message translates to:
  /// **'ton'**
  String get ton;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @deleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get deleteConfirmation;

  /// No description provided for @deleteSiloMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete silo'**
  String get deleteSiloMessage;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @silosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage production raw-material silos and stock layers.'**
  String get silosSubtitle;

  /// No description provided for @siloOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get siloOverview;

  /// No description provided for @siloStockLayers.
  ///
  /// In en, this message translates to:
  /// **'Stock Layers'**
  String get siloStockLayers;

  /// No description provided for @siloMovements.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get siloMovements;

  /// No description provided for @siloTransferQuantity.
  ///
  /// In en, this message translates to:
  /// **'Transfer quantity'**
  String get siloTransferQuantity;

  /// No description provided for @productionNoStockLayers.
  ///
  /// In en, this message translates to:
  /// **'No stock layers yet.'**
  String get productionNoStockLayers;

  /// No description provided for @productionTransferSilo.
  ///
  /// In en, this message translates to:
  /// **'Transfer between silos'**
  String get productionTransferSilo;

  /// No description provided for @commonReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to warehouse'**
  String get commonReturn;

  /// No description provided for @commonLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get commonLoadMore;

  /// No description provided for @prodLinesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage production lines and their specifications.'**
  String get prodLinesSubtitle;

  /// No description provided for @prodLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Production Lines'**
  String get prodLinesTitle;

  /// No description provided for @emptyProdLines.
  ///
  /// In en, this message translates to:
  /// **'No production lines yet'**
  String get emptyProdLines;

  /// No description provided for @prodLineName.
  ///
  /// In en, this message translates to:
  /// **'Line name'**
  String get prodLineName;

  /// No description provided for @prodLineDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get prodLineDescription;

  /// No description provided for @prodLineCreate.
  ///
  /// In en, this message translates to:
  /// **'Add Line'**
  String get prodLineCreate;

  /// No description provided for @prodLineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Line'**
  String get prodLineEdit;

  /// No description provided for @deleteLinePrefix.
  ///
  /// In en, this message translates to:
  /// **'Delete line'**
  String get deleteLinePrefix;

  /// No description provided for @productionAdjustStock.
  ///
  /// In en, this message translates to:
  /// **'Stock adjustment'**
  String get productionAdjustStock;

  /// No description provided for @productionAdjustIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get productionAdjustIncrease;

  /// No description provided for @productionAdjustDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get productionAdjustDecrease;

  /// No description provided for @productionAdjustReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Required: explain the reason for adjustment'**
  String get productionAdjustReasonHint;

  /// No description provided for @productionAdjustExceedsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Quantity exceeds available stock.'**
  String get productionAdjustExceedsAvailable;

  /// No description provided for @productionBatches.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get productionBatches;

  /// No description provided for @productionDowntimeHistory.
  ///
  /// In en, this message translates to:
  /// **'Downtime history'**
  String get productionDowntimeHistory;

  /// No description provided for @productionRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get productionRunning;

  /// No description provided for @productionMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get productionMinutesShort;

  /// No description provided for @productionNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items.'**
  String get productionNoItems;

  /// No description provided for @productionRequirementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Materials required by the active formula'**
  String get productionRequirementsSubtitle;

  /// No description provided for @productionSiloBalancesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stock currently available in production raw-material silos'**
  String get productionSiloBalancesSubtitle;

  /// No description provided for @productionBatchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finished batches recorded for this order'**
  String get productionBatchesSubtitle;

  /// No description provided for @productionDeliveriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Materials loaded into a silo'**
  String get productionDeliveriesSubtitle;

  /// No description provided for @productionConsumptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Consumption recorded against requirements'**
  String get productionConsumptionsSubtitle;

  /// No description provided for @productionDowntimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded production stops'**
  String get productionDowntimeSubtitle;

  /// No description provided for @productionNoSilos.
  ///
  /// In en, this message translates to:
  /// **'No silo balances are available for this order.'**
  String get productionNoSilos;

  /// No description provided for @productionNoBatches.
  ///
  /// In en, this message translates to:
  /// **'No finished batch has been received yet.'**
  String get productionNoBatches;

  /// No description provided for @productionNoDowntimes.
  ///
  /// In en, this message translates to:
  /// **'No downtime has been recorded yet.'**
  String get productionNoDowntimes;

  /// No description provided for @siloFill.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get siloFill;

  /// No description provided for @siloWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get siloWithdraw;

  /// No description provided for @siloHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get siloHistory;

  /// No description provided for @siloSelectOrder.
  ///
  /// In en, this message translates to:
  /// **'Choose a production order'**
  String get siloSelectOrder;

  /// No description provided for @siloKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get siloKg;

  /// No description provided for @siloCapacityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Capacity unspecified'**
  String get siloCapacityUnknown;

  /// No description provided for @siloReceiptLayer.
  ///
  /// In en, this message translates to:
  /// **'Raw receipt'**
  String get siloReceiptLayer;

  /// No description provided for @siloReworkLayer.
  ///
  /// In en, this message translates to:
  /// **'Rework'**
  String get siloReworkLayer;

  /// No description provided for @salesInvoicePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get salesInvoicePaid;

  /// No description provided for @salesInvoiceOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get salesInvoiceOutstanding;

  /// No description provided for @salesInvoiceCredits.
  ///
  /// In en, this message translates to:
  /// **'Credit notes'**
  String get salesInvoiceCredits;

  /// No description provided for @salesInvoiceSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share invoice PDF'**
  String get salesInvoiceSharePdf;

  /// No description provided for @salesInvoicePdfError.
  ///
  /// In en, this message translates to:
  /// **'Could not export the invoice.'**
  String get salesInvoicePdfError;

  /// No description provided for @siloReturnWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Return to warehouse'**
  String get siloReturnWarehouse;

  /// No description provided for @paymentCollect.
  ///
  /// In en, this message translates to:
  /// **'Record collection'**
  String get paymentCollect;

  /// No description provided for @paymentPaySupplier.
  ///
  /// In en, this message translates to:
  /// **'Pay supplier'**
  String get paymentPaySupplier;

  /// No description provided for @invoiceMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials: {names}'**
  String invoiceMaterials(String names);

  /// No description provided for @invoiceProducts.
  ///
  /// In en, this message translates to:
  /// **'Products: {names}'**
  String invoiceProducts(String names);

  /// No description provided for @accountsOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open invoice'**
  String get accountsOpenInvoice;

  /// No description provided for @paymentSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft payment'**
  String get paymentSaveDraft;

  /// No description provided for @paymentPost.
  ///
  /// In en, this message translates to:
  /// **'Post payment'**
  String get paymentPost;

  /// No description provided for @paymentPostConfirm.
  ///
  /// In en, this message translates to:
  /// **'Post this payment to the invoice?'**
  String get paymentPostConfirm;

  /// No description provided for @paymentDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft payment saved.'**
  String get paymentDraftSaved;

  /// No description provided for @paymentPosted.
  ///
  /// In en, this message translates to:
  /// **'Payment posted.'**
  String get paymentPosted;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get paymentBank;

  /// No description provided for @paymentCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get paymentCheque;

  /// No description provided for @paymentPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive payment amount.'**
  String get paymentPositiveAmount;

  /// No description provided for @siloDeliverySource.
  ///
  /// In en, this message translates to:
  /// **'Loading source'**
  String get siloDeliverySource;

  /// No description provided for @productionScaleImageOptional.
  ///
  /// In en, this message translates to:
  /// **'Scale image (optional)'**
  String get productionScaleImageOptional;

  /// No description provided for @productionSelectScaleImageOptional.
  ///
  /// In en, this message translates to:
  /// **'Select a scale image — optional, you can load without it'**
  String get productionSelectScaleImageOptional;

  /// No description provided for @siloSourceSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier: {name}'**
  String siloSourceSupplier(String name);

  /// No description provided for @siloSourceDate.
  ///
  /// In en, this message translates to:
  /// **'Receipt date: {date}'**
  String siloSourceDate(String date);

  /// No description provided for @siloSourceWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse: {name}'**
  String siloSourceWarehouse(String name);

  /// No description provided for @siloSourceBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch code: {code}'**
  String siloSourceBatch(String code);

  /// No description provided for @siloSourceLot.
  ///
  /// In en, this message translates to:
  /// **'Supplier lot: {lot}'**
  String siloSourceLot(String lot);

  /// No description provided for @siloSourceBags.
  ///
  /// In en, this message translates to:
  /// **'Available bags: {count}'**
  String siloSourceBags(String count);

  /// No description provided for @siloAvailableTons.
  ///
  /// In en, this message translates to:
  /// **'Available {quantity} ton'**
  String siloAvailableTons(String quantity);

  /// No description provided for @siloStockTons.
  ///
  /// In en, this message translates to:
  /// **'Stock {quantity} ton'**
  String siloStockTons(String quantity);

  /// No description provided for @siloRequiredTons.
  ///
  /// In en, this message translates to:
  /// **'Required {quantity} ton'**
  String siloRequiredTons(String quantity);

  /// No description provided for @siloCapacityTons.
  ///
  /// In en, this message translates to:
  /// **'Capacity {quantity} ton'**
  String siloCapacityTons(String quantity);

  /// No description provided for @siloVisualStock.
  ///
  /// In en, this message translates to:
  /// **'Current stock'**
  String get siloVisualStock;

  /// No description provided for @sharedSilo.
  ///
  /// In en, this message translates to:
  /// **'Shared silo'**
  String get sharedSilo;

  /// No description provided for @sharedSiloHint.
  ///
  /// In en, this message translates to:
  /// **'Show the same stock and allow consumption on all production lines.'**
  String get sharedSiloHint;

  /// No description provided for @siloVisualCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get siloVisualCapacity;

  /// No description provided for @dashboardLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get dashboardLive;

  /// No description provided for @dashboardLastSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Last available data'**
  String get dashboardLastSnapshot;

  /// No description provided for @dashboardUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String dashboardUpdated(String time);

  /// No description provided for @dashboardReceivingToday.
  ///
  /// In en, this message translates to:
  /// **'Raw receipts today'**
  String get dashboardReceivingToday;

  /// No description provided for @dashboardReceivingPending.
  ///
  /// In en, this message translates to:
  /// **'Receipts awaiting follow-up'**
  String get dashboardReceivingPending;

  /// No description provided for @dashboardProductionActive.
  ///
  /// In en, this message translates to:
  /// **'Active production orders'**
  String get dashboardProductionActive;

  /// No description provided for @dashboardProductionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Production orders completed today'**
  String get dashboardProductionCompleted;

  /// No description provided for @dashboardLabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending lab samples'**
  String get dashboardLabPending;

  /// No description provided for @dashboardLabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lab samples completed today'**
  String get dashboardLabCompleted;

  /// No description provided for @dashboardQualityDecisions.
  ///
  /// In en, this message translates to:
  /// **'Quality decisions today'**
  String get dashboardQualityDecisions;

  /// No description provided for @dashboardQuarantine.
  ///
  /// In en, this message translates to:
  /// **'Raw materials in quarantine'**
  String get dashboardQuarantine;

  /// No description provided for @dashboardSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales orders today'**
  String get dashboardSalesToday;

  /// No description provided for @dashboardSalesBulk.
  ///
  /// In en, this message translates to:
  /// **'Bulk raw-material sales today'**
  String get dashboardSalesBulk;

  /// No description provided for @dashboardSalesLoading.
  ///
  /// In en, this message translates to:
  /// **'Sales orders loading'**
  String get dashboardSalesLoading;

  /// No description provided for @dashboardSalesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Loadings completed today'**
  String get dashboardSalesCompleted;

  /// No description provided for @dashboardLoadingDiscrepancies.
  ///
  /// In en, this message translates to:
  /// **'Open loading discrepancies'**
  String get dashboardLoadingDiscrepancies;

  /// No description provided for @dashboardCriticalStock.
  ///
  /// In en, this message translates to:
  /// **'Raw stock at alert level'**
  String get dashboardCriticalStock;

  /// No description provided for @dashboardInventoryMovements.
  ///
  /// In en, this message translates to:
  /// **'Raw stock movements today'**
  String get dashboardInventoryMovements;

  /// No description provided for @dashboardPurchasesToday.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders today'**
  String get dashboardPurchasesToday;

  /// No description provided for @dashboardPurchasesPending.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders awaiting follow-up'**
  String get dashboardPurchasesPending;

  /// No description provided for @dashboardInvoiceDraft.
  ///
  /// In en, this message translates to:
  /// **'Awaiting posting'**
  String get dashboardInvoiceDraft;

  /// No description provided for @dashboardInvoiceCollection.
  ///
  /// In en, this message translates to:
  /// **'Balance due from customers'**
  String get dashboardInvoiceCollection;

  /// No description provided for @dashboardInvoicePayment.
  ///
  /// In en, this message translates to:
  /// **'Balance due to suppliers'**
  String get dashboardInvoicePayment;

  /// No description provided for @dashboardFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get dashboardFollowUp;

  /// No description provided for @dashboardOperations.
  ///
  /// In en, this message translates to:
  /// **'Operations today'**
  String get dashboardOperations;

  /// No description provided for @dashboardHealth.
  ///
  /// In en, this message translates to:
  /// **'Operational health score'**
  String get dashboardHealth;

  /// No description provided for @dashboardActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get dashboardActivity;

  /// No description provided for @dashboardProductionChart.
  ///
  /// In en, this message translates to:
  /// **'Planned and actual production'**
  String get dashboardProductionChart;

  /// No description provided for @dashboardSupplierChart.
  ///
  /// In en, this message translates to:
  /// **'Rejections by supplier'**
  String get dashboardSupplierChart;

  /// No description provided for @dashboardPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get dashboardPlanned;

  /// No description provided for @dashboardActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get dashboardActual;

  /// No description provided for @dashboardRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected receipts'**
  String get dashboardRejected;

  /// No description provided for @dashboardNoShortcuts.
  ///
  /// In en, this message translates to:
  /// **'This account has no sections available.'**
  String get dashboardNoShortcuts;

  /// No description provided for @productionActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Running and partially received orders'**
  String get productionActiveHint;

  /// No description provided for @prodMode.
  ///
  /// In en, this message translates to:
  /// **'Output type'**
  String get prodMode;

  /// No description provided for @prodPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get prodPacked;

  /// No description provided for @prodLoose.
  ///
  /// In en, this message translates to:
  /// **'Bulk'**
  String get prodLoose;

  /// No description provided for @prodReceiveLoose.
  ///
  /// In en, this message translates to:
  /// **'Receive bulk'**
  String get prodReceiveLoose;

  /// No description provided for @prodApproved.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get prodApproved;

  /// No description provided for @prodRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get prodRejected;

  /// No description provided for @prodHold.
  ///
  /// In en, this message translates to:
  /// **'Quarantined'**
  String get prodHold;

  /// No description provided for @prodHoldStore.
  ///
  /// In en, this message translates to:
  /// **'Quarantine warehouse'**
  String get prodHoldStore;

  /// No description provided for @prodMeasured.
  ///
  /// In en, this message translates to:
  /// **'Actual weight in kg (optional)'**
  String get prodMeasured;

  /// No description provided for @prodNoPacks.
  ///
  /// In en, this message translates to:
  /// **'Add an active package for this product first'**
  String get prodNoPacks;

  /// No description provided for @prodLossReason.
  ///
  /// In en, this message translates to:
  /// **'Approval reason for loss over 5%'**
  String get prodLossReason;

  /// No description provided for @prodGap.
  ///
  /// In en, this message translates to:
  /// **'Weight difference'**
  String get prodGap;

  /// No description provided for @prodOutput.
  ///
  /// In en, this message translates to:
  /// **'Recorded output'**
  String get prodOutput;

  /// No description provided for @prodInput.
  ///
  /// In en, this message translates to:
  /// **'Net consumption'**
  String get prodInput;

  /// No description provided for @prodPlan.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get prodPlan;

  /// No description provided for @prodStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get prodStopped;

  /// No description provided for @prodRun.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get prodRun;

  /// No description provided for @prodPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially received'**
  String get prodPartial;

  /// No description provided for @prodDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get prodDone;

  /// No description provided for @prodCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get prodCancelled;

  /// No description provided for @prodAborted.
  ///
  /// In en, this message translates to:
  /// **'Aborted'**
  String get prodAborted;

  /// No description provided for @prodBusy.
  ///
  /// In en, this message translates to:
  /// **'Line occupied by another order'**
  String get prodBusy;

  /// No description provided for @prodStartFirst.
  ///
  /// In en, this message translates to:
  /// **'Start the line to record consumption'**
  String get prodStartFirst;

  /// No description provided for @prodConsumeFirst.
  ///
  /// In en, this message translates to:
  /// **'Record consumption before receiving output'**
  String get prodConsumeFirst;

  /// No description provided for @prodReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting quality decision'**
  String get prodReview;

  /// No description provided for @prodLimit.
  ///
  /// In en, this message translates to:
  /// **'Closing requires consumption between 90% and 105% of plan'**
  String get prodLimit;

  /// No description provided for @prodRemain.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get prodRemain;

  /// No description provided for @prodSource.
  ///
  /// In en, this message translates to:
  /// **'Source silo'**
  String get prodSource;

  /// No description provided for @prodPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical stock'**
  String get prodPhysical;

  /// No description provided for @prodPending.
  ///
  /// In en, this message translates to:
  /// **'Complete the pending sample or enter a reason for excluding it'**
  String get prodPending;

  /// No description provided for @prodAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available to withdraw'**
  String get prodAvailable;

  /// No description provided for @prodNominal.
  ///
  /// In en, this message translates to:
  /// **'Nominal weight'**
  String get prodNominal;

  /// No description provided for @prodInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check quantity and required fields'**
  String get prodInvalid;

  /// No description provided for @prodCloseHint.
  ///
  /// In en, this message translates to:
  /// **'Production manager reviews the difference and closes the order'**
  String get prodCloseHint;

  /// No description provided for @prodEvents.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get prodEvents;

  /// No description provided for @prodNeedSilo.
  ///
  /// In en, this message translates to:
  /// **'Load this material into a silo on this line first'**
  String get prodNeedSilo;

  /// No description provided for @prodLoss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get prodLoss;

  /// No description provided for @prodReversible.
  ///
  /// In en, this message translates to:
  /// **'Reversible amount'**
  String get prodReversible;

  /// No description provided for @invFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter inventory'**
  String get invFilterTitle;

  /// No description provided for @invClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get invClearAll;

  /// No description provided for @invSupplierItems.
  ///
  /// In en, this message translates to:
  /// **'Items supplied by (stock across all suppliers)'**
  String get invSupplierItems;

  /// No description provided for @invWarehouseFilter.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get invWarehouseFilter;

  /// No description provided for @invApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get invApplyFilters;

  /// No description provided for @invRawSearch.
  ///
  /// In en, this message translates to:
  /// **'Search materials…'**
  String get invRawSearch;

  /// No description provided for @invProductSearch.
  ///
  /// In en, this message translates to:
  /// **'Search products…'**
  String get invProductSearch;

  /// No description provided for @viewApprovedFormula.
  ///
  /// In en, this message translates to:
  /// **'View approved formula'**
  String get viewApprovedFormula;

  /// No description provided for @viewPreviousFormula.
  ///
  /// In en, this message translates to:
  /// **'View previous version'**
  String get viewPreviousFormula;

  /// No description provided for @packQualityQueue.
  ///
  /// In en, this message translates to:
  /// **'Packing requests'**
  String get packQualityQueue;

  /// No description provided for @packQualityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No packed batches awaiting quality review'**
  String get packQualityEmpty;

  /// No description provided for @loadInvalidTons.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount within the balance, in whole packages'**
  String get loadInvalidTons;

  /// No description provided for @loadInvalidKg.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive weight with up to three decimal places'**
  String get loadInvalidKg;

  /// No description provided for @loadRemainingTons.
  ///
  /// In en, this message translates to:
  /// **'Remaining tons'**
  String get loadRemainingTons;

  /// No description provided for @whLoads.
  ///
  /// In en, this message translates to:
  /// **'Loads'**
  String get whLoads;

  /// No description provided for @gateRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw materials'**
  String get gateRaw;

  /// No description provided for @gateProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get gateProducts;

  /// No description provided for @gateIncoming.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get gateIncoming;

  /// No description provided for @gateBulk.
  ///
  /// In en, this message translates to:
  /// **'Bulk sales'**
  String get gateBulk;

  /// No description provided for @gateWaitStock.
  ///
  /// In en, this message translates to:
  /// **'Waiting for warehouse'**
  String get gateWaitStock;

  /// No description provided for @gateWaitVehicle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for gate entry or exit'**
  String get gateWaitVehicle;

  /// No description provided for @whProducts.
  ///
  /// In en, this message translates to:
  /// **'Finished goods'**
  String get whProducts;

  /// No description provided for @whRaw.
  ///
  /// In en, this message translates to:
  /// **'Bulk materials'**
  String get whRaw;

  /// No description provided for @whHistory.
  ///
  /// In en, this message translates to:
  /// **'Receipt history'**
  String get whHistory;

  /// No description provided for @whPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting receipt'**
  String get whPending;

  /// No description provided for @whNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt number'**
  String get whNumber;

  /// No description provided for @whLot.
  ///
  /// In en, this message translates to:
  /// **'Lot number'**
  String get whLot;

  /// No description provided for @whAccepted.
  ///
  /// In en, this message translates to:
  /// **'Approved bags'**
  String get whAccepted;

  /// No description provided for @whReceived.
  ///
  /// In en, this message translates to:
  /// **'Bags received'**
  String get whReceived;

  /// No description provided for @whEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests here'**
  String get whEmpty;

  /// No description provided for @whArrive.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get whArrive;

  /// No description provided for @whLoad.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get whLoad;

  /// No description provided for @whWeigh.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get whWeigh;

  /// No description provided for @whExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get whExit;

  /// No description provided for @whArriveAction.
  ///
  /// In en, this message translates to:
  /// **'Record arrival and confirm order'**
  String get whArriveAction;

  /// No description provided for @whSource.
  ///
  /// In en, this message translates to:
  /// **'Loading source'**
  String get whSource;

  /// No description provided for @whLoadAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm loading from this source'**
  String get whLoadAction;

  /// No description provided for @whExitAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm exit and draft invoice'**
  String get whExitAction;

  /// No description provided for @whSaveWeight.
  ///
  /// In en, this message translates to:
  /// **'Save weight and photo'**
  String get whSaveWeight;

  /// No description provided for @whNet.
  ///
  /// In en, this message translates to:
  /// **'Net scale weight (kg)'**
  String get whNet;

  /// No description provided for @whMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get whMore;

  /// No description provided for @whWaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting warehouse'**
  String get whWaiting;

  /// No description provided for @whInvalidCount.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole bag count'**
  String get whInvalidCount;

  /// No description provided for @whComplete.
  ///
  /// In en, this message translates to:
  /// **'Vehicle dispatched'**
  String get whComplete;

  /// No description provided for @whAction.
  ///
  /// In en, this message translates to:
  /// **'Continue dispatch'**
  String get whAction;

  /// No description provided for @whReceiveAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get whReceiveAction;

  /// No description provided for @whFailed.
  ///
  /// In en, this message translates to:
  /// **'Check the details and refresh before retrying'**
  String get whFailed;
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
