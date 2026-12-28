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

  /// No description provided for @statisticsTitle.
  ///
  /// In fi, this message translates to:
  /// **'Tilastot'**
  String get statisticsTitle;

  /// No description provided for @statisticsHighlightsTitle.
  ///
  /// In fi, this message translates to:
  /// **'Tilastopoiminnat'**
  String get statisticsHighlightsTitle;

  /// No description provided for @statisticsHighlightsAttemptOrder.
  ///
  /// In fi, this message translates to:
  /// **'Kirjatut muutokset arviointijärjestyksessä'**
  String get statisticsHighlightsAttemptOrder;

  /// No description provided for @statisticsHighlightsFirstAttempt.
  ///
  /// In fi, this message translates to:
  /// **'Ensimmäinen arvio'**
  String get statisticsHighlightsFirstAttempt;

  /// No description provided for @statisticsHighlightsLastAttempt.
  ///
  /// In fi, this message translates to:
  /// **'Viimeisin arvio'**
  String get statisticsHighlightsLastAttempt;

  /// No description provided for @statisticsHighlightsTrends.
  ///
  /// In fi, this message translates to:
  /// **'Myönteiset muutokset'**
  String get statisticsHighlightsTrends;

  /// No description provided for @statisticsHighlightsChains.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamista tukeneet ketjut'**
  String get statisticsHighlightsChains;

  /// No description provided for @statisticsHighlightsNoTrends.
  ///
  /// In fi, this message translates to:
  /// **'Myönteinen suunta voi näkyä selvemmin, kun arvioita kertyy. Voit jatkaa omaan tahtiisi.'**
  String get statisticsHighlightsNoTrends;

  /// No description provided for @statisticsHighlightsNoChains.
  ///
  /// In fi, this message translates to:
  /// **'Kirjauksista ei vielä erotu selvästi jaksamista tukenutta ketjua. Saat kokeilla yhtä tekoa kerrallaan.'**
  String get statisticsHighlightsNoChains;

  /// No description provided for @statisticsHighlightTrend.
  ///
  /// In fi, this message translates to:
  /// **'{period} tilastossa ”{measure}” näkyy {description}.'**
  String statisticsHighlightTrend(
    String period,
    String measure,
    String description,
  );

  /// No description provided for @statisticsHighlightAction.
  ///
  /// In fi, this message translates to:
  /// **'Teon ”{action}” aikana jaksaminen koheni keskimäärin {description} ({count} arviota).'**
  String statisticsHighlightAction(
    String action,
    String description,
    int count,
  );

  /// No description provided for @statisticsHighlightChain.
  ///
  /// In fi, this message translates to:
  /// **'{chain}. Tämän ketjun aikana jaksaminen koheni keskimäärin {description} ({count} arviota).'**
  String statisticsHighlightChain(String chain, String description, int count);

  /// No description provided for @statisticsShowDetails.
  ///
  /// In fi, this message translates to:
  /// **'Näytä luvut'**
  String get statisticsShowDetails;

  /// No description provided for @statisticsShowCharts.
  ///
  /// In fi, this message translates to:
  /// **'Näytä kuvaajat'**
  String get statisticsShowCharts;

  /// No description provided for @statisticsCapacityTrend.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen ajan mittaan'**
  String get statisticsCapacityTrend;

  /// No description provided for @statisticsRangeWeek.
  ///
  /// In fi, this message translates to:
  /// **'Viimeiset 7 päivää'**
  String get statisticsRangeWeek;

  /// No description provided for @statisticsRangeMonth.
  ///
  /// In fi, this message translates to:
  /// **'Viime kuukausi'**
  String get statisticsRangeMonth;

  /// No description provided for @statisticsRangeHalfYear.
  ///
  /// In fi, this message translates to:
  /// **'Viimeiset 6 kk'**
  String get statisticsRangeHalfYear;

  /// No description provided for @statisticsRangeYear.
  ///
  /// In fi, this message translates to:
  /// **'Viime vuosi'**
  String get statisticsRangeYear;

  /// No description provided for @statisticsRangeAll.
  ///
  /// In fi, this message translates to:
  /// **'Koko historia'**
  String get statisticsRangeAll;

  /// No description provided for @statisticsRangeAvailability.
  ///
  /// In fi, this message translates to:
  /// **'Jakson voi valita, kun historia ulottuu sen alkuun ja jaksolta on vähintään kaksi arviota.'**
  String get statisticsRangeAvailability;

  /// No description provided for @statisticsChangeGroup.
  ///
  /// In fi, this message translates to:
  /// **'Päivän vaihtelut'**
  String get statisticsChangeGroup;

  /// No description provided for @statisticsLevelsGroup.
  ///
  /// In fi, this message translates to:
  /// **'Päivän alku ja loppu'**
  String get statisticsLevelsGroup;

  /// No description provided for @statisticsActionsGroup.
  ///
  /// In fi, this message translates to:
  /// **'Hyvinvointiteot'**
  String get statisticsActionsGroup;

  /// No description provided for @statisticsTrendNet.
  ///
  /// In fi, this message translates to:
  /// **'Muutos jaksamisessa päivän aikana'**
  String get statisticsTrendNet;

  /// No description provided for @statisticsTrendNetDescription.
  ///
  /// In fi, this message translates to:
  /// **'Viimeisin arvio miinus lähtöarvio.'**
  String get statisticsTrendNetDescription;

  /// No description provided for @statisticsTrendActivity.
  ///
  /// In fi, this message translates to:
  /// **'Aktiivisuuden taso päivittäin'**
  String get statisticsTrendActivity;

  /// No description provided for @statisticsTrendActivityDescription.
  ///
  /// In fi, this message translates to:
  /// **'Hyvinvointiteoissa käytetyt ja palautuneet pisteet yhteensä.'**
  String get statisticsTrendActivityDescription;

  /// No description provided for @statisticsTrendStart.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen päivän alussa'**
  String get statisticsTrendStart;

  /// No description provided for @statisticsTrendStartDescription.
  ///
  /// In fi, this message translates to:
  /// **'Kunkin päivän ensimmäinen tallennettu jaksamisarvio.'**
  String get statisticsTrendStartDescription;

  /// No description provided for @statisticsTrendEnd.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen päivän lopussa'**
  String get statisticsTrendEnd;

  /// No description provided for @statisticsTrendEndDescription.
  ///
  /// In fi, this message translates to:
  /// **'Kunkin päivän viimeisin kirjattu jaksaminen. Kuluvalta päivältä näkyy nykyinen arvo.'**
  String get statisticsTrendEndDescription;

  /// No description provided for @statisticsTrendEarly.
  ///
  /// In fi, this message translates to:
  /// **'Suunta hahmottuu, kun kirjauksia kertyy. Voit edetä omaan tahtiisi.'**
  String get statisticsTrendEarly;

  /// No description provided for @statisticsTrendHigher.
  ///
  /// In fi, this message translates to:
  /// **'Viimeaikaiset arviot ovat nousseet. Voit rauhassa huomata, mikä tuntui auttavan.'**
  String get statisticsTrendHigher;

  /// No description provided for @statisticsTrendLower.
  ///
  /// In fi, this message translates to:
  /// **'Viimeaikaiset arviot ovat olleet matalampia. Saat keventää ja levätä, jos siltä tuntuu.'**
  String get statisticsTrendLower;

  /// No description provided for @statisticsTrendSteady.
  ///
  /// In fi, this message translates to:
  /// **'Viimeaikaiset arviot ovat pysyneet melko tasaisina. Pienetkin teot ovat arvokkaita.'**
  String get statisticsTrendSteady;

  /// No description provided for @statisticsTrendPeriodWeek.
  ///
  /// In fi, this message translates to:
  /// **'Viimeisen seitsemän päivän aikana'**
  String get statisticsTrendPeriodWeek;

  /// No description provided for @statisticsTrendPeriodMonth.
  ///
  /// In fi, this message translates to:
  /// **'Viimeisen kuukauden aikana'**
  String get statisticsTrendPeriodMonth;

  /// No description provided for @statisticsTrendPeriodHalfYear.
  ///
  /// In fi, this message translates to:
  /// **'Viimeisten kuuden kuukauden aikana'**
  String get statisticsTrendPeriodHalfYear;

  /// No description provided for @statisticsTrendPeriodYear.
  ///
  /// In fi, this message translates to:
  /// **'Viimeisen vuoden aikana'**
  String get statisticsTrendPeriodYear;

  /// No description provided for @statisticsTrendPeriodAll.
  ///
  /// In fi, this message translates to:
  /// **'Koko tallennetulla jaksolla'**
  String get statisticsTrendPeriodAll;

  /// No description provided for @statisticsSelectedTrendEarly.
  ///
  /// In fi, this message translates to:
  /// **'Suunta hahmottuu, kun tältä jaksolta kertyy lisää kirjauksia.'**
  String get statisticsSelectedTrendEarly;

  /// No description provided for @statisticsSelectedTrendHigher.
  ///
  /// In fi, this message translates to:
  /// **'{period} suunta on ollut nouseva.'**
  String statisticsSelectedTrendHigher(String period);

  /// No description provided for @statisticsSelectedTrendLower.
  ///
  /// In fi, this message translates to:
  /// **'{period} suunta on ollut laskeva.'**
  String statisticsSelectedTrendLower(String period);

  /// No description provided for @statisticsSelectedTrendSteady.
  ///
  /// In fi, this message translates to:
  /// **'{period} suunta on ollut melko tasainen.'**
  String statisticsSelectedTrendSteady(String period);

  /// No description provided for @statisticsLevelNetLower.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamista oli päivän lopussa keskimäärin vähemmän kuin aamulla. Palautumiselle saa antaa tilaa.'**
  String get statisticsLevelNetLower;

  /// No description provided for @statisticsLevelNetHigher.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamista oli päivän lopussa keskimäärin enemmän kuin aamulla.'**
  String get statisticsLevelNetHigher;

  /// No description provided for @statisticsLevelNetSteady.
  ///
  /// In fi, this message translates to:
  /// **'Aamun ja illan jaksamisarviot olivat keskimäärin lähellä toisiaan.'**
  String get statisticsLevelNetSteady;

  /// No description provided for @statisticsLevelActivityLow.
  ///
  /// In fi, this message translates to:
  /// **'Kirjattua aktiivisuutta oli melko vähän. Rauhallisetkin päivät ovat arvokkaita.'**
  String get statisticsLevelActivityLow;

  /// No description provided for @statisticsLevelActivityModerate.
  ///
  /// In fi, this message translates to:
  /// **'Kirjattu aktiivisuus oli tällä jaksolla keskimäärin kohtalaista.'**
  String get statisticsLevelActivityModerate;

  /// No description provided for @statisticsLevelActivityHigh.
  ///
  /// In fi, this message translates to:
  /// **'Kirjattua aktiivisuutta oli tällä jaksolla keskimäärin runsaasti.'**
  String get statisticsLevelActivityHigh;

  /// No description provided for @statisticsLevelCapacityLow.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamisarviot olivat keskimäärin melko matalia. Voit edetä omaan tahtiisi.'**
  String get statisticsLevelCapacityLow;

  /// No description provided for @statisticsLevelCapacityModerate.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamisarviot olivat keskimäärin asteikon keskivaiheilla.'**
  String get statisticsLevelCapacityModerate;

  /// No description provided for @statisticsLevelCapacityHigh.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamisarviot olivat keskimäärin asteikon yläpäässä.'**
  String get statisticsLevelCapacityHigh;

  /// No description provided for @statisticsTrendLineLegend.
  ///
  /// In fi, this message translates to:
  /// **'Katkoviiva näyttää koko jakson suuntauksen.'**
  String get statisticsTrendLineLegend;

  /// No description provided for @statisticsCompletionHigher.
  ///
  /// In fi, this message translates to:
  /// **'Viime aikoina suurempi osa aloituksista on edennyt loppuun. Voit iloita pienistäkin askelista.'**
  String get statisticsCompletionHigher;

  /// No description provided for @statisticsCompletionLower.
  ///
  /// In fi, this message translates to:
  /// **'Viime aikoina osa aloituksista on jäänyt aiempaa useammin kesken. On hyvä pysähtyä, kun siltä tuntuu.'**
  String get statisticsCompletionLower;

  /// No description provided for @statisticsCompletionSteady.
  ///
  /// In fi, this message translates to:
  /// **'Viime aikoina loppuun edenneiden aloitusten osuus on pysynyt melko samana. Aloittaminenkin on arvokasta.'**
  String get statisticsCompletionSteady;

  /// No description provided for @statisticsRiseSmall.
  ///
  /// In fi, this message translates to:
  /// **'loivaa nousua'**
  String get statisticsRiseSmall;

  /// No description provided for @statisticsRiseModerate.
  ///
  /// In fi, this message translates to:
  /// **'selvää nousua'**
  String get statisticsRiseModerate;

  /// No description provided for @statisticsRiseLarge.
  ///
  /// In fi, this message translates to:
  /// **'voimakasta nousua'**
  String get statisticsRiseLarge;

  /// No description provided for @statisticsGainSmall.
  ///
  /// In fi, this message translates to:
  /// **'hieman'**
  String get statisticsGainSmall;

  /// No description provided for @statisticsGainModerate.
  ///
  /// In fi, this message translates to:
  /// **'selvästi'**
  String get statisticsGainModerate;

  /// No description provided for @statisticsGainLarge.
  ///
  /// In fi, this message translates to:
  /// **'paljon'**
  String get statisticsGainLarge;

  /// No description provided for @statisticsDailyCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Päivittäinen jaksaminen'**
  String get statisticsDailyCapacity;

  /// No description provided for @statisticsDailyCapacityRange.
  ///
  /// In fi, this message translates to:
  /// **'Viimeiset seitsemän päivää, joilta on arvio'**
  String get statisticsDailyCapacityRange;

  /// No description provided for @statisticsNoDailyCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Ei vielä tallennettuja jaksamisarvioita.'**
  String get statisticsNoDailyCapacity;

  /// No description provided for @statisticsDailyStart.
  ///
  /// In fi, this message translates to:
  /// **'Päivän alussa: {points}'**
  String statisticsDailyStart(int points);

  /// No description provided for @statisticsDailyEnd.
  ///
  /// In fi, this message translates to:
  /// **'Päivän viimeisin arvio: {points}'**
  String statisticsDailyEnd(int points);

  /// No description provided for @statisticsLoadError.
  ///
  /// In fi, this message translates to:
  /// **'Tilastoja ei voitu avata.'**
  String get statisticsLoadError;

  /// No description provided for @statisticsEmpty.
  ///
  /// In fi, this message translates to:
  /// **'Tilastoja kertyy, kun aloitat hyvinvointitekoja.'**
  String get statisticsEmpty;

  /// No description provided for @statisticsExplanation.
  ///
  /// In fi, this message translates to:
  /// **'Tilastot kertyvät tästä päivityksestä alkaen. Keskiarvot perustuvat annettuihin arvioihin. Teon kokonaisvaikutus lasketaan loppuun merkityistä teoista ja niiden kirjatuista arvioista.'**
  String get statisticsExplanation;

  /// No description provided for @statisticsPreparationTitle.
  ///
  /// In fi, this message translates to:
  /// **'Erityisen hyvin toimivat kokonaisuudet'**
  String get statisticsPreparationTitle;

  /// No description provided for @statisticsPreparationEmpty.
  ///
  /// In fi, this message translates to:
  /// **'Ei vielä tallennettuja ketjuja tai toistuvia yhteyksiä kirjauksissa.'**
  String get statisticsPreparationEmpty;

  /// No description provided for @statisticsPreparationSaved.
  ///
  /// In fi, this message translates to:
  /// **'Tallennetut ketjut'**
  String get statisticsPreparationSaved;

  /// No description provided for @statisticsPreparationOverview.
  ///
  /// In fi, this message translates to:
  /// **'Tällaiset valinnat näyttävät parantavan oloasi erityisen paljon.'**
  String get statisticsPreparationOverview;

  /// No description provided for @statisticsPreparationPossible.
  ///
  /// In fi, this message translates to:
  /// **'Mahdolliset yhteydet'**
  String get statisticsPreparationPossible;

  /// No description provided for @statisticsPreparationSequence.
  ///
  /// In fi, this message translates to:
  /// **'Ensin {first}, sitten {rest}.'**
  String statisticsPreparationSequence(String first, String rest);

  /// No description provided for @statisticsPreparationThen.
  ///
  /// In fi, this message translates to:
  /// **', sitten '**
  String get statisticsPreparationThen;

  /// No description provided for @statisticsHelpfulActions.
  ///
  /// In fi, this message translates to:
  /// **'Jaksamista tukeneet teot'**
  String get statisticsHelpfulActions;

  /// No description provided for @statisticsHelpfulActionsDescription.
  ///
  /// In fi, this message translates to:
  /// **'Enintään viisi tekoa, joiden kirjattu vaikutus jaksamiseen oli keskimäärin myönteisin. Vertailu perustuu loppuun merkittyihin tekoihin, joille on annettu arvio.'**
  String get statisticsHelpfulActionsDescription;

  /// No description provided for @statisticsNoHelpfulActions.
  ///
  /// In fi, this message translates to:
  /// **'Vielä ei erotu tekoa, jonka jälkeen jaksaminen olisi keskimäärin kohentunut. Voit jatkaa omaan tahtiisi.'**
  String get statisticsNoHelpfulActions;

  /// No description provided for @statisticsHelpfulActionResult.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen koheni {positive}/{rated} arvioidulla kerralla.'**
  String statisticsHelpfulActionResult(int positive, int rated);

  /// No description provided for @statisticsHelpfulActionEarly.
  ///
  /// In fi, this message translates to:
  /// **'Tämä on havainto yhdeltä kerralta. Voit rauhassa huomata, miltä teko tuntuu muina päivinä.'**
  String get statisticsHelpfulActionEarly;

  /// No description provided for @statisticsHelpfulActionRepeated.
  ///
  /// In fi, this message translates to:
  /// **'Teko on keskimäärin liittynyt parempaan jaksamiseen. Voit harkita sitä uudelleen, jos se tuntuu sopivalta.'**
  String get statisticsHelpfulActionRepeated;

  /// No description provided for @statisticsSharedSteps.
  ///
  /// In fi, this message translates to:
  /// **'Yhteiset viisi vaihetta'**
  String get statisticsSharedSteps;

  /// No description provided for @statisticsPerAction.
  ///
  /// In fi, this message translates to:
  /// **'Teoittain'**
  String get statisticsPerAction;

  /// No description provided for @statisticsActionTotal.
  ///
  /// In fi, this message translates to:
  /// **'Teon kokonaisvaikutus'**
  String get statisticsActionTotal;

  /// No description provided for @statisticsStepStart.
  ///
  /// In fi, this message translates to:
  /// **'1. Mieti aloittamista'**
  String get statisticsStepStart;

  /// No description provided for @statisticsStepImagine.
  ///
  /// In fi, this message translates to:
  /// **'2. Kuvittele koko teko'**
  String get statisticsStepImagine;

  /// No description provided for @statisticsStepTiny.
  ///
  /// In fi, this message translates to:
  /// **'3. Kokeile pientä askelta'**
  String get statisticsStepTiny;

  /// No description provided for @statisticsStepBigger.
  ///
  /// In fi, this message translates to:
  /// **'4. Kokeile seuraavaa askelta'**
  String get statisticsStepBigger;

  /// No description provided for @statisticsStepFull.
  ///
  /// In fi, this message translates to:
  /// **'5. Kokeile koko tekoa'**
  String get statisticsStepFull;

  /// No description provided for @statisticsNoAttempts.
  ///
  /// In fi, this message translates to:
  /// **'Ei vielä aloituksia.'**
  String get statisticsNoAttempts;

  /// No description provided for @statisticsNoRatings.
  ///
  /// In fi, this message translates to:
  /// **'Ei vielä arvioita voimavarojen muutoksesta.'**
  String get statisticsNoRatings;

  /// No description provided for @statisticsCompletion.
  ///
  /// In fi, this message translates to:
  /// **'Onnistuneiden tekojen osuus: {percent} ({completed}/{started})'**
  String statisticsCompletion(String percent, int completed, int started);

  /// No description provided for @statisticsAverageNet.
  ///
  /// In fi, this message translates to:
  /// **'Keskimääräinen muutos {points} pistettä.'**
  String statisticsAverageNet(String points);

  /// No description provided for @statisticsRatingCount.
  ///
  /// In fi, this message translates to:
  /// **'Arvioita keskiarvossa {count}'**
  String statisticsRatingCount(int count);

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

  /// No description provided for @capacityRangeLow.
  ///
  /// In fi, this message translates to:
  /// **'Vähän voimavaroja'**
  String get capacityRangeLow;

  /// No description provided for @capacityRangeHigh.
  ///
  /// In fi, this message translates to:
  /// **'Paljon voimavaroja'**
  String get capacityRangeHigh;

  /// No description provided for @nuppuIntroduction.
  ///
  /// In fi, this message translates to:
  /// **'Hei, olen Nuppu! Aloita kertomalla, paljonko sinulla on tänään voimavaroja. Sydän näyttää arviosi.'**
  String get nuppuIntroduction;

  /// No description provided for @nuppuHowItWorks.
  ///
  /// In fi, this message translates to:
  /// **'Sen jälkeen voit valita hyvinvointiteon ja kokeilla sitä vaihe kerrallaan. Voit pysähtyä milloin vain. Halutessasi voit kirjata muutokset jaksamisessasi ja katsoa niitä Tilastoissa. Tietosi pysyvät tällä laitteella.'**
  String get nuppuHowItWorks;

  /// No description provided for @nuppuWelcomeTitle.
  ///
  /// In fi, this message translates to:
  /// **'Nuppu'**
  String get nuppuWelcomeTitle;

  /// No description provided for @nuppuSayHello.
  ///
  /// In fi, this message translates to:
  /// **'Tervehdi Nuppua'**
  String get nuppuSayHello;

  /// No description provided for @nuppuContinue.
  ///
  /// In fi, this message translates to:
  /// **'Jatka'**
  String get nuppuContinue;

  /// No description provided for @nuppuWelcomeBack.
  ///
  /// In fi, this message translates to:
  /// **'Mukava nähdä taas!'**
  String get nuppuWelcomeBack;

  /// No description provided for @nuppuHelpfulAction.
  ///
  /// In fi, this message translates to:
  /// **'Teko ”{action}” on useamman kerran liittynyt parempaan jaksamiseen. Voit kokeilla sitä uudelleen, jos siltä tuntuu.'**
  String nuppuHelpfulAction(String action);

  /// No description provided for @nuppuRecentRecovery.
  ///
  /// In fi, this message translates to:
  /// **'Viime kirjauksissa jaksamista on ollut aiempaa enemmän. Voit rauhassa huomata, mikä on auttanut.'**
  String get nuppuRecentRecovery;

  /// No description provided for @nuppuCompletedActions.
  ///
  /// In fi, this message translates to:
  /// **'{count, plural, one{Olet merkinnyt yhden hyvinvointiteon tehdyksi. Se on arvokas askel.} other{Olet merkinnyt # hyvinvointitekoa tehdyksi. Jokainen niistä on arvokas askel.}}'**
  String nuppuCompletedActions(int count);

  /// No description provided for @nuppuCheckInHighlight.
  ///
  /// In fi, this message translates to:
  /// **'Olet pysähtynyt kirjaamaan jaksamistasi. Omaa oloa kannattaa kuunnella rauhassa.'**
  String get nuppuCheckInHighlight;

  /// No description provided for @nuppuWelcomeQuiet.
  ///
  /// In fi, this message translates to:
  /// **'Voit aloittaa tänään pienestä, jos siltä tuntuu.'**
  String get nuppuWelcomeQuiet;

  /// No description provided for @dailySummaryTitle.
  ///
  /// In fi, this message translates to:
  /// **'Päiväsi'**
  String get dailySummaryTitle;

  /// No description provided for @dailyCapacityAboveStart.
  ///
  /// In fi, this message translates to:
  /// **'On hyvä huomata, kun olo kohenee. Saat silti edetä rauhassa.'**
  String get dailyCapacityAboveStart;

  /// No description provided for @dailyActionsQuiet.
  ///
  /// In fi, this message translates to:
  /// **'Voit aloittaa pienestä, jos siltä tuntuu.'**
  String get dailyActionsQuiet;

  /// No description provided for @dailyActionsRestored.
  ///
  /// In fi, this message translates to:
  /// **'On hyvä huomata hetket, jotka auttoivat sinua palautumaan.'**
  String get dailyActionsRestored;

  /// No description provided for @dailyActionsOwnPace.
  ///
  /// In fi, this message translates to:
  /// **'Voit kuunnella oloasi ja edetä omaan tahtiisi.'**
  String get dailyActionsOwnPace;

  /// No description provided for @dailyCapacityBelowStart.
  ///
  /// In fi, this message translates to:
  /// **'Voit halutessasi levätä ja ottaa loppupäivän rauhassa.'**
  String get dailyCapacityBelowStart;

  /// No description provided for @dailyActionsActive.
  ///
  /// In fi, this message translates to:
  /// **'Hienosti tehty! Löysit tänään tilaa sekä tekemiselle että palautumiselle.'**
  String get dailyActionsActive;

  /// No description provided for @dailyOptionalEffort.
  ///
  /// In fi, this message translates to:
  /// **'Jos siltä tuntuu, voit kokeilla pientä askelta kohti enemmän voimia vaativaa tehtävää. Voit yhtä hyvin jättää sen väliin.'**
  String get dailyOptionalEffort;

  /// No description provided for @dailyActionsSmallSteps.
  ///
  /// In fi, this message translates to:
  /// **'Pienikin teko itsesi hyväksi on arvokas.'**
  String get dailyActionsSmallSteps;

  /// No description provided for @dailyPrompt.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka paljon sinulla on voimavaroja tänään?'**
  String get dailyPrompt;

  /// No description provided for @currentCapacityPrompt.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka paljon sinulla on voimavaroja nyt?'**
  String get currentCapacityPrompt;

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

  /// No description provided for @noSuggestion.
  ///
  /// In fi, this message translates to:
  /// **'Tämänhetkiseen jaksamiseesi sopivaa ehdotusta ei ole.'**
  String get noSuggestion;

  /// No description provided for @feltWorseLater.
  ///
  /// In fi, this message translates to:
  /// **'Oloni huononi viime kokeilun jälkeen'**
  String get feltWorseLater;

  /// No description provided for @actionGroupFood.
  ///
  /// In fi, this message translates to:
  /// **'Ruoka ja juoma'**
  String get actionGroupFood;

  /// No description provided for @actionGroupHygiene.
  ///
  /// In fi, this message translates to:
  /// **'Hygienia ja pukeutuminen'**
  String get actionGroupHygiene;

  /// No description provided for @actionGroupRest.
  ///
  /// In fi, this message translates to:
  /// **'Lepo ja uni'**
  String get actionGroupRest;

  /// No description provided for @actionGroupEnvironment.
  ///
  /// In fi, this message translates to:
  /// **'Ympäristö ja aistit'**
  String get actionGroupEnvironment;

  /// No description provided for @actionGroupSupport.
  ///
  /// In fi, this message translates to:
  /// **'Terveys ja tuki'**
  String get actionGroupSupport;

  /// No description provided for @actionGroupBack.
  ///
  /// In fi, this message translates to:
  /// **'Takaisin ryhmiin'**
  String get actionGroupBack;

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

  /// No description provided for @capacityLevelDepleted.
  ///
  /// In fi, this message translates to:
  /// **'Aivan lopussa'**
  String get capacityLevelDepleted;

  /// No description provided for @capacityLevelVeryLow.
  ///
  /// In fi, this message translates to:
  /// **'Hyvin vähän'**
  String get capacityLevelVeryLow;

  /// No description provided for @capacityLevelLow.
  ///
  /// In fi, this message translates to:
  /// **'Vähän'**
  String get capacityLevelLow;

  /// No description provided for @capacityLevelLimited.
  ///
  /// In fi, this message translates to:
  /// **'Jonkin verran'**
  String get capacityLevelLimited;

  /// No description provided for @capacityLevelModerate.
  ///
  /// In fi, this message translates to:
  /// **'Kohtalaisesti'**
  String get capacityLevelModerate;

  /// No description provided for @capacityLevelGood.
  ///
  /// In fi, this message translates to:
  /// **'Melko paljon'**
  String get capacityLevelGood;

  /// No description provided for @capacityLevelHigh.
  ///
  /// In fi, this message translates to:
  /// **'Paljon'**
  String get capacityLevelHigh;

  /// No description provided for @capacityLevelVeryHigh.
  ///
  /// In fi, this message translates to:
  /// **'Hyvin paljon'**
  String get capacityLevelVeryHigh;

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

  /// No description provided for @pauseOptionBody.
  ///
  /// In fi, this message translates to:
  /// **'NewLife tallentaa tiedon olon huononemisesta ja siirtää vaihtoehdon ”{activity}” tauolle. Voit ottaa sen uudelleen käyttöön omista vaihtoehdoistasi.'**
  String pauseOptionBody(String activity);

  /// No description provided for @capacitySpokenValue.
  ///
  /// In fi, this message translates to:
  /// **'{value} prosenttia'**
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
  /// **'Tallenna'**
  String get saveCapacity;

  /// No description provided for @confirmDailyCapacityTitle.
  ///
  /// In fi, this message translates to:
  /// **'Tallennetaanko päivän lähtöarvio?'**
  String get confirmDailyCapacityTitle;

  /// No description provided for @confirmDailyCapacityMessage.
  ///
  /// In fi, this message translates to:
  /// **'Arvion voi tallentaa kerran päivässä. Voit sen jälkeen valita hyvinvointiteon.'**
  String get confirmDailyCapacityMessage;

  /// No description provided for @adjustCurrentCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Vointini on muuttunut'**
  String get adjustCurrentCapacity;

  /// No description provided for @confirmCurrentCapacity.
  ///
  /// In fi, this message translates to:
  /// **'Vahvista muutos'**
  String get confirmCurrentCapacity;

  /// No description provided for @currentCapacityMarker.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen nyt'**
  String get currentCapacityMarker;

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

  /// Instructions for the five phases of Juo lasillinen vettä
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat tyhjän lasin käteen.} imagine{Kuvittele, että täytät lasin, juot ja lasket lasin takaisin pöydälle.} tiny{Laita lasi valmiiksi.} bigger{Täytä lasi vedellä ja jätä se käden ulottuville.} other{Ota lasi käteen ja juo omaan tahtiisi.}}'**
  String selfCareWaterSteps(String phase);

  /// No description provided for @selfCareTeeth.
  ///
  /// In fi, this message translates to:
  /// **'Harjaa hampaat'**
  String get selfCareTeeth;

  /// Instructions for the five phases of Harjaa hampaat
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat hammasharjan käteen.} imagine{Kuvittele, että laitat tahnaa harjalle, harjaat hampaat ja laitat harjan takaisin.} tiny{Laita hammasharja esille.} bigger{Laita hammastahnaa harjalle.} other{Harjaa hampaat omaan tahtiisi ja laita harja takaisin.}}'**
  String selfCareTeethSteps(String phase);

  /// No description provided for @selfCareShower.
  ///
  /// In fi, this message translates to:
  /// **'Käy suihkussa'**
  String get selfCareShower;

  /// Instructions for the five phases of Käy suihkussa
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat pyyhkeen esille.} imagine{Kuvittele, että avaat hanan, peseydyt ja kuivaat itsesi.} tiny{Laita pyyhe valmiiksi.} bigger{Laita pyyhe ja puhtaat vaihtovaatteet käden ulottuville.} other{Käy suihkussa omaan tahtiisi. Voit pitää sen lyhyenä.}}'**
  String selfCareShowerSteps(String phase);

  /// No description provided for @selfCareWashFace.
  ///
  /// In fi, this message translates to:
  /// **'Pese kasvot'**
  String get selfCareWashFace;

  /// Instructions for the five phases of Pese kasvot
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat pienen pyyhkeen esille.} imagine{Kuvittele, että kostutat kasvot, peset ne ja kuivaat ne pyyhkeellä.} tiny{Laita kasvopyyhe valmiiksi.} bigger{Kostuta pesulappu vedellä tai kostuta kädet altaalla.} other{Pese kasvot vedellä tai pyyhi ne kostealla pesulapulla. Kuivaa lopuksi.}}'**
  String selfCareWashFaceSteps(String phase);

  /// No description provided for @selfCareClothes.
  ///
  /// In fi, this message translates to:
  /// **'Vaihda puhtaat vaatteet'**
  String get selfCareClothes;

  /// Instructions for the five phases of Vaihda puhtaat vaatteet
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat yhden puhtaan vaatteen esille.} imagine{Kuvittele, että laitat puhtaat vaatteet valmiiksi ja vaihdat ne päälle.} tiny{Laita puhdas paita tai muu yksi vaate käden ulottuville.} bigger{Vaihda vain yksi vaate, esimerkiksi paita tai sukat.} other{Vaihda muutkin vaatteet, jotka haluat vaihtaa.}}'**
  String selfCareClothesSteps(String phase);

  /// No description provided for @selfCareSnack.
  ///
  /// In fi, this message translates to:
  /// **'Syö välipala'**
  String get selfCareSnack;

  /// Instructions for the five phases of Syö välipala
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat valmiin välipalan, kuten jogurtin tai banaanin.} imagine{Kuvittele, että tuot välipalan lähelle, avaat sen ja syöt rauhassa.} tiny{Laita yksi valmis välipala käden ulottuville.} bigger{Avaa pakkaus tai kuori hedelmä.} other{Ota ensimmäinen suupala ja syö omaan tahtiisi.}}'**
  String selfCareSnackSteps(String phase);

  /// No description provided for @selfCareRest.
  ///
  /// In fi, this message translates to:
  /// **'Pidä rauhallinen tauko'**
  String get selfCareRest;

  /// Instructions for the five phases of Pidä rauhallinen tauko
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että lasket käsillä olevan asian hetkeksi sivuun.} imagine{Kuvittele, että jätät tekemisen sivuun ja olet hetken rauhassa.} tiny{Laske käsissä oleva tavara alas, jos sinulla on sellainen.} bigger{Nojaa tyynyyn tai selkänojaan ja anna käsien levätä.} other{Pidä hetki taukoa nykyisessä asennossasi. Voit lopettaa tauon, kun haluat.}}'**
  String selfCareRestSteps(String phase);

  /// No description provided for @selfCareMeal.
  ///
  /// In fi, this message translates to:
  /// **'Syö ateria'**
  String get selfCareMeal;

  /// Instructions for the five phases of Syö ateria
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että otat lautasen esille.} imagine{Kuvittele, että otat valmiin annoksen, istuudut ja syöt omaan tahtiisi.} tiny{Laita lautanen ja ruokailuväline käden ulottuville.} bigger{Ota valmista ruokaa lautaselle, jos sitä on saatavilla.} other{Aloita syöminen yhdestä suupalasta ja jatka omaan tahtiisi.}}'**
  String selfCareMealSteps(String phase);

  /// No description provided for @selfCareToilet.
  ///
  /// In fi, this message translates to:
  /// **'Käy vessassa'**
  String get selfCareToilet;

  /// Instructions for the five phases of Käy vessassa
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, mihin suuntaan menisit päästäksesi vessaan.} imagine{Kuvittele, että menet vessaan, käyt siellä ja peset kätesi.} tiny{Katso vessan suuntaan. Jos sinun pitää mennä nyt, mene suoraan.} bigger{Siirry vessan luo, jos se tuntuu nyt sopivalta.} other{Käy vessassa tarpeen mukaan ja pese kädet.}}'**
  String selfCareToiletSteps(String phase);

  /// No description provided for @selfCareHands.
  ///
  /// In fi, this message translates to:
  /// **'Pese kädet'**
  String get selfCareHands;

  /// Instructions for the five phases of Pese kädet
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että viet kädet hanan alle.} imagine{Kuvittele, että kostutat kädet, peset ne saippualla, huuhtelet ja kuivaat.} tiny{Laita saippua ja pyyhe käden ulottuville.} bigger{Kostuta kädet hanan alla.} other{Pese kädet saippualla, huuhtele ja kuivaa.}}'**
  String selfCareHandsSteps(String phase);

  /// No description provided for @selfCareMedication.
  ///
  /// In fi, this message translates to:
  /// **'Ota lääkkeesi ohjeen mukaan'**
  String get selfCareMedication;

  /// Instructions for the five phases of Ota lääkkeesi ohjeen mukaan
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, mistä löydät omat lääkeohjeesi.} imagine{Kuvittele, että tarkistat ohjeestasi lääkkeen, annoksen ja ottoajan.} tiny{Ota oma lääkeohjeesi esille.} bigger{Katso ohjeestasi, onko lääke tarkoitus ottaa nyt.} other{Jos ohjeesi mukaan on lääkkeen aika, noudata omaa lääkeohjettasi.}}'**
  String selfCareMedicationSteps(String phase);

  /// No description provided for @selfCareLieDown.
  ///
  /// In fi, this message translates to:
  /// **'Lepää hetki makuulla'**
  String get selfCareLieDown;

  /// Instructions for the five phases of Lepää hetki makuulla
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että asetut makuulle sängylle tai sohvalle.} imagine{Kuvittele, että laitat tyynyn valmiiksi, asetut makuulle ja lepäät hetken.} tiny{Vedä tyyny lähemmäs, jos se on käden ulottuvilla.} bigger{Jos olet sängyn tai sohvan vieressä, istu sen reunalle tai nojaa tyynyyn.} other{Asetu makuulle mukavana pitämääsi asentoon ja lepää hetki.}}'**
  String selfCareLieDownSteps(String phase);

  /// No description provided for @selfCareSleep.
  ///
  /// In fi, this message translates to:
  /// **'Valmistaudu nukkumaan'**
  String get selfCareSleep;

  /// Instructions for the five phases of Valmistaudu nukkumaan
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että laitat puhelimen sivuun illaksi.} imagine{Kuvittele, että jätät päivän tekemiset, himmennät valot ja asetut sänkyyn.} tiny{Laske puhelin pois kädestä tai käännä sen näyttö alaspäin.} bigger{Himmennä lähin valo tai sammuta se, jos yletyt siihen.} other{Asetu sänkyyn lepäämään. Nukahtamisella ei ole kiire.}}'**
  String selfCareSleepSteps(String phase);

  /// No description provided for @selfCarePosition.
  ///
  /// In fi, this message translates to:
  /// **'Vaihda mukavampaan asentoon'**
  String get selfCarePosition;

  /// Instructions for the five phases of Vaihda mukavampaan asentoon
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että siirrät kättäsi tai jalkaasi hieman.} imagine{Kuvittele, että muutat asentoasi ja annat tyynyn tai selkänojan tukea sinua.} tiny{Siirrä kättä tai jalkaa aivan vähän, jos liike tuntuu sopivalta.} bigger{Vedä tyyny lähemmäs tai siirry hieman selkänojaa vasten.} other{Asetu tukemaan itseäsi tyynyyn tai selkänojaan ja kokeile asentoa hetken.}}'**
  String selfCarePositionSteps(String phase);

  /// No description provided for @selfCareLight.
  ///
  /// In fi, this message translates to:
  /// **'Säädä valaistus sopivaksi'**
  String get selfCareLight;

  /// Instructions for the five phases of Säädä valaistus sopivaksi
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että yletyt lähimmän lampun katkaisijaan tai himmentimeen.} imagine{Kuvittele, että säädät yhden valon ja katsot, miltä huone näyttää sen jälkeen.} tiny{Katso lähintä lamppua tai sen kytkintä.} bigger{Vie käsi kytkimelle tai ota valon kaukosäädin käteen, jos se on lähellä.} other{Säädä yhtä valoa kirkkaammaksi tai himmeämmäksi sen mukaan, kumpi tuntuu sopivalta.}}'**
  String selfCareLightSteps(String phase);

  /// No description provided for @selfCareNoise.
  ///
  /// In fi, this message translates to:
  /// **'Vähennä melua ympärilläsi'**
  String get selfCareNoise;

  /// Instructions for the five phases of Vähennä melua ympärilläsi
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että hiljennät yhden äänen, esimerkiksi television.} imagine{Kuvittele, että löydät äänen lähteen, hiljennät sen ja kuuntelet hetken.} tiny{Jos ääni kuuluu laitteesta, ota sen kaukosäädin tai puhelin käden ulottuville.} bigger{Pienennä laitteen äänenvoimakkuutta yhdellä painalluksella.} other{Hiljennä tai mykistä se ääni, jota haluat vaimentaa, jos voit säätää sitä.}}'**
  String selfCareNoiseSteps(String phase);

  /// No description provided for @selfCareCurtains.
  ///
  /// In fi, this message translates to:
  /// **'Avaa verhot'**
  String get selfCareCurtains;

  /// Instructions for the five phases of Avaa verhot
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että tartut verhon reunaan.} imagine{Kuvittele, että vedät verhoa hieman sivuun ja päästät päivänvaloa sisään.} tiny{Katso verhoa. Jos yletyt, kosketa sen reunaa.} bigger{Vedä yhtä verhoa vähän sivuun.} other{Avaa verhoa sen verran, että valoa tulee sinulle sopivasti.}}'**
  String selfCareCurtainsSteps(String phase);

  /// No description provided for @selfCareFreshAir.
  ///
  /// In fi, this message translates to:
  /// **'Tuuleta huone'**
  String get selfCareFreshAir;

  /// Instructions for the five phases of Tuuleta huone
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että tartut ikkunan kahvaan.} imagine{Kuvittele, että raotat ikkunaa, annat ilman vaihtua ja suljet ikkunan.} tiny{Katso ikkunaa tai kosketa kahvaa, jos se on valmiiksi lähellä.} bigger{Raota ikkunaa hieman, jos voit tehdä sen turvallisesti.} other{Anna huoneen tuulettua hetki ja sulje ikkuna, kun olet valmis.}}'**
  String selfCareFreshAirSteps(String phase);

  /// No description provided for @selfCareScreenBreak.
  ///
  /// In fi, this message translates to:
  /// **'Pidä tauko ruudusta'**
  String get selfCareScreenBreak;

  /// Instructions for the five phases of Pidä tauko ruudusta
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että siirrät katseesi näytöltä huoneeseen.} imagine{Kuvittele, että lasket laitteen sivuun ja pidät pienen tauon.} tiny{Katso pois näytöstä ja anna katseen levätä hetki.} bigger{Laske puhelin näyttö alaspäin tai käänny hieman poispäin näytöstä.} other{Pidä näyttö sivussa sen aikaa kuin haluat.}}'**
  String selfCareScreenBreakSteps(String phase);

  /// No description provided for @selfCareContact.
  ///
  /// In fi, this message translates to:
  /// **'Lähetä viesti läheiselle'**
  String get selfCareContact;

  /// Instructions for the five phases of Lähetä viesti läheiselle
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että avaat tutun ihmisen keskustelun puhelimessa.} imagine{Kuvittele, että kirjoitat lyhyen tervehdyksen ja lähetät sen.} tiny{Avaa viestisovellus ja yhden läheisen keskustelu.} bigger{Kirjoita luonnos: ”Hei, ajattelin sinua tänään.”} other{Lähetä viesti, jos haluat. Lyhyt tervehdys riittää.}}'**
  String selfCareContactSteps(String phase);

  /// No description provided for @selfCareAskHelp.
  ///
  /// In fi, this message translates to:
  /// **'Pyydä apua yhteen asiaan'**
  String get selfCareAskHelp;

  /// Instructions for the five phases of Pyydä apua yhteen asiaan
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että avaat sellaisen ihmisen keskustelun, jolta voit pyytää apua.} imagine{Kuvittele, että pyydät apua yhteen asiaan lyhyellä viestillä.} tiny{Avaa yhden tutun ihmisen keskustelu.} bigger{Kirjoita luonnos: ”Onko sinulla hetki? Tarvitsisin tänään apua yhteen asiaan.”} other{Lähetä luonnos, jos haluat. Voit kertoa yksityiskohdat myöhemmin.}}'**
  String selfCareAskHelpSteps(String phase);

  /// No description provided for @selfCareTrash.
  ///
  /// In fi, this message translates to:
  /// **'Vie roskat ulos'**
  String get selfCareTrash;

  /// No description provided for @selfCareTrashSteps.
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että katsot, missä roskapussi on.} imagine{Kuvittele, että suljet pussin, viet sen ulos roskikseen ja palaat sisälle.} tiny{Sulje roskapussi paikallaan, jos se on käden ulottuvilla.} bigger{Siirrä suljettu pussi oven lähelle, jos se tuntuu sopivalta.} other{Vie pussi ulkona olevaan roskikseen omaan tahtiisi. Voit jättää sen myös myöhemmäksi.}}'**
  String selfCareTrashSteps(String phase);

  /// No description provided for @preparationForAction.
  ///
  /// In fi, this message translates to:
  /// **'Valitse, mikä helpottaisi teon ”{action}” aloittamista.'**
  String preparationForAction(String action);

  /// No description provided for @preparationAdd.
  ///
  /// In fi, this message translates to:
  /// **'Lisää valmistava teko'**
  String get preparationAdd;

  /// No description provided for @preparationNoOptions.
  ///
  /// In fi, this message translates to:
  /// **'Ketjuun ei voi lisätä enempää tekoja.'**
  String get preparationNoOptions;

  /// No description provided for @preparationReset.
  ///
  /// In fi, this message translates to:
  /// **'Nollaa ketju'**
  String get preparationReset;

  /// No description provided for @preparationSave.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna ketju'**
  String get preparationSave;

  /// No description provided for @preparationTitle.
  ///
  /// In fi, this message translates to:
  /// **'Mikä helpottaisi aloittamista?'**
  String get preparationTitle;

  /// No description provided for @preparationPossibleLink.
  ///
  /// In fi, this message translates to:
  /// **'Kirjauksissasi tämä teko on usein edeltänyt onnistunutta suoritusta. Auttaisiko se sinua?'**
  String get preparationPossibleLink;

  /// No description provided for @preparationPossibleLinkSmall.
  ///
  /// In fi, this message translates to:
  /// **'Tämä teko on aiemmin edeltänyt onnistumisia, mutta kaksi tekoa yhdessä ovat usein vaatineet voimia. Jos haluat kokeilla, aloita pienestä.'**
  String get preparationPossibleLinkSmall;

  /// No description provided for @preparationEdit.
  ///
  /// In fi, this message translates to:
  /// **'Muokkaa valmistavaa tekoa'**
  String get preparationEdit;

  /// No description provided for @preparationOpen.
  ///
  /// In fi, this message translates to:
  /// **'Kokeile ensin'**
  String get preparationOpen;

  /// No description provided for @preparationSkip.
  ///
  /// In fi, this message translates to:
  /// **'Jatka ilman valmistelua'**
  String get preparationSkip;

  /// No description provided for @preparationOffer.
  ///
  /// In fi, this message translates to:
  /// **'Valitsit aiemmin valmistavaksi teoksi: {action}. Voit aloittaa pienestä tai jatkaa suoraan.'**
  String preparationOffer(String action);

  /// No description provided for @selfCarePostpone.
  ///
  /// In fi, this message translates to:
  /// **'Siirrä yksi asia myöhemmäksi'**
  String get selfCarePostpone;

  /// Instructions for the five phases of Siirrä yksi asia myöhemmäksi
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että laitat yhden keskeneräisen asian tauolle.} imagine{Kuvittele, että merkitset asian muistiin ja annat itsellesi luvan palata siihen myöhemmin.} tiny{Avaa muistiinpano tai ota paperi esille.} bigger{Kirjoita ”Myöhemmin” ja sen alle keskeneräisen asian nimi.} other{Jätä asia muistiin ja anna sen olla tältä erää. Voit palata siihen myöhemmin.}}'**
  String selfCarePostponeSteps(String phase);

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

  /// No description provided for @selectSelfCare.
  ///
  /// In fi, this message translates to:
  /// **'Valitse hyvinvointiteko'**
  String get selectSelfCare;

  /// No description provided for @setCapacityForTask.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna päivän jaksamisarvio aloitusnäkymässä, jotta voit kirjata tehtävän pisteet.'**
  String get setCapacityForTask;

  /// No description provided for @taskEffortQuestion.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka paljon jaksamista sinulla on tehtävän jälkeen?'**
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

  /// No description provided for @capacityBudgetUnset.
  ///
  /// In fi, this message translates to:
  /// **'Päivän jaksamisarviota ei ole tallennettu.'**
  String get capacityBudgetUnset;

  /// No description provided for @remainingPoints.
  ///
  /// In fi, this message translates to:
  /// **'Jaksaminen nyt: {points}'**
  String remainingPoints(int points);

  /// No description provided for @stageNumber.
  ///
  /// In fi, this message translates to:
  /// **'Vaihe {step} / {total}'**
  String stageNumber(int step, int total);

  /// No description provided for @stagePrevious.
  ///
  /// In fi, this message translates to:
  /// **'Palaa aiempaan vaiheeseen'**
  String get stagePrevious;

  /// No description provided for @stageNext.
  ///
  /// In fi, this message translates to:
  /// **'Olen valmis'**
  String get stageNext;

  /// No description provided for @stageEdit.
  ///
  /// In fi, this message translates to:
  /// **'Muokkaa tätä vaihetta'**
  String get stageEdit;

  /// No description provided for @stageDescription.
  ///
  /// In fi, this message translates to:
  /// **'Vaiheen ohje'**
  String get stageDescription;

  /// No description provided for @stageSave.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna vaihe'**
  String get stageSave;

  /// No description provided for @stageEffortQuestion.
  ///
  /// In fi, this message translates to:
  /// **'Kuinka paljon jaksamista sinulla on vaiheen jälkeen?'**
  String get stageEffortQuestion;

  /// No description provided for @stageLog.
  ///
  /// In fi, this message translates to:
  /// **'Tallenna ja jatka'**
  String get stageLog;

  /// No description provided for @stageSpendingEntry.
  ///
  /// In fi, this message translates to:
  /// **'{action} · {phase}'**
  String stageSpendingEntry(String action, String phase);

  /// No description provided for @stageSkipPoints.
  ///
  /// In fi, this message translates to:
  /// **'Jatka ilman pistekirjausta'**
  String get stageSkipPoints;

  /// No description provided for @stageFinishWithoutPoints.
  ///
  /// In fi, this message translates to:
  /// **'Palaa ilman pistekirjausta'**
  String get stageFinishWithoutPoints;

  /// Fallback instructions for a user-created action
  ///
  /// In fi, this message translates to:
  /// **'{phase, select, start{Kuvittele, että käännät katseesi siihen suuntaan, jossa aloittaisit teon ”{action}”.} imagine{Kuvittele, että aloitat teon ”{action}”, teet sen hetken kerrallaan ja pysähdyt lopuksi.} tiny{Käännä katseesi aloituspaikkaa kohti. Jos tarvitset jotakin, joka on jo lähellä, kosketa sitä.} bigger{Laita tarvittava tavara käden ulottuville tai siirry hieman lähemmäs aloituspaikkaa.} other{Kokeile tekoa ”{action}” omaan tahtiisi. Voit pysähtyä kesken.}}'**
  String customActionSteps(String phase, String action);

  /// No description provided for @capacityProduced.
  ///
  /// In fi, this message translates to:
  /// **'Palautunut saldoon: {points}'**
  String capacityProduced(int points);

  /// No description provided for @showCapacityPoints.
  ///
  /// In fi, this message translates to:
  /// **'Näytä jaksamispisteet'**
  String get showCapacityPoints;

  /// No description provided for @capacityStartMarker.
  ///
  /// In fi, this message translates to:
  /// **'Lähtökohta'**
  String get capacityStartMarker;

  /// No description provided for @capacityStartValue.
  ///
  /// In fi, this message translates to:
  /// **'Lähtökohta: {value}'**
  String capacityStartValue(int value);

  /// No description provided for @capacityChangeSpoken.
  ///
  /// In fi, this message translates to:
  /// **'{value} prosenttia, lähtökohta {start} prosenttia'**
  String capacityChangeSpoken(int value, int start);

  /// No description provided for @capacitySelectedValue.
  ///
  /// In fi, this message translates to:
  /// **'Valittu: {value}'**
  String capacitySelectedValue(int value);

  /// No description provided for @alreadyCompletedTask.
  ///
  /// In fi, this message translates to:
  /// **'Tein jo koko tehtävän'**
  String get alreadyCompletedTask;

  /// No description provided for @restartStartedTask.
  ///
  /// In fi, this message translates to:
  /// **'Aloita tehtävä uudestaan'**
  String get restartStartedTask;

  /// No description provided for @resumeStartedTask.
  ///
  /// In fi, this message translates to:
  /// **'Jatka aiemmin aloitettua tehtävää'**
  String get resumeStartedTask;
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
