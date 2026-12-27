/// Assert that player-controlled familiar types have the correct properties and behavior.
/datum/unit_test/familiar_player_types/Run()
	var/turf/spawn_at = run_loc_floor_bottom_left
	var/mob/living/carbon/human/summoner = allocate(/mob/living/carbon/human/consistent, spawn_at)
	var/list/assigned_species = list()

	for(var/familiar_name in GLOB.familiar_types)
		var/animal_type = GLOB.familiar_types[familiar_name]
		var/mob/living/carbon/human/species/familiar/player_type = GLOB.familiar_player_types[animal_type]
		TEST_ASSERT(ispath(player_type, /mob/living/carbon/human/species/familiar), "[familiar_name] has no player-controlled counterpart")

		var/expected_species = initial(player_type.race)
		TEST_ASSERT(ispath(expected_species, /datum/species/familiar), "[familiar_name] has no dedicated species")
		TEST_ASSERT(!(expected_species in assigned_species), "[familiar_name] shares its species with another familiar")
		assigned_species += expected_species

		var/mob/living/carbon/human/species/familiar/familiar_mob = allocate(player_type, spawn_at)
		TEST_ASSERT_EQUAL(familiar_mob.dna.species.type, expected_species, "[familiar_name] has the wrong species")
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
	var/datum/familiar_prefs/preferences = new
	TEST_ASSERT(!preferences.genitals["penis"] && !preferences.genitals["vagina"] && !preferences.genitals["breasts"], "Familiar genital preferences should default off")

	var/list/options = form_anatomy_options()
	var/selection = options["Use Character Anatomy"]
	TEST_ASSERT_EQUAL(sanitize_form_anatomy(selection), "inherit", "Inherited anatomy must survive preference sanitization")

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

/datum/unit_test/planar_familiar_shell/Run()
	var/turf/spawn_at = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/elemental/warden = allocate(/mob/living/carbon/human/species/familiar/planar/elemental, spawn_at)
	var/mob/living/carbon/human/carrier = allocate(/mob/living/carbon/human/consistent, get_step(spawn_at, NORTH))
	var/obj/item/rogueweapon/woodstaff/planar/staff = allocate(/obj/item/rogueweapon/woodstaff/planar, spawn_at)
	TEST_ASSERT(warden.enter_planar_shell(staff), "Staff transformation failed")
	TEST_ASSERT_EQUAL(warden.loc, staff, "Familiar did not enter staff")
	TEST_ASSERT_EQUAL(warden.get_chat_z(), spawn_at.z, "Staff form lost its chat floor")
	staff.forceMove(carrier)
	TEST_ASSERT_EQUAL(warden.local_chat_origin(), get_turf(carrier), "Carried staff chat did not follow its holder")
	qdel(staff)
	TEST_ASSERT_NULL(warden.overhead_indicator_anchor, "Staff deletion left a chat anchor")
	TEST_ASSERT_EQUAL(warden.loc, get_turf(carrier), "Familiar did not emerge at the staff's carrier")
	TEST_ASSERT_NULL(warden.planar_shell, "Staff deletion left a shell reference")
	TEST_ASSERT(!(warden.status_flags & GODMODE), "Staff deletion left the familiar invulnerable")

	warden.status_flags |= GODMODE
	var/obj/structure/arcyne_wall/greater/wall = allocate(/obj/structure/arcyne_wall/greater, get_turf(warden))
	TEST_ASSERT(warden.enter_planar_shell(wall), "Wall transformation failed")
	SEND_SIGNAL(warden, COMSIG_LIVING_RESIST, warden)
	TEST_ASSERT(QDELETED(wall), "Resisting did not dissolve the wall")
	TEST_ASSERT_EQUAL(warden.loc, get_turf(carrier), "Resisting did not restore the familiar")
	TEST_ASSERT(warden.status_flags & GODMODE, "Reversion removed invulnerability from another source")

	var/obj/item/rogueweapon/woodstaff/planar/displaced_staff = allocate(/obj/item/rogueweapon/woodstaff/planar, get_turf(warden))
	TEST_ASSERT(warden.enter_planar_shell(displaced_staff), "Second staff transformation failed")
	warden.forceMove(spawn_at)
	TEST_ASSERT(QDELETED(displaced_staff), "Forcibly moving out of a shell left the shell behind")
	TEST_ASSERT_NULL(warden.planar_shell, "Forcibly moving out left a shell reference")
	TEST_ASSERT_EQUAL(warden.loc, spawn_at, "Shell cleanup moved a familiar that had already escaped")

	var/obj/item/rogueweapon/woodstaff/planar/final_staff = allocate(/obj/item/rogueweapon/woodstaff/planar, spawn_at)
	TEST_ASSERT_EQUAL(warden.enter_planar_shell(final_staff), TRUE, "Final staff transformation failed")
	qdel(warden)
	TEST_ASSERT(QDELETED(final_staff), "Deleting a transformed familiar left its shell behind")

