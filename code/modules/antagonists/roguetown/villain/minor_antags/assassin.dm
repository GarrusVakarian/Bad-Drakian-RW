// Assassin, cultist of graggar. Normally found as a drifter.
/datum/antagonist/assassin
	var/convert_to_graggar = TRUE
	var/completed_reckoning = FALSE
	COOLDOWN_DECLARE(locate_dagger)
	var/list/profane_daggers
	name = "Assassin"
	role_selection_intro = "I've blended in well up until this point, but it's time for the Hunted of Graggar to perish. Perform the profane rite with a knife and organ to obtain your dagger."
	job_rank = ROLE_ASSASSIN
	roundend_category = "assassins"
	antagpanel_category = "Assassin"
	antag_hud_type = ANTAG_HUD_TRAITOR
	antag_hud_name = "assassin"
	show_name_in_check_antagonists = TRUE
	confess_lines = list(
		"MY CREED IS BLOOD!",
		"THE DAGGER TOLD ME WHO TO CUT!",
		"DEATH IS MY DEVOTION!",
		"THE DARK SUN GUIDES MY HAND!",
	)
	antag_flags = FLAG_FAKE_ANTAG

	var/static/list/assassin_verbs = list(
		/mob/living/carbon/human/proc/who_targets,
		/mob/living/carbon/human/proc/address_assassin_mark,
		/mob/living/carbon/human/proc/draw_graggar_sigil,
		/mob/living/carbon/human/proc/locate_profane_dagger,
	)

	var/traits_assassin = list(
		TRAIT_NOSTINK,
		TRAIT_STEELHEARTED,
		TRAIT_DODGEEXPERT,
		TRAIT_DECEIVING_MEEKNESS,
		TRAIT_PERFECT_TRACKER,
		TRAIT_LONGSTRIDER,
		TRAIT_MEDIUMARMOR,
		TRAIT_SLEUTH,
		TRAIT_LIGHT_STEP,
	)

/mob/living/carbon/human
	/// Per body, so reapplying Marked for Death cannot repeat the notice.
	var/assassin_target_latejoin_announced = FALSE

/mob/living/carbon/human/proc/announce_assassin_target_latejoin()
	if(QDELETED(src) || assassin_target_latejoin_announced || !islatejoin || !client || !mind || stat == DEAD)
		return
	if(istype(src, /mob/living/carbon/human/dummy) || advsetup || !class_equip_finished || !HAS_TRAIT(src, TRAIT_ASSASSIN_TARGET))
		return

	assassin_target_latejoin_announced = TRUE
	var/message = span_boldnotice("Graggar whispers a new name. [html_encode(real_name)] has entered these lands.")
	for(var/datum/antagonist/assassin/assassin in GLOB.antagonists)
		var/mob/living/hunter = assassin.owner?.current
		if(!isliving(hunter) || QDELETED(hunter) || hunter == src || hunter.stat == DEAD || !hunter.client)
			continue
		to_chat(hunter, message)

