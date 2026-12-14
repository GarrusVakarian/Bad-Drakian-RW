
// Base class for body altering drugs. Holds some common functionality.
/datum/reagent/medicine/body_altering
	name = "Body Alteration"
	description = "Base liquid for body alteration. Does nothing."
	reagent_state = LIQUID
	color = "#FFFFFF"
	taste_description = "nothing"
	overdose_threshold = 0
	metabolization_rate = 0.01 * REAGENTS_METABOLISM // It lingers in the system.
	alpha = 173
	var/dosage = 4 // Four dram per dosage, to account for metabolism when drinking 5u dispersed over a 25u cup.

// Sets volume to zero so dosage checks will always fail. Should be called at the start of every subclass' on_mob_life.
/datum/reagent/medicine/body_altering/on_mob_life(mob/living/carbon/M)
	if(!M?.client?.prefs?.transform_druggable)
		volume = 0
		return
	..()

// Attempts to consume one dosage of reagents.
// Returns TRUE if successful (enough reagent was present) and FALSE otherwise.
/datum/reagent/medicine/body_altering/proc/consume_dosage(mob/living/carbon/M)
	// Maybe sanitize M here?
	if(volume < dosage)
		return FALSE
	M?.reagents?.remove_reagent(type, dosage) // type is a built-in variable.
	return TRUE

// Customizes the passed organ based on the passed mob's client's prefs.
// Does nothing if the mob has no client or if the client has no prefs.
/datum/reagent/medicine/body_altering/proc/customize_organ(mob/living/carbon/M, obj/item/organ/O)
	var/datum/preferences/cprefs = M?.client?.prefs
	if(cprefs)
		cprefs.customize_organ(O)

// Returns the organ_dna attached to the specified customizer_type for the given mob.
// Returns null if the mob has no client or if the client has no prefs or if the mob is not a human.
/datum/reagent/medicine/body_altering/proc/get_organ_dna(mob/living/carbon/human/M, customizer_type)
	if(!istype(M))
		return null
	if(!ispath(customizer_type, /datum/customizer_entry))
		return null
	var/datum/preferences/cprefs = M?.client?.prefs
	if(!cprefs)
		return null
	var/datum/customizer_entry/entry = locate(customizer_type) in cprefs?.customizer_entries
	if(!entry)
		return null
	var/datum/customizer_choice/customizer_choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
	//var/datum/customizer/customizer = CUSTOMIZER(entry.customizer_type)
	return customizer_choice.create_organ_dna(entry, cprefs)

// Dick++, enlarges pintles or grows one if it isn't there yet.
/datum/reagent/medicine/body_altering/manner
	name = "Pintle Grower"
	description = "Increases the size of your pintle. Grows a pintle if you don't have one."
	color = "#0000FF"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/manner/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return

	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		var/datum/organ_dna/penis/dna = get_organ_dna(M, /datum/customizer_entry/organ/penis)
		var/obj/item/organ/penis/penis_new
		if(dna && istype(dna))
			penis_new = new dna.organ_type
			dna.imprint_organ(penis_new)
		else
			penis_new = new /obj/item/organ/penis()
		penis_new.penis_size = MIN_PENIS_SIZE
		penis_new.Insert(M, TRUE, FALSE)
		M.update_body()
		return

	if(penis.penis_size >= MAX_PENIS_SIZE)
		return
	penis.penis_size = penis.penis_size + 1
	M.update_body()

// Dick-, shrinks pintles.
/datum/reagent/medicine/body_altering/fulmanne
	name = "Pintle Reducer"
	description = "Reduces the size of your pintle."
	color = "#A000FF"
	taste_description = "estrogen"
	var/remove_penis = FALSE

// Dick--, shrinks pintles and removes small pintles.
/datum/reagent/medicine/body_altering/fulmanne/fulmanner
	name = "Pintle Remover"
	description = "Reduces the size of your pintle. Removes your pintle if it's sufficiently tiny."
	color = "#FF00A0"
	remove_penis = TRUE

/datum/reagent/medicine/body_altering/fulmanne/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		return
	if((penis.penis_size <= MIN_PENIS_SIZE) && remove_penis)
		penis.Remove(M)
		qdel(penis)
		M.update_body()
		return
	if(penis.penis_size <= MIN_PENIS_SIZE)
		return
	penis.penis_size = penis.penis_size - 1
	M.update_body()

