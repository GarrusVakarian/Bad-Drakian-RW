/mob/var/tmp/busy_summoning_familiar = FALSE

/obj/effect/proc_holder/spell/self/findfamiliar
	name = "Find Familiar"
	desc = "Seek a player-controlled familiar from the queue, then invite ghosts if nobody is available. You may also summon a non-sentient companion.<br>\
	Non-sentient familiars follow and defend you. With Order Minions, middle-click yourself to follow, a tile to guard it, an enemy to attack, or your familiar to switch between defensive and passive. Passive familiars never attack.<br>\
	Cast again to invite a ghost to awaken your companion, release your familiar or revive it with a magical stone. You can also craft a scroll."
	overlay_state = "null"
	sound = list('sound/magic/whiteflame.ogg')
	active = FALSE

	recharge_time = 5 SECONDS
	chargetime = 2 SECONDS

	warnie = "spellwarning"

	chargedloop = /datum/looping_sound/invokegen
	associated_skill = /datum/skill/magic/arcane

	xp_gain = TRUE
	spell_tier = 1
	cost = 2//Given they all have abilities and provide a buff. One spellpoint left over for virtue lads.

	invocations = list("Appare, spiritus fidus.")
	invocation_type = "whisper"

	var/mob/living/fam
	var/familiars = list()

/obj/effect/proc_holder/spell/self/findfamiliar/Initialize(mapload)
	. = ..()
	familiars = GLOB.familiar_types.Copy()


/obj/effect/proc_holder/spell/self/findfamiliar/cast(list/targets, mob/living/carbon/user)
	if (!user)
		return FALSE

	// Prevent multiple simultaneous summon attempts
	if (user.busy_summoning_familiar)
		to_chat(user, span_warning("You are already attempting to summon a familiar! Please wait for your current summon to resolve."))
		return FALSE

	user.busy_summoning_familiar = TRUE
	. = ..()
	. = choose_familiar(user)
	if(!QDELETED(user))
		user.busy_summoning_familiar = FALSE

