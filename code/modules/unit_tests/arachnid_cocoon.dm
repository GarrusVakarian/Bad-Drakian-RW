/datum/unit_test/arachnid_cocoon_containment/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	patient.set_blood_volume(300)
	TEST_ASSERT(cocoon.enclose(patient), "An intact cocoon must accept one living patient.")
	TEST_ASSERT_EQUAL(patient.loc, cocoon, "The patient must actually be contained.")
	TEST_ASSERT(!cocoon.Exit(patient), "Ordinary movement must not bypass the escape action.")
	TEST_ASSERT(HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Containment must apply temporary compression.")
	patient.bleed(10)
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), 300, "Compression must prevent blood loss.")
	var/mob/living/carbon/human/consistent/second = allocate(/mob/living/carbon/human/consistent, center)
	TEST_ASSERT(!cocoon.enclose(second), "An occupied cocoon must reject a second person.")
	patient.forceMove(get_step(center, EAST))
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Teleporting out must immediately remove compression.")
	TEST_ASSERT_NULL(cocoon.occupant, "External movement must clear the patient reference.")
	TEST_ASSERT(cocoon.opened, "An externally vacated cocoon must become a spent shell.")
	patient.bleed(10)
	TEST_ASSERT(patient.get_blood_volume() < 300, "Normal bleeding must resume after release.")
	TEST_ASSERT(!cocoon.enclose(patient), "A spent shell must never be reusable.")

/datum/unit_test/arachnid_cocoon_treatment/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	var/datum/wound/slash/wound = new
	wound.apply_to_bodypart(chest)
	var/wound_bleeding = wound.bleed_rate
	patient.adjustBruteLoss(20)
	patient.adjustFireLoss(20)
	patient.adjustOxyLoss(20)
	patient.set_blood_volume(300)
	patient.bleedsuppress = TRUE
	patient.physiology.bleed_mod = 0.5
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(patient), "Wounded patient must be rescuable.")
	STOP_PROCESSING(SSobj, cocoon)
	var/brute = patient.getBruteLoss()
	var/burn = patient.getFireLoss()
	var/oxygen = patient.getOxyLoss()
	cocoon.next_treatment = world.time
	cocoon.process()
	TEST_ASSERT(patient.getBruteLoss() < brute && patient.getFireLoss() < burn, "Treatment must slowly heal brute and burns.")
	TEST_ASSERT(patient.getOxyLoss() < oxygen, "Treatment must support oxygen recovery.")
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), 302, "Blood recovery must use the deliberately slow rate.")
	TEST_ASSERT_EQUAL(wound.bleed_rate, wound_bleeding, "Compression must not cure or rewrite bleeding wounds.")
	cocoon.open_cocoon("snipped")
	TEST_ASSERT(patient.bleedsuppress, "Release must preserve another treatment's suppression flag.")
	TEST_ASSERT_EQUAL(patient.physiology.bleed_mod, 0.5, "Release must preserve independent bleeding modifiers.")
	TEST_ASSERT(wound in patient.get_wounds(), "Opening the cocoon must leave untreated wounds in place.")

/datum/unit_test/arachnid_cocoon_cleanup/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	patient.death()
	TEST_ASSERT_EQUAL(patient.loc, cocoon, "Death must leave the corpse inside.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Death must stop restorative compression.")
	var/blood = patient.get_blood_volume()
	cocoon.next_treatment = world.time
	cocoon.process()
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), blood, "A corpse must receive no healing.")
	cocoon.open_cocoon("snipped")
	TEST_ASSERT_EQUAL(patient.loc, center, "Cutting must release a corpse.")
	var/mob/living/carbon/human/consistent/other = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/removed = allocate(/obj/structure/spider/rescue_cocoon, center)
	removed.enclose(other)
	qdel(removed)
	TEST_ASSERT_EQUAL(other.loc, center, "Deleting a cocoon must release its occupant.")
	TEST_ASSERT(!HAS_TRAIT(other, TRAIT_SILK_COMPRESSION), "Deletion must remove only its temporary effect.")
	var/obj/structure/spider/rescue_cocoon/empty = allocate(/obj/structure/spider/rescue_cocoon, center)
	empty.enclose(other)
	qdel(other)
	TEST_ASSERT_NULL(empty.occupant, "Deleting the patient must not leave a stale reference.")

