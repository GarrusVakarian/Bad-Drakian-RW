#define DREAM_MARK_IMMUNITY_DURATION (20 MINUTES)
#define DREAM_JAUNT_DAMAGE_LOCKOUT (60 SECONDS)

GLOBAL_LIST_EMPTY(dream_mark_immunity)
GLOBAL_VAR_INIT(dream_mark_link_sequence, 0)

/obj/effect/proc_holder/spell/invoked/mark_target
	name = "Mark Target"
	desc = "Favors fallen players and risen player deadites of any job before choosing a living mark. The mark stays if a corpse rises. Channel Track Marked Target for 10 seconds beside a downed deadite to cure them for one Sylveric. Hit an ordinary living mark with a dream weapon to summon them later. A mark can reject your gaze and force you to seek someone else."
	releasedrain = 75
	chargedrain = 1
	chargetime = 1.5 SECONDS
	recharge_time = 5 MINUTES
	overlay_state = "dream_mark"
	invocations = list("Dream... manifest my vision, bend to my will.")
	invocation_type = "whisper"
	no_early_release = TRUE
	movement_interrupt = FALSE
	charging_slowdown = 1
	associated_skill = /datum/skill/magic/arcane

	// Define roles that are considered valid targets
	// Generally combat ready roles connected to a larger faction.
	var/static/list/valid_target_roles = list(
		"Orthodoxist",
		"Absolver",
		"Templar",
		"Dungeoneer",
		"Sergeant",
		"Man at Arms",
		"Knight",
		"Squire",
		"Mercenary",
		"Warden",
		"Adventurer",
		"Rookie",
		"Vanguard",
	)

	var/mob/living/marked_target = null
	var/obj/effect/proc_holder/spell/invoked/track_mark/tracking_spell = null
	var/living_mark_identity
	var/datum/mind/living_mark_mind
	var/datum/component/dreamwalker_mark/living_mark_component
	var/list/failed_corpse_marks

/obj/effect/proc_holder/spell/invoked/mark_target/Destroy()
	remove_mark(action?.owner?.mind)
	return ..()

/obj/effect/proc_holder/spell/invoked/mark_target/cast(list/targets, mob/living/user)
	if(select_mark(user))
		return TRUE
	to_chat(user, span_warning("No valid targets found."))
	revert_cast(user)
	return FALSE

/obj/effect/proc_holder/spell/invoked/mark_target/proc/select_mark(mob/living/user, excluded_identity)
	var/list/valid_targets = get_valid_targets(user, excluded_identity)
	if(!length(valid_targets))
		return FALSE

	var/mob/living/carbon/human/target = pick(valid_targets)
	remove_mark(user.mind)
	marked_target = target
	tracking_spell = new
	tracking_spell.marked_target = target
	tracking_spell.parent_spell = src
	tracking_spell.revival_mark = (target.stat == DEAD || is_player_deadite(target))
	if(tracking_spell.revival_mark)
		tracking_spell.revival_mind = target.mind
	user.mind.AddSpell(tracking_spell)

	if(tracking_spell.revival_mark)
		watch_revival_mark(target)
	else
		var/datum/component/dreamwalker_mark/mark_component = user.GetComponent(/datum/component/dreamwalker_mark)
		if(!mark_component)
			mark_component = user.AddComponent(/datum/component/dreamwalker_mark)
		living_mark_identity = mark_identity(target)
		living_mark_mind = target.mind
		if(istype(mark_component))
			living_mark_component = mark_component
			mark_component.set_marked_target(target)
		watch_living_mark(target)
	tracking_spell.offer_gaze_rejection(mark_player_key(target))
	to_chat(user, span_notice("You mark [html_encode(target.real_name)] for pursuit.[tracking_spell.recall_secret_link(user, target)]"))
	if(tracking_spell.revival_mark)
		if(target.stat == DEAD)
			to_chat(user, span_notice("My mark has fallen. I must cast Track Marked Target beside their body to bring them back to lyfe."))
		else
			to_chat(user, span_notice("My mark has risen as a deadite. I must cast Track Marked Target beside them while they are downed to draw out the rot."))
	return TRUE

/obj/effect/proc_holder/spell/invoked/mark_target/proc/watch_living_mark(mob/living/target)
	RegisterSignal(target, COMSIG_MIND_TRANSFER, PROC_REF(on_living_mark_transferred))
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_living_mark_died))
	RegisterSignal(target, COMSIG_QDELETING, PROC_REF(on_living_mark_deleted))
	RegisterSignal(target, COMSIG_HUMAN_BECAME_DEADITE, PROC_REF(on_living_mark_became_deadite))

/obj/effect/proc_holder/spell/invoked/mark_target/proc/unwatch_living_mark(mob/living/target)
	UnregisterSignal(target, list(COMSIG_MIND_TRANSFER, COMSIG_LIVING_DEATH, COMSIG_QDELETING, COMSIG_HUMAN_BECAME_DEADITE))

/obj/effect/proc_holder/spell/invoked/mark_target/proc/watch_revival_mark(mob/living/target)
	RegisterSignal(target, list(COMSIG_LIVING_BECAME_ALIVE, COMSIG_LIVING_DEATH, SIGNAL_REMOVETRAIT(TRAIT_DEADITE)), PROC_REF(on_revival_mark_changed))
	RegisterSignal(target, COMSIG_QDELETING, PROC_REF(on_revival_mark_deleted))

