/obj/structure/roguemachine/contractledger/proc/play_reject_sound()
	playsound(src, 'sound/misc/machineno.ogg', 80, FALSE, -1)

/obj/structure/roguemachine/contractledger/proc/sign_contract(mob/user, ref)
	if(!ref)
		return
	var/datum/fund/payer = SStreasury.get_account(user)
	if(!istype(payer))
		say("[user.real_name] has no bank account on record.")
		play_reject_sound()
		return
	var/datum/quest/Q = locate(ref) in SSquestpool.pool
	if(!Q)
		say("That contract is no longer available.")
		play_reject_sound()
		return
	if(Q.quest_giver_name && Q.quest_giver_name == user.real_name)
		say("You cannot sign a contract you yourself put on the board.")
		play_reject_sound()
		return

	if(is_quest_claim_barred(user))
		say("Your office forbids you from signing contracts. Leave the work to those sworn to it.")
		play_reject_sound()
		return

	if(!is_townie_contract_gate_exempt(user))
		var/elapsed = world.time - SSticker.round_start_time
		if(elapsed < CONTRACT_TOWNIE_GATE_TIME)
			var/remaining_min = round((CONTRACT_TOWNIE_GATE_TIME - elapsed) / (1 MINUTES))
			say("This contract is reserved for sellswords and the like. Members of the town may sign after [remaining_min]m.")
			play_reject_sound()
			return

	var/active_cap = get_active_quest_cap(user)
	if(count_user_active_contracts(user) >= active_cap)
		say("You are already committed to [active_cap] contracts. Complete one before signing another.")
		play_reject_sound()
		return

	if(SSquestpool.is_on_take_cooldown(user))
		var/remaining_seconds = round(SSquestpool.take_cooldown_remaining(user) / 10)
		say("You have taken your fill of contracts. Wait [remaining_seconds]s before signing another.")
		play_reject_sound()
		return

	var/deposit = Q.deposit_amount
	if(payer.balance < deposit)
		say("Insufficient balance. This contract requires a [deposit] mammon deposit.")
		play_reject_sound()
		return

	if(!Q.can_claim(user))
		say(Q.claim_failure_reason(user))
		play_reject_sound()
		return

	// Materializing a quest can sleep. Reserve the deposit before yielding.
	if(deposit > 0 && !SStreasury.burn(payer, deposit, "quest deposit"))
		return
	if(!SSquestpool.claim(Q, user))
		if(deposit > 0)
			SStreasury.mint(payer, deposit, "Failed contract claim", bypass_debt = TRUE)
		say("That contract could not be dispatched. Try another.")
		play_reject_sound()
		return

	if(deposit > 0)
		Q.deposit_account = WEAKREF(payer)
	SSquestpool.mark_taken(user)

	var/scroll_type = Q.get_scroll_type()
	var/obj/item/quest_writ/spawned_scroll = new scroll_type(get_turf(src))
	user.put_in_hands(spawned_scroll)
	log_quest(user.ckey, user.mind, user, "Sign [Q.quest_type]")
	spawned_scroll.base_icon_state = Q.get_scroll_icon()
	spawned_scroll.assigned_quest = Q
	Q.quest_scroll = spawned_scroll
	Q.quest_scroll_ref = WEAKREF(spawned_scroll)
	spawned_scroll.update_quest_text()

/obj/structure/roguemachine/contractledger/proc/resolve_turnin_mode(mob/user, obj/item/quest_writ/scroll, mob/living/holder)
	if(user in scroll.get_quest_assignees(user, TRUE))
		return QUEST_TURNIN_SELF
	if(istype(holder))
		var/datum/fellowship/F = holder.current_fellowship
		if(F && F.has_member(user))
			return QUEST_TURNIN_FELLOWSHIP
	if(user.job in GLOB.contract_proxy_officials)
		return QUEST_TURNIN_OFFICIAL
	return null

/obj/structure/roguemachine/contractledger/proc/turn_in_contract(mob/user, obj/item/quest_writ/scroll_in_hand)
	var/datum/quest/Q = scroll_in_hand.assigned_quest
	if(!Q)
		return
	var/mob/living/holder = Q.quest_receiver_reference?.resolve()
	var/mode = resolve_turnin_mode(user, scroll_in_hand, holder)
	if(!mode)
		to_chat(user, span_warning("You are not the assigned quest receiver for this contract!"))
		return
	turn_in_scroll(user, scroll_in_hand, mode, holder)

