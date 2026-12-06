/// A local wallet keeps these tests away from actual player accounts and save files.
/mob/living/carbon/human/consistent/spawn_refund_test
	var/test_triumphs = 20
	var/last_adjustment_counted

/mob/living/carbon/human/consistent/spawn_refund_test/get_triumphs()
	return test_triumphs

/mob/living/carbon/human/consistent/spawn_refund_test/adjust_triumphs(amount, counted = TRUE, reason)
	test_triumphs = max(0, test_triumphs + amount)
	last_adjustment_counted = counted

/datum/mind/spawn_refund_test/adjust_triumphs(amount, counted = TRUE, reason)
	current.adjust_triumphs(amount, counted)

/datum/unit_test/spawn_triumph_refund
	var/list/test_minds = list()
	var/test_counter = 0

/datum/unit_test/spawn_triumph_refund/Destroy()
	// A mind must be destroyed while its character and actions still exist.
	QDEL_LIST(test_minds)
	return ..()

/datum/unit_test/spawn_triumph_refund/proc/make_character()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = allocate(/mob/living/carbon/human/consistent/spawn_refund_test, run_loc_floor_bottom_left)
	test_counter++
	character.key = "UnitSpawnRefund[test_counter]"
	var/datum/mind/spawn_refund_test/mind = new(character.key)
	mind.transfer_to(character)
	test_minds += mind
	return character

/datum/unit_test/spawn_triumph_refund/Run()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = make_character()
	var/datum/mind/mind = character.mind
	TEST_ASSERT_EQUAL(character.spend_spawn_triumphs(4), 4, "A spawn purchase must charge the existing wallet.")
	TEST_ASSERT_EQUAL(character.spend_spawn_triumphs(3), 3, "Several spawn purchases must be recorded together.")
	TEST_ASSERT_EQUAL(character.test_triumphs, 13, "Spawn charges must still be taken immediately.")
	TEST_ASSERT_EQUAL(mind.get_spawn_triumph_refund(character), 0, "The correction window must not start during setup.")
	mind.start_spawn_triumph_refund()
	TEST_ASSERT_EQUAL(COOLDOWN_TIMELEFT(mind, spawn_refund_window), 5 MINUTES, "A completed setup must get five minutes.")
	TEST_ASSERT_EQUAL(mind.get_spawn_triumph_refund(character), 7, "Only actual spawn deductions must be refundable.")
	character.adjust_triumphs(-2)
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 7, "A later purchase must not increase the refund.")
	TEST_ASSERT_EQUAL(character.test_triumphs, 18, "The refund must preserve unrelated spending.")
	TEST_ASSERT(!character.last_adjustment_counted, "A refund must not count as newly earned triumphs.")
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "Repeated departure callbacks must never pay twice.")
	character = make_character()
	character.test_triumphs = 2
	TEST_ASSERT_EQUAL(character.spend_spawn_triumphs(5), 2, "Recording must account for the bank's zero clamp.")
	character.mind.start_spawn_triumph_refund()
	TEST_ASSERT_EQUAL(character.mind.refund_spawn_triumphs(character), 2, "An uncollected part of a charge must never be refunded.")
	character = make_character()
	character.mind.start_spawn_triumph_refund()
	character.spend_spawn_triumphs(3)
	TEST_ASSERT_EQUAL(character.mind.get_spawn_triumph_refund(character), 0, "A free build must not open a refund for later purchases.")

/datum/unit_test/spawn_triumph_refund/forfeiture/Run()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = make_character()
	character.spend_spawn_triumphs(4)
	var/datum/mind/mind = character.mind
	mind.start_spawn_triumph_refund()
	mind.special_items["Test apple"] = /obj/item/reagent_containers/food/snacks/grown/apple
	mind.retrieve_special_item(character, "Test apple", /obj/item/reagent_containers/food/snacks/grown/apple)
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "Retrieving any stash item must forfeit the refund.")
	mind.start_spawn_triumph_refund()
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "Repeating setup must not undo stash forfeiture.")
	character = make_character()
	character.spend_spawn_triumphs(4)
	mind = character.mind
	mind.start_spawn_triumph_refund()
	COOLDOWN_START(mind, spawn_refund_window, 0)
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "A departure at or after the five-minute deadline must not refund.")
	character = make_character()
	character.spend_spawn_triumphs(4)
	mind = character.mind
	mind.start_spawn_triumph_refund()
	character.death(nocutscene = TRUE)
	TEST_ASSERT(mind.spawn_refund_forfeited, "Actual death must forfeit eligibility.")
	TEST_ASSERT(!character.has_status_effect(/datum/status_effect/spawn_triumph_refund), "Death must remove the refund indicator immediately.")
	character.stat = CONSCIOUS
	mind.start_spawn_triumph_refund()
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "Reviving must not recover an earlier life's eligibility.")

