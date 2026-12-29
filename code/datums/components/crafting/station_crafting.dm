/// The global recipe instances are templates. Never attach progress or player state to them.
/datum/artificer_recipe/proc/primary_output()
	if(islist(created_item))
		return length(created_item) ? created_item[1] : null
	return created_item

/datum/station_recipe
	var/datum/template
	var/list/summary
	var/list/details
	var/required_trait

/datum/station_recipe/New(datum/recipe, blade)
	template = recipe
	var/recipe_name
	var/group
	var/market
	var/atom/output
	var/quantity
	var/list/extra
	var/datum/skill/skill
	var/difficulty
	var/sheet
	if(istype(recipe, /datum/anvil_recipe))
		var/datum/anvil_recipe/smith = recipe
		required_trait = smith.req_trait
		recipe_name = smith.name
		group = smith.i_type
		market = smith.display_category
		output = smith.created_item
		quantity = smith.createditem_num
		extra = smith.additional_items
		skill = smith.appro_skill
		difficulty = smith.craftdiff
		sheet = /datum/asset/spritesheet/anvil_recipes
	else
		var/datum/artificer_recipe/art = recipe
		recipe_name = art.name
		group = art.i_type
		output = art.primary_output()
		quantity = islist(art.created_item) ? length(art.created_item) : 1
		extra = art.additional_items
		skill = art.appro_skill
		difficulty = art.skill_level
		sheet = /datum/asset/spritesheet/artificer_recipes

	var/category = menu_category(output, group, market)
	var/datum/asset/spritesheet/icons = get_asset_datum(sheet)
	var/icon_class = icons.icon_class_name(station_recipe_icon_id(recipe))
	var/extra_text = material_text(extra, blade)
	var/product_name = ispath(output, /atom) ? output::name : recipe_name
	var/suffix = findtext(recipe_name, " (+")
	summary = list(
		"path" = "[recipe.type]",
		"name" = suffix ? copytext(recipe_name, 1, suffix) : recipe_name,
		"category" = category,
		"aliases" = "[group] [category] [product_name]",
		"icon" = icon_class,
		"skill" = "[skill::name] · [skill_to_string(difficulty)]",
		"materials" = extra_text,
		"quantity" = quantity,
	)
	details = list(
		"product" = product_name,
		"description" = ispath(output, /atom) ? output::desc : null,
	)

/// Match forging.set_recipe: a cast blade substitutes for the first additional ingot.
/datum/station_recipe/proc/material_text(list/extra, blade)
	var/list/counts = list()
	for(var/atom/ingredient as anything in extra)
		if(blade && ispath(ingredient, /obj/item/ingot))
			blade = FALSE
			continue
		var/label = ispath(ingredient, /atom) ? ingredient::name : "[ingredient]"
		if(ingredient == /obj/item/roguegear)
			label = "any cog"
		else if(ingredient == /obj/item/roguegear/bronze)
			label = "bronze cog"
		counts[label] = (counts[label] || 0) + 1
	var/list/parts = list()
	for(var/label in counts)
		parts += "[counts[label]]× [label]"
	return jointext(parts, ", ")

