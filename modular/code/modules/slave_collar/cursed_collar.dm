/obj/item/clothing/neck/roguetown/cursed_collar
	name = "cursed collar"
	always_show_examine_link = FALSE
	desc = "A sinister looking collar with ruby studs. It seems to radiate a dark energy. \nLooks like you'd need someone else's help to take it off."
	// Credit regarding sprites to Necbro
	// https://github.com/StoneHedgeSS13/StoneHedge/commit/9ddc09d4cb91903beff6d523c91aef75312d5163
	icon = 'modular_stonehedge/icons/clothing/armor/neck.dmi'
	mob_overlay_icon = 'modular_stonehedge/icons/clothing/armor/onmob/neck.dmi'
	icon_state = "cursed_collar"
	item_state = "cursed_collar"
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_NECK
	allowed_race = COLLAR_RACES_TYPES
	body_parts_covered = NECK
	resistance_flags = INDESTRUCTIBLE
	leashable = TRUE
	nudist_approved = TRUE
	var/mob/living/carbon/human/victim = null
	var/datum/mind/collar_master = null
	var/silenced = FALSE
	var/applying = FALSE
	/// A body transfer uses inventory hooks without starting a new binding or releasing the old one.
	var/transferring_binding = FALSE
	var/transfer_speech_altered = FALSE
	var/transfer_clothing_forbidden = FALSE
	/// Invalidates a deferred binding prompt if the collar is equipped again.
	var/equip_generation = 0
	/// Round-persistent counter for non-self ejaculation events received by the current wearer.
	var/received_cum_count = 0

/obj/item/clothing/neck/roguetown/cursed_collar/show_examine_hover_tooltip()
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/get_hover_examine_html(mob/user, self_examine = FALSE)
	. = ..()
	if(received_cum_count > 0)
		var/tally_text = received_cum_count == 1 ? "1 tally mark" : "[received_cum_count] tally marks"
		var/tally_line = "<span class='notice'>[tally_text] are etched into the collar's metal surface.</span>"
		if(length(.))
			. += "<br>[tally_line]"
		else
			. = tally_line

/obj/item/clothing/neck/roguetown/cursed_collar/examine(mob/user)
	. = ..()
	if(received_cum_count > 0)
		var/tally_text = received_cum_count == 1 ? "1 tally mark" : "[received_cum_count] tally marks"
		. += span_notice("[tally_text] are etched into the collar's metal surface.")

/obj/item/clothing/neck/roguetown/cursed_collar/proc/record_nonself_ejaculation(mob/living/carbon/human/source, mob/living/carbon/human/wearer)
	if(!source || !wearer)
		return FALSE
	if(source == wearer)
		return FALSE
	if(loc != wearer)
		return FALSE
	var/added = max(1, get_tally_increment_for_source(source))
	received_cum_count += added
	var/tally_msg = added == 1 ? "A metal scraping sound is briefly heard, a tally mark suddenly appears on [wearer]'s collar." : "A metal scraping sound is briefly heard, [added] tally marks suddenly appear on [wearer]'s collar."
	for(var/mob/M in viewers(1, wearer))
		to_chat(M, span_notice(tally_msg))
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/proc/get_tally_increment_for_source(mob/living/carbon/human/source)
	return tally_increment_for_ejaculation_source(source)

/obj/item/clothing/neck/roguetown/cursed_collar/proc/reset_received_cum_count()
	received_cum_count = 0

/obj/item/clothing/neck/roguetown/cursed_collar/attack(mob/living/carbon/human/target, mob/living/user)
	if(!istype(target))
		return ..()

	apply_to(target, user)

