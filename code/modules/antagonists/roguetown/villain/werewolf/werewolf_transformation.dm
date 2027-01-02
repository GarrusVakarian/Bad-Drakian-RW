/datum/antagonist/werewolf/on_life(mob/user)
	try_werewolf_auto_tf(user)

/datum/antagonist/werewolf/proc/can_transform(mob/living/carbon/human/user)
	if(!ishuman(user)) 
		return FALSE
	var/mob/living/carbon/human/H = user
	if(H.stat == DEAD || H.is_risen_deadite())
		return FALSE
	if(H.advsetup) 
		return FALSE
	if(HAS_TRAIT(H, TRAIT_SILVER_BLESSED)) 
		return FALSE
	return TRUE

// automatic fire-and-do-whatever-should-do-thing thing
/datum/antagonist/werewolf/proc/try_werewolf_auto_tf(mob/living/carbon/human/user)
	if(!can_transform(user))
		return

	if(transformed)
		if(time_is_day_under_daylight_day(user))
			if(!is_unmagical_ungirl_untransforming(user))
				start_the_untransformation(user)
				return // the furry -> bigfurry pipeline is started
			tick_unmagical_ungirl_untransformation(user)
		else if(untransforming)
			abort_untransformation(user)
	else
		if(time_is_right_under_moonlit_night(user))
			if(!is_magical_girl_transforming(user))
				start_the_transformation(user)
				return // the bigfurry -> furry pipeline is started
			tick_magical_girl_transformation(user)
		else if(transforming)
			abort_transformation(user)

/datum/antagonist/werewolf/proc/time_is_day_under_daylight_day(mob/living/carbon/human/user)
	if(!transformed)
		return FALSE
	if(GLOB.tod == "night")
		return FALSE // define? very fine~
	if(ready_to_untransform)
		return TRUE // good!
	if(!automatically_untransforms_in_daytime)
		return FALSE
	return TRUE

// Werewolf transforms at night AND under the sky
/datum/antagonist/werewolf/proc/time_is_right_under_moonlit_night(mob/living/carbon/human/user)
	if(transformed)
		return FALSE
	if(GLOB.tod != "night")
		return FALSE
	var/turf/here = user.loc
	if(!isturf(here))
		return FALSE // inside something, or user is a turf and their loc is an area. actually impossible, but something I have to keep reminding myself, about the whole turf.loc = area thing
	if(!here.can_see_sky())
		return FALSE
	return TRUE

/datum/antagonist/werewolf/proc/start_the_transformation(mob/living/carbon/human/user)
	to_chat(user, span_userdanger("The moonlight scorns me... It is too late."))
	owner.current.playsound_local(get_turf(owner.current), 'sound/music/wolfintro.ogg', 80, FALSE, pressure_affected = FALSE)
	user.fullscreen_redflash("redflash3")
	transforming = world.time // timer
	tf_stage = 0

/datum/antagonist/werewolf/proc/start_the_untransformation(mob/living/carbon/human/user)
	untransforming = world.time // Start untransformation phase
	tf_stage = 0

/datum/antagonist/werewolf/proc/is_magical_girl_transforming(mob/living/carbon/human/user)
	return transforming > 0

/datum/antagonist/werewolf/proc/is_unmagical_ungirl_untransforming(mob/living/carbon/human/user)
	return untransforming > 0

/datum/antagonist/werewolf/proc/tick_magical_girl_transformation(mob/living/carbon/human/user)
	if(transformed)
		return
	var/delta_t = world.time - transforming
	switch(tf_stage)
		if(0)
			to_chat(user, span_warning("I feel sick..."))
			tf_stage = 1
		if(1) // stage 1
			if(delta_t < 10 SECONDS)
				return
			user.emote("") // ??
			to_chat(user, span_warning("I can feel my muscles aching, it feels HORRIBLE..."))
			tf_stage = 2
		if(2) // stage 2
			if(delta_t < 25 SECONDS)
				return
			user.fullscreen_redflash("redflash3")
			user.emote("agony", forced = TRUE)
			to_chat(user, span_userdanger("UNIMAGINABLE PAIN!"))
			user.Stun(30)
			user.Knockdown(30)
			tf_stage = 3
		if(3) // stage 3, sailor star power make up
			if(delta_t < 35 SECONDS)
				return
			user.werewolf_transform()
			ready_to_untransform = FALSE // just in case
			transforming = FALSE // its both a boolean AND a timer!
			transformed = TRUE // Mark as transformed
			tf_stage = 0 // all done!

