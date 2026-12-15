// All of the different body-altering reagents.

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
		add_dick(M, MIN_PENIS_SIZE)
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
		remove_dick(M)
		return
	if(penis.penis_size <= MIN_PENIS_SIZE)
		return
	penis.penis_size = penis.penis_size - 1
	M.update_body()

// Boobs+, enlarges boobs.
/datum/reagent/medicine/body_altering/womanne
	name = "Breast Enhancer"
	description = "Increases the size of your boobs. Grows boobs if you don't have any."
	color = "#FF7AA2"
	taste_description = "estrogen"

/datum/reagent/medicine/body_altering/womanne/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return

	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(!breasts)
		add_boobs(M, MIN_BREASTS_SIZE + 1)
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
	add_pussy(M)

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
	remove_pussy(M)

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
		add_balls(M, MIN_TESTICLES_SIZE)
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
		remove_balls(M)
		return
	if(testicles.ball_size <= MIN_TESTICLES_SIZE)
		return
	testicles.ball_size = testicles.ball_size - 1
	M.update_body()

// Estrogen, to be put in pills. Soft-feminizes you.
/datum/reagent/medicine/body_altering/estrogen
	name = "Estrogen"
	description = "Feminizes you. Shrinks your pintle. Shrinks your balls. If you have tits, they will grow."
	color = "#FF7AA2"
	taste_description = "estrogen"

/datum/reagent/medicine/body_altering/estrogen/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return

	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	if(penis && (penis.penis_size > MIN_PENIS_SIZE))
		penis.penis_size = penis.penis_size - 1

	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(breasts && (breasts.breast_size > MIN_BREASTS_SIZE) && (breasts.breast_size < MAX_BREASTS_SIZE)) // Flatties stay flat.
		breasts.breast_size = breasts.breast_size + 1

	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(testicles && (testicles.ball_size > MIN_TESTICLES_SIZE))
		testicles.ball_size = testicles.ball_size - 1

	M.update_body()

// Testosterone, to be put in pills. Soft-masculinizes you.
/datum/reagent/medicine/body_altering/testosterone
	name = "Testosterone"
	description = "Makes you more masculine. Enlarges your pintle and balls, if you have them. Your tits will shrink."
	color = "#6CA0DC"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/testosterone/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return

	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	if(penis && (penis.penis_size < MAX_PENIS_SIZE))
		penis.penis_size = penis.penis_size + 1

	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(breasts && (breasts.breast_size > MIN_BREASTS_SIZE))
		breasts.breast_size = breasts.breast_size - 1

	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(testicles && (testicles.ball_size < MAX_TESTICLES_SIZE))
		testicles.ball_size = testicles.ball_size + 1

	M.update_body()
