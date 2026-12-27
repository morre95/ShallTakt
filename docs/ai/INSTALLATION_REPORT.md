# Installation av ShellTakts skillpaket

## Arbetsplan

- [x] Fastställ rot, inventera instruktioner, skills och befintliga ändringar.
- [x] Kartlägg kod, plattformar, tester och officiella källor.
- [x] Skapa projektskills och länkar för Claude.
- [x] Skriv AGENTS.md, projektkunskap och svensk handbok.
- [x] Bygg och kör lokala kontroller, registrera hälsa.
- [x] Validera urval, länkar, innehåll och bevarade filer.
- [x] Granska och avgränsa den lokala committen till 81 sökvägar.

## Resultat den 27 december 2026

**53 projektskills** med varsin relativ länk för Claude. 15 officiella Dart-skills och 10 officiella Flutter-skills fanns redan. 0 nya externa installationer behövdes. Paketet tillför 25 grundskills och 3 specialister, 22 dokument under `docs/ai/` inklusive denna rapport, ett Codex-avsnitt i `AGENTS.md` och 2 hjälpskript. Inga nya appberoenden, globala verktyg eller MCP-inställningar.

Börja i [svenska handboken](USER_GUIDE_SV.md) eller [indexet med samtliga namn och roller](SKILLS_INDEX.md). Se [hälsokontrollen](INITIAL_HEALTH_REPORT.md), [valideringen](SKILL_VALIDATION_REPORT.md) och [kommandon](COMMANDS.md).

### Projektbild

ShellTakt är en mobil SSH-terminal med lokal redigerare och direktläge. Flutter 3.44.1, Dart 3.12.1, Riverpod och ChangeNotifier, GoRouter, dartssh2, xterm, Drift/SQLite, SharedPreferences och SecureStore. En feature-first-struktur binder ihop vyer, controllers, repositories och plattformsgränser. Servern väljs av användaren. Ingen egen backend eller Firebase påvisad. Android är huvudplattform. Ett iOS-projekt finns med funktionsluckor. Ingen versionshanterad CI/CD-konfiguration, webb- eller desktopapp identifierades. Se [inventering](TECH_STACK.md) och [arkitektur](ARCHITECTURE.md).

## Källgranskning och installation

