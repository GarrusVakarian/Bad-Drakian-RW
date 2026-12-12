/mob/var/tmp/busy_summoning_familiar = FALSE

/obj/effect/proc_holder/spell/self/findfamiliar
	name = "Find Familiar"
	desc = "Summon a loyal magical companion to aid you in your adventures. Reusing the spell with an active familiar can awaken its sentience.\n\
	It may be cheaper to craft a scroll, rather than learning this traditionally."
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

	// Check if user already has a familiar (non-sentient or player-controlled)
	for (var/mob/living/fam in GLOB.alive_mob_list + GLOB.dead_mob_list)
		if (get_familiar_summoner(fam) == user)
			if(fam.stat == DEAD)
				var/choice = input(user, "Your familiar is dead. What do you want to do?") as null|anything in list("Revive with magic stone", "Free them")
				if(!arcane_speech_allowed(user, TRUE))
					if(!QDELETED(user))
						user.busy_summoning_familiar = FALSE
						revert_cast(user)
					return FALSE
				if(choice == "Revive with magic stone")
					to_chat(user, span_notice("You will need a magical stone in your active hand to attempt resurrection."))
					var/obj/item/natural/stone/magic_stone = user.get_active_held_item()
					if(!istype(magic_stone, /obj/item/natural/stone) || magic_stone.magic_power < 1)
						to_chat(user, span_warning("You need to be holding a magical stone in your active hand!"))
						user.busy_summoning_familiar = FALSE
						revert_cast()
						return FALSE
					else
						revive_familiar(magic_stone, fam, user)
						user.busy_summoning_familiar = FALSE
						return TRUE
				else if(choice == "Free them")
					free_familiar(fam, user)
					if(!fam?.mind)
						log_game("[key_name(user)] has released their familiar: [fam.name] ([fam.type])")
					else
						log_game("[key_name(user)] released sentient familiar [key_name(fam)] ([fam.type])")
					user.busy_summoning_familiar = FALSE
					revert_cast()
					return FALSE
				else // Cancel
					user.busy_summoning_familiar = FALSE
					revert_cast()
					return FALSE
			else
				var/choice = input(user, "You already have a familiar. Do you want to free them?") as null|anything in list("Yes", "No")
				if(!arcane_speech_allowed(user, TRUE))
					if(!QDELETED(user))
						user.busy_summoning_familiar = FALSE
						revert_cast(user)
					return FALSE
				if (choice != "Yes")
					user.busy_summoning_familiar = FALSE
					revert_cast()
					return FALSE
				free_familiar(fam, user)
				if(!fam?.mind)
					log_game("[key_name(user)] has released their familiar: [fam.name] ([fam.type])")
				else
					log_game("[key_name(user)] released sentient familiar [key_name(fam)] ([fam.type])")
				user.busy_summoning_familiar = FALSE
				revert_cast()
				return FALSE

	// Check for valid spawn turf before spawning familiar
	var/turf/spawn_turf = get_step(user, user.dir)
	if (!isturf(spawn_turf) || !isopenturf(spawn_turf))
		to_chat(user, span_warning("There is not enough space to summon your familiar."))
		revert_cast()
		user.busy_summoning_familiar = FALSE
		return FALSE

	// Ask how the user wants to summon
	var/path_choice = input(user, "How do you want to summon your familiar?") as null|anything in list(
		"Summon from registered familiars",
		"Summon a non-sentient familiar"
	)

	if (path_choice == "Summon from registered familiars")
		var/list/candidates = list()

		// Build list of valid candidate clients
		for (var/client/c_client in GLOB.familiar_queue)
			var/datum/familiar_prefs/pref = c_client.prefs?.familiar_prefs
			if (pref && familiars)
				for (var/fam_type in familiars)
					if (ispath(pref.familiar_specie, familiars[fam_type]))
						candidates += c_client
						break

		if (!candidates.len)
			to_chat(user, span_notice("There is no familiar candidate you could summon."))
			user.busy_summoning_familiar = FALSE
			revert_cast()
			return FALSE

		while (TRUE)
			var/list/name_map = list()
			for (var/client/c_candidate in candidates)
				var/datum/familiar_prefs/pref = c_candidate.prefs?.familiar_prefs
				if (pref?.familiar_name)
					name_map[pref.familiar_name] = list("client" = c_candidate, "pref" = pref)

			var/choice = input(user, "Choose a registered familiar to inspect:") as null|anything in name_map
			if (!choice)
				user.busy_summoning_familiar = FALSE
				revert_cast()
				return FALSE

			var/entry = name_map[choice]
			var/client/target = entry["client"]
			var/datum/familiar_prefs/pref = entry["pref"]

			if (!pref)
				to_chat(user, span_warning("That familiar is no longer available."))
				GLOB.familiar_queue -= target
				continue

			show_familiar_preview(user, pref)

			var/confirm = input(user, "Summon this familiar?") as null|anything in list("Yes", "No")
			if (confirm != "Yes")
				winset(user.client, "Familiar Inspect", "is-visible=false")
				continue

			// Check that target is valid
			if (!target || (!isobserver(target.mob) && !isnewplayer(target.mob)))
				to_chat(user, span_warning("That familiar is no longer available."))
				user.busy_summoning_familiar = FALSE
				GLOB.familiar_queue -= target
				revert_cast()
				return FALSE

			switch(askuser(target.mob, "[user.real_name] is trying to summon you as a familiar. Do you accept?", "Please answer in [DisplayTimeText(200)]!", "Yes", "No", StealFocus=0, Timeout=200))
				if(1)
					if(!arcane_speech_allowed(user, TRUE))
						if(!QDELETED(user))
							user.busy_summoning_familiar = FALSE
							revert_cast(user)
						return FALSE
					to_chat(target.mob, span_notice("You are [user.real_name]'s magical familiar, you are magically contracted to help them, yet you still have a self preservation instinct."))
					GLOB.familiar_queue -= target
					spawn_familiar_for_player(target.mob, user)
					log_game("[user.ckey] summoned [pref.familiar_name] ([pref.familiar_specie]) controlled by [target.ckey]")
					if(target && target.mob)
						winset(target.mob, "Be a Familiar", "is-visible=false")
					user.busy_summoning_familiar = FALSE
					return TRUE
				if(2)
					to_chat(target.mob, span_notice("Choice registered: No."))
					to_chat(user, span_notice("The familiar resisted your summon."))
					user.busy_summoning_familiar = FALSE
					revert_cast()
					return FALSE
				else
					to_chat(user, span_notice("The familiar took too long to answer your summon, the magic is spent."))
					user.busy_summoning_familiar = FALSE
					revert_cast()
					return FALSE
