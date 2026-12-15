// Base class for various combat requests.
/datum/battle_request_helper
	// These variables are private. //
	var/client/challenger_client
	var/challenger_ckey
	var/mob/challenger
	var/client/target_client
	var/mob/living/target
	var/accepted = FALSE
	// End of private variables. //

	var/distance = 4
	var/type_a_or_an = "an"
	var/request_type = "Example Battle"
	var/request_question = "wants to showcase an example."
	var/rules = "These are some example rules. Tell the players what you expect from them during this fight."

// Constructor. Takes the challenger's client.
/datum/battle_request_helper/New(client/C)
	challenger_client = C

// Function called when battle commences. To be overwritten in subclasses.
/datum/battle_request_helper/proc/battle_started()
	return

// Function called when battle is declined. To be overwritten in subclasses.
/datum/battle_request_helper/proc/battle_declined()
	return

// Helper function.
// Gets a target for the battle request.
// Returns a var/mob/living or null.
/datum/battle_request_helper/proc/get_target()
	var/list/hearers = get_hearers_in_view(distance, challenger)
	var/list/recipient_choices = list()

	// L.client, so NPCs and disconnected bodies stay out of the picker.
	for(var/mob/living/L in hearers)
		if(L.client && L.stat < DEAD && L != challenger)
			if(!L.rogue_sneaking && L.name != "Unknown")
				recipient_choices += L

	var/recipient_choice = input(challenger_client, "Pick a target.", request_type) in recipient_choices
	if(!recipient_choice || QDELETED(challenger) || challenger_client.mob != challenger)
		return null
	return recipient_choice

// Helper function.
// Asks the target if they want to do this thing.
// Returns TRUE or FALSE, after up to ten seconds.
/datum/battle_request_helper/proc/ask_target()
	var/accepted_alert = tgui_alert(target, "[challenger.name] [request_question]", request_type, list("No", "Yes!"), 10 SECONDS)
	return (accepted_alert && accepted_alert == "Yes!")

// Helper function.
// Notifies the target and the challenger that the target has declined.
/datum/battle_request_helper/proc/notify_result()
	if(accepted)
		to_chat(target_client, span_notice("You have accepted [type_a_or_an] [lowertext(request_type)] from [challenger.name]!"))
		to_chat(challenger_client, span_notice("[target.name] has accepted your [lowertext(request_type)]!"))
		to_chat(target_client, span_notice(rules))
		to_chat(challenger_client, span_notice(rules))
	else
		to_chat(target_client, span_warning("You have declined [type_a_or_an] [lowertext(request_type)] from [challenger.name]."))
		to_chat(challenger_client, span_warning("[target.name] has declined your [lowertext(request_type)]."))


// Helper function.
// Enters battle if the target has accepted the request.
/datum/battle_request_helper/proc/enter_battle()
	if(accepted)
		battle_started()
	else
		battle_declined()

// Helper function.
// Tells the admins if the target accepted or declined the request.
// Takes a boolean to indicate of the request was accepted or not.
/datum/battle_request_helper/proc/tell_admins()
	var/accepted_text = "declined"
	if(accepted)
		accepted_text = "accepted"

	var/recipient_label = target.name
	if(target.ckey)
		recipient_label = "[target.name] ([target.ckey])"

	for(var/client/C in GLOB.admins)
		if(!(C.prefs.admin_chat_toggles & CHAT_ADMINLOOC) || !(C.prefs.chat_toggles & CHAT_OOC))
			continue
		to_chat(C, "<font color='#2F74A8'>[recipient_label] [accepted_text] [type_a_or_an] [lowertext(request_type)] from [challenger.name] ([challenger_ckey]).</font>")

// Performs a battle request.
// First prompts the challenger to pick a target.
// Then prompts the target for consent.
// Finally, notifies both parties of the outcome.
/datum/battle_request_helper/proc/do_battle_request()
	if(!challenger_client.mob)
		return

	challenger_ckey = challenger_client.ckey
	challenger = challenger_client.mob
	if(!challenger_client.holder && istype(challenger, /mob/dead/new_player))
		to_chat(challenger_client, span_danger("I cannot ask someone while in the lobby. Join the round first."))
		return
	if(istype(challenger, /mob/dead))
		to_chat(challenger_client, span_danger("I cannot ask someone while dead."))
		return

	target = get_target()
	if(!istype(target) || QDELETED(target) || target.stat == DEAD || !target.client)
		to_chat(challenger_client, span_boldwarning("The target is no longer available, try again."))
		return

	target_client = target?.client
	if(!target_client)
		return
	if(target.z != challenger.z || get_dist(get_turf(target), get_turf(challenger)) > distance)
		to_chat(challenger_client, span_boldwarning("The target moved out of view, try again."))
		return

	accepted = ask_target()
	notify_result()
	enter_battle()
	tell_admins()

