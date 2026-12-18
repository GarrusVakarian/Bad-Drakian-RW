/datum/familiar_prefs
	/// Reference to our prefs
	var/datum/preferences/prefs
	var/familiar_name
	var/familiar_specie
	var/familiar_color = "FFFFFF" // Default color
	var/familiar_voice_color = "a0a0a0"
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

/datum/familiar_prefs/proc/get_champion_profile()
	return prefs?.gallery_form_owner(GALLERY_FORM_FAMILIAR)

/// A familiar needs a name, a description and a type before it can be queued or spawned.
/datum/familiar_prefs/proc/has_required_details()
	if(!familiar_name || !familiar_specie)
		return FALSE
	var/datum/champion_profile/profile = get_champion_profile()
	return length(profile ? profile.flavortext : familiar_flavortext) > 0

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

/// The uncolored type thumbnails are shared by every slot.
/datum/familiar_prefs/proc/get_familiar_type_previews(href)
	var/static/list/thumbnails = list()
	var/list/types = GLOB.familiar_types
	var/columns = CEILING(length(types) / 3, 1)
	var/list/page = list("<h3>Familiar type previews</h3><table style='width:100%; table-layout:fixed'><tr>")
	for(var/index in 1 to length(types))
		if(index > 1 && (index - 1) % columns == 0)
			page += "</tr><tr>"
		var/label = types[index]
		var/familiar_type = types[label]
		if(!thumbnails[familiar_type])
			var/icon/preview = get_familiar_preview_icon(familiar_type, single_frame = TRUE)
			if(preview)
				thumbnails[familiar_type] = "<img src='data:image/png;base64, [icon2base64(preview)]' width='48' height='48' alt='' style='image-rendering:pixelated; image-rendering:crisp-edges'><br>"
		var/current = familiar_type == familiar_specie ? " aria-current='true' style='font-weight:bold'" : ""
		page += "<td align='center' valign='top' style='word-wrap:break-word'><a href='[href];preference=familiar_specie;task=select_preview;type_name=[url_encode(label)]'[current]>[thumbnails[familiar_type] || ""][html_encode(label)]</a></td>"
	page += "</tr></table>"
	return page.Join()

/datum/familiar_prefs/proc/fam_show_ui(mob/user)
	var/client/client = user?.client || prefs?.parent
	if(client?.prefs != prefs || prefs?.familiar_prefs != src)
		return

	var/link = "?_src_=familiar_prefs;generation=[prefs.character_gallery_generation]"
	var/display_name = GLOB.familiar_display_names[familiar_specie] || "Select familiar type"
	var/name_label = html_encode(familiar_name || "Set name")
	var/static/list/pronoun_labels = list(HE_HIM = "He/Him", SHE_HER = "She/Her", THEY_THEM = "They/Them", IT_ITS = "It/Its")
	var/pronoun_label = pronoun_labels[familiar_pronouns] || "They/Them"
	var/list/page = list(
		"<table width='100%'><tr><td width='55%' valign='top'>",
		"<b>Name:</b> <a href='[link];preference=familiar_name;task=input'>[name_label]</a><br>",
		"<b>Pronouns:</b> <a href='[link];preference=familiar_pronouns;task=select'>[pronoun_label]</a><br>",
		"<b>Familiar type:</b> <a href='[link];preference=familiar_specie;task=select'>[html_encode(display_name)]</a><br>",
		"<b>Familiar color:</b> <a href='[link];preference=familiar_color;task=input' title='Familiar color'>[form_preferences_color_swatch(familiar_color)]</a><br>",
		"<b>Voice color:</b> <a href='[link];action=voice_color' title='Voice color'>[form_preferences_color_swatch(familiar_voice_color)]</a><br>",
	)
	page += form_anatomy_rows(genitals, "[link];action=choose_anatomy")

	page += "<br><a href='[link];action=character_customization'>Traits &amp; Loadout</a><br>"
	var/datum/preferences/form_customization/familiar/form = prefs.get_form_customization(/datum/preferences/form_customization/familiar)
	page += champion_profile_links("byond://?src=[REF(form)]", title = "Familiar Profile")

	page += "<h3>Play as Familiar</h3>"
	if(client in GLOB.familiar_queue)
		page += "<a href='[link];preference=familiar_queue;task=leave'>Leave Queue</a><br>"
	else
		page += "<a href='[link];preference=familiar_queue;task=join'>Queue Up</a><br>"
	if(isnewplayer(client.mob))
		var/mob/dead/new_player/player = client.mob
		if(player.familiar_spawn_at_carriage || length(GLOB.jobspawn_overrides["Adventurer"]))
			var/fountain_option = player.familiar_spawn_at_carriage ? "<a href='[link];preference=familiar_spawn_location;task=fountain'>Random Mana Fountain</a>" : "<b>Random Mana Fountain</b>"
			var/carriage_option = player.familiar_spawn_at_carriage ? "<b>Adventurer Carriage</b>" : "<a href='[link];preference=familiar_spawn_location;task=carriage'>Adventurer Carriage</a>"
			page += "Wild Familiar spawn location<br>[fountain_option] | [carriage_option]<br>"
		if(SSticker.IsRoundInProgress() && !SSticker.late_join_disabled)
			page += "<a href='[link];preference=familiar_spawn;task=spawn'>Spawn as Familiar</a><br>"
		else
			page += "<i>Spawning as a familiar is available once the round has started.</i><br>"

	page += "</td><td width='45%' valign='top' align='center'><b>Preview</b>[get_familiar_preview_html()]"
	if(familiar_specie)
		var/lore_blurb = GLOB.familiar_lore_blurbs[familiar_specie]
		if(lore_blurb)
			page += "<p><i><b>Lore inspiration:</b> [lore_blurb]</i></p>"
		var/list/ability_blurbs = GLOB.familiar_ability_blurbs[familiar_specie]
		if(length(ability_blurbs))
			page += "<div align='left'><b>Abilities:</b>"
			for(var/ability_name in ability_blurbs)
				page += "<details><summary>[ability_name]</summary><div>[ability_blurbs[ability_name]]</div></details>"
			page += "</div>"
		var/list/progression = get_familiar_progression(familiar_specie)
		var/bond_description = get_familiar_bond_description(familiar_specie)
		if(length(progression) || bond_description)
			page += "<div align='left'>"
			for(var/stage in progression)
				page += "<p><b>[stage]</b><br>[progression[stage]]</p>"
			if(bond_description)
				page += "<p><b>Summoner bond</b><br>[bond_description]</p>"
			page += "</div>"
	page += "</td></tr></table>"
	page += get_familiar_type_previews(link)
	show_form_preferences_window(client.mob, "Be a Familiar", "Familiar Character Customization", page, 700, 600)

