#define CRAFTING_CATALOG_BATCH_SIZE 32

/datum/component/personal_crafting/Initialize()
	if(!ismob(parent))
		return COMPONENT_INCOMPATIBLE
	var/mob/living/L = parent
	L.craftingthing = src
//	RegisterSignal(parent, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(create_mob_button))
/*
/datum/component/personal_crafting/proc/create_mob_button(mob/user, client/CL)
	var/datum/hud/H = user.hud_used
	var/atom/movable/screen/craft/C = new()
	C.icon = H.ui_style
	H.static_inventory += C
	CL.screen += C
	RegisterSignal(C, COMSIG_CLICK, PROC_REF(roguecraft))
*/

/datum/component/personal_crafting/proc/calculate_pottery_quality_score(skill_level)
	// Quality tiers: 0=Crude, 1=Rough, 2=Competent(regular), 3=Fine, 4=Flawless, 5=Masterwork
	// Gating: regular only from Apprentice, fine from Journeyman, masterwork from Master
	var/roll = rand(1, 100)
	switch(skill_level)
		if(SKILL_LEVEL_NONE)
			return 0
		if(SKILL_LEVEL_NOVICE)
			return roll <= 25 ? 1 : 0
		if(SKILL_LEVEL_APPRENTICE)
			if(roll <= 20) return 2
			if(roll <= 65) return 1
			return 0
		if(SKILL_LEVEL_JOURNEYMAN)
			if(roll <= 15) return 3
			if(roll <= 55) return 2
			if(roll <= 80) return 1
			return 0
		if(SKILL_LEVEL_EXPERT)
			if(roll <= 15) return 4
			if(roll <= 50) return 3
			if(roll <= 80) return 2
			if(roll <= 95) return 1
			return 0
		if(SKILL_LEVEL_MASTER)
			if(roll <= 20) return 5
			if(roll <= 50) return 4
			if(roll <= 80) return 3
			if(roll <= 95) return 2
			return 1
	// SKILL_LEVEL_LEGENDARY (and any above)
	if(roll <= 40) return 5
	if(roll <= 70) return 4
	if(roll <= 90) return 3
	return 2

/datum/component/personal_crafting/proc/apply_pottery_quality_to_item(obj/item/result, skill_level)
	if(!result || !("pottery_quality" in result.vars))
		return
	var/quality_tier = calculate_pottery_quality_score(skill_level)
	var/quality_prefix = ""
	var/quality_multiplier = 1.0
	switch(quality_tier)
		if(0)
			quality_prefix = "crude "
			quality_multiplier = 0.4
		if(1)
			quality_prefix = "rough "
			quality_multiplier = 0.6
		if(2)
			quality_prefix = ""
			quality_multiplier = 0.8
		if(3)
			quality_prefix = "fine "
			quality_multiplier = 1.04
		if(4)
			quality_prefix = "flawless "
			quality_multiplier = 1.28
		if(5)
			quality_prefix = "masterwork "
			quality_multiplier = 1.6
	// Apply quality prefix to name for tiers 3 and above
	if(quality_prefix && quality_tier >= 3)
		result.name = quality_prefix + initial(result.name)
	// Apply price multiplier
	if(result.sellprice)
		result.sellprice = round(result.sellprice * quality_multiplier)
	// Add masterwork sparkle effect for tier 4+
	if(quality_tier >= 4)
		result.polished = 4
		if(!result.GetComponent(/datum/component/metal_glint))
			result.AddComponent(/datum/component/metal_glint)
	// Store quality information on the result
	result.pottery_quality = quality_tier
	result.creator_skill = skill_level

#define MAX_CRAFTING_PINS 200
GLOBAL_VAR_INIT(crafting_tech_revision, 0)

/datum/component/personal_crafting
	var/busy
	var/viewing_category = 1 //typical powergamer starting on the Weapons tab
	var/viewing_subcategory = 1
	var/list/categories = list(
				CAT_NONE = CAT_NONE,
			)

	var/cur_category = CAT_NONE
	var/cur_subcategory = CAT_NONE
	var/datum/action/innate/crafting/button
	var/display_craftable_only = TRUE
	var/display_compact = TRUE
	var/showonlycraftable = TRUE
	var/craftability_next_update = 0
	var/list/cached_craftability = list()
	var/list/cached_material_counts
	var/list/cached_menu_recipes
	var/list/cached_catalog
	var/catalog_version
	var/detail_version = 0
	var/catalog_display_revision
	COOLDOWN_DECLARE(catalog_delivery_cooldown)
	var/datum/mind/catalog_mind
	var/catalog_knowledge_revision
	var/catalog_tech_revision
	/// Assigned at spawn so later appearance or preference refreshes cannot change pin storage.
	var/pin_profile_owner
	var/pin_profile_slot



