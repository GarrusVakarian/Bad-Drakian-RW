/datum/quest/kill/notorious_bounty
	quest_type = QUEST_NOTORIOUS_BOUNTY
	quest_difficulty = QUEST_DIFFICULTY_NOTORIOUS
	tp_budget = QUEST_TP_BUDGET_NOTORIOUS_GOONS
	threat_bands_cleared = QUEST_BANDS_NOTORIOUS
	var/boss_name
	var/lucrative_rumor = FALSE
	var/datum/weakref/boss_ref
	var/player_kit_given = FALSE
	var/turf/leash_origin
	var/datum/weakref/fellowship_ref
	var/list/goon_refs = list()
	var/list/marked_hunters = list()
	var/hunter_mark_key
	var/hunter_marks_seeded = FALSE
	var/hunt_engaged = FALSE
	var/boss_paid = FALSE
	var/hunt_tick_id
	var/party_down_since
	/// Weak hunter references mapped to the last time they were present and conscious.
	var/list/hunter_last_seen = list()
	/// Recognize hunters who close in and fall between ticks, but not corpses carried to the boss.
	var/list/standing_hunters = list()

/datum/quest/kill/notorious_bounty/Destroy()
	stop_hunt_tick()
	clear_hunter_marks()
	clear_boss_marker()
	return ..()

/datum/quest/kill/notorious_bounty/mark_complete()
	..()
	stop_hunt_tick()
	clear_hunter_marks()
	clear_boss_marker()

/datum/quest/kill/notorious_bounty/on_first_pop()
	if(complete || failed || hunt_tick_id)
		return
	. = ..()
	update_hunt_participants(boss_ref?.resolve())
	hunt_tick_id = addtimer(CALLBACK(src, PROC_REF(hunt_tick)), NOTORIOUS_BOUNTY_HUNT_TICK, TIMER_STOPPABLE | TIMER_LOOP)

/datum/quest/kill/notorious_bounty/fail_hunt(message)
	if(complete || failed)
		return
	stop_hunt_tick()
	pay_out_boss(boss_ref?.resolve())
	succour_fallen_hunters()
	despawn_gang()
	return ..()

/datum/quest/kill/notorious_bounty/proc/stop_hunt_tick()
	if(!hunt_tick_id)
		return
	deltimer(hunt_tick_id)
	hunt_tick_id = null

/datum/quest/kill/notorious_bounty/proc/hunt_tick()
	if(complete || failed)
		stop_hunt_tick()
		return
	var/mob/living/boss = boss_ref?.resolve()
	if(!QDELETED(boss) && boss.client)
		leash_boss()
	refresh_hunter_marks()
	check_party_wipe(update_hunt_participants(boss))

/datum/quest/kill/notorious_bounty/proc/check_party_wipe(list/party)
	// Do not fail a party that falls unconscious elsewhere before reaching the encounter.
	if(!hunt_engaged)
		return
	if(!length(party))
		party_down_since = null
		return
	for(var/mob/living/M as anything in party)
		if(WEAKREF(M) in standing_hunters)
			party_down_since = null
			return
	if(isnull(party_down_since))
		party_down_since = world.time
	if(world.time - party_down_since < NOTORIOUS_BOUNTY_PARTY_DOWN_GRACE)
		return
	fail_hunt("<b>The hunting party has fallen.</b> The scroll crumbles to ash in your hand.")

/datum/quest/kill/notorious_bounty/on_claim(mob/user)
	. = ..()
	var/mob/living/claimant = user
	if(istype(claimant) && claimant.current_fellowship)
		fellowship_ref = WEAKREF(claimant.current_fellowship)

/datum/quest/kill/notorious_bounty/region_faction_weights(datum/threat_region/TR)
	var/list/pool = ..()
	if(!uses_underdark_hunts())
		return pool
	pool = pool.Copy()
	switch(TR.region_name)
		if(THREAT_REGION_ROCKHILL_WOODS_NORTH)
			pool[QUEST_FACTION_MOUNT_REAVER] = 20
		if(THREAT_REGION_ROCKHILL_WOODS_SOUTH)
			pool[QUEST_FACTION_ORC] = 20
		if(THREAT_REGION_ROCKHILL_BOG_NORTH)
			pool[QUEST_FACTION_BLEAKISLE_REAVER] = 15
		if(THREAT_REGION_ROCKHILL_BOG_SOUTH)
			pool[QUEST_FACTION_HELL_GOBLIN] = 15
		if(THREAT_REGION_ROCKHILL_BOG_SUNKMIRE)
			pool -= QUEST_FACTION_DROW
	return pool