/// Describe the bonuses from the original familiar bonds alongside their abilities.
/datum/familiar_prefs/proc/get_familiar_bond_description(mob/living/simple_animal/pet/familiar/familiar_type)
	var/static/list/bonuses = list(
		/datum/status_effect/buff/familiar/settled_weight = "+1 Strength",
		/datum/status_effect/buff/familiar/silver_glance = "+1 Perception",
		/datum/status_effect/buff/familiar/threaded_thoughts = "+1 Intelligence",
		/datum/status_effect/buff/familiar/quiet_resilience = "+1 Willpower",
		/datum/status_effect/buff/familiar/desert_bred_tenacity = "+1 Willpower",
		/datum/status_effect/buff/familiar/lightstep = "+1 Speed",
		/datum/status_effect/buff/familiar/soft_favor = "+1 Speed",
		/datum/status_effect/buff/familiar/burdened_coil = "+1 Strength",
		/datum/status_effect/buff/familiar/starseam = "+1 Perception and +1 Luck",
		/datum/status_effect/buff/familiar/steady_spark = "+1 Intelligence and +1 Constitution",
		/datum/status_effect/buff/familiar/subtle_slip = "+1 Speed",
		/datum/status_effect/buff/familiar/noticed_thought = "+1 Perception and +1 Intelligence",
		/datum/status_effect/buff/familiar/worn_stone = "+1 Strength",
	)
	var/datum/status_effect/buff/familiar/buff_type = initial(familiar_type.buff_given)
	if(!ispath(buff_type, /datum/status_effect/buff/familiar))
		return null
	var/bonus = bonuses[buff_type]
	if(bonus)
		return "Your summoner gains [bonus]."
	var/atom/movable/screen/alert/buff_alert = initial(buff_type.alert_type)
	var/list/ability_blurbs = GLOB.familiar_ability_blurbs[familiar_type]
	return ability_blurbs[initial(buff_alert.name)]