/*	This is what procs do:
	get_environment - gets a list of things accessable for crafting by user
	get_surroundings - takes a list of things and makes a list of key-types to values-amounts of said type in the list
	check_contents - takes a recipe and a key-type list and checks if said recipe can be done with available stuff
	check_tools - takes recipe, a key-type list, and a user and checks if there are enough tools to do the stuff, checks bugs one level deep
	construct_item - takes a recipe and a user, call all the checking procs, calls do_after,
	checks all the things again, calls del_reqs, creates result,
	calls CheckParts of said result with argument being list returned by del_reqs
	del_reqs - takes recipe and a user, loops over the recipes reqs var and tries to find everything in the list make by get_environment and delete it/add to parts list, then returns the said list
*/




/datum/component/personal_crafting/proc/check_contents(datum/crafting_recipe/R, list/contents, mob/feedback_user)
	var/list/corked_reagents = contents["corked_reagents"]
	contents = contents["other"]
	var/list/missing
	main_loop:
		for(var/atom/requirement as anything in R.reqs)
			var/needed_amount = R.reqs[requirement]
			for(var/available_type in contents)
				if(!ispath(available_type, requirement))
					continue
				if(!R.subtype_reqs && available_type != requirement)
					continue
				if(available_type in R.blacklist)
					continue
				needed_amount -= contents[available_type]
				if(needed_amount <= 0)
					continue main_loop
			if(!feedback_user)
				return FALSE
			var/units = ispath(requirement, /datum/reagent) ? "u" : ""
			var/cork_hint = corked_reagent_hint(requirement, corked_reagents, R.subtype_reqs, R.blacklist)
			LAZYADD(missing, "[needed_amount][units] [initial(requirement.name)][cork_hint]")
	for(var/datum/reagent/catalyst as anything in R.chem_catalysts)
		var/needed_amount = R.chem_catalysts[catalyst] - (contents[catalyst] || 0)
		if(needed_amount <= 0)
			continue
		if(!feedback_user)
			return FALSE
		var/cork_hint = corked_reagent_hint(catalyst, corked_reagents, FALSE)
		LAZYADD(missing, "[needed_amount]u [initial(catalyst.name)][cork_hint]")
	if(length(missing))
		to_chat(feedback_user, span_warning("I need [english_list(missing)] to craft [R.name]."))
		return FALSE
	return TRUE

/datum/component/personal_crafting/proc/corked_reagent_hint(requirement, list/corked_reagents, allow_subtypes, list/blacklist)
	for(var/reagent_type in corked_reagents)
		if(reagent_type in blacklist)
			continue
		if(reagent_type == requirement || (allow_subtypes && ispath(reagent_type, requirement)))
			return " (uncork a bottle containing it)"
	return ""

/datum/component/personal_crafting/proc/get_environment(mob/user)
	. = list()
	for(var/obj/item/I in user.held_items)
		. += I
	if(!isturf(user.loc))
		return
	var/list/L = block(get_step(user, SOUTHWEST), get_step(user, NORTHEAST))
	for(var/A in L)
		var/turf/T = A
		if(T.Adjacent(user))
			for(var/B in T)
				var/atom/movable/AM = B
				if(AM.flags_1 & HOLOGRAM_1)
					continue
				. += AM
				var/list/crafting_items = AM.get_crafting_contents()
				if(islist(crafting_items))
					for(var/obj/item/crafting_item in crafting_items)
						if(!QDELETED(crafting_item) && !(crafting_item.flags_1 & HOLOGRAM_1))
							. |= crafting_item
	for(var/slot in list(SLOT_R_STORE, SLOT_L_STORE))
		. += user.get_item_by_slot(slot)

/obj/item/proc/can_craft_with()
	if(craft_blocked)
		return FALSE
	if(istype(src, /obj/item/storage/roguebag) && src.contents.len > 0) //for bait bags
		return FALSE
	return TRUE

/datum/component/personal_crafting/proc/get_surroundings(mob/user, include_corked = FALSE)
	. = list()
	.["tool_behaviour"] = list()
	.["other"] = list()
	for(var/obj/item/I in get_environment(user))
		if(!I.can_craft_with())
			continue
		if(I.flags_1 & HOLOGRAM_1)
			continue
		else if(istype(I, /obj/item/natural/bundle))
			var/obj/item/natural/bundle/B = I
			.["other"][B.stacktype] += B.amount
		else if(istype(I, /obj/item/construction/bundle))
			var/obj/item/construction/bundle/B = I
			.["other"][B.stacktype] += B.amount
		else if(I.tool_behaviour)
			.["tool_behaviour"] += I.tool_behaviour
			.["other"][I.type] += 1
		else
			if(istype(I, /obj/item/reagent_containers))
				var/obj/item/reagent_containers/RC = I
				if(RC.is_drainable())
					for(var/datum/reagent/A in RC.reagents.reagent_list)
						.["other"][A.type] += A.volume
				else if(include_corked && istype(RC, /obj/item/reagent_containers/glass/bottle))
					var/list/corked_reagents = .["corked_reagents"]
					for(var/datum/reagent/reagent in RC.reagents?.reagent_list)
						LAZYOR(corked_reagents, reagent.type)
					.["corked_reagents"] = corked_reagents
				if(istype(RC, /obj/item/reagent_containers/glass)) // Only count glass bottles themselves as a valid crafting item if it's empty
					if(RC.reagents.total_volume == 0)
						.["other"][I.type] += 1
				else
					.["other"][I.type] += 1
			else
				.["other"][I.type] += 1

