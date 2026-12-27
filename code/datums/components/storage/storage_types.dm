/datum/component/storage/concrete/roguetown
	grid = TRUE

/// Only loose decorative stones. Special gems such as Glut have their own worn behaviour.
GLOBAL_LIST_INIT(cosmetic_gem_states, list(
	/obj/item/pearl = "pearl",
	/obj/item/pearl/blue = "bpearl",
	/obj/item/roguegem/green = "green",
	/obj/item/roguegem/blue = "blue",
	/obj/item/roguegem/yellow = "yellow",
	/obj/item/roguegem/violet = "violet",
	/obj/item/roguegem/ruby = "ruby",
	/obj/item/roguegem/diamond = "diamond",
	/obj/item/roguegem/amethyst = "amethyst",
	/obj/item/roguegem/jade = "jade",
	/obj/item/roguegem/onyxa = "onyxa",
	/obj/item/roguegem/coral = "coral",
	/obj/item/roguegem/turq = "turq",
	/obj/item/roguegem/amber = "amber",
	/obj/item/roguegem/opal = "opal",
	/obj/item/roguegem/amethyst/naledi = "amethyst",
))

/// Require a deliberate click so quick-equip cannot stash a gem in spare clothing.
/datum/component/storage/concrete/roguetown/proc/can_attach_gem(obj/item/stone, storage_click)
	return storage_click && GLOB.cosmetic_gem_states[stone.type] && !has_attached_gem()

/datum/component/storage/concrete/roguetown/proc/has_attached_gem()
	for(var/obj/item/existing as anything in item_to_grid_coordinates)
		if(GLOB.cosmetic_gem_states[existing.type] || istype(existing, /obj/item/roguegem/blood_diamond))
			return TRUE
	return FALSE

/// Use dedicated directional art, independent of the clothing's dye and sprite variants.
/datum/component/storage/concrete/roguetown/proc/add_gem_overlay(mutable_appearance/standing, gem, position, worn_layer)
	var/mutable_appearance/jewel = mutable_appearance('icons/roguetown/clothing/onmob/gem_decorations.dmi', "[gem]_[position]", -worn_layer + 0.01)
	// Worn art can be 64x64, but the jewel is always a centered 32x32 overlay.
	jewel.pixel_x = -standing.pixel_x
	jewel.pixel_y = -standing.pixel_y
	jewel.appearance_flags = RESET_COLOR|RESET_ALPHA
	standing.add_overlay(jewel)

/// Gems, underwear and stockings can occupy cosmetic storage without replacing the host sprite.
/datum/component/storage/concrete/roguetown/proc/has_visible_cosmetic_attachments()
	for(var/obj/item/attachment as anything in item_to_grid_coordinates)
		if(!istype(attachment, /obj/item/clothing/undergarment) && !GLOB.cosmetic_gem_states[attachment.type])
			return TRUE
	return FALSE

/datum/component/storage/concrete/roguetown/satchel
	screen_max_rows = 4
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/component/storage/concrete/roguetown/satchelshort
	screen_max_rows = 3
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/component/storage/concrete/roguetown/backpack
	screen_max_rows = 7
	screen_max_columns = 5
	max_w_class = WEIGHT_CLASS_NORMAL
	not_while_equipped = TRUE

/datum/component/storage/concrete/roguetown/backpack/arti
	screen_max_rows = 7
	screen_max_columns = 6
	max_w_class = WEIGHT_CLASS_NORMAL
	not_while_equipped = FALSE

/datum/component/storage/concrete/roguetown/surgery_bag
	screen_max_rows = 5
	screen_max_columns = 5
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/component/storage/concrete/roguetown/surgery_bag/New(datum/P, ...)
	. = ..()
	can_hold = typecacheof(list(
	/obj/item/rogueweapon/surgery,
	/obj/item/needle,
	/obj/item/natural/worms/leech,
	/obj/item/reagent_containers/lux,
	/obj/item/reagent_containers/lux_impure,
	/obj/item/leechtick,
	/obj/item/leechtick_bloated,
	/obj/item/natural/bundle/cloth/bandage,
	/obj/item/natural/cloth,
	))

/datum/component/storage/concrete/roguetown/messkit
	screen_max_rows = 3
	screen_max_columns = 3
	max_w_class = WEIGHT_CLASS_HUGE
	not_while_equipped = TRUE

/datum/component/storage/concrete/roguetown/messkit/New(datum/P, ...)
	. = ..()
	can_hold = typecacheof(list(/obj/item/cooking, /obj/item/reagent_containers/food/snacks, /obj/item/reagent_containers/, /obj/item/kitchen))

