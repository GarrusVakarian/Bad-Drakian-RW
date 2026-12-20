//===================================================
// churchquests.dm
//=============================================
// -----------------------------------------------------
// HELP ME
// -----------------------------------------------

/proc/html_attr(t as text)
	if(!istext(t))
		return ""
	var/s = "[t]"
	s = replacetext(s, "&", "&amp;")
	s = replacetext(s, "<", "&lt;")
	s = replacetext(s, ">", "&gt;")
	s = replacetext(s, "\"", "&quot;")
	s = replacetext(s, "'", "&#39;")
	return s

/proc/_is_digit_string(t)
	if(!istext(t)) return FALSE
	if(length(t) != 4) return FALSE
	for(var/i = 1, i <= 4, i++)
		var/c = copytext(t, i, i + 1)
		if(c < "0" || c > "9") return FALSE
	return TRUE

/proc/_digit_count(txt, dc)
	var/n = 0
	for(var/i = 1, i <= length(txt), i++)
		if(copytext(txt, i, i + 1) == dc)
			n++
	return n

/proc/_has_quest_lock(H)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	var/mob/living/carbon/human/HH = H
	return HH.has_status_effect(/datum/status_effect/debuff/quest_lock)

/proc/_apply_quest_lock(H)
	if(!istype(H, /mob/living/carbon/human)) return
	var/mob/living/carbon/human/HH = H
	if(!HH.has_status_effect(/datum/status_effect/debuff/quest_lock))
		HH.apply_status_effect(/datum/status_effect/debuff/quest_lock)

/proc/_apply_parish_boon(H)
	if(!istype(H, /mob/living/carbon/human)) return
	var/mob/living/carbon/human/HH = H
	if(!HH.has_status_effect(/datum/status_effect/buff/parish_boon))
		HH.apply_status_effect(/datum/status_effect/buff/parish_boon)

/proc/_apply_parish_scorn(H)
	if(!istype(H, /mob/living/carbon/human)) return
	var/mob/living/carbon/human/HH = H
	if(!HH.has_status_effect(/datum/status_effect/debuff/parish_scorn))
		HH.apply_status_effect(/datum/status_effect/debuff/parish_scorn)

/proc/_has_quest_target_mark(H)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	var/mob/living/carbon/human/HH = H
	if(HH.has_status_effect(/datum/status_effect/buff/parish_boon))
		return TRUE
	if(HH.has_status_effect(/datum/status_effect/debuff/parish_scorn))
		return TRUE
	return FALSE

/proc/_quest_user_in_combat_mode(mob/M)
	if(!M) return FALSE

	if("combat_mode" in M.vars)
		var/v1 = M.vars["combat_mode"]
		if(v1) return TRUE

	if("cmode" in M.vars)
		var/v2 = M.vars["cmode"]
		if(v2) return TRUE

	if("c_mode" in M.vars)
		var/v3 = M.vars["c_mode"]
		if(v3) return TRUE

	return FALSE

/proc/_is_antagonist(H)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	var/mob/living/carbon/human/HH = H
	if(!HH.mind) return FALSE

	if("antag_datums" in HH.mind.vars)
		var/list/L = HH.mind.vars["antag_datums"]
		if(islist(L) && L.len)
			return TRUE

	if("special_role" in HH.mind.vars)
		var/sr = HH.mind.vars["special_role"]
		if(istext(sr) && length(sr))
			return TRUE

	return FALSE

/proc/_rt_type_display_name(T)
	if(!ispath(T)) return "[T]"
	var/obj/O = new T
	var/n = "[T]"
	if(istype(O, /obj) && istext(O.name) && length(O.name))
		n = O.name
	qdel(O)
	return n

/// Use the same species for donor matching and the name printed in the quest.
/proc/_blood_research_species(key)
	var/static/list/species_by_key = list(
		"northern_human" = /datum/species/human/northern,
		"dwarf" = /datum/species/dwarf,
		"dwarf_mountain" = /datum/species/dwarf/mountain,
		"elf" = /datum/species/elf,
		"dark_elf" = /datum/species/elf/dark,
		"wood_elf" = /datum/species/elf/wood,
		"half_elf" = /datum/species/human/halfelf,
		"tiefling" = /datum/species/tieberian,
		"dullahan" = /datum/species/dullahan,
		"half_orc" = /datum/species/halforc,
		"lizard" = /datum/species/lizardfolk,
		"goblin" = /datum/species/goblinp,
		"kobold" = /datum/species/kobold,
		"aasimar" = /datum/species/aasimar,
		"halfkin" = /datum/species/demihuman,
		"wildkin" = /datum/species/anthromorph,
		"critter" = /datum/species/anthromorphsmall,
		"axian" = /datum/species/akula,
		"lamia" = /datum/species/lamia,
		"dracon" = /datum/species/dracon,
		"lupian" = /datum/species/lupian,
		"moth" = /datum/species/moth,
		"tabaxi" = /datum/species/tabaxi,
		"vulp" = /datum/species/vulpkanin,
		"harpy" = /datum/species/harpy,
		"arachnid" = /datum/species/arachnid,
		"ooze" = /datum/species/ooze,
	)
	return species_by_key[lowertext("[key]")]

/proc/_race_satisfies(mob/living/carbon/human/H, key)
	var/species_type = _blood_research_species(key)
	return species_type && is_species(H, species_type)

/proc/_blood_research_race_label(key)
	var/datum/species/species_type = _blood_research_species(key)
	if(species_type == /datum/species/dwarf)
		return "Dwarf or Gnome"
	return species_type ? initial(species_type.name) : uppertext("[key]")

/proc/_safe_has_skill_expert(H, skill_type)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	if(!ispath(skill_type, /datum/skill)) return FALSE

	var/mob/living/carbon/human/HH = H

	if(hascall(HH, "get_skill_level"))
		var/level = call(HH, "get_skill_level")(skill_type)
		return isnum(level) && level >= 4

	if("skill_levels" in HH.vars)
		var/list/L = HH.vars["skill_levels"]
		if(islist(L) && (skill_type in L))
			var/val = L[skill_type]
			if(isnum(val) && val >= 4)
				return TRUE

	return FALSE

/proc/_is_leaf_type(typepath)
	if(!ispath(typepath))
		return FALSE
	var/list/subs = typesof(typepath)
	return (!islist(subs) || subs.len <= 1)

/proc/_target_has_flaw(H, flaw_type)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	var/mob/living/carbon/human/HH = H
	if(!ispath(flaw_type, /datum/charflaw)) return FALSE

	if(hascall(HH, "has_flaw"))
		return !!call(HH, "has_flaw")(flaw_type)

	if("charflaws" in HH.vars)
		var/list/L = HH.vars["charflaws"]
		if(islist(L))
			for(var/datum/charflaw/F in L)
				if(istype(F, flaw_type))
					return TRUE

	return FALSE

/proc/_patron_matches(mob/living/carbon/human/H, required_patron_name as text)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	if(!istext(required_patron_name) || !length(required_patron_name)) return FALSE
	if(!("patron" in H.vars)) return FALSE

	var/need_name = lowertext(trim("[required_patron_name]"))
	var/p = H.vars["patron"]

	if(istext(p))
		return lowertext(trim("[p]")) == need_name

	if(ispath(p, /datum/patron))
		var/datum/patron/Pt = new p
		var/match = FALSE
		if(("name" in Pt.vars) && istext(Pt.vars["name"]))
			match = (lowertext(trim("[Pt.vars["name"]]")) == need_name)
		qdel(Pt)
		return match

	if(istype(p, /datum/patron))
		var/datum/patron/P = p
		if(("name" in P.vars) && istext(P.vars["name"]))
			return lowertext(trim("[P.vars["name"]]")) == need_name
		return FALSE

	return FALSE