/datum/unit_test/arachnid_cocoon_opening/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	cocoon.take_damage(1000, BRUTE, "blunt", FALSE)
	TEST_ASSERT(!QDELETED(cocoon), "Breaking an intact cocoon must leave a spent shell.")
	TEST_ASSERT_EQUAL(cocoon.icon_state, "smashed", "Damage must use the smashed shell art.")
	TEST_ASSERT_EQUAL(patient.loc, center, "Breaking must release the patient.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Breaking must stop compression.")
	cocoon.take_damage(1000, BRUTE, "blunt", FALSE)
	TEST_ASSERT(QDELETED(cocoon), "A later damaging hit must remove the spent shell.")
	for(var/obj/item/natural/silk/silk in center)
		allocated += silk
	patient.set_species(/datum/species/arachnid)
	var/obj/structure/spider/rescue_cocoon/self_wrap = allocate(/obj/structure/spider/rescue_cocoon, center)
	self_wrap.enclose(patient)
	self_wrap.container_resist(patient)
	TEST_ASSERT_EQUAL(patient.loc, center, "An able Arachnid must escape immediately.")
	TEST_ASSERT_EQUAL(self_wrap.icon_state, "snipped", "An Arachnid's exit must leave a parted shell.")
	patient.STASTR = 10
	TEST_ASSERT_EQUAL(self_wrap.escape_time(patient), 30 SECONDS, "Baseline escape must be half rope time.")
	patient.STASTR = 12
	TEST_ASSERT_EQUAL(self_wrap.escape_time(patient), 24 SECONDS, "Escape must retain Strength scaling.")
	patient.STASTR = 15
	TEST_ASSERT_EQUAL(self_wrap.escape_time(patient), 15 SECONDS, "High Strength must retain half rope timing.")

/datum/unit_test/arachnid_cocoon_cast
	var/mob/living/patient
	var/cancel_cast = FALSE

/datum/unit_test/arachnid_cocoon_cast/proc/on_weave(mob/source)
	SIGNAL_HANDLER
	if(cancel_cast)
		addtimer(CALLBACK(src, PROC_REF(move_patient)), 1)

/datum/unit_test/arachnid_cocoon_cast/proc/move_patient()
	patient.forceMove(get_step(patient, EAST))

/datum/unit_test/arachnid_cocoon_cast/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/spell = locate() in weaver.mob_spell_list
	TEST_ASSERT(spell && (spell.action in weaver.actions), "Arachnids need their own cocoon button.")
	TEST_ASSERT_EQUAL(spell.charge_counter, 3, "The ability must start with three charges.")
	patient = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	RegisterSignal(weaver, COMSIG_DO_AFTER_BEGAN, PROC_REF(on_weave))
	cancel_cast = TRUE
	TEST_ASSERT(!spell.cast(list(patient), weaver), "A moving target must interrupt wrapping.")
	TEST_ASSERT_EQUAL(spell.charge_counter, 3, "Interrupted casts must not consume a charge.")
	TEST_ASSERT(!weaver.doing, "Interrupted casts must release the timed-action lock.")
	patient.forceMove(get_step(center, EAST))
	cancel_cast = FALSE
	TEST_ASSERT(spell.cast(list(patient), weaver), "A stationary adjacent target must be cocooned.")
	var/obj/structure/spider/rescue_cocoon/cocoon = patient.loc
	TEST_ASSERT(istype(cocoon), "Successful cast must contain the target.")
	allocated += cocoon
	TEST_ASSERT_EQUAL(spell.charge_counter, 2, "Successful wrapping must consume exactly one charge.")
	TEST_ASSERT_EQUAL(length(spell.charge_returns), 1, "Successful wrapping must schedule its own return.")
	cocoon.open_cocoon("snipped")
	TEST_ASSERT(spell.cast(list(weaver), weaver), "Self cocooning must use the same validated cast.")
	allocated += weaver.loc
	var/obj/structure/spider/rescue_cocoon/self_wrap = weaver.loc
	self_wrap.container_resist(weaver)
	TEST_ASSERT_EQUAL(weaver.loc, center, "Self-wrapped Arachnid must be able to exit.")
	weaver.set_species(/datum/species/human/northern)
	TEST_ASSERT(!(locate(/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon) in weaver.mob_spell_list), "Species loss must remove the racial ability.")