/obj/structure/roguemachine/contractledger/proc/turn_in_scroll(mob/user, obj/item/quest_writ/scroll, mode = QUEST_TURNIN_SELF, mob/holder)
	var/datum/quest/Q = scroll.assigned_quest
	if(QDELETED(Q) || !Q.complete || istype(Q, /datum/quest/kill/blockade_defense))
		return
	var/mob/beneficiary = (mode == QUEST_TURNIN_OFFICIAL) ? holder : user
	var/list/shares = Q.reward_shares(Q.reward_amount, beneficiary)
	var/holder_name = holder ? "[holder]" : Q.quest_receiver_name
	var/split_ways = Q.should_split_reward() ? length(Q.payout_roster) : 0
	if(!length(shares))
		if(split_ways)
			say("No fellow has a bank account. Register with a Nervelock before turning in the contract.")
		else if(mode == QUEST_TURNIN_OFFICIAL)
			say("[holder_name] has no bank account. The reward can't be paid.")
		else
			say("You have no bank account. Register with a Nervelock before turning in the contract.")
		return

	// Consume the writ before calling any payout hooks.
	scroll.assigned_quest = null
	if(Q.source == QUEST_SOURCE_TOWNER && hascall(Q, "on_turn_in_pay_giver"))
		call(Q, "on_turn_in_pay_giver")(user, get_turf(src))
	var/refund = Q.refund_deposit()

	var/list/totals = list("tax" = 0, "guild" = 0)
	var/guild_rate = (Q.source == QUEST_SOURCE_DEFENSE || Q.guild_cut_exempt) ? 0 : GUILD_REFERRAL_FEE_PCT
	var/list/nets = list()
	var/distributed = 0
	for(var/mob/payee as anything in shares)
		var/share = shares[payee]
		if(!share)
			nets[payee] = 0
			continue
		// Round cumulatively so splitting never changes the total Guild cut.
		var/fee = round((distributed + share) * guild_rate) - round(distributed * guild_rate)
		distributed += share
		nets[payee] = Q.pay_share(payee, share, "Contract reward", guild_fee = fee, totals = totals)
	var/gross = Q.reward_amount + refund
	if(Q.source == QUEST_SOURCE_RUMOR)
		pay_rumor_referral(Q, gross)
	SSquestpool.record_completion(user, Q, gross - totals["tax"] - totals["guild"], totals["tax"])
	var/base_reward = Q.reward_amount
	var/tax_amt = totals["tax"]
	var/guild_fee_paid = totals["guild"]
	var/take_home = base_reward - tax_amt - guild_fee_paid
	var/unbanked = max(0, split_ways - length(shares))
	var/list/deductions = list()
	if(tax_amt > 0)
		deductions += "[tax_amt] mammon of contract levy"
	if(guild_fee_paid > 0)
		deductions += "[guild_fee_paid] mammon for the Guild's cut"
	var/deductions_clause = length(deductions) ? ", less [english_list(deductions)]" : ""
	var/deposit_clause = refund > 0 ? " The deposit of [refund] mammon is also returned." : ""
	if(split_ways > 1)
		var/mob/sink = (holder in shares) ? holder : shares[1]
		var/leftover_clause = unbanked > 0 ? " Because [unbanked] member[unbanked == 1 ? " does" : "s do"] not have an account, the remainder is included in [sink]'s payment." : ""
		var/list/net_values = list()
		for(var/mob/payee as anything in nets)
			net_values |= nets[payee]
		var/net_clause
		if(!unbanked && length(net_values) == 1)
			net_clause = "Each member receives [net_values[1]] mammon."
		else
			var/list/net_lines = list()
			for(var/mob/payee as anything in nets)
				net_lines += "[payee] [nets[payee]]"
			net_clause = "Shares: [jointext(net_lines, ", ")]."
		say("The reward of [base_reward] mammon[deductions_clause] for a purse of [take_home], has been split [split_ways] ways between [holder_name]'s fellowship. [net_clause][leftover_clause][deposit_clause]")
	else if(shares[1] != beneficiary)
		say("The reward of [base_reward] mammon has been credited to [shares[1]]'s account[deductions_clause].[deposit_clause]")
	else
		var/net_suffix = length(deductions) ? ", net [take_home] mammon" : ""
		switch(mode)
			if(QUEST_TURNIN_OFFICIAL)
				say("On behalf of [holder_name], a reward of [base_reward] mammon has been credited to their account[deductions_clause][net_suffix].[deposit_clause]")
			if(QUEST_TURNIN_FELLOWSHIP)
				say("You turned in [holder_name]'s contract. [base_reward] mammon has been credited to you[deductions_clause][net_suffix].[deposit_clause]")
			else
				say("Your reward of [base_reward] mammon has been credited[deductions_clause][net_suffix].[deposit_clause]")
	qdel(Q)
	qdel(scroll)

/obj/structure/roguemachine/contractledger/proc/abandon_by_ref(mob/user, ref)
	if(!ref)
		return
	var/datum/weakref/user_ref = WEAKREF(user)
	var/obj/item/quest_writ/matched_scroll
	var/datum/quest/matched_quest
	for(var/obj/item/quest_writ/scroll in GLOB.quest_scrolls)
		var/datum/quest/Q = scroll.assigned_quest
		if(!Q || Q.quest_receiver_reference != user_ref)
			continue
		if(REF(Q) != ref)
			continue
		matched_scroll = scroll
		matched_quest = Q
		break
	if(!matched_quest)
		to_chat(user, span_warning("That contract is not yours to abandon."))
		return
	if(matched_quest.complete)
		to_chat(user, span_warning("That contract is already complete - turn it in instead."))
		return
	var/forfeited = matched_quest.deposit_account ? matched_quest.deposit_amount : 0
	log_quest(user.ckey, user.mind, user, "Abandon [matched_quest.quest_type]")
	SSquestpool.mark_abandoned(user, matched_quest, forfeited)
	var/message = forfeited ? "The contract is voided. Your deposit of [forfeited] mammon is forfeit." : "The contract is voided."
	to_chat(user, span_warning(message))
	matched_scroll.assigned_quest = null
	qdel(matched_quest)
	qdel(matched_scroll)
