/// Sheets can outlive a round and the autosmither creates separate instances of the same recipes.
/proc/station_recipe_icon_id(datum/recipe)
	return "recipe[replacetext("[recipe.type]", "/", "-")]"

/datum/asset/spritesheet/anvil_recipes
	name = "anvil_recipes"

/datum/asset/spritesheet/anvil_recipes/create_spritesheets()
	for(var/datum/anvil_recipe/recipe as anything in GLOB.anvil_recipes)
		var/icon = recipe.created_item::icon
		var/icon_state = recipe.created_item::icon_state

		if(!icon || !icon_state)
			continue

		Insert(station_recipe_icon_id(recipe), icon, icon_state)

/datum/asset/spritesheet/artificer_recipes
	name = "artificer_recipes"

/datum/asset/spritesheet/artificer_recipes/create_spritesheets()
	for(var/datum/artificer_recipe/recipe as anything in GLOB.artificer_recipes)
		var/atom/product = recipe.primary_output()
		if(!ispath(product, /atom) || !product::icon)
			continue
		// The packed stove has no icon state of its own in lighting.dmi.
		var/state = product == /obj/item/mobilestove ? "hobostove0" : product::icon_state
		if(state && icon_exists(product::icon, state))
			Insert(station_recipe_icon_id(recipe), product::icon, state)
