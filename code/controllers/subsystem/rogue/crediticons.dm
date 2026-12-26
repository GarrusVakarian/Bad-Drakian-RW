/// These bodies live on the mob's base icon instead of the humanoid bodypart overlays.
/mob/living/carbon/human/proc/portrait_form()
	var/datum/species/species = dna?.species
	if(istype(species, /datum/species/gnoll) || istype(species, /datum/species/dragon) || istype(species, /datum/species/werewolf))
		return species.type
	if(istype(species, /datum/species/familiar) && istype(src, /mob/living/carbon/human/species/familiar))
		return species.type

/// Use the standing frame even when the subject is down. Skin armor also has a separate prone state.
/mob/living/carbon/human/proc/portrait_body()
	if(!portrait_form())
		return
	if(istype(dna.species, /datum/species/familiar))
		var/mob/living/carbon/human/species/familiar/familiar = src
		return familiar.familiar_portrait_body()
	if(!icon)
		return
	if(istype(dna.species, /datum/species/werewolf))
		return icon(icon, gender == MALE ? "wwolf_m" : "wwolf_f", SOUTH, 1)
	var/icon/body = icon(icon, dna.species.custom_base_icon, SOUTH, 1)
	if(skin_armor?.icon_state)
		body.Blend(icon(skin_armor.icon, skin_armor.icon_state, SOUTH, 1), ICON_OVERLAY)
	return body

/// Fit the upper half of the native body canvas into the existing 96x96 credits frame.
/proc/crop_credit_headshot(icon/source, mob/living/carbon/human/character)
	if(!source)
		return null
	// A small familiar may sit entirely below the midpoint of its sprite.
	if(istype(character, /mob/living/carbon/human/species/familiar) && istype(character.dna?.species, /datum/species/familiar))
		var/icon/fitted = fit_familiar_portrait(icon(source))
		fitted.Crop(1, -47, 96, 48)
		return fitted
	// Use the body's canvas, not flattened dimensions enlarged by equipment or effects.
	var/list/dimensions = character?.icon ? get_icon_dimensions(character.icon) : null
	var/body_width = dimensions?["width"] || 32
	var/body_height = dimensions?["height"] || 32
	var/left = 1
	var/bottom = FLOOR(body_height / 2, 1) + 1
	var/right = body_width
	var/top = body_height
	// Optional native-pixel rectangle for artwork whose face is outside the usual upper half.
	var/list/override = character?.dna?.species?.credits_portrait_crop
	if(islist(override) && length(override) == 4)
		var/valid_override = TRUE
		for(var/coordinate in override)
			if(!isnum(coordinate) || coordinate != round(coordinate))
				valid_override = FALSE
		if(valid_override && override[1] >= 1 && override[2] >= 1 && override[3] <= body_width && override[4] <= body_height && override[1] <= override[3] && override[2] <= override[4])
			left = override[1]
			bottom = override[2]
			right = override[3]
			top = override[4]
	var/icon/portrait = icon(source)
	portrait.Crop(left, bottom, right, top)
	var/crop_width = right - left + 1
	var/crop_height = top - bottom + 1
	var/scale = min(96 / crop_width, 48 / crop_height)
	var/fitted_width = max(1, round(crop_width * scale))
	var/fitted_height = max(1, round(crop_height * scale))
	portrait.Scale(fitted_width, fitted_height)
	var/offset_x = FLOOR((96 - fitted_width) / 2, 1)
	// Preserve aspect ratio, center horizontally, and leave room below for the labels.
	portrait.Crop(1 - offset_x, fitted_height - 95, 96 - offset_x, fitted_height)
	return portrait

// One worker owns generation and its completion-relative cooldown, including when idle.
SUBSYSTEM_DEF(crediticons)
	name = "crediticons"
	ss_flags = SS_NO_INIT | SS_NO_FIRE
	var/list/portrait_queue = list()
	var/worker_running = FALSE
	var/list/wanted_portraits = list()
	var/list/wanted_portrait_owners = list()
	var/list/wanted_portrait_queue = list()
	var/wanted_worker_running = FALSE

/datum/mind
	var/credits_manual_updates = 0
	var/credits_revision = 0
	var/datum/credit_portrait_request/credits_manual_pending
	var/datum/credit_portrait_request/credits_auto_pending

/datum/preferences
	var/credits_revision = 0

/mob/living/carbon/human
	var/credits_equipment_ready = FALSE
	var/credits_auto_complete = FALSE
	var/credits_setup_depth = 0

// Invalidate requests from an earlier loadout before equipment routines can sleep.
/mob/living/carbon/human/proc/begin_credits_setup()
	credits_equipment_ready = FALSE
	credits_auto_complete = FALSE
	if(mind)
		mind.credits_revision++

// Call only after all job/subclass/arrival equipment and preference equipment are ready.
/mob/living/carbon/human/proc/add_credit()
	credits_equipment_ready = TRUE
	if(!credits_setup_depth)
		return SScrediticons.queue_portrait(src)

