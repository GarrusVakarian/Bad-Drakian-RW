/datum/unit_test/arachnid_weaving/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	var/list/expected_types = list(/obj/effect/proc_holder/spell/self/spin_web, /obj/effect/proc_holder/spell/self/spin_silk_bed, /obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon)
	var/list/weaving_actions = list()
	for(var/obj/effect/proc_holder/spell/option as anything in weaver.mob_spell_list)
		if(!istype(option, /obj/effect/proc_holder/spell/self/spin_web) && !istype(option, /obj/effect/proc_holder/spell/self/spin_silk_bed) && !istype(option, /obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon))
			continue
		TEST_ASSERT(option.type in expected_types, "Only the retained web, bed and cocoon abilities should be granted.")
		TEST_ASSERT_EQUAL(option.action.owner, weaver, "Each ability must retain its owner.")
		TEST_ASSERT(option.action in weaver.actions, "Every retained ability must have a visible button.")
		TEST_ASSERT_EQUAL(option.action.button_icon_state, option.overlay_state, "The button must use the weaving artwork.")
		TEST_ASSERT(icon_exists(option.action.icon_icon, option.action.button_icon_state), "Retained ability button art is missing.")
		weaving_actions += option.action
	TEST_ASSERT_EQUAL(length(weaving_actions), 3, "Arachnids must have three retained weaving abilities.")
	var/obj/effect/proc_holder/spell/self/spin_web/web_spell = locate() in weaver.mob_spell_list
	var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell = locate() in weaver.mob_spell_list
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/cocoon_spell = locate() in weaver.mob_spell_list
	web_spell.charge_counter = 0
	TEST_ASSERT(!web_spell.action.IsAvailable(), "A cooling-down web button must be unavailable.")
	TEST_ASSERT_EQUAL(web_spell.charge_counter, 0, "Checking readiness must not refund a cooldown.")
	TEST_ASSERT_EQUAL(bed_spell.charge_counter, bed_spell.recharge_time, "Web cooldown must not consume bed cooldown.")
	TEST_ASSERT_EQUAL(cocoon_spell.charge_counter, 3, "Web cooldown must not consume cocoon charges.")
	var/datum/species/arachnid/species = weaver.dna.species
	species.remove_web_spells(weaver)
	for(var/obj/effect/proc_holder/spell/spell in list(web_spell, bed_spell, cocoon_spell))
		TEST_ASSERT(!(spell in weaver.mob_spell_list), "Removing weaving must remove every retained spell.")
	for(var/datum/action/action as anything in weaving_actions)
		TEST_ASSERT(!(action in weaver.actions), "Removing weaving must remove every retained ability button.")

/datum/unit_test/arachnid_weaving_cast/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	var/obj/effect/proc_holder/spell/self/spin_web/spell = locate() in weaver.mob_spell_list
	var/start_stamina = weaver.stamina
	weaver.doing = TRUE
	TEST_ASSERT(!spell.cast(weaver), "A busy weaver must not start another weaving action.")
	weaver.doing = FALSE
	TEST_ASSERT_EQUAL(weaver.stamina, start_stamina, "Interrupted weaving must not spend stamina.")
	TEST_ASSERT(!(locate(/obj/structure/spider/stickyweb) in center), "Interrupted weaving must not place webbing.")
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	TEST_ASSERT(spell.cast(weaver), "A valid continuous weave must complete.")
	var/obj/structure/spider/stickyweb/thick/web = locate() in center
	TEST_ASSERT(web, "Completed continuous weaving must create dense webbing.")
	allocated += web
	TEST_ASSERT(!spell.can_place(center), "Existing dense webbing must reject overlapping placement.")
	var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell = locate() in weaver.mob_spell_list
	TEST_ASSERT(!bed_spell.can_place(center), "Existing webbing must prevent placing a silk bed over it.")
	qdel(web)
	weaver.stamina = weaver.max_stamina
	REMOVE_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	TEST_ASSERT(!spell.cast(weaver), "Exhausted weavers must not begin weaving.")
	TEST_ASSERT(!(locate(/obj/structure/spider/stickyweb) in center), "Exhaustion must not produce webbing.")