/obj/effect/proc_holder/spell/self/findfamiliar/proc/choose_familiar(mob/living/carbon/user)

	// Check if user already has a familiar (non-sentient or player-controlled)
	for (var/mob/living/fam in GLOB.alive_mob_list + GLOB.dead_mob_list)
		if (get_familiar_summoner(fam) == user)
			if(fam.stat == DEAD)
				var/choice = input(user, "Your familiar is dead. What do you want to do?") as null|anything in list("Revive with magic stone", "Free them")
				if(!can_finish_summon(user) || QDELETED(fam) || fam.stat != DEAD || get_familiar_summoner(fam) != user)
					if(!QDELETED(user))
						revert_cast(user)
					return FALSE
				if(choice == "Revive with magic stone")
					to_chat(user, span_notice("You will need a magical stone in your active hand to attempt resurrection."))
					var/obj/item/natural/stone/magic_stone = user.get_active_held_item()
					if(!istype(magic_stone, /obj/item/natural/stone) || magic_stone.magic_power < 1)
						to_chat(user, span_warning("You need to be holding a magical stone in your active hand!"))
						revert_cast()
						return FALSE
					else
						revive_familiar(magic_stone, fam, user)
						return TRUE
				else if(choice == "Free them")
					if(!fam.mind)
						log_game("[key_name(user)] has released their familiar: [fam.name] ([fam.type])")
					else
						log_game("[key_name(user)] released sentient familiar [key_name(fam)] ([fam.type])")
					free_familiar(fam, user)
					revert_cast()
					return FALSE
				else // Cancel
					revert_cast()
					return FALSE
			else
				if(istype(fam, /mob/living/simple_animal/pet/familiar) && !fam.mind && !fam.client)
					var/action = input(user, "What shall I do with my familiar?", name) as null|anything in list("Awaken my familiar", "Release my familiar")
					if(!can_finish_summon(user) || QDELETED(fam) || fam.stat == DEAD || fam.mind || fam.client || get_familiar_summoner(fam) != user)
						return FALSE
					if(action == "Awaken my familiar")
						return invite_familiar(user, fam)
					if(action != "Release my familiar")
						revert_cast(user)
						return FALSE
				else
					var/choice = input(user, "You already have a familiar. Do you want to free them?") as null|anything in list("Yes", "No")
					if(!can_finish_summon(user) || QDELETED(fam) || get_familiar_summoner(fam) != user || choice != "Yes")
						revert_cast(user)
						return FALSE
				log_game("[key_name(user)] released familiar [key_name(fam)] ([fam.type])")
				free_familiar(fam, user)
				revert_cast(user)
				return FALSE

	var/turf/spawn_turf = get_step(user, user.dir)
	if (!isturf(spawn_turf) || !isopenturf(spawn_turf))
		to_chat(user, span_warning("There is not enough space to summon your familiar."))
		revert_cast()
		return FALSE

	// Ask how the user wants to summon
	var/path_choice = input(user, "How do you want to summon your familiar?") as null|anything in list(
		"Summon a player-controlled familiar (queue or ghost role)",
		"Summon a non-sentient familiar"
	)

	if(!can_finish_summon(user) || get_familiar_for_summoner(user))
		return FALSE
	if (path_choice == "Summon a player-controlled familiar (queue or ghost role)")
		var/list/candidates = list()

		for(var/client/candidate in GLOB.familiar_queue)
			if(eligible_familiar_player(candidate.mob) && candidate.prefs.familiar_prefs.has_valid_spawn_profile() && (candidate.prefs.familiar_prefs.familiar_specie in GLOB.familiar_player_types))
				candidates += candidate
		if(!length(candidates))
			return invite_familiar(user)

		while (TRUE)
			var/list/name_map = list()
			var/list/name_counts = list()
			for (var/client/c_candidate in candidates)
				var/datum/familiar_prefs/pref = c_candidate.prefs?.familiar_prefs
				if (pref?.has_valid_spawn_profile() && eligible_familiar_player(c_candidate.mob) && (c_candidate in GLOB.familiar_queue))
					name_map[avoid_assoc_duplicate_keys(pref.familiar_name, name_counts)] = list("client" = c_candidate, "pref" = pref)

			if(!length(name_map))
				return invite_familiar(user)
			var/choice = input(user, "Choose a registered familiar to inspect:") as null|anything in name_map
			if (!choice || !can_finish_summon(user))
				revert_cast()
				return FALSE

			var/entry = name_map[choice]
			var/client/target = entry["client"]
			var/datum/familiar_prefs/pref = entry["pref"]

			if (!pref || !target || !eligible_familiar_player(target.mob))
				to_chat(user, span_warning("That familiar is no longer available."))
				candidates -= target
				continue

			show_familiar_preview(user, pref)

			var/confirm = input(user, "Summon this familiar?") as null|anything in list("Yes", "No")
			if(!can_finish_summon(user))
				return FALSE
			if (confirm != "Yes")
				winset(user.client, "Familiar Inspect", "is-visible=false")
				continue

			// Check that target is valid
			if (!target || !eligible_familiar_player(target.mob) || !(target in GLOB.familiar_queue) || target.prefs.familiar_prefs != pref || !pref.has_valid_spawn_profile())
				to_chat(user, span_warning("That familiar is no longer available."))
				candidates -= target
				continue

			var/mob/invited = target.mob
			switch(askuser(invited, "[user.real_name] is trying to summon you as a familiar. Do you accept?", "Please answer in [DisplayTimeText(200)]!", "Yes", "No", StealFocus=0, Timeout=200))
				if(1)
					if(!target || target.mob != invited || target.prefs?.familiar_prefs != pref || !(target in GLOB.familiar_queue) || !eligible_familiar_player(invited) || !pref.has_valid_spawn_profile())
						candidates -= target
						continue
					return finish_familiar_invitation(user, invited)
				if(2)
					if(target?.mob == invited && invited)
						to_chat(invited, span_notice("Choice registered: No."))
					to_chat(user, span_notice("The familiar resisted your summon."))
					revert_cast()
					return FALSE
				else
					to_chat(user, span_notice("The familiar took too long to answer your summon, the magic is spent."))
					revert_cast()
					return FALSE
