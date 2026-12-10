/datum/species/construct
	name = "Constructb"
	id = "construct"
	abstract_type = /datum/species/construct

/datum/species/construct/New()
	. = ..()
	allowed_taur_types = subtypesof(/obj/item/bodypart/taur)

/datum/species/construct/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	. = ..()
	RegisterSignal(C, COMSIG_MOB_SAY, PROC_REF(handle_speech))

/datum/species/construct/on_species_loss(mob/living/carbon/C)
	. = ..()
	UnregisterSignal(C, COMSIG_MOB_SAY)

/datum/species/construct/qualifies_for_rank(rank, list/features)
	return TRUE

/datum/species/construct/get_skin_list()
	return sortList(list(
	"skin1" = "ffe0d1",
	"skin2" = "fcccb3"
	))

/datum/species/construct/get_hairc_list()
	return sortList(list(
	"black - nightsky" = "0a0707",
	"brown - treebark" = "362e25",
	"blonde - moonlight" = "dfc999",
	"red - autumn" = "a34332"
	))


/datum/species/construct/metal/on_species_gain(mob/living/carbon/construct, datum/species/old_species)
	. = ..()
	if(type == /datum/species/construct/metal)
		construct.verbs += /mob/living/carbon/human/proc/work_stone_and_timber

/datum/species/construct/metal/on_species_loss(mob/living/carbon/construct)
	if(type == /datum/species/construct/metal)
		construct.verbs -= /mob/living/carbon/human/proc/work_stone_and_timber
	return ..()

/mob/living/carbon/human/proc/work_stone_and_timber()
	set name = "Work Stone and Timber"
	set category = "IC"

	if(!can_work_construct_materials())
		to_chat(src, span_warning("I need to be standing with my hands empty to work materials."))
		return

	var/list/targets = list()
	for(var/atom/target in view(1, src))
		if(!is_construct_work_target(target))
			continue
		var/direction = get_dir(src, target)
		var/location = direction ? dir2text(direction) : "here"
		targets["[length(targets) + 1]. [target] ([location])"] = target

	if(!length(targets))
		to_chat(src, span_warning("There is no mineable rock, boulder, ordinary log or iron scrap within reach."))
		return

	var/choice = tgui_input_list(src, "What should I work with?", "Work Stone and Timber", targets)
	if(choice)
		work_construct_material(targets[choice])

/mob/living/carbon/human/proc/can_work_construct_materials()
	if(QDELETED(src) || dna?.species?.type != /datum/species/construct/metal || !isturf(loc))
		return FALSE
	if(incapacitated() || !(mobility_flags & MOBILITY_STAND) || resting || HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		return FALSE
	return get_num_arms(FALSE) >= 1 && !get_active_held_item() && !get_inactive_held_item()

/mob/living/carbon/human/proc/is_construct_work_target(atom/target)
	if(QDELETED(target) || !Adjacent(target))
		return FALSE
	if(istype(target, /turf/closed/mineral))
		var/turf/closed/mineral/rock_face = target
		if(!rock_face.density || rock_face.turf_integrity <= 0 || istype(rock_face, /turf/closed/mineral/rogue/bedrock))
			return FALSE
		return locate(rock_face.x, rock_face.y, rock_face.z) == rock_face
	if(!isturf(target.loc))
		return FALSE
	if(target.type == /obj/item/grown/log/tree || target.type == /obj/item/grown/log/tree/small)
		var/obj/item/grown/log/tree/timber = target
		return !timber.blessed
	return target.type == /obj/item/scrap || istype(target, /obj/item/natural/rock)

/mob/living/carbon/human/proc/work_construct_material(atom/target)
	if(doing || !can_work_construct_materials() || !is_construct_work_target(target) || !(target in view(1, src)))
		return FALSE

	var/mining = isturf(target)
	var/energy_cost = mining ? 50 : 25
	if(energy < energy_cost)
		to_chat(src, span_warning("My core is too drained to work [target]."))
		return FALSE

	visible_message(span_notice("[src] prepares to work [target] by hand."), span_notice("I prepare to work [target] by hand."))
	if(!do_after(src, 4 SECONDS, target = target))
		return FALSE
	if(!can_work_construct_materials() || !is_construct_work_target(target) || !(target in view(1, src)) || energy < energy_cost)
		return FALSE

	energy_add(-energy_cost, award_athletics_xp = FALSE)
	if(mining)
		var/turf/closed/mineral/rock_face = target
		rock_face.take_damage(250, BRUTE, "blunt")
		to_chat(src, span_notice("I strike the rock face."))
		return TRUE

	var/turf/output_turf = target.loc
	visible_message(span_notice("[src] works [target] by hand."), span_notice("I finish working [target] by hand."))
	if(istype(target, /obj/item/natural/rock))
		var/obj/item/natural/rock/boulder = target
		playsound(output_turf, 'sound/foley/smash_rock.ogg', 50, TRUE)
		boulder.deconstruct(FALSE)
		record_featured_stat(FEATURED_STATS_MINERS, src)
		return TRUE

	switch(target.type)
		if(/obj/item/grown/log/tree)
			new /obj/item/grown/log/tree/small(output_turf)
			new /obj/item/grown/log/tree/small(output_turf)
			new /obj/effect/decal/cleanable/debris/woody(output_turf)
			playsound(output_turf, 'sound/misc/woodhit.ogg', 50, TRUE)
		if(/obj/item/grown/log/tree/small)
			new /obj/item/rogueore/coal/charcoal(output_turf)
			playsound(output_turf, 'sound/magic/fireball.ogg', 35, TRUE)
		if(/obj/item/scrap)
			new /obj/item/rogueore/iron(output_turf)
			playsound(output_turf, 'sound/magic/fireball.ogg', 35, TRUE)
	qdel(target)
	return TRUE
