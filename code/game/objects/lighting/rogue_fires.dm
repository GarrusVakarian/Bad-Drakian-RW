#define VOLUME_PER_STEW_COOK 30 // Water used per ingredient
#define DEEP_FRY_TIME 5 SECONDS // Default deep fry time
#define OIL_CONSUMED 5 // Amount of oil consumed per deep fry (1 fat = 4 fry)

/obj/machinery/light/rogue
	var/list/pending_stew_ingredients
	var/stew_generation = 0

/obj/machinery/light/rogue/firebowl
	name = "brazier"
	desc = "A solid stone brazier. It's as sturdy as the mountains themselves."
	icon = 'icons/roguetown/misc/lighting.dmi'
	icon_state = "stonefire1"
	bulb_colour = "#ffa35c"
	brightness = 12
	density = TRUE
//	pixel_y = 10
	base_state = "stonefire"
	climbable = TRUE
	pass_flags = LETPASSTHROW
	cookonme = TRUE
	dir = SOUTH
	crossfire = TRUE
	fueluse = 0
	no_refuel = TRUE
	max_integrity = 200
	can_damage = TRUE
	flags_1 = NONE
	heat_level = 4
	point_ambience_category = /datum/point_ambience_category/fire
	/// Slightly quieter than the category's full-sized fire
	point_ambience_volume_scale = 0.9

/obj/machinery/light/rogue/firebowl/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSTABLE))
		return 1
	if(mover.throwing)
		return 1
	if(has_table_surface(get_turf(mover)))
		return 1
	return !density

/obj/machinery/light/rogue/firebowl/attack_hand(mob/user)
	. = ..()
	if(.)
		return

	if(!on)

		if(icon_state == "[base_state]over")
			user.visible_message("<span class='notice'>[user] starts to pick up [src]...</span>", \
				"<span class='notice'>I start to pick up [src]...</span>")
			if(do_after(user, 30, target = src))
				icon_state = "[base_state]0"
			return

/obj/machinery/light/rogue/firebowl/attack_right(mob/user)	// warm your hands a little at a more accessible spot than fireplaces
	if(isliving(user))
		var/mob/living/L = user
		if(on)
			L.visible_message(span_info("[user] starts to warm their hands."), span_info("You warm your hands."))
			if(do_after(L, 4 SECONDS, target = src))
				if(L.bodytemperature < BODYTEMP_NORMAL_MIN)
					L.adjust_bodytemperature(10)
		return


/obj/machinery/light/rogue/firebowl/off
	icon_state = "stonefire0"
	base_state = "stonefire"
	status = LIGHT_BURNED
	desc = "The fire is gone!"

/obj/machinery/light/rogue/firebowl/stump
	icon_state = "stumpfire1"
	base_state = "stumpfire"
	desc = "Somewhat crude, but it lights the long winding paths throughout the land."
	max_integrity = 100

/obj/machinery/light/rogue/firebowl/church
	desc = "A wide metal bowl mounted on a stand for a healthy roaring flame."
	icon_state = "churchfire1"
	base_state = "churchfire"
	max_integrity = 100

/obj/machinery/light/rogue/firebowl/church/off
	icon_state = "churchfire0"
	base_state = "churchfire"
	soundloop = null
	status = LIGHT_BURNED
	desc = "The fire is gone!"

/obj/machinery/light/rogue/firebowl/standing
	name = "standing fire"
	desc = "Wrought metal spun into a surprisingly stable stand for a large candle to sit upon."
	icon_state = "standing1"
	base_state = "standing"
	bulb_colour = "#ff9648"
	cookonme = FALSE
	crossfire = FALSE
	density = FALSE
	max_integrity = 100
	heat_level = 3
	/// Torch ambience for the smaller flame
	point_ambience_category = /datum/point_ambience_category/torch


/obj/machinery/light/rogue/firebowl/standing/blue
	icon_state = "standingb1"
	base_state = "standingb"
	bulb_colour = "#7b60f3"
	desc = "Soft and blue like the moon's light."

/obj/machinery/light/rogue/firebowl/standing/green
	icon_state = "standingg1"
	base_state = "standingg"
	bulb_colour = "#8ee2a7"
	desc = "Soft and green like... well, nothing you can really think of right now."

/obj/machinery/light/rogue/firebowl/standing/red
	icon_state = "standingr1"
	base_state = "standingr"
	bulb_colour = "#f02929"
	desc = "An unearthly red, wafting a faint scent of brimstone."


/obj/machinery/light/rogue/firebowl/standing/proc/knock_over() //use this later for jump impacts and shit
	icon_state = "[base_state]over"

/obj/machinery/light/rogue/firebowl/standing/fire_act(added, maxstacks)
	if(icon_state != "[base_state]over")
		..()

/obj/machinery/light/rogue/firebowl/standing/onkick(mob/user)
	if(isliving(user))
		var/mob/living/L = user
		if(icon_state == "[base_state]over")
			playsound(src, 'sound/combat/hits/onwood/woodimpact (1).ogg', 100)
			if(HAS_TRAIT(user, TRAIT_LAMIAN_TAIL))
				user.visible_message("<span class='warning'>[user] slams [src] with [user.p_their()] tail!</span>", \
					"<span class='warning'>I slap [src] with my tail!</span>")
			else
				user.visible_message("<span class='warning'>[user] kicks [src]!</span>", \
					"<span class='warning'>I kick [src]!</span>")
			return
		if(prob(L.STASTR * 8))
			playsound(src, 'sound/combat/hits/onwood/woodimpact (1).ogg', 100)
			if(HAS_TRAIT(user, TRAIT_LAMIAN_TAIL))
				user.visible_message("<span class='warning'>[user] slaps [src] with [user.p_their()] tail, toppling it!</span>", \
					"<span class='warning'>I slam [src], toppling it!</span>")
			else
				user.visible_message("<span class='warning'>[user] kicks over [src]!</span>", \
					"<span class='warning'>I kick over [src]!</span>")
			burn_out()
			knock_over()
		else
			playsound(src, 'sound/combat/hits/onwood/woodimpact (1).ogg', 100)
			if(HAS_TRAIT(user, TRAIT_LAMIAN_TAIL))
				user.visible_message("<span class='warning'>[user] slams [src] with [user.p_their()] tail!</span>", \
					"<span class='warning'>I tailslam [src]!</span>")

/obj/machinery/light/rogue/campfire/fireplace
	name = "fireplace"
	desc = "A warm fire dances between a pile of half-burnt logs upon a bed of glowing embers."
	can_support_spit = FALSE
	icon_state = "wallfire1"
	base_state = "wallfire"
	light_outer_range = 4 //slightly weaker than a torch
	bulb_colour = "#ffa35c"
	fueluse = 0
	no_refuel = TRUE
	crossfire = FALSE
	healing_range = 2
	stamina_status_effect = /datum/status_effect/buff/campfire_stamina/fireplace
	heat_level = 6

/obj/machinery/light/rogue/campfire/fireplace/attack_right(mob/user)
	if(isliving(user) && on)
		user.visible_message(span_warning("[user] snuffs [src]."))
		burn_out()
		return TRUE
	return ..()
/obj/machinery/light/rogue/campfire/fireplace/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	if(!on)
		return
	var/mob/living/carbon/human/H = user

	if(istype(H))
		H.visible_message("<span class='info'>[H] warms [user.p_their()] hand over the fire.</span>")

		if(do_after(H, 15, target = src) && H.bodytemperature < BODYTEMP_HEAT_DAMAGE_LIMIT - 75)
			H.adjust_bodytemperature(75)
	return TRUE //fires that are on always have this interaction with lmb unless its a torch

