/obj/projectile/bullet/firearm/lead/firelance
	range = 3

/obj/item/ammo_casing/caseless/bullet/lead/firelance
	projectile_type = /obj/projectile/bullet/firearm/lead/firelance

/datum/intent/shoot/firelance
	desc = "Ignite the fuze and fire off a shot of 3 metres. Must be wielded in two hands."

/datum/intent/shoot/firelance/can_charge(atom/clicked_object)
	if(!..())
		return FALSE
	if(!masteritem || !masteritem.wielded || masteritem.obj_broken)
		return FALSE
	var/datum/component/firelance/comp = masteritem.GetComponent(/datum/component/firelance)
	if(!comp || comp.firing)
		return FALSE
	return TRUE

/proc/spawn_firelance_smoke(datum/weakref/user_ref, dist)
	var/mob/user = user_ref?.resolve()
	if(QDELETED(user))
		return
	var/turf/target_turf = get_ranged_target_turf(user, user.dir, dist)
	if(target_turf)
		new /obj/effect/particle_effect/smoke/arquebus(target_turf)

/obj/item/firelance_barrel
	name = "fire lance barrel"
	desc = "A tube made of wood and filled with blastpowder along with a fuze at the end. It seems ready to be attached to a spear."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "firelancebarrel"
	item_state = "firelancebarrel"
	pixel_x = -16
	pixel_y = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_HIP | SLOT_BELT_L | SLOT_BELT_R
	grid_width = 32
	grid_height = 64
	possible_item_intents = list(/datum/intent/use)
	max_integrity = 50
	resistance_flags = FLAMMABLE

/obj/item/firelance_barrel/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -6,"sy" = -2,"nx" = 9,"ny" = -1,"wx" = -6,"wy" = -1,"ex" = -2,"ey" = -3,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 21,"sturn" = -18,"wturn" = -18,"eturn" = 21,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.35,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/firelance_barrel/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Click with this held in your active hand on a spear that's on a table to turn it into a fire lance.")

/obj/item/firelance_barrel/proc/get_firelance_type(obj/item/rogueweapon/target)
	var/static/list/spear_to_firelance = list(
		/obj/item/rogueweapon/spear = /obj/item/rogueweapon/spear/firelance,
		/obj/item/rogueweapon/spear/stone = /obj/item/rogueweapon/spear/stone/firelance,
		/obj/item/rogueweapon/spear/bonespear = /obj/item/rogueweapon/spear/bonespear/firelance,
		/obj/item/rogueweapon/spear/bronze = /obj/item/rogueweapon/spear/bronze/firelance,
		/obj/item/rogueweapon/spear/psyspear = /obj/item/rogueweapon/spear/psyspear/firelance,
		/obj/item/rogueweapon/spear/ancient = /obj/item/rogueweapon/spear/ancient/firelance,
		/obj/item/rogueweapon/spear/silver = /obj/item/rogueweapon/spear/silver/firelance,
		/obj/item/rogueweapon/spear/blacksteel = /obj/item/rogueweapon/spear/blacksteel/firelance,
		/obj/item/rogueweapon/spear/partizan = /obj/item/rogueweapon/spear/partizan/firelance,
		/obj/item/rogueweapon/spear/ancient/decrepit/scrap = /obj/item/rogueweapon/spear/ancient/decrepit/scrap/firelance,
		/obj/item/rogueweapon/spear/militia = /obj/item/rogueweapon/spear/militia/firelance,
		/obj/item/rogueweapon/mace/goden = /obj/item/rogueweapon/mace/goden/firelance,
	)
	return spear_to_firelance[target.type]

