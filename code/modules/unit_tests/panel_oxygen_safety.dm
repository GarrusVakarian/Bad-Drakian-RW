/mob/living/carbon/human/consistent/panel_oxygen_test
	var/panel_consent = TRUE
	var/extreme_panel_consent = TRUE

/mob/living/carbon/human/consistent/panel_oxygen_test/erp_panel_enabled()
	return panel_consent

/mob/living/carbon/human/consistent/panel_oxygen_test/erp_panel_extreme_enabled()
	return extreme_panel_consent

/datum/unit_test/panel_oxygen_safety/Run()
	var/mob/living/carbon/human/consistent/panel_oxygen_test/actor = allocate(/mob/living/carbon/human/consistent/panel_oxygen_test)
	var/mob/living/carbon/human/consistent/panel_oxygen_test/recipient = allocate(/mob/living/carbon/human/consistent/panel_oxygen_test)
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
	controller.desire_stop = FALSE
	controller.panel_action_session++
	actor.swap_rmb_intent(/datum/rmb_intent/strong)
	controller.force = SEX_FORCE_LUDICROUS
	recipient.setOxyLoss(0)
	var/original_multiplier = CONFIG_GET(number/damage_multiplier)
	var/original_oxygen_modifier = recipient.physiology.oxy_mod
	var/original_species_armor = recipient.dna.species.armor
	CONFIG_SET(number/damage_multiplier, 2)
	recipient.physiology.oxy_mod = 2
	recipient.dna.species.armor = 25
	recipient.adjust_panel_oxygen_loss(300, controller, use_damage_event = TRUE)
	var/capped_oxygen = recipient.getOxyLoss()
	CONFIG_SET(number/damage_multiplier, original_multiplier)
	recipient.physiology.oxy_mod = original_oxygen_modifier
	recipient.dna.species.armor = original_species_armor
	TEST_ASSERT_EQUAL(capped_oxygen, recipient.maxHealth + 50, "Extreme damage must stop at -50 after global, armor, and physiology scaling")
	TEST_ASSERT_EQUAL(recipient.health, -50, "The extreme oxygen event should do no more than the allowed damage")
	TEST_ASSERT(recipient.stat != DEAD, "The extreme oxygen event must leave the recipient alive")
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "An active extreme hit should maintain the hold")
	recipient.extreme_panel_consent = FALSE
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "Revoking extreme consent should release an extreme-only hold")
	recipient.extreme_panel_consent = TRUE
	recipient.setOxyLoss(0)
	recipient.adjust_panel_oxygen_loss(300, controller, use_damage_event = TRUE)
	controller.force = SEX_FORCE_HIGH
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "Lowering the force below the extreme hit's setting should release the hold")

	controller.force = SEX_FORCE_LUDICROUS
	recipient.setOxyLoss(0)
	recipient.adjust_panel_oxygen_loss(300, controller, use_damage_event = TRUE)
	var/mob/living/carbon/human/consistent/panel_oxygen_test/second_actor = allocate(/mob/living/carbon/human/consistent/panel_oxygen_test)
	var/datum/sex_controller/second = second_actor.sexcon
	second.target = recipient
	second.current_action = controller.current_action
	second.panel_action_deadline = controller.panel_action_deadline
	second.force = SEX_FORCE_HIGH
	second.perform_deepthroat_oxyloss(recipient, 0.5)
	controller.try_stop_current_action()
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "A second action's blocked hit at the cap should maintain the existing hold")
	recipient.panel_consent = FALSE
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "Turning off panel interactions should release all holds immediately")
	recipient.panel_consent = TRUE
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "Turning interactions back on must not restore a discarded hold")

	recipient.setOxyLoss(crit_oxygen)
	second.perform_deepthroat_oxyloss(recipient, 0.5)
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "A new qualifying pulse can establish a new hold")
	recipient.adjustOxyLoss(-recipient.getOxyLoss())
	TEST_ASSERT_EQUAL(recipient.stat, CONSCIOUS, "Active treatment should wake the recipient during an action")
	// Apply external oxygen damage immediately, without a passive tick between the two updates.
	recipient.adjustOxyLoss(crit_oxygen + 1)
	TEST_ASSERT(recipient.InCritical(), "The recipient should enter crit from the external damage")
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "External damage must not revive a hold after treatment")

	recipient.setOxyLoss(crit_oxygen)
	second.perform_deepthroat_oxyloss(recipient, 0.5)
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "A fresh pulse should establish the hold before fireplace healing")
	var/datum/status_effect/buff/campfire/warming = recipient.apply_status_effect(/datum/status_effect/buff/campfire)
	TEST_ASSERT(istype(warming), "Bed rest by a fireplace should provide the campfire healing buff")
	var/health_before_warming = recipient.health
	warming.tick()
	TEST_ASSERT(recipient.getOxyLoss() < crit_oxygen, "The fireplace should heal oxygen loss below the crit cutoff")
	TEST_ASSERT_EQUAL(recipient.health, health_before_warming, "The fireplace buff must still defer the health update")
	TEST_ASSERT(!length(recipient.sexcon.panel_oxygen_crit_sessions), "Deferred fireplace healing should clear the hold on the same tick")
	recipient.adjustOxyLoss(2)
	TEST_ASSERT(recipient.InCritical(), "External oxygen damage should put the recipient back in crit")
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "External damage must not revive a hold after fireplace healing")
	qdel(warming)

	second.perform_deepthroat_oxyloss(recipient, 0.5)
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "The hold should exist before setting oxygen loss directly")
	recipient.setOxyLoss(0, updating_health = FALSE)
	TEST_ASSERT(!length(recipient.sexcon.panel_oxygen_crit_sessions), "A deferred oxygen reset should also clear the hold")
	recipient.adjustOxyLoss(crit_oxygen + 1)
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "External damage must not restore the hold after a deferred oxygen reset")

	second.perform_deepthroat_oxyloss(recipient, 0.5)
	second.panel_action_deadline = world.time
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "An expired action should release the hold")
	second.panel_action_deadline = world.time + action_delay + SEX_ACTION_PROGRESS_GRACE
	second.perform_deepthroat_oxyloss(recipient, 0.5)
	TEST_ASSERT(recipient.holds_panel_oxygen_crit(), "A valid action should reacquire the hold only after a new pulse")
	second.set_target(actor)
	TEST_ASSERT(!recipient.holds_panel_oxygen_crit(), "Switching targets should release the previous recipient")

	recipient.setOxyLoss(0)
	var/list/original_species_traits = recipient.dna.species.species_traits
	recipient.dna.species.species_traits = original_species_traits | list(NOBLOOD)
	recipient.adjust_panel_oxygen_loss(300, second, use_damage_event = TRUE)
	recipient.dna.species.species_traits = original_species_traits
	TEST_ASSERT_EQUAL(recipient.getOxyLoss(), 0, "Bloodless bodies cannot recover passively and must skip panel oxygen damage")
	ADD_TRAIT(recipient, TRAIT_BLOODLOSS_IMMUNE, TRAIT_SOURCE_UNIT_TESTS)
	recipient.adjust_panel_oxygen_loss(300, second, use_damage_event = TRUE)
	REMOVE_TRAIT(recipient, TRAIT_BLOODLOSS_IMMUNE, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT_EQUAL(recipient.getOxyLoss(), 0, "Blood-loss immune bodies also skip normal passive oxygen recovery")

	recipient.setOxyLoss(recipient.maxHealth + 60)
	recipient.adjust_panel_oxygen_loss(300, controller, use_damage_event = TRUE)
	TEST_ASSERT_EQUAL(recipient.getOxyLoss(), recipient.maxHealth + 60, "The cap must never heal existing damage")
	recipient.adjustOxyLoss(300)
	TEST_ASSERT_EQUAL(recipient.stat, DEAD, "Oxygen damage from outside the panel must still be lethal")
