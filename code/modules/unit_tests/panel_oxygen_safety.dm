/datum/unit_test/panel_oxygen_safety/Run()
	var/mob/living/carbon/human/actor = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human/consistent)
	var/datum/sex_controller/controller = actor.sexcon
	controller.target = recipient
	controller.current_action = /datum/sex_action/footsmother
	controller.speed = SEX_SPEED_MIN
	controller.force = SEX_FORCE_HIGH
	var/datum/sex_action/action = SEX_ACTION(controller.current_action)
	TEST_ASSERT_NOTNULL(action, "The slow oxygen action must exist")
	var/action_delay = action.do_time / controller.get_speed_multiplier()
	ADD_TRAIT(recipient, TRAIT_PANEL_OXYGEN_SAFETY, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(recipient, TRAIT_RESILIENT_LOVER, TRAIT_SOURCE_UNIT_TESTS)

	var/crit_oxygen = recipient.maxHealth - HEALTH_THRESHOLD_FULLCRIT
	// The incoming weak pulse reaches crit after the same rounding used for health.
	recipient.setOxyLoss(crit_oxygen - 0.18)
	controller.panel_action_deadline = world.time + action_delay + SEX_ACTION_PROGRESS_GRACE
	controller.perform_deepthroat_oxyloss(recipient, 0.5)
	TEST_ASSERT(recipient.InCritical(), "The weakest damaging pulse with Resilient Lover should cross into crit")
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "A qualifying panel session should maintain crit")
	for(var/pulse in 1 to 6)
		// Run normal recovery between pulses at the slow action cadence, rounded up to whole mob ticks.
		for(var/tick in 1 to CEILING(action_delay / SSmobs.wait, 1))
			recipient.handle_blood()
			recipient.handle_critical_oxygen_loss()
			TEST_ASSERT(recipient.InCritical(), "Passive recovery must not make crit flicker between pulses")
		controller.perform_deepthroat_oxyloss(recipient, 0.5)
		TEST_ASSERT(recipient.stat != DEAD, "The ongoing action must not kill the protected recipient")
	TEST_ASSERT(recipient.getOxyLoss() < crit_oxygen + 5, "The hold must not add oxygen damage of its own")

	controller.try_stop_current_action()
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "A stop request must release the hold immediately")
	var/oxygen_before = recipient.getOxyLoss()
	recipient.handle_blood()
	recipient.handle_critical_oxygen_loss()
	TEST_ASSERT(recipient.getOxyLoss() < oxygen_before, "Normal oxygen recovery must resume on the first tick")
	for(var/tick in 1 to 80)
		recipient.handle_blood()
		recipient.handle_critical_oxygen_loss()
	TEST_ASSERT_EQUAL(recipient.getOxyLoss(), 0, "Passive recovery should clear the remaining oxygen damage")
	TEST_ASSERT_EQUAL(recipient.stat, CONSCIOUS, "The recipient should wake through normal recovery")

	REMOVE_TRAIT(recipient, TRAIT_RESILIENT_LOVER, TRAIT_SOURCE_UNIT_TESTS)
	recipient.setOxyLoss(0)
	var/original_multiplier = CONFIG_GET(number/damage_multiplier)
	CONFIG_SET(number/damage_multiplier, 2)
	recipient.adjust_panel_oxygen_loss(300, controller, use_damage_event = TRUE)
	var/capped_oxygen = recipient.getOxyLoss()
	CONFIG_SET(number/damage_multiplier, original_multiplier)
	TEST_ASSERT_EQUAL(capped_oxygen, recipient.maxHealth + 50, "Extreme damage must stop at -50 after global scaling")
	TEST_ASSERT_EQUAL(recipient.health, -50, "The extreme oxygen event should do no more than the allowed damage")
	TEST_ASSERT(recipient.stat != DEAD, "The extreme oxygen event must leave the recipient alive")
	recipient.setOxyLoss(recipient.maxHealth + 60)
	recipient.adjust_panel_oxygen_loss(300, controller, use_damage_event = TRUE)
	TEST_ASSERT_EQUAL(recipient.getOxyLoss(), recipient.maxHealth + 60, "The cap must never heal existing damage")
	recipient.adjustOxyLoss(300)
	TEST_ASSERT_EQUAL(recipient.stat, DEAD, "Oxygen damage from outside the panel must still be lethal")
