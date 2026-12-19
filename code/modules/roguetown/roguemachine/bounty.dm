/// Paid crime records are never part of the payable head_bounties list.
GLOBAL_LIST_EMPTY(castifico_penance_records)
/// Characters who successfully finished a Castifico sentence this round.
GLOBAL_LIST_EMPTY(castifico_completed_penance)

/datum/castifico_penance_record
	var/subject_name
	var/list/claimed_bounties = list()
	var/list/public_wanted_crimes
	var/list/hidden_wanted_crimes
	var/paid_amount = 0
	var/remaining_duration = 0
	var/escaped = FALSE
	var/heretic_recognition = BOUNTY_RECOGNITION_NONE
	var/outlaw_recognition = BOUNTY_RECOGNITION_NONE
	var/clears_outlaw_decree = FALSE
	var/obj/item/clothing/neck/roguetown/collar/prisoner/active_collar

/datum/castifico_penance_record/Destroy()
	if(subject_name && GLOB.castifico_penance_records[subject_name] == src)
		GLOB.castifico_penance_records -= subject_name
	claimed_bounties = null
	public_wanted_crimes = null
	hidden_wanted_crimes = null
	active_collar = null
	return ..()

/// Retain the public identification of the claimed crimes while their sentence is pending.
/datum/castifico_penance_record/proc/archive_bounties(list/bounties)
	for(var/datum/bounty/claimed_bounty as anything in bounties)
		claimed_bounties += claimed_bounty
		if(claimed_bounty.target)
			LAZYINITLIST(public_wanted_crimes)
			if(claimed_bounty.reason)
				public_wanted_crimes |= claimed_bounty.reason
		else if(claimed_bounty.target_hidden)
			LAZYINITLIST(hidden_wanted_crimes)
			if(claimed_bounty.reason)
				hidden_wanted_crimes |= claimed_bounty.reason
		if(claimed_bounty.church_issued)
			heretic_recognition = max(heretic_recognition, claimed_bounty.recognition)
		else
			outlaw_recognition = max(outlaw_recognition, claimed_bounty.recognition)

/proc/is_church_bounty_issuer(issuer)
	return issuer == "The Grenzelhoftian Holy See" || issuer == "The Otavan Orthodoxy"

/proc/get_incomplete_penance_listings()
	var/list/entries = list()
	for(var/subject_name in GLOB.castifico_penance_records)
		var/datum/castifico_penance_record/record = GLOB.castifico_penance_records[subject_name]
		if(!istype(record) || QDELETED(record))
			continue
		var/status = "PENANCE INCOMPLETE"
		if(!QDELETED(record.active_collar))
			status = "PENANCE ONGOING"
		else if(record.escaped && record.heretic_recognition)
			status = "ESCAPED HERETIC &mdash; PENANCE INCOMPLETE"
		for(var/datum/bounty/claimed_bounty as anything in record.claimed_bounties)
			entries += "<b>REWARD CLAIMED &mdash; [status]</b><br>[claimed_bounty.banner]<br>"
	return jointext(entries, "")

/mob/living/proc/get_castifico_penance_record()
	if(!real_name)
		return
	var/datum/castifico_penance_record/record = GLOB.castifico_penance_records[real_name]
	if(istype(record) && !QDELETED(record))
		return record

/mob/living/proc/has_current_bounty()
	if(!real_name)
		return FALSE
	for(var/datum/bounty/bounty as anything in GLOB.head_bounties)
		if(!QDELETED(bounty) && bounty.matches_subject(real_name))
			return TRUE
	return FALSE

/obj/structure/roguemachine/bounty
	name = "EXCIDIUM"
	desc = "Created by a fanatical sect of devout followers of Ravox, this machine sets bounties."
	icon = 'icons/roguetown/topadd/statue1.dmi'
	icon_state = "baldguy"
	density = FALSE
	blade_dulling = DULLING_BASH
	anchored = TRUE
	max_integrity = 999999
	var/budget
	
/datum/bounty
	var/target
	var/target_hidden
	var/target_race
	var/gender
	var/target_body_type
	var/target_body
	var/target_body_prefix
	var/target_height
	var/target_voice
	var/target_voice_prefix
	var/target_hidden_voice
	var/target_hidden_voice_prefix
	var/amount
	var/reason
	var/employer

	/// Whats displayed when consulting the bounties
	var/banner
	///Is this a bandit bounty?
	var/bandit
	/// How much of the target description appears on the notice.
	var/description_level = BOUNTY_DESCRIPTION_FULL
	/// Whether an active bounty identifies its target on examine.
	var/recognition = BOUNTY_RECOGNITION_NONE
	var/church_issued = FALSE

/datum/bounty/proc/matches_subject(subject_name)
	return subject_name && (target == subject_name || target_hidden == subject_name)

/datum/bounty/proc/rename_subject(old_name, new_name)
	if(target == old_name)
		target = new_name
		banner = null
		compose_bounty(src)
	if(target_hidden == old_name)
		target_hidden = new_name

/obj/structure/roguemachine/bounty/attack_hand(mob/user)

	if(!ishuman(user)) return

	// We need to check the user's bank account later
	var/mob/living/carbon/human/H = user

	// Main Menu
	var/list/choices = list("Consult Bounties", "Consult Unpaid Taxes", "Set Bounty", "Print List of Bounties", "Remove Bounty", "Collect Change")
	var/selection = input(user, "The Excidium listens", src) as null|anything in choices

	if(!Adjacent(user, src)) // User can move while selecting, sanity check
		return

	switch(selection)

		if("Consult Bounties")
			consult_bounties(H)

		if("Consult Unpaid Taxes")
			consult_unpaid_taxes(H)

		if("Set Bounty")
			set_bounty(H)

		if("Print List of Bounties")
			print_bounty_scroll(H)

		if("Remove Bounty")
			remove_bounty(H)

/obj/structure/roguemachine/bounty/attackby(obj/item/P, mob/user, params)

	if(!(ishuman(user))) return


