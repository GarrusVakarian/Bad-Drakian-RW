
	//The mob should have a gender you want before running this proc. Will run fine without H
/datum/preferences/proc/random_character(gender_override, antag_override = FALSE, ft_reset = TRUE)
	if(!pref_species)
		random_species()
	real_name = pref_species.random_name(gender,1)
	if(gender_override)
		gender = gender_override
	else
		gender = pick(MALE,FEMALE)
	age = AGE_ADULT
	var/list/skins = pref_species.get_skin_list()
	skin_tone = skins[pick(skins)]
	eye_color = random_eye_color()
	if(ft_reset)
		slot_randomized = TRUE
		antagonist_secrets = null
		antagonist_secret_edit_revision++
		reset_gallery_links()
		flavortext = null
		nsfwflavortext = null
		ooc_extra_img = null
		ooc_extra_img_link = null
		ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
		nsfw_ooc_extra_img = null
		nsfw_ooc_extra_img_link = null
		nsfw_ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
		erpprefs = null
		ooc_notes = null
		ooc_extra = null
		song_title = null
		song_artist = null
		headshot_link = null
		reset_gallery_frame(src)
		headshot_frame_chat = FALSE
		image_backdrop = GALLERY_BACKDROP_TAVERN
		img_gallery = null
		nsfw_img_gallery = null
	features = pref_species.get_random_features()
	body_markings = pref_species.get_random_body_markings(features)
	accessory = "Nothing"
	bark_id = pick(GLOB.bark_random_list)
	bark_pitch = BARK_PITCH_RAND(gender)
	bark_variance = BARK_VARIANCE_RAND
	reset_all_customizer_accessory_colors()
	randomize_all_customizer_accessories()
	refresh_character_gallery()

/datum/preferences/proc/random_species()
	var/random_species_type = GLOB.species_list[pick(get_selectable_species())]
	pref_species = new random_species_type
	if(randomise[RANDOM_NAME])
		real_name = pref_species.random_name(gender,1)
	set_new_race(new random_species_type)

/// Use the first saved class when multiple classes have the same highest priority.
/datum/preferences/proc/get_highest_priority_job()
	var/datum/job/preferred_job
	var/highest_priority = 0
	for(var/job in job_preferences)
		if(job_preferences[job] <= highest_priority)
			continue
		var/datum/job/candidate = SSjob.GetJob(job)
		if(candidate)
			preferred_job = candidate
			highest_priority = job_preferences[job]
	return preferred_job

/datum/preferences
	/// Visual customization multiplier used for the last prepared character preview.
	var/last_preview_customization_scale = 1

/datum/preferences/proc/has_giant_virtue()
	return istype(virtue, /datum/virtue/size/giant) || (istype(statpack, /datum/statpack/wildcard/virtuous) && istype(virtuetwo, /datum/virtue/size/giant))

/datum/preferences/proc/get_preview_customization_scale()
	var/giant = has_giant_virtue()
	if(giant || has_quirk(/datum/quirk/largeframe))
		return GLOB.frame_scales[effective_frame_size(frame_size, giant)]
	return 1

/// Selection changes, presets and undo/redo all return through the customization menu.
/datum/preferences/proc/refresh_customization_size_preview()
	if(get_preview_customization_scale() == last_preview_customization_scale)
		return FALSE
	update_preview_icon()
	return TRUE

/// Apply the same visual transform as Giant/Large Frame to a fresh appearance only.
/// Do not modify the shared mannequin or run customization gameplay effects here.
/datum/preferences/proc/apply_preview_customization_size(mutable_appearance/preview_appearance, multiplier)
	if(!preview_appearance || multiplier == 1)
		return
	var/matrix/sized_transform = matrix(preview_appearance.transform)
	sized_transform.Scale(multiplier, multiplier)
	sized_transform.Translate(0, (multiplier - 1) * 16)
	preview_appearance.transform = sized_transform