/obj/item/firelance_barrel/pre_attack(atom/target, mob/living/user, params)
	if(..())
		return TRUE
	if(!istype(target, /obj/item/rogueweapon))
		return FALSE
	var/obj/item/rogueweapon/weapon = target
	var/firelance_type = get_firelance_type(weapon)
	if(!firelance_type)
		to_chat(user, span_warning("I can't fit this [src] onto [weapon]."))
		return TRUE
	if(!weapon.ontable())
		to_chat(user, span_warning("I need to place [weapon] on a table first."))
		return TRUE
	if(weapon.obj_broken)
		to_chat(user, span_warning("[weapon] is too broken to attach this [src] to."))
		return TRUE
	var/datum/component/ignitable/ign = weapon.GetComponent(/datum/component/ignitable)
	if(ign?.is_active)
		to_chat(user, span_warning("I can't fasten blastpowder onto a burning [weapon]!"))
		return TRUE
	user.visible_message(span_notice("[user] begins tying the [src] onto [weapon]..."), span_notice("I begin tying the [src] onto [weapon]..."))
	playsound(weapon, 'sound/foley/Building-01.ogg', 80, TRUE)
	if(!do_after(user, 3 SECONDS, target = weapon))
		return TRUE
	ign = weapon.GetComponent(/datum/component/ignitable)
	if(QDELETED(src) || QDELETED(weapon) || QDELETED(user) || !weapon.ontable() || weapon.obj_broken || ign?.is_active || user.get_active_held_item() != src)
		return TRUE
	var/obj/item/rogueweapon/lance = new firelance_type(weapon.loc)
	lance.pixel_x = weapon.pixel_x
	lance.pixel_y = weapon.pixel_y
	var/datum/component/firelance/comp = lance.GetComponent(/datum/component/firelance)
	comp?.attach_from_spear(weapon)
	playsound(lance, 'sound/foley/Building-01.ogg', 100, TRUE)
	user.visible_message(span_notice("[user] finishes tying the [src] onto [weapon], crafting \a [lance]."), span_notice("I finish tying the [src] onto [weapon], crafting \a [lance]."))
	qdel(src)
	return TRUE

/datum/component/firelance
	var/original_spear_type
	var/obj/item/rogueweapon/original_spear
	var/firing = FALSE

/datum/component/firelance/Initialize(spear_type)
	if(!istype(parent, /obj/item/rogueweapon))
		return COMPONENT_INCOMPATIBLE
	original_spear_type = spear_type
	var/obj/item/rogueweapon/lance = parent
	lance.trigger_guard = TRIGGER_GUARD_NORMAL

/datum/component/firelance/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ITEM_PRE_ATTACK, PROC_REF(on_pre_attack))
	RegisterSignal(parent, COMSIG_ITEM_AFTERATTACK, PROC_REF(on_afterattack))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/firelance/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ITEM_PRE_ATTACK, COMSIG_ITEM_AFTERATTACK, COMSIG_PARENT_EXAMINE))

/datum/component/firelance/Destroy()
	if(!QDELETED(original_spear))
		qdel(original_spear)
	original_spear = null
	return ..()

/datum/component/firelance/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_notice("A loaded fire lance barrel is tied below the spear head. Wield it in two hands to fire it.")

/datum/component/firelance/proc/attach_from_spear(obj/item/rogueweapon/source_spear)
	var/obj/item/rogueweapon/lance = parent
	var/datum/component/silverbless/src_bless = source_spear.GetComponent(/datum/component/silverbless)
	var/datum/component/silverbless/lance_bless = lance.GetComponent(/datum/component/silverbless)
	if(src_bless?.is_blessed && lance_bless && !lance_bless.is_blessed)
		lance_bless.apply_bless(src_bless.is_blessed)
	var/base_default = initial(source_spear.name)
	var/lance_default = initial(lance.name)
	if(findtext(source_spear.name, base_default))
		lance.name = trim(replacetext(source_spear.name, base_default, lance_default))
	else
		var/base_name = trim(replacetext(source_spear.name, " spear", ""))
		if(cmptext(base_name, "spear"))
			base_name = ""
		lance.name = length(base_name) ? "[base_name] fire lance" : "fire lance"
	lance.max_integrity = source_spear.max_integrity
	lance.obj_integrity = CLAMP(source_spear.obj_integrity, 0, lance.max_integrity)
	lance.max_blade_int = source_spear.max_blade_int
	lance.blade_int = CLAMP(source_spear.blade_int, 0, lance.max_blade_int)
	lance.blade_dulling = source_spear.blade_dulling
	lance.item_quality = source_spear.item_quality
	lance.looted = source_spear.looted
	lance.polished = source_spear.polished
	lance.sellprice = source_spear.sellprice
	lance.unmintable = source_spear.unmintable
	lance.update_damaged_state()
	source_spear.forceMove(lance)
	original_spear = source_spear