/datum/antagonist/werewolf/proc/tick_unmagical_ungirl_untransformation(mob/living/carbon/human/user)
	if(!transformed)
		return // already there
	var/delta_t = world.time - untransforming
	switch(tf_stage)
		if(0)
			to_chat(user, span_warning("My fur itches..."))
			tf_stage = 1
		if(1)
			if(delta_t < 10 SECONDS)
				return
			user.fullscreen_redflash("redflash1")
			to_chat(user, span_warning("Daylight shines around me... the curse begins to fade."))
			tf_stage = 2
		if(2)
			if(delta_t < 30 SECONDS)
				return
			user.emote("rage", forced = TRUE)
			user.werewolf_untransform()
			ready_to_untransform = FALSE
			transformed = FALSE
			untransforming = FALSE // Reset untransforming phase
			tf_stage = 0

/datum/antagonist/werewolf/proc/abort_transformation(mob/living/carbon/human/user)
	if(!transforming || transformed)
		return // not wolfing, or already a wolf
	transforming = 0
	tf_stage = 0
	to_chat(user, span_userdanger("I resist the moonlight's influence! My transformation has ceased!"))
	user.Stun(10)
	user.Knockdown(10)

/datum/antagonist/werewolf/proc/abort_untransformation(mob/living/carbon/human/user)
	if(!untransforming || !transformed)
		return // not unwolfine, or already not a wolf
	ready_to_untransform = FALSE
	untransforming = 0
	tf_stage = 0
	to_chat(user, span_userdanger("I reject the daylight's power!"))
	user.Stun(10)
	user.Knockdown(10)

/mob/living/carbon/human/species/werewolf/death(gibbed, nocutscene = FALSE)
	if(werewolf_untransform(TRUE, gibbed, nocutscene))
		return
	. = ..()
	if(stat == DEAD)
		update_daylight_exposure()

/mob/living/carbon/human/proc/werewolf_transform()
	if(!mind)
		log_runtime("NO MIND ON [src.name] WHEN TRANSFORMING")
		return
	Paralyze(1, ignore_canstun = TRUE)
	for(var/obj/item/W in src)
		if(W == chastity_device || W == suspended_chastity_device)
			continue
		dropItemToGround(W)
	regenerate_icons()
	icon = null
	var/oldinv = invisibility
	set_mob_invisibility(INVISIBILITY_MAXIMUM)
	cmode = FALSE
	if(client)
		SSdroning.play_area_sound(get_area(src), client)
