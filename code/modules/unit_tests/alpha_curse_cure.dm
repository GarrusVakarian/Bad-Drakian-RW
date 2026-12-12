/mob/living/carbon/human/consistent/silver_cure_test
	var/accepts_cure = FALSE
	var/cure_prompts = 0
	var/last_cure_accept
	var/last_cure_reject

/mob/living/carbon/human/consistent/silver_cure_test/accept_silver_cure(message, title, accept = "YIELD", reject = "RESIST")
	cure_prompts++
	last_cure_accept = accept
	last_cure_reject = reject
	return accepts_cure

/mob/living/carbon/human/species/werewolf/silver_cure_test
	var/accepts_cure = FALSE
	var/cure_prompts = 0

/mob/living/carbon/human/species/werewolf/silver_cure_test/accept_silver_cure(message, title, accept = "YIELD", reject = "RESIST")
	cure_prompts++
	return accepts_cure

/mob/living/carbon/human/consistent/silver_cure_test/do_after_coefficent()
	return 0.1

/datum/unit_test/silver_cure_holy_skill/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/recipient = allocate(/mob/living/carbon/human/consistent, site)
	var/mob/living/carbon/human/consistent/silver_cure_test/officiant = allocate(/mob/living/carbon/human/consistent/silver_cure_test, site)
	var/obj/item/quicksilver/poultice = allocate(/obj/item/quicksilver, site)
	allocate(/obj/structure/fluff/psycross, get_step(site, EAST))
	officiant.set_patron(/datum/patron/divine/astrata)
	officiant.mind_initialize()
	recipient.mind_initialize()
	TEST_ASSERT_EQUAL(recipient.can_accept_vampire_conversion(), TRUE, "An unprotected mortal must be eligible for conversion")
	officiant.adjust_skillrank_up_to(/datum/skill/magic/holy, SKILL_LEVEL_JOURNEYMAN)
	poultice.anoint(recipient, officiant)
	TEST_ASSERT_EQUAL(!!HAS_TRAIT(recipient, TRAIT_SILVER_BLESSED), FALSE, "A Journeyman must not be able to anoint")
	TEST_ASSERT_EQUAL(poultice.miracle_use, 0, "An unqualified attempt must not use the poultice")
	officiant.adjust_skillrank_up_to(/datum/skill/magic/holy, SKILL_LEVEL_EXPERT)
	poultice.anoint(recipient, officiant)
	TEST_ASSERT_EQUAL(!!HAS_TRAIT(recipient, TRAIT_SILVER_BLESSED), TRUE, "An Expert must be able to anoint")
	TEST_ASSERT_EQUAL(recipient.can_accept_vampire_conversion(), FALSE, "Silver applied after a siring offer must invalidate acceptance")

