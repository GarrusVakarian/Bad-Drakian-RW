/*
The Rosewall. A bathhouse service board, spiritually kin to the mercenary statue
(talkstatue_mercenary.dm): bathhouse workers pin an advert for their services, and any
passerby may peruse the board, examine a worker's headshot, or send them an offer.

- Bathmasters, Bathhouse Attendants and Bathhouse agents use the Bathhouse tab; Slave characters use the Slaves tab.
- Eligible characters may edit/remove their own advert and status on either mapped board.
- Statuses: Available / Hired / Do not Disturb. A worker set to Do not Disturb cannot be sent offers (the button is hidden client-side and enforced server-side).
- Offers are delivered as a whisper to the worker with YAE/NAE response hrefs, handled in Topic() below (same pattern as the mercenary statue's direct responses).
- "Examine Headshot" opens the poster's /datum/examine_panel (the examine closer window), the same datum used by the examine chat link.
- Icon state rises with the number of pinned adverts: noticeboardbh0 -> noticeboardbh3.
*/

#define ROSEWALL_COMPANY_RADIUS 10
#define ROSEWALL_COMPANY_MINIMUM 3
#define ROSEWALL_COMPANY_FLOOR_WEIGHT 5
#define ROSEWALL_STATUS_AVAILABLE "Available"
#define ROSEWALL_STATUS_HIRED "Hired"
#define ROSEWALL_STATUS_DND "Do not Disturb"

GLOBAL_LIST_EMPTY(rosewall_detection_round_overrides)
GLOBAL_VAR_INIT(rosewall_company_consent_revision, 0)

/client
	var/rosewall_next_company_query = 0
	var/rosewall_company_reading_revision = -1
	var/turf/rosewall_company_origin
	var/list/rosewall_company_reading

/obj/structure/roguemachine/rosewall
	name = "The Rosewall"
	desc = "A rosewood board scented with bath-oils, hung with perfumed slips of parchment. Bathhouse workers and slaves pin their offerings here for any passerby to peruse."
	icon = 'icons/roguetown/structure/noticeboard32.dmi'
	icon_state = "noticeboardbh0"
	density = FALSE
	anchored = TRUE
	max_integrity = 0
	blade_dulling = DULLING_BASH
	layer = ABOVE_MOB_LAYER
	pixel_y = 32

	/// All adverts currently pinned to the Rosewall, keyed by the worker's real_name. Shared by every Rosewall board.
	var/static/list/rosewall_adverts = list()
	/// One-use spawn editing links, shared by every Rosewall board.
	var/static/list/pending_spawn_links = list()
	/// Pending YAE/NAE offer responses, keyed by response id.
	var/static/list/pending_offer_responses = list()
	/// Per sender/target cooldowns for sending offers.
	var/static/list/sender_cooldowns = list()
	var/static/response_id_counter = 0
	var/message_char_limit = 300
	var/response_timeout = 2 MINUTES
	var/offer_cooldown = 10 MINUTES

/obj/structure/roguemachine/rosewall/Initialize(mapload)
	. = ..()
	SSroguemachine.rosewalls += src
	update_icon()

/obj/structure/roguemachine/rosewall/Destroy()
	SSroguemachine.rosewalls -= src
	return ..()

/obj/structure/roguemachine/rosewall/update_icon()
	. = ..()
	switch(length(rosewall_adverts))
		if(0)
			icon_state = "noticeboardbh0"
		if(1 to 3)
			icon_state = "noticeboardbh1"
		if(4 to 6)
			icon_state = "noticeboardbh2"
		else
			icon_state = "noticeboardbh3"

/// Refreshes every mapped Rosewall so a new advert shows up on all of them.
/obj/structure/roguemachine/rosewall/proc/update_all_boards()
	for(var/obj/structure/roguemachine/rosewall/board in SSroguemachine.rosewalls)
		board.update_icon()

/obj/structure/roguemachine/rosewall/proc/can_advertise(mob/living/carbon/human/H)
	if(!istype(H) || QDELETED(H))
		return FALSE
	H = H.get_shapeshift_owner()
	return istype(H) && ((H.job in list("Slave", "Enslaved Adventurer")) || (H.job in GLOB.bathhouse_positions) || HAS_TRAIT(H, TRAIT_AGENT_BATHHOUSE))

