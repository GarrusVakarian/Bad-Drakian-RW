#define MANEATER_ENCOUNTER_INTERVAL (3 SECONDS)
#define MANEATER_IMPLANT_INTERVAL (2 SECONDS)
#define MANEATER_ENCOUNTER_LIMIT (60 SECONDS)
#define MANEATER_CHEW_DAMAGE 20
#define MANEATER_IMPLANT_DAMAGE 10
#define MANEATER_EGG_LIMIT 12
#define MANEATER_LEAK_PER_EGG (5 MINUTES)

/obj/structure/flora/roguegrass/maneater
	name = "grass"
	desc = "Green and vivid. Was that a tendril?"
	icon = 'icons/roguetown/mob/monster/maneater.dmi'
	icon_state = "maneater-hidden"
	max_integrity = 5

/obj/structure/flora/roguegrass/maneater/update_icon()
	return

/obj/structure/flora/roguegrass/maneater/real
	var/aggroed = 0
	max_integrity = 100
	integrity_failure = 0.15
	attacked_sound = list('sound/vo/mobs/plant/pain (1).ogg','sound/vo/mobs/plant/pain (2).ogg','sound/vo/mobs/plant/pain (3).ogg','sound/vo/mobs/plant/pain (4).ogg')
	var/list/eatablez = list(/obj/item/bodypart, /obj/item/organ, /obj/item/reagent_containers/food/snacks/rogue/meat)
	var/last_eat
	buckle_lying = FALSE
	buckle_prevents_pull = TRUE
	buckle_blocks_spells = TRUE
	var/seednutrition = 0
	var/max_seednutrition = 100
	var/mob/planter = null
	var/mob/living/carbon/human/encounter_victim
	var/encounter_timer
	var/encounter_deadline
	var/encounter_eggs_implanted
	var/encounter_announced_implant = FALSE

/obj/structure/flora/roguegrass/maneater/real/process()
	if(seednutrition >= max_seednutrition)
		produce_seed()
		seednutrition = 0
	if(world.time > aggroed + 30 SECONDS && !has_buckled_mobs())
		aggroed = 0
		update_icon()
		STOP_PROCESSING(SSobj, src)
		return TRUE

/obj/structure/flora/roguegrass/maneater/real/obj_break(damage_flag)
	..()
	end_maneater_encounter()
	unbuckle_all_mobs()
	if(contents.len)
		for(var/obj/item/eaten in contents)
			var/turf/target = get_ranged_target_turf(src, pick(GLOB.alldirs), 1)
			playsound(src,'sound/misc/maneaterspit.ogg', 100)
			eaten.forceMove(target)
			contents.Remove(eaten)
	STOP_PROCESSING(SSobj, src)

/obj/structure/flora/roguegrass/maneater/real/Destroy()
	end_maneater_encounter()
	unbuckle_all_mobs()
	if(contents.len)
		for(var/obj/item/eaten in contents)
			var/turf/target = get_ranged_target_turf(src, pick(GLOB.alldirs), 1)
			playsound(src,'sound/misc/maneaterspit.ogg', 100)
			eaten.forceMove(target)
			contents.Remove(eaten)
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/structure/flora/roguegrass/maneater/real/Crossed(atom/movable/AM)
	var/mob/living/victim = AM
	var/is_living = isliving(victim)
	if(is_living && (victim.is_airborne_over_vegetation() || is_seelie_hovering(victim)))
		return
	..()
	if(is_living && victim.m_intent != MOVE_INTENT_RUN && HAS_TRAIT(victim, TRAIT_LOCAL_KNOWLEDGE))
		return
	if(obj_broken)
		return
	if(world.time <= last_eat + 8 SECONDS)
		return
	if(has_buckled_mobs())
		return

	if(!aggroed)
		START_PROCESSING(SSobj, src)
	aggroed = world.time
	update_icon()

	if(!is_living)
		if(is_type_in_list(AM, eatablez))
			last_eat = world.time
			playsound(src,'sound/misc/eat.ogg', rand(30,60), TRUE)
			AM.forceMove(src)
			seednutrition += 10
		return

	if(victim == planter)
		return
	if(!victim.ambushable())
		return
	if(victim.m_intent == MOVE_INTENT_SNEAK)
		return
	var/mob/living/carbon/human/human = victim
	if(istype(human) && human.implanted_egg_count() >= MANEATER_EGG_LIMIT)
		return

	if(!buckle_mob(victim, TRUE, check_loc = FALSE))
		return
	if(istype(human) && human.maneater_encounter_allowed())
		start_maneater_encounter(human)
		return
	visible_message(span_warningbig("[src] begins to gnaw on [victim]!"))
	encounter_timer = addtimer(CALLBACK(src, PROC_REF(begin_eat), victim), MANEATER_ENCOUNTER_INTERVAL, TIMER_STOPPABLE)

