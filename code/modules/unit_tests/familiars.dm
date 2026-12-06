/// Assert that player-controlled familiar types have the correct properties and behavior.
/datum/unit_test/familiar_player_types/Run()
	var/turf/spawn_at = run_loc_floor_bottom_left
	var/mob/living/carbon/human/summoner = allocate(/mob/living/carbon/human/consistent, spawn_at)

	for(var/familiar_name in GLOB.familiar_types)
		var/animal_type = GLOB.familiar_types[familiar_name]
		var/player_type = GLOB.familiar_player_types[animal_type]
		TEST_ASSERT(ispath(player_type, /mob/living/carbon/human/species/familiar), "[familiar_name] has no player-controlled counterpart")

		var/mob/living/carbon/human/species/familiar/familiar_mob = allocate(player_type, spawn_at)
		TEST_ASSERT_EQUAL(familiar_mob.dna.species.type, /datum/species/familiar, "[familiar_name] has the wrong species")
		TEST_ASSERT(familiar_mob.familiar_icon_state, "[familiar_name] has no icon state")
		TEST_ASSERT_EQUAL(familiar_mob.icon_state, familiar_mob.familiar_icon_state, "[familiar_name] did not render its sprite")
		for(var/spell_path in familiar_mob.inherent_spell)
			TEST_ASSERT(ispath(spell_path, /obj/effect/proc_holder/spell), "[familiar_name] has an invalid spell [spell_path]")

		set_familiar_summoner(familiar_mob, summoner)
		TEST_ASSERT_EQUAL(get_familiar_summoner(familiar_mob), summoner, "[familiar_name] summoner was not stored")
		set_familiar_summoner(familiar_mob, null)
		TEST_ASSERT_NULL(get_familiar_summoner(familiar_mob), "[familiar_name] summoner was not cleared")

/datum/unit_test/familiar_anatomy/Run()
	var/mob/living/carbon/human/species/familiar/rune_rat/familiar = allocate(/mob/living/carbon/human/species/familiar/rune_rat, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent, run_loc_floor_bottom_left)
	var/datum/familiar_prefs/preferences = new
	TEST_ASSERT(!preferences.genitals["penis"] && !preferences.genitals["vagina"] && !preferences.genitals["breasts"], "Familiar genital preferences should default off")

	preferences.fam_process_link(user, list("action" = "toggle_genital", "genital" = "penis", "toggle" = "enable"))
	TEST_ASSERT(preferences.genitals["penis"], "Familiar genital toggle link did not enable the penis preference")
	preferences.fam_process_link(user, list("action" = "toggle_genital", "genital" = "penis", "toggle" = "disable"))
	TEST_ASSERT(!preferences.genitals["penis"], "Familiar genital toggle link did not disable the penis preference")

	preferences.genitals["penis"] = TRUE
	preferences.genitals["vagina"] = TRUE
	preferences.genitals["breasts"] = TRUE
	TEST_ASSERT(familiar.apply_familiar_anatomy(preferences), "Familiar anatomy preferences were not applied")

	var/obj/item/organ/penis/penis = familiar.getorganslot(ORGAN_SLOT_PENIS)
	TEST_ASSERT(istype(penis, /obj/item/organ/penis/knotted/big), "Penis preference did not create the familiar's configured penis")
	var/obj/item/organ/testicles/testicles = familiar.getorganslot(ORGAN_SLOT_TESTICLES)
	TEST_ASSERT(testicles && testicles.ball_size == MAX_TESTICLES_SIZE, "Penis preference did not create max-size testicles")
	var/obj/item/organ/vagina/vagina = familiar.getorganslot(ORGAN_SLOT_VAGINA)
	TEST_ASSERT(vagina && vagina.accessory_type == /datum/sprite_accessory/vagina/furred, "Vagina preference did not create a furred vagina")
	TEST_ASSERT(istype(familiar.getorganslot(ORGAN_SLOT_BREASTS), /obj/item/organ/breasts), "Breasts preference did not create breasts")

	preferences.genitals["penis"] = FALSE
	preferences.genitals["vagina"] = FALSE
	preferences.genitals["breasts"] = FALSE
	familiar.apply_familiar_anatomy(preferences)
	TEST_ASSERT_NULL(familiar.getorganslot(ORGAN_SLOT_PENIS), "Disabled penis preference left a penis")
	TEST_ASSERT_NULL(familiar.getorganslot(ORGAN_SLOT_TESTICLES), "Disabled penis preference left testicles")
	TEST_ASSERT_NULL(familiar.getorganslot(ORGAN_SLOT_VAGINA), "Disabled vagina preference left a vagina")
	TEST_ASSERT_NULL(familiar.getorganslot(ORGAN_SLOT_BREASTS), "Disabled breasts preference left breasts")
	qdel(preferences)

