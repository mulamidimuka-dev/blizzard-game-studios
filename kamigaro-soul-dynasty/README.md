# KAMIGARØ: SOUL DYNASTY

Action RPG / arena fighter K-pop-japonais — Godot 4.4.1 — Blizzard Game Studio.

> ONE SOUL. THREE WEAPONS. INFINITE AWAKENINGS.

- 45 guerriers, 3 armes chacun, Triple Soul Link, 4 niveaux d'éveil
- 12 vagues : démons → monstres → extraterrestres → finale, 4 boss
- Univers K-pop : sol LED, projecteurs, néons, confettis
- Android : APK compilé par GitHub Actions (`.github/workflows/kamigaro-android-apk.yml`)

Documentation : [`docs/GDD.md`](docs/GDD.md), [`docs/TDD.md`](docs/TDD.md), [`docs/CDC_PRODUCTION.md`](docs/CDC_PRODUCTION.md), [`docs/CDC_ASSETS.md`](docs/CDC_ASSETS.md), [`docs/CDC_PERSONNAGES.md`](docs/CDC_PERSONNAGES.md), [`docs/ASSETS_MANQUANTS.md`](docs/ASSETS_MANQUANTS.md).

## Lancer sur PC
Ouvrir le dossier avec Godot 4.4, scène principale `scenes/main_menu.tscn`. Clavier : WASD, J attaque, K technique, L éveil, I ultime, Espace esquive, 1-2-3 armes.

## Compiler l'APK
Pousser sur la branche `kamigaro-soul-dynasty` (ou lancer le workflow à la main). L'APK sort en artefact `KAMIGARO-Android-APK`, en *pre-release* GitHub et sur la branche `kamigaro-builds`.

Régénérer le roster : `python3 tools/gen_data.py`.
