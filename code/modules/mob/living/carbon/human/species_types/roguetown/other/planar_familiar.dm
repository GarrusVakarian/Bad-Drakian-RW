/// Ochre's forms use BD's familiar bodies and earn abilities on the existing nightfall event.
/mob/living/carbon/human/species/familiar/planar
	familiar_icon_file = 'icons/roguetown/mob/ochre_familiars.dmi'
	var/list/planar_speech
	var/turf/shell_origin
	var/planar_tier = 0
	var/list/planar_start_spells = list()
	var/list/first_night_spells
	var/list/second_night_spells
	var/obj/planar_shell
	var/shell_added_godmode = FALSE

/mob/living/carbon/human/species/familiar/planar/say_mod(input, message_mode)
	. = ..()
	if(length(planar_speech) && !message_mode && !slurring)
		return apply_sore_jaw_speech_modifier(pick(planar_speech))

/mob/living/carbon/human/species/familiar/planar/Initialize(mapload)
	. = ..()
	if(length(first_night_spells))
		RegisterSignal(SSdcs, COMSIG_GLOB_NIGHTFALL, PROC_REF(on_planar_nightfall))

/mob/living/carbon/human/species/familiar/planar/proc/on_planar_nightfall(datum/source)
	SIGNAL_HANDLER
	if(stat == DEAD || !mind || mind.current != src || planar_tier >= 2)
		return
	planar_tier++
	if(planar_tier == 2 && istype(src, /mob/living/carbon/human/species/familiar/planar/sprite))
		var/mob/living/carbon/human/species/familiar/planar/sprite/fae = src
		fae.alchemical_reserve = new(90)
		fae.alchemical_reserve.my_atom = fae
	var/list/spells = planar_tier == 1 ? first_night_spells : second_night_spells
	for(var/spell_type in spells)
		grant_planar_spell(new spell_type)
	if(planar_tier == 2)
		UnregisterSignal(SSdcs, COMSIG_GLOB_NIGHTFALL)
	to_chat(src, span_notice("As another night falls, my powers grow."))

/mob/living/carbon/human/species/familiar/planar/grant_awakening_abilities()
	for(var/spell_path in (inherent_spell | planar_start_spells))
		grant_planar_spell(new spell_path)

/mob/living/carbon/human/species/familiar/planar/proc/grant_planar_spell(obj/effect/proc_holder/spell/power)
	power.required_familiar_body = WEAKREF(src)
	mind.AddSpell(power)

/mob/living/carbon/human/species/familiar/planar/death(gibbed, nocutscene = FALSE)
	if(mob_timers[MT_INVISIBILITY] && mob_timers[MT_INVISIBILITY] >= world.time)
		set_invisibility_expiry(world.time - 1)
		animate(src, alpha = initial(alpha), time = 0)
	return ..()

/mob/living/carbon/human/species/familiar/planar/local_chat_origin()
	if(planar_shell && loc == planar_shell)
		return get_turf(planar_shell) || src
	return ..()

/mob/living/carbon/human/species/familiar/planar/proc/enter_planar_shell(obj/shell)
	if(stoneform || !isturf(loc) || QDELETED(shell) || planar_shell || pulledby || buckled)
		return FALSE
	shell_origin = loc
	planar_shell = shell
	shell_added_godmode = !(status_flags & GODMODE)
	status_flags |= GODMODE
	RegisterSignal(shell, list(COMSIG_QDELETING, COMSIG_ITEM_BROKEN), PROC_REF(on_planar_shell_lost))
	RegisterSignal(src, COMSIG_LIVING_RESIST, PROC_REF(on_planar_shell_resist))
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_planar_shell_moved))
	RegisterSignal(src, list(COMSIG_MIND_TRANSFER, COMSIG_MOB_LOGOUT, COMSIG_MOB_DEATH), PROC_REF(on_planar_shell_interrupted))
	forceMove(shell)
	if(loc != shell)
		leave_planar_shell()
		return FALSE
	RegisterSignal(shell, COMSIG_MOVABLE_MOVED, PROC_REF(refresh_planar_shell_chat))
	refresh_planar_shell_chat(shell)
	reset_perspective(shell)
	update_cone_show()
	return TRUE