/datum/unit_test/cure_alpha_with_quicksilver/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/turf/cross_site = get_step(site, EAST)
	var/mob/living/carbon/human/consistent/silver_cure_test/recipient = allocate(/mob/living/carbon/human/consistent/silver_cure_test, site)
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
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/werewolf), curse, "Declining must preserve the curse")
	TEST_ASSERT(!HAS_TRAIT_FROM(recipient, TRAIT_SILVER_BLESSED, POULTICE_TRAIT), "Declining must not grant silver protection")
	TEST_ASSERT_EQUAL(!!recipient.IsStun(), TRUE, "Declining must still stun the alpha")
	TEST_ASSERT_EQUAL(!!recipient.IsKnockdown(), TRUE, "Declining must still knock down the alpha")
	recipient.accepts_cure = TRUE
	poultice.anoint(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/werewolf), FALSE, "Quicksilver must cure an alpha werewolf")
	TEST_ASSERT_EQUAL(recipient.cure_prompts, 2, "Each completed attempt must ask separately")
	TEST_ASSERT_EQUAL(recipient.last_cure_accept, "Yes", "The alpha prompt must offer Yes")
	TEST_ASSERT_EQUAL(recipient.last_cure_reject, "No", "The alpha prompt must offer No")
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
	var/mob/living/carbon/human/species/werewolf/silver_cure_test/wolf = allocate(/mob/living/carbon/human/species/werewolf/silver_cure_test, site)
	wolf.stored_mob = recipient
	recipient.forceMove(wolf)
	recipient_mind.transfer_to(wolf)
	var/datum/atom_hud/antag/wolf_hud = GLOB.huds[ANTAG_HUD_WEREWOLF]
	TEST_ASSERT(!(recipient in wolf_hud.hudatoms) && !(recipient in wolf_hud.hudusers), "The HUD must leave the old body when the mind transfers")
	TEST_ASSERT(!(recipient in wolf_hud.next_time_allowed), "Leaving the old body must release its HUD cooldown")
	curse.transformed = TRUE
	rune.psydonadmonishment(wolf, officiant)
	TEST_ASSERT_EQUAL(recipient_mind.has_antag_datum(/datum/antagonist/werewolf), curse, "Declining must leave the transformed curse intact")
	TEST_ASSERT_EQUAL(recipient_mind.current, wolf, "Declining must leave the mind in the wolf body")
	wolf.accepts_cure = TRUE
	rune.psydonadmonishment(wolf, officiant)
	TEST_ASSERT_EQUAL(recipient_mind.has_antag_datum(/datum/antagonist/werewolf), FALSE, "The rite must remove the alpha werewolf curse")
	TEST_ASSERT_EQUAL(wolf.cure_prompts, 2, "A refused rite can be retried with a new prompt")
	TEST_ASSERT_EQUAL(recipient_mind.current, recipient, "The cure must return the mind to the original body")
	TEST_ASSERT(!(wolf in wolf_hud.hudatoms) && !(wolf in wolf_hud.hudusers) && !(wolf in wolf_hud.next_time_allowed), "The discarded wolf body must leave every HUD list")
	TEST_ASSERT(!(recipient in wolf_hud.next_time_allowed), "Curing the restored body must release its HUD cooldown")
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
	var/datum/coven/potence = recipient.covens["Potence"]
	TEST_ASSERT_NOTNULL(potence, "The vampire must have a Potence coven to clean up")
	var/datum/action/coven/potence_action = potence.coven_action
	TEST_ASSERT_NOTNULL(potence_action, "The coven must have an action to clean up")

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
	rune.psydonadmonishment(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), FALSE, "The rite must cure a consenting vampire lord")
	TEST_ASSERT_EQUAL(recipient.cure_prompts, 2, "The vampire lord must get a prompt on each attempt")
	TEST_ASSERT_EQUAL(recipient.is_kindred(), FALSE, "The cured Methuselah must be treated as mortal")
	TEST_ASSERT_NULL(recipient.clan, "The cure must remove the vampire clan")
	TEST_ASSERT_NULL(potence_action.coven, "The removed action must release its coven")
	var/datum/atom_hud/antag/vampire_hud = GLOB.huds[ANTAG_HUD_VAMPIRE]
	TEST_ASSERT(!(recipient in vampire_hud.next_time_allowed), "Curing a vampire must release its HUD cooldown")
	TEST_ASSERT_EQUAL(recipient.STASTR, starting_strength, "The cure must remove both supernatural strength bonuses")
	TEST_ASSERT_EQUAL(recipient.ambushable, starting_ambushable, "The cure must restore ordinary ambush eligibility")
	TEST_ASSERT_EQUAL(recipient.get_maxbloodpool(), starting_pool, "The cure must restore the mortal bloodpool ceiling")
	TEST_ASSERT_EQUAL(recipient.get_bloodpool(), 0, "The cure must clear stored vitae")
	TEST_ASSERT(!(/mob/living/carbon/human/proc/demand_submission in recipient.verbs), "The cure must remove Demand Submission")
	TEST_ASSERT(!(recipient.mind in SSmapping.retainer.vampires), "The cured vampire must leave the vampire retainer")
	TEST_ASSERT(HAS_TRAIT_FROM(recipient, TRAIT_SILVER_BLESSED, POULTICE_TRAIT), "The cure must grant silver protection")

/datum/unit_test/cure_alpha_bloodpool_born/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/silver_cure_test/recipient = allocate(/mob/living/carbon/human/consistent/silver_cure_test, site)
	var/mob/living/carbon/human/consistent/officiant = allocate(/mob/living/carbon/human/consistent, site)
	var/obj/structure/ritualcircle/psydon/rune = allocate(/obj/structure/ritualcircle/psydon, site)
	recipient.mind_initialize()
	var/datum/antagonist/vampire/licker/vampire = new
	vampire.clan_selected = TRUE
	vampire.owner = recipient.mind
	LAZYADD(recipient.mind.antag_datums, vampire)
	vampire.on_gain()
	ADD_TRAIT(recipient, TRAIT_BLOODPOOL_BORN, TRAIT_GENERIC)
	SSmapping.retainer.death_knights |= recipient.mind
	rune.psydonadmonishment(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), vampire, "Declining must leave a bloodpool-born vampire cursed")
	TEST_ASSERT(HAS_TRAIT(recipient, TRAIT_BLOODPOOL_BORN), "Declining must preserve the bloodpool-born trait")
	recipient.accepts_cure = TRUE
	rune.psydonadmonishment(recipient, officiant)
	TEST_ASSERT_EQUAL(recipient.mind.has_antag_datum(/datum/antagonist/vampire), FALSE, "The rite must cure a consenting bloodpool-born vampire")
	TEST_ASSERT_EQUAL(recipient.cure_prompts, 2, "The bloodpool-born recipient must get a fresh prompt")
	TEST_ASSERT_EQUAL(recipient.last_cure_accept, "Yes", "The bloodpool-born prompt must offer Yes")
	TEST_ASSERT(!HAS_TRAIT(recipient, TRAIT_BLOODPOOL_BORN), "The cure must clear the bloodpool-born trait")
	TEST_ASSERT(!(recipient.mind in SSmapping.retainer.death_knights), "A cured bloodpool recruit must leave vampire telepathy")
	TEST_ASSERT_EQUAL(recipient.get_bloodpool(), 0, "A cured recruit must lose stored vitae")