/client/verb/set_credits_mugshot()
	set name = "Set Credits Mugshot"
	set category = "OOC"
	set desc = "Queue a credits portrait with your current equipment. Two successful updates per character per round."
	if(!ishuman(mob))
		to_chat(src, span_warning("You must be controlling a humanoid character to set a credits mugshot."))
		return
	SScrediticons.queue_portrait(mob, TRUE)

/datum/controller/subsystem/crediticons/proc/queue_portrait(mob/living/carbon/human/character, manual = FALSE)
	if(QDELETED(character) || !character.client?.prefs || !character.mind || character.mind.current != character)
		if(manual && character?.client)
			to_chat(character, span_warning("Your character is not available for a credits mugshot. No update was used."))
		return FALSE
	var/datum/mind/owner = character.mind
	if(!character.credits_equipment_ready || character.credits_setup_depth || character.advsetup)
		if(manual)
			to_chat(character, span_warning("Your equipment is still being prepared. Try Set Credits Mugshot after character setup finishes."))
		return FALSE
	if(manual)
		if(owner.credits_manual_updates >= 2)
			to_chat(character, span_warning("You have already used both credits mugshot updates for this character this round."))
			return FALSE
		if(owner.credits_manual_pending)
			to_chat(character, span_warning("Your credits mugshot update is already queued or generating."))
			return FALSE
		// Invalidate older automatic work before it can publish after a sleeping generator.
		owner.credits_revision++
	else if(character.credits_auto_complete || (owner.credits_auto_pending && owner.credits_auto_pending.valid()) || (owner.credits_manual_pending && owner.credits_manual_pending.valid()) || owner.credits_manual_updates)
		return FALSE
	var/datum/credit_portrait_request/request = new(character, manual)
	var/mind_id = REF(owner)
	for(var/previous_mind_id in GLOB.credits_icons.Copy())
		if(previous_mind_id != mind_id && GLOB.credits_icons[previous_mind_id]["character_id"] == request.character_id)
			GLOB.credits_icons -= previous_mind_id
	if(manual)
		owner.credits_manual_pending = request
		to_chat(character, span_notice("Credits mugshot update queued ([owner.credits_manual_updates]/2 successful updates used). Your equipment will be captured when generation starts."))
	else
		owner.credits_auto_pending = request
	portrait_queue += request
	if(!worker_running)
		worker_running = TRUE
		INVOKE_ASYNC(src, PROC_REF(run_queue))
	return TRUE

/datum/controller/subsystem/crediticons/proc/run_queue()
	while(length(portrait_queue))
		var/datum/credit_portrait_request/request = portrait_queue[1]
		portrait_queue.Cut(1, 2)
		if(request.valid())
			try
				request.generate()
			catch(var/exception/error)
				log_runtime("Credits portrait generation failed: [error]")
		request.finish()
		qdel(request)
		// This sleep starts AFTER generation returns, including all mannequin waits.
		// Keep ownership during cooldown so newly queued work cannot start another worker.
		sleep(5 SECONDS)
	worker_running = FALSE

/datum/credit_portrait_request
	var/mob/living/carbon/human/character
	var/datum/mind/owner
	var/client/player
	var/datum/preferences/preferences
	var/preference_slot
	var/preference_revision
	var/owner_revision
	var/character_name
	var/character_id
	var/role_title
	var/manual = FALSE
	var/invalidated = FALSE
	var/succeeded = FALSE

/datum/credit_portrait_request/New(mob/living/carbon/human/target, is_manual)
	. = ..()
	character = target
	owner = target.mind
	player = target.client
	preferences = player.prefs
	preference_slot = preferences.default_slot
	preference_revision = preferences.credits_revision
	owner_revision = owner.credits_revision
	character_name = target.real_name
	character_id = target.background_stat_identity || json_encode(list(player.ckey, character_name))
	// A familiar can share its player's previous character name on a new mind.
	if(istype(target, /mob/living/carbon/human/species/familiar))
		character_id = "familiar:[character_id]"
	role_title = target.get_role_title()
	manual = is_manual
	RegisterSignal(character, list(COMSIG_MOB_LOGOUT, COMSIG_MIND_TRANSFER, COMSIG_QDELETING), PROC_REF(invalidate))

/datum/credit_portrait_request/proc/invalidate()
	SIGNAL_HANDLER
	invalidated = TRUE

/datum/credit_portrait_request/proc/valid()
	if(invalidated || QDELETED(character) || QDELETED(owner) || !player || QDELETED(preferences))
		return FALSE
	if(character.client != player || player.mob != character || character.mind != owner || owner.current != character)
		return FALSE
	if(player.prefs != preferences || preferences.default_slot != preference_slot || preferences.credits_revision != preference_revision)
		return FALSE
	return owner.credits_revision == owner_revision && character.real_name == character_name && character.get_role_title() == role_title

