/datum/sex_controller/proc/knot_penis_type()
	var/obj/item/organ/penis/penis = user.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		return FALSE
	if(!penis.functional)
		return FALSE
	switch(penis.penis_type)
		if(PENIS_TYPE_KNOTTED,PENIS_TYPE_EQUINE_KNOTTED, PENIS_TYPE_TAPERED_KNOTTED,PENIS_TYPE_TAPERED_DOUBLE_KNOTTED,PENIS_TYPE_BARBED_KNOTTED)
			return TRUE
	return FALSE

/datum/sex_controller/proc/double_penis_type()
	var/obj/item/organ/penis/penis = user.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		return FALSE
	if(!penis.functional)
		return FALSE
	switch(penis.penis_type)
		if(PENIS_TYPE_TAPERED_DOUBLE,PENIS_TYPE_TAPERED_DOUBLE_KNOTTED)
			return TRUE
	return FALSE

/datum/sex_controller/proc/get_outgoing_knot(mob/living/carbon/human/partner)
	if(knotted_status != KNOTTED_AS_TOP || !partner)
		return null
	if(knotted_recipient == partner)
		return src
	if(second_outgoing_knot?.knotted_recipient == partner)
		return second_outgoing_knot
	return null

/datum/sex_controller/proc/knot_check_remove(action_path)
	var/datum/sex_action/action = SEX_ACTION(action_path)
	if(!action || !user?.sexcon || !target?.sexcon)
		return
	var/forced_insertion = force >= SEX_FORCE_EXTREME && speed >= SEX_SPEED_EXTREME
	user.sexcon.release_overlapping_knot(action.user_sex_part & ~action.passive_user_parts, target, action.uses_both_cocks, forced_insertion)
	target.sexcon.release_overlapping_knot(action.target_sex_part & ~action.passive_target_parts, user)

/datum/sex_controller/proc/release_overlapping_knot(parts, mob/living/carbon/human/partner, uses_both = FALSE, forced = FALSE)
	var/overlap = parts & knotted_part
	if(!overlap)
		return
	if(knotted_status == KNOTTED_AS_TOP)
		if(!uses_both && !knot_uses_both && double_penis_type())
			// A single action with another partner can use the free half.
			var/datum/sex_controller/existing = get_outgoing_knot(partner)
			existing?.knot_remove(forceful_removal = forced)
			return
		second_outgoing_knot?.knot_remove(forceful_removal = forced)
	else if(overlap == SEX_PART_EARS && knotted_part_partner == SEX_PART_EARS)
		return
	knot_remove(forceful_removal = forced)

/// A single climax ends both action loops. Check the other live action before arousal resets.
/datum/sex_controller/proc/try_other_panel_knot(datum/sex_controller/driver, mob/living/carbon/human/partner)
	if(!double_penis_type() || !knot_penis_type() || knot_uses_both || second_outgoing_knot)
		return
	for(var/datum/sex_controller/slot in get_participating_panel_actions())
		if(slot == driver || QDELETED(slot) || !slot.panel_action_still_active(slot.panel_action_session))
			continue
		if(slot.target != slot.panel_triumph_target || world.time >= slot.panel_action_deadline)
			continue
		var/reversed = slot.target == user
		var/mob/living/carbon/human/other = reversed ? slot.user : slot.target
		if(other == partner || other == user || get_outgoing_knot(other))
			continue
		var/datum/sex_action/action = SEX_ACTION(slot.current_action)
		if(!action?.knot_on_finish || action.uses_both_cocks || !(SEX_PART_COCK & (reversed ? action.target_sex_part : action.user_sex_part)))
			continue
		if(!slot.panel_switch_pair_available() || !slot.can_perform_action(slot.current_action, slot.user.incapacitated()) || !slot.reservation_still_valid(action))
			continue
		knot_try(action, reversed, other, slot)
		var/datum/sex_controller/tie = get_outgoing_knot(other)
		if(tie)
			var/orifice = tie.knotted_part_partner
			deliver_panel_climax(other, orifice, !!(orifice & SEX_PART_JAWS), slot, FALSE)
		return