/// Slave characters stay separate even if they are also bathhouse agents.
/obj/structure/roguemachine/rosewall/proc/get_roster(mob/living/carbon/human/H)
	if(!istype(H) || QDELETED(H))
		return "Bathhouse"
	H = H.get_shapeshift_owner()
	return H && (H.job in list("Slave", "Enslaved Adventurer")) ? "Slaves" : "Bathhouse"

/obj/structure/roguemachine/rosewall/proc/auto_register(mob/living/carbon/human/H)
	if(QDELETED(H) || !H.mind || !H.advjob || H.stat == DEAD || !can_advertise(H))
		return FALSE
	var/list/data = rosewall_adverts[H.real_name]
	if(data && data["mob"] == H)
		return FALSE // Preserve existing adverts and statuses when class equipment is reapplied.
	rosewall_adverts[H.real_name] = list("status" = ROSEWALL_STATUS_AVAILABLE, "mob" = H, "message" = "")
	update_all_boards()
	if(H.key)
		addtimer(CALLBACK(src, PROC_REF(send_spawn_ad_link), H, H.key), 5 SECONDS)
	return TRUE

/obj/structure/roguemachine/rosewall/proc/send_spawn_ad_link(mob/living/carbon/human/H, expected_key)
	if(QDELETED(H) || !can_advertise(H))
		return
	var/mob/living/carbon/human/actor = H.get_shapeshift_actor()
	if(!actor?.client || actor.stat == DEAD || actor.key != expected_key)
		return
	var/list/data = rosewall_adverts[H.real_name]
	if(!data || data["mob"] != H)
		return
	pending_spawn_links[actor.key] = H
	addtimer(CALLBACK(src, PROC_REF(expire_spawn_link), actor.key, H), 5 MINUTES)
	to_chat(actor, span_notice("I am listed on the [get_roster(H)] roster at the Rosewall. <a href='?src=[REF(src)];edit_spawn_ad=[REF(H)]'>Set my status and advertisement for this round</a> (one use, expires in 5 minutes). I can visit the Rosewall later to make further changes."))

/obj/structure/roguemachine/rosewall/proc/expire_spawn_link(key, mob/expected_user)
	if(pending_spawn_links[key] == expected_user)
		pending_spawn_links -= key

/obj/structure/roguemachine/rosewall/attack_hand(mob/living/carbon/human/user)
	. = ..()
	if(.)
		return
	if(!ishuman(user))
		return
	user.changeNext_move(CLICK_CD_INTENTCAP)
	playsound(loc, 'sound/misc/keyboard_enter.ogg', 100, FALSE, -1)
	ui_interact(user)

/obj/structure/roguemachine/rosewall/ui_state(mob/user)
	return GLOB.human_adjacent_state

/obj/structure/roguemachine/rosewall/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Rosewall", name)
		ui.open()

/// Prunes stale entries from the static lists: adverts whose worker is gone or
/// disconnected or no longer eligible, offer responses past their timeout (whose expiry timer may have
/// died with a destroyed board), and offer cooldowns that have already elapsed.
/// Returns TRUE if any adverts were pruned.
/obj/structure/roguemachine/rosewall/proc/prune_stale_adverts()
	for(var/response_id in pending_offer_responses)
		var/list/response_data = pending_offer_responses[response_id]
		if(!response_data["expires"] || world.time > response_data["expires"])
			pending_offer_responses -= response_id
	for(var/cooldown_key in sender_cooldowns)
		if(sender_cooldowns[cooldown_key] + offer_cooldown < world.time)
			sender_cooldowns -= cooldown_key
	var/list/stale_keys = list()
	for(var/advert_key in rosewall_adverts)
		var/list/advert_data = rosewall_adverts[advert_key]
		var/mob/living/carbon/human/worker = advert_data["mob"]
		if(!worker || QDELETED(worker) || !worker.get_shapeshift_actor()?.client || !can_advertise(worker))
			stale_keys += advert_key
	if(!length(stale_keys))
		return FALSE
	for(var/key in stale_keys)
		rosewall_adverts -= key
	return TRUE

