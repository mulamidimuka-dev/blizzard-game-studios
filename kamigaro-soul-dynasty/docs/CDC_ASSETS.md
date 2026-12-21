# KAMIGARØ: SOUL DYNASTY — Cahier des charges des assets

## 1. Assets intégrés dans la tranche verticale

| Catégorie | Contenu | Source | Licence |
|---|---|---|---|
| Personnages | Superhero Male/Female FullBody, Hair_Long, Hair_Buns, yeux | Quaternius (Universal Base Characters / Superhero) — bibliothèque BGS Assets | CC0 |
| Animations | Universal Animation Library 1 & 2 (~130 anims) | Quaternius | CC0 |
| Armes | antique-katana.glb, blaster-a/b/d/e.glb | katana : bibliothèque BGS (**licence à confirmer**) ; blasters : Kenney Blaster Kit | CC0 (blasters) |
| Créatures démons | horned_imp_01, anime-demon-girl, horned-red-demon, anime-demon-lord-character, armored-demon-lord | bibliothèque BGS (Bestiary / Creatures packs, Dropbox de l'utilisateur) | à vérifier par pack |
| Créatures monstres | eyeball_walker_01, fire_elemental_01, rat_man_01, skeleton-warrior, skeleton-mage-character, lich-undead-sorcerer, stone-golem, gothic-vampire-character, basilisk-serpent, chinese-dragon, dragon_red_boss_01 | idem | à vérifier par pack |
| Extraterrestres | alien_drone, alien_racer, alien_ufo, alien_pod, alien_mech (+ « gris » procéduraux sur mannequin) | idem (SciFi vehicles / mechs) | à vérifier par pack |
| Décors | arbres, rochers, plantes, fleurs, souches, pavés | Kenney Nature Kit | CC0 |
| VFX | Binbun VFX Magic Projectiles (12 scènes Godot 4, shaders) | pack de l'utilisateur (MagicProjectilesVFX) | licence de l'auteur |
| VFX procéduraux | arcs, anneaux, éclats, confettis, projecteurs, sol LED | code (`fx.gd`, `stage.gd`) | propriétaire BGS |
| Interface | 9 icônes (katana, pistolet, ōkatana, esquive, ultime, éveil, technique, attaque, soleil) | game-icons.net | **CC BY 3.0** (crédits : Lorc, Delapouite, John Colburn, Felbrigg, Sbed…) |
| Police | Kenney Future | Kenney | CC0 |
| Sons | 22 SFX (coups, tirs, explosions, UI, victoire…) | Kenney / Game Jam Audio Kit | CC0 |
| Musique | menu_crown_from_ash, battle_zero_flinch, boss_heavy_crown | dossier MUSIC de l'utilisateur (Dropbox) | propriété BGS |

Fichiers de licence : `assets/licenses/`.

## 2. Packs Dropbox repérés mais non intégrés

Ajoutés par l'utilisateur le 19–21/12/2026 et **absents de la bibliothèque GitHub** (donc inaccessibles à la compilation) : Human Melee Animations FREE, animated characters 1, 3DAlienMonsterCharacter (.unitypackage), rigmatik sword slash VFX, chibihats, kenney skyboxes-space, Spaceship Pack (jan. 2018), kenney space-kit, space-station-kit, Fantasy Haven Alien Environment, Fish Pack Animated, kenney sci-fi-sounds. Voir `ASSETS_MANQUANTS.md` pour la procédure d'import.

## 3. Besoins pour le jeu complet

| Besoin | Quantité | Piste |
|---|---|---|
| Modèles personnages uniques | 45 (× 4 formes) | génération Meshy + retopo, ou kits modulaires (Modular Character Outfits déjà dans la bibliothèque) |
| Armes uniques | 135 | génération Meshy, kits d'armes |
| Animations dédiées | ~20 par personnage | Mixamo, UAL, mocap |
| Tenues K-pop | 45+ | kit modulaire + textures vives |
| Environnements | 6 | Mini Japan, Sinto Shrine Essentials, Fantasy Haven, kits Kenney Space |
| Musique | 10+ pistes | packs japonais + K-pop original |
| Voix / doublage | selon scénario | à produire |
