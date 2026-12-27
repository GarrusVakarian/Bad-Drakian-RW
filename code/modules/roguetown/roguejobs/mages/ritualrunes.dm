// Shared by rune examine and the Enchanting guide.
GLOBAL_LIST_INIT(arcyne_rune_guides, list(
	/obj/effect/decal/cleanable/roguerune/arcyne/knowledge = list(
		"purpose" = "This rune sharpens the mind of the mage who invokes it.",
		"steps" = list(
			"Place one piece of crystalized mana directly on the rune.",
			"Click the rune with an empty hand. It consumes the mana and gives you +2 Intelligence for 10 minutes.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/empowerment = list(
		"purpose" = "This array lends temporary power to those gathered around it.",
		"steps" = list(
			"Click the array with an empty hand and choose a ritual. It can improve Strength, Constitution, Speed, Perception, or Willpower, or grant darksight.",
			"Place the chosen ritual’s ingredients on the ground within one tile of the center. If anything is missing, the array tells you what to bring.",
			"See Empowerment Rituals in the Enchanting guide for the ingredients, effects and duration of each ritual.",
			"Invoke the ritual while everyone you want to empower is within one tile of the center. A successful ritual consumes its ingredients and buffs creatures in that area.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/enchantment = list(
		"purpose" = "This array binds enchantments into scrolls.",
		"steps" = list(
			"Click the array with an empty hand and choose a Tier 1 or 2 enchantment. You need Arcane Magic skill and either Arcyne Training or Leyline Attunement. The array can be used away from a leyline.",
			"Put one blank scroll, one cinnabar, and the recipe’s other ingredients on the ground within one tile of the center. The Enchanting guide’s Enchantments chapter lists the recipes. The array also reports missing ingredients.",
			"Invoke the enchantment to consume the ingredients and produce a scroll. Pick up the finished scroll and use it on compatible gear. Examine the scroll to see what it does and what it can enchant.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/wall = list(
		"purpose" = "This matrix raises a barrier of arcyne force.",
		"steps" = list(
			"Put the ingredients directly on the matrix. Stand on it and face the direction you want the barrier to appear. Click the matrix with an empty hand and choose a wall ritual.",
			"Lesser Arcyne Wall needs two elemental motes, one piece of crystalized mana, and one arcanic meld. It makes one row up to five tiles wide, two tiles in front of the matrix.",
			"Greater Arcyne Wall needs four elemental motes, two pieces of crystalized mana, and one arcanic meld. It adds a second row one tile farther out.",
			"A successful ritual consumes its ingredients. The caster can pass through the barrier. Anyone can dismiss it by clicking the matrix again with an empty hand.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/teleport = list(
		"purpose" = "This matrix sends nearby creatures and loose objects to another convergence matrix.",
		"steps" = list(
			"Draw a second planar convergence matrix at the destination. If you carve it with a dagger, choose a keyword to identify it in the destination list. Keep its center clear so arrivals have somewhere to land.",
			"Put one runed artifact, one leyline shard, and one dense arcanic meld on the ground within two tiles of the departure matrix.",
			"Click the departure matrix with an empty hand and choose the destination from the list. Stay beside the departure matrix until you confirm.",
			"The matrix consumes the ingredients once the destination is clear. It tries to send loose objects and creatures within two tiles first, then you. Anchored objects stay behind.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/summoning = list(
		"purpose" = "This matrix calls creatures through a leyline for Tier 1 encounters.",
		"steps" = list(
			"Draw the matrix within seven tiles of a leyline crystal on the same level. If several crystals are in range, the nearest supplies the ritual. Leave room for the summoned creatures.",
			"Click the matrix with an empty hand and choose a Tier 1 encounter. One arcane caster can lead it. The crystal must support the encounter and have a use remaining, and you need a personal attunement charge.",
			"Stay beside the matrix without moving and remain able to speak until the chant finishes. A successful summon spends one personal charge and one crystal use. Your available charges grow by one each day, and the crystal’s uses reset daily.",
			"Be ready to fight what comes through. The crystal’s realm affects the size of the group, and the ritual can surge and bring reinforcements. The Enchanting guide explains encounters and their drops.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/summoning/mid = list(
		"purpose" = "This matrix calls creatures through a leyline for encounters up to Tier 2.",
		"steps" = list(
			"Draw the matrix within seven tiles of a leyline crystal on the same level. If several crystals are in range, the nearest supplies the ritual. Leave room for the summoned creatures.",
			"Click the matrix with an empty hand and choose an encounter. One arcane caster can lead Tier 1 and 2 encounters. Examine the crystal to check its tier and remaining uses, and make sure you have a personal attunement charge.",
			"Stay beside the matrix without moving and remain able to speak until the chant finishes. A successful summon spends one personal charge and one crystal use. Your available charges grow by one each day, and the crystal’s uses reset daily.",
			"Be ready to fight what comes through. Ordinary encounters include stronger realm creatures, Leyline Lycans, and Voidstone Obelisks. The crystal’s realm can affect group size, and surges can bring reinforcements. The Enchanting guide explains encounters and their drops.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/enchantment/greater = list(
		"purpose" = "This array binds enchantments of any tier into scrolls.",
		"steps" = list(
			"Use an arcyne silver dagger to carve this array. You need Arcane Magic skill and either Arcyne Training or Leyline Attunement. The array can be used away from a leyline.",
			"Place one blank scroll, one cinnabar, and the recipe’s other ingredients on the ground within two tiles of the center. The Enchantments chapter lists the recipes.",
			"Click with an empty hand and choose the enchantment. A successful ritual uses up the ingredients and leaves a scroll. Examine the scroll, then use it on compatible gear.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/wallgreater = list(
		"purpose" = "This matrix raises an arcyne fortress around its center.",
		"steps" = list(
			"Carve the matrix with an arcyne silver dagger on open ground. Leave ample space in every direction. The fortress rises around the matrix and clears nearby structures and dense objects. Keep it well away from buildings you want to preserve.",
			"Place three runed artifacts, three pieces of crystalized mana, and one sorcerous weave on the ground within two tiles of the center.",
			"Click the matrix with an empty hand to raise the fortress. A successful invocation consumes the materials.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/summoning/adv = list(
		"purpose" = "This matrix calls creatures through a leyline for encounters up to Tier 3.",
		"steps" = list(
			"Use an arcyne silver dagger to carve the matrix within seven tiles of a leyline crystal on the same level. The closest crystal must support the chosen tier and have a use left. The leader needs a personal attunement charge.",
			"Click the matrix with an empty hand and choose an encounter. Tier 3 requires two conscious chanters with Arcane skill who can speak. The assisting chanter must stand within three tiles of the center.",
			"The leader must stay beside the matrix and hold still until the chant finishes. A successful summon spends one personal charge and one crystal use. Be ready for a mix of stronger and weaker creatures.",
		),
	),
	/obj/effect/decal/cleanable/roguerune/arcyne/summoning/max = list(
		"purpose" = "This matrix can call the strongest leyline encounters, including the Void Dragon.",
		"steps" = list(
			"Carve the matrix with an arcyne silver dagger within seven tiles of a leyline crystal on the same level. The closest crystal must support the encounter and have a use left. The leader needs a personal attunement charge.",
			"Click with an empty hand and choose an encounter. Tier 4 opens on day 4. Tier 5 opens on day 5. Both require three conscious Arcane-skilled chanters who can speak. Assistants must stay within three tiles of the center.",
			"For Void Dragon Calling, use the unstable crystal. Place five runed artifacts, three voidstones, three leyline shards, one abyssal flame, one sylvan essence, and one elemental relic within one tile of the center.",
			"The leader must stay beside the matrix and hold still until the chant finishes. Success spends one personal charge and one crystal use and consumes any required offerings. The Void Dragon arrives alone.",
		),
	),
))

#define QDEL_LIST_CONTENTS(L) if(L) { for(var/I in L) qdel(I); L.Cut(); }
/obj/effect/decal/cleanable/roguerune	// basis for all rituals
	name = "ritualrune"
	desc = "Strange symbols pulse upon the ground..."
	anchored = TRUE
	icon = 'icons/obj/rune.dmi'
	icon_state = "6"
	resistance_flags = FIRE_PROOF | UNACIDABLE | ACID_PROOF
	layer = SIGIL_LAYER
	color = null
	var/magictype = "arcyne"//"arcyne", "divine", "druid", "blood"
	var/runesize = 0	//Used to determine range of 'range' of the rune when counting for invokers. Should correspond to rune size. EX: 32x32 and 96x96 should be size 1. Increase each size by one for every tile radius increase after.
	var/invoker_name = "basic rune"

	/// The description of the ritual rune shown to those who have knowledge to examine it
	var/invoker_desc = "a basic rune with no function."

	/// This is said by those when the rune is invoked.
	var/invocation = "Aiy ele-mayo!"
	/// The amount of invokers required around the rune to invoke it.
	var/req_invokers = 1

	/// If we have a description override for required invokers to invoke
	var/req_invokers_text
	/// Used for some runes, this is for when you want a rune to not be usable when in use.
	var/rune_in_use = FALSE

	/// Used when you want to keep track of who erased the rune
	var/log_when_erased = FALSE
	/// If has more then one ritual associated, TRUE. Else, FALSE
	var/ritual_number = FALSE
	/// Whether this rune can be scribed or if it's admin only / special spawned / whatever
	var/can_be_scribed = TRUE
	/// How long the rune takes to erase
	var/erase_time = 1.5 SECONDS
	/// How long the rune takes to create
	var/scribe_delay = 4 SECONDS
	/// If a rune cannot be speed boosted while scribing on certain turfs
	var/no_scribe_boost = FALSE
	/// If a rune provides a bonus to a spell, or spellbook reading.
	var/spellbonus = 0
	/// Hhow much damage you take doing it
	var/scribe_damage = 0.1
	/// How much damage invokers take when invoking it
	var/invoke_damage = 0
	/// If the rune requires a keyword when scribed
	var/req_keyword = FALSE
	/// The actual keyword for the rune
	var/keyword
	/// Global proc to call while the rune is being created
	var/started_creating
	/// Global proc to call if the rune fails to be created
	var/failed_to_create
	var/active = FALSE
	/// Tier var is used for 'tier' of rune, if the rune has tiers. EX: Summoning runes. If it doesn't have tiers, set tier to 0.
	var/tier = 1
	/// ritual result is the result of a ritual!
	var/ritual_result
	var/datum/runeritual/pickritual		//selected
	var/associated_ritual = null	//Associated ritual for runes with only 1 ritual. Use in tandom with ritual_number

/proc/isarcyne(mob/living/carbon/human/A)
	return istype(A) && A.mind && (A.get_skill_level(/datum/skill/magic/arcane) > SKILL_LEVEL_NONE)	//checks if person has arcane skill

/proc/isdivine(mob/living/carbon/human/A)
	return istype(A) && A.mind && (A.get_skill_level(/datum/skill/magic/holy) > SKILL_LEVEL_NONE)	//checks if person has holy/divine skill

/proc/isdruid(mob/living/carbon/human/A)
	return istype(A) && A.mind && (A.get_skill_level(/datum/skill/magic/druidic) > SKILL_LEVEL_NONE)	//checks if person has druidic skill

/proc/isblood(mob/living/carbon/human/A)
	return istype(A) && A.mind && (A.get_skill_level(/datum/skill/magic/blood) > SKILL_LEVEL_NONE)		//checks if person has blood magic skill

GLOBAL_LIST_INIT(rune_types, generate_rune_types())
GLOBAL_LIST_INIT(t1rune_types, generate_t1rune_types())
GLOBAL_LIST_INIT(t2rune_types, generate_t2rune_types())
GLOBAL_LIST_INIT(t3rune_types, generate_t3rune_types())
GLOBAL_LIST_INIT(t4rune_types, generate_t4rune_types())

/// List of all teleport runes
GLOBAL_LIST(teleport_runes)

/// Returns an associated list of rune types. [rune.cultist_name] = [typepath]
/proc/generate_rune_types()
	RETURN_TYPE(/list)
	var/list/runes = list()
	for(var/obj/effect/decal/cleanable/roguerune/rune as anything in subtypesof(/obj/effect/decal/cleanable/roguerune))
		if(!initial(rune.can_be_scribed))
			continue
		runes[initial(rune.name)] = rune // Uses the invoker name for displaying purposes
	return runes

/proc/generate_t1rune_types()
	RETURN_TYPE(/list)
	var/list/runes = list()
	for(var/obj/effect/decal/cleanable/roguerune/rune as anything in subtypesof(/obj/effect/decal/cleanable/roguerune))
		if(rune.tier > 1)
			continue
		if(!initial(rune.can_be_scribed))
			continue
		runes[initial(rune.name)] = rune // Uses the invoker name for displaying purposes
	return runes
/proc/generate_t2rune_types()
	RETURN_TYPE(/list)
	var/list/runes = list()
	for(var/obj/effect/decal/cleanable/roguerune/rune as anything in subtypesof(/obj/effect/decal/cleanable/roguerune))
		if(rune.tier > 2)
			continue
		if(!initial(rune.can_be_scribed))
			continue
		runes[initial(rune.name)] = rune // Uses the invoker name for displaying purposes
	return runes
/proc/generate_t3rune_types()
	RETURN_TYPE(/list)
	var/list/runes = list()
	for(var/obj/effect/decal/cleanable/roguerune/rune as anything in subtypesof(/obj/effect/decal/cleanable/roguerune))
		if(rune.tier > 3)
			continue
		if(!initial(rune.can_be_scribed))
			continue
		runes[initial(rune.name)] = rune // Uses the invoker name for displaying purposes
	return runes

/proc/generate_t4rune_types()
	RETURN_TYPE(/list)
	var/list/runes = list()
	for(var/obj/effect/decal/cleanable/roguerune/rune as anything in subtypesof(/obj/effect/decal/cleanable/roguerune))
		if(!initial(rune.can_be_scribed))
			continue
		runes[initial(rune.name)] = rune // Uses the invoker name for displaying purposes
	return runes


/obj/effect/decal/cleanable/roguerune/Initialize(mapload, set_keyword)
	. = ..()
	if(set_keyword)
		keyword = set_keyword

/obj/effect/decal/cleanable/roguerune/proc/do_invoke_glow()
	set waitfor = FALSE
	animate(src, transform = matrix()*2, alpha = 0, time = 5, flags = ANIMATION_END_NOW) //fade out
	sleep(0.5 SECONDS)
	animate(src, transform = matrix(), alpha = 255, time = 0, flags = ANIMATION_END_NOW)

/obj/effect/decal/cleanable/roguerune/proc/fail_invoke()
	//This proc contains the effects of a rune if it is not invoked correctly, through either invalid wording or not enough cultists. By default, it's just a basic fizzle.
	visible_message(span_warning("The markings pulse with a small flash of light, then fall dark."))
	var/oldcolor = color
	color = rgb(255, 0, 0)
	animate(src, color = oldcolor, time = 5)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_atom_colour)), 0.5 SECONDS)

/obj/effect/decal/cleanable/roguerune/attack_hand(mob/living/user)
	if(rune_in_use)
		to_chat(user, span_notice("Someone is already using this rune."))
		return
	if(.)
		return
	if(!ritual_number )					//Only one option of ritual for this rune
		var/list/invokers = can_invoke(user)
		if(length(invokers) >= req_invokers)		//Enough invokers? If Yes, invoke
			invoke(invokers)
		else
			to_chat(user, span_danger("You need [req_invokers - length(invokers)] more adjacent invokers to use this rune in such a manner."))	//Needs more invokers, fails invoke
			fail_invoke()
	else
		var/list/invokers = can_invoke(user)
		if(length(invokers) >= req_invokers)
			var/list/rituals = list()
			if(istype(src,/obj/effect/decal/cleanable/roguerune/arcyne/summoning))
				var/tier = src.tier
				if(tier >= 4)
					rituals += GLOB.t4summoningrunerituallist
				else if(tier == 3)
					rituals += GLOB.t3summoningrunerituallist
				else if(tier == 2)
					rituals += GLOB.t2summoningrunerituallist
				else if(tier == 1)
					rituals += GLOB.t1summoningrunerituallist
			else if(istype(src,/obj/effect/decal/cleanable/roguerune/arcyne/wall))
				var/tier = src.tier
				if(tier >= 3)
					rituals += GLOB.t4wallrunerituallist
				else
					rituals += GLOB.t2wallrunerituallist
			else if(istype(src,/obj/effect/decal/cleanable/roguerune/arcyne/empowerment))
				var/tier = src.tier
				if(tier == 1)
					rituals += GLOB.buffrunerituallist
				else
					rituals+= GLOB.t2buffrunerituallist
			else if(istype(src,/obj/effect/decal/cleanable/roguerune/arcyne/enchantment))
				if(tier >= 3)
					rituals += GLOB.t4enchantmentrunerituallist
				else
					rituals += GLOB.t2enchantmentrunerituallist
			else if(istype(src,/obj/effect/decal/cleanable/roguerune/arcyne))
				rituals += GLOB.allowedrunerituallist
			var/ritualnameinput = input(user, "Rituals", "") as null|anything in rituals
			var/datum/runeritual/pickritual1
			pickritual1 = rituals[ritualnameinput]
			if(!pickritual1 || pickritual1 == null)
				rune_in_use = FALSE
				return
			if(ispath(pickritual1, /datum/runeritual/enchanting) && !has_leyline_attunement(user))
				to_chat(user, span_warning("I must be attuned to the leylines to enchant."))
				rune_in_use = FALSE
				return
			if(initial(pickritual1.tier) > src.tier && !ispath(pickritual1, /datum/runeritual/summoning/leyline_encounter))
				to_chat(user, span_hierophant_warning("Your ritual rune is not strong enough to perform this ritual."))
				rune_in_use = FALSE
				return
			invoke(invokers, pickritual1)
		else
			to_chat(user, span_danger("You need [req_invokers - length(invokers)] more adjacent invokers to use this rune in such a manner."))	//Needs more invokers, fails invoke
			rune_in_use = FALSE
			fail_invoke()
	. = ..()


/obj/effect/decal/cleanable/roguerune/proc/can_invoke(mob/living/user=null)
	rune_in_use = TRUE
	//This proc determines if the rune can be invoked at the time. If there are multiple required invokers, it will find all nearby invokers.
	var/list/invokers = list() //people eligible to invoke the rune
	if(user)
		invokers += user
	if(req_invokers > 1)
		for(var/mob/living/invoker in range(runesize, src))
			if(invoker == user)
				continue
			if(!invoker.can_speak())
				continue
			if(invoker.stat != CONSCIOUS)
				continue
			if(magictype == "arcyne")
				if(isarcyne(invoker))
					invokers += invoker
			if(magictype == "divine")
				if(isdivine(invoker))
					invokers += invoker
			if(magictype == "druid")
				if(isdruid(invoker))
					invokers += invoker
			if(magictype == "blood")
				if(isblood(invoker))
					invokers += invoker


	return invokers

/obj/effect/decal/cleanable/roguerune/proc/invoke(list/invokers, datum/runeritual/ritual, list/selected_atoms = list())		//Generic invoke proc. This will be defined on every rune, along with effects.If you want to make an object, or provide a buff, do so through this proc., have both here.
	rune_in_use = FALSE
	// Keep the scan local so a persistent rune cannot retain consumed or nearby objects.
	var/list/atoms_in_range = list()
	for(var/atom/close_atom as anything in range(runesize, src))
		if(iswallturf(close_atom))
			to_chat(usr, span_hierophant_warning("Ritual failed, [src] is blocked by [close_atom]!"))
			fail_invoke()
			return
		if(!ismovable(close_atom))
			continue
		if(isitem(close_atom))
			var/obj/item/close_item = close_atom
			if(close_item.item_flags & ABSTRACT) //woops sacrificed your own head
				continue
		if(close_atom.invisibility)
			continue
		if(close_atom == usr)
			continue
		if(close_atom == src)
			continue
		atoms_in_range += close_atom
	pickritual = new ritual
	if(!islist(pickritual.required_atoms))
		return

	// A copy of our requirements list.
	// We decrement the values of to determine if enough of each required item is present.

	var/list/requirements_list = pickritual.required_atoms.Copy()
	var/list/banned_atom_types = pickritual.banned_atom_types.Copy()
	// A list of all atoms we've selected to use in this recipe.
	for(var/atom/nearby_atom as anything in atoms_in_range)
		// Go through all of our required atoms
		if(istype(nearby_atom, /obj/item/reagent_containers))
			var/obj/item/reagent_containers/RC = nearby_atom
			if(RC.is_drainable())
				for(var/req_type in requirements_list)
					var/datum/reagent/A = RC.reagents.get_reagent(req_type)
					if(A && A.volume >= 15)
						requirements_list[req_type] -= A.volume
						selected_atoms |= nearby_atom

		for(var/req_type in requirements_list)
			// We already have enough of this type, skip
			if(requirements_list[req_type] <= 0)
				continue
			// If req_type is a list of types, check all of them for one match.
			if(islist(req_type))
				if(!(is_type_in_list(nearby_atom, req_type)))
					continue
			else if(!istype(nearby_atom, req_type))
				continue
			// if list has items, check if the strict type is banned.
			if(length(banned_atom_types))
				if(nearby_atom.type in banned_atom_types)
					continue
			// This item is a valid type. Add it to our selected atoms list.
			selected_atoms |= nearby_atom
			requirements_list[req_type]--
	var/list/what_are_we_missing = list()
	for(var/req_type in requirements_list)
		var/number_of_things = requirements_list[req_type]
		// <= 0 means it's fulfilled, skip
		if(number_of_things <= 0)
			continue
		// > 0 means it's unfilfilled - the ritual has failed, we should tell them why
		// Lets format the thing they're missing and put it into our list
		var/formatted_thing = "[number_of_things] "
		if(islist(req_type))
			var/list/req_type_list = req_type
			var/list/req_text_list = list()
			for(var/atom/possible_type as anything in req_type_list)
				req_text_list += pickritual.parse_required_item(possible_type)
			formatted_thing += english_list(req_text_list, and_text = "or")

		else
			formatted_thing = pickritual.parse_required_item(req_type)

		what_are_we_missing += formatted_thing
	if(length(what_are_we_missing))
		// Let them know it screwed up
		to_chat(usr, span_hierophant_warning("Ritual failed, missing components!"))
		// Then let them know what they're missing
		to_chat(usr, span_hierophant_warning("You are missing [english_list(what_are_we_missing)] in order to complete the ritual \"[pickritual.name]\"."))
		fail_invoke()
		return FALSE

	playsound(usr, 'sound/magic/teleport_diss.ogg', 75, TRUE)

	ritual_result = pickritual.on_finished_recipe(usr, selected_atoms, loc)

	return TRUE

/obj/effect/decal/cleanable/roguerune/arcyne	//arcane
	name = "Arcane ritual rune"
	desc = "subtype used for arcane rituals- you should not be seeing this."
	magictype = "arcyne"
	can_be_scribed = FALSE

/obj/effect/decal/cleanable/roguerune/arcyne/examine(mob/user)
	. = ..()
	var/list/guide = GLOB.arcyne_rune_guides[type]
	if(guide && isarcyne(user))
		. += guide["purpose"]

/obj/effect/decal/cleanable/roguerune/arcyne/get_mechanics_examine(mob/user)
	var/list/guide = GLOB.arcyne_rune_guides[type]
	if(!guide || !isarcyne(user))
		return ..()
	return guide["steps"]

/obj/effect/decal/cleanable/roguerune/arcyne/attack_hand(mob/living/user)
	if(!isarcyne(user))
		to_chat(user, span_warning("You aren't able to understand the words of [src]."))
		return
	. = ..()


/obj/effect/decal/cleanable/roguerune/arcyne/knowledge
	name = "Knowledge Rune"
	desc = "arcane symbols pulse upon the ground..."
	icon_state = "6"
	invocation = "Thal' un'vethar!"
	color = "#3A0B61"
	spellbonus = 15
	scribe_damage = 10
	can_be_scribed = TRUE
	associated_ritual = /datum/runeritual/knowledge
	var/buffed = FALSE

/obj/effect/decal/cleanable/roguerune/arcyne/knowledge/attack_hand(mob/living/user)
	. = ..()
/obj/effect/decal/cleanable/roguerune/arcyne/knowledge/invoke(list/invokers, datum/runeritual/runeritual)
	runeritual = associated_ritual
	var/list/selected_atoms = list()
	if(!..(invokers, runeritual, selected_atoms))
		return
//	if(!buffed)
	var/mob/living/user = usr
	user.apply_status_effect(/datum/status_effect/buff/magicknowledge)
	buffed = TRUE
	if(ritual_result)
		pickritual.cleanup_atoms(selected_atoms)

	for(var/atom/invoker in invokers)
		if(!isliving(invoker))
			continue
		var/mob/living/living_invoker = invoker
		if(invocation)
			living_invoker.say(invocation, language = /datum/language/common, ignore_spam = TRUE, forced = "cult invocation")
		if(invoke_damage)
			living_invoker.apply_damage(invoke_damage, BRUTE)
			to_chat(living_invoker,  span_italics("[src] saps your strength!"))
	do_invoke_glow()


/obj/effect/decal/cleanable/roguerune/arcyne/empowerment
	name = "Empowerment Array"
	desc = "arcane symbols pulse upon the ground..."
	icon = 'icons/effects/96x96.dmi'
	icon_state = "empowerment"
	tier = 2
	runesize = 1
	pixel_x = -32 //So the big ol' 96x96 sprite shows up right
	pixel_y = -32
	invocation = "Thal'miren vek'laris un'vethar!"
	layer = SIGIL_LAYER
	can_be_scribed = TRUE
	ritual_number = TRUE

/obj/effect/decal/cleanable/roguerune/arcyne/empowerment/invoke(list/invokers, datum/runeritual/buff/runeritual)
	var/list/selected_atoms = list()
	if(!..(invokers, runeritual, selected_atoms))
		return

	var/buffedstat = runeritual.buff
	for(var/mob/living/invoker in range(runesize, src))
		invoker.apply_status_effect(buffedstat)
	if(ritual_result)
		pickritual.cleanup_atoms(selected_atoms)

	for(var/atom/invoker in invokers)
		if(!isliving(invoker))
			continue
		var/mob/living/living_invoker = invoker
		if(invocation)
			living_invoker.say(invocation, language = /datum/language/common, ignore_spam = TRUE, forced = "cult invocation")
		if(invoke_damage)
			living_invoker.apply_damage(invoke_damage, BRUTE)
			to_chat(living_invoker,  span_italics("[src] saps your strength!"))
	do_invoke_glow()

/obj/effect/decal/cleanable/roguerune/arcyne/enchantment
	name = "Imbuement Array"
	desc = "arcane symbols pulse upon the ground..."
	icon = 'icons/effects/96x96.dmi'
	icon_state = "imbuement"
	tier = 2
	runesize = 1
	pixel_x = -32 //So the big ol' 96x96 sprite shows up right
	pixel_y = -32
	invocation = "Ral'kor vek'varun eyn'torath!"
	layer = SIGIL_LAYER
	can_be_scribed = TRUE
	ritual_number = TRUE


/obj/effect/decal/cleanable/roguerune/arcyne/enchantment/attack_hand(mob/living/user)
	if(!has_leyline_attunement(user))
		to_chat(user, span_warning("I must be attuned to the leylines to enchant."))
		return
	return ..()

/obj/effect/decal/cleanable/roguerune/arcyne/enchantment/invoke(list/invokers, datum/runeritual/runeritual)
	if(!length(invokers) || !has_leyline_attunement(invokers[1]))
		rune_in_use = FALSE
		return
	var/list/selected_atoms = list()
	if(!..(invokers, runeritual, selected_atoms))
		return
	if(ritual_result)
		pickritual.cleanup_atoms(selected_atoms)

	for(var/atom/invoker in invokers)
		if(!isliving(invoker))
			continue
		var/mob/living/living_invoker = invoker
		if(invocation)
			living_invoker.say(invocation, language = /datum/language/common, ignore_spam = TRUE, forced = "cult invocation")
		if(invoke_damage)
			living_invoker.apply_damage(invoke_damage, BRUTE)
			to_chat(living_invoker,  span_italics("[src] saps your strength!"))
	do_invoke_glow()

/obj/effect/decal/cleanable/roguerune/arcyne/enchantment/greater	//used for better quality of learning, grants temporary 2 minute INT bonus.
	name = "Greater Imbuement Array"
	desc = "arcane symbols pulse upon the ground..."
	icon = 'icons/effects/160x160.dmi'
	icon_state = "imbuement"
	tier = 4
	runesize = 2
	pixel_x = -64 //So the big ol' 96x96 sprite shows up right
	pixel_y = -64
	invocation = "Zar'kalthra ul'norak ven'thelis!"


/obj/effect/decal/cleanable/roguerune/arcyne/wall
	name = "Wall Accession Matrix"
	desc = "arcane symbols litter the ground- is that a wall of some sort?"
	icon_state = "wall"
	tier = 2
	invocation = "Fren'aleth ar'quor!"
	ritual_number = TRUE
	can_be_scribed = TRUE
	color = "#184075"
	var/list/barriers = list()

/obj/effect/decal/cleanable/roguerune/arcyne/wall/Destroy()
	QDEL_LIST_CONTENTS(barriers)
	barriers = null
	return ..()

/obj/effect/decal/cleanable/roguerune/arcyne/wall/attack_hand(mob/living/user)
	if(active)
		QDEL_LIST_CONTENTS(barriers)
		to_chat(user, span_warning("You deactivate the [src]!"))
		playsound(usr, 'sound/magic/teleport_diss.ogg', 75, TRUE)
		active = FALSE
		return
	. = ..()
/obj/effect/decal/cleanable/roguerune/arcyne/wall/invoke(list/invokers, datum/runeritual/runeritual)
	var/list/selected_atoms = list()
	if(!..(invokers, runeritual, selected_atoms))
		return
	if(pickritual.tier == 1)
		var/mob/living/user = usr
		var/turf/target_turf = get_step(get_step(src, user.dir), user.dir)
		var/turf/target_turf_two = get_step(target_turf, turn(user.dir, 90))
		var/turf/target_turf_three = get_step(target_turf, turn(user.dir, -90))
		var/turf/target_turf_four = get_step(target_turf_two, turn(user.dir, 90))
		var/turf/target_turf_five = get_step(target_turf_three, turn(user.dir, -90))
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_two)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_two, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_three)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_three, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_four)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_four, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_five)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_five, user)
			src.barriers += newbarrier
		active = TRUE
	else
		var/mob/living/user = usr
		var/turf/target_turf = get_step(get_step(src, user.dir), user.dir)
		var/turf/target_turf_two = get_step(target_turf, turn(user.dir, 90))
		var/turf/target_turf_three = get_step(target_turf, turn(user.dir, -90))
		var/turf/target_turf_four = get_step(target_turf_two, turn(user.dir, 90))
		var/turf/target_turf_five = get_step(target_turf_three, turn(user.dir, -90))
		var/turf/target_turfline2 = get_step(target_turf, user.dir)
		var/turf/target_turfline2_two = get_step(target_turfline2, turn(user.dir, 90))
		var/turf/target_turfline2_three = get_step(target_turfline2, turn(user.dir, -90))
		var/turf/target_turfline2_four = get_step(target_turfline2_two, turn(user.dir, 90))
		var/turf/target_turfline2_five = get_step(target_turfline2_three, turn(user.dir, -90))
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_two)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_two, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_three)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_three, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_four)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_four, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turf_five)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turf_five, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turfline2)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turfline2, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turfline2_two)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turfline2_two, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turfline2_three)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turfline2_three, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turfline2_four)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turfline2_four, user)
			src.barriers += newbarrier
		if(!locate(/obj/structure/arcyne_wall/caster) in target_turfline2_five)
			var/obj/structure/arcyne_wall/caster/newbarrier = new(target_turfline2_five, user)
			src.barriers += newbarrier
		active = TRUE

	if(ritual_result)
		pickritual.cleanup_atoms(selected_atoms)

	for(var/atom/invoker in invokers)
		if(!isliving(invoker))
			continue
		var/mob/living/living_invoker = invoker
		if(invocation)
			living_invoker.say(invocation, language = /datum/language/common, ignore_spam = TRUE, forced = "cult invocation")
		if(invoke_damage)
			living_invoker.apply_damage(invoke_damage, BRUTE)
			to_chat(living_invoker,  span_italics("[src] saps your strength!"))
	do_invoke_glow()