/// A held item uses a separate sprite. Keep the shell as the listener and draw over its holder.
/mob/living/carbon/human/species/familiar/planar/proc/refresh_planar_shell_chat(obj/shell)
	SIGNAL_HANDLER
	set_chat_container(shell, isliving(shell.loc) ? shell.loc : shell)

/mob/living/carbon/human/species/familiar/planar/proc/on_planar_shell_lost(datum/source)
	SIGNAL_HANDLER
	leave_planar_shell()

/mob/living/carbon/human/species/familiar/planar/proc/on_planar_shell_resist(datum/source)
	SIGNAL_HANDLER
	leave_planar_shell()

/mob/living/carbon/human/species/familiar/planar/proc/on_planar_shell_moved(datum/source)
	SIGNAL_HANDLER
	if(planar_shell && loc != planar_shell)
		leave_planar_shell()

/mob/living/carbon/human/species/familiar/planar/proc/on_planar_shell_interrupted(datum/source)
	SIGNAL_HANDLER
	leave_planar_shell()

/mob/living/carbon/human/species/familiar/planar/proc/leave_planar_shell()
	var/obj/shell = planar_shell
	if(!shell)
		return
	planar_shell = null
	// Forced movement may already have registered a new container.
	if(GLOB.container_chat_anchors[src] == shell)
		GLOB.container_chat_anchors -= src
	if(overhead_indicator_anchor == shell || (isliving(overhead_indicator_anchor) && (!shell.loc || overhead_indicator_anchor == shell.loc)))
		set_overhead_indicator_anchor(null)
	UnregisterSignal(shell, list(COMSIG_QDELETING, COMSIG_ITEM_BROKEN, COMSIG_MOVABLE_MOVED))
	UnregisterSignal(src, list(COMSIG_LIVING_RESIST, COMSIG_MOVABLE_MOVED, COMSIG_MIND_TRANSFER, COMSIG_MOB_LOGOUT, COMSIG_MOB_DEATH))
	if(shell_added_godmode)
		status_flags &= ~GODMODE
	shell_added_godmode = FALSE
	if(loc == shell)
		if(QDELETED(src))
			// Deleting the shell also deletes its contents. Avoid deleting us twice.
			moveToNullspace()
		else
			var/turf/exit_turf = get_turf(shell) || shell_origin
			forceMove(exit_turf)
	shell_origin = null
	reset_perspective()
	update_cone_show()
	if(!QDELETED(shell))
		qdel(shell)

/mob/living/carbon/human/species/familiar/planar/Destroy()
	UnregisterSignal(SSdcs, COMSIG_GLOB_NIGHTFALL)
	leave_planar_shell()
	return ..()

/mob/living/carbon/human/species/familiar/planar/sprite
	race = /datum/species/familiar/sprite
	name = "Sprite"
	desc = "A playful embodiment of nature with a knack for alchemy."
	familiar_icon_state = "sprite"
	summoning_emote = "A flower sprouts and blossoms into a small faerie!"
	flight_capable = TRUE
	pass_flags = PASSMOB | PASSTABLE
	STASPD = 12
	planar_start_spells = list(/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar)
	first_night_spells = list(/obj/effect/proc_holder/spell/self/fey_shroud, /obj/effect/proc_holder/spell/self/natures_bounty)
	second_night_spells = list(/obj/effect/proc_holder/spell/self/alchemical_stomach, /obj/effect/proc_holder/spell/invoked/alchemical_bite)
	var/datum/reagents/alchemical_reserve
	var/list/brew_ingredients

/mob/living/carbon/human/species/familiar/planar/sprite/grant_awakening_abilities()
	. = ..()
	adjust_skillrank_up_to(/datum/skill/craft/alchemy, SKILL_LEVEL_APPRENTICE)

/mob/living/carbon/human/species/familiar/planar/sprite/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, type)

