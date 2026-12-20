// Ochre familiar powers implemented with BD's spell holders and familiar lifecycle.
/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar
	name = "Grasp of Nature"
	desc = "Draw a loose item toward you."
	projectile_type = /obj/projectile/magic/familiar_fetch
	releasedrain = 0
	xp_gain = FALSE
	invocation_type = "none"
	invocations = null

// Both Grasp variants inherit Fetch's mage speech check even without an invocation.
/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/arcane_speech_error(mob/living/user)
	return null

/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void
	name = "Grasp of the Void"

/obj/projectile/magic/familiar_fetch
	name = "grasping bolt"
	icon_state = "cursehand0"
	range = 15

/obj/projectile/magic/familiar_fetch/on_hit(atom/target)
	. = ..()
	var/obj/item/item = target
	if(istype(item) && isturf(item.loc) && !item.anchored && !QDELETED(firer))
		item.throw_at(get_step(firer, get_dir(firer, item)), 15, 3)

/obj/effect/proc_holder/spell/self/fey_shroud
	name = "Fey Shroud"
	desc = "Fade from sight for 15 seconds."
	recharge_time = 2 MINUTES
	var/fade_in_time = 0
	var/announce_fade = FALSE

/obj/effect/proc_holder/spell/self/fey_shroud/cast(list/targets, mob/living/carbon/human/species/familiar/planar/user)
	if(!istype(user))
		return FALSE
	var/expires_at = world.time + 15 SECONDS
	if(user.mob_timers[MT_INVISIBILITY] >= expires_at)
		revert_cast(user)
		return FALSE
	if(announce_fade)
		user.visible_message(span_warning("[user.name] starts to fade into thin air!"), span_notice("You start to become invisible!"))
	animate(user, alpha = 0, time = fade_in_time)
	user.set_invisibility_expiry(expires_at)
	addtimer(CALLBACK(user, TYPE_PROC_REF(/mob/living, finish_familiar_invisibility), expires_at, announce_fade), 15 SECONDS)
	return TRUE

/obj/effect/proc_holder/spell/self/fey_shroud/penumbral
	name = "Penumbral Shroud"
	desc = "Fade into shadow for 15 seconds."

/obj/effect/proc_holder/spell/self/natures_bounty
	name = "Nature's Bounty"
	desc = "Draw three crops or herbs from the ground."
	recharge_time = 10 MINUTES
	var/static/list/forage = list(
		/obj/item/natural/fibers, /obj/item/natural/chaff/wheat, /obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/berries/rogue, /obj/item/alch/atropa, /obj/item/alch/rosa,
	)

/obj/effect/proc_holder/spell/self/natures_bounty/cast(list/targets, mob/living/user)
	var/turf/open/ground = user.loc
	if(!istype(ground))
		revert_cast(user)
		return FALSE
	for(var/i in 1 to 3)
		var/crop = pick(forage)
		new crop(ground)
	return TRUE

/obj/effect/proc_holder/spell/self/alchemical_stomach
	name = "Alchemical Stomach"
	desc = "Brew up to four different ingredients into a potion of up to 90 drams. Outside combat mode, click yourself with an ingredient to swallow it. Use Touch with an empty hand to retrieve the last one. Others can do this for you too."
	recharge_time = 10 SECONDS

/obj/effect/proc_holder/spell/self/alchemical_stomach/cast(list/targets, mob/living/carbon/human/species/familiar/planar/sprite/user)
	if(!istype(user) || !user.alchemical_reserve || !user.brew_alchemical_reserve())
		revert_cast(user)
		return FALSE
	return TRUE

/// These abilities need a free mouth, but have no spoken incantation.
/obj/effect/proc_holder/spell/invoked/familiar_bite
	invocation_type = "none"
	range = 1
	recharge_time = 10 SECONDS

/obj/effect/proc_holder/spell/invoked/familiar_bite/proc/mouth_is_free(mob/living/carbon/user)
	return istype(user) && !user.is_mouth_blocked() && !user.is_muzzled() && !HAS_TRAIT(user, TRAIT_BAGGED)

/obj/effect/proc_holder/spell/invoked/familiar_bite/can_cast(mob/user = usr)
	return mouth_is_free(user) && ..()

/obj/effect/proc_holder/spell/invoked/familiar_bite/check_cast_requirements(skipcharge, mob/user, check_charge = TRUE)
	return mouth_is_free(user) && ..()

/obj/effect/proc_holder/spell/invoked/alchemical_bite
	parent_type = /obj/effect/proc_holder/spell/invoked/familiar_bite
	name = "Alchemical Bite"
	desc = "Give a nearby creature up to five drams, or pour as much as will fit into an open container. With an empty stomach, draw as much as you can from it instead."