/obj/machinery/light/rogue/campfire/fireplace/inn
	name = "grand fireplace"
	healing_range = 6

/obj/machinery/light/rogue/campfire/fireplace/crafted
	density = FALSE
	pixel_y = 32
	cookonme = TRUE

/obj/machinery/light/rogue/campfire/fireplace/crafted/blue
	desc = "A curious cool fire dances upon a bed of mysteriously glowing embers."
	icon = 'icons/roguetown/misc/wallfireblue.dmi'
	bulb_colour = "#6e90ff"

/obj/machinery/light/rogue/campfire/fireplace/blue
	desc = "A curious cool fire dances upon a bed of mysteriously glowing embers."
	icon = 'icons/roguetown/misc/wallfireblue.dmi'
	bulb_colour = "#6e90ff"

/// A fireplace two tiles wide. Map it on the left of the two wall tiles; the sprite covers the tile to its east.
/obj/machinery/light/rogue/campfire/fireplace/wide
	name = "great fireplace"
	desc = "A broad stone hearth, wide enough to roast a whole boar. A warm fire dances across its bed of embers."
	icon = 'icons/roguetown/misc/fireplace64.dmi'
	icon_state = "fireplace1"
	base_state = "fireplace"
	light_outer_range = 5
	healing_range = 3

/obj/machinery/light/rogue/candle
	name = "candles"
	desc = "Tiny flames flicker to the slightest breeze and offer enough light to see."
	icon_state = "wallcandle1"
	base_state = "wallcandle"
	crossfire = FALSE
	cookonme = FALSE
	pixel_y = 32
	soundloop = null
	fueluse = 0

/obj/machinery/light/rogue/candle/off
	name = "candles"
	desc = "Cold wax sticks in sad half-melted repose. All they need is a spark."
	icon_state = "wallcandle0"
	base_state = "wallcandle"
	crossfire = FALSE
	cookonme = FALSE
	light_outer_range = 0
	pixel_y = 32
	soundloop = null
	status = LIGHT_BURNED

/obj/machinery/light/rogue/candle/off/r
	pixel_y = 0
	pixel_x = 32
/obj/machinery/light/rogue/candle/off/l
	pixel_y = 0
	pixel_x = -32

/obj/machinery/light/rogue/candle/OnCrafted(dirin)
	pixel_x = 0
	pixel_y = 0
	switch(dirin)
		if(NORTH)
			pixel_y = 32
		if(SOUTH)
			pixel_y = -32
		if(EAST)
			pixel_x = 32
		if(WEST)
			pixel_x = -32
	. = ..()

/obj/machinery/light/rogue/candle/attack_hand(mob/user)
	if(isliving(user) && on)
		user.visible_message(span_warning("[user] snuffs [src]."))
		burn_out()
		return TRUE //fires that are on always have this interaction with lmb unless its a torch
	. = ..()

/obj/machinery/light/rogue/candle/r
	pixel_y = 0
	pixel_x = 32
/obj/machinery/light/rogue/candle/l
	pixel_y = 0
	pixel_x = -32

/obj/machinery/light/rogue/candle/blue
	bulb_colour = "#7b60f3"
	icon_state = "wallcandleb1"
	base_state = "wallcandleb"
	desc = "Tiny bluish flames flicker gently like the stars themselves."

/obj/machinery/light/rogue/candle/blue/r
	pixel_y = 0
	pixel_x = 32
/obj/machinery/light/rogue/candle/blue/l
	pixel_y = 0
	pixel_x = -32

//GREEN!
/obj/machinery/light/rogue/candle/green
	bulb_colour = "#60f382"
	icon_state = "wallcandleg1"
	base_state = "wallcandleg"
	desc = "Tiny greenish flames flicker with unearthly warmth."

/obj/machinery/light/rogue/candle/green/r
	pixel_y = 0
	pixel_x = 32
/obj/machinery/light/rogue/candle/green/l
	pixel_y = 0
	pixel_x = -32

//RED!
/obj/machinery/light/rogue/candle/red
	bulb_colour = "#f02929"
	icon_state = "wallcandler1"
	base_state = "wallcandler"
	desc = "Tiny red flames flicker hatefully in the dark."

/obj/machinery/light/rogue/candle/red/r
	pixel_y = 0
	pixel_x = 32
/obj/machinery/light/rogue/candle/red/l
	pixel_y = 0
	pixel_x = -32


/obj/machinery/light/rogue/candle/weak
	light_power = 0.9
	light_outer_range =  4
/obj/machinery/light/rogue/candle/weak/l
	pixel_x = -32
	pixel_y = 0
/obj/machinery/light/rogue/candle/weak/r
	pixel_x = 32
	pixel_y = 0

/obj/machinery/light/rogue/candle/floorcandle
	name = "candles"
	icon = 'icons/roguetown/items/lighting.dmi'
	icon_state = "floorcandle1"
	base_state = "floorcandle"
	pixel_y = 0
	layer = TABLE_LAYER
	cookonme = FALSE

/obj/machinery/light/rogue/candle/floorcandle/OnCrafted(dirin)
	..() // Base candles offset via pixel x/y, which doesn't handle nicely with floor candles - this resets the offset, so they are placed next the the crafter.
	pixel_x = 0
	pixel_y = 0

/obj/machinery/light/rogue/candle/floorcandle/alt
	icon_state = "floorcandlee1"
	base_state = "floorcandlee"

/obj/machinery/light/rogue/candle/floorcandle/pink
	color = "#f858b5ff"
	bulb_colour = "#ff13d8ff"

/obj/machinery/light/rogue/candle/floorcandle/alt/pink
	color = "#f858b5ff"
	bulb_colour = "#ff13d8ff"

/obj/machinery/light/rogue/torchholder
	name = "sconce"
	desc = "A wall-mounted fixture that allows a torch to illuminate the area while freeing the hands for other tasks."
	icon_state = "torchwall1"
	var/torch_off_state = "torchwall0"
	base_state = "torchwall"
	density = FALSE
	light_outer_range = 5 //same as the held torch, if you put a torch into a sconce, it shouldn't magically become twice as bright, it's inconsistent.
	var/obj/item/flashlight/flare/torch/torchy
	fueluse = FALSE //we use the torch's fuel
	no_refuel = TRUE
	point_ambience_category = /datum/point_ambience_category/torch
	crossfire = FALSE
	plane = GAME_PLANE_UPPER
	cookonme = FALSE

/obj/machinery/light/rogue/torchholder/c
	pixel_y = 32

/obj/machinery/light/rogue/torchholder/r
	dir = WEST

/obj/machinery/light/rogue/torchholder/l
	dir = EAST

/obj/machinery/light/rogue/torchholder/fire_act(added, maxstacks)
	if(torchy)
		if(!on)
			if(torchy.fuel > 0)
				torchy.spark_act()
				playsound(src.loc, 'sound/items/firelight.ogg', 100)
				on = TRUE
				update()
				update_icon()
				if(soundloop)
					soundloop.start()
				addtimer(CALLBACK(src, PROC_REF(trigger_weather)), rand(5,20))
				return TRUE

/obj/machinery/light/rogue/torchholder/Initialize(mapload)
	torchy = new /obj/item/flashlight/flare/torch(src)
	torchy.spark_act()
	torchy.weather_resistant = TRUE
	. = ..()

