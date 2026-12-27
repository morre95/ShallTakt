# Validering av ShellTakts skills 2026-12-27

## Structural validation

- Alla 25 begärda grundskills och tre projekttillägg finns. [Index](SKILLS_INDEX.md) och [handbok](USER_GUIDE_SV.md) innehåller också de 25 tidigare officiella. Totalt 53 kanoniska kataloger, 53 relativa länkar i `.claude/skills`, inga dubbla namn eller beskrivningar.
- [Valideraren](../../tool/ai/validate.py) kontrollerar YAML med PyYAML, obligatoriska fält, katalognamn, beskrivningar, brödtext, lokala Markdown-länkar och mål för varje Claude-länk. Den kontrollerar också dokumentuppsättning, index, 56 exempel och [84 urvalsfall](SKILL_TEST_CASES.md). Externa URL:er och ankarnas exakta rubriker verifieras inte av skriptet.
- `skill-creator/scripts/quick_validate.py` godkände 28/28 nya och 24/25 tidigare skills. **Ett avvikande original** är [dart-use-doc-examples](../../.agents/skills/dart-use-doc-examples/SKILL.md). Dess giltiga YAML-beskrivning innehåller `<name>` som syntaxexempel. Den extra kontrollen förbjuder vinkelparenteser. Filen överensstämmer med officiell källrevision och lästes in av Codex. Den lämnades orörd för att bevara källintegritet. Kontrollera nästa officiella uppdatering.
- Granskning av länkgrafen mellan de nya skillsen hittade ingen cirkel. Begränsad mönsterkontroll och manuell genomgång av nya filer hittade inga hemliga värden. Detta är ingen fullständig hemlighetsskanning av repot.

## Static instruction review

Kontrollerade gränserna mellan lokal autentisering och värdens identitet, nätverksfel och återanslutning, privat historik och lagring, mätning och korrigering, CI och publicering. Granskning och hälsokontroll ska inte automatiskt tillämpa ändringar från generella råd. Konkreta korrigeringar efter granskning omfattar villkor för statiska frågor, navigering i helskärm och hänvisning till fliktester. Produktionsåtkomst, destruktiva dataåtgärder och automatisk publicering ingår inte.

## Runtime validation

- Lokalt `codex app-server` 0.180.0 med temporär konfiguration, stdio och `skills/list` med omladdning för repots rot returnerade 53 aktiverade projektposter och 0 laddningsfel. Detta testade upptäckt. Ingen global konfiguration ändrades.
- [Körresultat](INITIAL_HEALTH_REPORT.md) skiljer appens releasehinder från paketets kvalitet. Hjälpskripten kördes med projektets SDK. Felvägar för ogiltigt läge, fel rot och saknad vald Python gav 64, 66 respektive 69.
- Negativa kontroller i en separat kopia hittade en felpekande symlänk, ogiltig YAML, en bruten dokumentlänk och en saknad urvalsrad. Båda valideringslägena gav exit 1. Saknad paketkonfiguration gav 66. Samma kontroller utan införda fel godkändes.
- Hela hälsoskriptet gav exit 0 både med Git-basens filer och med de parallella arbetsändringarna. Releaseindikatorn gav avsiktligt exit 1 på observerade konfigurationsproblem.

## Actual activation testing

En oberoende Codex-agent fick tre separata frågor utan föreskrivna skillnamn. De nya namnen var synliga i agentens ursprungliga lista. Agenten valde och läste de angivna instruktionerna samt relevant kod. Den körde inga appkommandon.

| Fråga | Läst skill | Observerat resultat |
| --- | --- | --- |
| Vad händer om jag avvisar en ändrad värdnyckel? | flutter-ssh-trust | Förklarade stopp före inloggning och bevarat tidigare förtroende med verifierartestet som stöd. |
| Hur provar jag att inget kommando skickas om vid nätavbrott? | flutter-session-lifecycle, flutter-testing | Föreslog två transporter, en verifierad ursprunglig sändning, tom ny transport och ett bevarat oskickat utkast. |
| Vad gör Bakåt på flikarna? | flutter-navigation | Spårade första fliken, helskärm och kvarvarande session. |

### Separat blindprov av modellens val

En annan agent fick 84 omblandade frågor utan facit och valde högst två projektskills per fråga. Kravet var att hitta den avsedda skillen vid eget fall, båda vid kombination och utesluta radens skill i det negativa fallet. Resultat i första omgången var **28/28 egna, 24/28 kombinationer, 28/28 negativa**. I fyra fall var alternativa val rimliga.

| Ursprungligt mål | Första modellval | Förtydligande i frågan |
| --- | --- | --- |
| Beroenden + säkerhet | Beroenden + SSH-förtroende | Ange MASVS, nätverk och lagring |
| CI + release | CI | Begär också ett butiksbeslut |
| Tester + offline | Tester + sessionslivscykel | Ange lokal data offline och köbeteende |
| Tillgänglighet + design | Tillgänglighet | Ange komponenter och TalkBack |

En tredje agent valde de väntade paren för samtliga fyra omformulerade frågor. De ändrade fallen finns i testmatrisen. Modellurval i grupp är en separat kontroll från verklig aktivering och körning.

## Not verified

Alla 84 fall har inte körts som varsin fristående Codex-session. Claude har verifierade filvägar men ingen uppmätt automatisk aktivering. MCP-serverns hjälp finns lokalt, ingen ansluten Dart-verktygsyta verifierades. Inga externa byggjobb, butiksanrop, anslutningar till verkliga användarservrar eller fullständiga säkerhets- eller tillgänglighetsrevisioner ingick.