- Läste [OpenAI om skills](https://developers.openai.com/codex/skills/), [Flutter AI](https://docs.flutter.dev/ai) och [aktiv installationsguide](https://docs.flutter.dev/ai/get-started). Adressen med avslutande snedstreck till Flutter AI gick inte att öppna i webbverktyget. Översikten utan snedstreck och guiden gick att läsa. Context7 och GitHub användes för att kontrollera instruktioner och källor.
- Jämförde [skills-lock.json](../../skills-lock.json) med publika, fullständiga GitHub-träd för [Flutter](https://github.com/flutter/agent-plugins/tree/4525385100af3536abbe04230bcf2fea265ae56d/skills) och [Dart](https://github.com/dart-lang/skills/tree/f8b0bb938461e87c0fd0bd440f9777b7febc6c76/skills). Samtliga 33 källfiler motsvarade Git-objekten hos respektive låst utgivare, inklusive åtta stödfiler. Dart-namnen finns även i Flutter-repot. Dart-teamets låsta exemplar behölls. Fyra överlappande SKILL.md hade annat innehåll i Flutter-trädet. Inga parallella installationer.
- Granskade Codex `skill-installer` med stöd för angiven revision och lokal destination. Inga saknade relevanta officiella skills och inga blockerade installationsförsök. Därför kördes ingen extern installationskod. `skill-creator` användes för initialisering i en tillfällig katalog och validering. Endast färdiga SKILL.md installerades i de nya katalogerna. Inga valfria mallar eller tomma kataloger lades till.
- De 25 tidigare officiella namnen, inklusive villkorliga verktyg för CLI, FFI, HTTP och testmigrering, står i [indexet](SKILLS_INDEX.md). De behölls oavsett om de används just nu. Interna bidragsverktyg under Flutter-repots agentkatalog ingår inte i dess produktkatalog. De sex namnen är `api-review`, `code-documentation`, `code-review`, `grill-with-docs`, `natural-writing` och `unix-cli-best-practices`.
- [Firebase-katalogen](https://github.com/firebase/agent-skills) kontrollerades vid `0cda37b501bfe644b95e821bbf872de4f6efe820`. Följande saknar relevant tjänst i appen och installerades inte — `extension-to-functions-codebase`, `firebase-ai-logic-basics`, `firebase-analytics`, `firebase-app-hosting-basics`, `firebase-auth-basics`, `firebase-basics`, `firebase-crashlytics`, `firebase-data-connect-basics`, `firebase-firestore`, `firebase-hosting-basics`, `firebase-remote-config-basics`, `firebase-security-rules-auditor`, `firebase-ssr` och `firestore-rules-creation`. `xcode-project-setup` kräver macOS och Swift och behövdes inte för denna installation.
- Inga ytterligare verifierade officiella skills för appens övriga integrationer identifierades i kontrollerade paket eller vid sökning för bland annat Riverpod, Drift, dartssh2, xterm och flutter_secure_storage. Ingen tredjepartsgenerator installerades. Frånvaro i sökresultat bevisar inte att en upstream-skill aldrig finns.

## Integrationer och begränsningar

| Funktion | Verifiering |
| --- | --- |
| Codex | Lokal app-server upptäckte 53 aktiverade projektposter utan fel. Prova nästa uppgift. Starta en ny session om den aktiva klienten behåller en äldre lista. |
| Claude | 53 relativa länkar kontrollerade på filsystemet. Ingen testad Claude-session. |
| Context7 | Svar på biblioteksuppslag och dokumentfrågor. Inget träffande svar för ändringsloggen till dartssh2 4.5.1, därför kontrollerades pub.dev. |
| GitHub | Profilanrop och läsning av publika README fungerade. Skrivbehörighet, privata repos och CI är inte verifierade. |
| Figma | Kontoanrop fungerade. Inga designfiler lästes eller ändrades. Åtkomst till projektets konkreta fil är inte verifierad. |
| Dart & Flutter MCP | `dart mcp-server --help` fungerade. Inga anslutna Dart MCP-verktyg i sessionen. Konfigurera klienten separat för MCP-baserad runtime-inspektion. [Officiell guide](https://docs.flutter.dev/ai/get-started). |
| Matt Pocock | I sessionslistan fanns `code-review`, `codebase-design`, `diagnosing-bugs`, `domain-modeling`, `pr`, `prototype`, `research`, `tdd`, `wizard`, `grilling` och `writing-for-agents` via plugin 1.3.2. Dessa ingår inte i projektantalet. Ingen ny installation eller körverifiering. |

Skrivskydd för `.agents` och SDK-cache samt nätbegränsning för direkt GitHub-åtkomst krävde utökad behörighet vid enskilda åtgärder. Dessa gick att genomföra. Standard-Python saknade PyYAML. Systemets befintliga Python kunde läsa YAML. Inget installerades globalt.

## Kontroller och prioritering

- Båda isolerade hälsokörningarna godkändes med ren statisk analys och 248 tester per körning. Detaljer om urval och undantag finns i [baslinjen](INITIAL_HEALTH_REPORT.md). Tre verkliga läsuppgifter och ett separat blindprov finns i [valideringsrapporten](SKILL_VALIDATION_REPORT.md). 28 nya skills godkändes även av quick_validate. Ett låst original har en vinkelparentesanmärkning i det verktyget.
- **Kritisk releasegräns** är Androids debug-signering. Kontrollera SDK-licensstatus, produktionssignering och distribution före release. iOS behöver Mac, Xcode, Face ID-text och enhetskontroller. Chrome saknas på förväntad sökväg för ett eventuellt framtida webbmål.
- **Hög prioritet** är tester som avbryter nyckelhantering mellan säker lagring och Drift samt privatlägets gränser. Därefter följer separat granskning av SSH-uppdateringen, mätning av långa sessioner och CI-plan. Ingen bekräftad kritisk incident eller dataförlust påvisades. Inga produktionsfel åtgärdades.

## Ändringsgräns

Startpunkten var `0340b57` på `feat/shelltakt-foundation`. Där fanns ändringar i `lib/features/connections/application/connection_tester.dart`, `test/screens/connections_test.dart` och `test/support/builders.dart` samt den nya `test/connections/connection_tester_test.dart`. Under arbetet tillkom `7ea3069` genom parallellt arbete. Den innehåller dessa fyra filer och den påbörjade arbetsplanen i denna rapport. Samlad innehållskontroll för alla 298 ursprungliga sökvägar inklusive länkar matchade den revisionen. De fyra filerna kontrollerades även separat.

Parallella ändringar syntes därefter i README, lintfil, två Android-stilar, redigerare, terminal, pubspec.yaml och layouttest, och bildexporttestet togs bort utanför installationen. AGENTS.md, CHANGELOG.md och åtta grundguider tillkom också parallellt. Deras innehåll lämnades utanför paketets commit. I AGENTS.md ingår endast dokumentrubriken och paketets Codex-avsnitt. Den övriga texten ligger kvar lokalt. Arbetskatalogen kan därför fortfarande visa en diff.

Paketets filurval omfattar inga produktionsfiler, testfiler, appkonfigurationer, `pubspec.yaml`, `pubspec.lock` eller `skills-lock.json`. Ingen push, publicering eller extern driftsättning. Arbetsplanen i den redan spårade installationsrapporten kompletterades. Övriga AI-dokument är nya.

## Filförteckning

Varje rad motsvarar en ny kanonisk fil och en ny symbolisk länk. Länkmålet är alltid `../../.agents/skills/<namn>` relativt länken.

| Skillfil | Länk |
| --- | --- |
| [.agents/skills/flutter-architecture/SKILL.md](../../.agents/skills/flutter-architecture/SKILL.md) | `.claude/skills/flutter-architecture` |
| [.agents/skills/flutter-feature-development/SKILL.md](../../.agents/skills/flutter-feature-development/SKILL.md) | `.claude/skills/flutter-feature-development` |
| [.agents/skills/flutter-state-management/SKILL.md](../../.agents/skills/flutter-state-management/SKILL.md) | `.claude/skills/flutter-state-management` |
| [.agents/skills/flutter-design-system/SKILL.md](../../.agents/skills/flutter-design-system/SKILL.md) | `.claude/skills/flutter-design-system` |
| [.agents/skills/flutter-security-audit/SKILL.md](../../.agents/skills/flutter-security-audit/SKILL.md) | `.claude/skills/flutter-security-audit` |
| [.agents/skills/flutter-performance/SKILL.md](../../.agents/skills/flutter-performance/SKILL.md) | `.claude/skills/flutter-performance` |
| [.agents/skills/flutter-testing/SKILL.md](../../.agents/skills/flutter-testing/SKILL.md) | `.claude/skills/flutter-testing` |
| [.agents/skills/flutter-debugging/SKILL.md](../../.agents/skills/flutter-debugging/SKILL.md) | `.claude/skills/flutter-debugging` |
| [.agents/skills/flutter-dependency-maintenance/SKILL.md](../../.agents/skills/flutter-dependency-maintenance/SKILL.md) | `.claude/skills/flutter-dependency-maintenance` |
| [.agents/skills/flutter-refactoring/SKILL.md](../../.agents/skills/flutter-refactoring/SKILL.md) | `.claude/skills/flutter-refactoring` |
| [.agents/skills/flutter-api-integration/SKILL.md](../../.agents/skills/flutter-api-integration/SKILL.md) | `.claude/skills/flutter-api-integration` |
| [.agents/skills/flutter-database/SKILL.md](../../.agents/skills/flutter-database/SKILL.md) | `.claude/skills/flutter-database` |
| [.agents/skills/flutter-accessibility/SKILL.md](../../.agents/skills/flutter-accessibility/SKILL.md) | `.claude/skills/flutter-accessibility` |
| [.agents/skills/flutter-ci-cd/SKILL.md](../../.agents/skills/flutter-ci-cd/SKILL.md) | `.claude/skills/flutter-ci-cd` |
| [.agents/skills/flutter-release-manager/SKILL.md](../../.agents/skills/flutter-release-manager/SKILL.md) | `.claude/skills/flutter-release-manager` |
| [.agents/skills/flutter-crash-monitoring/SKILL.md](../../.agents/skills/flutter-crash-monitoring/SKILL.md) | `.claude/skills/flutter-crash-monitoring` |
| [.agents/skills/flutter-code-review/SKILL.md](../../.agents/skills/flutter-code-review/SKILL.md) | `.claude/skills/flutter-code-review` |
| [.agents/skills/flutter-documentation/SKILL.md](../../.agents/skills/flutter-documentation/SKILL.md) | `.claude/skills/flutter-documentation` |
| [.agents/skills/flutter-maintenance/SKILL.md](../../.agents/skills/flutter-maintenance/SKILL.md) | `.claude/skills/flutter-maintenance` |
| [.agents/skills/flutter-project-health/SKILL.md](../../.agents/skills/flutter-project-health/SKILL.md) | `.claude/skills/flutter-project-health` |
| [.agents/skills/flutter-navigation/SKILL.md](../../.agents/skills/flutter-navigation/SKILL.md) | `.claude/skills/flutter-navigation` |
| [.agents/skills/flutter-authentication/SKILL.md](../../.agents/skills/flutter-authentication/SKILL.md) | `.claude/skills/flutter-authentication` |
| [.agents/skills/flutter-offline-sync/SKILL.md](../../.agents/skills/flutter-offline-sync/SKILL.md) | `.claude/skills/flutter-offline-sync` |
| [.agents/skills/flutter-localization/SKILL.md](../../.agents/skills/flutter-localization/SKILL.md) | `.claude/skills/flutter-localization` |
| [.agents/skills/flutter-platform-integration/SKILL.md](../../.agents/skills/flutter-platform-integration/SKILL.md) | `.claude/skills/flutter-platform-integration` |
| [.agents/skills/flutter-ssh-trust/SKILL.md](../../.agents/skills/flutter-ssh-trust/SKILL.md) | `.claude/skills/flutter-ssh-trust` |
| [.agents/skills/flutter-terminal-input/SKILL.md](../../.agents/skills/flutter-terminal-input/SKILL.md) | `.claude/skills/flutter-terminal-input` |
| [.agents/skills/flutter-session-lifecycle/SKILL.md](../../.agents/skills/flutter-session-lifecycle/SKILL.md) | `.claude/skills/flutter-session-lifecycle` |

### Gemensamma filer

- `AGENTS.md` med Codex-instruktionerna
- [tool/ai/check.dart](../../tool/ai/check.dart)
- [tool/ai/validate.py](../../tool/ai/validate.py)

### Samtliga 22 AI-dokument

- [docs/ai/ARCHITECTURE.md](ARCHITECTURE.md)
- [docs/ai/CODING_STANDARDS.md](CODING_STANDARDS.md)
- [docs/ai/COMMANDS.md](COMMANDS.md)
- [docs/ai/DECISIONS.md](DECISIONS.md)
- [docs/ai/DEPENDENCY_POLICY.md](DEPENDENCY_POLICY.md)
- [docs/ai/DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)
- [docs/ai/DEVELOPMENT_WORKFLOW.md](DEVELOPMENT_WORKFLOW.md)
- [docs/ai/INITIAL_HEALTH_REPORT.md](INITIAL_HEALTH_REPORT.md)
- [docs/ai/INSTALLATION_REPORT.md](INSTALLATION_REPORT.md)
- [docs/ai/KNOWN_ISSUES.md](KNOWN_ISSUES.md)
- [docs/ai/PROJECT_HEALTH.md](PROJECT_HEALTH.md)
- [docs/ai/PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md)
- [docs/ai/PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md)
- [docs/ai/RELEASE_PROCESS.md](RELEASE_PROCESS.md)
- [docs/ai/SECURITY_GUIDELINES.md](SECURITY_GUIDELINES.md)
- [docs/ai/SKILLS_INDEX.md](SKILLS_INDEX.md)
- [docs/ai/SKILL_TEST_CASES.md](SKILL_TEST_CASES.md)
- [docs/ai/SKILL_VALIDATION_REPORT.md](SKILL_VALIDATION_REPORT.md)
- [docs/ai/TECHNICAL_DEBT.md](TECHNICAL_DEBT.md)
- [docs/ai/TECH_STACK.md](TECH_STACK.md)
- [docs/ai/TESTING_STRATEGY.md](TESTING_STRATEGY.md)
- [docs/ai/USER_GUIDE_SV.md](USER_GUIDE_SV.md)

## Tio användbara uppgifter

1. Kontrollera projektets hälsa och jämför med baslinjen utan att ändra appen.
2. Skriv ett test som bevisar att återanslutning aldrig skickar om ett kommando.
3. Granska hur ändrade värdnycklar hanteras när jag avbryter dialogen.
4. Kontrollera att privatläge inte sparar känsliga kommandon i historiken.
5. Testa att ett utkast överlever flikbyte, rotation och tillfälligt nätavbrott.
6. Låt nyckelimportens lagring misslyckas i en fake och kontrollera om data blir kvar.
7. Granska tangentbordsraden med stor text, TalkBack och liggande skärm.
8. Mät scrollprestandan med 25 000 rader och flera samtidiga demosessioner.
9. Bedöm dartssh2 4.5.1 mot den låsta versionen och föreslå verifiering utan uppgradering.
10. Förbered en releasechecklista för Android och iOS med separata stoppvillkor, utan publicering.
