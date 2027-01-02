/mob/living/proc/attempt_dodge(datum/intent/intenty, mob/living/attacker, obj/item/striker = null)
	if(!intenty.dodgeable_intent) // If the intent is undodgeable whatsoever just skip all the math
		return FALSE
	if(HAS_TRAIT(src, TRAIT_NODEF) || !mob_can_dodge)
		return FALSE
	if(pulledby || pulling)
		return FALSE
	if(has_status_effect(/datum/status_effect/debuff/exposed) || has_status_effect(/datum/status_effect/debuff/vulnerable) || has_status_effect(/datum/status_effect/debuff/riposted))
		return FALSE
	if(loc == attacker.loc)
		return FALSE
	var/defending = has_defend_intent()
	var/datum/status_effect/buff/defense_chain/chain
	var/attacker_ref
	var/chained_dodge = FALSE
	if(defending)
		chain = has_status_effect(/datum/status_effect/buff/defense_chain)
		if(chain)
			attacker_ref = REF(attacker)
			chained_dodge = chain.opener_ref != attacker_ref
	else if(!COOLDOWN_FINISHED(src, last_dodge))
		return FALSE
	if(!chained_dodge)
		COOLDOWN_START(src, last_dodge, dodgetime)

	var/list/dirry = list()
	var/dx = x - attacker.x
	var/dy = y - attacker.y
	if(abs(dx) < abs(dy))
		if(dy > 0)
			dirry += NORTH
			dirry += WEST
			dirry += EAST
		else
			dirry += SOUTH
			dirry += WEST
			dirry += EAST
	else
		if(dx > 0)
			dirry += EAST
			dirry += SOUTH
			dirry += NORTH
		else
			dirry += WEST
			dirry += NORTH
			dirry += SOUTH
	var/turf/turfy
	if(fixedeye)
		var/dodgedir = turn(dir, 180)
		var/turf/turfcheck = get_step(src, dodgedir)
		if(turfcheck && !turfcheck.density)
			turfy = turfcheck
	if(!turfy)
		for(var/x in shuffle(dirry.Copy()))
			turfy = get_step(src,x)
			if(turfy)
				if(turfy.density)
					continue
				for(var/atom/movable/AM in turfy)
					if(AM.density)
						continue
				break
	if(!turfy)
		to_chat(src, span_boldwarning("There's nowhere to dodge to!"))
		return FALSE
	if(do_dodge(attacker, turfy, striker, intenty, defending && !chain, chained_dodge ? chain : null, attacker_ref))
		flash_fullscreen("blackflash2")
		attacker.aftermiss()
		if(has_status_effect(STATUS_EFFECT_GRAGGAR_FEAR))
			Knockdown(2 SECONDS)
		return TRUE
	if(HAS_TRAIT(src, TRAIT_MAGEARMOR))
		if(magearmor == 0)
			magearmor = 1
			apply_status_effect(/datum/status_effect/buff/magearmor)
			to_chat(src, span_boldwarning("My mage armor absorbs the hit and dissipates!"))
			return TRUE
	return FALSE

/// origin is used for multi-step dodges like jukes
/mob/living/proc/get_dodge_destinations(mob/living/attacker, atom/origin = src)
	var/dodge_dir = get_dir(attacker, origin)
	if(!dodge_dir) // dir is 0, so we're on the same tile.
		return null
	var/list/dirry = list(turn(dodge_dir, -90), dodge_dir, turn(dodge_dir, 90))
	// pick a random dir
	var/list/turf/dodge_candidates = list()
	for(var/dir_to_check in dirry)
		var/turf/dodge_candidate = get_step(origin, dir_to_check)
		if(!dodge_candidate)
			continue
		if(dodge_candidate.density)
			continue
		var/has_impassable_atom = FALSE
		for(var/atom/movable/AM in dodge_candidate)
			if(!AM.CanPass(src, dodge_candidate))
				has_impassable_atom = TRUE
				break
		if(has_impassable_atom)
			continue
		dodge_candidates += dodge_candidate
	return dodge_candidates