/// Player-facing progression shared by the setup window and the species picker.
/datum/familiar_prefs/proc/get_familiar_progression(mob/living/simple_animal/pet/familiar/familiar_type)
	if(familiar_type == /mob/living/simple_animal/pet/familiar/magicat)
		return list(
			"At awakening" = "Grasp of the Void draws loose items to you.",
			"First night" = "Penumbral Shroud hides you in shadow for 15 seconds.",
			"Second night" = "Aberrant Beam fires a bolt of void energy.",
		)
	var/plane = familiar_type == /mob/living/simple_animal/pet/familiar/bigdog ? "elemental" : initial(familiar_type.familiar_plane)
	switch(plane)
		if("fae")
			var/first_night = "Fey Shroud hides you for 15 seconds. Nature's Bounty draws crops and herbs from the ground."
			if(familiar_type == /mob/living/simple_animal/pet/familiar/whisper_stoat)
				first_night = "Nature's Bounty draws crops and herbs from the ground."
			return list(
				"At awakening" = "Flight and Grasp of Nature, which draws loose items to you.",
				"First night" = first_night,
				"Second night" = "Alchemical Stomach brews up to 90 drams. Alchemical Bite gives creatures up to five drams and fills or drains open containers in bulk.",
			)
		if("elemental")
			return list(
				"At awakening" = "Crafting skills and Create Stone.",
				"First night" = "Earthen Forge and Wall Forme let you become a tool or a wall.",
				"Second night" = "Greater Earthen Shaping conjures a tool or weapon at half durability.",
			)
		if("infernal")
			return list(
				"At awakening" = "Fire and lava immunity, cooking, Hearth Warmth, Incendiary Bite, and Arcyne Attunement to become a staff.",
				"First night" = "Hellfyre Wave sends a line of flame ahead of you.",
				"Second night" = "Infernal Surge sends flames around you.",
			)
	return null

/// List the spells a picker choice can unlock without creating an awakened mob.
/datum/familiar_prefs/proc/get_familiar_picker_kit(mob/living/simple_animal/pet/familiar/familiar_type)
	var/list/spells = list()
	if(familiar_type == /mob/living/simple_animal/pet/familiar/magicat)
		spells = list(
			/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void,
			/obj/effect/proc_holder/spell/self/fey_shroud/penumbral,
			/obj/effect/proc_holder/spell/invoked/projectile/aberrant_beam,
		)
	else
		var/plane = familiar_type == /mob/living/simple_animal/pet/familiar/bigdog ? "elemental" : initial(familiar_type.familiar_plane)
		switch(plane)
			if("fae")
				spells = list(
					/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
					/obj/effect/proc_holder/spell/self/natures_bounty,
					/obj/effect/proc_holder/spell/self/alchemical_stomach,
					/obj/effect/proc_holder/spell/invoked/alchemical_bite,
				)
				if(familiar_type != /mob/living/simple_animal/pet/familiar/whisper_stoat)
					spells.Insert(2, /obj/effect/proc_holder/spell/self/fey_shroud)
			if("elemental")
				spells = list(
					/obj/effect/proc_holder/spell/self/familiar_create_stone,
					/obj/effect/proc_holder/spell/self/planar_shape,
					/obj/effect/proc_holder/spell/self/planar_shape/wall,
					/obj/effect/proc_holder/spell/self/planar_shape/greater,
				)
			if("infernal")
				spells = list(
					/obj/effect/proc_holder/spell/self/infernal_warmth,
					/obj/effect/proc_holder/spell/invoked/incendiary_bite,
					/obj/effect/proc_holder/spell/self/planar_shape/infernal,
					/obj/effect/proc_holder/spell/self/infernal_flame,
					/obj/effect/proc_holder/spell/self/infernal_flame/surge,
				)
			if("void")
				spells = list(
					/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void,
					/obj/effect/proc_holder/spell/self/fey_shroud,
					/obj/effect/proc_holder/spell/invoked/projectile/aberrant_beam,
					/obj/effect/proc_holder/spell/self/familiar_create_stone,
					/obj/effect/proc_holder/spell/self/planar_shape/void,
				)
	var/list/abilities = list()
	for(var/obj/effect/proc_holder/spell/spell_type as anything in spells)
		abilities += initial(spell_type.name)
	if(familiar_type == /mob/living/simple_animal/pet/familiar/void_drakeling)
		abilities += "Flight"
	return abilities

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
		var/list/progression = get_familiar_progression(familiar_type)
		var/list/description_details = list()
		for(var/stage in progression)
			description_details += "[stage]: [progression[stage]]"
		if(familiar_type == /mob/living/simple_animal/pet/familiar/void_drakeling)
			description_details += list(
				"Consume: Feed on mindless familiars to absorb their essence.",
				"Fae essence: Flight, Grasp of the Void, and Fey Shroud.",
				"Infernal essence: Fire and lava immunity and Aberrant Beam.",
				"Elemental essence: +2 Constitution, Create Stone, and Void Forge.",
			)
		var/bond_description = get_familiar_bond_description(familiar_type)
		var/list/abilities = list()
		var/bond_name
		if(bond_description)
			var/datum/status_effect/buff/familiar/buff_type = initial(familiar_type.buff_given)
			var/atom/movable/screen/alert/buff_alert = initial(buff_type.alert_type)
			bond_name = buff_alert ? initial(buff_alert.name) : null
			var/bond_label = bond_name ? "Summoner bond ([bond_name])" : "Summoner bond"
			description_details += "[bond_label]: [bond_description]"
			abilities += "Summoner Bond"
		for(var/ability_name in ability_blurbs)
			if(ability_name != "Planar Abilities" && ability_name != bond_name)
				abilities |= ability_name
		abilities |= get_familiar_picker_kit(familiar_type)
		var/mob/living/carbon/human/species/familiar/player_type = GLOB.familiar_player_types[familiar_type]
		if(player_type && initial(player_type.flight_capable))
			abilities |= "Flight"
		details[name] = list(
			"description" = GLOB.familiar_lore_blurbs[familiar_type],
			"description_details" = jointext(description_details, "\n"),
			"thumbnail" = thumbnail,
			"subtitle" = jointext(abilities, ", "),
		)
	return details

