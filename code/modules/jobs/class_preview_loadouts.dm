// Read-only summaries of BD outfit prompts. No outfit is created or equipped here.
// Keep these labels in sync with pre_equip and choose_loadout when changing a kit.
/datum/class_preview/proc/loadout_options(outfit_type)
	switch(outfit_type)
		if(/datum/outfit/job/adventurer/amazon)
			return list(
				"Armor" = list("Leather Kini", "Hide Armor Kini", "Studded Leather Kini", "Half Plate Kini", "Plate Kini"),
				"Leather Kini weapons" = list("Steel Knuckles", "Axe", "Sword", "Whip", "Urumi", "Spear", "MY BARE HANDS!!!"),
				"Hide Armor Kini weapons" = list("Steel Knuckles", "Axe", "Sword", "Whip", "Urumi", "Spear", "MY BARE HANDS!!!"),
				"Studded Leather Kini weapons" = list("Katar", "Rapier", "Whip", "Urumi", "Billhook", "MY BARE HANDS!!!"),
				"Half Plate Kini weapons" = list("Great Sword", "Lucerne", "Battle Axe", "MY BARE HANDS!!!"),
				"Plate Kini weapons" = list("Sword and Tower Shield", "Mace and Tower Shield", "TWO TOWER SHIELDS!!!"),
			)
		if(/datum/outfit/job/heartfelt/knight)
			return list(
				"Weapon" = list("Dec Sword + Shield", "Zweihander", "Greatsword", "Great Mace", "Battle Axe", "Greataxe", "Estoc", "Eaglebeak", "Partizan", "Glaive"),
				"Helmet" = list("Pigface Bascinet", "Guard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Volf Plate Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Etruscan Bascinet", "Slitted Kettle"),
			)
		if(/datum/outfit/job/heartfelt/lord/chief)
			return list(
				"Weapon" = list("Double-head Greataxe", "Great Mace", "Battle Axe + Shield", "Warhammer + Shield"),
			)
		if(/datum/outfit/job/roguetown/adventurer/aavnik)
			return list(
				"Background" = list("Saiga Archer", "Footman", "Axeman", "Pikeman"),
			)
		if(/datum/outfit/job/roguetown/adventurer/barbarian)
			return list(
				"Weapon" = list("Bronze Pata", "Bronze Sword", "Bronze Axe", "Bronze Mace", "Bronze Spear", "Discipline - Whiphunter", "Discipline - Urumi", "Discipline - Unarmed"),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bard, /datum/outfit/job/roguetown/adventurer/cantor, /datum/outfit/job/roguetown/adventurer/harlequin, /datum/outfit/job/roguetown/adventurer/spellsinger, /datum/outfit/job/roguetown/kj_follower/jongleur, /datum/outfit/job/roguetown/mercenary/vaquero, /datum/outfit/job/roguetown/nightmaiden/concubine, /datum/outfit/job/roguetown/nightmaiden/courtesan)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Banjo", "Drum", "Flute", "Guitar", "Harmonica", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bluthund)
			return list(
				"Background" = list("Zweihander", "Hellebardier (Halberd)", "Armbrustschütze (Crossbow + Kriegsmesser)", "Lucerne"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bronzeclad)
			return list(
				"Weapon" = list("Spatha & +1 Unarmed", "Trident & +1 Unarmed", "Greataxe & +1 Unarmed", "Dolabra & +1 Unarmed", "Winged Spear + Greatshield", "Apophis + Greatshield", "Gladius + Shield", "Kopis + Shield", "Makhaira + Shield", "Khopesh + Shield", "Axe + Shield", "Warclub + Shield", "Flail + Shield", "Spear + Shield", "Arbelos + Gladius", "Nothing - Skilled Pugilist, +I STR/WIL & -1 INT"),
				"Sidearm" = list("A Javelin's Bag", "A Sling With Bronze Pellets", "A Bow With Bronze Arrows", "Another Gladius & Skills In Dual-Wielding", "Another Makhaira & Skills In Dual-Wielding", "Another Khopesh & Skills In Dual-Wielding", "Another Axe & Skills In Dual-Wielding"),
				"Discipline" = list("Thespian - Dodge Expert, -I CON/STR & +III SPD", "Gladiator - Skin-Armored & Immunity To Pain", "Shieldbearer - Well-Armored & Maille Training", "Bulwark - Fully-Armored & Plate Training"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bwanderer)
			return list(
				"Weapon" = list("Recurve Bow", "Longbow", "Crossbow", "Sling", "Billhook", "Boar Spear", "Handaxe and Shield", "Shortsword and Shield", "Cudgel and Shield", "Whip and Shield"),
				"Armor" = list("Hide Armor (+2 SPD)", "Gambeson (+2 SPD)", "Studded Armor (+2 SPD)", "Chainmail (+2 STR)", "Hauberk (+2 STR)", "Cuirass (+2 STR)"),
			)
		if(/datum/outfit/job/roguetown/adventurer/cleric)
			return list(
				"Weapon" = list("Discipline - Unarmed", "Katar", "Knuckledusters", "Quarterstaff"),
				"Monk vow" = list("Vow of Solace | +2SPD, Dodge Expert", "Vow of the Feat | +2STR, Critical Resistance"),
			)
		if(/datum/outfit/job/roguetown/adventurer/dnomad)
			return list(
				"Background" = list("Escape the Cycle | Shield and Spear", "Perpetuate the Cycle | Miraclist"),
			)
		if(/datum/outfit/job/roguetown/adventurer/drow)
			return list(
				"Specialization" = list("Arbalétrière \"Crossbowyer\"", "Escrimeuse \"Swordswoman\"", "Piqueuse \"Whipper\""),
				"Armor" = list("Dodge Expert", "Medium Armor"),
				"Helmets" = list("Full Chain Coif", "Smiling Bascinet", "Visored Sallet", "Kettle", "Elven Barbute", "Winged Elven Barbute"),
				"Swordswoman" = list("Falx", "Sabre", "Greatsabre", "Shotel", "Thrusting Longsword"),
				"Whipper" = list("Whip - 10 STR MIN", "Urumi - 10 STR MIN", "Greatflail - 12 STR Min"),
			)
		if(/datum/outfit/job/roguetown/adventurer/duelist)
			return list(
				"Weapon" = list("Rapier & Parrying Dagger", "Sabre & Buckler", "Messer & Buckler", "Dagger & Parrying Dagger", "Dual Wield Shortswords", "Heavy Dagger & +1 Unarmed", "Dual Wield Urumi"),
			)
		if(/datum/outfit/job/roguetown/adventurer/fencerguy)
			return list(
				"Weapons" = list("Balanced Longsword", "Spear & Punch Dagger", "Sabre"),
			)
		if(/datum/outfit/job/roguetown/adventurer/gronnic)
			return list(
				"Background" = list("Bruiser", "Archer", "Zealot"),
			)
		if(/datum/outfit/job/roguetown/adventurer/hunter)
			return list(
				"Weapon" = list("Longbow", "Recurve Bow"),
				"Sidearm" = list("Machete", "Hatchet"),
			)
		if(/datum/outfit/job/roguetown/adventurer/ironclad)
			return list(
				"Helmet" = list("Sallet", "Visored Sallet", "Snouted Visored Sallet", "Kettle Helmet", "Slitted Kettle Helmet", "Barbute", "Visored Barbute", "Pigface Bascinet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Aventailed Bascinet", "Bucket Helmet", "Bucket Helmet, Sugarloafed", "Sayovard", "Barred Helmet", "Knight's Helmet", "Knight's Greatplumed Armet", "Banded Iron Helmet", "None"),
				"Armor" = list("Breastplate + Hauberk", "Half-Plate + Light Gambeson", "Banded Iron + Light Gambeson"),
				"Legs" = list("Chain Chausses", "Chain Kilt"),
				"Weapon" = list("Executioner's Sword", "Warhammer + Shield", "Flail + Shield", "Greatflail", "Lucerne", "Greataxe", "DEFENSE IS ALL THAT MATTERS", "Banded Sword + Shield"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kazengun)
			return list(
				"Weapon" = list("Naginata", "Quarterstaff", "Hwando", "Nodachi", "Ssangsudo", "Kanabo"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kj_chaplain, /datum/outfit/job/roguetown/adventurer/missionary, /datum/outfit/job/roguetown/ukj_dark_chaplain)
			return list(
				"Path" = list("Path of the Preacher", "Path of the Shepard"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kj_knight)
			return list(
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Volf-Plate Helm", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass", "Full Plate", "Fluted Plate"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Greatsword", "Flamberge", "Zweihander", "Kriegsmesser", "Great Mace", "Partizan", "Glaive", "Mace", "Longsword + Shield", "Greataxe", "Warhammer + Shield", "Battle Axe"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kj_knight_outrider, /datum/outfit/job/roguetown/ukj_dark_itinerant_harbinger)
			return list(
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Volf-Plate Helm", "None"),
				"Armor" = list("Brigandine", "Steel Cuirass", "Fluted Cuirass", "Scalemail"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Longsword + Crossbow", "Billhook + Recurve Bow", "Sabre + Recurve Bow", "Lance + Kite Shield", "Rapier + Longbow", "Estoc + Recurve Bow", "Sabre + Buckler", "Whip + Crossbow", "Urumi + Buckler"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kj_squire, /datum/outfit/job/roguetown/ukj_varlet)
			return list(
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "None"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Arming Sword & Shield", "Mace", "Flail & Shield", "Messer & Buckler", "Battle Axe"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kj_squire_bidower, /datum/outfit/job/roguetown/ukj_varlet_harrier)
			return list(
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "None"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Crossbow", "Bow", "Sling", "Javelins & Dagger"),
			)
		if(/datum/outfit/job/roguetown/adventurer/kj_squire_hobelar, /datum/outfit/job/roguetown/ukj_varlet_stablehand)
			return list(
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "None"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Halberd", "Billhook", "Spear & Javelins", "Lance & Buckler"),
			)
		if(/datum/outfit/job/roguetown/adventurer/knighte)
			return list(
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Knight's Greatplumed Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass"),
				"Weapon" = list("Longsword", "Mace + Shield", "Flail + Shield", "Billhook", "Battle Axe", "Greataxe"),
			)
		if(/datum/outfit/job/roguetown/adventurer/mage)
			return list(
				"Path" = list("Spellslinger", "Arcane Alchemist"),
			)
		if(/datum/outfit/job/roguetown/adventurer/minstrel)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Drum", "Flute", "Guitar", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
			)
		if(/datum/outfit/job/roguetown/adventurer/nostromo)
			return list(
				"Background" = list("Navigator", "Castaway"),
			)
		if(/datum/outfit/job/roguetown/adventurer/paladin)
			return list(
				"Divine or Inhumen path" = list("Knight - Heavy Armor & T1 Miracles", "Warpriest - Light Armor & T2 Miracles"),
				"Psydonite helmet" = list("Barbute", "Sallet", "Armet", "Buckethelm", "Volfskulle Bascinet"),
				"Astratan Knight helmet" = list("Barbute", "Visored Barbute", "Buckethelm"),
				"Divine or Inhumen oath" = list("Cleric - Medicine & Mirth", "Crusader - Silver Weapon"),
				"Crusader weapon" = list("Silver Longsword", "Silver Mace", "Silver Flail", "Silver Greatflail, 13 STR MIN", "Silver Spear", "Silver Axe", "Silver Whip", "Silver Urumi"),
				"Psydonite denomination" = list("ENDURING, AS HE DOES - FAITH", "VEYLED, LIKE HIS MARTYRS - ARMOUR"),
				"Weapon" = list("Longsword", "Mace", "Flail", "Whip", "Urumi", "Spear", "Axe"),
			)
		if(/datum/outfit/job/roguetown/adventurer/ranger)
			return list(
				"Weapon" = list("Recurve Bow", "Crossbow"),
			)
		if(/datum/outfit/job/roguetown/adventurer/refugee)
			return list(
				"Paths" = list("Refugee (Default)", "Conclave Dropout (Hierophant)", "Desert Ascetic (Pontifex)", "Abandoned Diviner (Vizier)"),
				"Path" = list("Path of War", "Path of Control", "Path of Shadows", "Path of Survival"),
			)
		if(/datum/outfit/job/roguetown/adventurer/rogue)
			return list(
				"Weapon" = list("Sabre", "Whip"),
			)
		if(/datum/outfit/job/roguetown/adventurer/sfighter)
			return list(
				"Weapon" = list("Longsword", "Mace", "Billhook", "Greatflail, 12 STR MIN", "Battle Axe", "Short Sword & Iron Shield", "Iron Saber & Wood Shield"),
				"Armor" = list("Chainmaille Set", "Iron Breastplate", "Gambeson & Helmet", "Light Zybantine Armor"),
			)
		if(/datum/outfit/job/roguetown/adventurer/spellblade)
			return list(
				"Weapon" = list("Longsword", "Falchion & Wooden Shield", "Messer & Wooden Shield", "Hwando", "Spear", "Whip", "Urumi", "Battle Axe", "Mace"),
			)
		if(/datum/outfit/job/roguetown/adventurer/squire)
			return list(
				"Armor" = list("Light Armor", "Medium Armor"),
				"Weapon" = list("Arming Sword", "Shortsword + Shield", "Bow & Arrow", "Spear"),
			)
		if(/datum/outfit/job/roguetown/adventurer/thief)
			return list(
				"Armor" = list("Classic", "Skimpy studded leather"),
			)
		if(/datum/outfit/job/roguetown/adventurer/thug)
			return list(
				"Classes" = list("Goon", "Miscreant", "Muscle", "Longshoreman"),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
				"Gang" = list("Gang Rontz Ratz", "Gang Blortz Volves", "Neverminde"),
				"Goon" = list("Frypan", "Knuckles", "Navaja", "Bare Hands"),
				"Miscreant" = list("Stone Sling", "Magic Bricks", "Lockpicking Equipment"),
				"Muscle" = list("Hands-On", "Big Axe", "Big Stick"),
			)
		if(/datum/outfit/job/roguetown/adventurer/witch)
			return list(
				"Powers" = list("Old Magick", "Godsblood", "Mystagogue"),
				"Second skin" = list("Zad", "Cat", "Cat (Black)", "Bat", "Cabbit", "Small Rous", "Lesser Venard", "Lesser Volf", "Frog"),
				"Hats" = list("Witch Hat", "Witch Hat (Old)", "None"),
			)
		if(/datum/outfit/job/roguetown/adventurer/yoruku)
			return list(
				"Weapon" = list("Tanto", "Kodachi"),
				"Masks" = list("Oni", "Kitsune"),
			)
		if(/datum/outfit/job/roguetown/assassin/ranger)
			return list(
				"Weapon" = list("Yew Longbow", "Crossbow"),
			)
		if(/datum/outfit/job/roguetown/bandit/brigand)
			return list(
				"Proficiency" = list("The Brigand (Axes, Maces & Whips/Flails)", "Common Soldiery (Polearms & Swords)", "The Nefarious Dusthead (Knives, Whips, Climbing & Athletics)"),
			)
		if(/datum/outfit/job/roguetown/bandit/hedgeknight)
			return list(
				"Proficiency" = list("Master Swordsman", "Master Spearman", "Master Cleaver", "Master Bludgeoner"),
			)
		if(/datum/outfit/job/roguetown/bandit/iconoclast)
			return list(
				"Path" = list("Chosen of Matthios", "Golden Serpent"),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
				"Chosen of Matthios weapon" = list("Quarterstaff", "Longsword"),
			)
		if(/datum/outfit/job/roguetown/bandit/knave)
			return list(
				"Path" = list(
					"Rogue" = "Crossbow and lockpicks. Master Crossbows, Sneaking, Stealing and Lockpicking.",
					"Poacher" = "Bow and two bear traps. Legendary Archery, +2 PER, -1 SPD.",
				),
			)
		if(/datum/outfit/job/roguetown/bandit/sawbones)
			return list(
				"Armor" = list("Light Armor", "Medium Armor"),
			)
		if(/datum/outfit/job/roguetown/bandit/sellsword)
			return list(
				"Weapon" = list("Kriegmesser & Buckler", "Falchion & Kite Shield", "Sword & Crossbow"),
			)
		if(/datum/outfit/job/roguetown/baron/landed_knight)
			return list(
				"Weapon" = list("Decorated Saber - Elegance and Splendor", "Longsword - Balance and Pragmatism", "Broadsword - Strength and Decisiveness"),
			)
		if(/datum/outfit/job/roguetown/baron_retainer/duelist)
			return list(
				"Weapon" = list("La Bête (Executioner)", "The Ferentian (Longsword)", "El Zorro (Rapier)", "AAVNIK (Shishka Sabre)", "Mubarizun (Shalal)", "Der Schwertkämpfer (Kriegsmesser)", "The Vagabond (Hwando)", "The Wayfarer (Nodachi)"),
			)
		if(/datum/outfit/job/roguetown/baron_retainer/greyleaf)
			return list(
				"Helmets" = list("Warden Bearskull", "Warden Goatskull", "Warden Wolfskull", "Warden Rouskull", "Studded Hood and Hound Mask"),
				"Weapon" = list("Crossbow", "Blackhorn Longbow", "Recurve Bow", "Slurbow"),
			)
		if(/datum/outfit/job/roguetown/baron_retainer/henchman)
			return list(
				"Weapon" = list("Polearm", "Bludgeon", "Grand Mace", "Sword & Shield", "Flail & Shield", "Greatsword"),
			)
		if(/datum/outfit/job/roguetown/captain/infantry)
			return list(
				"Helmet" = list("Barbute", "Snouted Sallet", "Snouted Bascinet"),
				"Weapon" = list("Sabre", "Glaive"),
			)
		if(/datum/outfit/job/roguetown/churchling/neophyte)
			return list(
				"Weapon" = list("Longsword", "Mace", "Flail", "Whip", "Spear", "Axe"),
			)
		if(/datum/outfit/job/roguetown/confessor)
			return list(
				"Stats" = list("I am quick on my feet (+I SPD +I WIL)", "I am stronger than others (+I STR +I PER)"),
				"Weapon" = list("Psydonic Rapier", "Psydonic Shortsword", "Psydonic Tomahawk", "Psydonic Cudgel", "Psydonic Flanged Mace", "Psydonic Dagger"),
				"Quivers" = list("Bolts - Steel-Tipped", "Sunderbolts - Silver-Tipped, Halved Damage", "Pyrobolts - Incendiary-Tipped, Minimal Damage"),
			)
		if(/datum/outfit/job/roguetown/disciple)
			return list(
				"Weapon" = list("Abboteer - Master Pugilist, Weaponless Oath & No Malus", "Pugilist - Master Athletics, Pain Resistance", "Quarterstaff - Expert Polearms, +I PER / +I INT"),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
				"Pugilist weapons" = list("Katar", "Knuckledusters"),
			)
		if(/datum/outfit/job/roguetown/gnoll/berserker)
			return list(
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
			)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/ballistiares)
			return list(
				"Weapon" = list("Recurve Bow", "Yew Longbow", "Crossbow", "Sling"),
				"Neckwear" = list("Coif", "Gorget"),
				"Cloak" = list("Jupon", "Tabard", "Cloak", "Shawl"),
			)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/bulwark)
			return list(
				"Weapons" = list("Greatsword - +2 STR / +1 SPD / -3 CON", "Grand Mace - +2 STR / +1 SPD / -3 CON", "Spear + Shield - +2 PER / +1 STR / -1 CON", "Bardiche - +2 PER / +1 STR / -1 CON", "Mace + Shield - +3 WIL / HEAVY ARMOR", "Warhammer + Shield - +3 WIL / HEAVY ARMOR"),
				"Neckwear" = list("Coif", "Gorget"),
				"Cloak" = list("Jupon", "Tabard", "Cloak", "Shawl"),
			)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/deathknight)
			return list(
				"Weapon" = list("Greatsword", "Flail + Greatshield"),
				"Neckwear" = list("Coif", "Gorget"),
				"Cloak" = list("Jupon", "Tabard", "Cloak", "Shawl"),
			)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/legionnaire)
			return list(
				"Weapon" = list("Gladius", "Khopesh", "Shortsword", "Axe", "Flail"),
				"Sidearm" = list("Javelins", "Net", "Dagger"),
				"Neckwear" = list("Coif", "Gorget"),
				"Cloak" = list("Jupon", "Tabard", "Cloak", "Shawl"),
			)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/sapper)
			return list(
				"Neckwear" = list("Coif", "Gorget"),
				"Cloak" = list("Jupon", "Tabard", "Cloak", "Shawl"),
			)
		if(/datum/outfit/job/roguetown/guardsman/cityguard)
			return list(
				"Weapon" = list("Stunmace & Shield", "Lucerne", "Maul - +STR/CON, -SPD/PER/INT", "Crossbow - +SPD/PER, -STR/CON"),
			)
		if(/datum/outfit/job/roguetown/heartfelt/hand/marshal)
			return list(
				"Helmet" = list("Etruscan Bascinet", "Volf Plate Helmet", "Beak Helmet", "Visored Sallet", "Snouted Visored Sallet"),
			)
		if(/datum/outfit/job/roguetown/heartfelt/retinue/housearb)
			return list(
				"Weapon" = list("Crossbow", "Bow", "Sling"),
				"Helmet" = list("Etruscan Bascinet", "Volf Plate Helmet", "Visored Sallet", "Snouted Visored Sallet", "Slitted Kettle", "Simple Helmet", "Kettle Helmet", "Sallet Helmet", "Winged Helmet"),
			)
		if(/datum/outfit/job/roguetown/heartfelt/retinue/houseguard)
			return list(
				"Weapon" = list("Warhammer & Shield", "Axe & Shield", "Halberd", "Greataxe"),
				"Helmet" = list("Etruscan Bascinet", "Volf Plate Helmet", "Visored Sallet", "Snouted Visored Sallet", "Slitted Kettle", "Simple Helmet", "Kettle Helmet", "Sallet Helmet", "Winged Helmet"),
			)
		if(/datum/outfit/job/roguetown/heartfelt/retinue/squire)
			return list(
				"Weapon" = list("Sword & Shield", "Mace & Shield", "Spear & Shield", "Crossbow", "Bow"),
				"Helmet" = list("Etruscan Bascinet", "Visored Sallet", "Snouted Visored Sallet", "Slitted Kettle", "Simple Helmet", "Kettle Helmet", "Sallet Helmet", "Winged Helmet"),
			)
		if(/datum/outfit/job/roguetown/homesteader)
			return list(
				"Stat packs" = list("Agile - SPD +2, CON +1, STR -1, WIL -1", "Bookworm - INT +1, PER +2, WIL +2, STR -2, CON -2", "Toned - STR +1, CON +1, WIL +1, INT -1", "All-Rounded - No Changes"),
				"Profession sets" = list("Physiker Set", "Provider Set", "Prospector Set", "Blacksmith Set", "Craftsman Set", "Hunter Set", "Fisher Set", "Tailor Set", "Scribe Set"),
				"Daily tools combos" = list("Bronze Axe + Bronze Knife + Sheath", "Simple Bow + Quiver", "Iron Spear + Backup Dagger", "Fishing Rod + Worms", "Sickle + Farming Hoe", "Mining Pick + Copper Hammer", "Cudgel + Rope"),
				"Outfit styles" = list("Laborer - Worker vest, trou, boots", "Field Hand - Straw hat, shortshirt, trou", "Woodsman - Hood, workervest, bracers", "Fisher - Fisherhat, shortshirt, work vest", "Artisan - Tunic, tights, furcloak", "Seamster - Armordress, white tunic, cloth belt", "Traveler - Half cloak, undershirt, boots", "Rustic - Fur hat, shortshirt, leather boots", "Miner - Arming cap, trou, work vest", "Entertainer - Fancy hat, tunic, half cloak", "Modest Scholar - Spectacles, scholar's robe, chaperon", "Countryside - Straw hat, chemise, shortboots"),
			)
		if(/datum/outfit/job/roguetown/knight/footknight)
			return list(
				"Weapon" = list("Longsword", "Flail", "Warhammer", "Sabre"),
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Knight's Greatplumed Armet", "Hounskull Bascinet", "Hounskull Bascinet, Aventailed", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass", "Full Plate", "Ornate Full Plate", "Heavy Brigandine"),
			)
		if(/datum/outfit/job/roguetown/knight/heavy)
			return list(
				"Weapon" = list(
					"Greatsword" = "Master Swords",
					"Zweihander" = "Master Swords",
					"Great Mace" = "Master Maces",
					"Battle Axe" = "Master Axes",
					"Greataxe" = "Master Axes",
					"Estoc" = "Master Swords",
					"Lucerne" = "Master Polearms",
					"Partizan" = "Master Polearms",
				),
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Knight's Greatplumed Armet", "Snouted Armet", "Hounskull Bascinet", "Hounskull Bascinet, Aventailed", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass", "Full Plate", "Ornate Full Plate", "Heavy Brigandine"),
			)
		if(/datum/outfit/job/roguetown/knight/irregularknight)
			return list(
				"Weapon" = list("Rapier + Longbow", "Estoc + Recurve Bow", "Sabre + Buckler", "Whip + Crossbow", "Urumi + Buckler"),
				"Armor" = list("Light Coat", "Light Brigandine", "Medium Cuirass"),
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Knight's Greatplumed Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
			)
		if(/datum/outfit/job/roguetown/knight/mountedknight)
			return list(
				"Weapon" = list("Longsword + Crossbow", "Billhook + Recurve Bow", "Steel Mace + Longbow", "Sabre + Recurve Bow", "Lance + Kite Shield"),
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Knight's Greatplumed Armet", "Snouted Armet", "Hounskull Bascinet", "Hounskull Bascinet, Aventailed", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass", "Full Plate", "Ornate Full Plate", "Heavy Brigandine"),
			)
		if(/datum/outfit/job/roguetown/manorguard/cavalry)
			return list(
				"Weapon" = list("Bardiche", "Sword & Shield"),
				"Armor" = list("Brigandine Set", "Maille Set"),
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "Winged Helmet", "Skull Cap", "Iron Aventailed Bascinet", "None"),
			)
		if(/datum/outfit/job/roguetown/manorguard/dragoon)
			return list(
				"Weapon" = list("Pistoleer", "Fusilier", "Picket (Blunderbuss)"),
			)
		if(/datum/outfit/job/roguetown/manorguard/footsman, /datum/outfit/job/roguetown/manorguard/retainer)
			return list(
				"Weapon" = list("Warhammer & Shield", "Axe & Shield", "Halberd", "Greataxe"),
				"Armor" = list("Brigandine Set", "Maille Set"),
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "Winged Helmet", "Skull Cap", "Iron Aventailed Bascinet", "None"),
			)
		if(/datum/outfit/job/roguetown/manorguard/gormless)
			return list(
				"Weapon" = list("Stunmace & Shield", "Maul - 14STR Minimum"),
				"Helmet" = list("Kettle Helmet", "Sallet Helmet", "Horned Helmet", "Skull Cap", "None"),
			)
		if(/datum/outfit/job/roguetown/manorguard/skirmisher)
			return list(
				"Weapon" = list("Crossbow", "Bow", "Sling"),
				"Armor" = list("Light Armor", "Medium Armor"),
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "Winged Helmet", "Skull Cap", "None"),
			)
		if(/datum/outfit/job/roguetown/manorguard/standard_bearer)
			return list(
				"Weapon" = list("Pike", "Poleaxe"),
			)
		if(/datum/outfit/job/roguetown/martyr/basic)
			return list(
				"Helmet" = list("Holy Silver Bascinet", "Holy Silver Armet", "Holy Silver Barbute"),
				"Boons" = list("Endurance", "Indefatigable", "Hollow"),
			)
		if(/datum/outfit/job/roguetown/mercenary/blackoak)
			return list(
				"Weapon" = list("Elven Swordspear", "Elven Curveblade"),
				"Sidearm" = list("Elvish Longsword", "Elvish Shortsword"),
			)
		if(/datum/outfit/job/roguetown/mercenary/blackoak_ranger)
			return list(
				"Weapon" = list("Elvish Dagger", "Elvish Saber", "Elvish Shortsword"),
				"Armor" = list("Woad Elven Maille", "Fur-Lined Trophy Robes"),
				"Helmet" = list("Woad Elven Barbute", "Elven Barbute", "Winged Elven Barbute"),
			)
		if(/datum/outfit/job/roguetown/mercenary/chonin)
			return list(
				"Trades" = list("Town Physician", "Farmer", "Tailor", "Laborer", "Merchant", "Levy"),
			)
		if(/datum/outfit/job/roguetown/mercenary/crocs)
			return list(
				"Weapon" = list("Sabre", "Shotel", "Aruval", "Hooksword", "Falx", "Greatsabre", "Thrusting Longsword", "Kriegmesser", "Whip", "Urumi", "Bardiche", "Spined Greatflail - 12 STR MIN", "Hefty Greatflail - 13 STR MIN"),
				"Riding" = list("I'm a spider-rider", "I'm a foot-soldier"),
				"Helmets" = list("Full Chain Coif + Mantle", "Smiling Bascinet", "Winged Armet"),
			)
		if(/datum/outfit/job/roguetown/mercenary/crocsass)
			return list(
				"Weapon" = list("Slurbow", "Shortbow", "Dual Daggers", "Dual Hookswords", "Dual Falx", "Dual Shotel", "Dual Whips - 10 STR Min", "Dual Urumi - 10 STR Min"),
				"Riding" = list("I'm a spider-rider", "I'm a foot-soldier"),
				"Helmets" = list("Full Chain Coif + Mantle", "Smiling Bascinet"),
			)
		if(/datum/outfit/job/roguetown/mercenary/desert_rider)
			return list(
				"Weapon" = list("Mace and Shield", "Shamshir and Shield", "Spear and Shield", "Axe and Shield"),
			)
		if(/datum/outfit/job/roguetown/mercenary/desert_rider_zeybek)
			return list(
				"Weapon" = list("Shamshir and Javelin", "Whips and Knives", "Recurve Bow"),
			)
		if(/datum/outfit/job/roguetown/mercenary/forlorn)
			return list(
				"Weapon" = list("Warhammer", "crossbow"),
			)
		if(/datum/outfit/job/roguetown/mercenary/freelancer)
			return list(
				"Weapons" = list("Etruscan Longsword", "Reformist Longsword"),
				"Armor" = list("Fencing Cuirass", "Fencing Jacket"),
			)
		if(/datum/outfit/job/roguetown/mercenary/freelancer_lancer)
			return list(
				"Weapons" = list("Graduate's Spear", "Banner of Szöréndnížina", "Banner of Psydonic Reformism"),
			)
		if(/datum/outfit/job/roguetown/mercenary/freelancer_sabrist)
			return list(
				"Armor" = list("Fencing Cuirass", "Fencing Jacket"),
			)
		if(/datum/outfit/job/roguetown/mercenary/grenzelhoft)
			return list(
				"Weapon" = list("Zweihander", "Kriegmesser & Buckler"),
			)
		if(/datum/outfit/job/roguetown/mercenary/grenzelhoft_crossbowman)
			return list(
				"Armor" = list("Light Brigandine", "Studded Leather Vest"),
			)
		if(/datum/outfit/job/roguetown/mercenary/grenzelhoft_halberdier)
			return list(
				"Weapon" = list("Halberd", "Partizan", "Lucerne"),
			)
		if(/datum/outfit/job/roguetown/mercenary/gronn/heavy)
			return list(
				"Weapons" = list("SAIGASPLITTER", "SAWTOOTH SLABSWORD"),
			)
		if(/datum/outfit/job/roguetown/mercenary/gronn/warrior)
			return list(
				"Aavar weapon" = list("Nagaika Whip", "Sabre"),
				"Classes" = list("Gronn Kheshig - 'Elite Cavalry'", "Aavar - 'Authentic Steppesman'", "Hammerhold - 'Drakkynborne'"),
			)
		if(/datum/outfit/job/roguetown/mercenary/grudgebearer)
			return list(
				"Weapon" = list("Grand Mace", "Spiked Maul"),
			)
		if(/datum/outfit/job/roguetown/mercenary/grudgebearer_soldier)
			return list(
				"Weapon" = list("Axe", "Grand Mace", "Maul"),
			)
		if(/datum/outfit/job/roguetown/mercenary/hammerhold)
			return list(
				"Archetype" = list("Leðurháls - Byrine Grunt", "Skemmdarvargur - Ravager"),
				"Weapon" = list("Handclaws", "Dual Handaxes"),
			)
		if(/datum/outfit/job/roguetown/mercenary/hangyaku)
			return list(
				"Weapon" = list("Sword (Ssangsudo) + Bow", "Mace (Kanabo)", "Spear (Naginata)", "Greatsword (Nodachi)"),
				"Armor" = list("Heavy Armor", "Medium Armor"),
				"Masks" = list("Full Mask", "Half-Mask"),
			)
		if(/datum/outfit/job/roguetown/mercenary/routier)
			return list(
				"Archetype" = list("Swordsman", "Macebearer", "Flailman", "Lancer", "Arbalester", "Fencer"),
				"Armor" = list("Light Brigandine", "Studded Leather Vest"),
			)
		if(/datum/outfit/job/roguetown/mercenary/steppesman)
			return list(
				"Plastunsky weapon" = list("Lándzsa", "Flail"),
				"Archetype" = list("Starshina - Saber Veteran", "Obyvatel' - Elite Sapper", "Gromoverzhets - Pálya Sapper", "Zastrel'shchik - Light Archer", "Plastunsky - Light Infantry"),
			)
		if(/datum/outfit/job/roguetown/mercenary/warscholar_pontifex)
			return list(
				"Path" = list("Path of War", "Path of Control", "Path of Shadows", "Path of Survival"),
			)
		if(/datum/outfit/job/roguetown/psyaltrist)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Banjo", "Drum", "Flute", "Guitar", "Harmonica", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
				"Weapon" = list("Psydonic Whip", "Psydonic Rapier", "Psydonic Urumi (11 STR Minimum)"),
			)
		if(/datum/outfit/job/roguetown/psydoniantemplar)
			return list(
				"Helmet" = list("Barbute", "Sallet", "Armet", "Bucket Helm", "Greatplumed Armet", "Volfskulle Bascinet"),
				"Armor" = list("Adjudicator - Mailled Hauberk, +II CON / +II WIL", "Justicar - Cuirass, +II INT / +II PER"),
				"Weapon" = list("Psydonic Longsword", "Psydonic Broadsword", "Psydonic Executioner Sword", "Psydonic War Axe", "Psydonic Whip", "Psydonic Flail", "Psydonic Urumi", "Psydonic Flanged Mace", "Psydonic Grand Mace", "Psydonic Halberd + Arming Sword", "Psydonic Spear + Handmace", "Psydonic Poleaxe + Shortsword", "Psydonic Greatsword + Handmace", "Psydonic Polehammer + Shortsword"),
			)
		if(/datum/outfit/job/roguetown/puritan/arbiter)
			return list(
				"Weapons" = list("Blessed Psydonic Handmace", "Daybreak (Whip)", "Blessed Psydonic Shortsword", "Blessed Abboteer Gloves"),
				"Sect" = list("MIND - Keen Ears & Cicerone", "MATTER - Extra Coinage & Financial Acumen"),
			)
		if(/datum/outfit/job/roguetown/puritan/inspector)
			return list(
				"Weapon" = list("Slurbow", "Sauterelle - Big and Strong", "Arquebus Pistol", "Relic, 'Providence' (Siegebow)"),
				"Quivers" = list("Bolts - Steel-Tipped", "Sunderbolts - Silver-Tipped, Halved Damage", "Pyrobolts - Incendiary-Tipped, Minimal Damage"),
				"Weapons" = list("Psydonic Longsword", "Psydonic Rapier", "Daybreak (Whip)", "Stigmata (Halberd)", "Eucharist (Rapier)", "Testament (Folding Sabre)", "Psydonic Tomahawk", "Psydonic Shortswords", "Psydonic Handmace"),
			)
		if(/datum/outfit/job/roguetown/puritan/ordinator)
			return list(
				"Weapons" = list("Psydonic Broadsword + Dagger", "Psydonic Poleaxe + Dagger", "Psydonic Grand Mace + Dagger", "Apocrypha (Greatsword) + Dagger", "Covenant And Creed (Broadsword + Shield)", "Covenant and Consecratia (Flail + Shield)", "Covenant and War Axe", "Stigmata & Covenant (Halberd + Shield)", "Eschaton (Polehammer) + Dagger"),
			)
		if(/datum/outfit/job/roguetown/rookie/footman)
			return list(
				"Weapon" = list("Sword and Shield", "Cudgel and Shield", "Spear"),
			)
		if(/datum/outfit/job/roguetown/rookie/skirmisher)
			return list(
				"Weapon" = list("Crossbow", "Bow", "Sling"),
				"Armor" = list("Light Armor", "Medium Armor"),
			)
		if(/datum/outfit/job/roguetown/sergeant/sergeant)
			return list(
				"Helmet" = list("Standard", "Snouted"),
				"Weapon" = list("Rhomphaia", "Flail & Shield", "Halberd", "Sabre & Crossbow"),
				"Armor" = list("Brigandine", "Steel Cuirass", "Scalemail"),
			)
		if(/datum/outfit/job/roguetown/slaver/slave/arcyne, /datum/outfit/job/roguetown/slaver/slave/craftsman, /datum/outfit/job/roguetown/slaver/slave/service)
			return list(
				"Background" = list("Noble(+Reading)", "Commoner(+2 LCK)"),
			)
		if(/datum/outfit/job/roguetown/slaver/slave/battle)
			return list(
				"Armor" = list("Medium Armor(+2 CON, +1 WIL)", "Dodge Expert(+2 SPD)"),
				"Weapon" = list("Blades", "Whips and Flails", "Polearms", "Maces", "Axes", "Bows + Crossbows", "FISTS!!!"),
				"Background" = list("Noble(+Reading)", "Commoner(+2 LCK)"),
			)
		if(/datum/outfit/job/roguetown/squire/footman)
			return list(
				"Weapon" = list("Iron Sword", "Cudgel"),
			)
		if(/datum/outfit/job/roguetown/templar/crusader)
			return list(
				"Standard weapons" = list("Longsword", "Flail", "Mace", "Battle Axe", "Spear", "Crossbow + Shortsword"),
				"Helmet" = list("New Age", "Classical"),
				"Astrata replaces Longsword" = list("Solar Judgement", "Eclipsum Longsword", "Absolutio", "Sunburst", "Solar Scepter"),
				"Noc replaces Longsword" = list("Moonlight Khopesh", "Eclipsum Longsword", "Lunar Crescent", "Moonlight Spear", "Twilight Fang"),
				"Necra replaces Flail, Battle Axe" = list("Swift End", "Respite"),
				"Pestra adds" = list("Plaguebringer Sickles", "Lance of Boils", "Cleansing Edge"),
				"Malum replaces Mace" = list("Kargrund Maul", "Forgefiend"),
				"Dendor replaces Spear" = list("Summer Scythe"),
				"Xylix adds" = list("Cackle Lash"),
				"Ravox replaces Longsword" = list("Censure", "Arbiter", "Duel Settler"),
				"Eora replaces Longsword" = list("The Heartstring", "Close Caress", "Harp Bow (long)", "Harp Bow (short)"),
				"Abyssor replaces Battle Axe" = list("Tidecleaver", "Barotrauma"),
			)
		if(/datum/outfit/job/roguetown/templar/maris)
			return list(
				"Vow" = list("Vow of the Tide | +2SPD, Dodge Expert", "Vow of the Depths | +2STR, Blood Resistance"),
				"Weapon" = list("Discipline - Unarmed", "Knuckledusters", "Paintbrush"),
			)
		if(/datum/outfit/job/roguetown/tribalchieftain, /datum/outfit/job/roguetown/tribalguard/warrior)
			return list(
				"Weapon" = list("Ancient Bardiche", "Ancient Greatmace", "Ancient Spear & Shield", "Ancient Javelins & Shield"),
				"Sidearm" = list("Club", "Mace", "Axe"),
			)
		if(/datum/outfit/job/roguetown/tribalguard/hunter)
			return list(
				"Weapon" = list("Bow", "Sling", "Spear & Javelins"),
			)
		if(/datum/outfit/job/roguetown/tribalguard/savage)
			return list(
				"Weapon" = list("Ancient Bardiche", "Ancient Greatmace", "Ancient Javelins & Shield", "Maul - +STR/CON, -SPD/PER/INT"),
				"Sidearm" = list("Club", "Mace", "Axe"),
			)
		if(/datum/outfit/job/roguetown/ukj_dark_itinerant)
			return list(
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Volf-Plate Helm", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Greatsword", "Flamberge", "Zweihander", "Kriegsmesser", "Great Mace", "Partizan", "Glaive", "Mace", "Longsword + Shield", "Greataxe", "Warhammer + Shield", "Battle Axe"),
			)
		if(/datum/outfit/job/roguetown/vagabond/busker)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Banjo", "Drum", "Flute", "Guitar", "Harmonica", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
			)
		if(/datum/outfit/job/roguetown/vampire_spawn)
			return list(
				"Weapon" = list("Longsword + Crossbow", "Billhook + Recurve Bow", "Grand Mace + Longbow", "Sabre + Recurve Bow", "Claymore", "Great Mace", "Battle Axe", "Greataxe", "Estoc", "Lucerne", "Partizan"),
				"Helmet" = list("Pigface Bascinet", "Guard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass"),
			)
		if(/datum/outfit/job/roguetown/vet/battlemaster)
			return list(
				"Weapon" = list("Longsword", "Sabre", "Flail", "Quarterstaff"),
				"Retirement" = list("Pursue Homesteading", "Dabble in Artisan Smithing", "Write an autobiography", "Keep up with your old regimen"),
			)
		if(/datum/outfit/job/roguetown/vet/calvaryman)
			return list(
				"Weapon" = list("Sword + Recurve Bow", "Axe + Crossbow", "Spear + Shield"),
				"Retirement" = list("Pursue Homesteading", "Dabble in Artisan Smithing", "Write an autobiography", "Keep up with your old regimen"),
			)
		if(/datum/outfit/job/roguetown/vet/footman)
			return list(
				"Weapon" = list("Halberd and Sword", "Spear and Shield", "Warhammer and Shield"),
				"Retirement" = list("Pursue Homesteading", "Dabble in Artisan Smithing", "Write an autobiography", "Keep up with your old regimen"),
			)
		if(/datum/outfit/job/roguetown/vet/merc)
			return list(
				"Weapon" = list("Zweihander", "Halberd"),
				"Retirement" = list("Pursue Homesteading", "Dabble in Artisan Smithing", "Write an autobiography", "Keep up with your old regimen"),
			)
		if(/datum/outfit/job/roguetown/vet/scout)
			return list(
				"Weapon" = list("Longbow", "Sling", "Crossbow"),
				"Retirement" = list("Pursue Homesteading", "Dabble in Artisan Smithing", "Write an autobiography", "Keep up with your old regimen"),
			)
		if(/datum/outfit/job/roguetown/vet/spy)
			return list(
				"Retirement" = list("Pursue Homesteading", "Dabble in Artisan Smithing", "Write an autobiography", "Keep up with your old regimen"),
			)
		if(/datum/outfit/job/roguetown/voice)
			return list(
				"Weapon" = list("Discipline - Unarmed", "Knuckledusters", "Sylveric Trident"),
				"Ritual brush" = list("Offensive Brush", "Healing Brush"),
			)
		if(/datum/outfit/job/roguetown/wapprentice/alchemist)
			return list(
				"Weapons" = list("Applied Alchemy", "Magical Medicine"),
			)
		if(/datum/outfit/job/roguetown/warden/forester)
			return list(
				"Weapon loadout" = list(
					"Spear" = "Expert Axes",
					"Hunting Sword and Iron Shield" = "Expert Swords",
					"Iron Broadsword" = "Expert Swords",
					"Iron Warhammer and Iron Shield" = "Expert Maces",
					"Goedendag" = "Expert Maces",
					"Bronze War Axe and Iron Shield" = "Expert Axes",
					"Iron Greataxe" = "Expert Axes",
					"Iron Flail and Iron Shield" = "Expert Whips & Flails",
					"Militia Thresher" = "Expert Whips & Flails",
				),
				"Helmet" = list("Antlers of the Antelope", "Skull of the Volf", "Skull of the Ram", "Skull of the Bear", "Skull of the Rous", "None"),
				"Hood" = list("Common Shroud", "Antlered Shroud", "None"),
			)
		if(/datum/outfit/job/roguetown/warden/ranger)
			return list(
				"Helmet" = list("Antlers of the Antelope", "Skull of the Volf", "Skull of the Ram", "Skull of the Bear", "Skull of the Rous", "None"),
				"Hood" = list("Common Shroud", "Antlered Shroud", "None"),
			)
		if(/datum/outfit/job/roguetown/wardenmaster/wardenmaster)
			return list(
				"Weapon" = list("Greataxe", "Javelins & Shield", "Blackhorn Longbow", "Handgonne"),
				"Armor" = list("Light Armor", "Medium Armor"),
			)
		if(/datum/outfit/job/roguetown/watchcaptain/watchcaptain)
			return list(
				"Weapon" = list("Stunmace & Greatshield", "Stunmace & Crossbow", "Stunmace & Lucerne"),
			)
		if(/datum/outfit/job/roguetown/wretch/ancientchampion)
			return list(
				"Helmet" = list("BARBUTE - VISORED", "FROGMOUTH - NECK PROTECTION", "BASCINET", "VOLF-FACE - VISORED"),
				"Armor" = list("HEAVY ARMOR", "MEDIUM ARMOR"),
				"Weapons" = list("Absolutio - (greatsword)", "Vindicatio - (longsword)", "Damnatio - (rapier)", "Perditio - (kriegmesser)", "Messis - (billhook)", "Devotio - (arming sword)"),
				"Paths" = list("The Path of Might (+1 ALL STATS)", "The Path of Magic (More Spells)"),
				"Additional spell" = list("Bolt of Lightning", "Ensnare"),
			)
		if(/datum/outfit/job/roguetown/wretch/berserker)
			return list(
				"Defense" = list("Light Armor", "Unstoppable Skin"),
				"Fighting style" = list("Unarmed Master", "Martial Expert"),
				"Unarmed Master" = list("Katar", "Knuckledusters", "Punch Dagger", "FISTS ONLY, NO WEAPONS EVER"),
				"Martial Expert" = list("Greatsword", "HUNK OF IRON", "Battle Axe", "Grand Mace", "Grand Maul, 15 STR MIN", "SAWTOOTHED SLABSWORD", "Falx"),
				"Martial sidearm" = list("An Arming Sword", "An Axe", "Mace"),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
				"Helmet" = list("Berserker's Volfskulle Bascinet", "Steel Kettle + Wildguard"),
			)
		if(/datum/outfit/job/roguetown/wretch/blackoak)
			return list(
				"Loadout" = list("Elven Swordspear", "Elven Curveblade", "Elven Recurve Bow"),
				"Sidearm" = list("Elvish Longsword", "Elvish Shortsword", "Elvish Saber", "Elvish Dagger"),
				"Helmet" = list("Woad Elven Barbute", "Elven Barbute", "Winged Elven Barbute"),
			)
		if(/datum/outfit/job/roguetown/wretch/buccaneer)
			return list(
				"Specialization" = list("Captain", "Pirate", "Pistoleer", "Gunner", "Cannoneer"),
			)
		if(/datum/outfit/job/roguetown/wretch/deserter)
			return list(
				"Weapon" = list("Estoc", "Broadsword", "Mace + Shield", "Flail + Shield", "Longsword + Shield", "Lucerne", "Battle Axe + Shield", "Lance + Kite Shield", "Shamshir", "Ssangsudo", "Nodachi", "Shashka + Shield", "Steel Flameberge", "Grand Mace", "Polehammer"),
				"Helmet" = list("Pigface Bascinet", "Guard Helmet", "Barred Helmet", "Bucket Helmet", "Knight's Armet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Kulah Khud", "Kabuto", "Shishak", "Volfskulle Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Otavan Helmet", "Cataphract Helmet", "Beaked Helmet", "Owl Armet", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
				"Armor" = list("Fullplate", "Fluted Fullplate", "Fluted Cuirass", "Steel Cuirass", "Brigandine", "Coat of Plates", "Half-Plate", "Lamellar Scalemail", "Haraate Brigandine", "Cataphract's Armor", "Heavy Brigandine"),
			)
		if(/datum/outfit/job/roguetown/wretch/deserter_maa)
			return list(
				"Weapon" = list("Warhammer & Shield", "Sabre & Shield", "Shortsword & Shield", "Longsword & Shield", "Axe & Shield", "Billhook", "Greataxe", "Halberd", "Crossbow"),
				"Helmet" = list("Pigface Bascinet", "Hounskull Bascinet", "Klappvisier Bascinet", "Volfskulle Bascinet", "Visored Sallet", "Snouted Visored Sallet", "Visored Kettle Helmet"),
				"Armor" = list("Cuirass", "Brigandine", "Fluted Cuirass", "Scalemail", "Foreign Half-Plate"),
				"Cloak" = list("Bog Green", "Black", "Brown and Longcoat"),
				"Additional armor" = list("Hauberk", "Padded Gambeson"),
			)
		if(/datum/outfit/job/roguetown/wretch/hedgemage, /datum/outfit/job/roguetown/wretch/necromancer)
			return list(
				"Staff" = list("ronts-focused staff", "blortz-focused staff", "saffira-focused staff", "gemerald-focused staff", "amethyst-focused staff", "toper-focused staff"),
			)
		if(/datum/outfit/job/roguetown/wretch/heretic)
			return list(
				"Weapon" = list("Longsword", "Mace", "Flail", "Axe", "Billhook"),
				"Cloaks" = list("Tabard", "Cloak"),
				"Attire" = list("Traditionalist", "Orthodoxist", "Reformist"),
				"Helmet" = list("Pigface Bascinet", "Guard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Knight's Armet", "Hounskull Bascinet", "Klappvisier Bascinet", "Slitted Kettle", "Volfskulle Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Froggemund Helmet", "Froggemund Helmet With Greatplume", "Visored Barbute", "Great Barbute", "Beaked Helmet", "Owl Armet", "Aventailed Bascinet", "Aventailed Hounskull", "None"),
			)
		if(/datum/outfit/job/roguetown/wretch/hereticmonk)
			return list(
				"Weapon" = list("Unarmed", "Glaive", "Quarterstaff", "Sword", "Faith"),
			)
		if(/datum/outfit/job/roguetown/wretch/hereticspy)
			return list(
				"Weapon" = list("Daggers", "Rapier", "Sabre", "Whip", "Bow", "Crossbow", "Slurbow", "Urumi"),
				"Attire" = list("Traditionalist", "Orthodoxist", "Reformist"),
			)
		if(/datum/outfit/job/roguetown/wretch/mistwalker)
			return list(
				"Armor options" = list("The Land. (Thick Blood, Enchanted Inks)", "The Forest. (Thick Blood, Ceremonial Robes)", "The River. (Dodge Expert, Ceremonial Robes)"),
				"Weapons" = list("Ssangsudo +1 STR +2 PER", "Kanabo +2 STR", "Naginata +1 STR +2 PER", "Hwando +1 SPD", "Kodachi +1 SPD", "Longbow +2 PER", "Nodachi +1 STR +2 PER"),
			)
		if(/datum/outfit/job/roguetown/wretch/outlaw)
			return list(
				"Weapon" = list("Rapier", "Sabre", "Parrying Dagger", "Whip", "Urumi"),
				"Ranged weapons" = list("Slurbow", "Crossbow"),
				"Specialization" = list("Fleet-Footed", "Marksmanship", "Athleticism", "Night-Burglar", "Master-Tracker", "Dualist"),
			)
		if(/datum/outfit/job/roguetown/wretch/plaguebearer)
			return list(
				"Weapon" = list("A Poison Dagger", "A Rapier and Agility"),
				"Additional weapons" = list("Archery", "Magic"),
			)
		if(/datum/outfit/job/roguetown/wretch/poacher)
			return list(
				"Fashion" = list("Cunning Archer", "Ruthless Hunter", "Unrelenting Beastslayer", "Disgraced Warden"),
				"Weapon" = list("Dagger", "Axe", "Sling", "My Bow Is Enough"),
			)
		if(/datum/outfit/job/roguetown/wretch/pyromaniac)
			return list(
				"Weapon" = list("Archery", "Crossbows", "LET THERE BE FLAME!!!", "BOMBS"),
			)
		if(/datum/outfit/job/roguetown/wretch/spellsword)
			return list(
				"Weapon" = list("Longsword & Kite Shield", "Messer & Kite Shield", "Greatsword", "Flamberge"),
			)
		if(/datum/outfit/job/roguetown/wretch/vigilante)
			return list(
				"Archetype" = list("The Watchman", "The Gadgeteer", "I AM JUSTICE INCARNATE!!!"),
			)
		if(/datum/outfit/job/roguetown/wretch/wildwitch)
			return list(
				"Hats" = list("Witch Hat", "Witch Hat (Old)", "None"),
				"Powers" = list("Occultist", "Spirit Caller", "Fae Touched"),
				"Second skin" = list("Zad", "Cat", "Cat (Black)", "Bat", "Cabbit", "Small Rous", "Lesser Venard", "Lesser Volf", "Frog"),
			)
		if(/datum/outfit/job/wretch/wretchedtoiler)
			return list(
				"Archetype" = list("MALICIOUS Mastermind", "SNIVELLING servant"),
				"Staff" = list("ronts-focused staff", "blortz-focused staff", "saffira-focused staff", "gemerald-focused staff", "amethyst-focused staff", "toper-focused staff"),
			)

// Only list fixed grants. Patron and spellbook selections are resolved during play.
/datum/class_preview/proc/starting_spells(outfit_type)
	switch(outfit_type)
		if(/datum/outfit/job/roguetown/adventurer/spellblade)
			return list(/obj/effect/proc_holder/spell/invoked/projectile/airblade, /obj/effect/proc_holder/spell/invoked/enchant_weapon, /obj/effect/proc_holder/spell/invoked/conjure_weapon)
		if(/datum/outfit/job/roguetown/adventurer/spellthief)
			return list(/obj/effect/proc_holder/spell/invoked/mockery, /obj/effect/proc_holder/spell/targeted/touch/lesserknock)
		if(/datum/outfit/job/roguetown/bandit/brigand, /datum/outfit/job/roguetown/bandit/hedgeknight, /datum/outfit/job/roguetown/bandit/knave, /datum/outfit/job/roguetown/bandit/roguemage, /datum/outfit/job/roguetown/bandit/sawbones, /datum/outfit/job/roguetown/bandit/sellsword)
			return list(/obj/effect/proc_holder/spell/invoked/appraise/free)
		if(/datum/outfit/job/roguetown/bandit/pioneer)
			return list(/obj/effect/proc_holder/spell/invoked/appraise/free, /obj/effect/proc_holder/spell/targeted/pioneer/plant_bogtrap_delayed, /obj/effect/proc_holder/spell/self/architect_plan, /obj/effect/proc_holder/spell/targeted/architect_conjure)
		if(/datum/outfit/job/roguetown/prisoner_witch)
			return list(/obj/effect/proc_holder/spell/targeted/touch/prestidigitation, /obj/effect/proc_holder/spell/invoked/guidance)
		if(/datum/outfit/job/roguetown/rockhillslave/house_slave)
			return list(/obj/effect/proc_holder/spell/invoked/massage)
		if(/datum/outfit/job/roguetown/wretch/plaguebearer)
			return list(/obj/effect/proc_holder/spell/invoked/diagnose/secular)
		if(/datum/outfit/job/wretch/wretchedtoiler)
			return list(/obj/effect/proc_holder/spell/invoked/mockery)
