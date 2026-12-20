/datum/advclass/wretch/buccaneer
	name = "Buccaneer"
	tutorial = "You are a swashbuckling pirate, once the dreaded scourge of the seas. Now that your crew has disbanded, you find yourself a lawless man adrift on an ocean of land. Pillage and plunder whatever spoils you see fit. Yo ho ho, booty awaits!"
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = RACES_ALL_KINDS
	outfit = /datum/outfit/job/roguetown/wretch/buccaneer
	cmode_music = 'sound/music/cmode/antag/combat_cutpurse.ogg'
	class_select_category = CLASS_CAT_ROGUE
	category_tags = list(CTAG_WRETCH)
	subclass_languages = list(/datum/language/abyssal)
	traits_applied = list(TRAIT_DODGEEXPERT, TRAIT_FUSILIER, TRAIT_DRUNK_HEALING)
	subclass_stats = list(
		STATKEY_STR = 1,
		STATKEY_SPD = 1,
		STATKEY_PER = 3
	)
	subclass_skills = list(
		/datum/skill/misc/tracking = SKILL_LEVEL_JOURNEYMAN, // Treasure maps, ahoy!
		/datum/skill/combat/firearms = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/swords = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN, // Drunken brawling.
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT, // Climb up to the crow's nest.
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
	)
	subclass_stashed_items = list(
		"Sewing Kit" = /obj/item/repair_kit,
		"Cannonball" = /obj/item/cannon_shell/cannonball,
		"Grapeshot" = /obj/item/cannon_shell/grapeshot,
		"Fuse" = /obj/item/cannon_fuse,
		"Oar" = /obj/item/rogueweapon/mace/oar
	)

