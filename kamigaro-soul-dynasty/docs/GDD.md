# KAMIGARØ: SOUL DYNASTY — Game Design Document (GDD)

*Blizzard Game Studio — version 0.1 (vertical slice) — décembre 2026*

> **ONE SOUL. THREE WEAPONS. INFINITE AWAKENINGS.**

## 1. Vision

Action RPG / arena fighter d'inspiration japonaise (ère Edo fantastique) rejouée dans un **univers pop et K-pop** : couleurs vives, néons, projecteurs, confettis, tenues de scène. Le joueur incarne une « idole-guerrière » qui porte **une âme, trois armes et des éveils infinis** et affronte les **Kurayami** : démons, monstres et extraterrestres, jusqu'aux boss.

Piliers :
1. **Combat fluide et lisible** — 3 armes très différentes, esquive avec images d'invulnérabilité, techniques à temps de recharge.
2. **Triple Soul Link** — enchaîner les techniques des 3 armes en moins de 10 s déclenche une explosion d'âme.
3. **Éveils** — Scellé → Éveil → Ascension → Transcendance : stats, aura et armes améliorées.
4. **Univers K-pop** — palette saturée, scène LED qui bat au rythme, ennemis aux couleurs fluo, hôtes de la scène : tenue de scène (casque, col/ceinture/bracelets néon, épingle étoile, lightstick).
5. **Mobile d'abord** — APK Android, contrôles tactiles multi-touch, option « Économie » pour les téléphones modestes.

## 2. Boucle de jeu (vertical slice)

Menu → choix du personnage (45) et de l'arme de départ → arène de 12 vagues (démons → monstres → aliens → finale) → score, rang S/A/B/C, record sauvegardé.

- Entre deux vagues : 3,5 s de répit, soin de 25 % des PV.
- Les boss laissent toujours une orbe de soin ; les autres ennemis 14 % du temps.
- Bonus de fin de vague : vague × 100 ; bonus de victoire : 2000.

## 3. Personnages

45 guerriers : 15 invités BGS, 15 samouraïs, 15 guerriers d'autres dimensions (voir `CDC_PERSONNAGES.md`, généré par `tools/gen_data.py`).
**Protagoniste : KAGETSU REN** (id 16), 19 ans, armes : katana *Tsukikage*, arme à feu *Kurohane*, ōkatana *Amatsuryū*.

Chaque personnage possède : couleur-signature (cheveux, aura, accessoires), élément, archétype (stats PV / ATQ / VIT), 3 armes nommées, chacune avec une technique **S**pécial, un **E**veil et un **U**ltime.

Dans la tranche verticale, les 45 personnages partagent le même jeu de mouvements (3 armes) mais ont leurs propres couleurs, stats, noms de techniques et lore. Les kits uniques par personnage sont planifiés (voir `CDC_PRODUCTION.md`).

## 4. Armes et techniques (kit de Ren, utilisé comme base)

| Arme | Attaque | S (Spécial, 5 s) | E (Éveil) | U (Ultime, âme 100) |
|---|---|---|---|---|
| **Tsukikage** (katana) | combo 3 coups en arc | Moon Phantom — dash tranchant | Crescent Form | Thousand Moonfall — pluie de lames |
| **Kurohane** (arme à feu) | tir auto-visé, chargeur 12 | Phantom Volley — éventail de balles | Black Wing Mode — munitions infinies | Eclipse Barrage — pluie d'éclipse |
| **Amatsuryū** (ōkatana) | frappes lourdes alternées | Dragon Severance — onde de choc en ligne | Celestial Dragon | Absolute Moon Dominion — anneau de domination |

Contrôles tactiles : joystick flottant (gauche), boutons attaque / technique / esquive / éveil / ultime / 3 armes / pause (droite). Clavier : ZQSD/WASD, J, K, L, I, Espace, 1-2-3, Échap.

## 5. Systèmes

- **Âme** : +1,4/s passif, +6 par ennemi vaincu (+45 boss). 40 pour s'éveiller, 100 pour l'ultime.
- **Éveil** (E) : niveau +1 (max 3), dure 26 s, bonus de vitesse/dégâts et aura.
- **Triple Soul Link** : les trois techniques S lancées dans une fenêtre de 10 s → méga-explosion.
- **Esquive** : roulade avec invulnérabilité.
- **Dégâts critiques** et chiffres flottants.

## 6. Ennemis — les Kurayami (démons, monstres, extraterrestres)