/obj/structure/roguemachine/atm/spawn_refund_test
	var/mob/opened_for

/obj/structure/roguemachine/atm/spawn_refund_test/open_meister_tgui(mob/user)
	opened_for = user

/datum/unit_test/spawn_triumph_refund/nervelock/Run()
	var/obj/structure/roguemachine/atm/spawn_refund_test/nervelock = allocate(/obj/structure/roguemachine/atm/spawn_refund_test, run_loc_floor_bottom_left)
	var/datum/virtue/pack/housekeeper/pack = GLOB.virtues[/datum/virtue/pack/housekeeper]
	var/mob/living/carbon/human/consistent/spawn_refund_test/untouched = make_character()
	apply_virtue(untouched, pack)
	untouched.mind.start_spawn_triumph_refund()
	TEST_ASSERT_EQUAL(SStreasury.get_balance(untouched), 20, "The paid Resident pack must grant its bank deposit.")
	TEST_ASSERT_EQUAL(untouched.test_triumphs, 16, "The pack must charge the normal price at spawn.")
	TEST_ASSERT_EQUAL(untouched.mind.refund_spawn_triumphs(untouched), 4, "Leaving the Nervelock untouched must preserve the refund.")
	TEST_ASSERT_EQUAL(untouched.test_triumphs, 20, "The refund must restore the untouched player's wallet.")

	var/mob/living/carbon/human/consistent/spawn_refund_test/customer = make_character()
	apply_virtue(customer, pack)
	customer.mind.start_spawn_triumph_refund()
	nervelock.attack_hand(customer)
	TEST_ASSERT_EQUAL(nervelock.opened_for, customer, "An eligible resident must reach the bank panel.")
	TEST_ASSERT_EQUAL(customer.mind.refund_spawn_triumphs(customer), 0, "Opening the Nervelock must forfeit the refund before any withdrawal.")
	TEST_ASSERT_EQUAL(customer.test_triumphs, 16, "A Nervelock user must retain the original charge.")
	TEST_ASSERT(!customer.has_status_effect(/datum/status_effect/spawn_triumph_refund), "Nervelock use must immediately clear the refund icon.")

	var/mob/living/carbon/human/consistent/spawn_refund_test/depositor = make_character()
	apply_virtue(depositor, pack)
	depositor.mind.start_spawn_triumph_refund()
	var/obj/item/roguecoin/copper/coin = allocate(/obj/item/roguecoin/copper, run_loc_floor_bottom_left)
	nervelock.attackby(coin, depositor)
	TEST_ASSERT(SStreasury.get_balance(depositor) > 20, "The Nervelock must accept direct coin deposits.")
	TEST_ASSERT_EQUAL(depositor.mind.refund_spawn_triumphs(depositor), 0, "Depositing directly must also forfeit the refund.")