/datum/component/personal_crafting/proc/check_tools(mob/user, datum/crafting_recipe/R, list/contents)
	if(!R.tools.len)
		return TRUE
	var/list/possible_tools = list()
	var/list/present_qualities = list()
	present_qualities |= contents["tool_behaviour"]
	for(var/obj/item/I in user.contents)
		if(istype(I, /obj/item/storage))
			for(var/obj/item/SI in I.contents)
				possible_tools += SI.type
				if(SI.tool_behaviour)
					present_qualities.Add(SI.tool_behaviour)

		possible_tools += I.type

		if(I.tool_behaviour)
			present_qualities.Add(I.tool_behaviour)

	possible_tools |= contents["other"]

	main_loop:
		for(var/A in R.tools)
			if(A in present_qualities)
				continue
			else
				for(var/I in possible_tools)
					if(ispath(I, A))
						continue main_loop
			return FALSE
	return TRUE

/atom/proc/OnCrafted(dirin, mob/user)
	if(user)
		SEND_SIGNAL(user, COMSIG_ITEM_CRAFTED, user, type)
		record_featured_stat(FEATURED_STATS_CRAFTERS, user)
	dir = dirin
	record_featured_object_stat(FEATURED_STATS_CRAFTED_ITEMS, name)
	return

/obj/item/OnCrafted(dirin)
	. = ..()

/turf/open/OnCrafted(dirin)
	. = ..()
	START_PROCESSING(SSweather,src)
	var/turf/belo = get_step_multiz(src, DOWN)
	for(var/x in 1 to 5)
		if(belo)
			START_PROCESSING(SSweather,belo)
			belo = get_step_multiz(belo, DOWN)
		else
			break

/datum/crafting_recipe/proc/TurfCheck(mob/user, turf/T)
	return TRUE

/atom/proc/SelectDiagDirection()
	var/list/options = list("NORTHWEST", "SOUTHWEST", "SOUTHEAST", "NORTHEAST")
	var/select = input(usr, "Please select a direction.", "", null) in options
	if(!select)
		return FALSE
	switch(select)
		if("NORTHWEST")
			return NORTHWEST
		if("SOUTHWEST")
			return SOUTHWEST
		if("SOUTHEAST")
			return SOUTHEAST
		if("NORTHEAST")
			return NORTHEAST
	return FALSE

/datum/component/personal_crafting/proc/construct_item_repeatable(mob/user, datum/crafting_recipe/R, amount = 1, auto)
	while(amount > 0 || auto)
		amount--
		var/result = construct_item(user, R)
		if(!result)
			break

/datum/component/personal_crafting/proc/construct_item(mob/user, datum/crafting_recipe/R)
	if (HAS_TRAIT(user, TRAIT_CURSE_MALUM))
		to_chat(user, span_warning("Your cursed hands tremble and fail to craft... Malum forbids it."))
		return
	if(user.doing)
		return
	var/list/contents = get_surroundings(user, include_corked = TRUE)