/obj/effect/decal/cleanable/roguerune/arcyne/wallgreater
	name = "Fortress Accession Matrix"
	desc = "A massive sigil- is that a wall in the center?"
	icon = 'icons/effects/160x160.dmi'
	icon_state = "wall"
	tier = 3
	invocation = "Thar'morak dul'vorr keth'alor!"
	ritual_number = FALSE
	runesize = 2
	pixel_x = -64 //So the big ol' 96x96 sprite shows up right
	pixel_y = -64
	pixel_z = 0
	can_be_scribed = TRUE
//	var/id = "arcyne_fortress"
	var/datum/map_template/template
	var/fortress = /datum/map_template/arcyne_fortress
	var/list/barriers = list()
	associated_ritual = /datum/runeritual/other/wall/t3

/obj/effect/decal/cleanable/roguerune/arcyne/wallgreater/proc/clear_fortress_area(turf/deploy_location)
	if(!template)
		return

	// Load parsed map (same way load() does)
	var/datum/parsed_map/parsed = template.cached_map || new(file(template.mappath))
	if(!parsed?.bounds)
		return

	var/list/b = parsed.bounds

	var/z_offset_min = b[MAP_MINZ]
	var/z_offset_max = b[MAP_MAXZ]

	var/half_w = round(template.width / 2)
	var/half_h = round(template.height / 2)

	var/start_x = max(1, deploy_location.x - half_w - 6)
	var/end_x   = min(world.maxx, deploy_location.x + half_w + 6)
	var/start_y = max(1, deploy_location.y - half_h - 6)
	var/end_y   = min(world.maxy, deploy_location.y + half_h + 6)

	// Iterate exact Z range the template will use
	for(var/z_offset in z_offset_min to z_offset_max)
		var/z = deploy_location.z + (z_offset - z_offset_min)

		if(z < 1 || z > world.maxz)
			continue

		for(var/x in start_x to end_x)
			for(var/y in start_y to end_y)
				var/turf/T = locate(x, y, z)
				if(!T)
					continue

				// Delete structures
				for(var/obj/structure/S in T)
					qdel(S)

				// Delete dense blockers
				for(var/obj/O in T)
					if(O.density && !istype(O, /obj/effect))
						qdel(O)