/datum/sex_controller/proc/knot_try(datum/sex_action/knot_action = null, knot_swap_roles = FALSE, mob/living/carbon/human/knot_btm = null, datum/sex_controller/driver = src)
	var/datum/sex_action/action = knot_action
	if(!action)
		if(!driver.current_action)
			return
		action = SEX_ACTION(driver.current_action)
	if(!action.knot_on_finish) // the current action does not support knot climaxing, abort
		return

	var/top_knotted_part = knot_swap_roles ? action.target_sex_part : action.user_sex_part
	var/bottom_knotted_part = knot_swap_roles ? action.user_sex_part : action.target_sex_part
	if(!(top_knotted_part & SEX_PART_COCK))
		return

	// btm is the receptive participant; explicitly passed for inverted-role actions (riding, blowjob) where self.target may not point at the rider/sucker
	var/mob/living/carbon/human/btm = knot_btm ? knot_btm : target
	if(!btm)
		return
	var/datum/sex_controller/user_sexcon = user?.sexcon
	var/datum/sex_controller/btm_sexcon = btm?.sexcon
	if(!user_sexcon || !btm_sexcon)
		return

	var/datum/sex_partner_panel/top_window = LAZYACCESS(user_sexcon.partner_panels, btm)
	var/top_uses_knot = knot_swap_roles ? top_window?.do_knot_action : driver.do_knot_action
	var/btm_forced = knot_swap_roles && driver.do_knot_action_as_bottom && !top_uses_knot
	if(!top_uses_knot && !btm_forced)
		return
	if(!user.sexcon.knot_penis_type()) // don't have that dog in 'em
		return
	if(!btm.erp_panel_enabled())
		return
	if((bottom_knotted_part & SEX_PART_EARS) && !both_allow_aural_interactions(user, btm))
		return
	if(user_sexcon.considered_limp())
		if(!user.sexcon.knotted_status)
			to_chat(user, span_notice("My [user.sexcon.get_knot_synonym()] was too soft to tie."))
		if(!btm.sexcon.knotted_status)
			if(btm_forced)
				to_chat(btm, span_notice("They are too soft to knot..."))
			else
				to_chat(btm, span_notice("I feel their deflated [user.sexcon.get_knot_synonym()] slip out."))
		return

	if(user_sexcon.knotted_status == KNOTTED_AS_TOP && !user_sexcon.get_outgoing_knot(btm))
		if(!double_penis_type() || action.uses_both_cocks || user_sexcon.knot_uses_both || user_sexcon.second_outgoing_knot)
			return

	var/add_second_ear_knot = bottom_knotted_part == SEX_PART_EARS && btm_sexcon.knotted_status == KNOTTED_AS_BTM && btm_sexcon.knotted_part_partner == SEX_PART_EARS && !btm_sexcon.get_received_knot(user)
	if(bottom_knotted_part == SEX_PART_EARS && btm_sexcon.second_ear_knot)
		return

	var/target_knotted_part = SEX_PART_NULL
	if(!add_second_ear_knot && btm_sexcon.knotted_status)
		btm_sexcon.second_ear_knot?.knot_remove(notify = FALSE)
		btm_sexcon.second_outgoing_knot?.knot_remove(notify = FALSE)
		var/repeated_customer = btm.sexcon.knotted_owner == user ? TRUE : FALSE // we're knotting the same character we were already knotted to, don't remove the status effects (this fixes a weird perma stat debuff if we try to remove/apply the same effect in the same tick)
		var/target_is_a_bottom = btm.sexcon.knotted_status == KNOTTED_AS_BTM // keep the same status effect in place, they're still getting topped
		if(target_is_a_bottom)
			target_knotted_part = btm.sexcon.knotted_part // store so we can combine with the new action occupied part flags
		btm.sexcon.knot_remove(notify = FALSE, keep_btm_status = target_is_a_bottom, keep_top_status = repeated_customer)
		if(target_is_a_bottom && !btm.has_status_effect(/datum/status_effect/knot_fucked_stupid)) // if the target is getting double teamed, give them the fucked stupid status
			btm.apply_status_effect(/datum/status_effect/knot_fucked_stupid)
	var/datum/sex_controller/tie = user_sexcon
	if(user_sexcon.knotted_status == KNOTTED_AS_BTM)
		user_sexcon.knot_remove_all()
	else if(user_sexcon.knotted_status == KNOTTED_AS_TOP)
		tie = new(user)
		user_sexcon.second_outgoing_knot = tie
	var/we_got_baothad = user.patron && istype(user.patron, /datum/patron/inhumen/baotha)
	if(we_got_baothad && !btm.has_status_effect(/datum/status_effect/knot_fucked_stupid)) // as requested, if the top is of the baotha faith
		btm.apply_status_effect(/datum/status_effect/knot_fucked_stupid)

	tie.bind_outgoing_knot(btm, top_knotted_part, bottom_knotted_part, btm_forced, action.uses_both_cocks, driver.force, driver.do_subtle_action)
	if(add_second_ear_knot)
		btm_sexcon.second_ear_knot = tie
	else
		btm_sexcon.knotted_owner = user
		btm_sexcon.knotted_recipient = btm
		btm_sexcon.knotted_status = KNOTTED_AS_BTM
		btm_sexcon.knotted_part = bottom_knotted_part | target_knotted_part
		btm_sexcon.knotted_part_partner = bottom_knotted_part
		btm_sexcon.knotted_forced_by_bottom = btm_forced
	log_combat(user, btm, "Started knot tugging")

	if(driver.force > SEX_FORCE_MID) // if using force above default
		if(driver.force >= SEX_FORCE_EXTREME) // damage if set to max force
			var/head_knot = bottom_knotted_part & (SEX_PART_JAWS | SEX_PART_EARS)
			var/damage = head_knot ? 10 : 30
			var/body_zone = head_knot ? BODY_ZONE_HEAD : BODY_ZONE_CHEST
			var/obj/item/bodypart/affecting = btm.get_bodypart(body_zone)
			if(affecting && affecting.brute_dam < 150-damage) // cap damage applied
				// Original call retained for rollback; include attachment damage in the quirk resistance.
				// btm.apply_damage(damage, BRUTE, body_zone)
				btm.apply_panel_brute_damage(damage, body_zone)
			btm.sexcon.try_do_pain_effect(PAIN_HIGH_EFFECT, FALSE)
		else
			btm.sexcon.try_do_pain_effect(PAIN_MILD_EFFECT, FALSE)
		btm.Stun(80) // stun for dramatic effect
	var/message_range = (bottom_knotted_part & SEX_PART_EARS) && driver.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE
	if(btm_forced)
		var/knot_word_force = user.sexcon.get_knot_synonym()
		btm.visible_message(span_notice("[btm] forces [btm.p_them()]self down onto [user]'s [knot_word_force]!"), span_notice("I force myself down onto their [knot_word_force]!"), vision_distance = message_range)
		to_chat(user, span_notice("They forced themselves onto my [user.sexcon.get_knot_synonym()]!"))
	else
		var/knot_word_tie = user.sexcon.get_knot_synonym()
		user.visible_message(span_notice("[user] ties their [knot_word_tie] inside of [btm]!"), span_notice("I tie my [knot_word_tie] inside of [btm]."), vision_distance = message_range)
	if(btm.stat != DEAD)
		switch(BitCount(btm.sexcon.knotted_part & ALL_KNOTTABLE_SEX_PARTS) + !!btm_sexcon.second_ear_knot)
			if(1)
				to_chat(btm, btm_forced ? span_userdanger("You forced their knot inside yourself!") : span_userdanger("You have been knotted!"))
			if(2)
				to_chat(btm, span_userdanger("You have been double-knotted!"))
			if(3)
				to_chat(btm, span_userdanger("You have been triple-knotted!"))
			if(4)
				to_chat(btm, span_userdanger("You have been quad-knotted!"))
			if(5)
				to_chat(btm, span_userdanger("You have been quintuple-knotted!"))
		if(we_got_baothad)
			to_chat(btm, span_userdanger("Baothan magick infuses within, you can't think straight!"))
	if(!btm.has_status_effect(/datum/status_effect/knot_tied)) // only apply status if we don't have it already
		btm.apply_status_effect(/datum/status_effect/knot_tied)
	if(!user.has_status_effect(/datum/status_effect/knotted)) // only apply status if we don't have it already
		user.apply_status_effect(/datum/status_effect/knotted)
	btm.remove_status_effect(/datum/status_effect/knot_gaped)
	GLOB.azure_round_stats[STATS_KNOTTED]++
	if(!islupian(user)) // only add to counter if top isn't a Lupian (for lore reasons)
		GLOB.azure_round_stats[STATS_KNOTTED_NOT_LUPIANS]++

