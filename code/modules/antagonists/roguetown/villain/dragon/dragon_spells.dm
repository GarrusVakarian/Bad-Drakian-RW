
/obj/effect/proc_holder/spell/self/claws/dragon
	name = "Dragon claws"
	claw_type = /obj/item/rogueweapon/werewolf_claw/dragon

/obj/effect/proc_holder/spell/self/dragon_tail_sweep
	name = "Tail Sweep"
	desc = "Sweep your tail in three expanding blunt waves. Each wave hits harder than the last. Prone targets are slowed without taking damage. The slow lasts about 2 to 4 seconds on players. Sweeping leaves you briefly immobile and vulnerable."
	range = 0
	human_req = TRUE
	antimagic_allowed = TRUE
	ignore_cockblock = TRUE
	recharge_time = 30 SECONDS
	is_cdr_exempt = TRUE
	var/static/list/wave_damage = list(60, 90, 120)
	var/wave_delay = 0.5 SECONDS
	var/stamina_cost = 25
	var/mob/living/sweep_caster
	var/sweep_timer

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/get_spell_statistics(mob/living/user)
	var/list/stats = ..()
	stats.Insert(1, span_info("Radius: [length(wave_damage)] tiles"))
	stats += span_info("Stamina cost: [stamina_cost]")
	return stats

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/start_recharge()
	last_process_time = world.time
	START_PROCESSING(SSfastprocess, src)

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/sweep_cast_error(mob/living/carbon/human/user)
	if(!istype(user) || !isturf(user.loc) || !istype(user.dna?.species, /datum/species/dragon))
		return "I can't sweep my tail here."
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		return "I don't want to hurt anyone!"
	if(sweep_caster || user.incapacitated() || user.next_move > world.time)
		return "I can't sweep my tail until I recover."

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/Click()
	return try_sweep(usr)

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/try_sweep(mob/living/carbon/human/user)
	var/sweep_error = sweep_cast_error(user)
	if(sweep_error)
		to_chat(user, span_warning(sweep_error))
		return FALSE
	// cast_check only spends the charge when it succeeds.
	if(!cast_check(user = user))
		return FALSE
	choose_targets(user)
	return TRUE

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/cast(mob/living/carbon/human/user)
	var/sweep_error = sweep_cast_error(user)
	if(sweep_error)
		if(!QDELETED(user))
			to_chat(user, span_warning(sweep_error))
			revert_cast(user)
		return FALSE
	if(!user.stamina_add(stamina_cost) || QDELETED(user))
		if(!QDELETED(user))
			revert_cast(user)
		return FALSE
	var/turf/origin = user.loc
	if(!isturf(origin))
		revert_cast(user)
		return FALSE

	sweep_caster = user
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_sweep_movement))
	user.Immobilize(2.2 SECONDS)
	user.apply_status_effect(/datum/status_effect/debuff/vulnerable, 2.3 SECONDS)
	user.apply_status_effect(/datum/status_effect/debuff/clickcd, 2.1 SECONDS)
	user.visible_message(span_danger("[user] rears back to sweep with their tail!"), span_warning("I rear back to sweep with my tail!"))
	if(sweep_caster == user)
		telegraph_wave(user, origin, 1)
	return TRUE

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/Destroy()
	cancel_sweep()
	return ..()

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/on_sweep_movement(mob/living/user, atom/old_location)
	SIGNAL_HANDLER
	if(user.loc != old_location)
		cancel_sweep()

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/cancel_sweep()
	if(sweep_caster)
		UnregisterSignal(sweep_caster, COMSIG_MOVABLE_MOVED)
		sweep_caster = null
	if(sweep_timer)
		deltimer(sweep_timer)
		sweep_timer = null

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/telegraph_wave(mob/living/user, turf/origin, radius)
	var/list/wave_turfs = list()
	// Omit the outer corners on waves two and three, matching Great Swing's second wave.
	for(var/turf/tile in RANGE_TURFS(radius, origin))
		var/dx = abs(tile.x - origin.x)
		var/dy = abs(tile.y - origin.y)
		if(max(dx, dy) != radius || (radius > 1 && dx == dy) || !has_sweep_path(origin, tile))
			continue
		wave_turfs += tile
		var/obj/effect/temp_visual/special_intent/warning = new(tile, wave_delay)
		warning.icon_state = "fx_trap_long"
	sweep_timer = addtimer(CALLBACK(src, PROC_REF(hit_wave), user, origin, radius, wave_turfs), wave_delay, TIMER_STOPPABLE)

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/has_sweep_path(turf/origin, turf/destination)
	var/turf/previous = origin
	for(var/turf/tile as anything in get_line(origin, destination))
		if(tile == origin)
			continue
		if(tile.is_blocked_turf(exclude_mobs = TRUE))
			return FALSE
		if(tile.x != previous.x && tile.y != previous.y)
			var/turf/horizontal = locate(tile.x, previous.y, origin.z)
			var/turf/vertical = locate(previous.x, tile.y, origin.z)
			if(horizontal.is_blocked_turf(exclude_mobs = TRUE) && vertical.is_blocked_turf(exclude_mobs = TRUE))
				return FALSE
		previous = tile
	return TRUE

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/hit_wave(mob/living/user, turf/origin, radius, list/wave_turfs)
	sweep_timer = null
	if(QDELETED(user) || user.stat || user.loc != origin || sweep_caster != user)
		cancel_sweep()
		return

	var/is_final_wave = radius == length(wave_damage)
	var/list/targets = list()
	playsound(origin, 'sound/combat/wooshes/blunt/wooshlarge (1).ogg', 80, TRUE)
	for(var/turf/tile as anything in wave_turfs)
		if(!has_sweep_path(origin, tile))
			continue
		var/obj/effect/temp_visual/special_intent/sweep = new(tile, wave_delay)
		sweep.icon_state = "sweep_fx"
		for(var/mob/living/target in tile)
			if(target != user && target.stat != DEAD)
				targets += target

	// A hit can move mobs. Collect the targets before applying any hits.
	for(var/mob/living/target as anything in targets)
		if(QDELETED(src) || QDELETED(user) || sweep_caster != user)
			break
		if(!QDELETED(target) && target.stat != DEAD)
			sweep_target(user, target, wave_damage[radius], is_final_wave)

	if(!is_final_wave && !QDELETED(src) && !QDELETED(user) && !user.stat && user.loc == origin && sweep_caster == user)
		telegraph_wave(user, origin, radius + 1)
	else
		cancel_sweep()