/obj/structure/roguemachine/rosewall/ui_data(mob/user)
	var/list/data = list()
	if(prune_stale_adverts())
		update_all_boards()
	var/mob/living/carbon/human/H = user
	data["can_advertise"] = can_advertise(H)
	data["my_roster"] = can_advertise(H) ? get_roster(H) : "Bathhouse"
	var/mob/living/carbon/human/owner = istype(H) ? H.get_shapeshift_owner() : null
	data["my_key"] = owner ? owner.real_name : ""
	data["message_char_limit"] = message_char_limit
	data["status_options"] = list(ROSEWALL_STATUS_AVAILABLE, ROSEWALL_STATUS_HIRED, ROSEWALL_STATUS_DND)
	var/list/adverts = list()
	for(var/advert_key in rosewall_adverts)
		var/list/advert_data = rosewall_adverts[advert_key]
		var/mob/living/carbon/human/worker = advert_data["mob"]
		adverts += list(list(
			"key" = advert_key,
			"name" = worker.real_name,
			"roster" = get_roster(worker),
			"status" = advert_data["status"] || ROSEWALL_STATUS_AVAILABLE,
			// Rosewall renders this field as a text node.
			"message" = html_decode(advert_data["message"] || ""),
			"advjob" = worker.advjob || "",
		))
	data["adverts"] = adverts
	return data

/obj/structure/roguemachine/rosewall/proc/prompt_advert_message(mob/user, prompt, encoded_message)
	var/message = input(user, prompt, "Rosewall Advert", html_decode(encoded_message || "")) as text|null
	if(isnull(message))
		return null
	// Apply the limit before encoding so it cannot cut an entity in half.
	return html_encode(trim(copytext_char(message, 1, message_char_limit + 1)))

/// Personal ads use the same editors as the OOC and character-customization menus.
/obj/structure/roguemachine/rosewall/proc/handle_personal_ad(mob/living/carbon/human/H, action)
	if(!istype(H) || !H.client || !Adjacent(H))
		return FALSE
	switch(action)
		if("view_personal_ads")
			H.client.view_roleplay_ads()
		if("set_temporary_ad")
			H.client.roleplay_ad_set()
		if("set_renewing_ad")
			var/datum/preferences/P = H.client.prefs
			if(!P)
				return FALSE
			var/mob/living/carbon/human/owner = H.roleplay_board_owner()
			if(!owner || owner.roleplay_ad_owner != H.ckey || owner.roleplay_ad_slot != P.default_slot)
				to_chat(H, span_warning("Select this character's slot in Character Setup before changing its renewing ad."))
				return FALSE
			switch(owner.roleplay_ad_form)
				if(GALLERY_FORM_GNOLL)
					if(!P.gnoll_prefs)
						return FALSE
					P.gnoll_prefs.edit_roleplay_ad(H)
				if(GALLERY_FORM_DRAGON, GALLERY_FORM_FAMILIAR, GALLERY_FORM_WEREWOLF)
					var/datum/preferences/form_customization/form = P.get_gallery_customization(owner.roleplay_ad_form)
					form.edit_champion_profile(H, "roleplay_ad")
				else
					P.edit_roleplay_ad(H)
		else
			return FALSE
	return TRUE