/proc/_patron_matches_any(mob/living/carbon/human/H, list/names)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	if(!islist(names) || !names.len) return FALSE
	for(var/n in names)
		if(_patron_matches(H, "[n]"))
			return TRUE
	return FALSE

//--------------------------------------------------
// I HATE FEET KNIGHT SO MUCH
//--------------------------------------------------

/proc/_rt_job_display_name(jobtype)
	if(!ispath(jobtype, /datum/job))
		return "[jobtype]"

	var/datum/job/job_path = jobtype
	return initial(job_path.title) || "[jobtype]"

/proc/_rt_matches_assignment_job(mob/living/carbon/human/target, job_type)
	if(!ispath(job_type, /datum/job) || !target.mind)
		return FALSE

	// Regular roles can be stored as either a job datum or a title.
	var/datum/job/assigned_job = target.mind.assigned_role
	if(istype(assigned_job, job_type))
		return TRUE
	var/role_title = istype(assigned_job) ? assigned_job.title : target.mind.assigned_role
	var/required_title = lowertext(trim(_rt_job_display_name(job_type)))
	if(istext(role_title) && lowertext(trim(role_title)) == required_title)
		return TRUE
	var/special_role = target.mind.special_role
	return istext(special_role) && lowertext(trim(special_role)) == required_title

/proc/_rt_mob_has_antag_datum(mob/living/carbon/human/H, datumpath)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	if(!H.mind) return FALSE

	var/datum/mind/M = H.mind

	if(hascall(M, "has_antag_datum"))
		if(call(M, "has_antag_datum")(datumpath))
			return TRUE

	if("antag_datums" in M.vars)
		var/list/L = M.vars["antag_datums"]
		if(islist(L))
			for(var/datum/antagonist/A in L)
				if(istype(A, datumpath))
					return TRUE

	return FALSE

/proc/_rt_is_bandit_or_wretch(mob/living/carbon/human/H)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	if(!H.mind) return FALSE

	if("assigned_role" in H.mind.vars && istext(H.mind.vars["assigned_role"]))
		var/rn = lowertext("[H.mind.vars["assigned_role"]]")
		if(findtext(rn, "bandit") || findtext(rn, "wretch"))
			return TRUE

	return FALSE

/proc/_rt_antag_tier(mob/living/carbon/human/H)
	if(_rt_mob_has_antag_datum(H, /datum/antagonist/lich)) return 3
	if(_rt_mob_has_antag_datum(H, /datum/antagonist/werewolf)) return 2
	if(_rt_is_bandit_or_wretch(H)) return 1
	return 0

/proc/_rt_pick_unique(list/src_list, count)
	var/list/candidates = list()
	if(islist(src_list))
		for(var/X in src_list)
			candidates += X

	var/list/out = list()
	var/left = count
	while(left > 0 && candidates.len)
		var/ch = pick(candidates)
		out += ch
		candidates -= ch
		left--
	return out

/proc/_rt_skill_names(list/type_list)
	var/list/names = list()
	if(islist(type_list))
		for(var/T in type_list)
			if(!ispath(T, /datum/skill)) continue
			if(!_is_leaf_type(T)) continue

			var/datum/skill/SK = new T
			if(SK && istext(SK.name) && length(SK.name))
				names += SK.name
			else
				names += "[T]"
			if(SK) qdel(SK)
	return names

/proc/_rt_flaw_names(list/type_list)
	var/list/names = list()
	for(var/datum/charflaw/vice_path as anything in type_list)
		names += initial(vice_path.name)
	return names

/proc/_rt_all_job_types_master()
	var/list/L = list(
		/datum/job/roguetown/jester,
		/datum/job/roguetown/veteran,
		/datum/job/roguetown/clerk,
		/datum/job/roguetown/wapprentice,
		/datum/job/roguetown/servant,
		/datum/job/roguetown/butler,
		/datum/job/roguetown/apothecary,
		/datum/job/roguetown/magician,
		/datum/job/roguetown/prince,
		/datum/job/roguetown/councillor,
		/datum/job/roguetown/physician,
		/datum/job/roguetown/marshal,
		/datum/job/roguetown/captain,
		/datum/job/roguetown/hand,
		/datum/job/roguetown/knight,
		/datum/job/roguetown/lady,
		/datum/job/roguetown/lord,
		/datum/job/roguetown/steward,
		/datum/job/roguetown/villager,
		/datum/job/roguetown/nightmaiden,
		/datum/job/roguetown/beggar,
		/datum/job/roguetown/cook,
		/datum/job/roguetown/knavewench,
		/datum/job/roguetown/lunatic,
		/datum/job/roguetown/farmer,
		/datum/job/roguetown/orphan,
		/datum/job/roguetown/shophand,
		/datum/job/roguetown/niteman,
		/datum/job/roguetown/archivist,
		/datum/job/roguetown/barkeep,
		/datum/job/roguetown/guildmaster,
		/datum/job/roguetown/guildsman,
		/datum/job/roguetown/tailor,
		/datum/job/roguetown/merchant,
		/datum/job/roguetown/pilgrim,
		/datum/job/roguetown/adventurer,
		/datum/job/roguetown/mercenary,
		/datum/job/roguetown/sergeant,
		/datum/job/roguetown/dungeoneer,
		/datum/job/roguetown/manorguard,
		/datum/job/roguetown/squire,
		/datum/job/roguetown/guardsman
	)

	var/list/out = list()
	for(var/T in L)
		if(!(T in out))
			out += T
	return out

// GLOBAL
// Selectable vices a parishioner can reasonably recognize or ask about.
var/global/list/Q_MERCY_VICES = list(
	/datum/charflaw/mute,
	/datum/charflaw/unintelligible,
	/datum/charflaw/missing_nose,
	/datum/charflaw/noeyeall,
	/datum/charflaw/noeyel,
	/datum/charflaw/noeyer,
	/datum/charflaw/limbloss/arm_l,
	/datum/charflaw/limbloss/arm_r,
	/datum/charflaw/limbloss/leg_l,
	/datum/charflaw/limbloss/leg_r,
	/datum/charflaw/leprosy,
	/datum/charflaw/addiction/corpulent,
	/datum/charflaw/badsight,
	/datum/charflaw/narcoleptic,
	/datum/charflaw/addiction/smoker,
	/datum/charflaw/addiction/alcoholic,
	/datum/charflaw/addiction/caffiend,
)

var/global/list/Q_WITNESS_EFFECTS = list(
	/datum/status_effect/buff/sermon = "Sermon: Attend a Priest's Sermon in the chapel as a Tennite, or an Antipope's Inhumen Sermon outside the chapel as an Inhumen follower.",
	/datum/status_effect/buff/drunk = "Drunk: Drink ordinary ale or wine until the Drunk effect appears.",
	/datum/status_effect/buff/greatsnackbuff = "Great Snack: Eat a squire's delight or stuffed aubergine with cheese.",
	/datum/status_effect/buff/snackbuff = "Snack: Eat a slice of plain cake.",
	/datum/status_effect/buff/sweet = "Sweet: Eat jamtallow.",
	/datum/status_effect/buff/ozium = "Ozium: Use ozium powder.",
	/datum/status_effect/buff/moondust = "Moondust: Use ordinary moondust powder.",
	/datum/status_effect/buff/moondust_purest = "Purest Moondust: Use the iridescent, purest variety of moondust powder.",
	/datum/status_effect/buff/murkwine = "Murkwine: Drink murkwine.",
	/datum/status_effect/buff/starsugar = "Starsugar: Use starsugar powder.",
	/datum/status_effect/buff/weed = "Weed: Have the witness smoke a lit swampleaf zig or cheroot. Start the probe once the Weed effect appears, and have them keep smoking until the probe is complete.",
)