/datum/component/storage/concrete/roguetown/belt
	screen_max_rows = 3
	screen_max_columns = 2
	max_w_class = WEIGHT_CLASS_SMALL

/datum/component/storage/concrete/roguetown/coin_pouch
	screen_max_rows = 4
	screen_max_columns = 1
	max_w_class = WEIGHT_CLASS_NORMAL
	not_while_equipped = FALSE

/datum/component/storage/concrete/roguetown/keyring
	screen_max_rows = 4
	screen_max_columns = 5
	max_w_class = WEIGHT_CLASS_SMALL
	allow_dump_out = TRUE
	click_gather = TRUE
	attack_hand_interact = FALSE
	insert_preposition = "on"
	rustle_sound = 'sound/items/gems (1).ogg'

/datum/component/storage/concrete/roguetown/keyring/New(datum/P, ...)
	. = ..()
	can_hold = typecacheof(list(/obj/item/roguekey, /obj/item/seal, /obj/item/inqarticles/tallowpot))

/datum/component/storage/concrete/roguetown/belt/knife_belt
	screen_max_rows = 3		//Lets you hold a regular knife + keys basically.
	screen_max_columns = 1

/datum/component/storage/concrete/roguetown/belt/cloth
	screen_max_columns = 1

/datum/component/storage/concrete/roguetown/belt/assassin
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/component/storage/concrete/roguetown/cloak
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 2
	screen_max_columns = 2

/datum/component/storage/concrete/roguetown/cloak/lord
	max_w_class = WEIGHT_CLASS_BULKY

/datum/component/storage/concrete/roguetown/mailmaster
	max_w_class = WEIGHT_CLASS_HUGE
	screen_max_rows = 10
	screen_max_columns = 10

/datum/component/storage/concrete/roguetown/bin
	max_w_class = WEIGHT_CLASS_HUGE
	screen_max_rows = 8
	screen_max_columns = 4

/datum/component/storage/concrete/roguetown/sack
	max_w_class = WEIGHT_CLASS_HUGE
	screen_max_rows = 5
	screen_max_columns = 4
	click_gather = TRUE
	dump_time = 0
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	insert_preposition = "in"

/datum/component/storage/concrete/roguetown/sack/bag
	dump_time = 10
	not_while_equipped = TRUE
	click_gather = FALSE
	allow_quick_gather = FALSE
	allow_quick_empty = FALSE

/datum/component/storage/concrete/roguetown/book
	max_items = 1

/datum/component/storage/concrete/grid/meatsack // our rucksack is different from
// Vanderlin so we use a separate one for meatsack
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 5
	screen_max_columns = 4
	click_gather = TRUE
	collection_mode = COLLECT_EVERYTHING
	dump_time = 0
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	allow_dump_out = TRUE
	insert_preposition = "in"

/datum/component/storage/concrete/grid/meatsack/New(datum/P, ...)
	. = ..()
	set_holdable(list(
		/obj/item/reagent_containers/food/snacks/rogue/meat,
		/obj/item/reagent_containers/food/snacks/fat,
		/obj/item/natural/fur,
		/obj/item/natural/hide,
		/obj/item/alch/sinew,
		/obj/item/alch/viscera,
		/obj/item/alch/bone,
		/obj/item/natural/head // this only works for animal heads
		))

/datum/component/storage/concrete/grid/magebag
	max_w_class = WEIGHT_CLASS_NORMAL
	click_gather = TRUE
	collection_mode = COLLECT_EVERYTHING
	dump_time = 0
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	allow_dump_out = TRUE
	screen_max_rows = 8
	screen_max_columns = 5

/datum/component/storage/concrete/grid/magebag/New(datum/P, ...)
	. = ..()
	set_holdable(list(
		/obj/item/magic,
		/obj/item/alch,
		/obj/item/herbseed,
		/obj/item/reagent_containers/food/snacks/grown/manabloom,
		/obj/item/reagent_containers/food/snacks/grown/berries/rogue,
		/obj/item/ash
		))

/datum/component/storage/concrete/roguetown/saddle
	screen_max_rows = 4
	screen_max_columns = 4
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/component/storage/concrete/tray
	insert_preposition = "on"
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 3
	screen_max_columns = 4
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	allow_dump_out = TRUE
	dump_time = 40
	collection_mode = COLLECT_SAME
	does_not_spill = TRUE