/datum/sex_controller/proc/bind_outgoing_knot(mob/living/carbon/human/partner, own_part, partner_part, forced, uses_both, tie_force, subtle, session = null)
	// A tie keeps its identity when the other partner leaves.
	var/static/next_session = 0
	knot_session = session || ++next_session
	knotted_owner = user
	knotted_recipient = partner
	knotted_status = KNOTTED_AS_TOP
	knotted_part = own_part
	knotted_part_partner = partner_part
	knotted_forced_by_bottom = forced
	knot_uses_both = uses_both
	knot_force = tie_force
	knot_subtle = subtle
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(knot_movement), TRUE)
	RegisterSignal(partner, COMSIG_MOVABLE_MOVED, PROC_REF(knot_movement), TRUE)


/datum/sex_controller/proc/knot_movement_mods_remove_his_knot_ty(mob/living/carbon/human/top, mob/living/carbon/human/btm)
	var/obj/item/organ/penis/penor = top.getorganslot(ORGAN_SLOT_PENIS)
	if(!penor)
		return FALSE
	penor.Remove(top)
	penor.forceMove(top.drop_location())
	penor.add_mob_blood(top)
	playsound(get_turf(top), 'sound/combat/dismemberment/dismem (5).ogg', 80, TRUE)
	playsound(get_turf(top), 'sound/vo/male/tomscream.ogg', 80, TRUE)
	// Original call retained for rollback; suppress the attachment pain notice for this quirk.
	// to_chat(top, span_userdanger("You feel a sharp pain as your [top.sexcon.get_knot_synonym()] is torn asunder!"))
	top.show_panel_pain_message(span_userdanger("You feel a sharp pain as your [top.sexcon.get_knot_synonym()] is torn asunder!"))
	to_chat(btm, span_userdanger("You feel their [top.sexcon.get_knot_synonym()] withdraw faster than you can process!"))
	top.sexcon.second_outgoing_knot?.knot_remove(forceful_removal = TRUE, notify = FALSE)
	top.sexcon.knot_remove(forceful_removal = TRUE, notify = FALSE)
	log_combat(btm, top, "Top had their cock ripped off (knot tugged too far)")
	return TRUE

/datum/sex_controller/proc/get_received_knot(mob/living/carbon/human/owner)
	if(knotted_status != KNOTTED_AS_BTM || !owner)
		return null
	if(knotted_owner == owner)
		return owner.sexcon?.get_outgoing_knot(user)
	if(second_ear_knot?.user == owner)
		return second_ear_knot
	return null

/datum/sex_controller/proc/get_knot_size()
	var/mob/living/carbon/human/top = knotted_owner
	if(!ishuman(top) || QDELETED(top))
		return DEFAULT_PENIS_SIZE
	var/obj/item/organ/penis/organ = top.getorganslot(ORGAN_SLOT_PENIS)
	if(istype(organ) && HAS_TRAIT(top, TRAIT_FAT_KNOT))
		return MAX_PENIS_SIZE
	return organ ? organ.penis_size : DEFAULT_PENIS_SIZE

/datum/sex_controller/proc/knot_requires_manual_release()
	return knotted_status != KNOTTED_NULL && get_knot_size() > DEFAULT_PENIS_SIZE

/datum/sex_controller/proc/can_recipient_release_knot()
	return knotted_status == KNOTTED_AS_TOP && (knotted_forced_by_bottom || knot_requires_manual_release())

/datum/sex_controller/proc/knot_movement_consent_valid()
	if(knotted_part_partner & SEX_PART_EARS)
		return both_allow_aural_interactions(knotted_owner, knotted_recipient)
	var/mob/living/carbon/human/top = knotted_owner
	var/mob/living/carbon/human/btm = knotted_recipient
	return ishuman(top) && ishuman(btm) && top.erp_panel_enabled() && btm.erp_panel_enabled()

/datum/sex_controller/proc/restore_knot_movement(mob/living/carbon/human/mover, atom/oldloc)
	if(!oldloc || QDELETED(oldloc) || mover.loc == oldloc)
		return
	var/datum/sex_controller/mover_controller = mover.sexcon
	if(!mover_controller)
		return
	mover_controller.knot_movement_restoring = TRUE
	mover.forceMove(oldloc)
	mover_controller.knot_movement_restoring = FALSE

