/// Returns TRUE when Guard intercepts this strike and the caller should stop the attack.
/mob/living/carbon/human/proc/process_clash(mob/living/attacker, obj/item/attacking_item)
	if(!has_status_effect(/datum/status_effect/buff/clash))
		return FALSE
	var/human_attacker = ishuman(attacker)
	if((!human_attacker && (attacking_item || !issimple(attacker))) || HAS_TRAIT(attacker, TRAIT_PACIFISM))
		return FALSE
	if(attacking_item)
		if(!attacking_item.force || (attacking_item.item_flags & NOBLUDGEON) || attacker.used_intent?.no_attack)
			return FALSE
	else if(human_attacker && !is_guardable_hand_strike(attacker))
		return FALSE
	var/obj/item/defending_item = get_active_held_item()
	if(incapacitated(ignore_restraints = TRUE) || (!defending_item && !can_guard_unarmed()))
		bad_guard()
		return FALSE
	if(attacker == src)
		bad_guard(span_warning("I hit myself."))
		return TRUE

	if(defending_item && attacking_item)
		if(attacker.has_status_effect(/datum/status_effect/buff/clash) && !attacker.incapacitated(ignore_restraints = TRUE))
			clash(attacker, defending_item, attacking_item)
			return TRUE
		var/sharpness_penalty = 0.15
		if(defending_item.wbalance == WBALANCE_HEAVY || attacking_item.blade_dulling == DULLING_SHAFT_CONJURED)
			sharpness_penalty += 0.05
		if(attacking_item.max_blade_int)
			attacking_item.remove_bintegrity(attacking_item.blade_int * sharpness_penalty, attacker)
		else
			var/integrity_damage = max(attacking_item.max_integrity / 5, INTEG_PARRY_DECAY_NOSHARP * 5)
			if(attacking_item.blade_dulling == DULLING_SHAFT_CONJURED)
				integrity_damage *= 2
			attacking_item.take_damage(integrity_damage, BRUTE, defending_item.d_type)
	riposte(attacker, defending_item, unarmed_strike = human_attacker && !attacking_item)
	return TRUE

/// Hand attack signals also cover help, grabs, and shoves.
/proc/is_guardable_hand_strike(mob/living/attacker)
	var/datum/intent/strike = attacker.used_intent
	if(!istype(strike, /datum/intent/unarmed) || strike.no_attack)
		return FALSE
	switch(strike.type)
		if(INTENT_HELP, INTENT_GRAB, INTENT_DISARM)
			return FALSE
	return TRUE

/mob/living/carbon/human/proc/riposte(mob/living/attacker, obj/item/weapon, unarmed_strike = FALSE)
	if(!weapon)
		visible_message(span_warning("[src] deflects [attacker]'s strike with [p_their()] bare hands!"), blind_cue = "I hear a blow being deflected!")
	else if(!unarmed_strike || !counter_unarmed_strike(attacker, weapon))
		visible_message(span_suicide("[src] ripostes [attacker] with \the [weapon]!"), blind_cue = "I hear a counterstrike!")
	playsound(src, 'sound/combat/clash_struck.ogg', 100)
	attacker.remove_status_effect(/datum/status_effect/buff/clash)
	attacker.apply_status_effect(/datum/status_effect/debuff/exposed, 3 SECONDS)
	attacker.apply_status_effect(/datum/status_effect/debuff/clickcd, 3 SECONDS)
	attacker.Slowdown(3)
	to_chat(src, span_notice("[capitalize(attacker.p_theyre())] exposed!"))
	remove_status_effect(/datum/status_effect/buff/clash)
	apply_status_effect(/datum/status_effect/buff/adrenaline_rush)
	purge_peel(GUARD_PEEL_REDUCTION)