/obj/effect/proc_holder/spell/invoked/mark_target/proc/on_living_mark_became_deadite(mob/living/target)
	SIGNAL_HANDLER
	promote_deadite_mark(target)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/promote_deadite_mark(mob/living/target)
	if(QDELETED(target) || target != marked_target || QDELETED(tracking_spell) || tracking_spell.mark_lost || tracking_spell.revival_mark)
		return FALSE
	if(target.mind != living_mark_mind || !is_player_deadite(target))
		return FALSE
	unwatch_living_mark(target)
	tracking_spell.revival_mark = TRUE
	tracking_spell.revival_mind = living_mark_mind
	tracking_spell.body_revision++
	watch_revival_mark(target)
	if(!QDELETED(living_mark_component))
		living_mark_component.set_marked_target(null)
	living_mark_component = null
	living_mark_mind = null
	living_mark_identity = null
	to_chat(action?.owner, span_notice("My mark has risen as a deadite. I can still draw out the rot."))
	return TRUE

/obj/effect/proc_holder/spell/invoked/mark_target/proc/on_living_mark_transferred(mob/living/previous_body, mob/new_body)
	SIGNAL_HANDLER
	if(previous_body != marked_target || QDELETED(tracking_spell) || tracking_spell.mark_lost || new_body == previous_body)
		return
	if(!isliving(new_body) || QDELETED(new_body) || !living_mark_mind || new_body.mind != living_mark_mind)
		lose_mark(living_mark_identity)
		return
	var/mob/living/new_target = new_body
	if(new_target.stat == DEAD)
		lose_mark(living_mark_identity)
		return

	unwatch_living_mark(previous_body)
	marked_target = new_target
	tracking_spell.marked_target = new_target
	tracking_spell.body_revision++
	watch_living_mark(new_target)
	if(promote_deadite_mark(new_target))
		return
	if(!QDELETED(living_mark_component) && living_mark_component.marked_target == previous_body)
		living_mark_component.move_mark_to(new_target)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/on_living_mark_died(mob/living/target)
	SIGNAL_HANDLER
	if(QDELETED(tracking_spell) || tracking_spell.mark_lost)
		return
	// Temporary forms can return the mind to a living body after the death signal.
	addtimer(CALLBACK(src, PROC_REF(resolve_living_mark_death), tracking_spell, tracking_spell.body_revision), 0)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/resolve_living_mark_death(obj/effect/proc_holder/spell/invoked/track_mark/previous_spell, started_revision)
	if(QDELETED(previous_spell) || tracking_spell != previous_spell || previous_spell.body_revision != started_revision)
		return
	lose_mark(living_mark_identity)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/on_living_mark_deleted(mob/living/target)
	SIGNAL_HANDLER
	lose_mark(living_mark_identity)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/on_revival_mark_changed(mob/living/target)
	SIGNAL_HANDLER
	if(QDELETED(tracking_spell) || tracking_spell.mark_lost || tracking_spell.performing_revival)
		return
	// The alive signal fires before the deadite transformation applies its traits.
	addtimer(CALLBACK(src, PROC_REF(recheck_revival_mark), tracking_spell, target), 0)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/recheck_revival_mark(obj/effect/proc_holder/spell/invoked/track_mark/previous_spell, mob/living/target)
	if(QDELETED(previous_spell) || tracking_spell != previous_spell || marked_target != target || previous_spell.performing_revival || previous_spell.mark_lost)
		return
	if(previous_spell.can_track_revival_target(target))
		return
	if(!QDELETED(target) && target.stat != DEAD)
		queue_mark_reroll("My mark escaped Necra's grasp without my intervention. The dream seeks another.", mark_identity(target))
	else
		lose_mark()

/obj/effect/proc_holder/spell/invoked/mark_target/proc/on_revival_mark_deleted()
	SIGNAL_HANDLER
	lose_mark()

/obj/effect/proc_holder/spell/invoked/mark_target/proc/lose_mark(excluded_identity)
	var/mob/living/carbon/human/revival_body = marked_target
	if(!QDELETED(tracking_spell) && tracking_spell.revival_mark && !tracking_spell.mark_lost && istype(revival_body) && !QDELETED(revival_body) && !revival_body.buried)
		LAZYSET(failed_corpse_marks, marked_target, TRUE)
	queue_mark_reroll("My mark is grasped by Necra. The dream seeks another.", excluded_identity)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/queue_mark_reroll(message, excluded_identity)
	if(QDELETED(tracking_spell) || tracking_spell.mark_lost)
		return
	tracking_spell.mark_lost = TRUE
	addtimer(CALLBACK(src, PROC_REF(reroll_mark), tracking_spell, message, excluded_identity), 0)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/reroll_mark(obj/effect/proc_holder/spell/invoked/track_mark/previous_spell, message, excluded_identity)
	var/mob/living/user = action?.owner
	if(QDELETED(user) || !user.mind || QDELETED(previous_spell) || tracking_spell != previous_spell)
		return
	to_chat(user, span_notice(message))
	if(!select_mark(user, excluded_identity))
		remove_mark(user.mind)
		finish_recharge()
		to_chat(user, span_notice("No other mark is available. I can cast Mark Target again."))