/datum/sex_controller/proc/knot_movement(atom/movable/mover, atom/oldloc, direction)
	SIGNAL_HANDLER
	if(QDELETED(mover))
		return
	if(!ishuman(mover)) // this should never hit, but if it does remove callback
		UnregisterSignal(mover, COMSIG_MOVABLE_MOVED)
		return
	var/mob/living/carbon/human/user = mover
	var/datum/sex_controller/mover_sexcon = user?.sexcon
	if(!mover_sexcon)
		UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
		return
	if(knotted_status != KNOTTED_AS_TOP || (mover != knotted_owner && mover != knotted_recipient))
		UnregisterSignal(mover, COMSIG_MOVABLE_MOVED)
		return
	if(knot_movement_restoring || mover_sexcon.knot_movement_restoring)
		return
	var/datum/sex_controller/owner = knotted_owner?.sexcon
	if(!owner || (mover != knotted_owner && mover_sexcon.tugging_knot && get_knot_size() >= DEFAULT_PENIS_SIZE))
		return
	// The secondary controller may be promoted and deleted before the timer runs.
	addtimer(CALLBACK(owner, PROC_REF(check_knot_movement), knotted_recipient, knot_session, mover == knotted_owner, oldloc), 1)

/datum/sex_controller/proc/check_knot_movement(mob/living/carbon/human/partner, session, owner_moved, atom/oldloc)
	var/datum/sex_controller/tie = get_outgoing_knot(partner)
	if(!tie || tie.knot_session != session)
		return
	if(tie.get_knot_size() < DEFAULT_PENIS_SIZE)
		tie.knot_remove()
	else if(owner_moved)
		tie.knot_movement_top(oldloc, session)
	else
		tie.knot_movement_btm(oldloc, session)

/datum/sex_controller/proc/handle_dual_ear_knot_movement(mob/living/carbon/human/mover, atom/oldloc)
	var/mob/living/carbon/human/recipient = knotted_recipient
	var/datum/sex_controller/receiver = recipient?.sexcon
	if(!receiver?.second_ear_knot)
		return FALSE
	if(mover.loc == oldloc)
		return TRUE
	if(mover == recipient)
		var/datum/sex_controller/first_knot = receiver.get_received_knot(receiver.knotted_owner)
		for(var/datum/sex_controller/other_knot in list(first_knot, receiver.second_ear_knot))
			var/mob/living/carbon/human/owner = other_knot?.knotted_owner
			if(owner && !QDELETED(owner) && other_knot.knot_movement_consent_valid() && other_knot.knot_requires_manual_release() && !recipient.Adjacent(owner))
				other_knot.restore_knot_movement(recipient, oldloc)
				return TRUE
	if(!recipient.Adjacent(knotted_owner))
		if(knot_requires_manual_release())
			restore_knot_movement(mover, oldloc)
		else
			knot_remove(forceful_removal = TRUE)
	return TRUE

/datum/sex_controller/proc/knot_movement_top(atom/oldloc, session)
	if(knotted_status != KNOTTED_AS_TOP || knot_session != session)
		return
	var/mob/living/carbon/human/top = knotted_owner
	var/mob/living/carbon/human/btm = knotted_recipient
	if(!ishuman(btm) || QDELETED(btm) || !ishuman(top) || QDELETED(top) || !top?.sexcon || !btm?.sexcon)
		knot_exit()
		return
	if(!knot_movement_consent_valid())
		knot_remove()
		return
	var/large_knot = knot_requires_manual_release()
	if(btm.sexcon.second_ear_knot && !large_knot && top.sexcon.considered_limp())
		knot_remove()
		return
	if(handle_dual_ear_knot_movement(top, oldloc))
		return
	if(prob(10) && top.m_intent == MOVE_INTENT_WALK && (btm in top.buckled_mobs)) // if the two characters are being held in a fireman carry, let them muturally get pleasure from it
		var/obj/item/organ/penis/penis = top.getorganslot(ORGAN_SLOT_PENIS)
		top.sexcon.perform_sex_action(btm, penis?.penis_size > DEFAULT_PENIS_SIZE ? 6.0 : 3.0, 2, FALSE, involved_penis = penis)
		btm.sexcon.handle_passive_ejaculation()
		if(prob(50))
			to_chat(top, span_love("I feel [btm] tightening over my [top.sexcon.get_knot_synonym()]."))
			to_chat(btm, span_love("I feel [top] rubbing inside."))
		return
	if((top.pulling == btm || btm.pulling == top) && (!large_knot || (top.z == btm.z && get_dist(top, btm) <= 1)))
		return
	if(!large_knot && top.sexcon.considered_limp())
		knot_remove()
		return
	var/lupineisop = top.STASTR > (btm.STACON + 3) // if the stat difference is too great, don't attempt to disconnect on run
	if(!large_knot && !lupineisop && top.m_intent == MOVE_INTENT_RUN && (top.mobility_flags & MOBILITY_STAND)) // pop it
		knot_remove(forceful_removal = TRUE)
		return
	var/dist = get_dist(top, btm)
	var/dragging = dist > 1 && dist < 6
	if(dragging)
		btm.sexcon.tugging_knot = TRUE
		for(var/i in 1 to 3) // try moving three times
			step_towards(btm, top)
			dist = get_dist(top, btm)
			if(dist <= 1)
				break
		btm.sexcon.tugging_knot = FALSE
	if(dist > 1) // if we couldn't move them closer, force the knot out
		if(large_knot)
			restore_knot_movement(top, oldloc)
			return
		if(dist > 10 && knot_movement_mods_remove_his_knot_ty(top, btm)) // teleported or something else
			return
		knot_remove(forceful_removal = TRUE)
		return
	if(top.loc.z != btm.loc.z) // we're not on the same sector
		var/diff_in_z = top.loc.z - btm.loc.z
		var/turf/T
		switch(diff_in_z)
			if(1) // bottom is below top, check above bottom
				T = get_step_multiz(btm, UP)
				if(btm.mobility_flags & MOBILITY_STAND) // the bottom is hanging by the knot, knock them down
					btm.Knockdown(10)
			if(-1) // bottom is above top, check above top
				T = get_step_multiz(top, UP)
			else // sector difference is too great, force a disconnect
				T = null
		if(!T || !istype(T, /turf/open/transparent/openspace))
			if(large_knot)
				restore_knot_movement(top, oldloc)
				return
			knot_remove(forceful_removal = TRUE)
			return
	btm.face_atom(top)
	top.set_pull_offsets(btm, GRAB_AGGRESSIVE)
	// Charge only the completed drag step, without a persistent speed modifier.
	if(dragging && top.client)
		top.client.move_delay = max(world.time, top.client.move_delay) + 0.5
	if(!top.IsStun() && prob(top.cmode ? 20 : 7))
		top.sexcon.try_do_pain_effect(PAIN_MILD_EFFECT, FALSE)
	if(!btm.IsStun())
		if(prob(5))
			btm.emote_erp("groan")
			btm.sexcon.try_do_pain_effect(PAIN_MED_EFFECT, FALSE)
			btm.Stun(15)
		else if(prob(3))
			btm.emote_erp("painmoan", bypass_cooldown = FALSE)
		else if(knotted_part_partner&SEX_PART_JAWS && btm.getOxyLoss() < 50) // if the current top knotted them orally
			// Original direct damage call retained for rollback; use panel resistance instead.
			// btm.adjustOxyLoss(1)
			btm.adjust_panel_oxygen_loss(1)