/datum/station_recipe/proc/menu_category(obj/item/product, group, market)
	if(group == "Casting")
		return group
	if(group == "Armor" && ispath(product, /obj/item/storage/belt))
		return "Auxiliary Armor"
	if(ispath(product, /obj/item/rogueweapon/handsaw) || ispath(product, /obj/item/rogueweapon/chisel) || ispath(product, /obj/item/lockpick))
		return "Tools"
	if(group == "Ammo" || group == "Ammunition" || market == ITEM_CAT_WEAPONS_AMMO || istype(template, /datum/artificer_recipe/general/smokebomb))
		return "Projectiles"
	if(istype(template, /datum/artificer_recipe/general/tntbomb) || istype(template, /datum/artificer_recipe/general/satchelbomb) || istype(template, /datum/artificer_recipe/contraptions/smokebombs))
		return "Explosives"
	if(ispath(product, /obj/item/roguegear))
		return "Components"
	if(ispath(product, /obj/item/rogueweapon/shield) || market == ITEM_CAT_WEAPONS_SHIELDS)
		return "Shields"
	if(ispath(product, /obj/item/gun))
		return "Ranged Weapons"
	if(market == ITEM_CAT_VALUABLES_RINGS || market == ITEM_CAT_VALUABLES_HOLY)
		return "Jewelry"
	if(ispath(product, /obj/item/clothing/neck/roguetown/cursed_collar))
		return "Contraptions"
	if(ispath(product, /obj/item/clothing) && (group == "Armor" || group == "Tools" || group == "Contraptions" || group == "Weapons"))
		var/obj/item/clothing/gear = product
		switch(gear::armor_class)
			if(ARMOR_CLASS_LIGHT)
				return "Light Armor"
			if(ARMOR_CLASS_MEDIUM)
				return "Medium Armor"
			if(ARMOR_CLASS_HEAVY)
				return "Heavy Armor"
		return "Auxiliary Armor"
	switch(market)
		if(ITEM_CAT_TOOLS_COOKWARE)
			return "Cookware"
		if(ITEM_CAT_TOOLS_FIELD, ITEM_CAT_TOOLS_WORKSHOP, ITEM_CAT_TOOLS_ROGUE)
			return "Tools"
	if(group == "Weapons" && ispath(product, /obj/item))
		switch(product::associated_skill)
			if(/datum/skill/combat/knives)
				return "Knives & Daggers"
			if(/datum/skill/combat/swords)
				return "Swords"
			if(/datum/skill/combat/unarmed)
				if(istype(template, /datum/anvil_recipe))
					return "Unarmed"
			if(/datum/skill/combat/axes)
				return "Axes"
			if(/datum/skill/combat/polearms)
				return "Polearms"
			if(/datum/skill/combat/maces)
				return "Maces & Hammers"
			if(/datum/skill/combat/whipsflails)
				return "Whips & Flails"
			if(/datum/skill/combat/bows, /datum/skill/combat/crossbows, /datum/skill/combat/firearms, /datum/skill/combat/slings)
				return "Ranged Weapons"
	switch(market)
		if(ITEM_CAT_WEAPONS_DAGGERS)
			return "Knives & Daggers"
		if(ITEM_CAT_WEAPONS_SWORDS)
			return "Swords"
		if(ITEM_CAT_WEAPONS_AXES)
			return "Axes"
		if(ITEM_CAT_WEAPONS_POLEARMS)
			return "Polearms"
		if(ITEM_CAT_WEAPONS_MACES)
			return "Maces & Hammers"
		if(ITEM_CAT_WEAPONS_FLAILS)
			return "Whips & Flails"
	return group == "General" ? "Utilities" : group

/// Material subtypes share the same immutable entries, including inherited ingot matches.
/proc/station_recipe_index(obj/item/material, smithing)
	var/static/list/anvil_index = list()
	var/static/list/table_index = list()
	var/static/list/entries = list()
	var/static/list/blade_entries = list()
	var/list/index = smithing ? anvil_index : table_index
	var/list/matches = index[material.type]
	if(matches)
		return matches
	matches = list()
	var/blade = istype(material, /obj/item/blade)
	var/list/cache = blade ? blade_entries : entries
	var/list/templates = smithing ? GLOB.anvil_recipes : GLOB.artificer_recipes
	for(var/datum/recipe as anything in templates)
		if(smithing)
			var/datum/anvil_recipe/smith = recipe
			if(!(smith.req_bar && istype(material, smith.req_bar)) && !(smith.req_blade && istype(material, smith.req_blade)))
				continue
		else
			var/datum/artificer_recipe/art = recipe
			if(!art.required_item || !art.i_type || !art.name || !istype(material, art.required_item))
				continue
		if(!cache[recipe.type])
			cache[recipe.type] = new /datum/station_recipe(recipe, blade)
		matches["[recipe.type]"] = cache[recipe.type]
	index[material.type] = matches
	return matches

/// Each window belongs to one crafter and one exact workpiece, even on a shared station.
/mob/living/var/datum/tgui/station_menu