/datum/unit_test/planar_familiar_consume/Run()
	var/turf/spawn_at = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/drakeling/drakeling = allocate(/mob/living/carbon/human/species/familiar/planar/drakeling, spawn_at)
	var/mob/living/carbon/human/species/familiar/planar/sprite/awakened = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, spawn_at)
	var/mob/living/simple_animal/pet/familiar/sprite/sprite = allocate(/mob/living/simple_animal/pet/familiar/sprite, spawn_at)
	var/mob/living/simple_animal/pet/familiar/brass_thrum/thrum = allocate(/mob/living/simple_animal/pet/familiar/brass_thrum, spawn_at)
	var/mob/living/simple_animal/pet/familiar/void_drakeling/other_drake = allocate(/mob/living/simple_animal/pet/familiar/void_drakeling, spawn_at)
	TEST_ASSERT(drakeling.can_consume(sprite), "Mindless fae familiar was rejected")
	TEST_ASSERT(!drakeling.can_consume(awakened), "Player familiar body was accepted")
	TEST_ASSERT(!drakeling.can_consume(other_drake), "Void familiar was accepted")
	var/datum/mind/prey_mind = new
	sprite.mind = prey_mind
	TEST_ASSERT(!drakeling.can_consume(sprite), "A clientless target with a mind was accepted")
	sprite.mind = null
	qdel(prey_mind)
	var/datum/mind/drakeling_mind = new
	drakeling_mind.transfer_to(drakeling)
	drakeling.absorb_essence("fae")
	TEST_ASSERT(drakeling.flight_capable, "Fae essence did not grant flight")
	TEST_ASSERT(!drakeling.can_consume(sprite), "Duplicate essence was accepted")
	TEST_ASSERT(drakeling.can_consume(thrum), "Brass Thrum did not provide elemental essence")
	var/old_constitution = drakeling.STACON
	var/mob/living/carbon/human/summoner = allocate(/mob/living/carbon/human/consistent, spawn_at)
	set_familiar_summoner(thrum, summoner)
	TEST_ASSERT(drakeling.finish_consume(thrum), "Consuming Brass Thrum failed")
	TEST_ASSERT(QDELETED(thrum), "A consumed familiar was left behind")
	TEST_ASSERT_NULL(get_familiar_for_summoner(summoner), "Consumed familiar blocked its summoner from summoning again")
	TEST_ASSERT(!drakeling.finish_consume(thrum), "The same familiar was consumed twice")
	drakeling.absorb_essence("elemental")
	TEST_ASSERT_EQUAL(drakeling.STACON, old_constitution + 2, "Elemental Constitution gain did not apply exactly once")
	TEST_ASSERT(drakeling_mind.has_spell(/obj/effect/proc_holder/spell/self/planar_shape/void), "Elemental essence did not grant Void Forge")
	var/obj/projectile/magic/aberrant_familiar/beam = allocate(/obj/projectile/magic/aberrant_familiar, spawn_at)
	TEST_ASSERT(!beam.nodamage && beam.damage > 0, "Aberrant Beam inherited a non-damaging projectile")
	qdel(drakeling_mind)


/datum/unit_test/planar_ability_lifecycle
	var/datum/mind/player

/datum/unit_test/planar_ability_lifecycle/Destroy()
	QDEL_NULL(player)
	return ..()

