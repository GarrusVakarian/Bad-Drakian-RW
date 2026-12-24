/datum/unit_test/ochre_revival/proc/person(dead = FALSE)
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human/consistent)
	H.set_species(/datum/species/human/northern)
	H.mind_initialize()
	allocated += H.mind
	H.set_patron(/datum/patron/divine/eora)
	if(dead)
		H.death(nocutscene = TRUE)
		// Stand in for a connected player without bypassing any resurrection checks.
		H.mind.active = TRUE
	else
		H.cmode = FALSE
	return H

/datum/unit_test/ochre_revival/proc/eat(mob/living/carbon/human/user)
	var/obj/item/reagent_containers/food/snacks/eoran_aril/ochre/seed = allocate(/obj/item/reagent_containers/food/snacks/eoran_aril/ochre)
	user.put_in_active_hand(seed)
	user.used_intent = allocate(INTENT_HELP)
	seed.attack(user, user, BODY_ZONE_PRECISE_MOUTH)
	return !!QDELETED(seed)

/datum/unit_test/ochre_revival/Run()
	var/mob/living/carbon/human/user = person()
	var/mob/living/carbon/human/heartless = person(TRUE)
	var/obj/item/organ/heart/heart = heartless.getorganslot(ORGAN_SLOT_HEART)
	heart.Remove(heartless, special = TRUE)
	qdel(heart)
	var/mob/living/carbon/human/brainless = person(TRUE)
	var/obj/item/organ/brain/brain = brainless.getorganslot(ORGAN_SLOT_BRAIN)
	brain.Remove(brainless, special = TRUE, no_id_transfer = TRUE)
	qdel(brain)
	TEST_ASSERT_NULL(heartless.getorganslot(ORGAN_SLOT_HEART), "Heart removal failed")
	TEST_ASSERT_NULL(brainless.getorganslot(ORGAN_SLOT_BRAIN), "Brain removal failed")
	TEST_ASSERT_EQUAL(eat(user), TRUE, "The aril should be consumed even if no one returns")
	TEST_ASSERT_EQUAL(!!user.has_status_effect(/datum/status_effect/debuff/eoran_wilting), FALSE, "Failed revivals must spare the eater")
	TEST_ASSERT_EQUAL(heartless.stat, DEAD, "A missing heart must block revival")
	TEST_ASSERT_EQUAL(brainless.stat, DEAD, "A missing brain must block revival")

	var/mob/living/carbon/human/body = person(TRUE)
	TEST_ASSERT_EQUAL(body.stat, DEAD, "Setup requires a corpse")
	TEST_ASSERT_EQUAL(eat(user), TRUE, "The second aril should be consumed")
	TEST_ASSERT_EQUAL(body.stat != DEAD, TRUE, "Ineligible bodies must not displace a viable corpse")
	TEST_ASSERT_EQUAL(!!user.has_status_effect(/datum/status_effect/debuff/eoran_wilting), TRUE, "One successful revival must cost the eater their life")
	TEST_ASSERT_EQUAL(!!body.has_status_effect(/datum/status_effect/debuff/metabolic_acceleration), TRUE, "The revived target must receive Metabolic Acceleration")
