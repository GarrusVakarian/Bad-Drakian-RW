/datum/emote/living/carbon
	mob_type_allowed_typecache = list(/mob/living/carbon)

/datum/emote/living/carbon/deathgurgle
	key = "deathgurgle"
	key_third_person = ""
	emote_type = EMOTE_AUDIBLE
	only_forced_audio = TRUE
	vary = TRUE
	message = "gasps out their last breath."
	message_simple =  "falls limp."
	stat_allowed = UNCONSCIOUS
	mob_type_ignore_stat_typecache = list(/mob/living/carbon/human)

/datum/emote/living/carbon/airguitar
	key = "airguitar"
	message = "strums an invisible lute."
	restraint_check = TRUE

/mob/living/carbon/human/verb/emote_airguitar()
	set name = "Air Guitar"
	set category = "Emotes"

	emote("airguitar", intentional = TRUE)

/datum/emote/living/carbon/blink
	key = "blink"
	key_third_person = "blinks"
	message = "blinks."

/datum/emote/living/carbon/blink_r
	key = "rblink"
	key_third_person = "blink_r" // Legacy key used by NPCs.
	message = "blinks rapidly."

/mob/living/carbon/human/verb/emote_blink_r()
	set name = "Rapid Blink"
	set category = "Emotes"

	emote("rblink", intentional = TRUE)

/datum/emote/living/carbon/clap
	key = "clap"
	key_third_person = "claps"
	message = "claps."
	muzzle_ignore = TRUE
	restraint_check = TRUE
	emote_type = EMOTE_AUDIBLE
	vary = TRUE

/mob/living/carbon/human/verb/emote_clap()
	set name = "Clap"
	set category = "Noises"

	emote("clap", intentional = TRUE)

/datum/emote/living/carbon/slowclap
	key = "slowclap"
	key_third_person = "claps"
	message = "claps slowly."
	muzzle_ignore = TRUE
	restraint_check = TRUE
	emote_type = EMOTE_AUDIBLE

/mob/living/carbon/human/verb/emote_slowclap()
	set name = "Slow clap"
	set category = "Noises"

	emote("slowclap", intentional = TRUE)

/datum/emote/living/carbon/clap1
	key = "clap1"
	key_third_person = "claps"
	message = "claps their hands together."
	emote_type = EMOTE_AUDIBLE
	muzzle_ignore = TRUE
	restraint_check = TRUE

/mob/living/carbon/human/verb/emote_clap1()
	set name = "Clap once"
	set category = "Noises"

	emote("clap1", intentional = TRUE)

/datum/emote/living/carbon/mumble
	key = "mumble"
	key_third_person = "mumbles"
	message = "mumbles."
	emote_type = EMOTE_AUDIBLE
	stat_allowed = SOFT_CRIT

/mob/living/carbon/human/verb/emote_mumble()
	set name = "Mumble"
	set category = "Noises"

	emote("mumble", intentional = TRUE)

/datum/emote/living/carbon/muffled_speech
	key = "muffled_speech"
	message = "makes a muffled noise."
	emote_type = EMOTE_AUDIBLE
	stat_allowed = SOFT_CRIT
	only_forced_audio = TRUE

/datum/emote/living/moan
	key = "moan"
	key_third_person = "moans"
	message = "moans."
	message_mime = "appears to moan!"
	emote_type = EMOTE_AUDIBLE

/mob/living/carbon/human/verb/emote_moan()
	set name = "Moan"
	set category = "Noises"

	emote("moan")

/datum/emote/living/carbon/sign/select_param(mob/user, params)
	. = ..()
	if(!isnum(text2num(params)))
		return message

/mob/living/carbon/human/verb/emote_signal()
	set name = "Signal"
	set category = "Emotes"

	if(!client || emote_target_picker_open || world.time < next_emote)
		return
	var/client/chooser = client
	var/static/list/counts = list("1", "2", "3", "4", "5", "6", "7", "8", "9", "10")
	emote_target_picker_open = TRUE
	var/count = tgui_input_list(src, "How many fingers?", "Signal", counts, timeout = 30 SECONDS)
	if(QDELETED(src))
		return
	emote_target_picker_open = FALSE
	if(chooser && client == chooser && (count in counts))
		emote("signal", message = count, intentional = TRUE)

/datum/emote/living/carbon/sign/signal/select_param(mob/user, params)
	if(params == "1")
		return "raises one finger."
	return ..()

/datum/emote/living/carbon/sign/signal
	key = "signal"
	key_third_person = "signals"
	message_param = "raises %t fingers."
	mob_type_allowed_typecache = list(/mob/living/carbon/human)
	restraint_check = TRUE

/datum/emote/living/carbon/wink
	key = "wink"
	key_third_person = "winks"
	message = "winks."

/mob/living/carbon/human/verb/emote_wink()
	set name = "Wink"
	set category = "Emotes"

	emote("wink", intentional = TRUE)