/obj/structure/roguemachine/rosewall/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!ishuman(ui?.user))
		return
	var/mob/living/carbon/human/H = ui.user
	var/mob/living/carbon/human/owner = H.get_shapeshift_owner()
	if(!owner)
		return
	if(!Adjacent(H))
		to_chat(H, span_warning("I need to be closer to the board."))
		return
	if(action == "find_company")
		if(H.client)
			ui.send_update(list("company" = get_company_reading(H)))
		return FALSE
	if(action in list("view_personal_ads", "set_temporary_ad", "set_renewing_ad"))
		return handle_personal_ad(H, action)
	switch(action)
		if("set_status")
			if(!can_advertise(H))
				return
			var/new_status = params["status"]
			if(!(new_status in list(ROSEWALL_STATUS_AVAILABLE, ROSEWALL_STATUS_HIRED, ROSEWALL_STATUS_DND)))
				return
			var/list/advert_data = rosewall_adverts[owner.real_name]
			if(!advert_data)
				advert_data = list("status" = ROSEWALL_STATUS_AVAILABLE, "mob" = owner, "message" = "")
				rosewall_adverts[owner.real_name] = advert_data
			advert_data["status"] = new_status
			advert_data["mob"] = owner
			to_chat(H, span_notice("I set my Rosewall status to: <b>[new_status]</b>"))
			playsound(loc, 'sound/misc/beep.ogg', 100, FALSE, -1)
			log_admin_private("[key_name(H)] set Rosewall status to [new_status]")
			update_all_boards()
			return TRUE
		if("edit_advert")
			if(!can_advertise(H))
				return
			var/list/advert_data = rosewall_adverts[owner.real_name]
			if(!advert_data)
				advert_data = list("status" = ROSEWALL_STATUS_AVAILABLE, "mob" = owner, "message" = "")
				rosewall_adverts[owner.real_name] = advert_data
			var/client/editor = H.client
			var/new_msg = prompt_advert_message(H, "Compose my advert for the Rosewall (max [message_char_limit] characters):", advert_data["message"])
			if(new_msg == null)
				return
			if(QDELETED(src) || QDELETED(H) || QDELETED(owner) || !editor || H.client != editor || editor.mob != H || H.get_shapeshift_owner() != owner || !can_advertise(H) || rosewall_adverts[owner.real_name] != advert_data)
				if(prune_stale_adverts())
					update_all_boards()
				to_chat(H, span_warning("I no longer have permission to advertise here."))
				return
			if(!Adjacent(H))
				to_chat(H, span_warning("I moved too far from the board."))
				return
			advert_data["message"] = new_msg
			advert_data["mob"] = owner
			to_chat(H, span_notice("My advert has been pinned to the Rosewall."))
			playsound(loc, 'sound/misc/beep.ogg', 100, FALSE, -1)
			log_admin_private("[key_name(H)] set Rosewall advert: \"[new_msg]\"")
			update_all_boards()
			return TRUE
		if("remove_advert")
			if(!can_advertise(H))
				return
			if(!rosewall_adverts[owner.real_name])
				to_chat(H, span_warning("I have no advert pinned here."))
				return
			rosewall_adverts -= owner.real_name
			to_chat(H, span_notice("I take my advert down from the Rosewall."))
			playsound(loc, 'sound/misc/beep.ogg', 100, FALSE, -1)
			log_admin_private("[key_name(H)] removed their Rosewall advert")
			update_all_boards()
			return TRUE
		if("send_offer")
			var/target_key = params["key"]
			if(!target_key || target_key == owner.real_name)
				return
			send_offer(H, target_key)
			return TRUE
		if("examine_headshot")
			var/target_key = params["key"]
			if(!target_key)
				return
			examine_headshot(H, target_key)
			return TRUE

/// Opens the poster's examine closer window for the viewer.
/obj/structure/roguemachine/rosewall/proc/examine_headshot(mob/living/carbon/human/viewer, target_key)
	var/list/advert_data = rosewall_adverts[target_key]
	if(!advert_data)
		to_chat(viewer, span_warning("That advert is no longer pinned here."))
		return
	var/mob/living/carbon/human/worker = advert_data["mob"]
	if(!worker || QDELETED(worker))
		rosewall_adverts -= target_key
		update_all_boards()
		to_chat(viewer, span_warning("That advert is no longer pinned here."))
		return
	var/datum/examine_panel/mob_examine_panel = new(worker)
	mob_examine_panel.holder = worker
	mob_examine_panel.viewing = viewer
	mob_examine_panel.ui_interact(viewer)

