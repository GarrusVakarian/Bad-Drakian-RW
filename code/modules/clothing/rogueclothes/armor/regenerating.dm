// REGENERATING ARMOUR

#define COMBAT_TAG_DURATION 30 SECONDS

/obj/item/clothing/suit/roguetown/armor/regenerating
	name = "regenerating armour"
	desc = "Abstract parent. Contact developer if you see this."
	icon_state = null
	slot_flags = ITEM_SLOT_SHIRT|ITEM_SLOT_ARMOR

	/// Feedback messages
	var/repairmsg_begin = "My armour begins to slowly mend its abuse.."
	var/repairmsg_continue = "My armour mends some of its abuse.."
	var/repairmsg_stop = "My armour stops mending from the onslaught!"
	var/repairmsg_end = "My armour has become taut with newfound vigor!"

	/// Combat timer that prevents you from healing while taking damage
	var/combat_timer
	/// Recursive timer that slowly regenerates the armor
	var/reptimer
	/// Time taken for regeneration
	var/repair_time = 10 SECONDS
	/// If the armor regen is stopped by a combat tag
	var/combat_taggable = FALSE

/obj/item/clothing/suit/roguetown/armor/regenerating/equipped(mob/user, slot)
	. = ..()
	UnregisterSignal(user, list(COMSIG_SPECIES_ATTACKED_BY, COMSIG_LIVING_ARMOR_CHECKED, COMSIG_MOB_APPLY_DAMGE))
	if(slot == SLOT_SHIRT || slot == SLOT_ARMOR)
		RegisterSignal(user, list(COMSIG_SPECIES_ATTACKED_BY, COMSIG_LIVING_ARMOR_CHECKED, COMSIG_MOB_APPLY_DAMGE), PROC_REF(on_attacked_by))

/// Combat tag system, makes your skin stop regenning if you are attacked by anything
/obj/item/clothing/suit/roguetown/armor/regenerating/proc/on_attacked_by(datum/source)
	SIGNAL_HANDLER
	if(!combat_taggable) // This means constant in-combat regen
		if(!reptimer && obj_integrity < max_integrity)
			reptimer = addtimer(CALLBACK(src, PROC_REF(begin_repair)), repair_time, TIMER_OVERRIDE|TIMER_UNIQUE|TIMER_STOPPABLE)
		return

	combat_timer = addtimer(CALLBACK(src, PROC_REF(begin_repair)), COMBAT_TAG_DURATION, TIMER_UNIQUE|TIMER_OVERRIDE)
	if(timeleft(reptimer))
		to_chat(loc, span_notice(repairmsg_stop))
	deltimer(reptimer)
	reptimer = null
	return

/// Start repairing the armor
/obj/item/clothing/suit/roguetown/armor/regenerating/proc/begin_repair()
	to_chat(loc, span_notice(repairmsg_begin))
	armour_regen(skip_message = TRUE)

/// Recursive loop that fixes the armor
/obj/item/clothing/suit/roguetown/armor/regenerating/proc/armour_regen(repair_percent = 0.2 * max_integrity, skip_message = FALSE)
	repair_integrity(repair_percent)
	if(obj_broken)
		obj_fix(full_repair = FALSE)

	if(obj_integrity >= max_integrity)
		to_chat(loc, span_notice(repairmsg_end))
		deltimer(reptimer)
		reptimer = null
		return

	if(!skip_message)
		to_chat(loc, span_notice(repairmsg_continue))

	reptimer = addtimer(CALLBACK(src, PROC_REF(armour_regen)), repair_time, TIMER_OVERRIDE|TIMER_UNIQUE|TIMER_STOPPABLE)

// SKIN ARMOUR

/obj/item/clothing/suit/roguetown/armor/regenerating/skin
	name = "regenerating skin"
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'

	resistance_flags = FIRE_PROOF
	body_parts_covered = COVERAGE_FULL
	body_parts_inherent = COVERAGE_FULL
	flags_inv = null //Exposes the chest and-or breasts.
	surgery_cover = FALSE //Should permit surgery and other invasive processes.
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL
	armor_class = ARMOR_CLASS_LIGHT
	blocksound = SOFTUNDERHIT
	blade_dulling = DULLING_BASHCHOP
	armor = ARMOR_PADDED
	nudist_approved = TRUE

	repairmsg_begin = "My skin begins to slowly mend its abuse.."
	repairmsg_continue = "My skin mends some of its abuse.."
	repairmsg_stop = "My skin stops mending from the onslaught!"
	repairmsg_end = "My skin has become taut with newfound vigor!"

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/get_physical_coverage()
	return NONE

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_ITEM_TRAIT)

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/dropped(mob/living/carbon/human/user)
	..()
	if(QDELETED(src))
		return
	qdel(src)

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/disciple
	name = "disciple's skin"
	desc = "It's far more than just an oath. </br>'AEON, PSYDON, ADONAI - ENTROPY, HUMENITY, DIVINITY. A TRINITY THAT IS ONE, \
	YET THREE; KNOWN BY ALL, YET FORGOTTEN TO TYME.' </br>'A CORPSE. \
	I AM LIVING ON A FUCKING CORPSE. HE IS THE WORLD, AND THE WORLD IS ROTTING AWAY. \
	HEAVEN CLOSED ITS GATES TO US, LONG AGO.' </br>'YET, HIS CHILDREN PERSIST; AND AS LONG AS THEY DO, SO MUST I. \
	HAPPINESS MUST BE FOUGHT FOR.'"
	armor = ARMOR_LEATHER_STUDDED
	prevent_crits = list(BCLASS_CUT, BCLASS_BLUNT)
	repair_time = 20 SECONDS
	max_integrity = ARMOR_INT_CHEST_LIGHT_MASTER + 50//350

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak
	name = "tough skin"
	desc = "My skin has always been tough enough to stop most cuts and bruises, with time it will mend."
	armor = list("blunt" = 30, "slash" = 50, "stab" = 50, "piercing" = 20, "fire" = 0, "acid" = 0)
	max_integrity = 300
	body_parts_covered = FULL_BODY
	body_parts_inherent = FULL_BODY
	combat_taggable = TRUE

