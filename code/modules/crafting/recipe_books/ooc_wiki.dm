// Adapted from Azure-Peak/Azure-Peak for Bad Drakian on 2026-10-30.
// Distributed under AGPLv3; see LICENSE.
GLOBAL_DATUM(recipe_wiki, /datum/recipe_wiki)

/datum/recipe_wiki
	/// Cached book metadata: list of assoc lists with "name", "types", "path" keys
	var/list/book_entries = list()
	/// Persistent cooking preparation pages, indexed separately from type paths.
	var/list/dynamic_recipes = list()
	/// Ratwood #3664. This index belongs to the wiki, not the cooking subsystem.
	var/list/hand_steps = list()
	var/list/recipe_books = list()
	var/list/recipe_inputs = list()
	var/list/recipe_outputs = list()
	var/list/recipes_using = list()
	var/list/recipes_producing = list()
	/// Per-user viewing state, keyed by ckey
	var/list/user_states = list()
	/// Cached per-book recipe lists for TGUI static data, keyed by book path string
	var/list/cached_book_recipes = list()

/datum/recipe_wiki/New()
	. = ..()
	for(var/book_type in subtypesof(/obj/item/recipe_book))
		var/obj/item/recipe_book/book = new book_type()
		if(!length(book.types))
			qdel(book)
			continue
		if(book.can_spawn || book.wiki_only)
			book_entries += list(list(
				"name" = book.name,
				"wiki_name" = book.wiki_name || book.name,
				"types" = book.types.Copy(),
				"path" = book_type,
				"wiki_section" = book.wiki_section,
				"wiki_order" = book.wiki_order
			))
		var/list/entries = build_recipe_list(book.types)
		cached_book_recipes["[book_type]"] = entries
		if(book.can_spawn || book.wiki_only)
			for(var/list/row in entries)
				if(recipe_inputs[row["path"]])
					recipe_books[row["path"]] = "[book_type]"
		qdel(book)
	book_entries = sortTim(book_entries, GLOBAL_PROC_REF(cmp_book_entries))

/proc/cmp_book_entries(list/a, list/b)
	var/order_difference = a["wiki_order"] - b["wiki_order"]
	if(order_difference)
		return order_difference
	return sorttext(b["wiki_name"], a["wiki_name"])

/proc/get_recipe_wiki()
	if(!GLOB.recipe_wiki)
		GLOB.recipe_wiki = new /datum/recipe_wiki()
	return GLOB.recipe_wiki

/// Open the recipe viewer for a specific book's types. Used by physical recipe book items.
/datum/recipe_wiki/proc/show_to_user(mob/user, list/type_filter, title = "Recipe Book", book_type_path, initial_entry)
	if(!user?.client)
		return
	var/ckey = user.client.ckey
	if(!user_states[ckey])
		user_states[ckey] = list()
	var/list/state = user_states[ckey]
	state["recipe"] = initial_entry
	state["category"] = "All"
	state["filter"] = type_filter
	state["title"] = title
	state["page"] = "book"
	state["book_path"] = book_type_path ? "[book_type_path]" : null
	ui_interact(user)

/// Open the OOC wiki library landing page.
/datum/recipe_wiki/proc/show_library(mob/user)
	if(!user?.client)
		return
	var/ckey = user.client.ckey
	if(!user_states[ckey])
		user_states[ckey] = list()
	var/list/state = user_states[ckey]
	state["recipe"] = null
	state["filter"] = null
	state["title"] = null
	state["page"] = "library"
	state["book_path"] = null
	state["category"] = "All"
	ui_interact(user)

/datum/recipe_wiki/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RecipeBook", "Encyclopedia")
		ui.open()
		ui.set_autoupdate(FALSE)

/datum/recipe_wiki/ui_state(mob/user)
	return GLOB.always_state

/datum/recipe_wiki/ui_static_data(mob/user)
	var/list/data = list()

	var/list/books = list()
	for(var/list/entry in book_entries)
		var/entry_path = "[entry["path"]]"
		books += list(list(
			"wiki_name" = entry["wiki_name"],
			"path" = entry_path,
			"section" = entry["wiki_section"]
		))
	data["books"] = books

	var/list/book_recipes = list()
	for(var/list/entry in book_entries)
		var/epath = entry["path"]
		var/book_key = "[epath]"
		if(!cached_book_recipes[book_key])
			cached_book_recipes[book_key] = build_recipe_list(entry["types"])
		book_recipes[book_key] = cached_book_recipes[book_key]
	data["book_recipes"] = book_recipes

	return data

/datum/recipe_wiki/ui_data(mob/user)
	var/list/data = list()
	var/ckey = user?.client?.ckey
	if(!ckey || !user_states[ckey])
		data["page"] = "library"
		data["current_book"] = null
		data["current_book_title"] = ""
		data["current_recipe"] = null
		data["recipe_detail_html"] = ""
		return data

	var/list/state = user_states[ckey]
	data["page"] = state["page"] || "library"
	data["current_book"] = state["book_path"]
	data["current_book_title"] = state["title"] || "Guidebook"
	var/cur_recipe = state["recipe"]
	data["current_recipe"] = cur_recipe ? "[cur_recipe]" : null

	if(state["recipe"])
		data["recipe_detail_html"] = get_cached_detail(state["recipe"], user)
		data["made_by"] = related_recipes("[cur_recipe]", recipe_inputs, recipes_producing)
		data["used_by"] = related_recipes("[cur_recipe]", recipe_outputs, recipes_using)
	else
		data["recipe_detail_html"] = ""

	return data