/// Sends an offer message to the advert's worker, with YAE/NAE response links.
/obj/structure/roguemachine/rosewall/proc/send_offer(mob/living/carbon/human/sender, target_key)
	var/list/advert_data = rosewall_adverts[target_key]
	if(!advert_data)
		to_chat(sender, span_warning("That advert is no longer pinned here."))
		return
	var/mob/living/carbon/human/worker = advert_data["mob"]
	if(!worker || QDELETED(worker) || worker.stat == DEAD || !worker.get_shapeshift_actor()?.client || !can_advertise(worker))
		rosewall_adverts -= target_key
		update_all_boards()
		to_chat(sender, span_warning("My offer cannot be delivered for some reason."))
		return
	var/mob/living/carbon/human/sender_owner = sender.get_shapeshift_owner()
	if(!sender_owner || sender_owner == worker)
		return
	if(advert_data["status"] == ROSEWALL_STATUS_DND)
		to_chat(sender, span_warning("[worker.real_name] is not to be disturbed."))
		return
	var/cooldown_key = "rosewall_[sender_owner.real_name]_[worker.real_name]"
	if(sender_cooldowns[cooldown_key])
		var/time_left = sender_cooldowns[cooldown_key] + offer_cooldown - world.time
		if(time_left > 0)
			var/mins_left = max(1, round(time_left / 600))
			to_chat(sender, span_warning("I need to wait [mins_left] minute[mins_left == 1 ? "" : "s"] before sending [worker.real_name] another offer."))
			return
	if(!Adjacent(sender))
		to_chat(sender, span_warning("I need to stay close to the board."))
		return
	var/client/offer_client = sender.client
	var/message = stripped_input(sender, "What offer do I wish to send? (Max [message_char_limit] characters)", "Rosewall Offer", "", message_char_limit)
	if(!message)
		return
	if(QDELETED(src) || QDELETED(sender) || !offer_client || sender.client != offer_client || offer_client.mob != sender)
		return
	if(!Adjacent(sender))
		to_chat(sender, span_warning("I moved too far from the board."))
		return
	if(QDELETED(sender) || !sender.client || sender.get_shapeshift_owner() != sender_owner || QDELETED(worker) || !can_advertise(worker) || rosewall_adverts[target_key] != advert_data || advert_data["status"] == ROSEWALL_STATUS_DND)
		if(prune_stale_adverts())
			update_all_boards()
		to_chat(sender, span_warning("That advert is no longer pinned here."))
		return
	var/mob/living/carbon/human/recipient = worker.get_shapeshift_actor()
	if(!recipient?.client || recipient.stat == DEAD)
		return
	sender_cooldowns[cooldown_key] = world.time
	response_id_counter++
	var/response_id = "rosewall_[worker.real_name]_[world.time]_[response_id_counter]"
	if(!QDELETED(worker) && !QDELETED(sender))
		// Tracked by expiry time rather than an addtimer bound to this board, so the
		// entry cannot leak (holding refs to both mobs) if this board is destroyed.
		pending_offer_responses[response_id] = list("responder" = worker, "sender" = sender_owner, "expires" = world.time + response_timeout)
	to_chat(recipient, span_boldnotice("A perfumed slip finds its way to me from the Rosewall: <i>[message]</i> - [sender_owner.real_name]<br><a href='?src=[REF(src)];offer_response=yae;response_id=[response_id]'>\[YAE\]</a> | <a href='?src=[REF(src)];offer_response=nae;response_id=[response_id]'>\[NAE\]</a>"))
	to_chat(sender, span_notice("My offer has been sent to [worker.real_name]."))
	playsound(recipient.loc, 'sound/misc/notice (2).ogg', 100, FALSE, -1)
	sender.log_talk(message, LOG_SAY, tag="rosewall offer (to [key_name(worker)])")
	worker.log_talk(message, LOG_SAY, tag="rosewall offer (from [key_name(sender)])", log_globally=FALSE)