/mob/living/carbon/human/species/familiar/planar/sprite/Destroy()
	QDEL_NULL(alchemical_reserve)
	for(var/obj/item/alch/ingredient in brew_ingredients)
		if(ingredient.loc == src)
			ingredient.forceMove(drop_location())
	brew_ingredients = null
	return ..()

/mob/living/carbon/human/species/familiar/planar/sprite/attackby(obj/item/item, mob/living/user, params)
	if(alchemical_reserve && istype(item, /obj/item/alch) && !user.cmode && user.is_holding(item))
		if(length(brew_ingredients) >= 4 || (locate(item.type) in brew_ingredients))
			to_chat(user, span_notice("[src] can't take that ingredient."))
			return TRUE
		if(user.transferItemToLoc(item, src))
			LAZYADD(brew_ingredients, item)
			to_chat(user, span_notice((user == src ? "I swallow [item]." : "I feed [item] to [src].")))
		return TRUE
	return ..()

/mob/living/carbon/human/species/familiar/planar/sprite/attack_hand(mob/living/user)
	if(length(brew_ingredients) && !user.cmode && user.used_intent?.type == INTENT_HELP && !offered_item_ref)
		var/obj/item/alch/ingredient = brew_ingredients[length(brew_ingredients)]
		brew_ingredients -= ingredient
		if(!QDELETED(ingredient) && ingredient.loc == src)
			ingredient.forceMove(drop_location())
			user.put_in_hands(ingredient)
			to_chat(user, span_notice((user == src ? "I bring [ingredient] back up." : "I take [ingredient] back from [src].")))
		return TRUE
	return ..()

/mob/living/carbon/human/species/familiar/planar/sprite/proc/brew_alchemical_reserve()
	var/list/outcomes = list()
	for(var/obj/item/alch/ingredient in brew_ingredients)
		if(ingredient.loc != src)
			continue
		if(ingredient.major_pot)
			outcomes[ingredient.major_pot] += 3
		if(ingredient.med_pot)
			outcomes[ingredient.med_pot] += 2
		if(ingredient.minor_pot)
			outcomes[ingredient.minor_pot]++
	sortTim(outcomes, cmp = /proc/cmp_numeric_dsc, associative = TRUE)
	if(!length(outcomes) || outcomes[outcomes[1]] < 5)
		to_chat(src, span_notice("Those ingredients won't make a potion."))
		return FALSE
	var/recipe_type = outcomes[1]
	var/datum/alch_cauldron_recipe/recipe = locate(recipe_type) in GLOB.alch_cauldron_recipes
	var/mob/living/brewer = QDELETED(familiar_summoner) ? src : familiar_summoner
	if(!recipe || !length(recipe.output_reagents) || recipe.skill_required > max(SKILL_LEVEL_APPRENTICE, brewer.get_skill_level(/datum/skill/craft/alchemy)))
		to_chat(src, span_notice("I can't brew that recipe."))
		return FALSE
	var/amount = 0
	for(var/reagent in recipe.output_reagents)
		amount += recipe.output_reagents[reagent]
	var/batch_yield = min(amount, alchemical_reserve.maximum_volume)
	if(alchemical_reserve.total_volume + batch_yield > alchemical_reserve.maximum_volume)
		to_chat(src, span_notice("I need to empty my stomach first."))
		return FALSE
	for(var/obj/item/alch/ingredient in brew_ingredients)
		if(ingredient.loc == src)
			qdel(ingredient)
	brew_ingredients = null
	var/yield_scale = batch_yield / amount
	for(var/reagent in recipe.output_reagents)
		alchemical_reserve.add_reagent(reagent, recipe.output_reagents[reagent] * yield_scale)
	brewer.mind?.add_sleep_experience(/datum/skill/craft/alchemy, brewer.STAINT * 2)
	to_chat(src, span_notice("The ingredients brew into a potion."))
	return TRUE

