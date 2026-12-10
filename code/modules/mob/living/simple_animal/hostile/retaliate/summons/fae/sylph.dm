/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph
	icon = 'icons/mob/summonable/32x32.dmi'
	name = "sylph"
	icon_state = "sylph"
	icon_living = "sylph"
	icon_dead = "vvd"
	summon_tier = 4
	gender = MALE
	emote_hear = null
	emote_see = null
	speak_chance = 1
	turns_per_move = 6
	see_in_dark = 6
	move_to_delay = 3
	base_intents = list(/datum/intent/simple/bite)
	butcher_results = list()
	faction = list("fae")
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	health = 700
	maxHealth = 700
	melee_damage_lower = 28
	melee_damage_upper = 40
	vision_range = 7
	aggro_vision_range = 9
	environment_smash = ENVIRONMENT_SMASH_STRUCTURES
	simple_detect_bonus = 20
	retreat_distance = 4
	minimum_distance = 3
	food_type = list()
	footstep_type = FOOTSTEP_MOB_BAREFOOT
	pooptype = null
	STACON = 13
	STASTR = 12
	STASPD = 8
	simple_detect_bonus = 20
	deaggroprob = 0
	defprob = 50
	mob_can_dodge = TRUE
	// del_on_deaggro = 44 SECONDS
	retreat_health = 0.3
	food = 0
	attack_sound = null
	dodgetime = 4 SECONDS
	aggressive = 1
	ranged = TRUE
	rapid = 3
	projectiletype = /obj/projectile/magic/frostbolt/greater
	ranged_message = "throws icy magick"
	ranged_cooldown_time = 6 SECONDS
	var/frost_cd = 0

/obj/projectile/magic/frostbolt/greater
	name = "greater frostbolt"
	damage = 36
	range = 6
	speed = 6 //higher is slower

/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph/Initialize(mapload)
	src.adjust_skillrank(/datum/skill/combat/unarmed, 5, TRUE)
	. = ..()

/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph/simple_add_wound(datum/wound/wound, silent = FALSE, crit_message = FALSE)	//no wounding the fiend
	return

/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph/OpenFire(atom/target)
	if(get_dist(src, target) <= 1)
		return
	return ..()

/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph/AttackingTarget()
	if(SEND_SIGNAL(src, COMSIG_HOSTILE_PRE_ATTACKINGTARGET, target) & COMPONENT_HOSTILE_NO_PREATTACK)
		return FALSE
	SEND_SIGNAL(src, COMSIG_HOSTILE_ATTACKINGTARGET, target)
	in_melee = TRUE
	var/mob/living/victim = target
	if(QDELETED(target))
		return
	. = target.attack_animal(src)
	if(!. || !isliving(victim) || QDELETED(victim) || victim.stat == DEAD || world.time < frost_cd || victim.anti_magic_check())
		return
	if(victim.has_status_effect(/datum/status_effect/buff/frostbite))
		return
	frost_cd = world.time + 3 SECONDS
	if(victim.remove_status_effect(/datum/status_effect/buff/frost))
		victim.apply_status_effect(/datum/status_effect/buff/frostbite)
	else
		victim.apply_status_effect(/datum/status_effect/buff/frost)

/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph/death(gibbed)
	..()
	var/turf/deathspot = get_turf(src)
	if(!drop_leyline_material(deathspot, /obj/item/magic/fae/essence, 1))
		new /obj/item/magic/fae/essence(deathspot)
		new /obj/item/magic/fae/scale(deathspot)
		new /obj/item/magic/fae/scale(deathspot)
		new /obj/item/magic/fae/core(deathspot)
		new /obj/item/magic/fae/core(deathspot)
		new /obj/item/magic/fae/dust(deathspot)
		new /obj/item/magic/fae/dust(deathspot)
		new /obj/item/magic/fae/dust(deathspot)
		new /obj/item/magic/fae/dust(deathspot)
		new /obj/item/magic/melded/t2(deathspot)

	update_icon()
	spill_embedded_objects()
	qdel(src)