/obj/structure/flora/roguegrass/maneater/real/proc/begin_eat(mob/living/victim, chew_factor = 1)
	if(QDELETED(victim) || obj_broken || victim.buckled != src || victim == encounter_victim)
		return
	encounter_timer = null
	if(victim.loc != loc)
		return
	var/mob/living/carbon/human/human = victim
	if(istype(human) && human.implanted_egg_count() >= MANEATER_EGG_LIMIT)
		maneater_spit_out(victim, force = TRUE)
		return
	last_eat = world.time

	visible_message(span_warning("[src] chews on [victim]!"))

	playsound(src,'sound/misc/eat.ogg', rand(30,60), TRUE)
	if(!iscarbon(victim))
		victim.adjustBruteLoss(MANEATER_CHEW_DAMAGE)
	else
		var/list/available_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
		var/zone
		var/obj/item/bodypart/limb
		while(length(available_zones))
			zone = pick_n_take(available_zones)
			limb = victim.get_bodypart(zone)
			if(limb)
				break
		if(!limb)
			maneater_spit_out(victim)
			return
		victim.fullscreen_redflash("redflash3")
		playsound(loc, list('sound/vo/mobs/plant/attack (1).ogg','sound/vo/mobs/plant/attack (2).ogg','sound/vo/mobs/plant/attack (3).ogg','sound/vo/mobs/plant/attack (4).ogg'), 100, FALSE, -1)
		if(prob(chew_factor * 15))
			if(limb.dismember(damage = MANEATER_CHEW_DAMAGE))
				limb.forceMove(src)
				seednutrition += 25
				if(!victim.mind)
					victim.gib()
					seednutrition += 25
					return
				maneater_spit_out(victim)
				return
		else
			victim.run_armor_check(zone, BCLASS_CUT, damage = MANEATER_CHEW_DAMAGE)

	if(victim.stat == DEAD || victim.stat == UNCONSCIOUS)
		if(!victim.mind)
			victim.gib()
			seednutrition += 50
			return
		maneater_spit_out(victim)
		return

	if(victim.buckled == src)
		encounter_timer = addtimer(CALLBACK(src, PROC_REF(begin_eat), victim, min(chew_factor * 2, 8)), MANEATER_ENCOUNTER_INTERVAL, TIMER_STOPPABLE)

/obj/structure/flora/roguegrass/maneater/real/proc/maneater_spit_out(mob/living/C, force = FALSE)
	if(!istype(C) || !unbuckle_mob(C, force))
		return
	visible_message(span_danger("[src] spits out [C]!"))
	playsound(src,'sound/misc/maneaterspit.ogg', 100)
	return TRUE

/mob/living/carbon/human/proc/maneater_encounter_allowed()
	return !QDELETED(src) && stat == CONSCIOUS && client?.prefs?.maneater_encounters && erp_panel_enabled() && accepts_oviposition() && can_do_sex()

/// Called by each of the three preferences that permit the alternate encounter.
/mob/living/carbon/human/proc/recheck_maneater_consent()
	var/obj/structure/flora/roguegrass/maneater/real/plant = buckled
	if(istype(plant) && plant.encounter_victim == src && !maneater_encounter_allowed())
		plant.end_maneater_encounter()