//	var/send_feedback = 1
	var/turf/T = get_step(user, user.dir)
	var/obj/N
	var/result_name
	if(islist(R.result))
		N = R.result[1]
	else
		N = R.result
	result_name = N.name
	if(isopenturf(T) && R.wallcraft)
		to_chat(user, span_warning("Need to craft this on a wall."))
		return
	if(!isopenturf(T) || R.ontile)
		T = get_turf(user.loc)
	if(!R.TurfCheck(user, T))
		to_chat(user, span_warning("I can't craft here."))
		return
	if(isturf(R.result))
		for(var/obj/structure/fluff/traveltile/TT in range(7, user))
			if(TT.craftblock)
				to_chat(user, span_warning("I can't craft here."))
				return
	if(ispath(R.result, /obj/structure) || ispath(R.result, /obj/machinery))
		for(var/obj/structure/fluff/traveltile/TT in range(7, user))
			if(TT.craftblock)
				to_chat(user, span_warning("I can't craft here."))
				return
		for(var/obj/structure/S in T)
			if(R.buildsame && istype(S, R.result))
				if(user.dir == S.dir)
					to_chat(user, span_warning("Something is in the way."))
					return
				continue
			if(R.structurecraft && istype(S, R.structurecraft))
				continue
			if(S.density && !R.ignoredensity)
				to_chat(user, span_warning("Something is in the way."))
				return
		for(var/obj/machinery/M in T)
			if(R.structurecraft && istype(M, R.structurecraft))
				continue
			if(M.density)
				to_chat(user, span_warning("Something is in the way."))
				return
	if(R.req_table)
		if(!(has_table_surface(T)))
			to_chat(user, span_warning("I need to make this on a table."))
			return
	if(R.structurecraft)
		if(!(locate(R.structurecraft) in T))
			var/str
			if(ispath(R.structurecraft, /obj/))
				var/obj/O = R.structurecraft
				str = initial(O.name)
			to_chat(user, span_warning("I'm missing a structure I need: \the <b>[str]</b>"))
			return
	if(check_contents(R, contents, user))
		if(check_tools(user, R, contents))
			if(R.craftsound)
				playsound(T, R.craftsound, 100, TRUE)
			var/time2use = 10
			for(var/i = 1 to 100)
				if(do_after(user, time2use, target = user))
					contents = get_surroundings(user, include_corked = TRUE)
					if(!check_contents(R, contents, user))
						return FALSE
					if(!check_tools(user, R, contents))
						return FALSE
					var/prob2craft = 25
					if(R.craftdiff)
						prob2craft -= (25*R.craftdiff)
					if(R.skillcraft)
						if(user.mind)
							prob2craft += (user.get_skill_level(R.skillcraft) * 25)
					else
						prob2craft = 100
					if(isliving(user))
						var/mob/living/L = user
						if(L.STAINT > 10)
							prob2craft += ((10-L.STAINT)*-1)*2
							if(HAS_TRAIT(L, TRAIT_METICULOUS))
								prob2craft += (L.STAINT - 10) * 2
					if(R.skillcraft && R.craftdiff - user.get_skill_level(R.skillcraft) >= 2)
						prob2craft = 0
					prob2craft = CLAMP(prob2craft, 0, 99)
					if(!prob(prob2craft))
						if(user.client?.prefs.showrolls)
							to_chat(user, span_danger("I've failed to craft \the [result_name]... [prob2craft]%"))
							continue
						to_chat(user, span_danger("I've failed to craft \the [result_name]."))
						continue
					var/list/quality_capture = R.skip_quality ? list() : null
					var/list/parts = del_reqs(R, user, quality_capture)
					var/inherited_quality = quality_capture?["min_quality"]
					if(islist(R.result))
						var/list/L = R.result
						for(var/IT in L)
							var/atom/movable/I = new IT(T)
							// Apply pottery quality if this is a pottery item
							if(R.skillcraft == /datum/skill/craft/ceramics && ismob(user))
								apply_pottery_quality_to_item(I, user.get_skill_level(R.skillcraft))
							I.CheckParts(parts, R)
							I.OnCrafted(user.dir, user)
							if(isitem(I))
								var/obj/item/CI = I
								CI.was_crafted = TRUE
								if(CI.has_item_quality)
									if(R.skip_quality)
										if(!isnull(inherited_quality))
											CI.apply_quality(null, null, inherited_quality)
									else
										CI.apply_quality(user, R.skillcraft)
							I.add_fingerprint(user)
					else
						if(ispath(R.result, /turf))
							var/turf/X = T.PlaceOnTop(R.result)
							if(X)
								X.OnCrafted(user.dir, user)
								X.add_fingerprint(user)
								if(R.loud)
									X.loud_message("Construction sounds can be heard")
						else
							var/atom/movable/I = new R.result (T)
							// Apply pottery quality if this is a pottery item
							if(R.skillcraft == /datum/skill/craft/ceramics && ismob(user))
								apply_pottery_quality_to_item(I, user.get_skill_level(R.skillcraft))
							I.CheckParts(parts, R)
							if(R.diagonal)
								I.OnCrafted(I.SelectDiagDirection(), user)
							else
								I.OnCrafted(user.dir, user)
							if(isitem(I))
								var/obj/item/CI = I
								CI.was_crafted = TRUE
								if(CI.has_item_quality)
									if(R.skip_quality)
										if(!isnull(inherited_quality))
											CI.apply_quality(null, null, inherited_quality)
									else
										CI.apply_quality(user, R.skillcraft)
							I.add_fingerprint(user)
					user.visible_message(span_notice("[user] [R.verbage] \a [result_name]!"), \
										span_notice("I [R.verbage_simple] \a [result_name]!"))
					user.log_message("crafted [result_name] ([R.type])", LOG_GAME)
					if(user.mind && R.skillcraft)
						if(isliving(user))
							var/mob/living/L = user
							var/amt2raise
							if(R.craft_xp_override >= 0)
								amt2raise = R.craft_xp_override
							else
								amt2raise = L.STAINT * 2
								if(R.craftdiff > 0) //difficult recipe
									amt2raise += (R.craftdiff * 10) // also gets more
							if(amt2raise > 0)
								user.mind.add_sleep_experience(R.skillcraft, amt2raise, FALSE)
					return TRUE
				return FALSE
			return FALSE
		var/str
		var/toollen = R.tools.len
		if(toollen)
			if(toollen > 1)
				for(var/i = 1, i<=toollen, i++)
					if(ispath(R.tools[i], /obj/))
						var/obj/O = R.tools[i]
						str += "[initial(O.name)][(i != toollen) ? ", " : ""]"
			else
				for(var/obj/O as anything in R.tools)
					str += "[initial(O.name)]"
		to_chat(usr, span_warning("I'm missing a tool. I need: <b>[str]</b>"))
		return FALSE
	return FALSE