/obj/effect/decal/cleanable/roguerune/arcyne/wallgreater/proc/get_template(/datum/map_template/arcyne_fortress/fortress)

	to_chat(usr, span_hierophant_warning("template retrieving"))
	var/datum/map_template/temporary = new fortress
	template = SSmapping.map_templates[temporary.id]
	if(!template)
		WARNING("Shelter template ([template.id]) not found!")
		qdel(src)


/obj/effect/decal/cleanable/roguerune/arcyne/wallgreater/invoke(list/invokers, datum/runeritual/ritual)
	ritual = associated_ritual
	var/list/selected_atoms = list()
	if(!..(invokers, ritual, selected_atoms))
		return
	if(QDELETED(src))
		return
	var/turf/deploy_location = get_turf(src)
	get_template(template)
	clear_fortress_area(deploy_location)
	template.load(deploy_location, centered = TRUE)
	if(ritual_result)
		pickritual.cleanup_atoms(selected_atoms)

	for(var/atom/invoker in invokers)
		if(!isliving(invoker))
			continue
		var/mob/living/living_invoker = invoker
		if(invocation)
			living_invoker.say(invocation, language = /datum/language/common, ignore_spam = TRUE, forced = "cult invocation")
		if(invoke_damage)
			living_invoker.apply_damage(invoke_damage, BRUTE)
			to_chat(living_invoker,  span_italics("[src] saps your strength!"))
	do_invoke_glow()

