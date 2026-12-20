/obj/item/reagent_containers/glass/bucket/pot
	force = 10
	name = "pot"
	desc = "A pot made out of iron. It can hold a lot of liquid."
	icon = 'modular/Neu_Food/icons/cookware/pot.dmi'
	//lefthand_file = 'modular/Neu_Food/icons/food_lefthand.dmi'
	//righthand_file = 'modular/Neu_Food/icons/food_righthand.dmi'
	experimental_inhand = TRUE
	icon_state = "pote"
	sharpness = IS_BLUNT
	slot_flags = null
	item_state = "pot"
	drop_sound = 'sound/foley/dropsound/shovel_drop.ogg'
	w_class = WEIGHT_CLASS_BULKY
	reagent_flags = OPENCONTAINER
	throwforce = 10
	dropshrink = 1 // Override for bucket
	volume = 240

/obj/item/reagent_containers/glass/bucket/get_mechanics_examine(mob/user)
	. = ..()
	. += span_notice("Freshwater can be collected by leaving out buckets, pots, washbins, and any other uncovered containers on an uncovered tile while it's raining.")

/obj/item/reagent_containers/glass/bucket/pot/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Pots can be placed atop a hearth or campfire by left-clicking it. A lit fire heats the contents. Left-click a campfire with an empty hand to remove its pot.")
	. += span_info("Right-click a hearth or ordinary campfire to fan its flames and heat the pot faster. Right-clicking a fireplace extinguishes it instead.")
	. += span_info("Away from heat, crush one fruit into [POT_JUICE_VOLUME] drams of clean water. For lemonade, use one sugar per [POT_JUICE_VOLUME] drams each of lemon juice and water. Add strawberries before the sugar for strawberry lemonade.")
	. += span_info("Once boiling, left-clicking the hearthbound pot with an ingredient will drop it inside. The larger a pot is, the more ingredients can be dropped in at any given time.")
	. += span_info("After the first ingredient is placed in, the pot will begin turning it - and any other subsequent ingredients - into a brew, over the course of a minute.")
	. += span_info("Specific ingredients can create specific brews; dried rosa petals for a refreshing tea, coffee beans for a revitalizing drink, and more..")

/obj/item/reagent_containers/glass/bucket/pot/on_reagent_change(changetype)
	. = ..()
	var/obj/machinery/light/rogue/campfire/fire = loc
	if(istype(fire) && fire.pot == src)
		fire.update_cookware_overlays()

/obj/item/reagent_containers/glass/bucket/pot/update_icon()
	cut_overlays()
	if(reagents.total_volume > 0)
		if(reagents.total_volume <= 50)
			var/mutable_appearance/filling = mutable_appearance(icon, "pote_half")
			filling.color = mix_color_from_reagents(reagents.reagent_list)
			filling.alpha = mix_alpha_from_reagents(reagents.reagent_list)
			add_overlay(filling)

		if(reagents.total_volume > 50)
			var/mutable_appearance/filling = mutable_appearance(icon, "pote_full")
			filling.color = mix_color_from_reagents(reagents.reagent_list)
			filling.alpha = mix_alpha_from_reagents(reagents.reagent_list)
			add_overlay(filling)


/obj/item/reagent_containers/glass/bucket/pot/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/reagent_containers/glass/bowl))
		to_chat(user, "<span class='notice'>Filling the bowl...</span>")
		playsound(user, pick('sound/foley/waterwash (1).ogg','sound/foley/waterwash (2).ogg'), 70, FALSE)
		if(do_after(user,2 SECONDS, target = src))
			reagents.trans_to(attacking_item, reagents.total_volume)
		return TRUE
	if(try_cold_recipe(attacking_item, user))
		return TRUE
	return ..()

/// A mounted pot must stay on the same unlit fire, without water reserved for a stew.
/obj/item/reagent_containers/glass/bucket/pot/proc/can_mix_cold()
	if(reagents.chem_temp >= MIN_STEW_TEMPERATURE)
		return FALSE
	var/obj/machinery/light/rogue/fire = loc
	if(istype(fire))
		return !fire.on && fire.get_stew_pot() == src && !length(fire.pending_stew_ingredients)
	return TRUE

