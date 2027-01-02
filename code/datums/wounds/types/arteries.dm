/datum/wound/artery
	name = "severed artery"
	check_name = span_artery("<B>ARTERY</B>")
	severity = WOUND_SEVERITY_CRITICAL
	crit_message = "Blood sprays from %VICTIM's %BODYPART!"
	sound_effect = 'sound/combat/crit.ogg'
	whp = 50
	sewn_whp = 20
	bleed_rate = ARTERY_LIMB_BLEEDRATE
	sewn_bleed_rate = 0.2
	clotting_threshold = null
	sewn_clotting_threshold = null
	woundpain = 50
	sewn_woundpain = 20
	mob_overlay = "s1"
	sewn_overlay = "cut"
	can_sew = TRUE
	can_cauterize = TRUE
	critical = TRUE
	sleep_healing = 0.5 //so breathless characters dont stuck near death forever
	embed_chance = 75

	werewolf_infection_probability = 100

/datum/wound/artery/can_stack_with(datum/wound/other)
	if(istype(other, /datum/wound/artery) && (type == other.type))
		return FALSE
	return TRUE

/datum/wound/artery/on_mob_gain(mob/living/affected)
	. = ..()
	affected.emote("paincrit", forced = TRUE)
	affected.Slowdown(20)
	shake_camera(affected, 2, 2)

/datum/wound/artery/on_bodypart_gain(obj/item/bodypart/affected)
	. = ..()
	affected.temporary_crit_paralysis(10 SECONDS)

/datum/wound/artery/neck
	name = "torn carotid"
	check_name = span_artery("<B>CAROTID</B>")
	severity = WOUND_SEVERITY_FATAL
	crit_message = "Blood sprays from %VICTIM's throat!"
	whp = 100
	sewn_whp = 25
	bleed_rate = 50
	sewn_bleed_rate = 0.5
	woundpain = 60
	sewn_woundpain = 30
	mob_overlay = "s1_throat"
	mortal = TRUE

/datum/wound/artery/neck/on_mob_gain(mob/living/affected)
	. = ..()
	ADD_TRAIT(affected, TRAIT_GARGLE_SPEECH, "[type]")

/datum/wound/artery/neck/on_mob_loss(mob/living/affected)
	. = ..()
	REMOVE_TRAIT(affected, TRAIT_GARGLE_SPEECH, "[type]")

/datum/wound/artery/chest
	name = "aortic dissection"
	check_name = span_artery("<B>AORTA</B>")
	severity = WOUND_SEVERITY_FATAL
	whp = 100
	sewn_whp = 35
	bleed_rate = 50
	sewn_bleed_rate = 0.8
	woundpain = 100
	sewn_woundpain = 50
	mortal = TRUE

/datum/wound/artery/chest/on_mob_gain(mob/living/affected)
	. = ..()
	if(iscarbon(affected))
		var/mob/living/carbon/carbon_affected = affected
		carbon_affected.vomit(blood = TRUE)
	var/static/list/heartaches = list(
		"OOHHHH MY HEART!",
		"MY HEART! IT HURTS!",
		"I AM DYING!",
		"MY HEART IS TORN!",
		"MY HEART IS BLEEDING!",
	)
	to_chat(affected, span_userdanger("[pick(heartaches)]"))

/datum/wound/artery/chest/on_life()
	. = ..()
	if(!iscarbon(owner))
		return
	var/mob/living/carbon/carbon_owner = owner
	if(!carbon_owner.stat && prob(5))
		carbon_owner.vomit(1, blood = TRUE, stun = TRUE)

/datum/wound/artery/reattachment
	name = "replantation"
	check_name = span_artery("<B>UNSEWN</B>")
	severity = WOUND_SEVERITY_FATAL
	whp = 100
	sewn_whp = 25
	bleed_rate = 50
	sewn_bleed_rate = 0.5
	woundpain = 60
	sewn_woundpain = 30
	disabling = TRUE

