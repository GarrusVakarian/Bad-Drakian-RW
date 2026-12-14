/obj/effect/proc_holder/spell/invoked/mending
	name = "Mending"
	desc = "Mends an item, a targeted prosthetic, or a damaged body part on a Metal Construct or Doll. Clears prosthetic jams. Repair strength scales with Intelligence."
	overlay_state = "mending"
	releasedrain = 50
	chargetime = 5
	recharge_time = 20 SECONDS
	human_req = TRUE
	warnie = "spellwarning"
	movement_interrupt = FALSE
	no_early_release = FALSE
	chargedloop = null
	sound = 'sound/magic/whiteflame.ogg'
	cost = 2
	spell_tier = 1 // Utility. For repair
	glow_color = GLOW_COLOR_ARCANE
	glow_intensity = GLOW_INTENSITY_LOW

	miracle = FALSE

	invocations = list("Reficio")
	invocation_type = "shout" //can be none, whisper, emote and shout

	var/repair_percent = 0.20
	var/int_bonus = 0.00

/obj/effect/proc_holder/spell/invoked/mending/cast(list/targets, mob/living/user)
	var/atom/target = targets[1]
	if(ishuman(target))
		var/mob/living/carbon/human/patient = target
		var/obj/item/bodypart/limb = patient.get_bodypart(check_zone(user.zone_selected))
		if(can_mend_frame(limb, patient))
			return mend_frame(limb, patient, user)
		if(!limb?.is_repairable_prosthetic() || !get_location_accessible(patient, limb.body_zone))
			to_chat(user, span_warning("I need an accessible prosthetic to mend."))
			revert_cast(user)
			return FALSE
		return mend_prosthetic(limb, patient, user)
	if(istype(target, /obj/item/bodypart))
		var/obj/item/bodypart/limb = target
		if(limb.is_repairable_prosthetic() && !limb.owner)
			return mend_prosthetic(limb, null, user)

	if(!istype(targets[1], /obj/item))
		to_chat(user, span_warning("There is no item here!"))
		revert_cast()
		return

	var/obj/item/I = targets[1]

	if(!I.anvilrepair && !I.sewrepair)
		to_chat(user, span_warning("Not even magic can mend this item!"))
		revert_cast()
		return
	if(I.obj_integrity >= I.max_integrity && I.body_parts_covered_dynamic == I.body_parts_covered)
		to_chat(user, span_info("[I] appears to be in perfect condition."))
		revert_cast()
		return

	user.visible_message(
			span_warning("[user] begins to concentrate on [I]!"),
			span_notice("I begin to concentrate on [I]..")
	)
	if(!do_after(user, 4 SECONDS, TRUE, I, TRUE, extra_checks = CALLBACK(src, PROC_REF(arcane_speech_allowed), user)))
		to_chat(user, span_warning("My concentration breaks! I could not repair [I]."))
		revert_cast()
		return

	var/repair_amount = (repair_percent + (user.STAINT * 0.01)) * I.max_integrity

	I.obj_integrity = min(I.obj_integrity + repair_amount, I.max_integrity)
	user.visible_message(span_info("[I] glows in a faint mending light."))
	playsound(I, 'sound/foley/sewflesh.ogg', 50, TRUE, -2)

	if(I.obj_integrity >= I.max_integrity)
		if(I.obj_broken)
			I.obj_fix()
		if (I.shoddy_repair && user.get_skill_level(/datum/skill/magic/arcane) >= SKILL_LEVEL_JOURNEYMAN)
			I.shoddy_repair = FALSE
			user.visible_message(span_info("[I] glows gently, arcyne magic amending the damage wrought by hasty repairs."))
		if(I.body_parts_covered_dynamic != I.body_parts_covered)
			I.repair_coverage()
			to_chat(user, span_info("[I]'s shorn layers mend together."))

	
	return TRUE


/obj/effect/proc_holder/spell/invoked/mending/proc/mend_prosthetic(obj/item/bodypart/limb, mob/living/carbon/human/patient, mob/living/user)
	if(!limb.needs_prosthetic_repair())
		to_chat(user, span_info("[limb] is undamaged."))
		revert_cast(user)
		return FALSE
	var/atom/repair_target = patient || limb
	to_chat(user, span_notice("I begin mending [limb]."))
	if(!do_after(user, 4 SECONDS, TRUE, repair_target, TRUE, extra_checks = CALLBACK(src, PROC_REF(arcane_speech_allowed), user)))
		if(!QDELETED(src) && !QDELETED(user))
			revert_cast(user)
		return FALSE
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(QDELETED(repair_target) || QDELETED(limb) || limb.owner != patient || !limb.is_repairable_prosthetic() || (patient && !get_location_accessible(patient, limb.body_zone)))
		revert_cast(user)
		return FALSE
	var/repair_fraction = repair_percent + user.STAINT * 0.01
	var/limb_repair = limb.max_damage * repair_fraction
	limb.repair_prosthetic(limb.max_integrity * repair_fraction, limb_repair, limb_repair, INFINITY)
	patient?.update_damage_overlays()
	user.visible_message(span_info("[limb] glows in a faint mending light."))
	playsound(repair_target, 'sound/foley/sewflesh.ogg', 50, TRUE, -2)
	return TRUE

/obj/effect/proc_holder/spell/invoked/mending/proc/can_mend_frame(obj/item/bodypart/limb, mob/living/carbon/human/patient)
	if(QDELETED(patient) || QDELETED(limb) || limb.owner != patient || patient.stat == DEAD || !istype(patient.dna?.species, /datum/species/construct/metal) || limb.is_repairable_prosthetic())
		return FALSE
	if(patient.is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
		return FALSE
	if(HAS_TRAIT(patient, TRAIT_SILVER_WEAK) && patient.is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder))
		return FALSE
	return get_location_accessible(patient, limb.body_zone)

/obj/effect/proc_holder/spell/invoked/mending/proc/frame_needs_mending(obj/item/bodypart/limb)
	if(limb.get_damage())
		return TRUE
	for(var/datum/wound/wound as anything in limb.wounds)
		if(wound.whp > 0 && !istype(wound, /datum/wound/integrity))
			return TRUE
	return FALSE

/obj/effect/proc_holder/spell/invoked/mending/proc/mend_frame(obj/item/bodypart/limb, mob/living/carbon/human/patient, mob/living/user)
	if(!frame_needs_mending(limb))
		to_chat(user, span_info("[limb] has no damage I can mend."))
		revert_cast(user)
		return FALSE
	to_chat(user, span_notice("I begin mending [limb]."))
	var/completed = do_after(user, 4 SECONDS, TRUE, patient, TRUE, extra_checks = CALLBACK(src, PROC_REF(arcane_speech_allowed), user))
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!completed || !can_mend_frame(limb, patient) || !frame_needs_mending(limb))
		revert_cast(user)
		return FALSE
	var/repair = limb.max_damage * (repair_percent + user.STAINT * 0.01)
	limb.heal_damage(repair, repair)
	limb.heal_wounds(repair, excluded_wound = /datum/wound/integrity)
	patient.update_damage_overlays()
	user.visible_message(span_info("[limb] glows in a faint mending light."))
	playsound(patient, 'sound/foley/sewflesh.ogg', 50, TRUE, -2)
	return TRUE

/obj/effect/proc_holder/spell/invoked/mending/lesser
	name = "Lesser Mending"
	repair_percent = 0.10
	recharge_time = 30 SECONDS
	cost = 1