//BD, Reenabled, cause fun
	if(path_choice == "Summon a non-sentient familiar")
		// Non-sentient familiar summoning
		var/familiarchoice = input("Choose your familiar", "Available familiars") as anything in familiars
		if(!can_finish_summon(user) || !familiarchoice || get_familiar_for_summoner(user))
			return FALSE
		spawn_turf = get_step(user, user.dir)
		if(!isopenturf(spawn_turf))
			return FALSE
		var/mob/living/simple_animal/pet/familiar/familiar_type = familiars[familiarchoice]
		var/mob/living/simple_animal/pet/familiar/fam = new familiar_type(spawn_turf)
		fam.start_companion(user)
		user.visible_message(span_notice("[fam.summoning_emote]"))
		fam.fully_replace_character_name(null, "[user.real_name]'s familiar")
		log_game("[key_name(user)] summoned non-sentient familiar of type [familiar_type]")
		return TRUE
	else
		revert_cast()
		return FALSE

///Used to show a preview of the prospective familiar's inspect window to the summoner.
/proc/show_familiar_preview(mob/user, datum/familiar_prefs/pref)
	if (!pref)
		return

	var/list/dat = list()
	var/title = pref.familiar_name ? pref.familiar_name : "Unnamed Familiar"

	dat += "<div align='center'><font size=5 color='#dddddd'><b>[title]</b></font></div>"

	// Add species name below the title, centered
	var/specie_type = GLOB.familiar_display_names[pref.familiar_specie]
	dat += "<div align='center'><font size=4 color='#bbbbbb'>[specie_type]</font></div>"

	// Add pronouns below species name
	var/list/pronoun_display = list(
		HE_HIM = "he/him",
		SHE_HER = "she/her",
		THEY_THEM = "they/them",
		IT_ITS = "it/its"
	)
	var/selected_pronoun = pronoun_display[pref.familiar_pronouns] ? pronoun_display[pref.familiar_pronouns] : "they/them"
	dat += "<div align='center'><font size=3 color='#bbbbbb'>[selected_pronoun]</font></div>"

	var/datum/champion_profile/profile = pref.get_champion_profile()
	var/headshot = profile ? profile.headshot_link : pref.familiar_headshot_link
	if(valid_headshot_link(null, headshot, TRUE))
		dat += "<div align='center'><img src='[GALLERY_ATTRIBUTE_LINK(headshot)]' width='325px' height='325px'></div>"

	var/flavortext = profile ? profile.flavortext : pref.familiar_flavortext
	if(length(flavortext))
		dat += "<div align='left'>[replacetext(html_encode(parsemarkdown_basic(flavortext)), "\n", "<br>")]</div>"

	var/ooc_notes = profile ? profile.ooc_notes : pref.familiar_ooc_notes
	if(length(ooc_notes))
		dat += "<br><div align='center'><b>OOC notes</b></div>"
		dat += "<div align='left'>[replacetext(html_encode(parsemarkdown_basic(ooc_notes)), "\n", "<br>")]</div>"

	var/extra_image = profile ? profile.ooc_extra_img : pref.familiar_ooc_extra
	if(extra_image)
		dat += extra_image

	var/datum/browser/popup = new(user, "Familiar Inspect", nwidth = 600, nheight = 800)
	popup.set_content(dat.Join("\n"))
	popup.open(FALSE)

/// Familiars come as simple animals (non-sentient) or as humans (player-controlled); these read the shared bond data of either.
/proc/get_familiar_summoner(mob/living/fam)
	if(istype(fam, /mob/living/simple_animal/pet/familiar))
		var/mob/living/simple_animal/pet/familiar/animal_familiar = fam
		return animal_familiar.familiar_summoner
	if(istype(fam, /mob/living/carbon/human/species/familiar))
		var/mob/living/carbon/human/species/familiar/human_familiar = fam
		return human_familiar.familiar_summoner

/proc/set_familiar_summoner(mob/living/fam, mob/living/summoner)
	if(istype(fam, /mob/living/simple_animal/pet/familiar))
		var/mob/living/simple_animal/pet/familiar/animal_familiar = fam
		animal_familiar.familiar_summoner = summoner
	else if(istype(fam, /mob/living/carbon/human/species/familiar))
		var/mob/living/carbon/human/species/familiar/human_familiar = fam
		human_familiar.familiar_summoner = summoner