/datum/unit_test/planar_ability_lifecycle/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, floor)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human/consistent, floor)
	player = new
	player.transfer_to(fae)
	TEST_ASSERT_NULL(fae.client, "Offline ability progression needs a clientless familiar")
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NIGHTFALL)
	TEST_ASSERT_EQUAL(fae.planar_tier, 1, "A clientless familiar missed the first nightfall")
	var/obj/effect/proc_holder/spell/self/fey_shroud/shroud = player.get_spell(/obj/effect/proc_holder/spell/self/fey_shroud)
	TEST_ASSERT(shroud, "First nightfall did not grant Fey Shroud")
	shroud.cast(list(), fae)
	TEST_ASSERT_EQUAL(fae.alpha, 0, "Fey Shroud did not hide the familiar sprite")
	fae.break_invisibility()
	sleep(6)
	TEST_ASSERT_EQUAL(fae.alpha, initial(fae.alpha), "Breaking invisibility did not restore the Sprite")
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NIGHTFALL)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NIGHTFALL)
	TEST_ASSERT_EQUAL(fae.planar_tier, 2, "Nightfall progression did not stop after the second tier")
	TEST_ASSERT(fae.alchemical_reserve, "Second nightfall did not initialize the Sprite's reserve")
	player.transfer_to(recipient)
	TEST_ASSERT(!shroud.action.owner, "Fey Shroud was given to a different body")
	TEST_ASSERT(!shroud.perform(list(recipient), TRUE, recipient), "A different body could cast a familiar power")
	player.transfer_to(fae)
	TEST_ASSERT_EQUAL(shroud.action.owner, fae, "The original familiar did not regain its action")
	shroud.cast(list(), fae)
	var/expires_at = fae.mob_timers[MT_INVISIBILITY]
	fae.death(nocutscene = TRUE)
	TEST_ASSERT_EQUAL(fae.alpha, initial(fae.alpha), "The familiar's body stayed invisible after dying")
	TEST_ASSERT(fae.mob_timers[MT_INVISIBILITY] < world.time, "Fey Shroud was not cleared on death")
	fae.finish_familiar_invisibility(expires_at)
	TEST_ASSERT_EQUAL(fae.alpha, initial(fae.alpha), "The old Shroud timer changed the corpse's visibility")

/datum/unit_test/familiar_silent_powers/Run()
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, run_loc_floor_bottom_left)
	var/datum/mind/player = allocate(/datum/mind)
	player.transfer_to(fae)
	fae.silent = 10
	for(var/power_type in list(
		/obj/effect/proc_holder/spell/invoked/blink/glimmer_hare,
		/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void,
		/obj/effect/proc_holder/spell/invoked/pyroclastic_puff,
		/obj/effect/proc_holder/spell/invoked/projectile/aberrant_beam,
	))
		var/obj/effect/proc_holder/spell/power = allocate(power_type)
		fae.grant_planar_spell(power)
		TEST_ASSERT_EQUAL(power.action.IsAvailable(), TRUE, "Silence disabled [power.type]")
		TEST_ASSERT_EQUAL(power.cast_check(TRUE, fae), TRUE, "Silence prevented targeting [power.type]")
	for(var/mage_type in list(/obj/effect/proc_holder/spell/invoked/blink, /obj/effect/proc_holder/spell/invoked/projectile/fetch))
		var/obj/effect/proc_holder/spell/mage_spell = allocate(mage_type)
		player.AddSpell(mage_spell)
		TEST_ASSERT_EQUAL(mage_spell.action.IsAvailable(), FALSE, "Silence allowed ordinary [mage_spell.name]")
		TEST_ASSERT_EQUAL(mage_spell.cast_check(TRUE, fae), FALSE, "Silence allowed targeting ordinary [mage_spell.name]")

/datum/unit_test/familiar_lynx_trails/Run()
	var/turf/spot = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/mist_lynx/lynx = allocate(/mob/living/carbon/human/species/familiar/mist_lynx, spot)
	var/datum/mind/player = allocate(/datum/mind)
	player.transfer_to(lynx)
	lynx.grant_awakening_abilities()
	var/obj/effect/proc_holder/spell/self/veilbound_shift/shift = player.get_spell(/obj/effect/proc_holder/spell/self/veilbound_shift)
	TEST_ASSERT(shift, "The Mist Lynx did not receive Veilbound Shift")
	lynx.silent = 10
	TEST_ASSERT_EQUAL(shift.action.IsAvailable(), TRUE, "Silence disabled Veilbound Shift")
	TEST_ASSERT_EQUAL(shift.cast_check(FALSE, lynx), TRUE, "Could not start Veilbound Shift")
	TEST_ASSERT_EQUAL(shift.perform(null, TRUE, lynx), FALSE, "Shift succeeded without a trail")
	TEST_ASSERT_EQUAL(shift.action.IsAvailable(), TRUE, "An empty trail list spent the cooldown")
	var/list/trail = list("name" = "garden", "loc" = spot)
	lynx.saved_trails += list(trail)
	TEST_ASSERT_EQUAL(shift.valid_trail(lynx, trail), FALSE, "Shift accepted the current tile")
	lynx.forceMove(get_step(spot, NORTH))
	TEST_ASSERT_EQUAL(shift.valid_trail(lynx, trail), TRUE, "Shift rejected a saved trail")
	lynx.saved_trails.Cut()
	TEST_ASSERT_EQUAL(shift.valid_trail(lynx, trail), FALSE, "Shift accepted a forgotten trail")

/datum/unit_test/planar_bite_and_fire
	var/datum/mind/player

/datum/unit_test/planar_bite_and_fire/Destroy()
	QDEL_NULL(player)
	return ..()

