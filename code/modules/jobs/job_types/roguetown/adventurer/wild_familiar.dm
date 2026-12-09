/datum/job/roguetown/wild_familiar
	title = ROLE_WILD_FAMILIAR
	department_flag = WANDERERS
	faction = "Station"
	spawn_positions = -1
	allowed_races = null
	can_random = FALSE
	display_order = JDO_ADVENTURER + 0.1
	tutorial = "Enter the world as an independent familiar beside a mana fountain. Click Wild Familiar to customize your familiar before you ready up."
	show_in_credits = FALSE

/datum/job/roguetown/wild_familiar/special_job_check(mob/dead/new_player/player)
	return player.client?.prefs?.familiar_prefs?.has_valid_spawn_profile()