/obj/structure/roguemachine/rosewall/Topic(href, href_list)
	. = ..()
	if(href_list["edit_spawn_ad"])
		var/mob/living/carbon/human/H = locate(href_list["edit_spawn_ad"])
		var/mob/living/carbon/human/actor = usr
		if(!istype(H) || QDELETED(H) || !istype(actor) || actor.get_shapeshift_owner() != H || !actor.client)
			return
		if(pending_spawn_links[actor.key] != H)
			to_chat(actor, span_warning("That Rosewall link has expired."))
			return
		var/client/editor = actor.client
		var/list/data = rosewall_adverts[H.real_name]
		if(!data || data["mob"] != H || actor.stat == DEAD || !can_advertise(H))
			return
		pending_spawn_links -= actor.key
		var/list/status_options = list(ROSEWALL_STATUS_AVAILABLE, ROSEWALL_STATUS_HIRED, ROSEWALL_STATUS_DND)
		var/new_status = input(actor, "Choose my status for this round. Afterwards, I can edit my advertisement.", "Rosewall Status", data["status"]) as null|anything in status_options
		if(!(new_status in status_options) || QDELETED(src) || QDELETED(H) || QDELETED(actor) || !editor || actor.client != editor || editor.mob != actor || actor.get_shapeshift_owner() != H || actor.stat == DEAD)
			return
		if(!can_advertise(H) || rosewall_adverts[H.real_name] != data || data["mob"] != H)
			return
		data["status"] = new_status
		update_all_boards()
		to_chat(actor, span_notice("I set my Rosewall status to: <b>[new_status]</b>"))
		log_admin_private("[key_name(H)] set Rosewall status to [new_status]")
		var/new_msg = prompt_advert_message(actor, "Compose my advert for this round (max [message_char_limit] characters):", data["message"])
		if(new_msg == null || QDELETED(src) || QDELETED(H) || QDELETED(actor) || !editor || actor.client != editor || editor.mob != actor || actor.get_shapeshift_owner() != H || actor.stat == DEAD)
			return
		if(!can_advertise(H) || rosewall_adverts[H.real_name] != data || data["mob"] != H)
			return
		data["message"] = new_msg
		update_all_boards()
		to_chat(actor, span_notice("My Rosewall advertisement has been updated. I can visit the Rosewall to make further changes."))
		log_admin_private("[key_name(H)] set Rosewall advert: \"[new_msg]\"")
		return
	if(href_list["offer_response"])
		if(!ishuman(usr))
			return
		var/mob/living/carbon/human/responder = usr
		var/response_type = href_list["offer_response"]
		var/response_id = href_list["response_id"]

		if(!pending_offer_responses[response_id])
			to_chat(responder, span_warning("That response link has expired or already been used."))
			return

		var/list/response_data = pending_offer_responses[response_id]
		if(world.time > response_data["expires"])
			pending_offer_responses -= response_id
			to_chat(responder, span_warning("That response link has expired or already been used."))
			return
		var/mob/living/carbon/human/stored_responder = response_data["responder"]
		var/mob/living/carbon/human/sender = response_data["sender"]

		if(QDELETED(stored_responder) || responder.get_shapeshift_owner() != stored_responder)
			to_chat(responder, span_warning("That response link is not for me."))
			return

		if(!sender || QDELETED(sender))
			to_chat(responder, span_warning("The sender is no longer available."))
			pending_offer_responses -= response_id
			return

		var/mob/living/carbon/human/sender_actor = sender.get_shapeshift_actor()
		if(!sender_actor?.client)
			return
		pending_offer_responses -= response_id

		if(response_type == "yae")
			to_chat(sender_actor, span_notice("[stored_responder.real_name] responded in affirmation to my offer."))
			to_chat(responder, span_notice("I responded in affirmation to [sender.real_name]."))
		else
			to_chat(sender_actor, span_notice("[stored_responder.real_name] responded negatively to my offer."))
			to_chat(responder, span_notice("I responded negatively to [sender.real_name]."))

		playsound(sender_actor.loc, 'sound/misc/notice (2).ogg', 100, FALSE, -1)
		playsound(responder.loc, 'sound/misc/beep.ogg', 100, FALSE, -1)

		responder.log_talk("offer response: [response_type]", LOG_SAY, tag="rosewall offer response (to [key_name(sender)])")
		return

/client/proc/rosewall_detection_is_enabled()
	if(!prefs)
		return FALSE
	var/round_override = GLOB.rosewall_detection_round_overrides[ckey]
	return isnull(round_override) ? prefs.rosewall_detection : round_override

/client/proc/change_rosewall_detection()
	if(!prefs)
		return FALSE
	var/was_enabled = rosewall_detection_is_enabled()
	prefs.rosewall_detection = !prefs.rosewall_detection
	// An explicit account opt-out also ends a temporary opt-in.
	if(!prefs.rosewall_detection && GLOB.rosewall_detection_round_overrides[ckey])
		GLOB.rosewall_detection_round_overrides -= ckey
	var/is_enabled = rosewall_detection_is_enabled()
	if(is_enabled != was_enabled)
		if(is_enabled)
			GLOB.rosewall_company_consent_revision++
		else
			clear_rosewall_company_readings()
	prefs.save_preferences()
	if(prefs.rosewall_detection && !is_enabled)
		to_chat(src, "Rosewall detection is enabled in Content Toggles. Rosewall Privacy is still on for this round.")
	else
		to_chat(src, "Rosewall detection is now [prefs.rosewall_detection ? "enabled" : "disabled"].")
	return TRUE