/obj/effect/proc_holder/spell/invoked/alchemical_bite/cast(list/targets, mob/living/carbon/human/species/familiar/planar/sprite/user)
	var/atom/target = length(targets) ? targets[1] : null
	if(!istype(user) || !user.alchemical_reserve || !target || !user.Adjacent(target) || target == user)
		revert_cast(user)
		return FALSE
	var/obj/item/reagent_containers/container = target
	if(istype(container) && container.is_open_container() && container.reagents)
		var/datum/reagents/reserve = user.alchemical_reserve
		if(reserve.total_volume)
			if(!container.reagents.holder_full() && reserve.trans_to(container, reserve.total_volume, transfered_by = user))
				return TRUE
		else if(container.reagents.trans_to(reserve, container.reagents.total_volume, transfered_by = user))
			return TRUE
		revert_cast(user)
		return FALSE
	var/mob/living/carbon/victim = target
	var/atom/start = user.loc
	var/datum/mind/caster = user.mind
	var/client/starting_client = user.client
	if(!user.doing && can_alchemical_bite(user, victim, start, caster, starting_client))
		user.visible_message(span_warning("[user] tries to bite [victim]!"), span_notice("I try to bite [victim]."))
		RegisterSignal(user, COMSIG_MOB_LOGOUT, PROC_REF(interrupt_alchemical_bite))
		var/datum/callback/recheck = CALLBACK(src, PROC_REF(can_alchemical_bite), user, victim, start, caster, starting_client)
		var/completed = do_mob(user, victim, 5 SECONDS, extra_checks = recheck, double_progress = TRUE, can_move = FALSE)
		qdel(recheck)
		UnregisterSignal(user, COMSIG_MOB_LOGOUT)
		if(completed && can_alchemical_bite(user, victim, start, caster, starting_client) && !victim.anti_magic_check() && user.alchemical_reserve.trans_to(victim, 5, transfered_by = user, method = INGEST))
			user.visible_message(span_warning("[user] bites [victim], delivering an alchemical dose!"))
			return TRUE
	if(!QDELETED(src) && !QDELETED(user))
		revert_cast(user)
	return FALSE

/obj/effect/proc_holder/spell/invoked/alchemical_bite/proc/interrupt_alchemical_bite(mob/living/user)
	SIGNAL_HANDLER
	user.doing = FALSE

/obj/effect/proc_holder/spell/invoked/alchemical_bite/proc/can_alchemical_bite(mob/living/carbon/human/species/familiar/planar/sprite/user, mob/living/carbon/victim, atom/start, datum/mind/caster, client/starting_client)
	if(QDELETED(src) || QDELETED(user) || QDELETED(caster) || caster.current != user || user.client != starting_client)
		return FALSE
	if(user.loc != start || user.stat != CONSCIOUS || !user.alchemical_reserve?.total_volume || !mouth_is_free(user))
		return FALSE
	return istype(victim) && !QDELETED(victim) && victim.stat != DEAD && victim.reagents && !victim.reagents.holder_full() && !victim.get_mouth_covering_gear() && user.Adjacent(victim)

/obj/effect/proc_holder/spell/self/familiar_create_stone
	name = "Create Stone"
	desc = "Draw a stone from the earth."
	recharge_time = 30 SECONDS

/obj/effect/proc_holder/spell/self/familiar_create_stone/cast(list/targets, mob/living/user)
	if(!isturf(user.loc))
		revert_cast(user)
		return FALSE
	new /obj/item/natural/stone(user.loc)
	return TRUE

