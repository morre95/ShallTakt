# Skillval i ShellTakt

Välj efter uppgiftens mål. Börja med den smalaste användbara skillen. Komplettera enbart om uppgiften kräver ett eget specialistmoment. Den gemensamma källan är [.agents/skills](../../.agents/skills). [Claude](../../.claude/skills) använder relativa länkar.

| Uppgift | Primärt val | Lägg till vid behov |
| --- | --- | --- |
| Skapa en profilsida för anslutningar | flutter-feature-development | flutter-design-system, flutter-state-management, flutter-navigation, flutter-testing |
| Krasch vid SSH-inloggning | flutter-debugging | flutter-authentication, flutter-crash-monitoring för rapportserier, flutter-testing |
| Appen känns långsam | flutter-performance | flutter-state-management om det gäller ombyggnader |
| Kontrollera projektet | flutter-project-health | flutter-maintenance för daterad rapport |
| Förbered version | flutter-release-manager | flutter-testing, flutter-security-audit, flutter-ci-cd |
| Nyckeln för en känd värd har bytts | flutter-ssh-trust | flutter-security-audit vid granskning av risker |
| Direktläge, Ctrl eller inklistring | flutter-terminal-input | flutter-testing för byte- och widgettester |
| Sessionen tappas efter viloläge | flutter-session-lifecycle | flutter-platform-integration för Android-tjänsten |
| Ska utkast fungera offline? | flutter-offline-sync | flutter-database bara vid ändrad lagring |

## 25 grundskills och tre specialister

De sista tre är tilläggen. En skill för Riverpod ryms i flutter-state-management. Drift hanteras i flutter-database och sekretess i flutter-security-audit. GoRouter och ARB har egna arbetsflöden i grundpaketet.

| Skill | Använd för |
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

## 25 befintliga officiella skills

Kolumnen längst till höger anger användningsområde, inte att verktyg eller uppgifter har körts. Använd officiella instruktioner för avgränsade moment. Projektets säkerhet, arkitektur och uppgiftens omfattning gäller även om ett exempel föreslår nya paket, installation, automatisk rättning eller extra kommandon.

| Skill | Specialitet | Tillämpning här |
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

Se [källkontroll och avgränsning](INSTALLATION_REPORT.md), [handbok](USER_GUIDE_SV.md) och [urvalstest](SKILL_TEST_CASES.md). Vid versionsfrågor följ Context7-regeln i [AGENTS.md](../../AGENTS.md).
