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
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Yaman Hybrid'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @workOrders.
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get workOrders;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicles;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Yaman Hybrid'**
  String get welcomeMessage;

  /// No description provided for @workOrderListPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No work orders found. Start by adding a new one!'**
  String get workOrderListPlaceholder;

  /// No description provided for @addNewWorkOrder.
  ///
  /// In en, this message translates to:
  /// **'Add New Work Order'**
  String get addNewWorkOrder;

  /// No description provided for @customerListPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No customers found. Add your first customer!'**
  String get customerListPlaceholder;

  /// No description provided for @addNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add New Customer'**
  String get addNewCustomer;

  /// No description provided for @vehicleListPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No vehicles found. Add a vehicle to get started!'**
  String get vehicleListPlaceholder;

  /// No description provided for @addNewVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add New Vehicle'**
  String get addNewVehicle;

  /// No description provided for @chatPagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Start a new conversation or check your existing chats.'**
  String get chatPagePlaceholder;

  /// No description provided for @aiChatbot.
  ///
  /// In en, this message translates to:
  /// **'AI Chatbot'**
  String get aiChatbot;

  /// No description provided for @reportsPagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'View your business metrics and performance reports.'**
  String get reportsPagePlaceholder;

  /// No description provided for @viewDetailedReports.
  ///
  /// In en, this message translates to:
  /// **'View Detailed Reports'**
  String get viewDetailedReports;

  /// No description provided for @goToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to Dashboard'**
  String get goToDashboard;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @part.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get part;

  /// No description provided for @taskListPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No tasks found for this work order.'**
  String get taskListPlaceholder;

  /// No description provided for @partListPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'No parts used for this task.'**
  String get partListPlaceholder;

  /// No description provided for @addNewTask.
  ///
  /// In en, this message translates to:
  /// **'Add New Task'**
  String get addNewTask;

  /// No description provided for @addNewPart.
  ///
  /// In en, this message translates to:
  /// **'Add New Part'**
  String get addNewPart;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Login Offline'**
  String get offlineMode;

  /// No description provided for @loginWithBiometric.
  ///
  /// In en, this message translates to:
  /// **'Login with Biometric'**
  String get loginWithBiometric;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get register;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'⚠️ You are not connected to the internet'**
  String get noInternet;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @offlineLoginAs.
  ///
  /// In en, this message translates to:
  /// **'Login offline as'**
  String get offlineLoginAs;

  /// No description provided for @noStoredAccount.
  ///
  /// In en, this message translates to:
  /// **'No stored account available for offline login'**
  String get noStoredAccount;

  /// No description provided for @noStoredAccountBiometric.
  ///
  /// In en, this message translates to:
  /// **'No saved data available for biometric authentication'**
  String get noStoredAccountBiometric;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid login credentials'**
  String get invalidCredentials;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @offlineLoginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Offline login successful'**
  String get offlineLoginSuccess;

  /// No description provided for @offlineLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Offline login failed'**
  String get offlineLoginFailed;

  /// No description provided for @biometricCancelled.
  ///
  /// In en, this message translates to:
  /// **'Authentication cancelled'**
  String get biometricCancelled;

  /// No description provided for @biometricLocked.
  ///
  /// In en, this message translates to:
  /// **'Biometric is temporarily locked. Please try again later'**
  String get biometricLocked;

  /// No description provided for @biometricNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No biometrics enrolled on this device'**
  String get biometricNotEnrolled;

  /// No description provided for @biometricNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric is not available on this device'**
  String get biometricNotAvailable;

  /// No description provided for @biometricFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication failed'**
  String get biometricFailed;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Please use your biometric to login'**
  String get biometricReason;

  /// No description provided for @biometricSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login with biometric successful'**
  String get biometricSuccess;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your username'**
  String get usernameRequired;

  /// No description provided for @usernameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameMinLength;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @forgotPasswordDisabled.
  ///
  /// In en, this message translates to:
  /// **'This option is currently disabled in Mock mode'**
  String get forgotPasswordDisabled;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get registerTitle;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get createNewAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get fullNameRequired;

  /// No description provided for @fullNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get fullNameMinLength;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get emailInvalid;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at least 9 digits'**
  String get phoneInvalid;

  /// No description provided for @passwordConfirmRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get passwordConfirmRequired;

  /// No description provided for @passwordsNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsNotMatch;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully! Please log in'**
  String get registrationSuccess;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get registrationFailed;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New Customer'**
  String get newCustomer;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @totalWorkOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Work Orders'**
  String get totalWorkOrders;

  /// No description provided for @completedWorkOrders.
  ///
  /// In en, this message translates to:
  /// **'Completed Work Orders'**
  String get completedWorkOrders;

  /// No description provided for @totalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total Customers'**
  String get totalCustomers;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// No description provided for @newWorkOrder.
  ///
  /// In en, this message translates to:
  /// **'New Work Order'**
  String get newWorkOrder;

  /// No description provided for @make.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get make;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @mileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get mileage;

  /// No description provided for @gasoline.
  ///
  /// In en, this message translates to:
  /// **'Gasoline'**
  String get gasoline;

  /// No description provided for @diesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get diesel;

  /// No description provided for @hybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get hybrid;

  /// No description provided for @electric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get electric;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerName;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @newVehicle.
  ///
  /// In en, this message translates to:
  /// **'New Vehicle'**
  String get newVehicle;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Code'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your email'**
  String get otpSubtitle;

  /// No description provided for @otpPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get otpPlaceholder;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} seconds'**
  String resendIn(int seconds);

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Code has expired. Please request a new one'**
  String get codeExpired;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid code. Please try again'**
  String get invalidCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent successfully'**
  String get codeSent;

  /// No description provided for @resendSuccess.
  ///
  /// In en, this message translates to:
  /// **'New code sent successfully'**
  String get resendSuccess;

  /// No description provided for @resendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to resend code'**
  String get resendFailed;

  /// No description provided for @verificationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email verified successfully'**
  String get verificationSuccess;

  /// No description provided for @verificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification failed. Please try again'**
  String get verificationFailed;

  /// No description provided for @roleSelection.
  ///
  /// In en, this message translates to:
  /// **'Role Selection'**
  String get roleSelection;

  /// No description provided for @selectYourRole.
  ///
  /// In en, this message translates to:
  /// **'Select Your Role'**
  String get selectYourRole;

  /// No description provided for @selectRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Please select an appropriate role to access the system\'s dedicated features'**
  String get selectRoleDescription;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @clientDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive services, track progress, and provide feedback'**
  String get clientDescription;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @salesDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage quotes, contracts, and sales with customers'**
  String get salesDescription;

  /// No description provided for @engineer.
  ///
  /// In en, this message translates to:
  /// **'Engineer'**
  String get engineer;

  /// No description provided for @engineerDescription.
  ///
  /// In en, this message translates to:
  /// **'Execute services, technical tasks, and submit reports'**
  String get engineerDescription;

  /// No description provided for @supervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get supervisor;

  /// No description provided for @supervisorDescription.
  ///
  /// In en, this message translates to:
  /// **'Oversee team and verify work quality'**
  String get supervisorDescription;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get admin;

  /// No description provided for @adminDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage users, system, permissions, and comprehensive reports'**
  String get adminDescription;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @roleSelectedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Role selected successfully'**
  String get roleSelectedSuccess;

  /// No description provided for @pleaseSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Please select a role first'**
  String get pleaseSelectRole;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @activeTasks.
  ///
  /// In en, this message translates to:
  /// **'Active Tasks'**
  String get activeTasks;

  /// No description provided for @ongoingTasks.
  ///
  /// In en, this message translates to:
  /// **'Ongoing tasks'**
  String get ongoingTasks;

  /// No description provided for @vehiclesUnderMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Vehicles Under Maintenance'**
  String get vehiclesUnderMaintenance;

  /// No description provided for @underMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Under maintenance'**
  String get underMaintenance;

  /// No description provided for @lateTasks.
  ///
  /// In en, this message translates to:
  /// **'Late Tasks'**
  String get lateTasks;

  /// No description provided for @overdueDeadline.
  ///
  /// In en, this message translates to:
  /// **'Overdue deadline'**
  String get overdueDeadline;

  /// No description provided for @todayRevenue.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Revenue'**
  String get todayRevenue;

  /// No description provided for @totalToday.
  ///
  /// In en, this message translates to:
  /// **'Total today'**
  String get totalToday;

  /// No description provided for @totalEngineers.
  ///
  /// In en, this message translates to:
  /// **'Total Engineers'**
  String get totalEngineers;

  /// No description provided for @activeEngineers.
  ///
  /// In en, this message translates to:
  /// **'Active engineers'**
  String get activeEngineers;

  /// No description provided for @completedInspections.
  ///
  /// In en, this message translates to:
  /// **'Completed Inspections'**
  String get completedInspections;

  /// No description provided for @todayInspections.
  ///
  /// In en, this message translates to:
  /// **'Today\'s inspections'**
  String get todayInspections;

  /// No description provided for @pendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending Approvals'**
  String get pendingApprovals;

  /// No description provided for @awaitingFinal.
  ///
  /// In en, this message translates to:
  /// **'Awaiting final check'**
  String get awaitingFinal;

  /// No description provided for @readyForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Ready for Delivery'**
  String get readyForDelivery;

  /// No description provided for @readyDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Ready Deliveries'**
  String get readyDeliveries;

  /// No description provided for @performanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Performance Summary'**
  String get performanceSummary;

  /// No description provided for @monthlyRevenue.
  ///
  /// In en, this message translates to:
  /// **'Monthly Total Revenue'**
  String get monthlyRevenue;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// No description provided for @customerSatisfaction.
  ///
  /// In en, this message translates to:
  /// **'Customer Satisfaction'**
  String get customerSatisfaction;

  /// No description provided for @detailedReports.
  ///
  /// In en, this message translates to:
  /// **'View Detailed Reports'**
  String get detailedReports;

  /// No description provided for @finalInspections.
  ///
  /// In en, this message translates to:
  /// **'Final Inspections'**
  String get finalInspections;

  /// No description provided for @vehiclesAwaitingInspection.
  ///
  /// In en, this message translates to:
  /// **'Vehicles Awaiting Inspection'**
  String get vehiclesAwaitingInspection;

  /// No description provided for @remainingInspectionsToday.
  ///
  /// In en, this message translates to:
  /// **'Remaining Inspections Today'**
  String get remainingInspectionsToday;

  /// No description provided for @averageInspectionTime.
  ///
  /// In en, this message translates to:
  /// **'Average Inspection Time'**
  String get averageInspectionTime;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @myTasksToday.
  ///
  /// In en, this message translates to:
  /// **'My Tasks Today'**
  String get myTasksToday;

  /// No description provided for @assignedTasks.
  ///
  /// In en, this message translates to:
  /// **'Assigned tasks'**
  String get assignedTasks;

  /// No description provided for @completionPercentage.
  ///
  /// In en, this message translates to:
  /// **'Completion percentage'**
  String get completionPercentage;

  /// No description provided for @vehiclesReadyDelivery.
  ///
  /// In en, this message translates to:
  /// **'Vehicles Ready for Delivery'**
  String get vehiclesReadyDelivery;

  /// No description provided for @awaitingCustomerPickup.
  ///
  /// In en, this message translates to:
  /// **'Awaiting customer pickup'**
  String get awaitingCustomerPickup;

  /// No description provided for @myVehicleStatus.
  ///
  /// In en, this message translates to:
  /// **'My Vehicle Status'**
  String get myVehicleStatus;

  /// No description provided for @vehicleCurrentStatus.
  ///
  /// In en, this message translates to:
  /// **'Your current vehicle status'**
  String get vehicleCurrentStatus;

  /// No description provided for @remainingServices.
  ///
  /// In en, this message translates to:
  /// **'Remaining services'**
  String get remainingServices;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Vehicle Maintenance System'**
  String get welcomeBack;

  /// No description provided for @yourRole.
  ///
  /// In en, this message translates to:
  /// **'Your role:'**
  String get yourRole;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @viewAllInspections.
  ///
  /// In en, this message translates to:
  /// **'View All Inspections'**
  String get viewAllInspections;

  /// No description provided for @startNewInspection.
  ///
  /// In en, this message translates to:
  /// **'Start New Inspection'**
  String get startNewInspection;

  /// No description provided for @viewAssignedTasks.
  ///
  /// In en, this message translates to:
  /// **'View Assigned Tasks'**
  String get viewAssignedTasks;

  /// No description provided for @submitTaskCompletion.
  ///
  /// In en, this message translates to:
  /// **'Submit Task Completion'**
  String get submitTaskCompletion;

  /// No description provided for @manageSalesQuotes.
  ///
  /// In en, this message translates to:
  /// **'Manage Sales Quotes'**
  String get manageSalesQuotes;

  /// No description provided for @trackVehicleStatus.
  ///
  /// In en, this message translates to:
  /// **'Track Vehicle Status'**
  String get trackVehicleStatus;

  /// No description provided for @manageSystem.
  ///
  /// In en, this message translates to:
  /// **'Manage System'**
  String get manageSystem;

  /// No description provided for @generateReports.
  ///
  /// In en, this message translates to:
  /// **'Generate Reports'**
  String get generateReports;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'System Settings'**
  String get systemSettings;

  /// No description provided for @navigationDrawer.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigationDrawer;

  /// No description provided for @inspections.
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get inspections;

  /// No description provided for @serviceHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get serviceHistory;

  /// No description provided for @recentActivities.
  ///
  /// In en, this message translates to:
  /// **'Recent Activities'**
  String get recentActivities;

  /// No description provided for @statusAlerts.
  ///
  /// In en, this message translates to:
  /// **'Status Alerts'**
  String get statusAlerts;

  /// No description provided for @noActivities.
  ///
  /// In en, this message translates to:
  /// **'No activities available'**
  String get noActivities;

  /// No description provided for @inspectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Inspection Completed'**
  String get inspectionCompleted;

  /// No description provided for @inspectionCompletedDesc.
  ///
  /// In en, this message translates to:
  /// **'Vehicle inspection completed successfully'**
  String get inspectionCompletedDesc;

  /// No description provided for @vehicleDelivered.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Delivered'**
  String get vehicleDelivered;

  /// No description provided for @vehicleDeliveredDesc.
  ///
  /// In en, this message translates to:
  /// **'Vehicle delivered to customer'**
  String get vehicleDeliveredDesc;

  /// No description provided for @newTaskAssigned.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get newTaskAssigned;

  /// No description provided for @newTaskAssignedDesc.
  ///
  /// In en, this message translates to:
  /// **'New maintenance task assigned'**
  String get newTaskAssignedDesc;

  /// No description provided for @inspectionApproved.
  ///
  /// In en, this message translates to:
  /// **'Inspection Approved'**
  String get inspectionApproved;

  /// No description provided for @inspectionApprovedDesc.
  ///
  /// In en, this message translates to:
  /// **'Inspection results approved'**
  String get inspectionApprovedDesc;

  /// No description provided for @maintenanceCompleted.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Service'**
  String get maintenanceCompleted;

  /// No description provided for @maintenanceCompletedDesc.
  ///
  /// In en, this message translates to:
  /// **'Routine maintenance service completed'**
  String get maintenanceCompletedDesc;

  /// No description provided for @overdueTasks.
  ///
  /// In en, this message translates to:
  /// **'Overdue Tasks'**
  String get overdueTasks;

  /// No description provided for @overdueTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'There are 3 tasks past their deadline'**
  String get overdueTasksDesc;

  /// No description provided for @viewTasks.
  ///
  /// In en, this message translates to:
  /// **'View Tasks'**
  String get viewTasks;

  /// No description provided for @routineServiceNeeded.
  ///
  /// In en, this message translates to:
  /// **'Routine Service'**
  String get routineServiceNeeded;

  /// No description provided for @routineServiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Vehicle needs routine maintenance'**
  String get routineServiceDesc;

  /// No description provided for @scheduleService.
  ///
  /// In en, this message translates to:
  /// **'Schedule Service'**
  String get scheduleService;

  /// No description provided for @inactiveEngineers.
  ///
  /// In en, this message translates to:
  /// **'Inactive Engineers'**
  String get inactiveEngineers;

  /// No description provided for @inactiveEngineersDesc.
  ///
  /// In en, this message translates to:
  /// **'Number of active engineers decreased to 12'**
  String get inactiveEngineersDesc;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @pendingQuotes.
  ///
  /// In en, this message translates to:
  /// **'Pending Quotes'**
  String get pendingQuotes;

  /// No description provided for @pendingQuotesDesc.
  ///
  /// In en, this message translates to:
  /// **'You have 5 quotes awaiting approval'**
  String get pendingQuotesDesc;

  /// No description provided for @viewQuotes.
  ///
  /// In en, this message translates to:
  /// **'View Quotes'**
  String get viewQuotes;

  /// No description provided for @vehicleReady.
  ///
  /// In en, this message translates to:
  /// **'Your Vehicle is Ready'**
  String get vehicleReady;

  /// No description provided for @vehicleReadyDesc.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle maintenance is complete and ready for pickup'**
  String get vehicleReadyDesc;

  /// No description provided for @confirmPickup.
  ///
  /// In en, this message translates to:
  /// **'Confirm Pickup'**
  String get confirmPickup;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes ago'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String hoursAgo(int hours);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysAgo(int days);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