/datum/unit_test/planar_bite_and_fire/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/turf/neighbor = get_step(floor, NORTH)
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, floor)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human/consistent, neighbor)
	player = new
	player.transfer_to(fae)
	fae.alchemical_reserve = new(90)
	fae.alchemical_reserve.my_atom = fae
	fae.alchemical_reserve.add_reagent(/datum/reagent/water, 20)
	var/obj/item/reagent_containers/glass/bucket/bucket = allocate(/obj/item/reagent_containers/glass/bucket, floor)
	bucket.reagents.add_reagent(/datum/reagent/water, 105)
	var/obj/effect/proc_holder/spell/invoked/alchemical_bite/bite = allocate(/obj/effect/proc_holder/spell/invoked/alchemical_bite)
	fae.grant_planar_spell(bite)
	fae.silent = 10
	TEST_ASSERT_EQUAL(bite.action.IsAvailable(), TRUE, "Silence disabled Alchemical Bite")
	TEST_ASSERT_EQUAL(bite.cast_check(TRUE, fae), TRUE, "Silence prevented targeting Alchemical Bite")
	fae.silent = 0
	TEST_ASSERT(bite.cast(list(bucket), fae), "Bite did not fill an already partly full container")
	TEST_ASSERT_EQUAL(bucket.reagents.total_volume, 120, "Bite did not fill the bucket to capacity")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 5, "The excess should stay in the stomach")
	TEST_ASSERT_EQUAL(bite.cast(list(bucket), fae), FALSE, "A full bucket reversed the transfer")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 5, "A full bucket topped up a nonempty stomach")
	fae.alchemical_reserve.clear_reagents()
	TEST_ASSERT(bite.cast(list(bucket), fae), "An empty stomach could not draw from a full bucket")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 90, "Withdrawal did not fill the stomach")
	TEST_ASSERT_EQUAL(bucket.reagents.total_volume, 30, "Withdrawal lost liquid")
	bucket.reagents.add_reagent(/datum/reagent/water, 15)
	TEST_ASSERT(bite.cast(list(bucket), fae), "A full stomach could not pour into the bucket")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 15, "The bucket should only take 75 drams")
	var/started = world.time
	TEST_ASSERT(bite.cast(list(recipient), fae), "A valid dose did not reach the recipient")
	TEST_ASSERT(world.time - started >= 5 SECONDS, "Bite applied a dose before its warning time elapsed")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 10, "Bite didn't move exactly five drams")
	spawn(1)
		recipient.forceMove(get_step(neighbor, NORTH))
	TEST_ASSERT(!bite.cast(list(recipient), fae), "Moving away did not interrupt Bite")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 10, "An interrupted bite spent a dose")
	recipient.forceMove(neighbor)
	started = world.time
	spawn(1)
		SEND_SIGNAL(fae, COMSIG_MOB_LOGOUT)
	TEST_ASSERT(!bite.cast(list(recipient), fae), "The logout signal did not interrupt Bite")
	TEST_ASSERT(world.time - started < 5 SECONDS, "Logout did not stop the channel early")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 10, "Logging out spent an alchemical dose")
	TEST_ASSERT_EQUAL(fae.mind, player, "Logout test should preserve the familiar's mind and body")

	var/mob/living/carbon/human/species/familiar/planar/infernal/hound = allocate(/mob/living/carbon/human/species/familiar/planar/infernal, floor)
	var/obj/effect/proc_holder/spell/self/infernal_flame/surge/fire = allocate(/obj/effect/proc_holder/spell/self/infernal_flame/surge)
	fire.cast(list(), hound)
	fire.cast(list(), hound)
	var/hotspots = 0
	for(var/obj/effect/hotspot/hotspot in neighbor)
		hotspots++
	TEST_ASSERT_EQUAL(hotspots, 1, "Overlapping flames created multiple fires on a tile")

/datum/unit_test/planar_greater_earthen_durability/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/elemental/warden = allocate(/mob/living/carbon/human/species/familiar/planar/elemental, floor)
	var/obj/effect/proc_holder/spell/self/planar_shape/greater/spell = allocate(/obj/effect/proc_holder/spell/self/planar_shape/greater)
	var/obj/item/first = allocate(/obj/item/rogueweapon/hammer/iron, floor)
	var/obj/item/second = allocate(/obj/item/rogueweapon/shovel, floor)
	var/expected = round(first.max_integrity / 2)
	spell.bind_earthen_copy(first, warden)
	TEST_ASSERT_EQUAL(first.max_integrity, expected, "Greater Earthen Shaping left the full repair ceiling")
	TEST_ASSERT_EQUAL(first.obj_integrity, expected, "The conjured tool did not start at its own durability cap")
	spell.bind_earthen_copy(second, warden)
	TEST_ASSERT(QDELETED(first), "Conjuring a second tool left the first one behind")