/obj/effect/proc_holder/spell/invoked/mark_target/proc/mark_player_key(mob/living/target)
	return ckey(target.mind?.key) || target.ckey

/obj/effect/proc_holder/spell/invoked/mark_target/proc/mark_identity(mob/living/target)
	return mark_player_key(target) || target.mind

/obj/effect/proc_holder/spell/invoked/mark_target/proc/is_mark_excluded(mob/living/target, excluded_identity)
	if(excluded_identity && excluded_identity == mark_identity(target))
		return TRUE
	var/player_key = mark_player_key(target)
	if(!player_key)
		return FALSE
	var/immunity_until = GLOB.dream_mark_immunity[player_key]
	if(immunity_until > world.time)
		return TRUE
	if(immunity_until)
		GLOB.dream_mark_immunity -= player_key
	return FALSE

/obj/effect/proc_holder/spell/invoked/mark_target/proc/reject_gaze(obj/effect/proc_holder/spell/invoked/track_mark/mark, player_key, link_sequence)
	if(!player_key || QDELETED(mark) || tracking_spell != mark || mark.mark_lost || mark.performing_revival || QDELETED(marked_target))
		return FALSE
	if(mark.marked_player_key != player_key || link_sequence != "[mark.gaze_link_sequence]")
		return FALSE
	// Write immunity before rerolling, including when the rejected mark was a corpse.
	GLOB.dream_mark_immunity[player_key] = world.time + DREAM_MARK_IMMUNITY_DURATION
	if(!QDELETED(living_mark_component))
		living_mark_component.set_marked_target(null)
	queue_mark_reroll("My mark has turned away from the dream. My gaze seeks another.", player_key)
	return TRUE

/obj/effect/proc_holder/spell/invoked/mark_target/proc/is_on_main_map(turf/location)
	return location && SSmapping.main_map_region?.contains(location)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/get_valid_targets(mob/user, excluded_identity)
	var/list/returnable_bodies = list()
	var/list/spirit_keys = list()
	var/list/living_targets = list()
	var/list/revival_targets = list()
	for(var/mob/player as anything in GLOB.player_list)
		if(QDELETED(player))
			continue
		if(ishuman(player))
			if(player != user && player != marked_target && player.stat != DEAD && is_valid_target(player, excluded_identity = excluded_identity))
				living_targets += player
			continue
		if(!player.client)
			continue
		if(isobserver(player))
			var/mob/dead/observer/ghost = player
			if(ghost.can_reenter_corpse && ghost.mind?.current)
				returnable_bodies[ghost.mind.current] = ghost.mind
		else if(istype(player, /mob/living/carbon/spirit))
			if(player.ckey)
				spirit_keys[player.ckey] = TRUE
			var/mind_key = ckey(player.mind?.key)
			if(mind_key)
				spirit_keys[mind_key] = TRUE

	for(var/mob/living/carbon/human/corpse in GLOB.dead_mob_list)
		if(corpse != user && corpse != marked_target && is_valid_target(corpse, returnable_bodies, spirit_keys, excluded_identity))
			revival_targets += corpse
	// Logged-out characters are removed from player_list but their bodies can still be cured.
	for(var/mob/living/carbon/human/deadite as anything in GLOB.human_list)
		if(deadite == user || deadite == marked_target || !is_player_deadite(deadite))
			continue
		if(deadite.buried || failed_corpse_marks?[deadite] || !is_on_main_map(get_turf(deadite)) || is_mark_excluded(deadite, excluded_identity))
			continue
		revival_targets += deadite
	return length(revival_targets) ? revival_targets : living_targets

/obj/effect/proc_holder/spell/invoked/mark_target/proc/is_player_deadite(mob/living/carbon/human/target)
	if(!istype(target) || QDELETED(target) || target.stat == DEAD || target.contract_spawned || istype(target, /mob/living/carbon/human/species/npc/deadite))
		return FALSE
	return target.mind?.current == target && ckey(target.mind.key) && HAS_TRAIT(target, TRAIT_DEADITE) && target.is_risen_deadite()

/obj/effect/proc_holder/spell/invoked/mark_target/proc/is_valid_target(mob/living/carbon/human/target, list/returnable_bodies, list/spirit_keys, excluded_identity)
	if(QDELETED(target) || !target.mind || is_mark_excluded(target, excluded_identity) || !is_on_main_map(get_turf(target)))
		return FALSE
	if(target.stat != DEAD)
		var/datum/job/assigned_job = target.mind.assigned_role
		var/role_title = istype(assigned_job) ? assigned_job.title : assigned_job
		return (role_title in valid_target_roles) && has_target_player(target) && !HAS_TRAIT(target, TRAIT_DEADITE) && !target.is_risen_deadite()
	if(target.buried || failed_corpse_marks?[target] || target.mob_biotypes & MOB_UNDEAD || HAS_TRAIT(target, TRAIT_DNR) || HAS_TRAIT(target, TRAIT_NECRAS_VOW))
		return FALSE
	if(!target.get_bodypart(BODY_ZONE_HEAD) || !target.getorganslot(ORGAN_SLOT_BRAIN) || !target.getorganslot(ORGAN_SLOT_HEART) || target.has_foreign_brain())
		return FALSE
	return has_target_player(target, returnable_bodies, spirit_keys)