///Shows all active bounties to the user.
/obj/structure/roguemachine/bounty/proc/consult_bounties(mob/living/carbon/human/user)
	var/bounty_found = FALSE
	var/consult_menu
	consult_menu += "<center>BOUNTIES<BR>"
	consult_menu += "--------------<BR>"
	for(var/datum/bounty/saved_bounty in GLOB.head_bounties)
		consult_menu += saved_bounty.banner
		bounty_found = TRUE
	var/incomplete_penance = get_incomplete_penance_listings()
	if(length(incomplete_penance))
		consult_menu += incomplete_penance
		bounty_found = TRUE

	if(bounty_found)
		var/datum/browser/popup = new(user, "BOUNTIES", "", 500, 300, src)
		popup.set_content(consult_menu)
		popup.open()
		UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
		RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(user_moved), override = TRUE)
	else
		say("No bounties are currently active.")

/// Shows current poll-tax debts in the same consultation window as bounties.
/obj/structure/roguemachine/bounty/proc/consult_unpaid_taxes(mob/living/carbon/human/user)
	if(!user || !user.client || !Adjacent(user, src) || !SStreasury)
		return

	var/debt_found = FALSE
	var/consult_menu = "<center>UNPAID TAXES<BR>--------------<BR>"
	for(var/mob/living/owner in SStreasury.poll_tax_owed)
		if(QDELETED(owner))
			continue
		var/owed = SStreasury.poll_tax_owed[owner]
		if(owed <= 0)
			continue
		consult_menu += "[html_encode(owner.real_name)]: [owed] mammons<BR>"
		debt_found = TRUE

	if(debt_found)
		var/datum/browser/popup = new(user, "BOUNTIES", "", 500, 300, src)
		popup.set_content(consult_menu)
		popup.open()
		UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
		RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(user_moved), override = TRUE)
	else
		say("No unpaid taxes are currently recorded.")

/// Closes the consultation window when its reader leaves the machine.
/obj/structure/roguemachine/bounty/proc/user_moved(mob/former_user)
	SIGNAL_HANDLER

	if(!istype(former_user))
		return

	if(Adjacent(former_user, src))
		return

	UnregisterSignal(former_user, COMSIG_MOVABLE_MOVED)
	former_user << browse(null, "window=BOUNTIES")

/obj/structure/roguemachine/bounty/proc/remove_bounty(mob/living/carbon/human/user)
	var/list/bounty_list = list()

	for(var/datum/bounty/removable_bounties in GLOB.head_bounties)
		if(removable_bounties.employer == user.real_name)
			bounty_list += removable_bounties.target

	if(!bounty_list.len)
		say("You have no active bounty listings to remove.")
		return

	var/target_name = input(user, "Whose name shall be struck from the wanted list?", src) as null|anything in bounty_list
	if(!target_name)
		return

	say("Removing [target_name] from bounty list...")

	for(var/datum/bounty/removing_bounty in GLOB.head_bounties)
		if(removing_bounty.target == target_name && user.real_name == removing_bounty.employer)
			GLOB.head_bounties -= removing_bounty
			scom_announce("The bounty posting on [target_name] has been removed.")
			message_admins("[ADMIN_LOOKUPFLW(user)] has removed the bounty on [ADMIN_LOOKUPFLW(target_name)]")
			return
	say("Error. Bounty no longer active.")

///Sets a bounty on a target player through user input.
///@param user: The player setting the bounty.
/obj/structure/roguemachine/bounty/proc/set_bounty(mob/living/carbon/human/user)
	var/list/eligible_players = list()

	if(user.mind.known_people.len)
		for(var/mob/living/carbon/human/H in GLOB.human_list)
			if(H.real_name in user.mind.known_people)
				eligible_players[H.real_name] = H
	else
		to_chat(user, span_warning("I don't know anyone."))
		return

	var/choice = input(user, "Whose name shall be etched on the wanted list?", src) as null|anything in eligible_players
	if(isnull(choice))
		say("No target selected.")
		return

	var/mob/living/carbon/human/target = eligible_players[choice]

	var/amount = input(user, "How many mammons shall be stained red for their demise?", src) as null|num
	if(isnull(amount))
		say("Invalid amount.")
		return
	if(amount < 100)
		say("Insufficient amount. Bounty must be at least 100 mammon.")
		return
	if(amount > 500)
		say("Insufficient amount. Bounties cannot be more than 500 mammon.")
		return

	// Has user a bank account?
	if(!SStreasury.has_account(user))
		say("You have no bank account.")
		return

	// Has user enough money?
	if(SStreasury.get_balance(user) < amount)
		say("Insufficient balance funds.")
		return

	var/reason = input(user, "For what sins do you summon the hounds of hell?", src) as null|text
	if(isnull(reason) || reason == "")
		say("No reason given.")
		return

	var/confirm = input(user, "Do you dare unleash this darkness upon the world? Your name will be known.", src) as null|anything in list("Yes", "No")
	if(isnull(confirm) || confirm == "No") return

	var/datum/fund/user_account = SStreasury.get_account(user)
	amount = round(amount)
	SStreasury.burn(user_account, amount, "bounty placement - [target.real_name]")

	var/race = target.dna.species
	var/gender = target.gender
	var/list/d_list = target.get_mob_descriptors()
	var/descriptor_height = build_coalesce_description_nofluff(d_list, target, list(MOB_DESCRIPTOR_SLOT_HEIGHT), "%DESC1%")
	var/descriptor_body = build_coalesce_description_nofluff(d_list, target, list(MOB_DESCRIPTOR_SLOT_BODY), "%DESC1%")
	var/descriptor_voice = build_coalesce_description_nofluff(d_list, target, list(MOB_DESCRIPTOR_SLOT_VOICE), "%DESC1%")

	// Finally create bounty
	add_bounty(target.real_name, race, gender, descriptor_height, descriptor_body, descriptor_voice, amount, FALSE, reason, user.real_name, portrait_target = target)

	//Announce it locally and on scomm
	playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
	var/bounty_announcement = "The Excidium hungers for [target]."
	say(bounty_announcement)
	scom_announce(bounty_announcement)

	message_admins("[ADMIN_LOOKUPFLW(user)] has set a bounty on [ADMIN_LOOKUPFLW(target)] with the reason of: '[reason]'")

/// Character bounty presets store issuer keys so the Justiciary follows the current map.
/proc/character_bounty_issuer(issuer)
	switch(issuer)
		if("justiciary")
			var/realm = SSmapping?.map_adjustment?.realm_name
			return realm ? "The Justiciary of [realm]" : "The local Justiciary"
		if("holy_see")
			return "The Grenzelhoftian Holy See"
		if("orthodoxy")
			return "The Otavan Orthodoxy"