/datum/unit_test/planar_ingredient_handling/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, floor)
	var/mob/living/carbon/human/helper = allocate(/mob/living/carbon/human/consistent, get_step(floor, NORTH))
	fae.alchemical_reserve = new(90)
	fae.alchemical_reserve.my_atom = fae
	for(var/mob/living/carbon/human/feeder in list(helper, fae))
		feeder.cmode = FALSE
		feeder.used_hand = feeder.active_hand_index
		var/obj/item/alch/herb = allocate(/obj/item/alch/urtica, floor)
		TEST_ASSERT(feeder.put_in_active_hand(herb), "Could not hold the ingredient")
		feeder.resolveAdjacentClick(fae, herb, "")
		TEST_ASSERT_EQUAL(length(fae.brew_ingredients), 1, "Feeding failed (self: [feeder == fae])")
		TEST_ASSERT_EQUAL(herb.loc, fae, "The ingredient left the familiar")
		TEST_ASSERT_NULL(feeder.get_active_held_item(), "The ingredient stayed in hand")
		var/obj/item/alch/duplicate = allocate(/obj/item/alch/urtica, floor)
		feeder.put_in_active_hand(duplicate)
		feeder.resolveAdjacentClick(fae, duplicate, "")
		TEST_ASSERT_EQUAL(feeder.get_active_held_item(), duplicate, "A duplicate ingredient left the hand")
		TEST_ASSERT_EQUAL(length(fae.brew_ingredients), 1, "A duplicate ingredient entered the stomach")
		feeder.dropItemToGround(duplicate)
		var/obj/item/alch/second = allocate(/obj/item/alch/symphitum, floor)
		feeder.put_in_active_hand(second)
		feeder.resolveAdjacentClick(fae, second, "")
		TEST_ASSERT_EQUAL(length(fae.brew_ingredients), 2, "Second ingredient was rejected")
		TEST_ASSERT_EQUAL(feeder.used_intent.type, INTENT_HELP, "Expected empty-hand Touch")
		feeder.resolveAdjacentClick(fae, null, "")
		TEST_ASSERT_EQUAL(feeder.get_active_held_item(), second, "Did not retrieve the last ingredient first")
		TEST_ASSERT_EQUAL(length(fae.brew_ingredients), 1, "Retrieval removed the wrong number of ingredients")
		feeder.dropItemToGround(second)
		feeder.resolveAdjacentClick(fae, null, "")
		TEST_ASSERT_EQUAL(feeder.get_active_held_item(), herb, "Could not retrieve the first ingredient")
		TEST_ASSERT_EQUAL(length(fae.brew_ingredients), 0, "Retrieved ingredient remained available for brewing")

	var/obj/item/alch/last = fae.get_active_held_item()
	fae.resolveAdjacentClick(fae, last, "")
	var/obj/item/alch/other = allocate(/obj/item/alch/symphitum, floor)
	fae.put_in_active_hand(other)
	fae.resolveAdjacentClick(fae, other, "")
	TEST_ASSERT_EQUAL(fae.brew_alchemical_reserve(), TRUE, "The familiar could not brew its own ingredients")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.get_reagent_amount(/datum/reagent/medicine/healthpot), 90, "Wrong self-fed yield")
	TEST_ASSERT(QDELETED(last) && QDELETED(other), "Brewing left the ingredients behind")

/datum/unit_test/planar_alchemical_brew_yield
	var/datum/mind/brewer

/datum/unit_test/planar_alchemical_brew_yield/Destroy()
	QDEL_NULL(brewer)
	return ..()