/*Del reqs works like this:

	Loop over reqs var of the recipe
	Set var amt to the value current cycle req is pointing to, its amount of type we need to delete
	Get var/surroundings list of things accessable to crafting by get_environment()
	Check the type of the current cycle req
		If its reagent then do a while loop, inside it try to locate() reagent containers, inside such containers try to locate needed reagent, if there isnt remove thing from surroundings
			If there is enough reagent in the search result then delete the needed amount, create the same type of reagent with the same data var and put it into deletion list
			If there isnt enough take all of that reagent from the container, put into deletion list, substract the amt var by the volume of reagent, remove the container from surroundings list and keep searching
			While doing above stuff check deletion list if it already has such reagnet, if yes merge instead of adding second one
		If its stack check if it has enough amount
			If yes create new stack with the needed amount and put in into deletion list, substract taken amount from the stack
			If no put all of the stack in the deletion list, substract its amount from amt and keep searching
			While doing above stuff check deletion list if it already has such stack type, if yes try to merge them instead of adding new one
		If its anything else just locate() in in the list in a while loop, each find --s the amt var and puts the found stuff in deletion loop

	Then do a loop over parts var of the recipe
		Do similar stuff to what we have done above, but now in deletion list, until the parts conditions are satisfied keep taking from the deletion list and putting it into parts list for return

	After its done loop over deletion list and delete all the shit that wasnt taken by parts loop

	del_reqs return the list of parts resulting object will receive as argument of CheckParts proc, on the atom level it will add them all to the contents, on all other levels it calls ..() and does whatever is needed afterwards but from contents list already
*/