/proc/get_familiar_buff(mob/living/fam)
	if(istype(fam, /mob/living/simple_animal/pet/familiar))
		var/mob/living/simple_animal/pet/familiar/animal_familiar = fam
		return animal_familiar.buff_given
	if(istype(fam, /mob/living/carbon/human/species/familiar))
		var/mob/living/carbon/human/species/familiar/human_familiar = fam
		return human_familiar.buff_given

/proc/get_familiar_for_summoner(mob/living/summoner)
	for(var/mob/living/familiar in GLOB.alive_mob_list + GLOB.dead_mob_list)
		if(get_familiar_summoner(familiar) == summoner)
			return familiar

/proc/can_bind_familiar(mob/living/carbon/human/species/familiar/familiar, mob/living/carbon/human/summoner)
	if(QDELETED(familiar) || QDELETED(summoner) || !familiar.free_spawn_ckey || familiar.familiar_summoner)
		return FALSE
	if(familiar.stat == DEAD || summoner.stat == DEAD || !familiar.mind || !summoner.mind)
		return FALSE
	if(istype(summoner, /mob/living/carbon/human/species/familiar))
		return FALSE
	if(get_familiar_for_summoner(summoner))
		return FALSE
	return TRUE

/proc/bind_familiar_to_summoner(mob/living/carbon/human/species/familiar/familiar, mob/living/carbon/human/summoner)
	if(!can_bind_familiar(familiar, summoner))
		return FALSE

	set_familiar_summoner(familiar, summoner)
	if(familiar.buff_given)
		summoner.apply_status_effect(familiar.buff_given)
	if(!summoner.mind.has_spell(/obj/effect/proc_holder/spell/self/message_familiar))
		summoner.mind.AddSpell(new /obj/effect/proc_holder/spell/self/message_familiar)
	if(!familiar.mind.has_spell(/obj/effect/proc_holder/spell/self/message_summoner))
		familiar.mind.AddSpell(new /obj/effect/proc_holder/spell/self/message_summoner)

	var/faction_to_add = "[summoner.real_name]_faction"
	familiar.faction |= faction_to_add
	familiar.visible_message(span_notice("[familiar.summoning_emote]"))
	to_chat(summoner, span_notice("A bond forms between you and [familiar.real_name]."))
	to_chat(familiar, span_notice("You are now bonded to [summoner.real_name] as their familiar."))
	log_game("[key_name(summoner)] has bound free familiar [key_name(familiar)] ([familiar.type]).")
	return TRUE

///Used to free a familiar from its summoner.
/proc/free_familiar(mob/living/fam, mob/living/carbon/user)
	if (QDELETED(fam))
		to_chat(user, span_warning("The familiar is already gone."))
		return
	to_chat(user, span_warning("You feel your link with [fam.name] break."))
	to_chat(fam, span_warning("You feel your link with [user.name] break, you are free."))

	var/buff = get_familiar_buff(fam)
	fam.faction -= "[user.real_name]_faction"
	if(istype(fam, /mob/living/simple_animal/pet/familiar))
		var/mob/living/simple_animal/pet/familiar/pet = fam
		if(pet.bond_faction && !pet.mind && !pet.client)
			pet.stop_companion()
			pet.visible_message(span_warning("[pet.name] vanishes in a puff of smoke."))
			qdel(pet)
			return
	set_familiar_summoner(fam, null)
	if (buff)
		user.remove_status_effect(buff)

	user.mind?.RemoveSpell(/obj/effect/proc_holder/spell/self/message_familiar)
	fam.mind?.RemoveSpell(/obj/effect/proc_holder/spell/self/message_summoner)
	if(istype(fam, /mob/living/carbon/human/species/familiar))
		var/mob/living/carbon/human/species/familiar/player_familiar = fam
		if(player_familiar.free_spawn_ckey)
			grant_free_familiar_bond_spells(player_familiar)

	if (!fam.mind)
		var/exit_msg
		if (isdead(fam))
			exit_msg = "[fam.name]'s corpse vanishes in a puff of smoke."
		else
			exit_msg = "[fam.name] looks in the direction of [user.name] one last time, before opening a portal and vanishing into it."

		fam.visible_message(span_warning(exit_msg))
		qdel(fam)