/datum/unit_test/familiar_stoneform/Run()
	var/mob/living/carbon/human/species/familiar/pondstone_toad/toad = allocate(/mob/living/carbon/human/species/familiar/pondstone_toad, run_loc_floor_bottom_left)
	var/obj/effect/proc_holder/spell/self/stillness_of_stone/spell = new
	var/familiar_icon = toad.icon_state

	spell.cast(user = toad)
	TEST_ASSERT(toad.stoneform, "Stillness of Stone did not enter stoneform")
	TEST_ASSERT_EQUAL(toad.icon_state, "stone1", "Stoneform did not change the sprite")
	TEST_ASSERT_EQUAL(toad.get_visible_name(), "Stone", "Stoneform did not change the visible name")

	spell.cast(user = toad)
	TEST_ASSERT(!toad.stoneform, "Stillness of Stone did not leave stoneform")
	TEST_ASSERT_EQUAL(toad.icon_state, familiar_icon, "Leaving stoneform did not restore the sprite")
	qdel(spell)

/datum/unit_test/familiar_death/Run()
	var/mob/living/carbon/human/species/familiar/rune_rat/rat = allocate(/mob/living/carbon/human/species/familiar/rune_rat, run_loc_floor_bottom_left)
	var/obj/item/paper/stored_paper = allocate(/obj/item/paper, rat.loc)
	stored_paper.forceMove(rat)
	rat.stored_books += stored_paper

	rat.death()
	TEST_ASSERT_EQUAL(rat.stat, DEAD, "Familiar did not die")
	TEST_ASSERT(!length(rat.stored_books), "Stored items were not released on death")
	TEST_ASSERT_EQUAL(stored_paper.loc, rat.loc, "Stored items were not dropped where the familiar died")

/// The preferences UI can draw a preview and list abilities for every registered familiar.
/datum/unit_test/familiar_prefs_preview/Run()
	var/datum/familiar_prefs/preferences = new
	for(var/familiar_name in GLOB.familiar_types)
		var/familiar_type = GLOB.familiar_types[familiar_name]
		preferences.familiar_specie = familiar_type
		TEST_ASSERT(length(preferences.get_familiar_preview_html()), "[familiar_name] has no preview sprite")
		TEST_ASSERT(length(GLOB.familiar_ability_blurbs[familiar_type]), "[familiar_name] has no ability blurbs")
	qdel(preferences)

/// Both player familiar spawn paths should use the same Orbit group as simple-animal familiars.
/datum/unit_test/familiar_orbit_group/Run()
	var/mob/dead/observer/viewer = allocate(/mob/dead/observer, run_loc_floor_bottom_left)
	var/datum/orbit_menu/menu = allocate(/datum/orbit_menu, viewer)
	var/mob/living/carbon/human/summoner = allocate(/mob/living/carbon/human/consistent, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/species/familiar/rune_rat/free_familiar = allocate(/mob/living/carbon/human/species/familiar/rune_rat, run_loc_floor_bottom_left)
	free_familiar.free_spawn_ckey = "orbitfamiliar"
	var/mob/living/carbon/human/species/familiar/pondstone_toad/summoned_familiar = allocate(/mob/living/carbon/human/species/familiar/pondstone_toad, run_loc_floor_bottom_left)
	set_familiar_summoner(summoned_familiar, summoner)
	var/mob/living/simple_animal/pet/familiar/animal_familiar = allocate(/mob/living/simple_animal/pet/familiar/rune_rat, run_loc_floor_bottom_left)

	for(var/mob/familiar as anything in list(free_familiar, summoned_familiar, animal_familiar))
		var/list/entry = menu.serialize_atom(familiar, list(), list())
		TEST_ASSERT_EQUAL(entry["department"], "Familiars", "Orbit must group [familiar.type] under Familiars")
		TEST_ASSERT_EQUAL(entry["role"], "Familiar", "Orbit must label [familiar.type] as Familiar")

	var/list/ordinary_entry = menu.serialize_atom(summoner, list(), list())
	TEST_ASSERT(ordinary_entry["department"] != "Familiars", "Orbit must keep ordinary humans out of the Familiars group")
	free_familiar.death()
	var/list/dead_entry = menu.serialize_atom(free_familiar, list(), list())
	TEST_ASSERT(dead_entry["department"] != "Familiars", "Orbit must preserve its existing treatment of dead familiars")

/// Ensures requirements for free familiar spawning are met.
/datum/unit_test/familiar_free_spawn/Run()
	allocate(/obj/structure/well/fountain/mana, run_loc_floor_bottom_left)
	var/turf/spawn_turf = get_familiar_fountain_spawn_turf()
	TEST_ASSERT_NOTNULL(spawn_turf, "No spawn tile was found beside a mana fountain")
	TEST_ASSERT(isopenturf(spawn_turf), "The spawn tile is not open ground")

	var/datum/familiar_prefs/preferences = new
	TEST_ASSERT(!preferences.has_required_details(), "Empty preferences counted as complete")
	preferences.familiar_name = "Test"
	TEST_ASSERT(!preferences.has_required_details(), "A name alone counted as complete")
	preferences.familiar_flavortext = "A description."
	preferences.familiar_specie = /mob/living/simple_animal/pet/familiar/rune_rat
	TEST_ASSERT(preferences.has_required_details(), "Complete preferences were rejected")

	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human/consistent)
	TEST_ASSERT(preferences.get_free_spawn_block_reason(bystander), "A player already in the round could spawn as a familiar")
	TEST_ASSERT_NULL(awaken_familiar(bystander, spawn_turf), "A mob with no client was turned into a familiar")
	qdel(preferences)