/obj/structure/flora/roguegrass/maneater/real/proc/start_maneater_encounter(mob/living/carbon/human/victim)
	encounter_victim = victim
	encounter_deadline = world.time + MANEATER_ENCOUNTER_LIMIT
	encounter_eggs_implanted = 0
	encounter_announced_implant = FALSE
	RegisterSignal(victim, list(COMSIG_MOB_LOGOUT, COMSIG_LIVING_DEATH), PROC_REF(on_encounter_victim_lost))
	visible_message(span_warningbig("[src] holds [victim] tightly in its tendrils!"))
	encounter_timer = addtimer(CALLBACK(src, PROC_REF(advance_maneater_encounter), victim), MANEATER_ENCOUNTER_INTERVAL, TIMER_STOPPABLE)

/obj/structure/flora/roguegrass/maneater/real/proc/on_encounter_victim_lost(datum/source)
	SIGNAL_HANDLER
	if(source == encounter_victim)
		end_maneater_encounter()

/obj/structure/flora/roguegrass/maneater/real/post_unbuckle_mob(mob/living/victim)
	. = ..()
	if(victim == encounter_victim)
		clear_maneater_encounter()
	else
		cancel_maneater_timer()

/obj/structure/flora/roguegrass/maneater/real/proc/clear_maneater_encounter()
	if(encounter_victim)
		UnregisterSignal(encounter_victim, list(COMSIG_MOB_LOGOUT, COMSIG_LIVING_DEATH))
	encounter_victim = null
	cancel_maneater_timer()
	last_eat = world.time

/obj/structure/flora/roguegrass/maneater/real/proc/cancel_maneater_timer()
	if(encounter_timer)
		deltimer(encounter_timer)
		encounter_timer = null

/obj/structure/flora/roguegrass/maneater/real/proc/end_maneater_encounter()
	var/mob/living/carbon/human/victim = encounter_victim
	if(!victim)
		return
	if(victim.buckled == src)
		maneater_spit_out(victim, force = TRUE)
	else
		clear_maneater_encounter()

/obj/structure/flora/roguegrass/maneater/real/proc/advance_maneater_encounter(mob/living/carbon/human/victim)
	if(victim != encounter_victim || !victim)
		return
	encounter_timer = null
	if(QDELETED(victim) || victim.buckled != src || victim.loc != loc || obj_broken || world.time >= encounter_deadline || !victim.maneater_encounter_allowed())
		end_maneater_encounter()
		return
	var/egg_count = victim.implanted_egg_count()
	if(egg_count >= MANEATER_EGG_LIMIT)
		end_maneater_encounter()
		return

	var/datum/sex_controller/controller = victim.sexcon
	var/obj/item/bodypart/groin = victim.get_bodypart(BODY_ZONE_PRECISE_GROIN)
	if(!istype(controller) || controller.knotted_status != KNOTTED_NULL || !groin)
		end_maneater_encounter()
		return
	var/implant_site = SEX_PART_ANUS
	if(controller.has_chastity_anal())
		if(!victim.getorganslot(ORGAN_SLOT_VAGINA) || controller.has_chastity_vagina())
			end_maneater_encounter()
			return
		implant_site = SEX_PART_CUNT

	var/next_delay = MANEATER_ENCOUNTER_INTERVAL
	var/obj/item/covering = find_encounter_covering(victim)
	if(covering)
		if(!clear_encounter_covering(victim, covering))
			end_maneater_encounter()
			return
	else if(victim.underwear)
		var/obj/item/undies/underwear = victim.underwear
		var/turf/ground = get_turf(victim)
		if(!ground || QDELETED(underwear) || underwear.loc != victim || HAS_TRAIT(underwear, TRAIT_NODROP) || (underwear.item_flags & DROPDEL))
			end_maneater_encounter()
			return
		if(!underwear.forceMove(ground) || underwear.loc != ground)
			end_maneater_encounter()
			return
		var/obj/item/bodypart/chest = victim.get_bodypart(BODY_ZONE_CHEST)
		chest?.remove_bodypart_feature(underwear.undies_feature)
		victim.underwear = null
		maneater_encounter_message(victim, span_warning("[src]'s tendrils pull off [victim]'s [underwear]."), span_warning("[src]'s tendrils pull off my [underwear]."))
		next_delay = MANEATER_IMPLANT_INTERVAL
	else if(!encounter_announced_implant)
		encounter_announced_implant = TRUE
		maneater_encounter_message(victim, span_love("[src]'s tendrils push into [victim]."), span_love(span_reallybig("I feel [src]'s tendrils push into me!!")))
		next_delay = MANEATER_IMPLANT_INTERVAL
	else
		var/static/list/seed_appearance = list(
			"name" = "soft maneater seed",
			"desc" = "A warm, smooth seed with a faintly yielding shell.",
			"appearance" = "Small",
			"color" = COLOR_GREEN,
			"maneater_seed" = TRUE,
		)
		if(!victim.receive_implanted_eggs(1, seed_appearance))
			end_maneater_encounter()
			return
		encounter_eggs_implanted++
		controller.set_arousal(controller.arousal + 5)
		maneater_encounter_message(victim, span_love("[victim] flinches as an egg settles inside them."), span_love("I feel an egg settle heavily inside me."))
		apply_maneater_encounter_effects(victim, groin, implant_site)
		var/obj/item/bodypart/chest = victim.get_bodypart(BODY_ZONE_CHEST)
		if(chest?.receive_damage(brute = MANEATER_IMPLANT_DAMAGE))
			victim.update_damage_overlays()
		if(egg_count + 1 >= MANEATER_EGG_LIMIT)
			end_maneater_encounter()
			return
		next_delay = MANEATER_IMPLANT_INTERVAL
	if(encounter_victim == victim)
		encounter_timer = addtimer(CALLBACK(src, PROC_REF(advance_maneater_encounter), victim), next_delay, TIMER_STOPPABLE)

