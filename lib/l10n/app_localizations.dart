import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_sw.dart';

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
    Locale('en'),
    Locale('fr'),
    Locale('sw')
  ];

  /// No description provided for @welcome_label.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome_label;

  /// No description provided for @select_lang.
  ///
  /// In en, this message translates to:
  /// **'Select a language'**
  String get select_lang;

  /// No description provided for @phone_num.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone_num;

  /// No description provided for @tel_num_notice.
  ///
  /// In en, this message translates to:
  /// **'Enter the complete cell phone digits'**
  String get tel_num_notice;

  /// No description provided for @minimum_pass.
  ///
  /// In en, this message translates to:
  /// **'Minimum of 8 characters'**
  String get minimum_pass;

  /// No description provided for @pass_lebel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get pass_lebel;

  /// No description provided for @confirm_pass_label.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirm_pass_label;

  /// No description provided for @do_you_want_to_exit_app.
  ///
  /// In en, this message translates to:
  /// **'Do You Want To Exit The App?'**
  String get do_you_want_to_exit_app;

  /// No description provided for @no_internet_access.
  ///
  /// In en, this message translates to:
  /// **'No Internet access Detected'**
  String get no_internet_access;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Re-Connect and try again'**
  String get reconnect;

  /// No description provided for @exit_lbl.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit_lbl;

  /// No description provided for @reload_lbl.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload_lbl;

  /// No description provided for @join_the_network.
  ///
  /// In en, this message translates to:
  /// **'Join the network to collaborate on public policies'**
  String get join_the_network;

  /// No description provided for @reg_success_msp.
  ///
  /// In en, this message translates to:
  /// **'User Account Created Successfully'**
  String get reg_success_msp;

  /// No description provided for @do_you_want_to.
  ///
  /// In en, this message translates to:
  /// **'Do You Want To'**
  String get do_you_want_to;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout ?'**
  String get logout;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @sign_in_cont.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue shaping public policy'**
  String get sign_in_cont;

  /// No description provided for @enter_email.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Email'**
  String get enter_email;

  /// No description provided for @enter_pass.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Password'**
  String get enter_pass;

  /// No description provided for @dont_have_acc.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dont_have_acc;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @login_failed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get login_failed;

  /// No description provided for @create_acc.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get create_acc;

  /// No description provided for @full_name.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get full_name;

  /// No description provided for @name_required.
  ///
  /// In en, this message translates to:
  /// **'Name Is Required'**
  String get name_required;

  /// No description provided for @enter_location.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Location'**
  String get enter_location;

  /// No description provided for @complete_registration.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get complete_registration;

  /// No description provided for @already_have_acc.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get already_have_acc;

  /// No description provided for @login_here.
  ///
  /// In en, this message translates to:
  /// **'Login Here'**
  String get login_here;

  /// No description provided for @pass_did_not_match.
  ///
  /// In en, this message translates to:
  /// **'Password Did Not Match'**
  String get pass_did_not_match;

  /// No description provided for @policy_inovator.
  ///
  /// In en, this message translates to:
  /// **'Policy Innovator'**
  String get policy_inovator;

  /// No description provided for @view_all.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get view_all;

  /// No description provided for @trending_policy_fixes.
  ///
  /// In en, this message translates to:
  /// **'Trending Public Policy Fixes'**
  String get trending_policy_fixes;

  /// No description provided for @contribute_insight.
  ///
  /// In en, this message translates to:
  /// **'Contribute Insight'**
  String get contribute_insight;

  /// No description provided for @contribute_regional_recommendations.
  ///
  /// In en, this message translates to:
  /// **'Contribute your regional recommendations for cross-border e-commerce harmonization.'**
  String get contribute_regional_recommendations;

  /// No description provided for @digital_trade_sme.
  ///
  /// In en, this message translates to:
  /// **'Digital Trade & SME Frameworks'**
  String get digital_trade_sme;

  /// No description provided for @continatal_focus.
  ///
  /// In en, this message translates to:
  /// **'Continental Focus'**
  String get continatal_focus;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @track_community_policy_outcome.
  ///
  /// In en, this message translates to:
  /// **'Track community policy outcomes, participate in localized forums, and make your voice count where it matters most.'**
  String get track_community_policy_outcome;

  /// No description provided for @realtime_impact.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Impact'**
  String get realtime_impact;

  /// No description provided for @connect_with_policy_makers.
  ///
  /// In en, this message translates to:
  /// **'Connect with policymakers, experts, and citizens across nations to foster transparent and sustainable governance.'**
  String get connect_with_policy_makers;

  /// No description provided for @pan_african_collaborations.
  ///
  /// In en, this message translates to:
  /// **'Pan-African Collaboration'**
  String get pan_african_collaborations;

  /// No description provided for @engage_directly_with_civic_initiatives.
  ///
  /// In en, this message translates to:
  /// **'Engage directly with civic initiatives and contribute meaningful input to transform policy frameworks across Africa.'**
  String get engage_directly_with_civic_initiatives;

  /// No description provided for @shape_public_policy.
  ///
  /// In en, this message translates to:
  /// **'Shape Public Policy'**
  String get shape_public_policy;

  /// No description provided for @be_the_first_to_contribute.
  ///
  /// In en, this message translates to:
  /// **'Be the first to contribute a policy framework or solution to help drive regional transformation.'**
  String get be_the_first_to_contribute;

  /// No description provided for @no_policy_submission_found.
  ///
  /// In en, this message translates to:
  /// **'No policy submissions found'**
  String get no_policy_submission_found;

  /// No description provided for @showing_latest_records.
  ///
  /// In en, this message translates to:
  /// **'Showing latest records'**
  String get showing_latest_records;

  /// No description provided for @all_policy_submissions.
  ///
  /// In en, this message translates to:
  /// **'All Policy Submissions'**
  String get all_policy_submissions;

  /// No description provided for @submit_policy_gap.
  ///
  /// In en, this message translates to:
  /// **'Submit Policy Gap'**
  String get submit_policy_gap;

  /// No description provided for @explore_reviews.
  ///
  /// In en, this message translates to:
  /// **'Explore, review, and track public policy fixes submitted across various sectors.'**
  String get explore_reviews;

  /// No description provided for @community_regional_proposals.
  ///
  /// In en, this message translates to:
  /// **'Community & Regional Proposals'**
  String get community_regional_proposals;

  /// No description provided for @search_archive.
  ///
  /// In en, this message translates to:
  /// **'Search Archive'**
  String get search_archive;

  /// No description provided for @all_executive_offices.
  ///
  /// In en, this message translates to:
  /// **'All Executive Offices'**
  String get all_executive_offices;

  /// No description provided for @search_leader_name_state.
  ///
  /// In en, this message translates to:
  /// **'Search leader name, state...'**
  String get search_leader_name_state;

  /// No description provided for @submit_audit_evidence.
  ///
  /// In en, this message translates to:
  /// **'Submit Audit Evidence'**
  String get submit_audit_evidence;

  /// No description provided for @research_teams_are_verifying.
  ///
  /// In en, this message translates to:
  /// **'Research teams are verifying historical gazettes and state budgets. Records shown represent our initial baseline framework.'**
  String get research_teams_are_verifying;

  /// No description provided for @active_registry.
  ///
  /// In en, this message translates to:
  /// **'Active Registry Expansion Phase'**
  String get active_registry;

  /// No description provided for @tracking_past_and_current.
  ///
  /// In en, this message translates to:
  /// **'Tracking past and current executives—measuring campaign promises against actual implementation and fiscal outcomes.'**
  String get tracking_past_and_current;

  /// No description provided for @leadership_track_record.
  ///
  /// In en, this message translates to:
  /// **'Leadership Track Record & Suboptimal Policy Index'**
  String get leadership_track_record;

  /// No description provided for @executive_accountability_archive.
  ///
  /// In en, this message translates to:
  /// **'Executive Accountability & Archive'**
  String get executive_accountability_archive;

  /// No description provided for @executive_accountability_index.
  ///
  /// In en, this message translates to:
  /// **'Executive Accountability Index'**
  String get executive_accountability_index;

  /// No description provided for @submit_policy_fix.
  ///
  /// In en, this message translates to:
  /// **'Submit Policy Fix'**
  String get submit_policy_fix;

  /// No description provided for @ready_to_upload.
  ///
  /// In en, this message translates to:
  /// **'Ready To Upload'**
  String get ready_to_upload;

  /// No description provided for @upload_pdf_or_image.
  ///
  /// In en, this message translates to:
  /// **'Upload PDF or image (Max 10MB)'**
  String get upload_pdf_or_image;

  /// No description provided for @supporting_document.
  ///
  /// In en, this message translates to:
  /// **'Supporting Document or Infographic (Optional)'**
  String get supporting_document;

  /// No description provided for @describe_the_challenge_or_fix.
  ///
  /// In en, this message translates to:
  /// **'Describe the challenge and your proposed structured fix...'**
  String get describe_the_challenge_or_fix;

  /// No description provided for @policy_description.
  ///
  /// In en, this message translates to:
  /// **'Policy Description & Solution'**
  String get policy_description;

  /// No description provided for @please_enter_country_or_scope.
  ///
  /// In en, this message translates to:
  /// **'Please enter a country or scope'**
  String get please_enter_country_or_scope;

  /// No description provided for @enter_lga_or_district.
  ///
  /// In en, this message translates to:
  /// **'Enter LGA or District'**
  String get enter_lga_or_district;

  /// No description provided for @target_country_region.
  ///
  /// In en, this message translates to:
  /// **'Target Country / Region'**
  String get target_country_region;

  /// No description provided for @please_select_a_category.
  ///
  /// In en, this message translates to:
  /// **'Please Select A Category'**
  String get please_select_a_category;

  /// No description provided for @select_sector_category.
  ///
  /// In en, this message translates to:
  /// **'Select sector category'**
  String get select_sector_category;

  /// No description provided for @sector_category.
  ///
  /// In en, this message translates to:
  /// **'Sector Category'**
  String get sector_category;

  /// No description provided for @select_governance_scope.
  ///
  /// In en, this message translates to:
  /// **'Select governance scope'**
  String get select_governance_scope;

  /// No description provided for @governance_scope.
  ///
  /// In en, this message translates to:
  /// **'Governance Scope'**
  String get governance_scope;

  /// No description provided for @policy_title.
  ///
  /// In en, this message translates to:
  /// **'Policy Title'**
  String get policy_title;

  /// No description provided for @submit_actionable_policy.
  ///
  /// In en, this message translates to:
  /// **'Submit actionable policy solutions, framework drafts, or supporting research to influence regional transformation.'**
  String get submit_actionable_policy;

  /// No description provided for @share_a_policy_fix.
  ///
  /// In en, this message translates to:
  /// **'Share a Policy Fix'**
  String get share_a_policy_fix;

  /// No description provided for @failed_to_submit_policy_fix.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit policy fix.'**
  String get failed_to_submit_policy_fix;

  /// No description provided for @policy_fix_submitted.
  ///
  /// In en, this message translates to:
  /// **'Policy fix submitted successfully and pending review!'**
  String get policy_fix_submitted;

  /// No description provided for @describe_the_challenge_and_fix.
  ///
  /// In en, this message translates to:
  /// **'Describe the challenge and the proposed fix'**
  String get describe_the_challenge_and_fix;

  /// No description provided for @please_check_ur_network.
  ///
  /// In en, this message translates to:
  /// **'Please check your network settings and try again'**
  String get please_check_ur_network;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @exit_app.
  ///
  /// In en, this message translates to:
  /// **'Exit App'**
  String get exit_app;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @country_restricted_forum.
  ///
  /// In en, this message translates to:
  /// **'Country-Restricted Forum'**
  String get country_restricted_forum;

  /// No description provided for @room_members.
  ///
  /// In en, this message translates to:
  /// **'Room Members'**
  String get room_members;

  /// No description provided for @room_rules.
  ///
  /// In en, this message translates to:
  /// **'Room Rules'**
  String get room_rules;

  /// No description provided for @strictly_for.
  ///
  /// In en, this message translates to:
  /// **'Strictly For'**
  String get strictly_for;

  /// No description provided for @no_message_in_the.
  ///
  /// In en, this message translates to:
  /// **'No messages in the'**
  String get no_message_in_the;

  /// No description provided for @be_the_first_to_post.
  ///
  /// In en, this message translates to:
  /// **'Be the first to start the conversation!'**
  String get be_the_first_to_post;

  /// No description provided for @type_a_message.
  ///
  /// In en, this message translates to:
  /// **'Type a Message...'**
  String get type_a_message;

  /// No description provided for @no_submitted_policy_found_yet.
  ///
  /// In en, this message translates to:
  /// **'No submitted policies found yet.'**
  String get no_submitted_policy_found_yet;

  /// No description provided for @submitted_by.
  ///
  /// In en, this message translates to:
  /// **'Submitted By'**
  String get submitted_by;

  /// No description provided for @advocacy_agency_update.
  ///
  /// In en, this message translates to:
  /// **'Advocacy & Agency Update'**
  String get advocacy_agency_update;

  /// No description provided for @responsible_agency_ministry.
  ///
  /// In en, this message translates to:
  /// **'RESPONSIBLE AGENCY / MINISTRY'**
  String get responsible_agency_ministry;

  /// No description provided for @official_mark.
  ///
  /// In en, this message translates to:
  /// **'OFFICIAL REMARK'**
  String get official_mark;

  /// No description provided for @proposal_details.
  ///
  /// In en, this message translates to:
  /// **'PROPOSAL DETAILS'**
  String get proposal_details;

  /// No description provided for @post_publications.
  ///
  /// In en, this message translates to:
  /// **'Posts & Publications'**
  String get post_publications;

  /// No description provided for @search_articles_projects.
  ///
  /// In en, this message translates to:
  /// **'Search articles & projects...'**
  String get search_articles_projects;

  /// No description provided for @no_published_post_found.
  ///
  /// In en, this message translates to:
  /// **'No published posts found.'**
  String get no_published_post_found;

  /// No description provided for @load_more.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get load_more;

  /// No description provided for @africa_public_policy_fix.
  ///
  /// In en, this message translates to:
  /// **'Africa Public Policy Fix'**
  String get africa_public_policy_fix;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @my_fixes.
  ///
  /// In en, this message translates to:
  /// **'My Fixes'**
  String get my_fixes;

  /// No description provided for @share_fix.
  ///
  /// In en, this message translates to:
  /// **'Share Fix'**
  String get share_fix;

  /// No description provided for @sub_optimal.
  ///
  /// In en, this message translates to:
  /// **'SubOptimal'**
  String get sub_optimal;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @personal_regional_details.
  ///
  /// In en, this message translates to:
  /// **'Personal & Regional Details'**
  String get personal_regional_details;

  /// No description provided for @sign_out.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get sign_out;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
    case 'sw': return AppLocalizationsSw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
