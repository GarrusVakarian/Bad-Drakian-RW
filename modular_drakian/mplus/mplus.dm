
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
		to_chat(M, span_info("I feel like I just drank something weird."))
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


// All of the following add and remove helper procs should really be defined on mob/living or maybe on mob/living/carbon, but for now they get to stay here.
// Hell, some of them may already exist, but it's simpler to just put it all here to make the code easy to read.

// Removes the organ at the given slot from the mob, if it exists.
/datum/reagent/medicine/body_altering/proc/remove_organ(mob/living/carbon/M, slot)
	var/obj/item/organ/organ = M.getorganslot(slot)
	if(!organ)
		return
	organ.Remove(M)
	qdel(organ)
	M.update_body()

// Removes the mob's penis, if it has one.
/datum/reagent/medicine/body_altering/proc/remove_dick(mob/living/carbon/M)
	remove_organ(M, ORGAN_SLOT_PENIS)

// Removes the mob's boobs, if it has any.
// I don't think this function will be used, since you can just set their size to minimum to make them have a flat chest. Basically the same thing.
/datum/reagent/medicine/body_altering/proc/remove_boobs(mob/living/carbon/M)
	remove_organ(M, ORGAN_SLOT_BREASTS)

// Removes the mob's vagina, if it has one.
/datum/reagent/medicine/body_altering/proc/remove_pussy(mob/living/carbon/M)
	remove_organ(M, ORGAN_SLOT_VAGINA)

// Removes the mob's balls, if it has any.
/datum/reagent/medicine/body_altering/proc/remove_balls(mob/living/carbon/M)
	remove_organ(M, ORGAN_SLOT_TESTICLES)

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

// Fetches the appropriate, preferences-defined organ DNA from the mob's client's preferences, creates a new organ, and applies the DNA to the organ.
// Returns the newly created organ if successful, or a new instance of the default organ type if not successful.
// Explicitely checks if the customizer_type organ DNA lookup returns the expected DNA type, returns the default organ type if there is a mismatch.
/datum/reagent/medicine/body_altering/proc/create_pref_customized_organ(mob/living/carbon/M, customizer_type, expected_dna_type, default_organ_type)
	var/obj/item/organ/new_organ
	var/datum/organ_dna/dna = get_organ_dna(M, customizer_type)

	if(dna && istype(dna, expected_dna_type))
		new_organ = new dna.organ_type
		dna.imprint_organ(new_organ)
	else
		new_organ = new default_organ_type

	return new_organ

// Adds a preferences-appropriate penis to the passed mob, with the given size (between MIN_PENIS_SIZE and MAX_PENIS_SIZE).
// If the passed size is null (but not 0), then the preferences-defined size will be used.
// Any already-present penis will be removed.
/datum/reagent/medicine/body_altering/proc/add_dick(mob/living/carbon/M, size = null)
	remove_dick(M)
	var/obj/item/organ/penis/penis_new = create_pref_customized_organ(M, /datum/customizer_entry/organ/penis, /datum/organ_dna/penis, /obj/item/organ/penis)

	if(!isnull(size))
		var/sanitized_size = clamp(size, MIN_PENIS_SIZE, MAX_PENIS_SIZE)
		penis_new.penis_size = sanitized_size

	penis_new.Insert(M, TRUE, FALSE)
	M.update_body()

// Adds preferences-appropriate boobs to the passed mob, with the given size (between MIN_BREASTS_SIZE and MAX_BREASTS_SIZE).
// If the passed size is null (but not 0), then the preferences-defined size will be used.
// Any already-present boobs will be removed.
/datum/reagent/medicine/body_altering/proc/add_boobs(mob/living/carbon/M, size = null)
	remove_boobs(M)
	var/obj/item/organ/breasts/breasts_new = create_pref_customized_organ(M, /datum/customizer_entry/organ/breasts, /datum/organ_dna/breasts, /obj/item/organ/breasts)

	if(!isnull(size))
		var/sanitized_size = clamp(size, MIN_BREASTS_SIZE, MAX_BREASTS_SIZE)
		breasts_new.breast_size = sanitized_size

	breasts_new.Insert(M, TRUE, FALSE)
	M.update_body()

// Adds a preferences-appropriate pussy to the passed mob.
// Any already-present pussy will be removed.
/datum/reagent/medicine/body_altering/proc/add_pussy(mob/living/carbon/M)
	remove_pussy(M)
	var/obj/item/organ/vagina/vagina_new = create_pref_customized_organ(M, /datum/customizer_entry/organ/vagina, /datum/organ_dna/vagina, /obj/item/organ/vagina)
	vagina_new.Insert(M, TRUE, FALSE)
	M.update_body()

// Adds preferences-appropriate balls to the passed mob, with the given size (between MIN_TESTICLES_SIZE and MAX_TESTICLES_SIZE).
// If the passed size is null (but not 0), then the preferences-defined size will be used.
// Any already-present balls will be removed.
/datum/reagent/medicine/body_altering/proc/add_balls(mob/living/carbon/M, size = null)
	remove_balls(M)
	var/obj/item/organ/testicles/testicles_new = create_pref_customized_organ(M, /datum/customizer_entry/organ/testicles, /datum/organ_dna/testicles, /obj/item/organ/testicles)

	if(!isnull(size))
		var/sanitized_size = clamp(size, MIN_TESTICLES_SIZE, MAX_TESTICLES_SIZE)
		testicles_new.ball_size = sanitized_size

	testicles_new.Insert(M, TRUE, FALSE)
	M.update_body()
