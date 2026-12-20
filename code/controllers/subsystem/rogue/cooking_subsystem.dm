SUBSYSTEM_DEF(cooking)
	name = "Cooking Controller"
	ss_flags = SS_NO_FIRE
	var/list/recipe_index = list() // Key: base_item path | Value: list of recipe datums
	/// Assembly recipes indexed by the concrete item types accepted as ingredients.
	var/list/ingredient_index = list()
	/// Assembly recipes that consume a measured amount of each reagent.
	var/list/reagent_ingredient_index = list()
	/// Instructions for combinations handled directly by item interactions.
	var/list/direct_ingredient_hints = list()
	/// First matching stew recipe for each concrete ingredient type.
	var/list/stew_index = list()
	/// Assembly recipes take priority over generated preparation pages; information only.
	var/list/result_index = list()
	/// Display-only preparation pages, deliberately excluded from recipe_index/get_recipe.
	var/list/preparation_recipes = list()

/datum/controller/subsystem/cooking/Initialize()
	init_recipes()
	init_stew_index()
	init_preparation_recipes()
	init_direct_ingredient_hints()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/cooking/proc/init_recipes()
	for(var/recipe_path in typesof(/datum/food_recipe) - /datum/food_recipe)
		var/datum/food_recipe/recipe = new recipe_path()
		if(!recipe.base_item || !length(recipe.ingredients))
			continue
		for(var/base_path in (islist(recipe.base_item) ? recipe.base_item : list(recipe.base_item)))
			LAZYADD(recipe_index[base_path], recipe)
		for(var/requirement in recipe.ingredients)
			if(ispath(requirement, /datum/reagent))
				if(!reagent_ingredient_index[requirement])
					reagent_ingredient_index[requirement] = list()
				reagent_ingredient_index[requirement] |= recipe
				continue
			for(var/option in (islist(requirement) ? requirement : list(requirement)))
				if(!ispath(option, /obj/item))
					continue
				for(var/ingredient_type in typesof(option))
					if(!ingredient_index[ingredient_type])
						ingredient_index[ingredient_type] = list()
					ingredient_index[ingredient_type] |= recipe
		if(recipe.result_type && !result_index[recipe.result_type])
			result_index[recipe.result_type] = recipe

/datum/controller/subsystem/cooking/proc/init_stew_index()
	// Keep the pot's first-match precedence, including subtype matches.
	for(var/datum/stew_recipe/recipe as anything in GLOB.stew_recipes)
		for(var/input in recipe.inputs)
			for(var/ingredient_type in typesof(input))
				if(!stew_index[ingredient_type])
					stew_index[ingredient_type] = recipe

/// Fat goes through the pot's rendering path before stew cooking is considered.
/datum/controller/subsystem/cooking/proc/get_stew_recipe(obj/item/ingredient)
	if(!ingredient)
		return null
	var/obj/item/reagent_containers/food/snacks/snack = ingredient
	if(istype(snack) && snack.fat_yield)
		return null
	return stew_index[ingredient.type]