/proc/_rt_available_witness_effects(list/targets)
	var/list/available = list()
	if(!length(targets))
		return available

	// These can be arranged with ordinary food and drink without a specific role online.
	var/static/list/ordinary_effects = list(/datum/status_effect/buff/drunk, /datum/status_effect/buff/greatsnackbuff, /datum/status_effect/buff/snackbuff, /datum/status_effect/buff/sweet)
	available += ordinary_effects
	// Scarce supplies only count when an eligible witness already has the effect.
	for(var/effect in Q_WITNESS_EFFECTS)
		if(!(effect in available) && _rt_has_assignment_match(targets, "sermon_witness", list(effect)))
			available += effect
	if(/datum/status_effect/buff/sermon in available)
		return available

	var/has_tennite_listener = FALSE
	var/has_inhumen_listener = FALSE
	for(var/mob/living/carbon/human/target as anything in targets)
		has_tennite_listener ||= istype(target.patron, /datum/patron/divine)
		has_inhumen_listener ||= istype(target.patron, /datum/patron/inhumen)
	if(!has_tennite_listener && !has_inhumen_listener)
		return available

	for(var/mob/living/carbon/human/preacher in GLOB.player_list)
		if(!preacher.client || preacher.stat != CONSCIOUS || !preacher.mind)
			continue
		if((has_tennite_listener && (/mob/living/carbon/human/proc/completesermon in preacher.verbs)) || (has_inhumen_listener && (/mob/living/carbon/human/proc/completesermon_evil in preacher.verbs)))
			available += /datum/status_effect/buff/sermon
			break
	return available

// ---------------------------------------------------------------------
//
//  THE QUEST TOKEN TREE SHIT STARTS HERE
//
// ---------------------------------------------------------------------

/obj/item/quest_token
	name = "quest token"
	desc = "A token tied to a task."
	icon = 'icons/roguetown/items/misc.dmi'
	w_class = WEIGHT_CLASS_TINY

	var/owner_ckey = ""
	var/owner_name = ""
	var/reward_amount = 250
	var/in_use = FALSE
	var/assignment_kind
	var/list/assignment_options

/proc/_rt_targeted_assignment_usage()
	return "<b>Peaceful use.</b> With combat mode off, click an eligible character with the item to ask them to accept it. If they accept, they gain Boon of the Parish for 20 minutes (+1 Perception and +1 Intelligence).<br><br>" + \
		"<b>Forced use.</b> With combat mode on, click an eligible character with the item and stay within reach until the action completes (6 seconds at normal speed). This applies Scorn of the Parish for 20 minutes (-1 Perception and -1 Intelligence) without asking them to accept."

/obj/item/quest_token/get_mechanics_examine(mob/user)
	. = ..()
	if(assignment_kind)
		. += _rt_targeted_assignment_usage()

/obj/item/quest_token/Initialize()
	. = ..()
	if(!length(owner_name))
		owner_name = "unknown"

/obj/item/quest_token/proc/set_owner(mob/living/carbon/human/H)
	if(!H) return
	if(H.client)
		owner_ckey = H.client.ckey
	else if(istext(H.key))
		owner_ckey = ckey(H.key)
	owner_name = H.real_name || H.name || owner_ckey

/obj/item/quest_token/proc/_find_owner_mob()
	if(!length(owner_ckey))
		return null
	for(var/mob/living/carbon/human/H in world)
		if(H.client && H.client.ckey == owner_ckey)
			return H
	return null

/obj/item/quest_token/proc/_payout(amount, mob/living/carbon/human/completer)
	if(!amount) return
	if(!istype(completer, /mob/living/carbon/human)) return

	var/mob/living/carbon/human/receiver = _find_owner_mob()

	if(!receiver)
		to_chat(completer, span_warning("Owner of this quest token is absent. No favor is awarded."))
		return

	receiver.church_favor += amount

	if(receiver == completer)
		to_chat(receiver, span_notice("+[amount] Favor for completing a miracle quest."))
	else
		to_chat(completer, span_notice("The reward is credited to [owner_name]."))
		to_chat(receiver, span_notice("+[amount] Favor from a completed quest token you created."))

	if(!HAS_TRAIT(receiver, TRAIT_CLERGYRADICAL))
		return

	var/patron_group
	if(istype(receiver.patron, /datum/patron/divine))
		patron_group = /datum/patron/divine
	else if(istype(receiver.patron, /datum/patron/inhumen))
		patron_group = /datum/patron/inhumen
	else
		return

	var/shared_favor = round(amount / 3)
	if(shared_favor < 1)
		return

	var/patron_label = _eclectic_quest_patron_label(receiver.patron)
	for(var/mob/living/carbon/human/H as anything in GLOB.human_list)
		if(H == receiver || QDELETED(H) || !HAS_TRAIT(H, TRAIT_CLERGYRADICAL) || !istype(H.patron, patron_group))
			continue
		if(H.mind?.current != H || !H.mind.key || ckey(H.mind.key) == owner_ckey)
			continue
		H.church_favor += shared_favor
		if(H.client)
			to_chat(H, span_notice("[patron_label] Eclectic completed a quest. I gain [shared_favor] Favor."))

/proc/_eclectic_quest_patron_label(datum/patron/patron)
	switch(patron.type)
		if(/datum/patron/divine/astrata)
			return "An Astratan"
		if(/datum/patron/divine/noc)
			return "A Noccian"
		if(/datum/patron/divine/dendor)
			return "A Dendorite"
		if(/datum/patron/divine/abyssor)
			return "An Abyssorite"
		if(/datum/patron/divine/ravox)
			return "A Ravoxian"
		if(/datum/patron/divine/necra)
			return "A Necran"
		if(/datum/patron/divine/xylix)
			return "A Xylixian"
		if(/datum/patron/divine/pestra)
			return "A Pestran"
		if(/datum/patron/divine/malum)
			return "A Malumite"
		if(/datum/patron/divine/eora)
			return "An Eoran"
		if(/datum/patron/inhumen/zizo)
			return "A Zizite"
		if(/datum/patron/inhumen/matthios)
			return "A Matthiosan"
		if(/datum/patron/inhumen/graggar)
			return "A Graggarite"
		if(/datum/patron/inhumen/baotha)
			return "A Baothan"
	return "A fellow"

/obj/item/quest_token/proc/_ensure_attacker(user)
	if(!istype(user, /mob/living/carbon/human))
		return FALSE
	if(in_use)
		return FALSE
	return TRUE