/datum/recipe_wiki/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user
	if(!user?.client)
		return
	var/ckey = user.client.ckey
	if(!user_states[ckey])
		user_states[ckey] = list()
	var/list/ustate = user_states[ckey]
	var/changed = FALSE

	switch(action)
		if("open_book")
			changed = open_book(ustate, params["path"])
			if(changed && ustate["book_path"] == "[/obj/item/recipe_book/getting_started]")
				user.client.prefs?.dismiss_getting_started()
			if(changed && ustate["book_path"] == "[/obj/item/recipe_book/lore_primer]")
				user.client.prefs?.dismiss_character_sheet_feature(user, "lore_primer")

		if("back_to_library")
			ustate["recipe"] = null
			ustate["filter"] = null
			ustate["title"] = null
			ustate["page"] = "library"
			ustate["book_path"] = null
			ustate["category"] = "All"
			changed = TRUE

		if("related_recipe")
			var/key = params["path"]
			if(!istext(key) || !recipe_books[key] || !ustate["recipe"])
				return FALSE
			var/current = "[ustate["recipe"]]"
			if(!are_linked(current, key, recipe_inputs, recipes_producing) && !are_linked(current, key, recipe_outputs, recipes_using))
				return FALSE
			changed = open_book(ustate, recipe_books[key]) && select_recipe(ustate, key)
		if("view_recipe")
			changed = select_recipe(ustate, params["path"])

		if("clear_recipe")
			ustate["recipe"] = null
			changed = TRUE

	if(changed)
		SStgui.update_user_uis(user, src)
	return FALSE

/// Build sorted recipe list data for a given set of types.
/datum/recipe_wiki/proc/build_recipe_list(list/types)
	var/list/valid_paths = list()
	for(var/atom/path as anything in types)
		if(path == /datum/food_recipe)
			continue
		if(is_abstract(path) || path == /datum/crafting_recipe/roguetown/cooking)
			for(var/atom/sub_path as anything in subtypesof(path))
				if(is_abstract(sub_path))
					continue
				if(!initial(sub_path.name))
					continue
				if(should_hide_recipe(sub_path))
					continue
				valid_paths |= sub_path
		else
			if(!initial(path.name))
				continue
			if(should_hide_recipe(path))
				continue
			valid_paths |= path
	valid_paths = sortNames(valid_paths)

	var/list/recipes = list()
	for(var/atom/entry_path as anything in valid_paths)
		var/recipe_category = get_recipe_category(entry_path) || "All"
		var/chapter_order = 0
		if(ispath(entry_path, /datum/book_entry))
			var/datum/book_entry/chapter = entry_path
			chapter_order = initial(chapter.chapter_order)
		var/list/row = list(
			"name" = initial(entry_path.name),
			"path" = "[entry_path]",
			"category" = recipe_category,
			"chapter_order" = chapter_order
		)
		recipes += list(row)
		if(ispath(entry_path, /datum/crafting_recipe/roguetown/cooking))
			var/datum/crafting_recipe/food = new entry_path()
			index_recipe(row, food.reqs, food.result)
			qdel(food)
		else if(ispath(entry_path, /datum/brewing_recipe))
			var/datum/brewing_recipe/brew = new entry_path()
			var/list/components = list()
			for(var/path in brew.needed_crops)
				components |= path
			for(var/path in brew.needed_items)
				components |= path
			for(var/path in brew.needed_reagents)
				components |= path
			if(brew.pre_reqs)
				components |= brew.pre_reqs
			index_recipe(row, components, brew.reagent_to_brew)
			qdel(brew)
	if(/datum/food_recipe in types)
		var/list/seen_recipes = list()
		for(var/base in SScooking.recipe_index)
			for(var/datum/food_recipe/recipe as anything in SScooking.recipe_index[base])
				if(seen_recipes[recipe])
					continue
				seen_recipes[recipe] = TRUE
				add_food_recipe(recipes, recipe)
		for(var/datum/food_recipe/recipe as anything in SScooking.preparation_recipes)
			add_food_recipe(recipes, recipe)
		if(!length(hand_steps))
			hand_steps = init_hand_made_steps()
		for(var/key in hand_steps)
			var/datum/hand_made_step/step = hand_steps[key]
			var/list/row = list("name" = step.name, "path" = key, "category" = "Hand-made")
			recipes += list(row)
			var/list/inputs = list(step.source)
			inputs |= step.added
			for(var/path in step.then_added)
				inputs |= path
			if(step.tool)
				inputs |= step.tool
			index_recipe(row, inputs, step.results)
	if(/datum/stew_recipe in types)
		// Stew names are derived from their output reagent in New().
		for(var/recipe_type in subtypesof(/datum/stew_recipe))
			if(is_abstract(recipe_type))
				continue
			var/datum/stew_recipe/stew = new recipe_type()
			var/list/row = list("name" = stew.name, "path" = "[recipe_type]", "category" = "Soups and Stews")
			recipes += list(row)
			index_recipe(row, stew.inputs, stew.output)
			qdel(stew)
	return sortTim(recipes, GLOBAL_PROC_REF(cmp_wiki_recipe_entries))