/datum/component/personal_crafting/proc/del_reqs(datum/crafting_recipe/R, mob/user, list/quality_out = null)
	var/list/surroundings
	var/list/Deletion = list()
	. = list()
	var/data
	var/amt
	main_loop:
		for(var/A in R.reqs)
			amt = R.reqs[A]
			surroundings = get_environment(user)
			// Apply the same ingredient eligibility check used by get_surroundings().
			for(var/obj/item/ingredient in surroundings)
				if(!ingredient.can_craft_with() || (ingredient.flags_1 & HOLOGRAM_1))
					surroundings -= ingredient
			for(var/atom/movable/IS in surroundings)
				if(!R.subtype_reqs && (IS.type in subtypesof(A)))
					surroundings.Remove(IS)
			surroundings -= Deletion
			if(ispath(A, /datum/reagent))
				var/datum/reagent/RG = new A
				var/datum/reagent/RGNT
				while(amt > 0)
					var/obj/item/reagent_containers/RC = locate() in surroundings
					if(!RC)
						break
					if(!RC.reagents)
						surroundings -= RC
						continue
					RG = RC.reagents.get_reagent(A)
					if(RG)
						if(!locate(RG.type) in Deletion)
							Deletion += new RG.type()
						if(RG.volume > amt)
							RG.volume -= amt
							data = RG.data
							RC.reagents.conditional_update(RC)
							RG = locate(RG.type) in Deletion
							RG.volume = amt
							RG.data += data
							continue main_loop
						else
							surroundings -= RC
							amt -= RG.volume
							RC.reagents.reagent_list -= RG
							RC.reagents.conditional_update(RC)
							RGNT = locate(RG.type) in Deletion
							RGNT.volume += RG.volume
							RGNT.data += RG.data
							qdel(RG)
						RC.on_reagent_change()
					else
						surroundings -= RC
			else if(ispath(A, /obj/item/natural) || A == /obj/item/grown/log/tree/stick)
				while(amt > 0)
					for(var/obj/item/natural/bundle/B in get_environment(user))
						if(B.stacktype == A)
							if(B.amount > amt)
								B.amount -= amt
								B.update_bundle()
								switch(B.amount)
									if(1)
										var/mob/living/carbon/old_loc = B.loc
										qdel(B)
										var/new_item = new B.stacktype(old_loc)
										// Put in the person's hands if there were holding it.
										if(ishuman(old_loc))
											old_loc.put_in_hands(new_item)
									if(0)
										qdel(B)
								amt = 0
								continue main_loop
							else
								qdel(B)
								amt -= B.amount
						else
							continue
					var/atom/movable/I
					while(amt > 0)
						I = locate(A) in surroundings
						Deletion += I
						surroundings -= I
						amt--
			else if(ispath(A, /obj/item/reagent_containers/glass)) //Don't eat bottles with reagents in them
				var/atom/movable/I
				while(amt > 0)
					I = locate(A) in surroundings
					var/obj/item/reagent_containers/glass/RC = I
					if(RC.reagents?.total_volume > 0)
						surroundings -= I
						continue
					Deletion += I
					surroundings -= I
					amt--
			else
				var/atom/movable/I
				while(amt > 0)
					I = locate(A) in surroundings
					Deletion += I
					surroundings -= I
					amt--
	var/list/partlist = list(R.parts.len)
	for(var/M in R.parts)
		partlist[M] = R.parts[M]
	for(var/A in R.parts)
		if(istype(A, /datum/reagent))
			var/datum/reagent/RG = locate(A) in Deletion
			if(RG.volume > partlist[A])
				RG.volume = partlist[A]
			. += RG
			Deletion -= RG
			continue
		else
			while(partlist[A] > 0)
				var/atom/movable/AM = locate(A) in Deletion
				. += AM
				Deletion -= AM
				partlist[A] -= 1
	if(quality_out)
		var/min_q = null
		for(var/atom/movable/AM in Deletion)
			if(!isitem(AM))
				continue
			var/obj/item/IT = AM
			if(!IT.has_item_quality)
				continue
			if(isnull(min_q) || IT.item_quality < min_q)
				min_q = IT.item_quality
		for(var/atom/movable/AM in .)
			if(!isitem(AM))
				continue
			var/obj/item/IT = AM
			if(!IT.has_item_quality)
				continue
			if(isnull(min_q) || IT.item_quality < min_q)
				min_q = IT.item_quality
		quality_out["min_quality"] = min_q
	while(Deletion.len)
		var/DL = Deletion[Deletion.len]
		Deletion.Cut(Deletion.len)
		if(DL)
			var/atom/movable/A = DL
			if(R.blacklist.Find(A.type))
				continue
		qdel(DL)

/datum/component/personal_crafting/proc/component_ui_interact(atom/movable/screen/craft/image, location, control, params, user)
	if(user == parent)
		ui_interact(user)

/datum/component/personal_crafting/proc/refresh_catalog(mob/user)
	var/datum/mind/current_mind = user.mind
	if(cached_catalog && catalog_mind == current_mind && catalog_knowledge_revision == current_mind?.crafting_recipe_revision && catalog_tech_revision == GLOB.crafting_tech_revision && catalog_display_revision == GLOB.crafting_display_revision)
		return FALSE

	catalog_mind = current_mind
	catalog_knowledge_revision = current_mind?.crafting_recipe_revision
	catalog_tech_revision = GLOB.crafting_tech_revision
	catalog_display_revision = GLOB.crafting_display_revision
	cached_menu_recipes = list()
	cached_catalog = list()
	var/list/recipe_paths = list()
	detail_version++
	COOLDOWN_RESET(src, catalog_delivery_cooldown)
	cached_material_counts = null
	craftability_next_update = 0
	for(var/datum/crafting_recipe/recipe as anything in GLOB.crafting_recipes)
		if(!recipe.name || recipe.hides_from_crafting_menu)
			continue
		if(!recipe.always_availible && !(recipe.type in current_mind?.learned_recipes))
			continue
		if(recipe.required_tech_node && !recipe.tech_unlocked)
			continue
		cached_menu_recipes[recipe.type] = recipe
		cached_catalog += list(recipe.cached_menu_summary)
		recipe_paths += "[recipe.type]"
	catalog_version = "[catalog_display_revision]-[md5(jointext(recipe_paths, ";"))]"
	return TRUE

/// Order is irrelevant. The same types and amounts give the same requirement results.
/datum/component/personal_crafting/proc/same_material_counts(list/current, list/previous)
	if(isnull(previous) || length(current) != length(previous))
		return FALSE
	for(var/material as anything in current)
		if(isnull(previous[material]) || current[material] != previous[material])
			return FALSE
	return TRUE