/datum/component/firelance/proc/on_pre_attack(datum/source, atom/target, mob/living/user, params)
	SIGNAL_HANDLER
	if(!istype(user) || !istype(user.used_intent, /datum/intent/shoot/firelance))
		return NONE
	if(target in user.contents)
		return COMPONENT_NO_ATTACK
	if(target == user && (user.blocks_combat_self_hits() || user.zone_selected != BODY_ZONE_PRECISE_MOUTH))
		return COMPONENT_NO_ATTACK
	if(!ismob(target))
		var/datum/component/storage/storage = target.GetComponent(/datum/component/storage)
		if(istype(storage))
			SEND_SIGNAL(target, COMSIG_PARENT_ATTACKBY, parent, user, params)
		return COMPONENT_NO_ATTACK
	fire_lance_attack(target, user, TRUE, params)
	return COMPONENT_NO_ATTACK

/datum/component/firelance/proc/on_afterattack(datum/source, atom/target, mob/living/user, proximity_flag, click_parameters)
	SIGNAL_HANDLER
	if(proximity_flag)
		return
	if(!istype(user) || !istype(user.used_intent, /datum/intent/shoot/firelance))
		return
	fire_lance_attack(target, user, FALSE, click_parameters)

/datum/component/firelance/proc/fire_lance_attack(atom/target, mob/living/user, proximity_flag, params)
	var/obj/item/rogueweapon/lance = parent
	if(!target || QDELETED(lance) || QDELETED(user) || firing)
		return
	if(!lance.wielded)
		to_chat(user, span_warning("I must wield [lance] in two hands to fire it!"))
		return
	if(lance.obj_broken)
		to_chat(user, span_warning("[lance] is too broken to fire!"))
		return
	if(!lance.can_trigger_gun(user))
		return
	if(user.client?.charge_was_blocked_by_cooldown)
		user.client.charge_was_blocked_by_cooldown = FALSE
		return
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("[lance] is lethally loaded! I don't want to risk harming anyone..."))
		return
	var/released_spread = 0
	if(user.client)
		if(user.client.chargedprog >= 100)
			released_spread = 0
			adjust_experience(user, /datum/skill/combat/firearms, user.STAINT * 4)
		else
			released_spread = 150 - (150 * (user.client.chargedprog / 100))
	firing = TRUE
	lance.spark_act()
	playsound(lance, 'modular_helmsguard/sound/arquebus/fuse.ogg', 100)
	var/turf/fallback_turf = get_turf(target)
	addtimer(CALLBACK(src, PROC_REF(discharge_fire_lance), target, fallback_turf, user, params, released_spread), rand(10, 20))

