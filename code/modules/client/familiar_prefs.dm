/datum/familiar_prefs
	/// Reference to our prefs
	var/datum/preferences/prefs
	var/familiar_name
	var/familiar_specie
	var/familiar_color = "FFFFFF" // Default color
	var/familiar_headshot_link
	var/familiar_flavortext
	var/familiar_flavortext_display
	var/familiar_ooc
	var/familiar_ooc_notes
	var/familiar_ooc_notes_display
	var/familiar_ooc_extra
	var/familiar_ooc_extra_link
	var/nsfwflavortext
	var/erpprefs
	var/rumour
	var/noble_gossip
	var/familiar_pronouns = THEY_THEM // Default pronouns
	var/list/genitals = list(
		"penis" = FALSE,
		"vagina" = FALSE,
		"breasts" = FALSE
	)

/datum/familiar_prefs/New(datum/preferences/passed_prefs)
	. = ..()
	prefs = passed_prefs

/// A familiar needs a name, a description and a type before it can be queued or spawned.
/datum/familiar_prefs/proc/has_required_details()
	return familiar_name && familiar_flavortext && familiar_specie

/datum/familiar_prefs/proc/has_valid_spawn_profile()
	return has_required_details() && ispath(GLOB.familiar_player_types[familiar_specie], /mob/living/carbon/human/species/familiar)

/// Why this player can't spawn as a familiar right now, or null if they can. Spawning is only for lobby players once the round is running.
/datum/familiar_prefs/proc/get_free_spawn_block_reason(mob/user)
	if (!isnewplayer(user) || !user.client)
		return "I can only spawn as a familiar from the lobby."
	var/mob/dead/new_player/player = user
	if (!player.mind || player.spawning || player.latejoin_in_progress)
		return "I am already joining the round."
	if (!SSticker.IsRoundInProgress())
		return "I can only spawn as a familiar once the round has started."
	if (SSticker.late_join_disabled)
		return "Joining the round is currently disabled."
	if (!has_required_details())
		return "I must set my Familiar's name, description, and type before I can spawn."
	if (!has_valid_spawn_profile())
		return "My familiar type is no longer available. Please choose another."
	var/datum/job/familiar_job = SSjob.GetJob(ROLE_WILD_FAMILIAR)
	if (!familiar_job || familiar_job.current_positions >= familiar_job.total_positions)
		return "All Wild Familiar slots are filled."
	for (var/mob/living/carbon/human/species/familiar/existing in GLOB.alive_mob_list)
		if (existing.free_spawn_ckey == user.ckey && existing.stat != DEAD)
			return "I already have a living familiar."
	return null

/// Lets a lobby player enter the round directly as their familiar at their selected spawn location.
/datum/familiar_prefs/proc/spawn_as_familiar(mob/user)
	var/block_reason = get_free_spawn_block_reason(user)
	if (block_reason)
		to_chat(user, span_warning(block_reason))
		return FALSE
	var/mob/dead/new_player/player = user
	var/spawn_at_carriage = player.familiar_spawn_at_carriage
	var/destination = spawn_at_carriage ? "at the adventurer carriage" : "beside a random mana fountain"
	var/confirm = alert(user, "Enter the world as [familiar_name] [destination]? You will leave the lobby.", "Spawn as Familiar", "Yes", "No")
	if (confirm != "Yes")
		return FALSE

	block_reason = get_free_spawn_block_reason(user)
	if (block_reason)
		to_chat(user, span_warning(block_reason))
		return FALSE
	var/turf/spawn_turf = spawn_at_carriage ? get_familiar_carriage_spawn_turf() : get_familiar_fountain_spawn_turf()
	if (!spawn_turf)
		to_chat(user, span_warning(spawn_at_carriage ? "The adventurer carriage spawn is unavailable." : "There is no open space beside a mana fountain."))
		return FALSE

	var/client/spawning_client = user.client
	var/datum/job/familiar_job = SSjob.GetJob(ROLE_WILD_FAMILIAR)
	// Reserve the slot before closing windows. Round-start assignments already reserve a slot.
	familiar_job.current_positions++
	if (!awaken_familiar(user, spawn_turf))
		familiar_job.current_positions--
		return FALSE
	winset(spawning_client, "Be a Familiar", "is-visible=false")
	GLOB.familiar_queue -= spawning_client
	return TRUE