| Id | Nom | Royaume | IA | Visuel | PV | Vitesse | Dégâts | Score | Boss |
|---|---|---|---|---|---|---|---|---|---|
| shade | Shade Kurayami | DÉMON | melee | mannequin | 45 | 3.4 | 9 | 100 |  |
| imp | Imp cornu | DÉMON | charger | creature | 30 | 3.8 | 8 | 90 |  |
| demon_girl | Succube Kurayami | DÉMON | ranged | creature | 55 | 2.6 | 9 | 160 |  |
| red_demon | Démon ailé | DÉMON | melee | creature | 160 | 2.7 | 18 | 300 |  |
| oni | Oni Brute | DÉMON | melee | mannequin | 190 | 2.5 | 22 | 350 |  |
| demon_lord | SEIGNEUR DÉMON AKUMA | DÉMON | boss | creature | 1300 | 2.6 | 30 | 3000 | oui |
| skeleton | Squelette guerrier | MONSTRE | melee | creature | 60 | 3.1 | 11 | 130 |  |
| skel_mage | Squelette mage | MONSTRE | ranged | creature | 42 | 2.4 | 9 | 160 |  |
| eyeball | Œil marcheur | MONSTRE | charger | creature | 28 | 4.2 | 8 | 100 |  |
| ratman | Homme-rat | MONSTRE | melee | creature | 26 | 4.4 | 6 | 80 |  |
| fire_elem | Élémentaire de feu | MONSTRE | ranged | creature | 55 | 2.4 | 10 | 170 |  |
| vampire | Vampire gothique | MONSTRE | charger | creature | 80 | 3.4 | 14 | 220 |  |
| golem | Golem de pierre | MONSTRE | melee | creature | 520 | 2.0 | 26 | 700 |  |
| lich | Liche sorcier | MONSTRE | boss | creature | 650 | 2.3 | 16 | 1200 | oui |
| dragon | DRAGON ROUGE | MONSTRE | boss | creature | 1700 | 2.3 | 34 | 4000 | oui |
| grey | Alien gris | ALIEN | melee | mannequin | 42 | 3.6 | 9 | 110 |  |
| drone | Drone alien | ALIEN | ranged | creature | 26 | 3.4 | 7 | 120 |  |
| racer | Moto-vaisseau | ALIEN | charger | creature | 60 | 3.8 | 13 | 200 |  |
| pod | Capsule invasive | ALIEN | ranged | creature | 95 | 2.6 | 10 | 230 |  |
| mech | Méca extraterrestre | ALIEN | melee | creature | 300 | 2.5 | 24 | 600 |  |
| mothership | VAISSEAU-MÈRE ZORGON | ALIEN | boss | creature | 1500 | 2.2 | 28 | 5000 | oui |

Comportements : *melee* (poursuite + coup), *ranged* (garde la distance, tire en éventail), *charger* (charge en ligne droite), *boss* (patterns `slam`, `ring`, `fan`, `summon`, `strike`). Les ennemis « armored » résistent aux étourdissements et au recul.

### Boss
| Boss | Royaume | Patterns |
|---|---|---|
| Seigneur Démon Akuma | Démon | écrasement, anneau de projectiles, renforts (imps, shades) |
| Liche sorcier | Monstre | anneau, renforts (squelettes), éventail |
| Vaisseau-mère Zorgon | Alien | frappes orbitales ciblées, anneau, renforts (aliens, drones), éventail |
| Dragon rouge (finale) | Monstre | éventail, écrasement, anneau, renforts (imps, élémentaires) |

## 7. Vagues

| # | Royaume | Titre | Composition |
|---|---|---|---|
| 1 | Démon | Royaume des démons | shade×5, imp×3 |
| 2 | Démon | Royaume des démons | shade×5, imp×4, succube×2 |
| 3 | Démon | Royaume des démons | oni×2, imp×4, succube×3, démon ailé×1 |
| 4 | Démon | **Boss démon** | Seigneur Démon + imp×4 |
| 5 | Monstre | Nuit des monstres | squelette×5, homme-rat×6, œil×3 |
| 6 | Monstre | Nuit des monstres | squelette×4, mage×3, feu×3, vampire×2 |
| 7 | Monstre | Nuit des monstres | golem×1, vampire×3, mage×3, feu×2 |
| 8 | Monstre | **Boss monstre** | Liche + squelette×4 |
| 9 | Alien | Invasion extraterrestre | gris×6, drone×4, moto-vaisseau×2 |
| 10 | Alien | Invasion extraterrestre | gris×5, drone×4, capsule×3, méca×1 |
| 11 | Alien | **Boss extraterrestre** | Vaisseau-mère + gris×4 + drone×2 |
| 12 | K-pop | **Finale — Concert du chaos** | Dragon rouge + démon ailé×2 + méca×2 + golem |

PV et dégâts des ennemis augmentent de 4 % / 3 % par vague.

## 8. Direction artistique « K-pop »

- Palette vive : rose bonbon `#FF38A4`, cyan `#1AE6FF`, violet `#A852FF`, jaune `#FFE640`, lime `#8CFF40`, orange `#FF8C26`.
- **Royaumes** : Démon (rouge/rose/orange), Monstre (violet/cyan/jaune), Alien (lime/cyan/rose), K-pop (rose/cyan/violet). La palette de la scène change en fondu à chaque vague.
- Sol LED à tuiles pulsant au tempo (≈126 BPM), projecteurs balayant l'arène, pylônes néon, écrans d'égaliseur, confettis, étincelles, arbres fluo.
- Héros : cheveux à la couleur-signature, casque audio, épingle étoile, lightstick, col/ceinture/bracelets néon.
- Effets : arcs de lames, anneaux d'onde de choc, éclats, confettis, **Binbun VFX** (projectiles magiques) teintés aux couleurs du personnage ou de l'ennemi.

## 9. Audio

3 morceaux (menu / combat / boss) + 22 effets sonores (Kenney, Game Jam Audio Kit). Voir `ASSETS_MANQUANTS.md` pour les packs japonais / K-pop recommandés.

## 10. Hors périmètre de la tranche verticale (vision complète)

Monde ouvert (Quartier des Sakura, Dynastie impériale, Forêt des murmures, Montagnes de cendres, Coliseum K-POP, Royaume céleste), multijoueur, 135 armes uniques, 9 dynasties, transformations complètes par personnage, histoire. Plan dans `CDC_PRODUCTION.md`.