/obj/effect/proc_holder/spell/self/dragon_tail_sweep/proc/sweep_target(mob/living/user, mob/living/target, damage, is_final_wave)
	target.Slowdown(2)
	if(!(target.mobility_flags & MOBILITY_STAND))
		return

	target.lastattacker = user.real_name
	target.lastattackerckey = user.ckey
	target.lastattacker_weakref = WEAKREF(user)
	if(target.mind)
		target.mind.attackedme[user.real_name] = world.time
	SEND_SIGNAL(target, COMSIG_ATOM_WAS_ATTACKED, user)
	if(QDELETED(target))
		return
	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		if(human_target.npc_ai_active())
			human_target.retaliate(user)

	var/protection = target.run_armor_check(BODY_ZONE_CHEST, "blunt", damage = damage, intdamfactor = 1)
	var/did_damage = target.apply_damage(damage, BRUTE, BODY_ZONE_CHEST, protection)
	if(QDELETED(target))
		return
	if(did_damage && iscarbon(target))
		var/mob/living/carbon/carbon_target = target
		var/obj/item/bodypart/chest = carbon_target.get_bodypart(BODY_ZONE_CHEST)
		chest?.bodypart_attacked_by(BCLASS_BLUNT, damage, user, armor = protection, crit_message = TRUE)
	if(QDELETED(target))
		return
	if(is_final_wave && protection > 0)
		// This second check wears down armor without dealing additional body damage.
		target.run_armor_check(BODY_ZONE_CHEST, "blunt", damage = 48, intdamfactor = 1)
	log_combat(user, target, "struck with Tail Sweep", zone = BODY_ZONE_CHEST, damtype = "blunt")
	target.visible_message(span_danger("[user]'s tail strikes [target]!"), span_userdanger("[user]'s tail strikes me!"))

/obj/effect/proc_holder/spell/self/dragon_gate_control
	name = "Lair gate"
	desc = "Remotely opens or closes the gate to your lair."
	recharge_time = 10 SECONDS
	antimagic_allowed = TRUE
	ignore_cockblock = TRUE
	ignores_combat_action_restrictions = TRUE

/obj/effect/proc_holder/spell/self/dragon_gate_control/can_cast_while_incapacitated(mob/living/user)
	return isliving(user) && user.stat == CONSCIOUS