/obj/effect/decal/cleanable/roguerune/arcyne/teleport
	name = "Planar Convergence Matrix"
	desc = "A large spiraling sigil that seems to thrum with power."
	icon = 'icons/effects/160x160.dmi'
	icon_state = "portal"
	tier = 2
	invocation = "Xel'tharr un'korel!"
	ritual_number = FALSE
	req_keyword = TRUE
	runesize = 2
	pixel_x = -64 //So the big ol' 96x96 sprite shows up right
	pixel_y = -64
	pixel_z = 0
	can_be_scribed = TRUE
	associated_ritual = /datum/runeritual/teleport
	var/listkey
/obj/effect/decal/cleanable/roguerune/arcyne/teleport/Initialize(mapload, set_keyword)
	. = ..()
	var/area/A = get_area(src)
	var/locname = initial(A.name)
	listkey = set_keyword ? "[set_keyword] [locname]":"[locname]"
	LAZYADD(GLOB.teleport_runes, src)

/obj/effect/decal/cleanable/roguerune/arcyne/teleport/Destroy()
	LAZYREMOVE(GLOB.teleport_runes, src)
	return ..()

/obj/effect/decal/cleanable/roguerune/arcyne/teleport/invoke(list/invokers, datum/runeritual/runeritual)
	runeritual = associated_ritual
	var/list/selected_atoms = list()
	if(!..(invokers, runeritual, selected_atoms))
		return
	var/mob/living/user = invokers[1] //the first invoker is always the user
	var/list/potential_runes = list()
	var/list/teleportnames = list()
	for(var/obj/effect/decal/cleanable/roguerune/arcyne/teleport/teleport_rune as anything in GLOB.teleport_runes)
		if(teleport_rune != src)
			potential_runes[avoid_assoc_duplicate_keys(teleport_rune.listkey, teleportnames)] = teleport_rune

	if(!length(potential_runes))
		to_chat(user, span_warning("There are no valid runes to teleport to!"))
		log_game("Teleport rune activated by [user] at [COORD(src)] failed - no other teleport runes.")
		fail_invoke()
		return

	var/datum/runeritual/cast_ritual = pickritual
	var/ingredient_count = length(selected_atoms)
	var/input_rune_key = input(user, "Rune to teleport to", "Teleportation Target") as null|anything in potential_runes //we know what key they picked
	if(isnull(input_rune_key) || QDELETED(src) || QDELETED(user))
		return
	var/obj/effect/decal/cleanable/roguerune/arcyne/teleport/actual_selected_rune = potential_runes[input_rune_key] //what rune does that key correspond to?
	if(!Adjacent(user) || QDELETED(actual_selected_rune) || QDELETED(cast_ritual))
		fail_invoke()
		return

	var/turf/target = get_turf(actual_selected_rune)
	if(!target || target.is_blocked_turf(TRUE))
		to_chat(user, span_warning("The target rune is blocked. Attempting to teleport to it would be massively unwise."))
		log_game("Teleport rune activated by [user] at [COORD(src)] failed - destination blocked.")
		fail_invoke()
		return
	var/movedsomething = FALSE
	var/moveuserlater = FALSE
	var/movesuccess = FALSE
	// Another cast can consume these items while the destination prompt is open.
	if(length(selected_atoms) != ingredient_count)
		fail_invoke()
		return
	for(var/atom/ingredient as anything in selected_atoms)
		if(QDELETED(ingredient) || !isturf(ingredient.loc) || !(ingredient in range(runesize, src)))
			fail_invoke()
			return
	cast_ritual.cleanup_atoms(selected_atoms)
	for(var/atom/movable/A in range(runesize, src))
		if(istype(A, /obj/effect/dummy/phased_mob))
			continue
		if(ismob(A))
			if(!isliving(A)) //Let's not teleport ghosts and AI eyes.
				continue
		if(A == user)
			moveuserlater = TRUE
			movedsomething = TRUE
			continue
		if(!A.anchored)
			movedsomething = TRUE
			if(do_teleport(A, target, channel = TELEPORT_CHANNEL_CULT))
				movesuccess = TRUE
	if(movedsomething)
		//..()
		playsound(src, 'sound/magic/cosmic_expansion.ogg', 50, TRUE)
		playsound(target, 'sound/magic/cosmic_expansion.ogg', 50, TRUE)
		if(moveuserlater)
			if(do_teleport(user, target, channel = TELEPORT_CHANNEL_CULT))
				movesuccess = TRUE
		if(movesuccess)
			visible_message(span_warning("There is a sharp crack of inrushing air, and everything above the rune disappears!"), null, "<i>You hear a sharp crack.</i>")
			to_chat(user, span_cult("You[moveuserlater ? "r vision blurs, and with a falling feeling you suddenly appear somewhere else":" send everything above the rune away"]."))
		else
			to_chat(user, span_cult("You[moveuserlater ? "r vision blurs briefly, but nothing happens":" try send everything above the rune away, but the teleportation fails"]."))
		if(movesuccess)
			target.visible_message(span_warning("There is a boom of outrushing air as something appears above the rune!"), null, "<i>You hear a boom.</i>")
		for(var/atom/invoker in invokers)
			if(!isliving(invoker))
				continue
			var/mob/living/living_invoker = invoker
			if(invocation)
				living_invoker.say(invocation, language = /datum/language/common, ignore_spam = TRUE, forced = "cult invocation")
			if(invoke_damage)
				living_invoker.apply_damage(invoke_damage, BRUTE)
				to_chat(living_invoker,  span_italics("[src] saps your strength!"))
	else
		fail_invoke()

