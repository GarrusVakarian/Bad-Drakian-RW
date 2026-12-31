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
		to_chat(M, span_info("I just grew a cock!"))
		return
	if(penis.penis_size >= MAX_PENIS_SIZE)
		to_chat(M, span_info("My shaft can't get any bigger than this!"))
		return

	to_chat(M, span_info("My dick is growing larger!"))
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
		to_chat(M, span_info("My member just shrunk to nothing..."))
		return
	if(penis.penis_size <= MIN_PENIS_SIZE)
		to_chat(M, span_info("My cock can't get any smaller than this..."))
		return

	to_chat(M, span_info("My dick is growing smaller..."))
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
		to_chat(M, span_info("My chest feels heavier than usual."))
		return
	if(breasts.breast_size >= MAX_STANDARD_BREASTS_SIZE)
		to_chat(M, span_info("My tits can't get any bigger than this!"))
		return

	to_chat(M, span_info("My breasts are growing."))
	breasts.breast_size = breasts.breast_size + 1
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
	if(!breasts || (breasts.breast_size <= MIN_BREASTS_SIZE))
		to_chat(M, span_info("My chest is already as flat as it gets..."))
		return

	to_chat(M, span_info("My tits are growing smaller."))
	breasts.breast_size = breasts.breast_size - 1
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
		to_chat(M, span_info("I already have a pussy..."))
		return
	to_chat(M, span_info("I just grew a pussy!"))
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
	var/obj/item/organ/vagina/vagina = M.getorganslot(ORGAN_SLOT_VAGINA)
	if(!vagina)
		to_chat(M, span_info("I don't have a pussy..."))
		return
	to_chat(M, span_info("My pussy is gone!"))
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
		to_chat(M, span_info("I just grew some balls!"))
		return
	if(testicles.ball_size >= MAX_TESTICLES_SIZE)
		to_chat(M, span_info("My nuts can't get any bigger than this!"))
		return

	to_chat(M, span_info("My balls are growing bigger!"))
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
		to_chat(M, span_info("My balls just disappeared..."))
		return
	if(testicles.ball_size <= MIN_TESTICLES_SIZE)
		to_chat(M, span_info("My nuts can't get any smaller than this..."))
		return

	to_chat(M, span_info("My balls feel smaller than before..."))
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
		to_chat(M, span_info("My dick is growing smaller..."))
		penis.penis_size = penis.penis_size - 1

	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(breasts && (breasts.breast_size > MIN_BREASTS_SIZE) && (breasts.breast_size < MAX_BREASTS_SIZE)) // Flatties stay flat.
		to_chat(M, span_info("My chest feels heavier."))
		breasts.breast_size = breasts.breast_size + 1

	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(testicles && (testicles.ball_size > MIN_TESTICLES_SIZE))
		to_chat(M, span_info("My balls are shrinking..."))
		testicles.ball_size = testicles.ball_size - 1

	to_chat(M, span_info("I feel more feminine."))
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
		to_chat(M, span_info("My dick is growing bigger!"))
		penis.penis_size = penis.penis_size + 1

	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	if(breasts && (breasts.breast_size > MIN_BREASTS_SIZE))
		to_chat(M, span_info("My boobs are just a little smaller."))
		breasts.breast_size = breasts.breast_size - 1

	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(testicles && (testicles.ball_size < MAX_TESTICLES_SIZE))
		to_chat(M, span_info("My balls feel heftier."))
		testicles.ball_size = testicles.ball_size + 1

	to_chat(M, span_info("I feel more masculine."))
	M.update_body()

// GrowBigger, increases your sprite size.
/datum/reagent/medicine/body_altering/grobiga
	name = "Grobiga"
	description = "Makes your body grow."
	color = "#C47608"
	taste_description = "tangerine juice"
	var/step_size = 0.05 // How much larger the mob gets per dosage.
	var/max_size = BODY_SIZE_MAX // Maximum sprite size.

/datum/reagent/medicine/body_altering/grobiga/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	if(!M || !M.dna || !M.dna.features || !M.dna.features["body_size"])
		return

	var/current_size = M.dna.features["body_size"]
	if(current_size >= max_size)
		to_chat(M, span_info("I'm already as large as they get."))
		return

	to_chat(M, span_info("I'm growing larger!"))
	M.dna.features["body_size"] = min(current_size + step_size, max_size)
	M.dna.update_body_size()
	M.regenerate_icons()
	M.update_body()

// GrowSmaller, decreases your sprite size.
/datum/reagent/medicine/body_altering/grosmolla
	name = "Grosmolla"
	description = "Makes your body shrink."
	color = "#43182F"
	taste_description = "blackberries"
	var/step_size = 0.05 // How much larger the mob gets per dosage.
	var/min_size = BODY_SIZE_MIN // Minimum sprite size.

/datum/reagent/medicine/body_altering/grosmolla/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	if(!M || !M.dna || !M.dna.features || !M.dna.features["body_size"])
		return

	var/current_size = M.dna.features["body_size"]
	if(current_size <= min_size)
		to_chat(M, span_info("I'm already as small as they get."))
		return

	to_chat(M, span_info("I'm growing smaller..."))
	M.dna.features["body_size"] = max(current_size - step_size, min_size)
	M.dna.update_body_size()
	M.regenerate_icons()
	M.update_body()