/obj/effect/proc_holder/spell/self/dragon_gate_control/cast(mob/living/user)
	var/obj/structure/lever/wall/dragon_gate_control/linked_lever = locate("pdragonexit")
	if(!istype(linked_lever))
		revert_cast(user)
		return FALSE
	log_game("[key_name(user)] magically pulled the dragon gate lever.")
	linked_lever.magic_flip()
	return TRUE

/obj/structure/lever/wall/dragon_gate_control
	redstone_id = "pdragonexit"
	max_integrity = 999999

/obj/structure/lever/wall/dragon_gate_control/proc/magic_flip()
	for(var/obj/structure/O in redstone_attached)
		addtimer(CALLBACK(O, TYPE_PROC_REF(/obj/structure, redstone_triggered)), 0)
	toggled = !toggled
	icon_state = "leverwall[toggled]"
	playsound(src, 'sound/foley/lever.ogg', 100, extrarange = 3)


/obj/effect/proc_holder/spell/self/dragon_hoard_challenge
	name = "Offer Hoard Challenge"
	desc = "Post a contract for a gem from your hoard. Cast again to withdraw it while nobody is carrying the gem. Once the challenge is complete, it cannot be offered again this round."
	recharge_time = 10 SECONDS

/obj/effect/proc_holder/spell/self/dragon_hoard_challenge/cast(mob/living/user)
	var/datum/antagonist/dragon/D = user.mind?.has_antag_datum(/datum/antagonist/dragon)
	if(!istype(D))
		revert_cast(user)
		return FALSE
	if(GLOB.dragon_hoard_completed)
		to_chat(user, span_warning("The hoard challenge has already been completed this round."))
		revert_cast(user)
		return FALSE
	var/datum/quest/retrieval/dragon_hoard/quest = D.hoard_quest_ref?.resolve()
	var/obj/item/gem = quest?.hoard_item_ref?.resolve()
	if(isliving(get_atom_on_turf(gem, /mob/living)))
		to_chat(user, span_warning("Someone is carrying the hoard gem. You cannot withdraw the challenge."))
		revert_cast(user)
		return FALSE
	if(D.withdraw_hoard_quest(rescinded_by_dragon = TRUE))
		to_chat(user, span_notice("You withdraw your hoard challenge."))
		return TRUE
	if(D.post_hoard_quest())
		to_chat(user, span_notice("You offer a challenge for a gem from your hoard."))
		return TRUE
	to_chat(user, span_warning("You cannot offer a hoard challenge here."))
	revert_cast(user)
	return FALSE

/obj/effect/proc_holder/spell/self/dragon_realm_roar
	name = "Roar to the Realm"
	desc = "Broadcast your words across the realm from within your lair."
	recharge_time = 2 MINUTES
	is_cdr_exempt = TRUE

/obj/effect/proc_holder/spell/self/dragon_realm_roar/start_recharge()
	last_process_time = world.time
	START_PROCESSING(SSfastprocess, src)

/obj/effect/proc_holder/spell/self/dragon_realm_roar/check_cast_requirements(skipcharge, mob/user, check_charge = TRUE)
	if(!istype(get_area(user), /area/rogue/under/cavewet/dragon_lair))
		to_chat(user, span_warning("I can only roar to the realm from within my lair!"))
		return FALSE
	return ..()

/obj/effect/proc_holder/spell/self/dragon_realm_roar/cast(mob/living/user)
	var/datum/antagonist/dragon/D = user.mind?.has_antag_datum(/datum/antagonist/dragon)
	var/client/speaker_client = user.client
	if(!istype(D) || !speaker_client)
		revert_cast(user)
		return FALSE
	var/message = tgui_input_text(user, "What will you roar to the realm?", name, max_length = MAX_MESSAGE_LEN, encode = FALSE, timeout = 30 SECONDS)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!message || user.client != speaker_client || QDELETED(D) || D.owner?.current != user || !check_cast_requirements(TRUE, user, check_charge = FALSE))
		revert_cast(user)
		return FALSE
	message = trim(STRIP_HTML_SIMPLE(message, MAX_MESSAGE_LEN))
	if(!length(message))
		revert_cast(user)
		return FALSE
	priority_announce(message, "The dragon roars:", 'sound/vo/mobs/vdragon/drgnroar.ogg', sender = user, text_color = "#C8A4E0", sound_volume = 50, speech_markdown = TRUE)
	return TRUE
