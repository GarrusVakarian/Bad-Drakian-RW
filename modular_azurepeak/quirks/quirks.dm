// Quirks are mostly for flavor or provide very little (or focused on roleplay) benefits.
// At best they should be very minor conveniences as a reward for leaning into vices.
// The baseline point_cost is one.

/datum/quirk/blooddrinker
	carries_to_beast_form = TRUE
	name = "Blood Drinker"
	point_cost = 1
	desc = "Blood quenches my thirst without turning my stomach."
	custom_text = "Drinking blood directly from a bleeding limb or from a container, including dirty blood, quenches one third as much thirst as the same amount of water without making you retch. Normal food and water remain usable."
	warning_text = "This quirk costs nothing and does not apply to Hemophages, Vampires, Lickers, or others who already do not need food or water when their quirks are applied."
	added_traits = list(TRAIT_BLOOD_DRINKER)
	incompatible_traits = list(TRAIT_HEMOPHAGE, TRAIT_NOHUNGER)

/datum/quirk/blooddrinker/blocked_by_incompatible_traits(mob/living/carbon/human/recipient)
	if(recipient.spawned_as_licker)
		return "Licker"
	return ..()

GLOBAL_LIST_INIT(bite_venom_types, list(
	"Lamia Venom" = /datum/reagent/lam_venom,
	"Emberwine" = /datum/reagent/consumable/ethanol/beer/emberwine,
	"Paralytic Venom" = /datum/reagent/toxin/spidervenom_paralytic,
	"Sleep Venom" = /datum/reagent/sleep_powder/bite,
))

/proc/sanitize_bite_venom_choice(choice)
	return (istext(choice) && (choice in GLOB.bite_venom_types)) ? choice : "Lamia Venom"

/datum/preferences/proc/get_bite_venom()
	return GLOB.bite_venom_types[sanitize_bite_venom_choice(bite_venom_choice)]

/datum/quirk/venomous_bite
	name = "Venomous Bite"
	point_cost = 2
	desc = "My bite carries a venom of my choosing, even in Beast Form and Lesser Shapeshift."
	custom_text = "After biting someone, chew to inject venom if you damage them and cause a wound. Other players must enable Venomous Bites to receive your venom. Use the button below to choose what your venom does. If you use it on another player, follow up with a roleplay scene, even if you used it in combat."
	added_traits = list(TRAIT_VENOMOUS)
	carries_to_beast_form = TRUE

/datum/quirk/venomous_bite/copy_beast_form_settings(mob/living/carbon/human/original, mob/living/carbon/human/form)
	form.bite_venom = original.bite_venom

/datum/quirk/amphibious
	carries_to_beast_form = TRUE
	name = "Amphibious"
	point_cost = 1
	desc = "Through some quirk of my heritage, I can breathe in water just as readily as in air."
	custom_text = "Allows breathing underwater."
	added_traits = list(TRAIT_WATERBREATHING)

/datum/quirk/fat_knot
	carries_to_beast_form = TRUE
	name = "Fat Knot"
	point_cost = 0
	desc = "My knot is thick enough to always keep partners stuck on it."
	custom_text = "Counts as Large cock size for movement retention. This lets you always drag knotted people behind you hands-free."
	added_traits = list(TRAIT_FAT_KNOT)

/datum/quirk/high_production
	carries_to_beast_form = TRUE
	name = "High Seed Production"
	point_cost = 0
	desc = "My body produces a larger volume of seed than average."
	custom_text = "Counts as having Large testicle size for how much cum you can store and release."
	added_traits = list(TRAIT_HIGH_SEED_PRODUCTION)

/datum/quirk/quick_load_recovery
	carries_to_beast_form = TRUE
	name = "Quick Seed Recovery"
	point_cost = 0
	desc = "I recover quickly after being spent."
	custom_text = "Recover spent loads four times as fast."
	added_traits = list(TRAIT_QUICK_SEED_RECOVERY)

/datum/quirk/high_milk_production
	carries_to_beast_form = TRUE
	name = "High Milk Production"
	point_cost = 0
	desc = "I can store and release more milk when lactating."
	custom_text = "I refill 5% of my milk capacity per minute at 2.5 times the normal nutrition cost per tick. Use the button below to choose which chest size counts for milk storage and release."
	added_traits = list(TRAIT_HIGH_MILK_PRODUCTION)

/datum/quirk/high_milk_production/apply_to_human(mob/living/carbon/human/recipient)
	recipient.milk_production_size = sanitize_milk_production_size(recipient.get_character_customization()?.milk_production_size)

/datum/quirk/high_milk_production/copy_beast_form_settings(mob/living/carbon/human/original, mob/living/carbon/human/form)
	form.milk_production_size = original.milk_production_size

/mob/living/carbon/human
	/// Snapshot from character setup so changing slots does not change a spawned character.
	var/milk_production_size = LARGE_BREASTS_SIZE