/proc/character_bounty_issuer_keys(profile)
	if(profile == "Wanted vagabond")
		return list("justiciary")
	if(profile == "Bandit")
		return list("justiciary", "holy_see")
	return list("justiciary", "holy_see", "orthodoxy")

/proc/choose_character_bounty_issuer(mob/user, profile)
	var/list/choices = list()
	for(var/issuer in character_bounty_issuer_keys(profile))
		choices[character_bounty_issuer(issuer)] = issuer
	var/prompt = "Who placed a bounty on you?\n\nThe Justiciary marks recognized characters OUTLAW! Church bounties mark them HERETIC!"
	var/choice = input(user, prompt, "Bounty Poster") as null|anything in choices
	return choices[choice]

/proc/character_bounty_tiers(profile)
	switch(profile)
		if("Wretch")
			return list("Misdeed", "Harm towards lyfe", "Horrific atrocities")
		if("Bandit")
			return list("Small Game", "Highwayman", "Realm Boogeyman")
		if("Wanted vagabond", "Lawless")
			return list("Meager", "Moderate", "Massive")
	return list()

/proc/character_bounty_reward_range(profile, tier)
	var/list/tiers = character_bounty_tiers(profile)
	var/index = tiers.Find(tier)
	if(!index)
		return null
	var/static/list/large_rewards = list(list(100, 200), list(200, 300), list(300, 400))
	var/static/list/wanted_rewards = list(list(51, 100), list(101, 150), list(150, 200))
	var/static/list/lawless_rewards = list(list(50, 100), list(100, 150), list(150, 200))
	switch(profile)
		if("Wanted vagabond")
			return wanted_rewards[index]
		if("Lawless")
			return lawless_rewards[index]
	return large_rewards[index]

/proc/roll_character_bounty_reward(profile, tier)
	var/list/reward = character_bounty_reward_range(profile, tier)
	return reward ? rand(reward[1], reward[2]) : null

/// Show the same tier details in character setup, at spawn and in the classic input fallback.
/proc/choose_character_bounty_tier(mob/user, profile)
	if(!user.client)
		return
	var/list/tiers = character_bounty_tiers(profile)
	var/prompt
	var/title = "Bounty Amount"
	var/list/descriptions
	switch(profile)
		if("Wanted vagabond")
			prompt = "How ample is your bounty?"
			title = "Blooded Gold"
			descriptions = list(
				"Bounty lists your name and build. No face recognition.",
				"Bounty lists your name and build. Recognized only with face exposed.",
				"Bounty lists a full description, including voice. Recognized only with face exposed.",
			)
		if("Lawless")
			prompt = "How ample is your bounty?"
			var/description = "Your visibility choice controls the description and whether you are recognized. Masks hide any examine alert."
			descriptions = list(description, description, description)
		else
			prompt = profile == "Wretch" ? "How severe are your crimes?" : "How notorious are you?"
			var/minor_recognition = profile == "Wretch" ? "Recognized only if body features are listed." : "Recognized only with face exposed."
			descriptions = list(
				"Bounty lists your name and build. You can opt to also list body features. [minor_recognition]",
				"Bounty lists a full description, including voice. Recognized only with face exposed.",
				"Bounty lists a full description, including voice. Choose whether you are recognized while masked.",
			)

	var/list/details = list()
	var/classic_input = !user.client.prefs.tgui_pref
	for(var/i in 1 to length(tiers))
		var/tier = tiers[i]
		var/list/reward = character_bounty_reward_range(profile, tier)
		var/reward_text = "[reward[1]]–[reward[2]] mammons"
		if(classic_input)
			prompt += "\n\n[tier] ([reward_text])\n[descriptions[i]]"
		else
			details[tier] = list("description" = descriptions[i], "cost" = reward_text)
	return tgui_input_list(user, prompt, title, tiers, option_details = details, window_width = 620, window_height = 378)

/// Return the chosen recognition level, or null if the picker is closed.
/proc/choose_bounty_recognition(mob/user)
	if(QDELETED(user) || !user.client)
		return null
	var/list/choices = list("Only with my face exposed" = BOUNTY_RECOGNITION_FACE, "Even while masked" = BOUNTY_RECOGNITION_ALWAYS)
	var/choice = input(user, "When should people recognize you from this bounty?", "Bounty Recognition") as null|anything in choices
	return choices[choice]

/// Ask whether the law has more than a name and overall build for a minor bounty.
/proc/choose_bounty_description(mob/user, profile)
	var/list/choices = list("They know only my name and overall build" = "build", "They know my body features and voice" = "full")
	var/prompt = "What does the law know about your appearance and voice?"
	if(profile == "Wretch")
		prompt += "\n\nListing body features and voice also lets people recognize your exposed face."
	else
		prompt += "\n\nAn exposed face is recognizable with either listing."
	var/choice = input(user, prompt, "Bounty Description") as null|anything in choices
	return choices[choice]

/proc/choose_lawless_bounty_visibility(mob/user)
	var/list/choices = list("They know my face" = "face", "They know only my features" = "full", "They know only my name and overall build" = "build")
	var/prompt = "Is your face known to the authorities?\n\nThey know my face: Full description, including voice. Recognized only with face exposed.\nThey know only my features: Full description, including voice. No face recognition.\nThey know only my name and overall build: No face recognition."
	var/choice = input(user, prompt, "Visibility Status") as null|anything in choices
	return choices[choice]

/proc/is_highest_character_bounty_tier(tier)
	return tier == "Horrific atrocities" || tier == "Realm Boogeyman"

/// Spawn defaults are resolved here so closing a lobby preset picker can still cancel the edit.
/proc/choose_spawn_bounty_issuer(mob/user, profile, list/preset)
	var/issuer = preset ? preset["issuer"] : (user.client ? choose_character_bounty_issuer(user, profile) : null)
	return (issuer in character_bounty_issuer_keys(profile)) ? issuer : "justiciary"

/proc/choose_spawn_bounty_tier(mob/user, profile, list/preset)
	var/tier = preset ? preset["tier"] : (user.client ? choose_character_bounty_tier(user, profile) : null)
	var/list/tiers = character_bounty_tiers(profile)
	if(tier in tiers)
		return tier
	return length(tiers) ? tiers[ceil(length(tiers) / 2)] : null