/// Render for each reader so icons are sent to that client's asset cache.
/datum/recipe_wiki/proc/get_cached_detail(path, mob/user)
	var/datum/hand_made_step/step = hand_steps[path]
	if(step)
		return step.page_html()
	var/datum/food_recipe/food = dynamic_recipes[path]
	if(food)
		return food.generate_html(user)
	return generate_recipe_detail_html(path, user)

/datum/recipe_wiki/ui_close(mob/user)
	if(user?.client)
		user_states -= user.client.ckey

/datum/recipe_wiki/proc/open_book(list/ustate, key)
	if(!istext(key))
		return FALSE
	for(var/list/entry in book_entries)
		if("[entry["path"]]" != key)
			continue
		var/list/types = entry["types"]
		ustate["recipe"] = entry["path"] == /obj/item/recipe_book/glossary ? types[1] : null
		ustate["category"] = "All"
		ustate["filter"] = types
		ustate["title"] = entry["wiki_name"]
		ustate["page"] = "book"
		ustate["book_path"] = key
		return TRUE
	return FALSE

/datum/recipe_wiki/proc/select_recipe(list/ustate, key)
	if(!istext(key) || !istext(ustate["book_path"]))
		return FALSE
	var/list/entries = cached_book_recipes[ustate["book_path"]]
	for(var/list/entry in entries)
		if(entry["path"] == key)
			ustate["recipe"] = (dynamic_recipes[key] || hand_steps[key]) ? key : text2path(key)
			return TRUE
	return FALSE

/datum/recipe_wiki/proc/add_food_recipe(list/recipes, datum/food_recipe/recipe)
	var/key = REF(recipe)
	dynamic_recipes[key] = recipe
	var/list/row = list("name" = recipe.name, "path" = key, "category" = recipe.book_category)
	recipes += list(row)
	var/list/inputs = list()
	if(recipe.base_item)
		inputs |= recipe.base_item
	for(var/option in recipe.ingredients)
		inputs |= option
	index_recipe(row, inputs, recipe.result_type)

/proc/cmp_wiki_recipe_entries(list/a, list/b)
	var/order_difference = a["chapter_order"] - b["chapter_order"]
	if(order_difference)
		return order_difference
	return sorttext(b["name"], a["name"])

/client/verb/ooc_wiki()
	set name = "Encyclopedia"
	set category = "OOC"
	set desc = "Browse the Encyclopaedia Drakiana - all recipe books and guidebook entries."

	var/datum/recipe_wiki/wiki = get_recipe_wiki()
	wiki.show_library(mob)

/// Direct chat link to Chapter I, without changing the normal Encyclopedia verb.
/client/verb/getting_started_guide()
	set name = "Getting-Started"
	set category = "OOC"
	set hidden = TRUE

	var/datum/recipe_wiki/wiki = get_recipe_wiki()
	prefs?.dismiss_getting_started()
	wiki.show_to_user(mob, list(/datum/book_entry/getting_started), "Getting Started", /obj/item/recipe_book/getting_started, /datum/book_entry/getting_started/character)

/// Opens the first Lore Primer chapter from the character sheet.
/client/verb/lore_primer_guide()
	set name = "Open-Encyclopedia-Lore-Primer"
	set category = "OOC"
	set hidden = TRUE

	var/datum/recipe_wiki/wiki = get_recipe_wiki()
	prefs?.dismiss_character_sheet_feature(mob, "lore_primer")
	wiki.show_to_user(mob, list(/datum/book_entry/lore_primer), "Lore Primer", /obj/item/recipe_book/lore_primer, /datum/book_entry/lore_primer/world)

/mob/living/carbon/human
	var/getting_started_reminder_scheduled = FALSE

/// Called after setup returns, so outfit/loadout prompts finish before the delay begins.
/mob/living/carbon/human/proc/schedule_getting_started_reminder()
	if(getting_started_reminder_scheduled || !client || advsetup || stat == DEAD)
		return
	if(!client.prefs?.should_remind_getting_started())
		return
	getting_started_reminder_scheduled = TRUE
	addtimer(CALLBACK(src, PROC_REF(show_getting_started_reminder), client.ckey), 10 SECONDS)

/mob/living/carbon/human/proc/show_getting_started_reminder(player_ckey)
	if(!client || client.ckey != player_ckey || advsetup || stat == DEAD)
		return
	if(!client.prefs?.should_remind_getting_started())
		return
	to_chat(src, span_notice("New to the game? Read the <a href='byond://winset?command=Getting-Started'><b>Getting Started</b></a> chapter of the Encyclopedia for essential information and instructions to help you begin. · <a href='?_src_=prefs;preference=dismiss_getting_started'>Dismiss</a>"))
	playsound_local(src, 'sound/misc/looc_smol.ogg', 30, TRUE)