/obj/effect/decal/cleanable/roguerune/arcyne/summoning	//32x32 rune t1(one tile)
	name = "Confinement Matrix"
	desc = "A basic summoning circle. Draw it within seven tiles of a leyline to call creatures through the veil."
	ritual_number = TRUE
	icon = 'icons/effects/leyline_matrix_lesser.dmi'
	icon_state = "summon"
	invocation = "Rhegal vex'ultraa!"
	max_integrity = 0
	resistance_flags = INDESTRUCTIBLE | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	tier = 1
	can_be_scribed = TRUE

/obj/effect/decal/cleanable/roguerune/arcyne/summoning/ex_act(severity, target)
	return

/obj/effect/decal/cleanable/roguerune/arcyne/summoning/invoke(list/invokers, datum/runeritual/ritual_path)
	if(ispath(ritual_path, /datum/runeritual/summoning/leyline_encounter) && length(invokers))
		var/datum/runeritual/summoning/leyline_encounter/encounter = new ritual_path
		if(!encounter.blacklisted && encounter.tier <= (tier == 4 ? 5 : tier))
			encounter.perform(invokers[1], src)
		qdel(encounter)
	rune_in_use = FALSE

/obj/effect/decal/cleanable/roguerune/arcyne/summoning/mid// 96x96 rune t2(3x3 tile)
	name = "Sealate Confinement Matrix"
	desc = "An adept summoning circle that can call more dangerous creatures through a leyline."
	icon = 'icons/effects/leyline_matrices.dmi'
	icon_state = "summonmid"
	runesize = 1
	tier = 2
	pixel_x = -32 //So the big ol' 96x96 sprite shows up right
	pixel_y = -32
	pixel_z = 0
	can_be_scribed = TRUE