/proc/choose_spawn_bounty_crime(mob/user, list/preset, default_crime = "crimes against the Crown")
	var/crime = preset?["crime"]
	if(!preset && user.client)
		crime = input(user, "What is your crime?", "Crime") as text|null
	return crime ? crime : default_crime

/proc/prompt_bounty_preset(mob/user, profile, list/previous)
	if(profile == "Bandit")
		var/choice = tgui_input_list(user, "Do you want a bounty when you spawn as a Bandit?", "Bandit Bounty", list("Set bounty", "No bounty"))
		if(choice == "No bounty")
			return list("declined" = TRUE)
		if(choice != "Set bounty" || !user.client)
			return null

	var/issuer = profile == "Wanted vagabond" ? "justiciary" : choose_character_bounty_issuer(user, profile)
	if(!issuer || !user.client)
		return null

	var/visibility
	if(profile == "Lawless")
		visibility = choose_lawless_bounty_visibility(user)
		if(!visibility || !user.client)
			return null

	var/tier = choose_character_bounty_tier(user, profile)
	if(!tier || !user.client)
		return null
	var/recognition
	if(tier == "Misdeed" || tier == "Small Game")
		visibility = choose_bounty_description(user, profile)
		if(!visibility || !user.client)
			return null
	else if(is_highest_character_bounty_tier(tier))
		recognition = choose_bounty_recognition(user)
		if(isnull(recognition) || !user.client)
			return null

	var/old_crime = previous ? previous["crime"] : ""
	var/crime = input(user, "What is your crime? Leave blank to use the default. The notice shows up to 200 characters.", "Crime", old_crime) as null|text
	if(isnull(crime))
		return null
	return list("issuer" = issuer, "tier" = tier, "visibility" = visibility, "recognition" = recognition, "crime" = crime)

GLOBAL_LIST_INIT(bounty_preset_labels, list(
	"Wretch" = "Wretch",
	"Lawless" = "Lawless vice",
	"Wanted vagabond" = "Wanted vagabond",
	"Bandit" = "Bandit",
))

/proc/bounty_preset_visibility(profile, visibility)
	switch(visibility)
		if("build")
			return "Name and overall build only"
		if("full")
			return profile == "Lawless" ? "They know only my features" : "Body features and voice"
		if("face")
			return "They know my face"

/// Validate each role separately so an invalid preset falls back to the spawn prompts.
/proc/sanitize_character_bounty_presets(raw_presets)
	var/list/result = list()
	if(!islist(raw_presets))
		return result
	var/list/presets = raw_presets
	for(var/profile in GLOB.bounty_preset_labels)
		var/list/preset = presets[profile]
		if(!islist(preset))
			continue
		if(profile == "Bandit" && preset["declined"] == TRUE)
			result[profile] = list("declined" = TRUE)
			continue
		var/tier = preset["tier"]
		var/issuer = preset["issuer"]
		var/visibility = preset["visibility"]
		if(!(tier in character_bounty_tiers(profile)) || !(issuer in character_bounty_issuer_keys(profile)))
			continue
		if(profile == "Lawless" && !(visibility in list("face", "full", "build")))
			continue
		if((tier == "Misdeed" || tier == "Small Game") && !(visibility in list("full", "build")))
			continue
		var/recognition
		if(is_highest_character_bounty_tier(tier))
			recognition = preset["recognition"]
			// Presets saved before this choice identified the character through masks.
			if(isnull(recognition))
				recognition = BOUNTY_RECOGNITION_ALWAYS
			if(!(recognition in list(BOUNTY_RECOGNITION_FACE, BOUNTY_RECOGNITION_ALWAYS)))
				continue
		var/crime = preset["crime"]
		result[profile] = list("tier" = tier, "issuer" = issuer, "visibility" = visibility, "recognition" = recognition, "crime" = istext(crime) ? copytext_char(crime, 1, 201) : null)
	return result

/mob/living/carbon/human/var/list/bounty_presets

/// Record a character bounty, taking a snapshot of any publicly listed features.
/proc/add_character_bounty(mob/living/carbon/human/target, amount, bandit_status, reason, employer_name, description_level = BOUNTY_DESCRIPTION_FULL, recognition = BOUNTY_RECOGNITION_FACE)
	var/descriptor_height
	var/descriptor_body
	var/descriptor_voice
	if(description_level == BOUNTY_DESCRIPTION_FULL)
		var/list/descriptors = target.get_mob_descriptors()
		descriptor_height = build_coalesce_description_nofluff(descriptors, target, list(MOB_DESCRIPTOR_SLOT_HEIGHT), "%DESC1%")
		descriptor_body = build_coalesce_description_nofluff(descriptors, target, list(MOB_DESCRIPTOR_SLOT_BODY), "%DESC1%")
		descriptor_voice = build_coalesce_description_nofluff(descriptors, target, list(MOB_DESCRIPTOR_SLOT_VOICE), "%DESC1%")
	add_bounty(target.real_name, target.dna.species, target.gender, descriptor_height, descriptor_body, descriptor_voice, amount, bandit_status, reason, employer_name, description_level, recognition, is_church_bounty_issuer(employer_name), target)

/proc/add_bounty(target_realname, race, gender, descriptor_height, descriptor_body, descriptor_voice, amount, bandit_status, reason, employer_name, description_level = BOUNTY_DESCRIPTION_FULL, recognition = BOUNTY_RECOGNITION_NONE, church_issued = FALSE, mob/living/carbon/human/portrait_target)
	var/datum/bounty/new_bounty = new /datum/bounty
	new_bounty.amount = amount
	new_bounty.description_level = description_level
	new_bounty.recognition = recognition
	new_bounty.church_issued = church_issued
	new_bounty.target = target_realname
	new_bounty.bandit = bandit_status
	new_bounty.reason = html_encode(reason)
	new_bounty.employer = employer_name
	if(description_level == BOUNTY_DESCRIPTION_FULL)
		new_bounty.target_race = race
		new_bounty.target_height = LOWER_TEXT(descriptor_height)
		new_bounty.target_body = LOWER_TEXT(descriptor_body)
		if(descriptor_body == "Average" || descriptor_body == "Athletic")
			var/bro_unreal = "an "
			new_bounty.target_body_prefix = LOWER_TEXT(bro_unreal += descriptor_body)
		else
			var/bro_real = "a "
			new_bounty.target_body_prefix = LOWER_TEXT(bro_real += descriptor_body)
		if(descriptor_voice == "Ordinary" || descriptor_voice == "Androgynous")
			var/bro_unreal = "an "
			new_bounty.target_voice_prefix = LOWER_TEXT(bro_unreal += descriptor_voice)
		else
			var/bro_real = "a "
			new_bounty.target_voice_prefix = LOWER_TEXT(bro_real += descriptor_voice)
	if(gender == MALE)
		new_bounty.target_body_type = "masculine"
	else
		new_bounty.target_body_type = "feminine"
	compose_bounty(new_bounty)
	GLOB.head_bounties += new_bounty
	SScrediticons.queue_wanted_portrait(target_realname, portrait_target)