/// An armed defender can counter an unarmed strike by hitting the striking arm.
/mob/living/carbon/human/proc/counter_unarmed_strike(mob/living/carbon/human/attacker, obj/item/weapon)
	var/datum/intent/counter_intent = a_intent
	if(!counter_intent || counter_intent.masteritem != weapon)
		return FALSE
	var/right_arm = attacker.used_hand % 2 == 0
	var/obj/item/bodypart/arm = attacker.get_bodypart(right_arm ? BODY_ZONE_R_ARM : BODY_ZONE_L_ARM)
	if(!arm)
		return FALSE
	var/force = get_complex_damage(weapon, src, damage_intent = counter_intent)
	var/armor_block = attacker.run_armor_check(right_arm ? BODY_ZONE_PRECISE_R_HAND : BODY_ZONE_PRECISE_L_HAND, counter_intent.item_d_type, armor_penetration = counter_intent.penfactor, damage = force, used_weapon = weapon)
	if(attacker.apply_damage(force, weapon.damtype, arm, armor_block))
		visible_message(span_suicide("[src] gores [attacker]'s hands with \the [weapon]!"))
		arm.bodypart_attacked_by(counter_intent.blade_class, force, crit_message = TRUE, weapon = weapon)
	else
		visible_message(span_suicide("[src] clashes into [attacker]'s hands with \the [weapon]!"))
	return TRUE

//This is a gargantuan, clunky proc that is meant to tally stats and weapon properties for the potential disarm.
//For future coders: Feel free to change this, just make sure someone like Struggler statpack doesn't get 3-fold advantage.
/mob/living/carbon/human/proc/clash(mob/user, obj/item/IM, obj/item/IU)
	var/mob/living/carbon/human/HU = user
	var/instantloss = FALSE
	var/instantwin = FALSE

	//Stat checks. Basic comparison.
	var/strdiff = STASTR - HU.STASTR
	var/perdiff = STAPER - HU.STAPER
	var/spddiff = STASPD - HU.STASPD
	var/fordiff = STALUC - HU.STALUC
	var/intdiff = STAINT - HU.STAINT

	var/list/statdiffs = list(strdiff, perdiff, spddiff, fordiff, intdiff)

	//Skill check, very simple. If you're more skilled with your weapon than the opponent is with theirs -> +10% to disarm or vice-versa.
	var/skilldiff
	if(IM.associated_skill)
		skilldiff = get_skill_level(IM.associated_skill)
	else
		instantloss = TRUE	//We are Guarding with a book or something -- no chance for us.

	if(IU.associated_skill)
		skilldiff = skilldiff - HU.get_skill_level(IU.associated_skill)
	else
		instantwin = TRUE	//THEY are Guarding with a book or something -- no chance for them.
	
	//Weapon checks.
	var/lengthdiff = IM.wlength - IU.wlength //The longer the weapon the better.
	var/wieldeddiff = IM.wielded - IU.wielded //If ours is wielded but theirs is not.
	var/weightdiff = IU.wbalance - IM.wbalance //Lower balance is heavier.
	var/wildcard = pick(-1,0,1)

	var/list/wepdiffs = list(lengthdiff, wieldeddiff, weightdiff, skilldiff)

	var/defender_chance = 0
	var/attacker_chance = 0

	//Stat checks only matter if their difference is 2 or more.
	for(var/statdiff in statdiffs)
		if(statdiff >= 2)
			defender_chance += 10
		else if(statdiff <= -2)
			attacker_chance += 10
	
	for(var/wepdiff in wepdiffs)
		if(wepdiff > 0)
			defender_chance += 10
		else if(wepdiff < 0)
			attacker_chance += 10

	//Wildcard modifier that can go either way or to neither.
	if(wildcard > 0)
		defender_chance += 10
	else if(wildcard < 0 )
		attacker_chance += 10
	
	//Small bonus to the first one to strike in a Clash.
	var/initiator_bonus = rand(5, 10)
	attacker_chance += initiator_bonus

	if(has_duelist_ring() && HU.has_duelist_ring())
		defender_chance = max(defender_chance, attacker_chance)
		attacker_chance = defender_chance

	if((!instantloss && !instantwin) || (instantloss && instantwin))	//We are both using normal weapons OR we're both using memes. Either way, proceed as normal.
		visible_message(span_boldwarning("[src] and [HU] clash!"), blind_cue = "I hear weapons clash!")
		fullscreen_redflash("whiteflash")
		HU.fullscreen_redflash("whiteflash")
		var/datum/effect_system/spark_spread/S = new()
		var/turf/front = get_step(src,src.dir)
		S.set_up(1, 1, front)
		S.start()
		var/success
		if(prob(attacker_chance))
			HU.play_overhead_indicator('icons/mob/overhead_effects.dmi', "clashtwo", 1 SECONDS, OBJ_LAYER, soundin = 'sound/combat/clash_disarm_us.ogg', y_offset = 24)
			disarmed(IM)
			Slowdown(5)
			success = TRUE
		if(prob(defender_chance))
			HU.disarmed(IU)
			HU.Slowdown(5)
			play_overhead_indicator('icons/mob/overhead_effects.dmi', "clashtwo", 1 SECONDS, OBJ_LAYER, soundin = 'sound/combat/clash_disarm_opp.ogg', y_offset = 24)
			success = TRUE
		if(!success)
			to_chat(src, span_warningbig("Draw! Opponent's chances were... [attacker_chance]%"))
			to_chat(HU, span_warningbig("Draw! Opponent's chances were... [defender_chance]%"))
			playsound(src, 'sound/combat/clash_draw.ogg', 100, TRUE)
	else
		if(instantloss)
			disarmed(IM)
		if(instantwin)
			HU.disarmed(IU)
	
	remove_status_effect(/datum/status_effect/buff/clash)
	HU.remove_status_effect(/datum/status_effect/buff/clash)