// Boobs+, enlarges boobs.
/datum/reagent/medicine/body_altering/womanne
	name = "Breast Enhancer"
	description = "Increases the size of your boobs. Grows boobs if you don't have any."
	color = "#FFC0CB"
	taste_description = "estrogen"

/datum/reagent/medicine/body_altering/womanne/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return

	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(!breasts)
		var/datum/organ_dna/breasts/dna = get_organ_dna(M, /datum/customizer_entry/organ/breasts)
		var/obj/item/organ/breasts/breasts_new
		if(dna && istype(dna))
			breasts_new = new dna.organ_type
			dna.imprint_organ(breasts_new)
		else
			breasts_new = new /obj/item/organ/breasts()
		breasts_new.breast_size = MIN_BREASTS_SIZE + 1
		breasts_new.Insert(M, TRUE, FALSE)
		M.update_body()
		return

	if(breasts.breast_size >= MAX_STANDARD_BREASTS_SIZE)
		return
	breasts.breast_size = breasts.breast_size + 1 // Doesn't really do anything visually for pecs, but whatever.
	M.update_body()

// Boobs-, shrinks boobs.
/datum/reagent/medicine/body_altering/womanno
	name = "Breast Reducer"
	description = "Reduces the size of your boobs."
	color = "#00A000"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/womanno/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(!breasts)
		return
	if(breasts.breast_size <= MIN_BREASTS_SIZE)
		return
	breasts.breast_size = breasts.breast_size - 1 // Doesn't really do anything for pecs, but whatever. We'll figure those out later.
	M.update_body()

// Pussy+, adds a pussy.
/datum/reagent/medicine/body_altering/pregante
	name = "Pussy Grower"
	description = "Makes you grow a pussy."
	color = "#FE01B1"
	taste_description = "estrogen"

/datum/reagent/medicine/body_altering/pregante/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/vagina/vagina = M.getorganslot(ORGAN_SLOT_VAGINA)
	if(vagina)
		return

	var/datum/organ_dna/vagina/dna = get_organ_dna(M, /datum/customizer_entry/organ/vagina)
	var/obj/item/organ/vagina/vagina_new
	if(dna && istype(dna))
		vagina_new = new dna.organ_type
		dna.imprint_organ(vagina_new)
	else
		vagina_new = new /obj/item/organ/vagina()
	vagina_new.Insert(M, TRUE, FALSE)
	M.update_body()

// Pussy-, removes a pussy.
/datum/reagent/medicine/body_altering/noslitto
	name = "Pussy Remover"
	description = "Removes your pussy, if you have one."
	color = "#01FE4E"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/noslitto/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/vagina/vagina = M.getorganslot(ORGAN_SLOT_VAGINA)
	if(!vagina)
		return
	vagina.Remove(M)
	qdel(vagina)
	M.update_body()

// Balls++, enlarges balls or grows them if they aren't there yet.
/datum/reagent/medicine/body_altering/bouler
	name = "Ball Grower"
	description = "Increases the size of your balls. Grows a pair of balls if you don't have any."
	color = "#00FFFF"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/bouler/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return

	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(!testicles)
		var/datum/organ_dna/testicles/dna = get_organ_dna(M, /datum/customizer_entry/organ/testicles)
		var/obj/item/organ/testicles/testicles_new
		if(dna && istype(dna))
			testicles_new = new dna.organ_type
			dna.imprint_organ(testicles_new)
		else
			testicles_new = new /obj/item/organ/testicles()
		testicles_new.ball_size = MIN_TESTICLES_SIZE
		testicles_new.Insert(M, TRUE, FALSE)
		M.update_body()
		return

	if(testicles.ball_size >= MAX_TESTICLES_SIZE)
		return
	testicles.ball_size = testicles.ball_size + 1
	M.update_body()

// Balls-, shrinks balls.
/datum/reagent/medicine/body_altering/acci
	name = "Ball Reducer"
	description = "Reduces the size of your balls."
	color = "#A000FF"
	taste_description = "estrogen"
	var/remove_balls = FALSE