// Inherent armor uses the virtue's stats and regeneration without occupying clothing slots.
/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial
	slot_flags = null
	attachment_component = null

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/Initialize(mapload)
	. = ..()
	if(ishuman(loc))
		RegisterSignal(loc, list(COMSIG_SPECIES_ATTACKED_BY, COMSIG_LIVING_ARMOR_CHECKED, COMSIG_MOB_APPLY_DAMGE), PROC_REF(on_attacked_by))

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/Destroy()
	if(ishuman(loc))
		var/mob/living/carbon/human/H = loc
		if(H.skin_armor == src)
			H.skin_armor = null
	deltimer(reptimer)
	return ..()

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/lamia
	name = "foot scales"
	desc = "Tough scales protect the feet and mend over time."
	body_parts_covered = FEET
	body_parts_inherent = FEET

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/harpy
	name = "talon scales"
	desc = "Tough scales protect the feet and mend over time."
	body_parts_covered = FEET
	body_parts_inherent = FEET
	attachment_component = /datum/component/storage/concrete/roguetown/talon_decoration

/datum/component/storage/concrete/roguetown/talon_decoration
	max_items = 1
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 2
	screen_max_columns = 2
	attack_hand_interact = FALSE
	intercept_parent_attack = FALSE
	intercept_parent_mousedrop = FALSE
	insert_preposition = "onto"

/datum/component/storage/concrete/roguetown/talon_decoration/New(datum/P, ...)
	. = ..()
	set_holdable(list(
		/obj/item/clothing/shoes/roguetown/anklets,
		/obj/item/clothing/shoes/roguetown/boots/clothlinedanklets,
		/obj/item/clothing/shoes/roguetown/boots/furlinedanklets,
		/obj/item/clothing/shoes/roguetown/boots/footwraps,
		/obj/item/clothing/neck/roguetown/psicross,
		/obj/item/clothing/neck/roguetown/carved,
		/obj/item/clothing/neck/roguetown/ornateamulet,
		/obj/item/clothing/neck/roguetown/skullamulet,
		/obj/item/clothing/neck/roguetown/horus,
	), list(/obj/item/clothing/shoes/roguetown/anklets/baotha))

/datum/component/storage/concrete/roguetown/talon_decoration/can_be_inserted(obj/item/storing, stop_messages, mob/user, worn_check = FALSE, params, storage_click = FALSE)
	var/obj/item/scales = parent
	var/mob/living/carbon/human/wearer = scales.loc
	if(!istype(wearer) || QDELETED(wearer) || wearer != user || wearer.skin_armor != scales || !wearer.get_num_legs(FALSE))
		return FALSE
	if(!istype(storing) || length(storing.contents))
		return FALSE
	// Even empty anklets and footwraps have cosmetic shoe storage.
	var/datum/component/storage/storage = storing.GetComponent(/datum/component/storage)
	if(storage && !istype(storage, /datum/component/storage/concrete/roguetown/shoes))
		return FALSE
	if(!..())
		return FALSE
	var/obj/item/clothing/neck/roguetown/amulet = storing
	if(istype(amulet) && !icon_exists(initial(amulet.mob_overlay_icon), amulet.icon_state))
		var/obj/item/clothing/neck/roguetown/psicross/cross = amulet
		return istype(cross) && cross.has_talon_wrist_sprite()
	return TRUE

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/harpy/update_icon()
	. = ..()
	var/mob/living/carbon/human/wearer = loc
	if(istype(wearer) && wearer.skin_armor == src && !QDELETED(wearer))
		wearer.update_inv_shoes()

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/harpy/Destroy()
	var/datum/component/storage/concrete/roguetown/talon_decoration/storage = GetComponent(attachment_component)
	var/turf/destination = get_turf(src)
	var/obj/item/clothing/decoration = locate() in contents
	if(storage && destination && decoration)
		storage.remove_from_storage(decoration, destination)
	return ..()

/mob/living/carbon/human/proc/get_talon_decoration_storage()
	if(!istype(skin_armor, /obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/harpy) || QDELETED(skin_armor))
		return null
	return skin_armor.GetComponent(/datum/component/storage/concrete/roguetown/talon_decoration)

