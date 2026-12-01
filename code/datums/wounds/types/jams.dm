/datum/wound/jammed
	name = "jammed mechanism"
	check_name = span_warning("<b>JAMMED</b>")
	severity = WOUND_SEVERITY_SEVERE
	crit_message = list("The %BODYPART seizes up!", "The %BODYPART jams!")
	sound_effect = list('sound/items/bsmith3.ogg')
	whp = 40
	woundpain = 0
	mob_overlay = ""
	disabling = TRUE
	critical = TRUE
	can_sew = FALSE
	sleep_healing = 0
	qdel_on_droplimb = TRUE
	healable_by_miracles = FALSE
	werewolf_infection_probability = 0

/datum/wound/jammed/can_apply_to_bodypart(obj/item/bodypart/affected)
	if(QDELETED(affected) || !affected.is_repairable_prosthetic())
		return FALSE
	return ..()

/datum/wound/jammed/can_stack_with(datum/wound/other)
	return !istype(other, /datum/wound/jammed)

/datum/wound/jammed/heal_wound(heal_amount)
	return 0

/datum/wound/jammed/proc/work_loose(repair_amount)
	if(repair_amount <= 0 || QDELETED(bodypart_owner))
		return
	whp = max(0, whp - repair_amount)
	if(!whp)
		bodypart_owner.remove_wound(src)
