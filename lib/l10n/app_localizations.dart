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
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Smart Words'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @playNow.
  ///
  /// In en, this message translates to:
  /// **'Play Now'**
  String get playNow;

  /// No description provided for @dailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallenge;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @timeUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s Up!'**
  String get timeUp;

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well Done!'**
  String get wellDone;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong!'**
  String get wrong;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed! 🎉'**
  String get completed;

  /// No description provided for @wordBuilder.
  ///
  /// In en, this message translates to:
  /// **'Word Builder'**
  String get wordBuilder;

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

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @puzzleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Language'**
  String get puzzleLanguage;

  /// No description provided for @both.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get both;

  /// No description provided for @random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get random;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @selectDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Select Difficulty'**
  String get selectDifficulty;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @energy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energy;

  /// No description provided for @hearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get hearts;

  /// No description provided for @refillIn.
  ///
  /// In en, this message translates to:
  /// **'Refill in'**
  String get refillIn;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coins;

  /// No description provided for @diamonds.
  ///
  /// In en, this message translates to:
  /// **'Diamonds'**
  String get diamonds;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @exitGame.
  ///
  /// In en, this message translates to:
  /// **'Exit Game?'**
  String get exitGame;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit? Progress will be lost.'**
  String get exitConfirm;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @noEnergy.
  ///
  /// In en, this message translates to:
  /// **'No energy!'**
  String get noEnergy;

  /// No description provided for @noPuzzles.
  ///
  /// In en, this message translates to:
  /// **'No puzzles found'**
  String get noPuzzles;

  /// No description provided for @notEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins!'**
  String get notEnoughCoins;

  /// No description provided for @completeWord.
  ///
  /// In en, this message translates to:
  /// **'Complete the word!'**
  String get completeWord;

  /// No description provided for @alreadyFound.
  ///
  /// In en, this message translates to:
  /// **'Already found!'**
  String get alreadyFound;

  /// No description provided for @invalidWord.
  ///
  /// In en, this message translates to:
  /// **'Invalid word!'**
  String get invalidWord;

  /// No description provided for @foundWords.
  ///
  /// In en, this message translates to:
  /// **'Found Words:'**
  String get foundWords;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToPlay;

  /// No description provided for @howToPlayDesc.
  ///
  /// In en, this message translates to:
  /// **'🟩 Green: Correct letter in correct position\n🟧 Orange: Correct letter in wrong position\n⬜ Gray: Letter not in word\n\nYou have 5 attempts!'**
  String get howToPlayDesc;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @challengeComplete.
  ///
  /// In en, this message translates to:
  /// **'🎉 Challenge Complete!'**
  String get challengeComplete;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed ❌'**
  String get failed;

  /// No description provided for @theWordWas.
  ///
  /// In en, this message translates to:
  /// **'The word was:'**
  String get theWordWas;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @noDailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'No daily challenge available'**
  String get noDailyChallenge;

  /// No description provided for @guessTheWord.
  ///
  /// In en, this message translates to:
  /// **'Guess the Word!'**
  String get guessTheWord;

  /// No description provided for @dailyChallengeDesc.
  ///
  /// In en, this message translates to:
  /// **'Find the hidden word in 5 attempts or less'**
  String get dailyChallengeDesc;

  /// No description provided for @lettersHint.
  ///
  /// In en, this message translates to:
  /// **'Available letters:'**
  String get lettersHint;

  /// No description provided for @winReward.
  ///
  /// In en, this message translates to:
  /// **'🏆 Win: +50 coins'**
  String get winReward;

  /// No description provided for @losePenalty.
  ///
  /// In en, this message translates to:
  /// **'❌ Lose: Streak ends'**
  String get losePenalty;

  /// No description provided for @attemptsInfo.
  ///
  /// In en, this message translates to:
  /// **'Attempts:'**
  String get attemptsInfo;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @puzzles.
  ///
  /// In en, this message translates to:
  /// **'Puzzles'**
  String get puzzles;

  /// No description provided for @auditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit Log'**
  String get auditLog;

  /// No description provided for @admins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get admins;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @activityRate.
  ///
  /// In en, this message translates to:
  /// **'Activity Rate'**
  String get activityRate;

  /// No description provided for @newThisWeek.
  ///
  /// In en, this message translates to:
  /// **'New this week'**
  String get newThisWeek;

  /// No description provided for @solved.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get solved;

  /// No description provided for @solutionRate.
  ///
  /// In en, this message translates to:
  /// **'Solution Rate'**
  String get solutionRate;

  /// No description provided for @solutions.
  ///
  /// In en, this message translates to:
  /// **'Solutions'**
  String get solutions;

  /// No description provided for @allUsers.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allUsers;

  /// No description provided for @activeUsers.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeUsers;

  /// No description provided for @bannedUsers.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get bannedUsers;

  /// No description provided for @newUsers.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newUsers;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search by username or email...'**
  String get searchUsers;

  /// No description provided for @ban.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get ban;

  /// No description provided for @unban.
  ///
  /// In en, this message translates to:
  /// **'Unban'**
  String get unban;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsers;

  /// No description provided for @totalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total Users'**
  String get totalUsers;

  /// No description provided for @searchPlayer.
  ///
  /// In en, this message translates to:
  /// **'Search for player...'**
  String get searchPlayer;

  /// No description provided for @noPlayers.
  ///
  /// In en, this message translates to:
  /// **'No players'**
  String get noPlayers;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @puzzlesSolved.
  ///
  /// In en, this message translates to:
  /// **'Puzzles Solved'**
  String get puzzlesSolved;

  /// No description provided for @copyUid.
  ///
  /// In en, this message translates to:
  /// **'Copy UID'**
  String get copyUid;

  /// No description provided for @uidCopied.
  ///
  /// In en, this message translates to:
  /// **'UID copied'**
  String get uidCopied;

  /// No description provided for @dataUpdated.
  ///
  /// In en, this message translates to:
  /// **'Data updated'**
  String get dataUpdated;

  /// No description provided for @searchPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Search puzzles...'**
  String get searchPuzzles;

  /// No description provided for @importPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importPuzzles;

  /// No description provided for @exportPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportPuzzles;

  /// No description provided for @addPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Add Puzzle'**
  String get addPuzzle;

  /// No description provided for @totalActivePuzzles.
  ///
  /// In en, this message translates to:
  /// **'Total Active Puzzles'**
  String get totalActivePuzzles;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'of total'**
  String get ofTotal;

  /// No description provided for @puzzleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} puzzles'**
  String puzzleCount(int count);

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @costs.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @addOffer.
  ///
  /// In en, this message translates to:
  /// **'Add Offer'**
  String get addOffer;

  /// No description provided for @noOffers.
  ///
  /// In en, this message translates to:
  /// **'No offers'**
  String get noOffers;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @activeOffers.
  ///
  /// In en, this message translates to:
  /// **'Active Offers'**
  String get activeOffers;

  /// No description provided for @adsWatched.
  ///
  /// In en, this message translates to:
  /// **'Ads Watched'**
  String get adsWatched;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get noRecords;

  /// No description provided for @purchaseHistory.
  ///
  /// In en, this message translates to:
  /// **'Recent Purchase History'**
  String get purchaseHistory;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get noPurchases;

  /// No description provided for @coinsCosts.
  ///
  /// In en, this message translates to:
  /// **'Coins Costs'**
  String get coinsCosts;

  /// No description provided for @hintCost.
  ///
  /// In en, this message translates to:
  /// **'Hint Cost'**
  String get hintCost;

  /// No description provided for @hintCostDesc.
  ///
  /// In en, this message translates to:
  /// **'Coins per hint'**
  String get hintCostDesc;

  /// No description provided for @skipCost.
  ///
  /// In en, this message translates to:
  /// **'Skip Cost'**
  String get skipCost;

  /// No description provided for @skipCostDesc.
  ///
  /// In en, this message translates to:
  /// **'Coins to skip a puzzle'**
  String get skipCostDesc;

  /// No description provided for @adReward.
  ///
  /// In en, this message translates to:
  /// **'Ad Reward'**
  String get adReward;

  /// No description provided for @adRewardDesc.
  ///
  /// In en, this message translates to:
  /// **'Coins per ad'**
  String get adRewardDesc;

  /// No description provided for @energyCost.
  ///
  /// In en, this message translates to:
  /// **'Energy Cost'**
  String get energyCost;

  /// No description provided for @energyCostDesc.
  ///
  /// In en, this message translates to:
  /// **'Coins per heart'**
  String get energyCostDesc;

  /// No description provided for @energySystem.
  ///
  /// In en, this message translates to:
  /// **'Energy System'**
  String get energySystem;

  /// No description provided for @maxHearts.
  ///
  /// In en, this message translates to:
  /// **'Max Hearts'**
  String get maxHearts;

  /// No description provided for @maxHeartsDesc.
  ///
  /// In en, this message translates to:
  /// **'Maximum hearts'**
  String get maxHeartsDesc;

  /// No description provided for @refillTime.
  ///
  /// In en, this message translates to:
  /// **'Refill Time (minutes)'**
  String get refillTime;

  /// No description provided for @refillTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Minutes to refill one heart'**
  String get refillTimeDesc;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @gameSettings.
  ///
  /// In en, this message translates to:
  /// **'Game Settings'**
  String get gameSettings;

  /// No description provided for @difficultySettings.
  ///
  /// In en, this message translates to:
  /// **'Difficulty Settings'**
  String get difficultySettings;

  /// No description provided for @pointsSettings.
  ///
  /// In en, this message translates to:
  /// **'Points Settings'**
  String get pointsSettings;

  /// No description provided for @timeLimit.
  ///
  /// In en, this message translates to:
  /// **'Time (seconds)'**
  String get timeLimit;

  /// No description provided for @addAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add Admin'**
  String get addAdmin;

  /// No description provided for @removeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove Admin'**
  String get removeAdmin;

  /// No description provided for @fcmSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings (FCM)'**
  String get fcmSettings;

  /// No description provided for @enterKey.
  ///
  /// In en, this message translates to:
  /// **'Please enter the key'**
  String get enterKey;

  /// No description provided for @keySaved.
  ///
  /// In en, this message translates to:
  /// **'Key saved successfully'**
  String get keySaved;

  /// No description provided for @keyFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save key'**
  String get keyFailed;

  /// No description provided for @timeSettings.
  ///
  /// In en, this message translates to:
  /// **'Time Settings (seconds)'**
  String get timeSettings;

  /// No description provided for @pointsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Points Settings'**
  String get pointsSettingsTitle;

  /// No description provided for @second.
  ///
  /// In en, this message translates to:
  /// **'second'**
  String get second;

  /// No description provided for @point.
  ///
  /// In en, this message translates to:
  /// **'point'**
  String get point;

  /// No description provided for @adminManagement.
  ///
  /// In en, this message translates to:
  /// **'Admin Management'**
  String get adminManagement;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset Settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Reset all settings to default values'**
  String get resetSettingsDesc;

  /// No description provided for @cleanupPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Cleanup Disabled Puzzles'**
  String get cleanupPuzzles;

  /// No description provided for @cleanupPuzzlesDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete all disabled puzzles'**
  String get cleanupPuzzlesDesc;

  /// No description provided for @cleanupAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Clear Audit Logs'**
  String get cleanupAuditLogs;

  /// No description provided for @cleanupAuditLogsDesc.
  ///
  /// In en, this message translates to:
  /// **'Delete audit logs older than 30 days'**
  String get cleanupAuditLogsDesc;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @settingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save settings'**
  String get settingsFailed;

  /// No description provided for @newAdminEmail.
  ///
  /// In en, this message translates to:
  /// **'New admin email'**
  String get newAdminEmail;

  /// No description provided for @activityLog.
  ///
  /// In en, this message translates to:
  /// **'Activity Log'**
  String get activityLog;

  /// No description provided for @noLogs.
  ///
  /// In en, this message translates to:
  /// **'No logs'**
  String get noLogs;

  /// No description provided for @filterByAction.
  ///
  /// In en, this message translates to:
  /// **'Filter by action'**
  String get filterByAction;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get filterByDate;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @exitDashboard.
  ///
  /// In en, this message translates to:
  /// **'Exit Dashboard'**
  String get exitDashboard;

  /// No description provided for @exitConfirmDashboard.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit the dashboard?'**
  String get exitConfirmDashboard;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @game.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get game;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @sendNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Notification'**
  String get sendNotification;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @newPuzzle.
  ///
  /// In en, this message translates to:
  /// **'New Puzzle'**
  String get newPuzzle;

  /// No description provided for @newOffer.
  ///
  /// In en, this message translates to:
  /// **'New Offer'**
  String get newOffer;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity'**
  String get noActivity;

  /// No description provided for @newUsersLast7Days.
  ///
  /// In en, this message translates to:
  /// **'New Users (Last 7 Days)'**
  String get newUsersLast7Days;

  /// No description provided for @puzzlesByDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Puzzles by Difficulty'**
  String get puzzlesByDifficulty;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} h ago'**
  String hoursAgo(int hours);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} d ago'**
  String daysAgo(int days);

  /// No description provided for @gameModes.
  ///
  /// In en, this message translates to:
  /// **'Game Modes'**
  String get gameModes;

  /// No description provided for @anagramSettings.
  ///
  /// In en, this message translates to:
  /// **'Anagram Settings'**
  String get anagramSettings;

  /// No description provided for @wordBuilderSettings.
  ///
  /// In en, this message translates to:
  /// **'Word Builder Settings'**
  String get wordBuilderSettings;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @minWordLength.
  ///
  /// In en, this message translates to:
  /// **'Min Word Length'**
  String get minWordLength;

  /// No description provided for @maxWordLength.
  ///
  /// In en, this message translates to:
  /// **'Max Word Length'**
  String get maxWordLength;

  /// No description provided for @allowHints.
  ///
  /// In en, this message translates to:
  /// **'Allow Hints'**
  String get allowHints;

  /// No description provided for @maxAttempts.
  ///
  /// In en, this message translates to:
  /// **'Max Attempts'**
  String get maxAttempts;

  /// No description provided for @gridSize.
  ///
  /// In en, this message translates to:
  /// **'Grid Size'**
  String get gridSize;

  /// No description provided for @minWords.
  ///
  /// In en, this message translates to:
  /// **'Min Words'**
  String get minWords;

  /// No description provided for @bonusPoints.
  ///
  /// In en, this message translates to:
  /// **'Bonus Points'**
  String get bonusPoints;

  /// No description provided for @bonusPointsPerWord.
  ///
  /// In en, this message translates to:
  /// **'Bonus Points Per Word'**
  String get bonusPointsPerWord;

  /// No description provided for @allowDiagonal.
  ///
  /// In en, this message translates to:
  /// **'Allow Diagonal'**
  String get allowDiagonal;

  /// No description provided for @extraTime.
  ///
  /// In en, this message translates to:
  /// **'Extra Time'**
  String get extraTime;

  /// No description provided for @extraTimePerWord.
  ///
  /// In en, this message translates to:
  /// **'Extra Time Per Word'**
  String get extraTimePerWord;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// No description provided for @saveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save Template'**
  String get saveTemplate;

  /// No description provided for @loadTemplate.
  ///
  /// In en, this message translates to:
  /// **'Load Template'**
  String get loadTemplate;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @applyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Apply Template'**
  String get applyTemplate;

  /// No description provided for @customTemplate.
  ///
  /// In en, this message translates to:
  /// **'Custom Template'**
  String get customTemplate;

  /// No description provided for @easyMode.
  ///
  /// In en, this message translates to:
  /// **'Easy Mode'**
  String get easyMode;

  /// No description provided for @balancedMode.
  ///
  /// In en, this message translates to:
  /// **'Balanced Mode'**
  String get balancedMode;

  /// No description provided for @hardcoreMode.
  ///
  /// In en, this message translates to:
  /// **'Hardcore Mode'**
  String get hardcoreMode;

  /// No description provided for @relaxedSettings.
  ///
  /// In en, this message translates to:
  /// **'Relaxed settings for casual players'**
  String get relaxedSettings;

  /// No description provided for @balancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Balanced settings for most players'**
  String get balancedSettings;

  /// No description provided for @challengingSettings.
  ///
  /// In en, this message translates to:
  /// **'Challenging settings for expert players'**
  String get challengingSettings;

  /// No description provided for @successRate.
  ///
  /// In en, this message translates to:
  /// **'Success Rate'**
  String get successRate;

  /// No description provided for @averageTime.
  ///
  /// In en, this message translates to:
  /// **'Average Time'**
  String get averageTime;

  /// No description provided for @popularPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Popular Puzzles'**
  String get popularPuzzles;

  /// No description provided for @validation.
  ///
  /// In en, this message translates to:
  /// **'Validation'**
  String get validation;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Invalid value'**
  String get invalidValue;

  /// No description provided for @valueTooLow.
  ///
  /// In en, this message translates to:
  /// **'Value too low'**
  String get valueTooLow;

  /// No description provided for @valueTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Value too high'**
  String get valueTooHigh;

  /// No description provided for @settingsOverview.
  ///
  /// In en, this message translates to:
  /// **'Settings Overview'**
  String get settingsOverview;

  /// No description provided for @activePuzzlesCount.
  ///
  /// In en, this message translates to:
  /// **'Active Puzzles Count'**
  String get activePuzzlesCount;

  /// No description provided for @averageDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Average Difficulty'**
  String get averageDifficulty;

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last Update'**
  String get lastUpdate;

  /// No description provided for @letters.
  ///
  /// In en, this message translates to:
  /// **'letters'**
  String get letters;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'words'**
  String get words;

  /// No description provided for @attempts.
  ///
  /// In en, this message translates to:
  /// **'attempts'**
  String get attempts;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;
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
      'that was used.');
}