/obj/effect/proc_holder/spell/invoked/mark_target/proc/has_target_player(mob/living/carbon/human/target, list/returnable_bodies, list/spirit_keys)
	return target.client || (target.mind && returnable_bodies?[target] == target.mind) || spirit_keys?[ckey(target.key || target.mind?.key)]

/obj/effect/proc_holder/spell/invoked/mark_target/proc/remove_mark(datum/mind/caster)
	if(marked_target)
		UnregisterSignal(marked_target, list(COMSIG_LIVING_BECAME_ALIVE, COMSIG_LIVING_DEATH, COMSIG_MIND_TRANSFER, COMSIG_QDELETING, COMSIG_HUMAN_BECAME_DEADITE, SIGNAL_REMOVETRAIT(TRAIT_DEADITE)))
		marked_target = null
	if(!QDELETED(living_mark_component))
		living_mark_component.set_marked_target(null)
	living_mark_component = null
	living_mark_mind = null
	living_mark_identity = null
	if(!QDELETED(tracking_spell))
		caster?.spell_list -= tracking_spell
	QDEL_NULL(tracking_spell)

/obj/effect/proc_holder/spell/invoked/track_mark
	name = "Track Marked Target"
	desc = "Track your mark. Stand beside a corpse to revive them or beside a downed deadite to cure them. You can also extract Sylveric from a downed living mark."
	recharge_time = 2 SECONDS
	var/mob/living/marked_target = null
	var/obj/effect/proc_holder/spell/invoked/mark_target/parent_spell = null
	var/revival_mark = FALSE
	var/datum/mind/revival_mind
	var/marked_player_key
	var/gaze_link_sequence
	var/performing_revival = FALSE
	var/mark_lost = FALSE
	var/body_revision = 0
	var/recall_link_id
	releasedrain = 75
	chargedrain = 1
	chargetime = 0
	overlay_state = "dream_track"
	invocations = list("Dream... Find them.")
	invocation_type = "whisper"
	no_early_release = TRUE
	movement_interrupt = FALSE
	charging_slowdown = 1
	associated_skill = /datum/skill/magic/arcane

/obj/effect/proc_holder/spell/invoked/track_mark/Destroy()
	UnregisterSignal(SSdcs, COMSIG_GLOB_PLAYER_LOGIN)
	return ..()

/obj/effect/proc_holder/spell/invoked/track_mark/proc/offer_gaze_rejection(player_key)
	if(!player_key)
		return
	marked_player_key = player_key
	gaze_link_sequence = ++GLOB.dream_mark_link_sequence
	var/client/recipient = GLOB.directory[player_key]
	if(recipient)
		send_gaze_notice(recipient)
	else
		RegisterSignal(SSdcs, COMSIG_GLOB_PLAYER_LOGIN, PROC_REF(on_gaze_recipient_login))

/obj/effect/proc_holder/spell/invoked/track_mark/proc/on_gaze_recipient_login(datum/source, mob/player)
	SIGNAL_HANDLER
	var/client/recipient = player.client
	if(!recipient || recipient.ckey != marked_player_key)
		return
	UnregisterSignal(SSdcs, COMSIG_GLOB_PLAYER_LOGIN)
	if(!mark_lost && !QDELETED(parent_spell) && parent_spell.tracking_spell == src)
		send_gaze_notice(recipient)

/obj/effect/proc_holder/spell/invoked/track_mark/proc/send_gaze_notice(client/recipient)
	to_chat(recipient, "<span style='color: [COLOR_PALE_PURPLE_GRAY]'>A gaze from Abyssor's dream settles on me. A Dreamwalker has marked me.<br><a style='color: [COLOR_PALE_PURPLE_GRAY]' href='?src=[REF(src)];reject_dream_gaze=[gaze_link_sequence]'>Reject the Dreamer’s Gaze</a> to break the mark and prevent new marks for 20 minutes.</span>")

/obj/effect/proc_holder/spell/invoked/track_mark/Topic(href, href_list)
	var/link_sequence = href_list["reject_dream_gaze"]
	if(!link_sequence)
		return ..()
	var/client/requester = usr?.client
	if(!requester || QDELETED(parent_spell))
		return
	if(parent_spell.reject_gaze(src, requester.ckey, link_sequence))
		to_chat(requester, "<span style='color: [COLOR_PALE_PURPLE_GRAY]'>I shut the dreamer out. I cannot be marked for 20 minutes.</span>")

/// Remote recall is valid only while this spell belongs to the active Dreamwalker and tracks this body.
/obj/effect/proc_holder/spell/invoked/track_mark/proc/get_recall_secret(mob/living/viewer, mob/living/carbon/human/target)
	if(!istype(viewer) || QDELETED(viewer) || !viewer.client || viewer.stat == DEAD)
		return null
	if(!istype(target) || QDELETED(target) || viewer == target || mark_lost || marked_target != target)
		return null
	var/datum/mind/viewer_mind = viewer.mind
	if(!viewer_mind || viewer_mind.current != viewer || !(src in viewer_mind.spell_list))
		return null
	var/datum/antagonist/dreamwalker/dreamwalker = viewer_mind.has_antag_datum(/datum/antagonist/dreamwalker)
	if(!istype(dreamwalker) || dreamwalker.has_awakened)
		return null
	if(QDELETED(parent_spell) || parent_spell.tracking_spell != src || !parent_spell.is_on_main_map(get_turf(target)))
		return null
	if(revival_mark)
		if(!can_track_revival_target(target))
			return null
	else if(target.stat == DEAD || target.mind != parent_spell.living_mark_mind)
		return null

	var/secret = target.antagonist_secrets?["Dreamwalker"]
	return istext(secret) && length(secret) ? secret : null

