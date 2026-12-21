/datum/unit_test/campfire_pot_appearance/Run()
	var/turf/test_turf = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/cook = allocate(/mob/living/carbon/human/consistent, test_turf)
	var/obj/machinery/light/rogue/campfire/fire = allocate(/obj/machinery/light/rogue/campfire, test_turf)
	var/obj/item/reagent_containers/glass/bucket/pot/copper/pot = allocate(/obj/item/reagent_containers/glass/bucket/pot/copper, test_turf)
	TEST_ASSERT_EQUAL(cook.put_in_active_hand(pot), TRUE, "The cook must pick up the pot")
	fire.attackby(pot, cook)
	TEST_ASSERT_EQUAL(fire.pot, pot, "The pot must be mounted")
	TEST_ASSERT_EQUAL(length(fire.overlays), 1, "An empty pot must have one appearance")
	var/mutable_appearance/mounted_pot = fire.overlays[1]
	TEST_ASSERT_EQUAL(mounted_pot.icon_state, pot.icon_state, "Mounted cookware must keep its actual icon state")
	TEST_ASSERT_EQUAL(mounted_pot.icon, pot.icon, "Mounted cookware must use the pot's icon file")
	TEST_ASSERT(mounted_pot.layer > fire.layer, "The cookware must be above the fire")
	TEST_ASSERT_EQUAL(mounted_pot.pixel_y, 0, "The pot must leave the flames visible below it")
	TEST_ASSERT_EQUAL(mounted_pot.appearance_flags & RESET_COLOR, RESET_COLOR, "The fire's sprite tint must not color the pot")
	TEST_ASSERT_EQUAL(length(mounted_pot.overlays), 0, "The empty pot must have no liquid")

	pot.reagents.add_reagent(/datum/reagent/water, 60)
	mounted_pot = fire.overlays[1]
	TEST_ASSERT_EQUAL(length(mounted_pot.overlays), 1, "Refilling a mounted pot must refresh its liquid appearance")
	var/mutable_appearance/fill = mounted_pot.overlays[1]
	TEST_ASSERT_EQUAL(fill.icon_state, "pote_full", "A full pot must show the full liquid sprite")
	var/water_color = fill.color
	pot.reagents.remove_reagent(/datum/reagent/water, 60)
	pot.reagents.add_reagent(/datum/reagent/consumable/soup/veggie, 30)
	mounted_pot = fire.overlays[1]
	fill = mounted_pot.overlays[1]
	TEST_ASSERT_EQUAL(fill.icon_state, "pote_half", "A smaller stew batch must use the half-full sprite")
	TEST_ASSERT(fill.color != water_color, "Stew must replace water's tint while the pot is mounted")
	TEST_ASSERT_EQUAL(fill.color, mix_color_from_reagents(pot.reagents.reagent_list), "The mounted stew must show the reagent's color")

	fire.fire_act()
	TEST_ASSERT_EQUAL(length(fire.overlays), 1, "Lighting the fire must preserve the mounted pot")
	fire.extinguish()
	TEST_ASSERT_EQUAL(length(fire.overlays), 1, "Extinguishing the fire must preserve the mounted pot")
	pot.reagents.clear_reagents()
	mounted_pot = fire.overlays[1]
	TEST_ASSERT_EQUAL(length(mounted_pot.overlays), 0, "Draining the pot must clear its liquid appearance")
	fire.attack_hand(cook)
	TEST_ASSERT_EQUAL(fire.pot, null, "Taking the pot must clear the mounted reference")
	TEST_ASSERT_EQUAL(length(fire.overlays), 0, "Taking the pot must clear its appearance")

/obj/machinery/light/rogue/campfire/cookware_test
	var/overlay_update_count = 0

/obj/machinery/light/rogue/campfire/cookware_test/update_cookware_overlays()
	. = ..()
	overlay_update_count++