/obj/item/clothing/neck/roguetown/cursed_collar/proc/can_bind_to(mob/living/carbon/human/target, datum/mind/master, mob/recipient)
	if(QDELETED(target) || target.stat == DEAD)
		return FALSE
	if(target.suspended_cursed_collar)
		to_chat(recipient, span_warning("[target] is already bound by a cursed collar."))
		return FALSE
	if(!target.client?.prefs?.cursed_collarable)
		to_chat(recipient, span_warning("[target] has cursed collars disabled in their prefs!"))
		return FALSE
	if(!target.mind || QDELETED(master))
		to_chat(recipient, span_warning("The collar rejects binding without a wearer and an imprinted master."))
		return FALSE
	if(target.mind == master)
		to_chat(recipient, span_warning("The collar rejects self-binding. It must be fastened by another master."))
		return FALSE

	var/obj/item/chastity/existing_chastity = target.chastity_device || target.suspended_chastity_device
	if(istype(existing_chastity) && existing_chastity.chastity_cursed)
		to_chat(recipient, span_warning("[target] is already bound by cursed chastity."))
		return FALSE
	var/datum/component/collar_master/owner = master.GetComponent(/datum/component/collar_master)
	if(owner && (target in owner.my_pets))
		to_chat(recipient, span_warning("[target] is already bound to this master."))
		return FALSE
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/proc/can_apply_to(mob/living/carbon/human/target, mob/living/user, datum/mind/master, via_strip_menu)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || loc != user || user.get_active_held_item() != src || !user.Adjacent(target) || user.incapacitated() || HAS_TRAIT(src, TRAIT_NODROP))
		return FALSE
	if(via_strip_menu && target.cmode && (target.mobility_flags & MOBILITY_STAND))
		to_chat(user, span_warning("I can't put the collar on them, they are too tense!"))
		return FALSE
	if(!can_bind_to(target, master, user))
		return FALSE
	if(target.get_item_by_slot(SLOT_NECK))
		to_chat(user, span_warning("[target] is already wearing something around their neck!"))
		return FALSE
	if(!mob_can_equip(target, user, SLOT_NECK, TRUE, TRUE))
		to_chat(user, span_warning("The collar doesn't fit around [target]'s neck!"))
		return FALSE
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/proc/apply_to(mob/living/carbon/human/target, mob/living/user, via_strip_menu = FALSE)
	// Using your own imprinted collar on yourself is an ordinary neck equip.
	if(collar_master && target == user && user?.mind == collar_master)
		if(applying || transferring_binding || loc != user || user.get_active_held_item() != src || user.incapacitated() || HAS_TRAIT(src, TRAIT_NODROP))
			return FALSE
		return user.equip_to_slot_if_possible(src, SLOT_NECK) && target.wear_neck == src

	var/datum/mind/master = collar_master ? collar_master : user?.mind
	if(applying || !can_apply_to(target, user, master, via_strip_menu))
		return FALSE

	var/surrender_mod = 1
	if(target.surrendering || target.compliance)
		surrender_mod = 0.5
	var/equip_time = via_strip_menu ? equip_delay_other : 5 SECONDS
	applying = TRUE
	finish_application(target, user, master, equip_time * surrender_mod, via_strip_menu)
	applying = FALSE
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/proc/finish_application(mob/living/carbon/human/target, mob/living/user, datum/mind/master, equip_time, via_strip_menu)
	if(!do_mob(user, target, equip_time) || !can_apply_to(target, user, master, via_strip_menu))
		return
	var/client/wearer_client = target.client
	var/datum/mind/wearer_mind = target.mind
	var/accepted = tgui_alert(target, "Submit to the collar's control?", "Cursed Collar", list("No", "Yes!")) == "Yes!"
	if(!can_apply_to(target, user, master, via_strip_menu) || target.client != wearer_client || target.mind != wearer_mind || (collar_master ? collar_master : user.mind) != master)
		return
	if(!accepted)
		user.visible_message(span_warning("[target] resists the collar's control."))
		to_chat(target, span_warning("Your defiant will prevents the collar from binding to you!"))
		return

	// The equip check above uses the actual applier. Transfer just as the strip menu does.
	if(SEND_SIGNAL(target, COMSIG_CARBON_COLLAR_BIND_ATTEMPT, master, src) & COMPONENT_COLLAR_BIND_BLOCK)
		to_chat(user, span_warning("The collar resists binding right now."))
		return
	if(!user.temporarilyRemoveItemFromInventory(src))
		return
	target.equip_to_slot(src, SLOT_NECK, TRUE)
	if(target.get_item_by_slot(SLOT_NECK) != src)
		if(loc == user)
			user.put_in_hands(src)
		to_chat(user, span_warning("You fail to lock the collar around [target]'s neck!"))
		return
	if(!bind_to(target, master))
		to_chat(user, span_warning("The collar fails to bind [target]."))
		target.dropItemToGround(src, force = TRUE)
		return

	playsound(loc, 'sound/foley/equip/equip_armor_plate.ogg', 30, TRUE, -2)
	log_combat(user, target, "tried to collar", addition="with [src]")

/obj/item/clothing/neck/roguetown/cursed_collar/proc/bind_to(mob/living/carbon/human/target, datum/mind/master)
	var/datum/component/collar_master/owner = master.GetComponent(/datum/component/collar_master)
	if(!owner)
		owner = master.AddComponent(/datum/component/collar_master)
	if(!owner || !owner.add_pet(target))
		return FALSE
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_ITEM_TRAIT)
	SEND_SIGNAL(target, COMSIG_CARBON_COLLAR_BOUND, master, src)
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/attack_self(mob/user)
	. = ..()
	var/datum/mind/imprinter = user?.mind
	if(applying || !imprinter)
		return
	if(tgui_alert(user, "Become the master of this collar?", "Cursed Collar", list("Yes", "No")) != "Yes")
		return
	if(QDELETED(src) || QDELETED(user) || applying || loc != user || user.get_active_held_item() != src || user.mind != imprinter)
		return
	var/datum/component/collar_master/CM = imprinter.GetComponent(/datum/component/collar_master)
	if(!CM)
		imprinter.AddComponent(/datum/component/collar_master)
	collar_master = imprinter
	to_chat(user, span_userdanger("You feel the collar being imprinted with your will."))