/obj/structure/flora/roguegrass/maneater/real/proc/find_encounter_covering(mob/living/carbon/human/victim)
	for(var/obj/item/covering in victim.get_equipped_items(include_pockets = FALSE, include_beltslots = FALSE))
		if(!QDELETED(covering) && covering.surgery_cover && zone2covered(BODY_ZONE_PRECISE_GROIN, covering.body_parts_covered_dynamic))
			return covering
	return null

/obj/structure/flora/roguegrass/maneater/real/proc/clear_encounter_covering(mob/living/carbon/human/victim, obj/item/covering)
	if(HAS_TRAIT(covering, TRAIT_NODROP) || (covering.item_flags & DROPDEL))
		return FALSE
	var/obj/item/clothing/armor = covering
	if(istype(armor) && armor.armor_class != ARMOR_CLASS_NONE && !armor.obj_broken)
		if(!armor.integrity_failure || !armor.max_integrity || armor.obj_integrity <= 0 || (armor.resistance_flags & INDESTRUCTIBLE))
			return FALSE
		visible_message(span_warning("[src]'s tendrils gnaw at [victim]'s [armor]."))
		var/previous_integrity = armor.obj_integrity
		victim.checkarmor(BODY_ZONE_PRECISE_GROIN, BCLASS_CUT, MANEATER_CHEW_DAMAGE, armor_to_break_and_drop = armor)
		if(!QDELETED(armor) && armor.loc == victim)
			return armor.obj_integrity < previous_integrity
	else if(!victim.dropItemToGround(covering))
		return FALSE
	// Conjured armor can dispel itself from its normal dropped() hook.
	if(QDELETED(covering))
		return TRUE
	if(covering.loc != get_turf(victim))
		return FALSE
	maneater_encounter_message(victim, span_warning("[src]'s tendrils pull off [victim]'s [covering]."), span_warning("[src]'s tendrils pull off my [covering]."))
	return TRUE

/obj/structure/flora/roguegrass/maneater/real/proc/maneater_encounter_message(mob/living/carbon/human/victim, message, self_message, extreme_only = FALSE)
	var/list/excluded = list()
	for(var/mob/observer in hearers(DEFAULT_MESSAGE_RANGE, victim))
		var/datum/preferences/preferences = observer.client?.prefs
		if(!preferences?.sexable || !preferences.accept_oviposition || (extreme_only && !preferences.extreme_erp))
			excluded += observer
	victim.visible_message(message, self_message, ignored_mobs = excluded)

