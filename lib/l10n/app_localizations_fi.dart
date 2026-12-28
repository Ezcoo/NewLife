// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get statisticsTitle => 'Tilastot';

  @override
  String get statisticsHighlightsTitle => 'Tilastopoiminnat';

  @override
  String get statisticsHighlightsAttemptOrder =>
      'Kirjatut muutokset arviointijärjestyksessä';

  @override
  String get statisticsHighlightsFirstAttempt => 'Ensimmäinen arvio';

  @override
  String get statisticsHighlightsLastAttempt => 'Viimeisin arvio';

  @override
  String get statisticsHighlightsTrends => 'Myönteiset muutokset';

  @override
  String get statisticsHighlightsChains => 'Jaksamista tukeneet ketjut';

  @override
  String get statisticsHighlightsNoTrends =>
      'Myönteinen suunta voi näkyä selvemmin, kun arvioita kertyy. Voit jatkaa omaan tahtiisi.';

  @override
  String get statisticsHighlightsNoChains =>
      'Kirjauksista ei vielä erotu selvästi jaksamista tukenutta ketjua. Saat kokeilla yhtä tekoa kerrallaan.';

  @override
  String statisticsHighlightTrend(
    String period,
    String measure,
    String description,
  ) {
    return '$period tilastossa ”$measure” näkyy $description.';
  }

  @override
  String statisticsHighlightAction(
    String action,
    String description,
    int count,
  ) {
    return 'Teon ”$action” aikana jaksaminen koheni keskimäärin $description ($count arviota).';
  }

  @override
  String statisticsHighlightChain(String chain, String description, int count) {
    return '$chain. Tämän ketjun aikana jaksaminen koheni keskimäärin $description ($count arviota).';
  }

  @override
  String get statisticsShowDetails => 'Näytä luvut';

  @override
  String get statisticsShowCharts => 'Näytä kuvaajat';

  @override
  String get statisticsCapacityTrend => 'Jaksaminen ajan mittaan';

  @override
  String get statisticsRangeWeek => 'Viimeiset 7 päivää';

  @override
  String get statisticsRangeMonth => 'Viime kuukausi';

  @override
  String get statisticsRangeHalfYear => 'Viimeiset 6 kk';

  @override
  String get statisticsRangeYear => 'Viime vuosi';

  @override
  String get statisticsRangeAll => 'Koko historia';

  @override
  String get statisticsRangeAvailability =>
      'Jakson voi valita, kun historia ulottuu sen alkuun ja jaksolta on vähintään kaksi arviota.';

  @override
  String get statisticsChangeGroup => 'Päivän vaihtelut';

  @override
  String get statisticsLevelsGroup => 'Päivän alku ja loppu';

  @override
  String get statisticsActionsGroup => 'Hyvinvointiteot';

  @override
  String get statisticsTrendNet => 'Muutos jaksamisessa päivän aikana';

  @override
  String get statisticsTrendNetDescription =>
      'Viimeisin arvio miinus lähtöarvio.';

  @override
  String get statisticsTrendActivity => 'Aktiivisuuden taso päivittäin';

  @override
  String get statisticsTrendActivityDescription =>
      'Hyvinvointiteoissa käytetyt ja palautuneet pisteet yhteensä.';

  @override
  String get statisticsTrendStart => 'Jaksaminen päivän alussa';

  @override
  String get statisticsTrendStartDescription =>
      'Kunkin päivän ensimmäinen tallennettu jaksamisarvio.';

  @override
  String get statisticsTrendEnd => 'Jaksaminen päivän lopussa';

  @override
  String get statisticsTrendEndDescription =>
      'Kunkin päivän viimeisin kirjattu jaksaminen. Kuluvalta päivältä näkyy nykyinen arvo.';

  @override
  String get statisticsTrendEarly =>
      'Suunta hahmottuu, kun kirjauksia kertyy. Voit edetä omaan tahtiisi.';

  @override
  String get statisticsTrendHigher =>
      'Viimeaikaiset arviot ovat nousseet. Voit rauhassa huomata, mikä tuntui auttavan.';

  @override
  String get statisticsTrendLower =>
      'Viimeaikaiset arviot ovat olleet matalampia. Saat keventää ja levätä, jos siltä tuntuu.';

  @override
  String get statisticsTrendSteady =>
      'Viimeaikaiset arviot ovat pysyneet melko tasaisina. Pienetkin teot ovat arvokkaita.';

  @override
  String get statisticsTrendPeriodWeek => 'Viimeisen seitsemän päivän aikana';

  @override
  String get statisticsTrendPeriodMonth => 'Viimeisen kuukauden aikana';

  @override
  String get statisticsTrendPeriodHalfYear =>
      'Viimeisten kuuden kuukauden aikana';

  @override
  String get statisticsTrendPeriodYear => 'Viimeisen vuoden aikana';

  @override
  String get statisticsTrendPeriodAll => 'Koko tallennetulla jaksolla';

  @override
  String get statisticsSelectedTrendEarly =>
      'Suunta hahmottuu, kun tältä jaksolta kertyy lisää kirjauksia.';

  @override
  String statisticsSelectedTrendHigher(String period) {
    return '$period suunta on ollut nouseva.';
  }

  @override
  String statisticsSelectedTrendLower(String period) {
    return '$period suunta on ollut laskeva.';
  }

  @override
  String statisticsSelectedTrendSteady(String period) {
    return '$period suunta on ollut melko tasainen.';
  }

  @override
  String get statisticsLevelNetLower =>
      'Jaksamista oli päivän lopussa keskimäärin vähemmän kuin aamulla. Palautumiselle saa antaa tilaa.';

  @override
  String get statisticsLevelNetHigher =>
      'Jaksamista oli päivän lopussa keskimäärin enemmän kuin aamulla.';

  @override
  String get statisticsLevelNetSteady =>
      'Aamun ja illan jaksamisarviot olivat keskimäärin lähellä toisiaan.';

  @override
  String get statisticsLevelActivityLow =>
      'Kirjattua aktiivisuutta oli melko vähän. Rauhallisetkin päivät ovat arvokkaita.';

  @override
  String get statisticsLevelActivityModerate =>
      'Kirjattu aktiivisuus oli tällä jaksolla keskimäärin kohtalaista.';

  @override
  String get statisticsLevelActivityHigh =>
      'Kirjattua aktiivisuutta oli tällä jaksolla keskimäärin runsaasti.';

  @override
  String get statisticsLevelCapacityLow =>
      'Jaksamisarviot olivat keskimäärin melko matalia. Voit edetä omaan tahtiisi.';

  @override
  String get statisticsLevelCapacityModerate =>
      'Jaksamisarviot olivat keskimäärin asteikon keskivaiheilla.';

  @override
  String get statisticsLevelCapacityHigh =>
      'Jaksamisarviot olivat keskimäärin asteikon yläpäässä.';

  @override
  String get statisticsTrendLineLegend =>
      'Katkoviiva näyttää koko jakson suuntauksen.';

  @override
  String get statisticsCompletionHigher =>
      'Viime aikoina suurempi osa aloituksista on edennyt loppuun. Voit iloita pienistäkin askelista.';

  @override
  String get statisticsCompletionLower =>
      'Viime aikoina osa aloituksista on jäänyt aiempaa useammin kesken. On hyvä pysähtyä, kun siltä tuntuu.';

  @override
  String get statisticsCompletionSteady =>
      'Viime aikoina loppuun edenneiden aloitusten osuus on pysynyt melko samana. Aloittaminenkin on arvokasta.';

  @override
  String get statisticsRiseSmall => 'loivaa nousua';

  @override
  String get statisticsRiseModerate => 'selvää nousua';

  @override
  String get statisticsRiseLarge => 'voimakasta nousua';

  @override
  String get statisticsGainSmall => 'hieman';

  @override
  String get statisticsGainModerate => 'selvästi';

  @override
  String get statisticsGainLarge => 'paljon';

  @override
  String get statisticsDailyCapacity => 'Päivittäinen jaksaminen';

  @override
  String get statisticsDailyCapacityRange =>
      'Viimeiset seitsemän päivää, joilta on arvio';

  @override
  String get statisticsNoDailyCapacity =>
      'Ei vielä tallennettuja jaksamisarvioita.';

  @override
  String statisticsDailyStart(int points) {
    return 'Päivän alussa: $points';
  }

  @override
  String statisticsDailyEnd(int points) {
    return 'Päivän viimeisin arvio: $points';
  }

  @override
  String get statisticsLoadError => 'Tilastoja ei voitu avata.';

  @override
  String get statisticsEmpty =>
      'Tilastoja kertyy, kun aloitat hyvinvointitekoja.';

  @override
  String get statisticsExplanation =>
      'Tilastot kertyvät tästä päivityksestä alkaen. Keskiarvot perustuvat annettuihin arvioihin. Teon kokonaisvaikutus lasketaan loppuun merkityistä teoista ja niiden kirjatuista arvioista.';

  @override
  String get statisticsPreparationTitle =>
      'Erityisen hyvin toimivat kokonaisuudet';

  @override
  String get statisticsPreparationEmpty =>
      'Ei vielä tallennettuja ketjuja tai toistuvia yhteyksiä kirjauksissa.';

  @override
  String get statisticsPreparationSaved => 'Tallennetut ketjut';

  @override
  String get statisticsPreparationOverview =>
      'Tällaiset valinnat näyttävät parantavan oloasi erityisen paljon.';

  @override
  String get statisticsPreparationPossible => 'Mahdolliset yhteydet';

  @override
  String statisticsPreparationSequence(String first, String rest) {
    return 'Ensin $first, sitten $rest.';
  }

  @override
  String get statisticsPreparationThen => ', sitten ';

  @override
  String get statisticsHelpfulActions => 'Jaksamista tukeneet teot';

  @override
  String get statisticsHelpfulActionsDescription =>
      'Enintään viisi tekoa, joiden kirjattu vaikutus jaksamiseen oli keskimäärin myönteisin. Vertailu perustuu loppuun merkittyihin tekoihin, joille on annettu arvio.';

  @override
  String get statisticsNoHelpfulActions =>
      'Vielä ei erotu tekoa, jonka jälkeen jaksaminen olisi keskimäärin kohentunut. Voit jatkaa omaan tahtiisi.';

  @override
  String statisticsHelpfulActionResult(int positive, int rated) {
    return 'Jaksaminen koheni $positive/$rated arvioidulla kerralla.';
  }

  @override
  String get statisticsHelpfulActionEarly =>
      'Tämä on havainto yhdeltä kerralta. Voit rauhassa huomata, miltä teko tuntuu muina päivinä.';

  @override
  String get statisticsHelpfulActionRepeated =>
      'Teko on keskimäärin liittynyt parempaan jaksamiseen. Voit harkita sitä uudelleen, jos se tuntuu sopivalta.';

  @override
  String get statisticsSharedSteps => 'Yhteiset viisi vaihetta';

  @override
  String get statisticsPerAction => 'Teoittain';

  @override
  String get statisticsActionTotal => 'Teon kokonaisvaikutus';

  @override
  String get statisticsStepStart => '1. Mieti aloittamista';

  @override
  String get statisticsStepImagine => '2. Kuvittele koko teko';

  @override
  String get statisticsStepTiny => '3. Kokeile pientä askelta';

  @override
  String get statisticsStepBigger => '4. Kokeile seuraavaa askelta';

  @override
  String get statisticsStepFull => '5. Kokeile koko tekoa';

  @override
  String get statisticsNoAttempts => 'Ei vielä aloituksia.';

  @override
  String get statisticsNoRatings =>
      'Ei vielä arvioita voimavarojen muutoksesta.';

  @override
  String statisticsCompletion(String percent, int completed, int started) {
    return 'Onnistuneiden tekojen osuus: $percent ($completed/$started)';
  }

  @override
  String statisticsAverageNet(String points) {
    return 'Keskimääräinen muutos $points pistettä.';
  }

  @override
  String statisticsRatingCount(int count) {
    return 'Arvioita keskiarvossa $count';
  }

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
  String get eraseTitle => 'Poistetaanko paikalliset tiedot?';

  @override
  String get eraseWarning =>
      'Vaihtoehdot, jaksamisarviot, vaiheiden eteneminen, pistekirjaukset ja palautteet poistetaan pysyvästi. Ulkoasu palautetaan oletukseen.';

  @override
  String get erase => 'Poista';

  @override
  String get leaveBlank => 'Jätä tyhjäksi';

  @override
  String get capacityRangeLow => 'Vähän voimavaroja';

  @override
  String get capacityRangeHigh => 'Paljon voimavaroja';

  @override
  String get nuppuIntroduction =>
      'Hei, olen Nuppu! Aloita kertomalla, paljonko sinulla on tänään voimavaroja. Sydän näyttää arviosi.';

  @override
  String get nuppuHowItWorks =>
      'Sen jälkeen voit valita hyvinvointiteon ja kokeilla sitä vaihe kerrallaan. Voit pysähtyä milloin vain. Halutessasi voit kirjata muutokset jaksamisessasi ja katsoa niitä Tilastoissa. Tietosi pysyvät tällä laitteella.';

  @override
  String get nuppuWelcomeTitle => 'Nuppu';

  @override
  String get nuppuSayHello => 'Tervehdi Nuppua';

  @override
  String get nuppuContinue => 'Jatka';

  @override
  String get nuppuWelcomeBack => 'Mukava nähdä taas!';

  @override
  String nuppuHelpfulAction(String action) {
    return 'Teko ”$action” on useamman kerran liittynyt parempaan jaksamiseen. Voit kokeilla sitä uudelleen, jos siltä tuntuu.';
  }

  @override
  String get nuppuRecentRecovery =>
      'Viime kirjauksissa jaksamista on ollut aiempaa enemmän. Voit rauhassa huomata, mikä on auttanut.';

  @override
  String nuppuCompletedActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Olet merkinnyt # hyvinvointitekoa tehdyksi. Jokainen niistä on arvokas askel.',
      one:
          'Olet merkinnyt yhden hyvinvointiteon tehdyksi. Se on arvokas askel.',
    );
    return '$_temp0';
  }

  @override
  String get nuppuCheckInHighlight =>
      'Olet pysähtynyt kirjaamaan jaksamistasi. Omaa oloa kannattaa kuunnella rauhassa.';

  @override
  String get nuppuWelcomeQuiet =>
      'Voit aloittaa tänään pienestä, jos siltä tuntuu.';

  @override
  String get dailySummaryTitle => 'Päiväsi';

  @override
  String get dailyCapacityAboveStart =>
      'On hyvä huomata, kun olo kohenee. Saat silti edetä rauhassa.';

  @override
  String get dailyActionsQuiet => 'Voit aloittaa pienestä, jos siltä tuntuu.';

  @override
  String get dailyActionsRestored =>
      'On hyvä huomata hetket, jotka auttoivat sinua palautumaan.';

  @override
  String get dailyActionsOwnPace =>
      'Voit kuunnella oloasi ja edetä omaan tahtiisi.';

  @override
  String get dailyCapacityBelowStart =>
      'Voit halutessasi levätä ja ottaa loppupäivän rauhassa.';

  @override
  String get dailyActionsActive =>
      'Hienosti tehty! Löysit tänään tilaa sekä tekemiselle että palautumiselle.';

  @override
  String get dailyOptionalEffort =>
      'Jos siltä tuntuu, voit kokeilla pientä askelta kohti enemmän voimia vaativaa tehtävää. Voit yhtä hyvin jättää sen väliin.';

  @override
  String get dailyActionsSmallSteps =>
      'Pienikin teko itsesi hyväksi on arvokas.';

  @override
  String get dailyPrompt => 'Kuinka paljon sinulla on voimavaroja tänään?';

  @override
  String get currentCapacityPrompt =>
      'Kuinka paljon sinulla on voimavaroja nyt?';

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
  String get noSuggestion =>
      'Tämänhetkiseen jaksamiseesi sopivaa ehdotusta ei ole.';

  @override
  String get feltWorseLater => 'Oloni huononi viime kokeilun jälkeen';

  @override
  String get actionGroupFood => 'Ruoka ja juoma';

  @override
  String get actionGroupHygiene => 'Hygienia ja pukeutuminen';

  @override
  String get actionGroupRest => 'Lepo ja uni';

  @override
  String get actionGroupEnvironment => 'Ympäristö ja aistit';

  @override
  String get actionGroupSupport => 'Terveys ja tuki';

  @override
  String get actionGroupBack => 'Takaisin ryhmiin';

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
  String get capacityLevelDepleted => 'Aivan lopussa';

  @override
  String get capacityLevelVeryLow => 'Hyvin vähän';

  @override
  String get capacityLevelLow => 'Vähän';

  @override
  String get capacityLevelLimited => 'Jonkin verran';

  @override
  String get capacityLevelModerate => 'Kohtalaisesti';

  @override
  String get capacityLevelGood => 'Melko paljon';

  @override
  String get capacityLevelHigh => 'Paljon';

  @override
  String get capacityLevelVeryHigh => 'Hyvin paljon';

  @override
  String get capacityUnset => 'Ei arvioitu';

  @override
  String get dailyCapacity => 'Päivän jaksaminen';

  @override
  String get effortLittle => 'Vähän';

  @override
  String get effortSome => 'Jonkin verran';

  @override
  String get effortLot => 'Paljon';

  @override
  String pauseOptionBody(String activity) {
    return 'NewLife tallentaa tiedon olon huononemisesta ja siirtää vaihtoehdon ”$activity” tauolle. Voit ottaa sen uudelleen käyttöön omista vaihtoehdoistasi.';
  }

  @override
  String capacitySpokenValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString prosenttia';
  }

  @override
  String get useLightMode => 'Vaihda vaaleaan tilaan';

  @override
  String get useDarkMode => 'Vaihda tummaan tilaan';

  @override
  String get saveCapacity => 'Tallenna';

  @override
  String get confirmDailyCapacityTitle => 'Tallennetaanko päivän lähtöarvio?';

  @override
  String get confirmDailyCapacityMessage =>
      'Arvion voi tallentaa kerran päivässä. Voit sen jälkeen valita hyvinvointiteon.';

  @override
  String get adjustCurrentCapacity => 'Vointini on muuttunut';

  @override
  String get confirmCurrentCapacity => 'Vahvista muutos';

  @override
  String get currentCapacityMarker => 'Jaksaminen nyt';

  @override
  String get selfCareOptions => 'Arjen hyvinvointiteot';

  @override
  String get selfCareWater => 'Juo lasillinen vettä';

  @override
  String selfCareWaterSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat tyhjän lasin käteen.',
      'imagine': 'Kuvittele, että täytät lasin, juot ja lasket lasin takaisin pöydälle.',
      'tiny': 'Laita lasi valmiiksi.',
      'bigger': 'Täytä lasi vedellä ja jätä se käden ulottuville.',
      'other': 'Ota lasi käteen ja juo omaan tahtiisi.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareTeeth => 'Harjaa hampaat';

  @override
  String selfCareTeethSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat hammasharjan käteen.',
      'imagine': 'Kuvittele, että laitat tahnaa harjalle, harjaat hampaat ja laitat harjan takaisin.',
      'tiny': 'Laita hammasharja esille.',
      'bigger': 'Laita hammastahnaa harjalle.',
      'other': 'Harjaa hampaat omaan tahtiisi ja laita harja takaisin.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareShower => 'Käy suihkussa';

  @override
  String selfCareShowerSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat pyyhkeen esille.',
      'imagine': 'Kuvittele, että avaat hanan, peseydyt ja kuivaat itsesi.',
      'tiny': 'Laita pyyhe valmiiksi.',
      'bigger': 'Laita pyyhe ja puhtaat vaihtovaatteet käden ulottuville.',
      'other': 'Käy suihkussa omaan tahtiisi. Voit pitää sen lyhyenä.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareWashFace => 'Pese kasvot';

  @override
  String selfCareWashFaceSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat pienen pyyhkeen esille.',
      'imagine':
          'Kuvittele, että kostutat kasvot, peset ne ja kuivaat ne pyyhkeellä.',
      'tiny': 'Laita kasvopyyhe valmiiksi.',
      'bigger': 'Kostuta pesulappu vedellä tai kostuta kädet altaalla.',
      'other': 'Pese kasvot vedellä tai pyyhi ne kostealla pesulapulla. Kuivaa lopuksi.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareClothes => 'Vaihda puhtaat vaatteet';

  @override
  String selfCareClothesSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat yhden puhtaan vaatteen esille.',
      'imagine': 'Kuvittele, että laitat puhtaat vaatteet valmiiksi ja vaihdat ne päälle.',
      'tiny': 'Laita puhdas paita tai muu yksi vaate käden ulottuville.',
      'bigger': 'Vaihda vain yksi vaate, esimerkiksi paita tai sukat.',
      'other': 'Vaihda muutkin vaatteet, jotka haluat vaihtaa.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareSnack => 'Syö välipala';

  @override
  String selfCareSnackSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat valmiin välipalan, kuten jogurtin tai banaanin.',
      'imagine':
          'Kuvittele, että tuot välipalan lähelle, avaat sen ja syöt rauhassa.',
      'tiny': 'Laita yksi valmis välipala käden ulottuville.',
      'bigger': 'Avaa pakkaus tai kuori hedelmä.',
      'other': 'Ota ensimmäinen suupala ja syö omaan tahtiisi.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareRest => 'Pidä rauhallinen tauko';

  @override
  String selfCareRestSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että lasket käsillä olevan asian hetkeksi sivuun.',
      'imagine':
          'Kuvittele, että jätät tekemisen sivuun ja olet hetken rauhassa.',
      'tiny': 'Laske käsissä oleva tavara alas, jos sinulla on sellainen.',
      'bigger': 'Nojaa tyynyyn tai selkänojaan ja anna käsien levätä.',
      'other': 'Pidä hetki taukoa nykyisessä asennossasi. Voit lopettaa tauon, kun haluat.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareMeal => 'Syö ateria';

  @override
  String selfCareMealSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että otat lautasen esille.',
      'imagine': 'Kuvittele, että otat valmiin annoksen, istuudut ja syöt omaan tahtiisi.',
      'tiny': 'Laita lautanen ja ruokailuväline käden ulottuville.',
      'bigger': 'Ota valmista ruokaa lautaselle, jos sitä on saatavilla.',
      'other': 'Aloita syöminen yhdestä suupalasta ja jatka omaan tahtiisi.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareToilet => 'Käy vessassa';

  @override
  String selfCareToiletSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, mihin suuntaan menisit päästäksesi vessaan.',
      'imagine': 'Kuvittele, että menet vessaan, käyt siellä ja peset kätesi.',
      'tiny': 'Katso vessan suuntaan. Jos sinun pitää mennä nyt, mene suoraan.',
      'bigger': 'Siirry vessan luo, jos se tuntuu nyt sopivalta.',
      'other': 'Käy vessassa tarpeen mukaan ja pese kädet.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareHands => 'Pese kädet';

  @override
  String selfCareHandsSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että viet kädet hanan alle.',
      'imagine': 'Kuvittele, että kostutat kädet, peset ne saippualla, huuhtelet ja kuivaat.',
      'tiny': 'Laita saippua ja pyyhe käden ulottuville.',
      'bigger': 'Kostuta kädet hanan alla.',
      'other': 'Pese kädet saippualla, huuhtele ja kuivaa.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareMedication => 'Ota lääkkeesi ohjeen mukaan';

  @override
  String selfCareMedicationSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, mistä löydät omat lääkeohjeesi.',
      'imagine': 'Kuvittele, että tarkistat ohjeestasi lääkkeen, annoksen ja ottoajan.',
      'tiny': 'Ota oma lääkeohjeesi esille.',
      'bigger': 'Katso ohjeestasi, onko lääke tarkoitus ottaa nyt.',
      'other':
          'Jos ohjeesi mukaan on lääkkeen aika, noudata omaa lääkeohjettasi.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareLieDown => 'Lepää hetki makuulla';

  @override
  String selfCareLieDownSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että asetut makuulle sängylle tai sohvalle.',
      'imagine': 'Kuvittele, että laitat tyynyn valmiiksi, asetut makuulle ja lepäät hetken.',
      'tiny': 'Vedä tyyny lähemmäs, jos se on käden ulottuvilla.',
      'bigger': 'Jos olet sängyn tai sohvan vieressä, istu sen reunalle tai nojaa tyynyyn.',
      'other': 'Asetu makuulle mukavana pitämääsi asentoon ja lepää hetki.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareSleep => 'Valmistaudu nukkumaan';

  @override
  String selfCareSleepSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että laitat puhelimen sivuun illaksi.',
      'imagine': 'Kuvittele, että jätät päivän tekemiset, himmennät valot ja asetut sänkyyn.',
      'tiny': 'Laske puhelin pois kädestä tai käännä sen näyttö alaspäin.',
      'bigger': 'Himmennä lähin valo tai sammuta se, jos yletyt siihen.',
      'other': 'Asetu sänkyyn lepäämään. Nukahtamisella ei ole kiire.',
    });
    return '$_temp0';
  }

  @override
  String get selfCarePosition => 'Vaihda mukavampaan asentoon';

  @override
  String selfCarePositionSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että siirrät kättäsi tai jalkaasi hieman.',
      'imagine': 'Kuvittele, että muutat asentoasi ja annat tyynyn tai selkänojan tukea sinua.',
      'tiny':
          'Siirrä kättä tai jalkaa aivan vähän, jos liike tuntuu sopivalta.',
      'bigger': 'Vedä tyyny lähemmäs tai siirry hieman selkänojaa vasten.',
      'other': 'Asetu tukemaan itseäsi tyynyyn tai selkänojaan ja kokeile asentoa hetken.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareLight => 'Säädä valaistus sopivaksi';

  @override
  String selfCareLightSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että yletyt lähimmän lampun katkaisijaan tai himmentimeen.',
      'imagine': 'Kuvittele, että säädät yhden valon ja katsot, miltä huone näyttää sen jälkeen.',
      'tiny': 'Katso lähintä lamppua tai sen kytkintä.',
      'bigger': 'Vie käsi kytkimelle tai ota valon kaukosäädin käteen, jos se on lähellä.',
      'other': 'Säädä yhtä valoa kirkkaammaksi tai himmeämmäksi sen mukaan, kumpi tuntuu sopivalta.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareNoise => 'Vähennä melua ympärilläsi';

  @override
  String selfCareNoiseSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että hiljennät yhden äänen, esimerkiksi television.',
      'imagine': 'Kuvittele, että löydät äänen lähteen, hiljennät sen ja kuuntelet hetken.',
      'tiny': 'Jos ääni kuuluu laitteesta, ota sen kaukosäädin tai puhelin käden ulottuville.',
      'bigger': 'Pienennä laitteen äänenvoimakkuutta yhdellä painalluksella.',
      'other': 'Hiljennä tai mykistä se ääni, jota haluat vaimentaa, jos voit säätää sitä.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareCurtains => 'Avaa verhot';

  @override
  String selfCareCurtainsSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että tartut verhon reunaan.',
      'imagine': 'Kuvittele, että vedät verhoa hieman sivuun ja päästät päivänvaloa sisään.',
      'tiny': 'Katso verhoa. Jos yletyt, kosketa sen reunaa.',
      'bigger': 'Vedä yhtä verhoa vähän sivuun.',
      'other': 'Avaa verhoa sen verran, että valoa tulee sinulle sopivasti.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareFreshAir => 'Tuuleta huone';

  @override
  String selfCareFreshAirSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että tartut ikkunan kahvaan.',
      'imagine': 'Kuvittele, että raotat ikkunaa, annat ilman vaihtua ja suljet ikkunan.',
      'tiny': 'Katso ikkunaa tai kosketa kahvaa, jos se on valmiiksi lähellä.',
      'bigger': 'Raota ikkunaa hieman, jos voit tehdä sen turvallisesti.',
      'other': 'Anna huoneen tuulettua hetki ja sulje ikkuna, kun olet valmis.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareScreenBreak => 'Pidä tauko ruudusta';

  @override
  String selfCareScreenBreakSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että siirrät katseesi näytöltä huoneeseen.',
      'imagine':
          'Kuvittele, että lasket laitteen sivuun ja pidät pienen tauon.',
      'tiny': 'Katso pois näytöstä ja anna katseen levätä hetki.',
      'bigger':
          'Laske puhelin näyttö alaspäin tai käänny hieman poispäin näytöstä.',
      'other': 'Pidä näyttö sivussa sen aikaa kuin haluat.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareContact => 'Lähetä viesti läheiselle';

  @override
  String selfCareContactSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että avaat tutun ihmisen keskustelun puhelimessa.',
      'imagine':
          'Kuvittele, että kirjoitat lyhyen tervehdyksen ja lähetät sen.',
      'tiny': 'Avaa viestisovellus ja yhden läheisen keskustelu.',
      'bigger': 'Kirjoita luonnos: ”Hei, ajattelin sinua tänään.”',
      'other': 'Lähetä viesti, jos haluat. Lyhyt tervehdys riittää.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareAskHelp => 'Pyydä apua yhteen asiaan';

  @override
  String selfCareAskHelpSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että avaat sellaisen ihmisen keskustelun, jolta voit pyytää apua.',
      'imagine':
          'Kuvittele, että pyydät apua yhteen asiaan lyhyellä viestillä.',
      'tiny': 'Avaa yhden tutun ihmisen keskustelu.',
      'bigger': 'Kirjoita luonnos: ”Onko sinulla hetki? Tarvitsisin tänään apua yhteen asiaan.”',
      'other':
          'Lähetä luonnos, jos haluat. Voit kertoa yksityiskohdat myöhemmin.',
    });
    return '$_temp0';
  }

  @override
  String get selfCareTrash => 'Vie roskat ulos';

  @override
  String selfCareTrashSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että katsot, missä roskapussi on.',
      'imagine': 'Kuvittele, että suljet pussin, viet sen ulos roskikseen ja palaat sisälle.',
      'tiny': 'Sulje roskapussi paikallaan, jos se on käden ulottuvilla.',
      'bigger': 'Siirrä suljettu pussi oven lähelle, jos se tuntuu sopivalta.',
      'other': 'Vie pussi ulkona olevaan roskikseen omaan tahtiisi. Voit jättää sen myös myöhemmäksi.',
    });
    return '$_temp0';
  }

  @override
  String preparationForAction(String action) {
    return 'Valitse, mikä helpottaisi teon ”$action” aloittamista.';
  }

  @override
  String get preparationAdd => 'Lisää valmistava teko';

  @override
  String get preparationNoOptions => 'Ketjuun ei voi lisätä enempää tekoja.';

  @override
  String get preparationReset => 'Nollaa ketju';

  @override
  String get preparationSave => 'Tallenna ketju';

  @override
  String get preparationTitle => 'Mikä helpottaisi aloittamista?';

  @override
  String get preparationPossibleLink =>
      'Kirjauksissasi tämä teko on usein edeltänyt onnistunutta suoritusta. Auttaisiko se sinua?';

  @override
  String get preparationPossibleLinkSmall =>
      'Tämä teko on aiemmin edeltänyt onnistumisia, mutta kaksi tekoa yhdessä ovat usein vaatineet voimia. Jos haluat kokeilla, aloita pienestä.';

  @override
  String get preparationEdit => 'Muokkaa valmistavaa tekoa';

  @override
  String get preparationOpen => 'Kokeile ensin';

  @override
  String get preparationSkip => 'Jatka ilman valmistelua';

  @override
  String preparationOffer(String action) {
    return 'Valitsit aiemmin valmistavaksi teoksi: $action. Voit aloittaa pienestä tai jatkaa suoraan.';
  }

  @override
  String get selfCarePostpone => 'Siirrä yksi asia myöhemmäksi';

  @override
  String selfCarePostponeSteps(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start': 'Kuvittele, että laitat yhden keskeneräisen asian tauolle.',
      'imagine': 'Kuvittele, että merkitset asian muistiin ja annat itsellesi luvan palata siihen myöhemmin.',
      'tiny': 'Avaa muistiinpano tai ota paperi esille.',
      'bigger': 'Kirjoita ”Myöhemmin” ja sen alle keskeneräisen asian nimi.',
      'other': 'Jätä asia muistiin ja anna sen olla tältä erää. Voit palata siihen myöhemmin.',
    });
    return '$_temp0';
  }

  @override
  String get customOption => 'Kirjoita oma vaihtoehto';

  @override
  String get openActions => 'Mitä voisin tehdä?';

  @override
  String get selectSelfCare => 'Valitse hyvinvointiteko';

  @override
  String get setCapacityForTask =>
      'Tallenna päivän jaksamisarvio aloitusnäkymässä, jotta voit kirjata tehtävän pisteet.';

  @override
  String get taskEffortQuestion =>
      'Kuinka paljon jaksamista sinulla on tehtävän jälkeen?';

  @override
  String get taskPointsLabel => 'Tehtävän jaksamispisteet';

  @override
  String get logTask => 'Merkitse tehdyksi';

  @override
  String get capacityBudgetUnset =>
      'Päivän jaksamisarviota ei ole tallennettu.';

  @override
  String remainingPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Jaksaminen nyt: $pointsString';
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
  String get stagePrevious => 'Palaa aiempaan vaiheeseen';

  @override
  String get stageNext => 'Olen valmis';

  @override
  String get stageEdit => 'Muokkaa tätä vaihetta';

  @override
  String get stageDescription => 'Vaiheen ohje';

  @override
  String get stageSave => 'Tallenna vaihe';

  @override
  String get stageEffortQuestion =>
      'Kuinka paljon jaksamista sinulla on vaiheen jälkeen?';

  @override
  String get stageLog => 'Tallenna ja jatka';

  @override
  String stageSpendingEntry(String action, String phase) {
    return '$action · $phase';
  }

  @override
  String get stageSkipPoints => 'Jatka ilman pistekirjausta';

  @override
  String get stageFinishWithoutPoints => 'Palaa ilman pistekirjausta';

  @override
  String customActionSteps(String phase, String action) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'start':
          'Kuvittele, että käännät katseesi siihen suuntaan, jossa aloittaisit teon ”$action”.',
      'imagine':
          'Kuvittele, että aloitat teon ”$action”, teet sen hetken kerrallaan ja pysähdyt lopuksi.',
      'tiny': 'Käännä katseesi aloituspaikkaa kohti. Jos tarvitset jotakin, joka on jo lähellä, kosketa sitä.',
      'bigger': 'Laita tarvittava tavara käden ulottuville tai siirry hieman lähemmäs aloituspaikkaa.',
      'other': 'Kokeile tekoa ”$action” omaan tahtiisi. Voit pysähtyä kesken.',
    });
    return '$_temp0';
  }

  @override
  String capacityProduced(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Palautunut saldoon: $pointsString';
  }

  @override
  String get showCapacityPoints => 'Näytä jaksamispisteet';

  @override
  String get capacityStartMarker => 'Lähtökohta';

  @override
  String capacityStartValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return 'Lähtökohta: $valueString';
  }

  @override
  String capacityChangeSpoken(int value, int start) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);
    final intl.NumberFormat startNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String startString = startNumberFormat.format(start);

    return '$valueString prosenttia, lähtökohta $startString prosenttia';
  }

  @override
  String capacitySelectedValue(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return 'Valittu: $valueString';
  }

  @override
  String get alreadyCompletedTask => 'Tein jo koko tehtävän';

  @override
  String get restartStartedTask => 'Aloita tehtävä uudestaan';

  @override
  String get resumeStartedTask => 'Jatka aiemmin aloitettua tehtävää';
}
