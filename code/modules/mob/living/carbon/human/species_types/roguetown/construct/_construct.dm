/datum/species/construct
	name = "Constructb"
	id = "construct"
	abstract_type = /datum/species/construct

/datum/species/construct/New()
	. = ..()
	allowed_taur_types = subtypesof(/obj/item/bodypart/taur) - list(OCHRE_TAUR_TYPES)

/datum/species/construct/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	. = ..()
	RegisterSignal(C, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	RegisterSignal(C, COMSIG_LIVING_BECAME_ALIVE, PROC_REF(on_integrity_revived))

/datum/species/construct/on_species_loss(mob/living/carbon/C)
	. = ..()
	UnregisterSignal(C, list(COMSIG_MOB_SAY, COMSIG_LIVING_BECAME_ALIVE))
	C.remove_status_effect(/datum/status_effect/debuff/integrity_rig)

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

/mob/living/carbon/human/proc/can_mine_construct_rock(turf/closed/mineral/rock)
	if(QDELETED(src) || !istype(dna?.species, /datum/species/construct/metal) || !cmode || !istype(rmb_intent, /datum/rmb_intent/strong))
		return FALSE
	if(!isturf(loc) || throwing || pulledby || buckled || m_intent == MOVE_INTENT_RUN || IsImmobilized() || incapacitated(ignore_grab = FALSE) || !(mobility_flags & MOBILITY_STAND) || resting || HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		return FALSE
	if(get_active_held_item() || get_inactive_held_item() || QDELETED(rock) || !rock.density || rock.turf_integrity <= 0 || istype(rock, /turf/closed/mineral/rogue/bedrock))
		return FALSE
	if(!Adjacent(rock) || locate(rock.x, rock.y, rock.z) != rock)
		return FALSE
	return (has_hand_for_held_index(active_hand_index) && !check_arm_grabbed(active_hand_index)) \
		|| (has_hand_for_held_index(get_inactive_hand_index()) && !check_arm_grabbed(get_inactive_hand_index()))

/mob/living/carbon/human/proc/mine_construct_rock(turf/closed/mineral/rock)
	if(doing || !can_mine_construct_rock(rock))
		return FALSE
	if(energy < 50)
		to_chat(src, span_warning("My core is too drained to mine [rock]."))
		return FALSE
	face_atom(rock)
	visible_message(span_notice("[src] prepares to mine [rock] by hand."), span_notice("I prepare to mine [rock] by hand."))
	if(!do_after(src, 4 SECONDS, target = rock) || !can_mine_construct_rock(rock) || energy < 50)
		return FALSE
	energy_add(-50, award_athletics_xp = FALSE)
	rock.lastminer = WEAKREF(src)
	rock.take_damage(250, BRUTE, "blunt")
	to_chat(src, span_notice("I strike the rock face."))
	return TRUE

/obj/item/grown/log/tree/attack(mob/living/target, mob/user)
	if(try_brace_construct_integrity(target, user))
		return TRUE
	if(!blessed && (type == /obj/item/grown/log/tree || type == /obj/item/grown/log/tree/small) && try_construct_material_work(target, user))
		return
	return ..()

/obj/item/natural/rock/attack(mob/living/target, mob/user)
	if(try_construct_material_work(target, user))
		return
	return ..()

/obj/item/proc/can_construct_process_with(mob/living/carbon/human/processor, mob/living/actor)
	if(QDELETED(src) || QDELETED(actor) || QDELETED(processor) || !istype(processor.dna?.species, /datum/species/construct/metal))
		return FALSE
	if(actor.cmode || actor.incapacitated(ignore_grab = FALSE) || !actor.is_holding(src))
		return FALSE
	return !processor.incapacitated() && (actor == processor || (actor.Adjacent(processor) && (processor in view(1, actor))))

/obj/item/proc/try_construct_material_work(mob/living/target, mob/user)
	if(!ishuman(target) || !isliving(user))
		return FALSE
	var/mob/living/carbon/human/processor = target
	var/mob/living/actor = user
	if(!can_construct_process_with(processor, actor))
		return FALSE
	to_chat(actor, span_notice("I begin working [src] against [processor]'s frame."))
	if(!do_after(actor, 4 SECONDS, target = processor) || !can_construct_process_with(processor, actor))
		return TRUE

	var/turf/output_turf = get_turf(processor)
	if(!output_turf)
		return TRUE
	actor.visible_message(span_notice("[actor] works [src] against [processor]'s frame."), span_notice("I finish working [src]."))
	if(istype(src, /obj/item/natural/rock))
		var/obj/item/natural/rock/boulder = src
		if(!actor.temporarilyRemoveItemFromInventory(boulder))
			return TRUE
		// Boulder drops use its current location.
		boulder.forceMove(output_turf)
		playsound(output_turf, 'sound/foley/smash_rock.ogg', 50, TRUE)
		boulder.deconstruct(FALSE)
		record_featured_stat(FEATURED_STATS_MINERS, processor)
		return TRUE
	switch(type)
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
	qdel(src)
	return TRUE

/mob/living/proc/has_construct_integrity()
	return FALSE

/mob/living/carbon/human/has_construct_integrity()
	return istype(dna?.species, /datum/species/construct/metal)

/datum/species/construct/proc/on_integrity_revived(mob/living/carbon/patient)
	SIGNAL_HANDLER
	if(!patient.has_construct_integrity() || !patient.has_wound(/datum/wound/integrity))
		return
	// A successful revival buys a fresh treatment window, including after Wind-Up.
	patient.remove_status_effect(/datum/status_effect/debuff/integrity_rig)
	patient.apply_status_effect(/datum/status_effect/debuff/integrity_rig, 11 MINUTES)

/obj/item/proc/integrity_brace_duration()
	if(istype(src, /obj/item/ingot))
		return 20 MINUTES
	if(type == /obj/item/grown/log/tree/small)
		var/obj/item/grown/log/tree/timber = src
		return timber.blessed ? 0 : 6 MINUTES
	if(type == /obj/item/natural/stone || type == /obj/item/natural/stone/enduring || type == /obj/item/scrap)
		return 9 MINUTES
	if(type == /obj/item/grown/log/tree/stick)
		return 3 MINUTES
	return 0

/obj/item/proc/can_use_integrity_material(mob/living/patient, mob/living/actor)
	if(QDELETED(src) || QDELETED(patient) || QDELETED(actor) || actor.cmode || actor.incapacitated() || !actor.is_holding(src))
		return FALSE
	if(patient.stat == DEAD || !patient.has_construct_integrity())
		return FALSE
	if(actor != patient && (!actor.Adjacent(patient) || !(patient in view(1, actor))))
		return FALSE
	return !!patient.has_wound(/datum/wound/integrity) && !GetComponent(/datum/component/quest_object)

/// Integrity repair takes priority over normal absorption for materials that can brace the frame.
/obj/item/proc/try_brace_construct_integrity(mob/living/patient, mob/living/actor)
	if(!isliving(actor) || QDELETED(patient) || actor.cmode || !patient.has_construct_integrity())
		return FALSE
	var/brace_duration = integrity_brace_duration()
	if(!brace_duration || !patient.has_wound(/datum/wound/integrity))
		return FALSE
	if(!can_use_integrity_material(patient, actor))
		to_chat(actor, span_warning("I cannot brace [patient]'s frame right now."))
		return TRUE
	if(patient.has_status_effect(/datum/status_effect/debuff/integrity_rig))
		to_chat(actor, span_warning((actor == patient ? "My frame is already braced." : "Their frame is already braced.")))
		// Keep sticks and unsuccessful log processing from falling through to a melee attack.
		if(type == /obj/item/grown/log/tree/small)
			try_construct_material_work(patient, actor)
			return TRUE
		return type == /obj/item/grown/log/tree/stick
	if(actor == patient)
		if(!do_after(actor, 4 SECONDS, target = patient) || !can_use_integrity_material(patient, actor))
			return TRUE
		if(patient.has_status_effect(/datum/status_effect/debuff/integrity_rig))
			return TRUE
	if(!patient.apply_status_effect(/datum/status_effect/debuff/integrity_rig, brace_duration))
		return TRUE
	actor.visible_message(span_notice("[actor] braces [patient]'s damaged frame with [src]."), span_notice("I fit [src] against the damaged conduit. The bracing holds."))
	playsound(patient, 'sound/items/bsmith1.ogg', 45, TRUE)
	qdel(src)
	return TRUE