/obj/structure/flora/roguegrass/maneater/real/proc/apply_maneater_encounter_effects(mob/living/carbon/human/victim, obj/item/bodypart/groin, implant_site)
	if(encounter_eggs_implanted > 3)
		return
	var/load_color = GLOB.testicle_load_colors["Green"]
	apply_creampie_drip(victim, implant_site, use_long = TRUE, added_duration = MANEATER_LEAK_PER_EGG, load_color = load_color, silent = encounter_eggs_implanted < 3)
	switch(encounter_eggs_implanted)
		if(1)
			if(victim.client?.prefs?.extreme_erp && HAS_TRAIT(victim, TRAIT_POPPABLE) && !HAS_TRAIT(victim, TRAIT_RESILIENT_LOVER) && !victim.has_wound(/datum/wound/fracture/groin))
				if(groin.add_wound(/datum/wound/fracture/groin))
					maneater_encounter_message(victim, span_danger("[victim] jerks as their pelvis cracks."), span_danger("I feel a sharp crack in my pelvis."), extreme_only = TRUE)
		if(2)
			maneater_encounter_message(victim, span_love("[victim] trembles in [src]'s grip."), span_love("[src]'s tendrils leave me trembling."))
			if(!victim.has_status_effect(/datum/status_effect/quivering))
				victim.apply_status_effect(/datum/status_effect/quivering)
				victim.confused += 25
			victim.OffBalance(30 SECONDS)
		if(3)
			var/datum/status_effect/knot_gaped/gaped = victim.has_status_effect(/datum/status_effect/knot_gaped)
			if(istype(gaped))
				gaped.load_color = load_color
				gaped.duration = max(gaped.duration, world.time + initial(gaped.duration))
			else
				victim.apply_status_effect(/datum/status_effect/knot_gaped, load_color)
			maneater_encounter_message(victim, span_love("[victim] shudders as fluid starts to leak."), span_love("I feel stretched and sore."))

/obj/structure/flora/roguegrass/maneater/real/update_icon()
	if(obj_broken)
		name = "MANEATER"
		desc = "This cunning creature is thankfully defeated."
		icon_state = "maneater-dead"
		return
	if(aggroed)
		name = "MANEATER"
		icon_state = "maneater"
	else
		name = "grass"
		icon_state = "maneater-hidden"

/obj/structure/flora/roguegrass/maneater/real/user_unbuckle_mob(mob/living/buckled_mob, mob/living/user, break_factor = 1)
	if(!isliving(user) || QDELETED(buckled_mob) || buckled_mob.buckled != src)
		return
	if(obj_broken)
		return ..()

	if(user != buckled_mob)
		user.visible_message(span_warning("[user] tries to pull [buckled_mob] free of [src]!"))
	else
		user.visible_message(span_warning("[user] tries to break free of [src]!"))

	var/time2mount = CLAMP((user.STASTR * 2 * break_factor), 1, 99)
	if(istype(src, /obj/structure/flora/roguegrass/maneater/real/small))
		time2mount *= 2
	if(!do_after(user, 1.5 SECONDS, FALSE, src, TRUE, null, FALSE, TRUE))
		user.visible_message(span_warning("[buckled_mob] stops struggling!"))
		return
	if(QDELETED(buckled_mob) || buckled_mob.buckled != src)
		return
	if(prob(time2mount))
		return ..()
	user_unbuckle_mob(buckled_mob, user, break_factor * 1.5) // Recursive loop that gives you better breakout chance every time

/obj/structure/flora/roguegrass/maneater/real/user_buckle_mob(mob/living/buckled_mob, mob/living/user) //Don't want them getting put on the rack other than by spiking
	return

/obj/structure/flora/roguegrass/maneater/real/attackby(obj/item/W, mob/user, params)
	..()
	aggroed = world.time
	update_icon()


//SMALL MANEATER

/obj/structure/flora/roguegrass/maneater/real/small
	name = "small maneater"
	desc = "Green and vivid. This one seems smaller than usual."
	icon = 'icons/roguetown/mob/monster/maneater.dmi'
	icon_state = "maneater-hidden"
	max_integrity = 50
	seednutrition = 0
	max_seednutrition = 50
	var/growth_stage = 1
	var/max_growth_stage = 3
	var/growth_time = 20 MINUTES


/obj/structure/flora/roguegrass/maneater/real/small/Initialize(mapload)
	. = ..()
	transform = transform.Scale(0.75, 0.75)  // Start larger than an kobold.
	addtimer(CALLBACK(src, PROC_REF(try_grow)), growth_time)

