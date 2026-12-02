/datum/charflaw/lawless
	name = "Lawless"
	desc = "I've always felt the rules were a bit more like guidelines than actual rules, and have accrued enough notoriety to have a bounty out on my head. (Taking this vice when on a class that already has a roundstart bounty will randomize your flaw instead.)"
	var/attempts_left = 2

/datum/charflaw/lawless/on_mob_creation(mob/H)
	if(istype(H, /mob/living/carbon/human/dummy)) // DON'T TRY TO APPLY THIS FUCKING FLAW TO PREVIEW DUMMIES HOLY SHIT
		return
	addtimer(CALLBACK(src, PROC_REF(set_up), H), 30 SECONDS)

/datum/charflaw/lawless/proc/set_up(mob/living/carbon/human/H)
	if(QDELETED(H) || !H.mind)
		return
	if (has_bounty(H) || (H.job && H.job == "Wretch") || (H.advjob && H.advjob == "Wanted") || (H.job && H.job == "Bandit"))
		replace_flaw(H)
		return

	var/list/preset = H.bounty_presets?["Lawless"]
	// Give a disconnected player time to return if they haven't saved choices.
	if(!preset && !H.client && attempts_left > 0)
		attempts_left--
		addtimer(CALLBACK(src, PROC_REF(set_up), H), 30 SECONDS)
		return
	var/visibility = preset ? preset["visibility"] : (H.client ? choose_lawless_bounty_visibility(H) : null)
	if(QDELETED(H))
		return
	if(!visibility)
		visibility = "build"
	var/issuer = choose_spawn_bounty_issuer(H, "Lawless", preset)
	if(QDELETED(H))
		return
	var/bounty_size = choose_spawn_bounty_tier(H, "Lawless", preset)
	if(QDELETED(H))
		return
	var/my_crime = choose_spawn_bounty_crime(H, preset)
	if(QDELETED(H))
		return
	// Another bounty can be issued while a spawn picker is open.
	if(has_bounty(H))
		replace_flaw(H)
		return

	var/bounty_total = roll_character_bounty_reward("Lawless", bounty_size)
	var/description_level = visibility == "build" ? BOUNTY_DESCRIPTION_BUILD : BOUNTY_DESCRIPTION_FULL
	var/recognition = BOUNTY_RECOGNITION_NONE
	if(visibility == "face")
		recognition = BOUNTY_RECOGNITION_FACE
	add_character_bounty(H, bounty_total, FALSE, my_crime, character_bounty_issuer(issuer), description_level, recognition)
	if(HAS_TRAIT(H, TRAIT_NOBLE))
		REMOVE_TRAIT(H, TRAIT_NOBLE, JOB_TRAIT)
		REMOVE_TRAIT(H, TRAIT_NOBLE, TRAIT_GENERIC)
		REMOVE_TRAIT(H, TRAIT_NOBLE, ADVENTURER_TRAIT)
		ADD_TRAIT(H, TRAIT_DISGRACED_NOBLE, TRAIT_GENERIC)
		H.is_noble()
	if (visibility == "face")
		if(issuer == "justiciary")
			GLOB.outlawed_players += H.real_name
		else
			GLOB.excommunicated_players += H.real_name
	to_chat(H, span_notice("There's a sum of mammons on my head... better lay low."))

/datum/charflaw/lawless/proc/replace_flaw(mob/living/carbon/human/H)
	var/list/flaws_without_random = GLOB.character_flaws.Copy()
	flaws_without_random -= "Random or No Flaw"
	var/datum/charflaw/our_new_flaw = flaws_without_random[pick(flaws_without_random)]
	H.charflaw = new our_new_flaw()
	H.charflaw.on_mob_creation(H)
	to_chat(H, span_warning("The thrill of lawlessness is not enough anymore... fate renders my flaw to be: <b>[H.charflaw.name]</b>."))
