/datum/vote/chaos
	name = "chaos"
	default_message = "Vote for a package of three round modifiers."
	override_question = "Which round modifier should we play?"
	count_method = VOTE_COUNT_METHOD_SINGLE
	winner_method = VOTE_WINNER_METHOD_SIMPLE
	var/list/packages
	var/chaos_level

/datum/vote/chaos/is_accessible_vote()
	return TRUE

/datum/vote/chaos/create_vote(mob/vote_creator)
	. = ..()
	var/player_count = length(GLOB.new_player_list)
	chaos_level = SSgamemode.get_chaos_level(player_count)
	packages = SSgamemode.draw_chaos_packages(chaos_level, player_count)
	for(var/label in packages)
		choices[label] = 0
	return !!length(choices)

/datum/vote/chaos/get_result_text(list/all_winners, real_winner, list/non_voters)
	. = ..()
	if(!length(choices_by_ckey) && real_winner)
		return span_bold("No votes cast. Randomly selected package: [real_winner]")

/datum/vote/chaos/finalize_vote(winning_option)
	var/list/package = packages?[winning_option]
	SSgamemode.apply_round_modifiers(package, package ? chaos_level : 0)

/datum/vote/chaos/reset()
	. = ..()
	packages = null
	chaos_level = 0

/datum/vote/chaos/can_be_initiated(forced)
	. = ..()
	if(. != VOTE_AVAILABLE)
		return .
	if(!forced)
		return "Only admins can create custom votes."
	if(SSticker.current_state != GAME_STATE_PREGAME || SSgamemode.modifiers_rolled || SSvote.current_vote)
		return "The round modifier vote is only available once during the lobby."