/// Render the same sprite for the species picker and the larger character preview.
/proc/get_familiar_preview_icon(familiar_type, tint, single_frame = FALSE)
	var/preview_state
	var/preview_alpha = 255
	var/preview_icon = 'icons/roguetown/mob/familiars.dmi'
	switch(familiar_type)
		if(/mob/living/simple_animal/pet/familiar/pondstone_toad)
			preview_state = "pondstone"
		if(/mob/living/simple_animal/pet/familiar/mist_lynx)
			preview_state = "mist"
			preview_alpha = 150
		if(/mob/living/simple_animal/pet/familiar/rune_rat)
			preview_state = "runerat"
		if(/mob/living/simple_animal/pet/familiar/vaporroot_wisp)
			preview_state = "vaporroot"
			preview_alpha = 150
		if(/mob/living/simple_animal/pet/familiar/ashcoiler)
			preview_state = "ashcoiler"
		if(/mob/living/simple_animal/pet/familiar/glimmer_hare)
			preview_state = "glimmer"
			preview_alpha = 150
		if(/mob/living/simple_animal/pet/familiar/hollow_antlerling)
			preview_state = "antlerling"
		if(/mob/living/simple_animal/pet/familiar/gravemoss_serpent)
			preview_state = "gravemoss"
		if(/mob/living/simple_animal/pet/familiar/starfield_crow)
			preview_state = "crow_flying"
		if(/mob/living/simple_animal/pet/familiar/emberdrake)
			preview_state = "emberdrake"
		if(/mob/living/simple_animal/pet/familiar/ripplefox)
			preview_state = "ripple"
		if(/mob/living/simple_animal/pet/familiar/whisper_stoat)
			preview_state = "whisper"
		if(/mob/living/simple_animal/pet/familiar/thornback_turtle)
			preview_state = "thornback"
		if(/mob/living/simple_animal/pet/familiar/cerberus)
			preview_state = "cerberus"
		if(/mob/living/simple_animal/pet/familiar/imp)
			preview_state = "imp"
		if(/mob/living/simple_animal/pet/familiar/bigdog)
			preview_state = "bigdog"
		if(/mob/living/simple_animal/pet/familiar/magicat)
			preview_state = "cat"
			preview_icon = 'icons/roguetown/topadd/takyon/Cat.dmi'
		if(/mob/living/simple_animal/pet/familiar/sprite)
			preview_state = "sprite"
			preview_icon = 'icons/roguetown/mob/ochre_familiars.dmi'
		if(/mob/living/simple_animal/pet/familiar/hellhound)
			preview_state = "hellhound"
			preview_icon = 'icons/roguetown/mob/ochre_familiars.dmi'
		if(/mob/living/simple_animal/pet/familiar/warden)
			preview_state = "warden"
			preview_icon = 'icons/roguetown/mob/ochre_familiars.dmi'
		if(/mob/living/simple_animal/pet/familiar/void_drakeling)
			preview_state = "drakeling"
			preview_icon = 'icons/roguetown/mob/ochre_familiars.dmi'
		if(/mob/living/simple_animal/pet/familiar/brass_thrum)
			preview_state = "drone_clock"
			preview_icon = 'icons/mob/drone.dmi'
		if(/mob/living/simple_animal/pet/familiar/gemspire_beetle)
			preview_state = "drone_gem"
			preview_icon = 'icons/mob/drone.dmi'
		if(/mob/living/simple_animal/pet/familiar/infernal_armour)
			preview_state = "infernal_armour"
			preview_icon = 'icons/roguetown/mob/ochre_familiars.dmi'
		if(/mob/living/simple_animal/pet/familiar/infernal_blade)
			preview_state = "infernal_blade"
			preview_icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	if(!preview_state)
		return null

	if(single_frame)
		// Animated states can also have moving frames. Use the first idle frame for thumbnails.
		preview_icon = icon(preview_icon, preview_state, SOUTH, 1, FALSE)
		preview_state = ""
	var/image/preview = image(preview_icon, null, preview_state)
	preview.alpha = preview_alpha
	preview.color = tint
	return getFlatIcon(preview, no_anim = TRUE)