/proc/sanitize_milk_production_size(size)
	if(!is_valid_breast_size(size))
		return LARGE_BREASTS_SIZE
	return size

GLOBAL_LIST_INIT(breast_milk_types, list(
	"Regular Milk" = /datum/reagent/consumable/milk,
	"Rich Milk" = /datum/reagent/consumable/deliciousmilk,
))

/proc/sanitize_breast_milk_choice(choice)
	return (istext(choice) && (choice in GLOB.breast_milk_types)) ? choice : "Regular Milk"

/datum/quirk/milk_variety
	name = "Milk Variety"
	desc = "I can produce a different kind of milk when lactating."
	custom_text = "Choose the type of milk your breasts produce. This also works with High Milk Production."
	point_cost = 0
	carries_to_beast_form = TRUE
	added_traits = list(TRAIT_MILK_VARIETY)
	var/rich_desc = "My milk is particularly packed full of nutrients and has a taste that's appealing to most palates."
	var/rich_custom_text = "Your breastmilk is extra nutritious and confers a small buff when drank."

/datum/quirk/milk_variety/get_point_cost(datum/preferences/preferences)
	return get_flavor_cost(preferences?.breast_milk_choice)

/datum/quirk/milk_variety/get_point_cost_label(datum/preferences/preferences)
	if(!preferences)
		return "0–1 Q-Points"
	return ..()

/datum/quirk/milk_variety/proc/get_flavor_cost(choice)
	return choice == "Rich Milk" ? 1 : 0

/datum/quirk/milk_variety/apply_to_human(mob/living/carbon/human/recipient)
	recipient.breast_milk_choice = sanitize_breast_milk_choice(recipient.get_character_customization()?.breast_milk_choice)

/datum/quirk/milk_variety/copy_beast_form_settings(mob/living/carbon/human/original, mob/living/carbon/human/form)
	form.breast_milk_choice = original.breast_milk_choice

/datum/quirk/acquiredtastes
	name = "Acquired Tastes"
	desc = "Despite my unorthodox tastes, I'm always prepared to handle a guest with the toys, assorted gear and emberwine I keep stashed."
	custom_text = "Adds a Bag of Fetish Gear containing a blindfold, a rope leash, a leather collar, regular and flat chastity cages, a chastity belt, emberwine, a wooden toy, cloth, a chain, a whip, and a branding iron to your stash."
	added_stashed_items = list("Bag of Fetish Gear" = /obj/item/storage/roguebag/fetish)

/datum/quirk/accursedtastes
	name = "Accursed Tastes"
	desc = "Some keepsakes are harder to part with than others. I keep an assortment of toys and a cursed collar and cursed chastity cage stashed for the right company."
	custom_text = "Adds a Bag of Cursed Fetish Gear containing a cursed collar and chastity cage, a blindfold, a rope leash, emberwine, a wooden dildo, cloth, a chain, a whip, and a branding iron to your stash."
	added_stashed_items = list("Bag of Cursed Fetish Gear" = /obj/item/storage/roguebag/cursed_keepsakes)
	incompatible_quirks = list(/datum/quirk/acquiredtastes)

/datum/quirk/saccharine_keepsake
	name = "Saccharine Keepsake"
	point_cost = 1
	desc = "I keep a pink crayon imbued with Baotha's saccharine blessing."
	custom_text = "Adds a reusable magical crayon to your stash. Any holder can use it to draw Baotha's fertility mark on a character's exposed lower abdomen. It enables pregnancy without the usual reproductive anatomy."
	added_stashed_items = list("Saccharine Crayon" = /obj/item/baotha_crayon)

/datum/quirk/dream_dust
	name = "Dream Dust"
	point_cost = 2
	desc = "I keep a little dream dust tucked away for when the occasion calls for it."
	custom_text = "Adds a bag containing three portions of Zizo's Bane powder to your stash. These can put someone to sleep."
	added_stashed_items = list("Bag of Zizo's Bane Powder" = /obj/item/storage/roguebag/zizobane_stash)

/datum/quirk/overly_fertile
	name = "Overly Fertile"
	point_cost = 0
	desc = "Life finds fertile ground in me. My body has an unusual gift for nurturing new life, even where nature would ordinarily draw the line."
	custom_text = "Restores fertility to existing reproductive organs and manticore tails, enables pregnancy without the usual reproductive anatomy, and grants the same increased pregnancy chance as Marked by Baotha. Does not add a brand or an addiction, and does not stack with Baotha's fertility boon."
	added_traits = list(TRAIT_OVERLY_FERTILE)

/datum/quirk/overly_fertile/apply_to_human(mob/living/carbon/human/recipient)
	var/obj/item/organ/vagina/reproductive_organ = recipient.getorganslot(ORGAN_SLOT_VAGINA)
	if(reproductive_organ)
		reproductive_organ.fertility = TRUE
	var/obj/item/organ/tail/manticore/tail = get_manticore_tail(recipient)
	if(tail)
		tail.fertility = TRUE

