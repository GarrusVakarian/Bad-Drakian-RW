

/////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////// DRINKS BELOW, Beer is up there though, along with cola. Cap'n Pete's Cuban Spiced Rum////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////
//Rougetown Reagents - Ported from Dreamkeep
/datum/reagent/consumable/acorn_powder
	name = "Acorn Powder"
	description = "A bitter fine powder."
	color = "#dcb137"
	quality = DRINK_VERYGOOD
	taste_description = "bitter earthy-ness"

/datum/reagent/consumable/acorn_powder/on_mob_life(mob/living/carbon/M)
	M.energy_add(8)
	..()

/datum/reagent/consumable/Acoffee
	name = "Acorn Coffee"
	description = "A nice bitter stimulating brew"
	color = "#800000"
	quality = DRINK_VERYGOOD
	taste_description = "robust earthy-ness"
	metabolization_rate = 0.2 * REAGENTS_METABOLISM
	overdose_threshold = null
	var/hydration = 8
	var/metabolized_acoffee = 0

// you metabolize the coffee and it tracks it
/datum/reagent/consumable/Acoffee/on_mob_add(mob/living/carbon/M)
	metabolized_acoffee = 0

/datum/reagent/consumable/Acoffee/on_mob_life(mob/living/carbon/M)
	metabolized_acoffee += metabolization_rate
	var/datum/charflaw/heavy_eyelids/sleepy_vice = M.get_flaw(/datum/charflaw/heavy_eyelids)
	sleepy_vice?.refresh_stimulation(M)

	// Apply the effects of Acorn Coffee
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!HAS_TRAIT(H, TRAIT_HEMOPHAGE))
			H.adjust_hydration(hydration)
		if(metabolized_acoffee >= metabolization_rate && M.has_status_effect(/datum/status_effect/debuff/sleepytime)) // Remove the sleepytime status effect after consumption
			H.remove_sleep_depravation()
			to_chat(M, span_green("I feel more focused from that coffee!"))
			M.visible_message(span_info("[M] gains a look of focus in their eyes, the weary expression lifting from [M.p_them()]."))
			M.adjust_triumphs(1, earned = TRUE)
			if(M.mind?.sleep_adv)
				M.mind.sleep_adv.sleep_adv_points += 3
				M.mind.sleep_adv.advance_cycle()
		else if(M.has_status_effect(/datum/status_effect/debuff/sleepytime/t2) && metabolized_acoffee >= 20)
			H.remove_sleep_depravation(TRUE)
			to_chat(M, span_green("I feel SO much more focused from that coffee!"))
			M.visible_message(span_info("[M] visibly wakes up, their eyes opening fully and the weary tired expression lifting from [M.p_them()]."))
			M.adjust_triumphs(2, earned = TRUE)
			if(M.mind?.sleep_adv)
				M.mind.sleep_adv.sleep_adv_points += 5
				M.mind.sleep_adv.advance_cycle()
		else if(M.has_status_effect(/datum/status_effect/debuff/sleepytime/t2) && metabolized_acoffee >= 40)
			H.remove_sleep_depravation(TRUE)
			to_chat(M, span_green("That coffee hit the spot, I can think and move again without my eyelids weighing the same as my entire body."))
			M.visible_message(span_info("[M] suddenly looks like [M.p_they()] aren't about to collapse anymore, blinking a couple of times as some conciousness comes back to [M.p_them()]."))
			if(M.mind?.sleep_adv)
				M.mind.sleep_adv.sleep_adv_points += 7
				M.mind.sleep_adv.advance_cycle()
		if(!HAS_TRAIT(M, TRAIT_HEMOPHAGE) && M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			M.set_blood_volume(min(M.get_blood_volume()+10, BLOOD_VOLUME_NORMAL))
	M.energy_add(8)
	M.dizziness = max(0, M.dizziness - 5)
	M.drowsyness = max(0, M.drowsyness - 3)
	M.SetSleeping(0, FALSE)
	..()

/datum/chemical_reaction/alch/acoffee
	name = "coffee-acorn"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/Acoffee
	required_temp = 374
	results = list(/datum/reagent/consumable/Acoffee = 6)
	required_reagents = list(/datum/reagent/consumable/acorn_powder = 1, /datum/reagent/water = 5)

/datum/chemical_reaction/alch/acoffee/on_reaction(datum/reagents/holder, created_volume)
	. = ..()
	if(holder)
		// Remove all leftover water
		holder.del_reagent(/datum/reagent/water)

/datum/reagent/consumable/milk
	name = "Milk"
	nutriment_factor = 2
	description = "An opaque white liquid produced by the mammary glands of mammals."
	color = "#DFDFDF" // rgb: 223, 223, 223
	taste_description = "milk"
	glass_icon_state = "glass_white"
	glass_name = "glass of milk"
	glass_desc = ""

/datum/reagent/consumable/milk/on_mob_life(mob/living/carbon/M)
	if(M.getBruteLoss() && prob(20))
		M.heal_bodypart_damage(1,0, 0)
		. = 1
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!HAS_TRAIT(H, TRAIT_HEMOPHAGE))
			H.adjust_hydration(10)
			if(H.get_blood_volume() < BLOOD_VOLUME_NORMAL)
				H.set_blood_volume(min(H.get_blood_volume()+10, BLOOD_VOLUME_NORMAL))
	..()

/datum/reagent/consumable/deliciousmilk
	name = "Rich Milk"
	nutriment_factor = 15
	description = "An opaque white liquid produced by the mammary glands of mammals. Particularly rich in nutrients."
	color = "#DFDFDF" // rgb: 223, 223, 223
	taste_description = "delicious, sweet milk"
	glass_icon_state = "glass_white"
	glass_name = "glass of milk"
	glass_desc = ""
	var/hydration = 10

/datum/reagent/consumable/deliciousmilk/on_mob_add(mob/living/recipient)
	. = ..()
	// Both drinking and direct transfers add the milk to the recipient's reagent holder.
	// The holder discards volumes below 0.1 after this hook.
	if(volume >= 0.1)
		apply_snack_effects(recipient)

/datum/reagent/consumable/deliciousmilk/on_merge(data)
	. = ..()
	apply_snack_effects(holder?.my_atom)

/datum/reagent/consumable/deliciousmilk/proc/apply_snack_effects(mob/living/recipient)
	if(!iscarbon(recipient) || holder != recipient.reagents)
		return
	if(ishuman(recipient))
		var/mob/living/carbon/human/drinker = recipient
		if(drinker.get_breast_milk_reagent() == /datum/reagent/consumable/deliciousmilk)
			return
	recipient.apply_status_effect(/datum/status_effect/buff/greatsnackbuff)
	recipient.apply_status_effect(/datum/status_effect/debuff/milk_haze)

/datum/reagent/consumable/deliciousmilk/on_mob_life(mob/living/carbon/M)
	if(M.getBruteLoss() && prob(20))
		M.heal_bodypart_damage(1,0, 0)
		. = 1
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!HAS_TRAIT(H, TRAIT_HEMOPHAGE))
			H.adjust_hydration(10)
			if(H.get_blood_volume() < BLOOD_VOLUME_NORMAL)
				H.set_blood_volume(min(H.get_blood_volume()+10, BLOOD_VOLUME_NORMAL))
	..()
