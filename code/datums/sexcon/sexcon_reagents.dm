/datum/reagent/consumable/ethanol/beer/emberwine
	name = "Emberwine"
	boozepwr = 20
	taste_description = "searing sweetness"
	taste_mult = 0.5
	quality = DRINK_VERYGOOD
	metabolization_rate = 0.02 * REAGENTS_METABOLISM
	overdose_threshold = 18
	addiction_threshold = 12 //Three sips, or a full goblet if properly mixed with two other reagents to hide the taste.
	addiction_permanent = TRUE
	color = "#721a46"
	var/aphrodisiac_bonus = 0
	/// Invalidates an overdose callback whenever this dose stops metabolizing.
	var/metabolism_generation = 0
	var/overdose_active = FALSE

/datum/reagent/consumable/ethanol/beer/emberwine/proc/can_affect(mob/living/carbon/human/C)
	return istype(C) && !QDELETED(C) && C.sexcon && C.client?.prefs?.sexable

/datum/reagent/consumable/ethanol/beer/emberwine/on_mob_metabolize(mob/living/carbon/human/C)
	if(C?.patron && istype(C.patron, /datum/patron/inhumen/baotha))
		overdose_threshold = 0
	else
		overdose_threshold = initial(overdose_threshold)
	..()
	if(!can_affect(C))
		volume = 0
		return
	C.sexcon.aphrodisiac += 1
	aphrodisiac_bonus += 1

/datum/reagent/consumable/ethanol/beer/emberwine/on_mob_end_metabolize(mob/living/carbon/human/C)
	metabolism_generation++
	overdose_active = FALSE
	overdosed = FALSE
	metabolization_rate = initial(metabolization_rate)
	if(C?.sexcon && aphrodisiac_bonus)
		C.sexcon.aphrodisiac -= aphrodisiac_bonus
	aphrodisiac_bonus = 0
	..()

/datum/reagent/consumable/ethanol/beer/emberwine/on_mob_life(mob/living/carbon/human/C)
	if(!can_affect(C))
		if(istype(C) && !QDELETED(C))
			C.remove_status_effect(/datum/status_effect/debuff/emberwine)
		holder?.del_reagent(type)
		return FALSE
	if(!metabolizing)
		return FALSE
	var/datum/sex_controller/S = C.sexcon
	var/high_message = pick("Your stomach feels hot.", "Your skin feels prickly to the touch.", "Your loins throb involuntarily.", "Your heart beats irregularly.", "You feel cold sweat running down your neck.")
	switch(current_cycle)
		if(0 to 19)
			current_cycle++
			return //Dormant
		if(20)
			to_chat(C, "<span class='aphrodisiac'>You feel a warm glow spreading through your stomach.</span>")
		if(21 to 25)
			S.adjust_arousal(5)
		if(26 to INFINITY)
			C.apply_status_effect(/datum/status_effect/debuff/emberwine)
			if(S.arousal_frozen)
				S.arousal_frozen = FALSE
			if(S.arousal < 51)
				S.set_arousal(55) //Just enough to be above the frustration threshold.
			if(prob(8))
				C.emote_erp("sexmoanlight")
				to_chat(C, "<span class='love_high'>[high_message]</span>")
				if(istype(C.wear_armor, /obj/item/clothing))
					var/obj/item/clothing/CL = C.wear_armor
					switch(CL.armor_class)
						if(3)
							C.Immobilize(30)
							C.set_blurriness(5)
							to_chat(C, "<span class='warning'>Your armor chaffs uncomfortably against your skin and makes it difficult to breathe.</span>")
						if(2)
							C.Immobilize(15)
							C.set_blurriness(2)
							to_chat(C, "<span class='warning'>Your armor chaffs uncomfortably against your skin.</span>")
			S.adjust_charge(8)
	return ..()

/datum/reagent/consumable/ethanol/beer/emberwine/overdose_start(mob/living/carbon/human/C)
	if(!metabolizing || !can_affect(C))
		return
	if(current_cycle < 20)
		current_cycle = 20
		to_chat(C, "<span class='aphrodisiac'>You feel a warm glow spreading through your stomach.</span>")
		addtimer(CALLBACK(src, PROC_REF(apply_overdose), C, metabolism_generation), 1 SECONDS)
		return
	apply_overdose(C, metabolism_generation)