/datum/quest/kill/notorious_bounty/preview(obj/effect/landmark/quest_spawner/landmark)
	if(!landmark)
		return FALSE
	pending_landmark_ref = WEAKREF(landmark)
	target_spawn_area = get_area_name(get_turf(landmark))
	if(landmark.underdark_hunt_site)
		region = QUEST_REGION_UNDERDARK
		faction = get_quest_faction(QUEST_FACTION_DROW)
	else
		region = landmark.region
		var/datum/threat_region/TR = SSregionthreat.get_region(region)
		if(!TR)
			return FALSE
		faction = pick_region_faction_for(TR)
	if(!faction)
		return FALSE
	faction_id = faction.id
	var/list/boss_pool = faction.get_playable_boss_types()
	if(!length(boss_pool))
		return FALSE
	target_mob_type = pickweight(boss_pool)
	boss_name = faction.generate_boss_name()
	progress_required = 1
	finalize_preview_title()
	return TRUE

/datum/quest/kill/notorious_bounty/get_named_target()
	return boss_name

/datum/quest/kill/notorious_bounty/get_title()
	if(title)
		return title
	if(!boss_name)
		return "Bring down a notorious outlaw"
	return "Bring down [boss_name]"


/datum/quest/kill/notorious_bounty/get_objective_text()
	return "Slay the target, but be warned! They are rumored to be a truly formidable opponent!"

/datum/quest/kill/notorious_bounty/get_additional_reward(turf/origin_turf, turf/target_turf)
	if(!target_mob_type)
		return 0
	var/boss_threat = initial(target_mob_type.threat_point) || 0
	var/goon_threat = (total_spawned_tp > 0) ? total_spawned_tp : tp_budget
	// Adjust the posted bounty without changing NPC threat costs or the ghost poll bonuses.
	var/static/list/difficulty_adjustments = list(
		QUEST_FACTION_HIGHWAYMAN = -15,
		QUEST_FACTION_FOREST_GOBLIN = -10,
		QUEST_FACTION_MOON_GOBLIN = -10,
		QUEST_FACTION_HELL_GOBLIN = -10,
		QUEST_FACTION_ORC = 5,
		QUEST_FACTION_DROW = 10,
		QUEST_FACTION_LICH_DEADITE = 25,
	)
	var/reward = (boss_threat * QUEST_NOTORIOUS_BOUNTY_THREAT_MULT) + (goon_threat * QUEST_KILL_THREAT_MULT)
	reward += (difficulty_adjustments[faction_id] || 0)
	if(region == QUEST_REGION_UNDERDARK)
		reward += 10
	var/turf/town = SSquestpool.notorious_town_origin
	if(town && target_turf)
		// Horizontal tile distance works across z-levels. Underground access is paid separately.
		var/distance = max(abs(target_turf.x - town.x), abs(target_turf.y - town.y))
		reward += travel_adjustment(distance)
	return reward

/datum/quest/kill/notorious_bounty/proc/travel_adjustment(distance)
	switch(distance)
		if(0 to 49)
			return -20
		if(50 to 74)
			return -10
		if(75 to 124)
			return 0
		if(125 to 149)
			return 5
		if(150 to 174)
			return 10
		if(175 to 199)
			return 15
	return 20

/datum/quest/kill/notorious_bounty/estimate_mob_count()
	return 1

/datum/quest/kill/notorious_bounty/materialize(obj/effect/landmark/quest_spawner/landmark)
	if(!landmark)
		return FALSE
	if(!faction)
		return FALSE
	if(!spawn_boss(landmark))
		return FALSE
	spawn_goons(landmark, tp_budget, NOTORIOUS_BOUNTY_GOON_CAP)
	progress_required = 1
	// Rename after a delay so subtype after_creation() timers don't clobber it.
	addtimer(CALLBACK(src, PROC_REF(apply_boss_name)), 2 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(preserve_boss_corpse)), 2 SECONDS)
	return TRUE

/datum/quest/kill/notorious_bounty/proc/join_warband(mob/living/member)
	member.suppress_speech_barks = TRUE
	if(ishuman(member))
		var/mob/living/carbon/human/human = member
		var/obj/item/organ/penis/pintle = human.has_penis()
		if(!pintle)
			pintle = new
			pintle.penis_size = MAX_PENIS_SIZE
			pintle.Insert(human)
		else if(pintle.penis_size != MAX_PENIS_SIZE)
			pintle.penis_size = MAX_PENIS_SIZE
			human.update_body_parts(TRUE)
		var/obj/item/organ/testicles/pair = human.has_testicles()
		if(!pair)
			pair = new
			pair.ball_size = MAX_TESTICLES_SIZE
			pair.Insert(human)
		else if(pair.ball_size != MAX_TESTICLES_SIZE)
			pair.ball_size = MAX_TESTICLES_SIZE
			human.update_body_parts(TRUE)
	member.faction |= "quest"
	if(faction?.faction_tag)
		member.faction |= faction.faction_tag
		if(istype(member, /mob/living/carbon/human/species/goblin))
			var/mob/living/carbon/human/species/goblin/goblin = member
			goblin.notorious_faction_tag = faction.faction_tag

