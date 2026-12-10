/datum/unit_test/castifico_outlaw_decree
	var/prisoner_name = "Castifico Decree Regression Test"

/datum/unit_test/castifico_outlaw_decree/Destroy()
	GLOB.outlawed_players -= prisoner_name
	GLOB.castifico_completed_penance -= prisoner_name
	var/datum/castifico_penance_record/record = GLOB.castifico_penance_records[prisoner_name]
	if(record)
		qdel(record)
	for(var/datum/bounty/warrant as anything in GLOB.head_bounties.Copy())
		if(warrant.matches_subject(prisoner_name))
			GLOB.head_bounties -= warrant
			qdel(warrant)
	return ..()

/datum/unit_test/castifico_outlaw_decree/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/operator = allocate(/mob/living/carbon/human/consistent, get_step(floor, EAST))
	var/mob/living/carbon/human/consistent/prisoner = allocate(/mob/living/carbon/human/consistent, floor)
	prisoner.set_species(/datum/species/human/northern)
	prisoner.real_name = prisoner_name
	prisoner.name = prisoner_name
	var/obj/structure/chair/arrestchair/chair = allocate(/obj/structure/chair/arrestchair, floor)

	add_character_bounty(prisoner, 80, FALSE, "Castifico test warrant", character_bounty_issuer("justiciary"))
	TEST_ASSERT(!(prisoner_name in GLOB.outlawed_players), "The initial warrant must not include a formal outlaw decree.")
	TEST_ASSERT(chair.buckle_mob(prisoner, TRUE), "The prisoner could not be buckled into the Castifico.")
	chair.attack_right(operator)

	var/obj/item/clothing/neck/roguetown/collar/prisoner/collar = prisoner.get_item_by_slot(SLOT_NECK)
	TEST_ASSERT(istype(collar) && collar.sentence_timer && prisoner.is_serving_penance(), "The Castifico must start a sentence before the decree.")
	var/datum/castifico_penance_record/record = prisoner.get_castifico_penance_record()
	TEST_ASSERT(record && record.clears_outlaw_decree == FALSE, "At sentencing, the decree snapshot must be FALSE for a prisoner who was not outlawed.")

	TEST_ASSERT(make_outlaw(prisoner_name), "Could not issue an outlaw decree during penance.")
	TEST_ASSERT((prisoner_name in GLOB.outlawed_players) && HAS_TRAIT_FROM(prisoner, TRAIT_OUTLAW, TRAIT_GENERIC), "The decree must be active before the sentence ends.")

	deltimer(collar.sentence_timer)
	collar.sentence_end_time = world.time + 1 SECONDS
	collar.sentence_timer = addtimer(CALLBACK(collar, TYPE_PROC_REF(/obj/item/clothing/neck/roguetown/collar/prisoner, timerup), prisoner), 1 SECONDS, TIMER_STOPPABLE)
	var/deadline = world.time + 5 SECONDS
	while(!QDELETED(collar) && world.time < deadline)
		sleep(1 TICKS)

	TEST_ASSERT(QDELETED(collar) && !prisoner.is_serving_penance() && GLOB.castifico_completed_penance[prisoner_name], "The sentence must complete before checking that the decree survived.")
	TEST_ASSERT((prisoner_name in GLOB.outlawed_players) && HAS_TRAIT_FROM(prisoner, TRAIT_OUTLAW, TRAIT_GENERIC), "The mid-sentence decree and its outlaw trait must survive completion.")
