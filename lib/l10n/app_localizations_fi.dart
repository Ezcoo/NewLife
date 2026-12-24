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
      'Vaihtoehdot, jaksamisarviot ja palautteet poistetaan pysyvästi. Ulkoasu palautetaan oletukseen.';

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
}
