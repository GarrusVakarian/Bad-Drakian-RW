// Eggs implanted into a host by an ovipositor. They incubate for a while, after which the host
// can lay them with the Lay Eggs verb. Left too long, the host's body pushes them out on its own
// unless automatic egg laying is disabled.

/mob/living/carbon/human
	/// Whether climax and overdue implanted eggs can cause automatic laying this round.
	var/automatic_egg_laying = TRUE
	/// Maximum total stored eggs to lay or implant at one climax.
	var/climax_egg_count = OVI_EGG_DEFAULT_CLUTCH

/mob/living/carbon/human/proc/implanted_egg_count()
	var/datum/component/implanted_eggs/carried = GetComponent(/datum/component/implanted_eggs)
	return istype(carried) ? length(carried.eggs) : 0

/mob/living/carbon/human/proc/receive_implanted_eggs(limit, list/appearance)
	if(QDELETED(src) || limit <= 0 || !islist(appearance) || !accepts_oviposition())
		return 0
	var/datum/component/implanted_eggs/carried = GetComponent(/datum/component/implanted_eggs)
	if(!istype(carried))
		carried = AddComponent(/datum/component/implanted_eggs)
	if(!istype(carried))
		return 0
	var/count = min(limit, max(0, OVI_HOST_MAX_EGGS - length(carried.eggs)))
	for(var/i in 1 to count)
		carried.add_egg(appearance.Copy())
	return count

/mob/living/carbon/human/proc/implanted_eggs_examine_line(mob/viewer)
	if(!viewer?.can_view_oviposition())
		return null
	var/datum/component/implanted_eggs/carried = GetComponent(/datum/component/implanted_eggs)
	if(length(carried?.eggs) < OVI_HOST_PLUMP_EGGS)
		return null
	return "<span style='color:#d8cf8a'>Their stomach is bloated with round shapes...</span>"

/datum/component/implanted_eggs
	dupe_mode = COMPONENT_DUPE_UNIQUE
	/// Each entry is an appearance list from get_oviposition_egg_appearance() plus "ripe_at".
	var/list/eggs = list()
	/// Whether the host has been told their eggs are ready.
	var/announced_ripe = FALSE
	/// The applied movement tier, with one tier for every pair of eggs up to six.
	var/slowdown_tier = 0

/datum/component/implanted_eggs/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE
	var/mob/living/carbon/human/host = parent
	host.grant_egg_verbs()

/datum/component/implanted_eggs/RegisterWithParent()
	RegisterSignal(parent, COMSIG_LIVING_LIFE, PROC_REF(handle_life))
	sync_egg_belly()
	update_slowdown()

/datum/component/implanted_eggs/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_LIVING_LIFE)
	var/mob/living/carbon/human/host = parent
	if(!QDELETED(host))
		host.set_temporary_plump_source(PLUMP_SOURCE_EGGS, FALSE)
		if(slowdown_tier)
			host.remove_movespeed_modifier(MOVESPEED_ID_IMPLANTED_EGGS)
	slowdown_tier = 0

/datum/component/implanted_eggs/proc/add_egg(list/appearance)
	appearance["ripe_at"] = world.time + OVI_INCUBATION_TIME
	eggs += list(appearance)
	announced_ripe = FALSE
	sync_egg_belly()
	update_slowdown()

/datum/component/implanted_eggs/proc/sync_egg_belly()
	var/mob/living/carbon/human/host = parent
	host.set_temporary_plump_source(PLUMP_SOURCE_EGGS, length(eggs) >= OVI_HOST_PLUMP_EGGS)

/datum/component/implanted_eggs/proc/update_slowdown()
	var/tier = min(3, FLOOR(length(eggs) / 2, 1))
	if(tier == slowdown_tier)
		return
	slowdown_tier = tier
	var/mob/living/carbon/human/host = parent
	if(tier)
		// Movement delay equivalent to losing 2, 3, or 4 Speed.
		host.add_movespeed_modifier(MOVESPEED_ID_IMPLANTED_EGGS, override = TRUE, multiplicative_slowdown = (tier + 1) * MOVESPEED_DELAY_PER_SPEED_POINT)
	else
		host.remove_movespeed_modifier(MOVESPEED_ID_IMPLANTED_EGGS)

/datum/component/implanted_eggs/proc/get_ripe_eggs()
	. = list()
	for(var/list/egg as anything in eggs)
		if(world.time >= egg["ripe_at"])
			. += list(egg)

/datum/component/implanted_eggs/proc/handle_life(datum/source, seconds, times_fired)
	SIGNAL_HANDLER

	var/mob/living/carbon/human/host = parent
	if(host.stat == DEAD)
		return
	var/now = world.time
	var/interval_start = now - seconds SECONDS
	var/incubation_time = 0
	for(var/list/egg as anything in eggs)
		var/ripe_at = egg["ripe_at"]
		// Only charge for the part of this Life interval the egg spent incubating.
		incubation_time += max(0, min(now, ripe_at) - max(interval_start, ripe_at - OVI_INCUBATION_TIME))
	if(incubation_time)
		host.adjust_nutrition(-OVI_INCUBATION_NUTRITION_PER_MINUTE * incubation_time / (1 MINUTES))
	var/list/ripe = get_ripe_eggs()
	if(!length(ripe))
		return
	if(!announced_ripe)
		announced_ripe = TRUE
		to_chat(host, span_love("The eggs inside me shift and settle low. They're ready to be laid."))
		return
	if(!host.automatic_egg_laying)
		return
	for(var/list/egg as anything in ripe)
		if(world.time >= egg["ripe_at"] + OVI_OVERDUE_TIME)
			var/laid = lay_ripe_eggs()
			var/egg_text = laid == 1 ? "an egg" : "[laid] eggs"
			host.oviposition_visible_message(span_love("[host] shudders as [egg_text] slip out of [host.p_them()]!"), span_love("My body can't hold them any longer - I lay [egg_text]!"))
			return