/datum/reagent/consumable/ethanol/beer/emberwine/proc/apply_overdose(mob/living/carbon/human/C, starting_generation)
	if(QDELETED(src) || !metabolizing || metabolism_generation != starting_generation || !can_affect(C))
		return
	overdose_active = TRUE
	to_chat(C, "<span class='aphrodisiac'>The glow in your stomach spreads, rushing to your head and warming your face.</span>")
	metabolization_rate = 0.2 //Purges faster while overdosing because this is really debilitating
	C.emote_erp("sexmoanhvy")
	C.sexcon.aphrodisiac += 1
	aphrodisiac_bonus += 1
	C.Jitter(20)
	C.Stun(15)

/datum/reagent/consumable/ethanol/beer/emberwine/overdose_process(mob/living/carbon/human/C)
	if(!metabolizing || !overdose_active || !can_affect(C))
		return
	if(prob(5))
		C.emote_erp("sexmoanhvy")
		C.Stun(15)
		C.set_blurriness(5)

/datum/reagent/consumable/ethanol/beer/emberwine/addiction_act_stage3(mob/living/carbon/human/C)
	if(!can_affect(C))
		return
	if(prob(20))
		to_chat(C, span_danger("I have an intense craving for [name]."))
		C.sexcon.adjust_arousal(5)
	if(istype(C, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = C
		if(!istype(H.charflaw, /datum/charflaw/addiction/lovefiend))
			H.charflaw = new /datum/charflaw/addiction/lovefiend(H)
	return

/datum/reagent/consumable/ethanol/beer/emberwine/addiction_act_stage4(mob/living/carbon/human/C)
	if(!can_affect(C))
		return
	var/datum/sex_controller/S = C.sexcon
	if(!S.arousal_frozen)
		S.arousal_frozen = TRUE
	C.sexcon.arousal = 40
	if(S.aphrodisiac < 1.5)
		S.aphrodisiac = 1.5
	if(prob(10))
		to_chat(C, span_boldannounce("The feeling in your loins has subsided to a dull ache. Only more [name] would scratch the itch..."))
	return

/datum/reagent/erpjuice
	name = "Erotic Fluid"
	reagent_state = LIQUID
	color = "#ebebeb"
	metabolization_rate = 0.1

/datum/reagent/erpjuice/on_mob_life(mob/living/carbon/M) //Rejoice, cum whores can now very inefficiently drink cum to substain themselves.
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!HAS_TRAIT(H, TRAIT_HEMOPHAGE))
			H.adjust_hydration(1)
			H.adjust_nutrition(0.5) //Semen is not very nutritious. The player can go about 3 rounds of cumming before needing to wait a long time code-wise to cum more.
		if(H.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			H.set_blood_volume(min(H.get_blood_volume()+10, BLOOD_VOLUME_NORMAL))
	..()

/datum/reagent/erpjuice/cum
	description = "A thick, sticky, cream like fluid. produced during an orgasm."
	taste_description = "salty and tangy"

/datum/reagent/erpjuice/cum/on_new(list/incoming_data)
	. = ..()
	if(islist(incoming_data) && incoming_data["load_color"])
		color = sanitize_hexcolor(incoming_data["load_color"], 6, TRUE, initial(color))
		data = list("load_color" = color)

/datum/reagent/erpjuice/cum/on_merge(list/incoming_data, amount)
	. = ..()
	var/incoming_color = islist(incoming_data) ? incoming_data["load_color"] : null
	if(!incoming_color && color == initial(color))
		return
	var/batch_color = incoming_color ? sanitize_hexcolor(incoming_color, 6, TRUE, initial(color)) : initial(color)
	var/mixed_color = batch_color == color ? color : BlendRGB(color, batch_color, amount / volume)
	// Preserve the mixture color when this batch is poured or copied.
	data = mixed_color == initial(color) ? null : list("load_color" = mixed_color)
	if(mixed_color == color)
		return
	color = mixed_color
	// add_reagent already notified the holder before merging. Refresh the fill once the tint changes.
	var/obj/item/reagent_containers/container = holder.my_atom
	if(istype(container))
		container.update_icon()

/datum/reagent/erpjuice/femcum
	description = "A slightly milky fluid, thin and watery in texture."
	taste_description = "faintly sweet with a mineral flavor"