/mob/living/proc/do_dodge(mob/living/attacker, turf/turfy, obj/item/striker, datum/intent/strike_intent, can_open_chain = FALSE, datum/status_effect/buff/defense_chain/chain, attacker_ref)
	if(dodge_sanity)
		return FALSE
	var/chained = !!chain
	if(!chained && stamina >= max_stamina) // Out of stamina? Out of dodge
		return FALSE
	var/drained = 10
	var/drained_npc = 5
	var/obj/item/attacking_item = attacker?.used_intent?.masteritem

	var/mob/living/carbon/human/human_dodger
	if(ishuman(src))
		human_dodger = src

	var/prob2defend = attacker.defprob
	if(check_dodge_skill())
		prob2defend += (STASPD * 15)
	else
		prob2defend += (STASPD * 10)
	prob2defend -= (attacker.STASPD * 10)

	if(attacking_item)
		if(attacking_item.wbalance == WBALANCE_SWIFT && attacker.STASPD > STASPD) //nme weapon is quick, so they get a bonus based on spddiff
			prob2defend = prob2defend - ( attacking_item.wbalance * ((attacker.STASPD - STASPD) * 10) )
		prob2defend = prob2defend - (attacker.get_skill_level(attacking_item.associated_skill) * 10)

	if(!human_dodger)
		if(chained)
			prob2defend += 10
		prob2defend = clamp(prob2defend, 5, 90)
		if(client?.prefs.showrolls)
			to_chat(src, span_info("Roll to dodge... [prob2defend]%"))
		if(!prob(prob2defend))
			return FALSE

	if(human_dodger)
		if(!human_dodger?.check_armor_skill() || human_dodger?.legcuffed)
			human_dodger.Knockdown(1)
			human_dodger.drop_all_held_items()
			return FALSE
		if(attacking_item) //the enemy attacked us with a weapon
			if(!attacking_item.associated_skill) //the enemy weapon doesn't have a skill because its improvised, so penalty to attack
				prob2defend = prob2defend + 10
			else
				prob2defend = prob2defend + (human_dodger.get_skill_level(attacking_item.associated_skill) * 10)
		else //the enemy attacked us unarmed or is nonhuman
			if(attacker?.used_intent?.unarmed)
				prob2defend = prob2defend - (attacker.get_skill_level(/datum/skill/combat/unarmed) * 10)
				prob2defend = prob2defend + (human_dodger.get_skill_level(/datum/skill/combat/unarmed) * 10)

		if(HAS_TRAIT(src, TRAIT_GUIDANCE))
			prob2defend += 20

		if(HAS_TRAIT(attacker, TRAIT_GUIDANCE))
			prob2defend -= 20

		if(HAS_TRAIT(attacker, TRAIT_CURSE_RAVOX))
			prob2defend -= 40

		var/datum/status_effect/debuff/magical_blindness/magic_blind = human_dodger.has_status_effect(/datum/status_effect/debuff/magical_blindness)
		if (magic_blind)
			prob2defend -= magic_blind.effect_strength * 5 // 5% dodge chance loss per level

		// dodging while knocked down sucks ass
		if(!(mobility_flags & MOBILITY_STAND))
			prob2defend *= 0.25

		if(HAS_TRAIT(human_dodger, TRAIT_SENTINELOFWITS))
			var/sentinel = human_dodger.calculate_sentinel_bonus()
			prob2defend += sentinel

		if(HAS_TRAIT(attacker, TRAIT_ARMOUR_LIKED))
			if(HAS_TRAIT(attacker, TRAIT_FENCERDEXTERITY))
				prob2defend -= 10
		if(chained)
			prob2defend += 10
		prob2defend = clamp(prob2defend, 5, 90)

		var/dual_penalty = 0
		if(has_dual_wield_pair(get_active_held_item(), get_inactive_held_item()))
			dual_penalty = min(DUAL_WIELD_DEFENSE_PENALTY, prob2defend)
			prob2defend -= dual_penalty

		if(client?.prefs.showrolls)
			var/text = "Roll to dodge... [prob2defend]%"
			if(dual_penalty)
				text += " (Dual Wielder, -[dual_penalty]%)"
			to_chat(src, span_info(text))

		if(!prob2defend || (!prob(prob2defend) && !ancestor_reroll(prob2defend)))
			return FALSE
		if(!attacker?.mind) // For NPC, reduce the drained to 5 stamina
			drained = drained_npc
		if(!chained && !human_dodger.stamina_add(max(drained,5)))
			to_chat(src, span_warning("I'm too tired to dodge!"))
			return FALSE
		if(chained)
			refresh_defense_chain(attacker, chain, attacker_ref)
		else if(can_open_chain)
			register_paid_defense(attacker)

	// Should only show success cause it terminates earlier otherwise
	if(client)
		log_combat(src, attacker, "dodged", null, defense_log_note(attacker))
	dodge_sanity = TRUE
	playsound(src, 'sound/combat/dodge.ogg', 100, FALSE)
	throw_at(turfy, 1, 2, src, FALSE)
	if(drained > 0)
		visible_message(span_warning("<b>[src]</b> dodges [attacker]'s attack!"), blind_cue = "I hear someone dodge a blow!")
	else
		visible_message(span_warning("<b>[src]</b> easily dodges [attacker]'s attack!"), blind_cue = "I hear someone dodge a blow!")
	if(!chained && strike_intent?.reach && (striker || istype(strike_intent, INTENT_HARM)))
		var/spare_reach = strike_intent.reach - get_dist(src, attacker)
		if(spare_reach >= 0)
			try_weapon_clip(attacker, striker, spare_reach)
	if(client && (ishuman(attacker) || attacker.mind) && HAS_TRAIT(src, TRAIT_COMBAT_AWARE))
		var/text = "[bodyzone2readablezone(attacker.zone_selected)]..."
		if(HAS_TRAIT(attacker, TRAIT_DECEIVING_MEEKNESS))
			if(prob(10))
				text = "<i>Can't tell...</i>"
				attacker.balloon_alert(src, text)
		else
			attacker.balloon_alert(src, text)
	dodge_sanity = FALSE
	return TRUE

