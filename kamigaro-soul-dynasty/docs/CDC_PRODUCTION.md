# KAMIGARØ: SOUL DYNASTY — Cahier des charges de production

*Blizzard Game Studio — version 0.1*

## 1. Objet

Produire KAMIGARØ: SOUL DYNASTY pour Android (APK), compilé sur GitHub Actions. Ce cahier distingue **ce qui est livré** (tranche verticale jouable) de **ce qui reste à produire** (jeu complet).

## 2. Livrable actuel — Jalon M0 « Tranche verticale »

| Exigence | Critère d'acceptation | État |
|---|---|---|
| APK Android arm64 compilé par GitHub Actions | artefact + release + branche `kamigaro-builds` | workflow écrit ; **en attente de push** |
| 45 personnages sélectionnables | menu roster, fiche, couleur/stats propres | codé |
| 3 armes jouables (katana, arme à feu, ōkatana) | attaque, technique S, éveil E, ultime U | codé |
| Triple Soul Link, 4 niveaux d'éveil | enchaînement S des 3 armes < 10 s | codé |
| Ennemis démons, monstres, extraterrestres | 21 types, 3 royaumes | codé |
| Boss démon, monstre, alien + dragon final | 4 boss, patterns, barre de vie | codé |
| Univers K-pop | sol LED, projecteurs, néons, confettis, tenue de scène | codé |
| Contrôles tactiles | joystick + boutons multi-touch | codé |
| Sauvegarde record / personnage / arme / qualité | `user://kamigaro_save.cfg` | codé |
| Tests automatiques | smoke test + captures en CI | écrit |
| GDD, TDD, cahiers des charges | dossier `docs/` | livré |

**Non vérifié sur appareil** : aucun test sur téléphone n'a été possible depuis l'environnement de développement (pas de Godot local) ; la validation passe par la CI (smoke test + captures) puis par un test manuel sur un appareil Android.

## 3. Feuille de route du jeu complet

| Jalon | Contenu | Durée indicative (équipe de 6) |
|---|---|---|
| **M1 Polish slice** | réglage des armes/tenues d'après captures, équilibrage, audio K-pop, tutoriel, écran de chargement | 3–4 semaines |
| **M2 Kits uniques** | 45 personnages × 3 armes : animations dédiées, VFX par élément, techniques S/E/U propres (135 armes) | 4–6 mois |
| **M3 Éveils complets** | 4 formes visuelles par personnage (Scellé/Éveil/Ascension/Transcendance), modèles/skins, aura, musique | 3 mois |
| **M4 Monde ouvert** | 6 environnements (Sakura, Dynastie impériale, Forêt des murmures, Montagnes de cendres, Coliseum K-POP, Royaume céleste), PNJ, quêtes, histoire des 9 Dynasties | 6–9 mois |
| **M5 Multijoueur** | coop 2–4 joueurs / arène PvP, serveur, matchmaking | 4–6 mois |
| **M6 Live** | boutique de tenues K-pop, saisons, événements | continu |

## 4. Organisation

Rôles : directeur de jeu, programmeurs gameplay (2), technical artist/VFX, artiste personnages & animation (2), artiste environnements, sound designer/compositeur, QA.

## 5. Qualité et livraison

- Chaque push sur `kamigaro-soul-dynasty` : smoke test + captures + APK.
- Définition de « terminé » : smoke test vert, aucune erreur de script dans le log d'export, APK < 100 Mo, 30 FPS sur appareil de référence, captures relues.
- Versions : `0.1.<n° de build>` (release GitHub *pre-release*).
- APK de debug signé avec clé temporaire : pour la publication Play Store, prévoir une clé de signature de production (secrets GitHub) et un AAB.

## 6. Risques

Voir TDD §8. Risque majeur : volume d'assets uniques (135 armes, 45 personnages × 4 formes) → recours à la génération assistée (Meshy, concept art) + packs achetés (liste dans `ASSETS_MANQUANTS.md`).