/datum/familiar_prefs/proc/get_familiar_preview_html()
	var/icon/flat_preview = get_familiar_preview_icon(familiar_specie, "#[familiar_color]")
	if(!flat_preview)
		return ""
	flat_preview.Scale(flat_preview.Width() * 4, flat_preview.Height() * 4)
	return "<div align='center'><img src='data:image/png;base64, [icon2base64(flat_preview)]' width='256px' height='256px' style='image-rendering: pixelated; image-rendering: crisp-edges;'></div>"

/datum/familiar_prefs/proc/fam_show_ui(mob/user)
	var/client/client = user?.client || prefs?.parent
	if (!client)
		return

	var/list/dat = list()
	dat += "<table width='100%'><tr><td width='55%' valign='top'>"
		// --- Familiar species display using mapping ---
	if (familiar_specie && GLOB.familiar_display_names[familiar_specie])
		var/specie_type = GLOB.familiar_display_names[familiar_specie] ? GLOB.familiar_display_names[familiar_specie] : "Unknown Species"
		dat += "<div align='center'><font size=4 color='#bbbbbb'>[specie_type]</font></div>"

	dat += "<br><b>Familiar Name:</b> <a href='?_src_=familiar_prefs;preference=familiar_name;task=input'>[familiar_name] (Set name)</a>"

	// --- Pronoun selection ---
	var/list/pronoun_display = list(
		HE_HIM = "he/him",
		SHE_HER = "she/her",
		THEY_THEM = "they/them",
		IT_ITS = "it/its"
	)
	var/selected_pronoun = pronoun_display[familiar_pronouns] ? pronoun_display[familiar_pronouns] : "they/them"
	dat += "<br><b>Pronouns:</b> <a href='?_src_=familiar_prefs;preference=familiar_pronouns;task=select'>[selected_pronoun]</a>"

	dat += "<br><b>Familiar Headshot:</b> <a href='?_src_=familiar_prefs;preference=familiar_headshot;task=input'>Change</a>"
	if (familiar_headshot_link)
		dat += "<br><img src='[familiar_headshot_link]' width='100px' height='100px'>"

	dat += "<br><b>Flavortext:</b> <a href='?_src_=familiar_prefs;preference=formathelp;task=input'>(?)</a> <a href='?_src_=familiar_prefs;preference=familiar_flavortext;task=input'>Change</a>"

	dat += "<br><b>NSFW Flavortext:</b> <a href='?_src_=familiar_prefs;preference=formathelp;task=input'>(?)</a> <a href='?_src_=familiar_prefs;preference=familiar_nsfwflavortext;task=input'>Change</a>"

	dat += "<br><b>OOC Notes:</b> <a href='?_src_=familiar_prefs;preference=formathelp;task=input'>(?)</a> <a href='?_src_=familiar_prefs;preference=familiar_ooc_notes;task=input'>Change</a>"

	dat += "<br><b>ERP Preferences:</b> <a href='?_src_=familiar_prefs;preference=formathelp;task=input'>(?)</a> <a href='?_src_=familiar_prefs;preference=familiar_erpprefs;task=input'>Change</a>"

	dat += "<br><b>Rumours & Noble Gossip:</b> <a href='?_src_=familiar_prefs;preference=familiar_rumour;task=input'>Set Rumours</a> <a href='?_src_=familiar_prefs;preference=familiar_gossip;task=input'>Set Gossip</a>"

	dat += "<br><b>Familiar OOC Extra:</b> <a href='?_src_=familiar_prefs;preference=formathelp;task=input'>(?)</a> <a href='?_src_=familiar_prefs;preference=familiar_ooc_extra;task=input'>Change</a>"

	var/display_name = "None selected"
	var/list/all_types = GLOB.familiar_types
	for (var/name in all_types)
		if (all_types[name] == familiar_specie)
			display_name = name
			break
	dat += "<br><b>Selected Familiar Type:</b> <a href='?_src_=familiar_prefs;preference=familiar_specie;task=select'>[display_name]</a>"
	dat += "<br><b>Genitals:</b><br>"
	var/list/genital_options = list(
		"Penis" = "penis",
		"Vagina" = "vagina",
		"Breasts" = "breasts"
	)
	for (var/genital_label in genital_options)
		var/genital_id = genital_options[genital_label]
		var/status = genitals[genital_id] ? "Yes" : "No"
		var/toggle_action = genitals[genital_id] ? "disable" : "enable"
		dat += "&nbsp;&nbsp;[genital_label]: [status] "
		dat += "<a href='?_src_=familiar_prefs;action=toggle_genital;genital=[genital_id];toggle=[toggle_action]'>[toggle_action == "enable" ? "Enable" : "Disable"]</a><br>"
	dat += "<br><b>Familiar Color:</b> <span style='border: 1px solid #161616; background-color: #[familiar_color];'>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</span> <a href='?_src_=familiar_prefs;preference=familiar_color;task=input'>Change</a>"
	if (familiar_specie)
		var/lore_blurb = GLOB.familiar_lore_blurbs[familiar_specie]
		if (lore_blurb)
			dat += "<br><i><b>Lore inspiration:</b> [lore_blurb]</i>"

		var/list/ability_blurbs = GLOB.familiar_ability_blurbs[familiar_specie]
		if (ability_blurbs)
			dat += "<br><b>Abilities:</b>"
			for (var/ability_name in ability_blurbs)
				dat += "<details><summary>[ability_name]</summary><div>[ability_blurbs[ability_name]]</div></details>"

	if (client in GLOB.familiar_queue)
		dat += "<br><a href='?_src_=familiar_prefs;preference=familiar_queue;task=leave'>Leave Queue</a>"
	else
		dat += "<br><a href='?_src_=familiar_prefs;preference=familiar_queue;task=join'>Queue Up</a>"

	if (isnewplayer(client.mob))
		var/mob/dead/new_player/player = client.mob
		if (player.familiar_spawn_at_carriage || length(GLOB.jobspawn_overrides["Adventurer"]))
			var/fountain_option = player.familiar_spawn_at_carriage ? "<a href='?_src_=familiar_prefs;preference=familiar_spawn_location;task=fountain'>Random Mana Fountain</a>" : "<b>Random Mana Fountain</b>"
			var/carriage_option = player.familiar_spawn_at_carriage ? "<b>Adventurer Carriage</b>" : "<a href='?_src_=familiar_prefs;preference=familiar_spawn_location;task=carriage'>Adventurer Carriage</a>"
			dat += "<br>Wild Familiar spawn location<br>[fountain_option] | [carriage_option]"
		if (SSticker.IsRoundInProgress() && !SSticker.late_join_disabled)
			dat += "<br><a href='?_src_=familiar_prefs;preference=familiar_spawn;task=spawn'>Spawn as Familiar</a>"
		else
			dat += "<br><i>Spawning as a familiar is available once the round has started.</i>"

	
	dat += "</td><td width='45%' valign='top' align='center'><b>Preview</b>[get_familiar_preview_html()]</td></tr></table>"
	var/datum/browser/popup = new(client?.mob, "Be a Familiar", "<center>Be a Familiar</center>", 700, 500)
	popup.set_window_options("can_close=1")
	popup.set_content(dat.Join())
	popup.open()