/datum/antagonist/assassin/on_gain()
	owner.current.cmode_music = list('sound/music/cmode/antag/combat_assassin.ogg')
	for(var/trait in traits_assassin)
		ADD_TRAIT(owner.current, trait, TRAIT_GENERIC)
	owner.current.adjust_skillrank_up_to(/datum/skill/combat/knives, SKILL_LEVEL_MASTER)
	owner.current.adjust_skillrank_up_to(/datum/skill/combat/wrestling, SKILL_LEVEL_EXPERT)
	owner.current.adjust_skillrank_up_to(/datum/skill/combat/crossbows, SKILL_LEVEL_MASTER)
	owner.current.adjust_skillrank_up_to(/datum/skill/combat/bows, SKILL_LEVEL_MASTER)
	owner.current.adjust_skillrank_up_to(/datum/skill/combat/unarmed, SKILL_LEVEL_EXPERT)
	owner.current.adjust_skillrank_up_to(/datum/skill/misc/climbing, SKILL_LEVEL_MASTER)
	owner.current.adjust_skillrank_up_to(/datum/skill/misc/sneaking, SKILL_LEVEL_LEGENDARY)
	owner.current.adjust_skillrank_up_to(/datum/skill/misc/athletics, SKILL_LEVEL_EXPERT)
	owner.current.adjust_skillrank_up_to(/datum/skill/misc/lockpicking, SKILL_LEVEL_LEGENDARY)
	owner.current.adjust_skillrank_up_to(/datum/skill/misc/tracking, SKILL_LEVEL_LEGENDARY)
	owner.current.adjust_skillrank_up_to(/datum/skill/craft/alchemy, SKILL_LEVEL_LEGENDARY)
	owner.current.change_stat(STATKEY_SPD, 3)
	owner.current.change_stat(STATKEY_LCK, 3)
	owner.current.change_stat(STATKEY_WIL, 3)
	if(convert_to_graggar)
		owner.current.set_patron(/datum/patron/inhumen/graggar)
	to_chat(owner.current, "<span class='danger'>[role_selection_intro]</span>")
	if(ishuman(owner.current))
		new /datum/antag_setup(owner.current)
	return ..()

/mob/living/carbon/human/proc/who_targets() // Verb for the assassin to remember their targets.
	set name = "Remember Targets"
	set category = "Graggar"
	if(!mind || !HAS_TRAIT(src, TRAIT_ASSASSIN))
		return
	mind.recall_targets(src)

/datum/antagonist/assassin/proc/register_profane_dagger(obj/item/rogueweapon/huntingknife/idagger/steel/profane/dagger)
	dagger.dagger_owner = WEAKREF(owner)
	LAZYADD(profane_daggers, WEAKREF(dagger))

/mob/living/carbon/human/proc/locate_profane_dagger()
	set name = "Locate Dagger"
	set category = "Graggar"
	var/datum/antagonist/assassin/assassin = mind?.has_antag_datum(/datum/antagonist/assassin)
	if(!istype(assassin) || !client || incapacitated())
		return
	if(!COOLDOWN_FINISHED(assassin, locate_dagger))
		to_chat(src, span_warning("It is too soon to listen for my dagger again."))
		return
	var/list/daggers = list()
	for(var/datum/weakref/dagger_ref as anything in assassin.profane_daggers)
		var/obj/item/rogueweapon/huntingknife/idagger/steel/profane/dagger = dagger_ref.resolve()
		if(dagger && get_turf(dagger))
			daggers["Profane dagger [length(daggers) + 1]"] = dagger
	if(!length(daggers))
		to_chat(src, span_warning("I cannot hear any of my daggers."))
		return
	var/choice = length(daggers) == 1 ? daggers[1] : tgui_input_list(src, "Which dagger do I seek?", "Locate Dagger", daggers, strict_modern = TRUE)
	if(!choice || QDELETED(src) || QDELETED(assassin) || mind != assassin.owner || !client || incapacitated() || !COOLDOWN_FINISHED(assassin, locate_dagger))
		return
	var/obj/item/rogueweapon/huntingknife/idagger/steel/profane/dagger = daggers[choice]
	var/turf/origin = get_turf(src)
	var/turf/destination = get_turf(dagger)
	if(QDELETED(dagger) || dagger.dagger_owner?.resolve() != mind || !origin || !destination)
		to_chat(src, span_warning("The dagger has fallen silent."))
		return
	COOLDOWN_START(assassin, locate_dagger, 30 SECONDS)
	var/map_clue = describe_cross_map_tracking(origin, destination)
	if(map_clue)
		to_chat(src, span_notice("I sense my dagger [map_clue]."))
	else if(origin.z != destination.z)
		to_chat(src, span_notice("My dagger whispers from [describe_cross_level_tracking(origin, destination, "pace", count_levels = TRUE)]."))
	else if(origin == destination)
		to_chat(src, span_notice("My dagger is right here."))
	else
		to_chat(src, span_notice("My dagger whispers from [get_dist(origin, destination)] pace\s to the [dir2text(get_dir(origin, destination))]."))