/proc/add_bounty_noface(target_realname, race, gender, descriptor_height, descriptor_body, descriptor_voice, amount, bandit_status, reason, employer_name)
	var/datum/bounty/new_bounty_noface = new /datum/bounty
	new_bounty_noface.target_hidden = target_realname
	new_bounty_noface.amount = amount
	new_bounty_noface.target_race = race
	if(gender == MALE)
		new_bounty_noface.target_body_type = "masculine"
	else
		new_bounty_noface.target_body_type = "feminine"
	new_bounty_noface.target_height = LOWER_TEXT(descriptor_height)
	if(descriptor_body == "Average" || descriptor_body == "Athletic")
		var/bro_unreal = "an "
		new_bounty_noface.target_body_prefix = LOWER_TEXT(bro_unreal += descriptor_body)
	else
		var/bro_real = "a "
		new_bounty_noface.target_body_prefix = LOWER_TEXT(bro_real += descriptor_body)
	if(descriptor_voice == "Ordinary" || descriptor_voice == "Anrdogynous")
		var/bro_unreal = "an "
		new_bounty_noface.target_voice_prefix = LOWER_TEXT(bro_unreal += descriptor_voice)
	else
		var/bro_real = "a "
		new_bounty_noface.target_voice_prefix = LOWER_TEXT(bro_real += descriptor_voice)
	new_bounty_noface.target_voice = LOWER_TEXT(descriptor_voice)
	new_bounty_noface.target_body = LOWER_TEXT(descriptor_body)
	//new_bounty_noface.target_voice = LOWER_TEXT(descriptor_voice)
	new_bounty_noface.bandit = bandit_status
	new_bounty_noface.reason = html_encode(reason)
	new_bounty_noface.employer = employer_name
	//var/list/lines = build_cool_description(get_mob_descriptors(obscure_name, user), target)
	compose_bounty_noface(new_bounty_noface)
	GLOB.head_bounties += new_bounty_noface
	SScrediticons.queue_wanted_portrait(target_realname)

/proc/add_bounty_obscure(target_realname, race, gender, descriptor_height, descriptor_body, descriptor_voice, amount, bandit_status, reason, employer_name)
	var/datum/bounty/new_bounty_obscure = new /datum/bounty
	new_bounty_obscure.target_hidden = target_realname
	new_bounty_obscure.amount = amount
	new_bounty_obscure.target_race = race
	if(gender == MALE)
		new_bounty_obscure.target_body_type = "masculine"
	else
		new_bounty_obscure.target_body_type = "feminine"
	new_bounty_obscure.target_height = LOWER_TEXT(descriptor_height)
	if(descriptor_body == "Average" || descriptor_body == "Athletic")
		var/bro_unreal = "an "
		new_bounty_obscure.target_body_prefix = LOWER_TEXT(bro_unreal += descriptor_body)
	else
		var/bro_real = "a "
		new_bounty_obscure.target_body_prefix = LOWER_TEXT(bro_real += descriptor_body)
	if(descriptor_voice == "Ordinary" || descriptor_voice == "Anrdogynous")
		var/bro_unreal = "an "
		new_bounty_obscure.target_hidden_voice_prefix = LOWER_TEXT(bro_unreal += descriptor_voice)
	else
		var/bro_real = "a "
		new_bounty_obscure.target_hidden_voice_prefix = LOWER_TEXT(bro_real += descriptor_voice)
	new_bounty_obscure.target_hidden_voice = LOWER_TEXT(descriptor_voice)
	new_bounty_obscure.target_body = LOWER_TEXT(descriptor_body)
	//new_bounty_obscure.target_voice = LOWER_TEXT(descriptor_voice)
	new_bounty_obscure.bandit = bandit_status
	new_bounty_obscure.reason = html_encode(reason)
	new_bounty_obscure.employer = employer_name
	//var/list/lines = build_cool_description(get_mob_descriptors(obscure_name, user), target)
	compose_bounty_obscure(new_bounty_obscure)
	GLOB.head_bounties += new_bounty_obscure
	SScrediticons.queue_wanted_portrait(target_realname)

///Composes a random bounty banner based on the given bounty info.
///@param new_bounty:  The bounty datum.
/proc/compose_bounty(datum/bounty/new_bounty)
	var/short_description = "They are of a [new_bounty.target_body_type] build.<BR>"
	switch(rand(1, 3))
		if(1)
			new_bounty.banner += "A dire bounty hangs upon the capture of [new_bounty.target], for '[new_bounty.reason]'.<BR>"
			if(new_bounty.description_level == BOUNTY_DESCRIPTION_FULL)
				new_bounty.banner += "They are a criminal belonging to the [new_bounty.target_race] race, going by the following description: they are [new_bounty.target_height], of a [new_bounty.target_body_type] build and they have [new_bounty.target_body_prefix] physique. They speak with [new_bounty.target_voice_prefix] voice.'.<BR>"
			else
				new_bounty.banner += short_description
			new_bounty.banner += "The patron, [new_bounty.employer], offers [new_bounty.amount] mammons for the task.<BR>"
		if(2)
			if(new_bounty.description_level == BOUNTY_DESCRIPTION_FULL)
				new_bounty.banner += "The capture of [new_bounty.target] is wanted for '[new_bounty.reason]''.<BR>"
			else
				new_bounty.banner += "The capture of [new_bounty.target] is wanted for '[new_bounty.reason]'.<BR>"
			if(new_bounty.description_level == BOUNTY_DESCRIPTION_FULL)
				new_bounty.banner += "They are a reprobate belonging to the [new_bounty.target_race] race, going by the following description: they are [new_bounty.target_height], of a [new_bounty.target_body_type] build and they have [new_bounty.target_body_prefix] physique. They speak with [new_bounty.target_voice_prefix] voice.'.<BR>"
			else
				new_bounty.banner += short_description
			new_bounty.banner += "The employer, [new_bounty.employer], offers [new_bounty.amount] mammons for the deed.<BR>"
		if(3)
			new_bounty.banner += "[new_bounty.employer] hath offered to pay [new_bounty.amount] mammons for the capture of [new_bounty.target].<BR>"
			new_bounty.banner += "By reason of the following: '[new_bounty.reason]'.<BR>"
			if(new_bounty.description_level == BOUNTY_DESCRIPTION_FULL)
				new_bounty.banner += "They are a heathen belonging to the [new_bounty.target_race] race, going by the following description: they are [new_bounty.target_height], of a [new_bounty.target_body_type] build and they have [new_bounty.target_body_prefix] physique. They speak with [new_bounty.target_voice_prefix] voice.'.<BR>"
			else
				new_bounty.banner += short_description
	new_bounty.banner += "--------------<BR>"

