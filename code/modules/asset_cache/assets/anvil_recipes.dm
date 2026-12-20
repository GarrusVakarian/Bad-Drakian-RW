/datum/asset/spritesheet/anvil_recipes
	name = "anvil_recipes"

/datum/asset/spritesheet/anvil_recipes/create_spritesheets()
	for(var/datum/anvil_recipe/recipe as anything in GLOB.anvil_recipes)
		var/icon = recipe.created_item::icon
		var/icon_state = recipe.created_item::icon_state

		if(!icon || !icon_state)
			continue

		Insert("[sanitize_css_class_name("recipe_[REF(recipe)]")]", icon, icon_state)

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
			Insert(sanitize_css_class_name("recipe_[REF(recipe)]"), product::icon, state)