/datum/preferences/proc/update_preview_icon(jobOnly = FALSE)
	set waitfor = 0
	clear_hair_preview_cache()
	var/client/viewer = parent
	if(!viewer || viewer.is_new_player())
		return
	if(!Master?.current_runlevel || SSatoms.initialized != INITIALIZATION_INNEW_REGULAR)
		viewer.set_character_preview_loading(TRUE)
		do
			sleep(1 SECONDS)
			if(QDELETED(src) || QDELETED(viewer) || parent != viewer)
				return
		while(!Master?.current_runlevel || SSatoms.initialized != INITIALIZATION_INNEW_REGULAR)
//	last_preview_update = world.time
	// Set up the dummy for its photoshoot
	var/datum/job/previewJob = get_highest_priority_job()
	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	var/mutable_appearance/preview_appearance
	var/preview_applied_center_offset = 0
	var/preview_applied_center_offset_y = 0
	var/preview_body_size = BODY_SIZE_NORMAL
	try
		// The shared mannequin can still have a fitted limb from a previous character.
		for(var/obj/item/bodypart/limb as anything in mannequin.bodyparts.Copy())
			if(!limb.is_organic_limb() && (limb.body_zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)))
				var/zone = limb.body_zone
				if(limb.drop_limb(TRUE))
					qdel(limb)
					mannequin.regenerate_limb(zone)
		copy_to(mannequin, 1, TRUE, TRUE)

		if(jobOnly && previewJob)
			mannequin.job = previewJob.title
			previewJob.equip(mannequin, TRUE, preference_source = parent)

		if(preview_subclass && !jobOnly && previewJob)
			testing("previewjob")
			mannequin.job = previewJob.title
			mannequin.patron = selected_patron
			preview_subclass.equipme(mannequin, dummy = TRUE)

		if(mannequin.resting)
			mannequin.set_resting(FALSE)
		mannequin.regenerate_clothes()
		for(var/pass in 1 to 3)
			if(!mannequin.pending_icon_updates)
				break
			mannequin.process_pending_icon_updates()
		mannequin.body_overlay_cache_key = null
		mannequin.update_hair()
		apply_preview_erect_state_to_mannequin(mannequin)
		preview_appearance = new /mutable_appearance(mannequin)
		var/customization_scale = get_preview_customization_scale()
		apply_preview_customization_size(preview_appearance, customization_scale)
		last_preview_customization_scale = customization_scale
		preview_applied_center_offset = mannequin.dna.current_body_center_offset
		preview_applied_center_offset_y = mannequin.dna.current_body_center_offset_y
		preview_body_size = mannequin.dna.current_body_size
	catch(var/exception/error)
		unset_busy_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
		throw error
	unset_busy_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	// Release the shared mannequin before touching a client that may have disconnected.
	if(parent == viewer)
		viewer?.show_character_previews(preview_appearance, preview_applied_center_offset, preview_applied_center_offset_y, preview_body_size)

/datum/preferences/proc/apply_preview_erect_state_to_mannequin(mob/living/carbon/human/mannequin)
	if(!mannequin)
		return
	// The oviduct reads the dummy's arousal controller, even when it has no penis.
	if(mannequin.sexcon)
		switch(preview_erect_state)
			if(ERECT_STATE_HARD)
				mannequin.sexcon.manual_arousal = SEX_MANUAL_AROUSAL_FULL
			if(ERECT_STATE_PARTIAL)
				mannequin.sexcon.manual_arousal = SEX_MANUAL_AROUSAL_PARTIAL
			else
				mannequin.sexcon.manual_arousal = SEX_MANUAL_AROUSAL_UNAROUSED
	var/obj/item/organ/penis/preview_penis = mannequin.getorganslot(ORGAN_SLOT_PENIS)
	if(preview_penis)
		preview_penis.erect_state = preview_erect_state
	mannequin.update_body_parts(TRUE)

/datum/preferences/proc/spec_check(mob/user)
	if(!istype(pref_species))
		return FALSE
	if(!(pref_species.name in get_selectable_species()))
		return FALSE
	if(!pref_species.check_roundstart_eligible())
		return FALSE
	if(user && (pref_species.patreon_req > user.patreonlevel()))
		return FALSE
	return TRUE

/mob/proc/patreonlevel()
	if(client)
		return client.patreonlevel()