/datum/unit_test/arachnid_weaving_upgrades/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	var/obj/effect/proc_holder/spell/self/spin_web/web_spell = locate() in weaver.mob_spell_list
	TEST_ASSERT_EQUAL(web_spell.type, /obj/effect/proc_holder/spell/self/spin_web, "The ordinary web choice must be available.")
	TEST_ASSERT(web_spell.cast(weaver), "A continuous ordinary weave must succeed.")
	var/obj/structure/spider/stickyweb/thick/dense = locate() in center
	TEST_ASSERT(dense && dense.opacity, "An uninterrupted cast must finish as dense webbing.")
	allocated += dense
	TEST_ASSERT(!(locate(/obj/structure/spider/stickyweb/thin) in center), "Reinforcement must replace its thin web.")
	TEST_ASSERT(!web_spell.can_place(center), "Dense webbing must reject further weaving.")
	qdel(dense)
	var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell = locate() in weaver.mob_spell_list
	TEST_ASSERT(bed_spell.cast(weaver), "First bed weave must succeed.")
	var/obj/structure/bed/rogue/silk/bed = locate() in center
	TEST_ASSERT(bed && !bed.upgraded, "First weave must create unfinished floor silk.")
	allocated += bed
	TEST_ASSERT(bed_spell.can_place(center), "Unfinished bedding must accept a second cast.")
	TEST_ASSERT(bed_spell.cast(weaver), "Second bed weave must add the overhead veil.")
	TEST_ASSERT_EQUAL(locate(/obj/structure/bed/rogue/silk) in center, bed, "Upgrade must preserve the original bed object.")
	TEST_ASSERT(bed.upgraded && bed.sleepy == 3, "Second weave must grant ordinary-bed comfort.")
	TEST_ASSERT(!bed_spell.can_place(center), "Finished bedding must reject a third weave.")

/datum/unit_test/arachnid_web_chain
	var/passes_started = 0
	var/cancel_mode
	var/cooldown_held = FALSE
	var/obj/effect/proc_holder/spell/self/spin_web/web_spell

/datum/unit_test/arachnid_web_chain/proc/on_pass_started(mob/source)
	SIGNAL_HANDLER
	passes_started++
	if(passes_started == 2)
		cooldown_held = web_spell.charge_counter == 0
		addtimer(CALLBACK(src, PROC_REF(interrupt_chain), source, get_turf(source)), 1)

/datum/unit_test/arachnid_web_chain/proc/interrupt_chain(mob/source, turf/start)
	switch(cancel_mode)
		if("move")
			source.forceMove(get_step(start, EAST))
		if("cancel")
			source.doing = FALSE
		if("delete")
			var/obj/structure/spider/stickyweb/web = locate() in start
			qdel(web)

/datum/unit_test/arachnid_web_chain/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	web_spell = locate() in weaver.mob_spell_list
	RegisterSignal(weaver, COMSIG_DO_AFTER_BEGAN, PROC_REF(on_pass_started))
	cancel_mode = "move"
	TEST_ASSERT(web_spell.cast(weaver), "Moving during the second pass must retain a successful first pass.")
	var/obj/structure/spider/stickyweb/thin/thin = locate() in center
	TEST_ASSERT(thin, "Movement must leave the first thin web intact.")
	allocated += thin
	TEST_ASSERT(cooldown_held, "Cooldown must not progress during the initial weaving pass.")
	TEST_ASSERT_EQUAL(web_spell.charge_counter, 0, "Cooldown must begin from zero after the chain ends.")
	TEST_ASSERT(!weaver.doing, "Interrupting reinforcement must release the timed-action state.")
	web_spell.start_recharge()
	TEST_ASSERT_EQUAL(web_spell.charge_counter, web_spell.recharge_time / 2, "Thin-only weaving must refund half the adjusted cooldown after weaving ends.")
	weaver.forceMove(center)
	passes_started = 0
	cancel_mode = null
	TEST_ASSERT(web_spell.cast(weaver), "An existing thin web must still accept reinforcement later.")
	TEST_ASSERT_EQUAL(passes_started, 1, "Resuming thin webbing must take only the remaining dense pass.")
	var/obj/structure/spider/stickyweb/thick/dense = locate() in center
	TEST_ASSERT(dense, "Resuming must create dense webbing.")
	web_spell.start_recharge()
	TEST_ASSERT_EQUAL(web_spell.charge_counter, 0, "Reinforcing an existing thin web must retain the normal cooldown.")
	allocated += dense
	qdel(dense)
	for(var/mode in list("cancel", "delete"))
		passes_started = 0
		cancel_mode = mode
		TEST_ASSERT(web_spell.cast(weaver), "An interrupted reinforcement must preserve first-pass success.")
		TEST_ASSERT(!weaver.doing, "Cancellation must release timed-action state.")
		TEST_ASSERT_EQUAL(web_spell.charge_counter, 0, "Recharge must remain held until weaving ends.")
		web_spell.start_recharge()
		TEST_ASSERT_EQUAL(web_spell.charge_counter, web_spell.recharge_time / 2, "Completing only the thin pass must halve the adjusted cooldown.")
		thin = locate() in center
		if(mode == "cancel")
			TEST_ASSERT(thin, "Canceling must leave thin webbing intact.")
			allocated += thin
			qdel(thin)
		else
			TEST_ASSERT(!(locate(/obj/structure/spider/stickyweb) in center), "A deleted foundation must not be recreated by reinforcement.")
	UnregisterSignal(weaver, COMSIG_DO_AFTER_BEGAN)