/mob/living/carbon/human/proc/draw_graggar_sigil()
	set name = "Draw Blood Sigil"
	set category = "Graggar"
	if(incapacitated() || stat >= UNCONSCIOUS)
		return
	if(!get_bleed_rate())
		to_chat(src, span_danger("I must be bleeding to draw this."))
		return
	var/turf/T = get_turf(src)
	if(locate(/obj/effect/decal/cleanable/graggar_sigil) in T)
		to_chat(src, span_warning("There is already a sigil here."))
		return
	if(!do_after(src, 5 SECONDS, src))
		return
	playsound(src, 'sound/items/write.ogg', 100)
	new /obj/effect/decal/cleanable/graggar_sigil(T)

/obj/effect/decal/cleanable/graggar_sigil
	name = "bloody sigil"
	desc = "A crude sigil created with smeared blood."
	icon = 'icons/roguetown/misc/rituals.dmi'
	icon_state = "graggar_active"

/obj/effect/decal/cleanable/graggar_sigil/attack_hand(mob/living/carbon/human/user)
	. = ..()
	if(!istype(user) || !HAS_TRAIT(user, TRAIT_ASSASSIN))
		return
	var/turf/T = get_turf(src)
	var/choice = tgui_input_list(user, "Which rite?", "Graggar", list("Profane Dagger"), strict_modern = TRUE)
	if(choice == "Profane Dagger")
		var/datum/antagonist/assassin/assassin = user.mind?.has_antag_datum(/datum/antagonist/assassin)
		if(QDELETED(src) || QDELETED(user) || !user.client || !istype(assassin) || user.incapacitated() || !user.Adjacent(src))
			return
		var/obj/item/rogueweapon/huntingknife/dagger = locate() in T
		var/obj/item/organ/organ = locate() in T
		if(!dagger || istype(dagger, /obj/item/rogueweapon/huntingknife/idagger/steel/profane))
			to_chat(user, span_warning("The ritual needs: Any knife, any organ."))
			return
		if(!organ)
			to_chat(user, span_warning("The ritual needs: Any knife, any organ."))
			return
		if(!do_after(user, 3 SECONDS, target = src) || QDELETED(src) || QDELETED(dagger) || QDELETED(organ) || QDELETED(assassin) || user.mind != assassin.owner || !user.client || user.incapacitated() || !user.Adjacent(src) || get_turf(src) != T || dagger.loc != T || organ.loc != T)
			return
		qdel(dagger)
		qdel(organ)
		var/obj/item/rogueweapon/huntingknife/idagger/steel/profane/profane = new(T)
		assassin.register_profane_dagger(profane)
		playsound(T, 'sound/magic/soulsteal.ogg', 100)

/datum/antagonist/assassin/on_removal()
	var/mob/living/carbon/human/character = owner.current
	if(istype(character))
		QDEL_NULL(character.antag_setup)
	if(owner.current)
		for(var/trait in traits_assassin)
			REMOVE_TRAIT(owner.current, trait, TRAIT_GENERIC)
	if(!silent && owner.current)
		to_chat(owner.current,"<span class='danger'>The red fog in my mind is fading. I am no longer an [name]!</span>")
	return ..()

/datum/antagonist/assassin/apply_innate_effects(mob/living/mob_override)
	var/mob/living/carbon/human/body = mob_override || owner?.current
	if(!istype(body))
		return
	ADD_TRAIT(body, TRAIT_ASSASSIN, REF(src))
	add_verb(body, assassin_verbs)

/datum/antagonist/assassin/remove_innate_effects(mob/living/mob_override)
	var/mob/living/carbon/human/body = mob_override || owner?.current
	if(!istype(body))
		return
	REMOVE_TRAIT(body, TRAIT_ASSASSIN, REF(src))
	remove_verb(body, assassin_verbs)