/datum/sex_controller/proc/knot_movement_btm(atom/oldloc, session)
	if(knotted_status != KNOTTED_AS_TOP || knot_session != session)
		return
	var/mob/living/carbon/human/top = knotted_owner
	var/mob/living/carbon/human/btm = knotted_recipient
	if(!ishuman(btm) || QDELETED(btm) || !ishuman(top) || QDELETED(top) || !top?.sexcon || !btm?.sexcon)
		knot_exit()
		return
	if(!knot_movement_consent_valid())
		knot_remove()
		return
	var/large_knot = knot_requires_manual_release()
	if(!large_knot && top.stat >= SOFT_CRIT) // only removed if the knot owner is injured/asleep/dead
		knot_remove()
		return
	if((btm.pulling == top || top.pulling == btm) && (!large_knot || (top.z == btm.z && get_dist(top, btm) <= 1)))
		return
	if(!large_knot && top.sexcon.considered_limp())
		knot_remove()
		return
	if(handle_dual_ear_knot_movement(btm, oldloc))
		return
	var/dist = get_dist(top, btm)
	if(dist > 1 &&  dist < 6) // attempt to move the knot recipient to a minimum of 1 tiles away from the knot owner, so they trail behind
		btm.sexcon.tugging_knot = TRUE
		for(var/i in 1 to 3)
			step_towards(btm, top)
			dist = get_dist(top, btm)
			if(dist <= 1)
				break
		btm.sexcon.tugging_knot = FALSE
	if(dist > (large_knot ? 1 : 2))
		if(large_knot)
			restore_knot_movement(btm, oldloc)
			return
		if(dist > 10 && knot_movement_mods_remove_his_knot_ty(top, btm)) // teleported or something else
			return
		knot_remove(forceful_removal = TRUE)
		return
	if(top.loc.z != btm.loc.z) // we're not on the same sector
		var/diff_in_z = top.loc.z - btm.loc.z
		var/turf/T
		switch(diff_in_z)
			if(1) // bottom is below top, check above bottom
				T = get_step_multiz(btm, UP)
				if(btm.mobility_flags & MOBILITY_STAND) // the bottom is hanging by the knot, knock them down
					btm.Knockdown(10)
			if(-1) // bottom is above top, check above top
				T = get_step_multiz(top, UP)
			else // sector difference is too great, force a disconnect
				T = null
		if(!T || !istype(T, /turf/open/transparent/openspace))
			if(large_knot)
				restore_knot_movement(btm, oldloc)
				return
			knot_remove(forceful_removal = TRUE)
			return
	top.set_pull_offsets(btm, GRAB_AGGRESSIVE)
	if(btm.mobility_flags & MOBILITY_STAND)
		if(btm.m_intent == MOVE_INTENT_RUN) // running only makes this worse, darling
			btm.Knockdown(10)
			btm.Stun(30)
			btm.emote("groan", forced = TRUE)
			return
	if(!btm.IsStun())
		if(prob(10))
			btm.emote("groan", forced = TRUE)
			btm.sexcon.try_do_pain_effect(PAIN_MED_EFFECT, FALSE)
			btm.Stun(15)
			if(knotted_part_partner&SEX_PART_JAWS && btm.getOxyLoss() < 50) // if the current top knotted them orally
				// Original direct damage call retained for rollback; use panel resistance instead.
				// btm.adjustOxyLoss(3)
				btm.adjust_panel_oxygen_loss(3)
		else if(prob(4))
			btm.emote("painmoan")
	addtimer(CALLBACK(src, PROC_REF(knot_movement_btm_after), session), 0.1 SECONDS)

/datum/sex_controller/proc/knot_movement_btm_after(session)
	if(knotted_status != KNOTTED_AS_TOP || knot_session != session)
		return
	var/mob/living/carbon/human/top = knotted_owner
	var/mob/living/carbon/human/btm = knotted_recipient
	if(!ishuman(btm) || QDELETED(btm) || !ishuman(top) || QDELETED(top))
		return
	btm.face_atom(top)