/datum/unit_test/spawn_triumph_refund/identity/Run()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = make_character()
	character.spend_spawn_triumphs(4)
	var/datum/mind/mind = character.mind
	mind.start_spawn_triumph_refund()
	var/original_key = character.key
	character.key = "UnitSpawnRefundOtherAccount"
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "Another player taking over must not claim the original payment.")
	character.key = original_key
	mind.key = "UnitSpawnRefundOtherMindKey"
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "The mind's payer identity must also match.")
	mind.key = original_key
	var/mob/living/carbon/human/consistent/spawn_refund_test/other = make_character()
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(other), 0, "An unrelated body must not claim this mind's refund.")
	TEST_ASSERT_EQUAL(other.mind.get_spawn_triumph_refund(other), 0, "A new character must not inherit the old payment.")
	mind.spawn_triumph_season = GLOB.triumph_wipe_season - 1
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 0, "Payments from an earlier wipe season must not create new-season triumphs.")
	mind.spawn_triumph_season = GLOB.triumph_wipe_season
	TEST_ASSERT_EQUAL(mind.refund_spawn_triumphs(character), 4, "A rejected attempt must not pay or consume the original account's valid refund.")
	character = make_character()
	character.spend_spawn_triumphs(3)
	character.mind.spawn_triumph_season = GLOB.triumph_wipe_season - 1
	character.spend_spawn_triumphs(2)
	character.mind.start_spawn_triumph_refund()
	TEST_ASSERT_EQUAL(character.mind.refund_spawn_triumphs(character), 0, "A wipe during setup must not mix old and new-season payments.")

/// The class equipment proc is asynchronous; simulate an actual delayed class choice.
/datum/advclass/spawn_refund_test
	applies_post_equipment = FALSE

/datum/advclass/spawn_refund_test/post_equip(mob/living/carbon/human/character)
	sleep(1 SECONDS)
	character.spend_spawn_triumphs(2)

/datum/unit_test/spawn_triumph_refund/setup/Run()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = make_character()
	character.spend_spawn_triumphs(3)
	var/datum/mind/mind = character.mind
	var/datum/advclass/spawn_refund_test/advclass = new
	allocated += advclass
	advclass.equipme(character)
	TEST_ASSERT(!mind.spawn_refund_started, "The caller returning from async equipment must not start the clock early.")
	sleep(2 SECONDS)
	TEST_ASSERT(mind.spawn_refund_started, "The actual completion of class equipment must start eligibility.")
	TEST_ASSERT_EQUAL(mind.get_spawn_triumph_refund(character), 5, "Payments made after a sleeping class choice must be included.")
	COOLDOWN_START(mind, spawn_refund_window, 10 SECONDS)
	mind.start_spawn_triumph_refund()
	TEST_ASSERT(COOLDOWN_TIMELEFT(mind, spawn_refund_window) <= 10 SECONDS, "Reconnect or repeated setup must not extend the deadline.")
	character = make_character()
	character.spend_spawn_triumphs(3)
	try_apply_character_post_equipment(character)
	TEST_ASSERT(character.mind.spawn_refund_started, "Jobs without a class selector must also start eligibility.")