//	stop_cmusic() // cboy cmusic

	fully_heal(FALSE)

	var/datum/preferences/character_prefs = client?.prefs
	var/datum/preferences/form_customization/werewolf/form
	if(character_prefs && (!roleplay_ad_slot || character_prefs.default_slot == roleplay_ad_slot))
		form = character_prefs.get_form_customization(/datum/preferences/form_customization/werewolf)
	var/wolf_body_type = form?.form_body_type || gender
	var/ww_path
	if(wolf_body_type == MALE)
		ww_path = /mob/living/carbon/human/species/werewolf/male
	else
		ww_path = /mob/living/carbon/human/species/werewolf/female

	var/mob/living/carbon/human/species/werewolf/W = new ww_path(loc)


	W.set_patron(src.patron)
	W.gender = wolf_body_type
	if(form)
		W.pronouns = form.form_pronouns || pronouns
		W.voice_color = form.form_voice_color || voice_color
	W.regenerate_icons()
	W.stored_mob = src
	W.vices += new /datum/charflaw/addiction/lovefiend/werewolf()

	//Set the werewolf's name from the antagonist datum
	var/datum/antagonist/werewolf/Were = mind.has_antag_datum(/datum/antagonist/werewolf/)
	if(Were)
		var/custom_name = form?.form_name
		if(custom_name && (CONFIG_GET(flag/force_random_names) || is_banned_from(ckey, "Appearance") || check_nameban(ckey) || client?.blacklisted() == 1))
			custom_name = null
		W.real_name = custom_name || Were.wolfname
		W.pref_base_name = W.real_name
		W.name = W.real_name
		W.dna.real_name = W.real_name
		Were.transformed = TRUE
		Were.transforming = FALSE
	W.limb_destroyer = TRUE
	W.ambushable = FALSE
	W.cmode_music = 'sound/music/cmode/antag/combat_darkstar.ogg'
	W.skin_armor = new /obj/item/clothing/suit/roguetown/armor/skin_armor/werewolf_skin(W)
	playsound(W.loc, pick('sound/combat/gib (1).ogg','sound/combat/gib (2).ogg'), 80, FALSE, 3)
	W.spawn_gibs(FALSE)
	src.forceMove(W)

	W.after_creation()
	W.stored_language = new
	W.stored_language.copy_known_languages_from(src)
	// Save only earned ranks. The new form equips its own bonuses after its skills are ready.
	set_enchantment_grants(FALSE)
	W.stored_skills = ensure_skills().known_skills.Copy()
	W.stored_experience = ensure_skills().skill_experience.Copy()
	W.cmode_music_override = cmode_music_override
	W.cmode_music_override_name = cmode_music_override_name
	W.dna.species.apply_villain_drain_preference(W, null, client?.prefs, GNOLL_DRAIN_ENERGY)
	if(W.sexcon)
		W.sexcon.freeuse = !!sexcon?.freeuse
	// Leave the original card intact, including any temporary edits and cached portrait.
	var/list/original_ad = GLOB.roleplay_ads?[mobid]
	if(original_ad)
		original_ad["suspended"] = WEAKREF(W)
	mind.transfer_to(W, defer_enchantments = TRUE)
	// Mind transfer restores the Character Sheet card before we stamp the form's own profile.
	if(form)
		form.apply_champion_profile(W)
		W.publish_roleplay_ad(FALSE)
	skills?.known_skills = list()
	skills?.skill_experience = list()
	W.remove_all_languages()
	W.grant_language(/datum/language/beast)
	W.grant_language(/datum/language/common)

	W.base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB)
	W.update_a_intents()

	to_chat(W, span_userdanger("I transform into a horrible beast!"))
	W.emote("rage")

	if(getorganslot(ORGAN_SLOT_PENIS))
		var/obj/item/organ/penis/new_penis = new /obj/item/organ/penis/knotted/big()
		new_penis.Insert(W, special = TRUE, drop_if_replaced = FALSE)
	var/obj/item/organ/testicles/original_testicles = getorganslot(ORGAN_SLOT_TESTICLES)
	if(original_testicles)
		var/obj/item/organ/testicles/new_testicles = new /obj/item/organ/testicles()
		new_testicles.ball_size = MAX_TESTICLES_SIZE
		new_testicles.virility = original_testicles.virility
		new_testicles.load_color = original_testicles.load_color
		new_testicles.Insert(W, special = TRUE, drop_if_replaced = FALSE)
	if(getorganslot(ORGAN_SLOT_BREASTS))
		var/obj/item/organ/breasts/new_breasts = new /obj/item/organ/breasts()
		new_breasts.Insert(W, special = TRUE, drop_if_replaced = FALSE)
	var/obj/item/organ/vagina/original_vagina = getorganslot(ORGAN_SLOT_VAGINA)
	if(original_vagina)
		var/obj/item/organ/vagina/new_vagina = new /obj/item/organ/vagina()
		new_vagina.fertility = original_vagina.fertility
		new_vagina.Insert(W, special = TRUE, drop_if_replaced = FALSE)

	if(form)
		W.apply_form_anatomy(character_prefs, form.form_anatomy)
	transfer_castifico_collar_to(W)
	transfer_cursed_collar_to(W)
	transfer_chastity_to(W)
	W.adjust_skillrank(/datum/skill/combat/wrestling, 5, TRUE)
	W.adjust_skillrank(/datum/skill/combat/unarmed, 5, TRUE)
	W.adjust_skillrank(/datum/skill/misc/climbing, 6, TRUE)
	W.adjust_skillrank(/datum/skill/misc/swimming, 5, TRUE)
	W.adjust_skillrank(/datum/skill/misc/sneaking, 4, TRUE)
	W.set_enchantment_grants(TRUE)

	W.STASTR = 20
	W.STACON = 20
	W.STAWIL = 20

	W.AddSpell(new /obj/effect/proc_holder/spell/self/howl)
	W.AddSpell(new /obj/effect/proc_holder/spell/self/claws)
	W.AddSpell(new /obj/effect/proc_holder/spell/targeted/woundlick/werewolf)
	W.AddSpell(new /obj/effect/proc_holder/spell/invoked/werewolf_sniff)
	add_verb(W, /mob/living/carbon/human/proc/werewolf_view_tracked_char)
	W.AddSpell(new /obj/effect/proc_holder/spell/invoked/voluntary_bite)
	W.AddSpell(new /obj/effect/proc_holder/spell/invoked/shiftback)

	ADD_TRAIT(src, TRAIT_NOSLEEP, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_GRABIMMUNE, TRAIT_GENERIC) // THIS IS THE CORRECT PLACE FOR WEREWOLF TRAITS. GOD.
	ADD_TRAIT(W, TRAIT_STRONGBITE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_ZJUMP, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_NOFALLDAMAGE1, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_BASHDOORS, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_SHOCKIMMUNE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_STEELHEARTED, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_TOXIMMUNE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_ORGAN_EATER, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_NASTY_EATER, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_NOSTINK, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_HARDDISMEMBER, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_PIERCEIMMUNE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_SPELLCOCKBLOCK, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_LONGSTRIDER, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_STRENGTH_UNCAPPED, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_GRABIMMUNE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_DEATHBYSNUSNU, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_UNLYCKERABLE, TRAIT_GENERIC)
	ADD_TRAIT(W, TRAIT_EXTREME_TEMPERATURE_IMMUNE, TRAIT_GENERIC)

	form?.apply_to_transformation(W, src)
	carry_form_egg_production(W)
	W.start_daylight_tracking()
	set_mob_invisibility(oldinv)