/obj/effect/proc_holder/spell/self/planar_shape
	name = "Earthen Forge"
	desc = "Become a tool or weapon. Resist to return to your usual form."
	recharge_time = 30 SECONDS
	var/static/list/earthen_tools = list(
		"Short Sword" = /obj/item/rogueweapon/sword/short/iron,
		"Hunting Sword" = /obj/item/rogueweapon/sword/short/messer/iron,
		"Arming Sword" = /obj/item/rogueweapon/sword/iron,
		"Cudgel" = /obj/item/rogueweapon/mace/cudgel,
		"Warhammer" = /obj/item/rogueweapon/mace/warhammer,
		"Dagger" = /obj/item/rogueweapon/huntingknife/idagger,
		"Flail" = /obj/item/rogueweapon/flail,
		"Whip" = /obj/item/rogueweapon/whip,
		"Wooden Shield" = /obj/item/rogueweapon/shield/wood,
		"Axe" = /obj/item/rogueweapon/stoneaxe/woodcut,
		"Pickaxe" = /obj/item/rogueweapon/pick,
		"Hoe" = /obj/item/rogueweapon/hoe,
		"Thresher" = /obj/item/rogueweapon/thresher,
		"Sickle" = /obj/item/rogueweapon/sickle,
		"Pitchfork" = /obj/item/rogueweapon/pitchfork,
		"Tongs" = /obj/item/rogueweapon/tongs,
		"Hammer" = /obj/item/rogueweapon/hammer/iron,
		"Shovel" = /obj/item/rogueweapon/shovel,
		"Handsaw" = /obj/item/rogueweapon/handsaw,
		"Scissors" = /obj/item/rogueweapon/huntingknife/scissors,
		"Fishing Rod" = /obj/item/fishingrod,
		"Frying Pan" = /obj/item/cooking/pan,
		"Pot" = /obj/item/reagent_containers/glass/bucket/pot,
		"Bowl" = /obj/item/reagent_containers/glass/bowl,
		"Chisel Set" = /obj/item/rogueweapon/chisel/assembly,
		"Needle" = /obj/item/needle,
	)
	var/form_type
	var/conjure_only = FALSE
	var/include_staff = TRUE

/obj/effect/proc_holder/spell/self/planar_shape/cast(list/targets, mob/living/carbon/human/species/familiar/planar/user)
	if(!istype(user) || !isturf(user.loc) || user.planar_shell || user.pulledby || user.buckled)
		revert_cast(user)
		return FALSE
	var/turf/start = user.loc
	var/datum/mind/caster = user.mind
	var/chosen_type = form_type
	if(!chosen_type)
		var/list/options = earthen_tools
		if(include_staff)
			options = earthen_tools + list("Staff of the Binder" = /obj/item/rogueweapon/woodstaff/planar)
		var/choice = input(user, "Choose a form", name) as null|anything in options
		if(choice)
			chosen_type = options[choice]
	if(QDELETED(src) || QDELETED(user) || QDELETED(caster) || caster.current != user || user.stat != CONSCIOUS || !user.client || user.loc != start || user.planar_shell || user.pulledby || user.buckled || !chosen_type)
		if(!QDELETED(src) && !QDELETED(user))
			revert_cast(user)
		return FALSE
	var/obj/shape = new chosen_type(start)
	if(isitem(shape))
		var/obj/item/item = shape
		item.smeltresult = null
		item.salvage_result = null
		item.fiber_salvage = FALSE
		if(istype(item, /obj/item/rogueweapon))
			var/obj/item/rogueweapon/weapon = item
			weapon.blade_dulling = DULLING_SHAFT_CONJURED
		if(conjure_only)
			bind_earthen_copy(item, user)
			return TRUE
		item.AddComponent(/datum/component/conjured_item)
	if(user.enter_planar_shell(shape))
		return TRUE
	qdel(shape)
	revert_cast(user)
	return FALSE

/obj/effect/proc_holder/spell/self/planar_shape/proc/bind_earthen_copy(obj/item/item, mob/living/user)
	dispel_conjured_item()
	item.modify_max_integrity(max(1, round(item.max_integrity / 2)), can_break = FALSE)
	set_conjured_item(item)
	user.put_in_hands(item)

/obj/effect/proc_holder/spell/self/planar_shape/wall
	name = "Wall Forme"
	desc = "Become a stone wall. Resist to return to your usual form."
	form_type = /obj/structure/arcyne_wall/greater

/obj/effect/proc_holder/spell/self/planar_shape/greater
	name = "Greater Earthen Shaping"
	desc = "Conjure one tool or weapon at half durability. Creating another dismisses the first."
	conjure_only = TRUE
	include_staff = FALSE

/obj/effect/proc_holder/spell/self/planar_shape/void
	name = "Void Forge"
	include_staff = FALSE

/obj/effect/proc_holder/spell/self/planar_shape/infernal
	name = "Arcyne Attunement"
	desc = "Become a staff of infernal flame. Resist to return to your usual form."
	form_type = /obj/item/rogueweapon/woodstaff/planar/infernal

/obj/item/rogueweapon/woodstaff/planar
	name = "staff of the binder"
	desc = "A familiar has lent its form to a mage's staff."
	cast_time_reduction = 0.15

/obj/item/rogueweapon/woodstaff/planar/infernal
	name = "staff of the daemonbinder"
	desc = "A familiar has lent its form to a staff that smoulders with infernal heat."
	var/next_ignition = 0