/obj/effect/proc_holder/spell/self/findfamiliar/proc/can_finish_summon(mob/living/carbon/user)
	return !QDELETED(user) && user.client && user.mind?.current == user && user.stat == CONSCIOUS && arcane_speech_allowed(user, TRUE)

/obj/effect/proc_holder/spell/self/findfamiliar/proc/eligible_familiar_player(mob/candidate)
	if(QDELETED(candidate) || !candidate.client?.prefs?.familiar_prefs)
		return FALSE
	if(isnewplayer(candidate))
		var/mob/dead/new_player/lobby = candidate
		return lobby.mind && !lobby.spawning && !lobby.latejoin_in_progress
	// Scrying eyes are observer subtypes controlled by living characters.
	if(candidate.type != /mob/dead/observer && candidate.type != /mob/dead/observer/rogue && candidate.type != /mob/dead/observer/rogue/nodraw && candidate.type != /mob/dead/observer/admin)
		return FALSE
	return !candidate.mind?.current || candidate.mind.current.stat == DEAD

/obj/effect/proc_holder/spell/self/findfamiliar/proc/invite_familiar(mob/living/carbon/user, mob/living/simple_animal/pet/familiar/pet)
	if(!can_finish_summon(user) || get_familiar_for_summoner(user) != pet)
		return FALSE
	var/datum/mind/original_mind = user.mind
	var/awakening = !isnull(pet)
	if(awakening && (!isturf(pet.loc) || !GLOB.familiar_player_types[pet.type]))
		to_chat(user, span_warning("My familiar must be on the ground to awaken."))
		return FALSE
	var/role = pet ? GLOB.familiar_display_names[pet.type] : "familiar (your selected species or a random one)"
	var/list/eligible = list()
	for(var/mob/dead/ghost in GLOB.player_list)
		if(eligible_familiar_player(ghost))
			eligible += ghost
	if(!length(eligible))
		to_chat(user, span_notice("No spirit answered my call."))
		return FALSE
	to_chat(user, span_notice("I call out for a willing spirit..."))
	var/list/volunteers = pollCandidates("Become [user.real_name]'s [role]?", ROLE_WILD_FAMILIAR, null, null, 10 SECONDS, POLL_IGNORE_MAGE_SUMMON, group = eligible, ghost_poll = TRUE)
	if(!can_finish_summon(user) || user.mind != original_mind || (awakening && QDELETED(pet)))
		return FALSE
	while(length(volunteers))
		var/mob/candidate = pick_n_take(volunteers)
		if(eligible_familiar_player(candidate))
			return finish_familiar_invitation(user, candidate, pet)
	to_chat(user, span_notice("No spirit answered my call."))
	return FALSE

/obj/effect/proc_holder/spell/self/findfamiliar/proc/finish_familiar_invitation(mob/living/carbon/user, mob/chosen, mob/living/simple_animal/pet/familiar/pet)
	if(!can_finish_summon(user) || !eligible_familiar_player(chosen) || get_familiar_for_summoner(user) != pet)
		return FALSE
	if(pet && (QDELETED(pet) || pet.stat == DEAD || pet.client || pet.mind || pet.familiar_summoner != user || !isturf(pet.loc)))
		to_chat(user, span_warning("My familiar must be alive and on the ground to awaken."))
		return FALSE
	var/turf/destination = pet ? get_turf(pet) : get_step(user, user.dir)
	if(!isopenturf(destination))
		to_chat(user, span_warning("There is not enough space to summon a familiar."))
		return FALSE
	var/client/volunteer = chosen.client
	var/datum/familiar_prefs/profile = volunteer.prefs.familiar_prefs
	var/form = pet?.type || profile.familiar_specie
	if(!GLOB.familiar_player_types[form])
		form = pick(GLOB.familiar_player_types)
	var/mob/living/carbon/human/species/familiar/awakened = awaken_familiar(chosen, destination, user, requested_form = form)
	if(!awakened)
		return FALSE
	if(pet)
		pet.stop_companion()
		qdel(pet)
	GLOB.familiar_queue -= volunteer
	if(volunteer)
		winset(volunteer, "Be a Familiar", "is-visible=false")
	to_chat(awakened, span_notice("You are [user.real_name]'s magical familiar, you are magically contracted to help them, yet you still have a self preservation instinct."))
	return TRUE