/obj/effect/proc_holder/spell/invoked/track_mark/proc/recall_secret_link(mob/living/viewer, mob/living/carbon/human/target)
	if(!get_recall_secret(viewer, target))
		return ""
	if(!recall_link_id)
		recall_link_id = next_antagonist_recall_link_id()
	return " (<a href='?src=[REF(target)];task=recall_dreamwalker_secret;dream_mark=[REF(src)];recall_id=[recall_link_id]'>Recall Secrets</a>)"

/obj/effect/proc_holder/spell/invoked/track_mark/cast(list/targets, mob/user)
	if(mark_lost || performing_revival)
		return
	var/mob/living/mark = marked_target
	if(QDELETED(mark))
		if(revival_mark && parent_spell)
			parent_spell.lose_mark()
			return
		to_chat(user, span_warning("The mark has faded!"))
		user.mind.RemoveSpell(src)
		return
	if(revival_mark && !can_track_revival_target(mark))
		parent_spell?.lose_mark()
		return

	var/turf/user_turf = get_turf(user)
	var/turf/target_turf = get_turf(mark)
	if(!user_turf)
		return
	if(!target_turf)
		if(revival_mark)
			parent_spell?.lose_mark()
		return
	if(!QDELETED(parent_spell) && !parent_spell.is_on_main_map(target_turf))
		to_chat(user, span_notice("My mark has passed beyond my reach. I can cast Mark Target to seek another."))
		parent_spell.finish_recharge()
		return

	var/mark_name = html_encode(mark.real_name)
	var/destination = describe_cross_map_tracking(user_turf, target_turf)
	if(destination)
		to_chat(user, span_notice("[mark_name] is [destination]."))
		return

	if(user_turf.z != target_turf.z)
		to_chat(user, span_notice("[mark_name] is [describe_cross_level_tracking(user_turf, target_turf)]."))
	else
		// Same z-level
		var/distance = get_dist(user, mark)
		var/direction = get_dir(user, mark)

		if(distance == 0)
			to_chat(user, span_notice("[mark_name] is here!"))
		else
			var/direction_text = dir2text(direction)
			to_chat(user, span_notice("[mark_name] is [distance] tiles away to the [direction_text]."))

	if(!user.Adjacent(mark))
		return
	var/curing_deadite = revival_mark && mark.stat != DEAD
	if(revival_mark)
		if(curing_deadite)
			if(!mark.surrendering && (mark.mobility_flags & MOBILITY_STAND))
				to_chat(user, span_warning("My mark must be downed before I can draw out the rot."))
				return
			to_chat(user, span_notice("You reach into the dream to draw the rot from your mark."))
		else
			to_chat(user, span_notice("You reach into the dream to bring your mark back."))
	else
		if(mark.stat == DEAD)
			to_chat(user, span_warning("I can only pull metal from this mark while they live."))
			return
		if(mark.mobility_flags & MOBILITY_STAND)
			return
		to_chat(user, span_notice("The target is vulnerable. You begin to pull metal from their mind..."))

	var/started_revision = body_revision
	var/datum/mind/casting_mind = user.mind
	var/completed = do_after(user, 10 SECONDS, target = mark, extra_checks = CALLBACK(src, PROC_REF(can_continue_channel), user, mark, started_revision, casting_mind, curing_deadite))
	if(QDELETED(src) || QDELETED(user) || mark_lost)
		return
	if(revival_mark && !can_track_revival_target(mark))
		parent_spell?.lose_mark()
		return
	if(!completed || !can_continue_channel(user, mark, started_revision, casting_mind, curing_deadite))
		to_chat(user, span_warning("You were interrupted."))
		return
	if(revival_mark)
		performing_revival = TRUE
		var/succeeded
		if(curing_deadite)
			succeeded = remove_rot(target = mark, user = user, method = "dreamwalker", lethal = FALSE)
		else
			var/obj/effect/proc_holder/spell/invoked/resurrect/abyssor/rite = new
			succeeded = rite.perform_revival(list(mark), user)
			qdel(rite)
		performing_revival = FALSE
		if(!succeeded || QDELETED(mark) || mark.stat == DEAD || mark.mind != revival_mind || HAS_TRAIT(mark, TRAIT_DEADITE))
			parent_spell?.lose_mark()
			return
		if(curing_deadite)
			mark.remove_status_effect(/datum/status_effect/debuff/rotted_zombie)
			mark.apply_status_effect(/datum/status_effect/debuff/dreamfiend_curse)
			mark.visible_message(span_notice("The rot leaves [mark]'s body!"), span_green("I feel the rot leave my body!"))
		playsound(mark, 'sound/magic/whale.ogg', 50, TRUE)
	else
		if(mark.stat == DEAD)
			to_chat(user, span_warning("My mark died before I could pull the metal free."))
			return
		if(mark.mobility_flags & MOBILITY_STAND)
			to_chat(user, span_warning("My mark got back up before I could pull the metal free."))
			return
		mark.Stun(10)
		mark.apply_status_effect(/datum/status_effect/debuff/dreamfiend_curse)

	new /obj/item/ingot/sylveric(get_turf(user))
	to_chat(user, span_notice("You successfully manifest an ingot of strange metal using your target's psyche."))
	if(parent_spell)
		parent_spell.finish_recharge()
		parent_spell.remove_mark(user.mind)
	else
		user.mind.RemoveSpell(src)