/datum/unit_test/arachnid_cocoon_charges/Run()
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/spell = allocate(/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon)
	spell.charge_counter = 0
	var/mob/living/carbon/human/consistent/user = allocate(/mob/living/carbon/human/consistent, run_loc_floor_bottom_left)
	TEST_ASSERT(!spell.charge_check(user), "An empty ability must reject casting with safe feedback.")
	spell.charge_counter = 3
	spell.weaving = TRUE
	TEST_ASSERT(!spell.charge_check(user), "A busy ability must reject reentrant casts with safe feedback.")
	spell.weaving = FALSE
	spell.charge_counter = 0
	spell.charge_returns = list(world.time + 5 MINUTES)
	spell.schedule_charge_return()
	var/timer_id = spell.recharge_timer
	TEST_ASSERT(timer_id && SStimer.timer_id_dict[timer_id], "Recharge must own a live timer.")
	spell.process()
	TEST_ASSERT_EQUAL(spell.charge_counter, 0, "Legacy fast processing must never restore a charge.")
	qdel(spell)
	TEST_ASSERT(!SStimer.timer_id_dict[timer_id], "Deleting the spell must cancel its pending timer.")

/datum/unit_test/arachnid_cocoon_healing_batch
	var/health_updates = 0

/datum/unit_test/arachnid_cocoon_healing_batch/proc/count_health_update()
	SIGNAL_HANDLER
	health_updates++

/datum/unit_test/arachnid_cocoon_healing_batch/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(patient), "Patient must be enclosed for treatment.")
	RegisterSignal(patient, COMSIG_LIVING_HEALTH_UPDATE, PROC_REF(count_health_update))
	cocoon.next_treatment = world.time
	cocoon.process()
	TEST_ASSERT_EQUAL(health_updates, 0, "A healthy patient should not have their health recalculated.")

	patient.adjustBruteLoss(10)
	patient.adjustFireLoss(10)
	patient.adjustOxyLoss(10)
	var/brute_before = patient.getBruteLoss()
	var/burn_before = patient.getFireLoss()
	var/oxy_before = patient.getOxyLoss()
	health_updates = 0
	cocoon.next_treatment = world.time
	cocoon.process()
	TEST_ASSERT_EQUAL(health_updates, 1, "Treating multiple damage types should update health once.")
	TEST_ASSERT(patient.getBruteLoss() < brute_before, "Treatment must heal brute damage.")
	TEST_ASSERT(patient.getFireLoss() < burn_before, "Treatment must heal burn damage.")
	TEST_ASSERT(patient.getOxyLoss() < oxy_before, "Treatment must heal oxygen damage.")

/datum/unit_test/arachnid_cocoon_npc_escape/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/retaliate/rogue/wolf/wolf = allocate(/mob/living/simple_animal/hostile/retaliate/rogue/wolf, center)
	wolf.STASTR = 20
	wolf.SetUnconscious(20 SECONDS, ignore_canstun = TRUE)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(wolf), "An unconscious NPC must still be eligible for rescue.")
	sleep(3 SECONDS)
	TEST_ASSERT_EQUAL(wolf.loc, cocoon, "An NPC must remain enclosed while unconscious.")
	wolf.SetUnconscious(0, ignore_canstun = TRUE)
	var/timeout = world.time + 5 SECONDS
	while(!cocoon.opened && world.time < timeout)
		sleep(world.tick_lag)
	TEST_ASSERT(cocoon.opened && wolf.loc == center, "A conscious Strength-20 NPC must escape without a Resist command.")