/// Drops every ripe egg onto the host's turf. Deletes the component once empty. Returns how many were laid.
/datum/component/implanted_eggs/proc/lay_ripe_eggs()
	var/list/ripe = get_ripe_eggs()
	if(!length(ripe))
		return 0
	eggs -= ripe
	. = spawn_oviposition_eggs(parent, ripe)
	if(!length(eggs))
		qdel(src)
	else
		sync_egg_belly()
		update_slowdown()

/mob/living/carbon/human/proc/grant_egg_verbs()
	if(/mob/living/carbon/human/proc/lay_eggs in verbs)
		return
	verbs += /mob/living/carbon/human/proc/lay_eggs
	verbs += /mob/living/carbon/human/proc/check_eggs
	verbs += /mob/living/carbon/human/proc/toggle_automatic_egg_laying
	verbs += /mob/living/carbon/human/proc/configure_climax_egg_count

/mob/living/carbon/human/proc/configure_climax_egg_count()
	set name = "Climax Egg Count"
	set category = "IC"
	set desc = "Choose how many stored eggs to lay or implant at climax, from 1 to 6."

	var/count = tgui_input_number(src, "Maximum eggs to lay or implant per climax (1-6). Any remaining eggs stay stored.", "Climax Egg Count", climax_egg_count, max_value = OVI_EGG_MAX_CLUTCH, min_value = 1)
	if(isnull(count))
		return
	climax_egg_count = clamp(round(count), 1, OVI_EGG_MAX_CLUTCH)
	to_chat(src, span_notice("I can lay or implant up to [climax_egg_count] egg\s per climax."))

/mob/living/carbon/human/proc/toggle_automatic_egg_laying()
	set name = "Automatic Egg Laying"
	set category = "IC"
	set desc = "Toggle automatic laying on climax and when implanted eggs become overdue."

	automatic_egg_laying = !automatic_egg_laying
	to_chat(src, span_notice("Automatic egg laying is now [automatic_egg_laying ? "enabled" : "disabled"]. [automatic_egg_laying ? "Climax and overdue implanted eggs can make me lay automatically." : "I will retain my eggs until I use Lay Eggs."]"))

/mob/living/carbon/human/proc/lay_eggs()
	set name = "Lay Eggs"
	set category = "IC"

	if(stat || incapacitated())
		return
	var/datum/component/implanted_eggs/carried = GetComponent(/datum/component/implanted_eggs)
	var/list/egg_organs = list()
	for(var/slot in list(ORGAN_SLOT_PENIS, ORGAN_SLOT_VAGINA))
		var/obj/item/organ/egg_organ = getorganslot(slot)
		if(egg_organ?.egg_settings && egg_organ.eggs_stored > 0)
			egg_organs += egg_organ
	if(!length(egg_organs) && !length(carried?.get_ripe_eggs()))
		to_chat(src, span_warning("I have no eggs ready to lay."))
		return
	oviposition_visible_message(span_love("[src] squats down and begins to strain."), span_love("I squat down and begin to push."))
	if(!do_after(src, OVI_LAY_TIME, needhand = FALSE, target = src))
		return
	var/laid = 0
	for(var/obj/item/organ/egg_organ as anything in egg_organs)
		laid += egg_organ.lay_stored_eggs()
	carried = GetComponent(/datum/component/implanted_eggs)
	if(carried)
		laid += carried.lay_ripe_eggs()
	if(!laid)
		return
	var/egg_text = laid == 1 ? "an egg" : "[laid] eggs"
	oviposition_visible_message(span_love("[src] lays [egg_text]!"), span_love("I lay [egg_text]!"))
	playsound(src, 'sound/misc/mat/endout.ogg', 30, TRUE, ignore_walls = FALSE)

/mob/living/carbon/human/proc/check_eggs()
	set name = "Check Eggs"
	set category = "IC"

	var/list/report = list()
	for(var/slot in list(ORGAN_SLOT_PENIS, ORGAN_SLOT_VAGINA))
		var/obj/item/organ/egg_organ = getorganslot(slot)
		if(!egg_organ?.egg_settings)
			continue
		if(egg_organ.egg_settings["awaiting_impregnation"])
			report += "My womb is awaiting impregnation before it can form eggs."
			continue
		var/clutch = egg_organ.egg_settings["clutch"]
		var/line = "My [egg_organ.get_oviposition_location_name()] holds [egg_organ.eggs_stored] of [clutch] eggs."
		if(egg_organ.eggs_stored < clutch)
			if(nutrition < NUTRITION_LEVEL_STARVING + OVI_EGG_NUTRITION_COST)
				line += " I'm too hungry to form more."
			else
				line += " Another is forming."
		report += line
	var/datum/component/implanted_eggs/carried = GetComponent(/datum/component/implanted_eggs)
	if(carried)
		var/ripe_count = length(carried.get_ripe_eggs())
		report += "I'm carrying [length(carried.eggs)] implanted egg\s, [ripe_count] ready to lay."
	if(!length(report))
		report += "I'm not carrying any eggs."
	to_chat(src, span_notice(report.Join("<br>")))