/datum/controller/subsystem/cooking/proc/get_ingredient_examine(obj/item/ingredient, mob/user)
	var/list/hints
	var/list/uses
	var/ingredient_type = ingredient.type
	// Jackberries advertise the same preparations regardless of their hidden poison.
	if(ispath(ingredient_type, /obj/item/reagent_containers/food/snacks/grown/berries/rogue/poison))
		ingredient_type = /obj/item/reagent_containers/food/snacks/grown/berries/rogue
	for(var/datum/food_recipe/recipe as anything in ingredient_index[ingredient_type])
		var/list/matching_bases = list()
		for(var/atom/base_type as anything in (islist(recipe.base_item) ? recipe.base_item : list(recipe.base_item)))
			var/list/steps = list()
			for(var/i in 1 to length(recipe.ingredients))
				var/req = recipe.ingredients[i]
				if(ispath(req, /datum/reagent))
					continue
				var/matches_step = FALSE
				for(var/option in (islist(req) ? req : list(req)))
					if(ispath(ingredient_type, option))
						matches_step = TRUE
						break
				if(!matches_step)
					continue
				if(i == 1 && get_recipe_for_base(base_type, ingredient_type) != recipe)
					continue
				steps += "[i]"
			if(length(steps))
				matching_bases += "[html_encode(initial(base_type.name))] at [length(steps) == 1 ? "step" : "steps"] [steps.Join(", ")]"
		if(!length(matching_bases))
			continue
		LAZYADD(uses, "[recipe.get_examine_link()] (add to [matching_bases.Join(" or ")])")

	if(ingredient.reagents?.total_volume)
		var/show_reagents = ingredient.can_show_reagent_names(user)
		var/is_peppermill = istype(ingredient, /obj/item/reagent_containers/peppermill)
		for(var/datum/reagent/reagent as anything in (show_reagents || is_peppermill ? ingredient.reagents.reagent_list : null))
			var/reagent_type = reagent.type
			if(!show_reagents && reagent_type != /datum/reagent/consumable/blackpepper)
				continue
			var/list/recipes = reagent_ingredient_index[reagent_type]
			if(!length(recipes))
				continue
			var/volume = ingredient.reagents.get_reagent_amount(reagent_type)
			for(var/datum/food_recipe/recipe as anything in recipes)
				if(volume < recipe.ingredients[reagent_type])
					continue
				var/step = recipe.ingredients.Find(reagent_type)
				if(!step)
					continue
				var/list/base_names = list()
				for(var/atom/base as anything in (islist(recipe.base_item) ? recipe.base_item : list(recipe.base_item)))
					base_names |= html_encode(initial(base.name))
				LAZYADD(uses, "[recipe.get_examine_link()] (add [html_encode(recipe.step_label(step))] to [base_names.Join(" or ")] at step [step])")
	if(length(uses) == 1)
		LAZYADD(hints, span_smallnotice("Used in [uses[1]]."))
	else if(length(uses))
		LAZYADD(hints, "<details><summary>[span_smallnotice("Used in recipes")]</summary>[span_smallnotice(uses.Join("<br>"))]</details>")

	var/datum/stew_recipe/stew = get_stew_recipe(ingredient)
	if(stew)
		LAZYADD(hints, span_smallnotice("Add it to a pot of boiling water over a fire to make <b>[html_encode(stew.name)]</b>."))

	var/list/preparations = direct_ingredient_hints[ingredient_type]
	if(length(preparations) > 2)
		LAZYADD(hints, "<details><summary>[span_smallnotice("Direct preparations")]</summary>[span_smallnotice(preparations.Join("<br>"))]</details>")
	else if(length(preparations))
		LAZYADD(hints, span_smallnotice(preparations.Join("<br>")))
	return hints

/datum/controller/subsystem/cooking/proc/add_direct_ingredient_hint(list/ingredients, instruction)
	for(var/ingredient in ingredients)
		for(var/item_type in typesof(ingredient))
			if(!direct_ingredient_hints[item_type])
				direct_ingredient_hints[item_type] = list()
			direct_ingredient_hints[item_type] |= instruction

/// Returns the recipe that the ingredient starts on the base. When several fit, the one asking for the closest type wins.
/datum/controller/subsystem/cooking/proc/get_recipe(obj/item/base, obj/item/ingredient)
	return get_recipe_for_base(base.type, ingredient.type, ingredient.reagents)

/datum/controller/subsystem/cooking/proc/get_recipe_for_base(base_type, ingredient_type, datum/reagents/ingredient_reagents)
	if(!recipe_index[base_type])
		return null

	var/datum/food_recipe/best_recipe
	var/best_score = 0
	for(var/datum/food_recipe/recipe as anything in recipe_index[base_type])
		var/first_req = recipe.ingredients[1]
		var/score = 0
		if(ispath(first_req, /datum/reagent))
			var/amt = recipe.ingredients[first_req]
			if(ingredient_reagents?.has_reagent(first_req, amt))
				score = 1
		else
			for(var/option in (islist(first_req) ? first_req : list(first_req)))
				if(ispath(ingredient_type, option))
					score = max(score, length("[option]"))
		if(score > best_score)
			best_recipe = recipe
			best_score = score

	return best_recipe