/datum/component/firelance/proc/discharge_fire_lance(atom/target, turf/fallback_turf, mob/living/user, params, released_spread)
	var/obj/item/rogueweapon/lance = parent
	if(QDELETED(lance) || QDELETED(user))
		firing = FALSE
		return
	if(lance.loc != user || !lance.wielded || user.incapacitated() || lance.obj_broken)
		firing = FALSE
		return
	var/atom/resolved_target = (!QDELETED(target) && get_turf(target)) ? target : fallback_turf
	if(!resolved_target)
		firing = FALSE
		return
	var/sprd = 0
	if(released_spread)
		sprd = round((rand() - 0.5) * 1.4 * rand(0, released_spread))
	lance.add_fingerprint(user)
	var/obj/item/ammo_casing/caseless/bullet/lead/firelance/casing = new(get_turf(user))
	var/fired = casing.fire_casing(resolved_target, user, params, , FALSE, "", sprd, lance)
	qdel(casing)
	if(!fired)
		playsound(lance.loc, 'modular_helmsguard/sound/arquebus/musketcock.ogg', 100, FALSE)
		firing = FALSE
		return
	var/fire_sound = pick(
		'modular_helmsguard/sound/arquebus/arquefire.ogg',
		'modular_helmsguard/sound/arquebus/arquefire2.ogg',
		'modular_helmsguard/sound/arquebus/arquefire3.ogg',
		'modular_helmsguard/sound/arquebus/arquefire4.ogg',
		'modular_helmsguard/sound/arquebus/arquefire5.ogg',
	)
	playsound(user, fire_sound, 50, TRUE)
	user.visible_message(span_danger("[user] shoots [lance]!"), span_danger("I shoot [lance]!"), COMBAT_MESSAGE_RANGE)
	SSblackbox.record_feedback("tally", "gun_fired", 1, lance.type)
	var/datum/weakref/user_ref = WEAKREF(user)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(spawn_firelance_smoke), user_ref, 1), 5)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(spawn_firelance_smoke), user_ref, 2), 10)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(spawn_firelance_smoke), user_ref, 1), 16)
	for(var/mob/M in range(5, user))
		if(!M.stat)
			shake_camera(M, 3, 1)
	var/lance_name = lance.name
	var/obj/item/rogueweapon/reverted_spear = revert_to_spear(user)
	var/accident_chance = 0
	var/firearm_skill = user.get_skill_level(/datum/skill/combat/firearms)
	var/turf/knockback = get_ranged_target_turf(user, turn(user.dir, 180), rand(1, 2))
	if(firearm_skill < 2)
		accident_chance = 50
	else if(firearm_skill < 5)
		accident_chance = 10
	if(HAS_TRAIT(user, TRAIT_FUSILIER))
		accident_chance = 0
	if(prob(accident_chance))
		user.fullscreen_redflash("whiteflash")
		user.apply_damage(rand(5, 15), BURN, pick(BODY_ZONE_PRECISE_R_EYE, BODY_ZONE_PRECISE_L_EYE, BODY_ZONE_PRECISE_NOSE, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND))
		user.visible_message(span_danger("[user] accidentally burnt themselves while firing the [lance_name]."))
		user.emote("painscream")
		if(prob(60))
			if(!QDELETED(reverted_spear))
				user.dropItemToGround(reverted_spear)
			user.Knockdown(rand(15, 30))
			user.Immobilize(30)
	if(prob(accident_chance))
		user.visible_message(span_danger("[user] is knocked back by the recoil!"))
		user.throw_at(knockback, rand(1, 2), 7)
		if(prob(accident_chance))
			if(!QDELETED(reverted_spear))
				user.dropItemToGround(reverted_spear)
			user.Knockdown(rand(15, 30))
			user.Immobilize(30)

/datum/component/firelance/proc/revert_to_spear(mob/living/user)
	var/obj/item/rogueweapon/lance = parent
	var/turf/fallback_turf = get_turf(lance)
	var/hand_index = user ? user.get_held_index_of_item(lance) : null
	var/was_wielded = lance.wielded
	var/obj/item/rogueweapon/spear = original_spear
	original_spear = null
	if(!spear || QDELETED(spear))
		spear = new original_spear_type(fallback_turf)
	else
		spear.moveToNullspace()
	var/datum/component/silverbless/lance_bless = lance.GetComponent(/datum/component/silverbless)
	var/datum/component/silverbless/spear_bless = spear.GetComponent(/datum/component/silverbless)
	if(lance_bless?.is_blessed && spear_bless && !spear_bless.is_blessed)
		spear_bless.apply_bless(lance_bless.is_blessed)
	spear.obj_integrity = CLAMP(lance.obj_integrity, 0, spear.max_integrity)
	spear.blade_int = CLAMP(lance.blade_int, 0, spear.max_blade_int)
	spear.blade_dulling = lance.blade_dulling
	spear.update_damaged_state()
	if(user && hand_index)
		user.temporarilyRemoveItemFromInventory(lance, force = TRUE, idrop = FALSE)
		qdel(lance)
		if(!user.put_in_hand(spear, hand_index, forced = TRUE, ignore_anim = TRUE))
			spear.forceMove(fallback_turf)
		else if(was_wielded && iscarbon(user) && !spear.obj_broken)
			spear.wield(user, show_message = FALSE)
	else
		spear.forceMove(fallback_turf)
		qdel(lance)
	return spear

