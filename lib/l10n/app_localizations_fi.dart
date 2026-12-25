// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get updateError =>
      'Tietojen tallentaminen ei onnistunut. Yritä uudelleen.';

  @override
  String get addOption => 'Lisää vaihtoehto';

  @override
  String get editOption => 'Muokkaa vaihtoehtoa';

  @override
  String get activityLabel => 'Mikä voisi auttaa?';

  @override
  String get activityHint => 'Esimerkiksi: pidä rauhallinen tauko';

  @override
  String get expectedEffort => 'Arvioitu kuormitus';

  @override
  String get cancel => 'Peruuta';

  @override
  String get saveOption => 'Tallenna vaihtoehto';

  @override
  String get reflectionTitle => 'Miten meni?';

  @override
  String get reflectionHint =>
      'Voit vastata haluamiisi kohtiin tai jättää kaikki tyhjiksi.';

  @override
  String get didItHelp => 'Auttoiko se?';

  @override
  String get actualEffort => 'Kuinka kuormittavaa se oli?';

  @override
  String get startingDifficulty => 'Kuinka vaikeaa oli aloittaa?';

  @override
  String get done => 'Valmis';

  @override
  String get eraseTitle => 'Poistetaanko paikalliset tiedot?';

  @override
  String get eraseWarning =>
      'Vaihtoehdot, jaksamisarviot, vaiheiden eteneminen, pistekirjaukset ja palautteet poistetaan pysyvästi. Ulkoasu palautetaan oletukseen.';

  @override
  String get erase => 'Poista';

  @override
  String get leaveBlank => 'Jätä tyhjäksi';

  @override
  String get today => 'Tänään';

  @override
  String get dailyPrompt => 'Kuinka paljon sinulla on tänään voimavaroja?';

  @override
  String get suggestionsPaused => 'Ehdotukset ovat tauolla loppupäivän.';

  @override
  String get showSuggestion => 'Näytä ehdotus';

  @override
  String get oneOption => 'Yksi vaihtoehto';

  @override
  String get triedThis => 'Kokeilin tätä';

  @override
  String get leaveForToday => 'Jätä väliin tänään';

  @override
  String get addSomethingHint => 'Lisää jotain, mitä voisit kokeilla.';

  @override
  String get noSuggestion =>
      'Tämänhetkiseen jaksamiseesi sopivaa ehdotusta ei ole.';

  @override
  String get pauseToday => 'Pidä tauko loppupäivä';

  @override
  String get feltWorseLater => 'Oloni huononi viime kokeilun jälkeen';

  @override
  String get yourOptions => 'Omat vaihtoehdot';

  @override
  String get paused => 'Tauolla';

  @override
  String get setExpectedEffort => 'Arvioi kuormitus';

  @override
  String get resume => 'Ota käyttöön';

  @override
  String get pause => 'Siirrä tauolle';

  @override
  String get eraseLocalData => 'Poista paikalliset tiedot';

  @override
  String get pauseOptionTitle => 'Siirretäänkö tämä vaihtoehto tauolle?';

  @override
  String get recordAndPause => 'Tallenna ja siirrä tauolle';

  @override
  String get retryOpening => 'Yritä avata tiedot uudelleen';

  @override
  String get capacityOptional => 'Jaksaminen (valinnainen)';

  @override
  String get capacityUnset => 'Ei arvioitu';

  @override
  String get dailyCapacity => 'Päivän jaksaminen';

  @override
  String get clearCapacity => 'Tyhjennä arvio';

  @override
  String get effortLittle => 'Vähän';

  @override
  String get effortSome => 'Jonkin verran';

  @override
  String get effortLot => 'Paljon';

  @override
  String get benefitWorse => 'Olo huononi';

  @override
  String get benefitUnchanged => 'Ei muutosta';

  @override
  String get benefitHelped => 'Auttoi';

  @override
  String pauseOptionBody(String activity) {
    return 'NewLife tallentaa tiedon olon huononemisesta ja siirtää vaihtoehdon ”$activity” tauolle. Voit ottaa sen uudelleen käyttöön omista vaihtoehdoistasi.';
  }

  @override
  String capacityValue(int value, int maximum) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);
    final intl.NumberFormat maximumNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maximumString = maximumNumberFormat.format(maximum);

    return '$valueString / $maximumString';
  }

  @override
  String capacitySpokenValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString sadasta';
  }

  @override
  String get useLightMode => 'Vaihda vaaleaan tilaan';

  @override
  String get useDarkMode => 'Vaihda tummaan tilaan';

  @override
  String get saveCapacity => 'Tallenna arvio';

  @override
  String get clearCapacityTitle => 'Tyhjennetäänkö päivän arvio?';

  @override
  String get clearCapacityMessage =>
      'Tämän päivän tallennettu jaksamisarvio poistetaan.';

  @override
  String get selfCareOptions => 'Arjen hyvinvointiteot';

  @override
  String get selfCareWater => 'Juo lasillinen vettä';

  @override
  String get selfCareTeeth => 'Harjaa hampaat';

  @override
  String get selfCareShower => 'Käy suihkussa';

  @override
  String get selfCareWashFace => 'Pese kasvot';

  @override
  String get selfCareClothes => 'Vaihda puhtaat vaatteet';

  @override
  String get selfCareSnack => 'Syö välipala';

  @override
  String get selfCareRest => 'Pidä rauhallinen tauko';

  @override
  String get selfCareMeal => 'Syö ateria';

  @override
  String get selfCareToilet => 'Käy vessassa';

  @override
  String get selfCareHands => 'Pese kädet';

  @override
  String get selfCareMedication => 'Ota lääkkeesi ohjeen mukaan';

  @override
  String get selfCareLieDown => 'Lepää hetki makuulla';

  @override
  String get selfCareSleep => 'Valmistaudu nukkumaan';

  @override
  String get selfCarePosition => 'Vaihda mukavampaan asentoon';

  @override
  String get selfCareLight => 'Säädä valaistus sopivaksi';

  @override
  String get selfCareNoise => 'Vähennä melua ympärilläsi';

  @override
  String get selfCareCurtains => 'Avaa verhot';

  @override
  String get selfCareFreshAir => 'Tuuleta huone';

  @override
  String get selfCareScreenBreak => 'Pidä tauko ruudusta';

  @override
  String get selfCareContact => 'Lähetä viesti läheiselle';

  @override
  String get selfCareAskHelp => 'Pyydä apua yhteen asiaan';

  @override
  String get selfCarePostpone => 'Siirrä yksi asia myöhemmäksi';

  @override
  String get customOption => 'Kirjoita oma vaihtoehto';

  @override
  String get openActions => 'Mitä voisin tehdä?';

  @override
  String get wellbeingTitle => 'Parannetaan vointiasi';

  @override
  String get selectSelfCare => 'Valitse hyvinvointiteko';

  @override
  String pointsSpent(int spent) {
    final intl.NumberFormat spentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String spentString = spentNumberFormat.format(spent);

    return 'Käytetty tänään: $spentString pistettä';
  }

  @override
  String pointsStatus(int spent, int remaining) {
    final intl.NumberFormat spentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String spentString = spentNumberFormat.format(spent);
    final intl.NumberFormat remainingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String remainingString = remainingNumberFormat.format(remaining);

    return 'Käytetty tänään: $spentString pistettä · Jäljellä: $remainingString';
  }

  @override
  String get setCapacityForTask =>
      'Tallenna päivän jaksamisarvio aloitusnäkymässä, jotta voit kirjata tehtävän pisteet.';

  @override
  String get taskEffortQuestion =>
      'Kuinka monta päivän jaksamispistettä tämä tehtävä vie sinulta?';

  @override
  String get taskPointsLabel => 'Tehtävän jaksamispisteet';

  @override
  String get logTask => 'Merkitse tehdyksi';

  @override
  String taskPointCount(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$pointsString pistettä',
      one: '1 piste',
    );
    return '$_temp0';
  }

  @override
  String get capacityBudgetUnset =>
      'Päivän jaksamisarviota ei ole tallennettu.';

  @override
  String remainingPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Jäljellä: $pointsString';
  }

  @override
  String capacityCap(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Päivän pistekatto: $pointsString';
  }

  @override
  String capacitySpent(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Käytetty: $pointsString';
  }

  @override
  String stageNumber(int step, int total) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String stepString = stepNumberFormat.format(step);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Vaihe $stepString / $totalString';
  }

  @override
  String get stageStart => 'Mieti aloittamista';

  @override
  String get stageStartHint =>
      'Kuvittele vain ensimmäinen liike tai päätös, jolla aloittaisit.';

  @override
  String get stageImagine => 'Kuvittele koko teko';

  @override
  String get stageImagineHint => 'Käy teko rauhassa mielessäsi alusta loppuun.';

  @override
  String get stageTiny => 'Kokeile pientä valmistelua';

  @override
  String get stageTinyHint =>
      'Valitse yksi hyvin pieni valmistelu, kuten tarvittavan tavaran laittaminen esille. Voit jäädä siihen.';

  @override
  String get stageBigger => 'Kokeile hieman isompaa askelta';

  @override
  String get stageBiggerHint =>
      'Tee yksi pieni asia lisää. Voit pysähtyä tähän.';

  @override
  String get stageWaterTiny => 'Laita lasi valmiiksi.';

  @override
  String get stageWaterBigger => 'Täytä lasi vedellä. Voit juoda myöhemmin.';

  @override
  String get stageTeethTiny => 'Laita hammasharja esille.';

  @override
  String get stageTeethBigger =>
      'Laita hammastahnaa harjalle. Voit pysähtyä tähän.';

  @override
  String get stageShowerTiny => 'Laita pyyhe valmiiksi.';

  @override
  String get stageShowerBigger =>
      'Laita myös vaihtovaatteet valmiiksi. Voit käydä suihkussa myöhemmin.';

  @override
  String get stageFull => 'Kokeile koko tekoa';

  @override
  String get stageFullHint =>
      'Kokeile koko tekoa, jos se tuntuu nyt sopivalta. Voit myös palata aiempaan vaiheeseen.';

  @override
  String get stagePrevious => 'Palaa aiempaan vaiheeseen';

  @override
  String get stageNext => 'Olen valmis jatkamaan';

  @override
  String get stageAdd => 'Lisää välivaihe';

  @override
  String get stageDescription => 'Oma pieni askel';

  @override
  String get stageSave => 'Tallenna välivaihe';

  @override
  String get stageEffortQuestion =>
      'Kuinka monta jaksamispistettä tähän vaiheeseen kului?';

  @override
  String get stageLog => 'Merkitse vaihe tehdyksi';

  @override
  String stageSpendingEntry(String action, String phase) {
    return '$action · $phase';
  }
}