/// Throw only the item involved in this Clash. A dual wielder can strike with either hand.
/mob/living/carbon/human/proc/disarmed(obj/item/I)
	if(!I || QDELETED(I))
		return
	var/offhand = I != get_active_held_item()
	if(offhand && I != get_inactive_held_item())
		return
	visible_message(span_suicide("[src] is disarmed!"), 
					span_boldwarning("I'm disarmed!"), blind_cue = "I hear someone being disarmed!")
	var/turnangle = (prob(50) ? 270 : 90)
	var/turndir = turn(dir, turnangle)
	var/dist = rand(1, 5)
	var/current_turf = get_turf(src)
	var/target_turf = get_ranged_target_turf(current_turf, turndir, dist)
	throw_item(target_turf, offhand)
	apply_status_effect(/datum/status_effect/debuff/clickcd, 3 SECONDS)

/mob/living/carbon/human/proc/can_guard_unarmed()
	return get_skill_level(/datum/skill/combat/unarmed) >= SKILL_LEVEL_JOURNEYMAN

///Shared by the Defend RMB stance and the direct Guard keybinding, so both go through the same checks.
/mob/living/carbon/human/proc/try_guard()
	if(has_status_effect(/datum/status_effect/buff/clash) || has_status_effect(/datum/status_effect/debuff/clashcd))
		return FALSE
	if(!get_active_held_item() && !can_guard_unarmed())
		to_chat(src, span_warning("I'm not skilled enough in the art of unarmed combat to guard without a weapon!"))
		return FALSE
	if(r_grab || l_grab || length(grabbedby)) //Not while grabbed.
		return FALSE
	if(IsImmobilized() || IsOffBalanced() || incapacitated(ignore_restraints = TRUE)) //Not while we can't move.
		balloon_alert(src, "<font color = '#ffffff'>Can't guard while incapacitated!</font>")
		return FALSE
	if(has_status_effect(/datum/status_effect/debuff/exposed))
		balloon_alert(src, "<font color = '#ffffff'>Can't guard while exposed!</font>")
		return FALSE
	apply_status_effect(/datum/status_effect/buff/clash)
	return TRUE

///Proc that cancels Riposte with a small stamina penalty, unless it's an extreme case.
/mob/living/carbon/human/proc/bad_guard(msg, cheesy = FALSE, custom_value)
	stamina_add(((max_stamina * (custom_value ? custom_value : BAD_GUARD_FATIGUE_DRAIN)) / 100))
	if(cheesy)	//We tried to hit someone with Riposte (Not Limb Guard) up. Unfortunately this must be super punishing to prevent cheese.
		energy_add(-((max_energy * (custom_value ? custom_value : BAD_GUARD_FATIGUE_DRAIN)) / 100))
		Immobilize(2 SECONDS)
	if(msg)
		to_chat(src, msg)
		emote("strain", forced = TRUE)
	remove_status_effect(/datum/status_effect/buff/clash)