/obj/item/rogueweapon/woodstaff/planar/infernal/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(proximity && world.time >= next_ignition && !QDELETED(target) && target != user)
		next_ignition = world.time + 1 SECONDS
		target.fire_act(1, 3)

/obj/effect/proc_holder/spell/self/infernal_warmth
	name = "Hearth Warmth"
	desc = "Share your campfire warmth with nearby allies. Resting in a bed grants deeper recovery."
	recharge_time = 10 SECONDS
	var/static/list/resting_places = list(/obj/structure/bed, /obj/structure/flora/roguetree/stump, /obj/item/bedsheet)

/obj/effect/proc_holder/spell/self/infernal_warmth/cast(list/targets, mob/living/user)
	if(!isturf(user.loc))
		revert_cast(user)
		return FALSE
	for(var/mob/living/carbon/human/ally in view(1, user))
		if(ally == user || ally.stat == DEAD || ally.construct)
			continue
		ally.apply_status_effect(/datum/status_effect/buff/campfire_stamina)
		ally.add_stress(/datum/stressevent/campfire)
		if(ally.resting && !ally.cmode)
			for(var/atom/resting_place in ally.loc)
				if(is_type_in_list(resting_place, resting_places))
					ally.apply_status_effect(/datum/status_effect/buff/campfire)
					break
	return TRUE

/obj/effect/proc_holder/spell/invoked/incendiary_bite
	parent_type = /obj/effect/proc_holder/spell/invoked/familiar_bite
	name = "Incendiary Bite"
	desc = "Bite a nearby target and set them alight."

/obj/effect/proc_holder/spell/invoked/incendiary_bite/cast(list/targets, mob/living/user)
	var/mob/living/victim = length(targets) ? targets[1] : null
	if(!isliving(victim) || victim == user || victim.stat == DEAD || !user.Adjacent(victim) || victim.anti_magic_check())
		revert_cast(user)
		return FALSE
	victim.fire_act(1, 10)
	return TRUE

/obj/effect/proc_holder/spell/self/infernal_flame
	name = "Hellfyre Wave"
	desc = "Breathe fire in a cone."
	recharge_time = 1 MINUTES
	var/burst = FALSE

/obj/effect/proc_holder/spell/self/infernal_flame/cast(list/targets, mob/living/user)
	var/turf/center = user.loc
	if(!istype(center))
		revert_cast(user)
		return FALSE
	for(var/turf/open/tile in view(2, center))
		if(tile == center)
			continue
		if(!burst && !(get_dir(center, tile) in list(user.dir, turn(user.dir, 45), turn(user.dir, -45))))
			continue
		if(locate(/obj/effect/hotspot) in tile)
			continue
		new /obj/effect/hotspot(tile, null, null, 10)
		new /obj/effect/temp_visual/fire(tile)
	return TRUE

/obj/effect/proc_holder/spell/self/infernal_flame/surge
	name = "Infernal Surge"
	desc = "Bathe the space around you in infernal flame."
	recharge_time = 15 SECONDS
	burst = TRUE

/obj/effect/proc_holder/spell/invoked/consume_familiar
	parent_type = /obj/effect/proc_holder/spell/invoked/familiar_bite
	name = "Consume"
	desc = "Absorb the essence of an adjacent mindless planar familiar. Each plane grants power once."

/obj/effect/proc_holder/spell/invoked/consume_familiar/cast(list/targets, mob/living/carbon/human/species/familiar/planar/drakeling/user)
	var/mob/living/simple_animal/pet/familiar/prey = length(targets) ? targets[1] : null
	if(!istype(user) || !user.can_consume(prey))
		to_chat(user, span_notice("I need a mindless familiar whose essence I haven't absorbed."))
		revert_cast(user)
		return FALSE
	var/datum/mind/caster = user.mind
	if(!do_mob(user, prey, 5 SECONDS) || QDELETED(src) || QDELETED(user) || !user.client || QDELETED(caster) || caster.current != user || !mouth_is_free(user) || !user.finish_consume(prey))
		if(!QDELETED(src) && !QDELETED(user))
			revert_cast(user)
		return FALSE
	return TRUE

/obj/effect/proc_holder/spell/invoked/projectile/aberrant_beam
	name = "Aberrant Beam"
	invocation_type = "none"
	desc = "Fire a bolt of void energy."
	range = 7
	recharge_time = 30 SECONDS
	projectile_type = /obj/projectile/magic/aberrant_familiar

/obj/projectile/magic/aberrant_familiar
	parent_type = /obj/projectile/magic/arcane_barrage
	name = "aberrant beam"
	icon_state = "cursehand0"
	damage = 20
	range = 7