/proc/compose_bounty_noface(datum/bounty/new_bounty_noface)
	switch(rand(1, 3))
		if(1)
			new_bounty_noface.banner += "A dire bounty hangs upon the capture of an outlaw belonging to the [new_bounty_noface.target_race] race, going by the following description: they are [new_bounty_noface.target_height], of a [new_bounty_noface.target_body_type] build and they have [new_bounty_noface.target_body_prefix] physique. They speak with [new_bounty_noface.target_voice_prefix] voice. They are wanted for '[new_bounty_noface.reason]'.<BR>"
			new_bounty_noface.banner += "The patron, [new_bounty_noface.employer], offers [new_bounty_noface.amount] mammons for the task.<BR>"
		if(2)
			new_bounty_noface.banner += "The capture of a criminal of [new_bounty_noface.target_race] ancestry. This bounty been authorised by [new_bounty_noface.employer] for '[new_bounty_noface.reason]'. Their description is as follows: they are of a [new_bounty_noface.target_height] height, of a [new_bounty_noface.target_body_type] build, they have [new_bounty_noface.target_body_prefix] physique and they speak with [new_bounty_noface.target_voice_prefix] voice.<BR>"
			new_bounty_noface.banner += "The employer, [new_bounty_noface.employer], offers [new_bounty_noface.amount] mammons for the deed, they are to be brought in dead or alive.<BR>"
		if(3)
			new_bounty_noface.banner += "[new_bounty_noface.employer] hath offered to pay [new_bounty_noface.amount] mammons for the capture of a criminal of [new_bounty_noface.target_race] ancestry. They've been described to be of a [new_bounty_noface.target_height] stature with [new_bounty_noface.target_body_prefix] physique with a [new_bounty_noface.target_body_type] build. Their voice is [new_bounty_noface.target_voice].<BR>"
			new_bounty_noface.banner += "By reason of the following: '[new_bounty_noface.reason]'.<BR>"
	new_bounty_noface.banner += "--------------<BR>"

/proc/compose_bounty_obscure(datum/bounty/new_bounty_obscure)
	switch(rand(1, 3))
		if(1)
			new_bounty_obscure.banner += "A dire bounty hangs upon the capture of an outlaw belonging to the [new_bounty_obscure.target_race] race, going by the following description: they are [new_bounty_obscure.target_height], of a [new_bounty_obscure.target_body_type] build and they have [new_bounty_obscure.target_body_prefix] physique. They are wanted for '[new_bounty_obscure.reason]'.<BR>"
			new_bounty_obscure.banner += "The patron, [new_bounty_obscure.employer], offers [new_bounty_obscure.amount] mammons for the task.<BR>"
		if(2)
			new_bounty_obscure.banner += "The capture of a criminal of [new_bounty_obscure.target_race] ancestry. This bounty been authorised by [new_bounty_obscure.employer] for '[new_bounty_obscure.reason]'. Their description is as follows: they are of a [new_bounty_obscure.target_height] height, of a [new_bounty_obscure.target_body_type] build and they have [new_bounty_obscure.target_body_prefix] physique.<BR>"
			new_bounty_obscure.banner += "The employer, [new_bounty_obscure.employer], offers [new_bounty_obscure.amount] mammons for the deed, they are to be brought in dead or alive.<BR>"
		if(3)
			new_bounty_obscure.banner += "[new_bounty_obscure.employer] hath offered to pay [new_bounty_obscure.amount] mammons for the capture of a criminal of [new_bounty_obscure.target_race] ancestry. They've been described to be of a [new_bounty_obscure.target_height] stature with [new_bounty_obscure.target_body_prefix] physique with a [new_bounty_obscure.target_body_type] build.<BR>"
			new_bounty_obscure.banner += "By reason of the following: '[new_bounty_obscure.reason]'.<BR>"
	new_bounty_obscure.banner += "--------------<BR>"

/obj/structure/roguemachine/bounty/proc/print_bounty_scroll(mob/living/carbon/human/user)
	if(!length(GLOB.head_bounties) && !length(GLOB.castifico_penance_records))
		say("No bounties are currently active.")
		return

	var/static/list/discounted_nobles = list("Knight Captain", "Knight", "Marshal")
	var/cost = ((user.job in GLOB.garrison_positions) || (user.job in discounted_nobles)) ? 10 : 50
	var/choice = alert(user, "Print an enchanted list of bounties and incomplete penances for [cost] mammons?", "Print Bounty Scroll", "Yes", "No")
	if(choice != "Yes")
		return

	if(!SStreasury.has_account(user))
		say("You have no bank account.")
		return

	if(SStreasury.get_balance(user) < cost)
		say("Insufficient funds in account. [cost] mammons required.")
		return

	SStreasury.transfer(SStreasury.get_account(user), SStreasury.discretionary_fund, cost, "bounty scroll fee")

	var/obj/item/paper/scroll/bounty/scroll = new(get_turf(src))
	scroll.update_bounty_text()
	playsound(src, 'sound/items/scroll_open.ogg', 100, TRUE)
	visible_message(span_notice("The [src] prints out a weathered scroll."))
	say("Your scroll is ready.")

/obj/item/paper/scroll/bounty
	name = "enchanted bounty scroll"
	desc = "A weathered scroll enchanted to list the active bounties from the Excidium."
	icon_state = "scroll"
	open = FALSE

/obj/item/paper/scroll/bounty/examine(mob/user)
	. = ..()
	if(open)
		update_bounty_text()