/// Each fruit replaces one serving of water. Sugar combines a serving of lemon juice with a serving of water.
/obj/item/reagent_containers/glass/bucket/pot/proc/try_cold_recipe(obj/item/reagent_containers/food/snacks/ingredient, mob/living/user)
	if(!istype(ingredient) || !can_mix_cold())
		return FALSE
	var/sweetening = istype(ingredient, /obj/item/reagent_containers/food/snacks/sugar)
	if(sweetening)
		if(!reagents.has_reagent(/datum/reagent/consumable/juice/lemon))
			return FALSE
		if(!reagents.has_reagent(/datum/reagent/consumable/juice/lemon, POT_JUICE_VOLUME))
			to_chat(user, span_warning("I need [POT_JUICE_VOLUME] drams of lemon juice for each sugar."))
			return TRUE
	else if(!istype(ingredient, /obj/item/reagent_containers/food/snacks/grown) || !length(ingredient.juice_results))
		return FALSE
	if(ingredient.bitecount)
		to_chat(user, span_warning("I need a whole [ingredient] for this."))
		return TRUE
	if(!reagents.has_reagent(/datum/reagent/water, POT_JUICE_VOLUME))
		to_chat(user, span_warning("I need [POT_JUICE_VOLUME] drams of clean water in [src]."))
		return TRUE

	var/atom/start_loc = loc
	update_cooktime(user)
	if(!do_after(user, short_cooktime, target = istype(loc, /obj/machinery/light/rogue) ? loc : src))
		return TRUE
	if(QDELETED(src) || QDELETED(ingredient) || ingredient.bitecount || ingredient.loc != user || loc != start_loc || !can_mix_cold())
		return TRUE
	if(!reagents.has_reagent(/datum/reagent/water, POT_JUICE_VOLUME) || (sweetening && !reagents.has_reagent(/datum/reagent/consumable/juice/lemon, POT_JUICE_VOLUME)))
		return TRUE
	if(reagents.total_volume + ingredient.added_reagent_volume() > reagents.maximum_volume)
		to_chat(user, span_warning("There isn't enough room in [src] for everything in [ingredient]."))
		return TRUE

	reagents.remove_reagent(/datum/reagent/water, POT_JUICE_VOLUME, safety = TRUE)
	if(sweetening)
		user.visible_message(span_notice("[user] stirs [ingredient] into [src]."), span_notice("I stir [ingredient] into [src], making lemonade."))
		reagents.remove_reagent(/datum/reagent/consumable/juice/lemon, POT_JUICE_VOLUME, safety = TRUE)
		reagents.add_reagent(/datum/reagent/consumable/virgin_drink/lemonade, POT_JUICE_VOLUME * 2)
	else
		user.visible_message(span_notice("[user] crushes [ingredient] into [src]."), span_notice("I crush [ingredient] into [src]."))
		ingredient.on_juice()
		var/total_yield = 0
		for(var/juice_type in ingredient.juice_results)
			total_yield += ingredient.juice_results[juice_type]
		for(var/juice_type in ingredient.juice_results)
			reagents.add_reagent(juice_type, POT_JUICE_VOLUME * ingredient.juice_results[juice_type] / total_yield)
	ingredient.remove_natural_reagents()
	if(ingredient.reagents?.total_volume)
		ingredient.reagents.trans_to(src, ingredient.reagents.total_volume, transfered_by = user)
	playsound(src, 'modular/Neu_Food/sound/splishy.ogg', 60, TRUE, -1)
	qdel(ingredient)
	add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT * 0.5)
	update_icon()
	return TRUE

/obj/item/reagent_containers/glass/bucket/pot/decrepit
	name = "decrepit pot"
	desc = "A kettle of wrought bronze. One could only imagine what the stews of millenia prior must've tasted like; do you suppose they knew of seasonings-and-spices, too?"
	icon_state = "apote"
	volume = 120
	color = "#bb9696"

/obj/item/reagent_containers/glass/bucket/pot/stone
	name = "stone pot"
	desc = "A pot made out of stone. It can hold less than a metal pot."
	icon_state = "pote_stone"
	volume = 120

/obj/item/reagent_containers/glass/bucket/pot/kettle
	name = "kettle"
	desc = "A kettle made out of iron. It is portable."
	icon_state = "kettle"
	w_class = WEIGHT_CLASS_NORMAL
	grid_width = 32
	grid_height = 64
	volume = 120

/obj/item/reagent_containers/glass/bucket/pot/copper
	name = "copper pot"
	desc = "A pot made out of copper. It can hold a lot of liquid."
	icon_state = "pote_copper"

/obj/item/reagent_containers/glass/bucket/pot/bronze
	name = "bronze pot"
	desc = "A cauldron of bronze, aching to churn water and chopmealings into a champion's broth. It can hold a lot of liquid."
	icon_state = "bronzepot"

/obj/item/reagent_containers/glass/bucket/pot/teapot
	name = "teapot"
	desc = "A teapot made out of ceramic. Used to serve tea, it can hold a lot of liquid. It can still spill, however."
	dropshrink = 0.7
	icon_state = "teapot"
	obj_flags = CAN_BE_HIT|UNIQUE_RENAME
	volume = 120
	sellprice = 20