/// Chapter links from static race descriptions; only concrete racial guide entries are accepted.
/client/verb/racial_features_guide(chapter as text)
	set name = "Racial-Features"
	set category = "OOC"
	set hidden = TRUE

	var/entry = get_racial_features_chapter(chapter)
	var/datum/recipe_wiki/wiki = get_recipe_wiki()
	wiki.show_to_user(mob, list(/datum/book_entry/racial_features), "Racial Features", /obj/item/recipe_book/racial_features, entry)

/// Resolve untrusted link arguments without opening arbitrary datum types.
/proc/get_racial_features_chapter(chapter)
	var/entry = text2path("/datum/book_entry/racial_features/[chapter]")
	if(!ispath(entry, /datum/book_entry/racial_features) || is_abstract(entry))
		return /datum/book_entry/racial_features/overview
	return entry

// Hand-made steps adapted from IronDragoon, Ratwood #3664 (AGPL-3.0).
/// One food made by hand, as the game's item interactions make it.
/datum/hand_made_step
	var/key
	var/name
	/// What the work starts from: an item, or a liquid in a container.
	var/source
	/// How many of the source item, or drams of a liquid source.
	var/source_amount = 1
	/// What is worked into it and used up: paths, any one of which will do.
	var/list/added
	/// How many of the added item, or drams of an added liquid.
	var/added_amount = 1
	/// Anything added after it, in order and used up: path -> count.
	var/list/then_added
	/// A tool used on it and kept.
	var/tool
	/// What it makes: path -> count.
	var/list/results
	/// Where the work is done, or null for anywhere.
	var/station = /obj/structure/table
	/// Sentences on how it is done, beyond what the sections say.
	var/list/notes

/// Returns what is worked in first, or the tool when nothing is: what tells this step apart from others on the same source.
/datum/hand_made_step/proc/worked_with()
	return length(added) ? added[1] : tool

/// Every hand-made step, keyed by its Encyclopedia key.