/datum/component/personal_crafting/ui_data(mob/user)
	var/list/data = list("busy" = busy, "showonlycraftable" = showonlycraftable)
	if(refresh_catalog(user) && SStgui.get_open_ui(user, src))
		data["catalog_batches"] = CEILING(length(cached_catalog) / CRAFTING_CATALOG_BATCH_SIZE, 1)
		data["catalog_version"] = catalog_version
		data["detail_version"] = detail_version

	if(world.time < craftability_next_update)
		return data
	craftability_next_update = world.time + 10
	var/list/surroundings = get_surroundings(user)
	var/list/material_counts = surroundings["other"]
	if(same_material_counts(material_counts, cached_material_counts))
		return data

	cached_material_counts = material_counts
	var/list/craftability = list()
	for(var/path as anything in cached_menu_recipes)
		var/datum/crafting_recipe/recipe = cached_menu_recipes[path]
		// A display name can represent alternate recipes. Keep the group craftable
		// when any unlocked variant can use the nearby ingredients.
		// Missing names already mean unavailable to the UI.
		if(!craftability[recipe.name] && check_contents(recipe, surroundings))
			craftability[recipe.name] = TRUE
	if(!same_material_counts(craftability, cached_craftability))
		cached_craftability = craftability
		if(SStgui.get_open_ui(user, src))
			data["craftability"] = cached_craftability
	return data

/datum/component/personal_crafting/ui_static_data(mob/user)
	refresh_catalog(user)
	var/savefile/character = crafting_pin_savefile(user)
	return list(
		"catalog_batches" = CEILING(length(cached_catalog) / CRAFTING_CATALOG_BATCH_SIZE, 1),
		"craftability" = cached_craftability,
		"catalog_version" = catalog_version,
		"detail_version" = detail_version,
		"pins" = crafting_pins(user, character),
		"can_pin" = !!user.mind,
		"can_save_pins" = !!character,
	)

/datum/component/personal_crafting/ui_close(mob/user)
	detail_version++
	COOLDOWN_RESET(src, catalog_delivery_cooldown)
	craftability_next_update = 0
	return ..()

/datum/component/personal_crafting/proc/send_catalog(datum/tgui/ui, requested_version)
	if(requested_version != catalog_version || !COOLDOWN_FINISHED(src, catalog_delivery_cooldown))
		return
	COOLDOWN_START(src, catalog_delivery_cooldown, 1 SECONDS)
	var/batch_index = 1
	for(var/first = 1 to length(cached_catalog) step CRAFTING_CATALOG_BATCH_SIZE)
		var/list/batch = cached_catalog.Copy(first, min(length(cached_catalog) + 1, first + CRAFTING_CATALOG_BATCH_SIZE))
		ui.send_update(list("catalog_[catalog_version]_[batch_index]" = batch))
		batch_index++

/// Use the slot captured at spawn so a lobby slot change cannot move another character's pins.
/datum/component/personal_crafting/proc/crafting_pin_savefile(mob/user)
	var/client/player = user.client
	if(!player || !user.mind)
		return null
	return open_pin_profile(player.prefs, player.ckey)

/datum/component/personal_crafting/proc/open_pin_profile(datum/preferences/preferences, account_key)
	if(!pin_profile_owner || account_key != pin_profile_owner)
		return null
	return preferences?.open_crafting_pins_save(pin_profile_slot)

/// Keep the original save key for personal crafting and isolate each station's saved pins.
/datum/component/personal_crafting/proc/pin_storage_key(recipe_base)
	switch(recipe_base)
		if(/datum/anvil_recipe)
			return "smithing_pins"
		if(/datum/artificer_recipe)
			return "artificer_pins"
	return "crafting_pins"

/datum/component/personal_crafting/proc/crafting_pins(mob/user, savefile/character, recipe_base = /datum/crafting_recipe)
	var/list/pins = list()
	for(var/path in user.mind?.round_crafting_pins)
		if(ispath(text2path(path), recipe_base))
			pins[path] = "round"
	var/list/saved_pins
	if(character)
		character[pin_storage_key(recipe_base)] >> saved_pins
	for(var/path in saved_pins)
		var/datum/recipe_type = istext(path) ? text2path(path) : null
		if(ispath(recipe_type, recipe_base) && initial(recipe_type.abstract_type) != recipe_type)
			pins[path] = "saved"
	return pins

/datum/component/personal_crafting/proc/cycle_crafting_pin(mob/user, path, savefile/character, recipe_base = /datum/crafting_recipe)
	if(!user.mind)
		return FALSE
	var/list/pins = crafting_pins(user, character, recipe_base)
	var/list/saved_pins = list()
	for(var/pin as anything in pins)
		if(pins[pin] == "saved")
			saved_pins += pin
	switch(pins[path])
		if("saved")
			saved_pins -= path
			WRITE_FILE(character[pin_storage_key(recipe_base)], saved_pins)
		if("round")
			if(character)
				saved_pins += path
				WRITE_FILE(character[pin_storage_key(recipe_base)], saved_pins)
			LAZYREMOVE(user.mind.round_crafting_pins, path)
		else
			if(length(pins) >= MAX_CRAFTING_PINS)
				to_chat(user, span_warning("You can pin up to [MAX_CRAFTING_PINS] recipes."))
				return FALSE
			LAZYADD(user.mind.round_crafting_pins, path)
	return TRUE