/obj/machinery/light/rogue/torchholder/Destroy()
	if(torchy)
		QDEL_NULL(torchy)
	return ..()

/obj/machinery/light/rogue/torchholder/OnCrafted(dirin, user)
	dirin = turn(dirin, 180)
	QDEL_NULL(torchy)
	on = FALSE
	set_light(0)
	pixel_x = 0
	pixel_y = 0
	if(dirin == SOUTH)
		pixel_y = 32
	update_icon()

	..(dirin, user)

/obj/machinery/light/rogue/torchholder/process()
	if(on)
		if(torchy)
			if(torchy.fuel <= 0)
				burn_out()
			if(!torchy.on)
				burn_out()
		else
			return PROCESS_KILL

/obj/machinery/light/rogue/torchholder/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	if(torchy)
		if(!istype(user) || !Adjacent(user) || !user.put_in_active_hand(torchy))
			torchy.weather_resistant = FALSE
			torchy.forceMove(loc)
		torchy = null
		on = FALSE
		set_light(0)
		update_icon()
		// Torch removal bypasses update(). Refresh index membership explicitly
		update_point_ambience()
		playsound(src.loc, 'sound/foley/torchfixturetake.ogg', 70)

/obj/machinery/light/rogue/torchholder/update_icon()
	if(torchy)
		if(on)
			icon_state = "[base_state]1"
		else
			icon_state = "[torch_off_state]"
	else
		icon_state = "[base_state]"

/obj/machinery/light/rogue/torchholder/burn_out()
	if(torchy && torchy.on)
		torchy.turn_off()
	..()

/obj/machinery/light/rogue/torchholder/attackby(obj/item/W, mob/living/user, params)
	if(istype(W, /obj/item/flashlight/flare/torch))
		var/obj/item/flashlight/flare/torch/LR = W
		if(torchy)
			if(LR.on && !on)
				if(torchy.fuel <= 0)
					to_chat(user, "<span class='warning'>The mounted torch is burned out.</span>")
					return
				else
					torchy.spark_act()
					user.visible_message("<span class='info'>[user] lights [src].</span>")
					playsound(src.loc, 'sound/items/firelight.ogg', 100)
					on = TRUE
					update()
					update_icon()
					addtimer(CALLBACK(src, PROC_REF(trigger_weather)), rand(5,20))
					return
			if(!LR.on && on)
				if(LR.fuel > 0)
					LR.spark_act()
					user.visible_message("<span class='info'>[user] lights [LR] in [src].</span>")
					user.update_inv_hands()
		else
			if(LR.on)
				if(!user.transferItemToLoc(LR, src))
					return
				torchy = LR
				torchy.weather_resistant = TRUE
				on = TRUE
				update()
				update_icon()
				addtimer(CALLBACK(src, PROC_REF(trigger_weather)), rand(5,20))
			else
				if(!user.transferItemToLoc(LR, src))
					return
				torchy = LR
				torchy.weather_resistant = TRUE
				update_icon()
			playsound(src.loc, 'sound/foley/torchfixtureput.ogg', 70)
		return
	. = ..()

/obj/machinery/light/rogue/chand
	name = "chandelier"
	desc = "A dazzling and resplendant array of candles held aloft by a dozen slender metal arms joined together and suspended from the ceiling."
	icon_state = "chand1"
	base_state = "chand"
	icon = 'icons/roguetown/misc/tallwide.dmi'
	density = FALSE
	brightness = 10
	pixel_x = -10
	pixel_y = -10
	layer = 2.0
	fueluse = 0
	no_refuel = TRUE
	soundloop = null
	crossfire = FALSE
	obj_flags = CAN_BE_HIT | BLOCK_Z_OUT_DOWN | BLOCK_Z_IN_UP

/obj/machinery/light/rogue/chand/attack_hand(mob/user)
	if(isliving(user) && on)
		user.visible_message("<span class='warning'>[user] snuffs [src].</span>")
		burn_out()
		return TRUE //fires that are on always have this interaction with lmb unless its a torch
	. = ..()


/obj/machinery/light/rogue/hearth
	name = "hearth"
	desc = "A hearth of stones carefully arranged to support a pan or a pot above a steady bed of embers."
	icon_state = "hearth1"
	base_state = "hearth"
	density = TRUE
	anchored = TRUE
	climbable = TRUE
	climb_time = 3 SECONDS
	layer = TABLE_LAYER
	climb_offset = 14
	on = FALSE
	cookonme = TRUE
	point_ambience_category = /datum/point_ambience_category/fire
	heat_level = 3
	var/obj/item/attachment = null
	var/datum/weakref/lastuser
	var/datum/looping_sound/boilloop/boilloop

/obj/machinery/light/rogue/hearth/Initialize(mapload)
	boilloop = new(src, FALSE)
	. = ..()

/obj/machinery/light/rogue/hearth/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSTABLE))
		return 1
	if(mover.throwing)
		return 1
	if(has_table_surface(get_turf(mover)))
		return 1
	else
		return !density

/obj/machinery/light/rogue/hearth/examine(mob/user)
	. = ..()
	if(attachment)
		if(istype(attachment, /obj/item/cooking/pan))
			if(length(attachment.contents))
				. += "There's \a [attachment.name] on it with [english_list(attachment.contents)] in it."
			else
				. += "There's \a [attachment.name] on it."
		else if(istype(attachment, /obj/item/reagent_containers/glass/bucket/pot))
			var/isboiling = on && attachment.reagents.total_volume && attachment.reagents.chem_temp >= MIN_STEW_TEMPERATURE
			if(isboiling)
				. += "There's \a [attachment.name] on it, it is boiling." // This is common shorthand for the contents don't nitpick
			else
				. += "There's \a [attachment.name] on it. It is not boiling"
		. += span_notice("Right click to start fanning the flame and make it cook faster.")

/obj/machinery/light/rogue/hearth/attack_right(mob/user)
	var/datum/skill/craft/cooking/cs = user?.get_skill_level(/datum/skill/craft/cooking)
	var/cooktime_divisor = get_cooktime_divisor(cs)
	while(do_after(user, 2 SECONDS / cooktime_divisor, target = src))
		to_chat(user, span_info("I fan the flame on [src].")) // Until line combine is on by default gotta do this to avoid spam
		try_cook(cooktime_divisor)

/obj/machinery/light/rogue/hearth/attackby(obj/item/W, mob/living/user, params)
	lastuser = WEAKREF(user) // For processing food
	var/datum/skill/craft/cooking/cs = user?.get_skill_level(/datum/skill/craft/cooking)
	var/cooktime_divisor = get_cooktime_divisor(cs)

	if(!attachment)
		if(istype(W, /obj/item/cooking/pan) || istype(W, /obj/item/reagent_containers/glass/bucket/pot ) || istype(W, /obj/item/reagent_containers/glass/crucible))
			playsound(get_turf(user), 'sound/foley/dropsound/shovel_drop.ogg', 40, TRUE, -1)
			attachment = W
			user.doUnEquip(W)
			W.forceMove(src)
			update_icon()
			return
	else
		if(istype(attachment, /obj/item/reagent_containers/glass/crucible))
			var/obj/item/reagent_containers/glass/crucible/crucible = attachment
			if(crucible.hot)
				to_chat(user, span_warning("The crucible is too hot to add ingots! Wait for it to cool down."))
				return

			if(istype(W, /obj/item/ingot/iron) || istype(W, /obj/item/ingot/steel))
				if(crucible.get_total_ingots() >= crucible.max_ingots)
					to_chat(user, span_warning("The crucible is full."))
					return

				user.visible_message(span_info("[user] places an ingot into the crucible."))
				if(do_after(user, 10, target = src))
					var/ingot_type = W.type
					if(crucible.add_ingot(ingot_type, user) > 0)
						qdel(W)
				return
		if(istype(W, /obj/item/reagent_containers/glass/bowl))
			to_chat(user, "<span class='notice'>Remove the pot from the hearth first.</span>")
			return
		if(istype(attachment, /obj/item/cooking/pan))
			var/obj/item/cooking/pan/frying_pan = attachment
			if(frying_pan.place_food(W, user))
				if(W.loc == frying_pan)
					playsound(src.loc, 'sound/misc/frying.ogg', 80, FALSE, extrarange = 5)
				return
