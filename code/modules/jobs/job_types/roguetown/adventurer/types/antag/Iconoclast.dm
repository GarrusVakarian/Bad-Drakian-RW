/datum/advclass/iconoclast //Support Cleric, Heavy armor, unarmed, miracles.
	name = "Iconoclast"
	tutorial = "Trained by an Ecclesial sect, you uphold the Ideological purity of the Matthian Creed. Take from the wealthy, give to the worthless, empower. They will look up to you, in search of the God of Robbery's guidance. Be their light in the dark."
	extra_context = "Chosen of Matthios gives you weapon skills and as well access to HEAVY ARMOR training. Golden Serpent is limited to his fists (cannot even use shields nor punch weapons) and is forced to have BRONZE ARM / MISSING EYE."
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = ALL_BUT_BLOODLESS //Addition of Golden Serpent makes this class inelligible for bloodless races.
	outfit = /datum/outfit/job/roguetown/bandit/iconoclast
	category_tags = list(CTAG_BANDIT)
	maximum_possible_slots = 1 // We only want one of these.
	traits_applied = list(TRAIT_CIVILIZEDBARBARIAN, TRAIT_RITUALIST)
	subclass_stats = list(
		STATKEY_STR = 2, // LETS WRASSLE
		STATKEY_WIL = 2, // This is our Go Big stat, we want lots of stamina for miracles and WRASSLIN.
		STATKEY_LCK = 2,
		STATKEY_CON = 2
	)
	subclass_skills = list(
		/datum/skill/combat/maces = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/magic/holy = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/unarmed = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/carpentry = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/sewing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/medicine = SKILL_LEVEL_JOURNEYMAN, // We can substitute for a sawbones, but aren't as good and dont have access to surgical tools
		/datum/skill/misc/athletics = SKILL_LEVEL_MASTER, // We are the True Mathlete
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)
	cmode_music = 'sound/music/Iconoclast.ogg'

/datum/outfit/job/roguetown/bandit/iconoclast
	r_hand = /obj/item/rogueweapon/woodstaff
	head = /obj/item/clothing/head/roguetown/roguehood
	armor = /obj/item/clothing/suit/roguetown/armor/plate
	beltr = /obj/item/rogueweapon/katar
	shirt = /obj/item/clothing/suit/roguetown/shirt/shortshirt/random
	shoes = /obj/item/clothing/shoes/roguetown/shortboots
	cloak = /obj/item/clothing/cloak/raincloak/furcloak/brown

/datum/outfit/job/roguetown/bandit/iconoclast/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	..()
	belt = /obj/item/storage/belt/rogue/leather
	pants = /obj/item/clothing/under/roguetown/trou/leather
	backr = /obj/item/storage/backpack/rogue/satchel
	backpack_contents = list(
		/obj/item/needle/thorn = 1,
		/obj/item/natural/cloth = 1,
		/obj/item/flashlight/flare/torch = 1,
		/obj/item/ritechalk = 1,
	)
	id = /obj/item/mattcoin
	if(visualsOnly)
		return
	if(!(istype(H.patron, /datum/patron/inhumen/matthios)))
		to_chat(H, span_warning("Matthios embraces me.. I must uphold his creed. I am his light in the darkness."))
		H.set_patron(/datum/patron/inhumen/matthios)
	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE) // Starts off maxed out.
	var/list/subtype = list("Chosen of Matthios", "Golden Serpent")
	if(H.mind)
		var/subtype_choice = "Chosen of Matthios"
		if(H.client)
			subtype_choice = input(H, "Choose your path.", "TAKE UP ARMS") as anything in subtype
		if(!(subtype_choice in subtype) || !H.client || (subtype_choice == "Golden Serpent" && !H.can_fit_starting_prosthetic(/obj/item/bodypart/l_arm/prosthetic/bronzeleft/fitted)))
			subtype_choice = "Chosen of Matthios"
		H.set_blindness(0)
		switch(subtype_choice)
			if("Chosen of Matthios")
				if(H.client)
					var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP ARMS") as null|anything in list("Quarterstaff", "Longsword")
					if(QDELETED(H))
						return
					if(H.client && weapon_choice == "Longsword")
						r_hand = /obj/item/rogueweapon/sword/long
						beltl = /obj/item/rogueweapon/scabbard/sword
				ADD_TRAIT(H, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
				H.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_JOURNEYMAN, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/shields, SKILL_LEVEL_EXPERT, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/polearms, SKILL_LEVEL_JOURNEYMAN, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_MASTER, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/whipsflails, SKILL_LEVEL_MASTER, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/magic/holy, SKILL_LEVEL_MASTER, TRUE)
			if("Golden Serpent") // Pure Pugilist no dodge expert, and unable to use any and all kind of weapons PURE UNARMED.
				r_hand = null
				beltr = null
				cloak = null
				head = /obj/item/clothing/head/roguetown/headband/monk
				mask = /obj/item/clothing/mask/rogue/eyepatch
				wrists = /obj/item/clothing/wrists/roguetown/bracers/cloth/monk
				gloves = /obj/item/clothing/gloves/roguetown/bandages/weighted
				armor = /obj/item/clothing/suit/roguetown/armor/regenerating/skin/body/goldenserpent
				shirt = /obj/item/clothing/suit/roguetown/shirt/robe/monk/holy
				var/obj/effect/proc_holder/spell/raze = H.mind.get_spell(/obj/effect/proc_holder/spell/invoked/raze)
				if(istype(raze))
					H.mind.RemoveSpell(raze)
				H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/mending/lesser)
				H.mind.AddSpell(new /obj/effect/proc_holder/spell/self/skulduggery)
				ADD_TRAIT(H, TRAIT_CYCLOPS_RIGHT, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_WEAPONLESS, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_BADTRAINER, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_CIVILIZEDBARBARIAN, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_BLOOD_RESISTANCE, TRAIT_GENERIC)
				H.adjust_skillrank_up_to(/datum/skill/combat/wrestling, SKILL_LEVEL_MASTER, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/unarmed, SKILL_LEVEL_LEGENDARY, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/misc/sneaking, SKILL_LEVEL_EXPERT, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/misc/lockpicking, SKILL_LEVEL_EXPERT, TRUE)
				H.change_stat(STATKEY_CON, 2)
				H.change_stat(STATKEY_LCK, -2)
				var/techniques = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff")
				var/technique_choice = input(H, "Choose your TECHNIQUE.", "TOSS THEM.") as anything in techniques
				switch(technique_choice)
					if("Dropkick - Pushback + Extra Damage")
						H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/dropkick)
					if("Chokeslam - Stamina Damage")
						H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/chokeslam)
					if("Stunner - Dazed Debuff")
						H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/stunner)
					if("Headbutt - Vulnerable Debuff")
						H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/headbutt)
				H.fit_starting_prosthetic(/obj/item/bodypart/l_arm/prosthetic/bronzeleft/fitted)

/datum/outfit/job/roguetown/bandit/iconoclast/post_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	. = ..()
	if(visualsOnly)
		return
	for(var/datum/bounty/b in GLOB.head_bounties)
		if(b.target == H.real_name || b.target_hidden == H.real_name)
			H.change_stat(STATKEY_STR, 1)
			H.change_stat(STATKEY_WIL, 1)
