/mob/living/carbon/human/consistent/silver_cure_test
	var/accepts_cure = FALSE

/mob/living/carbon/human/consistent/silver_cure_test/accept_silver_cure(message, title)
	return accepts_cure

/mob/living/carbon/human/consistent/silver_cure_test/do_after_coefficent()
	return 0.1

/datum/unit_test/cure_alpha_with_quicksilver/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/turf/cross_site = get_step(site, EAST)
	var/mob/living/carbon/human/consistent/recipient = allocate(/mob/living/carbon/human/consistent, site)
	var/mob/living/carbon/human/consistent/silver_cure_test/officiant = allocate(/mob/living/carbon/human/consistent/silver_cure_test, site)
	var/obj/item/quicksilver/poultice = allocate(/obj/item/quicksilver, site)
	allocate(/obj/structure/fluff/psycross, cross_site)
	officiant.set_patron(/datum/patron/divine/astrata)
	officiant.mind_initialize()
	recipient.mind_initialize()
	var/datum/antagonist/werewolf/curse = new
	curse.owner = recipient.mind
	LAZYADD(recipient.mind.antag_datums, curse)
	curse.on_gain()
	ADD_TRAIT(officiant, TRAIT_PURITAN, TRAIT_SOURCE_UNIT_TESTS)
	poultice.anoint(recipient, officiant)
	TEST_ASSERT_EQUAL(poultice.miracle_use, 1, "The first successful use must consume one dose")
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/werewolf), FALSE, "Quicksilver must cure an alpha werewolf")
	TEST_ASSERT(HAS_TRAIT_FROM(recipient, TRAIT_SILVER_BLESSED, POULTICE_TRAIT), "Quicksilver must grant silver protection")

/datum/unit_test/cure_alpha_werewolf/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/recipient = allocate(/mob/living/carbon/human/consistent, site)
	var/mob/living/carbon/human/consistent/officiant = allocate(/mob/living/carbon/human/consistent, site)
	var/obj/structure/ritualcircle/psydon/rune = allocate(/obj/structure/ritualcircle/psydon, site)
	recipient.mind_initialize()
	var/datum/mind/recipient_mind = recipient.mind
	var/datum/antagonist/werewolf/curse = new
	curse.owner = recipient_mind
	LAZYADD(recipient_mind.antag_datums, curse)
	curse.on_gain()
	recipient.werewolf_transform()
	var/mob/living/carbon/human/wolf = recipient_mind.current
	TEST_ASSERT_NOTEQUAL(wolf, recipient, "The test must cure the transformed body")
	TEST_ASSERT_EQUAL(curse.transformed, TRUE, "The alpha must have completed its transformation")
	rune.psydonadmonishment(wolf, officiant)
	TEST_ASSERT_EQUAL(recipient_mind.has_antag_datum(/datum/antagonist/werewolf), FALSE, "The rite must remove the alpha werewolf curse")
	TEST_ASSERT_EQUAL(recipient_mind.current, recipient, "The cure must return the mind to the original body")
	TEST_ASSERT(HAS_TRAIT_FROM(recipient, TRAIT_SILVER_BLESSED, POULTICE_TRAIT), "The original body must receive silver protection")
	TEST_ASSERT(HAS_TRAIT_FROM(recipient, TRAIT_PACIFISM, POULTICE_TRAIT), "The original body must receive pacification")
	recipient.poultice_unpacify()
	TEST_ASSERT(!HAS_TRAIT_FROM(recipient, TRAIT_PACIFISM, POULTICE_TRAIT), "The standard expiry must clear silver pacification")

/datum/unit_test/cure_alpha_vampire/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/silver_cure_test/recipient = allocate(/mob/living/carbon/human/consistent/silver_cure_test, site)
	var/mob/living/carbon/human/consistent/officiant = allocate(/mob/living/carbon/human/consistent, site)
	var/obj/structure/ritualcircle/psydon/rune = allocate(/obj/structure/ritualcircle/psydon, site)
	recipient.mind_initialize()
	var/starting_strength = recipient.STASTR
	var/starting_ambushable = recipient.ambushable
	var/starting_pool = recipient.get_maxbloodpool()
	var/datum/antagonist/vampire/lord/lord = new
	lord.clan_selected = TRUE
	lord.owner = recipient.mind
	LAZYADD(recipient.mind.antag_datums, lord)
	var/list/previous_spawns = GLOB.vlord_starts
	GLOB.vlord_starts = list(site)
	lord.on_gain()
	GLOB.vlord_starts = previous_spawns
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), lord, "The Methuselah must have the vampire role")
	TEST_ASSERT_EQUAL(recipient.STASTR, starting_strength + 2, "The Methuselah must have its starting strength bonus")

	var/obj/structure/vampire/bloodpool/pool = allocate(/obj/structure/vampire/bloodpool, site)
	var/datum/vampire_project/power_growth/project = new
	project.bloodpool = pool
	project.on_complete()
	qdel(project)
	TEST_ASSERT_EQUAL(recipient.STASTR, starting_strength + 4, "The bloodpool project must apply a second strength bonus")

	rune.psydonadmonishment(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), lord, "Refusal must leave the curse intact")
	TEST_ASSERT_EQUAL(recipient.is_kindred(), TRUE, "The recipient must remain Kindred after refusal")

	recipient.accepts_cure = TRUE
	ADD_TRAIT(recipient, TRAIT_BLOODPOOL_BORN, TRAIT_SOURCE_UNIT_TESTS)
	rune.psydonadmonishment(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), lord, "Bloodpool-born vampires must remain immune")
	REMOVE_TRAIT(recipient, TRAIT_BLOODPOOL_BORN, TRAIT_SOURCE_UNIT_TESTS)
	rune.psydonadmonishment(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), FALSE, "The rite must cure a consenting Methuselah")
	TEST_ASSERT_EQUAL(recipient.is_kindred(), FALSE, "The cured Methuselah must be treated as mortal")
	TEST_ASSERT_NULL(recipient.clan, "The cure must remove the vampire clan")
	TEST_ASSERT_EQUAL(recipient.STASTR, starting_strength, "The cure must remove both supernatural strength bonuses")
	TEST_ASSERT_EQUAL(recipient.ambushable, starting_ambushable, "The cure must restore ordinary ambush eligibility")
	TEST_ASSERT_EQUAL(recipient.get_maxbloodpool(), starting_pool, "The cure must restore the mortal bloodpool ceiling")
	TEST_ASSERT_EQUAL(recipient.get_bloodpool(), 0, "The cure must clear stored vitae")
	TEST_ASSERT(!(/mob/living/carbon/human/proc/demand_submission in recipient.verbs), "The cure must remove Demand Submission")
	TEST_ASSERT(!(recipient.mind in SSmapping.retainer.vampires), "The cured vampire must leave the vampire retainer")
	TEST_ASSERT(HAS_TRAIT_FROM(recipient, TRAIT_SILVER_BLESSED, POULTICE_TRAIT), "The cure must grant silver protection")