/datum/credit_portrait_request/proc/generate()
	var/icon/portrait = character.portrait_body()
	if(!portrait)
		portrait = get_flat_human_icon(null, null, preferences, DUMMY_HUMAN_SLOT_MANIFEST, list(SOUTH), human_gear_override = character, copy_appearance = TRUE, hide_portrait_headgear = TRUE)
	if(!portrait || !valid())
		return
	portrait = crop_credit_headshot(portrait, character)
	if(!portrait)
		return
	var/credit_title = role_title
	if(!credit_title && istype(character, /mob/living/carbon/human/species/familiar))
		credit_title = "Familiar"
	GLOB.credits_icons[REF(owner)] = list("name" = character_name, "title" = credit_title, "icon" = portrait, "vc" = character.voice_color, "character_id" = character_id, "mob_id" = character.mobid, "portrait_form" = character.portrait_form())
	succeeded = TRUE
	if(manual)
		owner.credits_manual_updates++
	else
		character.credits_auto_complete = TRUE
	character.update_roleplay_ad_portrait()

/datum/credit_portrait_request/proc/finish()
	if(owner?.credits_manual_pending == src)
		owner.credits_manual_pending = null
	if(owner?.credits_auto_pending == src)
		owner.credits_auto_pending = null
	// Notify the original player's connection, never a new occupant of the body.
	if(manual && player)
		if(succeeded)
			to_chat(player, span_notice("Credits mugshot updated ([owner.credits_manual_updates]/2 successful updates used)."))
		else
			to_chat(player, span_warning("Credits mugshot update failed or was cancelled. Generation may have failed, or your character or preferences changed. No update was used; you may queue it again."))

/datum/credit_portrait_request/Destroy()
	if(character)
		UnregisterSignal(character, list(COMSIG_MOB_LOGOUT, COMSIG_MIND_TRANSFER, COMSIG_QDELETING))
	character = null
	owner = null
	player = null
	preferences = null
	return ..()

/datum/controller/subsystem/crediticons/proc/get_credit_icon(mob/living/carbon/human/target, crop_to_upper_half = FALSE, allow_disconnected = FALSE)
	if(!istype(target) || QDELETED(target) || !target.mind || (!allow_disconnected && !target.client))
		return null

	var/list/credit = GLOB.credits_icons[REF(target.mind)]
	if(!credit || credit["portrait_form"] != target.portrait_form() || (allow_disconnected && credit["name"] != target.real_name))
		return null

	if(credit["portrait_form"] && credit["mob_id"] != target.mobid)
		return null
	return portrait_from_credit(credit, crop_to_upper_half)

/datum/controller/subsystem/crediticons/proc/portrait_from_credit(list/credit, crop_to_upper_half)
	var/icon/credit_icon = credit["icon"]
	if(!isicon(credit_icon))
		return null

	if(crop_to_upper_half)
		var/icon/cropped_icon = icon(credit_icon)
		cropped_icon.Crop(1, 49, 96, 96)
		return cropped_icon

	return credit_icon

/// The Realm can reuse the same winner's portrait across multiple awards on one page.
/proc/get_realm_headshot_html(mob/living/carbon/human/target, list/page_portraits)
	if(!istype(target) || QDELETED(target))
		return ""
	if(target in page_portraits)
		return page_portraits[target]

	var/icon/headshot = get_realm_headshot(target)
	var/encoded = headshot ? icon2base64(headshot) : null
	var/html = encoded ? "<img src='data:image/png;base64,[encoded]' style='width:64px;height:32px;image-rendering:pixelated;' alt=''>" : ""
	page_portraits[target] = html
	return html

/proc/get_realm_headshot(mob/living/carbon/human/target)
	if(!istype(target) || QDELETED(target))
		return null
	var/icon/headshot = SScrediticons.get_credit_icon(target, crop_to_upper_half = TRUE, allow_disconnected = TRUE)
	if(realm_headshot_has_pixels(headshot))
		return headshot

	var/icon/body = target.portrait_body()
	if(body)
		headshot = crop_credit_headshot(body, target)
		headshot.Crop(1, 49, 96, 96)
		return headshot

	// Render a copy so invisibility and direction on the live character are untouched.
	var/image/portrait_appearance = image(target.icon)
	portrait_appearance.appearance = target.appearance
	portrait_appearance.dir = SOUTH
	portrait_appearance.alpha = 255
	headshot = crop_credit_headshot(getFlatIcon(portrait_appearance, SOUTH, no_anim = TRUE), target)
	if(!headshot)
		return null
	headshot.Crop(1, 49, 96, 96)
	return realm_headshot_has_pixels(headshot) ? headshot : null

/proc/realm_headshot_has_pixels(icon/portrait)
	if(!isicon(portrait))
		return FALSE
	var/width = portrait.Width()
	var/height = portrait.Height()
	for(var/y in 1 to height)
		for(var/x in 1 to width)
			if(portrait.GetPixel(x, y))
				return TRUE
	return FALSE