/datum/quest/kill/notorious_bounty/proc/spawn_boss(obj/effect/landmark/quest_spawner/landmark)
	if(!ispath(target_mob_type, /mob/living))
		return null
	var/turf/spawn_turf = landmark.get_safe_spawn_turf()
	if(!isfloorturf(spawn_turf) || spawn_turf.density)
		return null
	for(var/obj/obstacle in spawn_turf)
		if(obstacle.density)
			return null
	var/obj/effect/quest_spawn/notorious/spawn_effect = new /obj/effect/quest_spawn/notorious(spawn_turf)
	var/mob/living/boss = new target_mob_type(spawn_effect)
	if(QDELETED(boss))
		qdel(spawn_effect)
		return null
	join_warband(boss)
	boss.mark_contract_spawned(dust_corpse = FALSE)
	grant_darkvision(boss)
	boss.AddComponent(/datum/component/quest_object/kill, src)
	ADD_TRAIT(boss, TRAIT_FRESHSPAWN, "[type]")
	addtimer(TRAIT_CALLBACK_REMOVE(boss, TRAIT_FRESHSPAWN, "[type]"), 60 SECONDS)
	spawn_effect.contained_atom = boss
	spawn_effect.AddComponent(/datum/component/quest_object/mob_spawner, src)
	register_spawner(spawn_effect)
	add_tracked_atom(boss)
	boss_ref = WEAKREF(boss)
	leash_origin = spawn_turf
	return boss

/datum/quest/kill/notorious_bounty/proc/spawn_goons(obj/effect/landmark/quest_spawner/landmark, budget, cap, immediate = FALSE)
	var/saved_budget = tp_budget
	tp_budget = budget
	var/list/to_spawn = compose_warband()
	tp_budget = saved_budget
	if(length(to_spawn) > cap)
		to_spawn.Cut(cap + 1)
	for(var/goon_type in to_spawn)
		var/turf/spawn_turf = landmark.get_safe_spawn_turf()
		if(!spawn_turf)
			continue
		var/mob/living/goon
		if(immediate)
			goon = new goon_type(spawn_turf)
		else
			var/obj/effect/quest_spawn/spawn_effect = new /obj/effect/quest_spawn(spawn_turf)
			goon = new goon_type(spawn_effect)
			spawn_effect.contained_atom = goon
			spawn_effect.AddComponent(/datum/component/quest_object/mob_spawner, src)
			register_spawner(spawn_effect)
		join_warband(goon)
		goon.mark_contract_spawned()
		grant_darkvision(goon)
		ADD_TRAIT(goon, TRAIT_FRESHSPAWN, "[type]")
		addtimer(TRAIT_CALLBACK_REMOVE(goon, TRAIT_FRESHSPAWN, "[type]"), 60 SECONDS)
		goon_refs += WEAKREF(goon)
		total_spawned_tp += initial(goon.threat_point) || 0

/datum/quest/kill/notorious_bounty/proc/spawn_reinforcements()
	var/obj/effect/landmark/quest_spawner/landmark = pending_landmark_ref?.resolve()
	if(QDELETED(landmark))
		return
	spawn_goons(landmark, NOTORIOUS_BOUNTY_REINFORCE_TP, NOTORIOUS_BOUNTY_REINFORCE_CAP, immediate = TRUE)
	reward_amount += NOTORIOUS_BOUNTY_NPC_BONUS
	quest_scroll?.update_quest_text()
	announce_to_bearer("<b>The outlaw's gang arrives.</b> The bounty on [boss_name] grows by [NOTORIOUS_BOUNTY_NPC_BONUS] mammons.")

/datum/quest/kill/notorious_bounty/proc/preserve_boss_corpse()
	var/mob/living/M = boss_ref?.resolve()
	if(QDELETED(M))
		return

/datum/quest/kill/notorious_bounty/proc/apply_boss_name()
	var/mob/living/M = boss_ref?.resolve()
	if(QDELETED(M))
		return
	M.real_name = boss_name
	M.name = boss_name

// Reveal runs after the NPC's delayed outfit setup and before the ghost poll.
/datum/quest/kill/notorious_bounty/proc/prepare_boss(mob/living/carbon/human/boss)
	// Some outfits (including the lich skeleton) replace factions after spawning.
	join_warband(boss)
	if(istype(boss, /mob/living/carbon/human/species/goblin/npc/large))
		REMOVE_TRAIT(boss, TRAIT_CRITICAL_WEAKNESS, list(SPECIES_TRAIT, TRAIT_GENERIC))
	else if(istype(boss, /mob/living/carbon/human/species/human/northern/bog_deserters/better_gear))
		boss.STASTR = max(boss.STASTR, 13)
		boss.STACON = max(boss.STACON, 12)
		boss.adjust_skillrank_up_to(/datum/skill/combat/axes, SKILL_LEVEL_EXPERT, TRUE)
	else if(istype(boss, /mob/living/carbon/human/species/orc/npc/warlord))
		boss.STASTR = 16
		boss.STACON = 15
		boss.STAWIL = 14

	// Belts also have a whip skill, so only train actual weapons and shields.
	for(var/obj/item/rogueweapon/weapon in boss.held_items + boss.get_equipped_items(TRUE))
		if(ispath(weapon.associated_skill, /datum/skill/combat))
			boss.adjust_skillrank_up_to(weapon.associated_skill, SKILL_LEVEL_EXPERT, TRUE)