//BD, Reenabled, cause fun
	if(path_choice == "Summon a non-sentient familiar")
		// Non-sentient familiar summoning
		var/familiarchoice = input("Choose your familiar", "Available familiars") as anything in familiars
		if(!arcane_speech_allowed(user, TRUE))
			if(!QDELETED(user))
				user.busy_summoning_familiar = FALSE
				revert_cast(user)
			return FALSE
		var/mob/living/simple_animal/pet/familiar/familiar_type = familiars[familiarchoice]
		var/mob/living/simple_animal/pet/familiar/fam = new familiar_type(spawn_turf)
		fam.familiar_summoner = user
		user.visible_message(span_notice("[fam.summoning_emote]"))
		fam.fully_replace_character_name(null, "[user.real_name]'s familiar")
		var/faction_to_add = "[user.mind.current.real_name]_faction" //Should stop necromancer's skellies from murdering the necromancer's pet.
		fam.faction |= faction_to_add
		log_game("[key_name(user)] summoned non-sentient familiar of type [familiar_type]")
		user.busy_summoning_familiar = FALSE
		return TRUE
	else
		user.busy_summoning_familiar = FALSE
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


/proc/spawn_familiar_for_player(mob/chosen_one, mob/living/carbon/user)
	if (!chosen_one || !user)
		return
	awaken_familiar(chosen_one, get_step(user, user.dir), user)