/// Free familiars can manually make a summoner-summon bond.
/datum/unit_test/familiar_bond/Run()
	var/turf/spawn_at = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/summoner = allocate(/mob/living/carbon/human/consistent, spawn_at)
	var/mob/living/carbon/human/species/familiar/rune_rat/familiar = allocate(/mob/living/carbon/human/species/familiar/rune_rat, spawn_at)
	familiar.free_spawn_ckey = "unit_test"

	var/datum/mind/summoner_mind = new
	summoner_mind.transfer_to(summoner)
	var/datum/mind/familiar_mind = new
	familiar_mind.transfer_to(familiar)
	grant_free_familiar_bond_spells(familiar)

	TEST_ASSERT(!familiar.mind.has_spell(/obj/effect/proc_holder/spell/self/message_summoner), "A free familiar received summoner communication before binding")
	TEST_ASSERT(bind_familiar_to_summoner(familiar, summoner), "A free familiar could not bind to an eligible person")
	TEST_ASSERT_EQUAL(get_familiar_summoner(familiar), summoner, "The familiar's summoner was not set")
	TEST_ASSERT(summoner.has_status_effect(familiar.buff_given), "The summoner did not receive the familiar's buff")
	TEST_ASSERT(summoner.mind.has_spell(/obj/effect/proc_holder/spell/self/message_familiar), "The summoner did not receive familiar communication")
	TEST_ASSERT(familiar.mind.has_spell(/obj/effect/proc_holder/spell/self/message_summoner), "The familiar did not receive summoner communication")

	var/mob/living/carbon/human/species/familiar/pondstone_toad/second_familiar = allocate(/mob/living/carbon/human/species/familiar/pondstone_toad, spawn_at)
	second_familiar.free_spawn_ckey = "unit_test_2"
	var/datum/mind/second_familiar_mind = new
	second_familiar_mind.transfer_to(second_familiar)
	TEST_ASSERT(!bind_familiar_to_summoner(second_familiar, summoner), "A person with an existing familiar accepted a second bond")

	free_familiar(familiar, summoner)
	TEST_ASSERT_NULL(get_familiar_summoner(familiar), "The familiar's bond was not cleared")
	TEST_ASSERT(!summoner.has_status_effect(familiar.buff_given), "The familiar's buff remained after the bond ended")
	TEST_ASSERT(!summoner.mind.has_spell(/obj/effect/proc_holder/spell/self/message_familiar), "The summoner retained familiar communication after release")
	TEST_ASSERT(!familiar.mind.has_spell(/obj/effect/proc_holder/spell/self/message_summoner), "An unbound familiar retained summoner communication")
	TEST_ASSERT(familiar.mind.has_spell(/obj/effect/proc_holder/spell/self/familiar_bond), "The independent familiar could not form another bond")