/// Moves a player into a new familiar built from their familiar preferences. Without a summoner it is a free familiar.
/proc/awaken_familiar(mob/chosen_one, turf/spawn_turf, mob/living/carbon/summoner, defer_client = FALSE, requested_form = null)
	if (!chosen_one || !spawn_turf)
		return null
	var/mob/notify = summoner || chosen_one

	var/from_lobby = isnewplayer(chosen_one)

	// Ensure the chosen one has a valid client and preferences
	var/client/client_ref = chosen_one.client
	if (!client_ref || !client_ref.prefs)
		to_chat(notify, span_warning("Familiar summoning failed: The target has no preferences or is invalid."))
		return null

	var/datum/familiar_prefs/prefs = client_ref.prefs.familiar_prefs
	if (!prefs || (!requested_form && !prefs.familiar_specie))
		to_chat(notify, span_warning("Familiar summoning failed: The target has no valid familiar form."))
		return null

	var/player_familiar_type = GLOB.familiar_player_types[requested_form || prefs.familiar_specie]
	if (!ispath(player_familiar_type, /mob/living/carbon/human/species/familiar))
		to_chat(notify, span_warning("Familiar summoning failed: The target has no valid familiar form."))
		return null

	if (!chosen_one.mind && !isobserver(chosen_one))
		to_chat(notify, span_warning("Familiar summoning failed: Target has no mind to transfer."))
		return null

	if (from_lobby)
		var/mob/dead/new_player/new_chosen = chosen_one
		new_chosen.close_spawn_windows()
		if (QDELETED(chosen_one) || chosen_one.client != client_ref || !chosen_one.mind)
			return null

	var/spawn_ckey = chosen_one.ckey
	var/mob/living/carbon/human/species/familiar/awakener = new player_familiar_type(spawn_turf)
	if (!awakener)
		to_chat(notify, span_warning("Familiar summoning failed: Could not create familiar."))
		return null

	client_ref.prefs.apply_saved_free_use(awakener)

	// Set summoner and name
	awakener.familiar_summoner = summoner
	if (!summoner)
		awakener.free_spawn_ckey = spawn_ckey
	awakener.fully_replace_character_name(null, prefs.familiar_name || GLOB.familiar_display_names[requested_form] || awakener.real_name)
	awakener.pref_base_name = awakener.real_name
	awakener.pronouns = prefs.familiar_pronouns
	awakener.add_atom_colour("#[prefs.familiar_color]", FIXED_COLOUR_PRIORITY)

	// Display summoning emote
	var/atom/emote_source = summoner || awakener
	emote_source.visible_message(span_notice("[awakener.summoning_emote]"))

	// Transfer player's mind to the familiar
	// Observers can have no mind or a link to a previous character. Start a fresh role.
	var/datum/mind/volunteer_mind = isobserver(chosen_one) ? new /datum/mind(chosen_one.key) : chosen_one.mind
	if (defer_client)
		volunteer_mind.active = FALSE
	volunteer_mind.transfer_to(awakener, !defer_client)
	var/datum/mind/mind_datum = awakener.mind
	if (!mind_datum)
		to_chat(notify, span_warning("Familiar summoning failed: Mind transfer failed."))
		qdel(awakener)
		return null
	if (summoner && awakener.buff_given)
		summoner.apply_status_effect(awakener.buff_given)
	awakener.apply_familiar_anatomy(prefs)
	awakener.apply_familiar_preferences(prefs)
	awakener.publish_roleplay_ad(FALSE)
	GLOB.actors_list["Wanderers"] += list("[awakener.mobid]" = "[awakener.real_name] as a Familiar<BR>")
	if (from_lobby && !defer_client)
		awakener.stop_sound_channel(CHANNEL_LOBBYMUSIC)

	// Clear existing spells, then grant familiar communication
	if (!defer_client)
		mind_datum.RemoveAllSpells()
	if(summoner)
		mind_datum.AddSpell(new /obj/effect/proc_holder/spell/self/message_summoner)
	if(summoner?.mind && !summoner.mind.has_spell(/obj/effect/proc_holder/spell/self/message_familiar))
		summoner.mind.AddSpell(new /obj/effect/proc_holder/spell/self/message_familiar)
	if(!summoner)
		grant_free_familiar_bond_spells(awakener)

	awakener.grant_awakening_abilities()

	// Statpacks build on the familiar type's own stats, and quirk spells are added after spell reset.
	var/datum/preferences/form_customization/form = client_ref.prefs.get_form_customization(/datum/preferences/form_customization/familiar)
	awakener.statpack = form.statpack
	awakener.statpack?.apply_to_human(awakener)
	if(!defer_client)
		awakener.finish_familiar_spawn()

	if (summoner)
		var/faction_to_add = "[summoner.mind.current.real_name]_faction" //Should stop necromancer's skellies from murdering the necromancer's pet.
		awakener.faction |= faction_to_add

	GLOB.character_ckey_list["[awakener.real_name] (familiar)"] = spawn_ckey

	// Admin/game logging
	if (summoner)
		log_game("[key_name(summoner)] has summoned [key_name(awakener)] as familiar '[awakener.name]' ([awakener.type]).")
	else
		log_game("[defer_client ? spawn_ckey : key_name(awakener)] has spawned as familiar '[awakener.name]' ([awakener.type]) without a summoner.")
	return awakener