/proc/init_hand_made_steps()
	var/list/steps = list()
	var/snacks = /obj/item/reagent_containers/food/snacks
	var/rogue = /obj/item/reagent_containers/food/snacks/rogue
	var/water = /datum/reagent/water
	var/rollingpin = /obj/item/kitchen/rollingpin
	var/spoon = /obj/item/kitchen/spoon
	var/cloth = /obj/item/natural/cloth
	var/knife = /obj/item/rogueweapon/huntingknife
	var/any_sharp = "Any sharp blade will do."

	// ---- Wetting and kneading: NeuFood.dm, expansion/interactions.dm, bakers_trough.dm ----
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/flour, "[rogue]/dough_base", added = water, added_amount = 10, notes = "Pour in the water, then knead it by hand.")
	add_hand_made_step(steps, "[snacks]/grown/rice", "[rogue]/ricewet", added = water, added_amount = 10, notes = "Pour in the water, then wash it by hand.")
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/cornmeal, "[rogue]/corndough_base", added = water, added_amount = 10, notes = "Pour in the water, then knead it by hand.")
	add_hand_made_step(steps, "[rogue]/bulgur_raw", "[rogue]/bulgur_wet", added = water, added_amount = 10, notes = "Pour in the water, then wash it by hand.")
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/mineral, /obj/item/reagent_containers/powder/coarse_salt, added = water, added_amount = 10, tool = cloth, notes = "Pour in the water, then sift it through the cloth.")
	var/obj/structure/bakers_trough/trough = /obj/structure/bakers_trough
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/flour, "[rogue]/dough", source_amount = initial(trough.flour_per_dough), added = water, added_amount = initial(trough.water_per_dough), station = trough, notes = "Fill the trough with flour and water, knead it by hand, then empty it.")

	// ---- Dough: raw_dough.dm ----
	add_hand_made_step(steps, "[rogue]/dough_base", "[rogue]/dough", added = /obj/item/reagent_containers/powder/flour)
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/butterdough", added = "[snacks]/butterslice")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/rbread_half", added = "[rogue]/raisins")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/abread_half", added = "[rogue]/fruit/apple_sliced")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/strudeldough", added = "[rogue]/butterdough")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/flatdough", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/flatdough", list("[rogue]/foodbase/hardtack_raw" = 2), tool = knife, notes = any_sharp)
	add_hand_made_step(steps, "[rogue]/flatdough", "[rogue]/foodbase/tomatoplate_raw", added = list("[snacks]/grown/fruit/tomato", "[snacks]/grown/fruit/tomato_sliced"))
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw", "[rogue]/foodbase/tomatoplate_raw_cheese", added = "[rogue]/cheese")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_sausage", added = "[rogue]/meat/sausage")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_fish", added = "[rogue]/meat/fish")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_truffles", added = "[rogue]/truffles")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_poisontruffles", added = "[rogue]/toxicshrooms")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_onion", added = list("[snacks]/grown/onion/rogue", "[rogue]/veg/onion_sliced"))
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_pear", added = "[snacks]/grown/fruit/pear")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/foodbase/cheesebun_raw", added = "[rogue]/cheese")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/dough", added = "[rogue]/doughslice")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/strudeldough", added = "[rogue]/dough")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/foodbase/crossbun_raw", tool = /obj/item/clothing/neck/roguetown/psicross/astrata, notes = "Press Astrata's cross into it.")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/foodbase/psycrossbun_raw", tool = /obj/item/clothing/neck/roguetown/psicross, notes = "Press any psycross but Astrata's into it.")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/cake_base", added = "[snacks]/egg")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/muffindough", tool = spoon)
	var/list/pumpkin = list("[rogue]/fruit/pumpkin_sliced", "[rogue]/preserved/pumpkin_mashed", "[snacks]/pumpkinspice")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/foodbase/pumpkinloaf_raw", added = pumpkin)
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/pearbread_uncooked", added = "[snacks]/grown/fruit/pear")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/plumbread_uncooked", added = "[snacks]/grown/fruit/plum")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/lemonbread_uncooked", added = "[snacks]/grown/fruit/lemon")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/tangerinebread_uncooked", added = "[snacks]/grown/fruit/tangerine")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/blackberrybread_uncooked", added = "[snacks]/grown/fruit/blackberry")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/raspberrybread_uncooked", added = "[snacks]/grown/fruit/raspberry")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/jackberrybread_uncooked", added = "[snacks]/grown/berries/rogue", notes = "Poison jackberries make poisonberry bread instead.")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/poisonberrybread_uncooked", added = "[snacks]/grown/berries/rogue/poison")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/chocolatebread_uncooked", added = "[snacks]/chocolate")
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/piedough", tool = rollingpin)
	var/handpie = "[rogue]/foodbase/handpieraw"
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/mushroom", added = "[rogue]/truffles", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/fish", added = "[rogue]/meat/mince/fish", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/meat", added = "[rogue]/meat/mince", station = null, notes = "Fish mince makes a fish handpie instead.")
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/crab", added = "[rogue]/meat/crab", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/berry", added = "[snacks]/grown/berries/rogue", station = null, notes = "Poison jackberries make a poisoned handpie instead.")
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/poison", added = "[snacks]/grown/berries/rogue/poison", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/apple", added = "[snacks]/grown/apple", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/potato", added = "[rogue]/veg/potato_sliced", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/cabbage", added = "[snacks]/grown/cabbage/rogue", station = null)
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/tartdough", tool = spoon)
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/foodbase/pumpkinball_raw", added = pumpkin)
	add_hand_made_step(steps, "[rogue]/butterdoughslice", list("[rogue]/foodbase/biscuit_raw" = 2), added = "[rogue]/raisins")
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/foodbase/prezzel_raw", tool = knife, notes = list(any_sharp, "Only dwarves, and cooks who know dwarven pastries, can make this."))
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_tangerine", added = "[snacks]/grown/fruit/tangerine")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_plum", added = "[snacks]/grown/fruit/plum")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_blackberry", added = "[snacks]/grown/fruit/blackberry")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_raspberry", added = "[snacks]/grown/fruit/raspberry")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_strawberry", added = "[snacks]/grown/fruit/strawberry")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_pear", added = "[snacks]/grown/fruit/pear")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_apple", added = "[rogue]/fruit/apple_sliced", notes = "Golden apple slices make a golden apple tart instead.")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_goldapple", added = "[rogue]/fruit/apple_sliced/gold")

	// ---- Meat: raw_meat.dm, raw_shellfish.dm, fat.dm, cooked_meat.dm ----
	add_hand_made_step(steps, "[rogue]/meat", "[rogue]/foodbase/nitzel", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/spider", "[rogue]/foodbase/schnitzel", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/poultry/cutlet", "[rogue]/foodbase/chickentender", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/sausage", "[rogue]/foodbase/wienernitzel", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/crab", "[rogue]/foodbase/crabcakeraw", added = "[rogue]/butterdoughslice")
	add_hand_made_step(steps, "[rogue]/meat/mince", "[rogue]/meat/sausage", added = "[rogue]/meat/mince")
	add_hand_made_step(steps, "[rogue]/meat/mince", "[rogue]/meat/sausage", added = "[snacks]/fat")
	add_hand_made_step(steps, "[snacks]/fat", "[rogue]/meat/sausage", added = "[rogue]/meat/mince")
	add_hand_made_step(steps, "[rogue]/meat/mince", "[rogue]/tartar", added = "[snacks]/egg")
	var/underdark_note = "Only dark elves, and cooks who know underdark delicacies, can make this."
	add_hand_made_step(steps, "[rogue]/meat/mince/spider", "[rogue]/meat/spider/meatball", added = "[rogue]/meat/mince/spider", notes = underdark_note)
	add_hand_made_step(steps, "[rogue]/meat/mince/spider", "[rogue]/meat/spider/surprise", added = /obj/item/reagent_containers/powder/flour, notes = underdark_note)
	add_hand_made_step(steps, "[rogue]/meat/steak/wolf/fried", "[rogue]/meat/steak/wolf/fried/garlick", added = "[rogue]/veg/garlick_clove")

	// ---- Eggs: Neu_Farming eggs.dm ----
	add_hand_made_step(steps, "[snacks]/egg", "[rogue]/stuffedegg", added = "[rogue]/cheddarwedge")
	add_hand_made_step(steps, "[snacks]/egg", "[rogue]/omelette_raw", added = "[snacks]/egg", notes = "Crack them together.")

	// ---- Pies, filled in place: raw_pies.dm. Each pie bottom takes three servings of filling, then a pie dough lid. ----
	var/piebottom = "[rogue]/foodbase/piebottom"
	var/pie = "[rogue]/pie/cooked"
	var/list/lid = list("[rogue]/piedough" = 1)
	var/pie_note = "Fill the pie bottom one serving at a time, cover it with the pie dough, then bake it in an oven."
	add_hand_made_step(steps, piebottom, "[pie]/meat/fish", added = "[rogue]/meat/mince/fish", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/meat", added = "[rogue]/meat/mince/beef", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/meat/spider", added = "[rogue]/meat/mince/spider", added_amount = 3, then_added = lid, station = null, notes = list(pie_note, underdark_note))
	add_hand_made_step(steps, piebottom, "[pie]/pot", added = list("[rogue]/cheese", "[rogue]/cheddarwedge", "[rogue]/veg/potato_sliced", "[snacks]/egg", "[rogue]/meat/bacon", "[rogue]/meat/mince/poultry", "[snacks]/fat"), added_amount = 3, then_added = lid, station = null, notes = list(pie_note, "Any mix of three of these will do."))
	add_hand_made_step(steps, piebottom, "[pie]/apple", added = "[snacks]/grown/apple", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/berry", added = "[snacks]/grown/berries/rogue", added_amount = 3, then_added = lid, station = null, notes = list(pie_note, "A single poison jackberry makes it a poisoned berry pie."))
	add_hand_made_step(steps, piebottom, "[pie]/poison", added = "[snacks]/grown/berries/rogue/poison", then_added = list("[snacks]/grown/berries/rogue" = 2, "[rogue]/piedough" = 1), station = null, notes = list(pie_note, "Any of the three servings can be the poison jackberry."))
	add_hand_made_step(steps, piebottom, "[pie]/crab", added = "[rogue]/meat/crab", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/crab", added = "[rogue]/meat/crab", then_added = list("[rogue]/veg/cabbage_sliced" = 1, "[rogue]/meat/crab" = 1, "[rogue]/piedough" = 1), station = null, notes = list(pie_note, "The shredded cabbage can be the second or the third serving, but only one of them."), name = "Crab pie (with cabbage)")
	add_hand_made_step(steps, piebottom, "[pie]/pumpkin", added = list("[rogue]/fruit/pumpkin_sliced", "[rogue]/preserved/pumpkin_mashed"), then_added = list("[rogue]/cheese" = 1, "[snacks]/egg" = 1, "[snacks]/sugar" = 1), station = null, notes = "Add each in turn, then bake it in an oven. It needs no lid.")

	// ---- Filled in place, then cooked: raw_dough.dm, raw_deep_fried.dm ----
	add_hand_made_step(steps, "[rogue]/strudeldough", "[rogue]/strudel", added = "[snacks]/grown/apple", then_added = list("[snacks]/grown/nut" = 1), station = null, notes = "Fill it with the apple, then the rocknut, then bake it in an oven.")
	add_hand_made_step(steps, "[rogue]/foodbase/squires_delight", "[snacks]/squiresdelight", added = "[rogue]/toastcrumbs", station = null, notes = "Coat it in the toast crumbs, then deep fry it in hot tallow.")
	var/list/crumbs = list("[rogue]/toastcrumbs" = 1)
	var/breaded_note = "Dip it in the egg, coat it in the toast crumbs, then deep fry it in hot tallow."
	add_hand_made_step(steps, "[rogue]/foodbase/nitzel", "[rogue]/meat/nitzel", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)
	add_hand_made_step(steps, "[rogue]/foodbase/schnitzel", "[rogue]/meat/nitzel/schnitzel", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)
	add_hand_made_step(steps, "[rogue]/foodbase/chickentender", "[rogue]/meat/chickentender", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)
	add_hand_made_step(steps, "[rogue]/foodbase/wienernitzel", "[rogue]/meat/nitzel/wiener", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)

	// ---- Sweetglass: others/dried_fruits.dm. Each kind of raisin makes its own sweetglass. ----
	for(var/fruit in list("", "/raspberry", "/strawberry", "/blackberry", "/plum", "/pear", "/tangerine", "/lemon", "/lime"))
		add_hand_made_step(steps, "[rogue]/raisins[fruit]", "[rogue]/raisins/sweetglass[fruit]", added = "[rogue]/honey", station = null, notes = "Coat it in the honey, then deep fry it in hot tallow.")

	// ---- Juice and lemonade, in a pot: cookware/pot.dm ----
	var/pot = /obj/item/reagent_containers/glass/bucket/pot
	var/list/juices = list(
		"[snacks]/grown/apple" = list(/datum/reagent/consumable/juice/apple = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/pear" = list(/datum/reagent/consumable/juice/pear = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/lemon" = list(/datum/reagent/consumable/juice/lemon = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/lime" = list(/datum/reagent/consumable/juice/lime = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/tangerine" = list(/datum/reagent/consumable/juice/orange = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/plum" = list(/datum/reagent/consumable/juice/plum = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/strawberry" = list(/datum/reagent/consumable/juice/strawberry = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/blackberry" = list(/datum/reagent/consumable/juice/blackberry = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/raspberry" = list(/datum/reagent/consumable/juice/raspberry = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/tomato" = list(/datum/reagent/consumable/juice/tomato = POT_JUICE_VOLUME),
		"[snacks]/grown/berries/rogue" = list(/datum/reagent/consumable/juice/jackberry = POT_JUICE_VOLUME),
	)
	var/juice_note = "Crush the fruit into the water in the pot."
	for(var/fruit in juices)
		add_hand_made_step(steps, water, juices[fruit], added = fruit, source_amount = POT_JUICE_VOLUME, station = pot, notes = juice_note)
	// Poison jackberries pass for jackberries by name, so this step is named for what it really is.
	add_hand_made_step(steps, water, list(/datum/reagent/consumable/juice/jackberry = 25, /datum/reagent/berrypoison = 5), added = "[snacks]/grown/berries/rogue/poison", source_amount = POT_JUICE_VOLUME, station = pot, notes = list(juice_note, "Poison jackberries look like jackberries, but their juice is poisoned."), name = "Jackberry juice (poisoned)")
	add_hand_made_step(steps, /datum/reagent/consumable/juice/lemon, list(/datum/reagent/consumable/virgin_drink/lemonade = POT_JUICE_VOLUME * 2), added = water, added_amount = POT_JUICE_VOLUME, source_amount = POT_JUICE_VOLUME, then_added = list("[snacks]/sugar" = 1), station = pot, notes = "With the lemon juice and the water in the pot, stir in the sugar.")

	// ---- Pumpkins: farming/shellplant.dm ----
	var/obj/item/natural/shellplant/pumpkin_plant = /obj/item/natural/shellplant/pumpkin
	add_hand_made_step(steps, pumpkin_plant, list("[rogue]/fruit/pumpkin_sliced" = initial(pumpkin_plant.foodamt)), tool = /obj/item/rogueweapon/huntingknife/cleaver, station = null, notes = list("Chop it with a blade on the CHOP intent.", "Or cut it open, then scoop the slices out with a spoon to keep its shell."))

	// ---- Dairy: dairy.dm ----
	add_hand_made_step(steps, /datum/reagent/consumable/milk, list(/datum/reagent/consumable/milk/salted = 15), source_amount = 15, added = /obj/item/reagent_containers/powder/salt, station = null, notes = "Add the salt to the milk in any container.")
	add_hand_made_step(steps, /datum/reagent/consumable/milk/salted, "[snacks]/butter", source_amount = 15, tool = spoon, station = /obj/item/reagent_containers/glass/bucket, notes = "Churn it in a bucket or a pot.")
	add_hand_made_step(steps, /datum/reagent/consumable/milk/salted, "[rogue]/cheese", source_amount = 5, tool = cloth, station = /obj/item/reagent_containers/glass/bucket, notes = "Strain it through the cloth in a bucket or a pot.")
	add_hand_made_step(steps, "[snacks]/butter", "[rogue]/foodbase/squires_delight", added = "[snacks]/egg", station = null)
	add_hand_made_step(steps, "[snacks]/butterslice", "[rogue]/frosting", added = "[snacks]/sugar")
	add_hand_made_step(steps, cloth, "[rogue]/foodbase/cheesewheel", added = "[rogue]/cheese")
	add_hand_made_step(steps, "[rogue]/foodbase/cheesewheel", "[rogue]/cheddar", added = "[rogue]/cheese", added_amount = 3, notes = list("Add the cheese one serving at a time, then leave the wheel to mature for 5 minutes.", "The cloth comes back once it has matured."))
	add_hand_made_step(steps, "[rogue]/cheddar", "[rogue]/cheddar/aged", station = null, notes = "Leave it to age. Where other food would rot, it turns into aged cheddar.")

	// ---- Cocaudo: expansion/interactions.dm ----
	add_hand_made_step(steps, /obj/item/natural/cocaudo, list("[rogue]/veg/cocaudo_half" = 2), station = null, notes = "Break it open with a few solid blows.")
	add_hand_made_step(steps, "[rogue]/veg/cocaudo_half", list("[rogue]/cocaumole" = 1, /obj/item/reagent_containers/glass/cup/cocaudo_husk = 1, /obj/item/seeds/cocaudo = 2), tool = spoon, station = null, notes = "Scoop it out.")

	for(var/obj/item/ingredient as anything in subtypesof(/obj/item))
		var/product = initial(ingredient.mill_result)
		if(!ispath(product, /obj/item) || is_abstract(ingredient))
			continue
		add_hand_made_step(steps, ingredient, product, station = null, notes = "Grind it on a millstone.")
	name_hand_made_steps(steps)
	return steps

/// Declares one hand-made step. Paths may be given as text, to keep the table short; results may be one path or path -> count.
/// A step whose name is given keeps it; the rest are named after their first result.
/proc/add_hand_made_step(list/steps, source, results, added, added_amount = 1, tool, source_amount = 1, station = /obj/structure/table, notes, list/then_added, name)
	var/datum/hand_made_step/step = new
	step.name = name
	step.source = hand_made_path(source)
	step.source_amount = source_amount
	step.added = list()
	for(var/option in (islist(added) ? added : list(added)))
		if(option)
			step.added += hand_made_path(option)
	step.added_amount = added_amount
	step.then_added = list()
	for(var/path in then_added)
		step.then_added[hand_made_path(path)] = then_added[path]
	step.tool = hand_made_path(tool)
	step.station = station
	step.notes = islist(notes) ? notes : (notes ? list(notes) : list())
	step.results = list()
	if(islist(results))
		for(var/result in results)
			step.results[hand_made_path(result)] = results[result]
	else
		step.results[hand_made_path(results)] = 1
	step.key = "hand|[step.source]|[step.worked_with()]|[jointext(step.then_added, ",")]|[step.results[1]]"
	if(steps[step.key])
		CRASH("Two hand-made steps share the key [step.key].")
	steps[step.key] = step

/// Returns a path given as a path or as text, failing loudly on a typo.
/proc/hand_made_path(path)
	if(!path || ispath(path))
		return path
	var/real_path = text2path(path)
	if(!real_path)
		CRASH("Hand-made step names a type that does not exist: [path]")
	return real_path

/// Names each unnamed step after its first result, adding what it is made from where two would otherwise share a name.
/proc/name_hand_made_steps(list/steps)
	var/list/unnamed = list()
	var/list/name_counts = list()
	for(var/key in steps)
		var/datum/hand_made_step/step = steps[key]
		if(!step.name)
			unnamed += step
			step.name = capitalize(codex_item_name(step.results[1]))
		name_counts[step.name]++
	for(var/datum/hand_made_step/step as anything in unnamed)
		if(name_counts[step.name] < 2)
			continue
		var/made_from = codex_item_name(step.source)
		if(length(step.added))
			made_from += " and [codex_item_name(step.added[1])]"
		step.name = "[step.name] (from [made_from])"

/proc/codex_item_name(path)
	if(ispath(path, /datum/reagent))
		var/datum/reagent/reagent = path
		return initial(reagent.name)
	if(ispath(path, /atom))
		var/atom/thing = path
		return initial(thing.name)
	return "Unknown"

/proc/codex_quantity(path, count)
	return "[count] [ispath(path, /datum/reagent) ? UNIT_FORM_STRING(count) : "x"] [html_encode(codex_item_name(path))]"

/datum/hand_made_step/proc/page_html()
	var/list/lines = list("<h2>[html_encode(name)]</h2>")
	lines += "<p><b>Take:</b> [codex_quantity(source, source_amount)]</p>"
	if(length(added))
		var/list/options = list()
		for(var/path in added)
			options += codex_quantity(path, added_amount)
		lines += "<p><b>Add:</b> [english_list(options, and_text = " or ")]</p>"
	for(var/path in then_added)
		lines += "<p><b>Then add:</b> [codex_quantity(path, then_added[path])]</p>"
	if(tool)
		lines += "<p><b>Tool:</b> [html_encode(codex_item_name(tool))]</p>"
	if(station)
		lines += "<p><b>Station:</b> [html_encode(codex_item_name(station))]</p>"
	for(var/note in notes)
		lines += "<p>[html_encode(note)]</p>"
	for(var/path in results)
		lines += "<p><b>Produces:</b> [codex_quantity(path, results[path])]</p>"
	return jointext(lines, "")

/// Build the indexes once. Only send links for the currently selected entry.
/datum/recipe_wiki/proc/index_recipe(list/row, inputs, outputs)
	var/key = row["path"]
	var/list/input_names = list()
	var/list/in_paths = list()
	var/list/out_paths = list()
	for(var/ingredient in (islist(inputs) ? inputs : list(inputs)))
		if(!ispath(ingredient))
			continue
		input_names |= codex_item_name(ingredient)
		in_paths |= ingredient
		LAZYINITLIST(recipes_using[ingredient])
		recipes_using[ingredient][key] = row["name"]
	for(var/product in (islist(outputs) ? outputs : list(outputs)))
		if(!ispath(product))
			continue
		out_paths |= product
		LAZYINITLIST(recipes_producing[product])
		recipes_producing[product][key] = row["name"]
	recipe_inputs[key] = in_paths
	recipe_outputs[key] = out_paths
	row["ingredients"] = jointext(input_names, " ")

/datum/recipe_wiki/proc/related_recipes(key, list/sources, list/lookup)
	var/list/links = list()
	var/list/seen = list()
	for(var/path in sources[key])
		var/list/rows = lookup[path]
		for(var/other in rows)
			if(other == key || seen[other] || !recipe_books[other])
				continue
			seen[other] = TRUE
			links += list(list("path" = other, "name" = rows[other]))
	return links

/datum/recipe_wiki/proc/are_linked(key, other, list/sources, list/lookup)
	for(var/path in sources[key])
		var/list/rows = lookup[path]
		if(rows && rows[other])
			return TRUE
	return FALSE