/datum/unit_test/arachnid_cocoon_revival/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/simple_animal/hostile/retaliate/rogue/wolf/wolf = allocate(/mob/living/simple_animal/hostile/retaliate/rogue/wolf, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(wolf), "The NPC must start enclosed.")
	wolf.adjustBruteLoss(wolf.maxHealth, forced = TRUE)
	TEST_ASSERT_EQUAL(wolf.stat, DEAD, "The NPC must die inside the cocoon.")
	TEST_ASSERT(!(cocoon in SSobj.processing), "A closed cocoon must stop processing after its occupant dies.")
	wolf.become_alive()
	TEST_ASSERT_EQUAL(wolf.stat, DEAD, "An NPC that is still mortally injured must die again.")
	TEST_ASSERT(!(cocoon in SSobj.processing), "An unsuccessful revival must leave the cocoon stopped.")
	TEST_ASSERT(!HAS_TRAIT(wolf, TRAIT_SILK_COMPRESSION), "An unsuccessful revival must leave compression off.")

	TEST_ASSERT(wolf.revive(full_heal = TRUE), "Healing must allow revival inside the closed cocoon.")
	TEST_ASSERT_EQUAL(wolf.loc, cocoon, "Revival must keep the NPC inside.")
	TEST_ASSERT(cocoon in SSobj.processing, "A successful revival must restart object processing.")
	TEST_ASSERT(HAS_TRAIT(wolf, TRAIT_SILK_COMPRESSION), "A successful revival must restore compression.")

	// Hold the timed-action lock long enough to observe treatment before the NPC escapes.
	wolf.STASTR = 20
	wolf.doing = TRUE
	wolf.adjustBruteLoss(10, forced = TRUE)
	var/brute_before = wolf.getBruteLoss()
	var/timeout = world.time + 6 SECONDS
	while(wolf.getBruteLoss() >= brute_before && world.time < timeout)
		sleep(world.tick_lag)
	TEST_ASSERT(wolf.getBruteLoss() < brute_before, "The object subsystem must resume healing the revived occupant.")
	TEST_ASSERT(!cocoon.struggling && wolf.loc == cocoon, "The busy occupant must remain enclosed during treatment.")
	wolf.doing = FALSE
	timeout = world.time + 6 SECONDS
	while(!cocoon.opened && world.time < timeout)
		sleep(world.tick_lag)
	TEST_ASSERT(cocoon.opened && wolf.loc == center, "The revived NPC must escape automatically when free to act.")
	TEST_ASSERT(!HAS_TRAIT(wolf, TRAIT_SILK_COMPRESSION), "Escape must clear the restored compression.")
	TEST_ASSERT(!(cocoon in SSobj.processing), "Escape must stop treatment again.")

/datum/unit_test/arachnid_cocoon_player_takeover
	var/datum/mind/test_mind

/datum/unit_test/arachnid_cocoon_player_takeover/Destroy()
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/arachnid_cocoon_player_takeover/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	patient.STASTR = 19
	patient.mind_initialize()
	test_mind = patient.mind
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(patient), "The character must be eligible for rescue.")
	var/timeout = world.time + 5 SECONDS
	while(!cocoon.struggling && world.time < timeout)
		sleep(world.tick_lag)
	TEST_ASSERT(cocoon.struggling, "The NPC must begin a Strength-based escape attempt.")
	TEST_ASSERT_EQUAL(patient.loc, cocoon, "A timed escape should leave the patient inside during the struggle.")
	test_mind.key = "CocoonTestPlayer"
	sleep(5 SECONDS)
	TEST_ASSERT(!cocoon.struggling && !patient.doing, "A player identity must cancel the automatic struggle.")
	TEST_ASSERT_EQUAL(patient.loc, cocoon, "A disconnected player character must stay enclosed until manually released.")
	cocoon.container_resist(patient)
	TEST_ASSERT(cocoon.opened && patient.loc == center, "Player-controlled Resist must remain available.")

