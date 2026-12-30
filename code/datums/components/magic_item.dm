/datum/component/magic_item
	// Ignore further applications without initializing a second effect.
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	var/datum/magic_item/effect

/datum/component/magic_item/Initialize(datum/magic_item/magical_item_effect)
	if(!isitem(parent) || !istype(magical_item_effect))
		return COMPONENT_INCOMPATIBLE
	..()
	effect = magical_item_effect
	effect.on_apply(parent)
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/magic_item/proc/on_examine(atom/movable/source, mob/user, list/examine_list)
	if(effect.description)
		examine_list += span_info(effect.description)