/obj/effect/proc_holder/spell/invoked/track_mark/proc/is_risen_mark(mob/living/carbon/human/target)
	return parent_spell && parent_spell.is_player_deadite(target)

/obj/effect/proc_holder/spell/invoked/track_mark/proc/can_track_revival_target(mob/living/carbon/human/target)
	if(!istype(target) || QDELETED(target) || target.buried || !revival_mind || target.mind != revival_mind)
		return FALSE
	return target.stat == DEAD ? !(target.mob_biotypes & MOB_UNDEAD) : is_risen_mark(target)

/obj/effect/proc_holder/spell/invoked/track_mark/proc/can_continue_channel(mob/user, mob/living/target, started_revision, datum/mind/casting_mind, curing_deadite = FALSE)
	if(mark_lost || performing_revival || QDELETED(user) || user.mind != casting_mind || QDELETED(target) || marked_target != target || body_revision != started_revision || !user.Adjacent(target))
		return FALSE
	if(!revival_mark)
		return !HAS_TRAIT(target, TRAIT_DEADITE)
	if(!can_track_revival_target(target))
		return FALSE
	return curing_deadite ? (target.stat != DEAD && (target.surrendering || !(target.mobility_flags & MOBILITY_STAND))) : target.stat == DEAD

/obj/effect/proc_holder/spell/invoked/jaunt
	name = "Dream Jaunt"
	desc = "Teleports you to a random coastal area after a short channel, leaving a temporary portal behind. You may be followed. Taking damage prevents casting for 60 seconds."
	chargedrain = 0
	chargetime = 2 SECONDS
	recharge_time = 15 MINUTES
	invocation_type = "whisper"
	invocations = list("Whisper of the dream...")
	movement_interrupt = FALSE
	charging_slowdown = 1
	associated_skill = /datum/skill/magic/arcane
	overlay_state = "dream_jaunt"

	/// The spell keeps the lockout if the Dreamwalker's mind changes bodies.
	var/mob/jaunt_body
	var/list/jaunt_damage_snapshot
	var/jaunt_locked_until = 0

/obj/effect/proc_holder/spell/invoked/jaunt/Destroy()
	watch_jaunt_body(null)
	return ..()

/obj/effect/proc_holder/spell/invoked/jaunt/proc/watch_jaunt_body(mob/body)
	if(!QDELETED(jaunt_body))
		UnregisterSignal(jaunt_body, list(COMSIG_MIND_TRANSFER, COMSIG_LIVING_HEALTH_UPDATE))
	jaunt_body = body
	jaunt_damage_snapshot = null
	if(QDELETED(body))
		return
	RegisterSignal(body, COMSIG_MIND_TRANSFER, PROC_REF(on_jaunt_body_transfer))
	if(isliving(body))
		jaunt_damage_snapshot = get_jaunt_damage(body)
		RegisterSignal(body, COMSIG_LIVING_HEALTH_UPDATE, PROC_REF(on_jaunt_health_update))

/obj/effect/proc_holder/spell/invoked/jaunt/proc/on_jaunt_body_transfer(mob/old_body, mob/new_body)
	SIGNAL_HANDLER
	watch_jaunt_body(new_body)

/obj/effect/proc_holder/spell/invoked/jaunt/proc/get_jaunt_damage(mob/living/body)
	return list(body.getBruteLoss(), body.getFireLoss(), body.getToxLoss(), body.getOxyLoss(), body.getCloneLoss())

/obj/effect/proc_holder/spell/invoked/jaunt/proc/on_jaunt_health_update(mob/living/body)
	SIGNAL_HANDLER
	if(body != jaunt_body || !jaunt_damage_snapshot)
		return
	var/list/previous_damage = jaunt_damage_snapshot
	jaunt_damage_snapshot = get_jaunt_damage(body)
	for(var/index in 1 to length(jaunt_damage_snapshot))
		if(jaunt_damage_snapshot[index] > previous_damage[index])
			jaunt_locked_until = world.time + DREAM_JAUNT_DAMAGE_LOCKOUT
			break

/obj/effect/proc_holder/spell/invoked/jaunt/proc/jaunt_damage_blocked(mob/user, warn_user = FALSE)
	if(world.time >= jaunt_locked_until)
		return FALSE
	if(warn_user)
		var/seconds_left = CEILING((jaunt_locked_until - world.time) / (1 SECONDS), 1)
		to_chat(user, span_warning("The pain keeps me from slipping into the dream. I can try again in [seconds_left] seconds."))
	return TRUE

/obj/effect/proc_holder/spell/invoked/jaunt/Click()
	var/mob/living/user = usr
	if(istype(user) && active && jaunt_damage_blocked(user))
		deactivate(user)
		update_icon()
		return
	if(jaunt_damage_blocked(user, TRUE))
		return
	return ..()

/obj/effect/proc_holder/spell/invoked/jaunt/check_cast_requirements(skipcharge, mob/user, check_charge = TRUE)
	if(check_charge && jaunt_damage_blocked(user, TRUE))
		return FALSE
	return ..()