/mob/living/carbon/human/species/familiar/planar/elemental
	race = /datum/species/familiar/warden
	name = "Warden"
	desc = "A sturdy elemental that shapes itself like clay."
	familiar_icon_state = "warden"
	summoning_emote = "Raw earth erupts and gathers into a hulking figure!"
	STACON = 8
	planar_start_spells = list(/obj/effect/proc_holder/spell/self/familiar_create_stone)
	first_night_spells = list(/obj/effect/proc_holder/spell/self/planar_shape, /obj/effect/proc_holder/spell/self/planar_shape/wall)
	second_night_spells = list(/obj/effect/proc_holder/spell/self/planar_shape/greater)

/mob/living/carbon/human/species/familiar/planar/elemental/grant_awakening_abilities()
	. = ..()
	for(var/skill in list(/datum/skill/craft/armorsmithing, /datum/skill/craft/weaponsmithing, /datum/skill/craft/blacksmithing, /datum/skill/craft/sewing))
		adjust_skillrank_up_to(skill, SKILL_LEVEL_APPRENTICE)
	adjust_skillrank_up_to(/datum/skill/craft/carpentry, SKILL_LEVEL_EXPERT)
	adjust_skillrank_up_to(/datum/skill/craft/masonry, SKILL_LEVEL_EXPERT)

/mob/living/carbon/human/species/familiar/planar/elemental/brass_thrum
	race = /datum/species/familiar/brass_thrum
	name = "Brass Thrum"
	desc = "A brass automaton whose gears hum with each step."
	familiar_icon_file = 'icons/mob/drone.dmi'
	familiar_icon_state = "drone_clock"
	planar_speech = list("chitters", "whirs")
	summoning_emote = "A brass automaton unfolds with a metallic clatter!"

/mob/living/carbon/human/species/familiar/planar/elemental/gemspire_beetle
	race = /datum/species/familiar/gemspire_beetle
	name = "Gemspire Beetle"
	desc = "A clockwork beetle crowned in glowing crystalline spires."
	familiar_icon_file = 'icons/mob/drone.dmi'
	familiar_icon_state = "drone_gem"
	planar_speech = list("clicks", "whirs")
	summoning_emote = "Crystal spires glow as a clockwork beetle stirs!"

/mob/living/carbon/human/species/familiar/planar/infernal
	race = /datum/species/familiar/hellhound
	sniff_emote_sound = 'sound/vo/mobs/wwolf/sniff.ogg'
	name = "Hellhound"
	desc = "A lesser hound of the Hells that radiates campfire warmth."
	familiar_icon_state = "hellhound"
	summoning_emote = "Flame erupts and takes the shape of a hound!"
	planar_start_spells = list(/obj/effect/proc_holder/spell/invoked/incendiary_bite, /obj/effect/proc_holder/spell/self/planar_shape/infernal, /obj/effect/proc_holder/spell/self/infernal_warmth)
	first_night_spells = list(/obj/effect/proc_holder/spell/self/infernal_flame)
	second_night_spells = list(/obj/effect/proc_holder/spell/self/infernal_flame/surge)

/mob/living/carbon/human/species/familiar/planar/infernal/Initialize(mapload)
	. = ..()
	weather_immunities |= "lava"
	ADD_TRAIT(src, TRAIT_NOFIRE, type)
	ADD_TRAIT(src, TRAIT_SILVER_WEAK, type)
	set_light_range(LIGHT_RANGE_FIRE)
	set_light_color(LIGHT_COLOR_FIRE)
	if(light_system == STATIC_LIGHT)
		update_light()

/mob/living/carbon/human/species/familiar/planar/infernal/attackby(obj/item/item, mob/living/user, params)
	var/obj/item/reagent_containers/food/snacks/food = item
	if(!istype(food) || istype(food, /obj/item/reagent_containers/food/snacks/egg) || user.a_intent != INTENT_HELP || stat == DEAD || !isturf(loc) || !food.cooktime)
		return ..()
	var/obj/item/skewer = user.get_inactive_held_item()
	if(!skewer)
		return ..()
	var/has_point = FALSE
	for(var/datum/intent/intent_path as anything in skewer.possible_item_intents)
		if(initial(intent_path.blade_class) == BCLASS_STAB)
			has_point = TRUE
			break
	if(!has_point)
		return ..()
	user.visible_message(span_notice("[user] holds [food] over [src]'s flames."))
	var/cooking_speed = get_cooktime_divisor(user.get_skill_level(/datum/skill/craft/cooking))
	if(!do_after(user, 12 SECONDS / cooking_speed, target = src) || QDELETED(food) || QDELETED(src) || stat == DEAD || !isturf(loc) || !Adjacent(user) || user.get_active_held_item() != food || user.get_inactive_held_item() != skewer)
		return TRUE
	var/obj/item/cooked = food.cooking(food.cooktime, food.cooktime, src)
	if(cooked)
		qdel(food)
		cooked.forceMove(get_turf(user))
		user.put_in_hands(cooked)
	return TRUE