/// The picker displays the default sprites. Cache these at native resolution by species.
/datum/familiar_prefs/proc/get_familiar_species_picker_details(list/options)
	var/static/list/thumbnail_cache = list()
	var/list/details = list()
	for(var/name in options)
		var/mob/living/simple_animal/pet/familiar/familiar_type = options[name]
		var/thumbnail = thumbnail_cache[familiar_type]
		if(isnull(thumbnail))
			var/icon/preview = get_familiar_preview_icon(familiar_type, single_frame = TRUE)
			thumbnail = preview ? icon2base64(preview) : ""
			thumbnail_cache[familiar_type] = thumbnail
		var/list/ability_blurbs = GLOB.familiar_ability_blurbs[familiar_type]
		var/list/abilities = list()
		var/datum/status_effect/buff/familiar/buff_type = initial(familiar_type.buff_given)
		var/atom/movable/screen/alert/buff_alert = buff_type ? initial(buff_type.alert_type) : null
		for(var/ability_name in ability_blurbs)
			if(ability_name == "Planar Abilities")
				abilities += ability_blurbs[ability_name]
			else if(buff_alert && ability_name == initial(buff_alert.name))
				abilities += "[ability_name]: [ability_blurbs[ability_name]]"
			else
				abilities += ability_name
		if(initial(familiar_type.flight_capable))
			abilities |= "Flight"
		details[name] = list(
			"description" = GLOB.familiar_lore_blurbs[familiar_type],
			"thumbnail" = thumbnail,
			"subtitle" = jointext(abilities, " · "),
		)
	return details