// Stew + Deep Frying code - refactored!!
		else if(istype(attachment, /obj/item/reagent_containers/glass/bucket/pot))
			var/obj/item/reagent_containers/glass/bucket/pot/pot = attachment
			if(!on && pot.try_cold_recipe(W, user))
				return
			if(istype(W, /obj/item/reagent_containers/food/snacks))
				var/obj/item/reagent_containers/food/snacks/S = W
				if(S.fat_yield)
					if(pot.reagents.has_reagent(/datum/reagent/water))
						to_chat(user, span_warning("You can't render fat in a pot with water!"))
						return
					if(do_after(user, 2 SECONDS / cooktime_divisor, target = src))
						user.visible_message(span_info("[user] melts [S] in the pot.</span>"))
						qdel(S)
						pot.reagents.add_reagent(/datum/reagent/consumable/oil/tallow, S.fat_yield)
						return
				if(pot.reagents.has_reagent(/datum/reagent/consumable/oil/tallow) && S.deep_fried_type)
					if(!pot.reagents.has_reagent(/datum/reagent/consumable/oil/tallow, OIL_CONSUMED))
						to_chat(user, span_notice("Not enough tallow."))
						return
					if(pot.reagents.has_reagent(/datum/reagent/water))
						to_chat(user, span_warning("You can't deep fry in a pot with water!"))
						return
					if(do_after(user, DEEP_FRY_TIME / cooktime_divisor, target = src))
						user.visible_message(span_info("[user] deep fries [S] in the pot.</span>"))
						add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT)
						new S.deep_fried_type(src.loc)
						qdel(S)
						pot.reagents.remove_reagent(/datum/reagent/consumable/oil/tallow, OIL_CONSUMED)
						return
				if(S.boiled_type)
					if(length(pending_stew_ingredients))
						to_chat(user, span_notice("Something is already cooking."))
						return
					var/generation = stew_generation
					if(!pot.reagents.has_reagent(/datum/reagent/water, VOLUME_PER_BOIL))
						to_chat(user, span_notice("Not enough water."))
						return
					if(!on || pot.reagents.chem_temp < MIN_STEW_TEMPERATURE)
						to_chat(user, span_notice("[pot] isn't boiling!"))
						return
					if(do_after(user, DEEP_FRY_TIME / cooktime_divisor, target = src))
						if(QDELETED(src) || QDELETED(S) || S.loc != user || QDELETED(pot) || pot != attachment || pot.loc != src || generation != stew_generation)
							return
						if(!on || length(pending_stew_ingredients) || pot.reagents.chem_temp < MIN_STEW_TEMPERATURE || !pot.reagents.has_reagent(/datum/reagent/water, VOLUME_PER_BOIL))
							return
						user.visible_message(span_info("[user] boils [S] in the pot."))
						add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT)
						new S.boiled_type(loc)
						qdel(S)
						pot.reagents.remove_reagent(/datum/reagent/water, VOLUME_PER_BOIL)
					return
			if(try_cook_stew(pot, W, user, cooktime_divisor))
				return
	. = ..()

//////////////////////////////////

/obj/machinery/light/rogue/hearth/get_stew_pot()
	if(istype(attachment, /obj/item/reagent_containers/glass/bucket/pot))
		return attachment

/obj/machinery/light/rogue/proc/get_stew_pot()
	return null

/obj/machinery/light/rogue/proc/try_cook_stew(obj/item/reagent_containers/glass/bucket/pot/pot, obj/item/ingredient, mob/living/user, cooktime_divisor, oil_cooking = FALSE)
	var/datum/stew_recipe/recipe = SScooking?.get_stew_recipe(ingredient)
	if(!recipe)
		return FALSE
	if(oil_cooking)
		to_chat(user, span_notice("Something is already cooking."))
	else
		cook_stew(pot, recipe, ingredient, user, cooktime_divisor)
	return TRUE

/obj/machinery/light/rogue/proc/can_start_stew(obj/item/reagent_containers/glass/bucket/pot/pot, mob/living/user)
	if(!on)
		to_chat(user, span_notice("The fire needs to be lit."))
		return FALSE
	if(!pot.reagents.has_reagent(/datum/reagent/water, VOLUME_PER_STEW_COOK * (length(pending_stew_ingredients) + 1)))
		to_chat(user, span_notice("Not enough water."))
		return FALSE
	if(pot.reagents.chem_temp < MIN_STEW_TEMPERATURE)
		to_chat(user, span_notice("[pot] isn't boiling!"))
		return FALSE
	return TRUE