/datum/outfit/job/roguetown/wretch/buccaneer/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	..()
	to_chat(H, span_warning("You are a swashbuckling pirate, once the dreaded scourge of the seas. Now that your crew has disbanded, you find yourself a lawless man adrift on an ocean of land. Pillage and plunder whatever spoils you see fit. Yo ho ho, booty awaits!"))
	mask = /obj/item/clothing/mask/rogue/eyepatch
	head = /obj/item/clothing/head/roguetown/helmet/tricorn/lucky
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
	armor = /obj/item/clothing/suit/roguetown/armor/leather/heavy
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson
	belt = /obj/item/storage/belt/rogue/leather
	gloves = /obj/item/clothing/gloves/roguetown/fingerless_leather
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced
	neck = /obj/item/clothing/neck/roguetown/leather
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy

	if(H.mind && !visualsOnly)
		var/subsubclass = list("Captain","Pirate", "Pistoleer", "Gunner", "Cannoneer")
		var/subsubclass_choice = input(H, "Who were you?", "A SAILOR'S LOT") as anything in subsubclass

		H.set_blindness(0)

		switch(subsubclass_choice)
			if("Captain") // No gun, decent stats for melee, command orders and a sabre.
				H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/retreat)
				H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/bolster)
				cloak = /obj/item/clothing/cloak/cape/blkknight
				l_hand = /obj/item/rogueweapon/sword/sabre
				H.change_stat(STATKEY_STR, 1)
				H.change_stat(STATKEY_CON, 2)
				H.change_stat(STATKEY_WIL, 2)
				H.change_stat(STATKEY_INT, 2)
				H.change_stat(STATKEY_PER, -2) // Total of +2 STR +2 CON +2 WIL +2 INT +1 SPR +1 PER. They don't get shit for armor, which balances them out.
				belt_contents = list(/obj/item/rope/chain = 1)
				backr = /obj/item/storage/backpack/rogue/satchel
				beltr = /obj/item/rogueweapon/scabbard/sword
				backpack_contents = list(
					/obj/item/storage/belt/rogue/pouch/coins/mid = 1,
					/obj/item/flashlight/flare/torch/lantern/prelit = 1,
					/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1,
				)
			if("Pirate") // The baseline. Arquebus pistol, expert gun skill, expert sword skill. Shitty sabre, and poor stats for melee combat.
				H.adjust_skillrank_up_to(/datum/skill/combat/firearms, SKILL_LEVEL_EXPERT, TRUE)
				beltl = /obj/item/gun/ballistic/firearm/arquebus_pistol
				l_hand = /obj/item/rogueweapon/sword/cutlass
				belt_contents = list(/obj/item/rope/chain = 1, /obj/item/powderflask = 1)
				backr = /obj/item/storage/backpack/rogue/satchel
				beltr = /obj/item/rogueweapon/scabbard/sword
				backpack_contents = list(
					/obj/item/quiver/bullet/lead,
					/obj/item/storage/belt/rogue/pouch/coins/poor = 1,
					/obj/item/flashlight/flare/torch/lantern/prelit = 1,
					/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1,
				)
			if("Pistoleer") // Four Arquebus pistols, expert gun skill, no melee weapon.
				H.adjust_skillrank_up_to(/datum/skill/combat/firearms, SKILL_LEVEL_EXPERT, TRUE)
				beltl = /obj/item/gun/ballistic/firearm/arquebus_pistol
				beltr = /obj/item/gun/ballistic/firearm/arquebus_pistol
				l_hand = /obj/item/gun/ballistic/firearm/arquebus_pistol
				r_hand = /obj/item/gun/ballistic/firearm/arquebus_pistol
				H.change_stat(STATKEY_CON, -1)
				H.change_stat(STATKEY_WIL, -1)
				belt_contents = list(/obj/item/rope/chain = 1, /obj/item/powderflask = 1, /obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1)
				backr = /obj/item/storage/backpack/rogue/satchel
				backl = /obj/item/storage/backpack/rogue/backpack
				backpack_contents = list(
					/obj/item/quiver/bullet/lead = 4,
					/obj/item/storage/belt/rogue/pouch/coins/poor = 1,
					/obj/item/flashlight/flare/torch/lantern/prelit = 1,

				)
			if("Gunner") // Better gun skill, worse gun (two-handed), worse melee.
				H.adjust_skillrank_up_to(/datum/skill/combat/firearms, SKILL_LEVEL_EXPERT, TRUE)
				backl = /obj/item/gun/ballistic/firearm/arquebus
				l_hand = /obj/item/rogueweapon/sword/cutlass
				belt_contents = list(/obj/item/rope/chain = 1, /obj/item/powderflask = 1)
				backr = /obj/item/storage/backpack/rogue/satchel
				beltr = /obj/item/rogueweapon/scabbard/sword
				backpack_contents = list(
					/obj/item/quiver/bullet/lead,
					/obj/item/storage/belt/rogue/pouch/coins/poor = 1,
					/obj/item/flashlight/flare/torch/lantern/prelit = 1,
					/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1,
				)
			if("Cannoneer") // No skills for melee or for ranged, but you get a big-ass cannon.
				l_hand = /obj/item/rogueweapon/sword/cutlass
				beltl = /obj/item/flashlight/flare/torch/lantern/prelit
				backr = /obj/item/rogueweapon/woodstaff/quarterstaff/bombard_sponge
				belt_contents = list(/obj/item/rope/chain = 1, /obj/item/powderflask = 1)
				backl = /obj/item/storage/backpack/rogue/backpack
				beltr = /obj/item/rogueweapon/scabbard/sword
				backpack_contents = list(
					/obj/item/cannon_shell/cannonball = 1,
					/obj/item/cannon_shell/grapeshot = 1,
					/obj/item/cannon_fuse = 3,
					/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1,
				)
				place_cannon(H)

		wretch_select_bounty(H)

/datum/outfit/job/roguetown/wretch/buccaneer/proc/place_cannon(mob/living/carbon/human/H)
	for(var/distance in 1 to 2)
		for(var/turf/open/placement in oview(distance, H))
			if(isgroundlessturf(placement) || is_blocked_turf(placement))
				continue
			new /obj/structure/cannon(placement)
			return
	to_chat(H, span_notice("There is no room for my cannon here."))