/datum/unit_test/campfire_pan_appearance/Run()
	var/turf/test_turf = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/cook = allocate(/mob/living/carbon/human/consistent, test_turf)
	var/obj/machinery/light/rogue/campfire/cookware_test/fire = allocate(/obj/machinery/light/rogue/campfire/cookware_test, test_turf)
	var/obj/item/cooking/pan/pan = allocate(/obj/item/cooking/pan, test_turf)
	var/obj/item/reagent_containers/food/snacks/egg/egg = allocate(/obj/item/reagent_containers/food/snacks/egg, test_turf)
	TEST_ASSERT_EQUAL(cook.put_in_active_hand(pan), TRUE, "The cook must pick up the pan")
	fire.attackby(pan, cook)
	TEST_ASSERT_EQUAL(fire.pan, pan, "The pan must be mounted")
	TEST_ASSERT_EQUAL(length(fire.overlays), 1, "An empty pan must have one appearance")
	var/mutable_appearance/mounted_pan = fire.overlays[1]
	TEST_ASSERT_EQUAL(mounted_pan.icon_state, pan.icon_state, "The mounted pan must keep its actual icon state")
	TEST_ASSERT_EQUAL(mounted_pan.icon, pan.icon, "The mounted pan must use the pan's icon file")
	TEST_ASSERT_EQUAL(mounted_pan.pixel_y, 0, "The pan must leave the flames visible below it")

	TEST_ASSERT_EQUAL(cook.put_in_active_hand(egg), TRUE, "The cook must pick up the egg")
	fire.attackby(egg, cook)
	TEST_ASSERT(egg in pan.contents, "The raw egg must be in the pan")
	TEST_ASSERT_EQUAL(egg.loc, pan, "The raw egg must move into the pan")
	TEST_ASSERT_EQUAL(length(fire.overlays), 1, "A loaded pan must still render as a single pan appearance")
	mounted_pan = fire.overlays[1]
	TEST_ASSERT_EQUAL(length(mounted_pan.overlays), 1, "A loaded pan must have a food overlay")
	var/mutable_appearance/food_appearance = mounted_pan.overlays[1]
	TEST_ASSERT_EQUAL(food_appearance.icon_state, "rawegg", "The pan must show the cracked egg")
	TEST_ASSERT_EQUAL(food_appearance.pixel_x, 0, "A lone item must stay centered horizontally")
	TEST_ASSERT_EQUAL(food_appearance.pixel_y, 0, "A lone item must stay centered vertically")
	TEST_ASSERT_EQUAL(mounted_pan.appearance_flags & RESET_COLOR, RESET_COLOR, "The fire's sprite tint must not color the pan")
	fire.fire_act()
	var/overlay_updates = fire.overlay_update_count
	var/initial_progress = egg.cooking
	fire.heat_pan()
	TEST_ASSERT(egg.cooking > initial_progress, "Heating must advance cooking while the food looks the same")
	TEST_ASSERT_EQUAL(fire.overlay_update_count, overlay_updates, "Heating must not rebuild unchanged pan overlays")

	pan.color = "#aacc88"
	fire.heat_pan()
	mounted_pan = fire.overlays[1]
	TEST_ASSERT_EQUAL(mounted_pan.color, pan.color, "A mounted pan's changed appearance must refresh")
	TEST_ASSERT_EQUAL(fire.overlay_update_count, overlay_updates + 1, "A changed pan must refresh once")

	fire.heat_pan(100)
	var/obj/item/reagent_containers/food/snacks/rogue/friedegg/cooked_egg = length(pan.contents) ? pan.contents[1] : null
	TEST_ASSERT(istype(cooked_egg), "Cooking must replace the raw egg with a fried egg")
	mounted_pan = fire.overlays[1]
	food_appearance = mounted_pan.overlays[1]
	TEST_ASSERT_EQUAL(food_appearance.icon_state, cooked_egg.icon_state, "The pan must show the cooked food")
	TEST_ASSERT_EQUAL(food_appearance.icon, cooked_egg.icon, "The pan must use the cooked food's icon file")
	var/datum/component/storage/pan_storage = pan.GetComponent(/datum/component/storage)
	var/food_underlays = length(cooked_egg.underlays)
	pan_storage.orient2hud()
	cooked_egg.pixel_x = 5
	pan.update_icon()
	mounted_pan = fire.overlays[1]
	food_appearance = mounted_pan.overlays[1]
	TEST_ASSERT_EQUAL(food_appearance.pixel_x, 0, "The food must be centered regardless of its dropped offset")
	TEST_ASSERT_EQUAL(length(cooked_egg.underlays), food_underlays + 1, "The inventory item must retain its grid frame")
	TEST_ASSERT_EQUAL(length(food_appearance.underlays), food_underlays, "The mounted pan must not display the inventory grid frame")
	cooked_egg.burning(cooked_egg.burntime)
	TEST_ASSERT_EQUAL(cooked_egg.color, cooked_egg.burned_color, "The food fixture must reach the burned appearance")
	fire.heat_pan(1)
	mounted_pan = fire.overlays[1]
	food_appearance = mounted_pan.overlays[1]
	TEST_ASSERT_EQUAL(food_appearance.color, cooked_egg.burned_color, "Burning food must update its displayed color")
	fire.extinguish()
	TEST_ASSERT_EQUAL(cooked_egg.become_rotten(), TRUE, "The cooked egg must be able to rot")
	mounted_pan = fire.overlays[1]
	food_appearance = mounted_pan.overlays[1]
	TEST_ASSERT_EQUAL(length(food_appearance.overlays), length(cooked_egg.overlays), "Rotting food must show its overlays on an extinguished fire")
	TEST_ASSERT_EQUAL(food_appearance.color, cooked_egg.color, "Rotting food must update its displayed color")

	fire.attack_hand(cook)
	TEST_ASSERT_EQUAL(fire.pan, pan, "Clicking a loaded pan must keep the pan mounted while opening it")
	cook.ClickOn(cooked_egg, "icon-x=16;icon-y=16;left=1;button=left")
	TEST_ASSERT_EQUAL(cook.get_active_held_item(), cooked_egg, "The cook must be able to click food in a mounted pan")
	TEST_ASSERT_EQUAL(length(pan.contents), 0, "Taking food from storage must empty the pan")
	mounted_pan = fire.overlays[1]
	TEST_ASSERT_EQUAL(length(mounted_pan.overlays), 0, "Emptying the pan must clear its food overlay")
	fire.attackby(cooked_egg, cook)
	TEST_ASSERT(cooked_egg in pan.contents, "Cooked food must be accepted back into the pan")
	fire.MiddleClick(cook)
	TEST_ASSERT_EQUAL(fire.pan, null, "Middle-clicking the fire must lift the loaded pan")
	TEST_ASSERT_EQUAL(pan.loc, cook, "The lifted pan must move to the cook")
	TEST_ASSERT_EQUAL(cooked_egg.loc, pan, "Lifting a loaded pan must keep its food inside")
	TEST_ASSERT_EQUAL(length(fire.overlays), 0, "Lifting the pan off the fire must clear its appearance")

	fire.attackby(pan, cook)
	TEST_ASSERT_EQUAL(fire.pan, pan, "The loaded pan must re-mount onto the fire")
	SEND_SIGNAL(pan, COMSIG_TRY_STORAGE_TAKE, cooked_egg, test_turf)
	fire.attack_hand(cook)
	TEST_ASSERT_EQUAL(fire.pan, null, "Left-clicking an empty mounted pan must remove it")
	TEST_ASSERT_EQUAL(length(fire.overlays), 0, "Removing the pan must clear its appearance")