/datum/quirk/orgasmdenier
	name = "Orgasm Denier"
	point_cost = 0
	desc = "I know just when to hold back, leaving my partner wanting more."
	custom_text = "Adds an Orgasm Denial toggle to your ERP panel, off by default. While it’s on, you can stop your partner from climaxing during paired panel actions and bring their arousal back to 30, as long as they’ve enabled Edging Content."
	added_traits = list(TRAIT_ORGASM_DENIER)

/datum/quirk/heightened_sensitivity
	carries_to_beast_form = TRUE
	name = "Heightened Sensitivity"
	point_cost = 0
	desc = "Even the slightest stimulation sends a shiver through me."
	custom_text = "Receive four times the usual arousal from arousal gains, excluding standard solo panel actions."
	added_traits = list(TRAIT_HEIGHTENED_SENSITIVITY)
	incompatible_quirks = list(/datum/quirk/dulled_sensitivity)
	incompatible_traits = list(TRAIT_DULLED_SENSITIVITY)

/datum/quirk/dulled_sensitivity
	carries_to_beast_form = TRUE
	name = "Dulled Sensitivity"
	point_cost = 0
	desc = "It takes more stimulation to stir my senses."
	custom_text = "Receive half the usual arousal from arousal gains, excluding standard solo panel actions."
	added_traits = list(TRAIT_DULLED_SENSITIVITY)
	incompatible_quirks = list(/datum/quirk/heightened_sensitivity)
	incompatible_traits = list(TRAIT_HEIGHTENED_SENSITIVITY)

/datum/quirk/annoyingface
	name = "Annoying Face"
	desc = "I am cursed with an odd voice and appearance."
	point_cost = 0
	added_traits = list(TRAIT_COMICSANS)

/datum/quirk/bronzearm_r
	name = "Bronze Arm (R)"
	desc = "My right arm was replaced with a bronze prosthetic."
	custom_text = "Starts with a fitted bronze arm that can jam and can be repaired with a hammer or Mending."
	point_cost = 1
	fitted_prosthetics = list(/obj/item/bodypart/r_arm/prosthetic/bronzeright/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/arm_r)

/datum/quirk/bronzearm_l
	name = "Bronze Arm (L)"
	desc = "My left arm was replaced with a bronze prosthetic."
	custom_text = "Starts with a fitted bronze arm that can jam and can be repaired with a hammer or Mending."
	point_cost = 1
	fitted_prosthetics = list(/obj/item/bodypart/l_arm/prosthetic/bronzeleft/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/arm_l)

/datum/quirk/bronzeleg_r
	name = "Bronze Leg (R)"
	desc = "My right leg was replaced with a bronze prosthetic."
	custom_text = "Starts with a fitted bronze leg that can jam and can be repaired with a hammer or Mending."
	point_cost = 1
	fitted_prosthetics = list(/obj/item/bodypart/r_leg/prosthetic/bronzeright/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/leg_r)

/datum/quirk/bronzeleg_l
	name = "Bronze Leg (L)"
	desc = "My left leg was replaced with a bronze prosthetic."
	custom_text = "Starts with a fitted bronze leg that can jam and can be repaired with a hammer or Mending."
	point_cost = 1
	fitted_prosthetics = list(/obj/item/bodypart/l_leg/prosthetic/bronzeleft/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/leg_l)

/datum/quirk/deadnose
	carries_to_beast_form = TRUE
	name = "Dead Nose"
	desc = "My nose is numb to the smell of decay."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that already has a dead nose!"
	added_traits = list(TRAIT_NOSTINK)
	incompatible_traits = list(TRAIT_NOSTINK)

/datum/quirk/disgracednoble
	point_cost = 0
	name = "Disgraced Noble"
	desc = "I was a scion of a noble house... long ago. Now I am a commoner, and my family name is a source of shame."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that is already a noble!"
	added_traits = list(TRAIT_DISGRACED_NOBLE)
	incompatible_traits = list(TRAIT_NOBLE)

/datum/quirk/dwarvenchef
	name = "Dwarven Chef"
	desc = "A dwarf once showed me the trick to cutting a proper pretzel from butterdough."
	custom_text = "Lets you cut pretzels from butterdough."
	warning_text = "This quirk does nothing if you are already a dwarf!"
	added_traits = list(TRAIT_DWARVEN_CHEF)

/datum/quirk/empath
	carries_to_beast_form = TRUE
	name = "Empath"
	desc = "I can notice when people are in pain."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that is already an empath!"
	added_traits = list(TRAIT_EMPATH)
	incompatible_virtues = list(/datum/virtue/utility/socialite)
	incompatible_traits = list(TRAIT_EMPATH)