/obj/effect/proc_holder/spell/invoked/jaunt/InterceptClickOn(mob/living/caller, params, atom/target)
	var/list/modifiers = params2list(params)
	if(caller.ranged_ability == src && modifiers["middle"] && jaunt_damage_blocked(caller, TRUE))
		caller.stop_attack()
		return TRUE
	return ..()

/obj/effect/proc_holder/spell/invoked/jaunt/cast(list/targets, mob/user)
	if(jaunt_damage_blocked(user, TRUE))
		user.stop_attack()
		return FALSE
	var/turf/original_turf = get_turf(user)
	if(!original_turf)
		revert_cast(user)
		return

	// Find destination area
	var/static/list/possible_areas = list(
		/area/rogue/outdoors/beach,
		/area/rogue/outdoors/beach/north,
		/area/rogue/outdoors/beach/south,
		/area/rogue/outdoors/beach/harbor,
		/area/rogue/outdoors/bograt/sunken,
		/area/rogue/under/cavewet/river,
	)
	var/area/destination_area = GLOB.areas_by_type[pick(possible_areas)]
	if(!destination_area)
		revert_cast(user)
		return

	// Find safe turfs in destination area
	var/list/safe_turfs = list()
	for(var/turf/T in get_area_turfs(destination_area))
		if(istype(T, /turf/open/water/ocean/deep))
			continue
		if(T.density)
			continue
		var/valid = TRUE
		for(var/atom/movable/AM in T)
			if(AM.density && AM.anchored)
				valid = FALSE
				break
		if(valid)
			safe_turfs += T

	if(!safe_turfs.len)
		revert_cast(user)
		return

	var/turf/destination = pick(safe_turfs)
	
	// Create portal at origin
	var/obj/structure/portal_jaunt/portal = new(original_turf)
	portal.linked_turf = destination

	// Teleport user
	if(do_teleport(user, destination))
		// Create return portal at destination
		return TRUE

	qdel(portal)
	revert_cast(user)
	return FALSE

// Summon marked target spell
/obj/effect/proc_holder/spell/invoked/summon_marked
	name = "Summon Marked"
	desc = "Summons your marked target to your location, leaving a temporary portal behind. Requires the target to be marked for at least 10 minutes."
	chargedrain = 0
	chargetime = 1.5 SECONDS
	recharge_time = 30 SECONDS
	invocation_type = "whisper"
	invocations = list("I invoke the dream connection, come to me!")
	movement_interrupt = FALSE
	charging_slowdown = 1
	associated_skill = /datum/skill/magic/arcane
	overlay_state = "dream_summon"

/obj/effect/proc_holder/spell/invoked/summon_marked/cast(list/targets, mob/user)
	var/datum/component/dreamwalker_mark/mark_component = user.GetComponent(/datum/component/dreamwalker_mark)
	if(!mark_component || !mark_component.marked_target)
		to_chat(user, span_warning("You have no target marked for summoning!"))
		revert_cast()
		return

	// Check if we can summon (10 minutes have passed)
	if(!mark_component.can_summon())
		revert_cast()
		return

	var/mob/living/target = mark_component.marked_target

	if(!target.has_status_effect(/datum/status_effect/dream_mark))
		to_chat(user, span_warning("Your connection with [target] has faded!"))
		revert_cast()
		return

	if(target.stat == DEAD)
		to_chat(user, span_warning("[target] is dead and cannot be summoned!"))
		revert_cast()
		return

	to_chat(target, span_userdanger("YOU CAN FEEL THE DREAMWALKER BEGIN TO SUMMON YOU BY FORCE."))
	var/started_revision = mark_component.body_revision
	var/datum/mind/casting_mind = user.mind
	var/completed = do_after(user, 20 SECONDS, FALSE, user, extra_checks = CALLBACK(mark_component, TYPE_PROC_REF(/datum/component/dreamwalker_mark, can_continue_summon), target, started_revision))
	if(QDELETED(src) || QDELETED(user) || QDELETED(mark_component))
		return FALSE
	if(!completed || user.mind != casting_mind || !mark_component.can_continue_summon(target, started_revision))
		to_chat(user, span_warning("The summoning was interrupted."))
		// Counts as a finished spellcast to make it impossible to spam your target with messages...
		return TRUE

	var/turf/original_turf = get_turf(target)
	var/turf/destination = get_turf(user)

	if(!original_turf || !destination)
		revert_cast()
		return

	// Create portal at target's original location
	var/obj/structure/portal_jaunt/portal = new(original_turf)
	portal.linked_turf = destination

	// Teleport target
	if(do_teleport(target, destination))
		to_chat(user, span_warning("You summon [target] to your location!"))
		to_chat(target, span_userdanger("You're violently pulled through the dream realm to [user]'s location!"))
		// Reset mark after teleport.
		mark_component.set_marked_target(null, keep_summon_spell = TRUE)
		return TRUE

	qdel(portal)
	revert_cast()
	return FALSE


