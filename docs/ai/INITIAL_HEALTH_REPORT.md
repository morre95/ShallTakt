# Inledande hälsokontroll 2026-12-27

**Beslut för distribution — Critical.** Androids releasekonfiguration väljer debug-signering. Lokala tester gick igenom. Ingen signerad produktionsbyggnad har verifierats. Ingen appkod korrigerades i kontrollen.

## Mätning

Basen var `7ea3069` på `feat/shelltakt-foundation` med samtidiga arbetsändringar. För att undvika att Flutter skriver i appens arbetskatalog användes en tillfällig kopia av aktuella källor, testfiler, resurser, paketkonfiguration och plattformsunderlag. Den inkluderade pågående layoutändringar. Den är inte en mätning av en ren Git-revision. Originalets fyra inledande lokala ändringar fanns då i bascommitten. Följ [kommandoguiden](COMMANDS.md) för att upprepa mätningen.

| Område | Status | Observation |
| --- | --- | --- |
| SDK | Healthy | Flutter 3.44.1 stable, revision `924134a44c`, Dart 3.12.1, DevTools 2.57.0 på Linux. Inget FVM identifierat. |
| `flutter doctor -v` | Warning | Två kategorier. Android SDK 36.1.0 och OpenJDK 25.0.4.1 identifierades, men licensläget behöver kontrolleras. Chrome hittades inte på förväntad sökväg. Webben är inget identifierat mål. Inga licenser accepterades. |
| `flutter analyze --no-pub` | Healthy | Exit 0. 0 fel, 0 varningar, 0 info. Inga rapporterade deprecations. Detta täcker inte framtida SDK-versioner eller native-kompilering. |
| `flutter test --no-pub` med JSON och explicit urval | Healthy | Exit 0. 248 godkända, 0 misslyckade, 0 överhoppade i 23 av 23 då befintliga testfiler under `test/`. Testerna kompilerades. |
| Format | Healthy | Exit 0. 147 handskrivna Dart-filer kontrollerade inklusive hjälpskriptet. Inga formateringsändringar krävdes. |
| `flutter pub deps --json` | Healthy | Exit 0. 149 poster inklusive rotpaketet. |
| `flutter pub outdated --json` | Warning | Exit 0. 38 rader, varav tre direkta beroenden, ett utvecklingsberoende och 34 transitiva. Nuvarande och upgradable var lika på samtliga rader. Ingen uppgradering utförd. |
| `dart tool/ai/check.dart release` | Critical | Exit 1 för debug-signering och saknad Face ID-text. Versionskontroll för `0.1.0+1` och About `0.1.0` utan anmärkning. |
| Byggnader, enheter och CI | Not verified | Inga APK-, AAB- eller Archive-byggen. Ingen Xcode-miljö. Inga enhets-, OpenSSH- eller integrationstester i denna körning. Ingen spårad CI-pipeline hittades. |
| Täckning och prestanda | Not verified | Ingen ny LCOV, golden-jämförelse, fysisk skärmläsarkontroll, profilering eller batterimätning. Ingen jämförbar tidigare mätserie användes. |

Den ursprungliga `test/shots_test.dart` skrev PNG-filer till en fast extern sökväg. Den valdes bort vid granskningen och försvann ur arbetskatalogen genom parallellt arbete före körningen. Inga användarfiler raderades av installationen. Tidigare resultat i `docs/TESTING.md` är separata från mätningen ovan.

## Oberoende kontroll av paketets filurval

Hela `dart tool/ai/check.dart health` kördes också på en separat export av `7ea3069` med enbart paketets filer och befintlig paketkonfiguration. Exit 0 i båda kopiorna. I Git-exporten granskades 148 Dart-filer för format, testurvalet var 23/24 och samma 248 tester passerade utan överhopp. Endast bildexportören uteslöts där. Den andra kopian hade 147 Dart-filer, 23/23 testfiler och samma testutfall. Båda hade ren analys och 149 poster i beroendegrafen. Den separata releaseindikatorn är fortfarande röd. Inget av dessa resultat gäller en signerad app.

## Prioriterad uppföljning

1. **Stoppa distribution tills signering är verifierad.** Kontrollera [Gradle](../../android/app/build.gradle.kts), SDK-licenser och signerad AAB i en avsedd byggmiljö. För iOS krävs Mac, [Face ID-beskrivning](https://pub.dev/packages/local_auth_darwin) och kontroll av vilka funktioner som verkligen stöds. Se [plattformsgap](KNOWN_ISSUES.md).
2. **Pröva avbrott mellan två lagringssystem.** [KeyRepository](../../lib/features/ssh/data/key_repository.dart) och [ConnectionRepository](../../lib/features/connections/data/connection_repository.dart) gör flera steg. Separata fel kan lämna inkonsekventa data. Kontrollera detta med fakes. Ingen faktisk dataförlust påvisades. Kontrollera historikfilter, privatläge, lås och skärmdumpar med syntetiska data.
3. **Granska SSH-uppdateringen separat.** `dartssh2` 4.5.0 är låst, 4.5.1 är resolvable vid ändrat krav. [Ändringsloggen](https://pub.dev/packages/dartssh2/changelog) beskriver svarstid vid små skrivningar. Inget säkerhetsfel har härletts ur versionsskillnaden. Andra direkta rader var intl 0.20.2 → 0.20.3, path_provider 2.1.6 → 2.1.7 och build_runner 2.15.1 → 2.17.2 som utvecklingsberoende. Dessa tre senaste versioner var inte resolvable i mätningen.
4. **Bygg verifieringsunderlag.** Bekräfta CI-leverantör, följ [teststrategin](TESTING_STRATEGY.md), mät långa sessioner med stor scrollback och verifiera bakgrundsdrift. Hantera återstående [teknisk skuld](TECHNICAL_DEBT.md) per risk. Ansvar för sessionsstatus är koncentrerat till en klass. Ingen omskrivning föreslås utan konkreta mätningar eller återkommande fel.

Projektets tidigare dokumentationsluckor har minskat genom parallellt tillkomna grundguider. Håll status för faktiska byggnader, releasebeslut och verifiering av iOS uppdaterad även framåt.