/obj/item/paper/scroll/bounty/read(mob/user)
	update_bounty_text()
	return ..()

/obj/item/paper/scroll/bounty/proc/update_bounty_text()
	var/scroll_text = "<center>WANTED BY THE EXCIDIUM</center><br><br>"

	for(var/datum/bounty/saved_bounty in GLOB.head_bounties)
		scroll_text += saved_bounty.banner
		scroll_text += "<br>"
	scroll_text += get_incomplete_penance_listings()

	info = scroll_text

/obj/structure/chair/freedomchair
	buckled_pixel_rotation_limit = 0
	name = "LIBERTAS"
	desc = "A modified collaring machine that safely removes Castifico collars."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "evilchair"
	blade_dulling = DULLING_BASH
	color = "#F75D59"
	item_chair = null
	anchored = TRUE
	var/processing = FALSE
	var/mob/living/processing_subject
	var/break_after_use = FALSE

/obj/structure/chair/freedomchair/crafted
	desc = "A crafted collar-removal machine. It removes one Castifico collar before falling apart."
	break_after_use = TRUE

/obj/structure/chair/freedomchair/post_unbuckle_mob(mob/living/M)
	. = ..()
	if(processing_subject == M)
		processing_subject = null

/obj/structure/chair/freedomchair/attack_right(mob/living/carbon/human/A)
	. = ..()
	if(.)
		return
	if(!ishuman(A) || QDELETED(A) || !A.Adjacent(src) || A.incapacitated())
		return
	if(processing)
		to_chat(A, span_notice("A RECKONING IS ALREADY UNDERWAY. WAIT YOUR TURN."))
		return
	processing = TRUE
	remove_collar(A)
	if(!QDELETED(src))
		processing_subject = null
		processing = FALSE

/obj/structure/chair/freedomchair/proc/remove_collar(mob/living/carbon/human/A)
	var/mob/living/carbon/human/M = LAZYLEN(buckled_mobs) ? buckled_mobs[1] : null
	if(!ishuman(M) || QDELETED(M) || M.buckled != src)
		say("CANNOT BEGIN WITHOUT SUBJECT BUCKLED.")
		return
	var/obj/item/clothing/neck/roguetown/collar/prisoner/collar = M.get_item_by_slot(SLOT_NECK)
	if(!istype(collar))
		say("NO CURSED COLLAR FOUND. ABORT.")
		return
	processing_subject = M
	if(!do_after(A, 3 SECONDS, TRUE, M))
		return
	if(QDELETED(src) || QDELETED(A) || QDELETED(M) || QDELETED(collar))
		return
	if(processing_subject != M || M.buckled != src || !A.Adjacent(src) || A.incapacitated() || M.get_item_by_slot(SLOT_NECK) != collar)
		return
	var/datum/castifico_penance_record/record = collar.penance_record
	if(!M.dropItemToGround(collar, TRUE))
		say("COLLAR REMOVAL FAILED. TRY AGAIN.")
		return
	if(!QDELETED(record))
		record.escaped = TRUE
	playsound(src, 'sound/items/pickgood1.ogg', 50, TRUE, -1)
	say("COLLAR DISCARDED. FREEDOM, AT LAST...")
	unbuckle_mob(M, TRUE)
	if(!QDELETED(src) && break_after_use)
		visible_message(span_notice("[src] shudders and falls apart, its work complete."))
		qdel(src)

/obj/structure/chair/arrestchair
	buckled_pixel_rotation_limit = 0
	name = "CASTIFICO"
	desc = "A chair-shaped machine that collects bounties, for a greater reward, in exchange for a penalty that some might consider worse than death."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "evilchair"
	blade_dulling = DULLING_BASH
	item_chair = null
	anchored = TRUE
	var/processing = FALSE
	var/mob/living/processing_subject
	max_integrity = 999999

/obj/structure/chair/arrestchair/post_unbuckle_mob(mob/living/M)
	. = ..()
	// Leaving the seat invalidates this procedure even if the same person sits again.
	if(processing_subject == M)
		processing_subject = null

/obj/structure/chair/arrestchair/attack_right(mob/living/carbon/human/A)
	. = ..()
	if(.)
		return
	if(!ishuman(A) || QDELETED(A) || !A.Adjacent(src) || A.incapacitated())
		return
	if(processing)
		to_chat(A, span_notice("A RECKONING IS ALREADY UNDERWAY. WAIT YOUR TURN."))
		return
	if(HAS_TRAIT(A, TRAIT_OUTLAW))
		to_chat(A, span_warning("THE MACHINE WANTS YOU."))
		return
	processing = TRUE
	fit_collar(A)
	if(!QDELETED(src))
		processing_subject = null
		processing = FALSE

/obj/structure/chair/arrestchair/proc/get_subject_bounties(mob/living/carbon/human/M)
	var/list/matching_bounties = list()
	if(!M.real_name)
		return matching_bounties
	for(var/datum/bounty/bounty as anything in GLOB.head_bounties)
		if(!QDELETED(bounty) && bounty.matches_subject(M.real_name))
			matching_bounties += bounty
	return matching_bounties

/obj/structure/chair/arrestchair/proc/get_subject_reward(mob/living/carbon/human/M, list/bounties)
	var/reward = 0
	for(var/datum/bounty/bounty as anything in bounties)
		reward += bounty.amount
	if(M.stat == DEAD)
		reward /= 2
	return reward