/obj/item/clothing/neck/roguetown/cursed_collar/can_fit_species(mob/living/carbon/human/wearer)
	if(transferring_binding && wearer.suspended_cursed_collar == src && istype(wearer, /mob/living/carbon/human/species/wildshape))
		return TRUE
	return ..()

/obj/item/clothing/neck/roguetown/cursed_collar/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot != SLOT_NECK)
		return

	equip_generation++
	if(applying || transferring_binding)
		return

	if(!collar_master)
		return

	if(user.mind == collar_master && user.wear_neck == src && !istype(user, /mob/living/carbon/human/dummy))
		collar_master = null
		return

	// Defer one tick so equip state is fully settled before prompt/lock logic.
	addtimer(CALLBACK(src, PROC_REF(handle_equip), user, equip_generation), 0.1 SECONDS)

/obj/item/clothing/neck/roguetown/cursed_collar/proc/handle_equip(mob/living/carbon/human/user, generation)
	if(QDELETED(user) || loc != user || user.wear_neck != src || generation != equip_generation || istype(user, /mob/living/carbon/human/dummy))
		return

	var/datum/mind/master = collar_master
	if(!can_bind_to(user, master, user))
		user.dropItemToGround(src, force = TRUE)
		return

	if(SEND_SIGNAL(user, COMSIG_CARBON_COLLAR_BIND_ATTEMPT, master, src) & COMPONENT_COLLAR_BIND_BLOCK)
		to_chat(user, span_warning("The collar resists binding right now."))
		user.dropItemToGround(src, force = TRUE)
		return

	var/client/wearer_client = user.client
	var/datum/mind/wearer_mind = user.mind
	var/accepted = tgui_alert(user, "Submit to the collar's control?", "Cursed Collar", list("No", "Yes!")) == "Yes!"
	if(QDELETED(src) || QDELETED(user) || loc != user || user.wear_neck != src || generation != equip_generation)
		return
	if(user.client != wearer_client || user.mind != wearer_mind || collar_master != master || !can_bind_to(user, master, user))
		user.dropItemToGround(src, force = TRUE)
		return
	if(!accepted)
		user.visible_message(span_warning("[user] resists the collar's control."))
		to_chat(user, span_warning("Your defiant will prevents the collar from binding to you!"))
		user.dropItemToGround(src, force = TRUE)
		return

	if(!bind_to(user, master))
		to_chat(user, span_warning("The collar fails to bind to you."))
		user.dropItemToGround(src, force = TRUE)
		return

	user.visible_message(span_warning("Cursed collar around [user]'s neck clicks shut!"), \
							span_userdanger("Cursed collar around your neck clicks shut!"))
	playsound(loc, 'sound/foley/equip/equip_armor_plate.ogg', 30, TRUE, -2)

/obj/item/clothing/neck/roguetown/cursed_collar/dropped(mob/living/carbon/human/user)
	. = ..()
	if(transferring_binding || !user || !HAS_TRAIT_FROM(src, TRAIT_NODROP, CURSED_ITEM_TRAIT))
		return
	transfer_speech_altered = FALSE
	transfer_clothing_forbidden = FALSE
	REMOVE_TRAIT(src, TRAIT_NODROP, CURSED_ITEM_TRAIT)
	SEND_SIGNAL(user, COMSIG_CARBON_LOSE_COLLAR)

	// Use the stored collar_master reference directly instead of iterating the entire global list.
	// This avoids an O(n) scan over all active masters on every collar drop.
	if(collar_master)
		var/datum/component/collar_master/CM = collar_master.GetComponent(/datum/component/collar_master)
		CM?.remove_pet(user)

/obj/item/clothing/neck/roguetown/cursed_collar/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(transferring_binding || loc == old_loc || !ishuman(old_loc))
		return
	var/mob/living/carbon/human/wearer = old_loc
	if(wearer.suspended_cursed_collar == src)
		wearer.suspended_cursed_collar = null
		dropped(wearer)

/obj/item/clothing/neck/roguetown/cursed_collar/Destroy()
	if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		if(wearer.suspended_cursed_collar == src)
			wearer.suspended_cursed_collar = null
			var/datum/component/collar_master/controller = collar_master?.GetComponent(/datum/component/collar_master)
			controller?.remove_pet(wearer)
	return ..()