/datum/unit_test/planar_alchemical_brew_yield/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, floor)
	fae.alchemical_reserve = new(90)
	fae.alchemical_reserve.my_atom = fae
	var/obj/effect/proc_holder/spell/self/alchemical_stomach/brew = allocate(/obj/effect/proc_holder/spell/self/alchemical_stomach)
	var/obj/item/alch/a = allocate(/obj/item/alch/symphitum, fae)
	var/obj/item/alch/b = allocate(/obj/item/alch/urtica, fae)
	fae.brew_ingredients = list(a, b)
	fae.alchemical_reserve.add_reagent(/datum/reagent/water, 1)
	TEST_ASSERT(!brew.cast(list(), fae), "A capped 90-dram batch overfilled a partly occupied reserve")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 1, "An over-capacity attempt changed the reserve")
	TEST_ASSERT(!QDELETED(a) && !QDELETED(b), "An over-capacity attempt consumed ingredients")
	fae.alchemical_reserve.clear_reagents()
	TEST_ASSERT(brew.cast(list(), fae), "Standard healing potion failed to brew in an empty reserve")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.get_reagent_amount(/datum/reagent/medicine/healthpot), 90, "The 100-dram health potion recipe did not yield 90 drams")
	TEST_ASSERT(QDELETED(a) && QDELETED(b), "A completed brew did not consume both ingredients")
	var/datum/alch_cauldron_recipe/recipe = locate(/datum/alch_cauldron_recipe/health_potion) in GLOB.alch_cauldron_recipes
	TEST_ASSERT_EQUAL(recipe.output_reagents[/datum/reagent/medicine/healthpot], 100, "Sprite brewing changed the shared cauldron recipe")

	fae.alchemical_reserve.clear_reagents()
	fae.alchemical_reserve.add_reagent(/datum/reagent/water, 20)
	fae.brew_ingredients = list(allocate(/obj/item/alch/mentha, fae), allocate(/obj/item/alch/matricaria, fae))
	TEST_ASSERT(!brew.cast(list(), fae), "The brew cap bypassed the Expert skill requirement")
	brewer = new
	brewer.transfer_to(fae)
	fae.adjust_skillrank_up_to(/datum/skill/craft/alchemy, SKILL_LEVEL_EXPERT)
	TEST_ASSERT(brew.cast(list(), fae), "A smaller recipe failed despite having room in the reserve")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.get_reagent_amount(/datum/reagent/buff/perception), 30, "The smaller recipe's yield changed")
	TEST_ASSERT_EQUAL(fae.alchemical_reserve.total_volume, 50, "Brewing did not preserve the reagent already in the reserve")