/// Describe existing item transformations without adding any executable cooking recipes.
/datum/controller/subsystem/cooking/proc/init_preparation_recipes()
	for(var/obj/item/reagent_containers/food/snacks/source as anything in subtypesof(/obj/item/reagent_containers/food/snacks))
		if(is_abstract(source))
			continue
		var/baked = initial(source.cooked_type)
		var/fried = initial(source.fried_type)
		if(baked && baked == fried)
			add_preparation_recipe(source, baked, "Cook it in an oven or in a pan over a hearth.")
		else
			add_preparation_recipe(source, baked, "Bake it in an oven.")
			add_preparation_recipe(source, fried, "Fry it in a pan over a hearth.")
		add_preparation_recipe(source, initial(source.deep_fried_type), "Deep fry it in a pot of tallow over a hearth.")
		if(initial(source.slices_num) > 0)
			var/intent = initial(source.slice_bclass) == BCLASS_CHOP ? "CHOP" : "CUT"
			add_preparation_recipe(source, initial(source.slice_path), "Slice it on a table with a short blade using [intent] intent.", initial(source.slices_num))
		add_preparation_recipe(source, initial(source.dried_type), "Dry it on a drying rack.")
		add_preparation_recipe(source, initial(source.boiled_type), "Boil it in a pot of boiling water over a hearth or campfire.")
		add_preparation_recipe(source, initial(source.smoked_type), "Smoke it in a smoker.")

/datum/controller/subsystem/cooking/proc/add_preparation_recipe(source, result, instruction, amount = 1)
	if(!ispath(result, /obj/item/reagent_containers/food/snacks) || source == result || result_index[result])
		return
	var/datum/food_recipe/preparation/recipe = new
	var/atom/product = result
	recipe.name = initial(product.name)
	recipe.base_item = source
	recipe.result_type = result
	recipe.instruction = instruction
	recipe.result_amount = amount
	preparation_recipes += recipe
	result_index[result] = recipe