/datum/familiar_prefs/proc/fam_process_link(mob/user, list/href_list)
	if(!user)
		return

	if(href_list["action"] == "toggle_genital")
		var/genital = href_list["genital"]
		var/toggle = href_list["toggle"]
		if((genital in genitals) && (toggle in list("enable", "disable")))
			genitals[genital] = (toggle == "enable")
			fam_show_ui(user)
		return

	var/task = href_list["task"]

	switch(href_list["preference"])
		if("familiar_name")
			var/new_name = input(user, "Choose your Familiar character's name:", "Identity") as text|null
			if(new_name)
				new_name = reject_bad_name(new_name)
				if(new_name)
					familiar_name = new_name
					to_chat(user, "<span class='notice'>Familiar name set to [new_name].</span>")
				else
					to_chat(user, "<font color='red'>Invalid name. Your name should be at least 2 and at most [MAX_NAME_LEN] characters long. It may only contain the characters A-Z, a-z, -, ', . and ,.</font>")
				
		if ("familiar_pronouns")
			var/list/pronoun_options = list(
				"he/him" = HE_HIM,
				"she/her" = SHE_HER,
				"they/them" = THEY_THEM,
				"it/its" = IT_ITS
			)
			var/choice = input(user, "Select your familiar's pronouns:", "Pronouns") as null|anything in pronoun_options
			if(choice)
				familiar_pronouns = pronoun_options[choice]
				to_chat(user, "<span class='notice'>Familiar pronouns set to [choice].</span>")
		
		if ("familiar_color")
			var/new_color = color_pick_sanitized(user, "Choose your familiar's color:", "Familiar Preference", "#[familiar_color]")
			if(new_color)
				familiar_color = sanitize_hexcolor(new_color)
				to_chat(user, "<span class='notice'>Familiar color updated.</span>")

		if("familiar_headshot")
			to_chat(user, "<span class='notice'>Please use a relatively SFW image of the head and shoulder area to maintain immersion level. <b>Do not use a real life photo or unserious images.</b></span>")
			to_chat(user, "<span class='notice'>Ensure it's a direct image link. The photo will be resized to 325x325 pixels.</span>")
			var/new_headshot_link = tgui_input_text(user, "Input the headshot link (https, hosts: gyazo, discord, lensdump, imgbox, catbox, imgbb, filegarden):", "Headshot", familiar_headshot_link, encode = FALSE)
			if(new_headshot_link == null)
				return
			if(new_headshot_link == "")
				familiar_headshot_link = null
				fam_show_ui(user)
				return
			if(!valid_headshot_link(user, new_headshot_link))
				familiar_headshot_link = null
				fam_show_ui(user)
				return
			familiar_headshot_link = new_headshot_link
			to_chat(user, "<span class='notice'>Successfully updated Familiar headshot picture</span>")
			log_game("[user] has set their Familiar Headshot image to '[familiar_headshot_link]'.")

		if("familiar_flavortext")
			to_chat(user, "<span class='notice'>["<span class='bold'>Flavortext should not include nonphysical nonsensory attributes such as backstory or the character's internal thoughts.</span>"]</span>")
			var/new_flavortext = tgui_input_text(user, "Input your familiar character description:", "Flavortext", familiar_flavortext, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_flavortext == null)
				return
			if(new_flavortext == "")
				familiar_flavortext = null
				familiar_flavortext_display = null
				fam_show_ui(user)
				return
			familiar_flavortext = new_flavortext
			var/ft = html_encode(parsemarkdown_basic(familiar_flavortext))
			ft = replacetext(ft, "\n", "<BR>")
			familiar_flavortext_display = ft
			to_chat(user, "<span class='notice'>Successfully updated familiar flavortext</span>")
			log_game("[user] has set their familiar flavortext'.")

		if("familiar_ooc_notes")
			to_chat(user, "<span class='notice'>["<span class='bold'>OOC notes should be used for roleplay hooks and general information about your character.</span>"]</span>")
			var/new_ooc_notes = tgui_input_text(user, "Input your OOC preferences:", "OOC notes", familiar_ooc_notes, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_ooc_notes == null)
				return
			if(new_ooc_notes == "")
				familiar_ooc_notes = null
				familiar_ooc_notes_display = null
				fam_show_ui(user)
				return
			familiar_ooc_notes = new_ooc_notes
			var/ooc = html_encode(parsemarkdown_basic(familiar_ooc_notes))
			ooc = replacetext(ooc, "\n", "<BR>")
			familiar_ooc_notes_display = ooc
			to_chat(user, "<span class='notice'>Successfully updated familiar OOC notes.</span>")
			log_game("[user] has set their familiar OOC notes'.")

		if("familiar_ooc_extra")
			to_chat(user, "<span class='notice'>Add a link to an mp3, mp4, or jpg/png (catbox, discord, etc).</span>")
			to_chat(user, "<span class='notice'>Videos are resized to ~300x300. Abuse = ban.</span>")
			to_chat(user, "<font color='#d6d6d6'>Leave a single space to delete it.</font>")
			var/link = tgui_input_text(user, "Input the accessory link (https)", "Familiar OOC Extra", familiar_ooc_extra_link, encode = FALSE)
			if(link == null)
				return
			if(link == "")
				link = null
				fam_show_ui(user)
				return
			if(link == " ")
				familiar_ooc_extra = null
				familiar_ooc_extra_link = null
				to_chat(user, "<span class='notice'>Successfully deleted Familiar OOC Extra.</span>")
				fam_show_ui(user)
				return
			var/static/list/valid_ext = list("jpg", "jpeg", "png", "gif", "mp4", "mp3")
			if(!valid_headshot_link(user, link, FALSE, valid_ext))
				link = null
				fam_show_ui(user)
				return
			familiar_ooc_extra_link = link
			var/ext = LOWER_TEXT(splittext(link, ".")[length(splittext(link, "."))])
			var/info
			switch(ext)
				if("jpg", "jpeg", "png", "gif")
					familiar_ooc_extra = "<div align='center'><br><img src='[link]'/></div>"
					info = "an embedded image."
				if("mp4")
					familiar_ooc_extra = "<div align='center'><br><video width='288' height='288' controls><source src='[link]' type='video/mp4'></video></div>"
					info = "a video."
				if("mp3")
					familiar_ooc_extra = "<div align='center'><br><audio controls><source src='[link]' type='audio/mp3'>Your browser does not support the audio element.</audio></div>"
					info = "embedded audio."
			to_chat(user, "<span class='notice'>Successfully updated Familiar OOC Extra with [info]</span>")
			log_game("[user] has set their Familiar OOC Extra to '[link]'.")

		if("familiar_nsfwflavortext")
			to_chat(user, "<span class='notice'>["<span class='bold'>NSFW Flavortext can be used for setting things like body descriptions and other physical details that may be conisdered explicit.</span>"]</span>")
			to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear.</font>")
			var/new_nsfwflavortext = tgui_input_text(user, "Input your Familiar character description:", "NSFW Flavortext", nsfwflavortext, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_nsfwflavortext == null)
				return
			nsfwflavortext = length(new_nsfwflavortext) ? new_nsfwflavortext : null
			to_chat(user, span_notice("Successfully updated familiar NSFW flavortext."))
			log_game("[user] has set their familiar NSFW flavortext.")

		if("familiar_erpprefs")
			to_chat(user, "<span class='notice'>["<span class='bold'>Erotic Roleplay preferences. If you put 'anything goes' or 'no limits' here, do not be surprised if people take you up on it.</span>"]</span>")
			to_chat(user, "<font color = '#d6d6d6'>Leave blank to clear.</font>")
			var/new_erpprefs = tgui_input_text(user, "Input your preferences:", "ERP Preferences", erpprefs, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_erpprefs == null)
				return
			erpprefs = length(new_erpprefs) ? new_erpprefs : null
			to_chat(user, span_notice("Successfully updated familiar ERP preferences."))
			log_game("[user] has set their familiar ERP preferences.")

		if("familiar_rumour")
			to_chat(user, span_notice("Rumours are things others might know, or think they know about you. They don't have to be precise, or even true.\n<b>Avoid explicit bodily descriptions.</b>"))
			var/new_rumour = tgui_input_text(user, "Input rumours about your familiar: (400 Character Limit)", "Rumours", rumour, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_rumour == null)
				return
			if(length(new_rumour) > 400)
				to_chat(user, span_warning("Rumours cannot exceed 400 characters."))
			else
				rumour = length(new_rumour) ? new_rumour : null
				to_chat(user, span_notice("Successfully updated familiar rumours."))
				log_game("[user] has set their familiar's rumour.")

		if("familiar_gossip")
			to_chat(user, span_notice("Gossip is only known in Noble circles. It doesn't have to be precise or true.\n<b>Avoid explicit bodily descriptions.</b>"))
			var/new_gossip = tgui_input_text(user, "Input noble gossip about your familiar: (400 Character Limit)", "Noble Gossip", noble_gossip, multiline = TRUE, encode = FALSE, bigmodal = TRUE)
			if(new_gossip == null)
				return
			if(length(new_gossip) > 400)
				to_chat(user, span_warning("Gossip cannot exceed 400 characters."))
			else
				noble_gossip = length(new_gossip) ? new_gossip : null
				to_chat(user, span_notice("Successfully updated familiar noble gossip."))
				log_game("[user] has set their familiar's noble gossip.")

		if ("familiar_queue")
			if (task == "join")
				var/datum/preferences/prefs = user?.client?.prefs
				var/datum/familiar_prefs/fam_pref = prefs?.familiar_prefs
				
				if (!fam_pref)
					to_chat(user, "<span class='warning'>Familiar preferences are not initialized.</span>")
					return

				if (!fam_pref.has_required_details())
					to_chat(user, "<span class='warning'>You must set your Familiar's name, description, and type before joining the queue.</span>")
					return

				if (!(user.client in GLOB.familiar_queue))
					GLOB.familiar_queue += user.client
					to_chat(user, "<span class='notice'>You have been added to the Familiar queue.</span>")

			else if (task == "leave")
				if (user.client in GLOB.familiar_queue)
					GLOB.familiar_queue -= user.client
					to_chat(user, "<span class='notice'>You have been removed from the Familiar queue.</span>")

		if ("familiar_specie")
			var/client/choosing_client = user.client
			if(!choosing_client || choosing_client.prefs?.familiar_prefs != src)
				return
			var/list/options = sort_list(GLOB.familiar_types)
			var/previous_type = familiar_specie
			var/current_choice
			for(var/name in options)
				if(options[name] == previous_type)
					current_choice = name
					break
			var/choice = tgui_input_list(user, "Select a Familiar type:", "Familiar Type", options, default = current_choice, strict_modern = TRUE, option_details = get_familiar_species_picker_details(options))
			if(QDELETED(src) || QDELETED(user) || !choosing_client || user.client != choosing_client || choosing_client.prefs?.familiar_prefs != src || familiar_specie != previous_type)
				return
			if(!istext(choice) || !(choice in options))
				return
			familiar_specie = options[choice]
			to_chat(user, "<span class='notice'>Familiar type set to [choice]</span>")
			log_game("[user] has set familiar type to [choice]")

		if ("familiar_spawn_location")
			if (isnewplayer(user) && (task in list("fountain", "carriage")))
				var/mob/dead/new_player/player = user
				if (!player.spawning && !player.latejoin_in_progress)
					player.familiar_spawn_at_carriage = task == "carriage" && length(GLOB.jobspawn_overrides["Adventurer"])

		if ("familiar_spawn")
			if (task == "spawn" && spawn_as_familiar(user))
				return

	if(user.client)
		fam_show_ui(user)

/datum/familiar_prefs/proc/load_familiar_prefs(savefile/S)
	S["familiar_name"]					>> familiar_name
	S["familiar_pronouns"]				>> familiar_pronouns
	S["familiar_specie"]				>> familiar_specie
	S["familiar_color"]					>> familiar_color
	familiar_color = sanitize_hexcolor(familiar_color, 6, FALSE, "FFFFFF") // Saves from before the colour option have none
	S["familiar_headshot_link"]			>> familiar_headshot_link
	S["familiar_flavortext"]			>> familiar_flavortext
	S["familiar_ooc_notes"]				>> familiar_ooc_notes
	if(familiar_flavortext)
		familiar_flavortext_display = replacetext(html_encode(parsemarkdown_basic(familiar_flavortext)), "\n", "<BR>")
	if(familiar_ooc_notes)
		familiar_ooc_notes_display = replacetext(html_encode(parsemarkdown_basic(familiar_ooc_notes)), "\n", "<BR>")
	S["familiar_ooc_extra"]				>> familiar_ooc_extra
	S["familiar_ooc_extra_link"]		>> familiar_ooc_extra_link
	S["familiar_nsfwflavortext"]		>> nsfwflavortext
	S["familiar_erpprefs"]				>> erpprefs
	S["familiar_rumour"]				>> rumour
	S["familiar_noble_gossip"]			>> noble_gossip
	S["familiar_genitals_penis"]		>> genitals["penis"]
	S["familiar_genitals_vagina"]		>> genitals["vagina"]
	S["familiar_genitals_breasts"]		>> genitals["breasts"]
	genitals["penis"] = !!genitals["penis"]
	genitals["vagina"] = !!genitals["vagina"]
	genitals["breasts"] = !!genitals["breasts"]
	return TRUE

/datum/familiar_prefs/proc/save_familiar_prefs(savefile/S)
	if(istype(S))
		WRITE_FILE(S["familiar_name"] , familiar_name)
		WRITE_FILE(S["familiar_pronouns"] , familiar_pronouns)
		WRITE_FILE(S["familiar_specie"] , familiar_specie)
		WRITE_FILE(S["familiar_color"] , familiar_color)	
		WRITE_FILE(S["familiar_headshot_link"] , familiar_headshot_link)
		WRITE_FILE(S["familiar_flavortext"] , familiar_flavortext)
		WRITE_FILE(S["familiar_ooc_notes"] , familiar_ooc_notes)
		WRITE_FILE(S["familiar_ooc_extra"] , familiar_ooc_extra)
		WRITE_FILE(S["familiar_ooc_extra_link"] , familiar_ooc_extra_link)
		WRITE_FILE(S["familiar_nsfwflavortext"] , nsfwflavortext)
		WRITE_FILE(S["familiar_erpprefs"] , erpprefs)
		WRITE_FILE(S["familiar_rumour"] , rumour)
		WRITE_FILE(S["familiar_noble_gossip"] , noble_gossip)
		WRITE_FILE(S["familiar_genitals_penis"] , genitals["penis"])
		WRITE_FILE(S["familiar_genitals_vagina"] , genitals["vagina"])
		WRITE_FILE(S["familiar_genitals_breasts"] , genitals["breasts"])
	return TRUE