///Reduces Peel by some amount. Usually called after waiting out of combat for a while or by other effects (riposte / bait)
/mob/living/carbon/human/proc/purge_peel(amt)
	//Equipment slots manually picked out cus we don't have a proc for this apparently
	var/list/slots = list(wear_armor, wear_pants, wear_wrists, wear_shirt, gloves, head, shoes, wear_neck, wear_mask, wear_ring)
	for(var/slot in slots)
		if(isnull(slot) || !istype(slot, /obj/item/clothing))
			slots.Remove(slot)

	for(var/obj/item/clothing/C in slots)
		if(C.peel_count > 0)
			C.reduce_peel(amt)

///Purges the singular possible bait stack after waiting for a bit out of combat.
/mob/living/carbon/human/proc/purge_bait()
	if(!cmode)
		if(bait_stacks > 0)
			bait_stacks = 0
			to_chat(src, span_info("My focus and balance returns. I won't lose my footing if I am baited again."))

///Called by a timer after toggling cmode off.
/mob/living/carbon/human/proc/expire_peel()
	if(!cmode)
		purge_peel(99)

///A Unique Stat comparison between src and HT.
///It takes the highest stats up to 14 and lowest stats 'up to' 14.
///It compares the highest and the lowest of both targets and adds them to the probability.
///-Lower- stats are multiplied by 3. Higher stats are added as-is.
///This in essence favors someone with a more balanced statblock rather than someone who is specced 16+ into one, and 7 elsewhere.
///eg (14 Hi. & 7 Lo.) will be at a disadvantage vs (11 Hi. & 10 Lo.) (14 + 21) vs (11 + 30)
/mob/living/carbon/human/proc/measured_statcheck(mob/living/carbon/human/HT)
	var/finalprob = 40

	//We take the highest and the lowest stats, clamped to 14.
	var/max_target = min(max(HT.STASTR, HT.STACON, HT.STAWIL, HT.STAINT, HT.STAPER, HT.STASPD), 14)
	var/min_target = min(HT.STASTR, HT.STACON, HT.STAWIL, HT.STAINT, HT.STAPER, HT.STASPD)
	var/max_user = min(max(STASTR, STACON, STAWIL, STAINT, STAPER, STASPD), 14)
	var/min_user = min(STASTR, STACON, STAWIL, STAINT, STAPER, STASPD)
	
	if(max_target > max_user)
		finalprob -= max_target
	if(min_target > min_user)
		finalprob -= 3 * min_target
	
	if(max_target < max_user)
		finalprob += max_user
	if(min_target < min_user)
		finalprob += 3 * min_user

	finalprob = clamp(finalprob, 5, 75)

	if(STALUC > HT.STALUC)
		finalprob += rand(1, rand(1,25))	//good luck mathing this out, code divers
	if(STALUC < HT.STALUC)
		finalprob -= rand(1, rand(1,25))

	return prob(finalprob)

/mob/living/carbon/human/proc/has_duelist_ring()
	if(wear_ring)
		if(istype(wear_ring, /obj/item/clothing/ring/duelist))
			return TRUE
	return FALSE

/// Returns the highest armor class worn or held. Optionally writes the swimming class to the first entry.
/mob/living/carbon/human/proc/highest_ac_worn(check_hands, list/swimming_class)
	var/list/slots = list(wear_armor, wear_pants, wear_wrists, wear_shirt, gloves, head, shoes, wear_neck, wear_mask, wear_ring)
	if(check_hands)
		slots += get_active_held_item()
		slots += get_inactive_held_item()
	var/highest_ac = ARMOR_CLASS_NONE
	var/highest_swimming_ac = ARMOR_CLASS_NONE
	for(var/obj/item/clothing/C in slots)
		highest_ac = max(highest_ac, C.armor_class)
		if(swimming_class)
			var/swim_ac = isnull(C.swimming_armor_class) ? C.armor_class : C.swimming_armor_class
			highest_swimming_ac = max(highest_swimming_ac, swim_ac)
		if(highest_ac == ARMOR_CLASS_HEAVY && (!swimming_class || highest_swimming_ac == ARMOR_CLASS_HEAVY))
			break
	if(swimming_class)
		swimming_class[1] = highest_swimming_ac
	return highest_ac

