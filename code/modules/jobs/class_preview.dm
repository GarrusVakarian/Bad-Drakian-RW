// Read-only class information, adapted from Azure Peak #10335.
/datum/job/proc/open_class_preview(mob/user)
	if(!class_setup_examine || !user?.client)
		return
	for(var/datum/tgui/existing as anything in user.tgui_open_uis.Copy())
		if(istype(existing.src_object, /datum/class_preview))
			existing.close()
	var/datum/class_preview/preview = new(src)
	preview.ui_interact(user)

/datum/class_preview
	var/datum/job/job

/datum/class_preview/New(datum/job/role)
	job = role

/datum/class_preview/ui_state(mob/user)
	return GLOB.always_state

/datum/class_preview/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ClassPreview")
		ui.set_autoupdate(FALSE)
		if(!ui.open())
			qdel(ui)
			qdel(src)

/datum/class_preview/ui_close(mob/user)
	. = ..()
	qdel(src)

/datum/class_preview/ui_static_data(mob/user)
	var/menu_title = heir_display_label(job.title)
	var/list/role = list("title" = menu_title)
	var/list/classes = list()
	var/list/data = list("title" = menu_title, "job" = role, "classes" = classes)
	if(istype(job, /datum/job/roguetown/jester))
		role["obscured"] = "Come one, come all, where Psydon Lies!\nLet Xylix roll the dice,\nunto our untimely demise!\nAhahaha!"
		return data

	role["tutorial"] = job.tutorial
	role["stats"] = stats(job.job_stats)
	role["stat_ceilings"] = stats(job.stat_ceilings)
	var/list/role_traits = job.job_traits
	if(istype(job, /datum/job/roguetown/bandit))
		role_traits = role_traits | list(TRAIT_BANDITCAMP, TRAIT_SEEPRICES, TRAIT_COMMIE, TRAIT_OUTLAW)
	else if(istype(job, /datum/job/roguetown/assassin))
		role_traits = role_traits | list(TRAIT_NOSTINK, TRAIT_DECEIVING_MEEKNESS, TRAIT_PERFECT_TRACKER, TRAIT_LONGSTRIDER, TRAIT_MEDIUMARMOR, TRAIT_SLEUTH, TRAIT_LIGHT_STEP)
	if(job.preview_species)
		// Only cache the documented names, never players or species instances.
		var/static/list/species_traits = list()
		if(!species_traits[job.preview_species])
			var/datum/species/species = new job.preview_species
			var/list/documented = list()
			for(var/trait in species.inherent_traits)
				if(trait_description(trait))
					documented |= trait
			species_traits[job.preview_species] = documented
			qdel(species)
		role_traits = (role_traits || list()) | species_traits[job.preview_species]
	var/list/job_traits = traits(role_traits, job.outfit)
	// BD maneaters check ambushable() instead of Azure's Tough Cookie trait.
	if(job.preview_species == /datum/species/gnoll)
		job_traits += list(list("name" = "Tough Cookie", "desc" = "Maneaters cannot grab me."))
	role["traits"] = job_traits
	role["choices"] = choices(job.outfit)
	role["spells"] = spells(job.outfit)
	var/list/seen = list()
	for(var/path in job.get_all_subclass_types())
		var/datum/advclass/subclass = SSrole_class_handler.classes_by_type[path]
		if(!subclass?.name || seen[path])
			continue
		seen[path] = TRUE
		classes += list(class_details(subclass))
	return data

/datum/class_preview/proc/stats(list/values)
	. = list()
	for(var/stat in values)
		. += list(list("name" = capitalize(stat), "value" = values[stat]))

/datum/class_preview/proc/trait_description(trait)
	// These descriptions are registered before the corresponding macros are defined.
	switch(trait)
		if(TRAIT_IGNORESLOWDOWN)
			return GLOB.roguetraits[trait] || GLOB.roguetraits["TRAIT_IGNORESLOWDOWN"]
		if(TRAIT_IGNOREDAMAGESLOWDOWN)
			return GLOB.roguetraits[trait] || GLOB.roguetraits["TRAIT_IGNOREDAMAGESLOWDOWN"]
		if(TRAIT_WITCH)
			return trait
	return GLOB.roguetraits[trait]

/datum/class_preview/proc/traits(list/values, outfit_type)
	. = list()
	var/list/granted = outfit_traits(outfit_type)
	if(length(granted))
		values = granted | (values || list())
	for(var/trait in values)
		var/label = trait
		switch(trait)
			if(TRAIT_MASSIVE_PINTLE)
				label = "Massive Pintle"
			if(TRAIT_LICHLAIR)
				label = "Lich's Lair Access"
			if(TRAIT_BANDITCAMP)
				label = "Bandit Camp Access"
			if(TRAIT_WITCH)
				label = "Witch"
		. += list(list("name" = label, "desc" = trait_description(trait)))

/datum/class_preview/proc/class_details(datum/advclass/subclass)
	var/list/skills = list()
	for(var/datum/skill/skill as anything in subclass.subclass_skills)
		var/rank = min(subclass.subclass_skills[skill], SKILL_LEVEL_LEGENDARY)
		skills += list(list(
			"name" = initial(skill.name),
			"rank" = rank,
			"level" = SSskills.level_names_plain[rank],
			"combat" = ispath(skill, /datum/skill/combat),
		))
	var/list/languages = list()
	for(var/datum/language/language as anything in subclass.subclass_languages)
		languages += initial(language.name)
	var/list/virtues = list()
	for(var/datum/virtue/virtue as anything in subclass.subclass_virtues)
		virtues += initial(virtue.name)
	var/list/stashed = list()
	for(var/item_name in subclass.subclass_stashed_items)
		stashed += item_name
	return list(
		"id" = "[subclass.type]",
		"name" = subclass.name,
		"category" = istext(subclass.class_select_category) ? subclass.class_select_category : null,
		"tutorial" = subclass.get_tutorial(job.title),
		"slots" = subclass.maximum_possible_slots,
		"slots_taken" = subclass.total_slots_occupied,
		"stats" = stats(subclass.subclass_stats),
		"stat_ceilings" = stats(subclass.adv_stat_ceiling),
		"traits" = traits(subclass.get_info_traits(), subclass.outfit),
		"skills" = skills,
		"languages" = languages,
		"virtues" = virtues,
		"stashed_items" = stashed,
		"spellpoints" = subclass.subclass_spellpoints,
		"spells" = spells(subclass.outfit),
		"choices" = choices(subclass.outfit),
		"extra_context" = subclass.extra_context,
	)

/datum/class_preview/proc/choices(outfit_type)
	// Shared by all viewers. Only immutable choice labels and summaries belong here.
	var/static/list/menus_by_outfit = list()
	if(!outfit_type)
		return list()
	if(menus_by_outfit[outfit_type])
		return menus_by_outfit[outfit_type]
	. = list()
	var/list/menus = loadout_options(outfit_type)
	if(ispath(outfit_type, /datum/outfit/job/roguetown/bandit))
		menus = (menus || list()) + list("Bounty" = list("Accept a bounty" = TRAIT_KNOWNCRIMINAL, "Decline" = ""))
	for(var/label in menus)
		var/list/options = list()
		var/list/entries = menus[label]
		for(var/option in entries)
			options += list(list("name" = option, "summary" = entries[option]))
		. += list(list("name" = label, "options" = options))
	menus_by_outfit[outfit_type] = .

/datum/class_preview/proc/spells(outfit_type)
	. = list()
	for(var/obj/effect/proc_holder/spell/spell as anything in starting_spells(outfit_type))
		. += list(list("name" = initial(spell.name), "desc" = initial(spell.desc)))