/datum/unit_test/arachnid_cocoon_snipping/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/mob/living/carbon/human/consistent/rescuer = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/item/tool = allocate(/obj/item, center)
	rescuer.used_intent = allocate(/datum/intent/snip)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	TEST_ASSERT(cocoon.attacked_by(tool, rescuer), "Snipping an occupied cocoon must complete.")
	TEST_ASSERT(!QDELETED(cocoon) && cocoon.opened, "The first snip must leave an opened shell.")
	TEST_ASSERT_EQUAL(cocoon.icon_state, "snipped", "Cutting must use its own artwork.")
	TEST_ASSERT_EQUAL(patient.loc, center, "Cutting must release the occupant.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Cutting must remove compression.")
	TEST_ASSERT(cocoon.attacked_by(tool, rescuer), "A second snip must harvest the spent shell.")
	TEST_ASSERT(QDELETED(cocoon), "Harvesting must remove the spent shell.")
	var/yield = 0
	for(var/obj/item/natural/silk/silk in center)
		yield++
		allocated += silk
	TEST_ASSERT(yield >= 1 && yield <= 2, "Harvesting must match ordinary web snipping yield.")
	TEST_ASSERT(!rescuer.doing, "Snipping must release its timed-action lock.")

/datum/unit_test/arachnid_cocoon_cast_lifecycle
	var/recovery_delay = 20 SECONDS
	var/datum/mind/test_mind

/datum/unit_test/arachnid_cocoon_cast_lifecycle/Destroy()
	// Delete the test mind while its character still exists.
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/arachnid_cocoon_cast_lifecycle/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	weaver.mind_initialize()
	test_mind = weaver.mind
	// Isolate spell scheduling from survival needs during the unattended timer wait.
	weaver.notransform = TRUE
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/spell = locate() in weaver.mob_spell_list
	TEST_ASSERT_EQUAL(spell.charge_delay, 5 MINUTES, "Live recharge must take five minutes.")
	spell.charge_delay = recovery_delay
	TEST_ASSERT(spell.cast_check(FALSE, weaver), "Framework must permit a fresh cast.")
	weaver.doing = TRUE
	TEST_ASSERT(!spell.perform(list(patient), user = weaver), "A busy caster must fail wrapping through the full framework.")
	weaver.doing = FALSE
	spell.revert_cast(weaver)
	TEST_ASSERT_EQUAL(spell.charge_counter, 3, "A failed framework cast must neither spend nor refund an unreserved charge.")
	TEST_ASSERT_EQUAL(length(spell.charge_returns), 0, "Failed casts must not schedule a recharge.")
	TEST_ASSERT(!spell.weaving && spell.action.IsAvailable(), "Failed casting must leave the ability usable.")
	var/list/deadlines = list()
	for(var/use in 1 to 3)
		TEST_ASSERT(spell.cast_check(FALSE, weaver), "Framework cast_check must accept remaining charges.")
		TEST_ASSERT(!(spell in SSfastprocess.processing), "Targeting must leave recharge to the timer.")
		TEST_ASSERT(spell.perform(list(patient), user = weaver), "Full framework casting must succeed.")
		var/obj/structure/spider/rescue_cocoon/cocoon = patient.loc
		TEST_ASSERT(istype(cocoon), "Full casting must create a cocoon.")
		allocated += cocoon
		cocoon.open_cocoon("snipped")
		TEST_ASSERT(!(spell in SSfastprocess.processing), "Casting must leave recharge to the timer.")
		TEST_ASSERT_EQUAL(spell.charge_counter, 3 - use, "Each full cast must spend exactly one charge.")
		TEST_ASSERT_EQUAL(length(spell.charge_returns), use, "Each cast must add its own deadline.")
		TEST_ASSERT_EQUAL(spell.charge_returns[use], world.time + recovery_delay, "A charge deadline must start at successful enclosure.")
		deadlines += spell.charge_returns[use]
		TEST_ASSERT_EQUAL(spell.action.IsAvailable(), use < 3, "Button must remain usable until all three uses are spent.")
	for(var/charge in 1 to length(deadlines))
		var/deadline = deadlines[charge]
		while(world.time < deadline)
			TEST_ASSERT_EQUAL(spell.charge_counter, charge - 1, "A charge must never come back before its deadline.")
			sleep(world.tick_lag)
		var/timeout = deadline + 2 SECONDS
		while(spell.charge_counter < charge && world.time < timeout)
			sleep(world.tick_lag)
		TEST_ASSERT_EQUAL(spell.charge_counter, charge, "Each deadline must return exactly one charge.")
		TEST_ASSERT_EQUAL(length(spell.charge_returns), 3 - charge, "Later casts must keep their deadlines.")
	TEST_ASSERT(spell.action.IsAvailable(), "Button must become usable after live recovery.")
	TEST_ASSERT(!spell.recharge_timer, "Full recovery must clear the timer.")