/obj/item/clothing/neck/roguetown/cursed_collar/canStrip(mob/living/carbon/human/stripper, mob/living/carbon/human/owner)
	// Some strip call sites may not pass owner; infer from loc when possible.
	if(!owner && ishuman(loc))
		owner = loc

	if(stripper?.mind == collar_master)
		return TRUE

	return ..()

/mob/living/carbon/human
	/// The bound collar belongs to this body but cannot be worn in its neck slot.
	var/obj/item/clothing/neck/roguetown/cursed_collar/suspended_cursed_collar

/mob/living/carbon/human/proc/get_bound_cursed_collar()
	var/obj/item/clothing/neck/roguetown/cursed_collar/collar = suspended_cursed_collar || wear_neck
	if(istype(collar) && !QDELETED(collar) && collar.loc == src && HAS_TRAIT_FROM(collar, TRAIT_NODROP, CURSED_ITEM_TRAIT))
		return collar
	return null

/mob/living/carbon/human/proc/remove_worn_or_suspended_cursed_collar()
	var/obj/item/clothing/neck/roguetown/cursed_collar/collar = suspended_cursed_collar || wear_neck
	if(!istype(collar))
		return FALSE
	if(collar == suspended_cursed_collar)
		suspended_cursed_collar = null
		if(QDELETED(collar) || collar.loc != src)
			return FALSE
		collar.forceMove(drop_location())
		collar.dropped(src)
		return TRUE
	return dropItemToGround(collar, force = TRUE)

/mob/living/carbon/human/proc/transfer_cursed_collar_to(mob/living/carbon/human/recipient)
	var/obj/item/clothing/neck/roguetown/cursed_collar/collar = get_bound_cursed_collar()
	if(!collar || QDELETED(recipient) || recipient == src)
		return FALSE
	var/datum/component/collar_master/controller = collar.collar_master?.GetComponent(/datum/component/collar_master)
	var/datum/preferences/prefs = recipient.client?.prefs
	var/obj/item/chastity/device = recipient.chastity_device || recipient.suspended_chastity_device
	if(!controller || recipient.stat == DEAD || recipient.get_bound_cursed_collar() || device?.chastity_cursed || (prefs && !prefs.cursed_collarable))
		remove_worn_or_suspended_cursed_collar()
		return FALSE

	var/was_worn = wear_neck == collar
	if(was_worn)
		collar.transfer_speech_altered = (src in controller.speech_altered_pets)
		collar.transfer_clothing_forbidden = HAS_TRAIT_FROM(src, TRAIT_NUDIST, COLLAR_TRAIT)
	collar.equip_generation++
	collar.transferring_binding = TRUE
	if(was_worn)
		temporarilyRemoveItemFromInventory(collar, force = TRUE, idrop = FALSE)
	else
		suspended_cursed_collar = null
	controller.detach_pet_for_transfer(src)
	collar.forceMove(recipient)
	recipient.suspended_cursed_collar = collar
	controller.register_suspended_collar(recipient)
	collar.transferring_binding = FALSE
	recipient.try_resume_cursed_collar()
	return TRUE

/mob/living/carbon/human/proc/try_resume_cursed_collar()
	var/obj/item/clothing/neck/roguetown/cursed_collar/collar = suspended_cursed_collar
	if(QDELETED(src) || stat == DEAD || QDELETED(collar) || collar.loc != src || wear_neck)
		return FALSE
	var/obj/item/chastity/device = chastity_device || suspended_chastity_device
	if(device?.chastity_cursed)
		return FALSE
	var/datum/component/collar_master/controller = collar.collar_master?.GetComponent(/datum/component/collar_master)
	if(!controller || !(src in controller.suspended_collar_pets) || (src in controller.my_pets))
		return FALSE
	collar.transferring_binding = TRUE
	equip_to_slot_if_possible(collar, SLOT_NECK, disable_warning = TRUE)
	collar.transferring_binding = FALSE
	if(wear_neck != collar)
		return FALSE
	suspended_cursed_collar = null
	controller.detach_pet_for_transfer(src)
	controller.add_pet(src, stabilize = FALSE)
	if(collar.transfer_speech_altered)
		controller.speech_altered_pets |= src
	if(collar.transfer_clothing_forbidden)
		ADD_TRAIT(src, TRAIT_NUDIST, COLLAR_TRAIT)
	return TRUE

/obj/item/clothing/neck/roguetown/cursed_collar/doStrip(mob/living/carbon/human/stripper, mob/living/carbon/human/owner)
	if(!owner && ishuman(loc))
		owner = loc

	if(stripper?.mind == collar_master)
		return owner ? owner.dropItemToGround(src, force = TRUE) : FALSE

	return ..()