/client/proc/toggle_rosewall_round_privacy()
	if(!prefs || !ckey)
		return FALSE
	var/is_enabled = !rosewall_detection_is_enabled()
	if(is_enabled == prefs.rosewall_detection)
		GLOB.rosewall_detection_round_overrides -= ckey
	else
		GLOB.rosewall_detection_round_overrides[ckey] = is_enabled
	if(is_enabled)
		GLOB.rosewall_company_consent_revision++
		to_chat(src, "Rosewall detection is now enabled for this round.")
	else
		clear_rosewall_company_readings()
		to_chat(src, "Rosewall detection is now disabled for this round.")
	return TRUE

/proc/clear_rosewall_company_readings()
	GLOB.rosewall_company_consent_revision++
	var/list/update = list("company" = list("unavailable" = "Reopen this tab for a fresh reading."))
	for(var/obj/structure/roguemachine/rosewall/board as anything in SSroguemachine.rosewalls)
		for(var/datum/tgui/ui as anything in board.open_uis)
			if(ui.user?.client?.rosewall_company_reading)
				ui.send_update(update, force = TRUE)

/obj/structure/roguemachine/rosewall/proc/get_company_reading(mob/living/viewer)
	var/client/reader = viewer.client
	var/turf/origin = get_turf(viewer)
	if(world.time < reader.rosewall_next_company_query)
		if(origin == reader.rosewall_company_origin && reader.rosewall_company_reading_revision == GLOB.rosewall_company_consent_revision && reader.rosewall_company_reading)
			return reader.rosewall_company_reading
		return list("unavailable" = "The Rosewall is still listening. Reopen this tab in a moment.")

	reader.rosewall_next_company_query = world.time + 2 SECONDS
	reader.rosewall_company_origin = origin
	reader.rosewall_company_reading_revision = GLOB.rosewall_company_consent_revision
	reader.rosewall_company_reading = find_company(viewer)
	return reader.rosewall_company_reading

