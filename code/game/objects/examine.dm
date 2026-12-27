/datum/examine_effect/proc/trigger(mob/user)
	return

/datum/examine_effect/proc/get_examine_line(mob/user)
	return

/obj/item/proc/quality_examine_suffix()
	if(!has_item_quality)
		return null
	var/qpct = round(ITEM_QUALITY_MULT(item_quality) * 100)
	var/word
	var/style = "info"
	switch(item_quality)
		if(ITEM_QUALITY_LOOTED)
			word = "scavenged"
			style = "warning"
		if(ITEM_QUALITY_RUINED)
			word = "ruined"
			style = "warning"
		if(ITEM_QUALITY_AWFUL)
			word = "awful"
			style = "warning"
		if(ITEM_QUALITY_CRUDE)
			word = "crude"
			style = "warning"
		if(ITEM_QUALITY_ROUGH)
			word = "rough"
		if(ITEM_QUALITY_STANDARD)
			word = "standard"
		if(ITEM_QUALITY_FINE)
			word = "fine"
		if(ITEM_QUALITY_FLAWLESS)
			word = "flawless"
			style = "green"
		if(ITEM_QUALITY_MASTERWORK)
			word = "masterwork"
			style = "green"
	if(!word)
		return null
	return list("text" = "Quality: <b>[capitalize(word)]</b> ([qpct]% value)", "style" = style)

/obj/proc/market_value_line(mob/user, simpleton_price = FALSE)
	var/exact_price = HAS_TRAIT(user, TRAIT_SEEPRICES) || simpleton_price || isobserver(user)
	var/estimate_price = HAS_TRAIT(user, TRAIT_SEEPRICES_SHITTY)
	// Extra market labels can give away a spiked drink even when the price is hidden.
	var/show_liquids = exact_price || estimate_price || (reagents?.total_volume && can_show_reagent_names(user))
	var/list/liquid_values = show_liquids ? navigator_liquid_values() : null
	var/derived_cat = length(liquid_values) ? GLOB.derived_categories?[type] : get_derived_category(type)
	var/display_cat = derived_cat
	var/obj/item/reagent_containers/glass/bottle/brewing_bottle/bottle = src
	var/brew_vessel = istype(bottle) || istype(src, /obj/structure/fermentation_keg)
	if(length(liquid_values) || derived_cat || (brew_vessel && show_liquids))
		var/bucket = (brew_vessel && !show_liquids) ? get_navigator_bucket_for_category(derived_cat) : get_navigator_bucket_for_item(src, derived_cat)
		if(bucket && !get_navigator_refusal_message(bucket))
			display_cat = bucket
			if(length(liquid_values))
				display_cat = jointext(liquid_values, " + ")
				var/unsealed = istype(bottle) && !bottle.sealed
				if(!unsealed && !(bucket in liquid_values) && (sellprice || GLOB.derived_sellprices?[type] || lookup_derived_subtype_price(type)))
					display_cat += " + [bucket] (container)"
	// Trade groups medium and heavy armor together. Show the wearable's actual class here.
	if(isclothing(src))
		var/obj/item/clothing/gear = src
		if(gear.armor_class > ARMOR_CLASS_NONE)
			display_cat = "[gear.get_armor_class_text()] Armor"
		else if(display_cat == NAVIGATOR_BUCKET_ARMOR_LIGHT || display_cat == NAVIGATOR_BUCKET_ARMOR_HEAVY)
			display_cat = "Unarmored"
	var/cat_tag = display_cat ? "<b>[display_cat]</b>" : ""

	var/value_line = "Value: Unknown"
	if(exact_price)
		var/appraised_value = appraise_price(liquid_values)
		if(appraised_value > 0)
			value_line = "Value: [appraised_value] mammon"
	else if(estimate_price)
		var/real_value = appraise_price(liquid_values)
		if(real_value > 0)
			var/static/fumbling_seed = text2num(GLOB.rogue_round_id)
			var/fumbled_value = max(1, round(real_value + (real_value * clamp(noise_hash(real_value, fumbling_seed) - 0.25, -0.25, 0.25)), 1))
			value_line = "Value: ~[fumbled_value] mammon (uncertain)"
	// Category always rides along with the value line.
	return span_info("[value_line][cat_tag ? " - [cat_tag]" : ""].")

/obj/item/examine(mob/user) //This might be spammy. Remove?
	. = ..()

	. += integrity_check()

	var/list/highlight_status = get_examine_highlight_status()
	if(highlight_status)
		var/highlight_description = get_examine_highlight_description(highlight_status, itis = TRUE, allcaps = FALSE)
		var/highlight_explanation = get_examine_highlight_explanation(highlight_status[1])
		. += span_info(SPAN_TOOLTIP_DANGEROUS_HTML(highlight_explanation, highlight_description))

	. += market_value_line(user, simpleton_price)

	var/list/quality_data = quality_examine_suffix()
	if(quality_data)
		switch(quality_data["style"])
			if("warning")
				. += span_warning("[quality_data["text"]].")
			if("green")
				. += span_green("[quality_data["text"]].")
			else
				. += span_info("[quality_data["text"]].")

	if(smeltresult)
		var/obj/item/smelted = smeltresult
		. += span_info("Smelts into [smelted.name].")

	if(nudist_approved)
		if(HAS_TRAIT(user, TRAIT_NUDE_SLEEPER))
			. += span_smallnotice("I can tolerate having this on when I sleep.")
		else if(HAS_TRAIT(user, TRAIT_NUDIST))
			. += span_smallnotice("I can tolerate wearing this.")


	var/list/seals = list()
	if(atc_sealed)
		seals += "ATC seal"
	if(unmintable)
		seals += "town-property stamp"
	if(length(seals))
		. += span_info("Marked with [english_list(seals)] - the navigator will not take it.")
	else if(was_crafted)
		. += span_info("It appears to be crafted by the hand of a local artisan.")
	else if(is_carved)
		. += span_info("It is a carved item.")
	for(var/datum/examine_effect/E in examine_effects)
		E.trigger(user)

/obj/item/proc/integrity_check(elaborate = FALSE)
	if(!max_integrity)
		return
	if(obj_integrity == max_integrity)
		return

	var/int_percent = round(((obj_integrity / max_integrity) * 100), 1)
	var/result

	if(obj_broken)
		return span_warning("It's broken.")
	switch(int_percent)
		if(1 to 15)
			result = span_warning("It's nearly broken.")
		if(16 to 30)
			result = span_warning("It's severely damaged.")
		if(31 to 80)
			result = span_warning("It's damaged.")
		if(80 to 99)
			result = span_warning("It's a little damaged.")
	return result

/obj/item/clothing/integrity_check(elaborate = FALSE)
	if(obj_broken)
		return span_warning("It's broken.")

	var/eff_maxint = max_integrity - (max_integrity * integrity_failure)
	var/eff_currint = max(obj_integrity - (max_integrity * integrity_failure), 0)
	var/ratio =	(eff_currint / eff_maxint)
	var/percent = round((ratio * 100), 1)
	var/result
	if(percent < 100)
		switch(percent)
			if(1 to 15)
				result = span_warning("It's nearly broken.")
			if(16 to 30)
				result = span_warning("It's severely damaged.")
			if(31 to 80)
				result = span_warning("It's damaged.")
			if(80 to 99)
				result = span_warning("It's a little damaged.")
	return result