/obj/structure/flora/roguegrass/maneater/real/small/Crossed(atom/movable/AM)
	..()
	if(world.time <= last_eat + 5 SECONDS)
		return
	if(has_buckled_mobs())
		return
	if(isliving(AM))
		return

	if(is_type_in_list(AM, eatablez))
		last_eat = world.time
		playsound(src,'sound/misc/eat.ogg', rand(30,60), TRUE)
		AM.forceMove(src)
		seednutrition += 10

	return

/obj/structure/flora/roguegrass/maneater/real/small/proc/try_grow()
	if(growth_stage < max_growth_stage)
		growth_stage++
		// Largest growth stage stays under the adult's 1.0 size
		transform = transform.Scale(1.1, 1.1)
		visible_message(span_warning("[src] grows bigger!"))
		playsound(loc, list('sound/vo/mobs/plant/attack (1).ogg','sound/vo/mobs/plant/attack (2).ogg','sound/vo/mobs/plant/attack (3).ogg','sound/vo/mobs/plant/attack (4).ogg'), 100, FALSE, -1)
		addtimer(CALLBACK(src, PROC_REF(try_grow)), growth_time)
		return

	// Replace with adult form
	visible_message(span_danger("[src] reaches full maturity!"))
	var/turf/T = get_turf(src)
	var/obj/structure/flora/roguegrass/maneater/real/myboy = new(T)
	myboy.planter = planter
	qdel(src)

/obj/structure/flora/roguegrass/maneater/real/small/update_icon()
	..()
	name = "small " + name


//MANEATER SEEDS

/obj/item/maneaterseed
	name = "maneater seed"
	desc = "A seed from a maneater. It looks like it could grow into something dangerous if planted in green grass or dirt."
	icon = 'icons/roguetown/mob/monster/maneater.dmi'
	icon_state = "maneater-seed"
	max_integrity = 5
	sellprice = 30
	dropshrink = 0.7

/obj/item/maneaterseed/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	var/turf/T = get_turf(target)
	if(istype(T, /turf/open/floor/rogue/dirt) || istype(T, /turf/open/floor/rogue/grass))
		if(!proximity_flag)
			return
		for(var/obj/structure/flora/roguegrass/maneater/M in T)
			to_chat(user, span_warning("The maneater plants need more space between them to grow."))
			return
		for(var/turf/adjacent in orange(2, T))
			for(var/obj/structure/flora/roguegrass/maneater/M in adjacent)
				to_chat(user, span_warning("The maneater plants need more space between them to grow."))
				return
		for(var/obj/effect/decal/D in T) //To stop planting on mapped cobble decals etc
			to_chat(user, span_warning("The ground is too uneven to plant a maneater seed here."))
			return
		user.visible_message(span_notice("[user] begins planting a maneater seed."), \
				span_notice("I begin planting the maneater seed."))
		if(do_after(user, 10 SECONDS))
			var/obj/structure/flora/roguegrass/maneater/real/small/myboy = new(T)
			myboy.planter = user
			user.visible_message(span_notice("[user] plants a maneater seed."), \
				span_notice("I plant the maneater seed."))
			qdel(src)
			message_admins("[user]/([user.ckey]) plants a maneater seed at [ADMIN_VERBOSEJMP(T)]")
			return
	..()

/obj/structure/flora/roguegrass/maneater/real/proc/produce_seed()
	visible_message(span_warning("[src] spits out a seed!"))
	var/turf/target = get_ranged_target_turf(src, pick(GLOB.alldirs), rand(1,3))
	var/obj/item/maneaterseed/S = new(get_turf(src))
	S.throw_at(target,3,2)
	playsound(src,'sound/misc/maneaterspit.ogg', 100)

#undef MANEATER_ENCOUNTER_INTERVAL
#undef MANEATER_IMPLANT_INTERVAL
#undef MANEATER_ENCOUNTER_LIMIT
#undef MANEATER_CHEW_DAMAGE
#undef MANEATER_IMPLANT_DAMAGE
#undef MANEATER_EGG_LIMIT
#undef MANEATER_LEAK_PER_EGG
