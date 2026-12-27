/datum/round_modifier
	var/name
	var/desc
	var/cost = 1
	var/weight = 10
	var/min_chaos = 1
	var/max_chaos = 3
	var/min_players = 0
	var/round_duration_bonus = 0
	/// Never announced to players; admins still see it
	var/hidden = FALSE
	/// If set, players are told this instead of the name and desc, so they learn the antag is present but not how many
	var/public_text
	var/list/incompatible
	var/list/villain_events
	var/list/trigger_events
	var/list/job_slots
	var/list/weather_weights

/datum/round_modifier/proc/is_compatible_with(datum/round_modifier/other)
	return !(other.type in incompatible) && !(type in other.incompatible)

/datum/round_modifier/longer_round
	name = "+30 Minutes"
	desc = "The first round extension vote starts 30 minutes later."
	cost = 2
	weight = 5
	round_duration_bonus = 30 MINUTES
	incompatible = list(/datum/round_modifier/longest_round)

/datum/round_modifier/longest_round
	name = "+1 Hour"
	desc = "The first round extension vote starts one hour later."
	cost = 3
	weight = 5
	min_players = 10
	round_duration_bonus = 1 HOURS
	incompatible = list(/datum/round_modifier/longer_round)

/datum/round_modifier/adventure
	name = "Adventure"
	desc = "Wanderers flock to these lands."
	min_chaos = 99
	job_slots = list("Adventurer" = 20)

/datum/round_modifier/nowretch
	name = "No Villains"
	desc = "The land is peaceful, and its inhabitants calm."
	min_chaos = 99
	job_slots = list("Wretch" = -9)

/datum/round_modifier/lesswretch
	name = "Low Wretches"
	desc = "The land is almost clean of heresy."
	min_chaos = 99
	job_slots = list("Wretch" = -4)

/*
/datum/round_modifier/lightsout
	name = "Lights Out"
	desc = "Hope you have flint!"
	weight = 2
	trigger_events = list(/datum/round_event_control/lightsout/forced)
*/