/// Exercise all original awake mappings and the real spell-grant and nightfall paths.
/datum/unit_test/original_familiar_planar_kits/Run()
	var/list/representative_spells = list(
		"Ashcoiler" = /obj/effect/proc_holder/spell/self/infernal_warmth,
		"Cerberus" = /obj/effect/proc_holder/spell/self/infernal_warmth,
		"Emberdrake" = /obj/effect/proc_holder/spell/self/infernal_warmth,
		"Imp" = /obj/effect/proc_holder/spell/self/infernal_warmth,
		"Greater Hound" = /obj/effect/proc_holder/spell/self/familiar_create_stone,
		"Gravemoss Serpent" = /obj/effect/proc_holder/spell/self/familiar_create_stone,
		"Pondstone Toad" = /obj/effect/proc_holder/spell/self/familiar_create_stone,
		"Thornback Turtle" = /obj/effect/proc_holder/spell/self/familiar_create_stone,
		"Mist Lynx" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Rune Rat" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Glimmer Hare" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Hollow Antlerling" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Starfield Zad" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Vaporroot Wisp" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Ripplefox" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Whisper Stoat" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar,
		"Penumbral Stalker" = /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void,
	)
	var/turf/floor = run_loc_floor_bottom_left
	var/datum/familiar_prefs/prefs = new
	allocated += prefs
	var/list/picker_details = prefs.get_familiar_species_picker_details(GLOB.familiar_types)
	for(var/familiar_name in representative_spells)
		var/animal_type = GLOB.familiar_types[familiar_name]
		var/mob/living/carbon/human/species/familiar/planar/awake = allocate(GLOB.familiar_player_types[animal_type], floor)
		TEST_ASSERT(istype(awake), "[familiar_name] has no awake planar kit")
		var/mob/living/simple_animal/pet/familiar/mindless = allocate(animal_type, floor)
		TEST_ASSERT_NOTNULL(awake.buff_given, "[familiar_name] lost its summoner buff")
		TEST_ASSERT_EQUAL(awake.buff_given, mindless.buff_given, "[familiar_name] changed its summoner buff")
		TEST_ASSERT(!mindless.mind, "[familiar_name] mindless form has a mind")
		var/datum/mind/player_mind = allocate(/datum/mind)
		player_mind.transfer_to(awake)
		// The dynamic call lets this test also run on the original code.
		call(awake, "grant_awakening_abilities")()
		TEST_ASSERT(player_mind.get_spell(representative_spells[familiar_name], TRUE), "[familiar_name] did not get its expected starting spell")
		TEST_ASSERT(!player_mind.get_spell(/obj/effect/proc_holder/spell/invoked/consume_familiar, TRUE), "[familiar_name] acquired Consume")
		for(var/spell_type in mindless.inherent_spell)
			TEST_ASSERT(player_mind.get_spell(spell_type, TRUE), "[familiar_name] did not retain an original spell [spell_type]")
		for(var/spell_type in awake.first_night_spells + awake.second_night_spells)
			TEST_ASSERT(!player_mind.get_spell(spell_type, TRUE), "[familiar_name] started with a nightfall spell")
		var/starting_count = length(player_mind.spell_list)
		awake.on_planar_nightfall(SSdcs)
		TEST_ASSERT_EQUAL(awake.planar_tier, 1, "[familiar_name] did not reach its first tier")
		for(var/spell_type in awake.first_night_spells)
			TEST_ASSERT(player_mind.get_spell(spell_type, TRUE), "[familiar_name] missed a first-night spell")
		for(var/spell_type in awake.second_night_spells)
			TEST_ASSERT(!player_mind.get_spell(spell_type, TRUE), "[familiar_name] received a second-night spell early")
		awake.on_planar_nightfall(SSdcs)
		TEST_ASSERT_EQUAL(awake.planar_tier, 2, "[familiar_name] did not reach its second tier")
		for(var/spell_type in awake.second_night_spells)
			TEST_ASSERT(player_mind.get_spell(spell_type, TRUE), "[familiar_name] missed a second-night spell")
		awake.on_planar_nightfall(SSdcs)
		TEST_ASSERT_EQUAL(length(player_mind.spell_list), starting_count + length(awake.first_night_spells) + length(awake.second_night_spells), "[familiar_name] did not receive exactly one copy of each spell")
		for(var/obj/effect/proc_holder/spell/ability as anything in player_mind.spell_list)
			TEST_ASSERT_EQUAL(ability.required_familiar_body?.resolve(), awake, "[familiar_name] received a spell that can follow its mind off its body")
		var/description = picker_details[familiar_name]["description_details"]
		TEST_ASSERT(findtext(description, "At awakening") && findtext(description, "First night") && findtext(description, "Second night") && findtext(description, "Summoner bond"), "[familiar_name] is missing picker progression or bond text")
		if(familiar_name == "Whisper Stoat")
			TEST_ASSERT(player_mind.get_spell(/obj/effect/proc_holder/spell/self/phantasm_fade, TRUE) && !player_mind.get_spell(/obj/effect/proc_holder/spell/self/fey_shroud, TRUE), "Whisper Stoat should have one invisibility spell, named Phantasm Fade")
		if(istype(awake, /mob/living/carbon/human/species/familiar/planar/sprite))
			var/mob/living/carbon/human/species/familiar/planar/sprite/fae_body = awake
			TEST_ASSERT_EQUAL(fae_body.alchemical_reserve.maximum_volume, 90, "[familiar_name] did not gain a reagent reserve")
			var/should_fly = istype(fae_body, /mob/living/carbon/human/species/familiar/vaporroot_wisp) || istype(fae_body, /mob/living/carbon/human/species/familiar/starfield_crow)
			TEST_ASSERT_EQUAL(fae_body.flight_capable, should_fly, "[familiar_name] has the wrong flight capability")
		var/mob/living/carbon/human/species/familiar/planar/drakeling/drakeling = allocate(/mob/living/carbon/human/species/familiar/planar/drakeling, floor)
		var/mob/living/simple_animal/pet/familiar/consumable = mindless
		var/expected_consumable = (familiar_name != "Greater Hound" && familiar_name != "Penumbral Stalker")
		TEST_ASSERT_EQUAL(drakeling.can_consume(consumable), expected_consumable, "[familiar_name] changed its mindless Consume eligibility")
		TEST_ASSERT_EQUAL(drakeling.can_consume(awake), FALSE, "[familiar_name] became eligible for Consume after awakening")
		if(expected_consumable)
			var/plane = consumable.familiar_plane
			var/datum/mind/drakeling_mind = allocate(/datum/mind)
			drakeling_mind.transfer_to(drakeling)
			TEST_ASSERT_EQUAL(drakeling.finish_consume(consumable), TRUE, "Consume failed on mindless [familiar_name]")
			TEST_ASSERT(QDELETED(consumable) && (plane in drakeling.consumed_essences), "Consume did not remove mindless [familiar_name] and record its essence")
			qdel(drakeling_mind)
		qdel(player_mind)

	var/mob/living/carbon/human/species/familiar/planar/toad = allocate(GLOB.familiar_player_types[GLOB.familiar_types["Pondstone Toad"]], floor)
	var/datum/mind/toad_mind = allocate(/datum/mind)
	toad_mind.transfer_to(toad)
	call(toad, "grant_awakening_abilities")()
	var/obj/item/natural/stone/shell = allocate(/obj/item/natural/stone, floor)
	var/obj/effect/proc_holder/spell/self/stillness_of_stone/stillness = toad_mind.get_spell(/obj/effect/proc_holder/spell/self/stillness_of_stone, TRUE)
	stillness.cast(user = toad)
	TEST_ASSERT_EQUAL(toad.stoneform, TRUE, "Pondstone lost its stone disguise")
	TEST_ASSERT_EQUAL(toad.enter_planar_shell(shell), FALSE, "The Toad could overlap its stone disguise with a planar shell")
	stillness.cast(user = toad)
	TEST_ASSERT_EQUAL(toad.enter_planar_shell(shell), TRUE, "The Toad could not enter a shell after leaving its disguise")
	TEST_ASSERT_EQUAL(stillness.cast_check(TRUE, toad), FALSE, "The Toad could cast Stillness of Stone from inside a shell")
	toad.leave_planar_shell()
	TEST_ASSERT_EQUAL(toad.stoneform, FALSE, "Leaving the shell changed the Toad's disguise")
	qdel(toad_mind)