/mob/living/carbon/human/proc/get_talon_decoration()
	if(!istype(skin_armor, /obj/item/clothing/suit/roguetown/armor/regenerating/skin/weak/racial/harpy) || QDELETED(skin_armor) || get_num_legs(FALSE) < 1)
		return null
	return locate(/obj/item/clothing) in skin_armor.contents

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/chest/gladiator
	name = "pit-hardened chest"//pit? hnnnnhhhffgggg
	desc = "Are you not entertained?!"
	body_parts_covered = COVERAGE_VEST
	body_parts_inherent = COVERAGE_VEST
	blocksound = SOFTHIT
	armor = ARMOR_LEATHER
	max_integrity = ARMOR_INT_CHEST_LIGHT_MASTER //defaults to a leather armor

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/body/gladiator
	name = "pit-hardened skin"
	desc = "Are you not entertained?!"
	body_parts_covered = COVERAGE_FULL //everything but head and it's subzones (neck, skull, ears, eyes, nose, mouth)
	body_parts_inherent = COVERAGE_FULL
	armor = ARMOR_PADDED
	max_integrity = ARMOR_INT_CHEST_LIGHT_MEDIUM //defaults to a gambeson

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable
	unenchantable = TRUE
	attachment_component = null
	repair_time = 5 SECONDS
	var/list/intact_crit_protection
	var/blocked_until = 0
	var/next_repair = 0

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/body
	name = "unstoppable skin"
	desc = "I've endured enough. The onslaught has lost its meaning. I must rest this weary vessel to knit it whole again."
	armor = ARMOR_LEATHER_GOOD
	max_integrity = ARMOR_INT_CHEST_LIGHT_MASTER
	prevent_crits = list(BCLASS_CUT, BCLASS_STAB, BCLASS_BLUNT, BCLASS_CHOP, BCLASS_SMASH)

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/chest
	name = "unstoppable chest"
	desc = "The callouses could stop arrows! But only so many. A mote of rest, however, and my flesh shall knit itself anew."
	body_parts_covered = COVERAGE_VEST
	body_parts_inherent = COVERAGE_VEST
	blocksound = SOFTHIT
	armor = ARMOR_MAILLE
	max_integrity = ARMOR_INT_CHEST_LIGHT_STEEL
	prevent_crits = list(BCLASS_CUT, BCLASS_STAB, BCLASS_CHOP, BCLASS_BLUNT)

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("After 30 seconds out of combat, rest on a bed, bedroll or stump to mend a quarter of this skin every five seconds.")

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/on_attacked_by(datum/source)
	blocked_until = world.time + COMBAT_TAG_DURATION
	next_repair = 0

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/take_damage(damage_amount, damage_type = BRUTE, damage_flag, sound_effect, attack_dir, armor_penetration, direct_equipment_hit = FALSE)
	. = ..()
	if(. > 0 && !QDELETED(src))
		on_attacked_by(loc)
		START_PROCESSING(SSobj, src)

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/obj_break(damage_flag)
	if(obj_broken)
		return
	. = ..()
	if(!QDELETED(src))
		armor = getArmor()
		intact_crit_protection = prevent_crits
		prevent_crits = list()

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/obj_fix(mob/user, full_repair = TRUE)
	. = ..()
	if(intact_crit_protection)
		prevent_crits = intact_crit_protection
		intact_crit_protection = null

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/obj_destruction(damage_flag)
	// Remain equipped at zero integrity so rest can mend the skin.
	return FALSE

/obj/item/clothing/suit/roguetown/armor/regenerating/skin/unstoppable/process(delta_time)
	var/mob/living/carbon/human/wearer = loc
	if(!istype(wearer) || (wearer.wear_armor != src && wearer.wear_shirt != src) || obj_integrity >= max_integrity)
		next_repair = 0
		return PROCESS_KILL
	if(world.time < blocked_until || wearer.stat == DEAD || !wearer.resting || wearer.cmode || !isturf(wearer.loc))
		next_repair = 0
		return
	var/turf/spot = wearer.loc
	if(!(locate(/obj/structure/bed) in spot) && !(locate(/obj/structure/flora/roguetree/stump) in spot) && !(locate(/obj/item/bedsheet) in spot))
		next_repair = 0
		return
	if(!next_repair)
		next_repair = world.time + repair_time
		return
	if(world.time < next_repair)
		return
	repair_integrity(0.25 * max_integrity)
	if(obj_broken && obj_integrity > max_integrity * integrity_failure)
		obj_fix(full_repair = FALSE)
	if(obj_integrity >= max_integrity)
		next_repair = 0
		to_chat(wearer, span_notice("My [name] has fully mended."))
		return PROCESS_KILL
	next_repair = world.time + repair_time

#undef COMBAT_TAG_DURATION


/obj/item/clothing/suit/roguetown/armor/regenerating/skin/body/goldenserpent
	name = "dragon's skin"
	desc = "Gilded scales run across my skin, granting the protection of Matthios."
	armor = ARMOR_DRAGONSKIN
	max_integrity = 450
