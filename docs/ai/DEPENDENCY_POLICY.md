# Dependency decisions

Use development guidance (`docs/DEVELOPMENT.md`), [manifest](../../pubspec.yaml), [lock](../../pubspec.lock) and [version inventory](TECH_STACK.md). Run `dart tool/ai/check.dart deps` for the installed graph, `dart tool/ai/check.dart outdated` for network-backed currency. Neither a newer release nor an outdated row proves a vulnerability.

1. Establish direct, dev or transitive ownership. Compare current, upgradable, resolvable and latest. Check official changelogs, security notices and constraints with Context7 and the publisher.
2. Keep `dartssh2` exact until a dedicated review of host verification, errors, prompts, keep-alive and transport tests. The [4.5.1 changelog](https://pub.dev/packages/dartssh2/changelog) describes small-write latency changes. Measure them before claiming a benefit.
3. Group related changes narrowly, for example Drift with its generator, or AGP with Gradle, Kotlin, Java and Android SDK. Check iOS deployment, Swift and actual package manager separately. Capture migration and restoration steps before riskier changes.
4. Only for approved updates, resolve dependencies, inspect the lock diff and generated files, run analysis, tests and platform checks. Include isolated OpenSSH validation for SSH changes. Restore the prior compatible dependency set through a scoped follow-up if needed. Avoid rolling stored data backward blindly.

Keep official agent skills separate from app dependencies. Their source revisions are in [skills-lock.json](../../skills-lock.json). Compare a reviewed revision in temporary storage before changing vendors or project links. The [handbook](USER_GUIDE_SV.md) covers maintenance.