/proc/_rt_assignment_target_issue(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(target == user)
		return "Choose another player for this quest."
	if(QDELETED(target) || !target.client || target.stat == DEAD)
		return "Target must be a living, connected player."
	if(HAS_TRAIT(target, TRAIT_CLERGYRADICAL))
		return "Eclectic clergy cannot be used as quest targets."
	if(_has_quest_target_mark(target))
		return "This target is already marked by a previous quest."
	return null

/proc/_rt_assignment_targets(mob/living/carbon/human/user)
	var/list/targets = list()
	for(var/mob/living/carbon/human/target in GLOB.player_list)
		if(!_rt_assignment_target_issue(user, target))
			targets += target
	return targets

/proc/_rt_matches_assignment_option(mob/living/carbon/human/target, kind, option)
	switch(kind)
		if("skill_bless")
			return _safe_has_skill_expert(target, option)
		if("blood_draw")
			return _race_satisfies(target, option)
		if("ration_delivery")
			return _rt_matches_assignment_job(target, option)
		if("sermon_minor")
			return _patron_matches(target, option)
		if("sermon_witness")
			return !!target.has_status_effect(option)
		if("flaw_aid")
			return _target_has_flaw(target, option)
	return FALSE

/proc/_rt_has_assignment_match(list/targets, kind, list/options)
	for(var/option in options)
		for(var/mob/living/carbon/human/target as anything in targets)
			if(_rt_matches_assignment_option(target, kind, option))
				return TRUE
	return FALSE

/proc/_rt_filter_assignment_options(list/targets, kind, list/options)
	var/list/matches = list()
	for(var/option in options)
		for(var/mob/living/carbon/human/target as anything in targets)
			if(_rt_matches_assignment_option(target, kind, option))
				matches += option
				break
	return matches

/obj/item/quest_token/proc/matches_assignment_target(mob/living/carbon/human/target)
	for(var/option in assignment_options)
		if(_rt_matches_assignment_option(target, assignment_kind, option))
			return TRUE
	return FALSE

/obj/item/quest_token/proc/get_assignment_target_hint(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(assignment_kind && !_rt_assignment_target_issue(user, target) && matches_assignment_target(target))
		return "They are a suitable subject for your assignment."

/obj/item/quest_token/proc/_ensure_target_player(mob/living/carbon/human/target, mob/living/carbon/human/user)
	var/issue = _rt_assignment_target_issue(user, target)
	if(issue)
		to_chat(user, span_warning(issue))
	return !issue

/obj/item/quest_token/proc/_check_target_reach(mob/living/user, mob/living/target)
	if(QDELETED(user) || QDELETED(target))
		return FALSE
	var/turf/user_turf = get_turf(user)
	var/turf/target_turf = get_turf(target)
	if(!user_turf || !target_turf || user_turf.z != target_turf.z || !user.Adjacent(target))
		to_chat(user, span_warning("I can no longer reach them."))
		return FALSE
	return TRUE

/obj/item/quest_token/proc/_wait_for_target_offer(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/combat_offer = _quest_user_in_combat_mode(user)
	var/delay = combat_offer ? (6 SECONDS) : (2 SECONDS)
	if(!do_after(user, delay, target = target))
		return FALSE

	// Switching modes must not let a short offer become forced.
	return _quest_user_in_combat_mode(user) == combat_offer

/obj/item/quest_token/proc/_complete_target_quest(mob/living/carbon/human/H, mob/living/carbon/human/user)
	if(!istype(H, /mob/living/carbon/human)) return FALSE
	if(!istype(user, /mob/living/carbon/human)) return FALSE
	if(QDELETED(src) || H == user) return FALSE

	if(!_check_target_reach(user, H))
		return FALSE

	if(!_ensure_target_player(H, user))
		return FALSE
	if(!matches_assignment_target(H))
		to_chat(user, span_warning("They no longer meet the requirements of this assignment."))
		return FALSE

	if(_quest_user_in_combat_mode(user))
		if(istype(src, /obj/item/quest_token/ration_delivery))
			user.visible_message(
				span_warning("[user] mutters a vile prayer over the bread before forcing it down [H]'s throat!"),
				span_warning("I mutter a vile prayer over the bread before forcing it down [H]'s throat!")
			)
		else
			user.visible_message(
				span_warning("[user] forces [src] upon [H]."),
				span_warning("I force [src] upon [H].")
			)
		_apply_parish_scorn(H)
		_payout(reward_amount, user)
		qdel(src)
		return TRUE

	// Native alerts have no timeout. Use TGUI even for players who prefer native prompts.
	var/answer = tgui_alert(H, "[user] offers [src.name]. Accept it?", src.name, list("Accept", "Refuse"), timeout = 30 SECONDS, force_tgui = TRUE)
	if(QDELETED(src) || QDELETED(user) || !user.client)
		return FALSE

	if(answer != "Accept")
		if(answer == "Refuse")
			to_chat(user, span_warning("[H] refuses."))
			if(!QDELETED(H))
				to_chat(H, span_notice("You refuse [src.name]."))
		else
			to_chat(user, span_notice("My offer went unanswered."))
		return FALSE

	if(user.incapacitated() || !user.is_holding(src))
		to_chat(user, span_warning("I can no longer complete the offer."))
		return FALSE

	if(!_check_target_reach(user, H))
		return FALSE

	if(!_ensure_target_player(H, user))
		return FALSE
	if(!matches_assignment_target(H))
		to_chat(user, span_warning("They no longer meet the requirements of this assignment."))
		return FALSE

	_apply_parish_boon(H)
	if(istype(src, /obj/item/quest_token/ration_delivery))
		H.put_in_hands(new /obj/item/reagent_containers/food/snacks/rogue/raisinbreadslice(get_turf(H)))
	_payout(reward_amount, user)
	qdel(src)
	return TRUE

// ---------------------------------------------------------------------
// QUEST TOKENS
// ---------------------------------------------------------------------

/obj/item/quest_token/skill_bless
	name = "mark of craft"
	desc = "A token for an assignment concerning skilled trades."
	icon_state = "questbless"
	assignment_kind = "skill_bless"

/obj/item/quest_token/skill_bless/attack(target, user)
	if(!istype(target, /mob/living/carbon/human)) return ..()
	if(!_ensure_attacker(user)) return

	var/mob/living/carbon/human/H = target
	var/mob/living/carbon/human/U = user
	if(!_ensure_target_player(H, U)) return

	if(!matches_assignment_target(H))
		to_chat(U, span_warning("They are not an EXPERT of the required skills."))
		return

	in_use = TRUE
	if(!_wait_for_target_offer(U, H))
		in_use = FALSE
		return


	if(!_complete_target_quest(H, U))
		in_use = FALSE
	return

/obj/item/quest_token/blood_draw
	name = "sanctified lancet"
	desc = "A lancet for an assignment concerning bloodlines."
	icon_state = "questblood"
	assignment_kind = "blood_draw"

/obj/item/quest_token/blood_draw/attack(target, user)
	if(!istype(target, /mob/living/carbon/human)) return ..()
	if(!_ensure_attacker(user)) return

	var/mob/living/carbon/human/H = target
	var/mob/living/carbon/human/U = user
	if(!_ensure_target_player(H, U)) return

	if(!matches_assignment_target(H))
		to_chat(U, span_warning("They are not of the required bloodline(s)."))
		return

	in_use = TRUE
	if(!_wait_for_target_offer(U, H))
		in_use = FALSE
		return


	if(!_complete_target_quest(H, U))
		in_use = FALSE
	return

/obj/item/quest_token/coin_chest
	name = "tithe chest"
	desc = "Collect mammon for the tithe. At least one other player must contribute."
	icon_state = "questdonate"
	var/sum = 0
	var/required_sum = 250
	var/has_outside_donation = FALSE

/obj/item/quest_token/coin_chest/attackby(I, user, params)
	if(!I || !_ensure_attacker(user))
		return
	if(istype(I, /obj/item/roguecoin/gilbranze) || istype(I, /obj/item/roguecoin/inqcoin))
		return
	if(!istype(I, /obj/item/roguecoin))
		return ..()
	var/mob/living/carbon/human/U = user
	if(!U.client || !length(owner_ckey))
		return

	var/outside_donation = U.client.ckey != owner_ckey
	if(sum >= required_sum && !outside_donation)
		to_chat(U, span_notice("The tithe has enough mammon. Ask another player to contribute."))
		return

	var/obj/item/roguecoin/C = I
	var/value = C.get_real_price()
	if(value <= 0)
		return
	var/complete = sum + value >= required_sum && (has_outside_donation || outside_donation)
	if(complete && !_find_owner_mob())
		to_chat(U, span_warning("Wait for [owner_name] to return before completing the tithe."))
		return

	sum += value
	has_outside_donation = has_outside_donation || outside_donation
	qdel(C)
	to_chat(U, span_notice("Deposited. Current tithe: [sum]."))
	if(complete)
		to_chat(U, span_notice("The chest accepts the tithe."))
		_payout(reward_amount, U)
		qdel(src)
	else if(sum >= required_sum)
		to_chat(U, span_notice("Ask another player to contribute to complete the tithe."))

/obj/item/quest_token/reliquary
	name = "sealed reliquary"
	desc = "Solve the code. It does not expire."
	icon_state = "questcode"

	var/code = "0000"
	var/list/bonus_patron_names = list()
	var/next_attempt_ds = 0

/obj/item/quest_token/reliquary/Initialize()
	. = ..()

	if(!length(code) || code == "0000")
		code = generate_reliquary_code()
	else
		if(!(code in GLOB.generated_reliquary_codes))
			GLOB.generated_reliquary_codes += code

	if(!islist(bonus_patron_names) || !bonus_patron_names.len)
		var/list/fallback = list("Astrata","Noc","Dendor","Abyssor","Ravox","Necra","Xylix","Pestra","Malum","Eora")
		bonus_patron_names = list(pick(fallback))

	next_attempt_ds = world.time

/obj/item/quest_token/reliquary/examine(mob/user)
	. = ..()

	if(!islist(bonus_patron_names) || !bonus_patron_names.len)
		return

	if(istype(user, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = user
		if(_patron_matches_any(H, bonus_patron_names))
			. += "<br><span class='notice'>Divine insight: <b>[code]</b></span>"
		else
			. += "<br><span class='info'>Followers of [jointext(bonus_patron_names, ", ")] see the code clearly.</span>"

/obj/item/quest_token/reliquary/proc/_ensure_ui_access(mob/living/user)
	if(!user) return FALSE
	if(!user.canUseTopic(src, TRUE)) return FALSE
	if(get_dist(user, src) > 1) return FALSE
	return TRUE

/obj/item/quest_token/reliquary/attack_hand(mob/living/user)
	. = ..()
	if(!_ensure_attacker(user)) return
	if(!_ensure_ui_access(user)) return

	user.set_machine(src)

	var/locked = (world.time < next_attempt_ds)
	var/left = max(0, next_attempt_ds - world.time)
	var/left_s = round(left / 10)
	var/m = left_s / 60
	var/s = left_s % 60
	var/s2 = (s < 10) ? "0[s]" : "[s]"

	var/html = "<center><b>Sealed Reliquary</b></center><hr>"
	html += "Enter the 4-digit code to open the box.<br>"
	html += "<b>Attempts:</b> once every <b>20 seconds</b>.<br>"
	html += "<b>Hint:</b> <span style='color:#2ecc71'>green</span> = correct place, "
	html += "<span style='color:#f1c40f'>yellow</span> = correct digit wrong place.<br><br>"

	if(locked)
		html += "<span style='color:#7f8c8d'>Next attempt in [m]:[s2]</span>"
	else
		html += "<a href='?src=[REF(src)];trycode=1'>Try code</a>"

	var/datum/browser/B = new(user, "RELIQUARY_UI", "Sealed Reliquary", 360, 220)
	B.set_content(html)
	B.open()
	return TRUE

/obj/item/quest_token/reliquary/Topic(href, href_list)
	. = ..()
	if(!usr) return
	if(!_ensure_attacker(usr)) return
	if(!_ensure_ui_access(usr)) return

	var/mob/living/carbon/human/U = usr

	if(_has_quest_target_mark(U))
		to_chat(U, span_warning("You are already marked by a previous quest."))
		return

	if(href_list["trycode"])
		if(world.time < next_attempt_ds)
			attack_hand(U)
			return

		var/guess = input(U, "Enter 4 digits (0-9).", "Reliquary") as null|text
		if(QDELETED(src) || QDELETED(U) || !_ensure_ui_access(U))
			return
		if(_has_quest_target_mark(U))
			to_chat(U, span_warning("You are already marked by a previous quest."))
			return
		if(world.time < next_attempt_ds)
			attack_hand(U)
			return
		if(isnull(guess))
			attack_hand(U)
			return

		guess = copytext(guess, 1, 5)
		if(!_is_digit_string(guess) || length(guess) != 4)
			to_chat(U, span_warning("Needs exactly four digits 0-9."))
			attack_hand(U)
			return

		var/correct_pos = 0
		for(var/i = 1 to 4)
			if(copytext(code, i, i + 1) == copytext(guess, i, i + 1))
				correct_pos++

		var/correct_digit = 0
		for(var/d = 0 to 9)
			var/ds = "[d]"
			var/nc = _digit_count(code, ds)
			var/ng = _digit_count(guess, ds)
			correct_digit += min(nc, ng)
		correct_digit -= correct_pos

		next_attempt_ds = world.time + (20 SECONDS)

		if(guess == code)
			to_chat(U, span_notice("The reliquary opens."))
			_payout(reward_amount, U)
			qdel(src)
			return
		else
			to_chat(U, "<span class='notice'>Feedback - <span style='color:#2ecc71'>green</span>: [correct_pos], <span style='color:#f1c40f'>yellow</span>: [correct_digit]</span>")

		attack_hand(U)
		return

/obj/item/quest_token/ration_delivery
	name = "sacramental bread"
	desc = "Bread set aside for a blessing or a curse."
	icon_state = "questration"
	assignment_kind = "ration_delivery"

/obj/item/quest_token/ration_delivery/get_mechanics_examine(mob/user)
	. = ..()
	. += "An accepted offer gives the recipient a slice of raisin bread. Forced use consumes the cursed bread."

/obj/item/quest_token/ration_delivery/attack(target, user)
	if(!istype(target, /mob/living/carbon/human)) return ..()
	if(!_ensure_attacker(user)) return

	var/mob/living/carbon/human/H = target
	var/mob/living/carbon/human/U = user
	if(!_ensure_target_player(H, U)) return

	if(!matches_assignment_target(H))
		to_chat(U, span_warning("They are not in any of the required professions."))
		return

	in_use = TRUE
	if(!_wait_for_target_offer(U, H))
		in_use = FALSE
		return


	if(!_complete_target_quest(H, U))
		in_use = FALSE
		return

/obj/item/quest_token/donation_box
	name = "offering coffer"
	desc = "Ask another player to place a requested offering inside."
	icon_state = "questbox"
	var/list/need_types = list()
	var/collected = FALSE

/obj/item/quest_token/donation_box/attackby(I, user, params)
	if(collected || !I) return
	if(!_ensure_attacker(user)) return

	var/mob/living/carbon/human/U = user
	if(!U.client || !length(owner_ckey))
		return
	if(U.client.ckey == owner_ckey)
		to_chat(U, span_notice("Ask another player to place the offering in the coffer."))
		return

	for(var/T in need_types)
		if(istype(I, T))
			if(!_find_owner_mob())
				to_chat(U, span_warning("Wait for [owner_name] to return before making the offering."))
				return
			collected = TRUE
			qdel(I)
			to_chat(U, span_notice("The offering is accepted."))
			_payout(reward_amount, U)
			qdel(src)
			return

	to_chat(U, span_warning("This is not an acceptable offering."))

/obj/item/quest_token/sermon_minor
	name = "sermon token"
	desc = "A sermon token for an assignment concerning patronage."
	icon_state = "questbless"
	assignment_kind = "sermon_minor"

/obj/item/quest_token/sermon_minor/Initialize()
	. = ..()
	if(!islist(assignment_options) || !assignment_options.len)
		var/list/fallback = list("Astrata","Noc","Dendor","Abyssor","Ravox","Necra","Xylix","Pestra","Malum","Eora")
		assignment_options = list(pick(fallback))

/obj/item/quest_token/sermon_minor/examine(mob/user)
	. = ..()
	if(islist(assignment_options) && assignment_options.len)
		. += "<br><span class='info'>This sermon seeks a follower of: <b>[jointext(assignment_options, ", ")]</b>.</span>"

/obj/item/quest_token/sermon_minor/attack(mob/living/target, mob/living/user)
	if(!istype(target, /mob/living/carbon/human))
		return ..()
	if(!_ensure_attacker(user))
		return

	var/mob/living/carbon/human/H = target
	var/mob/living/carbon/human/U = user
	if(!_ensure_target_player(H, U))
		return

	if(!matches_assignment_target(H))
		to_chat(U, span_warning("They do not follow any required patron."))
		return

	U.visible_message(
		span_notice("[U] begins a brief sermon to [H]."),
		span_notice("I begin a brief sermon to [H].")
	)

	in_use = TRUE
	if(!_wait_for_target_offer(U, H))
		in_use = FALSE
		return


	if(!_complete_target_quest(H, U))
		in_use = FALSE
		return

	U.visible_message(
		span_notice("[U] finishes the sermon for [H]."),
		span_notice("I finish the sermon for [H].")
	)
	return TRUE

/obj/item/quest_token/sermon_witness
	name = "pharmacology probe"
	desc = "An instrument for recording a subject's reaction."
	icon_state = "questflaw"
	assignment_kind = "sermon_witness"

/obj/item/quest_token/sermon_witness/Initialize()
	. = ..()
	if(!islist(assignment_options) || !assignment_options.len)
		if(islist(Q_WITNESS_EFFECTS) && Q_WITNESS_EFFECTS.len)
			assignment_options = list()
			for(var/effect in Q_WITNESS_EFFECTS)
				assignment_options += effect
		else
			assignment_options = list(/datum/status_effect/buff/sermon)

/obj/item/quest_token/sermon_witness/attack(target, user)
	if(!istype(target, /mob/living/carbon/human))
		return ..()
	if(!_ensure_attacker(user))
		return

	var/mob/living/carbon/human/H = target
	var/mob/living/carbon/human/U = user
	if(!_ensure_target_player(H, U))
		return

	if(!matches_assignment_target(H))
		to_chat(U, span_warning("They do not bear any of the required effects."))
		return

	in_use = TRUE
	if(!_wait_for_target_offer(U, H))
		in_use = FALSE
		return


	if(!_complete_target_quest(H, U))
		in_use = FALSE
	return

/obj/item/quest_token/flaw_aid
	name = "mercy charm"
	desc = "A charm for an assignment concerning vices."
	icon_state = "questflaw"
	assignment_kind = "flaw_aid"

/obj/item/quest_token/flaw_aid/attack(target, user)
	if(!istype(target, /mob/living/carbon/human)) return ..()
	if(!_ensure_attacker(user)) return

	var/mob/living/carbon/human/H = target
	var/mob/living/carbon/human/U = user
	if(!_ensure_target_player(H, U)) return

	if(!matches_assignment_target(H))
		to_chat(U, span_warning("Target does not bear any of the required flaws."))
		return

	in_use = TRUE
	if(!_wait_for_target_offer(U, H))
		in_use = FALSE
		return


	if(!_complete_target_quest(H, U))
		in_use = FALSE
	return

// ---------------------------------------------------------------------
// quest fliff
// ---------------------------------------------------------------------

/proc/_rt_patron_name_pool()
	build_divine_patrons_index()
	var/list/pool = list()
	if(divine_patrons_index && divine_patrons_index.len)
		for(var/n in divine_patrons_index)
			pool += "[n]"
	else
		pool = list("Astrata","Noc","Dendor","Abyssor","Ravox","Necra","Xylix","Pestra","Malum","Eora")
	return pool

/proc/_rt_has_offering_donor(mob/living/carbon/human/user)
	for(var/mob/living/carbon/human/donor in GLOB.player_list)
		if(donor != user && donor.client && donor.stat != DEAD)
			return TRUE
	return FALSE

/proc/_rt_build_full_quest_set(list/targets, has_offering_donor)
	var/list/archetypes = list()

	var/list/skill_cands = list()
	var/list/blocked_skills = list(
		/datum/skill/magic/blood
	)

	for(var/t in typesof(/datum/skill))
		if(t == /datum/skill)
			continue
		if(!_is_leaf_type(t))
			continue
		if(t in blocked_skills)
			continue

		var/datum/skill/skill_path = t
		if(initial(skill_path.name))
			skill_cands += t

	var/list/race_keys_master = list(
		"northern_human","dwarf","dark_elf","wood_elf","half_elf","half_orc",
		"goblin","kobold","lizard","aasimar","tiefling","halfkin","wildkin",
		"critter","dracon","axian","tabaxi","vulp","lupian",
		"moth","lamia","harpy","dullahan","arachnid","ooze"
	)

	var/list/candidate_types_master = list(
		/obj/item/ingot/iron,
		/obj/item/ingot/steel,
		/obj/item/rogueweapon/spear/billhook,
		/obj/item/gun/ballistic/revolver/grenadelauncher/crossbow,
		/obj/item/clothing/neck/roguetown/chaincoif,
		/obj/item/clothing/wrists/roguetown/bracers,
		/obj/item/reagent_containers/powder/spice,
		/obj/item/reagent_containers/glass/cup/ceramic/fancy,
		/obj/item/polishing_cream,
		/obj/item/reagent_containers/food/snacks/grown/manabloom,
		/obj/item/roguegem/green,
		/obj/item/roguegem/violet,
		/obj/item/roguegem/amethyst
	)
	if(!candidate_types_master.len)
		candidate_types_master = list(/obj/item/ingot/iron)

	var/list/patron_pool = _rt_patron_name_pool()
	var/list/job_pool = _rt_all_job_types_master()
	var/list/sermon_patrons = _rt_filter_assignment_options(targets, "sermon_minor", patron_pool)

	skill_cands = _rt_filter_assignment_options(targets, "skill_bless", skill_cands)
	race_keys_master = _rt_filter_assignment_options(targets, "blood_draw", race_keys_master)
	job_pool = _rt_filter_assignment_options(targets, "ration_delivery", job_pool)
	var/list/flaw_cands = _rt_filter_assignment_options(targets, "flaw_aid", Q_MERCY_VICES)

	var/list/diff_generic = list(
		"easy"   = list("count" = 5, "reward" = 100),
		"medium" = list("count" = 3, "reward" = 150),
		"hard"   = list("count" = 1, "reward" = 200)
	)

	if(has_offering_donor)
		var/list/diff_tithe = list(
			"easy"   = list("required_sum" = 100, "reward" = 100),
			"medium" = list("required_sum" = 150, "reward" = 150),
			"hard"   = list("required_sum" = 200, "reward" = 200)
		)

		var/list/tithe_diffs = list()
		for(var/dn4 in diff_tithe)
			var/list/D4 = diff_tithe[dn4]
			var/need_sum = D4["required_sum"]
			var/rew4 = D4["reward"]

			tithe_diffs[dn4] = list(
				"diff"       = dn4,
				"desc"       = "Collect at least [need_sum] mammon in the chest, with a donation from another player.",
				"reward"     = rew4,
				"token_path" = /obj/item/quest_token/coin_chest,
				"params"     = list("required_sum" = need_sum),
				"spawned"    = FALSE
			)

		archetypes += list(list(
			"kind"          = "coin_chest",
			"title"         = "Tithe",
			"accepted_diff" = "",
			"difficulties"  = tithe_diffs
		))

	var/list/skill_diffs = list()
	for(var/dn2 in diff_generic)
		var/list/D2 = diff_generic[dn2]
		var/ccount2 = D2["count"]
		var/rew2 = D2["reward"]

		var/list/picked_skills = _rt_pick_unique(skill_cands, ccount2)
		if(!picked_skills.len) continue

		var/list/skill_names = _rt_skill_names(picked_skills)
		var/skills_desc_txt = html_attr(jointext(skill_names, ", "))

		skill_diffs[dn2] = list(
			"diff"       = dn2,
			"desc"       = "Bless or curse someone with Expert rank or higher in any of these skills: [skills_desc_txt].",
			"reward"     = rew2,
			"token_path" = /obj/item/quest_token/skill_bless,
			"params"     = list("target_options" = picked_skills),
			"spawned"    = FALSE
		)

	if(skill_diffs.len)
		archetypes += list(list(
			"kind"          = "skill_bless",
			"title"         = "Find Expertise",
			"accepted_diff" = "",
			"difficulties"  = skill_diffs
		))

	var/list/blood_diffs = list()
	for(var/dn3 in diff_generic)
		var/list/D3 = diff_generic[dn3]
		var/ccount3 = D3["count"]
		var/rew3 = D3["reward"]

		var/list/picked_races = _rt_pick_unique(race_keys_master, ccount3)
		if(!picked_races.len) continue

		var/list/race_labels = list()
		for(var/race_key in picked_races)
			race_labels += _blood_research_race_label(race_key)

		var/races_desc_txt = html_attr(jointext(race_labels, ", "))

		blood_diffs[dn3] = list(
			"diff"       = dn3,
			"desc"       = "Take blood from ANY of: [races_desc_txt].",
			"reward"     = rew3,
			"token_path" = /obj/item/quest_token/blood_draw,
			"params"     = list("target_options" = picked_races),
			"spawned"    = FALSE
		)

	if(blood_diffs.len)
		archetypes += list(list(
			"kind"          = "blood_draw",
			"title"         = "Blood Research",
			"accepted_diff" = "",
			"difficulties"  = blood_diffs
		))

	var/list/ration_diffs = list()
	for(var/dn6 in diff_generic)
		var/list/D6 = diff_generic[dn6]
		var/ccount6 = D6["count"]
		var/rew6 = D6["reward"]

		var/list/picked_jobs = _rt_pick_unique(job_pool, ccount6)
		if(!picked_jobs.len) continue

		var/list/job_names = list()
		for(var/JT in picked_jobs)
			job_names += html_attr(_rt_job_display_name(JT))

		var/jobs_desc_txt = jointext(job_names, ", ")

		ration_diffs[dn6] = list(
			"diff"       = dn6,
			"desc"       = "Offer blessed bread or force cursed bread upon someone in any of these professions: [jobs_desc_txt].",
			"reward"     = rew6,
			"token_path" = /obj/item/quest_token/ration_delivery,
			"params"     = list("target_options" = picked_jobs),
			"spawned"    = FALSE
		)

	if(ration_diffs.len)
		archetypes += list(list(
			"kind"          = "ration_delivery",
			"title"         = "Deliver Ration",
			"accepted_diff" = "",
			"difficulties"  = ration_diffs
		))

	if(has_offering_donor)
		var/list/donate_diffs = list()
		for(var/dn7 in diff_generic)
			var/list/D7 = diff_generic[dn7]
			var/ccount7 = D7["count"]
			var/rew7 = D7["reward"]

			var/list/picked_types = _rt_pick_unique(candidate_types_master, ccount7)
			if(!picked_types.len) continue

			var/list/item_names = list()
			for(var/T in picked_types)
				item_names += html_attr(_rt_type_display_name(T))
			var/items_desc_txt = jointext(item_names, ", ")

			donate_diffs[dn7] = list(
				"diff"       = dn7,
				"desc"       = "Ask another player to place one of these offerings into the coffer: [items_desc_txt].",
				"reward"     = rew7,
				"token_path" = /obj/item/quest_token/donation_box,
				"params"     = list("need_types" = picked_types),
				"spawned"    = FALSE
			)

		if(donate_diffs.len)
			archetypes += list(list(
				"kind"          = "donation_box",
				"title"         = "Offering of Supplies",
				"accepted_diff" = "",
				"difficulties"  = donate_diffs
			))

	var/list/sermon_minor_diffs = list()
	for(var/dn8 in diff_generic)
		var/list/D8 = diff_generic[dn8]
		var/ccount8 = D8["count"]
		var/rew8 = D8["reward"]

		var/list/picked_patrons = _rt_pick_unique(sermon_patrons, ccount8)
		if(!picked_patrons.len) continue

		var/patrons_desc_txt = html_attr(jointext(picked_patrons, ", "))

		sermon_minor_diffs[dn8] = list(
			"diff"       = dn8,
			"desc"       = "Offer a Minor Sermon to a follower of any of these patrons or force it upon them: [patrons_desc_txt].",
			"reward"     = rew8,
			"token_path" = /obj/item/quest_token/sermon_minor,
			"params"     = list("target_options" = picked_patrons),
			"spawned"    = FALSE
		)

	if(sermon_minor_diffs.len)
		archetypes += list(list(
			"kind"          = "sermon_minor",
			"title"         = "Minor Sermon",
			"accepted_diff" = "",
			"difficulties"  = sermon_minor_diffs
		))

	var/list/box_diffs = list()
	for(var/dn5 in diff_generic)
		var/list/D5 = diff_generic[dn5]
		var/ccount5 = D5["count"]
		var/rew5 = D5["reward"]

		var/list/picked_patrons2 = _rt_pick_unique(patron_pool, ccount5)
		if(!picked_patrons2.len) continue

		var/patrons_hint_txt = html_attr(jointext(picked_patrons2, ", "))

		box_diffs[dn5] = list(
			"diff"       = dn5,
			"desc"       = "Solve a 4-digit code (followers of [patrons_hint_txt] can see it).",
			"reward"     = rew5,
			"token_path" = /obj/item/quest_token/reliquary,
			"params"     = list("bonus_patron_names" = picked_patrons2),
			"spawned"    = FALSE
		)

	if(box_diffs.len)
		archetypes += list(list(
			"kind"          = "reliquary",
			"title"         = "The Riddle of the Box",
			"accepted_diff" = "",
			"difficulties"  = box_diffs
		))

	var/list/witness_diffs = list()
	var/list/witness_pool = _rt_available_witness_effects(targets)
	for(var/dn9 in diff_generic)
		var/list/D9 = diff_generic[dn9]
		var/rew9 = D9["reward"]

		var/cn9 = 1
		if("count" in D9 && isnum(D9["count"]))
			cn9 = D9["count"]

		if(!length(witness_pool))
			break
		var/list/picked = _rt_pick_unique(witness_pool, cn9)

		var/list/instructions = list()
		for(var/effect in picked)
			instructions += html_attr(Q_WITNESS_EFFECTS[effect])
		var/effects_desc_txt = jointext(instructions, "<br>")

		witness_diffs[dn9] = list(
			"diff"       = dn9,
			"desc"       = "Record the reaction while the target has any of these effects:<br>[effects_desc_txt]",
			"reward"     = rew9,
			"token_path" = /obj/item/quest_token/sermon_witness,
			"params"     = list("target_options" = picked),
			"spawned"    = FALSE
		)

	if(length(witness_diffs))
		archetypes += list(list(
			"kind"          = "sermon_witness",
			"title"         = "Record the Reaction",
			"accepted_diff" = "",
			"difficulties"  = witness_diffs
		))

	var/list/flaw_diffs = list()
	for(var/dn10 in diff_generic)
		var/list/D10 = diff_generic[dn10]
		var/ccount10 = D10["count"]
		var/rew10 = D10["reward"]

		var/list/picked_flaws = _rt_pick_unique(flaw_cands, ccount10)
		if(!picked_flaws.len) continue

		var/list/flaw_names = _rt_flaw_names(picked_flaws)
		var/flaws_desc_txt = html_attr(jointext(flaw_names, ", "))

		flaw_diffs[dn10] = list(
			"diff"       = dn10,
			"desc"       = "Soothe or scorn someone with any of these vices: [flaws_desc_txt].",
			"reward"     = rew10,
			"token_path" = /obj/item/quest_token/flaw_aid,
			"params"     = list("target_options" = picked_flaws),
			"spawned"    = FALSE
		)

	if(flaw_diffs.len)
		archetypes += list(list(
			"kind"          = "flaw_aid",
			"title"         = "Mercy",
			"accepted_diff" = "",
			"difficulties"  = flaw_diffs
		))

	return archetypes

/proc/_rt_shuffle_list(list/L)
	if(!islist(L))
		return list()
	var/list/out = L.Copy()
	if(out.len <= 1)
		return out
	for(var/i = 1, i <= out.len - 1, i++)
		var/j = rand(i, out.len)
		if(j != i)
			var/tmp = out[i]
			out[i] = out[j]
			out[j] = tmp
	return out

/proc/_rt_build_player_quest_set(mob/living/carbon/human/H, list/existing, list/targets)
	if(!H) return list()
	if(isnull(targets))
		targets = _rt_assignment_targets(H)
	var/list/full = _rt_build_full_quest_set(targets, length(targets) || _rt_has_offering_donor(H))
	if(!islist(full) || !full.len)
		return list()
	full = _rt_shuffle_list(full)

	var/list/final_list = existing ? existing.Copy() : list()
	var/list/used_kinds = list()
	for(var/list/slot in final_list)
		used_kinds += slot["kind"]

	for(var/i = 1, i <= full.len && final_list.len < 3, i++)
		var/list/arch = full[i]
		if(!islist(arch)) continue
		var/k = arch["kind"]
		if(!istext(k) || !length(k))
			k = "[arch["title"]]"
		if(k in used_kinds)
			continue
		used_kinds += k
		arch["accepted_diff"] = ""
		var/list/diffs = arch["difficulties"]
		if(islist(diffs))
			for(var/dkey in diffs)
				var/list/D = diffs[dkey]
				if(!islist(D)) continue
				D["spawned"] = FALSE
				diffs[dkey] = D
			arch["difficulties"] = diffs

		final_list += list(arch)

	return final_list

/// Witness effects can be arranged after accepting. Check whether any listed effect is still attainable.
/proc/_rt_assignment_row_available(kind, list/row, list/targets, has_offering_donor, list/witness_pool)
	if(!islist(row))
		return FALSE
	if(kind == "coin_chest" || kind == "donation_box")
		return has_offering_donor
	var/list/params = row["params"]
	var/list/options = params?["target_options"]
	if(!options)
		return TRUE
	if(kind == "sermon_witness")
		if(isnull(witness_pool))
			witness_pool = _rt_available_witness_effects(targets)
		for(var/effect in options)
			if(effect in witness_pool)
				return TRUE
		return FALSE
	return _rt_has_assignment_match(targets, kind, options)

/proc/_rt_assignment_can_replace(list/slot, list/targets, has_offering_donor, list/witness_pool)
	var/list/difficulties = slot["difficulties"]
	var/accepted = slot["accepted_diff"]
	if(accepted)
		var/datum/weakref/token_ref = slot["token_ref"]
		var/obj/item/quest_token/token = token_ref?.resolve()
		if(QDELETED(token) || token.in_use)
			return FALSE
		return !_rt_assignment_row_available(slot["kind"], difficulties[accepted], targets, has_offering_donor, witness_pool)
	if(slot["kind"] == "sermon_witness" && isnull(witness_pool))
		witness_pool = _rt_available_witness_effects(targets)
	for(var/difficulty in difficulties)
		if(_rt_assignment_row_available(slot["kind"], difficulties[difficulty], targets, has_offering_donor, witness_pool))
			return FALSE
	return length(difficulties) > 0

/proc/_rt_riddle_waiting_on_mark(mob/living/carbon/human/user)
	if(!_has_quest_target_mark(user))
		return FALSE
	for(var/mob/living/carbon/human/solver in GLOB.player_list)
		if(solver != user && solver.client && solver.stat != DEAD && !_has_quest_target_mark(solver))
			return FALSE
	return TRUE

/// An unavailable slot has an alternative whenever an unused fallback quest can be played.
/proc/_rt_has_assignment_replacement(list/used_kinds, has_offering_donor, riddle_waiting)
	if(!riddle_waiting && !("reliquary" in used_kinds))
		return TRUE
	return has_offering_donor && (!("coin_chest" in used_kinds) || !("donation_box" in used_kinds))

/proc/_rt_replace_assignment(mob/living/carbon/human/user, index)
	var/list/entries = user.quest_ui_entries
	if(!islist(entries) || !isnum(index) || index != round(index) || index < 1 || index > length(entries))
		return FALSE
	var/list/slot = entries[index]
	var/list/targets = _rt_assignment_targets(user)
	var/has_offering_donor = length(targets) || _rt_has_offering_donor(user)
	if(!_rt_assignment_can_replace(slot, targets, has_offering_donor))
		return FALSE

	var/list/used_kinds = list()
	for(var/list/entry in entries)
		used_kinds += entry["kind"]
	var/riddle_waiting = _rt_riddle_waiting_on_mark(user)
	if(!_rt_has_assignment_replacement(used_kinds, has_offering_donor, riddle_waiting))
		return FALSE
	var/list/replacements = list()
	for(var/list/entry in _rt_build_full_quest_set(targets, has_offering_donor))
		if(!(entry["kind"] in used_kinds) && (entry["kind"] != "reliquary" || !riddle_waiting))
			replacements += list(entry)
	if(!length(replacements))
		return FALSE

	var/datum/weakref/token_ref = slot["token_ref"]
	var/obj/item/quest_token/token = token_ref?.resolve()
	entries[index] = pick(replacements)
	user.quest_offer_revision++
	if(token)
		qdel(token)
	return TRUE

//BUFFS

/datum/status_effect/buff/parish_boon
	id = "parish_boon"
	alert_type = /atom/movable/screen/alert/status_effect/buff/parish_boon
	effectedstats = list("perception" = 1, "intelligence" = 1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/parish_boon
	name = "Boon of the Parish"
	desc = "You accepted a research willingly and bear a modest blessing."
	icon_state = "buff"

/datum/status_effect/debuff/parish_scorn
	id = "parish_scorn"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/parish_scorn
	effectedstats = list("perception" = -1, "intelligence" = -1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/debuff/parish_scorn
	name = "Scorn of the Parish"
	desc = "A research was forced upon you."
	icon_state = "debuff"

/datum/status_effect/debuff/quest_lock
	id = "quest_lock"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/quest_lock
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/debuff/quest_lock
	name = "Edict of the Ten"
	desc = "A legacy status effect kept for compatibility."
	icon_state = "debuff"