/datum/unit_test/arachnid_cocoon_other_arachnid
	var/datum/mind/test_mind

/datum/unit_test/arachnid_cocoon_other_arachnid/Destroy()
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/arachnid_cocoon_other_arachnid/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	weaver.mind_initialize()
	test_mind = weaver.mind
	weaver.notransform = TRUE
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	patient.set_species(/datum/species/arachnid)
	patient.notransform = TRUE
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/spell = locate() in weaver.mob_spell_list
	TEST_ASSERT(spell.cast_check(FALSE, weaver), "The separate Arachnid caster must be eligible.")
	TEST_ASSERT(spell.perform(list(patient), user = weaver), "One Arachnid must be able to cocoon another.")
	var/obj/structure/spider/rescue_cocoon/cocoon = patient.loc
	TEST_ASSERT(istype(cocoon), "The recipient must be in the player rescue cocoon.")
	allocated += cocoon
	TEST_ASSERT(isarachnid(patient), "Wrapping must preserve the other Arachnid's species.")
	var/start = world.time
	patient.execute_resist()
	TEST_ASSERT_EQUAL(world.time, start, "The actual Resist command must not start a timed struggle for another Arachnid.")
	TEST_ASSERT_EQUAL(patient.loc, get_step(center, EAST), "The recipient must be released on its own original tile.")
	TEST_ASSERT(cocoon.opened, "The instant exit must leave an opened shell.")
	TEST_ASSERT(!patient.doing, "Instant escape must not leave a timed-action lock.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Instant escape must remove treatment from the recipient.")