/datum/unit_test/spawn_triumph_refund/indicator/Run()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = make_character()
	var/strength = character.get_stat(STATKEY_STR)
	character.spend_spawn_triumphs(4)
	var/datum/mind/mind = character.mind
	TEST_ASSERT(!character.has_status_effect(/datum/status_effect/spawn_triumph_refund), "No indicator may appear before setup finishes.")
	mind.start_spawn_triumph_refund()
	var/datum/status_effect/spawn_triumph_refund/effect = character.has_status_effect(/datum/status_effect/spawn_triumph_refund)
	TEST_ASSERT(effect && effect.linked_alert, "A refundable paid build must receive its status icon.")
	TEST_ASSERT_EQUAL(effect.linked_alert.alert_group, ALERT_BUFF, "The refund icon must use the same HUD group as food buffs.")
	TEST_ASSERT(icon_exists(effect.linked_alert.icon, effect.linked_alert.icon_state), "The refund icon must reference valid game artwork.")
	TEST_ASSERT(findtext(effect.linked_alert.desc, "4 triumphs"), "The tooltip must show the actual refundable amount.")
	TEST_ASSERT(effect.linked_alert.maptext_holder && length(effect.linked_alert.maptext_holder.maptext), "The status icon must display its countdown immediately.")
	TEST_ASSERT_EQUAL(character.get_stat(STATKEY_STR), strength, "The refund indicator must not grant a stat bonus.")
	character.remove_status_effect(/datum/status_effect/spawn_triumph_refund)
	TEST_ASSERT_EQUAL(mind.get_spawn_triumph_refund(character), 4, "Removing a visual indicator must not change financial eligibility.")
	COOLDOWN_START(mind, spawn_refund_window, 10 SECONDS)
	mind.update_spawn_refund_indicator()
	effect = character.has_status_effect(/datum/status_effect/spawn_triumph_refund)
	TEST_ASSERT(effect && effect.duration <= world.time + 10 SECONDS, "Restoring the indicator must use only the original remaining time.")
	var/deadline = mind.spawn_refund_window
	mind.update_spawn_refund_indicator()
	TEST_ASSERT_EQUAL(character.has_status_effect(/datum/status_effect/spawn_triumph_refund), effect, "Repeated HUD updates must not duplicate or replace the indicator.")
	TEST_ASSERT_EQUAL(mind.spawn_refund_window, deadline, "Refreshing the HUD must not reset the refund deadline.")
	mind.forfeit_spawn_triumph_refund()
	TEST_ASSERT(!character.has_status_effect(/datum/status_effect/spawn_triumph_refund) && !character.alerts["spawn_triumph_refund"], "Stash forfeiture must immediately remove the effect and its alert.")
	character = make_character()
	character.spend_spawn_triumphs(4)
	mind = character.mind
	mind.start_spawn_triumph_refund()
	effect = character.has_status_effect(/datum/status_effect/spawn_triumph_refund)
	COOLDOWN_START(mind, spawn_refund_window, 0)
	effect.tick()
	TEST_ASSERT(!character.has_status_effect(/datum/status_effect/spawn_triumph_refund), "An expired refund must lose its indicator.")
	mind.update_spawn_refund_indicator()
	TEST_ASSERT(!character.alerts["spawn_triumph_refund"], "Refreshing an expired refund must not recreate its alert.")
	character = make_character()
	character.spend_spawn_triumphs(4)
	character.mind.start_spawn_triumph_refund()
	character.mind.refund_spawn_triumphs(character)
	TEST_ASSERT(!character.alerts["spawn_triumph_refund"], "A completed refund must immediately remove its alert.")
	character = make_character()
	character.mind.start_spawn_triumph_refund()
	character.apply_status_effect(/datum/status_effect/spawn_triumph_refund)
	TEST_ASSERT(!character.has_status_effect(/datum/status_effect/spawn_triumph_refund), "Applying the indicator must not create eligibility for a free build.")

/datum/unit_test/spawn_triumph_refund/indicator_transfer/Run()
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = make_character()
	character.spend_spawn_triumphs(4)
	var/datum/mind/mind = character.mind
	mind.start_spawn_triumph_refund()
	var/deadline = mind.spawn_refund_window
	var/mob/living/carbon/human/consistent/spawn_refund_test/new_body = allocate(/mob/living/carbon/human/consistent/spawn_refund_test, run_loc_floor_bottom_left)
	new_body.key = character.key
	mind.transfer_to(new_body)
	TEST_ASSERT(!character.alerts["spawn_triumph_refund"], "Transferring the character must clear the old body's indicator.")
	TEST_ASSERT(new_body.has_status_effect(/datum/status_effect/spawn_triumph_refund), "The same character's new body must receive the remaining refund indicator.")
	TEST_ASSERT_EQUAL(mind.spawn_refund_window, deadline, "Changing bodies must not restart the refund clock.")
	TEST_ASSERT_EQUAL(mind.get_spawn_triumph_refund(new_body), 4, "The indicator must follow the existing character's payment record.")

/datum/unit_test/spawn_triumph_refund/indicator_lobby_transfer/Run()
	var/mob/dead/new_player/lobby = allocate(/mob/dead/new_player, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/consistent/spawn_refund_test/character = allocate(/mob/living/carbon/human/consistent/spawn_refund_test, run_loc_floor_bottom_left)
	var/datum/mind/mind = new
	test_minds += mind
	lobby.mind = mind
	mind.current = lobby

	mind.transfer_to(character)

	TEST_ASSERT_NULL(lobby.mind, "Spawning must detach the mind from the lobby mob.")
	TEST_ASSERT_EQUAL(mind.current, character, "Spawning must transfer the mind to the new character.")
	TEST_ASSERT(!character.has_status_effect(/datum/status_effect/spawn_triumph_refund), "Spawning must not show a refund before character setup.")