/obj/structure/roguemachine/rosewall/proc/find_company(mob/living/viewer)
	var/turf/origin = get_turf(viewer)
	var/datum/loaded_map_region/main_map = SSmapping.main_map_region
	if(!origin || !main_map?.contains(origin))
		return list("unavailable" = "The Rosewall gives no bearing this far from the realm.")

	var/list/players_at = list()
	var/list/local_tiles = list()
	var/turf/nearest_person
	var/person_distance = INFINITY
	var/eligible_count = 0
	var/afk_timeout = CONFIG_GET(number/inactivity_period)
	for(var/mob/living/player as anything in GLOB.player_list)
		if(!isliving(player) || player.stat == DEAD || !player.alpha || player.invisibility > SEE_INVISIBLE_LIVING || !player.client?.rosewall_detection_is_enabled())
			continue
		var/turf/tile = get_turf(player)
		if(!tile || !main_map.contains(tile) || player.client.is_afk(afk_timeout))
			continue
		players_at[tile]++
		eligible_count++
		// Normal speech and the default view reach seven tiles. Treat immediately
		// adjacent floors as local too, since open floors can carry sight and sound.
		if(abs(tile.z - origin.z) <= 1 && max(abs(tile.x - origin.x), abs(tile.y - origin.y)) <= DEFAULT_MESSAGE_RANGE)
			local_tiles[tile] = TRUE
		else if(player != viewer)
			var/distance = company_distance(origin, tile)
			if(distance < person_distance)
				person_distance = distance
				nearest_person = tile

	var/list/results = list(
		"nearest_person" = nearest_person ? describe_company_location(origin, nearest_person) : "No one found beyond local range.",
		"nearest_gathering" = "No gathering found.",
		"largest_gathering" = "No gathering found.",
	)
	if(!nearest_person || eligible_count < ROSEWALL_COMPANY_MINIMUM)
		return results

	// Everyone in one bucket is within the gathering radius of each other.
	// Only occupied tiles in neighboring buckets need distance checks.
	var/bucket_size = ROSEWALL_COMPANY_RADIUS + 1
	var/list/buckets = list()
	var/list/bucket_sizes = list()
	var/list/local_buckets = list()
	var/list/bucket_by_tile = list()
	for(var/turf/tile as anything in players_at)
		var/bucket_x = FLOOR((tile.x - 1) / bucket_size, 1)
		var/bucket_y = FLOOR((tile.y - 1) / bucket_size, 1)
		var/key = "[tile.z]:[bucket_x]:[bucket_y]"
		bucket_by_tile[tile] = key
		var/list/bucket = buckets[key]
		if(!bucket)
			buckets[key] = bucket = list()
		bucket += tile
		bucket_sizes[key] += players_at[tile]
		if(local_tiles[tile])
			local_buckets[key] = TRUE

	var/turf/nearest_gathering
	var/turf/largest_gathering
	var/nearest_distance = INFINITY
	var/largest_distance = INFINITY
	var/largest_count = 0
	var/list/neighbor_tiles_by_bucket = list()
	for(var/key in buckets)
		var/list/centers = buckets[key]
		var/turf/first = centers[1]
		var/bucket_x = FLOOR((first.x - 1) / bucket_size, 1)
		var/bucket_y = FLOOR((first.y - 1) / bucket_size, 1)
		var/list/neighbor_tiles
		for(var/x_offset in -1 to 1)
			for(var/y_offset in -1 to 1)
				if(!x_offset && !y_offset)
					continue
				var/list/neighbor_bucket = buckets["[first.z]:[bucket_x + x_offset]:[bucket_y + y_offset]"]
				if(neighbor_bucket)
					if(!neighbor_tiles)
						neighbor_tiles = list()
					neighbor_tiles += neighbor_bucket
		if(neighbor_tiles)
			neighbor_tiles_by_bucket[key] = neighbor_tiles

	for(var/turf/center as anything in players_at)
		var/key = bucket_by_tile[center]
		if(local_buckets[key])
			continue
		var/count = bucket_sizes[key]
		var/list/neighbor_tiles = neighbor_tiles_by_bucket[key]
		for(var/turf/tile as anything in neighbor_tiles)
			if(get_dist(center, tile) <= ROSEWALL_COMPANY_RADIUS)
				if(local_tiles[tile])
					count = 0
					break
				count += players_at[tile]
		if(count < ROSEWALL_COMPANY_MINIMUM)
			continue
		var/distance = company_distance(origin, center)
		if(distance < nearest_distance)
			nearest_distance = distance
			nearest_gathering = center
		if(count > largest_count || (count == largest_count && distance < largest_distance))
			largest_count = count
			largest_distance = distance
			largest_gathering = center

	if(nearest_gathering)
		results["nearest_gathering"] = describe_company_location(origin, nearest_gathering)
		results["largest_gathering"] = largest_gathering == nearest_gathering ? "Same as the nearest gathering." : describe_company_location(origin, largest_gathering)
	return results

/obj/structure/roguemachine/rosewall/proc/company_distance(turf/origin, turf/target)
	return max(abs(target.x - origin.x), abs(target.y - origin.y)) + abs(target.z - origin.z) * ROSEWALL_COMPANY_FLOOR_WEIGHT

/obj/structure/roguemachine/rosewall/proc/describe_company_location(turf/origin, turf/target)
	if(origin.z != target.z)
		return "[capitalize(describe_cross_level_tracking(origin, target, "pace"))]."
	var/distance = get_dist(origin, target)
	return "[distance] pace\s to the [dir2text(get_dir(origin, target))], on this level."

#undef ROSEWALL_COMPANY_RADIUS
#undef ROSEWALL_COMPANY_MINIMUM
#undef ROSEWALL_COMPANY_FLOOR_WEIGHT
#undef ROSEWALL_STATUS_AVAILABLE
#undef ROSEWALL_STATUS_HIRED
#undef ROSEWALL_STATUS_DND