/datum/wound/integrity
	name = "severed etheric conduit"
	check_name = span_artery("<B>ETHERIC CONDUIT</B>")
	severity = WOUND_SEVERITY_CRITICAL
	crit_message = "Arcane energy violently bursts out from %VICTIM's %BODYPART!"
	sound_effect = 'sound/combat/crit.ogg'
	whp = 200
	sewn_whp = 20
	woundpain = 50
	sewn_woundpain = 20
	mob_overlay = "s1"
	sewn_overlay = "cut"
	can_sew = TRUE
	can_cauterize = TRUE
	critical = TRUE
	sleep_healing = 0.5
	embed_chance = 75
	werewolf_infection_probability = 0
	var/next_conduit_shock = 0
	var/next_special_shock = 0
	var/special_shock_damage = 0
	var/special_shock_min_interval
	var/special_shock_max_interval

/datum/wound/integrity/can_apply_to_bodypart(obj/item/bodypart/affected)
	return affected.owner?.has_construct_integrity() && !affected.is_repairable_prosthetic() && ..()

/datum/wound/integrity/can_stack_with(datum/wound/other)
	return type != other.type && ..()

/datum/wound/integrity/on_bodypart_gain(obj/item/bodypart/affected)
	. = ..()
	affected.temporary_crit_paralysis(10 SECONDS)

/datum/wound/integrity/on_mob_gain(mob/living/affected)
	. = ..()
	if(QDELETED(affected) || affected.stat == DEAD || !affected.has_construct_integrity())
		return
	affected.emote("agony", forced = TRUE)
	if((affected.status_flags & CANSTUN) && !HAS_TRAIT(affected, TRAIT_STUNIMMUNE))
		affected.apply_status_effect(/datum/status_effect/conduit_slowdown)
	if(!affected.has_status_effect(/datum/status_effect/debuff/integrity_rig))
		affected.electrocute_act(10, affected)
	shake_camera(affected, 2, 2)

/datum/wound/integrity/on_mob_loss(mob/living/affected)
	. = ..()
	if(!QDELETED(affected) && !affected.has_wound(/datum/wound/integrity))
		affected.remove_status_effect(/datum/status_effect/conduit_slowdown)
		affected.remove_status_effect(/datum/status_effect/debuff/integrity_rig)

/// Each break replaces the previous timer. Repairing the last wound ends it early.
/datum/status_effect/conduit_slowdown
	id = "conduit_slowdown"
	duration = 39 SECONDS
	status_type = STATUS_EFFECT_REPLACE
	alert_type = null
	needs_processing = FALSE

/datum/status_effect/conduit_slowdown/on_apply()
	owner.update_slowdown_modifier()
	QDEL_IN(src, duration)
	return TRUE

/datum/status_effect/conduit_slowdown/on_remove()
	owner.update_slowdown_modifier()

/datum/wound/integrity/on_life()
	. = ..()
	var/mob/living/patient = owner
	if(QDELETED(patient) || patient.stat == DEAD || !patient.has_construct_integrity() || patient.has_status_effect(/datum/status_effect/debuff/integrity_rig))
		return
	if(world.time >= next_conduit_shock)
		next_conduit_shock = world.time + rand(20 SECONDS, 40 SECONDS)
		if(shock_frame(patient, 20))
			return
	if(special_shock_damage && world.time >= next_special_shock)
		next_special_shock = world.time + rand(special_shock_min_interval, special_shock_max_interval)
		shock_frame(patient, special_shock_damage)

/datum/wound/integrity/proc/shock_frame(mob/living/patient, damage)
	patient.electrocute_act(damage, patient)
	if(QDELETED(patient))
		return TRUE
	if(patient.getFireLoss() > 450 || patient.getBruteLoss() > 500)
		if(patient.stat != DEAD)
			patient.death()
		if(patient.stat == DEAD)
			core_meltdown(patient)
		return TRUE
	return patient.stat == DEAD