/// Only the dodger's active item is exposed. Spare reach beyond the first tile adds to the chance.
/mob/living/proc/try_weapon_clip(mob/living/attacker, obj/item/striker, spare_reach)
	var/obj/item/weapon = get_active_held_item()
	if(!weapon || QDELETED(weapon))
		return
	if(striker && (QDELETED(striker) || (striker != attacker.get_active_held_item() && striker != attacker.get_inactive_held_item())))
		return
	if(!istype(weapon, /obj/item/rogueweapon) && !istype(weapon, /obj/item/gun))
		return
	var/chance = 50 + (weapon.wlength - WLENGTH_NORMAL) * 10 + max(0, spare_reach - 1) * 10
	chance += (attacker.STALUC - STALUC) * 5
	if(!prob(chance))
		return

	var/wear = weapon.max_blade_int ? CLIP_BLADE_WEAR : INTEG_PARRY_DECAY_NOSHARP
	var/sharp_loss = SHARPNESS_ONHIT_DECAY
	if(istype(attacker.rmb_intent, /datum/rmb_intent/strong))
		wear += STRONG_INTG_BONUS
		sharp_loss += STRONG_SHP_BONUS
	// Use direct equipment damage so deflection cannot reduce wear to a single point.
	weapon.take_damage(wear, BRUTE, striker ? striker.d_type : BCLASS_BLUNT, TRUE, null, 0, TRUE)
	if(!QDELETED(weapon) && weapon.max_blade_int)
		weapon.remove_bintegrity(sharp_loss, src)
	attacker.visible_message(span_warning("<b>[attacker]</b> clips [src]'s weapon!"), blind_cue = "I hear a weapon clip another!")
	playsound(attacker, 'sound/misc/weapon_clip.ogg', 100)