// Only the selected player's boss gets this kit. Never refill it on a reconnect.
/datum/quest/kill/notorious_bounty/proc/equip_player_boss(mob/living/carbon/human/boss)
	if(player_kit_given || complete || failed || QDELETED(boss) || boss.stat == DEAD || boss_ref?.resolve() != boss)
		return
	player_kit_given = TRUE

	if(istype(boss, /mob/living/carbon/human/species/goblin/npc/large))
		// Goblins cannot wear masks, gloves or boots. Extend only this boss's own gear.
		if(istype(boss.head, /obj/item/clothing/head/roguetown/helmet/goblin))
			boss.head.body_parts_covered |= FACE|NECK
			boss.head.body_parts_covered_dynamic |= FACE|NECK
		if(istype(boss.wear_armor, /obj/item/clothing/suit/roguetown/armor/plate/half/iron/goblin))
			boss.wear_armor.body_parts_covered |= HANDS|FEET
			boss.wear_armor.body_parts_covered_dynamic |= HANDS|FEET
	else if(istype(boss, /mob/living/carbon/human/species/orc/npc/warlord))
		if(!boss.gloves)
			boss.equip_to_slot_or_del(new /obj/item/clothing/gloves/roguetown/plate/iron(boss), SLOT_GLOVES)
	else if(istype(boss, /mob/living/carbon/human/species/human/northern/highwayman/ambush/captain) || istype(boss, /mob/living/carbon/human/species/elf/dark/drowraider/scourge/notorious))
		if(istype(boss.wear_mask, /obj/item/clothing/mask/rogue/ragmask/red) || istype(boss.wear_mask, /obj/item/clothing/mask/rogue/shepherd/shadowmask/delf))
			qdel(boss.wear_mask)
		if(!boss.wear_mask)
			boss.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/facemask(boss), SLOT_WEAR_MASK)
		if(!boss.shoes)
			boss.equip_to_slot_or_del(new /obj/item/clothing/shoes/roguetown/boots/armor/iron(boss), SLOT_SHOES)
		if(!boss.wear_neck)
			boss.equip_to_slot_or_del(new /obj/item/clothing/neck/roguetown/coif(boss), SLOT_NECK)

	give_boss_medicine(boss)
	boss.regenerate_icons()
	var/obj/item/organ/eyes/eyes = boss.getorganslot(ORGAN_SLOT_EYES)
	if(eyes && !istype(eyes, /obj/item/organ/eyes/night_vision))
		var/datum/action/notorious_night_vision/vision = new
		vision.Grant(boss)

// The two hip rolls are independent. A pouch may have been opened during the ghost poll.
/datum/quest/kill/notorious_bounty/proc/give_boss_medicine(mob/living/carbon/human/boss)
	var/list/pouches = list()
	var/list/loose_reds = list()
	for(var/obj/item/item in boss.get_equipped_items())
		if(istype(item, /obj/item/storage/belt/rogue/pouch/medicine))
			pouches += item
		else if(item.type == /obj/item/reagent_containers/glass/bottle/alchemical/healthpot)
			loose_reds += item

	var/obj/item/storage/belt/rogue/pouch/medicine/kit
	for(var/obj/item/storage/belt/rogue/pouch/medicine/pouch as anything in pouches)
		if(kit)
			break
		var/list/missing = pouch.populate_contents.Copy()
		for(var/obj/item/supply in pouch.contents.Copy())
			if(!(supply.type in pouch.populate_contents))
				continue
			if(!(supply.type in missing) || !is_full_boss_supply(supply))
				qdel(supply)
				continue
			missing -= supply.type
		// Fill gaps in place, using an existing loose vial before creating a new one.
		for(var/path in missing.Copy())
			if(path == /obj/item/reagent_containers/glass/bottle/alchemical/healthpot)
				for(var/obj/item/vial as anything in loose_reds)
					if(vial.loc == boss && is_full_boss_supply(vial) && SEND_SIGNAL(pouch, COMSIG_TRY_STORAGE_INSERT, vial, boss, TRUE, TRUE))
						missing -= path
						break
				if(!(path in missing))
					continue
			var/obj/item/replacement = new path(boss)
			if(SEND_SIGNAL(pouch, COMSIG_TRY_STORAGE_INSERT, replacement, null, TRUE, TRUE))
				missing -= path
			else
				qdel(replacement)
		if(!length(missing))
			kit = pouch

	if(!kit)
		// A loose hip vial can give up its slot for a full kit.
		for(var/obj/item/vial as anything in loose_reds)
			if(boss.belt && (vial == boss.beltl || vial == boss.beltr))
				loose_reds -= vial
				qdel(vial)
				break
		kit = new(boss)
		var/equipped = FALSE
		for(var/slot in list(SLOT_BELT_L, SLOT_BELT_R, SLOT_BACK_L, SLOT_BACK_R, SLOT_WRISTS, SLOT_CLOAK, SLOT_NECK))
			if(boss.equip_to_slot_if_possible(kit, slot, disable_warning = TRUE, bypass_equip_delay_self = TRUE))
				equipped = TRUE
				break
		// Leave usable supplies and unrelated belongings alone if every slot is blocked.
		if(!equipped && !boss.put_in_hands(kit, del_on_fail = TRUE))
			return

	for(var/obj/item/vial as anything in loose_reds)
		if(vial.loc == boss)
			qdel(vial)
	for(var/obj/item/storage/belt/rogue/pouch/medicine/pouch as anything in pouches)
		if(pouch == kit)
			continue
		for(var/obj/item/supply in pouch.contents.Copy())
			if(supply.type in pouch.populate_contents)
				qdel(supply)
		if(!length(pouch.contents))
			qdel(pouch)