/// Round-start familiars only have a client and a payer ckey after the lobby handoff.
/mob/living/carbon/human/species/familiar/proc/finish_familiar_spawn()
	if(form_customization_applied || !client?.prefs || !mind)
		return
	apply_form_customization_to_spawn()
	fill_starting_milk()
	mind.start_spawn_triumph_refund()
	// Familiars skip normal job equipment setup. Preserve an earlier character's credit on mind transfer.
	if(!GLOB.credits_icons[REF(mind)])
		add_credit()

/// Adds bonding actions to familiars that entered the round independently.
/proc/grant_free_familiar_bond_spells(mob/living/carbon/human/species/familiar/familiar)
	if(!familiar?.mind || !familiar.free_spawn_ckey)
		return
	if(!familiar.mind.has_spell(/obj/effect/proc_holder/spell/self/familiar_bond))
		familiar.mind.AddSpell(new /obj/effect/proc_holder/spell/self/familiar_bond)

/proc/get_familiar_carriage_spawn_turf()
	var/list/carriage_spawns = GLOB.jobspawn_overrides["Adventurer"]
	if (length(carriage_spawns))
		return get_turf(pick(carriage_spawns))
	return null

/// Collect the map's mana fountains once for the current batch of familiar spawns.
/proc/get_familiar_fountains()
	var/list/fountains = list()
	for (var/obj/structure/well/fountain/mana/fountain in world)
		if (isturf(fountain.loc))
			fountains += fountain
	return fountains

/// Finds an open tile near a random mana fountain, or null if there is no fountain with room around it.
/proc/get_familiar_fountain_spawn_turf(list/fountains)
	if (isnull(fountains))
		fountains = get_familiar_fountains()
	for (var/obj/structure/well/fountain/mana/fountain as anything in shuffle(fountains))
		if (QDELETED(fountain) || !isturf(fountain.loc) || !fountain.allow_familiar_spawns)
			continue
		var/list/candidates = list()
		for (var/turf/open/floor/candidate in orange(FAMILIAR_FOUNTAIN_SPAWN_RANGE, fountain))
			if (!candidate.is_blocked_turf(TRUE))
				candidates += candidate
		if (length(candidates))
			return pick(candidates)
	return null

/obj/effect/proc_holder/spell/self/message_familiar
	name = "Message Familiar"
	desc = "Whisper a message in your Familar's head."