/datum/quirk/erotic_drainer
	name = TRAIT_EVIL_DRAINER
	desc = "I can slowly drain my partner's vitality."
	point_cost = 1
	custom_text = "Erotic actions in combat mode severely reduce your partner's attributes for up to 15 minutes. Cannot be combined with Erotic Energy Drainer."
	added_traits = list(TRAIT_EVIL_DRAINER)
	incompatible_quirks = list(/datum/quirk/erotic_energy_drainer)
	incompatible_traits = list(TRAIT_EVIL_DRAINER, TRAIT_EROTIC_ENERGY_DRAINER)

/datum/quirk/erotic_energy_drainer
	name = TRAIT_EROTIC_ENERGY_DRAINER
	desc = "I can draw on my partner's energy to replenish my own."
	point_cost = 1
	custom_text = "Erotic actions in combat mode drain your partner's energy to restore your own. Cannot be combined with Erotic Drainer."
	added_traits = list(TRAIT_EROTIC_ENERGY_DRAINER)
	incompatible_quirks = list(/datum/quirk/erotic_drainer)
	incompatible_traits = list(TRAIT_EVIL_DRAINER, TRAIT_EROTIC_ENERGY_DRAINER)

/datum/quirk/fabledlover
	carries_to_beast_form = TRUE
	name = "Fabled Lover"
	desc = "It's a lucky thing to share my bed."
	warning_text = "This quirk does not apply if you are playing a role that is already a fabled lover!"
	point_cost = 1
	added_traits = list(TRAIT_GOODLOVER)
	incompatible_virtues = list(/datum/virtue/utility/socialite, /datum/virtue/background/performer)
	incompatible_traits = list(TRAIT_GOODLOVER)

/datum/quirk/gossiper
	name = "Gossiper"
	desc = "Despite my lowborn blood, I've made a habit out of brushing shoulders with the nobility and learning their secrets."
	custom_text = "Lets you view noble gossip."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that is already a noble!"
	point_cost = 1
	added_traits = list(TRAIT_GOSSIPER)
	incompatible_virtues = list(/datum/virtue/background/tracker)
	incompatible_traits = list(TRAIT_NOBLE)

/datum/quirk/hobbyistmusician
	name = "Hobbyist Musician"
	desc = "I've dabbled in music over the years, and I've stashed away an instrument of my own."
	custom_text = "Comes with a stashed instrument of your choice. You choose the instrument after spawning in."
	added_skills = list(list(/datum/skill/misc/music, 1, 6))

/datum/quirk/hobbyistmusician/apply_to_human(mob/living/carbon/human/recipient)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/datum/customization_trait, pick_stashed_instrument), recipient), 50)

/datum/quirk/sui_dust_stash
	name = "Sui Dust Stash"
	desc = "I've set aside a few doses of the dust of self."
	point_cost = 2
	custom_text = "Three doses of Sui Dust are available from your starting stash. These can alter someone's gender."
	added_stashed_items = list(
		"Sui Dust (1 of 3)" = /obj/item/alch/transisdust,
		"Sui Dust (2 of 3)" = /obj/item/alch/transisdust,
		"Sui Dust (3 of 3)" = /obj/item/alch/transisdust,
	)

/datum/quirk/smallframe
	name = "Small Frame"
	desc = "I've always been smaller than most. A blow that others might shrug off can leave me reeling."
	custom_text = "Reduces your sprite size by 20% and lowers Constitution by 3. Incompatible with Giant and Large Frame."
	point_cost = 0
	added_stats = list(STATKEY_CON = -3)
	incompatible_virtues = list(/datum/virtue/size/giant)
	incompatible_quirks = list(/datum/quirk/largeframe)

/datum/quirk/smallframe/blocked_by_incompatible_traits(mob/living/carbon/human/recipient)
	if(isseelie(recipient))
		return "Seelie"
	return ..()

/datum/quirk/smallframe/apply_to_human(mob/living/carbon/human/recipient)
	recipient.small_frame_applied = TRUE
	recipient.transform = recipient.transform.Scale(0.8, 0.8)
	recipient.transform = recipient.transform.Translate(0, (0.8 - 1) * 16)
	recipient.update_transform()
	recipient.on_pixel_pose_changed()

/datum/quirk/largeframe
	added_traits = list(TRAIT_LARGE_FRAME)
	name = "Large Frame"
	desc = "I'm simply built bigger than most. My strength and hardiness has nothing to show for my size, though."
	custom_text = "This quirk increases your sprite size. Incompatible with the Giant virtue."
	point_cost = 0
	incompatible_virtues = list(/datum/virtue/size/giant)

/datum/quirk/largeframe/apply_to_human(mob/living/carbon/human/recipient)
	recipient.transform = recipient.transform.Scale(1.25, 1.25)
	recipient.transform = recipient.transform.Translate(0, (0.25 * 16))
	recipient.update_transform()
	recipient.on_pixel_pose_changed()

/datum/quirk/resilientlover
	carries_to_beast_form = TRUE
	name = "Resilient Lover"
	desc = "My body is resilient during intimacy."
	custom_text = "You take only a third of the usual oxygen and brute damage from ERP panel actions, and those actions can’t break your pelvis or jaw. Your character stays quiet through ordinary pain and groans softly in critical pain."
	point_cost = 0
	added_traits = list(TRAIT_RESILIENT_LOVER)