/datum/quest/kill/notorious_bounty/proc/is_full_boss_supply(obj/item/supply)
	if(istype(supply, /obj/item/needle))
		var/obj/item/needle/needle = supply
		return needle.stringamt == needle.maxstring
	if(istype(supply, /obj/item/natural/bundle/cloth/bandage))
		var/obj/item/natural/bundle/cloth/bandage/roll = supply
		return roll.amount == roll.maxamount
	return supply.reagents?.get_reagent_amount(/datum/reagent/medicine/healthpot) == 30

// Keep the ability on the boss rather than creating transplantable night-vision eyes.
/datum/action/notorious_night_vision
	name = "Night Vision"
	icon_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "eyeball"
	check_flags = AB_CHECK_CONSCIOUS

	var/vision_alpha = LIGHTING_PLANE_ALPHA_DARKVISION

/datum/action/notorious_night_vision/Trigger()
	if(!..())
		return FALSE
	var/obj/item/organ/eyes/eyes = owner.getorganslot(ORGAN_SLOT_EYES)
	if(!eyes || istype(eyes, /obj/item/organ/eyes/night_vision))
		return FALSE
	switch(vision_alpha)
		if(LIGHTING_PLANE_ALPHA_DARKVISION)
			vision_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
			RegisterSignal(owner, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(apply_vision))
		if(LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE)
			vision_alpha = LIGHTING_PLANE_ALPHA_INVISIBLE
		else
			vision_alpha = LIGHTING_PLANE_ALPHA_DARKVISION
			UnregisterSignal(owner, COMSIG_MOB_UPDATE_SIGHT)
	owner.update_sight()
	return TRUE

/datum/action/notorious_night_vision/proc/apply_vision(mob/living/carbon/human/boss)
	SIGNAL_HANDLER
	var/obj/item/organ/eyes/eyes = boss.getorganslot(ORGAN_SLOT_EYES)
	if(boss.stat != DEAD && eyes && !istype(eyes, /obj/item/organ/eyes/night_vision))
		boss.lighting_alpha = min(boss.lighting_alpha, vision_alpha)

/datum/action/notorious_night_vision/Remove(mob/M)
	if(M && vision_alpha != LIGHTING_PLANE_ALPHA_DARKVISION)
		UnregisterSignal(M, COMSIG_MOB_UPDATE_SIGHT)
		vision_alpha = LIGHTING_PLANE_ALPHA_DARKVISION
		if(!QDELETED(M))
			M.update_sight()
	return ..()