/datum/antagonist/assassin/roundend_report()
	var/traitorwin = completed_reckoning
	for(var/obj/item/rogueweapon/huntingknife/idagger/steel/profane/dagger in owner.current)
		if(dagger.dagger_owner?.resolve() != owner)
			continue
		for(var/body_ref as anything in dagger.bound_souls)
			to_chat(world, "The soul of [html_encode(dagger.bound_souls[body_ref])] has been stolen for Graggar by [owner.name].<span class='greentext'>DAMNATION!</span>")
			traitorwin = TRUE

	if(!considered_alive(owner))
		traitorwin = FALSE

	if(traitorwin)
		to_chat(world, "<span class='greentext'>The [name] [owner.name] has TRIUMPHED!</span>")
		if(owner?.current)
			owner.current.playsound_local(get_turf(owner.current), 'sound/misc/triumph.ogg', 100, FALSE, pressure_affected = FALSE)
	else
		to_chat(world, "<span class='redtext'>The [name] [owner.name] has FAILED!</span>")
		if(owner?.current)
			owner.current.playsound_local(get_turf(owner.current), 'sound/misc/fail.ogg', 100, FALSE, pressure_affected = FALSE)

/proc/assassin_mark_options()
	var/static/list/options = list(ASSASSIN_MARK_PUNISHMENT, ASSASSIN_MARK_DEATH)
	return options

/proc/sanitize_assassin_mark_type(mark_type)
	// Saves from the three-option draft opted into a nonlethal contract.
	if(mark_type == "Marked for a Duel")
		return ASSASSIN_MARK_PUNISHMENT
	return (mark_type in assassin_mark_options()) ? mark_type : ASSASSIN_MARK_DEATH

/proc/assassin_mark_description(mark_type)
	switch(mark_type)
		if(ASSASSIN_MARK_PUNISHMENT)
			return "I may be hunted by someone hired to teach me a lesson and leave me alive. I can fight back, flee, or yield."
		if(ASSASSIN_MARK_DEATH)
			return "I may be permanently killed without escalation, and my soul can be trapped."

/datum/preferences/proc/choose_assassin_mark_type(mob/user, default_choice)
	var/list/options = assassin_mark_options()
	var/list/details = list()
	for(var/mark_type in options)
		details[mark_type] = list("description" = assassin_mark_description(mark_type))
	return tgui_input_list(user, "Choose what the Assassin was hired to do.", "Marked for Reckoning", options, default = default_choice, strict_modern = TRUE, option_details = details, window_width = 1000, window_height = 380)

/proc/get_assassin_mark_type(mob/living/carbon/target)
	if(QDELETED(target))
		return null
	if(!HAS_TRAIT(target, TRAIT_ASSASSIN_TARGET))
		var/mob/living/carbon/human/human_target = target
		if(!istype(human_target) || !human_target.is_shapeshift_shell() || !HAS_TRAIT(human_target.get_shapeshift_owner(), TRAIT_ASSASSIN_TARGET))
			return null
	var/datum/mind/target_mind = target.mind
	if(target_mind?.assassin_mark_resolved)
		return null
	return sanitize_assassin_mark_type(target_mind?.assassin_mark_type)

/proc/assassin_mark_instructions(mark_type)
	switch(mark_type)
		if(ASSASSIN_MARK_PUNISHMENT)
			return "Make them yield or bring them down, then use Address Mark to deliver your warning and leave them alive."
		if(ASSASSIN_MARK_DEATH)
			return "Use Peculate with the profane dagger to claim their soul."

/mob/living/carbon/human/proc/address_assassin_mark(mob/living/carbon/human/target as mob in oview(1))
	set name = "Address Mark"
	set category = "Graggar"
	var/datum/antagonist/assassin/assassin = mind?.has_antag_datum(/datum/antagonist/assassin)
	if(!istype(assassin) || !can_address_assassin_mark(target))
		return
	if(get_assassin_mark_type(target) != ASSASSIN_MARK_PUNISHMENT)
		to_chat(src, span_warning("I have no warning to deliver to them."))
		return
	warn_assassin_mark(target, assassin)