/mob/living/carbon/human/species/familiar/planar/infernal/armour
	race = /datum/species/familiar/infernal_armour
	sniff_emote_sound = 'sound/vo/sniff.ogg'
	name = "Infernal Armour"
	desc = "A hollow suit of armour held together by infernal fire."
	familiar_icon_state = "infernal_armour"
	planar_speech = list("crackles")
	summoning_emote = "An empty suit of armour flashes with unlyfe!"

/mob/living/carbon/human/species/familiar/planar/infernal/blade
	race = /datum/species/familiar/infernal_blade
	sniff_emote_sound = 'sound/vo/sniff.ogg'
	name = "Infernal Blade"
	desc = "An accursed blade that sings in the wind."
	familiar_icon_state = "infernal_blade"
	planar_speech = list("sings")
	summoning_emote = "A blade rises from the Hells, singing against the wind!"

/mob/living/carbon/human/species/familiar/planar/drakeling
	race = /datum/species/familiar/void_drakeling
	sniff_emote_sound = 'sound/vo/mobs/wwolf/sniff.ogg'
	name = "Void Drakeling"
	desc = "A small draconic being with a voracious gleam in its eyes."
	familiar_icon_state = "drakeling"
	summoning_emote = "The drakeling opens its eyes, gleaming with hunger!"
	planar_start_spells = list(/obj/effect/proc_holder/spell/invoked/consume_familiar)
	var/list/consumed_essences = list()

/mob/living/carbon/human/species/familiar/planar/drakeling/proc/can_consume(mob/living/simple_animal/pet/familiar/prey)
	return istype(prey) && !QDELETED(prey) && prey.stat != DEAD && !prey.mind && !prey.key && !prey.client && \
		(prey.familiar_plane in list("fae", "elemental", "infernal")) && !(prey.familiar_plane in consumed_essences) && \
		isturf(prey.loc) && isturf(loc) && Adjacent(prey)

/mob/living/carbon/human/species/familiar/planar/drakeling/proc/finish_consume(mob/living/simple_animal/pet/familiar/prey)
	if(!mind || !can_consume(prey))
		return FALSE
	var/plane = prey.familiar_plane
	visible_message(span_notice("[src] absorbs [prey]'s planar essence!"))
	qdel(prey) // The simple familiar's Destroy() releases the summoner's bond effects.
	absorb_essence(plane)
	return TRUE

/mob/living/carbon/human/species/familiar/planar/drakeling/proc/absorb_essence(plane)
	if(!mind || (plane in consumed_essences))
		return FALSE
	consumed_essences += plane
	switch(plane)
		if("fae")
			enable_familiar_flight()
			pass_flags |= PASSTABLE
			grant_planar_spell(new /obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void)
			grant_planar_spell(new /obj/effect/proc_holder/spell/self/fey_shroud)
		if("infernal")
			weather_immunities |= "lava"
			ADD_TRAIT(src, TRAIT_NOFIRE, type)
			grant_planar_spell(new /obj/effect/proc_holder/spell/invoked/projectile/aberrant_beam)
		if("elemental")
			change_stat(STATKEY_CON, 2, "planar_elemental_essence")
			grant_planar_spell(new /obj/effect/proc_holder/spell/self/familiar_create_stone)
			grant_planar_spell(new /obj/effect/proc_holder/spell/self/planar_shape/void)
