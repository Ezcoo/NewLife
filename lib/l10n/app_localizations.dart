import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fi.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fi')];

  /// No description provided for @updateError.
  ///
  /// In fi, this message translates to:
  /// **'Tietojen tallentaminen ei onnistunut. Yritä uudelleen.'**
  String get updateError;

  /// No description provided for @addOption.
  ///
  /// In fi, this message translates to:
  /// **'Lisää vaihtoehto'**
  String get addOption;

  /// No description provided for @editOption.
  ///
  /// In fi, this message translates to:
  /// **'Muokkaa vaihtoehtoa'**
  String get editOption;

  /// No description provided for @activityLabel.
  ///
  /// In fi, this message translates to:
  /// **'Mikä voisi auttaa?'**
  String get activityLabel;

  /// No description provided for @activityHint.
  ///
  /// In fi, this message translates to:
  /// **'Esimerkiksi: pidä rauhallinen tauko'**
  String get activityHint;

  /// No description provided for @expectedEffort.
  ///
  /// In fi, this message translates to:
  /// **'Arvioitu kuormitus'**
  String get expectedEffort;

  /// No description provided for @cancel.
  ///
  /// In fi, this message translates to:
  /// **'Peruuta'**
  String get cancel;

  /// No description provided for @saveOption.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna vaihtoehto'**
  String get saveOption;

  /// No description provided for @reflectionTitle.
  ///
  /// In fi, this message translates to:
  /// **'Miten meni?'**
  String get reflectionTitle;

  /// No description provided for @reflectionHint.
  ///
  /// In fi, this message translates to:
  /// **'Voit vastata haluamiisi kohtiin tai jättää kaikki tyhjiksi.'**
  String get reflectionHint;

  /// No description provided for @didItHelp.
  ///
  /// In fi, this message translates to:
  /// **'Auttoiko se?'**
  String get didItHelp;

  /// No description provided for @actualEffort.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka kuormittavaa se oli?'**
  String get actualEffort;

  /// No description provided for @startingDifficulty.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka vaikeaa oli aloittaa?'**
  String get startingDifficulty;

  /// No description provided for @done.
  ///
  /// In fi, this message translates to:
  /// **'Valmis'**
  String get done;

  /// No description provided for @eraseTitle.
  ///
  /// In fi, this message translates to:
  /// **'Poistetaanko paikalliset tiedot?'**
  String get eraseTitle;

  /// No description provided for @eraseWarning.
  ///
  /// In fi, this message translates to:
  /// **'Vaihtoehdot, jaksamisarviot, vaiheiden eteneminen, pistekirjaukset ja palautteet poistetaan pysyvästi. Ulkoasu palautetaan oletukseen.'**
  String get eraseWarning;

  /// No description provided for @erase.
  ///
  /// In fi, this message translates to:
  /// **'Poista'**
  String get erase;

  /// No description provided for @leaveBlank.
  ///
  /// In fi, this message translates to:
  /// **'Jätä tyhjäksi'**
  String get leaveBlank;

  /// No description provided for @today.
  ///
  /// In fi, this message translates to:
  /// **'Tänään'**
  String get today;

  /// No description provided for @dailyPrompt.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka paljon sinulla on tänään voimavaroja?'**
  String get dailyPrompt;

  /// No description provided for @suggestionsPaused.
  ///
  /// In fi, this message translates to:
  /// **'Ehdotukset ovat tauolla loppupäivän.'**
  String get suggestionsPaused;

  /// No description provided for @showSuggestion.
  ///
  /// In fi, this message translates to:
  /// **'Näytä ehdotus'**
  String get showSuggestion;

  /// No description provided for @oneOption.
  ///
  /// In fi, this message translates to:
  /// **'Yksi vaihtoehto'**
  String get oneOption;

  /// No description provided for @triedThis.
  ///
  /// In fi, this message translates to:
  /// **'Kokeilin tätä'**
  String get triedThis;

  /// No description provided for @leaveForToday.
  ///
  /// In fi, this message translates to:
  /// **'Jätä väliin tänään'**
  String get leaveForToday;

  /// No description provided for @addSomethingHint.
  ///
  /// In fi, this message translates to:
  /// **'Lisää jotain, mitä voisit kokeilla.'**
  String get addSomethingHint;

  /// No description provided for @noSuggestion.
  ///
  /// In fi, this message translates to:
  /// **'Tämänhetkiseen jaksamiseesi sopivaa ehdotusta ei ole.'**
  String get noSuggestion;

  /// No description provided for @pauseToday.
  ///
  /// In fi, this message translates to:
  /// **'Pidä tauko loppupäivä'**
  String get pauseToday;

  /// No description provided for @feltWorseLater.
  ///
  /// In fi, this message translates to:
  /// **'Oloni huononi viime kokeilun jälkeen'**
  String get feltWorseLater;

  /// No description provided for @yourOptions.
  ///
  /// In fi, this message translates to:
  /// **'Omat vaihtoehdot'**
  String get yourOptions;

  /// No description provided for @paused.
  ///
  /// In fi, this message translates to:
  /// **'Tauolla'**
  String get paused;

  /// No description provided for @setExpectedEffort.
  ///
  /// In fi, this message translates to:
  /// **'Arvioi kuormitus'**
  String get setExpectedEffort;

  /// No description provided for @resume.
  ///
  /// In fi, this message translates to:
  /// **'Ota käyttöön'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In fi, this message translates to:
  /// **'Siirrä tauolle'**
  String get pause;

  /// No description provided for @eraseLocalData.
  ///
  /// In fi, this message translates to:
  /// **'Poista paikalliset tiedot'**
  String get eraseLocalData;

  /// No description provided for @pauseOptionTitle.
  ///
  /// In fi, this message translates to:
  /// **'Siirretäänkö tämä vaihtoehto tauolle?'**
  String get pauseOptionTitle;

  /// No description provided for @recordAndPause.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna ja siirrä tauolle'**
  String get recordAndPause;

  /// No description provided for @retryOpening.
  ///
  /// In fi, this message translates to:
  /// **'Yritä avata tiedot uudelleen'**
  String get retryOpening;

  /// No description provided for @capacityOptional.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen (valinnainen)'**
  String get capacityOptional;

  /// No description provided for @capacityUnset.
  ///
  /// In fi, this message translates to:
  /// **'Ei arvioitu'**
  String get capacityUnset;

  /// No description provided for @dailyCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Päivän jaksaminen'**
  String get dailyCapacity;

  /// No description provided for @clearCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Tyhjennä arvio'**
  String get clearCapacity;

  /// No description provided for @effortLittle.
  ///
  /// In fi, this message translates to:
  /// **'Vähän'**
  String get effortLittle;

  /// No description provided for @effortSome.
  ///
  /// In fi, this message translates to:
  /// **'Jonkin verran'**
  String get effortSome;

  /// No description provided for @effortLot.
  ///
  /// In fi, this message translates to:
  /// **'Paljon'**
  String get effortLot;

  /// No description provided for @benefitWorse.
  ///
  /// In fi, this message translates to:
  /// **'Olo huononi'**
  String get benefitWorse;

  /// No description provided for @benefitUnchanged.
  ///
  /// In fi, this message translates to:
  /// **'Ei muutosta'**
  String get benefitUnchanged;

  /// No description provided for @benefitHelped.
  ///
  /// In fi, this message translates to:
  /// **'Auttoi'**
  String get benefitHelped;

  /// No description provided for @pauseOptionBody.
  ///
  /// In fi, this message translates to:
  /// **'NewLife tallentaa tiedon olon huononemisesta ja siirtää vaihtoehdon ”{activity}” tauolle. Voit ottaa sen uudelleen käyttöön omista vaihtoehdoistasi.'**
  String pauseOptionBody(String activity);

  /// No description provided for @capacityValue.
  ///
  /// In fi, this message translates to:
  /// **'{value} / {maximum}'**
  String capacityValue(int value, int maximum);

  /// No description provided for @capacitySpokenValue.
  ///
  /// In fi, this message translates to:
  /// **'{value} sadasta'**
  String capacitySpokenValue(int value);

  /// No description provided for @useLightMode.
  ///
  /// In fi, this message translates to:
  /// **'Vaihda vaaleaan tilaan'**
  String get useLightMode;

  /// No description provided for @useDarkMode.
  ///
  /// In fi, this message translates to:
  /// **'Vaihda tummaan tilaan'**
  String get useDarkMode;

  /// No description provided for @saveCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna arvio'**
  String get saveCapacity;

  /// No description provided for @clearCapacityTitle.
  ///
  /// In fi, this message translates to:
  /// **'Tyhjennetäänkö päivän arvio?'**
  String get clearCapacityTitle;

  /// No description provided for @clearCapacityMessage.
  ///
  /// In fi, this message translates to:
  /// **'Tämän päivän tallennettu jaksamisarvio poistetaan.'**
  String get clearCapacityMessage;

  /// No description provided for @selfCareOptions.
  ///
  /// In fi, this message translates to:
  /// **'Arjen hyvinvointiteot'**
  String get selfCareOptions;

  /// No description provided for @selfCareWater.
  ///
  /// In fi, this message translates to:
  /// **'Juo lasillinen vettä'**
  String get selfCareWater;

  /// No description provided for @selfCareTeeth.
  ///
  /// In fi, this message translates to:
  /// **'Harjaa hampaat'**
  String get selfCareTeeth;

  /// No description provided for @selfCareShower.
  ///
  /// In fi, this message translates to:
  /// **'Käy suihkussa'**
  String get selfCareShower;

  /// No description provided for @selfCareWashFace.
  ///
  /// In fi, this message translates to:
  /// **'Pese kasvot'**
  String get selfCareWashFace;

  /// No description provided for @selfCareClothes.
  ///
  /// In fi, this message translates to:
  /// **'Vaihda puhtaat vaatteet'**
  String get selfCareClothes;

  /// No description provided for @selfCareSnack.
  ///
  /// In fi, this message translates to:
  /// **'Syö välipala'**
  String get selfCareSnack;

  /// No description provided for @selfCareRest.
  ///
  /// In fi, this message translates to:
  /// **'Pidä rauhallinen tauko'**
  String get selfCareRest;

  /// No description provided for @selfCareMeal.
  ///
  /// In fi, this message translates to:
  /// **'Syö ateria'**
  String get selfCareMeal;

  /// No description provided for @selfCareToilet.
  ///
  /// In fi, this message translates to:
  /// **'Käy vessassa'**
  String get selfCareToilet;

  /// No description provided for @selfCareHands.
  ///
  /// In fi, this message translates to:
  /// **'Pese kädet'**
  String get selfCareHands;

  /// No description provided for @selfCareMedication.
  ///
  /// In fi, this message translates to:
  /// **'Ota lääkkeesi ohjeen mukaan'**
  String get selfCareMedication;

  /// No description provided for @selfCareLieDown.
  ///
  /// In fi, this message translates to:
  /// **'Lepää hetki makuulla'**
  String get selfCareLieDown;

  /// No description provided for @selfCareSleep.
  ///
  /// In fi, this message translates to:
  /// **'Valmistaudu nukkumaan'**
  String get selfCareSleep;

  /// No description provided for @selfCarePosition.
  ///
  /// In fi, this message translates to:
  /// **'Vaihda mukavampaan asentoon'**
  String get selfCarePosition;

  /// No description provided for @selfCareLight.
  ///
  /// In fi, this message translates to:
  /// **'Säädä valaistus sopivaksi'**
  String get selfCareLight;

  /// No description provided for @selfCareNoise.
  ///
  /// In fi, this message translates to:
  /// **'Vähennä melua ympärilläsi'**
  String get selfCareNoise;

  /// No description provided for @selfCareCurtains.
  ///
  /// In fi, this message translates to:
  /// **'Avaa verhot'**
  String get selfCareCurtains;

  /// No description provided for @selfCareFreshAir.
  ///
  /// In fi, this message translates to:
  /// **'Tuuleta huone'**
  String get selfCareFreshAir;

  /// No description provided for @selfCareScreenBreak.
  ///
  /// In fi, this message translates to:
  /// **'Pidä tauko ruudusta'**
  String get selfCareScreenBreak;

  /// No description provided for @selfCareContact.
  ///
  /// In fi, this message translates to:
  /// **'Lähetä viesti läheiselle'**
  String get selfCareContact;

  /// No description provided for @selfCareAskHelp.
  ///
  /// In fi, this message translates to:
  /// **'Pyydä apua yhteen asiaan'**
  String get selfCareAskHelp;

  /// No description provided for @selfCarePostpone.
  ///
  /// In fi, this message translates to:
  /// **'Siirrä yksi asia myöhemmäksi'**
  String get selfCarePostpone;

  /// No description provided for @customOption.
  ///
  /// In fi, this message translates to:
  /// **'Kirjoita oma vaihtoehto'**
  String get customOption;

  /// No description provided for @openActions.
  ///
  /// In fi, this message translates to:
  /// **'Mitä voisin tehdä?'**
  String get openActions;

  /// No description provided for @wellbeingTitle.
  ///
  /// In fi, this message translates to:
  /// **'Parannetaan vointiasi'**
  String get wellbeingTitle;

  /// No description provided for @selectSelfCare.
  ///
  /// In fi, this message translates to:
  /// **'Valitse hyvinvointiteko'**
  String get selectSelfCare;

  /// No description provided for @pointsSpent.
  ///
  /// In fi, this message translates to:
  /// **'Käytetty tänään: {spent} pistettä'**
  String pointsSpent(int spent);

  /// No description provided for @pointsStatus.
  ///
  /// In fi, this message translates to:
  /// **'Käytetty tänään: {spent} pistettä · Jäljellä: {remaining}'**
  String pointsStatus(int spent, int remaining);

  /// No description provided for @setCapacityForTask.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna päivän jaksamisarvio aloitusnäkymässä, jotta voit kirjata tehtävän pisteet.'**
  String get setCapacityForTask;

  /// No description provided for @taskEffortQuestion.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka monta päivän jaksamispistettä tämä tehtävä vie sinulta?'**
  String get taskEffortQuestion;

  /// No description provided for @taskPointsLabel.
  ///
  /// In fi, this message translates to:
  /// **'Tehtävän jaksamispisteet'**
  String get taskPointsLabel;

  /// No description provided for @logTask.
  ///
  /// In fi, this message translates to:
  /// **'Merkitse tehdyksi'**
  String get logTask;

  /// No description provided for @taskPointCount.
  ///
  /// In fi, this message translates to:
  /// **'{points, plural, one{1 piste} other{{points} pistettä}}'**
  String taskPointCount(int points);

  /// No description provided for @capacityBudgetUnset.
  ///
  /// In fi, this message translates to:
  /// **'Päivän jaksamisarviota ei ole tallennettu.'**
  String get capacityBudgetUnset;

  /// No description provided for @remainingPoints.
  ///
  /// In fi, this message translates to:
  /// **'Jäljellä: {points}'**
  String remainingPoints(int points);

  /// No description provided for @capacityCap.
  ///
  /// In fi, this message translates to:
  /// **'Päivän pistekatto: {points}'**
  String capacityCap(int points);

  /// No description provided for @capacitySpent.
  ///
  /// In fi, this message translates to:
  /// **'Käytetty: {points}'**
  String capacitySpent(int points);

  /// No description provided for @stageNumber.
  ///
  /// In fi, this message translates to:
  /// **'Vaihe {step} / {total}'**
  String stageNumber(int step, int total);

  /// No description provided for @stageStart.
  ///
  /// In fi, this message translates to:
  /// **'Mieti aloittamista'**
  String get stageStart;

  /// No description provided for @stageStartHint.
  ///
  /// In fi, this message translates to:
  /// **'Kuvittele vain ensimmäinen liike tai päätös, jolla aloittaisit.'**
  String get stageStartHint;

  /// No description provided for @stageImagine.
  ///
  /// In fi, this message translates to:
  /// **'Kuvittele koko teko'**
  String get stageImagine;

  /// No description provided for @stageImagineHint.
  ///
  /// In fi, this message translates to:
  /// **'Käy teko rauhassa mielessäsi alusta loppuun.'**
  String get stageImagineHint;

  /// No description provided for @stageTiny.
  ///
  /// In fi, this message translates to:
  /// **'Kokeile pientä valmistelua'**
  String get stageTiny;

  /// No description provided for @stageTinyHint.
  ///
  /// In fi, this message translates to:
  /// **'Valitse yksi hyvin pieni valmistelu, kuten tarvittavan tavaran laittaminen esille. Voit jäädä siihen.'**
  String get stageTinyHint;

  /// No description provided for @stageBigger.
  ///
  /// In fi, this message translates to:
  /// **'Kokeile hieman isompaa askelta'**
  String get stageBigger;

  /// No description provided for @stageBiggerHint.
  ///
  /// In fi, this message translates to:
  /// **'Tee yksi pieni asia lisää. Voit pysähtyä tähän.'**
  String get stageBiggerHint;

  /// No description provided for @stageWaterTiny.
  ///
  /// In fi, this message translates to:
  /// **'Laita lasi valmiiksi.'**
  String get stageWaterTiny;

  /// No description provided for @stageWaterBigger.
  ///
  /// In fi, this message translates to:
  /// **'Täytä lasi vedellä. Voit juoda myöhemmin.'**
  String get stageWaterBigger;

  /// No description provided for @stageTeethTiny.
  ///
  /// In fi, this message translates to:
  /// **'Laita hammasharja esille.'**
  String get stageTeethTiny;

  /// No description provided for @stageTeethBigger.
  ///
  /// In fi, this message translates to:
  /// **'Laita hammastahnaa harjalle. Voit pysähtyä tähän.'**
  String get stageTeethBigger;

  /// No description provided for @stageShowerTiny.
  ///
  /// In fi, this message translates to:
  /// **'Laita pyyhe valmiiksi.'**
  String get stageShowerTiny;

  /// No description provided for @stageShowerBigger.
  ///
  /// In fi, this message translates to:
  /// **'Laita myös vaihtovaatteet valmiiksi. Voit käydä suihkussa myöhemmin.'**
  String get stageShowerBigger;

  /// No description provided for @stageFull.
  ///
  /// In fi, this message translates to:
  /// **'Kokeile koko tekoa'**
  String get stageFull;

  /// No description provided for @stageFullHint.
  ///
  /// In fi, this message translates to:
  /// **'Kokeile koko tekoa, jos se tuntuu nyt sopivalta. Voit myös palata aiempaan vaiheeseen.'**
  String get stageFullHint;

  /// No description provided for @stagePrevious.
  ///
  /// In fi, this message translates to:
  /// **'Palaa aiempaan vaiheeseen'**
  String get stagePrevious;

  /// No description provided for @stageNext.
  ///
  /// In fi, this message translates to:
  /// **'Olen valmis jatkamaan'**
  String get stageNext;

  /// No description provided for @stageAdd.
  ///
  /// In fi, this message translates to:
  /// **'Lisää välivaihe'**
  String get stageAdd;

  /// No description provided for @stageDescription.
  ///
  /// In fi, this message translates to:
  /// **'Oma pieni askel'**
  String get stageDescription;

  /// No description provided for @stageSave.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna välivaihe'**
  String get stageSave;

  /// No description provided for @stageEffortQuestion.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka monta jaksamispistettä tähän vaiheeseen kului?'**
  String get stageEffortQuestion;

  /// No description provided for @stageLog.
  ///
  /// In fi, this message translates to:
  /// **'Merkitse vaihe tehdyksi'**
  String get stageLog;

  /// No description provided for @stageSpendingEntry.
  ///
  /// In fi, this message translates to:
  /// **'{action} · {phase}'**
  String stageSpendingEntry(String action, String phase);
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
      <String>['fi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fi':
      return AppLocalizationsFi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