/datum/familiar_prefs/proc/fam_process_link(mob/user, list/href_list)
	if(!prefs || user?.client?.prefs != prefs || prefs.familiar_prefs != src)
		return
	var/generation = text2num(href_list["generation"])
	if(isnull(generation) || generation != prefs.character_gallery_generation)
		fam_show_ui(user)
		return

	if(href_list["action"] == "character_customization")
		var/datum/preferences/form_customization/form = prefs.get_form_customization(/datum/preferences/form_customization/familiar)
		form.open_vices_menu(user)
		return

	if(href_list["action"] == "choose_anatomy")
		var/part = href_list["part"]
		if(!(part in genitals))
			return
		var/list/options = form_anatomy_options()
		var/selected = tgui_input_list(user, "Choose your familiar's anatomy.", "Familiar Character Customization", options, default = find_key_by_value(options, genitals[part]))
		if(!(selected in options) || user?.client?.prefs != prefs || prefs?.familiar_prefs != src || generation != prefs.character_gallery_generation)
			return
		genitals[part] = options[selected]
		if(!prefs.save_familiar_customization())
			to_chat(user, span_warning("Could not save familiar anatomy."))
		fam_show_ui(user)
		return

	if(href_list["action"] == "voice_color")
		var/selected = color_pick_sanitized(user, "Choose your familiar's voice color.", "Familiar Character Customization", "#[familiar_voice_color]")
		if(!selected || user?.client?.prefs != prefs || prefs?.familiar_prefs != src || generation != prefs.character_gallery_generation)
			return
		familiar_voice_color = sanitize_hexcolor(selected)
		if(!prefs.save_familiar_customization())
			to_chat(user, span_warning("Could not save familiar voice color."))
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
			var/list/options = GLOB.familiar_types
			var/previous_type = familiar_specie
			var/choice
			if(task == "select_preview")
				choice = href_list["type_name"]
			else
				options = sort_list(options)
				var/current_choice = find_key_by_value(options, previous_type)
				choice = tgui_input_list(user, "Select a Familiar type:", "Familiar Type", options, default = current_choice, strict_modern = TRUE, option_details = get_familiar_species_picker_details(options))
			if(QDELETED(src) || QDELETED(user) || !choosing_client || user.client != choosing_client || choosing_client.prefs != prefs || prefs.familiar_prefs != src || generation != prefs.character_gallery_generation || familiar_specie != previous_type)
				return
			if(!istext(choice) || !(choice in options))
				return
			familiar_specie = options[choice]
			to_chat(user, "<span class='notice'>Familiar type set to [html_encode(choice)]</span>")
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
	S["familiar_voice_color"] >> familiar_voice_color
	familiar_voice_color = sanitize_hexcolor(familiar_voice_color, 6, FALSE, "a0a0a0")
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
	for(var/part in genitals)
		genitals[part] = sanitize_form_anatomy(genitals[part])
	return TRUE

/datum/familiar_prefs/proc/save_familiar_prefs(savefile/S)
	if(istype(S))
		WRITE_FILE(S["familiar_name"] , familiar_name)
		WRITE_FILE(S["familiar_voice_color"], familiar_voice_color)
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