/datum/quest/kill/notorious_bounty/proc/offer_boss_control(mob/living/carbon/human/boss)
	if(QDELETED(boss) || boss.stat == DEAD || boss.client || complete || failed || player_kit_given || boss_ref?.resolve() != boss)
		return
	prepare_boss(boss)
	var/list/candidates = pollGhostCandidates("A hunting party stalks [boss_name || "a notorious bounty"]! Will you take up the mantle of the hunted and defend yourself?", ROLE_NOTORIOUS_BOUNTY, null, null, NOTORIOUS_BOUNTY_POLL_TIME, POLL_IGNORE_NOTORIOUS_BOUNTY, poll_width = NOTORIOUS_BOUNTY_POLL_WIDTH, poll_height = NOTORIOUS_BOUNTY_POLL_HEIGHT)
	if(QDELETED(boss) || boss.stat == DEAD || boss.client || complete || failed || player_kit_given || boss_ref?.resolve() != boss)
		return
	// Only true dead mobs (observers, lobby) - a spirit's key belongs to a body elsewhere.
	var/list/eligible = list()
	for(var/mob/dead/M in candidates)
		if(M.key && M.client)
			eligible += M
	if(!length(eligible))
		spawn_reinforcements()
		return
	var/mob/dead/chosen = pick(eligible)
	if(istype(chosen, /mob/dead/new_player))
		var/mob/dead/new_player/N = chosen
		N.close_spawn_windows()
	var/client/selected_client = chosen.client
	if(!selected_client)
		return
	boss.key = chosen.key
	if(QDELETED(boss) || !boss.client || boss.client != selected_client)
		return
	equip_player_boss(boss)
	RegisterSignal(boss, COMSIG_LIVING_DEATH, PROC_REF(on_player_boss_death))
	// Prevent the mob from getting instaambushed
	boss.ambushable = FALSE
	boss.adjust_skillrank(/datum/skill/misc/tracking, 6, TRUE) //You should be able to hunt your hunters back!
	boss.adjust_skillrank(/datum/skill/misc/climbing, 4, TRUE)
	boss.adjust_skillrank(/datum/skill/misc/swimming, 4, TRUE)
	boss.adjust_skillrank(/datum/skill/misc/reading, 1, TRUE)
	// Signals to hunters that a player has taken the reins.
	boss.add_filter("notorious_bounty_outline", 1, list("type" = "drop_shadow", "color" = "#ffee00", "size" = 0.1))
	boss.update_sight()
	refresh_hunter_marks()
	reward_amount += NOTORIOUS_BOUNTY_PLAYER_BONUS
	quest_scroll?.update_quest_text()
	announce_to_bearer("<b>[boss_name] has been warned of you.</b> The bounty rises by [NOTORIOUS_BOUNTY_PLAYER_BONUS] mammons.")
	to_chat(boss, span_danger("You are [boss_name]. Someone signed a writ for your head and the hunting party is on its way."))
	to_chat(boss, span_danger("You cannot leave this ground. Outlast the writ or break the hunting party and you are paid [NOTORIOUS_BOUNTY_SURVIVAL_TRIUMPH] TRIUMPH. Hiding pays nothing - they have to come at you and fail."))
	to_chat(boss, span_boldnotice("Kill them if you must, but do not round-remove them. Follow escalation rules. You may join any fight your gang has already started."))
	to_chat(boss, span_boldnotice("Your hunters are marked. [describe_hunting_party()]"))
	var/turf/boss_turf = get_turf(boss)
	var/mob/living/bearer = quest_receiver_reference?.resolve()
	message_admins("[key_name_admin(boss)] has taken over notorious bounty '[boss_name]' at [ADMIN_COORDJMP(boss_turf)] ([region]), on a writ signed by [bearer ? key_name_admin(bearer) : "an unknown hunter"].")
	update_hunt_participants(boss)

/datum/quest/kill/notorious_bounty/proc/leash_boss()
	var/mob/living/boss = boss_ref?.resolve()
	if(QDELETED(boss))
		return
	if(boss.stat == DEAD)
		boss.finish_bounty_release(WEAKREF(src), boss_name, boss.ckey, boss.timeofdeath)
		return
	var/turf/T = get_turf(boss)
	if(T && leash_origin && (T.z != leash_origin.z || get_dist(T, leash_origin) > NOTORIOUS_BOUNTY_LEASH_RANGE))
		boss.forceMove(leash_origin)
		to_chat(boss, span_userdanger("An unknown force drags you back. Stand and fight."))

/datum/quest/kill/notorious_bounty/proc/on_player_boss_death(datum/source, gibbed)
	SIGNAL_HANDLER
	var/mob/living/boss = source
	if(QDELETED(boss) || !boss.client)
		return
	if(gibbed)
		INVOKE_ASYNC(boss, TYPE_PROC_REF(/mob/living, finish_bounty_release), WEAKREF(src), boss_name, boss.ckey, boss.timeofdeath)
		return
	to_chat(boss, span_userdanger("Your lyfe and notoriety ends here. Your spirit wists away..."))
	// Turning in the writ destroys the quest, even during the five-second release delay.
	addtimer(CALLBACK(boss, TYPE_PROC_REF(/mob/living, finish_bounty_release), WEAKREF(src), boss_name, boss.ckey, boss.timeofdeath), NOTORIOUS_BOUNTY_DEATH_RELEASE)

/mob/living/proc/finish_bounty_release(datum/weakref/hunt_ref, hunt_name, original_ckey, death_time)
	if(QDELETED(src) || !client || stat != DEAD || ckey != original_ckey || timeofdeath != death_time)
		return
	var/datum/quest/kill/notorious_bounty/hunt = hunt_ref?.resolve()
	if(hunt)
		hunt.UnregisterSignal(src, COMSIG_LIVING_DEATH)
		hunt.clear_hunter_marks()
		hunt.clear_boss_marker()
	to_chat(src, span_warning("You spirit slips free. Watch the last of the hunt, or move to Necra's embrace and dream of a new lyfe."))
	message_admins("[key_name_admin(src)] was released from notorious bounty '[hunt_name]' after dying to the hunting party")
	ghostize(FALSE)