/mob/living/carbon/human/proc/can_address_assassin_mark(mob/living/carbon/human/target)
	return !QDELETED(src) && !QDELETED(target) && target != src && client && mind && target.mind && !incapacitated() && target.stat != DEAD && Adjacent(target) && can_see(src, target, 1)

/mob/living/carbon/human/proc/warn_assassin_mark(mob/living/carbon/human/target, datum/antagonist/assassin/assassin)
	var/datum/mind/mark = target.mind
	if(!has_pending_assassin_warning(target, mark))
		if(!target.surrendering && !(assassin_mark_fallen(target) && recent_assassin_mark_hit(target, src, world.time - 30 SECONDS)))
			to_chat(src, span_warning("They must yield or fall to me before I deliver my warning."))
			return
		mark.assassin_warning_due = WEAKREF(mind)
		mark.assassin_warning_body = WEAKREF(target)
		mark.assassin_warning_at = world.time
	var/bled_out = target.get_blood_volume() <= BLOOD_VOLUME_SURVIVE && !HAS_TRAIT(target, TRAIT_BLOODLOSS_IMMUNE) && !HAS_TRAIT(target, TRAIT_NO_BLOODLOSS_EFFECTS)
	if(target.health <= target.crit_threshold || bled_out || target.getOxyLoss() > 75 || HAS_TRAIT(target, TRAIT_DEATHS_DOOR) || target.get_bleed_rate() > 0)
		to_chat(src, span_warning("I must stabilize them and stop their bleeding before leaving them alive."))
		return
	to_chat(target, span_warning("[src] delivers a warning and spares you. Your mark has been settled."))
	to_chat(src, span_notice("I delivered my warning. The mark is settled."))
	complete_assassin_mark(target.mind, assassin)

/mob/living/carbon/human/proc/has_pending_assassin_warning(mob/living/carbon/human/target, datum/mind/mark)
	return mark.assassin_warning_due?.resolve() == mind && mark.assassin_warning_body?.resolve() == target && target.timeofdeath < mark.assassin_warning_at && world.time < mark.assassin_warning_at + 5 MINUTES

/proc/assassin_mark_fallen(mob/living/participant)
	return participant.stat >= UNCONSCIOUS || participant.health < participant.crit_threshold

/mob/living/carbon/human
	var/datum/weakref/assassin_last_landed_attacker
	var/assassin_last_landed_hit_at

/// Record damage after it lands. Keep combat attempts in the existing general-purpose logs.
/mob/living/proc/record_assassin_mark_hit(atom/movable/attacker)
	if(!ishuman(src))
		return
	var/mob/living/carbon/human/defender = src
	if(get_assassin_mark_type(defender) != ASSASSIN_MARK_PUNISHMENT)
		return
	defender.assassin_last_landed_attacker = WEAKREF(attacker)
	defender.assassin_last_landed_hit_at = world.time

/proc/recent_assassin_mark_hit(mob/living/carbon/human/defeated, mob/living/opponent, earliest_hit)
	return defeated.assassin_last_landed_attacker?.resolve() == opponent && defeated.assassin_last_landed_hit_at >= earliest_hit

/proc/complete_assassin_mark(datum/mind/target_mind, datum/antagonist/assassin/assassin)
	if(QDELETED(target_mind) || target_mind.assassin_mark_resolved)
		return
	target_mind.assassin_mark_resolved = TRUE
	target_mind.assassin_warning_due = null
	target_mind.assassin_warning_body = null
	target_mind.assassin_warning_at = 0
	if(!QDELETED(assassin))
		assassin.completed_reckoning = TRUE
		assassin.owner.current?.adjust_triumphs(1, earned = TRUE, reason = "Assassin’s Mark")
