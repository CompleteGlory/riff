// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Google signed you in but didn't return a sign-in token. This is a configuration problem on our side, not something you did.`
  String get googleSignInNoToken {
    return Intl.message(
      'Google signed you in but didn\'t return a sign-in token. This is a configuration problem on our side, not something you did.',
      name: 'googleSignInNoToken',
      desc: '',
      args: [],
    );
  }

  /// `Sign-in failed: {reason}`
  String signInFailedWithReason(Object reason) {
    return Intl.message(
      'Sign-in failed: $reason',
      name: 'signInFailedWithReason',
      desc: '',
      args: [reason],
    );
  }

  /// `Continue with Apple`
  String get continueWithApple {
    return Intl.message(
      'Continue with Apple',
      name: 'continueWithApple',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't sign in with Apple`
  String get appleSignInFailed {
    return Intl.message(
      'Couldn\'t sign in with Apple',
      name: 'appleSignInFailed',
      desc: '',
      args: [],
    );
  }

  /// `Riff`
  String get appTitle {
    return Intl.message('Riff', name: 'appTitle', desc: '', args: []);
  }

  /// `Define Yourself\nin Your Unique Way.`
  String get defineYourself {
    return Intl.message(
      'Define Yourself\nin Your Unique Way.',
      name: 'defineYourself',
      desc: '',
      args: [],
    );
  }

  /// `Share your sound. Find your people.`
  String get shareYourSound {
    return Intl.message(
      'Share your sound. Find your people.',
      name: 'shareYourSound',
      desc: '',
      args: [],
    );
  }

  /// `Get Started`
  String get getStarted {
    return Intl.message('Get Started', name: 'getStarted', desc: '', args: []);
  }

  /// `Log in to your account`
  String get loginTitle {
    return Intl.message(
      'Log in to your account',
      name: 'loginTitle',
      desc: '',
      args: [],
    );
  }

  /// `It's great to see you again!`
  String get itsGreatToSeeYouAgain {
    return Intl.message(
      'It\'s great to see you again!',
      name: 'itsGreatToSeeYouAgain',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get emailLabel {
    return Intl.message('Email', name: 'emailLabel', desc: '', args: []);
  }

  /// `Enter your email address`
  String get enterYourEmailAddress {
    return Intl.message(
      'Enter your email address',
      name: 'enterYourEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get passwordLabel {
    return Intl.message('Password', name: 'passwordLabel', desc: '', args: []);
  }

  /// `Enter your password`
  String get enterYourPassword {
    return Intl.message(
      'Enter your password',
      name: 'enterYourPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email address`
  String get pleaseEnterValidEmail {
    return Intl.message(
      'Please enter a valid email address',
      name: 'pleaseEnterValidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Password is required`
  String get passwordIsRequired {
    return Intl.message(
      'Password is required',
      name: 'passwordIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 8 characters`
  String get passwordMinLength {
    return Intl.message(
      'Password must be at least 8 characters',
      name: 'passwordMinLength',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get loginBtn {
    return Intl.message('Login', name: 'loginBtn', desc: '', args: []);
  }

  /// `Forgot your Password?`
  String get forgotYourPassword {
    return Intl.message(
      'Forgot your Password?',
      name: 'forgotYourPassword',
      desc: '',
      args: [],
    );
  }

  /// `Reset your password`
  String get resetYourPassword {
    return Intl.message(
      'Reset your password',
      name: 'resetYourPassword',
      desc: '',
      args: [],
    );
  }

  /// `Or`
  String get orDivider {
    return Intl.message('Or', name: 'orDivider', desc: '', args: []);
  }

  /// `Continue with Google`
  String get continueWithGoogle {
    return Intl.message(
      'Continue with Google',
      name: 'continueWithGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Signing in…`
  String get signingIn {
    return Intl.message('Signing in…', name: 'signingIn', desc: '', args: []);
  }

  /// `Don't have an account?`
  String get dontHaveAnAccount {
    return Intl.message(
      'Don\'t have an account?',
      name: 'dontHaveAnAccount',
      desc: '',
      args: [],
    );
  }

  /// `Join`
  String get joinBtn {
    return Intl.message('Join', name: 'joinBtn', desc: '', args: []);
  }

  /// `Create an account`
  String get createAnAccount {
    return Intl.message(
      'Create an account',
      name: 'createAnAccount',
      desc: '',
      args: [],
    );
  }

  /// `Let's create your account.`
  String get letsCreateYourAccount {
    return Intl.message(
      'Let\'s create your account.',
      name: 'letsCreateYourAccount',
      desc: '',
      args: [],
    );
  }

  /// `Full Name`
  String get fullName {
    return Intl.message('Full Name', name: 'fullName', desc: '', args: []);
  }

  /// `Enter your full name`
  String get enterYourFullName {
    return Intl.message(
      'Enter your full name',
      name: 'enterYourFullName',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get userName {
    return Intl.message('Username', name: 'userName', desc: '', args: []);
  }

  /// `Enter your username`
  String get enterYourUserName {
    return Intl.message(
      'Enter your username',
      name: 'enterYourUserName',
      desc: '',
      args: [],
    );
  }

  /// `This field is required`
  String get thisFieldIsRequired {
    return Intl.message(
      'This field is required',
      name: 'thisFieldIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Create An Account`
  String get createAnAccountBtn {
    return Intl.message(
      'Create An Account',
      name: 'createAnAccountBtn',
      desc: '',
      args: [],
    );
  }

  /// `By signing up you are accepting our`
  String get bySigningUpAccepting {
    return Intl.message(
      'By signing up you are accepting our',
      name: 'bySigningUpAccepting',
      desc: '',
      args: [],
    );
  }

  /// `Terms and conditions.`
  String get termsAndConditions {
    return Intl.message(
      'Terms and conditions.',
      name: 'termsAndConditions',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account?`
  String get alreadyHaveAnAccount {
    return Intl.message(
      'Already have an account?',
      name: 'alreadyHaveAnAccount',
      desc: '',
      args: [],
    );
  }

  /// `Log in`
  String get loginLink {
    return Intl.message('Log in', name: 'loginLink', desc: '', args: []);
  }

  /// `Forgot Password`
  String get forgotPasswordTitle {
    return Intl.message(
      'Forgot Password',
      name: 'forgotPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter your email for the verification process. We will send a 6-digit code to your email.`
  String get forgotPasswordSubtitle {
    return Intl.message(
      'Enter your email for the verification process. We will send a 6-digit code to your email.',
      name: 'forgotPasswordSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Send Code`
  String get sendCodeBtn {
    return Intl.message('Send Code', name: 'sendCodeBtn', desc: '', args: []);
  }

  /// `Enter 6 digit code that you've received on your email address.`
  String get enterCodeSubtitle {
    return Intl.message(
      'Enter 6 digit code that you\'ve received on your email address.',
      name: 'enterCodeSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get continueBtn {
    return Intl.message('Continue', name: 'continueBtn', desc: '', args: []);
  }

  /// `Resend code`
  String get resendCode {
    return Intl.message('Resend code', name: 'resendCode', desc: '', args: []);
  }

  /// `Reset Password`
  String get resetPasswordTitle {
    return Intl.message(
      'Reset Password',
      name: 'resetPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Set the new password for your account so you can login and access all the features.`
  String get resetPasswordSubtitle {
    return Intl.message(
      'Set the new password for your account so you can login and access all the features.',
      name: 'resetPasswordSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPasswordBtn {
    return Intl.message(
      'Reset Password',
      name: 'resetPasswordBtn',
      desc: '',
      args: [],
    );
  }

  /// `Enter your new password`
  String get enterNewPassword {
    return Intl.message(
      'Enter your new password',
      name: 'enterNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Confirm your new password`
  String get confirmNewPassword {
    return Intl.message(
      'Confirm your new password',
      name: 'confirmNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a password`
  String get pleaseEnterPassword {
    return Intl.message(
      'Please enter a password',
      name: 'pleaseEnterPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please confirm your password`
  String get pleaseConfirmPassword {
    return Intl.message(
      'Please confirm your password',
      name: 'pleaseConfirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordsDoNotMatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordsDoNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `Success!`
  String get successTitle {
    return Intl.message('Success!', name: 'successTitle', desc: '', args: []);
  }

  /// `Password updated successfully.\nPlease login to continue.`
  String get passwordUpdatedSuccessfully {
    return Intl.message(
      'Password updated successfully.\nPlease login to continue.',
      name: 'passwordUpdatedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `Proceed to Login`
  String get proceedToLogin {
    return Intl.message(
      'Proceed to Login',
      name: 'proceedToLogin',
      desc: '',
      args: [],
    );
  }

  /// `Try Again`
  String get tryAgainBtn {
    return Intl.message('Try Again', name: 'tryAgainBtn', desc: '', args: []);
  }

  /// `Step 1 of 2`
  String get step1Of2 {
    return Intl.message('Step 1 of 2', name: 'step1Of2', desc: '', args: []);
  }

  /// `Select the instruments you play.\nPick as many as you like.`
  String get selectInstruments {
    return Intl.message(
      'Select the instruments you play.\nPick as many as you like.',
      name: 'selectInstruments',
      desc: '',
      args: [],
    );
  }

  /// `Step 2 of 2`
  String get step2Of2 {
    return Intl.message('Step 2 of 2', name: 'step2Of2', desc: '', args: []);
  }

  /// `Select the genres you love.\nThis helps us find your people.`
  String get selectGenres {
    return Intl.message(
      'Select the genres you love.\nThis helps us find your people.',
      name: 'selectGenres',
      desc: '',
      args: [],
    );
  }

  /// `Skip`
  String get skipBtn {
    return Intl.message('Skip', name: 'skipBtn', desc: '', args: []);
  }

  /// `Skip for now`
  String get skipForNow {
    return Intl.message('Skip for now', name: 'skipForNow', desc: '', args: []);
  }

  /// `Help your friends recognise you.\nYou can always change this later.`
  String get helpFriendsRecogniseYou {
    return Intl.message(
      'Help your friends recognise you.\nYou can always change this later.',
      name: 'helpFriendsRecogniseYou',
      desc: '',
      args: [],
    );
  }

  /// `Change photo`
  String get changePhoto {
    return Intl.message(
      'Change photo',
      name: 'changePhoto',
      desc: '',
      args: [],
    );
  }

  /// `Choose from gallery`
  String get chooseFromGallery {
    return Intl.message(
      'Choose from gallery',
      name: 'chooseFromGallery',
      desc: '',
      args: [],
    );
  }

  /// `Saving…`
  String get savingBtn {
    return Intl.message('Saving…', name: 'savingBtn', desc: '', args: []);
  }

  /// `Save & Continue`
  String get saveAndContinue {
    return Intl.message(
      'Save & Continue',
      name: 'saveAndContinue',
      desc: '',
      args: [],
    );
  }

  /// `Follow artists and musicians to fill your feed.`
  String get followArtistsToFillFeed {
    return Intl.message(
      'Follow artists and musicians to fill your feed.',
      name: 'followArtistsToFillFeed',
      desc: '',
      args: [],
    );
  }

  /// `No suggestions yet`
  String get noSuggestionsYet {
    return Intl.message(
      'No suggestions yet',
      name: 'noSuggestionsYet',
      desc: '',
      args: [],
    );
  }

  /// `Following`
  String get followingStatus {
    return Intl.message(
      'Following',
      name: 'followingStatus',
      desc: '',
      args: [],
    );
  }

  /// `Follow`
  String get followBtn {
    return Intl.message('Follow', name: 'followBtn', desc: '', args: []);
  }

  /// `Your music social feed`
  String get yourMusicSocialFeed {
    return Intl.message(
      'Your music social feed',
      name: 'yourMusicSocialFeed',
      desc: '',
      args: [],
    );
  }

  /// `App Settings`
  String get settingsDrawer {
    return Intl.message(
      'App Settings',
      name: 'settingsDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Appearance & language`
  String get privacyAppearance {
    return Intl.message(
      'Appearance & language',
      name: 'privacyAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Account Settings`
  String get accountSettingsDrawer {
    return Intl.message(
      'Account Settings',
      name: 'accountSettingsDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Privacy, password & security`
  String get accountSettingsSub {
    return Intl.message(
      'Privacy, password & security',
      name: 'accountSettingsSub',
      desc: '',
      args: [],
    );
  }

  /// `Account Settings`
  String get accountSettingsTitle {
    return Intl.message(
      'Account Settings',
      name: 'accountSettingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get changePasswordTitle {
    return Intl.message(
      'Change Password',
      name: 'changePasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get changePasswordTile {
    return Intl.message(
      'Change Password',
      name: 'changePasswordTile',
      desc: '',
      args: [],
    );
  }

  /// `Update your account password`
  String get changePasswordSub {
    return Intl.message(
      'Update your account password',
      name: 'changePasswordSub',
      desc: '',
      args: [],
    );
  }

  /// `Current Password`
  String get currentPasswordLabel {
    return Intl.message(
      'Current Password',
      name: 'currentPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter your current password`
  String get currentPasswordHint {
    return Intl.message(
      'Enter your current password',
      name: 'currentPasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get newPasswordLabel {
    return Intl.message(
      'New Password',
      name: 'newPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter your new password`
  String get newPasswordHint {
    return Intl.message(
      'Enter your new password',
      name: 'newPasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `Confirm New Password`
  String get confirmNewPasswordLabel {
    return Intl.message(
      'Confirm New Password',
      name: 'confirmNewPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Re-enter your new password`
  String get confirmNewPasswordHint {
    return Intl.message(
      'Re-enter your new password',
      name: 'confirmNewPasswordHint',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get changePasswordBtn {
    return Intl.message(
      'Change Password',
      name: 'changePasswordBtn',
      desc: '',
      args: [],
    );
  }

  /// `Password changed successfully!`
  String get passwordChangedSuccess {
    return Intl.message(
      'Password changed successfully!',
      name: 'passwordChangedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Failed to change password. Please try again.`
  String get passwordChangedFailure {
    return Intl.message(
      'Failed to change password. Please try again.',
      name: 'passwordChangedFailure',
      desc: '',
      args: [],
    );
  }

  /// `Current password is incorrect`
  String get wrongCurrentPassword {
    return Intl.message(
      'Current password is incorrect',
      name: 'wrongCurrentPassword',
      desc: '',
      args: [],
    );
  }

  /// `App Settings`
  String get appSettingsTitle {
    return Intl.message(
      'App Settings',
      name: 'appSettingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Report a Bug`
  String get reportABugDrawer {
    return Intl.message(
      'Report a Bug',
      name: 'reportABugDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Help us fix issues`
  String get helpUsFixIssues {
    return Intl.message(
      'Help us fix issues',
      name: 'helpUsFixIssues',
      desc: '',
      args: [],
    );
  }

  /// `Request a Feature`
  String get requestAFeatureDrawer {
    return Intl.message(
      'Request a Feature',
      name: 'requestAFeatureDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Share your ideas`
  String get shareYourIdeas {
    return Intl.message(
      'Share your ideas',
      name: 'shareYourIdeas',
      desc: '',
      args: [],
    );
  }

  /// `Log out`
  String get logOut {
    return Intl.message('Log out', name: 'logOut', desc: '', args: []);
  }

  /// `Settings`
  String get settingsTitle {
    return Intl.message('Settings', name: 'settingsTitle', desc: '', args: []);
  }

  /// `Appearance`
  String get appearanceSection {
    return Intl.message(
      'Appearance',
      name: 'appearanceSection',
      desc: '',
      args: [],
    );
  }

  /// `Dark Mode`
  String get darkMode {
    return Intl.message('Dark Mode', name: 'darkMode', desc: '', args: []);
  }

  /// `On`
  String get darkModeOn {
    return Intl.message('On', name: 'darkModeOn', desc: '', args: []);
  }

  /// `Off`
  String get darkModeOff {
    return Intl.message('Off', name: 'darkModeOff', desc: '', args: []);
  }

  /// `Privacy`
  String get privacySection {
    return Intl.message('Privacy', name: 'privacySection', desc: '', args: []);
  }

  /// `Private Account`
  String get privateAccount {
    return Intl.message(
      'Private Account',
      name: 'privateAccount',
      desc: '',
      args: [],
    );
  }

  /// `Only approved followers can see your posts`
  String get onlyApprovedFollowers {
    return Intl.message(
      'Only approved followers can see your posts',
      name: 'onlyApprovedFollowers',
      desc: '',
      args: [],
    );
  }

  /// `Anyone can follow you and see your posts`
  String get anyoneCanFollow {
    return Intl.message(
      'Anyone can follow you and see your posts',
      name: 'anyoneCanFollow',
      desc: '',
      args: [],
    );
  }

  /// `When your account is private, only people you approve can follow you and see your posts and reels.`
  String get privateAccountDisclaimer {
    return Intl.message(
      'When your account is private, only people you approve can follow you and see your posts and reels.',
      name: 'privateAccountDisclaimer',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update privacy setting`
  String get failedToUpdatePrivacy {
    return Intl.message(
      'Failed to update privacy setting',
      name: 'failedToUpdatePrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get languageSection {
    return Intl.message(
      'Language',
      name: 'languageSection',
      desc: '',
      args: [],
    );
  }

  /// `App Language`
  String get appLanguage {
    return Intl.message(
      'App Language',
      name: 'appLanguage',
      desc: '',
      args: [],
    );
  }

  /// `English`
  String get currentLanguageName {
    return Intl.message(
      'English',
      name: 'currentLanguageName',
      desc: '',
      args: [],
    );
  }

  /// `Exit App`
  String get exitAppTitle {
    return Intl.message('Exit App', name: 'exitAppTitle', desc: '', args: []);
  }

  /// `Do you want to exit the app?`
  String get doYouWantToExit {
    return Intl.message(
      'Do you want to exit the app?',
      name: 'doYouWantToExit',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancelBtn {
    return Intl.message('Cancel', name: 'cancelBtn', desc: '', args: []);
  }

  /// `Exit`
  String get exitBtn {
    return Intl.message('Exit', name: 'exitBtn', desc: '', args: []);
  }

  /// `No posts loaded`
  String get noPostsLoaded {
    return Intl.message(
      'No posts loaded',
      name: 'noPostsLoaded',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load more posts`
  String get failedToLoadMorePosts {
    return Intl.message(
      'Failed to load more posts',
      name: 'failedToLoadMorePosts',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retryBtn {
    return Intl.message('Retry', name: 'retryBtn', desc: '', args: []);
  }

  /// `Something went wrong`
  String get somethingWentWrong {
    return Intl.message(
      'Something went wrong',
      name: 'somethingWentWrong',
      desc: '',
      args: [],
    );
  }

  /// `No Connection`
  String get noConnection {
    return Intl.message(
      'No Connection',
      name: 'noConnection',
      desc: '',
      args: [],
    );
  }

  /// `Server Error`
  String get serverError {
    return Intl.message(
      'Server Error',
      name: 'serverError',
      desc: '',
      args: [],
    );
  }

  /// `Check your connection, then pull down to refresh.`
  String get checkYourConnection {
    return Intl.message(
      'Check your connection, then pull down to refresh.',
      name: 'checkYourConnection',
      desc: '',
      args: [],
    );
  }

  /// `Got it`
  String get gotItBtn {
    return Intl.message('Got it', name: 'gotItBtn', desc: '', args: []);
  }

  /// `Edit Post`
  String get editPostOption {
    return Intl.message(
      'Edit Post',
      name: 'editPostOption',
      desc: '',
      args: [],
    );
  }

  /// `Delete Post`
  String get deletePostOption {
    return Intl.message(
      'Delete Post',
      name: 'deletePostOption',
      desc: '',
      args: [],
    );
  }

  /// `Report Post`
  String get reportPostOption {
    return Intl.message(
      'Report Post',
      name: 'reportPostOption',
      desc: '',
      args: [],
    );
  }

  /// `Comments`
  String get commentsLabel {
    return Intl.message('Comments', name: 'commentsLabel', desc: '', args: []);
  }

  /// `Failed to load comments`
  String get failedToLoadComments {
    return Intl.message(
      'Failed to load comments',
      name: 'failedToLoadComments',
      desc: '',
      args: [],
    );
  }

  /// `Post`
  String get postScreenTitle {
    return Intl.message('Post', name: 'postScreenTitle', desc: '', args: []);
  }

  /// `Delete Post?`
  String get deletePostDialogTitle {
    return Intl.message(
      'Delete Post?',
      name: 'deletePostDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this post? This action cannot be undone.`
  String get deletePostDialogContent {
    return Intl.message(
      'Are you sure you want to delete this post? This action cannot be undone.',
      name: 'deletePostDialogContent',
      desc: '',
      args: [],
    );
  }

  /// `Post deleted successfully!`
  String get postDeletedSuccessfully {
    return Intl.message(
      'Post deleted successfully!',
      name: 'postDeletedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `Failed to delete post.`
  String get failedToDeletePost {
    return Intl.message(
      'Failed to delete post.',
      name: 'failedToDeletePost',
      desc: '',
      args: [],
    );
  }

  /// `Post unavailable`
  String get postUnavailableTitle {
    return Intl.message(
      'Post unavailable',
      name: 'postUnavailableTitle',
      desc: '',
      args: [],
    );
  }

  /// `The original post may have been deleted by its author, or removed after a report or for going against our standards.`
  String get postUnavailableReason {
    return Intl.message(
      'The original post may have been deleted by its author, or removed after a report or for going against our standards.',
      name: 'postUnavailableReason',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update post.`
  String get failedToUpdatePost {
    return Intl.message(
      'Failed to update post.',
      name: 'failedToUpdatePost',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get deleteBtn {
    return Intl.message('Delete', name: 'deleteBtn', desc: '', args: []);
  }

  /// `What's on your mind?`
  String get whatsOnYourMind {
    return Intl.message(
      'What\'s on your mind?',
      name: 'whatsOnYourMind',
      desc: '',
      args: [],
    );
  }

  /// `Share your latest music riff, thoughts, or gear...`
  String get shareYourMusicRiff {
    return Intl.message(
      'Share your latest music riff, thoughts, or gear...',
      name: 'shareYourMusicRiff',
      desc: '',
      args: [],
    );
  }

  /// `Add a caption to your share…`
  String get addCaptionToShare {
    return Intl.message(
      'Add a caption to your share…',
      name: 'addCaptionToShare',
      desc: '',
      args: [],
    );
  }

  /// `Post`
  String get postBtn {
    return Intl.message('Post', name: 'postBtn', desc: '', args: []);
  }

  /// `Choose Photos`
  String get choosePhotos {
    return Intl.message(
      'Choose Photos',
      name: 'choosePhotos',
      desc: '',
      args: [],
    );
  }

  /// `Take a Photo`
  String get takeAPhoto {
    return Intl.message('Take a Photo', name: 'takeAPhoto', desc: '', args: []);
  }

  /// `Choose a video`
  String get chooseVideo {
    return Intl.message(
      'Choose a video',
      name: 'chooseVideo',
      desc: '',
      args: [],
    );
  }

  /// `Record video`
  String get recordVideo {
    return Intl.message(
      'Record video',
      name: 'recordVideo',
      desc: '',
      args: [],
    );
  }

  /// `Add more`
  String get addMore {
    return Intl.message('Add more', name: 'addMore', desc: '', args: []);
  }

  /// `Tap to add photos or videos`
  String get tapToAddPhotosOrVideos {
    return Intl.message(
      'Tap to add photos or videos',
      name: 'tapToAddPhotosOrVideos',
      desc: '',
      args: [],
    );
  }

  /// `Please enter content before posting.`
  String get pleaseEnterContentBeforePosting {
    return Intl.message(
      'Please enter content before posting.',
      name: 'pleaseEnterContentBeforePosting',
      desc: '',
      args: [],
    );
  }

  /// `Maximum {max} files allowed.`
  String maximumFilesAllowed(int max) {
    return Intl.message(
      'Maximum $max files allowed.',
      name: 'maximumFilesAllowed',
      desc: '',
      args: [max],
    );
  }

  /// `Save Changes`
  String get saveChangesBtn {
    return Intl.message(
      'Save Changes',
      name: 'saveChangesBtn',
      desc: '',
      args: [],
    );
  }

  /// `Please enter content before updating.`
  String get pleaseEnterContentBeforeUpdating {
    return Intl.message(
      'Please enter content before updating.',
      name: 'pleaseEnterContentBeforeUpdating',
      desc: '',
      args: [],
    );
  }

  /// `Failed to create post.`
  String get failedToCreatePost {
    return Intl.message(
      'Failed to create post.',
      name: 'failedToCreatePost',
      desc: '',
      args: [],
    );
  }

  /// `You`
  String get youLabel {
    return Intl.message('You', name: 'youLabel', desc: '', args: []);
  }

  /// `Failed to send comment`
  String get failedToSendComment {
    return Intl.message(
      'Failed to send comment',
      name: 'failedToSendComment',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update like`
  String get failedToUpdateLike {
    return Intl.message(
      'Failed to update like',
      name: 'failedToUpdateLike',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete this comment?`
  String get areYouSureDeleteComment {
    return Intl.message(
      'Are you sure you want to delete this comment?',
      name: 'areYouSureDeleteComment',
      desc: '',
      args: [],
    );
  }

  /// `Comment deleted`
  String get commentDeleted {
    return Intl.message(
      'Comment deleted',
      name: 'commentDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Failed to delete comment`
  String get failedToDeleteComment {
    return Intl.message(
      'Failed to delete comment',
      name: 'failedToDeleteComment',
      desc: '',
      args: [],
    );
  }

  /// `Comment updated`
  String get commentUpdated {
    return Intl.message(
      'Comment updated',
      name: 'commentUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Failed to update comment`
  String get failedToUpdateComment {
    return Intl.message(
      'Failed to update comment',
      name: 'failedToUpdateComment',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get editLabel {
    return Intl.message('Edit', name: 'editLabel', desc: '', args: []);
  }

  /// `Report`
  String get reportLabel {
    return Intl.message('Report', name: 'reportLabel', desc: '', args: []);
  }

  /// `Edit your comment...`
  String get editYourComment {
    return Intl.message(
      'Edit your comment...',
      name: 'editYourComment',
      desc: '',
      args: [],
    );
  }

  /// `Update`
  String get updateBtn {
    return Intl.message('Update', name: 'updateBtn', desc: '', args: []);
  }

  /// `Add a comment…`
  String get addAComment {
    return Intl.message(
      'Add a comment…',
      name: 'addAComment',
      desc: '',
      args: [],
    );
  }

  /// `Comment cannot be empty`
  String get commentCannotBeEmpty {
    return Intl.message(
      'Comment cannot be empty',
      name: 'commentCannotBeEmpty',
      desc: '',
      args: [],
    );
  }

  /// `No comments yet`
  String get noCommentsYet {
    return Intl.message(
      'No comments yet',
      name: 'noCommentsYet',
      desc: '',
      args: [],
    );
  }

  /// `Be the first to say something!`
  String get beFirstToSaySomething {
    return Intl.message(
      'Be the first to say something!',
      name: 'beFirstToSaySomething',
      desc: '',
      args: [],
    );
  }

  /// `Unlike`
  String get unlike {
    return Intl.message('Unlike', name: 'unlike', desc: '', args: []);
  }

  /// `Like`
  String get likeBtn {
    return Intl.message('Like', name: 'likeBtn', desc: '', args: []);
  }

  /// `Write a caption… (optional)`
  String get writeCaption {
    return Intl.message(
      'Write a caption… (optional)',
      name: 'writeCaption',
      desc: '',
      args: [],
    );
  }

  /// `Share`
  String get shareBtn {
    return Intl.message('Share', name: 'shareBtn', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `Video`
  String get videoLabel {
    return Intl.message('Video', name: 'videoLabel', desc: '', args: []);
  }

  /// `Search people or posts…`
  String get searchHint {
    return Intl.message(
      'Search people or posts…',
      name: 'searchHint',
      desc: '',
      args: [],
    );
  }

  /// `Genres`
  String get genresFilter {
    return Intl.message('Genres', name: 'genresFilter', desc: '', args: []);
  }

  /// `Instruments`
  String get instrumentsFilter {
    return Intl.message(
      'Instruments',
      name: 'instrumentsFilter',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get clearFilter {
    return Intl.message('Clear', name: 'clearFilter', desc: '', args: []);
  }

  /// `People`
  String get peopleSection {
    return Intl.message('People', name: 'peopleSection', desc: '', args: []);
  }

  /// `Posts`
  String get postsSection {
    return Intl.message('Posts', name: 'postsSection', desc: '', args: []);
  }

  /// `No posts in "{filterLabel}" yet`
  String noPostsInCategory(String filterLabel) {
    return Intl.message(
      'No posts in "$filterLabel" yet',
      name: 'noPostsInCategory',
      desc: '',
      args: [filterLabel],
    );
  }

  /// `Nothing to discover yet`
  String get nothingToDiscoverYet {
    return Intl.message(
      'Nothing to discover yet',
      name: 'nothingToDiscoverYet',
      desc: '',
      args: [],
    );
  }

  /// `Be the first to post something in this category.`
  String get beFirstToPostInCategory {
    return Intl.message(
      'Be the first to post something in this category.',
      name: 'beFirstToPostInCategory',
      desc: '',
      args: [],
    );
  }

  /// `Follow more people to grow\nyour discovery feed.`
  String get followMorePeople {
    return Intl.message(
      'Follow more people to grow\nyour discovery feed.',
      name: 'followMorePeople',
      desc: '',
      args: [],
    );
  }

  /// `No results for "{query}"`
  String noResultsForQuery(String query) {
    return Intl.message(
      'No results for "$query"',
      name: 'noResultsForQuery',
      desc: '',
      args: [query],
    );
  }

  /// `Try a different name\nor search term.`
  String get tryDifferentName {
    return Intl.message(
      'Try a different name\nor search term.',
      name: 'tryDifferentName',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get notificationsTitle {
    return Intl.message(
      'Notifications',
      name: 'notificationsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Mark all read`
  String get markAllRead {
    return Intl.message(
      'Mark all read',
      name: 'markAllRead',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't mark notifications as read. Try again.`
  String get markAllReadFailed {
    return Intl.message(
      'Couldn\'t mark notifications as read. Try again.',
      name: 'markAllReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Message not sent — check your connection and try again.`
  String get messageNotSent {
    return Intl.message(
      'Message not sent — check your connection and try again.',
      name: 'messageNotSent',
      desc: '',
      args: [],
    );
  }

  /// `No notifications yet`
  String get noNotificationsYet {
    return Intl.message(
      'No notifications yet',
      name: 'noNotificationsYet',
      desc: '',
      args: [],
    );
  }

  /// `started following you.`
  String get startedFollowingYou {
    return Intl.message(
      'started following you.',
      name: 'startedFollowingYou',
      desc: '',
      args: [],
    );
  }

  /// `requested to follow you.`
  String get requestedToFollowYou {
    return Intl.message(
      'requested to follow you.',
      name: 'requestedToFollowYou',
      desc: '',
      args: [],
    );
  }

  /// `accepted your follow request.`
  String get acceptedYourFollowRequest {
    return Intl.message(
      'accepted your follow request.',
      name: 'acceptedYourFollowRequest',
      desc: '',
      args: [],
    );
  }

  /// `Complete your profile to get discovered!`
  String get completeYourProfile {
    return Intl.message(
      'Complete your profile to get discovered!',
      name: 'completeYourProfile',
      desc: '',
      args: [],
    );
  }

  /// `Set up`
  String get notificationSetUpBtn {
    return Intl.message(
      'Set up',
      name: 'notificationSetUpBtn',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't open profile settings. Please try again.`
  String get profileSettingsUnavailable {
    return Intl.message(
      'Couldn\'t open profile settings. Please try again.',
      name: 'profileSettingsUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Post text copied`
  String get postTextCopied {
    return Intl.message(
      'Post text copied',
      name: 'postTextCopied',
      desc: '',
      args: [],
    );
  }

  /// `liked your comment.`
  String get likedYourComment {
    return Intl.message(
      'liked your comment.',
      name: 'likedYourComment',
      desc: '',
      args: [],
    );
  }

  /// `liked your post.`
  String get likedYourPost {
    return Intl.message(
      'liked your post.',
      name: 'likedYourPost',
      desc: '',
      args: [],
    );
  }

  /// `commented on your post.`
  String get commentedOnYourPost {
    return Intl.message(
      'commented on your post.',
      name: 'commentedOnYourPost',
      desc: '',
      args: [],
    );
  }

  /// `Loading post…`
  String get loadingPost {
    return Intl.message(
      'Loading post…',
      name: 'loadingPost',
      desc: '',
      args: [],
    );
  }

  /// `Report Post`
  String get reportPostTitle {
    return Intl.message(
      'Report Post',
      name: 'reportPostTitle',
      desc: '',
      args: [],
    );
  }

  /// `Why are you reporting this post?`
  String get whyReportingPost {
    return Intl.message(
      'Why are you reporting this post?',
      name: 'whyReportingPost',
      desc: '',
      args: [],
    );
  }

  /// `Additional details (optional)`
  String get additionalDetails {
    return Intl.message(
      'Additional details (optional)',
      name: 'additionalDetails',
      desc: '',
      args: [],
    );
  }

  /// `Tell us more about the issue...`
  String get tellUsMoreAboutIssue {
    return Intl.message(
      'Tell us more about the issue...',
      name: 'tellUsMoreAboutIssue',
      desc: '',
      args: [],
    );
  }

  /// `Your report is anonymous. We review all reports carefully.`
  String get yourReportIsAnonymous {
    return Intl.message(
      'Your report is anonymous. We review all reports carefully.',
      name: 'yourReportIsAnonymous',
      desc: '',
      args: [],
    );
  }

  /// `Submit Report`
  String get submitReportBtn {
    return Intl.message(
      'Submit Report',
      name: 'submitReportBtn',
      desc: '',
      args: [],
    );
  }

  /// `Please select a reason`
  String get pleaseSelectAReason {
    return Intl.message(
      'Please select a reason',
      name: 'pleaseSelectAReason',
      desc: '',
      args: [],
    );
  }

  /// `Report submitted. Thank you.`
  String get reportSubmittedThankYou {
    return Intl.message(
      'Report submitted. Thank you.',
      name: 'reportSubmittedThankYou',
      desc: '',
      args: [],
    );
  }

  /// `Failed to submit report. Try again.`
  String get failedToSubmitReport {
    return Intl.message(
      'Failed to submit report. Try again.',
      name: 'failedToSubmitReport',
      desc: '',
      args: [],
    );
  }

  /// `Spam or misleading`
  String get spamOrMisleading {
    return Intl.message(
      'Spam or misleading',
      name: 'spamOrMisleading',
      desc: '',
      args: [],
    );
  }

  /// `Hate speech or discrimination`
  String get hateSpeechOrDiscrimination {
    return Intl.message(
      'Hate speech or discrimination',
      name: 'hateSpeechOrDiscrimination',
      desc: '',
      args: [],
    );
  }

  /// `Violence or dangerous content`
  String get violenceOrDangerous {
    return Intl.message(
      'Violence or dangerous content',
      name: 'violenceOrDangerous',
      desc: '',
      args: [],
    );
  }

  /// `Nudity or sexual content`
  String get nudityOrSexual {
    return Intl.message(
      'Nudity or sexual content',
      name: 'nudityOrSexual',
      desc: '',
      args: [],
    );
  }

  /// `Harassment or bullying`
  String get harassmentOrBullying {
    return Intl.message(
      'Harassment or bullying',
      name: 'harassmentOrBullying',
      desc: '',
      args: [],
    );
  }

  /// `False information`
  String get falseInformation {
    return Intl.message(
      'False information',
      name: 'falseInformation',
      desc: '',
      args: [],
    );
  }

  /// `Intellectual property violation`
  String get intellectualPropertyViolation {
    return Intl.message(
      'Intellectual property violation',
      name: 'intellectualPropertyViolation',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get otherReason {
    return Intl.message('Other', name: 'otherReason', desc: '', args: []);
  }

  /// `Report Comment`
  String get reportCommentTitle {
    return Intl.message(
      'Report Comment',
      name: 'reportCommentTitle',
      desc: '',
      args: [],
    );
  }

  /// `Why are you reporting this comment?`
  String get whyReportingComment {
    return Intl.message(
      'Why are you reporting this comment?',
      name: 'whyReportingComment',
      desc: '',
      args: [],
    );
  }

  /// `Choose from Gallery`
  String get chooseFromGalleryProfile {
    return Intl.message(
      'Choose from Gallery',
      name: 'chooseFromGalleryProfile',
      desc: '',
      args: [],
    );
  }

  /// `Profile photo updated`
  String get profilePhotoUpdated {
    return Intl.message(
      'Profile photo updated',
      name: 'profilePhotoUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Posts`
  String get postsLabel {
    return Intl.message('Posts', name: 'postsLabel', desc: '', args: []);
  }

  /// `Post`
  String get postLabel {
    return Intl.message('Post', name: 'postLabel', desc: '', args: []);
  }

  /// `Followers`
  String get followersLabel {
    return Intl.message(
      'Followers',
      name: 'followersLabel',
      desc: '',
      args: [],
    );
  }

  /// `Following`
  String get followingLabel {
    return Intl.message(
      'Following',
      name: 'followingLabel',
      desc: '',
      args: [],
    );
  }

  /// `No posts yet`
  String get noPostsYet {
    return Intl.message('No posts yet', name: 'noPostsYet', desc: '', args: []);
  }

  /// `Unfollow`
  String get unfollowBtn {
    return Intl.message('Unfollow', name: 'unfollowBtn', desc: '', args: []);
  }

  /// `Requested`
  String get requestedBtn {
    return Intl.message('Requested', name: 'requestedBtn', desc: '', args: []);
  }

  /// `Request`
  String get requestBtn {
    return Intl.message('Request', name: 'requestBtn', desc: '', args: []);
  }

  /// `Genres`
  String get genresSection {
    return Intl.message('Genres', name: 'genresSection', desc: '', args: []);
  }

  /// `Instruments`
  String get instrumentsSection {
    return Intl.message(
      'Instruments',
      name: 'instrumentsSection',
      desc: '',
      args: [],
    );
  }

  /// `Followers`
  String get followersTitle {
    return Intl.message(
      'Followers',
      name: 'followersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Following`
  String get followingTitle {
    return Intl.message(
      'Following',
      name: 'followingTitle',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load`
  String get failedToLoad {
    return Intl.message(
      'Failed to load',
      name: 'failedToLoad',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get searchHintFollow {
    return Intl.message('Search', name: 'searchHintFollow', desc: '', args: []);
  }

  /// `No results for "{query}"`
  String noResultsForQueryShort(String query) {
    return Intl.message(
      'No results for "$query"',
      name: 'noResultsForQueryShort',
      desc: '',
      args: [query],
    );
  }

  /// `No followers yet`
  String get noFollowersYet {
    return Intl.message(
      'No followers yet',
      name: 'noFollowersYet',
      desc: '',
      args: [],
    );
  }

  /// `Not following anyone`
  String get notFollowingAnyone {
    return Intl.message(
      'Not following anyone',
      name: 'notFollowingAnyone',
      desc: '',
      args: [],
    );
  }

  /// `When someone follows this account,\nthey'll appear here.`
  String get whenSomeonFollows {
    return Intl.message(
      'When someone follows this account,\nthey\'ll appear here.',
      name: 'whenSomeonFollows',
      desc: '',
      args: [],
    );
  }

  /// `Accounts followed\nwill appear here.`
  String get accountsFollowed {
    return Intl.message(
      'Accounts followed\nwill appear here.',
      name: 'accountsFollowed',
      desc: '',
      args: [],
    );
  }

  /// `No reels yet.\nPost a video to get started!`
  String get noReelsYet {
    return Intl.message(
      'No reels yet.\nPost a video to get started!',
      name: 'noReelsYet',
      desc: '',
      args: [],
    );
  }

  /// `Report a Bug`
  String get reportABugTitle {
    return Intl.message(
      'Report a Bug',
      name: 'reportABugTitle',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get bugTitleLabel {
    return Intl.message('Title', name: 'bugTitleLabel', desc: '', args: []);
  }

  /// `Short summary of the bug`
  String get shortSummaryOfBug {
    return Intl.message(
      'Short summary of the bug',
      name: 'shortSummaryOfBug',
      desc: '',
      args: [],
    );
  }

  /// `What happened?`
  String get whatHappened {
    return Intl.message(
      'What happened?',
      name: 'whatHappened',
      desc: '',
      args: [],
    );
  }

  /// `Describe the bug in detail...`
  String get describeBugInDetail {
    return Intl.message(
      'Describe the bug in detail...',
      name: 'describeBugInDetail',
      desc: '',
      args: [],
    );
  }

  /// `Steps to reproduce (optional)`
  String get stepsToReproduce {
    return Intl.message(
      'Steps to reproduce (optional)',
      name: 'stepsToReproduce',
      desc: '',
      args: [],
    );
  }

  /// `1. Open app\n2. Tap on...`
  String get stepsHint {
    return Intl.message(
      '1. Open app\n2. Tap on...',
      name: 'stepsHint',
      desc: '',
      args: [],
    );
  }

  /// `Severity`
  String get severityLabel {
    return Intl.message('Severity', name: 'severityLabel', desc: '', args: []);
  }

  /// `Low`
  String get lowSeverity {
    return Intl.message('Low', name: 'lowSeverity', desc: '', args: []);
  }

  /// `Medium`
  String get mediumSeverity {
    return Intl.message('Medium', name: 'mediumSeverity', desc: '', args: []);
  }

  /// `High`
  String get highSeverity {
    return Intl.message('High', name: 'highSeverity', desc: '', args: []);
  }

  /// `Critical`
  String get criticalSeverity {
    return Intl.message(
      'Critical',
      name: 'criticalSeverity',
      desc: '',
      args: [],
    );
  }

  /// `Submit Bug Report`
  String get submitBugReportBtn {
    return Intl.message(
      'Submit Bug Report',
      name: 'submitBugReportBtn',
      desc: '',
      args: [],
    );
  }

  /// `Bug report submitted. Thank you!`
  String get bugReportSubmitted {
    return Intl.message(
      'Bug report submitted. Thank you!',
      name: 'bugReportSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Failed to submit. Please try again.`
  String get failedToSubmit {
    return Intl.message(
      'Failed to submit. Please try again.',
      name: 'failedToSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Please add a title`
  String get pleaseAddTitle {
    return Intl.message(
      'Please add a title',
      name: 'pleaseAddTitle',
      desc: '',
      args: [],
    );
  }

  /// `Please describe the bug`
  String get pleaseDescribeBug {
    return Intl.message(
      'Please describe the bug',
      name: 'pleaseDescribeBug',
      desc: '',
      args: [],
    );
  }

  /// `Feature Request`
  String get featureRequestTitle {
    return Intl.message(
      'Feature Request',
      name: 'featureRequestTitle',
      desc: '',
      args: [],
    );
  }

  /// `Share your idea with the Riff team`
  String get shareYourIdeaWithRiff {
    return Intl.message(
      'Share your idea with the Riff team',
      name: 'shareYourIdeaWithRiff',
      desc: '',
      args: [],
    );
  }

  /// `Feature title`
  String get featureTitleLabel {
    return Intl.message(
      'Feature title',
      name: 'featureTitleLabel',
      desc: '',
      args: [],
    );
  }

  /// `Describe the feature`
  String get describeTheFeature {
    return Intl.message(
      'Describe the feature',
      name: 'describeTheFeature',
      desc: '',
      args: [],
    );
  }

  /// `What should it do? How should it work?`
  String get whatShouldItDo {
    return Intl.message(
      'What should it do? How should it work?',
      name: 'whatShouldItDo',
      desc: '',
      args: [],
    );
  }

  /// `Why would this be useful? (optional)`
  String get whyWouldBeUseful {
    return Intl.message(
      'Why would this be useful? (optional)',
      name: 'whyWouldBeUseful',
      desc: '',
      args: [],
    );
  }

  /// `Who would benefit and how?`
  String get whoBenefitAndHow {
    return Intl.message(
      'Who would benefit and how?',
      name: 'whoBenefitAndHow',
      desc: '',
      args: [],
    );
  }

  /// `e.g. Dark mode for comments`
  String get featureTitleHint {
    return Intl.message(
      'e.g. Dark mode for comments',
      name: 'featureTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Submit Request`
  String get submitRequestBtn {
    return Intl.message(
      'Submit Request',
      name: 'submitRequestBtn',
      desc: '',
      args: [],
    );
  }

  /// `Feature request submitted. Thank you!`
  String get featureRequestSubmitted {
    return Intl.message(
      'Feature request submitted. Thank you!',
      name: 'featureRequestSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Please describe your feature request`
  String get pleaseDescribeFeature {
    return Intl.message(
      'Please describe your feature request',
      name: 'pleaseDescribeFeature',
      desc: '',
      args: [],
    );
  }

  /// `Messages coming soon`
  String get messagesComingSoon {
    return Intl.message(
      'Messages coming soon',
      name: 'messagesComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Direct messaging is being built.\nCheck back in the next update.`
  String get directMessagingBeingBuilt {
    return Intl.message(
      'Direct messaging is being built.\nCheck back in the next update.',
      name: 'directMessagingBeingBuilt',
      desc: '',
      args: [],
    );
  }

  /// `Message…`
  String get messageHint {
    return Intl.message('Message…', name: 'messageHint', desc: '', args: []);
  }

  /// `Sponsored`
  String get sponsored {
    return Intl.message('Sponsored', name: 'sponsored', desc: '', args: []);
  }

  /// `Post updated successfully!`
  String get postUpdatedSuccessfully {
    return Intl.message(
      'Post updated successfully!',
      name: 'postUpdatedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `Post created successfully!`
  String get postCreatedSuccessfully {
    return Intl.message(
      'Post created successfully!',
      name: 'postCreatedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `Your caption`
  String get yourCaption {
    return Intl.message(
      'Your caption',
      name: 'yourCaption',
      desc: '',
      args: [],
    );
  }

  /// `Shared post`
  String get sharedPost {
    return Intl.message('Shared post', name: 'sharedPost', desc: '', args: []);
  }

  /// `Media`
  String get mediaLabel {
    return Intl.message('Media', name: 'mediaLabel', desc: '', args: []);
  }

  /// `Attach Media`
  String get attachMedia {
    return Intl.message(
      'Attach Media',
      name: 'attachMedia',
      desc: '',
      args: [],
    );
  }

  /// `Add genres & instruments to get discovered by other musicians.`
  String get addGenresInstruments {
    return Intl.message(
      'Add genres & instruments to get discovered by other musicians.',
      name: 'addGenresInstruments',
      desc: '',
      args: [],
    );
  }

  /// `Declined`
  String get declined {
    return Intl.message('Declined', name: 'declined', desc: '', args: []);
  }

  /// `Post not found or was deleted.`
  String get postNotFoundDeleted {
    return Intl.message(
      'Post not found or was deleted.',
      name: 'postNotFoundDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Flagged Comment`
  String get flaggedComment {
    return Intl.message(
      'Flagged Comment',
      name: 'flaggedComment',
      desc: '',
      args: [],
    );
  }

  /// `Flagged Post`
  String get flaggedPost {
    return Intl.message(
      'Flagged Post',
      name: 'flaggedPost',
      desc: '',
      args: [],
    );
  }

  /// `Add a profile photo`
  String get addAProfilePhoto {
    return Intl.message(
      'Add a profile photo',
      name: 'addAProfilePhoto',
      desc: '',
      args: [],
    );
  }

  /// `What do you listen to?`
  String get whatDoYouListenTo {
    return Intl.message(
      'What do you listen to?',
      name: 'whatDoYouListenTo',
      desc: '',
      args: [],
    );
  }

  /// `What do you play?`
  String get whatDoYouPlay {
    return Intl.message(
      'What do you play?',
      name: 'whatDoYouPlay',
      desc: '',
      args: [],
    );
  }

  /// `Delete Comment`
  String get deleteCommentTitle {
    return Intl.message(
      'Delete Comment',
      name: 'deleteCommentTitle',
      desc: '',
      args: [],
    );
  }

  /// `Edit Comment`
  String get editCommentTitle {
    return Intl.message(
      'Edit Comment',
      name: 'editCommentTitle',
      desc: '',
      args: [],
    );
  }

  /// `Remove Follower?`
  String get removeFollowerTitle {
    return Intl.message(
      'Remove Follower?',
      name: 'removeFollowerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Keep`
  String get keepBtn {
    return Intl.message('Keep', name: 'keepBtn', desc: '', args: []);
  }

  /// `Remove`
  String get removeBtn {
    return Intl.message('Remove', name: 'removeBtn', desc: '', args: []);
  }

  /// `Feed`
  String get feedTitle {
    return Intl.message('Feed', name: 'feedTitle', desc: '', args: []);
  }

  /// `Search`
  String get searchTitle {
    return Intl.message('Search', name: 'searchTitle', desc: '', args: []);
  }

  /// `Reels`
  String get reelsTitle {
    return Intl.message('Reels', name: 'reelsTitle', desc: '', args: []);
  }

  /// `Username must contain only English letters, numbers, underscores or dots`
  String get usernameEnglishOnly {
    return Intl.message(
      'Username must contain only English letters, numbers, underscores or dots',
      name: 'usernameEnglishOnly',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get confirmPassword {
    return Intl.message(
      'Confirm Password',
      name: 'confirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Re-enter your password`
  String get enterConfirmPassword {
    return Intl.message(
      'Re-enter your password',
      name: 'enterConfirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Weak`
  String get passwordStrengthWeak {
    return Intl.message(
      'Weak',
      name: 'passwordStrengthWeak',
      desc: '',
      args: [],
    );
  }

  /// `Fair`
  String get passwordStrengthFair {
    return Intl.message(
      'Fair',
      name: 'passwordStrengthFair',
      desc: '',
      args: [],
    );
  }

  /// `Good`
  String get passwordStrengthGood {
    return Intl.message(
      'Good',
      name: 'passwordStrengthGood',
      desc: '',
      args: [],
    );
  }

  /// `Strong`
  String get passwordStrengthStrong {
    return Intl.message(
      'Strong',
      name: 'passwordStrengthStrong',
      desc: '',
      args: [],
    );
  }

  /// `At least 8 characters`
  String get passwordReqLength {
    return Intl.message(
      'At least 8 characters',
      name: 'passwordReqLength',
      desc: '',
      args: [],
    );
  }

  /// `One uppercase letter`
  String get passwordReqUppercase {
    return Intl.message(
      'One uppercase letter',
      name: 'passwordReqUppercase',
      desc: '',
      args: [],
    );
  }

  /// `One lowercase letter`
  String get passwordReqLowercase {
    return Intl.message(
      'One lowercase letter',
      name: 'passwordReqLowercase',
      desc: '',
      args: [],
    );
  }

  /// `One number`
  String get passwordReqNumber {
    return Intl.message(
      'One number',
      name: 'passwordReqNumber',
      desc: '',
      args: [],
    );
  }

  /// `One special character`
  String get passwordReqSpecial {
    return Intl.message(
      'One special character',
      name: 'passwordReqSpecial',
      desc: '',
      args: [],
    );
  }

  /// `Email or Username`
  String get emailOrUsername {
    return Intl.message(
      'Email or Username',
      name: 'emailOrUsername',
      desc: '',
      args: [],
    );
  }

  /// `Enter email or username`
  String get enterEmailOrUsername {
    return Intl.message(
      'Enter email or username',
      name: 'enterEmailOrUsername',
      desc: '',
      args: [],
    );
  }

  /// `This account uses Google Sign-In. Please use 'Continue with Google' to log in.`
  String get linkedToGoogleAccount {
    return Intl.message(
      'This account uses Google Sign-In. Please use \'Continue with Google\' to log in.',
      name: 'linkedToGoogleAccount',
      desc: '',
      args: [],
    );
  }

  /// `Google sign-in was cancelled or failed. Please try again.`
  String get googleSignInFailed {
    return Intl.message(
      'Google sign-in was cancelled or failed. Please try again.',
      name: 'googleSignInFailed',
      desc: '',
      args: [],
    );
  }

  /// `This Gmail is already linked to an account. Logging you in...`
  String get gmailAlreadyLinked {
    return Intl.message(
      'This Gmail is already linked to an account. Logging you in...',
      name: 'gmailAlreadyLinked',
      desc: '',
      args: [],
    );
  }

  /// `Account Found`
  String get gmailAlreadyLinkedTitle {
    return Intl.message(
      'Account Found',
      name: 'gmailAlreadyLinkedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Messages`
  String get chatMessagesTitle {
    return Intl.message(
      'Messages',
      name: 'chatMessagesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Chats`
  String get chatTabChats {
    return Intl.message('Chats', name: 'chatTabChats', desc: '', args: []);
  }

  /// `Requests`
  String get chatTabRequests {
    return Intl.message(
      'Requests',
      name: 'chatTabRequests',
      desc: '',
      args: [],
    );
  }

  /// `Search people and conversations…`
  String get searchConversationsHint {
    return Intl.message(
      'Search people and conversations…',
      name: 'searchConversationsHint',
      desc: '',
      args: [],
    );
  }

  /// `No conversations yet.\nSearch for someone to start chatting.`
  String get noConversationsYet {
    return Intl.message(
      'No conversations yet.\nSearch for someone to start chatting.',
      name: 'noConversationsYet',
      desc: '',
      args: [],
    );
  }

  /// `No message requests`
  String get noMessageRequests {
    return Intl.message(
      'No message requests',
      name: 'noMessageRequests',
      desc: '',
      args: [],
    );
  }

  /// `Conversations`
  String get conversationsSectionLabel {
    return Intl.message(
      'Conversations',
      name: 'conversationsSectionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Message`
  String get messageBtn {
    return Intl.message('Message', name: 'messageBtn', desc: '', args: []);
  }

  /// `New Group`
  String get newGroupTitle {
    return Intl.message('New Group', name: 'newGroupTitle', desc: '', args: []);
  }

  /// `Create`
  String get createGroupBtn {
    return Intl.message('Create', name: 'createGroupBtn', desc: '', args: []);
  }

  /// `Group name`
  String get groupNameHint {
    return Intl.message(
      'Group name',
      name: 'groupNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Description (optional)`
  String get groupDescriptionHint {
    return Intl.message(
      'Description (optional)',
      name: 'groupDescriptionHint',
      desc: '',
      args: [],
    );
  }

  /// `Search users…`
  String get searchUsersHint {
    return Intl.message(
      'Search users…',
      name: 'searchUsersHint',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a group name`
  String get groupNameRequired {
    return Intl.message(
      'Please enter a group name',
      name: 'groupNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one member`
  String get groupMemberRequired {
    return Intl.message(
      'Add at least one member',
      name: 'groupMemberRequired',
      desc: '',
      args: [],
    );
  }

  /// `Error: {message}`
  String groupCreationError(String message) {
    return Intl.message(
      'Error: $message',
      name: 'groupCreationError',
      desc: '',
      args: [message],
    );
  }

  /// `Group Info`
  String get groupDetailsTitle {
    return Intl.message(
      'Group Info',
      name: 'groupDetailsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Members`
  String get groupMembersSection {
    return Intl.message(
      'Members',
      name: 'groupMembersSection',
      desc: '',
      args: [],
    );
  }

  /// `Admin`
  String get groupAdminBadge {
    return Intl.message('Admin', name: 'groupAdminBadge', desc: '', args: []);
  }

  /// `Description`
  String get groupDescriptionLabel {
    return Intl.message(
      'Description',
      name: 'groupDescriptionLabel',
      desc: '',
      args: [],
    );
  }

  /// `No description`
  String get groupNoDescription {
    return Intl.message(
      'No description',
      name: 'groupNoDescription',
      desc: '',
      args: [],
    );
  }

  /// `Delete for everyone`
  String get deleteForEveryoneBtn {
    return Intl.message(
      'Delete for everyone',
      name: 'deleteForEveryoneBtn',
      desc: '',
      args: [],
    );
  }

  /// `Delete conversation?`
  String get deleteConversationTitle {
    return Intl.message(
      'Delete conversation?',
      name: 'deleteConversationTitle',
      desc: '',
      args: [],
    );
  }

  /// `This will permanently delete all messages for everyone in this chat.`
  String get deleteConversationContent {
    return Intl.message(
      'This will permanently delete all messages for everyone in this chat.',
      name: 'deleteConversationContent',
      desc: '',
      args: [],
    );
  }

  /// `Conversation deleted`
  String get conversationDeleted {
    return Intl.message(
      'Conversation deleted',
      name: 'conversationDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete conversation.`
  String get couldNotDeleteConversation {
    return Intl.message(
      'Could not delete conversation.',
      name: 'couldNotDeleteConversation',
      desc: '',
      args: [],
    );
  }

  /// `Delete message`
  String get deleteMessageOption {
    return Intl.message(
      'Delete message',
      name: 'deleteMessageOption',
      desc: '',
      args: [],
    );
  }

  /// `Accept`
  String get acceptBtn {
    return Intl.message('Accept', name: 'acceptBtn', desc: '', args: []);
  }

  /// `Decline`
  String get declineBtn {
    return Intl.message('Decline', name: 'declineBtn', desc: '', args: []);
  }

  /// `Online`
  String get presenceOnline {
    return Intl.message('Online', name: 'presenceOnline', desc: '', args: []);
  }

  /// `Last seen just now`
  String get presenceLastSeenJustNow {
    return Intl.message(
      'Last seen just now',
      name: 'presenceLastSeenJustNow',
      desc: '',
      args: [],
    );
  }

  /// `Last seen {n}m ago`
  String presenceLastSeenMinutes(int n) {
    return Intl.message(
      'Last seen ${n}m ago',
      name: 'presenceLastSeenMinutes',
      desc: '',
      args: [n],
    );
  }

  /// `Last seen today at {time}`
  String presenceLastSeenTodayAt(String time) {
    return Intl.message(
      'Last seen today at $time',
      name: 'presenceLastSeenTodayAt',
      desc: '',
      args: [time],
    );
  }

  /// `Last seen yesterday at {time}`
  String presenceLastSeenYesterdayAt(String time) {
    return Intl.message(
      'Last seen yesterday at $time',
      name: 'presenceLastSeenYesterdayAt',
      desc: '',
      args: [time],
    );
  }

  /// `Last seen {date}`
  String presenceLastSeenDate(String date) {
    return Intl.message(
      'Last seen $date',
      name: 'presenceLastSeenDate',
      desc: '',
      args: [date],
    );
  }

  /// `Sending photo…`
  String get sendingPhoto {
    return Intl.message(
      'Sending photo…',
      name: 'sendingPhoto',
      desc: '',
      args: [],
    );
  }

  /// `Sending video…`
  String get sendingVideo {
    return Intl.message(
      'Sending video…',
      name: 'sendingVideo',
      desc: '',
      args: [],
    );
  }

  /// `Sending voice…`
  String get sendingVoice {
    return Intl.message(
      'Sending voice…',
      name: 'sendingVoice',
      desc: '',
      args: [],
    );
  }

  /// `Sending file…`
  String get sendingFile {
    return Intl.message(
      'Sending file…',
      name: 'sendingFile',
      desc: '',
      args: [],
    );
  }

  /// `{name} wants to send you a message.\nThey can't see that you've viewed this request.`
  String requestInfoMessage(String name) {
    return Intl.message(
      '$name wants to send you a message.\nThey can\'t see that you\'ve viewed this request.',
      name: 'requestInfoMessage',
      desc: '',
      args: [name],
    );
  }

  /// `Blocked Users`
  String get blockedUsersDrawer {
    return Intl.message(
      'Blocked Users',
      name: 'blockedUsersDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Manage who you have blocked`
  String get manageBlockedUsers {
    return Intl.message(
      'Manage who you have blocked',
      name: 'manageBlockedUsers',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacyPolicyDrawer {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyPolicyDrawer',
      desc: '',
      args: [],
    );
  }

  /// `How we handle your data`
  String get howWeHandleData {
    return Intl.message(
      'How we handle your data',
      name: 'howWeHandleData',
      desc: '',
      args: [],
    );
  }

  /// `I have read and agree to the `
  String get privacyPolicyConsentPrefix {
    return Intl.message(
      'I have read and agree to the ',
      name: 'privacyPolicyConsentPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacyPolicyLinkText {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyPolicyLinkText',
      desc: '',
      args: [],
    );
  }

  /// `Please read and accept the Privacy Policy to continue.`
  String get privacyPolicyRequiredSnackbar {
    return Intl.message(
      'Please read and accept the Privacy Policy to continue.',
      name: 'privacyPolicyRequiredSnackbar',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacyPolicyScreenTitle {
    return Intl.message(
      'Privacy Policy',
      name: 'privacyPolicyScreenTitle',
      desc: '',
      args: [],
    );
  }

  /// `Riff Privacy Policy`
  String get privacyPolicyHeaderTitle {
    return Intl.message(
      'Riff Privacy Policy',
      name: 'privacyPolicyHeaderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your privacy matters to us. Read how we collect, use, and protect your data.`
  String get privacyPolicyHeaderSubtitle {
    return Intl.message(
      'Your privacy matters to us. Read how we collect, use, and protect your data.',
      name: 'privacyPolicyHeaderSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `1. Introduction`
  String get ppSection1Title {
    return Intl.message(
      '1. Introduction',
      name: 'ppSection1Title',
      desc: '',
      args: [],
    );
  }

  /// `Welcome to Riff ("we", "our", or "us"). Riff is a music-focused social platform that lets you share your passion for music, connect with other musicians and fans, and communicate through direct and group messaging.\n\nThis Privacy Policy explains what information we collect, how we use it, and your rights regarding your data. By creating an account or using Riff, you agree to this policy.`
  String get ppSection1Body {
    return Intl.message(
      'Welcome to Riff ("we", "our", or "us"). Riff is a music-focused social platform that lets you share your passion for music, connect with other musicians and fans, and communicate through direct and group messaging.\n\nThis Privacy Policy explains what information we collect, how we use it, and your rights regarding your data. By creating an account or using Riff, you agree to this policy.',
      name: 'ppSection1Body',
      desc: '',
      args: [],
    );
  }

  /// `2. Information We Collect`
  String get ppSection2Title {
    return Intl.message(
      '2. Information We Collect',
      name: 'ppSection2Title',
      desc: '',
      args: [],
    );
  }

  /// `Account information — When you sign up, we collect your full name, username, email address, and password (stored as a one-way hash).\n\nProfile information — Profile picture, bio, and music preferences including instruments you play and genres you enjoy.\n\nContent you create — Posts, reels, comments, reactions, and any media you upload (photos, videos, audio recordings).\n\nMessages — Direct messages and group chat content are stored on our servers to deliver them to recipients and support message history.\n\nDevice & usage data — Device model, OS version, app version, IP address, and in-app activity (screens visited, features used) for diagnostics and improvement.`
  String get ppSection2Body {
    return Intl.message(
      'Account information — When you sign up, we collect your full name, username, email address, and password (stored as a one-way hash).\n\nProfile information — Profile picture, bio, and music preferences including instruments you play and genres you enjoy.\n\nContent you create — Posts, reels, comments, reactions, and any media you upload (photos, videos, audio recordings).\n\nMessages — Direct messages and group chat content are stored on our servers to deliver them to recipients and support message history.\n\nDevice & usage data — Device model, OS version, app version, IP address, and in-app activity (screens visited, features used) for diagnostics and improvement.',
      name: 'ppSection2Body',
      desc: '',
      args: [],
    );
  }

  /// `3. How We Use Your Information`
  String get ppSection3Title {
    return Intl.message(
      '3. How We Use Your Information',
      name: 'ppSection3Title',
      desc: '',
      args: [],
    );
  }

  /// `• Provide and operate the Riff service, including account management, messaging, and social features.\n• Personalise your feed and music recommendations based on your stated preferences.\n• Send push notifications about new messages, interactions, and platform updates (you can manage these in Settings → Notifications).\n• Detect and prevent fraud, abuse, and policy violations.\n• Analyse usage patterns to improve app performance and develop new features.\n• Respond to your support requests and bug reports.`
  String get ppSection3Body {
    return Intl.message(
      '• Provide and operate the Riff service, including account management, messaging, and social features.\n• Personalise your feed and music recommendations based on your stated preferences.\n• Send push notifications about new messages, interactions, and platform updates (you can manage these in Settings → Notifications).\n• Detect and prevent fraud, abuse, and policy violations.\n• Analyse usage patterns to improve app performance and develop new features.\n• Respond to your support requests and bug reports.',
      name: 'ppSection3Body',
      desc: '',
      args: [],
    );
  }

  /// `4. How We Share Your Information`
  String get ppSection4Title {
    return Intl.message(
      '4. How We Share Your Information',
      name: 'ppSection4Title',
      desc: '',
      args: [],
    );
  }

  /// `We do not sell your personal data to third parties.\n\nService providers — We share data with trusted third-party providers that help us operate Riff, including:\n• Firebase Cloud Messaging (FCM) — to deliver push notifications.\n• Cloud hosting providers — to store and serve app data securely.\n\nLegal requirements — We may disclose information if required by law, subpoena, or to protect the rights and safety of our users or the public.\n\nBusiness transfers — In the event of a merger, acquisition, or asset sale, user data may be transferred as part of that transaction.`
  String get ppSection4Body {
    return Intl.message(
      'We do not sell your personal data to third parties.\n\nService providers — We share data with trusted third-party providers that help us operate Riff, including:\n• Firebase Cloud Messaging (FCM) — to deliver push notifications.\n• Cloud hosting providers — to store and serve app data securely.\n\nLegal requirements — We may disclose information if required by law, subpoena, or to protect the rights and safety of our users or the public.\n\nBusiness transfers — In the event of a merger, acquisition, or asset sale, user data may be transferred as part of that transaction.',
      name: 'ppSection4Body',
      desc: '',
      args: [],
    );
  }

  /// `5. Data Security`
  String get ppSection5Title {
    return Intl.message(
      '5. Data Security',
      name: 'ppSection5Title',
      desc: '',
      args: [],
    );
  }

  /// `We use industry-standard security measures including encrypted connections (HTTPS/TLS), hashed passwords, JWT-based authentication with refresh tokens, and access controls to protect your data.\n\nNo method of transmission over the internet is 100% secure. While we strive to protect your data, we cannot guarantee absolute security.`
  String get ppSection5Body {
    return Intl.message(
      'We use industry-standard security measures including encrypted connections (HTTPS/TLS), hashed passwords, JWT-based authentication with refresh tokens, and access controls to protect your data.\n\nNo method of transmission over the internet is 100% secure. While we strive to protect your data, we cannot guarantee absolute security.',
      name: 'ppSection5Body',
      desc: '',
      args: [],
    );
  }

  /// `6. Messaging & Real-Time Features`
  String get ppSection6Title {
    return Intl.message(
      '6. Messaging & Real-Time Features',
      name: 'ppSection6Title',
      desc: '',
      args: [],
    );
  }

  /// `Messages sent through Riff are stored on our servers to ensure reliable delivery and support chat history. We do not read the content of your messages except where required by law or to investigate abuse reports you submit.\n\nOnline presence (e.g. "Online" / "Last seen") is shared with users you have a conversation with. You may restrict this in Settings.`
  String get ppSection6Body {
    return Intl.message(
      'Messages sent through Riff are stored on our servers to ensure reliable delivery and support chat history. We do not read the content of your messages except where required by law or to investigate abuse reports you submit.\n\nOnline presence (e.g. "Online" / "Last seen") is shared with users you have a conversation with. You may restrict this in Settings.',
      name: 'ppSection6Body',
      desc: '',
      args: [],
    );
  }

  /// `7. Children's Privacy`
  String get ppSection7Title {
    return Intl.message(
      '7. Children\'s Privacy',
      name: 'ppSection7Title',
      desc: '',
      args: [],
    );
  }

  /// `Riff is not intended for users under the age of 13. We do not knowingly collect personal information from children under 13. If we become aware that a child under 13 has provided us with personal information, we will delete it immediately.`
  String get ppSection7Body {
    return Intl.message(
      'Riff is not intended for users under the age of 13. We do not knowingly collect personal information from children under 13. If we become aware that a child under 13 has provided us with personal information, we will delete it immediately.',
      name: 'ppSection7Body',
      desc: '',
      args: [],
    );
  }

  /// `8. Your Rights & Choices`
  String get ppSection8Title {
    return Intl.message(
      '8. Your Rights & Choices',
      name: 'ppSection8Title',
      desc: '',
      args: [],
    );
  }

  /// `Access & correction — You can view and update your profile information at any time through Settings.\n\nAccount deletion — You can delete your account from Settings → Account. This permanently removes your profile, posts, and personal data within 30 days.\n\nNotifications — Manage push notification preferences in Settings → Notifications or through your device's system settings.`
  String get ppSection8Body {
    return Intl.message(
      'Access & correction — You can view and update your profile information at any time through Settings.\n\nAccount deletion — You can delete your account from Settings → Account. This permanently removes your profile, posts, and personal data within 30 days.\n\nNotifications — Manage push notification preferences in Settings → Notifications or through your device\'s system settings.',
      name: 'ppSection8Body',
      desc: '',
      args: [],
    );
  }

  /// `9. Cookies & Local Storage`
  String get ppSection9Title {
    return Intl.message(
      '9. Cookies & Local Storage',
      name: 'ppSection9Title',
      desc: '',
      args: [],
    );
  }

  /// `Riff uses local device storage (SharedPreferences) to securely store your authentication tokens and user preferences such as theme settings. This data is stored only on your device and is cleared when you log out.`
  String get ppSection9Body {
    return Intl.message(
      'Riff uses local device storage (SharedPreferences) to securely store your authentication tokens and user preferences such as theme settings. This data is stored only on your device and is cleared when you log out.',
      name: 'ppSection9Body',
      desc: '',
      args: [],
    );
  }

  /// `10. Changes to This Policy`
  String get ppSection10Title {
    return Intl.message(
      '10. Changes to This Policy',
      name: 'ppSection10Title',
      desc: '',
      args: [],
    );
  }

  /// `We may update this Privacy Policy from time to time. When we make significant changes, we will notify you via in-app notification or email. Continued use of Riff after changes are posted constitutes your acceptance of the updated policy.\n\nLast updated: June 2026.`
  String get ppSection10Body {
    return Intl.message(
      'We may update this Privacy Policy from time to time. When we make significant changes, we will notify you via in-app notification or email. Continued use of Riff after changes are posted constitutes your acceptance of the updated policy.\n\nLast updated: June 2026.',
      name: 'ppSection10Body',
      desc: '',
      args: [],
    );
  }

  /// `11. Contact Us`
  String get ppSection11Title {
    return Intl.message(
      '11. Contact Us',
      name: 'ppSection11Title',
      desc: '',
      args: [],
    );
  }

  /// `If you have questions, concerns, or requests regarding this Privacy Policy or your personal data, please contact us at:\n\nEmail: magddevf@gmail.com\n`
  String get ppSection11Body {
    return Intl.message(
      'If you have questions, concerns, or requests regarding this Privacy Policy or your personal data, please contact us at:\n\nEmail: magddevf@gmail.com\n',
      name: 'ppSection11Body',
      desc: '',
      args: [],
    );
  }

  /// `Profile Settings`
  String get profileSettingsDrawer {
    return Intl.message(
      'Profile Settings',
      name: 'profileSettingsDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Edit your profile info`
  String get editYourProfile {
    return Intl.message(
      'Edit your profile info',
      name: 'editYourProfile',
      desc: '',
      args: [],
    );
  }

  /// `Profile Settings`
  String get profileSettingsTitle {
    return Intl.message(
      'Profile Settings',
      name: 'profileSettingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Update your name, username, email, and music genres.`
  String get profileSettingsSubtitle {
    return Intl.message(
      'Update your name, username, email, and music genres.',
      name: 'profileSettingsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get usernameLabel {
    return Intl.message('Username', name: 'usernameLabel', desc: '', args: []);
  }

  /// `e.g. john_doe`
  String get usernameHint {
    return Intl.message(
      'e.g. john_doe',
      name: 'usernameHint',
      desc: '',
      args: [],
    );
  }

  /// `Checking…`
  String get usernameChecking {
    return Intl.message(
      'Checking…',
      name: 'usernameChecking',
      desc: '',
      args: [],
    );
  }

  /// `Username is available`
  String get usernameAvailable {
    return Intl.message(
      'Username is available',
      name: 'usernameAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Username is already taken`
  String get usernameTaken {
    return Intl.message(
      'Username is already taken',
      name: 'usernameTaken',
      desc: '',
      args: [],
    );
  }

  /// `This is your current username`
  String get usernameUnchanged {
    return Intl.message(
      'This is your current username',
      name: 'usernameUnchanged',
      desc: '',
      args: [],
    );
  }

  /// `Email Address`
  String get emailSettingsLabel {
    return Intl.message(
      'Email Address',
      name: 'emailSettingsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter your email`
  String get emailSettingsHint {
    return Intl.message(
      'Enter your email',
      name: 'emailSettingsHint',
      desc: '',
      args: [],
    );
  }

  /// `Music Genres`
  String get genresSettingsLabel {
    return Intl.message(
      'Music Genres',
      name: 'genresSettingsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Tap to select the genres you love`
  String get genresSettingsSubtitle {
    return Intl.message(
      'Tap to select the genres you love',
      name: 'genresSettingsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Save Changes`
  String get saveProfileBtn {
    return Intl.message(
      'Save Changes',
      name: 'saveProfileBtn',
      desc: '',
      args: [],
    );
  }

  /// `Profile updated successfully!`
  String get profileSavedSuccess {
    return Intl.message(
      'Profile updated successfully!',
      name: 'profileSavedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save profile. Please try again.`
  String get profileSavedFailure {
    return Intl.message(
      'Failed to save profile. Please try again.',
      name: 'profileSavedFailure',
      desc: '',
      args: [],
    );
  }

  /// `Username is required`
  String get usernameRequired {
    return Intl.message(
      'Username is required',
      name: 'usernameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Email is required`
  String get emailRequired {
    return Intl.message(
      'Email is required',
      name: 'emailRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid email address`
  String get emailInvalid {
    return Intl.message(
      'Enter a valid email address',
      name: 'emailInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Email cannot be changed for Google accounts`
  String get googleAccountEmailNote {
    return Intl.message(
      'Email cannot be changed for Google accounts',
      name: 'googleAccountEmailNote',
      desc: '',
      args: [],
    );
  }

  /// `Select at least one genre`
  String get noGenresSelected {
    return Intl.message(
      'Select at least one genre',
      name: 'noGenresSelected',
      desc: '',
      args: [],
    );
  }

  /// `Select Genres`
  String get selectGenresTitle {
    return Intl.message(
      'Select Genres',
      name: 'selectGenresTitle',
      desc: '',
      args: [],
    );
  }

  /// `About Riff`
  String get aboutUsDrawer {
    return Intl.message(
      'About Riff',
      name: 'aboutUsDrawer',
      desc: '',
      args: [],
    );
  }

  /// `Our story and the team`
  String get aboutUsDrawerSubtitle {
    return Intl.message(
      'Our story and the team',
      name: 'aboutUsDrawerSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `About Riff`
  String get aboutUsTitle {
    return Intl.message('About Riff', name: 'aboutUsTitle', desc: '', args: []);
  }

  /// `Your Music. Your People.`
  String get aboutUsTagline {
    return Intl.message(
      'Your Music. Your People.',
      name: 'aboutUsTagline',
      desc: '',
      args: [],
    );
  }

  /// `Riff is a music-first social platform built for musicians, producers, and passionate listeners. Share what you're playing, discover who's listening to the same tracks, connect with fellow artists, and grow your musical community — all in one place.`
  String get aboutUsDescription {
    return Intl.message(
      'Riff is a music-first social platform built for musicians, producers, and passionate listeners. Share what you\'re playing, discover who\'s listening to the same tracks, connect with fellow artists, and grow your musical community — all in one place.',
      name: 'aboutUsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Our Mission`
  String get aboutUsMission {
    return Intl.message(
      'Our Mission',
      name: 'aboutUsMission',
      desc: '',
      args: [],
    );
  }

  /// `Music is universal, but finding your people isn't always easy. Riff exists to close that gap — giving every musician and music lover a space to express themselves, share their sound, and connect authentically.`
  String get aboutUsMissionBody {
    return Intl.message(
      'Music is universal, but finding your people isn\'t always easy. Riff exists to close that gap — giving every musician and music lover a space to express themselves, share their sound, and connect authentically.',
      name: 'aboutUsMissionBody',
      desc: '',
      args: [],
    );
  }

  /// `Meet the Developer`
  String get aboutUsDeveloperTitle {
    return Intl.message(
      'Meet the Developer',
      name: 'aboutUsDeveloperTitle',
      desc: '',
      args: [],
    );
  }

  /// `Magd`
  String get aboutUsDeveloperName {
    return Intl.message(
      'Magd',
      name: 'aboutUsDeveloperName',
      desc: '',
      args: [],
    );
  }

  /// `Founder & Full-Stack Developer`
  String get aboutUsDeveloperRole {
    return Intl.message(
      'Founder & Full-Stack Developer',
      name: 'aboutUsDeveloperRole',
      desc: '',
      args: [],
    );
  }

  /// `Magd is a passionate Flutter developer who built Riff from the ground up — from backend architecture to pixel-perfect UI. A music lover himself, he created Riff to solve a real problem: there's no great social space designed purely for the music community.`
  String get aboutUsDeveloperBio {
    return Intl.message(
      'Magd is a passionate Flutter developer who built Riff from the ground up — from backend architecture to pixel-perfect UI. A music lover himself, he created Riff to solve a real problem: there\'s no great social space designed purely for the music community.',
      name: 'aboutUsDeveloperBio',
      desc: '',
      args: [],
    );
  }

  /// `Get in touch`
  String get aboutUsContactLabel {
    return Intl.message(
      'Get in touch',
      name: 'aboutUsContactLabel',
      desc: '',
      args: [],
    );
  }

  /// `magddevf@gmail.com`
  String get aboutUsContactEmail {
    return Intl.message(
      'magddevf@gmail.com',
      name: 'aboutUsContactEmail',
      desc: '',
      args: [],
    );
  }

  /// `Version`
  String get aboutUsVersion {
    return Intl.message('Version', name: 'aboutUsVersion', desc: '', args: []);
  }

  /// `Made with ❤️ for the music community`
  String get aboutUsMadeWith {
    return Intl.message(
      'Made with ❤️ for the music community',
      name: 'aboutUsMadeWith',
      desc: '',
      args: [],
    );
  }

  /// `You're offline`
  String get offlineBannerTitle {
    return Intl.message(
      'You\'re offline',
      name: 'offlineBannerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Showing saved content`
  String get offlineBannerSubtitle {
    return Intl.message(
      'Showing saved content',
      name: 'offlineBannerSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Back online`
  String get offlineBackOnline {
    return Intl.message(
      'Back online',
      name: 'offlineBackOnline',
      desc: '',
      args: [],
    );
  }

  /// `Offline — showing content saved earlier`
  String get offlineCachedNotice {
    return Intl.message(
      'Offline — showing content saved earlier',
      name: 'offlineCachedNotice',
      desc: '',
      args: [],
    );
  }

  /// `Offline — saved {time}`
  String offlineCachedNoticeWithTime(Object time) {
    return Intl.message(
      'Offline — saved $time',
      name: 'offlineCachedNoticeWithTime',
      desc: '',
      args: [time],
    );
  }

  /// `You're offline and nothing was saved for this screen yet.`
  String get offlineNothingSaved {
    return Intl.message(
      'You\'re offline and nothing was saved for this screen yet.',
      name: 'offlineNothingSaved',
      desc: '',
      args: [],
    );
  }

  /// `This will work again once you're back online.`
  String get offlineRetryWhenBack {
    return Intl.message(
      'This will work again once you\'re back online.',
      name: 'offlineRetryWhenBack',
      desc: '',
      args: [],
    );
  }

  /// `You're offline — try again once you reconnect`
  String get offlineActionUnavailable {
    return Intl.message(
      'You\'re offline — try again once you reconnect',
      name: 'offlineActionUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Sending…`
  String get messageSending {
    return Intl.message('Sending…', name: 'messageSending', desc: '', args: []);
  }

  /// `Not sent`
  String get messageFailed {
    return Intl.message('Not sent', name: 'messageFailed', desc: '', args: []);
  }

  /// `Retry`
  String get messageRetrySend {
    return Intl.message('Retry', name: 'messageRetrySend', desc: '', args: []);
  }

  /// `Discard`
  String get messageDiscard {
    return Intl.message('Discard', name: 'messageDiscard', desc: '', args: []);
  }

  /// `This message wasn't sent`
  String get messageFailedSheetTitle {
    return Intl.message(
      'This message wasn\'t sent',
      name: 'messageFailedSheetTitle',
      desc: '',
      args: [],
    );
  }

  /// `Message deleted`
  String get messageDeletedLabel {
    return Intl.message(
      'Message deleted',
      name: 'messageDeletedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Edit message`
  String get editMessageOption {
    return Intl.message(
      'Edit message',
      name: 'editMessageOption',
      desc: '',
      args: [],
    );
  }

  /// `edited`
  String get messageEditedLabel {
    return Intl.message(
      'edited',
      name: 'messageEditedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Editing message`
  String get editingMessageTitle {
    return Intl.message(
      'Editing message',
      name: 'editingMessageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Cancel edit`
  String get cancelEditTooltip {
    return Intl.message(
      'Cancel edit',
      name: 'cancelEditTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get saveEditBtn {
    return Intl.message('Save', name: 'saveEditBtn', desc: '', args: []);
  }

  /// `Couldn't save the edit`
  String get messageEditFailed {
    return Intl.message(
      'Couldn\'t save the edit',
      name: 'messageEditFailed',
      desc: '',
      args: [],
    );
  }

  /// `React`
  String get reactToMessageTitle {
    return Intl.message(
      'React',
      name: 'reactToMessageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Remove my reaction`
  String get removeReactionOption {
    return Intl.message(
      'Remove my reaction',
      name: 'removeReactionOption',
      desc: '',
      args: [],
    );
  }

  /// `Recording…`
  String get recordingInProgress {
    return Intl.message(
      'Recording…',
      name: 'recordingInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Paused`
  String get recordingPaused {
    return Intl.message('Paused', name: 'recordingPaused', desc: '', args: []);
  }

  /// `Reply`
  String get replyMessageOption {
    return Intl.message(
      'Reply',
      name: 'replyMessageOption',
      desc: '',
      args: [],
    );
  }

  /// `Replying to {name}`
  String replyingToLabel(Object name) {
    return Intl.message(
      'Replying to $name',
      name: 'replyingToLabel',
      desc: '',
      args: [name],
    );
  }

  /// `Cancel reply`
  String get cancelReplyTooltip {
    return Intl.message(
      'Cancel reply',
      name: 'cancelReplyTooltip',
      desc: '',
      args: [],
    );
  }

  /// `You`
  String get replyToYou {
    return Intl.message('You', name: 'replyToYou', desc: '', args: []);
  }

  /// `Original message unavailable`
  String get originalMessageUnavailable {
    return Intl.message(
      'Original message unavailable',
      name: 'originalMessageUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Likes`
  String get postLikesTitle {
    return Intl.message('Likes', name: 'postLikesTitle', desc: '', args: []);
  }

  /// `No likes yet`
  String get noLikesYet {
    return Intl.message('No likes yet', name: 'noLikesYet', desc: '', args: []);
  }

  /// `When people like this post, they'll show up here.`
  String get noLikesYetSubtitle {
    return Intl.message(
      'When people like this post, they\'ll show up here.',
      name: 'noLikesYetSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't connect to Spotify`
  String get spotifyConnectFailed {
    return Intl.message(
      'Couldn\'t connect to Spotify',
      name: 'spotifyConnectFailed',
      desc: '',
      args: [],
    );
  }

  /// `Spotify isn't available in this version of Riff.`
  String get spotifyConnectUnavailable {
    return Intl.message(
      'Spotify isn\'t available in this version of Riff.',
      name: 'spotifyConnectUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Connected to Spotify, but we couldn't tell Riff — others won't see your track yet.`
  String get spotifyConnectedNotShared {
    return Intl.message(
      'Connected to Spotify, but we couldn\'t tell Riff — others won\'t see your track yet.',
      name: 'spotifyConnectedNotShared',
      desc: '',
      args: [],
    );
  }

  /// `Try again`
  String get spotifyConnectRetry {
    return Intl.message(
      'Try again',
      name: 'spotifyConnectRetry',
      desc: '',
      args: [],
    );
  }

  /// `Delete account`
  String get deleteAccountTitle {
    return Intl.message(
      'Delete account',
      name: 'deleteAccountTitle',
      desc: '',
      args: [],
    );
  }

  /// `Delete account`
  String get deleteAccountMenuItem {
    return Intl.message(
      'Delete account',
      name: 'deleteAccountMenuItem',
      desc: '',
      args: [],
    );
  }

  /// `Permanently delete your Riff account`
  String get deleteAccountHeadline {
    return Intl.message(
      'Permanently delete your Riff account',
      name: 'deleteAccountHeadline',
      desc: '',
      args: [],
    );
  }

  /// `This can't be undone. Your account and everything in it is deleted straight away.`
  String get deleteAccountWarning {
    return Intl.message(
      'This can\'t be undone. Your account and everything in it is deleted straight away.',
      name: 'deleteAccountWarning',
      desc: '',
      args: [],
    );
  }

  /// `This removes:`
  String get deleteAccountRemovedIntro {
    return Intl.message(
      'This removes:',
      name: 'deleteAccountRemovedIntro',
      desc: '',
      args: [],
    );
  }

  /// `Your profile — name, username, email, bio, photo, instruments and genres`
  String get deleteAccountRemovedProfile {
    return Intl.message(
      'Your profile — name, username, email, bio, photo, instruments and genres',
      name: 'deleteAccountRemovedProfile',
      desc: '',
      args: [],
    );
  }

  /// `Your posts, reels, comments and likes`
  String get deleteAccountRemovedContent {
    return Intl.message(
      'Your posts, reels, comments and likes',
      name: 'deleteAccountRemovedContent',
      desc: '',
      args: [],
    );
  }

  /// `Your messages and conversations`
  String get deleteAccountRemovedMessages {
    return Intl.message(
      'Your messages and conversations',
      name: 'deleteAccountRemovedMessages',
      desc: '',
      args: [],
    );
  }

  /// `Your followers, the people you follow, and your blocked list`
  String get deleteAccountRemovedSocial {
    return Intl.message(
      'Your followers, the people you follow, and your blocked list',
      name: 'deleteAccountRemovedSocial',
      desc: '',
      args: [],
    );
  }

  /// `Enter your password to confirm`
  String get deleteAccountPasswordLabel {
    return Intl.message(
      'Enter your password to confirm',
      name: 'deleteAccountPasswordLabel',
      desc: '',
      args: [],
    );
  }

  /// `Type your username ({username}) to confirm`
  String deleteAccountUsernameLabel(Object username) {
    return Intl.message(
      'Type your username ($username) to confirm',
      name: 'deleteAccountUsernameLabel',
      desc: '',
      args: [username],
    );
  }

  /// `Enter your password`
  String get deleteAccountPasswordRequired {
    return Intl.message(
      'Enter your password',
      name: 'deleteAccountPasswordRequired',
      desc: '',
      args: [],
    );
  }

  /// `That doesn't match your username`
  String get deleteAccountUsernameMismatch {
    return Intl.message(
      'That doesn\'t match your username',
      name: 'deleteAccountUsernameMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Delete my account`
  String get deleteAccountButton {
    return Intl.message(
      'Delete my account',
      name: 'deleteAccountButton',
      desc: '',
      args: [],
    );
  }

  /// `Delete your account?`
  String get deleteAccountConfirmTitle {
    return Intl.message(
      'Delete your account?',
      name: 'deleteAccountConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your account and all of your content will be permanently deleted. This can't be undone.`
  String get deleteAccountConfirmBody {
    return Intl.message(
      'Your account and all of your content will be permanently deleted. This can\'t be undone.',
      name: 'deleteAccountConfirmBody',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get deleteAccountConfirmAction {
    return Intl.message(
      'Delete',
      name: 'deleteAccountConfirmAction',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get deleteAccountCancel {
    return Intl.message(
      'Cancel',
      name: 'deleteAccountCancel',
      desc: '',
      args: [],
    );
  }

  /// `Incorrect password`
  String get deleteAccountWrongPassword {
    return Intl.message(
      'Incorrect password',
      name: 'deleteAccountWrongPassword',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't delete your account. Please try again.`
  String get deleteAccountFailed {
    return Intl.message(
      'Couldn\'t delete your account. Please try again.',
      name: 'deleteAccountFailed',
      desc: '',
      args: [],
    );
  }

  /// `Your account has been deleted.`
  String get deleteAccountSuccess {
    return Intl.message(
      'Your account has been deleted.',
      name: 'deleteAccountSuccess',
      desc: '',
      args: [],
    );
  }

  /// `That video is too large to upload. Please choose a shorter clip.`
  String get videoTooLarge {
    return Intl.message(
      'That video is too large to upload. Please choose a shorter clip.',
      name: 'videoTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Didn't get the email?`
  String get emailNotReceived {
    return Intl.message(
      'Didn\'t get the email?',
      name: 'emailNotReceived',
      desc: '',
      args: [],
    );
  }

  /// `We've sent another code.`
  String get resendCodeSent {
    return Intl.message(
      'We\'ve sent another code.',
      name: 'resendCodeSent',
      desc: '',
      args: [],
    );
  }

  /// `You can ask for another code in {seconds}s`
  String resendCodeWait(Object seconds) {
    return Intl.message(
      'You can ask for another code in ${seconds}s',
      name: 'resendCodeWait',
      desc: '',
      args: [seconds],
    );
  }

  /// `No camera is available on this device.`
  String get cameraUnavailable {
    return Intl.message(
      'No camera is available on this device.',
      name: 'cameraUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't capture that. Please try again.`
  String get cameraCaptureFailed {
    return Intl.message(
      'Couldn\'t capture that. Please try again.',
      name: 'cameraCaptureFailed',
      desc: '',
      args: [],
    );
  }

  /// `Riff needs camera access to take photos and videos.`
  String get cameraPermissionNeeded {
    return Intl.message(
      'Riff needs camera access to take photos and videos.',
      name: 'cameraPermissionNeeded',
      desc: '',
      args: [],
    );
  }

  /// `Open settings`
  String get openSettings {
    return Intl.message(
      'Open settings',
      name: 'openSettings',
      desc: '',
      args: [],
    );
  }

  /// `Take photo`
  String get takePhoto {
    return Intl.message('Take photo', name: 'takePhoto', desc: '', args: []);
  }

  /// `Take photo or video`
  String get takePhotoOrVideo {
    return Intl.message(
      'Take photo or video',
      name: 'takePhotoOrVideo',
      desc: '',
      args: [],
    );
  }

  /// `Stop recording`
  String get stopRecording {
    return Intl.message(
      'Stop recording',
      name: 'stopRecording',
      desc: '',
      args: [],
    );
  }

  /// `Release to stop`
  String get releaseToStop {
    return Intl.message(
      'Release to stop',
      name: 'releaseToStop',
      desc: '',
      args: [],
    );
  }

  /// `Tap for a photo, hold to record`
  String get cameraHint {
    return Intl.message(
      'Tap for a photo, hold to record',
      name: 'cameraHint',
      desc: '',
      args: [],
    );
  }

  /// `Photo`
  String get photoMode {
    return Intl.message('Photo', name: 'photoMode', desc: '', args: []);
  }

  /// `Video`
  String get videoMode {
    return Intl.message('Video', name: 'videoMode', desc: '', args: []);
  }

  /// `Switch camera`
  String get switchCamera {
    return Intl.message(
      'Switch camera',
      name: 'switchCamera',
      desc: '',
      args: [],
    );
  }

  /// `Flash off`
  String get flashOff {
    return Intl.message('Flash off', name: 'flashOff', desc: '', args: []);
  }

  /// `Flash on`
  String get flashOn {
    return Intl.message('Flash on', name: 'flashOn', desc: '', args: []);
  }

  /// `Flash automatic`
  String get flashAuto {
    return Intl.message(
      'Flash automatic',
      name: 'flashAuto',
      desc: '',
      args: [],
    );
  }

  /// `Recording, {time}`
  String recordingElapsed(Object time) {
    return Intl.message(
      'Recording, $time',
      name: 'recordingElapsed',
      desc: '',
      args: [time],
    );
  }

  /// `All`
  String get allPhotos {
    return Intl.message('All', name: 'allPhotos', desc: '', args: []);
  }

  /// `Allow photo access to pick from your gallery`
  String get galleryPermissionNeeded {
    return Intl.message(
      'Allow photo access to pick from your gallery',
      name: 'galleryPermissionNeeded',
      desc: '',
      args: [],
    );
  }

  /// `That item couldn't be opened. Try another.`
  String get galleryItemUnavailable {
    return Intl.message(
      'That item couldn\'t be opened. Try another.',
      name: 'galleryItemUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Photo`
  String get galleryPhotoItem {
    return Intl.message('Photo', name: 'galleryPhotoItem', desc: '', args: []);
  }

  /// `Video, {duration}`
  String galleryVideoItem(Object duration) {
    return Intl.message(
      'Video, $duration',
      name: 'galleryVideoItem',
      desc: '',
      args: [duration],
    );
  }

  /// `Add {count}`
  String addSelected(Object count) {
    return Intl.message(
      'Add $count',
      name: 'addSelected',
      desc: '',
      args: [count],
    );
  }

  /// `Couldn't start that conversation.`
  String get couldNotStartConversation {
    return Intl.message(
      'Couldn\'t start that conversation.',
      name: 'couldNotStartConversation',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the group.`
  String get failedToUpdateGroup {
    return Intl.message(
      'Could not update the group.',
      name: 'failedToUpdateGroup',
      desc: '',
      args: [],
    );
  }

  /// `Play on {platform}`
  String playOnPlatform(String platform) {
    return Intl.message(
      'Play on $platform',
      name: 'playOnPlatform',
      desc: '',
      args: [platform],
    );
  }

  /// `Watch on {platform}`
  String watchOnPlatform(String platform) {
    return Intl.message(
      'Watch on $platform',
      name: 'watchOnPlatform',
      desc: '',
      args: [platform],
    );
  }

  /// `Open link`
  String get openExternalLink {
    return Intl.message(
      'Open link',
      name: 'openExternalLink',
      desc: '',
      args: [],
    );
  }

  /// `Sharing from {platform}`
  String sharingFromPlatform(String platform) {
    return Intl.message(
      'Sharing from $platform',
      name: 'sharingFromPlatform',
      desc: '',
      args: [platform],
    );
  }

  /// `Today`
  String get chatDayToday {
    return Intl.message('Today', name: 'chatDayToday', desc: '', args: []);
  }

  /// `Yesterday`
  String get chatDayYesterday {
    return Intl.message(
      'Yesterday',
      name: 'chatDayYesterday',
      desc: '',
      args: [],
    );
  }

  /// `Start with a sound`
  String get chatStartTitle {
    return Intl.message(
      'Start with a sound',
      name: 'chatStartTitle',
      desc: '',
      args: [],
    );
  }

  /// `Send {name} a message, a voice note or a track.`
  String chatStartBody(String name) {
    return Intl.message(
      'Send $name a message, a voice note or a track.',
      name: 'chatStartBody',
      desc: '',
      args: [name],
    );
  }

  /// `The band is here`
  String get groupStartTitle {
    return Intl.message(
      'The band is here',
      name: 'groupStartTitle',
      desc: '',
      args: [],
    );
  }

  /// `Say when, where, and who brings the cables.`
  String get groupStartBody {
    return Intl.message(
      'Say when, where, and who brings the cables.',
      name: 'groupStartBody',
      desc: '',
      args: [],
    );
  }

  /// `No conversations yet`
  String get chatsEmptyTitle {
    return Intl.message(
      'No conversations yet',
      name: 'chatsEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Search for someone to start chatting.`
  String get chatsEmptyBody {
    return Intl.message(
      'Search for someone to start chatting.',
      name: 'chatsEmptyBody',
      desc: '',
      args: [],
    );
  }

  /// `Messages from people you don't follow land here first.`
  String get requestsEmptyBody {
    return Intl.message(
      'Messages from people you don\'t follow land here first.',
      name: 'requestsEmptyBody',
      desc: '',
      args: [],
    );
  }

  /// `Try a different name.`
  String get searchTryAnotherName {
    return Intl.message(
      'Try a different name.',
      name: 'searchTryAnotherName',
      desc: '',
      args: [],
    );
  }

  /// `Check your connection and try again.`
  String get checkConnectionTryAgain {
    return Intl.message(
      'Check your connection and try again.',
      name: 'checkConnectionTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Riff needs microphone access to record a voice note.`
  String get microphoneNeeded {
    return Intl.message(
      'Riff needs microphone access to record a voice note.',
      name: 'microphoneNeeded',
      desc: '',
      args: [],
    );
  }

  /// `This photo won't load`
  String get photoWontLoad {
    return Intl.message(
      'This photo won\'t load',
      name: 'photoWontLoad',
      desc: '',
      args: [],
    );
  }

  /// `Not sent. Tap to retry`
  String get messageNotSentTapRetry {
    return Intl.message(
      'Not sent. Tap to retry',
      name: 'messageNotSentTapRetry',
      desc: '',
      args: [],
    );
  }

  /// `You: {text}`
  String chatPreviewYou(String text) {
    return Intl.message(
      'You: $text',
      name: 'chatPreviewYou',
      desc: '',
      args: [text],
    );
  }

  /// `{count, plural, =1{1 member} other{{count} members}}`
  String groupMemberCount(num count) {
    return Intl.plural(
      count,
      one: '1 member',
      other: '$count members',
      name: 'groupMemberCount',
      desc: '',
      args: [count],
    );
  }

  /// `Edit group`
  String get editGroupTitle {
    return Intl.message(
      'Edit group',
      name: 'editGroupTitle',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the photo.`
  String get groupPhotoFailed {
    return Intl.message(
      'Could not update the photo.',
      name: 'groupPhotoFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not create the group.`
  String get groupCreateFailed {
    return Intl.message(
      'Could not create the group.',
      name: 'groupCreateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Voice note`
  String get voiceNoteLabel {
    return Intl.message(
      'Voice note',
      name: 'voiceNoteLabel',
      desc: '',
      args: [],
    );
  }

  /// `Play`
  String get voicePlay {
    return Intl.message('Play', name: 'voicePlay', desc: '', args: []);
  }

  /// `Pause`
  String get voicePause {
    return Intl.message('Pause', name: 'voicePause', desc: '', args: []);
  }

  /// `Playback speed`
  String get voiceSpeed {
    return Intl.message(
      'Playback speed',
      name: 'voiceSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Record a voice note`
  String get recordVoiceNote {
    return Intl.message(
      'Record a voice note',
      name: 'recordVoiceNote',
      desc: '',
      args: [],
    );
  }

  /// `Resume recording`
  String get resumeRecording {
    return Intl.message(
      'Resume recording',
      name: 'resumeRecording',
      desc: '',
      args: [],
    );
  }

  /// `Pause recording`
  String get pauseRecording {
    return Intl.message(
      'Pause recording',
      name: 'pauseRecording',
      desc: '',
      args: [],
    );
  }

  /// `Discard recording`
  String get discardRecording {
    return Intl.message(
      'Discard recording',
      name: 'discardRecording',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get sendMessage {
    return Intl.message('Send', name: 'sendMessage', desc: '', args: []);
  }

  /// `More options`
  String get moreOptions {
    return Intl.message(
      'More options',
      name: 'moreOptions',
      desc: '',
      args: [],
    );
  }

  /// `Sent`
  String get statusSent {
    return Intl.message('Sent', name: 'statusSent', desc: '', args: []);
  }

  /// `Delivered`
  String get statusDelivered {
    return Intl.message(
      'Delivered',
      name: 'statusDelivered',
      desc: '',
      args: [],
    );
  }

  /// `Read`
  String get statusRead {
    return Intl.message('Read', name: 'statusRead', desc: '', args: []);
  }

  /// `File`
  String get fileLabel {
    return Intl.message('File', name: 'fileLabel', desc: '', args: []);
  }

  /// `Riff had a problem loading this. Try again.`
  String get serverProblemTryAgain {
    return Intl.message(
      'Riff had a problem loading this. Try again.',
      name: 'serverProblemTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Nothing saved here`
  String get offlineNothingSavedTitle {
    return Intl.message(
      'Nothing saved here',
      name: 'offlineNothingSavedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Try again once you reconnect.`
  String get offlineTryAgain {
    return Intl.message(
      'Try again once you reconnect.',
      name: 'offlineTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `just now`
  String get savedJustNow {
    return Intl.message('just now', name: 'savedJustNow', desc: '', args: []);
  }

  /// `{count} min ago`
  String savedMinutesAgo(int count) {
    return Intl.message(
      '$count min ago',
      name: 'savedMinutesAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count} h ago`
  String savedHoursAgo(int count) {
    return Intl.message(
      '$count h ago',
      name: 'savedHoursAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count} d ago`
  String savedDaysAgo(int count) {
    return Intl.message(
      '$count d ago',
      name: 'savedDaysAgo',
      desc: '',
      args: [count],
    );
  }

  /// `Home`
  String get tabHome {
    return Intl.message('Home', name: 'tabHome', desc: '', args: []);
  }

  /// `New post`
  String get tabPost {
    return Intl.message('New post', name: 'tabPost', desc: '', args: []);
  }

  /// `Profile`
  String get tabProfile {
    return Intl.message('Profile', name: 'tabProfile', desc: '', args: []);
  }

  /// `This account is private`
  String get accountIsPrivate {
    return Intl.message(
      'This account is private',
      name: 'accountIsPrivate',
      desc: '',
      args: [],
    );
  }

  /// `Only approved followers can see these posts`
  String get onlyFollowersSeePosts {
    return Intl.message(
      'Only approved followers can see these posts',
      name: 'onlyFollowersSeePosts',
      desc: '',
      args: [],
    );
  }

  /// `Edit profile`
  String get editProfileBtn {
    return Intl.message(
      'Edit profile',
      name: 'editProfileBtn',
      desc: '',
      args: [],
    );
  }

  /// `Block`
  String get blockLabel {
    return Intl.message('Block', name: 'blockLabel', desc: '', args: []);
  }

  /// `Block @{username}?`
  String blockUserTitle(String username) {
    return Intl.message(
      'Block @$username?',
      name: 'blockUserTitle',
      desc: '',
      args: [username],
    );
  }

  /// `They won't be able to message you or see your posts. You can unblock them from the menu at any time.`
  String get blockUserBody {
    return Intl.message(
      'They won\'t be able to message you or see your posts. You can unblock them from the menu at any time.',
      name: 'blockUserBody',
      desc: '',
      args: [],
    );
  }

  /// `@{username} has been blocked.`
  String userBlocked(String username) {
    return Intl.message(
      '@$username has been blocked.',
      name: 'userBlocked',
      desc: '',
      args: [username],
    );
  }

  /// `Could not block this account. Try again.`
  String get blockFailed {
    return Intl.message(
      'Could not block this account. Try again.',
      name: 'blockFailed',
      desc: '',
      args: [],
    );
  }

  /// `Why are you reporting this account?`
  String get whyReportingAccount {
    return Intl.message(
      'Why are you reporting this account?',
      name: 'whyReportingAccount',
      desc: '',
      args: [],
    );
  }

  /// `Impersonation`
  String get impersonation {
    return Intl.message(
      'Impersonation',
      name: 'impersonation',
      desc: '',
      args: [],
    );
  }

  /// `{name} follows you. Remove them too?`
  String removeFollowerBody(String name) {
    return Intl.message(
      '$name follows you. Remove them too?',
      name: 'removeFollowerBody',
      desc: '',
      args: [name],
    );
  }

  /// `Could not start this chat. Try again.`
  String get couldNotStartChat {
    return Intl.message(
      'Could not start this chat. Try again.',
      name: 'couldNotStartChat',
      desc: '',
      args: [],
    );
  }

  /// `Listening now on Spotify`
  String get listeningNow {
    return Intl.message(
      'Listening now on Spotify',
      name: 'listeningNow',
      desc: '',
      args: [],
    );
  }

  /// `Last played on Spotify`
  String get lastPlayed {
    return Intl.message(
      'Last played on Spotify',
      name: 'lastPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Show what you're playing`
  String get spotifyPromptTitle {
    return Intl.message(
      'Show what you\'re playing',
      name: 'spotifyPromptTitle',
      desc: '',
      args: [],
    );
  }

  /// `Followers see it live`
  String get spotifyPromptBody {
    return Intl.message(
      'Followers see it live',
      name: 'spotifyPromptBody',
      desc: '',
      args: [],
    );
  }

  /// `Connect Spotify`
  String get connectSpotifyBtn {
    return Intl.message(
      'Connect Spotify',
      name: 'connectSpotifyBtn',
      desc: '',
      args: [],
    );
  }

  /// `Nothing playing`
  String get spotifyNothingPlaying {
    return Intl.message(
      'Nothing playing',
      name: 'spotifyNothingPlaying',
      desc: '',
      args: [],
    );
  }

  /// `Connected to Spotify`
  String get spotifyConnected {
    return Intl.message(
      'Connected to Spotify',
      name: 'spotifyConnected',
      desc: '',
      args: [],
    );
  }

  /// `Connecting to Spotify`
  String get spotifyConnecting {
    return Intl.message(
      'Connecting to Spotify',
      name: 'spotifyConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Approve access in the browser`
  String get spotifyApprove {
    return Intl.message(
      'Approve access in the browser',
      name: 'spotifyApprove',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect Spotify`
  String get disconnectSpotify {
    return Intl.message(
      'Disconnect Spotify',
      name: 'disconnectSpotify',
      desc: '',
      args: [],
    );
  }

  /// `Share song`
  String get shareSong {
    return Intl.message('Share song', name: 'shareSong', desc: '', args: []);
  }

  /// `Log out?`
  String get logOutTitle {
    return Intl.message('Log out?', name: 'logOutTitle', desc: '', args: []);
  }

  /// `You'll need to sign in again to see your messages.`
  String get logOutBody {
    return Intl.message(
      'You\'ll need to sign in again to see your messages.',
      name: 'logOutBody',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load this setting. Tap to try again.`
  String get privacyLoadFailed {
    return Intl.message(
      'Couldn\'t load this setting. Tap to try again.',
      name: 'privacyLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: '',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: '',
      args: [],
    );
  }

  /// `Unblock`
  String get unblockBtn {
    return Intl.message('Unblock', name: 'unblockBtn', desc: '', args: []);
  }

  /// `Unblock user?`
  String get unblockTitle {
    return Intl.message(
      'Unblock user?',
      name: 'unblockTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to unblock @{username}?`
  String unblockBody(String username) {
    return Intl.message(
      'Are you sure you want to unblock @$username?',
      name: 'unblockBody',
      desc: '',
      args: [username],
    );
  }

  /// `Could not unblock this account. Try again.`
  String get unblockFailed {
    return Intl.message(
      'Could not unblock this account. Try again.',
      name: 'unblockFailed',
      desc: '',
      args: [],
    );
  }

  /// `No blocked users`
  String get noBlockedUsers {
    return Intl.message(
      'No blocked users',
      name: 'noBlockedUsers',
      desc: '',
      args: [],
    );
  }

  /// `Users you block won't appear in your feed or searches.`
  String get noBlockedUsersBody {
    return Intl.message(
      'Users you block won\'t appear in your feed or searches.',
      name: 'noBlockedUsersBody',
      desc: '',
      args: [],
    );
  }

  /// `Full name is required`
  String get fullNameRequired {
    return Intl.message(
      'Full name is required',
      name: 'fullNameRequired',
      desc: '',
      args: [],
    );
  }

  /// `e.g. John Doe`
  String get fullNameExample {
    return Intl.message(
      'e.g. John Doe',
      name: 'fullNameExample',
      desc: '',
      args: [],
    );
  }

  /// `Instruments`
  String get instrumentsLabel {
    return Intl.message(
      'Instruments',
      name: 'instrumentsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Tap to select the instruments you play`
  String get instrumentsSubtitle {
    return Intl.message(
      'Tap to select the instruments you play',
      name: 'instrumentsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `e.g. Dark mode for comments`
  String get pleaseDescribeFeatureHint {
    return Intl.message(
      'e.g. Dark mode for comments',
      name: 'pleaseDescribeFeatureHint',
      desc: '',
      args: [],
    );
  }

  /// `Send us an email`
  String get sendUsAnEmail {
    return Intl.message(
      'Send us an email',
      name: 'sendUsAnEmail',
      desc: '',
      args: [],
    );
  }

  /// `Find your people`
  String get findYourPeople {
    return Intl.message(
      'Find your people',
      name: 'findYourPeople',
      desc: '',
      args: [],
    );
  }

  /// `You can find people from Search any time.`
  String get noSuggestionsYetBody {
    return Intl.message(
      'You can find people from Search any time.',
      name: 'noSuggestionsYetBody',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't upload your photo. Try again.`
  String get photoUploadFailed {
    return Intl.message(
      'Couldn\'t upload your photo. Try again.',
      name: 'photoUploadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't send another code. Try again.`
  String get resendCodeFailed {
    return Intl.message(
      'Couldn\'t send another code. Try again.',
      name: 'resendCodeFailed',
      desc: '',
      args: [],
    );
  }

  /// `Enter code`
  String get enterCodeTitle {
    return Intl.message(
      'Enter code',
      name: 'enterCodeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your privacy matters`
  String get gateTitle {
    return Intl.message(
      'Your privacy matters',
      name: 'gateTitle',
      desc: '',
      args: [],
    );
  }

  /// `Riff keeps your account details, posts and messages so the app can work. We do not sell your personal data.`
  String get gateBody {
    return Intl.message(
      'Riff keeps your account details, posts and messages so the app can work. We do not sell your personal data.',
      name: 'gateBody',
      desc: '',
      args: [],
    );
  }

  /// `Read the Privacy Policy`
  String get gateRead {
    return Intl.message(
      'Read the Privacy Policy',
      name: 'gateRead',
      desc: '',
      args: [],
    );
  }

  /// `Decline`
  String get gateDecline {
    return Intl.message('Decline', name: 'gateDecline', desc: '', args: []);
  }

  /// `Cannot Continue`
  String get gateDeclinedTitle {
    return Intl.message(
      'Cannot Continue',
      name: 'gateDeclinedTitle',
      desc: '',
      args: [],
    );
  }

  /// `You need to accept the Privacy Policy to use Riff.`
  String get gateDeclinedBody {
    return Intl.message(
      'You need to accept the Privacy Policy to use Riff.',
      name: 'gateDeclinedBody',
      desc: '',
      args: [],
    );
  }

  /// `Close App`
  String get gateCloseApp {
    return Intl.message('Close App', name: 'gateCloseApp', desc: '', args: []);
  }

  /// `Go Back`
  String get gateGoBack {
    return Intl.message('Go Back', name: 'gateGoBack', desc: '', args: []);
  }

  /// `Your feed starts here`
  String get feedStartsHere {
    return Intl.message(
      'Your feed starts here',
      name: 'feedStartsHere',
      desc: '',
      args: [],
    );
  }

  /// `Popular posts`
  String get popularPosts {
    return Intl.message(
      'Popular posts',
      name: 'popularPosts',
      desc: '',
      args: [],
    );
  }

  /// `Trending`
  String get trendingLabel {
    return Intl.message('Trending', name: 'trendingLabel', desc: '', args: []);
  }

  /// `Shared a post`
  String get sharedAPost {
    return Intl.message(
      'Shared a post',
      name: 'sharedAPost',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't share this post. Try again.`
  String get failedToSharePost {
    return Intl.message(
      'Couldn\'t share this post. Try again.',
      name: 'failedToSharePost',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't update your like. Try again.`
  String get failedToLikePost {
    return Intl.message(
      'Couldn\'t update your like. Try again.',
      name: 'failedToLikePost',
      desc: '',
      args: [],
    );
  }

  /// `Your comment`
  String get yourComment {
    return Intl.message(
      'Your comment',
      name: 'yourComment',
      desc: '',
      args: [],
    );
  }

  /// `{n} of {total}`
  String photoCounter(String n, String total) {
    return Intl.message(
      '$n of $total',
      name: 'photoCounter',
      desc: '',
      args: [n, total],
    );
  }

  /// `See who liked this`
  String get seeLikes {
    return Intl.message(
      'See who liked this',
      name: 'seeLikes',
      desc: '',
      args: [],
    );
  }

  /// `Views`
  String get viewsLabel {
    return Intl.message('Views', name: 'viewsLabel', desc: '', args: []);
  }

  /// `Send comment`
  String get sendComment {
    return Intl.message(
      'Send comment',
      name: 'sendComment',
      desc: '',
      args: [],
    );
  }

  /// `Post options`
  String get postOptionsLabel {
    return Intl.message(
      'Post options',
      name: 'postOptionsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Comment options`
  String get commentOptionsLabel {
    return Intl.message(
      'Comment options',
      name: 'commentOptionsLabel',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 like} other{{count} likes}}`
  String commentLikes(int count) {
    return Intl.plural(
      count,
      one: '1 like',
      other: '$count likes',
      name: 'commentLikes',
      desc: '',
      args: [count],
    );
  }

  /// `New post`
  String get newPostTitle {
    return Intl.message('New post', name: 'newPostTitle', desc: '', args: []);
  }

  /// `Camera is off`
  String get cameraOffTitle {
    return Intl.message(
      'Camera is off',
      name: 'cameraOffTitle',
      desc: '',
      args: [],
    );
  }

  /// `No camera found`
  String get noCameraTitle {
    return Intl.message(
      'No camera found',
      name: 'noCameraTitle',
      desc: '',
      args: [],
    );
  }

  /// `Riff can only see the photos you picked`
  String get limitedPhotosNotice {
    return Intl.message(
      'Riff can only see the photos you picked',
      name: 'limitedPhotosNotice',
      desc: '',
      args: [],
    );
  }

  /// `Change`
  String get changeSelection {
    return Intl.message('Change', name: 'changeSelection', desc: '', args: []);
  }

  /// `Open camera`
  String get openCameraLabel {
    return Intl.message(
      'Open camera',
      name: 'openCameraLabel',
      desc: '',
      args: [],
    );
  }

  /// `Playback speed`
  String get playbackSpeedTitle {
    return Intl.message(
      'Playback speed',
      name: 'playbackSpeedTitle',
      desc: '',
      args: [],
    );
  }

  /// `This video won't play on your phone.`
  String get reelWontPlay {
    return Intl.message(
      'This video won\'t play on your phone.',
      name: 'reelWontPlay',
      desc: '',
      args: [],
    );
  }

  /// `No reels yet`
  String get noReelsTitle {
    return Intl.message(
      'No reels yet',
      name: 'noReelsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Post a video to get started!`
  String get noReelsBody {
    return Intl.message(
      'Post a video to get started!',
      name: 'noReelsBody',
      desc: '',
      args: [],
    );
  }

  /// `View post`
  String get viewPostLabel {
    return Intl.message('View post', name: 'viewPostLabel', desc: '', args: []);
  }

  /// `Remove`
  String get removeMediaLabel {
    return Intl.message('Remove', name: 'removeMediaLabel', desc: '', args: []);
  }

  /// `Videos up to {minutes} minutes`
  String videosUpToMinutes(String minutes) {
    return Intl.message(
      'Videos up to $minutes minutes',
      name: 'videosUpToMinutes',
      desc: '',
      args: [minutes],
    );
  }

  /// `shared your post.`
  String get sharedYourPost {
    return Intl.message(
      'shared your post.',
      name: 'sharedYourPost',
      desc: '',
      args: [],
    );
  }

  /// `Likes, comments and follows show up here.`
  String get notificationsEmptyBody {
    return Intl.message(
      'Likes, comments and follows show up here.',
      name: 'notificationsEmptyBody',
      desc: '',
      args: [],
    );
  }

  /// `Notifications are off`
  String get notificationsOffTitle {
    return Intl.message(
      'Notifications are off',
      name: 'notificationsOffTitle',
      desc: '',
      args: [],
    );
  }

  /// `Turn them on to hear about messages`
  String get notificationsOffBody {
    return Intl.message(
      'Turn them on to hear about messages',
      name: 'notificationsOffBody',
      desc: '',
      args: [],
    );
  }

  /// `Your post was flagged`
  String get yourPostFlagged {
    return Intl.message(
      'Your post was flagged',
      name: 'yourPostFlagged',
      desc: '',
      args: [],
    );
  }

  /// `Your comment was flagged`
  String get yourCommentFlagged {
    return Intl.message(
      'Your comment was flagged',
      name: 'yourCommentFlagged',
      desc: '',
      args: [],
    );
  }

  /// `A note from Riff`
  String get noteFromRiff {
    return Intl.message(
      'A note from Riff',
      name: 'noteFromRiff',
      desc: '',
      args: [],
    );
  }

  /// `Tap to see why`
  String get tapToSeeWhy {
    return Intl.message(
      'Tap to see why',
      name: 'tapToSeeWhy',
      desc: '',
      args: [],
    );
  }

  /// `Comment was deleted or unavailable.`
  String get commentUnavailable {
    return Intl.message(
      'Comment was deleted or unavailable.',
      name: 'commentUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Post this comment was on`
  String get commentWasOnPost {
    return Intl.message(
      'Post this comment was on',
      name: 'commentWasOnPost',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't answer that request. Try again.`
  String get followRequestFailed {
    return Intl.message(
      'Couldn\'t answer that request. Try again.',
      name: 'followRequestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't update that follow. Try again.`
  String get followFailed {
    return Intl.message(
      'Couldn\'t update that follow. Try again.',
      name: 'followFailed',
      desc: '',
      args: [],
    );
  }

  /// `Unfollow {name}?`
  String unfollowConfirmTitle(String name) {
    return Intl.message(
      'Unfollow $name?',
      name: 'unfollowConfirmTitle',
      desc: '',
      args: [name],
    );
  }

  /// `just now`
  String get timeJustNow {
    return Intl.message('just now', name: 'timeJustNow', desc: '', args: []);
  }

  /// `{count}m ago`
  String timeMinutesAgo(String count) {
    return Intl.message(
      '${count}m ago',
      name: 'timeMinutesAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count}h ago`
  String timeHoursAgo(String count) {
    return Intl.message(
      '${count}h ago',
      name: 'timeHoursAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count}d ago`
  String timeDaysAgo(String count) {
    return Intl.message(
      '${count}d ago',
      name: 'timeDaysAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 week ago} other{{count} weeks ago}}`
  String timeWeeksAgo(num count) {
    return Intl.plural(
      count,
      one: '1 week ago',
      other: '$count weeks ago',
      name: 'timeWeeksAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 month ago} other{{count} months ago}}`
  String timeMonthsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 month ago',
      other: '$count months ago',
      name: 'timeMonthsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 year ago} other{{count} years ago}}`
  String timeYearsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 year ago',
      other: '$count years ago',
      name: 'timeYearsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `You can follow them again any time.`
  String get unfollowConfirmBody {
    return Intl.message(
      'You can follow them again any time.',
      name: 'unfollowConfirmBody',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
