/datum/round_event_control/astrata_grandeur
	name = "Astrata's Grandeur"
	track = EVENT_TRACK_INTERVENTION
	typepath = /datum/round_event/astrata_grandeur
	weight = 8
	earliest_start = 15 MINUTES
	max_occurrences = 1
	min_players = 20
	todreq = list("dusk", "dawn", "day")
	allowed_storytellers = list(/datum/storyteller/astrata)

/datum/round_event_control/astrata_grandeur/canSpawnEvent(players_amt, gamemode, fake_check)
	. = ..()
	if(!.)
		return FALSE
	return length(get_astrata_grandeur_recipients()) > 0

/proc/get_astrata_grandeur_recipients()
	var/list/followers = get_divine_event_followers(/datum/patron/divine/astrata)
	if(length(followers) < 4)
		return null

	var/list/recipients = list()
	for(var/mob/living/carbon/human/follower in followers)
		if((follower.mind.assigned_role in GLOB.church_positions) || follower.is_noble())
			recipients += follower
	return recipients

/datum/round_event/astrata_grandeur/start()
	for(var/mob/living/carbon/human/human_mob in get_astrata_grandeur_recipients())
		human_mob.add_stress(/datum/stressevent/astrata_grandeur)

		to_chat(human_mob, span_notice("Astrata shines brightly todae - and just as she leads the Ten, so must you guide others with a firm hand. The Sun Queen demands no less from those who bask in her glory."))
		human_mob.playsound_local(human_mob, 'sound/magic/bless.ogg', 100)
