// Read-only summaries of BD outfit prompts. No outfit is created or equipped here.
// Keep these labels in sync with pre_equip and choose_loadout when changing a kit.
/datum/class_preview/proc/loadout_options(outfit_type)
	switch(outfit_type)
		if(/datum/outfit/job/adventurer/amazon)
			return list(
				"Armor" = list(
					"Leather Kini" = "[TRAIT_DODGEEXPERT]",
					"Hide Armor Kini" = "[TRAIT_DODGEEXPERT]",
					"Studded Leather Kini" = "[TRAIT_DODGEEXPERT]",
					"Half Plate Kini" = "[TRAIT_MEDIUMARMOR], [TRAIT_NOPAIN]",
					"Plate Kini" = "[TRAIT_HEAVYARMOR]",
				),
				"Leather Kini weapons" = list(
					"Steel Knuckles" = "",
					"Axe" = "",
					"Sword" = "",
					"Whip" = "",
					"Urumi" = "",
					"Spear" = "",
					"MY BARE HANDS!!!" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Hide Armor Kini weapons" = list(
					"Steel Knuckles" = "",
					"Axe" = "",
					"Sword" = "",
					"Whip" = "",
					"Urumi" = "",
					"Spear" = "",
					"MY BARE HANDS!!!" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Studded Leather Kini weapons" = list(
					"Katar" = "",
					"Rapier" = "",
					"Whip" = "",
					"Urumi" = "",
					"Billhook" = "",
					"MY BARE HANDS!!!" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Half Plate Kini weapons" = list(
					"Great Sword" = "",
					"Lucerne" = "",
					"Battle Axe" = "",
					"MY BARE HANDS!!!" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Plate Kini weapons" = list(
					"Sword and Tower Shield" = "",
					"Mace and Tower Shield" = "",
					"TWO TOWER SHIELDS!!!" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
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
				"Background" = list(
					"Saiga Archer" = "[TRAIT_EQUESTRIAN]",
					"Footman" = "[TRAIT_MEDIUMARMOR]",
					"Axeman" = "[TRAIT_MEDIUMARMOR]",
					"Pikeman" = "[TRAIT_MEDIUMARMOR]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/barbarian)
			return list(
				"Weapon" = list(
					"Bronze Pata" = "",
					"Bronze Sword" = "",
					"Bronze Axe" = "",
					"Bronze Mace" = "",
					"Bronze Spear" = "[TRAIT_EXPERT_HUNTER]",
					"Discipline - Whiphunter" = "",
					"Discipline - Urumi" = "",
					"Discipline - Unarmed" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bard, /datum/outfit/job/roguetown/adventurer/harlequin, /datum/outfit/job/roguetown/adventurer/spellsinger, /datum/outfit/job/roguetown/kj_follower/jongleur, /datum/outfit/job/roguetown/mercenary/vaquero, /datum/outfit/job/roguetown/nightmaiden/concubine, /datum/outfit/job/roguetown/nightmaiden/courtesan, /datum/outfit/job/roguetown/vagabond/busker)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Banjo", "Drum", "Flute", "Guitar", "Harmonica", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bluthund)
			return list(
				"Background" = list("Zweihander", "Hellebardier (Halberd)", "Armbrustschütze (Crossbow + Kriegsmesser)", "Lucerne"),
			)
		if(/datum/outfit/job/roguetown/adventurer/bronzeclad)
			return list(
				"Weapon" = list(
					"Spatha & +1 Unarmed" = "",
					"Trident & +1 Unarmed" = "",
					"Greataxe & +1 Unarmed" = "",
					"Dolabra & +1 Unarmed" = "",
					"Winged Spear + Greatshield" = "",
					"Apophis + Greatshield" = "",
					"Gladius + Shield" = "",
					"Kopis + Shield" = "",
					"Makhaira + Shield" = "",
					"Khopesh + Shield" = "",
					"Axe + Shield" = "",
					"Warclub + Shield" = "",
					"Flail + Shield" = "",
					"Spear + Shield" = "",
					"Arbelos + Gladius" = "",
					"Nothing - Skilled Pugilist, +I STR/WIL & -1 INT" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Sidearm" = list(
					"A Javelin's Bag" = "",
					"A Sling With Bronze Pellets" = "",
					"A Bow With Bronze Arrows" = "",
					"Another Gladius & Skills In Dual-Wielding" = "[TRAIT_DUALWIELDER]",
					"Another Makhaira & Skills In Dual-Wielding" = "[TRAIT_DUALWIELDER]",
					"Another Khopesh & Skills In Dual-Wielding" = "[TRAIT_DUALWIELDER]",
					"Another Axe & Skills In Dual-Wielding" = "[TRAIT_DUALWIELDER]",
				),
				"Discipline" = list(
					"Thespian - Dodge Expert, -I CON/STR & +III SPD" = "[TRAIT_DODGEEXPERT]",
					"Gladiator - Skin-Armored & Immunity To Pain" = "[TRAIT_NOPAINSTUN], [TRAIT_CRITICAL_RESISTANCE]",
					"Shieldbearer - Well-Armored & Maille Training" = "",
					"Bulwark - Fully-Armored & Plate Training" = "",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/bwanderer)
			return list(
				"Weapon" = list("Recurve Bow", "Longbow", "Crossbow", "Sling", "Billhook", "Boar Spear", "Handaxe and Shield", "Shortsword and Shield", "Cudgel and Shield", "Whip and Shield"),
				"Armor" = list(
					"Hide Armor (+2 SPD)" = "[TRAIT_DODGEEXPERT]",
					"Gambeson (+2 SPD)" = "[TRAIT_DODGEEXPERT]",
					"Studded Armor (+2 SPD)" = "[TRAIT_DODGEEXPERT]",
					"Chainmail (+2 STR)" = "[TRAIT_MEDIUMARMOR]",
					"Hauberk (+2 STR)" = "[TRAIT_MEDIUMARMOR]",
					"Cuirass (+2 STR)" = "[TRAIT_MEDIUMARMOR]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/cantor)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Banjo", "Drum", "Flute", "Guitar", "Harmonica", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
				"Patron" = list(
					"Dendor" = "[TRAIT_LONGSTRIDER]",
					"Zizo, Matthios, Graggar or Baotha" = "[TRAIT_HERESIARCH]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/cleric)
			return list(
				"Weapon" = list("Discipline - Unarmed", "Katar", "Knuckledusters", "Quarterstaff"),
				"Monk vow" = list(
					"Vow of Solace | +2SPD, Dodge Expert" = "[TRAIT_DODGEEXPERT]",
					"Vow of the Feat | +2STR, Critical Resistance" = "",
				),
				"Patron" = list(
					"Dendor" = "[TRAIT_LONGSTRIDER]",
					"Zizo, Matthios, Graggar or Baotha" = "[TRAIT_HERESIARCH]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/dnomad)
			return list(
				"Background" = list("Escape the Cycle | Shield and Spear", "Perpetuate the Cycle | Miraclist"),
			)
		if(/datum/outfit/job/roguetown/adventurer/drow)
			return list(
				"Specialization" = list("Arbalétrière \"Crossbowyer\"", "Escrimeuse \"Swordswoman\"", "Piqueuse \"Whipper\""),
				"Armor" = list(
					"Dodge Expert" = "[TRAIT_DODGEEXPERT]",
					"Medium Armor" = "[TRAIT_MEDIUMARMOR]",
				),
				"Helmets" = list("Full Chain Coif", "Smiling Bascinet", "Visored Sallet", "Kettle", "Elven Barbute", "Winged Elven Barbute"),
				"Swordswoman" = list("Falx", "Sabre", "Greatsabre", "Shotel", "Thrusting Longsword"),
				"Whipper" = list("Whip - 10 STR MIN", "Urumi - 10 STR MIN", "Greatflail - 12 STR Min"),
				"Character" = list(
					"Female" = "[TRAIT_DEATHBYSNUSNU], [TRAIT_NUTCRACKER]",
					"Middle-aged" = "[TRAIT_GOODLOVER]",
					"Old" = "[TRAIT_GOODLOVER], [TRAIT_BEAUTIFUL]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/duelist)
			return list(
				"Weapon" = list(
					"Rapier & Parrying Dagger" = "",
					"Sabre & Buckler" = "",
					"Messer & Buckler" = "",
					"Dagger & Parrying Dagger" = "",
					"Dual Wield Shortswords" = "[TRAIT_DUALWIELDER]",
					"Heavy Dagger & +1 Unarmed" = "",
					"Dual Wield Urumi" = "[TRAIT_DUALWIELDER]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/fencerguy)
			return list(
				"Weapons" = list("Balanced Longsword", "Spear & Punch Dagger", "Sabre"),
			)
		if(/datum/outfit/job/roguetown/adventurer/gronnic)
			return list(
				"Background" = list(
					"Bruiser" = "[TRAIT_MEDIUMARMOR], [TRAIT_CRITICAL_RESISTANCE]",
					"Archer" = "[TRAIT_MEDIUMARMOR]",
					"Zealot" = "[TRAIT_DODGEEXPERT]",
				),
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
		if(/datum/outfit/job/roguetown/adventurer/kj_chaplain)
			return list(
				"Path" = list("Path of the Preacher", "Path of the Shepard"),
				"Patron" = list(
					"Eora" = "[TRAIT_BEAUTIFUL]",
				),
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
				"Path" = list(
					"Spellslinger" = "[TRAIT_ARCYNE_T3]",
					"Arcane Alchemist" = "[TRAIT_ALCHEMY_EXPERT], [TRAIT_SEEDKNOW]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/mhunter)
			return list(
				"Silver weapon" = list("Silver Dagger", "Silver Tanto", "Silver Shortsword", "Silver Arming Sword", "Silver Kodachi", "Silver Hwando", "Silver Rapier", "Silver Longsword", "Silver Broadsword", "Silver Executioner Sword", "Silver Ssangsudo", "Silver Mace", "Silver Warhammer", "Silver Morningstar", "Silver Greatflail, 13 STR MIN", "Silver Whip", "Silver Urumi", "Silver War Axe", "Silver Poleaxe", "Silver Spear", "Silver Quarterstaff"),
				"Sidearm" = list("Dagger", "Parrying Dagger", "Seax", "Blessed Silver Stake", "Blessed Silver Shovel", "Greatshield"),
				"Discipline" = list(
					"Traditionalist - Bewitched Alchemics + Hauberk" = "[TRAIT_MEDIUMARMOR], [TRAIT_SILVER_BLESSED]",
					"Reformist - Dodge Expert + Haubergeon" = "[TRAIT_DODGEEXPERT]",
					"Orthodoxist - Plate Training + Cuirass" = "[TRAIT_HEAVYARMOR], [TRAIT_ZOMBIE_IMMUNE]",
				),
				"Orthodoxist helmet" = list("Puritan's Armored Hat", "Visored Sallet", "Snouted Visored Sallet", "Volfskulle Bascinet", "Fluted Armet"),
				"Symbol" = list("The Pantheon Arisen", "The Old God Mourning"),
			)
		if(/datum/outfit/job/roguetown/adventurer/minstrel)
			return list(
				"Instrument" = list("Accordion", "Bagpipe", "Drum", "Flute", "Guitar", "Harp", "Hurdy-Gurdy", "Jaw Harp", "Lute", "Psyaltery", "Shamisen", "Trumpet", "Viola", "Vocal Talisman"),
			)
		if(/datum/outfit/job/roguetown/adventurer/missionary)
			return list(
				"Path" = list("Path of the Preacher", "Path of the Shepard"),
				"Patron" = list(
					"Zizo, Matthios, Graggar or Baotha" = "[TRAIT_HERESIARCH]",
					"All other patrons" = "[TRAIT_RITUALIST]",
					"Dendor (additional)" = "[TRAIT_EXPERT_HUNTER], [TRAIT_LONGSTRIDER]",
					"Eora (additional)" = "[TRAIT_BEAUTIFUL]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/nostromo)
			return list(
				"Background" = list("Navigator", "Castaway"),
			)
		if(/datum/outfit/job/roguetown/adventurer/paladin)
			return list(
				"Divine or Inhumen path" = list(
					"Knight - Heavy Armor & T1 Miracles" = "[TRAIT_HEAVYARMOR] if your species allows it",
					"Warpriest - Light Armor & T2 Miracles" = "",
				),
				"Psydonite helmet" = list("Barbute", "Sallet", "Armet", "Buckethelm", "Volfskulle Bascinet"),
				"Astratan Knight helmet" = list("Barbute", "Visored Barbute", "Buckethelm"),
				"Divine or Inhumen oath" = list("Cleric - Medicine & Mirth", "Crusader - Silver Weapon"),
				"Crusader weapon" = list("Silver Longsword", "Silver Mace", "Silver Flail", "Silver Greatflail, 13 STR MIN", "Silver Spear", "Silver Axe", "Silver Whip", "Silver Urumi"),
				"Psydonite denomination" = list(
					"ENDURING, AS HE DOES - FAITH" = "[TRAIT_HEAVYARMOR] if your species allows it",
					"VEYLED, LIKE HIS MARTYRS - ARMOUR" = "[TRAIT_HEAVYARMOR]",
				),
				"Weapon" = list("Longsword", "Mace", "Flail", "Whip", "Urumi", "Spear", "Axe"),
				"Patron" = list(
					"Dendor" = "[TRAIT_LONGSTRIDER]",
					"Zizo, Matthios, Graggar or Baotha" = "[TRAIT_HERESIARCH]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/ranger)
			return list(
				"Weapon" = list("Recurve Bow", "Crossbow"),
			)
		if(/datum/outfit/job/roguetown/adventurer/refugee)
			return list(
				"Paths" = list(
					"Refugee (Default)" = "[TRAIT_DODGEEXPERT]",
					"Conclave Dropout (Hierophant)" = "[TRAIT_ARCYNE_T3], [TRAIT_ALCHEMY_EXPERT]",
					"Desert Ascetic (Pontifex)" = "[TRAIT_ARCYNE_T1], [TRAIT_CIVILIZEDBARBARIAN]",
					"Abandoned Diviner (Vizier)" = "[TRAIT_ARCYNE_T3], [TRAIT_MEDICINE_EXPERT], [TRAIT_ALCHEMY_EXPERT]",
				),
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
				"Armor" = list(
					"Light Armor" = "[TRAIT_DODGEEXPERT]",
					"Medium Armor" = "[TRAIT_MEDIUMARMOR]",
				),
				"Weapon" = list("Arming Sword", "Shortsword + Shield", "Bow & Arrow", "Spear"),
			)
		if(/datum/outfit/job/roguetown/adventurer/thief)
			return list(
				"Armor" = list("Classic", "Skimpy studded leather"),
			)
		if(/datum/outfit/job/roguetown/adventurer/thug)
			return list(
				"Classes" = list(
					"Goon" = "",
					"Miscreant" = "[TRAIT_NUTCRACKER], [TRAIT_CICERONE]",
					"Muscle" = "[TRAIT_STEELHEARTED], [TRAIT_HARDDISMEMBER]",
					"Longshoreman" = "[TRAIT_STEELHEARTED]",
				),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
				"Gang" = list("Gang Rontz Ratz", "Gang Blortz Volves", "Neverminde"),
				"Goon" = list(
					"Frypan" = "",
					"Knuckles" = "",
					"Navaja" = "",
					"Bare Hands" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Miscreant" = list(
					"Stone Sling" = "",
					"Magic Bricks" = "[TRAIT_ARCYNE_T1]",
					"Lockpicking Equipment" = "[TRAIT_LIGHT_STEP]",
				),
				"Muscle" = list(
					"Hands-On" = "[TRAIT_BIGGUY], [TRAIT_CIVILIZEDBARBARIAN]",
					"Big Axe" = "",
					"Big Stick" = "",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/witch)
			return list(
				"Powers" = list(
					"Old Magick" = "[TRAIT_ARCYNE_T2]",
					"Godsblood" = "",
					"Mystagogue" = "[TRAIT_ARCYNE_T2] if old",
				),
				"Second skin" = list("Zad", "Cat", "Cat (Black)", "Bat", "Cabbit", "Small Rous", "Lesser Venard", "Lesser Volf", "Frog"),
				"Hats" = list("Witch Hat", "Witch Hat (Old)", "None"),
				"Patron" = list(
					"Zizo, Matthios, Graggar or Baotha" = "[TRAIT_HERESIARCH]",
				),
			)
		if(/datum/outfit/job/roguetown/adventurer/yoruku)
			return list(
				"Weapon" = list("Tanto", "Kodachi"),
				"Masks" = list("Oni", "Kitsune"),
			)
		if(/datum/outfit/job/roguetown/assassin/hitman, /datum/outfit/job/roguetown/assassin/poisoner)
			return list(
				"Reputation" = list(
					"I am a notorious criminal" = "[TRAIT_KNOWNCRIMINAL]",
					"I am a nobody" = "",
				),
			)
		if(/datum/outfit/job/roguetown/assassin/ranger)
			return list(
				"Weapon" = list("Yew Longbow", "Crossbow"),
				"Reputation" = list(
					"I am a notorious criminal" = "[TRAIT_KNOWNCRIMINAL]",
					"I am a nobody" = "",
				),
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
				"Path" = list(
					"Chosen of Matthios" = "[TRAIT_HEAVYARMOR]",
					"Golden Serpent" = "[TRAIT_CYCLOPS_RIGHT], [TRAIT_IGNOREDAMAGESLOWDOWN], [TRAIT_WEAPONLESS], [TRAIT_BADTRAINER], [TRAIT_BLOOD_RESISTANCE]",
				),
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
				"Armor" = list(
					"Light Armor" = "[TRAIT_DODGEEXPERT]",
					"Medium Armor" = "[TRAIT_MEDIUMARMOR]",
				),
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
		if(/datum/outfit/job/roguetown/chaplain)
			return list(
				"Age" = list(
					"Old" = "[TRAIT_STEELHEARTED]",
				),
				"Patron" = list(
					"Astrata" = "[TRAIT_STEELHEARTED]",
					"Noc" = "[TRAIT_ARCYNE_T1]",
					"Abyssor" = "[TRAIT_WATERBREATHING]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE], [TRAIT_GRAVEROBBER]",
					"Malum" = "[TRAIT_SMITHING_EXPERT]",
					"Ravox" = "[TRAIT_STEELHEARTED]",
					"Dendor" = "[TRAIT_HOMESTEAD_EXPERT], [TRAIT_OUTDOORSMAN], [TRAIT_WOODWALKER]",
					"Eora" = "[TRAIT_BEAUTIFUL]",
				),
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
				"Weapon" = list(
					"Abboteer - Master Pugilist, Weaponless Oath & No Malus" = "[TRAIT_IGNOREDAMAGESLOWDOWN], [TRAIT_CRITICAL_RESISTANCE], [TRAIT_WEAPONLESS], [TRAIT_STRONGBITE]",
					"Pugilist - Master Athletics, Pain Resistance" = "[TRAIT_IGNOREDAMAGESLOWDOWN], [TRAIT_CRITICAL_RESISTANCE]",
					"Quarterstaff - Expert Polearms, +I PER / +I INT" = "",
				),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
				"Pugilist weapons" = list("Katar", "Knuckledusters"),
				"Flaw" = list(
					"Alcoholic" = "[TRAIT_DRUNK_HEALING]",
				),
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
				"Weapons" = list(
					"Greatsword - +2 STR / +1 SPD / -3 CON" = "[TRAIT_MEDIUMARMOR]",
					"Grand Mace - +2 STR / +1 SPD / -3 CON" = "[TRAIT_MEDIUMARMOR]",
					"Spear + Shield - +2 PER / +1 STR / -1 CON" = "[TRAIT_MEDIUMARMOR]",
					"Bardiche - +2 PER / +1 STR / -1 CON" = "[TRAIT_MEDIUMARMOR]",
					"Mace + Shield - +3 WIL / HEAVY ARMOR" = "[TRAIT_HEAVYARMOR]",
					"Warhammer + Shield - +3 WIL / HEAVY ARMOR" = "[TRAIT_HEAVYARMOR]",
				),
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
		if(/datum/outfit/job/roguetown/heartfelt/retinue/jester)
			return list(
				"Random trait" = list(
					"One of the following" = "[TRAIT_EMPATH] or [TRAIT_STEELHEARTED] (equal chance)",
				),
			)
		if(/datum/outfit/job/roguetown/heartfelt/retinue/squire)
			return list(
				"Weapon" = list("Sword & Shield", "Mace & Shield", "Spear & Shield", "Crossbow", "Bow"),
				"Helmet" = list("Etruscan Bascinet", "Visored Sallet", "Snouted Visored Sallet", "Slitted Kettle", "Simple Helmet", "Kettle Helmet", "Sallet Helmet", "Winged Helmet"),
			)
		if(/datum/outfit/job/roguetown/homesteader)
			return list(
				"Stat packs" = list("Agile - SPD +2, CON +1, STR -1, WIL -1", "Bookworm - INT +1, PER +2, WIL +2, STR -2, CON -2", "Toned - STR +1, CON +1, WIL +1, INT -1", "All-Rounded - No Changes"),
				"Profession sets" = list(
					"Physiker Set" = "",
					"Provider Set" = "",
					"Prospector Set" = "",
					"Blacksmith Set" = "",
					"Craftsman Set" = "[TRAIT_MASTER_CARPENTER], [TRAIT_MASTER_MASON]",
					"Hunter Set" = "",
					"Fisher Set" = "",
					"Tailor Set" = "",
					"Scribe Set" = "",
				),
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
		if(/datum/outfit/job/roguetown/magician/basic)
			return list(
				"Age" = list(
					"Old" = "[TRAIT_ARCYNE_SAGE]",
				),
				"Patron" = list(
					"Zizo, Matthios, Graggar or Baotha" = "[TRAIT_HERESIARCH]",
				),
			)
		if(/datum/outfit/job/roguetown/manorguard/cavalry)
			return list(
				"Weapon" = list("Bardiche", "Sword & Shield"),
				"Armor" = list("Brigandine Set", "Maille Set"),
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "Winged Helmet", "Skull Cap", "Iron Aventailed Bascinet", "None"),
			)
		if(/datum/outfit/job/roguetown/manorguard/dragoon)
			return list(
				"Weapon" = list(
					"Pistoleer" = "[TRAIT_EQUESTRIAN]",
					"Fusilier" = "[TRAIT_MEDIUMARMOR]",
					"Picket (Blunderbuss)" = "[TRAIT_MEDIUMARMOR]",
				),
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
				"Armor" = list(
					"Light Armor" = "[TRAIT_DODGEEXPERT]",
					"Medium Armor" = "[TRAIT_MEDIUMARMOR]",
				),
				"Helmet" = list("Simple Helmet", "Kettle Helmet", "Bascinet Helmet", "Sallet Helmet", "Winged Helmet", "Skull Cap", "None"),
			)
		if(/datum/outfit/job/roguetown/manorguard/standard_bearer)
			return list(
				"Weapon" = list("Pike", "Poleaxe"),
			)
		if(/datum/outfit/job/roguetown/martyr/basic)
			return list(
				"Helmet" = list("Holy Silver Bascinet", "Holy Silver Armet", "Holy Silver Barbute"),
				"Boons" = list(
					"Endurance" = "[TRAIT_HARDDISMEMBER]",
					"Indefatigable" = "[TRAIT_BREADY]",
					"Hollow" = "[TRAIT_ANTIMAGIC], [TRAIT_SPELLCOCKBLOCK], [TRAIT_COUNTERCOUNTERSPELL]",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/atgervishaman)
			return list(
				"Ritual weapon" = list(
					"Claws" = "[TRAIT_DUALWIELDER]",
					"Pure Unarmed" = "[TRAIT_IGNOREDAMAGESLOWDOWN], [TRAIT_WEAPONLESS]",
				),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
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
				"Trades" = list(
					"Town Physician" = "[TRAIT_MEDICINE_EXPERT], [TRAIT_ALCHEMY_EXPERT]",
					"Farmer" = "[TRAIT_SURVIVAL_EXPERT]",
					"Tailor" = "[TRAIT_SEWING_EXPERT]",
					"Laborer" = "[TRAIT_SMITHING_EXPERT]",
					"Merchant" = "[TRAIT_SEEPRICES]",
					"Levy" = "",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/crocs)
			return list(
				"Weapon" = list("Sabre", "Shotel", "Aruval", "Hooksword", "Falx", "Greatsabre", "Thrusting Longsword", "Kriegmesser", "Whip", "Urumi", "Bardiche", "Spined Greatflail - 12 STR MIN", "Hefty Greatflail - 13 STR MIN"),
				"Riding" = list(
					"I'm a spider-rider" = "[TRAIT_SPIDERBORN]",
					"I'm a foot-soldier" = "",
				),
				"Helmets" = list("Full Chain Coif + Mantle", "Smiling Bascinet", "Winged Armet"),
				"Character" = list(
					"Female" = "[TRAIT_DEATHBYSNUSNU], [TRAIT_NUTCRACKER]",
					"Old" = "[TRAIT_GOODLOVER]",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/crocsass)
			return list(
				"Weapon" = list(
					"Slurbow" = "",
					"Shortbow" = "",
					"Dual Daggers" = "[TRAIT_DUALWIELDER]",
					"Dual Hookswords" = "[TRAIT_DUALWIELDER]",
					"Dual Falx" = "[TRAIT_DUALWIELDER]",
					"Dual Shotel" = "[TRAIT_DUALWIELDER]",
					"Dual Whips - 10 STR Min" = "[TRAIT_DUALWIELDER]",
					"Dual Urumi - 10 STR Min" = "[TRAIT_DUALWIELDER]",
				),
				"Riding" = list(
					"I'm a spider-rider" = "[TRAIT_SPIDERBORN]",
					"I'm a foot-soldier" = "",
				),
				"Helmets" = list("Full Chain Coif + Mantle", "Smiling Bascinet"),
				"Character" = list(
					"Female" = "[TRAIT_DEATHBYSNUSNU], [TRAIT_NUTCRACKER]",
					"Middle-aged" = "[TRAIT_GOODLOVER]",
					"Old" = "[TRAIT_GOODLOVER], [TRAIT_BEAUTIFUL]",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/desert_rider)
			return list(
				"Weapon" = list("Mace and Shield", "Shamshir and Shield", "Spear and Shield", "Axe and Shield"),
			)
		if(/datum/outfit/job/roguetown/mercenary/desert_rider_zeybek)
			return list(
				"Weapon" = list("Shamshir and Javelin", "Whips and Knives", "Recurve Bow"),
			)
		if(/datum/outfit/job/roguetown/mercenary/ferentia_crossbowman, /datum/outfit/job/roguetown/mercenary/grenzelhoft_crossbowman)
			return list(
				"Armor" = list("Light Brigandine", "Studded Leather Vest"),
			)
		if(/datum/outfit/job/roguetown/mercenary/ferentia_longbowman)
			return list(
				"Sidearm" = list("Axe", "Dagger"),
			)
		if(/datum/outfit/job/roguetown/mercenary/ferentia_sellblade)
			return list(
				"Weapon" = list("Rapier", "Dagger", "Kriegmesser", "Longsword"),
			)
		if(/datum/outfit/job/roguetown/mercenary/ferentia_sellknight)
			return list(
				"Weapon" = list(
					"Greatsword" = "[TRAIT_HEAVYARMOR]",
					"Longsword & Shield" = "[TRAIT_HEAVYARMOR]",
					"Rapier & Buckler - +SPD/PER, -STR/CON" = "[TRAIT_MEDIUMARMOR]",
					"Axe & Shield" = "[TRAIT_HEAVYARMOR]",
					"Warhammer & Shield" = "[TRAIT_HEAVYARMOR]",
					"Flail & Shield" = "[TRAIT_HEAVYARMOR]",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/ferentia_sellspear)
			return list(
				"Weapon" = list("Halberd", "Partizan", "Lucerne", "Billhook", "Greatflail - +STR, -SPD"),
			)
		if(/datum/outfit/job/roguetown/mercenary/ferentia_thug)
			return list(
				"Weapon" = list(
					"Mace" = "",
					"Warhammer" = "",
					"WHO NEEDS A CLUB? I HAVE MY HANDS!" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Technique" = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff"),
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
				"Classes" = list(
					"Gronn Kheshig - 'Elite Cavalry'" = "[TRAIT_MEDIUMARMOR]",
					"Aavar - 'Authentic Steppesman'" = "[TRAIT_DODGEEXPERT]",
					"Hammerhold - 'Drakkynborne'" = "[TRAIT_MEDIUMARMOR]",
				),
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
				"Archetype" = list(
					"Leðurháls - Byrine Grunt" = "[TRAIT_MEDIUMARMOR]",
					"Skemmdarvargur - Ravager" = "[TRAIT_DODGEEXPERT]",
				),
				"Weapon" = list(
					"Handclaws" = "",
					"Dual Handaxes" = "[TRAIT_DUALWIELDER]",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/hangyaku)
			return list(
				"Weapon" = list("Sword (Ssangsudo) + Bow", "Mace (Kanabo)", "Spear (Naginata)", "Greatsword (Nodachi)"),
				"Armor" = list(
					"Heavy Armor" = "[TRAIT_HEAVYARMOR]",
					"Medium Armor" = "[TRAIT_MEDIUMARMOR]",
				),
				"Masks" = list("Full Mask", "Half-Mask"),
			)
		if(/datum/outfit/job/roguetown/mercenary/routier)
			return list(
				"Archetype" = list(
					"Swordsman" = "[TRAIT_HEAVYARMOR] if your species allows it",
					"Macebearer" = "[TRAIT_HEAVYARMOR] if your species allows it",
					"Flailman" = "[TRAIT_HEAVYARMOR] if your species allows it",
					"Lancer" = "[TRAIT_HEAVYARMOR] if your species allows it",
					"Arbalester" = "",
					"Fencer" = "[TRAIT_HEAVYARMOR] if your species allows it",
				),
				"Armor" = list("Light Brigandine", "Studded Leather Vest"),
			)
		if(/datum/outfit/job/roguetown/mercenary/steppesman)
			return list(
				"Plastunsky weapon" = list("Lándzsa", "Flail"),
				"Archetype" = list(
					"Starshina - Saber Veteran" = "[TRAIT_MEDIUMARMOR]",
					"Obyvatel' - Elite Sapper" = "[TRAIT_MEDIUMARMOR]",
					"Gromoverzhets - Pálya Sapper" = "",
					"Zastrel'shchik - Light Archer" = "[TRAIT_DODGEEXPERT]",
					"Plastunsky - Light Infantry" = "[TRAIT_DODGEEXPERT], [TRAIT_OUTDOORSMAN]",
				),
			)
		if(/datum/outfit/job/roguetown/mercenary/warscholar_pontifex)
			return list(
				"Path" = list("Path of War", "Path of Control", "Path of Shadows", "Path of Survival"),
			)
		if(/datum/outfit/job/roguetown/monk/basic)
			return list(
				"Age" = list(
					"Old" = "[TRAIT_STEELHEARTED]",
				),
				"Patron" = list(
					"Astrata" = "[TRAIT_STEELHEARTED]",
					"Noc" = "[TRAIT_ARCYNE_T1]",
					"Abyssor" = "[TRAIT_WATERBREATHING]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE], [TRAIT_GRAVEROBBER]",
					"Malum" = "[TRAIT_SMITHING_EXPERT]",
					"Ravox" = "[TRAIT_STEELHEARTED]",
					"Pestra" = "[TRAIT_NOSTINK], [TRAIT_MEDICINE_EXPERT]",
					"Eora" = "[TRAIT_BEAUTIFUL], [TRAIT_EMPATH], [TRAIT_EORAN_SERENE]",
				),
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
				"Weapons" = list(
					"Blessed Psydonic Handmace" = "",
					"Daybreak (Whip)" = "",
					"Blessed Psydonic Shortsword" = "",
					"Blessed Abboteer Gloves" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Sect" = list(
					"MIND - Keen Ears & Cicerone" = "[TRAIT_KEENEARS], [TRAIT_CICERONE]",
					"MATTER - Extra Coinage & Financial Acumen" = "[TRAIT_SEEPRICES]",
				),
			)
		if(/datum/outfit/job/roguetown/puritan/inspector)
			return list(
				"Weapon" = list(
					"Slurbow" = "",
					"Sauterelle - Big and Strong" = "",
					"Arquebus Pistol" = "[TRAIT_FUSILIER]",
					"Relic, 'Providence' (Siegebow)" = "",
				),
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
				"Armor" = list(
					"Light Armor" = "[TRAIT_DODGEEXPERT]",
					"Medium Armor" = "[TRAIT_MEDIUMARMOR]",
				),
			)
		if(/datum/outfit/job/roguetown/sergeant/sergeant)
			return list(
				"Helmet" = list("Standard", "Snouted", "Volf-Face"),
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
				"Ravox replaces Longsword" = list(
					"Censure" = "",
					"Arbiter" = "[TRAIT_CIVILIZEDBARBARIAN]",
					"Duel Settler" = "",
				),
				"Eora replaces Longsword" = list(
					"The Heartstring" = "",
					"Close Caress" = "[TRAIT_CIVILIZEDBARBARIAN]",
					"Harp Bow (long)" = "",
					"Harp Bow (short)" = "",
				),
				"Abyssor replaces Battle Axe" = list(
					"Tidecleaver" = "",
					"Barotrauma" = "[TRAIT_CIVILIZEDBARBARIAN]",
				),
				"Patron" = list(
					"Dendor" = "[TRAIT_SURVIVAL_EXPERT], [TRAIT_EXPERT_HUNTER], [TRAIT_LONGSTRIDER]",
					"Noc" = "[TRAIT_ALCHEMY_EXPERT]",
					"Abyssor" = "[TRAIT_WATERBREATHING]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE]",
					"Pestra" = "[TRAIT_NOSTINK], [TRAIT_MEDICINE_EXPERT]",
					"Eora" = "[TRAIT_BEAUTIFUL], [TRAIT_EMPATH]",
					"Malum" = "[TRAIT_SMITHING_EXPERT]",
				),
			)
		if(/datum/outfit/job/roguetown/templar/maris)
			return list(
				"Vow" = list(
					"Vow of the Tide | +2SPD, Dodge Expert" = "[TRAIT_DODGEEXPERT]",
					"Vow of the Depths | +2STR, Blood Resistance" = "[TRAIT_BLOOD_RESISTANCE]",
				),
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
		if(/datum/outfit/job/roguetown/ukj_dark_chaplain)
			return list(
				"Path" = list("Path of the Preacher", "Path of the Shepard"),
			)
		if(/datum/outfit/job/roguetown/ukj_dark_itinerant)
			return list(
				"Helmet" = list("Pigface Bascinet", "Savoyard Helmet", "Barred Helmet", "Bucket Helmet", "Knight Helmet", "Visored Sallet", "Snouted Visored Sallet", "Armet", "Snouted Armet", "Hounskull Bascinet", "Roundface Bascinet", "Snouted Roundface Bascinet", "Etruscan Bascinet", "Slitted Kettle", "Froggemund Helmet", "Volf-Plate Helm", "None"),
				"Armor" = list("Brigandine", "Coat of Plates", "Steel Cuirass", "Fluted Cuirass"),
				"Cloak" = list("Surcoat", "Tabard", "Jupon"),
				"Weapon" = list("Greatsword", "Flamberge", "Zweihander", "Kriegsmesser", "Great Mace", "Partizan", "Glaive", "Mace", "Longsword + Shield", "Greataxe", "Warhammer + Shield", "Battle Axe"),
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
				"Retirement" = list(
					"Pursue Homesteading" = "[TRAIT_HOMESTEAD_EXPERT]",
					"Dabble in Artisan Smithing" = "[TRAIT_SMITHING_EXPERT]",
					"Write an autobiography" = "[TRAIT_GOODWRITER]",
					"Keep up with your old regimen" = "",
				),
			)
		if(/datum/outfit/job/roguetown/vet/calvaryman)
			return list(
				"Weapon" = list("Sword + Recurve Bow", "Axe + Crossbow", "Spear + Shield"),
				"Retirement" = list(
					"Pursue Homesteading" = "[TRAIT_HOMESTEAD_EXPERT]",
					"Dabble in Artisan Smithing" = "[TRAIT_SMITHING_EXPERT]",
					"Write an autobiography" = "[TRAIT_GOODWRITER]",
					"Keep up with your old regimen" = "",
				),
			)
		if(/datum/outfit/job/roguetown/vet/footman)
			return list(
				"Weapon" = list("Halberd and Sword", "Spear and Shield", "Warhammer and Shield"),
				"Retirement" = list(
					"Pursue Homesteading" = "[TRAIT_HOMESTEAD_EXPERT]",
					"Dabble in Artisan Smithing" = "[TRAIT_SMITHING_EXPERT]",
					"Write an autobiography" = "[TRAIT_GOODWRITER]",
					"Keep up with your old regimen" = "",
				),
			)
		if(/datum/outfit/job/roguetown/vet/merc)
			return list(
				"Weapon" = list("Zweihander", "Halberd"),
				"Retirement" = list(
					"Pursue Homesteading" = "[TRAIT_HOMESTEAD_EXPERT]",
					"Dabble in Artisan Smithing" = "[TRAIT_SMITHING_EXPERT]",
					"Write an autobiography" = "[TRAIT_GOODWRITER]",
					"Keep up with your old regimen" = "",
				),
			)
		if(/datum/outfit/job/roguetown/vet/scout)
			return list(
				"Weapon" = list("Longbow", "Sling", "Crossbow"),
				"Retirement" = list(
					"Pursue Homesteading" = "[TRAIT_HOMESTEAD_EXPERT]",
					"Dabble in Artisan Smithing" = "[TRAIT_SMITHING_EXPERT]",
					"Write an autobiography" = "[TRAIT_GOODWRITER]",
					"Keep up with your old regimen" = "",
				),
			)
		if(/datum/outfit/job/roguetown/vet/spy)
			return list(
				"Retirement" = list(
					"Pursue Homesteading" = "[TRAIT_HOMESTEAD_EXPERT]",
					"Dabble in Artisan Smithing" = "[TRAIT_SMITHING_EXPERT]",
					"Write an autobiography" = "[TRAIT_GOODWRITER]",
					"Keep up with your old regimen" = "",
				),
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
				"Fighting style" = list(
					"Unarmed Master" = "[TRAIT_CIVILIZEDBARBARIAN]",
					"Martial Expert" = "",
				),
				"Unarmed Master" = list(
					"Katar" = "",
					"Knuckledusters" = "",
					"Punch Dagger" = "",
					"FISTS ONLY, NO WEAPONS EVER" = "[TRAIT_WEAPONLESS]",
				),
				"Martial Expert" = list("Greatsword", "HUNK OF IRON", "Battle Axe", "Grand Mace", "Grand Maul, 15 STR MIN", "SAWTOOTHED SLABSWORD", "Falx"),
				"Martial sidearm" = list(
					"An Arming Sword" = "",
					"An Axe" = "[TRAIT_DUALWIELDER] with Battle Axe",
					"Mace" = "",
				),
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
				"Patron" = list(
					"Zizo" = "[TRAIT_GRAVEROBBER]",
					"Abyssor" = "[TRAIT_WATERBREATHING]",
					"Dendor" = "[TRAIT_LONGSTRIDER]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE]",
					"Pestra" = "[TRAIT_NOSTINK], [TRAIT_ALCHEMY_EXPERT]",
					"Eora" = "[TRAIT_BEAUTIFUL], [TRAIT_EMPATH]",
					"Noc" = "[TRAIT_ALCHEMY_EXPERT]",
					"Malum" = "[TRAIT_SMITHING_EXPERT]",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/hereticmonk)
			return list(
				"Weapon" = list(
					"Unarmed" = "[TRAIT_CIVILIZEDBARBARIAN]",
					"Glaive" = "",
					"Quarterstaff" = "",
					"Sword" = "",
					"Faith" = "[TRAIT_HOMESTEAD_EXPERT]",
				),
				"Patron" = list(
					"Zizo" = "[TRAIT_GRAVEROBBER]",
					"Abyssor" = "[TRAIT_WATERBREATHING]",
					"Dendor" = "[TRAIT_LONGSTRIDER]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE]",
					"Pestra" = "[TRAIT_NOSTINK]",
					"Eora" = "[TRAIT_BEAUTIFUL], [TRAIT_EMPATH]",
					"Malum" = "[TRAIT_SMITHING_EXPERT]",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/hereticspy)
			return list(
				"Weapon" = list("Daggers", "Rapier", "Sabre", "Whip", "Bow", "Crossbow", "Slurbow", "Urumi"),
				"Attire" = list("Traditionalist", "Orthodoxist", "Reformist"),
				"Patron" = list(
					"Zizo" = "[TRAIT_GRAVEROBBER]",
					"Abyssor" = "[TRAIT_WATERBREATHING]",
					"Dendor" = "[TRAIT_LONGSTRIDER]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE]",
					"Pestra" = "[TRAIT_NOSTINK], [TRAIT_ALCHEMY_EXPERT]",
					"Eora" = "[TRAIT_BEAUTIFUL], [TRAIT_EMPATH]",
					"Noc" = "[TRAIT_ALCHEMY_EXPERT]",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/lunacyembracer)
			return list(
				"Patron" = list(
					"Graggar" = "[TRAIT_NOSTINK]",
					"Zizo" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE], [TRAIT_GRAVEROBBER]",
					"Baotha" = "[TRAIT_GOODLOVER], [TRAIT_ALCHEMY_EXPERT], [TRAIT_RITUALIST]",
					"Dendor" = "[TRAIT_RITUALIST]",
					"Noc" = "[TRAIT_ALCHEMY_EXPERT]",
					"Abyssor" = "[TRAIT_WATERBREATHING], [TRAIT_RITUALIST]",
					"Necra" = "[TRAIT_NOSTINK], [TRAIT_SOUL_EXAMINE]",
					"Pestra" = "[TRAIT_NOSTINK], [TRAIT_ALCHEMY_EXPERT]",
					"Eora" = "[TRAIT_BEAUTIFUL], [TRAIT_EMPATH], [TRAIT_RITUALIST]",
					"Xylix" = "[TRAIT_RITUALIST]",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/mistwalker)
			return list(
				"Armor options" = list(
					"The Land. (Thick Blood, Enchanted Inks)" = "[TRAIT_BLOOD_RESISTANCE], [TRAIT_IGNOREDAMAGESLOWDOWN]",
					"The Forest. (Thick Blood, Ceremonial Robes)" = "[TRAIT_BLOOD_RESISTANCE], [TRAIT_IGNOREDAMAGESLOWDOWN]",
					"The River. (Dodge Expert, Ceremonial Robes)" = "[TRAIT_DODGEEXPERT]",
				),
				"Weapons" = list("Ssangsudo +1 STR +2 PER", "Kanabo +2 STR", "Naginata +1 STR +2 PER", "Hwando +1 SPD", "Kodachi +1 SPD", "Longbow +2 PER", "Nodachi +1 STR +2 PER"),
			)
		if(/datum/outfit/job/roguetown/wretch/outlaw)
			return list(
				"Weapon" = list("Rapier", "Sabre", "Parrying Dagger", "Whip", "Urumi"),
				"Ranged weapons" = list("Slurbow", "Crossbow"),
				"Specialization" = list(
					"Fleet-Footed" = "[TRAIT_LIGHT_STEP]",
					"Marksmanship" = "",
					"Athleticism" = "",
					"Night-Burglar" = "[TRAIT_DARKVISION]",
					"Master-Tracker" = "[TRAIT_PERFECT_TRACKER]",
					"Dualist" = "[TRAIT_DUALWIELDER], [TRAIT_DECEIVING_MEEKNESS]",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/plaguebearer)
			return list(
				"Weapon" = list(
					"A Poison Dagger" = "",
					"A Rapier and Agility" = "[TRAIT_DODGEEXPERT]",
				),
				"Additional weapons" = list("Archery", "Magic"),
			)
		if(/datum/outfit/job/roguetown/wretch/poacher)
			return list(
				"Fashion" = list("Cunning Archer", "Ruthless Hunter", "Unrelenting Beastslayer", "Disgraced Warden"),
				"Weapon" = list("Dagger", "Axe", "Sling", "My Bow Is Enough"),
			)
		if(/datum/outfit/job/roguetown/wretch/pyromaniac)
			return list(
				"Weapon" = list(
					"Archery" = "",
					"Crossbows" = "",
					"LET THERE BE FLAME!!!" = "",
					"BOMBS" = "[TRAIT_BOMBER_EXPERT]",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/spellsword)
			return list(
				"Weapon" = list("Longsword & Kite Shield", "Messer & Kite Shield", "Greatsword", "Flamberge"),
			)
		if(/datum/outfit/job/roguetown/wretch/vigilante)
			return list(
				"Archetype" = list(
					"The Watchman" = "[TRAIT_NOPAINSTUN]",
					"The Gadgeteer" = "",
					"I AM JUSTICE INCARNATE!!!" = "[TRAIT_MAGEARMOR], [TRAIT_DODGEEXPERT]",
				),
				"Watchman weapon" = list(
					"THE FISTS OF JUSTICE ARE UNISEX!" = "[TRAIT_CIVILIZEDBARBARIAN]",
					"JUSTICE DISPENSED THROUGH KNUCKLE AND BLADE!" = "",
				),
			)
		if(/datum/outfit/job/roguetown/wretch/wildwitch)
			return list(
				"Hats" = list("Witch Hat", "Witch Hat (Old)", "None"),
				"Powers" = list(
					"Occultist" = "Both [TRAIT_ARCYNE_T2] and [TRAIT_ARCYNE_T3] if old, Expert if middle-aged, Apprentice otherwise",
					"Spirit Caller" = "[TRAIT_RITUALIST]",
					"Fae Touched" = "[TRAIT_ARCYNE_T3], [TRAIT_RITUALIST]",
				),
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

// Guaranteed grants from the outfit, separate from the conditional menu summaries above.
/datum/class_preview/proc/outfit_traits(outfit_type)
	switch(outfit_type)
		if(/datum/outfit/job/roguetown/npc/goblin)
			return list(TRAIT_NOMOOD, TRAIT_NOHUNGER)
		if(/datum/outfit/job/roguetown/adventurer/drunkard)
			return list(TRAIT_CRACKHEAD)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/ballistiares, /datum/outfit/job/roguetown/greater_skeleton/lich/legionnaire)
			return list(TRAIT_MEDIUMARMOR)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/deathknight)
			return list(TRAIT_HEAVYARMOR, TRAIT_STRENGTH_UNCAPPED, TRAIT_NORUN, TRAIT_SELF_SUSTENANCE)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich/sapper)
			return list(TRAIT_HOMESTEAD_EXPERT, TRAIT_SMITHING_EXPERT, TRAIT_TRAINED_SMITH, TRAIT_SELF_SUSTENANCE, TRAIT_LEGENDARY_MINER)
		if(/datum/outfit/job/roguetown/guildmaster/basic)
			return list(TRAIT_MASTER_CARPENTER, TRAIT_MASTER_MASON)
		if(/datum/outfit/job/roguetown/herald, /datum/outfit/job/roguetown/templar/maris, /datum/outfit/job/roguetown/voice)
			return list(TRAIT_INK_AFFINITY)
		if(/datum/outfit/job/roguetown/mercenary/grenzelhoft_mage)
			return list(TRAIT_ARCYNE_T3)
		if(/datum/outfit/job/roguetown/prisoner_blacksmith)
			return list(TRAIT_TRAINED_SMITH)
		if(/datum/outfit/job/roguetown/prisoner_farmer)
			return list(TRAIT_SEEDKNOW, TRAIT_NOSTINK, TRAIT_LONGSTRIDER)
		if(/datum/outfit/job/roguetown/prisoner_hunter)
			return list(TRAIT_OUTDOORSMAN, TRAIT_DODGEEXPERT, TRAIT_WOODSMAN)
		if(/datum/outfit/job/roguetown/prisoner_miner)
			return list(TRAIT_DARKVISION, TRAIT_LEGENDARY_MINER)
		if(/datum/outfit/job/roguetown/prisoner_minstrel)
			return list(TRAIT_KEENEARS, TRAIT_GOODLOVER, TRAIT_EMPATH, TRAIT_BEAUTIFUL)
		if(/datum/outfit/job/roguetown/prisoner_towndoctor)
			return list(TRAIT_EMPATH)
		if(/datum/outfit/job/roguetown/prisoner_witch)
			return list(TRAIT_RITUALIST, TRAIT_DEATHSIGHT, TRAIT_WITCH, TRAIT_ARCYNE_T1)
		if(/datum/outfit/job/roguetown/prisoner_woodcutter)
			return list(TRAIT_BANDITCAMP)
		if(/datum/outfit/job/roguetown/greater_skeleton/necro)
			return list(TRAIT_OUTLAW, TRAIT_SHATTER_WEAKNESS, TRAIT_NOSLEEP)
		if(/datum/outfit/job/roguetown/greater_skeleton/lich)
			return list(TRAIT_OUTLAW, TRAIT_SHATTER_WEAKNESS, TRAIT_NOSLEEP, TRAIT_LICHLAIR)
		if(/datum/outfit/job/roguetown/prisonerr)
			return list(TRAIT_OUTLAW)
		if(/datum/outfit/job/roguetown/vagrant)
			return list(TRAIT_NOSTINK, TRAIT_NASTY_EATER)
		if(/datum/outfit/job/roguetown/lord)
			return list(TRAIT_NOBLE)