// Balls--, shrinks balls and removes small balls.
/datum/reagent/medicine/body_altering/acci/accipi
	name = "Ball Remover"
	description = "Reduces the size of your balls. Removes your balls if they're sufficiently tiny."
	color = "#FF00A0"
	remove_balls = TRUE

/datum/reagent/medicine/body_altering/acci/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(!testicles)
		return
	if((testicles.ball_size <= MIN_TESTICLES_SIZE) && remove_balls)
		testicles.Remove(M)
		qdel(testicles)
		M.update_body()
		return
	if(testicles.ball_size <= MIN_TESTICLES_SIZE)
		return
	testicles.ball_size = testicles.ball_size - 1
	M.update_body()


// Bottles containing all of these.

// Dick++
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/manner
	list_reagents = list(/datum/reagent/medicine/body_altering/manner = 30)
	desc = "A small vial labeled as containing Manner, a pintle growing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/manner
	list_reagents = list(/datum/reagent/medicine/body_altering/manner = 50)
	desc = "A bottle labeled as containing Manner, a pintle growing compound."

// Dick-
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/fulmanne
	list_reagents = list(/datum/reagent/medicine/body_altering/fulmanne = 30)
	desc = "A small vial labeled as containing Fulmanne, a pintle shrinking compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/fulmanne
	list_reagents = list(/datum/reagent/medicine/body_altering/fulmanne = 50)
	desc = "A bottle labeled as containing Fulmanne, a pintle shrinking compound."

// Dick--
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/fulmanner
	list_reagents = list(/datum/reagent/medicine/body_altering/fulmanne/fulmanner = 30)
	desc = "A small vial labeled as containing Fulmanner, a pintle removing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/fulmanner
	list_reagents = list(/datum/reagent/medicine/body_altering/fulmanne/fulmanner = 50)
	desc = "A bottle labeled as containing Fulmanner, a pintle removing compound."

// Boobs+
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/womanne
	list_reagents = list(/datum/reagent/medicine/body_altering/womanne = 30)
	desc = "A small vial labeled as containing Womanne, a breast size increasing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/womanne
	list_reagents = list(/datum/reagent/medicine/body_altering/womanne = 50)
	desc = "A bottle labeled as containing Womanne, a breast size increasing compound."

// Boobs-
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/womanno
	list_reagents = list(/datum/reagent/medicine/body_altering/womanno = 30)
	desc = "A small vial labeled as containing Womanno, a breast shrinking compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/womanno
	list_reagents = list(/datum/reagent/medicine/body_altering/womanno = 50)
	desc = "A bottle labeled as containing Womanno, a breast shrinking compound."

// Pussy+
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/pregante
	list_reagents = list(/datum/reagent/medicine/body_altering/pregante = 30)
	desc = "A small vial labeled as containing Pregante, a pussy growing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/pregante
	list_reagents = list(/datum/reagent/medicine/body_altering/pregante = 50)
	desc = "A bottle labeled as containing Pregante, a pussy growing compound."

// Pussy-
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/noslitto
	list_reagents = list(/datum/reagent/medicine/body_altering/noslitto = 30)
	desc = "A small vial labeled as containing Noslitto, a pussy removing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/noslitto
	list_reagents = list(/datum/reagent/medicine/body_altering/noslitto = 50)
	desc = "A bottle labeled as containing Noslitto, a pussy removing compound."

// Balls++
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/bouler
	list_reagents = list(/datum/reagent/medicine/body_altering/bouler = 30)
	desc = "A small vial labeled as containing Bouler, a ballsack growing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/bouler
	list_reagents = list(/datum/reagent/medicine/body_altering/bouler = 50)
	desc = "A bottle labeled as containing Bouler, a ballsack growing compound."

// Balls-
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/acci
	list_reagents = list(/datum/reagent/medicine/body_altering/acci = 30)
	desc = "A small vial labeled as containing Acci, a ballsack shrinking compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/acci
	list_reagents = list(/datum/reagent/medicine/body_altering/acci = 50)
	desc = "A bottle labeled as containing Acci, a ballsack shrinking compound."

// Balls--
/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/accipi
	list_reagents = list(/datum/reagent/medicine/body_altering/acci/accipi = 30)
	desc = "A small vial labeled as containing Accipi, a ballsack removing compound."