/datum/quirk/panel_oxygen_safety
	name = "Breathplay Safety"
	desc = "I can lose consciousness without risk of death during breathplay."
	custom_text = "ERP panel oxygen damage can leave you in critical condition, without risk of death. It stops at -50 health, and passive oxygen recovery resumes when the action stops."
	point_cost = 0
	added_traits = list(TRAIT_PANEL_OXYGEN_SAFETY)

/datum/quirk/poppable
	carries_to_beast_form = TRUE
	name = "Size Sensitive"
	desc = "My body is fragile during intimacy."
	custom_text = "Run the risk of being seriously, fatally injured during rough intimacy."
	point_cost = 0
	added_traits = list(TRAIT_POPPABLE)

/datum/quirk/redolent
	carries_to_beast_form = TRUE
	name = "Redolent"
	desc = "My body odor is strong and distinct."
	point_cost = 1
	added_traits = list(TRAIT_REDOLENT)

/datum/quirk/redolent/apply_to_human(mob/living/carbon/human/recipient)
	recipient.redolent_scent_type = recipient.get_character_customization()?.redolent_type || "Neutral"
	recipient.redolent_scent = recipient.get_character_customization()?.redolent_scent || ""

/datum/quirk/redolent/copy_beast_form_settings(mob/living/carbon/human/original, mob/living/carbon/human/form)
	form.redolent_scent_type = original.redolent_scent_type
	form.redolent_scent = original.redolent_scent
	form.redolent_last_aura_tick = original.redolent_last_aura_tick

// Redolent scent state and behavior. This is purely quirk-driven now: the quirk applies
// TRAIT_REDOLENT, the mob holds the scent state, and life.dm drives handle_redolent_scent().
/mob/living/carbon/human
	/// How others perceive our scent: "Gross", "Neutral" or "Pleasant".
	var/redolent_scent_type = "Neutral"
	/// Player-written description of our scent.
	var/redolent_scent = ""
	/// Whether a borrowed scent currently needs the shared scent indicator.
	var/redolent_contact_visible = FALSE
	/// The last time our scent aura pulsed.
	var/redolent_last_aura_tick = 0

/mob/living/carbon/human/proc/is_redolent_reeking()
	return HAS_TRAIT(src, TRAIT_REDOLENT)

/mob/living/carbon/human/proc/redolent_apply_contact_stink(mob/living/carbon/human/target)
	if(QDELETED(target) || target == src)
		return
	var/datum/status_effect/debuff/stinky_contact/contact = target.has_status_effect(/datum/status_effect/debuff/stinky_contact)
	if(!contact)
		contact = target.apply_status_effect(/datum/status_effect/debuff/stinky_contact)
	if(contact)
		contact.add_scent(redolent_scent_type, redolent_scent)

/mob/living/carbon/human/proc/handle_redolent_scent()
	var/should_reek = is_redolent_reeking() && can_smell()

	if(should_reek && mind?.antag_datums)
		for(var/datum/antagonist/D in mind.antag_datums)
			if(istype(D, /datum/antagonist/vampire/lord) || istype(D, /datum/antagonist/werewolf) || istype(D, /datum/antagonist/skeleton) || istype(D, /datum/antagonist/zombie) || istype(D, /datum/antagonist/lich))
				should_reek = FALSE
				break

	if(redolent_contact_visible || (should_reek && redolent_scent_type != "Pleasant"))
		apply_status_effect(/datum/status_effect/debuff/redolent_stink)
	else
		remove_status_effect(/datum/status_effect/debuff/redolent_stink)

	if(!should_reek)
		return
	if(world.time < redolent_last_aura_tick + redolent_aura_tick_delay(redolent_scent_type))
		return
	redolent_last_aura_tick = world.time
	redolent_visual_effect(src, redolent_scent_type)
	redolent_stink_aura(src, redolent_scent_type)

/// Scent immunity prevents discomfort, not recognition of a smell.
/mob/living/carbon/human/proc/get_redolent_examine_lines(mob/user)
	var/list/lines = list()
	if(!user || user == src)
		return lines
	var/turf/scent_turf = get_turf(src)
	var/turf/viewer_turf = get_turf(user)
	if(!scent_turf || !viewer_turf || scent_turf.z != viewer_turf.z || get_dist(viewer_turf, scent_turf) > 3)
		return lines
	if(isliving(user))
		var/mob/living/living_user = user
		if(!living_user.can_smell())
			return lines
	if(is_redolent_reeking())
		lines += redolent_examine_text(redolent_scent_type, redolent_scent)
	var/datum/status_effect/debuff/stinky_contact/contact_stink = has_status_effect(/datum/status_effect/debuff/stinky_contact)
	if(contact_stink)
		lines |= contact_stink.get_examine_lines()
	return lines

/proc/redolent_aura_tick_delay(scent_type)
	return 30 SECONDS

