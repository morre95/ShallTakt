# Arbeta med ShellTakt i Codex

Öppna repots rot och beskriv vad du vill få gjort, vilket beteende som ska bevaras och hur det kan kontrolleras. Paketet hjälper Codex att välja relevanta delar av koden, hålla isär SSH och lokal lagring och redovisa vad som faktiskt verifierats. Det ändrar inget i telefonen vid installation.

## Börja här

- **Automatiskt val.** Skriv exempelvis “Varför försvinner utkastet efter sessionsbyte?”. Codex kan välja utifrån namn och tillgänglig metadata. Beskrivningar visas inte alltid i den inledande kontexten. Se [urvalstabellen](SKILLS_INDEX.md). Ladda inte hela katalogen.
- **Manuellt val.** Skriv `$flutter-session-lifecycle Spåra utkastet vid sessionsbyte, ändra ingenting.` I Codex CLI kan du välja via `/skills` eller `$`. Ange två namn om två oberoende perspektiv behövs. Ett namn ger ingen behörighet att publicera.
- **Upptäckt.** Börja med nästa uppgift från repots rot. Prova en ny session om namnen saknas. Kontrollera sedan `dart tool/ai/check.dart skills` och att Git har återställt riktiga symlänkar. [OpenAI beskriver skillvalet](https://developers.openai.com/codex/skills/). I Claude används samma källfiler via `.claude/skills`. Automatisk aktivering där är inte verifierad.
- **Avgränsa arbetet.** Lägg till “endast analys” för en granskning eller “implementera med regressionstest och rapportera diffen” för ändringar. Ange uttryckligen när du vill ha en commit. Använd syntetiska exempel. Ta bort värdnamn, inloggningsuppgifter, terminaltext och nycklar ur felrapporter.

## Vanliga arbetsflöden

| Mål | Så använder du paketet |
| --- | --- |
| Ny funktion | Beskriv användarflöde, framgång och avbrott. Be om acceptanskriterier, påverkan på Drift och Riverpod, svenska och engelska texter och tester före leverans. |
| Felsökning | Ange läge, skärm, syntetiska steg och förväntat resultat. Be om grundorsak, ett test som först misslyckas och en avgränsad fix. |
| Underhåll | Be om en rapport i `docs/maintenance/YYYY-MM-DD.md`. Standardläget är inventering och prioritering. Be separat om korrigeringar. |
| Beroenden | Kör `dart tool/ai/check.dart outdated` med nätåtkomst. Begär en liten uppdateringsgrupp, officiell ändringslogg, kompatibilitetsprov och återställningsplan. Hantera dartssh2 separat. |
| Säkerhet | Be om en defensiv granskning av ett avgränsat flöde, med konsekvens, filrad, motåtgärd och verifiering. Använd endast fakes och testdata. |
| Tester | Kör `dart tool/ai/check.dart test` för granskade lokala filer eller `flutter test --no-pub test/screens/terminal_test.dart` för terminalen. Se [teststrategin](TESTING_STRATEGY.md) innan du använder en emulator. |
| Status | Kör `dart tool/ai/check.dart health`. Jämför samma testurval med [baslinjen](INITIAL_HEALTH_REPORT.md). Se [kommandon och felkoder](COMMANDS.md) vid fel. |
| Release | Börja med `dart tool/ai/check.dart release`. Begär [checklista](RELEASE_PROCESS.md), utkast till versionsnyheter och beslut per plattform. Ett grönt skript räcker inte för distribution. |

## Alla projektskills

| Namn | Uppgift |
| --- | --- |
| [flutter-architecture](../../.agents/skills/flutter-architecture/SKILL.md) | Arkitekturbeslut och modulgränser |
| [flutter-feature-development](../../.agents/skills/flutter-feature-development/SKILL.md) | Från krav till verifierad funktion |
| [flutter-state-management](../../.agents/skills/flutter-state-management/SKILL.md) | Riverpod, livscykel och uppdateringar |
| [flutter-design-system](../../.agents/skills/flutter-design-system/SKILL.md) | Komponenter, teman och responsivitet |
| [flutter-security-audit](../../.agents/skills/flutter-security-audit/SKILL.md) | Defensiv granskning av mobil säkerhet |
| [flutter-performance](../../.agents/skills/flutter-performance/SKILL.md) | Mätning av rendering, minne och resursåtgång |
| [flutter-testing](../../.agents/skills/flutter-testing/SKILL.md) | Teststrategi, fakes och regressioner |
| [flutter-debugging](../../.agents/skills/flutter-debugging/SKILL.md) | Reproduktion och grundorsak |
| [flutter-dependency-maintenance](../../.agents/skills/flutter-dependency-maintenance/SKILL.md) | Paket, SDK och kompatibilitet |
| [flutter-refactoring](../../.agents/skills/flutter-refactoring/SKILL.md) | Beteendebevarande förenkling |
| [flutter-api-integration](../../.agents/skills/flutter-api-integration/SKILL.md) | Transportkontrakt och framtida API:er |
| [flutter-database](../../.agents/skills/flutter-database/SKILL.md) | Drift, dataintegritet och migreringar |
| [flutter-accessibility](../../.agents/skills/flutter-accessibility/SKILL.md) | Skärmläsare, fokus, kontrast och textstorlek |
| [flutter-ci-cd](../../.agents/skills/flutter-ci-cd/SKILL.md) | CI, byggjobb, cache och artefakter |
| [flutter-release-manager](../../.agents/skills/flutter-release-manager/SKILL.md) | Versionsplan, butikskrav och releasebeslut |
| [flutter-crash-monitoring](../../.agents/skills/flutter-crash-monitoring/SKILL.md) | Kraschgruppering och säker diagnostik |
| [flutter-code-review](../../.agents/skills/flutter-code-review/SKILL.md) | Prioriterad granskning av en diff |
| [flutter-documentation](../../.agents/skills/flutter-documentation/SKILL.md) | Onboarding, Dartdoc och beslut |
| [flutter-maintenance](../../.agents/skills/flutter-maintenance/SKILL.md) | Samordnat underhåll med daterad rapport |
| [flutter-project-health](../../.agents/skills/flutter-project-health/SKILL.md) | Mätbar hälsa och förändringar över tid |
| [flutter-navigation](../../.agents/skills/flutter-navigation/SKILL.md) | GoRouter, flikar och bakåtnavigering |
| [flutter-authentication](../../.agents/skills/flutter-authentication/SKILL.md) | Applås, biometri och SSH-inloggning |
| [flutter-offline-sync](../../.agents/skills/flutter-offline-sync/SKILL.md) | Frånkoppling, lokal data och eventuell synk |
| [flutter-localization](../../.agents/skills/flutter-localization/SKILL.md) | ARB, språkval och lokal formatering |
| [flutter-platform-integration](../../.agents/skills/flutter-platform-integration/SKILL.md) | Native brygga, behörigheter och livscykel |
| [flutter-ssh-trust](../../.agents/skills/flutter-ssh-trust/SKILL.md) | SSH-värdens identitet och ändrade nycklar |
| [flutter-terminal-input](../../.agents/skills/flutter-terminal-input/SKILL.md) | Terminalens byteflöde, redigerare och inklistring |
| [flutter-session-lifecycle](../../.agents/skills/flutter-session-lifecycle/SKILL.md) | Sessioner, PTY, återanslutning och stängning |

## Alla officiella projektskills

| Namn | Uppgift | När |
| --- | --- | --- |
| [dart-add-unit-test](../../.agents/skills/dart-add-unit-test/SKILL.md) | Små tester av Dart-logik och gränsfall | Aktiv |
| [dart-build-cli-app](../../.agents/skills/dart-build-cli-app/SKILL.md) | Kommandoradsverktyg i Dart | Vid separat CLI-arbete |
| [dart-collect-coverage](../../.agents/skills/dart-collect-coverage/SKILL.md) | Insamling av mätbar testtäckning | Vid behov av LCOV |
| [dart-fix-runtime-errors](../../.agents/skills/dart-fix-runtime-errors/SKILL.md) | Felsökning av körfel med Dart-verktyg | MCP-funktioner kräver anslutning |
| [dart-generate-test-mocks](../../.agents/skills/dart-generate-test-mocks/SKILL.md) | Generera mockobjekt | Föredra befintliga fakes |
| [dart-migrate-to-checks-package](../../.agents/skills/dart-migrate-to-checks-package/SKILL.md) | Migrera matcher-baserade tester till checks | Ingen sådan migration beställd |
| [dart-resolve-package-conflicts](../../.agents/skills/dart-resolve-package-conflicts/SKILL.md) | Lös konflikt mellan paketkrav | Vid lösningsfel |
| [dart-run-static-analysis](../../.agents/skills/dart-run-static-analysis/SKILL.md) | Dart-analys och åtgärdsförslag | Ingen automatisk fix vid kontroll |
| [dart-setup-ffi-assets](../../.agents/skills/dart-setup-ffi-assets/SKILL.md) | Bygga och paketera native-resurser | Ingen egen FFI-kedja påvisad |
| [dart-use-doc-examples](../../.agents/skills/dart-use-doc-examples/SKILL.md) | Koppla exempel till Dartdoc | Vid externa kodexempel |
| [dart-use-ffigen](../../.agents/skills/dart-use-ffigen/SKILL.md) | Generera native-bindningar | Ingen egen ffigen-konfiguration |
| [dart-use-path-package](../../.agents/skills/dart-use-path-package/SKILL.md) | Filvägar mellan plattformar | Relevant vid nyckelimport |
| [dart-use-pattern-matching](../../.agents/skills/dart-use-pattern-matching/SKILL.md) | Dart-mönster och switchuttryck | Vid relevant kodarbete |
| [dart-use-primary-constructors](../../.agents/skills/dart-use-primary-constructors/SKILL.md) | Syntax och migrering av primära konstruktorer | Kontrollera språkversion först |
| [dart-write-documentation](../../.agents/skills/dart-write-documentation/SKILL.md) | Dartdoc och API-kommentarer | Aktiv |
| [flutter-add-integration-test](../../.agents/skills/flutter-add-integration-test/SKILL.md) | Testa användarflöden på enhet | Isolerad emulator |
| [flutter-add-widget-preview](../../.agents/skills/flutter-add-widget-preview/SKILL.md) | Förhandsvisa widgets i utvecklingsmiljön | Valfri |
| [flutter-add-widget-test](../../.agents/skills/flutter-add-widget-test/SKILL.md) | Widgettester med interaktioner | Aktiv |
| [flutter-apply-architecture-best-practices](../../.agents/skills/flutter-apply-architecture-best-practices/SKILL.md) | Råd om Flutter-lager och ansvar | Bevara befintliga gränser |
| [flutter-build-responsive-layout](../../.agents/skills/flutter-build-responsive-layout/SKILL.md) | Anpassa layout till tillgängligt utrymme | Aktiv |
| [flutter-fix-layout-issues](../../.agents/skills/flutter-fix-layout-issues/SKILL.md) | Felsök overflow och layoutbegränsningar | Vissa steg kräver MCP |
| [flutter-implement-json-serialization](../../.agents/skills/flutter-implement-json-serialization/SKILL.md) | Manuell JSON-avkodning och kodning | Relevant för AppSettings |
| [flutter-setup-declarative-routing](../../.agents/skills/flutter-setup-declarative-routing/SKILL.md) | Sätta upp deklarativa rutter | GoRouter finns redan |
| [flutter-setup-localization](../../.agents/skills/flutter-setup-localization/SKILL.md) | Konfigurera språkstöd och generering | ARB finns redan |
| [flutter-use-http-package](../../.agents/skills/flutter-use-http-package/SKILL.md) | HTTP-klient för REST | Ingen befintlig REST-tjänst |

## 56 exempel för ShellTakt

1. Bedöm om SessionManager ska äga anslutningshistoriken.
2. Rita beroendena och förklara hur Riverpod ska isolera sessionsstatus.
3. Lägg till filtrering på favoriter bland sparade anslutningar.
4. Skapa en ny detaljvy för kodsnuttar med befintliga kort och knappar.
5. Spåra varför antalet öppna sessioner visas fel efter stängning.
6. Testa med Riverpod-overrides att två snabba inställningsändringar inte skriver över varandra.
7. Anpassa anslutningskorten till AMOLED-temat.
8. Förbättra kontrast och tryckyta i tangentbordsraden med befintliga tokens.
9. Granska integritetsrisker i privatläge och historik mot MASVS.
10. Granska appens lås och säkerheten när biometrin avbryts.
11. Mät scrollprestandan med 25 000 rader i demoterminalen.
12. Profilera om sessionsräknaren bygger om hela AppShell vid varje uppdatering.
13. Skriv ett regressionstest för favoritsorteringen i anslutningslistan.
14. Skapa tester för vilka lokala data som finns offline och kontrollera att kommandon aldrig köas för omsändning.
15. Felsök att terminalen fryser efter skärmrotation.
16. Analysera en maskerad kraschserie och reproducera felet när appen låses.
17. Inventera vilka beroenden som kan uppdateras utan nya versionskrav.
18. Bedöm versionskompatibilitet för en dartssh2-uppdatering och gör en MASVS-granskning av nätverk och lagring.
19. Dela upp den stora anslutningsvyn utan att ändra beteendet.
20. Lås beteendet med tester innan du förenklar redigerarens markeringslogik.
21. Kartlägg kontraktet för ShellTransport och hur timeout rapporteras.
22. Verifiera med en fake att ett avbrutet anslutningstest stänger transporten.
23. Kontrollera vad som händer med historik och snippets när en profil tas bort.
24. Planera en Drift-migrering för snippets med tester från version 1.
25. Granska hur TalkBack läser upp modifierartangenterna.
26. Anpassa anslutningsformulärets fel med AppColors och ShellTaktTextField och kontrollera kontrast och läsordning i TalkBack.
27. Föreslå ett leverantörsneutralt PR-flöde för ShellTakt.
28. Utforma CI-jobb för Android och iOS och ge ett releasebeslut för Play och TestFlight utan publicering.
29. Bedöm om ShellTakt kan skickas till TestFlight.
30. Gör en releasechecklista och granska integritetsriskerna för Google Play.
31. Gruppera anonymiserade krascher från terminalen per version.
32. Hitta återkommande stackramar och reproducera kraschen när en session avslutas.
33. Granska diffen för sessionshanteringen och prioritera konkreta fel.
34. Granska ändringarna i nyckelimporten med särskilt fokus på lagring och integritet.
35. Dokumentera hur DemoConnector fungerar för nya utvecklare.
36. Skriv ett beslutsunderlag om gränsen mellan sessionshantering och SSH.
37. Genomför månadens underhåll och skriv en daterad rapport utan kodändringar.
38. Gör underhållsrapporten och jämför minnesanvändningen vid sessionsbyte.
39. Ge mig en mätbar nulägesbild av ShellTakt utan att ändra appen.
40. Jämför projektets hälsa med baslinjen och bedöm om nästa version är redo.
41. Förklara bakåtnavigeringen från terminalens historik till anslutningarna.
42. Testa att flikbyte och bakåtgest bevarar ett öppet terminalutkast.
43. Kartlägg hur applåset beter sig när biometrin avbryts.
44. Verifiera hur enhetslåset hanterar Face ID och Androids biometribehörighet.
45. Lista vad som fungerar i ShellTakt utan uppkoppling.
46. Bedöm hur man kan synka snippets och hantera konflikter i Drift utan dataförlust.
47. Kontrollera pluralformerna för antalet anslutna sessioner på svenska och engelska.
48. Översätt etiketten för Ctrl och verifiera hur den läses upp med skärmläsare.
49. Kartlägg när Androids SessionService ska starta och stoppas.
50. Granska skärmdumpsskyddet och integritetsriskerna på iOS och Android.
51. Beskriv vad som händer om serverns värdnyckel byts.
52. Testa att avvisad ny värdnyckel lämnar det gamla fingeravtrycket kvar.
53. Förklara varför en flerradig inklistring måste granskas i direktläge.
54. Skriv ett regressionstest för Ctrl och inklistring som inte får köra ett utkast.
55. Spåra hur en sen transport stängs efter att sessionen avbrutits.
56. Kontrollera hur avslut av sista fjärrsessionen påverkar Android-tjänsten.

## Uppdatera eller ta bort paketet

**Uppdatera** genom att först kontrollera `git status --short`. Redigera endast källan i `.agents/skills/<namn>/SKILL.md`. För en ny skill använder du skill-creator, väljer ett unikt namn och länkar från `.claude/skills/<namn>` till `../../.agents/skills/<namn>`. Lägg till tre provfall och uppdatera register, handbok och validerarens förväntade namn. Kör lägena `skills` och `docs` och prova urvalet i en ny kontext.

För officiella uppdateringar ska du jämföra namnen, källorganisationen och den granskade revisionen mot [låset](../../skills-lock.json). Granska tillhörande skript och metoder före körning. Testa i en tillfällig katalog, välj projektlokal destination och kontrollera diff och länkar. Skriv inte över egna skills eller lokala ändringar. Ändra inte globala MCP-inställningar.

**Återställ** genom att identifiera installationsändringen med `git log --oneline -- .agents/skills .claude/skills docs/ai tool/ai` och granska berörda filer med `git show --stat <revision>`. Spara senare egna ändringar först. Återför bara de berörda avsnitten från en känd fungerande version. Kör kontrollerna igen.

**Avinstallera** på en separat arbetsgren efter granskning. Utgå från [fillistan](INSTALLATION_REPORT.md). Ta bara bort paketets nya Claude-länkar och motsvarande egna skillkataloger om de saknar senare arbete. Bevara samtliga 25 officiella skills med länkar, `skills-lock.json`, andra instruktioner i AGENTS.md och övriga projektdokument. Ta bort tillhörande AI-avsnitt, hjälpskript och dokument bara när inga referenser eller egna ändringar finns kvar. Kontrollera diffen manuellt. Ingen global avinstallation krävs.