/// Familiar invisibility should last until the currently active effect expires.
/datum/unit_test/familiar_invisibility_overlap/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, floor)
	var/mob/living/carbon/human/species/familiar/hollow_antlerling/antlerling = allocate(/mob/living/carbon/human/species/familiar/hollow_antlerling, floor)
	var/obj/effect/proc_holder/spell/self/fey_shroud/shroud = allocate(/obj/effect/proc_holder/spell/self/fey_shroud)
	var/obj/effect/proc_holder/spell/self/verdant_veil/veil = allocate(/obj/effect/proc_holder/spell/self/verdant_veil)

	shroud.cast(list(), fae)
	var/long_expiry = fae.mob_timers[MT_INVISIBILITY]
	TEST_ASSERT(long_expiry > world.time + 5 SECONDS, "Fey Shroud did not set its normal longer duration")
	veil.cast(list(), antlerling)
	TEST_ASSERT_EQUAL(fae.mob_timers[MT_INVISIBILITY], long_expiry, "Verdant Veil cut an active Fey Shroud short")

	fae.set_invisibility_expiry(0)
	veil.cast(list(), antlerling)
	var/short_expiry = fae.mob_timers[MT_INVISIBILITY]
	TEST_ASSERT_EQUAL(short_expiry, world.time + 5 SECONDS, "Verdant Veil did not set its normal shorter duration")
	shroud.cast(list(), fae)
	var/replacement_expiry = fae.mob_timers[MT_INVISIBILITY]
	TEST_ASSERT(replacement_expiry > short_expiry, "Fey Shroud did not extend Verdant Veil")
	sleep(6 SECONDS)
	TEST_ASSERT_EQUAL(fae.mob_timers[MT_INVISIBILITY], replacement_expiry, "An obsolete timer changed the longer duration")
	TEST_ASSERT_EQUAL(fae.alpha, 0, "The old Verdant Veil timer revealed a familiar still under Fey Shroud")
	sleep(replacement_expiry - world.time + 2 SECONDS)
	TEST_ASSERT_EQUAL(fae.alpha, initial(fae.alpha), "Fey Shroud did not reveal the familiar when the longer effect ended")

/// A Starseer reveal should cancel the spell so a fresh Veil can hide the target again.
/datum/unit_test/familiar_invisibility_reveal/Run()
	var/turf/floor = run_loc_floor_bottom_left
	var/mob/living/carbon/human/species/familiar/planar/sprite/fae = allocate(/mob/living/carbon/human/species/familiar/planar/sprite, floor)
	var/mob/living/carbon/human/species/familiar/hollow_antlerling/antlerling = allocate(/mob/living/carbon/human/species/familiar/hollow_antlerling, floor)
	var/mob/living/carbon/human/species/familiar/starfield_crow/zad = allocate(/mob/living/carbon/human/species/familiar/starfield_crow, floor)
	var/obj/effect/proc_holder/spell/self/fey_shroud/shroud = allocate(/obj/effect/proc_holder/spell/self/fey_shroud)
	var/obj/effect/proc_holder/spell/self/starseers_cry/cry = allocate(/obj/effect/proc_holder/spell/self/starseers_cry)
	var/obj/effect/proc_holder/spell/self/verdant_veil/veil = allocate(/obj/effect/proc_holder/spell/self/verdant_veil)
	shroud.cast(list(), fae)
	TEST_ASSERT(fae.mob_timers[MT_INVISIBILITY] > world.time + 5 SECONDS, "Fey Shroud did not apply before the Starseer reveal")
	cry.cast(list(), zad)
	TEST_ASSERT_EQUAL(fae.mob_timers[MT_INVISIBILITY], world.time, "Starseer's Cry left a revealed target's invisibility timer active")
	veil.cast(list(), antlerling)
	TEST_ASSERT_EQUAL(fae.mob_timers[MT_INVISIBILITY], world.time + 5 SECONDS, "A revealed target could not receive a fresh Verdant Veil")
