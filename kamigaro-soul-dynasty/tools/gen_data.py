#!/usr/bin/env python3
"""KAMIGARØ: SOUL DYNASTY - source unique des données du roster.

Génère :
  - scripts/roster_data.gd          (lu par le jeu)
  - docs/CDC_PERSONNAGES.md         (cahier des charges : 45 personnages / 135 armes)

Lancer :  python3 tools/gen_data.py   (depuis kamigaro-soul-dynasty/)
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Archétypes : (PV, attaque, vitesse)
ARCH = {
    "balanced": (1.00, 1.00, 1.00, "Équilibré"),
    "tank": (1.35, 0.90, 0.85, "Tank"),
    "striker": (0.90, 1.20, 1.05, "Striker"),
    "speed": (0.85, 0.95, 1.25, "Vitesse"),
    "gunner": (0.95, 1.10, 1.00, "Tireur"),
    "mystic": (0.90, 1.15, 1.00, "Mystique"),
}

# (nom, groupe, titre, élément, couleur, genre, archétype, katana, arme à feu, ōkatana, lore)
CHARS = [
    # ---- 15 invités BGS -------------------------------------------------
    ("Crimson", "BGS", "Vanguard Écarlate", "Crimson", "#C8102E", "m", "striker",
     "Scarlet Fang", "Crimson Repeater", "Blood Moon Cleaver",
     "Chef de file des invités BGS, il tranche d'abord et réfléchit après."),
    ("Azure", "BGS", "Tempête d'Azur", "Azure", "#2E6BE6", "m", "speed",
     "Tide Whisper", "Azure Reverie", "Abyssal Tsunami Edge",
     "Maître des marées, il frappe comme une vague qui ne recule jamais."),
    ("Obsidian", "BGS", "Gardien d'Obsidienne", "Obsidian", "#3A3A4C", "m", "tank",
     "Black Glass Vow", "Obsidian Hammerfall", "Mountain Shard Colossus",
     "Un mur vivant forgé dans le verre volcanique."),
    ("Aurora", "BGS", "Danseuse d'Aurore", "Aurora", "#F28CB8", "f", "mystic",
     "Dawn Ribbon", "Aurora Chorus", "Polar Dream Halberd",
     "Sa chorégraphie d'armes ouvre des rideaux de lumière."),
    ("Emerald", "BGS", "Chasseuse d'Émeraude", "Emerald", "#1FAA7A", "f", "gunner",
     "Jade Thorn", "Emerald Sniper Verse", "Verdant Wyrm Glaive",
     "Pisteuse de la Forêt des Murmures, jamais une cible manquée."),
    ("Solaris", "BGS", "Souverain Solaire", "Solaris", "#FFB52E", "m", "striker",
     "Noon Sovereign", "Solaris Flare Pistol", "Zenith Sunbreaker",
     "Porte le soleil dans son bras droit."),
    ("Dominic-D", "BGS", "Arc de Chrome", "Chrome", "#B8C4D6", "m", "balanced",
     "Chrome Arc", "Chrome Form", "Mirror Meridian",
     "Avatar du studio : un duelliste polyvalent à la lame miroir."),
    ("X-Dragon Vantis", "BGS", "Dragon Vantis", "Dragon", "#7B2CBF", "m", "striker",
     "Dragon Fang Lunge", "Vantis Cannon", "Wyrm Sovereign Blade",
     "Moitié homme, moitié dragon, lié au Kami no Ryū."),
    ("Xerøn Vantis", "BGS", "Ombre du Vide", "Void", "#4B2A8A", "m", "mystic",
     "Void Seam", "Nullpoint Revolver", "Event Horizon Cleaver",
     "Frère sombre de X-Dragon Vantis, fendeur de réalité."),
    ("Xeron the Abyssal King", "BGS", "Roi des Abysses", "Abyss", "#1B1B5E", "m", "tank",
     "Drowned Crown", "Abyss Maw Cannon", "Kraken Throne Breaker",
     "Règne sur les profondeurs de Yominokai."),
    ("Rakthar", "BGS", "Bête Sanguinaire", "Blood", "#8B1A1A", "m", "striker",
     "Rending Claw", "Bloodhound Carbine", "Hunger Moon Axe",
     "Plus il saigne, plus il est dangereux."),
    ("Nyxara", "BGS", "Reine de la Nuit", "Night", "#5B2A86", "f", "speed",
     "Midnight Thread", "Nyxara Shadowfang", "Starless Scythe",
     "Disparaît dans l'ombre pour frapper dans le dos."),
    ("Grom", "BGS", "Briseur de Montagne", "Stone", "#7A6A4F", "m", "tank",
     "Gravel Edge", "Grom Boulder Gun", "Landslide Maul",
     "Un colosse qui porte la pierre comme une armure."),
    ("Varken", "BGS", "Prince du Venin", "Venom", "#6B8E23", "m", "speed",
     "Viper Kiss", "Varken Spitter", "Toxic Bloom Naginata",
     "Ses lames suintent un poison qui ronge l'âme."),
    ("Krogath", "BGS", "Seigneur de Guerre", "Warlord", "#A0522D", "m", "tank",
     "Iron Verdict", "Krogath Siege Rifle", "Warbanner Executioner",
     "Général sans armée ; il en devient une à lui seul."),
    # ---- 15 samouraïs japonais ------------------------------------------
    ("Kagetsu Ren", "SAMURAI", "Samouraï d'Âme", "Moon", "#3C4EE0", "m", "balanced",
     "Tsukikage", "Kurohane", "Amatsuryū",
     "Protagoniste. 19 ans, l'Âme du Samouraï. Trois armes, un seul esprit."),
    ("Hinata Kaze", "SAMURAI", "Lame du Vent Levant", "Wind", "#7FD6C2", "m", "speed",
     "Morning Gale", "Kaze Hayabusa", "Tailwind Kokutō",
     "Ami d'enfance de Ren, rapide comme une brise de printemps."),
    ("Akari Tsukino", "SAMURAI", "Prêtresse de Lune", "Lunar", "#E8E4FF", "f", "mystic",
     "Crescent Prayer", "Tsukino Arrow-Gun", "Full Moon Shrine Blade",
     "Gardienne du sanctuaire du Quartier des Sakura."),
    ("Ryōma Kurosaki", "SAMURAI", "Lame Noire", "Shadow", "#22222E", "m", "striker",
     "Kurosaki Seppuku-Giri", "Yami Matchlock", "Night Lord's Nodachi",
     "Ronin qui ne dévoile jamais son visage."),
    ("Shizuka Mizune", "SAMURAI", "Fée des Eaux Calmes", "Water", "#4FA3E0", "f", "mystic",
     "Still Water Edge", "Mizune Reflection", "Tidal Moon Naginata",
     "Son calme est un lac : profond, et personne n'en voit le fond."),
    ("Haruto Kenzan", "SAMURAI", "Montagne Résolue", "Mountain", "#8C7B5A", "m", "tank",
     "Kenzan Pinnacle", "Rock Dragon Tanegashima", "Peak Breaker Zanbatō",
     "Maître d'armes de l'Empire, inébranlable."),
    ("Yume Shirayuki", "SAMURAI", "Neige du Rêve", "Snow", "#DDEBFF", "f", "speed",
     "Shirayuki Petal", "Frost Dream Pistol", "White Dream Glaive",
     "Danse sur la neige sans laisser une empreinte."),
    ("Takenori Raizen", "SAMURAI", "Éclair de Bambou", "Thunder", "#F2D21E", "m", "striker",
     "Raizen Flash", "Thunder Bamboo Rifle", "Bamboo Thunder Tachi",
     "Sa foudre suit la ligne du bambou, droite et sans pitié."),
    ("Ayame Kirisame", "SAMURAI", "Pluie de Brume", "Mist", "#9BB4C9", "f", "speed",
     "Kirisame Veil", "Mist Needle Revolver", "Fog Reaper Naginata",
     "Assassine des brumes de la Forêt des Murmures."),
    ("Sora Amatsuki", "SAMURAI", "Fils du Ciel", "Sky", "#6EC8FF", "m", "balanced",
     "Amatsuki Skyline", "Cloudpiercer", "Heaven's Gate Ōdachi",
     "Descendant d'une lignée céleste, lié au Tenkai."),
    ("Renjiro Akuma", "SAMURAI", "Démon Pénitent", "Demon", "#B3122B", "m", "striker",
     "Akuma Penitent", "Oni Smoke Pistol", "Oni Slayer Kanabō",
     "Ancien Kurayami racheté ; son bras garde la marque des oni."),
    ("Mika Hoshino", "SAMURAI", "Idole des Étoiles", "Star", "#FF9EC7", "f", "gunner",
     "Hoshino Sparkle", "Star Idol Duet", "Constellation Fan-Blade",
     "Idole du Coliseum K-POP ; sa chorégraphie est une arme."),
    ("Daigo Arashi", "SAMURAI", "Tempête Vivante", "Storm", "#3B6D8F", "m", "tank",
     "Arashi Squall", "Typhoon Blunderbuss", "Hurricane Kanabō",
     "Capitaine de la flotte impériale, ancien pirate repenti."),
    ("Kureha Momiji", "SAMURAI", "Érable Rouge", "Maple", "#D2491E", "f", "balanced",
     "Momiji Falling Leaf", "Autumn Flintlock", "Crimson Maple Nagamaki",
     "Gardienne des érables sacrés de l'Empire."),
    ("Seiji Kaminari", "SAMURAI", "Foudre Sacrée", "Lightning", "#FFE066", "m", "speed",
     "Kaminari Fang", "Sacred Bolt Pistol", "Heavenly Thunder Tachi",
     "Prêtre guerrier qui canalise la colère du ciel."),
    # ---- 15 guerriers des autres dimensions -----------------------------
    ("Velkarion", "DIMENSION", "Dragon du Vide", "Voiddragon", "#5A2DA8", "m", "tank",
     "Velkar Claw", "Voidscale Cannon", "Rift Dragon Zanbatō",
     "Dragon ancien d'une dimension effondrée."),
    ("Zeraph", "DIMENSION", "Séraphin Déchu", "Holy", "#F5E6A3", "m", "mystic",
     "Fallen Halo", "Zeraph Judgment", "Sixwing Verdict",
     "Un ange qui a juré de ne plus pardonner."),
    ("Elysara", "DIMENSION", "Reine des Esprits", "Spirit", "#B48CFF", "f", "mystic",
     "Spirit Thread", "Elysara Wisp Gun", "Spirit Court Glaive",
     "Souveraine d'une cour d'esprits oubliés."),
    ("Drakonis", "DIMENSION", "Flamme de Dragon", "Dragonfire", "#E8590C", "m", "striker",
     "Drakon Ember", "Dragonfire Mortar", "Pyre Wyrm Cleaver",
     "Dernier héritier d'une forge de dragon."),
    ("Vyrell", "DIMENSION", "Maître des Miroirs", "Mirror", "#9AD1D4", "m", "speed",
     "Vyrell Reflection", "Mirror Shard Pistol", "Hall of Mirrors Blade",
     "Chaque reflet est une lame supplémentaire."),
    ("Asterion", "DIMENSION", "Minotaure Stellaire", "Cosmos", "#2F2F7A", "m", "tank",
     "Asterion Horn", "Starforge Cannon", "Labyrinth Star Axe",
     "Gardien d'un labyrinthe fait d'étoiles."),
    ("Kaelith", "DIMENSION", "Reine du Givre", "Frost", "#A5E3FF", "f", "mystic",
     "Kaelith Rime", "Glacier Pistol", "Permafrost Halberd",
     "Fige le temps avant de figer l'ennemi."),
    ("Morvex", "DIMENSION", "Seigneur de la Ruine", "Decay", "#556B2F", "m", "striker",
     "Morvex Rot", "Plague Carbine", "Ruin Harvester",
     "Tout ce qu'il touche se fane."),
    ("Lunaria", "DIMENSION", "Chasseuse Lunaire", "Lunar", "#C9C2FF", "f", "gunner",
     "Lunaria Crescent", "Moondust Rifle", "Eclipse Huntress Glaive",
     "Sa lumière guide les âmes perdues."),
    ("Thaeron", "DIMENSION", "Titan des Racines", "Titan", "#6E5A3C", "m", "tank",
     "Thaeron Root", "Titan Siege Gun", "World-Root Maul",
     "Porte un monde sur ses épaules."),
    ("Sylvea", "DIMENSION", "Gardienne Sylvestre", "Forest", "#2F8F4E", "f", "balanced",
     "Sylvea Briar", "Thornshot Revolver", "Elder Bough Naginata",
     "Esprit d'une forêt-monde en guerre."),
    ("Oryndra", "DIMENSION", "Ancienne des Marées", "Tide", "#1F6F8B", "f", "tank",
     "Oryndra Undertow", "Tidal Bore Cannon", "Leviathan Trident-Blade",
     "Voix d'un océan plus vieux que la lune."),
    ("Nexar", "DIMENSION", "Seigneur du Temps", "Chrono", "#00A6A6", "m", "speed",
     "Nexar Second-Hand", "Chrono Pistol", "Hour Reaper Scythe",
     "Il frappe déjà avant que vous n'ayez bougé."),
    ("Calystria", "DIMENSION", "Reine de Cristal", "Crystal", "#E67FD9", "f", "mystic",
     "Calystria Prism", "Crystal Beam Rifle", "Facet Sovereign Glaive",
     "Brise la lumière en mille tranchants."),
    ("Vørath", "DIMENSION", "Chaos Primordial", "Chaos", "#7A0F3D", "m", "striker",
     "Vørath Entropy", "Chaos Maw Cannon", "End-of-All Greatblade",
     "Dernier guerrier des dimensions : il veut défaire l'ordre lui-même."),
]

TEMPLATES = {
    "katana": ("{e} Phantom Step", "{e} Crescent Form", "Thousand {e} Falls"),
    "firearm": ("{e} Volley", "{e} Wing Mode", "{e} Eclipse Barrage"),
    "okatana": ("{e} Severance", "Celestial {e}", "Absolute {e} Dominion"),
}
REN_OVERRIDE = {
    "katana": ("Moon Phantom", "Crescent Form", "Thousand Moonfall"),
    "firearm": ("Phantom Volley", "Black Wing Mode", "Eclipse Barrage"),
    "okatana": ("Dragon Severance", "Celestial Dragon", "Absolute Moon Dominion"),
}


def build():
    assert len(CHARS) == 45, len(CHARS)
    out = []
    for i, c in enumerate(CHARS, 1):
        (name, grp, title, elem, color, g, arch, kat, gun, oka, lore) = c
        hp, atk, spd, arch_fr = ARCH[arch]
        weapons = []
        for key, wname in (("katana", kat), ("firearm", gun), ("okatana", oka)):
            if name == "Kagetsu Ren":
                s, e, u = REN_OVERRIDE[key]
            else:
                t = TEMPLATES[key]
                s, e, u = (x.format(e=elem) for x in t)
            weapons.append({"type": key, "name": wname, "s": s, "e": e, "u": u})
        out.append({
            "id": i, "name": name, "group": grp, "title": title, "element": elem,
            "color": color, "gender": g, "archetype": arch, "arch_fr": arch_fr,
            "hp": hp, "atk": atk, "spd": spd, "lore": lore, "weapons": weapons,
        })
    return out


def write_gd(chars):
    path = os.path.join(ROOT, "scripts", "roster_data.gd")
    body = json.dumps(chars, ensure_ascii=False, indent="\t")
    with open(path, "w", encoding="utf-8") as f:
        f.write("# GÉNÉRÉ par tools/gen_data.py - ne pas éditer à la main.\n")
        f.write("extends RefCounted\n\n")
        f.write("const CHARACTERS: Array = " + body + "\n")
    print("écrit", path)


GROUP_FR = {"BGS": "Invités Blizzard Game Studio", "SAMURAI": "Samouraïs japonais",
            "DIMENSION": "Guerriers des autres dimensions"}


def write_md(chars):
    path = os.path.join(ROOT, "docs", "CDC_PERSONNAGES.md")
    L = []
    L.append("# KAMIGARØ: SOUL DYNASTY — Cahier des charges : personnages et armes\n")
    L.append("*Blizzard Game Studio — document généré par `tools/gen_data.py` (source unique de vérité du roster).*\n")
    L.append("## 1. Règles communes\n")
    L.append("- 45 personnages jouables, **3 armes chacun** : Katana (vitesse), Armes à feu (portée), Ōkatana (puissance) = **135 kits d'armes**.")
    L.append("- Chaque arme possède 3 techniques : **S** (spéciale), **E** (éveil), **U** (ultime).")
    L.append("- 4 niveaux de transformation par personnage : **Scellé, Éveil, Ascension, Transcendance**.")
    L.append("- Mécanique **TRIPLE SOUL LINK** : enchaîner les techniques S des trois armes dans une fenêtre de 10 s déclenche une explosion d'âme.")
    L.append("- Statuts : le noyau jouable du vertical slice applique le mouvement de base + les multiplicateurs PV/ATK/VIT de l'archétype ; les noms de techniques sont des **noms de travail** à valider par la direction artistique.\n")
    L.append("## 2. Archétypes\n")
    L.append("| Archétype | PV | ATK | VIT |")
    L.append("|---|---|---|---|")
    for k, v in ARCH.items():
        L.append(f"| {v[3]} | ×{v[0]:.2f} | ×{v[1]:.2f} | ×{v[2]:.2f} |")
    L.append("")
    n = 3
    for grp in ("BGS", "SAMURAI", "DIMENSION"):
        L.append(f"## {n}. {GROUP_FR[grp]}\n")
        n += 1
        for c in chars:
            if c["group"] != grp:
                continue
            L.append(f"### {c['id']:02d} — {c['name']} · {c['title']}\n")
            L.append(f"*Élément : {c['element']} · Couleur : `{c['color']}` · Archétype : {c['arch_fr']} (PV ×{c['hp']:.2f} / ATK ×{c['atk']:.2f} / VIT ×{c['spd']:.2f})*\n")
            L.append(c["lore"] + "\n")
            L.append("| Arme | Nom | S | E | U |")
            L.append("|---|---|---|---|---|")
            lab = {"katana": "Katana", "firearm": "Arme à feu", "okatana": "Ōkatana"}
            for w in c["weapons"]:
                L.append(f"| {lab[w['type']]} | **{w['name']}** | {w['s']} | {w['e']} | {w['u']} |")
            L.append("")
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")
    print("écrit", path)


if __name__ == "__main__":
    os.makedirs(os.path.join(ROOT, "docs"), exist_ok=True)
    data = build()
    write_gd(data)
    write_md(data)