/obj/effect/proc_holder/spell/self/message_familiar/cast(list/targets, mob/user)
	. = ..()
	var/mob/living/familiar
	for(var/mob/living/familiar_check in GLOB.player_list)
		if(get_familiar_summoner(familiar_check) == user)
			familiar = familiar_check
	if(!familiar || !familiar.mind)
		revert_cast()
		to_chat(user, "You cannot sense your familiar's mind.")
		return
	var/message = input(user, "You make a connection. What are you trying to say?")
	if(!arcane_speech_allowed(user, TRUE))
		if(!QDELETED(user))
			revert_cast(user)
		return FALSE
	if(!message)
		revert_cast()
		return
	to_chat_immediate(familiar, "Arcane whispers fill the back of my head, resolving into [user]'s voice: <font color=#7246ff>[message]</font>")
	user.visible_message("[user] mutters an incantation and their mouth briefly flashes white.")
	user.whisper(message)
	log_game("[key_name(user)] sent a message to [key_name(familiar)] with contents [message]")
	return TRUE

/obj/effect/proc_holder/spell/self/familiar_bond
	name = "Familiar Bond"
	desc = "Ask a nearby person to accept you as their familiar, or dissolve your current bond."

/obj/effect/proc_holder/spell/self/familiar_bond/cast(list/targets, mob/living/carbon/human/species/familiar/user)
	. = ..()
	if(QDELETED(user))
		return FALSE
	if(!user.free_spawn_ckey || user.stat == DEAD)
		to_chat(user, span_warning("Only a familiar who entered the world independently can form a bond this way."))
		revert_cast(user)
		return FALSE

	if(user.familiar_summoner)
		var/mob/living/carbon/human/summoner = user.familiar_summoner
		var/confirm_unbind = alert(user, "Do you want to end your bond with [summoner.real_name]?", "Familiar Bond", "Yes", "No")
		if(confirm_unbind != "Yes" || QDELETED(user) || QDELETED(summoner) || user.familiar_summoner != summoner)
			if(!QDELETED(user))
				revert_cast(user)
			return FALSE
		free_familiar(user, summoner)
		log_game("[key_name(user)] has ended their familiar bond with [key_name(summoner)].")
		return TRUE

	var/list/nearby_people = list()
	var/list/name_counts = list()
	for(var/mob/living/carbon/human/target in GLOB.player_list)
		if(target == user || !target.client || !target.mind || target.stat == DEAD)
			continue
		if(istype(target, /mob/living/carbon/human/species/familiar))
			continue
		if(target.z != user.z || get_dist(user, target) > 7 || get_familiar_for_summoner(target))
			continue
		nearby_people[avoid_assoc_duplicate_keys(target.real_name, name_counts)] = target

	if(!length(nearby_people))
		to_chat(user, span_notice("There is no eligible person nearby to bond with."))
		revert_cast(user)
		return FALSE

	var/selected_name = input(user, "Who do you want to ask for a familiar bond?") as null|anything in nearby_people
	if(!selected_name || QDELETED(user))
		if(!QDELETED(user))
			revert_cast(user)
		return FALSE

	var/mob/living/carbon/human/target = nearby_people[selected_name]
	if(!can_bind_familiar(user, target) || target.z != user.z || get_dist(user, target) > 7)
		to_chat(user, span_warning("That person is no longer available for a familiar bond."))
		revert_cast(user)
		return FALSE

	var/target_name = target.real_name
	switch(askuser(target, "[user.real_name] asks to become your familiar. Do you accept?", "Please answer in [DisplayTimeText(200)]!", "Yes", "No", StealFocus=0, Timeout=200))
		if(1)
			if(QDELETED(user) || !can_bind_familiar(user, target) || target.z != user.z || get_dist(user, target) > 7)
				if(!QDELETED(user))
					to_chat(user, span_warning("The bond could not be formed; one of you is no longer available."))
					revert_cast(user)
				return FALSE
			return bind_familiar_to_summoner(user, target)
		if(2)
			to_chat(user, span_notice("[target_name] declined your request."))
		else
			to_chat(user, span_notice("[target_name] did not answer in time."))
	revert_cast(user)
	return FALSE

/proc/revive_familiar(obj/item/natural/stone/magic_stone, mob/living/fam, mob/living/carbon/user)
	// Consume the stone
	to_chat(user, span_notice("You channel the stone's magic into [fam.name], reviving them!"))
	qdel(magic_stone)

	// Revive and fully heal the familiar
	fam.revive(full_heal = TRUE, admin_revive = TRUE)
	set_familiar_summoner(fam, user)
	fam.visible_message(span_notice("[fam.name] is restored to life by [user]'s magic!"))
	return TRUE