/obj/item/rogueweapon/spear/firelance
	name = "fire lance"
	desc = "An iron spear with a fire lance barrel tied right below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "spearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear)

/obj/item/rogueweapon/spear/stone/firelance
	name = "stone fire lance"
	desc = "A stone spear with a fire lance barrel tied right below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "stonespearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/stone/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/stone)

/obj/item/rogueweapon/spear/bonespear/firelance
	name = "bone fire lance"
	desc = "A bone spear with a fire lance barrel tied right below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "bonespearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/bonespear/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/bonespear)

/obj/item/rogueweapon/spear/bronze/firelance
	name = "bronze fire lance"
	desc = "A bronze spear with a fire lance barrel tied right below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "bronzespearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/bronze/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/bronze)

/obj/item/rogueweapon/spear/bronze/firelance/update_icon()
	if(obj_broken)
		update_damaged_state()
	else
		cut_overlays()

/obj/item/rogueweapon/spear/bronze/firelance/attackby(obj/item/W, mob/living/user, params)
	if(istype(W, /obj/item/natural/cloth))
		return FALSE
	return ..()

/obj/item/rogueweapon/spear/psyspear/firelance
	name = "psydonic fire lance"
	desc = "An Otavan psydonic spear with a fire lance barrel tied right below the spear head, ready to smite Psydon's foes."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "psyspearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/psyspear/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/psyspear)

/obj/item/rogueweapon/spear/ancient/firelance
	name = "ancient fire lance"
	desc = "A decrepit, ancient spear with a fire lance barrel slapped below the spear head. It looks haphazardly put together."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "ancient_spearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/ancient/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/ancient)

/obj/item/rogueweapon/spear/silver/firelance
	name = "silver fire lance"
	desc = "A silver spear with a fire lance barrel tied below the spear head, extra pure!"
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "silverspearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/silver/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/silver)

/obj/item/rogueweapon/spear/blacksteel/firelance
	name = "blacksteel fire lance"
	desc = "A blacksteel spear with a fire lance barrel tied below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "blacksteelspearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/blacksteel/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/blacksteel)

/obj/item/rogueweapon/spear/partizan/firelance
	name = "partizan fire lance"
	desc = "A heavy steel spear with a fire lance barrel tied below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "partizanfirelance"
	gripped_intents = list(SPEAR_THRUST, PARTIZAN_REND, PARTIZAN_PEEL, /datum/intent/shoot/firelance)
	alt_intents = list(SPEAR_BASH)
	isaltgripsharp = TRUE

/obj/item/rogueweapon/spear/partizan/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/partizan)

/obj/item/rogueweapon/spear/ancient/decrepit/scrap/firelance
	name = "scrap fire lance"
	desc = "An ancient scrap spear with a fire lance barrel tied below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "scrap_ancient_spearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)

/obj/item/rogueweapon/spear/ancient/decrepit/scrap/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/ancient/decrepit/scrap)

/obj/item/rogueweapon/spear/militia/firelance
	name = "farmer's fire lance"
	desc = "A militia spear with a fire lance tube tied onto the side of the pole, just below the prongs."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "peasantwarspearfirelance"
	gripped_intents = list(SPEAR_THRUST, SPEAR_CUT, SPEAR_BASH, /datum/intent/shoot/firelance)
	is_loaded = TRUE

/obj/item/rogueweapon/spear/militia/firelance/ComponentInitialize()
	return

/obj/item/rogueweapon/spear/militia/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/spear/militia)

/obj/item/rogueweapon/mace/goden/firelance
	name = "goedendag fire lance"
	desc = "A spiked goedendag with a fire lance barrel tied below the spear head."
	icon = 'icons/roguetown/weapons/firelances64.dmi'
	icon_state = "goedendagfirelance"
	gripped_intents = list(/datum/intent/mace/strike/goden, /datum/intent/mace/smash/goden, /datum/intent/mace/rangedthrust, /datum/intent/shoot/firelance)
	alt_intents = list(/datum/intent/effect/daze)
	isaltgripsharp = TRUE

/obj/item/rogueweapon/mace/goden/firelance/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/firelance, /obj/item/rogueweapon/mace/goden)