/obj/machinery/light/rogue/proc/cook_stew(obj/item/reagent_containers/glass/bucket/pot/pot, datum/stew_recipe/recipe, obj/item/ingredient, mob/living/user, cooktime_divisor)
	if(!can_start_stew(pot, user))
		return
	var/generation = stew_generation
	if(!do_after(user, 2 SECONDS / cooktime_divisor, target = src))
		return
	if(QDELETED(src) || QDELETED(pot) || QDELETED(ingredient) || pot != get_stew_pot() || pot.loc != src || ingredient.loc != user || generation != stew_generation)
		return
	if(!can_start_stew(pot, user) || !user.transferItemToLoc(ingredient, src))
		return

	LAZYADD(pending_stew_ingredients, ingredient)
	user.visible_message(span_info("[user] places [ingredient] into the pot."))
	playsound(src.loc, 'sound/items/Fish_out.ogg', 20, TRUE)
	sleep(recipe.cooktime / cooktime_divisor)
	if(QDELETED(src) || generation != stew_generation)
		return
	if(QDELETED(ingredient) || ingredient.loc != src)
		LAZYREMOVE(pending_stew_ingredients, ingredient)
		return
	if(!on || QDELETED(pot) || pot != get_stew_pot() || pot.loc != src || pot.reagents.chem_temp < MIN_STEW_TEMPERATURE || !pot.reagents.has_reagent(/datum/reagent/water, VOLUME_PER_STEW_COOK))
		release_stew_ingredient(ingredient)
		visible_message(span_notice("The batch stops cooking."))
		return

	var/temperature = pot.reagents.chem_temp
	pot.reagents.remove_reagent(/datum/reagent/water, VOLUME_PER_STEW_COOK, safety = TRUE)
	var/list/stew_data
	if(ispath(recipe.output, /datum/reagent/consumable/soup) && istype(ingredient, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/food = ingredient
		stew_data = food.stew_buff_data(VOLUME_PER_STEW_COOK)
	if(!pot.reagents.add_reagent(recipe.output, VOLUME_PER_STEW_COOK, data = stew_data, reagtemp = temperature))
		pot.reagents.add_reagent(/datum/reagent/water, VOLUME_PER_STEW_COOK, reagtemp = temperature)
		release_stew_ingredient(ingredient)
		return
	LAZYREMOVE(pending_stew_ingredients, ingredient)
	qdel(ingredient)
	if(!QDELETED(user) && user.mind)
		add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT)
	playsound(pot, "bubbles", 30, TRUE)
	update_icon()
	if(!length(pending_stew_ingredients) && !pot.reagents.has_reagent(/datum/reagent/water, VOLUME_PER_STEW_COOK))
		pot.visible_message(span_notice("It smells ready..."))
		// The final recipe can be a brew even when the pot also contains finished stew.
		if(locate(/datum/reagent/consumable/soup) in pot.reagents.reagent_list)
			var/turf/cooking_turf = get_turf(pot)
			cooking_turf?.pollute_turf(/datum/pollutant/food/stew, 150)

/obj/machinery/light/rogue/proc/cancel_stews()
	stew_generation++
	if(!length(pending_stew_ingredients))
		return
	var/list/canceled = pending_stew_ingredients
	pending_stew_ingredients = null
	for(var/obj/item/ingredient as anything in canceled)
		if(!QDELETED(ingredient) && ingredient.loc == src)
			release_stew_ingredient(ingredient)
	visible_message(span_notice("The batches stop cooking."))

/obj/machinery/light/rogue/proc/release_stew_ingredient(obj/item/ingredient)
	LAZYREMOVE(pending_stew_ingredients, ingredient)
	var/atom/destination = drop_location()
	if(destination)
		ingredient.forceMove(destination)
	else
		ingredient.moveToNullspace()

/obj/machinery/light/rogue/hearth/update_icon()
	if(!on)
		cancel_stews()
		if(boilloop?.loop_started)
			boilloop.stop()
	cut_overlays()
	icon_state = "[base_state][on]"
	if(attachment)
		if(istype(attachment, /obj/item/cooking/pan) || istype(attachment, /obj/item/reagent_containers/glass/bucket/pot)  || istype(attachment, /obj/item/reagent_containers/glass/crucible))
			var/obj/item/cookware = attachment
			cookware.pixel_x = 0
			cookware.pixel_y = 0
			add_overlay(new /mutable_appearance(cookware))

/// Takes the pan, pot or crucible off the hearth and puts it in the user's hand. Food stays in the pan.
/obj/machinery/light/rogue/hearth/proc/take_attachment(mob/user)
	if(!attachment)
		return FALSE
	SEND_SIGNAL(attachment, COMSIG_TRY_STORAGE_HIDE_ALL)
	if(!user.put_in_active_hand(attachment))
		attachment.forceMove(user.loc)
	attachment = null
	boilloop.stop()
	update_icon()
	return TRUE

/obj/machinery/light/rogue/hearth/MiddleClick(mob/user, params)
	. = ..()
	if(.)
		return
	if(user.incapacitated() || !user.CanReach(src))
		return
	return take_attachment(user)

/obj/machinery/light/rogue/hearth/attack_hand(mob/user)
	. = ..()
	if(.)
		return

	if(attachment)
		if(istype(attachment, /obj/item/cooking/pan) && length(attachment.contents))
			SEND_SIGNAL(attachment, COMSIG_TRY_STORAGE_SHOW, user)
			return TRUE
		take_attachment(user)
	else
		if(on)
			var/mob/living/carbon/human/H = user
			if(istype(H))
				H.visible_message("<span class='info'>[H] warms [user.p_their()] hand over the fire.</span>")

				if(do_after(H, 15, target = src) && H.bodytemperature < BODYTEMP_HEAT_DAMAGE_LIMIT - 75)
					H.adjust_bodytemperature(75)
			return TRUE //fires that are on always have this interaction with lmb unless its a torch

/obj/machinery/light/rogue/hearth/process()
	if(isopenturf(loc))
		var/turf/open/O = loc
		if(IS_WET_OPEN_TURF(O))
			extinguish()
	if(on)
		try_cook()

/obj/machinery/light/rogue/hearth/proc/try_cook(cooktime_divisor)
	if(initial(fueluse) > 0)
		if(fueluse > 0)
			fueluse = max(fueluse - 10, 0)
		if(fueluse == 0)
			burn_out()
	if(attachment)
		if(istype(attachment, /obj/item/reagent_containers/glass/crucible))
			var/obj/item/reagent_containers/glass/crucible/crucible = attachment
			if(crucible.get_total_ingots() > 0 && on)
				crucible.heat_up(crucible.heat_rate)
			else if(!on)
				crucible.cool_down(crucible.cool_rate)
		if(istype(attachment, /obj/item/cooking/pan))
			var/obj/item/cooking/pan/frying_pan = attachment
			if(length(frying_pan.contents))
				if(isnull(cooktime_divisor))
					var/mob/living/carbon/human/cook = lastuser?.resolve()
					cooktime_divisor = get_cooktime_divisor(cook?.get_skill_level(/datum/skill/craft/cooking))
				frying_pan.cook_contents(20 * cooktime_divisor, 20, src)
			else if(length(frying_pan.rendered_content_appearances))
				frying_pan.update_icon()
	var/boiling = FALSE
	if(on && istype(attachment, /obj/item/reagent_containers/glass/bucket/pot) && attachment.loc == src && attachment.reagents)
		attachment.reagents.expose_temperature(400, 0.033)
		boiling = attachment.reagents.total_volume && attachment.reagents.chem_temp >= MIN_STEW_TEMPERATURE
	if(boiling)
		if(!boilloop.loop_started)
			boilloop.start()
	else if(boilloop.loop_started)
		boilloop.stop()
	update_icon()

/obj/machinery/light/rogue/hearth/onkick(mob/user)
	if(isliving(user) && on)
		user.visible_message(span_info("[user] snuffs [src]."))
		burn_out()

/obj/machinery/light/rogue/hearth/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == attachment && istype(gone, /obj/item/reagent_containers/glass/bucket/pot))
		attachment = null
		cancel_stews()
		if(boilloop?.loop_started)
			boilloop.stop()
		update_icon()

/obj/machinery/light/rogue/hearth/Destroy()
	cancel_stews()
	QDEL_NULL(boilloop)
	. = ..()

/obj/machinery/light/rogue/hearth/wooden_spit
	name = "wooden spit"
	desc = "A wooden spit set over a campfire. It can hold the same cookware as a hearth."
	icon = 'icons/roguetown/misc/campfire_spit.dmi'
	icon_state = "spit_1"
	density = FALSE
	fueluse = 15 MINUTES
	max_integrity = 30

/obj/machinery/light/rogue/hearth/wooden_spit/Initialize(mapload)
	. = ..()
	icon_state = "spit_[rand(1,4)]"

/obj/machinery/light/rogue/hearth/wooden_spit/update_icon()
	cut_overlays()
	if(attachment)
		var/obj/item/cookware = attachment
		cookware.pixel_x = 0
		cookware.pixel_y = 0
		add_overlay(new /mutable_appearance(cookware))