/mob/living/carbon/human/species/werewolf/could_speak_in_language(datum/language/dt)
	if(dt == /datum/language/common)
		return FALSE
	return ..()

/mob/living/carbon/human/proc/werewolf_untransform(dead, gibbed, nocutscene = FALSE)
	var/mob/living/carbon/human/species/werewolf/wolf = src
	var/mob/living/carbon/human/original_body = stored_mob
	var/turf/destination = get_turf(src)
	if(!istype(original_body) || QDELETED(original_body) || !destination)
		return FALSE
	if(istype(wolf))
		wolf.stop_daylight_tracking()
	for(var/datum/charflaw/vice as anything in vices)
		vice.on_removal(src)
	QDEL_LIST(vices)
	charflaw = null
	Paralyze(1, ignore_canstun = TRUE)
	for(var/obj/item/item in src)
		if(item == chastity_device || item == suspended_chastity_device)
			continue
		dropItemToGround(item)
	icon = null
	set_mob_invisibility(INVISIBILITY_MAXIMUM)

	stored_mob = null
	REMOVE_TRAIT(original_body, TRAIT_NOSLEEP, TRAIT_GENERIC)
	original_body.forceMove(destination)

	REMOVE_TRAIT(original_body, TRAIT_NOMOOD, TRAIT_GENERIC)

	var/datum/antagonist/werewolf/curse = mind?.has_antag_datum(/datum/antagonist/werewolf)
	if(curse)
		curse.transformed = FALSE
		curse.transforming = FALSE
		curse.untransforming = FALSE
		curse.ready_to_untransform = FALSE
		curse.tf_stage = 0
	LAZYREMOVE(GLOB.roleplay_ads, mobid)
	var/list/original_ad = GLOB.roleplay_ads?[original_body.mobid]
	original_ad?.Remove("suspended")
	mind?.transfer_to(original_body, defer_enchantments = TRUE)
	carry_form_egg_production(original_body, reverting = TRUE)
	transfer_castifico_collar_to(original_body)
	transfer_cursed_collar_to(original_body)
	transfer_chastity_to(original_body, reverting = TRUE)

	if(istype(wolf) && wolf.stored_language)
		original_body.remove_all_languages()
		original_body.copy_known_languages_from(wolf.stored_language)
	if(istype(wolf) && wolf.stored_skills && wolf.stored_experience)
		var/datum/skill_holder/original_skills = original_body.ensure_skills()
		original_skills.known_skills = wolf.stored_skills.Copy()
		original_skills.skill_experience = wolf.stored_experience.Copy()
	original_body.set_enchantment_grants(TRUE)

	original_body.regenerate_icons()

	to_chat(original_body, span_userdanger("I return to my facade."))
	playsound(original_body.loc, pick('sound/combat/gib (1).ogg','sound/combat/gib (2).ogg'), 200, FALSE, 3)
	original_body.spawn_gibs(FALSE)
	if(dead)
		// Death needs the original body on the map with the player's mind already attached.
		original_body.death(gibbed, nocutscene)
	else
		original_body.Knockdown(30)
		original_body.Stun(30)

	qdel(src)
	return TRUE
