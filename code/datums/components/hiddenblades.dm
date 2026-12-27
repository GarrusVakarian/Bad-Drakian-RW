/datum/component/hidden_blades
	var/insert_sound
	var/deploy_sound
	var/blade_capacity = 2
	var/restrict_to_stakes = FALSE
	var/exclude_stakes = FALSE

/datum/component/hidden_blades/Initialize(insert_sound, deploy_sound, blade_capacity = 2, restrict_to_stakes = FALSE, exclude_stakes = FALSE)
	src.exclude_stakes = exclude_stakes
	if(!istype(parent, /obj/item/clothing/wrists))
		return COMPONENT_INCOMPATIBLE
	src.insert_sound = insert_sound
	src.deploy_sound = deploy_sound
	src.blade_capacity = blade_capacity
	src.restrict_to_stakes = restrict_to_stakes

/datum/component/hidden_blades/RegisterWithParent()
	RegisterSignal(parent, COMSIG_PARENT_ATTACKBY, PROC_REF(stow))
	RegisterSignal(parent, COMSIG_QDELETING, PROC_REF(drop_blades))

/datum/component/hidden_blades/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_PARENT_ATTACKBY, COMSIG_QDELETING))

/datum/component/hidden_blades/proc/stow(obj/item/clothing/wrists/bracer, obj/item/rogueweapon/huntingknife/blade, mob/living/carbon/user)
	SIGNAL_HANDLER
	if(!istype(blade) || !istype(user) || bracer.loc != user || !user.get_held_index_of_item(blade) || user.used_intent?.type != /datum/intent/use)
		return NONE
	if(restrict_to_stakes || exclude_stakes)
		var/is_stake = istype(blade, /obj/item/rogueweapon/huntingknife/idagger/stake) || istype(blade, /obj/item/rogueweapon/huntingknife/idagger/silver/stake)
		if((restrict_to_stakes && !is_stake) || (exclude_stakes && is_stake))
			return NONE
	if(length(bracer.contents) >= blade_capacity)
		to_chat(user, span_warning("My [bracer] is already full."))
		return COMPONENT_NO_AFTERATTACK
	if(bracer.obj_integrity <= 0)
		to_chat(user, span_warning("The concealment is jammed!"))
		return COMPONENT_NO_AFTERATTACK
	if(user.transferItemToLoc(blade, bracer))
		to_chat(user, span_notice("I quickly slot [blade] into [bracer]."))
		playsound(user, insert_sound, 35, TRUE)
	return COMPONENT_NO_AFTERATTACK

/datum/component/hidden_blades/proc/deploy(mob/living/carbon/user)
	var/obj/item/clothing/wrists/bracer = parent
	if(!istype(user) || bracer.loc != user || !length(bracer.contents))
		return FALSE
	if(bracer.obj_integrity <= 0)
		to_chat(user, span_warning("The concealment is jammed!"))
		return TRUE
	var/drawn = FALSE
	for(var/obj/item/rogueweapon/huntingknife/blade in bracer.contents.Copy())
		var/hand = user.active_hand_index
		if(!user.can_put_in_hand(blade, hand))
			hand = user.get_empty_held_index_for_side(LEFT_HANDS) || user.get_empty_held_index_for_side(RIGHT_HANDS)
		if(!hand || !user.put_in_hand(blade, hand))
			break
		drawn = TRUE
	if(drawn)
		user.visible_message(span_notice("[user] swiftly flicks their wrists."), span_notice("I flick my wrists to draw my concealed blades."))
		playsound(user, deploy_sound, 35, TRUE)
	else
		to_chat(user, span_warning("I need a free hand to deploy my blade!"))
	return TRUE

/datum/component/hidden_blades/proc/drop_blades(obj/item/clothing/wrists/bracer)
	SIGNAL_HANDLER
	var/turf/drop_turf = get_turf(bracer)
	if(!drop_turf)
		return
	for(var/obj/item/rogueweapon/huntingknife/blade in bracer.contents.Copy())
		blade.forceMove(drop_turf)