/// Moves a player into a new familiar built from their familiar preferences. Without a summoner it is a free familiar.
/proc/awaken_familiar(mob/chosen_one, turf/spawn_turf, mob/living/carbon/summoner, defer_client = FALSE)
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
	if (!prefs || !prefs.familiar_specie)
		to_chat(notify, span_warning("Familiar summoning failed: The target has no valid familiar form."))
		return null

	var/player_familiar_type = GLOB.familiar_player_types[prefs.familiar_specie]
	if (!ispath(player_familiar_type, /mob/living/carbon/human/species/familiar))
		to_chat(notify, span_warning("Familiar summoning failed: The target has no valid familiar form."))
		return null

	if (!chosen_one.mind)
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

	// Set summoner and name
	awakener.familiar_summoner = summoner
	if (!summoner)
		awakener.free_spawn_ckey = spawn_ckey
	awakener.fully_replace_character_name(null, prefs.familiar_name)
	awakener.pref_base_name = awakener.real_name
	awakener.pronouns = prefs.familiar_pronouns
	awakener.add_atom_colour("#[prefs.familiar_color]", FIXED_COLOUR_PRIORITY)

	// Display summoning emote
	var/atom/emote_source = summoner || awakener
	emote_source.visible_message(span_notice("[awakener.summoning_emote]"))

	// Apply summoner's familiar buff
	if (summoner && awakener.buff_given)
		summoner.apply_status_effect(awakener.buff_given)

	// Transfer player's mind to the familiar
	if (defer_client)
		chosen_one.mind.active = FALSE
	chosen_one.mind.transfer_to(awakener, !defer_client)
	var/datum/mind/mind_datum = awakener.mind
	if (!mind_datum)
		to_chat(notify, span_warning("Familiar summoning failed: Mind transfer failed."))
		qdel(awakener)
		return null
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

	if(istype(awakener, /mob/living/carbon/human/species/familiar/planar/elemental))
		var/mob/living/carbon/human/species/familiar/planar/elemental/elemental = awakener
		elemental.grant_crafting_skills()
	if(istype(awakener, /mob/living/carbon/human/species/familiar/planar/sprite))
		awakener.adjust_skillrank_up_to(/datum/skill/craft/alchemy, SKILL_LEVEL_APPRENTICE)

	// Add familiar's inherent spells
	var/mob/living/carbon/human/species/familiar/planar/planar = istype(awakener, /mob/living/carbon/human/species/familiar/planar) ? awakener : null
	if (awakener.inherent_spell)
		for (var/spell_path in awakener.inherent_spell)
			if (ispath(spell_path))
				var/obj/effect/proc_holder/spell/spell_instance = new spell_path
				if (spell_instance)
					if(planar)
						planar.grant_planar_spell(spell_instance)
					else
						mind_datum.AddSpell(spell_instance)

	// Statpacks build on the familiar type's own stats, and quirk spells are added after spell reset.
	var/datum/preferences/form_customization/form = client_ref.prefs.get_form_customization(/datum/preferences/form_customization/familiar)
	awakener.statpack = form.statpack
	awakener.statpack?.apply_to_human(awakener)
	awakener.apply_form_customization_to_spawn()
	awakener.fill_starting_milk()
	mind_datum.start_spawn_triumph_refund()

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
	for(var/mob/living/carbon/human/target in GLOB.player_list)
		if(target == user || !target.client || !target.mind || target.stat == DEAD)
			continue
		if(istype(target, /mob/living/carbon/human/species/familiar))
			continue
		if(target.z != user.z || get_dist(user, target) > 7 || get_familiar_for_summoner(target))
			continue
		nearby_people["[target.real_name] ([target.ckey])"] = target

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