/datum/unit_test/arachnid_web_chain/cooldown
	/// Mind used for full casting and button-availability checks.
	var/datum/mind/test_mind

/datum/unit_test/arachnid_web_chain/cooldown/Destroy()
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/arachnid_web_chain/cooldown/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	weaver.mind_initialize()
	test_mind = weaver.mind
	weaver.notransform = TRUE
	weaver.STAINT = 10
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	web_spell = locate() in weaver.mob_spell_list
	web_spell.spin_time = 3
	RegisterSignal(weaver, COMSIG_DO_AFTER_BEGAN, PROC_REF(on_pass_started))
	cancel_mode = "cancel"
	TEST_ASSERT(web_spell.cast_check(FALSE, weaver), "Framework must allow a fresh web cast.")
	TEST_ASSERT(web_spell.perform(null, user = weaver), "A thin-only cast must succeed through the full spell framework.")
	var/obj/structure/spider/stickyweb/thin/thin = locate() in center
	TEST_ASSERT(thin && cooldown_held, "The first pass must leave a thin web and hold recharge during weaving.")
	allocated += thin
	TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, 15 SECONDS, "Thin-only weaving must leave a fifteen-second base cooldown.")
	TEST_ASSERT(!web_spell.halve_next_cooldown, "The cooldown refund must be consumed once.")
	TEST_ASSERT(web_spell in SSfastprocess.processing, "Partial casting must resume the actual recharge subsystem.")
	TEST_ASSERT(!web_spell.action.IsAvailable(), "The button must remain unavailable during the shortened cooldown.")
	sleep(14 SECONDS)
	TEST_ASSERT(!web_spell.action.IsAvailable(), "Thin-only weaving must not recover before fifteen seconds.")
	sleep(2 SECONDS)
	TEST_ASSERT(web_spell.action.IsAvailable(), "The actual subsystem must restore thin-only weaving after fifteen seconds.")
	passes_started = 0
	cancel_mode = null
	TEST_ASSERT(web_spell.cast_check(FALSE, weaver), "The recovered ability must permit reinforcement.")
	TEST_ASSERT(web_spell.perform(null, user = weaver), "Existing thin webbing must reinforce through the framework.")
	var/obj/structure/spider/stickyweb/thick/dense = locate() in center
	TEST_ASSERT(dense, "Reinforcement must produce dense silk.")
	allocated += dense
	TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, 30 SECONDS, "Reinforcement must not inherit the earlier partial refund.")
	sleep(16 SECONDS)
	TEST_ASSERT(!web_spell.action.IsAvailable(), "Dense weaving must still be cooling down after fifteen seconds.")
	sleep(15 SECONDS)
	TEST_ASSERT(web_spell.action.IsAvailable(), "Dense weaving must recover through the normal thirty-second cooldown.")
	qdel(dense)
	passes_started = 0
	TEST_ASSERT(web_spell.cast_check(FALSE, weaver), "A recovered full weave must be available.")
	TEST_ASSERT(web_spell.perform(null, user = weaver), "Both passes must complete through the framework.")
	dense = locate() in center
	TEST_ASSERT(dense, "Completing both passes must create dense webbing.")
	allocated += dense
	TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, 30 SECONDS, "Completing both passes must keep the normal cooldown.")
	qdel(dense)
	web_spell.finish_recharge()
	weaver.doing = TRUE
	TEST_ASSERT(web_spell.cast_check(FALSE, weaver), "Failed construction must still pass through framework reservation.")
	TEST_ASSERT(!web_spell.perform(null, user = weaver), "A busy caster must not complete a first pass.")
	weaver.doing = FALSE
	TEST_ASSERT(web_spell.action.IsAvailable(), "An attempt that creates no web must remain fully refunded.")
	for(var/hasted in list(FALSE, TRUE))
		web_spell.finish_recharge()
		weaver.STAINT = 12
		if(hasted)
			ADD_TRAIT(weaver, TRAIT_LEYLINE_HASTE, TRAIT_GENERIC)
		passes_started = 0
		cancel_mode = "cancel"
		TEST_ASSERT(web_spell.cast_check(FALSE, weaver), "Adjusted casting must reserve normally.")
		TEST_ASSERT(web_spell.perform(null, user = weaver), "Adjusted partial weaving must complete its first pass.")
		thin = locate() in center
		TEST_ASSERT(thin, "Adjusted partial weaving must leave thin silk.")
		allocated += thin
		TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, web_spell.calculate_cooldown(weaver) / 2, "Intelligence and haste must apply before the one-time half-cooldown refund.")
		qdel(thin)
	UnregisterSignal(weaver, COMSIG_DO_AFTER_BEGAN)