#undef MAX_CRAFTING_PINS

/datum/component/personal_crafting/ui_host(mob/user)
	// A pooled window may follow a client to another body. The component
	// belongs to the original crafter, so the transferred window must close.
	if(user != parent)
		return null
	var/area/area = get_area(user)
	return area?.can_craft_here() ? parent : null

/datum/component/personal_crafting/ui_interact(mob/user, datum/tgui/ui)
	if(!ui_host(user))
		if(user == parent)
			to_chat(user, span_warning("You cannot craft here."))
		ui?.close()
		return

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MiaCraft", "Crafting Menu", 700, 800)
		ui.set_state(GLOB.not_incapacitated_turf_state)
		ui.open()

/datum/component/personal_crafting/ui_state(mob/user)
	if(!ui_host(user))
		return UI_CLOSE
	return ..()

/datum/component/personal_crafting/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(!ui_host(user))
		return FALSE
	if(action == "checkboxonlycraftable")
		showonlycraftable = !!params["state"]
		return TRUE

	if(refresh_catalog(user))
		ui.send_full_update()
	if(action == "load_catalog")
		send_catalog(ui, params["version"])
		return
	var/path = text2path(params["item"])
	if(!ispath(path, /datum/crafting_recipe))
		return FALSE
	var/datum/crafting_recipe/visible_recipe = cached_menu_recipes[path]
	if(!visible_recipe)
		return FALSE

	switch(action)
		if("recipe_details")
			// TGUI merges top-level keys. Send the requested row only, so opening
			// another row never retransmits previously expanded recipes.
			ui.send_update(list("recipe_detail:[detail_version]:[path]" = visible_recipe.cached_display_data))
		if("cycle_pin")
			var/savefile/character = crafting_pin_savefile(user)
			if(cycle_crafting_pin(user, "[path]", character))
				ui.send_update(list("pins" = crafting_pins(user, character)))
		if("craft")
			var/amount = params["amount"] || 1
			var/auto = params["auto"]
			var/datum/mind/crafter = user.mind
			construct_item_repeatable(user, visible_recipe, amount, auto)
			if(crafter && user.mind == crafter)
				crafter.lastrecipe = visible_recipe

//Mind helpers
/datum/mind/var/crafting_recipe_revision = 0
/datum/mind/var/list/round_crafting_pins


/datum/mind/proc/teach_crafting_recipe(R)
	if(!learned_recipes)
		learned_recipes = list()
	if(!(R in learned_recipes))
		learned_recipes += R
		crafting_recipe_revision++

/datum/mind/proc/forget_crafting_recipe(R)
	if(R in learned_recipes)
		learned_recipes -= R
		crafting_recipe_revision++

// new crafting button interaction

/datum/component/personal_crafting/proc/roguecraft(location, control, params, mob/user)

	if(user.doing)
		return
	var/area/A = get_area(user)
	if(!A.can_craft_here())
		to_chat(user, span_warning("I can't craft here."))
		return

	var/list/data = list()
	var/list/catty = list()
	var/list/surroundings = get_surroundings(user)
	for(var/rec in GLOB.crafting_recipes)
		var/datum/crafting_recipe/R = rec
		if(R.hides_from_crafting_menu)
			continue
		if(!R.always_availible && !(R.type in user?.mind?.learned_recipes)) //User doesn't actually know how to make this.
			continue
		if(R.required_tech_node && !R.tech_unlocked)
			continue

		if(check_contents(R, surroundings))
			if(R.name)
				data += R
				if(R.skillcraft)
					catty |= initial(R.skillcraft:name)
				else
					catty |= "Other"
	if(!data.len)
		to_chat(user, span_warning("There is nothing I can craft."))
		return
	if(!catty.len)
		return
	var/t
	if(catty.len > 1)
		t=input(user, "CHOOSE SKILL") as null|anything in catty
	else
		t=pick(catty)
	if(t)
		var/list/realdata = list()
		for(var/datum/crafting_recipe/X in data)
			if(X.skillcraft)
				if(t == initial(X.skillcraft:name))
					realdata += X
			else
				if(t == "Other")
					realdata += X
		if(realdata.len)
			realdata = sortNames(realdata)
			var/r = input(user, "What should I craft?") as null|anything in realdata
			if(r)
				construct_item_repeatable(user, r)
				user.mind.lastrecipe = r




/client/verb/toggle_legacycraft()
	set name = "Toggle legacy craft"
	set desc = "Toggles between legacy and miacraft"
	set hidden = 1
	usr.client.legacycraft = !legacycraft

/client
	var/legacycraft = FALSE

#undef CRAFTING_CATALOG_BATCH_SIZE
