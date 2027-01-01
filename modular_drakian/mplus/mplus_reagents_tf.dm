// Body transformation reagents.
/datum/reagent/medicine/body_altering/transformation/
	dosage = 9

// Sets volume to zero so dosage checks will always fail. Should be called at the start of every subclass' on_mob_life.
/datum/reagent/medicine/body_altering/transformation/on_mob_life(mob/living/carbon/M)
	if(!M?.client?.prefs?.body_transform_druggable)
		to_chat(M, span_info("I feel like I just drank something weird."))
		volume = 0
		return
	..()

// MaleFrame, gives you a male frame and he/him pronouns.
/datum/reagent/medicine/body_altering/transformation/mafra
	name = "Male Frame"
	description = "Gives you a masculine frame and male pronouns."
	color = "#6CA0DC"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/transformation/mafra/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	M.gender = "male"
	M.pronouns = "he/him"
	M.update_body()
	M.regenerate_icons()
	to_chat(M, span_info("I feel more masculine."))

// FemaleFrame, gives you a female frame and she/her pronouns.
/datum/reagent/medicine/body_altering/transformation/femafra
	name = "Female Frame"
	description = "Gives you a masculine frame and female pronouns."
	color = "#FF7AA2"
	taste_description = "estrogen"

/datum/reagent/medicine/body_altering/transformation/femafra/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	M.gender = "female"
	M.pronouns = "she/her"
	M.update_body()
	M.regenerate_icons()
	to_chat(M, span_info("I feel more feminine."))

// Instant transformation reagents.

// BecomeMan, turns you into a man. Instant transformation.
/datum/reagent/medicine/body_altering/transformation/becoma
	name = "Male Transformation"
	description = "Turns you into a man. Removes your pussy. Removes your titties. Give you a pintle. Gives you balls."
	color = "#6CA0DC"
	taste_description = "testosterone"

/datum/reagent/medicine/body_altering/transformation/becoma/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	if(!testicles)
		add_balls(M)
	if(!penis)
		add_dick(M)
	remove_pussy(M)
	remove_boobs(M)
	M.gender = "male"
	M.pronouns = "he/him"
	M.update_body()
	M.regenerate_icons()
	to_chat(M, span_info("I have turned into a man!"))

// BecomeWoman, turns you into a woman. Instant transformation.
/datum/reagent/medicine/body_altering/transformation/becowoma
	name = "Female Transformation"
	description = "Turns you into a woman. Removes your pintle. Removes your balls. Gives you a pussy. Gives you titties."
	color = "#FF7AA2"
	taste_description = "estrogen"

/datum/reagent/medicine/body_altering/transformation/becowoma/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	var/obj/item/organ/vagina/vagina = M.getorganslot(ORGAN_SLOT_VAGINA)
	if(!breasts)
		add_boobs(M)
	if(!vagina)
		add_pussy(M)
	remove_dick(M)
	remove_balls(M)
	M.gender = "female"
	M.pronouns = "she/her"
	M.update_body()
	M.regenerate_icons()
	to_chat(M, span_info("I have turned into a woman!"))

// BecomeDickgirl, turns you into a dickgirl. Instant transformation.
/datum/reagent/medicine/body_altering/transformation/becodigi
	name = "Dickgirl Transformation"
	description = "Turns you into a dickgirl. Removes your pussy. Gives you a pintle. Gives you balls. Gives you titties."
	color = "#9D93C9"
	taste_description = "estrogen and testosterone"

/datum/reagent/medicine/body_altering/transformation/becodigi/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(!penis)
		add_dick(M)
	if(!breasts)
		add_boobs(M)
	if(!testicles)
		add_balls(M)
	remove_pussy(M)
	M.gender = "female"
	M.pronouns = "she/her"
	M.update_body()
	M.regenerate_icons()
	to_chat(M, span_info("I have turned into a dickgirl!"))

// BecomeHerm, turns you into a hermaphrodite. Instant transformation.
/datum/reagent/medicine/body_altering/transformation/becoher
	name = "Hermaphrodite Transformation"
	description = "Turns you into a hermaphrodite. Gives you a pintle. Gives you balls. Gives you a pussy. Gives you titties."
	color = "#CE87B5"
	taste_description = "estrogen and testosterone"

/datum/reagent/medicine/body_altering/transformation/becoher/on_mob_life(mob/living/carbon/M)
	..()
	if(!consume_dosage(M))
		return
	var/obj/item/organ/penis/penis = M.getorganslot(ORGAN_SLOT_PENIS)
	var/obj/item/organ/breasts/breasts = M.getorganslot(ORGAN_SLOT_BREASTS)
	var/obj/item/organ/vagina/vagina = M.getorganslot(ORGAN_SLOT_VAGINA)
	var/obj/item/organ/testicles/testicles = M.getorganslot(ORGAN_SLOT_TESTICLES)
	if(!penis)
		add_dick(M)
	if(!breasts)
		add_boobs(M)
	if(!vagina)
		add_pussy(M)
	if(!testicles)
		add_balls(M)
	M.gender = "female"
	M.pronouns = "she/her"
	M.update_body()
	M.regenerate_icons()
	to_chat(M, span_info("I have become a hermaphrodite!"))