/proc/redolent_examine_text(scent_type, scent)
	var/scent_text = trim(scent) || "an unusual scent"
	var/static/list/sentence_endings = list(".", "!", "?", "…", "。", "！", "？")
	if(!(copytext_char(scent_text, -1) in sentence_endings))
		scent_text += "."
	scent_text = html_encode(scent_text)
	switch(scent_type)
		if("Gross")
			return span_greentext("They reek of [scent_text]")
		if("Pleasant")
			return "<span style='color:#FFB6C1'>They smell of [scent_text]</span>"
	return "<span style='color:#d8cf8a'>They smell of [scent_text]</span>"

/proc/redolent_visual_effect(mob/living/carbon/human/H, scent_type)
	switch(scent_type)
		if("Gross")
			new /obj/effect/temp_visual/flies(get_turf(H))
		if("Pleasant")
			new /obj/effect/temp_visual/pleasant_scent(get_turf(H))

/proc/redolent_stink_aura(mob/living/carbon/human/H, scent_type)
	for(var/mob/living/nearby in view(2, H))
		if(nearby == H)
			continue
		if(nearby.stat)
			continue
		if(!nearby.can_smell())
			continue
		if(HAS_TRAIT(nearby, TRAIT_NOSTINK))
			continue
		if(HAS_TRAIT(nearby, TRAIT_NOBREATH))
			continue
		switch(scent_type)
			if("Gross")
				if(!nearby.has_stress_event(/datum/stressevent/stinky_aura))
					to_chat(nearby, "<span class='warning' style='color:#48c75a'>Something nearby reeks.</span>")
					nearby.add_stress(/datum/stressevent/stinky_aura)
			if("Neutral")
				if(!nearby.has_stress_event(/datum/stressevent/prominent_scent))
					to_chat(nearby, "<span class='warning' style='color:#d8cf8a'>There's a prominent scent in the air.</span>")
					nearby.add_stress(/datum/stressevent/prominent_scent)
			if("Pleasant")
				if(!nearby.has_stress_event(/datum/stressevent/pleasant_scent))
					to_chat(nearby, "<span class='warning' style='color:#ffb6c1'>A pleasant scent drifts through the air.</span>")
					nearby.add_stress(/datum/stressevent/pleasant_scent)

/datum/quirk/hunted
	carries_to_beast_form = TRUE
	name = "Marked by Gnolls"
	desc = "For one reason or another, I have been deemed a target worthy of Graggar's champions. I hear their cackles anywhere I go."
	warning_text = "<span style='font-size:120%;'>THIS QUIRK ENCOURAGES GNOLLS TO HUNT YOU DOWN!</span><br>\
	You may potentially be killed in the process!"
	point_cost = 0
	added_traits = list(TRAIT_GNOLL_HUNTED)
	var/attempts_left = 10

// I genuinely couldn't tell you why this needs to be a thing, but it existed when hunted was a vice.
// Therefore, we're keeping the behavior now that it's a quirk.
/datum/quirk/hunted/apply_to_human(mob/living/carbon/human/recipient)
	log_hunted_pick(recipient)

/datum/quirk/hunted/handle_traits(mob/living/carbon/human/recipient)
	. = ..()
	if(recipient.islatejoin && !recipient.hunted_latejoin_announced)
		// Finish applying the quirk and class setup before advertising a trackable target.
		addtimer(CALLBACK(recipient, TYPE_PROC_REF(/mob/living/carbon/human, announce_hunted_latejoin)), 0)

/datum/quirk/hunted/proc/log_hunted_pick(mob/living/carbon/human/H)
	if(!H.name) // The vice version of hunted used Life() for its timing, so deleted mobs would automatically stop timing.
		if(attempts_left <= 0) // We're not riding off of that anymore, so let's have it give up after ten attemps a la Lawless.
			return
		attempts_left--
		addtimer(CALLBACK(src, PROC_REF(log_hunted_pick), H), 1 SECONDS)
		return
	log_hunted("[H.ckey] playing as [H.name] had the hunted trait by quirk.")

/datum/quirk/werewolf_hunted
	carries_to_beast_form = TRUE
	name = "Marked for Werewolves"
	desc = "Dendor's beasts know my scent. When the howls draw near, I wonder how long I have left to run."
	warning_text = "Werewolves can pick up your scent and track you across the realm. You may be hunted and killed! You can choose whether you sense the hunt."
	point_cost = 0
	added_traits = list(TRAIT_WEREWOLF_HUNTED)

/datum/quirk/werewolf_hunted/apply_to_human(mob/living/carbon/human/recipient)
	log_hunted("[recipient.ckey] playing as [recipient.real_name] was marked for werewolves by quirk.")

/datum/quirk/werewolf_hunted/handle_traits(mob/living/carbon/human/recipient)
	. = ..()
	if(recipient.islatejoin && !recipient.werewolf_hunted_latejoin_announced)
		addtimer(CALLBACK(recipient, TYPE_PROC_REF(/mob/living/carbon/human, announce_werewolf_hunted_latejoin)), 0)