/datum/component/storage/concrete/tray/New(datum/P, ...)
	. = ..()
	can_hold = typecacheof(list(/obj/item/cooking, /obj/item/reagent_containers/glass/bowl, /obj/item/reagent_containers/glass/cup, /obj/item/kitchen, /obj/item/reagent_containers/food, /obj/item/reagent_containers/glass/bottle))

/datum/component/storage/concrete/tray/on_move()
	var/atom/A = parent
	for(var/mob/living/L in can_see_contents())
		if(!L.CanReach(A))
			hide_from(L)
	// Trays are designed to carry liquids safely - no spilling on move

/datum/component/storage/concrete/grid/headhook
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 6
	screen_max_columns = 4
	click_gather = TRUE
	collection_mode = COLLECT_EVERYTHING
	dump_time = 0
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	allow_dump_out = TRUE
	insert_preposition = "in"

/datum/component/storage/concrete/grid/headhook/New(datum/P, ...)
	. = ..()
	set_holdable(
		typecacheof(list(/obj/item/natural/head,
		/obj/item/bodypart/head)
	))

/datum/component/storage/concrete/grid/headhook/bronze
	screen_max_rows = 8
	screen_max_columns = 6

/datum/component/storage/concrete/grid/zigbox
	max_w_class = WEIGHT_CLASS_TINY
	screen_max_rows = 2
	screen_max_columns = 3
	max_items = 6

/datum/component/storage/concrete/grid/zigbox/New(datum/P, ...)
	. = ..()
	can_hold = typecacheof(list(
	/obj/item/clothing/mask/cigarette/rollie
	))
/datum/component/storage/concrete/grid/orestore
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 10
	screen_max_columns = 8
	click_gather = TRUE
	collection_mode = COLLECT_EVERYTHING
	dump_time = 0
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	allow_dump_out = TRUE
	insert_preposition = "in"

/datum/component/storage/concrete/grid/orestore/New(datum/P, ...)
	. = ..()
	set_holdable(
		typecacheof(list(
			/obj/item/rogueore,
			/obj/item/rogueore/gold,
			/obj/item/rogueore/silver,
			/obj/item/rogueore/iron,
			/obj/item/rogueore/copper,
			/obj/item/rogueore/tin,
			/obj/item/rogueore/coal,
			/obj/item/rogueore/coal/charcoal,
			/obj/item/rogueore/cinnabar,
			/obj/item/ingot,
			/obj/item/ingot/gold,
			/obj/item/ingot/iron,
			/obj/item/ingot/copper,
			/obj/item/ingot/tin,
			/obj/item/ingot/bronze,
			/obj/item/ingot/silver,
			/obj/item/ingot/steel,
			/obj/item/ingot/blacksteel,
			/obj/item/ingot/steelholy,
			/obj/item/ingot/silverblessed,
			/obj/item/ingot/decrepit,
			/obj/item/ingot/gilbranze,
			/obj/item/ingot/aaslag,
			/obj/item/roguegem,
			/obj/item/roguegem/green,
			/obj/item/roguegem/blue,
			/obj/item/roguegem/yellow,
			/obj/item/roguegem/violet,
			/obj/item/roguegem/ruby,
			/obj/item/roguegem/diamond,
			/obj/item/roguegem/amethyst,
			/obj/item/riddleofsteel,
			/obj/item/pearl,
			/obj/item/pearl/blue)
	))

/datum/component/storage/concrete/grid/orestore/bronze
	screen_max_rows = 10
	screen_max_columns = 8

/datum/component/storage/concrete/roguetown/dice_pouch
	screen_max_rows = 4
	screen_max_columns = 2
	max_w_class = WEIGHT_CLASS_TINY
	not_while_equipped = FALSE

/datum/component/storage/concrete/roguetown/dice_pouch/New(datum/P, ...)
	. = ..()
	can_hold = typecacheof(list(/obj/item/dice))

/datum/component/storage/concrete/grid/anvil_bin
	max_w_class = WEIGHT_CLASS_HUGE
	screen_max_rows = 8
	screen_max_columns = 4

/// Frying pan surface. Nesting is allowed so that pans still fit in every bag they used to fit in.
/datum/component/storage/concrete/grid/pan
	grid = TRUE
	max_w_class = WEIGHT_CLASS_NORMAL
	screen_max_rows = 2
	screen_max_columns = 2
	insert_preposition = "on"
	allow_nesting = TRUE
	intercept_parent_attack = FALSE
	rustle_sound = null

/datum/component/storage/concrete/grid/pan/New(list/raw_args)
	. = ..()
	set_holdable(list(
		/obj/item/reagent_containers/food/snacks,
		/obj/item/seeds
	))