/datum/controller/subsystem/cooking/proc/init_direct_ingredient_hints()
	// These preparations use their item interactions instead of food recipe datums.
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/powder/salt), "On Hit intent, use it on a container with at least 15 drams of milk to make <b>salted milk</b> for butter or fresh cheese.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/butterslice), "Knead it into dough on a table to make <b>butter dough</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/butterslice), "Mix it with sugar on a table to make <b>frosting</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/sugar), "Mix it into a butter slice on a table to make <b>frosting</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/raisins), "Knead it into dough on a table to start <b>raisin bread</b>, or add it to sliced butter dough to prepare <b>biscuits</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/fruit/apple_sliced), "Knead it into dough on a table to start <b>apple bread</b>, or add it to tart dough to prepare an <b>apple tart</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/powder/flour), "Knead it into unfinished dough on a table to make <b>dough</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/butterdough), "Combine it with plain dough on a table to make <b>strudel dough</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/dough), "Combine it with a slice of dough on a table to make <b>strudel dough</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/doughslice), "Combine two slices on a table to make <b>dough</b>.")
	add_direct_ingredient_hint(list(/obj/item/clothing/neck/roguetown/psicross), "Press it into a slice of dough on a table to shape a <b>cross bun</b>.")
	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/grown/fruit/tomato,
		/obj/item/reagent_containers/food/snacks/grown/fruit/tomato_sliced,
	), "Add it to flat dough on a table to start a <b>tomatoplate</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/cheese), "Add it to a slice of dough to prepare a <b>cheese bun</b>, or to an unfinished tomatoplate to add <b>cheese</b>. Work on a table.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/cheese), "Pack it into cloth on a table to start a <b>cheese wheel</b>, then add more fresh cheese to fill it.")
	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/rogue/meat/sausage,
		/obj/item/reagent_containers/food/snacks/rogue/meat/fish,
		/obj/item/reagent_containers/food/snacks/rogue/truffles,
		/obj/item/reagent_containers/food/snacks/rogue/toxicshrooms,
		/obj/item/reagent_containers/food/snacks/grown/onion/rogue,
		/obj/item/reagent_containers/food/snacks/rogue/veg/onion_sliced,
		/obj/item/reagent_containers/food/snacks/grown/fruit/pear,
	), "Add it to an unfinished tomatoplate with cheese on a table as a <b>topping</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/egg), "Add it to butter dough on a table to make a <b>cake base</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/egg), "Crack it over a butter stick to start <b>squire's delight</b>, or over unfinished nitzel, schnitzel, tender frybird, or wiener nitzel before breading.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/butter), "Crack an egg over it to start <b>squire's delight</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/toastcrumbs), "Use it to bread egg-coated squire's delight, nitzel, schnitzel, tender frybird, or wiener nitzel before deep frying.")
	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/rogue/fruit/pumpkin_sliced,
		/obj/item/reagent_containers/food/snacks/rogue/preserved/pumpkin_mashed,
		/obj/item/reagent_containers/food/snacks/pumpkinspice,
	), "Add it to whole butter dough for <b>pumpkin loaf</b>, or sliced butter dough for <b>pumpkin balls</b>. Work on a table.")
	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/grown/fruit/pear,
		/obj/item/reagent_containers/food/snacks/grown/fruit/plum,
		/obj/item/reagent_containers/food/snacks/grown/fruit/lemon,
		/obj/item/reagent_containers/food/snacks/grown/fruit/tangerine,
		/obj/item/reagent_containers/food/snacks/grown/fruit/blackberry,
		/obj/item/reagent_containers/food/snacks/grown/fruit/raspberry,
		/obj/item/reagent_containers/food/snacks/grown/berries/rogue,
		/obj/item/reagent_containers/food/snacks/chocolate,
	), "Knead it into butter dough on a table to prepare a <b>flavored loaf</b>.")

	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/grown/fruit/tangerine,
		/obj/item/reagent_containers/food/snacks/grown/fruit/plum,
		/obj/item/reagent_containers/food/snacks/grown/fruit/blackberry,
		/obj/item/reagent_containers/food/snacks/grown/fruit/raspberry,
		/obj/item/reagent_containers/food/snacks/grown/fruit/strawberry,
		/obj/item/reagent_containers/food/snacks/grown/fruit/pear,
	), "Add it to tart dough on a table, then bake the <b>fruit tart</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/grown/apple), "Add it to strudel dough, then finish the filling with a rocknut before baking.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/grown/nut), "Add it to strudel dough after the apple to finish the filling before baking.")
	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/rogue/truffles,
		/obj/item/reagent_containers/food/snacks/rogue/meat/mince,
		/obj/item/reagent_containers/food/snacks/rogue/meat/crab,
		/obj/item/reagent_containers/food/snacks/grown/berries/rogue,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/rogue/veg/potato_sliced,
		/obj/item/reagent_containers/food/snacks/grown/cabbage/rogue,
	), "Add it to piedough to prepare a <b>handpie</b>.")
	add_direct_ingredient_hint(list(
		/obj/item/reagent_containers/food/snacks/rogue/meat/mince/fish,
		/obj/item/reagent_containers/food/snacks/rogue/meat/mince/beef,
		/obj/item/reagent_containers/food/snacks/rogue/meat/crab,
		/obj/item/reagent_containers/food/snacks/rogue/fruit/pumpkin_sliced,
		/obj/item/reagent_containers/food/snacks/rogue/preserved/pumpkin_mashed,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/berries/rogue,
		/obj/item/reagent_containers/food/snacks/rogue/veg/cabbage_sliced,
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/rogue/cheddarwedge,
		/obj/item/reagent_containers/food/snacks/rogue/cheese,
		/obj/item/reagent_containers/food/snacks/rogue/veg/potato_sliced,
		/obj/item/reagent_containers/food/snacks/rogue/meat/bacon,
		/obj/item/reagent_containers/food/snacks/rogue/meat/mince/poultry,
		/obj/item/reagent_containers/food/snacks/fat,
	), "Use it on a baked pie bottom when the filling calls for it, then seal the pie with piedough.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/meat/mince/spider), "A cook versed in Underdark cuisine can use it to fill a pie bottom for a <b>spider pie</b>.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/piedough), "Use it to seal a filled pie bottom before baking.")
	add_direct_ingredient_hint(list(/obj/item/reagent_containers/food/snacks/rogue/veg/garlick_clove), "Add it to fried volf on a table to make <b>garlick volf</b>.")
	add_direct_ingredient_hint(list(/obj/item/natural/cloth), "Use it on a bucket containing at least 5 drams of salted milk to strain <b>fresh cheese</b>.")
	add_direct_ingredient_hint(list(/obj/item/kitchen/spoon), "Use it to churn at least 15 drams of salted milk in a bucket into <b>butter</b>.")
	add_direct_ingredient_hint(list(/obj/item/kitchen/spoon), "Use it on butter dough or a slice of butter dough on a table to prepare <b>muffin dough</b> or <b>tart dough</b>.")
	add_direct_ingredient_hint(list(/obj/item/kitchen/rollingpin), "Roll out dough or a slice of butter dough on a table to make <b>flat dough</b> or <b>piedough</b>.")