/obj/effect/decal/cleanable/roguerune/arcyne/summoning/adv	//160x160 rune t2(5x5 tile)
	name = "Warded Sealate Confinement Matrix"
	desc = "A warded summoning circle. Its greater encounters require two arcyne chanters."
	icon = 'icons/effects/leyline_matrices.dmi'
	icon_state = "summonadv"
	runesize = 1
	tier = 3
	pixel_x = -32 //So the big ol' 160x160 sprite shows up right
	pixel_y = -32
	pixel_z = 0
	can_be_scribed = TRUE

/obj/effect/decal/cleanable/roguerune/arcyne/summoning/max	//224x224 rune t3(7x7 tile)
	name = "Noc's Eye Warded Sealate Confinement Matrix"
	desc = "A grand summoning circle marked with Noc's eye. Its strongest encounters require three arcyne chanters."
	icon = 'icons/effects/leyline_matrices.dmi'
	icon_state = "summonmax"
	runesize = 1
	tier = 4
	pixel_x = -32 //So the big ol' 96x96 sprite shows up right
	pixel_y = -32
	pixel_z = 0
	can_be_scribed = TRUE

/obj/effect/decal/cleanable/roguerune/divine	//To be used for divine rituals.
	magictype = "divine"
	can_be_scribed = FALSE

/obj/effect/decal/cleanable/roguerune/divine/attack_hand(mob/living/user)
	if(!isdivine(user))
		to_chat(user, span_warning("You aren't able to understand the words of [src]."))
		return
	. = ..()


/obj/effect/decal/cleanable/roguerune/druid		//to be used with druid magick
	magictype = "druid"
	can_be_scribed = FALSE

/obj/effect/decal/cleanable/roguerune/druid/attack_hand(mob/living/user)
	if(!isdruid(user))
		to_chat(user, span_warning("You aren't able to understand the words of [src]."))
		return
	. = ..()

/obj/effect/decal/cleanable/roguerune/blood		//to be used with blood magick
	magictype = "blood"
	can_be_scribed = FALSE

/obj/effect/decal/cleanable/roguerune/blood/attack_hand(mob/living/user)
	if(!isblood(user))
		to_chat(user, span_warning("You aren't able to understand the words of [src]."))
		return
	. = ..()
