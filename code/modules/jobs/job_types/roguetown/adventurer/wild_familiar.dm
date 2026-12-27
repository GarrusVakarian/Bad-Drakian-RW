/datum/job/roguetown/wild_familiar
	title = ROLE_WILD_FAMILIAR
	department_flag = WANDERERS
	faction = "Station"
	total_positions = 20
	spawn_positions = 20
	min_pq = null
	max_pq = null
	allowed_races = null
	can_random = FALSE
	display_order = JDO_MERCENARY + 0.1
	show_in_credits = FALSE

/datum/job/roguetown/wild_familiar/special_job_check(mob/dead/new_player/player)
	return player.client?.prefs?.familiar_prefs?.has_valid_spawn_profile()