/obj/item/reagent_containers/glass/bucket/pot/teapot/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -7,"sy" = -4,"nx" = 7,"ny" = -4,"wx" = -4,"wy" = -4,"ex" = 2,"ey" = -4,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/reagent_containers/glass/bucket/pot/carved
	name = "carved teapot"
	desc = "You shouldn't be seeing this."
	icon_state = "teapot"
	fill_icon_thresholds = null
	dropshrink = 1.0
	volume = 120
	sellprice = 0

/obj/item/reagent_containers/glass/bucket/pot/carved/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -7,"sy" = -4,"nx" = 7,"ny" = -4,"wx" = -4,"wy" = -4,"ex" = 2,"ey" = -4,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotjade
	name = "jade teapot"
	desc = "A dainty teapot carved out of jade."
	icon_state = "teapot_jade"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 60

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotamber
	name = "amber teapot"
	desc = "A dainty teapot carved out of amber."
	icon_state = "teapot_amber"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 60

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotshell
	name = "shell teapot"
	desc = "A dainty teapot carved out of shell."
	icon_state = "teapot_shell"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 20

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotrose
	name = "rosestone teapot"
	desc = "A dainty teapot carved out of rosestone."
	icon_state = "teapot_rose"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 25

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotopal
	name = "opal teapot"
	desc = "A dainty teapot carved out of opal."
	icon_state = "teapot_opal"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 90

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotonyxa
	name = "onyxa teapot"
	desc = "A dainty teapot carved out of onyxa."
	icon_state = "teapot_onyxa"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 40

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotcoral
	name = "heartstone teapot"
	desc = "A dainty teapot carved out of heartstone."
	icon_state = "teapot_coral"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 70

/obj/item/reagent_containers/glass/bucket/pot/carved/teapotturq
	name = "cerulite teapot"
	desc = "A dainty teapot carved out of cerulite."
	icon_state = "teapot_turq"
	fill_icon_thresholds = null
	dropshrink = 1.0
	sellprice = 85

/obj/item/reagent_containers/glass/bucket/pot/teapot/attackby(obj/item/I, mob/living/carbon/human/user)
	if(istype(I, /obj/item/dye_brush))
		if(reagents.total_volume)
			to_chat(user, span_notice("I can't glaze the teapot while it has liquid in it."))
			return
		if(do_after(user, 3 SECONDS, target = src))
			to_chat(user, span_notice("I glaze the teapot with the dye brush."))
			new /obj/item/reagent_containers/glass/bucket/pot/teapot/fancy(get_turf(src))
			qdel(src)
		return
	. = ..()

/obj/item/reagent_containers/glass/bucket/pot/teapot/fancy
	icon_state = "teapot_fancy"
	sellprice = 24

/obj/item/reagent_containers/glass/bucket/pot/teapot/update_icon(dont_fill=FALSE)
	return FALSE // There's no filling for teapot

/obj/item/reagent_containers/glass/bucket/pot/kettle/tankard
	name = "tankard"
	desc = "A heftsome, iron-bottomed mug. It can be set upon a hearth to brew traditional drinks, or - for the more \
	alcoholically-inclined - used as a pitcher of liqour."
	icon = 'modular/Neu_Food/icons/cookware/unused.dmi'
	icon_state = "stein"
	sellprice = 10
	volume = 60
	force = 10
	throwforce = 15

/obj/item/reagent_containers/glass/bucket/pot/kettle/tankard/silver
	name = "silver tankard"
	desc = "A regal, silver-bottomed mug with gilded marginalia. Perfect for refilling mugs-a-plenty during the chaos of an \
	innhouse's feast, or for drowning away the sorrows of a sorrid week. It can be set upon a hearth to brew traditional drinks."
	icon = 'modular/Neu_Food/icons/cookware/unused.dmi'
	icon_state = "silverstein"
	sellprice = 45
	volume = 90
	force = 15
	throwforce = 20

/obj/item/reagent_containers/glass/bucket/pot/kettle/tankard/blacksteel
	name = "blacksteel tankard"
	desc = "A mythical, blacksteel-bottomed mug with a mastercrafted handle. Fit for the bloodied knuckles of a dungeon-delving \
	hero, or the nitestand of a drunkhearted king. It can be set upon a hearth to brew traditional drinks, or smelted within a \
	furnace to birth an ingot of blacksteel."
	icon = 'modular/Neu_Food/icons/cookware/unused.dmi'
	icon_state = "blacksteelstein"
	sellprice = 75
	volume = 120
	force = 20
	throwforce = 25
	smeltresult = /obj/item/ingot/blacksteel

/obj/item/reagent_containers/glass/bucket/pot/kettle/tankard/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -7,"sy" = -4,"nx" = 7,"ny" = -4,"wx" = -4,"wy" = -4,"ex" = 2,"ey" = -4,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/reagent_containers/glass/bucket/pot/kettle/tankard/update_icon(dont_fill=FALSE)
	return FALSE // Ditto.