/datum/quest/kill/notorious_bounty/proc/get_hunting_party()
	var/list/party = list()
	var/mob/living/bearer = quest_receiver_reference?.resolve()
	if(!QDELETED(bearer))
		party |= bearer
	var/datum/fellowship/F = fellowship_ref?.resolve()
	if(!F && bearer?.current_fellowship)
		F = bearer.current_fellowship
		fellowship_ref = WEAKREF(F)
	if(F)
		for(var/mob/living/M as anything in F.get_members())
			if(!QDELETED(M))
				party |= M
	return party

/datum/quest/kill/notorious_bounty/proc/describe_hunting_party()
	var/mob/living/bearer = quest_receiver_reference?.resolve()
	var/list/names = list()
	for(var/mob/living/M as anything in get_hunting_party())
		names += (M == bearer) ? "[M.real_name] (writ-bearer)" : M.real_name
	if(!length(names))
		return "None of them have shown themselves yet."
	return "They are [english_list(names)]."

/datum/quest/kill/notorious_bounty/proc/refresh_hunter_marks()
	var/mob/living/boss = boss_ref?.resolve()
	if(QDELETED(boss) || !boss.client || complete || failed)
		clear_hunter_marks()
		return
	if(!hunter_mark_key)
		hunter_mark_key = "notorious_hunter_[REF(src)]"
	var/list/party = get_hunting_party()
	var/list/kept = list()
	for(var/datum/weakref/W as anything in marked_hunters)
		var/mob/living/M = W.resolve()
		if(QDELETED(M))
			continue
		if(M in party)
			kept += W
			continue
		M.remove_alt_appearance(hunter_mark_key)
	marked_hunters = kept
	for(var/mob/living/M as anything in party)
		if(LAZYACCESS(M.alternate_appearances, hunter_mark_key))
			continue
		var/image/mark = image('icons/mob/hud.dmi', M, "fugitive_hunter")
		mark.appearance_flags = RESET_COLOR|RESET_TRANSFORM
		M.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/onePerson, hunter_mark_key, mark, boss)
		marked_hunters += WEAKREF(M)
		if(hunter_marks_seeded)
			to_chat(boss, span_boldnotice("[M.real_name] has joined the hunt for you."))
	hunter_marks_seeded = TRUE

/datum/quest/kill/notorious_bounty/proc/clear_hunter_marks()
	if(!hunter_mark_key)
		return
	for(var/datum/weakref/W as anything in marked_hunters)
		var/mob/living/M = W.resolve()
		if(!QDELETED(M))
			M.remove_alt_appearance(hunter_mark_key)
	marked_hunters.Cut()

/datum/quest/kill/notorious_bounty/proc/despawn_gang()
	for(var/datum/weakref/W as anything in goon_refs)
		var/mob/living/M = W.resolve()
		if(QDELETED(M) || M.stat == DEAD)
			continue
		if(M.client)
			M.ghostize(FALSE)
		qdel(M)
	goon_refs.Cut()

/// Carbon update_stat() sets UNCONSCIOUS for ordinary sleep as well as injury.
/// Only check the other causes when sleep is actually present.
/datum/quest/kill/notorious_bounty/proc/sleeping_only(mob/living/M)
	if(M.stat != UNCONSCIOUS || !M.IsSleeping())
		return FALSE
	if(M.IsUnconscious() || M.getOxyLoss() > 75 || HAS_TRAIT(M, TRAIT_DEATHCOMA))
		return FALSE
	if(M.InFullCritical() && !HAS_TRAIT(M, TRAIT_NOHARDCRIT))
		return FALSE
	if(M.InCritical() && !HAS_TRAIT(M, TRAIT_NOSOFTCRIT))
		return FALSE
	if((M.get_blood_volume() in -INFINITY to BLOOD_VOLUME_SURVIVE) && !HAS_TRAIT(M, TRAIT_BLOODLOSS_IMMUNE) && !HAS_TRAIT(M, TRAIT_NO_BLOODLOSS_EFFECTS))
		return FALSE
	return TRUE

/// Rebuild from current members so leaving the fellowship also ends eligibility.
/// A retreating hunter can fall outside the leash. Keep that casualty until the wipe resolves.
/datum/quest/kill/notorious_bounty/proc/update_hunt_participants(mob/living/boss)
	var/list/party = list()
	if(!leash_origin)
		return party
	var/turf/boss_turf = get_turf(boss)
	var/list/next_seen = list()
	var/list/next_standing = list()
	var/was_engaged = hunt_engaged
	for(var/mob/living/M as anything in get_hunting_party())
		var/turf/T = get_turf(M)
		if(!T || T.z != leash_origin.z)
			continue
		var/datum/weakref/hunter = WEAKREF(M)
		var/last_seen = hunter_last_seen[hunter]
		var/near_boss = (boss_turf && boss_turf.z == T.z && get_dist(T, boss_turf) <= NOTORIOUS_BOUNTY_ENGAGE_RANGE)
		var/asleep = sleeping_only(M)
		if(asleep && isnull(last_seen))
			continue
		var/standing = ((M.stat == CONSCIOUS || asleep) && !M.mind?.has_antag_datum(/datum/antagonist/zombie))
		var/just_fell = (!standing && (hunter in standing_hunters))
		if(standing)
			next_standing += hunter
		if(near_boss && !asleep && (standing || just_fell))
			hunt_engaged = TRUE
			last_seen = world.time
		else if(standing && get_dist(T, leash_origin) <= NOTORIOUS_BOUNTY_LEASH_RANGE)
			last_seen = world.time
		else if(isnull(last_seen))
			continue
		else if((standing || just_fell || !was_engaged) && world.time - last_seen > NOTORIOUS_BOUNTY_RETREAT_GRACE)
			continue
		next_seen[hunter] = last_seen
		// A retreating survivor stops holding up the wipe before losing recovery eligibility.
		if(!standing || world.time - last_seen < NOTORIOUS_BOUNTY_RETREAT_WIPE_DELAY)
			party += M
	hunter_last_seen = next_seen
	standing_hunters = next_standing
	return party