/datum/quirk/assassintarget
	carries_to_beast_form = TRUE
	name = "Marked for Reckoning"
	desc = "Something in my past has put a price on me. I can choose what the Assassin was hired to do."
	warning_text = "Assassins can track you. Your target type determines what they may do under the contract."
	point_cost = 0
	added_traits = list(TRAIT_ASSASSIN_TARGET)

/datum/quirk/assassintarget/handle_traits(mob/living/carbon/human/recipient)
	. = ..()
	if(recipient.islatejoin && !recipient.assassin_target_latejoin_announced)
		// Wait for the character to finish equipping before announcing their arrival.
		addtimer(CALLBACK(recipient, TYPE_PROC_REF(/mob/living/carbon/human, announce_assassin_target_latejoin)), 0)

/datum/quirk/nightowl
	carries_to_beast_form = TRUE
	name = "Night Owl"
	desc = "I've always preferred Noc over his other half."
	added_traits = list(TRAIT_NIGHT_OWL)

// Gives minor nobility, but what is a minor noble anyways?
// If we were being realistic then only the grand duke and baron would be real nobles.
// I guess we're saying that real nobility is people who are recognized by Astrata??????????
// Who fucking cares, bro.
/datum/quirk/noble
	name = "Noble"
	desc = "By birth, blade or brain, I carry noble blood, if only a minor and untitled line of it, with no estate to support me. I've kept a familial heirloom as a reminder of my lineage."
	custom_text = "This quirk grants only MINOR nobility, without estate income or the Great Writ's tax exemption."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that is already a noble!"
	point_cost = 1
	added_traits = list(TRAIT_NOBLE)
	added_skills = list(list(/datum/skill/misc/reading, 1, 6))
	added_stashed_items = list(
	"Heirloom Amulet" = /obj/item/clothing/neck/roguetown/ornateamulet/noble
	)
	incompatible_vices = list(/datum/charflaw/lawless)
	incompatible_quirks = list(/datum/quirk/disgracednoble, /datum/quirk/gossiper)
	incompatible_traits = list(TRAIT_NOBLE)

/datum/quirk/noble/apply_to_human(mob/living/carbon/human/recipient)
	recipient.social_rank = max(recipient.social_rank, SOCIAL_RANK_MINOR_NOBLE)

/datum/quirk/outdoorsy
	carries_to_beast_form = TRUE
	name = "Outdoorsy"
	desc = "My experience in the wilds allows me to fall asleep on surfaces like treebranches as if they were beds."
	custom_text = "This does not make branches effective beds or allow you to walk on them, simply that you can sleep on them easily."
	added_traits = list(TRAIT_OUTDOORSMAN)
	incompatible_virtues = list(/datum/virtue/utility/woodwalker)

/datum/quirk/pretty
	name = "Pretty"
	desc = "I'm no great beauty, but people seem to like looking at my face well enough."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that is already beautiful!"
	point_cost = 1
	added_traits = list(TRAIT_PRETTY)
	incompatible_virtues = list(/datum/virtue/utility/socialite)
	incompatible_quirks = list(/datum/quirk/ugly)
	incompatible_traits = list(TRAIT_BEAUTIFUL)

/datum/quirk/rawdiet
	carries_to_beast_form = TRUE
	name = "Raw Diet"
	desc = "Be it from unnatural anatomy or simply a bizarre tolerance, I can eat raw meat and uncooked food as if it were natural."
	custom_text = "Lets you eat raw meat and uncooked food without getting poisoned. Rotten food, organs, and dirty water will still poison you."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that already possesses an unnatural metabolism!"
	point_cost = 1
	added_traits = list(TRAIT_RAW_EATER)
	incompatible_virtues = list(/datum/virtue/utility/feral_appetite)
	incompatible_traits = list(TRAIT_NASTY_EATER, TRAIT_ORGAN_EATER, TRAIT_WILD_EATER)

/datum/quirk/roughlover
	name = "Rough Lover"
	desc = "With strong intent, I am a violent partner in bed. Breaking pelvis and spirit alike."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that is already a bedbreaker!"
	point_cost = 0
	carries_to_beast_form = TRUE
	added_traits = list(TRAIT_DEATHBYSNUSNU)
	incompatible_traits = list(TRAIT_DEATHBYSNUSNU)

/datum/quirk/scarred
	name = "Scarred"
	desc = "My face bears terrible scars that make identification difficult, but not impossible."
	point_cost = 0
	added_traits = list(TRAIT_SCARRED)

