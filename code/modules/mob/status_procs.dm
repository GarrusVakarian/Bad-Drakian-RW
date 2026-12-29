
//Here are the procs used to modify status effects of a mob.
//The effects include: stun, knockdown, unconscious, sleeping, resting, jitteriness, dizziness, ear damage,
// eye damage, eye_blind, eye_blurry, druggy, TRAIT_BLIND trait, and TRAIT_NEARSIGHT trait.

///Set the slowdown of a mob
/mob/proc/Slowdown(amount)
	return

///Set the jitter of a mob
/mob/proc/Jitter(amount)
	jitteriness = max(jitteriness,amount,0)

/**
 * Set the dizzyness of a mob to a passed in amount
 *
 * Except if dizziness is already higher in which case it does nothing
 */
/mob/proc/Dizzy(amount)
	dizziness = max(dizziness,amount,0)

///FOrce set the dizzyness of a mob
/mob/proc/set_dizziness(amount)
	dizziness = max(amount, 0)

///Blind a mobs eyes by amount
/mob/proc/blind_eyes(amount)
	adjust_blindness(amount)

/**
 * Adjust a mobs blindness by an amount
 *
 * Will apply the blind alerts if needed
 */
/mob/proc/adjust_blindness(amount)
	var/old_eye_blind = eye_blind
	eye_blind = max(0, eye_blind + amount)
	if(!old_eye_blind || !eye_blind && !HAS_TRAIT(src, TRAIT_BLIND))
		update_blindness()
/**
 * Force set the blindness of a mob to some level
 */
/mob/proc/set_blindness(amount)
	var/old_eye_blind = eye_blind
	eye_blind = max(amount, 0)
	if(!old_eye_blind || !eye_blind && !HAS_TRAIT(src, TRAIT_BLIND))
		update_blindness()

/// proc that adds and removes blindness overlays when necessary
/mob/proc/update_blindness()
	var/eyes_blinded = HAS_TRAIT(src, TRAIT_BLIND) || eye_blind
	// Those who already get by without sight lose nothing more when their eyes are covered or hurt.
	if(HAS_TRAIT(src, TRAIT_BLIND_SENSES))
		eyes_blinded = FALSE
	if(stat == UNCONSCIOUS || eyes_blinded) // UNCONSCIOUS or has blind trait, or has temporary blindness
		if(stat == CONSCIOUS)
//			throw_alert("blind", /atom/movable/screen/alert/blind)
			overlay_fullscreen("blind", /atom/movable/screen/fullscreen/blind)
		else
			overlay_fullscreen("blind", /atom/movable/screen/fullscreen/blackimageoverlay)
		// You are blind why should you be able to make out details like color, only shapes near you
//		add_client_colour(/datum/client_colour/monochrome/blind)
	else // CONSCIOUS no blind trait, no blindness
//		clear_alert("blind")
		clear_fullscreen("blind")
//		remove_client_colour(/datum/client_colour/monochrome/blind)
/**
 * Make the mobs vision blurry
 */
/mob/proc/blur_eyes(amount)
	if(amount > eye_blurry)
		set_blurriness(amount)

/mob/proc/psydo_nyte()
	sleep(2)
	overlay_fullscreen("LYVES", /atom/movable/screen/fullscreen/zezuspsyst)
	sleep(2)
	clear_fullscreen("LYVES")

/**
 * Adjust the current blurriness of the mobs vision by amount
 */
/mob/proc/adjust_blurriness(amount)
	set_blurriness(eye_blurry + amount)

/// Small changes in duration often produce exactly the same visible blur.
/mob/proc/eye_blur_size()
	return eye_blurry ? CLAMP(eye_blurry * 0.1, 0.6, 3) : 0

/mob/proc/set_blurriness(amount)
	var/old_size = eye_blur_size()
	eye_blurry = max(amount, 0)
	if(old_size != eye_blur_size())
		update_eye_blur()

/mob/proc/update_eye_blur()
	if(client)
		refresh_world_planes()

///Adjust the drugginess of a mob
/mob/proc/adjust_drugginess(amount)
	return

///Set the drugginess of a mob
/mob/proc/set_drugginess(amount)
	return

///Adjust the disgust level of a mob
/mob/proc/adjust_disgust(amount)
	return

///Set the disgust level of a mob
/mob/proc/set_disgust(amount)
	return

///Set the sunder level of a mob
/mob/proc/set_sunder(amount)
	return

///Adjust the body temperature of a mob, with min/max settings
/mob/proc/adjust_bodytemperature(amount,min_temp=0,max_temp=600)
	if(bodytemperature >= min_temp && bodytemperature <= max_temp)
		bodytemperature = CLAMP(bodytemperature + amount,min_temp,max_temp)
		var/mob/living/L = src

//non-small temperature changes apply a notice effect
		if(amount < -20)
			to_chat(src, span_notice("You feel yourself cooling down."))
		else if(L && amount > 20 && !L.on_fire)
			to_chat(src, span_notice("You feel yourself warming up."))