/mob/living/proc/open_station_crafting(obj/machinery/station, obj/item/material, hammer_strike = FALSE)
	if(!client)
		return
	// Keep the search, but use the latest input if the crafter switched to or from a hammer.
	var/datum/station_crafting/current = station_menu?.src_object
	if(current?.ui_host(src) == station)
		current.hammer_strike = hammer_strike
		return
	station_menu?.close()
	var/datum/station_crafting/picker = new(src, station, material)
	picker.hammer_strike = hammer_strike
	if(!length(picker.catalog))
		qdel(picker)
		return
	station_menu = new(src, picker, "StationCrafting", station.name)
	station_menu.window_key = "[REF(station)]-main"
	station_menu.set_autoupdate(FALSE)
	if(!station_menu.open())
		QDEL_NULL(station_menu)
		qdel(picker)

#define STATION_BATCH_SIZE 32

/datum/station_crafting
	var/mob/living/crafter
	var/datum/mind/original_mind
	var/obj/machinery/anvil/anvil
	var/obj/machinery/artificer_table/workbench
	var/obj/item/workpiece
	/// A second crafter can replace a recipe without moving the material.
	var/datum/original_recipe
	var/hammer_strike = FALSE
	var/recipe_base
	var/list/choices
	var/list/catalog = list()
	var/version
	var/session
	var/confirming = FALSE
	COOLDOWN_DECLARE(delivery_cooldown)

/datum/station_crafting/New(mob/living/user, obj/machinery/station, obj/item/material)
	crafter = user
	original_mind = user.mind
	workpiece = material
	if(istype(station, /obj/machinery/anvil))
		anvil = station
		original_recipe = material.GetComponent(/datum/component/forging)
		recipe_base = /datum/anvil_recipe
	else
		workbench = station
		original_recipe = material.artrecipe
		recipe_base = /datum/artificer_recipe
	choices = station_recipe_index(material, !!anvil)
	// Share a warm catalog only when the material and all recipe permissions match.
	var/list/permissions = list()
	for(var/path in choices)
		var/datum/station_recipe/entry = choices[path]
		if(entry.required_trait)
			if(!HAS_TRAIT(user, entry.required_trait))
				continue
			permissions[entry.required_trait] = TRUE
		catalog += list(entry.summary)
	var/static/next_session = 0
	session = ++next_session
	version = "[recipe_base]:[material.type]:[jointext(permissions, ",")]"

/datum/station_crafting/ui_host(mob/user)
	if(user != crafter || QDELETED(crafter) || user.mind != original_mind || QDELETED(workpiece))
		return null
	if(anvil && !QDELETED(anvil) && anvil.current_workpiece == workpiece && workpiece.loc == anvil && workpiece.GetComponent(/datum/component/forging) == original_recipe)
		return anvil
	if(workbench && !QDELETED(workbench) && workbench.material == workpiece && workpiece.loc == workbench && workpiece.artrecipe == original_recipe)
		return workbench
	return null

/datum/station_crafting/ui_status(mob/user, datum/ui_state/state)
	if(!ui_host(user))
		return UI_CLOSE
	return ..()

/datum/station_crafting/ui_close(mob/user)
	if(crafter?.station_menu?.src_object == src)
		crafter.station_menu = null

/datum/station_crafting/ui_assets(mob/user)
	return list(get_asset_datum(anvil ? /datum/asset/spritesheet/anvil_recipes : /datum/asset/spritesheet/artificer_recipes))

/datum/station_crafting/ui_static_data(mob/user)
	if(!ui_host(user))
		return list()
	var/datum/component/personal_crafting/crafting = crafter.craftingthing
	var/savefile/character = crafting?.crafting_pin_savefile(user)
	var/list/data = list(
		"material" = workpiece.name,
		"session" = session,
		"catalog_version" = version,
		"catalog_batches" = CEILING(length(catalog) / STATION_BATCH_SIZE, 1),
		"pins" = crafting?.crafting_pins(user, character, recipe_base),
		"can_pin" = crafting && !!original_mind,
		"can_save_pins" = !!character,
	)
	if(length(catalog) <= STATION_BATCH_SIZE)
		data["catalog_[version]_1"] = catalog
	return data