/datum/quirk/sealbearer
	name = "Seal Bearer"
	desc = "I keep a custom seal of my own, for marking my letters and documents."
	custom_text = "Adds a blank custom seal, a tallowpot and a lump of soft tallow to your stash. Intellectual and Traveling Scholar already provide the same kit."
	added_stashed_items = list(
		"Blank Custom Seal" = /obj/item/seal/custom,
		"Tallowpot" = /obj/item/inqarticles/tallowpot,
		"Soft Tallow" = /obj/item/reagent_containers/food/snacks/tallow/soft,
	)
	incompatible_virtues = list(/datum/virtue/background/linguist, /datum/virtue/pack/travelingscholar)

/datum/quirk/secondvoice
	incompatible_quirks = list(/datum/quirk/multivoice)
	name = "Second Voice"
	desc = "From performance, deception, or by a need to change yourself in uncanny ways, you've acquired a second, perfect voice. You may switch between them at any point."
	custom_text = "Customize and preview your second vocal bark here. Use Swap Voice in the IC tab to change voices, and Change Second Voice to choose its chat color."
	incompatible_vices = list(/datum/charflaw/mute, /datum/charflaw/unintelligible)

/datum/quirk/secondvoice/apply_to_human(mob/living/carbon/human/recipient)
	recipient.second_voice_bark = recipient.client?.prefs?.second_voice_bark?.Copy()
	add_verb(recipient, /mob/living/carbon/human/proc/changevoice)
	add_verb(recipient, /mob/living/carbon/human/proc/swapvoice)

/datum/quirk/multivoice
	name = "Many Voiced"
	desc = "Whether arcyne, divine, or some other bizarre way, you have many voices. You have the ability to switch between any of them at any time."
	custom_text = "Grants you a new verb in your IC tab. It allows you the option to select a new voice color at any time."
	point_cost = 2
	incompatible_vices = list(/datum/charflaw/mute, /datum/charflaw/unintelligible)
	incompatible_quirks = list(/datum/quirk/secondvoice)

/datum/quirk/multivoice/apply_to_human(mob/living/carbon/human/recipient)
	add_verb(recipient, /mob/living/carbon/human/proc/change_voice)

/mob/living/carbon/human/proc/change_voice()
	set name = "Change Voice"
	set category = "IC"

	var/newcolor = input(src, "Choose your character's voice color:", "VOICE COLOR","#a0a0a0") as color|null
	if(!newcolor)
		return FALSE
	voice_color = sanitize_hexcolor(newcolor)
	return TRUE

/datum/quirk/ugly
	name = "Ugly"
	desc = "My face is ugly and makes everyone who looks at me miserable."
	point_cost = 0
	added_traits = list(TRAIT_UNSEEMLY)
	incompatible_virtues = list(/datum/virtue/utility/socialite)

/datum/quirk/underdarkchef
	name = "Underdark Chef"
	desc = "I've picked up a few culinary secrets from the Underdark. Spider meat is more versatile than you'd think."
	custom_text = "Allows you to prepare recipes utilizing spider meat."
	warning_text = "This quirk does nothing if you are already a drow!"
	added_traits = list(TRAIT_UNDERDARK_CHEF)

/datum/quirk/unsettling
	name = "Unsettling"
	desc = "My appearance is deeply unsettling to most. There's something profoundly wrong about my features."
	point_cost = 1
	added_traits = list(TRAIT_UNSETTLING)
	incompatible_virtues = list(/datum/virtue/utility/socialite)
	incompatible_quirks = list(/datum/quirk/ugly, /datum/quirk/pretty)

/datum/quirk/selfaware
	carries_to_beast_form = TRUE
	name = "Self Aware"
	desc = "I've always been conscious about how hurt my body can get."
	warning_text = "This quirk costs nothing and does not apply if you are playing a role that already has self aware!"
	added_traits = list(TRAIT_SELF_AWARE)
	incompatible_traits = list(TRAIT_SELF_AWARE)

/datum/quirk/virgin
	name = "Virgin"
	point_cost = 0
	desc = "I am inexperienced with intimacy, and attractive people leave me flustered."
	custom_text = "Starts you as a virgin. Choose who attracts you. Their company and touch can leave you flustered; unwanted attention feels uncomfortable. Your first experience replaces these nerves with brief confidence or unease. Anal first experiences are tracked separately."
	added_traits = list(TRAIT_VIRGIN_NERVES)

/datum/quirk/virgin/apply_to_human(mob/living/carbon/human/recipient)
	recipient.virginity = TRUE
	recipient.anal_virginity = TRUE
	recipient.AddComponent(/datum/component/virgin_nerves)
	recipient.AddComponent(/datum/component/anal_inexperience)

/datum/quirk/resident
	name = "Resident"
	desc = "I'm a resident of these lands. I have an account in the city's treasury and a home in the city."
	point_cost = 2
	added_traits = list(TRAIT_RESIDENT)
	incompatible_traits = list(TRAIT_RESIDENT)
	incompatible_virtues = list(/datum/virtue/utility/resident)

/datum/quirk/resident/handle_traits(mob/living/carbon/human/recipient)
	ADD_TRAIT(recipient, TRAIT_RESIDENT, /datum/quirk/resident)
	recipient.apply_resident_benefits()