/obj/machinery/light/rogue/hearth/wooden_spit/OnCrafted(dirin, mob/user)
	var/obj/machinery/light/rogue/campfire/fire = locate(/obj/machinery/light/rogue/campfire) in loc
	var/greater_fire = fire?.spit_builds_dense
	var/remaining_fuel = fire?.fueluse
	. = ..()
	if(greater_fire)
		density = TRUE
		max_integrity = 60
	if(!isnull(remaining_fuel))
		fueluse = remaining_fuel
	update_icon()

/obj/machinery/light/rogue/hearth/mobilestove // thanks to Reen and Ppooch for their help on this. If any of this is slopcode, its my slopcode, not theirs. They only made improvements.
	name = "mobile stove"
	desc = "A portable bronze stovetop. The underside is covered in an esoteric pattern of small tubes. Whatever heats the hob is hidden inside the body of the device"
	icon_state = "hobostove1"
	base_state = "hobostove"
	brightness = 4
	bulb_colour ="#4ac77e"
	density = FALSE
	anchored = TRUE
	climbable = FALSE
	climb_offset = FALSE
	layer = TABLE_LAYER
	on = FALSE
	no_refuel = TRUE
	status = LIGHT_BURNED
	crossfire = FALSE
	point_ambience_category = null // Silent, unlike the hearth it inherits from

/obj/machinery/light/rogue/hearth/mobilestove/MiddleClick(mob/user, params)
	. = ..()
	if(.)
		return

	if(!attachment)
		if(!on)
			user.visible_message(span_notice("[user] begins packing up \the [src]."))
			if(!do_after(user, 2 SECONDS, TRUE, src))
				return
			var/obj/item/mobilestove/new_mobilestove = new /obj/item/mobilestove(get_turf(src))
			new_mobilestove.color = src.color
			qdel(src)
			return

		var/mob/living/carbon/human/H = user
		if(!istype(user))
			return
		H.visible_message(span_notice("[user] begins packing up \the [src]. It's still hot!"))
		if(!do_after(H, 40, target = src))
			return
		var/obj/item/bodypart/affecting = H.get_bodypart("[(user.active_hand_index % 2 == 0) ? "r" : "l" ]_arm")
		to_chat(H, span_warning("HOT! I burned myself!"))
		if(affecting && affecting.receive_damage( 0, 5 ))        // 5 burn damage
			H.update_damage_overlays()
		var/obj/item/mobilestove/new_mobilestove = new /obj/item/mobilestove(get_turf(src))
		new_mobilestove.color = src.color
		burn_out()
		qdel(src)
		return

/obj/item/mobilestove
	name = "packed stove"
	desc = "A portable bronze stovetop. The underside is covered in an esoteric pattern of small tubes. Whatever heats the hob is hidden inside the body of the device"
	icon = 'icons/roguetown/misc/lighting.dmi'
	icon_state = "hobostovep"
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	grid_width = 32
	grid_height = 64

/obj/item/mobilestove/attack_self(mob/user, params)
	..()
	var/turf/T = get_turf(loc)
	if(!isfloorturf(T))
		to_chat(user, span_warning("I need ground to plant this on!"))
		return
	for(var/obj/A in T)
		if(istype(A, /obj/structure))
			to_chat(user, span_warning("I need some free space to deploy a [src] here!"))
			return
		if(A.density && !(A.flags_1 & ON_BORDER_1))
			to_chat(user, span_warning("There is already something here!</span>"))
			return
	user.visible_message(span_notice("[user] begins placing \the [src] down on the ground."))
	if(do_after(user, 2 SECONDS, TRUE, src))
		var/obj/machinery/light/rogue/hearth/mobilestove/new_mobilestove = new /obj/machinery/light/rogue/hearth/mobilestove(get_turf(src))
		new_mobilestove.color = src.color
		qdel(src)

/obj/machinery/light/rogue/campfire
	name = "campfire"
	desc = "Oily smoke curls from a weak sputtering flame."
	icon_state = "badfire1"
	base_state = "badfire"
	density = FALSE
	layer = 2.8
	brightness = 5
	on = FALSE
	fueluse = 15 MINUTES
	bulb_colour = "#da5e21"
	cookonme = TRUE
	max_integrity = 30
	point_ambience_category = /datum/point_ambience_category/fire
	/// Slightly quieter than the category's full-sized fire
	point_ambience_volume_scale = 0.9
	heat_level = 5
	/// Whether a wooden spit can be constructed over this fire.
	var/can_support_spit = TRUE
	/// Whether a wooden spit constructed over this fire receives the greater-fire durability and density.
	var/spit_builds_dense = FALSE
	var/healing_range = 1
	var/static/list/acceptable_beds = list(/obj/structure/bed, /obj/structure/flora/roguetree/stump, /obj/item/bedsheet)
	var/datum/status_effect/buff/stamina_status_effect = /datum/status_effect/buff/campfire_stamina
	var/obj/item/reagent_containers/glass/bucket/pot/pot
	var/obj/item/cooking/pan/pan
	/// Unmodified appearance backing the current pan overlay.
	var/tmp/rendered_pan_appearance
	var/pan_cooktime_divisor = 1
	var/datum/looping_sound/boilloop/boilloop
	var/pot_cooking = FALSE
	var/cooking_generation = 0

/obj/machinery/light/rogue/campfire/get_stew_pot()
	return pot

/obj/machinery/light/rogue/campfire/Destroy()
	cancel_stews()
	QDEL_NULL(boilloop)
	if(pan)
		pan.forceMove(get_turf(src))
	if(pot)
		var/obj/item/removed_pot = pot
		pot = null
		removed_pot.forceMove(get_turf(src))
	return ..()

/obj/machinery/light/rogue/campfire/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == pan)
		pan = null
		update_icon()
	if(gone == pot)
		pot = null
		cooking_generation++
		cancel_stews()
		if(boilloop?.loop_started)
			boilloop.stop()
		update_icon()

/obj/machinery/light/rogue/campfire/examine(mob/user)
	. = ..()
	if(pot)
		. += span_notice("[pot] is on the fire. Left-click with an empty hand to remove it.")
	if(pan)
		if(length(pan.contents))
			. += span_notice("[pan] is on the fire with [english_list(pan.contents)] in it. Left-click with an empty hand to take food out, or middle-click to remove [pan].")
		else
			. += span_notice("[pan] is on the fire. Left-click or middle-click to remove it.")

/obj/machinery/light/rogue/campfire/update_icon()
	. = ..()
	if(!on)
		if(boilloop?.loop_started)
			boilloop.stop()
		cooking_generation++
		cancel_stews()
	update_cookware_overlays()

/obj/machinery/light/rogue/campfire/proc/update_cookware_overlays()
	cut_overlays()
	rendered_pan_appearance = pan?.appearance
	if(pot)
		var/mutable_appearance/pot_overlay = new(pot)
		pot_overlay.transform *= 0.85
		pot_overlay.pixel_x = 0
		pot_overlay.pixel_y = 0
		pot_overlay.layer = layer + 0.1
		pot_overlay.appearance_flags |= RESET_COLOR
		add_overlay(pot_overlay)
	if(pan)
		var/mutable_appearance/pan_overlay = new(pan)
		pan_overlay.transform *= 0.85
		pan_overlay.pixel_x = 0
		pan_overlay.pixel_y = 0
		pan_overlay.layer = layer + 0.1
		pan_overlay.appearance_flags |= RESET_COLOR
		add_overlay(pan_overlay)