/datum/sex_controller/proc/knot_remove(forceful_removal = FALSE, notify = TRUE, keep_top_status = FALSE, keep_btm_status = FALSE, mob/living/carbon/human/remover = null)
	var/mob/living/carbon/human/top = knotted_owner
	var/mob/living/carbon/human/btm = knotted_recipient
	var/datum/sex_controller/top_sexcon = top?.sexcon
	var/datum/sex_controller/btm_sexcon = btm?.sexcon
	var/btm_removed = remover == btm && remover != top
	if((ishuman(top) && !QDELETED(top) && !top_sexcon) || (ishuman(btm) && !QDELETED(btm) && !btm_sexcon))
		knot_exit(keep_top_status, keep_btm_status)
		return
	if(ishuman(btm) && !QDELETED(btm) && ishuman(top) && !QDELETED(top))
		var/datum/sex_controller/tie = top_sexcon.get_outgoing_knot(btm)
		if(!tie)
			knot_exit(keep_top_status, keep_btm_status)
			return
		var/knot_part = tie.knotted_part_partner
		if((knot_part & SEX_PART_EARS) && !both_allow_aural_interactions(top, btm))
			knot_exit(keep_top_status, keep_btm_status)
			return
		var/datum/sex_partner_panel/top_window = LAZYACCESS(top_sexcon.partner_panels, btm)
		var/datum/sex_partner_panel/remover_window = btm_removed ? LAZYACCESS(btm_sexcon.partner_panels, top) : top_window
		var/subtle = remover_window ? remover_window.do_subtle_action : tie.knot_subtle
		var/message_range = (knot_part & SEX_PART_EARS) && subtle ? 1 : DEFAULT_MESSAGE_RANGE
		var/load_color = top_sexcon.get_testicle_load_color()
		if(forceful_removal)
			var/head_knot = knot_part & (SEX_PART_JAWS | SEX_PART_EARS)
			var/damage = head_knot ? 10 : 30
			if (top.sexcon.arousal > MAX_AROUSAL / 4 || top.sexcon.manual_arousal > SEX_MANUAL_AROUSAL_PARTIAL) // considered still hard, let it rip like a beyblade
				damage *= 2
				btm.Knockdown(10)
				if(notify && !keep_btm_status && !(knot_part & SEX_PART_EARS) && !btm.has_status_effect(/datum/status_effect/knot_gaped)) // apply gaped status if extra forceful pull (only if we're not reknotting target)
					btm.apply_status_effect(/datum/status_effect/knot_gaped, load_color)
			if((top_window ? top_window.force : tie.knot_force) >= SEX_FORCE_EXTREME) // only apply damage if top force is set to max
				var/body_zone = head_knot ? BODY_ZONE_HEAD : BODY_ZONE_CHEST
				var/obj/item/bodypart/affecting = btm.get_bodypart(body_zone)
				if(affecting && affecting.brute_dam < 150-damage) // cap damage applied
					// Original call retained for rollback; include attachment damage in the quirk resistance.
					// btm.apply_damage(damage, BRUTE, body_zone)
					btm.apply_panel_brute_damage(damage, body_zone)
			btm.Stun(80)
			playsound(btm, 'sound/misc/mat/pop.ogg', 100, TRUE, -2, ignore_walls = FALSE)
			playsound(top, 'sound/misc/mat/segso.ogg', 50, TRUE, -2, ignore_walls = FALSE)
			// Original call retained for rollback; route critical pain through the quirk sound substitution; other emotes still run.
			// btm.emote("paincrit", forced = TRUE)
			btm.panel_pain_emote("paincrit", forced = TRUE)
			if(notify)
				var/knot_word_yank = top.sexcon.get_knot_synonym()
				if(btm_removed)
					btm.visible_message(span_notice("[btm] yanks [btm.p_them()]self free from [top]'s [knot_word_yank]!"), span_notice("I yank myself free from [top]'s [knot_word_yank]!"), vision_distance = message_range)
				else
					top.visible_message(span_notice("[top] yanks their [knot_word_yank] out of [btm]!"), span_notice("I yank my [knot_word_yank] out from [btm]."), vision_distance = message_range)
			btm.sexcon.try_do_pain_effect(PAIN_HIGH_EFFECT, FALSE)
		else if(notify)
			playsound_erp(btm, 'sound/misc/mat/insert (1).ogg', 50, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			var/knot_word_slip = top.sexcon.get_knot_synonym()
			if(btm_removed)
				btm.visible_message(span_notice("[btm] slips free from [top]'s [knot_word_slip]!"), span_notice("I slip free from [top]'s [knot_word_slip]."), vision_distance = message_range)
			else
				top.visible_message(span_notice("[top] slips their [knot_word_slip] out of [btm]!"), span_notice("I slip my [knot_word_slip] out from [btm]."), vision_distance = message_range)
			btm.emote_erp("painmoan")
			btm.sexcon.try_do_pain_effect(PAIN_MILD_EFFECT, FALSE)
		if(knot_part != SEX_PART_EARS || get_location_accessible(btm, BODY_ZONE_PRECISE_EARS))
			add_cum_floor(get_turf(btm), load_color = load_color)
		// The climax already delivered the load. For an internal knot, only start the deferred leakage.
		var/knot_orifice = knot_part & (SEX_PART_CUNT | SEX_PART_ANUS | SEX_PART_SLIT_SHEATH | SEX_PART_EARS)
		if(knot_orifice & ~SEX_PART_EARS)
			btm.apply_beast_scent(top)
			var/top_redolent = HAS_TRAIT(top, TRAIT_REDOLENT)
			var/bottom_redolent = HAS_TRAIT(btm, TRAIT_REDOLENT)
			if(top_redolent && !bottom_redolent)
				top.redolent_apply_contact_stink(btm)
			else if(bottom_redolent && !top_redolent)
				btm.redolent_apply_contact_stink(top)
		if(knot_orifice)
			apply_creampie_drip(btm, knot_orifice, use_long = top_sexcon.get_production_testicle_size() > DEFAULT_TESTICLES_SIZE, added_duration = top_sexcon.get_leakage_duration(), load_color = load_color)
	knot_exit(keep_top_status, keep_btm_status)

/datum/sex_controller/proc/knot_remove_all()
	second_outgoing_knot?.knot_remove()
	second_ear_knot?.knot_remove()
	knot_remove()

/datum/sex_controller/proc/knot_exit(keep_top_status = FALSE, keep_btm_status = FALSE)
	var/mob/living/carbon/human/top = knotted_owner
	var/mob/living/carbon/human/btm = knotted_recipient
	var/datum/sex_controller/top_controller = src
	if(knotted_status == KNOTTED_AS_BTM)
		top_controller = top?.sexcon?.get_outgoing_knot(btm)
	var/datum/sex_controller/bottom_controller = btm?.sexcon
	if(top_controller?.knotted_status == KNOTTED_AS_TOP && top_controller.knotted_recipient == btm)
		top_controller.detach_outgoing_knot(keep_top_status)
	if(bottom_controller?.second_ear_knot)
		if(bottom_controller.second_ear_knot == top_controller)
			bottom_controller.second_ear_knot = null
		else if(bottom_controller.knotted_owner == top)
			var/datum/sex_controller/remaining_knot = bottom_controller.second_ear_knot
			bottom_controller.second_ear_knot = null
			bottom_controller.knotted_owner = remaining_knot.user
			bottom_controller.knotted_part = SEX_PART_EARS
			bottom_controller.knotted_forced_by_bottom = remaining_knot.knotted_forced_by_bottom
		return
	if(bottom_controller?.knotted_status == KNOTTED_AS_BTM && bottom_controller.knotted_owner == top)
		if(!keep_btm_status) // only keep the status if we're reapplying the knot
			btm.remove_status_effect(/datum/status_effect/knot_tied)
			btm.reset_pull_offsets(btm, GRAB_AGGRESSIVE)
		btm.sexcon.knotted_owner = null
		btm.sexcon.knotted_recipient = null
		btm.sexcon.knotted_status = KNOTTED_NULL
		btm.sexcon.knotted_part = SEX_PART_NULL
		btm.sexcon.knotted_part_partner = SEX_PART_NULL
		btm.sexcon.knotted_forced_by_bottom = FALSE
		log_combat(btm, btm, "Stopped knot tugging")
	if(knotted_status == KNOTTED_AS_BTM)
		// The recipient's controller may already be detached during deletion.
		knotted_owner = null
		knotted_recipient = null
		knotted_status = KNOTTED_NULL
		knotted_part = SEX_PART_NULL
		knotted_part_partner = SEX_PART_NULL
		knotted_forced_by_bottom = FALSE

/datum/sex_controller/proc/detach_outgoing_knot(keep_top_status)
	var/datum/sex_controller/owner = user?.sexcon
	var/datum/sex_controller/remaining = second_outgoing_knot
	if(knotted_recipient)
		UnregisterSignal(knotted_recipient, COMSIG_MOVABLE_MOVED)
	if(user)
		log_combat(user, user, "Stopped knot tugging")
	knotted_owner = null
	knotted_recipient = null
	knotted_status = KNOTTED_NULL
	knotted_part = SEX_PART_NULL
	knotted_part_partner = SEX_PART_NULL
	knotted_forced_by_bottom = FALSE
	knot_uses_both = FALSE
	if(user)
		UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
	if(owner?.second_outgoing_knot == src)
		owner.second_outgoing_knot = null
		qdel(src)
		return
	if(!remaining)
		if(!keep_top_status && user)
			user.remove_status_effect(/datum/status_effect/knotted)
		return
	// Keep the main controller authoritative even when its original partner leaves first.
	second_outgoing_knot = null
	var/mob/living/carbon/human/partner = remaining.knotted_recipient
	remaining.UnregisterSignal(user, COMSIG_MOVABLE_MOVED)
	remaining.UnregisterSignal(partner, COMSIG_MOVABLE_MOVED)
	if(partner.sexcon?.second_ear_knot == remaining)
		partner.sexcon.second_ear_knot = src
	bind_outgoing_knot(partner, remaining.knotted_part, remaining.knotted_part_partner, remaining.knotted_forced_by_bottom, remaining.knot_uses_both, remaining.knot_force, remaining.knot_subtle, remaining.knot_session)
	remaining.knotted_status = KNOTTED_NULL
	qdel(remaining)

/mob/living/carbon/human/werewolf_transform() // needed to ensure that we safely remove the tie before transitioning
	if(istype(sexcon) && sexcon.knotted_status)
		sexcon.knot_remove_all()
	return ..()

/mob/living/carbon/human/werewolf_untransform(dead, gibbed, nocutscene = FALSE) // needed to ensure that we safely remove the tie after transitioning
	if(istype(sexcon) && sexcon.knotted_status)
		sexcon.knot_remove_all()
	return ..()

/mob/living/carbon/can_speak_vocal(message, ignore_permanent_mute = FALSE) // do not allow bottom to speak while knotted orally (at least until they're double knotted or it has been removed)
	. = ..()
	if(. && iscarbon(src))
		var/mob/living/carbon/H = src
		return !((H?.sexcon?.knotted_status == KNOTTED_AS_BTM) && (H?.sexcon?.knotted_part_partner&SEX_PART_JAWS))
	return .

/datum/emote/is_emote_muffled(mob/living/carbon/H) // do not allow bottom to emote while knotted orally (at least until they're double knotted or it has been removed)
	. = ..()
	if(!.)
		return FALSE
	return !((H?.sexcon?.knotted_status == KNOTTED_AS_BTM) && (H?.sexcon?.knotted_part_partner&SEX_PART_JAWS))

/datum/emote/select_message_type(mob/user, intentional) // always use the muffled message while bottom is knotted orally (at least until they're double knotted or it has been removed)
	. = ..()
	if(message_muffled && iscarbon(user))
		var/mob/living/carbon/H = user
		if((H?.sexcon?.knotted_status == KNOTTED_AS_BTM) && (H?.sexcon?.knotted_part_partner&SEX_PART_JAWS))
			. = message_muffled

/datum/status_effect/knot_tied
	id = "knot_tied"
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/knot_tied
	effectedstats = list("strength" = -1, "willpower" = -2, "speed" = -2, "intelligence" = -3)

/atom/movable/screen/alert/status_effect/knot_tied
	name = "Knotted"
	icon_state = "knotted"

/datum/status_effect/knot_fucked_stupid
	id = "knot_fucked_stupid"
	duration = 15 MINUTES
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/knot_fucked_stupid
	effectedstats = list("intelligence" = -10)

/atom/movable/screen/alert/status_effect/knot_fucked_stupid
	name = "Fucked Stupid"
	desc = "Mmmph I can't think straight..."
	icon_state = "knotted_stupid"

/datum/status_effect/knot_gaped
	id = "knot_gaped"
	duration = 15 MINUTES
	tick_interval = 100 // every 10 seconds
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/knot_gaped
	effectedstats = list("strength" = -1, "speed" = -2, "intelligence" = -1)
	var/last_loc
	var/contents_to_drip = /datum/reagent/erpjuice/cum
	var/load_color

/datum/status_effect/knot_gaped/on_creation(mob/living/new_owner, new_load_color)
	load_color = new_load_color
	return ..(new_owner)

/datum/status_effect/knot_gaped/on_apply()
	last_loc = get_turf(owner)
	if(owner.stat == CONSCIOUS && owner.sexcon.knotted_part&SEX_PART_JAWS && !owner.has_status_effect(/datum/status_effect/jaw_gaped))
		var/obj/item/bodypart/head = owner.get_bodypart(BODY_ZONE_HEAD)
		if(head) // only apply this effect if a head is found
			owner.apply_status_effect(/datum/status_effect/jaw_gaped)
	. = ..()
	if(.)
		RegisterSignal(owner, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(washed))

/datum/status_effect/knot_gaped/on_remove()
	UnregisterSignal(owner, COMSIG_COMPONENT_CLEAN_ACT)
	return ..()

/datum/status_effect/knot_gaped/proc/washed(datum/source, strength)
	SIGNAL_HANDLER
	if(strength >= CLEAN_WEAK && !QDELETED(owner))
		owner.remove_status_effect(src)

/datum/status_effect/knot_gaped/tick()
	var/cur_loc = get_turf(owner)
	if(get_dist(cur_loc, last_loc) <= 5) // too close, don't spawn a puddle
		return
	playsound(owner, pick('sound/misc/bleed (1).ogg', 'sound/misc/bleed (2).ogg', 'sound/misc/bleed (3).ogg'), 50, TRUE, -2, ignore_walls = FALSE)
	last_loc = cur_loc
	spill_floor_fluid(cur_loc, contents_to_drip, 1, load_color = load_color)

/atom/movable/screen/alert/status_effect/knot_gaped
	name = "Gaped"
	desc = "You were forcefully withdrawn from. Warmth runs freely down your thighs..."


/atom/movable/screen/alert/status_effect/knot_tied/handle_click()
	..()
	var/mob/living/L = usr
	if(!istype(L) || !L.sexcon)
		return FALSE
	if(L.sexcon.knotted_status == KNOTTED_AS_BTM)
		var/datum/sex_controller/receiver = L.sexcon
		var/datum/sex_controller/knot = receiver.get_received_knot(receiver.target)
		if(!knot?.can_recipient_release_knot())
			knot = receiver.get_received_knot(receiver.knotted_owner)
		if(!knot?.can_recipient_release_knot())
			knot = receiver.second_ear_knot
		if(knot?.can_recipient_release_knot())
			var/do_forceful_removal = L.cmode || receiver.arousal > MAX_AROUSAL / 4 || receiver.manual_arousal > SEX_MANUAL_AROUSAL_PARTIAL
			knot.knot_remove(forceful_removal = do_forceful_removal, remover = L)
		else
			to_chat(L, span_warning("I can't pull free!"))
	return FALSE
/datum/status_effect/knotted
	id = "knotted"
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/knotted

/atom/movable/screen/alert/status_effect/knotted
	name = "Knotted"
	desc = "I have to be careful where I step..."
	icon_state = "knotted"

/atom/movable/screen/alert/status_effect/knotted/handle_click()
	..()
	var/mob/living/L = usr
	if(!istype(L) || !L.sexcon)
		return FALSE
	if(L.sexcon.knotted_status == KNOTTED_AS_TOP)
		var/datum/sex_controller/knot = L.sexcon
		if(knot.second_outgoing_knot)
			var/list/partners = list(knot.knotted_recipient, knot.second_outgoing_knot.knotted_recipient)
			var/list/sessions = list(knot.knot_session, knot.second_outgoing_knot.knot_session)
			var/mob/living/carbon/human/partner = tgui_input_list(L, "Which partner do I release?", "Knotted", partners)
			if(!partner || QDELETED(L) || usr != L)
				return FALSE
			knot = L.sexcon?.get_outgoing_knot(partner)
			if(!knot || knot.knot_session != sessions[partners.Find(partner)])
				return FALSE
		var/do_forceful_removal = L.cmode || L.sexcon.arousal > MAX_AROUSAL / 4 || L.sexcon.manual_arousal > SEX_MANUAL_AROUSAL_PARTIAL
		knot.knot_remove(forceful_removal = do_forceful_removal)
	return FALSE

/datum/status_effect/jaw_gaped
	id = "jaw_gaped"
	duration = 15 MINUTES
	status_type = STATUS_EFFECT_UNIQUE
	tick_interval = -1
	alert_type = null

/datum/status_effect/jaw_gaped/on_apply()
	ADD_TRAIT(owner, TRAIT_SORE_JAW, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("My jaw... It stings!"))
	return ..()

/datum/status_effect/jaw_gaped/on_remove()
	REMOVE_TRAIT(owner, TRAIT_SORE_JAW, TRAIT_STATUS_EFFECT(id))
	if(owner.stat == CONSCIOUS)
		to_chat(owner, span_warning("I finally feel my jaw again."))