/obj/item/reagent_containers/glass/bottle/rogue/body_altering/accipi
	list_reagents = list(/datum/reagent/medicine/body_altering/acci/accipi = 50)
	desc = "A bottle labeled as containing Accipi, a ballsack removing compound."

// Bag holding all of them at once.
/obj/item/storage/roguebag/body_altering_potions
	populate_contents = list(
		/obj/item/reagent_containers/glass/bottle/rogue/body_altering/manner,
		/obj/item/reagent_containers/glass/bottle/rogue/body_altering/fulmanne,
		/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/fulmanner,
		/obj/item/reagent_containers/glass/bottle/rogue/body_altering/womanne,
		/obj/item/reagent_containers/glass/bottle/rogue/body_altering/womanno,
		/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/pregante,
		/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/noslitto,
		/obj/item/reagent_containers/glass/bottle/rogue/body_altering/bouler,
		/obj/item/reagent_containers/glass/bottle/rogue/body_altering/acci,
		/obj/item/reagent_containers/glass/bottle/alchemical/body_altering/accipi
	)


// Loadout items for a mixture of bottles and vials.

// Dick++
/datum/loadout_item/manner
	name = "Manner"
	path = /obj/item/reagent_containers/glass/bottle/rogue/body_altering/manner
	sort_category = "Personal Care"
	triumph_cost = 1

// Dick-
/datum/loadout_item/fulmanne
	name = "Fulmanne"
	path = /obj/item/reagent_containers/glass/bottle/rogue/body_altering/fulmanne
	sort_category = "Personal Care"
	triumph_cost = 1

// Dick--
/datum/loadout_item/fulmanner
	name = "Fulmanner"
	path = /obj/item/reagent_containers/glass/bottle/alchemical/body_altering/fulmanner
	sort_category = "Personal Care"
	triumph_cost = 1

// Boobs+
/datum/loadout_item/womanne
	name = "Womanne"
	path = /obj/item/reagent_containers/glass/bottle/rogue/body_altering/womanne
	sort_category = "Personal Care"
	triumph_cost = 1

// Boobs-
/datum/loadout_item/womanno
	name = "Womanno"
	path = /obj/item/reagent_containers/glass/bottle/rogue/body_altering/womanno
	sort_category = "Personal Care"
	triumph_cost = 1

// Pussy+
/datum/loadout_item/pregante
	name = "Pregante"
	path = /obj/item/reagent_containers/glass/bottle/alchemical/body_altering/pregante
	sort_category = "Personal Care"
	triumph_cost = 1

// Pussy-
/datum/loadout_item/noslitto
	name = "Noslitto"
	path = /obj/item/reagent_containers/glass/bottle/alchemical/body_altering/noslitto
	sort_category = "Personal Care"
	triumph_cost = 1

// Balls++
/datum/loadout_item/bouler
	name = "Bouler"
	path = /obj/item/reagent_containers/glass/bottle/rogue/body_altering/bouler
	sort_category = "Personal Care"
	triumph_cost = 1

// Balls-
/datum/loadout_item/acci
	name = "Acci"
	path = /obj/item/reagent_containers/glass/bottle/rogue/body_altering/acci
	sort_category = "Personal Care"
	triumph_cost = 1

// Balls--
/datum/loadout_item/accipi
	name = "Accipi"
	path = /obj/item/reagent_containers/glass/bottle/alchemical/body_altering/accipi
	sort_category = "Personal Care"
	triumph_cost = 1


// Quirk for a bag with all of them.
/datum/quirk/bodyshaper
	name = "Body Shaper"
	desc = "I have a keen interest in shaping the bodies of myself and those around me. I keep a sack full of body-altering potions, stashed for just the right moment in time."
	custom_text = "Adds a Bag of Body Altering Potions containing a set of draughts -- which can be used to grow, shrink, add or remove genitalia and boobs -- to your stash."
	added_stashed_items = list("Bag of Body Altering Potions" = /obj/item/storage/roguebag/body_altering_potions)
	point_cost = 3


// Crafting recipes

// I'll leave it to someone else to make alchemical recipes for this stuff. For now, it being in the loadout is plenty.


// Silverface datums

// Again, I'll leave it up to someone else to add these potions to the apothecary silverface.