/obj/structure/chair/arrestchair/proc/fit_collar(mob/living/carbon/human/A)
	var/mob/living/carbon/human/M = LAZYLEN(buckled_mobs) ? buckled_mobs[1] : null
	if(!ishuman(M) || QDELETED(M) || M.buckled != src)
		say(ismob(M) ? "SUBJECT UNRECOGNIZED. RECKONING ABORTED." : "NO SUBJECT SEATED. NOTHING TO RECKON.")
		return
	var/list/bounties = get_subject_bounties(M)
	var/datum/castifico_penance_record/record = M.get_castifico_penance_record()
	if(!length(bounties) && !record)
		say("NO BOUNTY UPON THIS ONE. RELEASED.")
		unbuckle_mob(M, TRUE)
		return
	if(!M.get_bodypart(BODY_ZONE_HEAD))
		say("COLLAR CANNOT BE FITTED. RECKONING ABORTED.")
		return
	if(istype(M.get_item_by_slot(SLOT_NECK), /obj/item/clothing/neck/roguetown/collar/prisoner))
		say("THIS ONE ALREADY BEARS THEIR PENANCE.")
		return
	if(record && !QDELETED(record.active_collar))
		say("THIS ONE ALREADY BEARS THEIR PENANCE.")
		return
	processing_subject = M
	var/list/stage_messages = list("COMMENCING RECKONING...", "ASSESSING VALUE OF LYFE...", "PENANCE DECREED. PREPARING THE COLLAR...")
	var/list/stage_delays = list(4 SECONDS, 4 SECONDS, 4 SECONDS)
	for(var/stage in 1 to length(stage_messages))
		say(stage_messages[stage])
		if(!do_after(A, stage_delays[stage], TRUE, M))
			return
		if(QDELETED(src) || QDELETED(A) || QDELETED(M))
			return
		if(processing_subject != M || M.buckled != src || !A.Adjacent(src) || A.incapacitated() || HAS_TRAIT(A, TRAIT_OUTLAW) || !M.get_bodypart(BODY_ZONE_HEAD))
			return
	// Bounties may have been cleared or changed during preparation.
	bounties = get_subject_bounties(M)
	record = M.get_castifico_penance_record()
	if(!length(bounties) && !record)
		say("NO BOUNTY UPON THIS ONE. RELEASED.")
		unbuckle_mob(M, TRUE)
		return
	if(record && !QDELETED(record.active_collar))
		say("THIS ONE ALREADY BEARS THEIR PENANCE.")
		return
	// Check before stripping the wolf. The sentence must fit when they revert.
	if(istype(M, /mob/living/carbon/human/species/werewolf))
		var/mob/living/carbon/human/original = M.stored_mob
		if(istype(original) && original.wear_neck)
			say("COLLARING FAILED. THE BOUNTY REMAINS.")
			return
	var/obj/item/old_neck_item = M.get_item_by_slot(SLOT_NECK)
	if(istype(old_neck_item, /obj/item/clothing/neck/roguetown/collar/prisoner))
		say("THIS ONE ALREADY BEARS THEIR PENANCE.")
		return
	if(old_neck_item)
		if(!M.dropItemToGround(old_neck_item, TRUE))
			say("COLLARING FAILED. THE BOUNTY REMAINS.")
			return
		// Inventory callbacks may have moved the occupant or changed their sentence.
		if(QDELETED(src) || QDELETED(A) || QDELETED(M) || processing_subject != M || M.buckled != src || !A.Adjacent(src) || A.incapacitated() || HAS_TRAIT(A, TRAIT_OUTLAW) || !M.get_bodypart(BODY_ZONE_HEAD) || M.get_castifico_penance_record() != record)
			return
		bounties = get_subject_bounties(M)
		if(!length(bounties) && !record)
			say("NO BOUNTY UPON THIS ONE. RELEASED.")
			unbuckle_mob(M, TRUE)
			return
		if(record && !QDELETED(record.active_collar))
			return
	var/reward = get_subject_reward(M, bounties)
	var/obj/item/clothing/neck/roguetown/collar/prisoner/collar = new(get_turf(M))
	collar.bounty_amount = reward
	if(record)
		// Resume unserved time. Only newly claimed crimes can add to the sentence.
		collar.sentence_duration = record.remaining_duration + max(0, get_castifico_sentence_duration(record.paid_amount + reward) - get_castifico_sentence_duration(record.paid_amount))
	if(!M.equip_to_slot_or_del(collar, SLOT_NECK, TRUE))
		say("COLLARING FAILED. THE BOUNTY REMAINS.")
		return
	if(QDELETED(collar) || M.get_item_by_slot(SLOT_NECK) != collar)
		if(!QDELETED(collar))
			qdel(collar)
		say("COLLARING FAILED. THE BOUNTY REMAINS.")
		return
	// Commit the paid archive only after successful fitting; no delays precede payment.
	if(!record)
		record = new
		record.subject_name = M.real_name
		record.clears_outlaw_decree = (M.real_name in GLOB.outlawed_players)
	record.archive_bounties(bounties)
	record.paid_amount += reward
	record.remaining_duration = max(1, collar.sentence_end_time - world.time)
	record.escaped = FALSE
	record.active_collar = collar
	collar.penance_record = record
	GLOB.castifico_penance_records[record.subject_name] = record
	GLOB.head_bounties -= bounties
	budget2change(reward)
	playsound(src, 'sound/items/pickgood1.ogg', 50, TRUE, -1)
	M.visible_message(span_notice("The Castifico fastens a collar around [M]'s neck."))
	say(length(bounties) ? "A BOUNTY HAS BEEN SATED." : "PENANCE RESUMED.")
	unbuckle_mob(M, TRUE)

/obj/structure/chair/arrestchair/proc/budget2change(budget, mob/user, specify)
	var/turf/T
	if(!user || (!ismob(user)))
		T = get_turf(src)
	else
		T = get_turf(user)
	if(!budget || budget <= 0)
		return
	budget = floor(budget)
	var/type_to_put
	var/zenars_to_put
	if(specify)
		switch(specify)
			if("GOLD")
				zenars_to_put = budget/10
				type_to_put = /obj/item/roguecoin/gold
			if("SILVER")
				zenars_to_put = budget/5
				type_to_put = /obj/item/roguecoin/silver
			if("BRONZE")
				zenars_to_put = budget
				type_to_put = /obj/item/roguecoin/copper
	else
		var/highest_found = FALSE
		var/zenars = floor(budget/10)
		if(zenars)
			budget -= zenars * 10
			highest_found = TRUE
			type_to_put = /obj/item/roguecoin/gold
			zenars_to_put = zenars
		zenars = floor(budget/5)
		if(zenars)
			budget -= zenars * 5
			if(!highest_found)
				highest_found = TRUE
				type_to_put = /obj/item/roguecoin/silver
				zenars_to_put = zenars
			else
				new /obj/item/roguecoin/silver(T, zenars)
		if(budget >= 1)
			if(!highest_found)
				type_to_put = /obj/item/roguecoin/copper
				zenars_to_put = budget
			else
				new /obj/item/roguecoin/copper(T, budget)
	if(!type_to_put || zenars_to_put < 1)
		return
	new type_to_put(T, floor(zenars_to_put))
	playsound(T, 'sound/misc/coindispense.ogg', 100, FALSE, -1)