/// Only cross connected hazardous tiles. Never jump a wall, door or gap to reach dry land.
/datum/quest/kill/notorious_bounty/proc/find_rescue_floor(turf/start)
	var/list/frontier = list(start)
	var/list/visited = list(start)
	for(var/distance in 1 to NOTORIOUS_BOUNTY_RESCUE_RANGE)
		var/list/next = list()
		for(var/turf/T as anything in frontier)
			for(var/direction in GLOB.cardinals)
				var/turf/candidate = get_step(T, direction)
				if(!candidate || (candidate in visited))
					continue
				visited += candidate
				if(is_blocked_turf(candidate, exclude_mobs = TRUE))
					continue
				if(isfloorturf(candidate))
					if((locate(/obj/effect/hotspot) in candidate) || (locate(/obj/structure/trap) in candidate) || (locate(/obj/item/restraints/legcuffs/beartrap) in candidate))
						continue
					return candidate
				if(istype(candidate, /turf/open/water) || istype(candidate, /turf/open/lava))
					next += candidate
		if(!length(next))
			break
		frontier = next

/datum/quest/kill/notorious_bounty/proc/succour_fallen_hunters()
	if(!hunt_engaged || !leash_origin)
		return
	for(var/mob/living/M as anything in update_hunt_participants(boss_ref?.resolve()))
		if(QDELETED(M) || M.stat == CONSCIOUS || sleeping_only(M))
			continue
		// Acid pools inherit from lava. Do not pull hunters out of containers.
		if(istype(M.loc, /turf/open/water) || istype(M.loc, /turf/open/lava))
			var/turf/dry = find_rescue_floor(M.loc)
			if(dry && !M.buckled)
				M.forceMove(dry)
			if(QDELETED(M))
				continue
			if(!dry || M.loc != dry)
				log_game("Notorious bounty [boss_name]: no safe landing for [key_name(M)] at [AREACOORD(M)]. Attempting recovery in place.")
		var/was_dead = (M.stat == DEAD)
		if(was_dead)
			M.revive(full_heal = TRUE, admin_revive = TRUE)
		else
			M.fully_heal()
		if(QDELETED(M) || M.stat != CONSCIOUS)
			message_admins("Notorious bounty [boss_name]: recovery failed for [key_name_admin(M)].")
			log_game("Notorious bounty [boss_name]: recovery failed for [key_name(M)].")
			continue
		if(was_dead)
			to_chat(M, span_boldnotice("The writ spends the last of its magicka dragging you back from Necra's door. You draw breath again."))
		else
			to_chat(M, span_boldnotice("The writ spends the last of its magicka keeping you breathing. You come to."))

/datum/quest/kill/notorious_bounty/proc/grant_darkvision(mob/living/M)
	if(QDELETED(M))
		return
	ADD_TRAIT(M, TRAIT_DARKVISION, "[type]")
	M.update_sight()

/datum/quest/kill/notorious_bounty/proc/clear_boss_marker()
	var/mob/living/boss = boss_ref?.resolve()
	if(QDELETED(boss))
		return
	boss.remove_filter("notorious_bounty_outline")

//TODO(flavor): Boss outlasted the hunt and is paid. Should land as a win.
/datum/quest/kill/notorious_bounty/proc/pay_out_boss(mob/living/boss)
	if(boss_paid || !hunt_engaged)
		return FALSE
	if(QDELETED(boss) || !boss.client || boss.stat == DEAD)
		return FALSE
	boss_paid = TRUE
	var/turf/boss_turf = get_turf(boss)
	to_chat(boss, span_danger("<b>The hunting party came for you and could not finish you. You escape to safety - [NOTORIOUS_BOUNTY_SURVIVAL_TRIUMPH] TRIUMPH is yours.</b>"))
	boss.adjust_triumphs(NOTORIOUS_BOUNTY_SURVIVAL_TRIUMPH, TRUE, "notorious bounty: outlasted the hunt", earned = TRUE)
	message_admins("[key_name_admin(boss)] outlasted notorious bounty '[boss_name]' at [ADMIN_COORDJMP(boss_turf)] ([region]).")
	return TRUE