/datum/wound/integrity/neck
	name = "ruptured throat conduit"
	check_name = span_artery("<B>VOCAL SIGIL</B>")
	crit_message = "Arcane energy bursts from %VICTIM's throat conduit!"
	severity = WOUND_SEVERITY_FATAL
	whp = 150
	sewn_whp = 25
	woundpain = 60
	sewn_woundpain = 30
	mob_overlay = "s1_throat"
	mortal = TRUE
	critical_weakness_exempt = TRUE
	special_shock_damage = 15
	special_shock_min_interval = 10 SECONDS
	special_shock_max_interval = 20 SECONDS

/datum/wound/integrity/neck/on_mob_gain(mob/living/affected)
	. = ..()
	ADD_TRAIT(affected, TRAIT_GARGLE_SPEECH, REF(src))

/datum/wound/integrity/neck/on_mob_loss(mob/living/affected)
	REMOVE_TRAIT(affected, TRAIT_GARGLE_SPEECH, REF(src))
	return ..()

/datum/wound/integrity/chest
	name = "core lattice rupture"
	check_name = span_artery("<B>CORE LATTICE</B>")
	severity = WOUND_SEVERITY_FATAL
	whp = 300
	sewn_whp = 35
	woundpain = 100
	sewn_woundpain = 50
	mortal = TRUE
	critical_weakness_exempt = TRUE
	special_shock_damage = 20
	special_shock_min_interval = 5 SECONDS
	special_shock_max_interval = 15 SECONDS

/datum/wound/integrity/chest/on_mob_gain(mob/living/affected)
	. = ..()
	to_chat(affected, span_userdanger("MY CORE IS FRACTURING!"))

/datum/wound/integrity/proc/core_meltdown(mob/living/patient)
	var/turf/center = get_turf(patient)
	if(!center)
		return
	explosion(center, devastation_range = -1, heavy_impact_range = -1, light_impact_range = -1, flash_range = 3, adminlog = FALSE, flame_range = -1)
	var/list/targets = list()
	for(var/turf/tile in get_hear(2, center))
		for(var/atom/movable/target in tile)
			if(target != patient && !target.anchored)
				targets += target

	for(var/atom/movable/target as anything in targets)
		if(QDELETED(target) || target.anchored)
			continue
		var/distance = get_dist(center, target)
		var/direction = get_dir(center, target)
		if(!direction)
			direction = pick(GLOB.cardinals)
		if(ismob(target))
			var/mob/nearby = target
			if(nearby.anti_magic_check())
				continue
		if(isliving(target))
			var/mob/living/bystander = target
			bystander.set_resting(TRUE, TRUE)
			if(!distance)
				bystander.Knockdown(3 SECONDS)
				bystander.adjustBruteLoss(35)
				bystander.electrocute_act(40, patient)
			else
				bystander.Knockdown(2 SECONDS)
				bystander.electrocute_act(20, patient)
		if(!QDELETED(target))
			target.safe_throw_at(get_edge_target_turf(center, direction), distance ? 5 : 2, 1, patient, force = MOVE_FORCE_EXTREMELY_STRONG)

/datum/status_effect/debuff/integrity_rig
	id = "integrity_rig"
	duration = 6 MINUTES
	status_type = STATUS_EFFECT_UNIQUE
	tick_interval = INFINITY
	alert_type = /atom/movable/screen/alert/status_effect/integrity_rig
	effectedstats = list(STATKEY_STR = -4, STATKEY_SPD = -4)

/datum/status_effect/debuff/integrity_rig/on_creation(mob/living/new_owner, brace_duration)
	duration = brace_duration
	return ..()

/atom/movable/screen/alert/status_effect/integrity_rig
	name = "Jury-Rigged"
	desc = "The brace stops integrity shocks. You or a helper can hammer the exposed part to repair one integrity wound and remove the brace."
	icon_state = "debuff"
