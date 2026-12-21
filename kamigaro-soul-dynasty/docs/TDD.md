# KAMIGARØ: SOUL DYNASTY — Technical Design Document (TDD)

*version 0.1 — vertical slice*

## 1. Pile technique

| Élément | Choix |
|---|---|
| Moteur | **Godot 4.4.1**, GDScript |
| Rendu | GL Compatibility (Android/OpenGL ES 3), VRAM ETC2/ASTC |
| Cible | Android arm64-v8a, APK debug (signé avec clé debug temporaire) |
| Résolution | 1280×720, étirement `canvas_items`, aspect `expand`, paysage |
| CI/CD | GitHub Actions (`.github/workflows/kamigaro-android-apk.yml`) |
| Package | `com.blizzardgamestudio.kamigaro`, v0.1.0 |

## 2. Arborescence

```
kamigaro-soul-dynasty/
  project.godot, export_presets.cfg, icon.png
  scenes/    main_menu.tscn  arena.tscn  smoke.tscn  preview.tscn
  scripts/
    autoload/game.gd   état global, roster, sauvegarde, bibliothèque d'animations
    autoload/sfx.gd    pool de sons + musique
    roster_data.gd     45 personnages (GÉNÉRÉ par tools/gen_data.py)
    arena.gd           vagues, caméra, pause, fin de partie
    player.gd          héros : déplacement, 3 armes, techniques, éveils, Soul Link
    enemy.gd           21 types d'ennemis + boss (table KINDS pilotée par données)
    creature.gd        enveloppe générique pour modèles GLB statiques (animation procédurale)
    fighter.gd         modèle riggé + animations UAL + armes + tenue K-pop
    projectile.gd      balles / orbes / pluies
    stage.gd           décor K-pop (shaders sol LED & écrans, projecteurs, particules)
    fx.gd              arcs, anneaux, éclats, confettis, Binbun VFX
    hud.gd             HUD tactile multi-touch (dessin custom)
    ui.gd              helpers d'interface
    main_menu.gd       menu, roster 45, crédits
    smoke_test.gd, preview_shot.gd   tests CI
  assets/  anim chars weapons creatures env audio ui fonts BinbunVFX licenses
  docs/    GDD, TDD, cahiers des charges
  tools/gen_data.py    génère roster_data.gd et CDC_PERSONNAGES.md
```

## 3. Architecture

- **Autoloads** : `Game` (données, sauvegarde `user://kamigaro_save.cfg`, cache d'animations), `Sfx`.
- **Scènes** minimales (un `Node3D` + script) : tout est construit par code, ce qui garde les diffs lisibles.
- **Entités sans physique** : joueur, ennemis et projectiles sont des `Node3D` déplacés à la main (cercle d'arène de rayon 21–23), pas de `CharacterBody3D` → coût CPU faible sur mobile. Séparation des ennemis par répulsion simple.
- **Repère** : avant = +Z (convention glTF), caméra fixe derrière à (0, 9.5, 10.5).
- **Planification** : actions différées via liste `_schedule(delay, Callable)` traitée dans `_physics_process` (respecte la pause).
- **Données** : roster (45) et ennemis (`Enemy.KINDS`) et vagues (`Arena.WAVES`) sont des tables ; ajouter un ennemi = ajouter une entrée.

## 4. Animation

- Personnages : rig Quaternius (Superhero M/F, mannequin). Les ~130 animations de **Universal Animation Library 1 + 2** (CC0) sont fusionnées une fois dans un `AnimationLibrary` partagé (`Game.base_library()`), les boucles `_Loop` sont forcées en `LOOP_LINEAR`. Même rig → pas de retarget.
- Cheveux et accessoires sont des enfants de `Skeleton3D` / `BoneAttachment3D` (os `Head`, `neck_01`, `pelvis`, `lowerarm_*`, `calf_*`, `hand_l`, `hand_r`).
- Armes : `BoneAttachment3D` sur `hand_r` (valeurs d'orientation dans `fighter.gd`, constantes `KATANA_*`, `GUN_POS`).
- Créatures (modèles statiques) : `creature.gd` normalise la taille (AABB), applique un voile coloré émissif (`material_overlay`) et joue marche / attaque / coup / mort **procéduralement** (rebond, bascule, étirement, vol stationnaire).

## 5. Rendu et performances

- Sol : shader spatial (tuiles LED pulsantes, `TIME`) ; écrans : shader unshaded (barres d'égaliseur) ; projecteurs : cônes additifs ; particules : `CPUParticles3D` (compatible Compatibility).
- Lumières : 1 directionnelle (ombres option), 4 omni colorées + aura joueur.
- Option **QUALITÉ : Économie** (menu) : désactive ombres, glow et arbres/rochers décoratifs.
- Budget cible : 30+ FPS sur Android milieu de gamme ; ≤ 14 ennemis simultanés (`MAX_ALIVE`).
- Poids : ~70 Mo d'assets (GLB, textures, audio) → APK ≈ 80–100 Mo.

## 6. Entrées

`hud.gd` gère le multi-touch via `_input` (`InputEventScreenTouch/Drag`) : joystick flottant sur 58 % gauche de l'écran, boutons ronds à droite, zone de pause. Clavier de secours pour tests PC. Bouton « retour » Android → pause (`quit_on_go_back=false`).

## 7. Pipeline de build (GitHub Actions)

Deux jobs sur push de la branche `kamigaro-soul-dynasty` ou déclenchement manuel :

1. **checks** : import Godot headless → *smoke test* (scène `smoke.tscn` : 45 personnages, 21 ennemis, 3 armes × attaque/technique/éveil/ultime/esquive, 12 vagues forcées, présence des animations ; échec si `SCRIPT ERROR`/`Parse Error`/`SMOKE_FAIL`) → captures d'écran en rendu logiciel (xvfb + llvmpipe) publiées sur la branche `kamigaro-previews` (menu, roster, gros plans armes/tenue, chaque royaume, 4 boss, ultime).
2. **apk** : JDK 17, Android SDK 34 / NDK 23.2, clé debug temporaire, Godot 4.4.1 + templates, import, configuration des chemins Android (`configure_android_export.gd`), `--export-debug "Android"`, vérification de taille, artefact `KAMIGARO-Android-APK`, publication sur la branche `kamigaro-builds` et en *pre-release* GitHub.

## 8. Risques connus / points à valider sur appareil

| Risque | Mitigation |
|---|---|
| Orientation des armes en main (valeurs estimées) | captures CI `hero_close_weapon*`, ajuster `KATANA_*`/`GUN_POS` |
| Placement des accessoires K-pop sur les os | capture `hero_kpop_head` |
| Orientation / échelle des GLB de créatures | paramètres `yaw` et `h` dans `Enemy.KINDS` |
| Shaders Binbun (texture de profondeur) en Compatibility | indicateur `Fx.USE_BINBUN` à passer à `false` si besoin |
| Glyphes (Ø, Ō, ▶) absents de la police Kenney | repli police système ; sinon remplacer |
| Perf sur appareils d'entrée de gamme | mode Économie, réduire `MAX_ALIVE`, désactiver confettis |
| Taille APK (> 100 Mo bloquerait la publication sur branche) | compresser audio, retirer créatures lourdes |

## 9. Sécurité / licences

Pas de réseau (`INTERNET` désactivé), pas de données personnelles. Licences des assets : `assets/licenses/` + écran Crédits. Les liens de téléchargement Dropbox temporaires ne sont jamais stockés dans le dépôt.