/obj/machinery/light/rogue/campfire/attack_right(mob/user)
	if(!on || (!pot && !pan))
		return ..()
	var/obj/item/fanned_cookware = pot ? pot : pan
	var/cooktime_divisor = get_cooktime_divisor(user.get_skill_level(/datum/skill/craft/cooking))
	while(do_after(user, 2 SECONDS / cooktime_divisor, target = src))
		if(!on || (pot ? pot : pan) != fanned_cookware)
			return
		to_chat(user, span_info("I fan the flame on [src]."))
		heat_pot()
		heat_pan(cooktime_divisor)

/obj/machinery/light/rogue/campfire/proc/heat_pan(cooktime_divisor = pan_cooktime_divisor)
	if(!on || QDELETED(pan) || pan.loc != src)
		return
	pan.cook_contents(20 * cooktime_divisor, 20, src)
	if(pan?.appearance != rendered_pan_appearance)
		update_icon()

/obj/machinery/light/rogue/campfire/proc/heat_pot()
	if(QDELETED(pot) || pot.loc != src || !pot.reagents || !on)
		if(boilloop?.loop_started)
			boilloop.stop()
		return
	pot.reagents.expose_temperature(400, 0.033)
	if(pot.reagents.total_volume && pot.reagents.chem_temp >= MIN_STEW_TEMPERATURE)
		if(!boilloop)
			boilloop = new(src, FALSE)
		if(!boilloop.loop_started)
			boilloop.start()
	else if(boilloop?.loop_started)
		boilloop.stop()

/obj/machinery/light/rogue/campfire/attackby(obj/item/W, mob/living/user, params)
	if(istype(W, /obj/item/cooking/pan) && !pot && !pan)
		if(W.loc != user || !user.transferItemToLoc(W, src))
			return
		pan = W
		pan_cooktime_divisor = get_cooktime_divisor(user.get_skill_level(/datum/skill/craft/cooking))
		playsound(src, 'sound/foley/dropsound/shovel_drop.ogg', 40, TRUE, -1)
		update_icon()
		return TRUE
	if(pan && pan.place_food(W, user))
		if(W.loc == pan)
			pan_cooktime_divisor = get_cooktime_divisor(user.get_skill_level(/datum/skill/craft/cooking))
			if(istype(W, /obj/item/reagent_containers/food/snacks/egg) && W.icon_state != "rawegg")
				playsound(src, 'modular/Neu_Food/sound/eggbreak.ogg', 100, TRUE, -1)
				W.icon_state = "rawegg"
				pan.update_icon()
			if(on)
				playsound(src.loc, 'sound/misc/frying.ogg', 80, FALSE, extrarange = 5)
		return TRUE
	if(istype(W, /obj/item/reagent_containers/glass/bucket/pot) && !pot && !pan)
		if(W.loc != user || !user.transferItemToLoc(W, src))
			return
		pot = W
		cooking_generation++
		playsound(src, 'sound/foley/dropsound/shovel_drop.ogg', 40, TRUE, -1)
		update_icon()
		return TRUE
	if(pot && istype(W, /obj/item/reagent_containers/glass/bowl))
		to_chat(user, span_notice("Remove the pot first."))
		return TRUE
	if(pot && cook_in_pot(W, user))
		return TRUE
	return ..()

/obj/machinery/light/rogue/campfire/proc/cook_in_pot(obj/item/food, mob/living/user)
	var/obj/item/reagent_containers/glass/bucket/pot/cooking_pot = pot
	if(!on && !pot_cooking && cooking_pot.try_cold_recipe(food, user))
		return TRUE
	var/generation = cooking_generation
	var/divisor = get_cooktime_divisor(user.get_skill_level(/datum/skill/craft/cooking))
	var/reagent_needed
	var/amount_needed
	var/reagent_output
	var/item_output
	var/obj/item/reagent_containers/food/snacks/snack = istype(food, /obj/item/reagent_containers/food/snacks) ? food : null
	if(snack?.fat_yield)
		if(cooking_pot.reagents.has_reagent(/datum/reagent/water))
			to_chat(user, span_warning("You can't render fat in a pot with water!"))
			return TRUE
		reagent_output = /datum/reagent/consumable/oil/tallow
	else if(snack?.deep_fried_type && cooking_pot.reagents.has_reagent(/datum/reagent/consumable/oil/tallow))
		if(cooking_pot.reagents.has_reagent(/datum/reagent/water))
			to_chat(user, span_warning("You can't deep fry in a pot with water!"))
			return TRUE
		reagent_needed = /datum/reagent/consumable/oil/tallow
		amount_needed = OIL_CONSUMED
		item_output = snack.deep_fried_type
	else if(snack?.boiled_type)
		reagent_needed = /datum/reagent/water
		amount_needed = VOLUME_PER_BOIL
		item_output = snack.boiled_type
	else
		return try_cook_stew(cooking_pot, food, user, divisor, oil_cooking = pot_cooking)
	if(!on)
		to_chat(user, span_warning("The fire is not lit."))
		return TRUE
	if(pot_cooking || length(pending_stew_ingredients))
		to_chat(user, span_notice("Something is already cooking."))
		return TRUE
	pot_cooking = TRUE
	finish_pot_cooking(food, user, cooking_pot, generation, divisor, reagent_needed, amount_needed, reagent_output, item_output, snack?.fat_yield)
	pot_cooking = FALSE
	return TRUE

/obj/machinery/light/rogue/campfire/proc/finish_pot_cooking(obj/item/food, mob/living/user, obj/item/reagent_containers/glass/bucket/pot/cooking_pot, generation, divisor, reagent_needed, amount_needed, reagent_output, item_output, fat_yield)
	if(reagent_needed && !cooking_pot.reagents.has_reagent(reagent_needed, amount_needed))
		var/datum/reagent/needed_reagent_type = reagent_needed
		to_chat(user, span_warning("The pot needs more [initial(needed_reagent_type.name)]."))
		return TRUE
	if(reagent_needed == /datum/reagent/water && cooking_pot.reagents.chem_temp < MIN_STEW_TEMPERATURE)
		to_chat(user, span_notice("[cooking_pot] isn't boiling!"))
		return TRUE
	var/action_time = item_output ? DEEP_FRY_TIME : 2 SECONDS
	if(!do_after(user, action_time / divisor, target = src))
		return TRUE
	if(QDELETED(src) || QDELETED(food) || QDELETED(cooking_pot) || !on || pot != cooking_pot || cooking_pot.loc != src || generation != cooking_generation)
		return TRUE
	if(reagent_needed == /datum/reagent/water && cooking_pot.reagents.chem_temp < MIN_STEW_TEMPERATURE)
		to_chat(user, span_notice("[cooking_pot] isn't boiling!"))
		return TRUE
	if(food.loc != user || !user.transferItemToLoc(food, cooking_pot))
		return TRUE
	if(QDELETED(food) || food.loc != cooking_pot)
		return TRUE
	if(QDELETED(src) || QDELETED(cooking_pot) || !on || pot != cooking_pot || cooking_pot.loc != src || generation != cooking_generation || (reagent_needed && !cooking_pot.reagents.has_reagent(reagent_needed, amount_needed)))
		food.forceMove(get_turf(food))
		return TRUE
	if(reagent_needed)
		cooking_pot.reagents.remove_reagent(reagent_needed, amount_needed)
	if(item_output)
		new item_output(get_turf(src))
	else
		cooking_pot.reagents.add_reagent(reagent_output, reagent_needed ? amount_needed : fat_yield)
	if(!QDELETED(user))
		user.visible_message(span_info("[user] finishes cooking [food] in [cooking_pot]."))
		if(reagent_needed && user.mind)
			add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT)
	qdel(food)
	update_icon()
	playsound(src, "bubbles", 30, TRUE)
	return TRUE