// Emote fights: no mechanics, just emoted out actions.
/datum/battle_request_helper/emote_battle
	type_a_or_an = "an"
	request_type = "Emote Battle"
	request_question = "wants to fight using emotes. Do you agree?"
	rules = "You have entered an emote battle. All combat actions must be written out, via character emotes. Refrain from mechanically fighting the other player, unless to underpin a posted emote."

// Light-hearted fights: brawls, fist-fights, kicking and grappling without needing to worry about getting stabbed to death by someone taking things too seriously.
/datum/battle_request_helper/lighthearted_fight
	type_a_or_an = "a"
	request_type = "Lighthearted Fight"
	request_question = "wants to engage in light-hearted combat. Do you agree?"
	rules = "You have entered a light-hearted fight. Refrain from taking any actions that could seriously hurt your opponent. Wrestling, punching, kicking, shoving, all of these are fair game."

// Lewd fights: mechanically establish dominance to fuck your opponent into submission.
/datum/battle_request_helper/lewd_fight
	type_a_or_an = "a"
	request_type = "Lewd Fight"
	request_question = "wants to engage in lewd combat. Do you agree?"
	rules = "You have entered a lewd fight. Rather than trying to kill your foe, attempt to establish dominance over them so that you can engage in sexual acts. \
	Wrestling, shoving and kicking are all fair game. Try to give your opponent time to emote their sexual actions, if desired; or stick to purely mechanical acts."

// Emote battle verb.
/client/verb/emotebattle()
	set name = "Emote Battle"
	set desc = "Ask another player to engage in an emoted fight."
	set category = "OOC"
	do_emotebattle()

// Asks another player to do an emoted-out battle.
/client/proc/do_emotebattle()
	var/datum/battle_request_helper/emote_battle/helper = new(src)
	helper.do_battle_request()

// Light-hearted fight verb.
/client/verb/lightheartedfight()
	set name = "Light-Hearted Fight"
	set desc = "Ask another player to engage in less-than-serious combat."
	set category = "OOC"
	do_lightheartedfight()

// Asks another player to engage in a light-hearted fight.
/client/proc/do_lightheartedfight()
	var/datum/battle_request_helper/lighthearted_fight/helper = new(src)
	helper.do_battle_request()

// Lewd fight verb.
/client/verb/lewdfight()
	set name = "Lewd Fight"
	set desc = "Ask another player to engage in sexual combat."
	set category = "OOC"
	do_lewdfight()

// Asks another player to engage in a lewd fight.
/client/proc/do_lewdfight()
	var/datum/battle_request_helper/lewd_fight/helper = new(src)
	helper.do_battle_request()

/mob/living/verb/emote_combat()
	set name = "Combat"
	set category = "Emotes"
	emote("combat", intentional = TRUE, custom_me = TRUE)

/client/var/combat_emote_picker_open = FALSE

/datum/emote/living/combat_proposal
	key = "combat"
	use_notice_style = TRUE
	emote_type = EMOTE_VISIBLE
	message_param = "%t"
	use_params_for_runechat = TRUE
	visual_notification = 'sound/misc/looc_smol.ogg'
	snd_vol = 30

/datum/emote/living/combat_proposal/run_emote(mob/user, params, type_override, intentional = FALSE, targetted = FALSE, anthro_noise = FALSE, suppress_chat = FALSE, travel = null, erp = FALSE)
	var/client/requester = user.client
	if(!intentional || !requester || requester.combat_emote_picker_open || !can_run_emote(user, TRUE, intentional))
		return FALSE

	var/static/list/proposals = list(
		"Light-Hearted Fight" = "invites a friendly spar. Keep it light and avoid serious injury.",
		"Lewd Fight" = "proposes a lewd wrestling fight. Agree before joining and keep it nonlethal, focusing on wrestling down, pinning the opponent and following with emotes or panel actions.",
		"Emote Battle" = "proposes an emote battle. Write out the fight and use mechanics only to support an emote.",
	)
	var/datum/mind/original_mind = user.mind
	requester.combat_emote_picker_open = TRUE
	var/choice = tgui_input_list(user, "What kind of fight are you proposing?", "Combat", proposals)
	if(QDELETED(requester))
		return FALSE
	requester.combat_emote_picker_open = FALSE
	if(!choice || QDELETED(user) || user.client != requester || requester.mob != user || user.mind != original_mind || world.time < user.next_me_emote)
		return FALSE

	var/proposal = proposals[choice]
	if(!proposal)
		return FALSE
	return ..(user, proposal, type_override, intentional, FALSE, anthro_noise, suppress_chat, travel, erp)