/obj/effect/proc_holder/spell/invoked/dream_bind
	name = "Dream Bind"
	desc = "Bind a dream item to your soul, allowing you to summon it at will. Cast on a dream item to bind it, or cast on anything else to summon your bound item."
	chargedrain = 0
	chargetime = 0.5 SECONDS
	recharge_time = 10 SECONDS
	invocation_type = "whisper"
	invocations = list("From dream to hand...")
	movement_interrupt = FALSE
	charging_slowdown = 0
	associated_skill = /datum/skill/magic/arcane
	var/obj/item/bound_item = null
	overlay_state = "dream_bind"

/obj/effect/proc_holder/spell/invoked/dream_bind/cast(list/targets, mob/user)
	var/atom/target = targets[1]

	// If targeting a dream item, bind it
	if(istype(target, /obj/item))
		var/obj/item/dream_item = target
		if(dream_item.item_flags & DREAM_ITEM)
			bound_item = dream_item
			to_chat(user, span_notice("You bind [bound_item] to your soul. You can now summon it at will."))
			return TRUE

	// If not targeting a dream item, try to summon the bound item
	if(!bound_item)
		to_chat(user, span_warning("You don't have any dream item bound!"))
		revert_cast()
		return

	if(bound_item.loc == user) // Already in inventory
		to_chat(user, span_notice("[bound_item] is already in your possession."))
		return

	// Check if the item still exists
	if(QDELETED(bound_item))
		to_chat(user, span_warning("Your bound item has been destroyed!"))
		bound_item = null
		revert_cast()
		return

	// Summon the item to the user's hand
	bound_item.forceMove(get_turf(user))
	user.put_in_hands(bound_item)
	to_chat(user, span_notice("You summon [bound_item] to your hand."))
	return TRUE

//Dream meditation
/obj/effect/proc_holder/spell/invoked/dream_trance
	name = "Dream Trance"
	desc = "Draw dream energy into your being to banish any fatigue."
	chargedrain = 0
	chargetime = 0
	recharge_time = 10 SECONDS
	invocation_type = "whisper"
	invocations = list("Humm...")
	movement_interrupt = TRUE
	charging_slowdown = 0
	associated_skill = /datum/skill/magic/arcane
	overlay_state = "dream_lotus"

/obj/effect/proc_holder/spell/invoked/dream_trance/cast(list/targets, mob/user)
	var/mob/living/carbon/human/H = user

	to_chat(user, span_info("I begin meditating."))
	while(TRUE)
		if(do_after(H, 15 SECONDS, FALSE, H))
			H.energy_add(0.2 * H.max_energy)
			H.apply_status_effect(/datum/status_effect/buff/healing, 5)
		else
			to_chat(user, span_info("I must remain still to focus energies and recover."))
			break

/obj/effect/proc_holder/spell/self/wake_from_dream
	name = "Wake from the Dream"
	desc = "Channel for 30 seconds to return to your old life. Moving or swapping hands interrupts the cast. You cannot take up the Dreamwalker mantle again this round."
	var/wake_interrupted = FALSE

/obj/effect/proc_holder/spell/self/wake_from_dream/proc/on_wake_hand_swap()
	SIGNAL_HANDLER
	wake_interrupted = TRUE

/obj/effect/proc_holder/spell/self/wake_from_dream/proc/can_continue_wake(mob/living/user, client/casting_client)
	return !wake_interrupted && user.client == casting_client

/obj/effect/proc_holder/spell/self/wake_from_dream/cast(list/targets, mob/living/user)
	var/datum/antagonist/dreamwalker/dreamwalker = user.mind?.has_antag_datum(/datum/antagonist/dreamwalker)
	if(!istype(dreamwalker) || !dreamwalker.forged_empowered_weapon || dreamwalker.has_awakened)
		revert_cast(user)
		return FALSE
	if(user != dreamwalker.dream_body || user.doing || !isturf(user.loc))
		to_chat(user, span_warning("I must be in my own body and finish what I am doing before I can wake."))
		revert_cast(user)
		return FALSE
	var/coefficient = user.do_after_coefficent()
	if(coefficient <= 0)
		revert_cast(user)
		return FALSE
	var/client/casting_client = user.client
	var/atom/start_location = user.loc
	wake_interrupted = FALSE
	// An active item check cannot distinguish two empty hands.
	RegisterSignal(user, COMSIG_CARBON_SWAPHANDS, PROC_REF(on_wake_hand_swap))
	to_chat(user, span_notice("I begin to wake from the dream. I must stay still and keep the same hand active."))
	// Keep the 30-second channel independent of timed-action speed modifiers.
	var/completed = do_after(user, (30 SECONDS) / coefficient, needhand = FALSE, extra_checks = CALLBACK(src, PROC_REF(can_continue_wake), user, casting_client))
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	UnregisterSignal(user, COMSIG_CARBON_SWAPHANDS)
	if(!completed || !can_continue_wake(user, casting_client) || user.loc != start_location || user.stat || user.IsStun() || user.IsParalyzed() || QDELETED(dreamwalker) || user.mind != dreamwalker.owner || dreamwalker.dream_body != user || dreamwalker.has_awakened)
		to_chat(user, span_warning("My attempt to wake is interrupted."))
		revert_cast(user)
		return FALSE

	// The spell removes itself after the cast finishes.
	addtimer(CALLBACK(dreamwalker, TYPE_PROC_REF(/datum/antagonist/dreamwalker, wake_from_dream), user), 0)
	return TRUE

#undef DREAM_MARK_IMMUNITY_DURATION
#undef DREAM_JAUNT_DAMAGE_LOCKOUT