/datum/unit_test/arachnid_cocoon_fire_entry/Run()
	var/turf/center = run_loc_floor_bottom_left
	for(var/fire_type in list(/datum/status_effect/fire_handler/fire_stacks, /datum/status_effect/fire_handler/fire_stacks/divine, /datum/status_effect/fire_handler/fire_stacks/sunder, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
		var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
		patient.adjust_fire_stacks(5, fire_type)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(patient.on_fire, "The test patient must actually be burning before wrapping.")
		var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
		TEST_ASSERT(cocoon.enclose(patient), "A burning patient must be rescuable.")
		TEST_ASSERT(!patient.on_fire, "Completed silk must immediately extinguish the occupant.")
		TEST_ASSERT(!patient.has_status_effect(fire_type), "Extinguishing must remove the real fire effect, not just its cached flag.")
		TEST_ASSERT(!(cocoon.resistance_flags & FIRE_PROOF), "Smothering the occupant must not make silk fireproof.")
		cocoon.open_cocoon("snipped")
		patient.adjust_fire_stacks(5)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(patient.on_fire, "A released patient must not retain fire immunity.")
		patient.extinguish_mob()
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/spell = locate() in weaver.mob_spell_list
	spell.weave_time = 0
	weaver.adjust_fire_stacks(5)
	weaver.ignite_mob(TRUE)
	TEST_ASSERT(spell.cast(list(weaver), weaver), "An Arachnid must be able to complete a self-wrap while burning.")
	var/obj/structure/spider/rescue_cocoon/self_wrap = weaver.loc
	allocated += self_wrap
	TEST_ASSERT(istype(self_wrap) && !weaver.on_fire, "Completed self-wrapping must smother the caster's flames.")

/datum/unit_test/arachnid_cocoon_fire_reignition/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	var/timeout = world.time + 1 SECONDS
	while(patient.on_fire && world.time < timeout)
		sleep(world.tick_lag)
	TEST_ASSERT(!patient.on_fire, "Ignition while enclosed must be smothered after the ignition callback finishes.")
	cocoon.open_cocoon("snipped")
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	stoplag(1)
	TEST_ASSERT(patient.on_fire, "Opening must unregister automatic smothering.")
	patient.extinguish_mob()
	var/obj/structure/spider/rescue_cocoon/moved = allocate(/obj/structure/spider/rescue_cocoon, center)
	moved.enclose(patient)
	patient.forceMove(get_step(center, EAST))
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	stoplag(1)
	TEST_ASSERT(patient.on_fire, "Forced exit must unregister automatic smothering.")
	patient.extinguish_mob()
	var/obj/structure/spider/rescue_cocoon/deleted = allocate(/obj/structure/spider/rescue_cocoon, get_turf(patient))
	deleted.enclose(patient)
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	qdel(deleted)
	stoplag(1)
	TEST_ASSERT(patient.on_fire, "A queued callback must not extinguish someone after their cocoon is deleted.")
	patient.extinguish_mob()

/datum/unit_test/arachnid_cocoon_fire_exception/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	ADD_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(!cocoon.enclose(patient), "Unextinguishable fire must not be silently overridden.")
	TEST_ASSERT_EQUAL(patient.loc, center, "A patient whose flames cannot be smothered must not remain trapped.")
	TEST_ASSERT(patient.on_fire, "The existing everlasting-fire rule must be preserved.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Failed containment must leave no treatment effect.")
	REMOVE_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.extinguish_mob()
	var/obj/structure/spider/rescue_cocoon/reignited = allocate(/obj/structure/spider/rescue_cocoon, center)
	reignited.enclose(patient)
	ADD_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	var/timeout = world.time + 1 SECONDS
	while(!reignited.opened && world.time < timeout)
		sleep(world.tick_lag)
	TEST_ASSERT_EQUAL(patient.loc, center, "Unsmotherable ignition inside must release the patient.")
	TEST_ASSERT(reignited.opened, "Unsmotherable ignition must open the silk.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Emergency opening must clean up treatment.")
	REMOVE_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.extinguish_mob()

/datum/unit_test/arachnid_cocoon_spider_speak/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	patient.notransform = TRUE
	TEST_ASSERT(!is_species(patient, /datum/species/arachnid), "Spider Speak must work for a non-Arachnid.")
	patient.apply_status_effect(/datum/status_effect/buff/spider_speak)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(patient), "The blessed patient must be enclosed.")
	var/start = world.time
	patient.resist()
	TEST_ASSERT_EQUAL(world.time, start, "Active Spider Speak must permit instant escape through Resist.")
	TEST_ASSERT_EQUAL(patient.loc, center, "Spider Speak must release the patient onto the cocoon tile.")
	TEST_ASSERT(cocoon.opened && !patient.doing, "Instant exit must open the shell without a timed-action lock.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Instant exit must remove cocoon treatment.")
	var/obj/structure/spider/rescue_cocoon/second = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(second.enclose(patient), "The patient must be able to enter a second cocoon.")
	patient.stat = UNCONSCIOUS
	second.container_resist(patient)
	TEST_ASSERT_EQUAL(patient.loc, second, "Spider Speak must not let an unconscious patient escape.")
	patient.stat = CONSCIOUS
	patient.remove_status_effect(/datum/status_effect/buff/spider_speak)
	patient.STASTR = 19
	start = world.time
	second.container_resist(patient)
	TEST_ASSERT(world.time >= start + 2 SECONDS, "Removing Spider Speak must restore the ordinary Strength-scaled struggle.")
	TEST_ASSERT_EQUAL(patient.loc, center, "The ordinary struggle must still release the patient.")
	TEST_ASSERT(!patient.doing && !second.struggling, "Completed ordinary escape must clear its action locks.")