/obj/machinery/light/rogue/campfire/process()
	..()
	if(isopenturf(loc))
		var/turf/open/O = loc
		if(IS_WET_OPEN_TURF(O))
			extinguish()

	if(on)
		heat_pot()
		heat_pan()
		var/list/hearers_in_range = get_hearers_in_LOS(healing_range, src, RECURSIVE_CONTENTS_CLIENT_MOBS)
		for(var/mob/living/carbon/human/human in hearers_in_range)
			var/distance = get_dist(src, human)
			if(distance > healing_range || human.construct)
				continue
			if(!human.has_status_effect(stamina_status_effect))
				to_chat(human, span_info("The warmth of the fire comforts me, affording me a short rest. I would need to lie down on a bed to get a better rest."))
			human.apply_status_effect(stamina_status_effect)
			human.add_stress(/datum/stressevent/campfire)
			if(human.resting && !human.cmode)
				var/valid_bed = FALSE
				var/turf/T = get_turf(human)
				for(var/obj/O in T.contents)
					for(var/path in acceptable_beds)
						if(ispath(O.type, path))
							valid_bed = TRUE
							break
					if(valid_bed)
						break
				if(valid_bed)
					if(!human.has_status_effect(/datum/status_effect/buff/campfire))
						to_chat(human, span_info("Settling in by the flames lifts the burdens of the week."))
					human.apply_status_effect(/datum/status_effect/buff/campfire)

/obj/machinery/light/rogue/campfire/onkick(mob/user)
	if(isliving(user) && on)
		var/mob/living/L = user
		L.visible_message("<span class='info'>[L] snuffs [src].</span>")
		burn_out()

/// Takes the pan off the campfire and puts it in the user's hand. Food stays in the pan.
/obj/machinery/light/rogue/campfire/proc/take_pan(mob/user)
	if(!pan)
		return FALSE
	var/obj/item/cooking/pan/removed_pan = pan
	SEND_SIGNAL(removed_pan, COMSIG_TRY_STORAGE_HIDE_ALL)
	if(!user.put_in_active_hand(removed_pan))
		removed_pan.forceMove(get_turf(user))
	return TRUE

/// Takes the pot off the campfire and puts it in the user's hand.
/obj/machinery/light/rogue/campfire/proc/take_pot(mob/user)
	if(!pot)
		return FALSE
	var/obj/item/removed_pot = pot
	if(!user.put_in_active_hand(removed_pot))
		removed_pot.forceMove(get_turf(user))
	return TRUE

/obj/machinery/light/rogue/campfire/MiddleClick(mob/user, params)
	. = ..()
	if(.)
		return
	if(user.incapacitated() || !user.CanReach(src))
		return
	if(pan)
		return take_pan(user)
	if(pot)
		return take_pot(user)

/obj/machinery/light/rogue/campfire/attack_hand(mob/user)
	if(pan)
		if(!user.CanReach(src))
			return TRUE
		if(length(pan.contents))
			SEND_SIGNAL(pan, COMSIG_TRY_STORAGE_SHOW, user)
			return TRUE
		return take_pan(user)
	if(pot)
		if(!user.CanReach(src))
			return TRUE
		return take_pot(user)

	. = ..()
	if(.)
		return

	if(on)
		var/mob/living/carbon/human/H = user
		if(ishuman(H))
			H.visible_message("<span class='info'>[H] warms [user.p_their()] hand near the fire.</span>")
			if(H.bodytemperature < BODYTEMP_HEAT_DAMAGE_LIMIT - 75)
				H.adjust_bodytemperature(75)
			var/first_go = TRUE
			while(do_after(H, 105, target = src) && on)
				// Astrata followers get enhanced fire healing
				var/buff_strength = 1
				if(H.patron?.type == /datum/patron/divine/astrata || H.patron?.type == /datum/patron/inhumen/matthios) //Fire and the fire-stealer
					buff_strength = 2
				H.apply_status_effect(/datum/status_effect/buff/healing/campfire, buff_strength)
				H.add_stress(/datum/stressevent/campfire)
				if(first_go)
					to_chat(H, span_good("The warmth of the fire comforts me, affording me a short rest."))
					first_go = FALSE
		return TRUE //fires that are on always have this interaction with lmb unless its a torch

/obj/machinery/light/rogue/campfire/densefire
	can_support_spit = TRUE
	spit_builds_dense = TRUE
	icon_state = "densefire1"
	base_state = "densefire"
	desc = "A ring of stones offers the fire enough protection from the wind to keep the dark at bay and the body warm."
	density = TRUE
	layer = 2.8
	brightness = 5
	climbable = TRUE
	on = FALSE
	fueluse = 30 MINUTES
	pass_flags = LETPASSTHROW
	bulb_colour = "#eea96a"
	max_integrity = 60
	heat_level = 5

/obj/machinery/light/rogue/campfire/densefire/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSTABLE))
		return 1
	if(mover.throwing)
		return 1
	if(has_table_surface(get_turf(mover)))
		return 1
	if(locate(/obj/machinery/light/rogue/firebowl) in get_turf(mover))
		return 1
	return !density


/obj/machinery/light/rogue/campfire/pyre
	name = "pyre"
	can_support_spit = FALSE
	icon = 'icons/roguetown/misc/tallstructure.dmi'
	icon_state = "pyre1"
	base_state = "pyre"
	brightness = 10
	fueluse = 30 MINUTES
	layer = BELOW_MOB_LAYER
	buckleverb = "crucifie"
	can_buckle = 1
	buckle_lying = 0
	dir = NORTH
	buckle_requires_restraints = 1
	buckle_prevents_pull = 1
	buckle_blocks_spells = TRUE
	heat_level = 5


/obj/machinery/light/rogue/campfire/pyre/post_buckle_mob(mob/living/M)
	..()
	M.set_mob_offsets("bed_buckle", _x = 0, _y = 10)
	M.setDir(SOUTH)

/obj/machinery/light/rogue/campfire/pyre/post_unbuckle_mob(mob/living/M)
	..()
	M.reset_offsets("bed_buckle")

/obj/machinery/light/rogue/campfire/longlived
	can_support_spit = FALSE
	fueluse = 180 MINUTES

#undef VOLUME_PER_STEW_COOK

//Prestidigitation wisps are fun to decorate with!

/obj/effect/wisp
	name = "will-o'-the-wisp"
	desc = "A small, fiery ball of light made up of mystical energy."
	light_outer_range =  4
	light_color = "#3FBAFD"
	icon = 'icons/roguetown/items/lighting.dmi'
	icon_state = "wisp"

/obj/effect/wisp/infernal
	name = "Infernal Wisp"
	desc = "An ominous manifestation of latent ambient magick"
	light_color = "#ff0008"
	color = "#ff0008"

/obj/effect/wisp/geothermal
	name = "Odd Wisp"
	desc = "A peculiar natural phenomena, seemingly related to the roiling lava below"
	light_color = "#ff5630"
	color = "#ff5630"

/obj/effect/wisp/green
	light_color = "#ffff00"
	color = "#33ff00"

/obj/effect/wisp/bluegreen
	light_color = "#33ff00"
	color = "#59ff93"

/obj/effect/wisp/purple
	light_color = "#ae00ff"
	color = "#ff767d"