/datum/station_crafting/proc/can_select(datum/station_recipe/entry, datum/tgui/ui)
	if(QDELETED(ui) || ui.closing || ui.user != crafter || !crafter?.client || crafter.station_menu != ui)
		return FALSE
	var/obj/machinery/station = ui_host(crafter)
	if(!station || !crafter.Adjacent(station) || ui_status(crafter, ui.state) != UI_INTERACTIVE)
		return FALSE
	if(entry.required_trait && !HAS_TRAIT(crafter, entry.required_trait))
		return FALSE
	return !hammer_strike || istype(crafter.get_active_held_item(), /obj/item/rogueweapon/hammer)

/datum/station_crafting/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || confirming || params["session"] != session || !ui_host(ui.user) || crafter.station_menu != ui)
		return
	if(action == "load_catalog")
		if(params["version"] == version && COOLDOWN_FINISHED(src, delivery_cooldown))
			COOLDOWN_START(src, delivery_cooldown, 1 SECONDS)
			var/batch = 1
			for(var/first = 1 to length(catalog) step STATION_BATCH_SIZE)
				ui.send_update(list("catalog_[version]_[batch++]" = catalog.Copy(first, min(length(catalog) + 1, first + STATION_BATCH_SIZE))))
		return
	var/path = params["item"]
	if(!istext(path))
		return
	var/datum/station_recipe/entry = choices[path]
	if(!entry || (entry.required_trait && !HAS_TRAIT(crafter, entry.required_trait)))
		return
	switch(action)
		if("recipe_details")
			ui.send_update(list("detail:[version]:[path]" = entry.details))
		if("cycle_pin")
			var/datum/component/personal_crafting/crafting = crafter.craftingthing
			var/savefile/character = crafting?.crafting_pin_savefile(crafter)
			if(crafting?.cycle_crafting_pin(crafter, path, character, recipe_base))
				ui.send_update(list("pins" = crafting.crafting_pins(crafter, character, recipe_base)))
		if("choose_recipe")
			if(!can_select(entry, ui))
				ui.close()
				return
			confirming = TRUE
			if(anvil)
				choose_smithing(entry, ui)
			else
				choose_artificing(entry, ui)
			confirming = FALSE

/datum/station_crafting/proc/choose_artificing(datum/station_recipe/entry, datum/tgui/ui)
	var/datum/artificer_recipe/recipe = entry.template
	if(original_recipe)
		if(alert(crafter, "This item already has an active recipe ([workpiece.artrecipe.name]). Change to [recipe.name]?", "CHANGE RECIPE?", "CONFIRM", "CANCEL") != "CONFIRM")
			return
		if(!can_select(entry, ui) || QDELETED(original_recipe))
			return
		QDEL_NULL(workpiece.artrecipe)
	workpiece.artrecipe = new recipe.type(workpiece)
	ui.close()
	if(hammer_strike)
		workbench.hammer_material(crafter.get_active_held_item(), crafter)

/datum/station_crafting/proc/choose_smithing(datum/station_recipe/entry, datum/tgui/ui)
	var/datum/anvil_recipe/recipe = entry.template
	var/datum/component/forging/existing = original_recipe
	if(crafter.get_skill_level(recipe.appro_skill) < recipe.craftdiff)
		if(alert(crafter, "This recipe needs [SSskills.level_names_plain[recipe.craftdiff]] skill.", "IT'S TOO DIFFICULT!", "CONFIRM", "CANCEL") != "CONFIRM")
			return
		if(!can_select(entry, ui))
			return
	if(existing)
		if(alert(crafter, "This item already has an active recipe ([existing.current_recipe.name]). Change to [recipe.name]?", "CHANGE RECIPE?", "CONFIRM", "CANCEL") != "CONFIRM")
			return
		if(!can_select(entry, ui) || QDELETED(existing))
			return
		qdel(existing)
		var/datum/component/anvil_quenchable/quench = workpiece.GetComponent(/datum/component/anvil_quenchable)
		if(quench)
			qdel(quench)
	ui.close()
	anvil.start_recipe(recipe, crafter)

#undef STATION_BATCH_SIZE
