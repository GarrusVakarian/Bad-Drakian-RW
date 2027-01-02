#ifdef MATURESERVER
/mob/living/carbon/human/MiddleClick(mob/user, params)
	..()
	if(!user)
		return
	var/obj/item/held_item = user.get_active_held_item()
	if(held_item && (user.zone_selected == BODY_ZONE_PRECISE_MOUTH))
		if(held_item.get_sharpness() && held_item.wlength == WLENGTH_SHORT)
			if(has_stubble)
				if(user == src)
					user.visible_message("<span class='danger'>[user] starts to shave [user.p_their()] stubble with [held_item].</span>")
				else
					user.visible_message("<span class='danger'>[user] starts to shave [src]'s stubble with [held_item].</span>")
				if(do_after(user, 50, needhand = 1, target = src))
					has_stubble = FALSE
					update_hair()
				else
					held_item.melee_attack_chain(user, src, params)
			else if(facial_hairstyle != "None")
				if(user == src)
					user.visible_message("<span class='danger'>[user] starts to shave [user.p_their()] facehairs with [held_item].</span>")
				else
					user.visible_message("<span class='danger'>[user] starts to shave [src]'s facehairs with [held_item].</span>")
				if(do_after(user, 50, needhand = 1, target = src))
					facial_hairstyle = "None"
					update_hair()
					record_round_statistic(STATS_BEARDS_SHAVED)
					if(dna?.species)
						if(dna.species.id == "dwarf")
							add_stress(/datum/stressevent/dwarfshaved)
				else
					held_item.melee_attack_chain(user, src, params)
		return
	if(get_num_arms(FALSE) < 1)
		return
	if(user == src && !held_item && user.zone_selected == BODY_ZONE_CHEST && remove_own_chest_piercings())
		return
	if(user.zone_selected == BODY_ZONE_PRECISE_GROIN)
		if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
			if(!underwear)
				modular_handle_chastity_middleclick_strip(user)
				return
			var/obj/item/undies = underwear
			src.visible_message(span_notice("[user] begins to take off [(src==user)?" ":"[src]'s"][undies]..."))
			if(do_after(user, 30, needhand = 1, target = src) && underwear == undies && !QDELETED(undies) && undies.loc == src && get_location_accessible(src, BODY_ZONE_PRECISE_GROIN))
				clear_worn_underwear(undies)
				undies.forceMove(get_turf(src))
				user.put_in_hands(undies)
			return
	if((user.zone_selected == BODY_ZONE_L_LEG) || (user.zone_selected == BODY_ZONE_R_LEG))
		if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
			if(!legwear_socks)
				return
			src.visible_message(span_notice("[user] begins to take off [(src==user)?" ":"[src]'s"][legwear_socks]..."))
			var/obj/item/legwears/legwears = legwear_socks
			if(do_after(user, 30, needhand = 1, target = src) && !QDELETED(legwears) && legwear_socks == legwears && legwears.loc == src)
				var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
				legwear_socks = null
				legwears.forceMove(get_turf(src))
				user.put_in_hands(legwears)
				chest?.remove_bodypart_feature(legwears.legwears_feature)
			return
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE))
		var/mob/living/livinguser = user
		user.visible_message(span_notice("[livinguser] is trying to mount [src]..."))
		if(!do_after(livinguser, 15, target = src))
			return
		if(!istype(livinguser))
			return
		if(livinguser.incapacitated())
			return
		if(livinguser.restrained())
			return
		if(livinguser.mobility_flags & (MOBILITY_MOVE|MOBILITY_STAND) != (MOBILITY_MOVE|MOBILITY_STAND))
			return
		if(!can_buckle)
			return
		if(buckled_mobs?.len)
			return
		if(!buckle_mob(user, TRUE, FALSE))
			return
		return TRUE
#endif

/mob/living/carbon/human/Initialize(mapload)
#ifdef MATURESERVER
	sexcon = new /datum/sex_controller(src)
#endif
	add_verb(src, /mob/living/proc/lay_down)
	RegisterSignal(src, list(SIGNAL_ADDTRAIT(TRAIT_PONYGIRL_RIDEABLE), SIGNAL_REMOVETRAIT(TRAIT_PONYGIRL_RIDEABLE)), PROC_REF(update_rider_steering_verb))
	update_rider_steering_verb()

	icon_state = ""		//Remove the inherent human icon that is visible on the map editor. We're rendering ourselves limb by limb, having it still be there results in a bug where the basic human icon appears below as south in all directions and generally looks nasty.

	//initialize limbs first
	create_bodyparts()

	setup_human_dna()

	if(dna.species)
		set_species(dna.species.type)

	//initialise organs
	create_internal_organs() //most of it is done in set_species now, this is only for parent call
	physiology = new()

	. = ..()

	RegisterSignal(src, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(clean_blood))
	RegisterSignal(src, SIGNAL_ADDTRAIT(TRAIT_KEENEARS), PROC_REF(on_keen_ears_trait_changed))
	RegisterSignal(src, SIGNAL_REMOVETRAIT(TRAIT_KEENEARS), PROC_REF(on_keen_ears_trait_changed))
	AddComponent(/datum/component/personal_crafting)
	AddComponent(/datum/component/footstep, footstep_type, 1, 2)
	GLOB.human_list += src
	update_tongue_noise_verbs()
	update_keen_ears_verb()

/mob/living/carbon/human/proc/on_keen_ears_trait_changed(datum/source, trait)
	SIGNAL_HANDLER
	update_keen_ears_verb()

/mob/living/carbon/human/proc/update_keen_ears_verb()
	var/verb_path = /mob/living/carbon/human/verb/toggle_keen_ears_ic
	remove_verb(src, verb_path)
	if(HAS_TRAIT(src, TRAIT_KEENEARS))
		add_verb(src, verb_path)

/mob/living/carbon/human/proc/toggle_keen_ears()
	if(!HAS_TRAIT(src, TRAIT_KEENEARS))
		to_chat(src, span_warning("I do not possess keen ears."))
		return FALSE
	keen_ears_disabled = !keen_ears_disabled
	if(keen_ears_disabled)
		to_chat(src, span_notice("Your keen ears are now dulled."))
	else
		to_chat(src, span_notice("Your keen ears are now sharp again."))
	return !keen_ears_disabled

/mob/living/carbon/human/verb/toggle_keen_ears_ic()
	set name = "Toggle Keen Ears"
	set category = "IC"
	toggle_keen_ears()

/mob/living/carbon/human/verb/relationship_board()
	set name = "Relationship Board"
	set category = "IC"
	if(!client)
		return
	if(!client.prefs.family_menu)
		client.prefs.family_menu = new(client.prefs)
	client.prefs.family_menu.show(src)

/mob/living/carbon/human/ZImpactDamage(turf/T, levels)
	var/obj/item/bodypart/affecting
	var/dam = levels * rand(10,50)
	add_stress(/datum/stressevent/felldown)
	record_round_statistic(STATS_MOAT_FALLERS, -1)
	record_round_statistic(STATS_ANKLES_BROKEN)
	var/chat_message
	switch(rand(1,4))
		if(1)
			affecting = get_bodypart(pick(BODY_ZONE_R_LEG, BODY_ZONE_L_LEG))
			chat_message = span_danger("I fall on my [affecting]!")
		if(2)
			affecting = get_bodypart(pick(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM))
			chat_message = span_danger("I fall on my arm!")
		if(3)
			affecting = get_bodypart(BODY_ZONE_CHEST)
			chat_message = span_danger("I fall flat! I'm winded!")
			emote("gasp")
			adjustOxyLoss(50)
		if(4)
			affecting = get_bodypart(BODY_ZONE_HEAD)
			chat_message = span_danger("I fall on my head!")
	if(affecting && apply_damage(dam, BRUTE, affecting, run_armor_check(affecting, "blunt", damage = dam)))
		update_damage_overlays()
		if(levels >= 1)
			//absurd damage to guarantee a crit
			affecting.try_crit(BCLASS_TWIST, 300)

	if(chat_message)
		to_chat(src, chat_message)

	AdjustKnockdown(levels * 15)

/mob/living/carbon/human/proc/setup_human_dna()
	//initialize dna. for spawned humans; overwritten by other code
	create_dna(src)
	randomize_human(src)
	dna.initialize_dna()

/mob/living/carbon/human/Destroy()
	LAZYREMOVE(GLOB.roleplay_ads, mobid)
	if(SScity_assembly?.is_alderman(src))
		var/departing_name = real_name
		var/departing_job = job
		SScity_assembly.demote_alderman("Alderman's mob was deleted")
		SScity_assembly.notify_alderman_lost_ref(departing_name, departing_job, "disconnected")
	QDEL_NULL(sexcon)
	QDEL_NULL(inspiration)
	STOP_PROCESSING(SShumannpc, src)
	QDEL_NULL(physiology)
	QDEL_NULL(sunder_light_obj)
	QDEL_NULL(devotion)
	GLOB.human_list -= src
	SSfamilytree.viable_spouses -= src
	if(current_fellowship)
		current_fellowship.remove_member(src, reason = FELLOWSHIP_REASON_DESTROYED)
		current_fellowship = null
	if(length(incoming_fellowship_invites))
		for(var/datum/weakref/W as anything in incoming_fellowship_invites)
			var/datum/fellowship/F = W.resolve()
			if(F)
				F.remove_pending_invite(real_name)
		incoming_fellowship_invites.Cut()
	. = ..()
	// after the parent chain, or damage overlay updates during it put us straight back in
	STOP_PROCESSING(SSdamoverlays, src)

/mob/living/carbon/human/get_stats_tab_items()
	. = ..()
	if(get_vampire_generation())
		. += "Vitae: [bloodpool]"

/mob/living/carbon/human/get_status_tab_items()
	. = ..()
	if(mind)
		if((mind.assigned_role == "Shepherd") || (mind.assigned_role == "Inquisitor"))
			. += "Confessions sent: [GLOB.confessors.len]"

/mob/living/carbon/human/show_inv(mob/user, refresh = FALSE)
	if(refresh)
		SStgui.update_uis(src)
	else
		ui_interact(user)

/mob/living/carbon/human/ui_status(mob/user, datum/ui_state/state)
	if(!user?.client || !in_range(src, user))
		return UI_CLOSE
	if(isobserver(user))
		return IsAdminGhost(user) ? UI_INTERACTIVE : UI_UPDATE
	if(!isliving(user))
		return UI_CLOSE
	return user.shared_ui_interaction(src)

/mob/living/carbon/human/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "CharacterStrip", "Character Strip")
		ui.open()

/// The displayed slots are also the allowlist used by the strip actions.
/mob/living/carbon/human/proc/strip_panel_equipment()
	var/static/list/equipment = list(
		"Head and neck" = list(
			list(SLOT_HEAD, "Head"),
			list(SLOT_WEAR_MASK, "Mask"),
			list(SLOT_MOUTH, "Mouth"),
			list(SLOT_NECK, "Neck"),
		),
		"Back" = list(
			list(SLOT_CLOAK, "Cloak"),
			list(SLOT_BACK_R, "Right back"),
			list(SLOT_BACK_L, "Left back"),
		),
		"Torso" = list(
			list(SLOT_ARMOR, "Armor"),
			list(SLOT_SHIRT, "Shirt"),
			list(SLOT_GLOVES, "Gloves"),
			list(SLOT_RING, "Ring"),
			list(SLOT_WRISTS, "Wrists"),
		),
		"Waist" = list(
			list(SLOT_BELT, "Belt"),
			list(SLOT_BELT_R, "Right hip"),
			list(SLOT_BELT_L, "Left hip"),
		),
		"Legs" = list(
			list(SLOT_PANTS, "Trousers"),
			list(SLOT_SHOES, "Boots"),
		),
	)
	return equipment

/mob/living/carbon/human/proc/strip_panel_row(slot, label, obj/item/item, obscured = FALSE, hand_index = 0)
	return list(
		"slot" = slot,
		"hand" = hand_index,
		"label" = label,
		"item" = (item && !obscured && !(item.item_flags & ABSTRACT)) ? "[item]" : null,
		"obscured" = obscured,
	)

/mob/living/carbon/human/ui_data(mob/user)
	var/list/groups = list()
	var/list/loot = list()
	var/list/data = list("target" = "[src]", "groups" = groups, "loot" = loot)
	if(is_unclaimed_corpse())
		loot += list(list("id" = LOOT_FILTER_ALL, "label" = "Loot Everything"))
		var/has_fabric = FALSE
		var/has_smelt = FALSE
		for(var/obj/item/item in (get_equipped_items(TRUE) | held_items))
			if((item.item_flags & ABSTRACT) || !item.canStrip(user, src))
				continue
			has_fabric ||= item.is_salvageable()
			has_smelt ||= item.is_smeltable()
			if(has_fabric && has_smelt)
				break
		if(has_fabric)
			loot += list(list("id" = LOOT_FILTER_FABRIC, "label" = "Loot Fabric"))
		if(has_smelt)
			loot += list(list("id" = LOOT_FILTER_SMELT, "label" = "Loot Smeltable"))

	var/list/restraints = list()
	if(handcuffed)
		restraints += list(strip_panel_row(SLOT_HANDCUFFED, "Hand restraints", handcuffed))
	if(legcuffed)
		restraints += list(strip_panel_row(SLOT_LEGCUFFED, "Leg restraints", legcuffed))
	if(length(restraints))
		groups += list(list("name" = "Restraints", "rows" = restraints))

	var/list/hands = list()
	for(var/index in 1 to length(held_items))
		hands += list(strip_panel_row(SLOT_HANDS, get_held_index_name(index), get_item_for_held_index(index), hand_index = index))
	groups += list(list("name" = "Hands", "rows" = hands))

	var/list/obscured = check_obscured_slots()
	var/list/equipment = strip_panel_equipment()
	for(var/group in equipment)
		var/list/rows = list()
		for(var/list/slot_spec as anything in equipment[group])
			var/slot = slot_spec[1]
			rows += list(strip_panel_row(slot, slot_spec[2], get_item_by_slot(slot), slot in obscured))
		groups += list(list("name" = group, "rows" = rows))
#ifdef MATURESERVER
	if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
		data["clothing"] = list(
			list("id" = "underwear", "label" = "Underwear", "status" = underwear ? "Remove" : "Nothing"),
			list("id" = "legwear", "label" = "Legwear", "status" = legwear_socks ? "Remove" : "Nothing"),
			list("id" = "chastity", "label" = "Chastity", "status" = chastity_device ? (HAS_TRAIT(src, TRAIT_CHASTITY_LOCKED) ? "Locked" : "Remove") : "Nothing"),
		)
#endif
	return data

/mob/living/carbon/human/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(!user?.canUseTopic(src, BE_CLOSE, NO_DEXTERITY))
		return FALSE
	switch(action)
		if("loot")
			var/filter = params["filter"]
			if(!(filter in list(LOOT_FILTER_ALL, LOOT_FILTER_FABRIC, LOOT_FILTER_SMELT)))
				return FALSE
			user.stripPanelUnequipAll(src, filter)
			return TRUE
		if("slot")
			return strip_panel_use_slot(user, params["slot"], params["hand"])
#ifdef MATURESERVER
		if("underwear")
			return strip_panel_remove_underwear(user)
		if("legwear")
			return strip_panel_remove_legwear(user)
		if("chastity")
			return modular_handle_chastitything(user)
#endif
	return FALSE

/mob/living/carbon/human/proc/strip_panel_use_slot(mob/user, slot, hand_index)
	if(!isnum(slot) || !isnum(hand_index))
		return FALSE
	var/obj/item/item
	var/where = slot
	if(slot == SLOT_HANDS)
		if(hand_index < 1 || hand_index > length(held_items) || round(hand_index) != hand_index)
			return FALSE
		item = get_item_for_held_index(hand_index)
		where = list(slot, hand_index)
	else
		if(hand_index || (slot in check_obscured_slots()))
			return FALSE
		var/list/equipment = strip_panel_equipment()
		var/allowed = slot == SLOT_HANDCUFFED || slot == SLOT_LEGCUFFED
		for(var/group in equipment)
			for(var/list/slot_spec as anything in equipment[group])
				if(slot == slot_spec[1])
					allowed = TRUE
					break
			if(allowed)
				break
		if(!allowed)
			return FALSE
		item = get_item_by_slot(slot)
		if(!item && (slot == SLOT_HANDCUFFED || slot == SLOT_LEGCUFFED))
			return FALSE
	if(item)
		if(item.item_flags & ABSTRACT)
			return FALSE
		user.stripPanelUnequip(item, src, where)
	else
		user.stripPanelEquip(null, src, where)
	return TRUE

/mob/living/carbon/human/proc/clear_worn_underwear(obj/item/item)
	if(underwear != item)
		return
	underwear = null
	if(istype(item, /obj/item/undies))
		var/obj/item/undies/garment = item
		var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
		chest?.remove_bodypart_feature(garment.undies_feature)
	queue_icon_update(PENDING_UPDATE_BODY)

/mob/living/carbon/human/proc/strip_panel_remove_underwear(mob/user)
	if(!get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, grabs = FALSE, skipundies = TRUE))
		to_chat(user, span_warning("I can't reach that! Something is covering it."))
		return FALSE
	if(!underwear)
		return FALSE
	var/obj/item/original = underwear
	user.visible_message(span_warning("[user] starts taking off [src]'s [underwear.name]."),span_warning("I start taking off [src]'s [underwear.name]..."))
	if(!do_after(user, 50, needhand = 1, target = src) || underwear != original || QDELETED(original) || original.loc != src)
		return FALSE
	var/turf/ground = get_turf(src)
	if(!ground || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERITY) || !get_location_accessible(src, BODY_ZONE_PRECISE_GROIN))
		return FALSE
	clear_worn_underwear(original)
	original.forceMove(ground)
	if(iscarbon(user))
		var/mob/living/carbon/stripper = user
		stripper.put_in_hands(original)
	return TRUE

/mob/living/carbon/human/proc/strip_panel_remove_legwear(mob/user)
	if(!get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, grabs = FALSE, skipundies = TRUE))
		to_chat(user, span_warning("I can't reach that! Something is covering it."))
		return FALSE
	if(!legwear_socks)
		return FALSE
	var/obj/item/legwears/original = legwear_socks
	user.visible_message(span_warning("[user] starts taking off [src]'s [legwear_socks.name]."),span_warning("I start taking off [src]'s [legwear_socks.name]..."))
	if(do_after(user, 50, needhand = 1, target = src) && legwear_socks == original && !QDELETED(original) && original.loc == src)
		var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
		legwear_socks = null
		chest?.remove_bodypart_feature(original.legwears_feature)
		original.forceMove(get_turf(src))
		if(iscarbon(user))
			var/mob/living/carbon/C = user
			C.put_in_hands(original)
		return TRUE
	return FALSE

// called when something steps onto a human
// this could be made more general, but for now just handle mulebot
/mob/living/carbon/human/Crossed(atom/movable/AM)
	. = ..()
	spreadFire(AM)

/mob/living/carbon/human/proc/canUseHUD()
	return (mobility_flags & MOBILITY_USE)

/mob/living/carbon/human/can_inject(mob/user, error_msg, target_zone, penetrate_thick = 0)
	. = 1 // Default to returning true.
	if(user && !target_zone)
		target_zone = user.zone_selected
	if(HAS_TRAIT(src, TRAIT_PIERCEIMMUNE))
		. = 0
	// If targeting the head, see if the head item is thin enough.
	// If targeting anything else, see if the wear suit is thin enough.
	if (!penetrate_thick)
		if(above_neck(target_zone))
			if(head && istype(head, /obj/item/clothing))
				var/obj/item/clothing/CH = head
				if (CH.clothing_flags & THICKMATERIAL)
					. = 0
		else
			if(wear_armor && istype(wear_armor, /obj/item/clothing))
				var/obj/item/clothing/CS = wear_armor
				if (CS.clothing_flags & THICKMATERIAL)
					. = 0
	if(!. && error_msg && user)
		// Might need re-wording.
		to_chat(user, span_alert("There is no exposed flesh or thin material [above_neck(target_zone) ? "on [p_their()] head" : "on [p_their()] body"]."))

//Used for new human mobs created by cloning/constructing/podding
/mob/living/carbon/human/proc/set_cloned_appearance()
	if(gender == MALE)
		facial_hairstyle = "Full Beard"
	else
		facial_hairstyle = "Shaved"
	hairstyle = pick("Bedhead", "Bedhead 2", "Bedhead 3")
	update_body()
	update_hair()

/mob/living/carbon/human/proc/do_cpr(mob/living/carbon/C)
	CHECK_DNA_AND_SPECIES(C)

	if(C.stat == DEAD || (HAS_TRAIT(C, TRAIT_FAKEDEATH)))
		to_chat(src, span_warning("[C.name] is dead!"))
		return
	if(is_mouth_covered())
		to_chat(src, span_warning("Remove your mask first!"))
		return 0
	if(C.is_mouth_covered())
		to_chat(src, span_warning("Remove [p_their()] mask first!"))
		return 0

	if(C.cpr_time < world.time + 30)
		visible_message(span_notice("[src] is trying to perform CPR on [C.name]!"), \
						span_notice("I try to perform CPR on [C.name]... Hold still!"))
		if(!do_mob(src, C))
			to_chat(src, span_warning("I fail to perform CPR on [C]!"))
			return 0

		var/they_breathe = !HAS_TRAIT(C, TRAIT_NOBREATH)
		var/they_lung = C.getorganslot(ORGAN_SLOT_LUNGS)

		if(C.health > C.crit_threshold)
			return

		src.visible_message(span_notice("[src] performs CPR on [C.name]!"), span_notice("I perform CPR on [C.name]."))
		C.cpr_time = world.time
		log_combat(src, C, "CPRed")

		if(they_breathe && they_lung)
			var/suff = min(C.getOxyLoss(), 7)
			C.adjustOxyLoss(-suff)
			C.updatehealth()
			to_chat(C, span_unconscious("I feel a breath of fresh air enter your lungs... It feels good..."))
		else if(they_breathe && !they_lung)
			to_chat(C, span_unconscious("I feel a breath of fresh air... but you don't feel any better..."))
		else
			to_chat(C, span_unconscious("I feel a breath of fresh air... which is a sensation you don't recognise..."))

/mob/living/carbon/human/cuff_resist(obj/item/I)
	if(..())
		dropItemToGround(I)

/mob/living/carbon/human/proc/clean_blood(datum/source, strength)
	if(strength < CLEAN_STRENGTH_BLOOD)
		return
	if(gloves)
		if(SEND_SIGNAL(gloves, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_STRENGTH_BLOOD))
			update_inv_gloves()
	else
		if(bloody_hands)
			bloody_hands = 0
			update_inv_gloves()

//Turns a mob black, flashes a skeleton overlay
//Just like a cartoon!
/mob/living/carbon/human/proc/electrocution_animation(anim_duration)
	//Handle mutant parts if possible
	if(dna && dna.species)
		add_atom_colour("#000000", TEMPORARY_COLOUR_PRIORITY)
		var/static/mutable_appearance/electrocution_skeleton_anim
		if(!electrocution_skeleton_anim)
			electrocution_skeleton_anim = mutable_appearance(icon, "electrocuted_base")
			electrocution_skeleton_anim.appearance_flags |= RESET_COLOR|KEEP_APART
		add_overlay(electrocution_skeleton_anim)
		addtimer(CALLBACK(src, PROC_REF(end_electrocution_animation), electrocution_skeleton_anim), anim_duration)

	else //or just do a generic animation
		flick_overlay_view(image(icon,src,"electrocuted_generic",ABOVE_MOB_LAYER), src, anim_duration)

/mob/living/carbon/human/proc/end_electrocution_animation(mutable_appearance/MA)
	remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, "#000000")
	cut_overlay(MA)

/mob/living/carbon/human/canUseTopic(atom/movable/M, be_close=FALSE, no_dexterity=FALSE, no_tk=FALSE)
	if(!(mobility_flags & MOBILITY_UI))
		to_chat(src, span_warning("I can't do that right now!"))
		return FALSE
	if(incapacitated())
		to_chat(src, span_warning("I can't do that right now!"))
		return FALSE
	if(be_close && !in_range(M, src))
		to_chat(src, span_warning("I am too far away!"))
		return FALSE
	return TRUE

/mob/living/carbon/human/resist_restraints()
	if(wear_armor && wear_armor.breakouttime)
		changeNext_move(CLICK_CD_BREAKOUT)
		last_special = world.time + CLICK_CD_BREAKOUT
		cuff_resist(wear_armor)
	else
		..()

/mob/living/carbon/human/replace_records_name(oldname,newname) // Only humans have records right now, move this up if changed.
	for(var/list/L in list(GLOB.data_core.general,GLOB.data_core.medical,GLOB.data_core.security,GLOB.data_core.locked))
		var/datum/data/record/R = find_record("name", oldname, L)
		if(R)
			R.fields["name"] = newname
	if(oldname != newname)
		rename_bounty_records(oldname, newname)

/mob/living/carbon/human/get_total_tint()
	if(isdullahan(src))
		var/datum/species/dullahan/species = dna.species
		var/obj/item/bodypart/head/dullahan/user_head = species.my_head
		if(species.headless && user_head)
			var/obj/item/organ/dullahan_vision/vision = getorganslot(ORGAN_SLOT_HUD)

			if(vision && vision.viewing_head && user_head.eyes)
				. = user_head.eyes.tint
				remove_client_colour(/datum/client_colour/monochrome/blind/dullahan)
				clear_fullscreen("dullahan_body_vision")
			else if(vision && !vision.viewing_head && user_head.eyes)
				. = user_head.eyes.tint
				add_client_colour(/datum/client_colour/monochrome/blind/dullahan)
				overlay_fullscreen("dullahan_body_vision", /atom/movable/screen/fullscreen/curse)
			else
				. = INFINITY
				remove_client_colour(/datum/client_colour/monochrome/blind)
				clear_fullscreen("dullahan_body_vision")
			return

	. = ..()
	if(glasses)
		. += glasses.tint

/mob/living/carbon/human/update_tod_hud()
	if(!client || !hud_used)
		return
	if(hud_used.clock)
		hud_used.clock.update_icon()

/mob/living/carbon/human/update_health_hud()
	if(!hud_used)
		return
	if(dna.species.update_health_hud())
		return
	else
		update_blood_hud()

/*		if(hud_used.healthdoll)
			hud_used.healthdoll.cut_overlays()
			if(stat != DEAD)
				hud_used.healthdoll.icon_state = "healthdoll_OVERLAY"
				for(var/X in bodyparts)
					var/obj/item/bodypart/BP = X
					var/damage = BP.burn_dam + BP.brute_dam
					var/comparison = (BP.max_damage/5)
					var/icon_num = 0
					if(damage)
						icon_num = 1
					if(damage > (comparison))
						icon_num = 2
					if(damage > (comparison*2))
						icon_num = 3
					if(damage > (comparison*3))
						icon_num = 4
					if(damage > (comparison*4))
						icon_num = 5
					if(hal_screwyhud == SCREWYHUD_HEALTHY)
						icon_num = 0
					if(icon_num)
						hud_used.healthdoll.add_overlay(mutable_appearance('icons/mob/screen_gen.dmi', "[BP.body_zone][icon_num]"))
				for(var/t in get_missing_limbs()) //Missing limbs
					hud_used.healthdoll.add_overlay(mutable_appearance('icons/mob/screen_gen.dmi', "[t]6"))
				for(var/t in get_disabled_limbs()) //Disabled limbs
					hud_used.healthdoll.add_overlay(mutable_appearance('icons/mob/screen_gen.dmi', "[t]7"))
			else
				hud_used.healthdoll.icon_state = "healthdoll_DEAD"*/
		. = update_stamina_hud() || update_energy_hud() || update_temperature_hud()


/mob/living/carbon/human/proc/update_temperature_hud()
	if(isnull(hud_used?.temperature) || stat == DEAD)
		return FALSE
	if(bodytemperature >= BODYTEMP_NORMAL_MIN && bodytemperature <= BODYTEMP_NORMAL_MAX)
		hud_used.temperature.icon_state = "tempnormal"
	else if(bodytemperature < BODYTEMP_NORMAL_MIN && bodytemperature >= BODYTEMP_COLD_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "tempcold"
	else if(bodytemperature < BODYTEMP_COLD_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "tempverycold"
	else if(bodytemperature >= BODYTEMP_NORMAL_MAX && bodytemperature <= BODYTEMP_HEAT_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "temphot"
	else if(bodytemperature > BODYTEMP_HEAT_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "tempveryhot"
	var/atom/movable/screen/temperature/tempicon = hud_used.temperature
	var/turf/open/floor/F = loc
	if(isfloorturf(F) && F.heat)
		if(!tempicon.heated_tile)
			tempicon.heated_tile = TRUE
			tempicon.add_overlay("tempheated")
	else if(tempicon.heated_tile)
		tempicon.heated_tile = FALSE
		tempicon.cut_overlay("tempheated")

/mob/living/carbon/human/update_stamina_hud()
	if(!hud_used || stat == DEAD || !hud_used.stamina)
		return FALSE
	var/ratio = max_stamina ? (1 - (stamina / max_stamina)) : 0
	hud_used.stamina.set_meter_fill(ratio, "stam100", "stam20", "stam10")
	return TRUE

/mob/living/carbon/human/update_energy_hud()
	if(!hud_used || stat == DEAD || !hud_used.energy)
		return FALSE
	var/ratio = max_energy ? (energy / max_energy) : 0
	hud_used.energy.set_meter_fill(ratio, "energy100", "energy20", "energy10")
	return TRUE

/mob/living/carbon/human/update_blood_hud()
	if(!hud_used?.bloods)
		return FALSE
	var/bloodloss = ((BLOOD_VOLUME_NORMAL - blood_volume) / BLOOD_VOLUME_NORMAL) * 100

	var/toxloss = getToxLoss()
	var/oxyloss = getOxyLoss()
	var/painpercent = get_complex_pain() / get_pain_threshold()
	painpercent = painpercent * 100

	var/usedloss = 0
	if(bloodloss > 0)
		usedloss = bloodloss

	var/toxoverlay = null
	var/oxyoverlay = null
	var/painoverlay = null
	if(usedloss <= 0)
		hud_used.bloods.icon_state = "dam0"
		if(toxloss > 0)
			switch(toxloss)
				if(1 to 20)
					toxoverlay = "toxloss20"
				if(21 to 49)
					toxoverlay = "toxloss40"
				if(50 to 79)
					toxoverlay = "toxloss60"
				if(80 to 99)
					toxoverlay = "toxloss80"
				if(100 to 999)
					toxoverlay = "toxloss100"

		if(oxyloss > 0)
			switch(oxyloss)
				if(1 to 20)
					oxyoverlay = "oxyloss20"
				if(21 to 49)
					oxyoverlay = "oxyloss40"
				if(50 to 79)
					oxyoverlay = "oxyloss60"
				if(80 to 99)
					oxyoverlay = "oxyloss80"
				if(100 to 999)
					oxyoverlay = "oxyloss100"
	else
		var/used = round(usedloss, 10)
		if(used <= 80)
			hud_used.bloods.icon_state = "dam[used]"
		else
			hud_used.bloods.icon_state = "damelse"
	if(painpercent > 0)
		if(painpercent < 30)
			painoverlay = "painloss20"
		else if(painpercent < 60)
			painoverlay = "painloss40"
		else if(painpercent < 80)
			painoverlay = "painloss60"
		else if(painpercent < 100)
			painoverlay = "painloss80"
		else
			painoverlay = "painloss100"
	var/atom/movable/screen/healths/blood/blood_hud = hud_used.bloods
	if(istype(blood_hud))
		blood_hud.update_indicator_states(toxoverlay, oxyoverlay, painoverlay)
	return TRUE

/mob/living/carbon/human/fully_heal(admin_revive = FALSE, break_restraints = FALSE)
	dna?.species.spec_fully_heal(src)
	if(admin_revive)
		// Restore the saved lower body before ordinary legs can replace it.
		if(isooze(src))
			regrow_missing_limb(BODY_ZONE_TAUR)
		regenerate_limbs()
		regenerate_organs()
	spill_embedded_objects()
	set_heartattack(FALSE)
	drunkenness = 0
	sunder_stacks = 0
	. = ..()
	mark_zone_selector_hud_dirty()

/mob/living/carbon/human/check_weakness(obj/item/weapon, mob/living/attacker)
	. = ..()
	if (dna && dna.species)
		. += dna.species.check_species_weakness(weapon, attacker)

/**
 * Whether this body is a temporary shell a player is piloting rather than their own.
 *
 * Currently the wildshape forms and werewolf. Both roots cover every shell and new forms are
 * subtypes, so they are caught without touching each species. The OOC card must never be captured
 * out of one or stamped onto one, see [/datum/mind/proc/transfer_to].
 */
/mob/living/carbon/human/proc/is_shapeshift_shell()
	return istype(src, /mob/living/carbon/human/species/lessershift) || istype(src, /mob/living/carbon/human/species/wildshape) || istype(src, /mob/living/carbon/human/species/werewolf)

/// The original character owns listings; temporary forms only borrow the connection.
/mob/living/carbon/human/proc/get_shapeshift_owner()
	RETURN_TYPE(/mob/living/carbon/human)
	if(QDELETED(src))
		return null
	if(!is_shapeshift_shell())
		return src
	var/mob/living/carbon/human/owner = src
	var/list/visited = list()
	while(owner.is_shapeshift_shell())
		if(owner in visited)
			return null
		visited += owner
		var/mob/living/carbon/human/original = owner.stored_mob
		if(!istype(original) || QDELETED(original) || original.loc != owner)
			return null
		owner = original
	return QDELETED(owner) ? null : owner

/// Resolve a stored character to its outermost form without trusting last_mind.
/mob/living/carbon/human/proc/get_shapeshift_actor()
	RETURN_TYPE(/mob/living/carbon/human)
	if(QDELETED(src))
		return null
	if(!ishuman(loc))
		return src
	var/mob/living/carbon/human/actor = src
	var/list/visited = list()
	while(ishuman(actor.loc))
		var/mob/living/carbon/human/shell = actor.loc
		if(!shell.is_shapeshift_shell() || shell.stored_mob != actor)
			break
		if(QDELETED(shell) || (shell in visited))
			return null
		visited += shell
		actor = shell
	return actor

/mob/living/carbon/human/is_literate()
	if(mind)
		if(get_skill_level(/datum/skill/misc/reading) > 0)
			return TRUE
		else
			return FALSE
	return TRUE

/mob/living/carbon/human/can_hold_items()
	return TRUE

/mob/living/carbon/human/vomit(lost_nutrition = 10, blood = 0, stun = 1, distance = 0, message = 1, toxic = 0)
	if(mind?.has_antag_datum(/datum/antagonist/skeleton)) // Skeletons don't have stomachs.
		return 0

	if(blood && (NOBLOOD in dna.species.species_traits) && !HAS_TRAIT(src, TRAIT_TOXINLOVER))
		if(message)
			visible_message(span_warning("[src] dry heaves!"), \
							span_danger("I try to throw up, but there's nothing in my stomach!"))
		if(stun)
			Immobilize(200)
		return 1
	..()

/mob/living/carbon/human/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION("", "---------")
	VV_DROPDOWN_OPTION(VV_HK_REAPPLY_PREFS, "Reapply Preferences")
	VV_DROPDOWN_OPTION(VV_HK_SET_SPECIES, "Set Species")
	VV_DROPDOWN_OPTION(VV_HK_PURGE_PARTOF_SLOT, "Purge Part of Slot")
	VV_DROPDOWN_OPTION(VV_HK_PURGE_SLOT, "Purge Slot")

/mob/living/carbon/human/vv_do_topic(list/href_list)
	. = ..()
	if(href_list[VV_HK_PURGE_PARTOF_SLOT])
		if(!check_rights(R_SPAWN))
			return
		if(!client || !client.prefs)
			return
		if(alert(usr,"This will irreversibly purge an INDIVIDUAL PORTION of this slot. Is this what you want?","DON'T FATFINGER THIS","PURGE","Nevermind") == "PURGE")
			if(alert(usr,"The next prompt will not have a Nevermind option. Are you sure you want this?","ITS NOT REVERSIBLE","Yes","Nevermind") == "Yes")
				var/choice = alert(usr,"What would you like to purge?","ITS TOO LATE NOW","Flavor","Notes","Extra")
				if(choice)
					var/datum/mind/purge_mind = mind || last_mind
					purge_mind?.player_card?.vv_purge(choice)
					switch(choice)
						if("Flavor")
							flavortext = null
							nsfwflavortext = null
							ooc_extra_img = null
							ooc_extra_img_link = null
							nsfw_ooc_extra_img = null
							nsfw_ooc_extra_img_link = null
							client.prefs?.flavortext = null
							client.prefs?.ooc_extra_img = null
							client.prefs?.ooc_extra_img_link = null
							client.prefs?.nsfw_ooc_extra_img = null
							client.prefs?.nsfw_ooc_extra_img_link = null
						if("Notes")
							ooc_notes = null
							erpprefs = null
							client.prefs?.ooc_notes = null
						if("Extra")
							ooc_extra = null
							song_artist = null
							song_title = null
							client.prefs?.song_artist = null
							client.prefs?.song_title = null
							client.prefs?.ooc_extra = null
							img_gallery = list()
							nsfw_img_gallery = list()
							client.prefs?.img_gallery = list()
							client.prefs?.nsfw_img_gallery = list()
							client.prefs?.blocked_links = list()
						else
							return
					client.prefs?.save_preferences()
					client.prefs?.save_character()
					client.prefs?.refresh_character_gallery()

	if(href_list[VV_HK_PURGE_SLOT])
		if(!check_rights(R_SPAWN))
			return
		if(!client || !client.prefs)
			return
		if(alert(usr,"This will irreversibly purge this ENTIRE character's slot (OOC, FT, OOC Ex.)","PURGE","PURGE","Nevermind") == "PURGE")
			if(alert(usr,"This cannot be undone. Are you sure?","DON'T FATFINGER THIS","Yes","No") == "Yes")
				var/datum/mind/purge_mind = mind || last_mind
				purge_mind?.player_card?.vv_purge("All")
				flavortext = null
				nsfwflavortext = null
				ooc_extra_img = null
				ooc_extra_img_link = null
				nsfw_ooc_extra_img = null
				nsfw_ooc_extra_img_link = null
				erpprefs = null
				ooc_notes = null
				ooc_extra = null
				song_artist = null
				song_title = null
				img_gallery = list()
				nsfw_img_gallery = list()
				if(client)
					client.prefs?.flavortext = null
					client.prefs?.nsfwflavortext = null
					client.prefs?.ooc_extra_img = null
					client.prefs?.ooc_extra_img_link = null
					client.prefs?.nsfw_ooc_extra_img = null
					client.prefs?.nsfw_ooc_extra_img_link = null
					client.prefs?.erpprefs = null
					client.prefs?.ooc_notes = null
					client.prefs?.ooc_extra = null
					client.prefs?.song_artist = null
					client.prefs?.song_title = null
					client.prefs?.img_gallery = list()
					client.prefs?.nsfw_img_gallery = list()
					client.prefs?.blocked_links = list()
					client.prefs?.save_preferences()
					client.prefs?.save_character()
					client.prefs?.refresh_character_gallery()
					to_chat(usr, span_warn("Slot purged successfully."))
				else
					to_chat(usr, span_warn("Slot purged partially. (Client inaccessible -- likely disconnected)"))
	if(href_list[VV_HK_REAPPLY_PREFS])
		if(!check_rights(R_SPAWN))
			return
		admin_pref_refresh(usr)
	if(href_list[VV_HK_SET_SPECIES])
		if(!check_rights(R_SPAWN))
			return
		var/result = input(usr, "Please choose a new species","Species") as null|anything in GLOB.species_list
		if(result)
			var/newtype = GLOB.species_list[result]
			admin_ticket_log("[key_name_admin(usr)] has modified the bodyparts of [src] to [result]")
			set_species(newtype)

/mob/living/carbon/human/MouseDrop_T(atom/dragged, mob/living/user)
	if(isseelie(dragged) && !HAS_TRAIT(src, TRAIT_TINY) && istype(user.rmb_intent, /datum/rmb_intent/weak))
		var/mob/living/carbon/seelie_target = dragged
		if(can_piggyback(seelie_target))
			shoulder_ride(seelie_target)
			return TRUE
	if(istype(dragged, /mob/living))
		var/mob/living/target = dragged
		if(pulling == target && stat == CONSCIOUS)
			//If they dragged themselves and we're currently aggressively grabbing them try to piggyback (not on cmode)
			if(user == target && can_piggyback(target))
				if(cmode)
					to_chat(target, span_warning("[src] won't let you on!"))
					return FALSE
				piggyback(target)
				return TRUE
			//If you dragged them to you and you're aggressively grabbing try to carry them
			else if(user != target && can_be_firemanned(target))
				var/obj/G = get_active_held_item()
				if(G)
					if(istype(G, /obj/item/grabbing))
						fireman_carry(target)
						return TRUE
	else if(istype(dragged, /obj/item/bodypart/head/dullahan/))
		var/obj/item/bodypart/head/dullahan/item_head = dragged
		item_head.show_inv(user)
	. = ..()

// Ported from Ochre-Valley/Ochre-Valley, commit 51a4619418957b818b2b64dd3f7cf63a0f2778e8.
/mob/living/carbon/human/RightMouseDrop_T(atom/dragged, mob/living/user)
	var/mob/living/carbon/target = dragged
	if(!istype(target) || target == src || !isliving(user) || (user != src && user != target))
		return ..()
	if(user.get_active_held_item() || stat != CONSCIOUS || !can_piggyback(target))
		return ..()
	if(!Adjacent(target) || incapacitated(FALSE, TRUE) || target.incapacitated(FALSE, TRUE))
		return TRUE

	if(user == target)
		to_chat(user, span_notice("You request a piggyback ride from [src]..."))
		if(tgui_alert(src, "[user.name] is requesting a piggyback ride.", "Piggyback Ride", list("Yes, let them on", "No")) != "Yes, let them on")
			to_chat(user, span_warning("[src] has denied you a piggyback ride!"))
			return TRUE
	else
		to_chat(src, span_notice("You offer a piggyback ride to [target]..."))
		if(tgui_alert(target, "[src.name] is offering to give you a piggyback ride.", "Piggyback Ride", list("Yes, get on", "No")) != "Yes, get on")
			to_chat(src, span_warning("[target] has denied your piggyback ride!"))
			return TRUE

	// The other player may have moved or changed state while the prompt was open.
	if(QDELETED(src) || QDELETED(target) || !Adjacent(target) || stat != CONSCIOUS || !can_piggyback(target))
		return TRUE
	if(user.get_active_held_item() || incapacitated(FALSE, TRUE) || target.incapacitated(FALSE, TRUE))
		return TRUE
	piggyback(target)
	return TRUE

/mob/living/carbon/human/proc/shoulder_ride(mob/living/carbon/target)
	buckle_mob(target, TRUE, TRUE)
	visible_message(span_notice("[target] gently sits on [src]'s shoulder."))

//src is the user that will be carrying, target is the mob to be carried
/mob/living/carbon/human/proc/can_piggyback(mob/living/carbon/target)
	return (istype(target) && target.stat == CONSCIOUS && !cmode && !target.cmode && Adjacent(target))

/mob/living/carbon/human/proc/can_be_firemanned(mob/living/carbon/target)
	return (ishuman(target) && !(target.mobility_flags & MOBILITY_STAND))

/mob/living/carbon/human/get_mob_buckling_height(mob/seat)
	if(istype(seat, /mob/living/simple_animal))
		var/mob/living/simple_animal/animal_mount = seat
		if(animal_mount.GetComponent(/datum/component/riding))
			return 0
	return ..()

/mob/living/carbon/human/proc/fireman_carry(mob/living/carbon/target)
	var/carrydelay = 50 //if you have latex you are faster at grabbing

	if(HAS_TRAIT(src, TRAIT_TINY))
		to_chat(src, span_warning("I'm too small to carry [target]."))
		return

	var/backnotshoulder = FALSE
	if(r_grab && l_grab)
		if(r_grab.grabbed == target)
			if(l_grab.grabbed == target)
				backnotshoulder = TRUE

	if(can_be_firemanned(target) && !incapacitated(FALSE, TRUE))
		if(backnotshoulder)
			visible_message(span_notice("[src] starts lifting [target] onto their back..."))
		else
			visible_message(span_notice("[src] starts lifting [target] onto their shoulder..."))
		if(do_after(src, carrydelay, TRUE, target))
			//Second check to make sure they're still valid to be carried
			if(can_be_firemanned(target) && !incapacitated(FALSE, TRUE))
				buckle_mob(target, TRUE, TRUE, 90, 0, 0)
				return
	to_chat(src, span_warning("I fail to carry [target]."))

/mob/living/carbon/human/proc/piggyback(mob/living/carbon/target)
	if(can_piggyback(target))
		visible_message(span_notice("[target] starts to climb onto [src]..."))
		if(do_after(target, 15, target = src))
			if(can_piggyback(target))
				if(target.incapacitated(FALSE, TRUE) || incapacitated(FALSE, TRUE))
					to_chat(target, span_warning("I can't piggyback ride [src]."))
					return
				if(buckle_mob(target, TRUE, TRUE, FALSE, 0, 0))
					var/datum/component/riding/human/riding = GetComponent(/datum/component/riding/human)
					riding.start_piggyback(target)
	else
		to_chat(target, span_warning("I can't piggyback ride [src]."))

/mob/living/carbon/human/buckle_mob(mob/living/target, force = FALSE, check_loc = TRUE, lying_buckle = FALSE, hands_needed = 0, target_hands_needed = 0)
	if(!force)//humans are only meant to be ridden through piggybacking and special cases
		return
	if(!is_type_in_typecache(target, can_ride_typecache))
		target.visible_message(span_warning("[target] really can't seem to mount [src]..."))
		return
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE) && (IsKnockdown() || IsParalyzed() || IsUnconscious() || stat != CONSCIOUS))
		return FALSE
	buckle_lying = lying_buckle
	var/datum/component/riding/human/riding_datum = LoadComponent(/datum/component/riding/human)
	if(target_hands_needed)
		riding_datum.ride_check_rider_restrained = TRUE
	if(buckled_mobs && ((target in buckled_mobs) || (buckled_mobs.len >= max_buckled_mobs)) || buckled)
		return
	var/equipped_hands_self
	var/equipped_hands_target
	if(hands_needed)
		equipped_hands_self = riding_datum.equip_buckle_inhands(src, hands_needed, target)
	if(target_hands_needed)
		equipped_hands_target = riding_datum.equip_buckle_inhands(target, target_hands_needed)

	if(hands_needed || target_hands_needed)
		if(hands_needed && !equipped_hands_self)
			src.visible_message(span_warning("[src] can't get a grip on [target] because their hands are full!"),
				span_warning("I can't get a grip on [target] because your hands are full!"))
			return
		else if(target_hands_needed && !equipped_hands_target)
			target.visible_message(span_warning("[target] can't get a grip on [src] because their hands are full!"),
				span_warning("I can't get a grip on [src] because your hands are full!"))
			return

	//stop_pulling()
	riding_datum.handle_vehicle_layer()
	. = ..(target, force, check_loc)
	if(. && lying_buckle == 90)
		riding_datum.shoulder_passenger = target
		if(pulling == target)
			update_grab_movespeed()
			update_pull_movespeed()

/mob/living/carbon/human/proc/is_shove_knockdown_blocked() //If you want to add more things that block shove knockdown, extend this
	var/list/body_parts = list(head, wear_mask, wear_armor, wear_pants, back, gloves, shoes, belt, s_store, glasses, ears, wear_ring) //Everything but pockets. Pockets are l_store and r_store. (if pockets were allowed, putting something armored, gloves or hats for example, would double up on the armor)
	for(var/bp in body_parts)
		if(istype(bp, /obj/item/clothing))
			var/obj/item/clothing/C = bp
			if(C.clothing_flags & BLOCKS_SHOVE_KNOCKDOWN)
				return TRUE
	return FALSE

/mob/living/carbon/human/proc/clear_shove_slowdown()
	remove_movespeed_modifier(MOVESPEED_ID_SHOVE)
	var/active_item = get_active_held_item()
	if(is_type_in_typecache(active_item, GLOB.shove_disarming_types))
		visible_message(span_warning("[src.name] regains their grip on \the [active_item]!"), span_warning("I regain your grip on \the [active_item]"), null, COMBAT_MESSAGE_RANGE)

/mob/living/carbon/human/do_after_coefficent()
	. = ..()
	. *= physiology.do_after_speed

/mob/living/carbon/human/adjustOxyLoss(amount, updating_health = TRUE, forced = FALSE)
	. = ..()
	if(. && amount < 0 && !updating_health)
		clear_ended_panel_oxygen_crit()

/mob/living/carbon/human/setOxyLoss(amount, updating_health = TRUE, forced = FALSE)
	. = ..()
	if(!updating_health)
		clear_ended_panel_oxygen_crit()

/mob/living/carbon/human/updatehealth()
	. = ..()
	clear_ended_panel_oxygen_crit()
	if(wings_held_open)
		var/current_damage = get_wing_pose_damage()
		if(current_damage > held_wing_damage)
			set_wings_held_open(FALSE)
		else
			held_wing_damage = current_damage
	dna?.species.spec_updatehealth(src)
	if(HAS_TRAIT(src, TRAIT_IGNOREDAMAGESLOWDOWN))
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING)
		return
	var/health_deficiency = max((maxHealth - health), 0)
	if(health_deficiency >= 80)
		add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, override = TRUE, multiplicative_slowdown = (health_deficiency / 75), blacklisted_movetypes = FLOATING|FLYING)
		add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING, override = TRUE, multiplicative_slowdown = (health_deficiency / 25), movetypes = FLOATING)
	else
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING)

/mob/living/carbon/human/adjust_nutrition(change) //Honestly FUCK the oldcoders for putting nutrition on /mob someone else can move it up because holy hell I'd have to fix SO many typechecks
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		remove_status_effect(/datum/status_effect/debuff/hungryt1)
		remove_status_effect(/datum/status_effect/debuff/hungryt2)
		remove_status_effect(/datum/status_effect/debuff/hungryt3)
		return FALSE
	return ..()

/mob/living/carbon/human/set_nutrition(change) //Seriously fuck you oldcoders.
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		return FALSE
	return ..()

/mob/living/carbon/human/adjust_hydration(change)
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		remove_status_effect(/datum/status_effect/debuff/thirstyt1)
		remove_status_effect(/datum/status_effect/debuff/thirstyt2)
		remove_status_effect(/datum/status_effect/debuff/thirstyt3)
		return FALSE
	return ..()

/mob/living/carbon/human/set_hydration(change)
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		return FALSE
	return ..()

/// copies the physical cosmetic features of another human mob.
/mob/living/carbon/human/proc/copy_physical_features(mob/living/carbon/human/target)
	if(!istype(target))
		return

	icon = target.icon

	copy_bodyparts(target)

	target.dna.transfer_identity(src)

	updateappearance(mutcolor_update = TRUE)

	job = target.job // NOT assigned_role
	faction = target.faction
	deathsound = target.deathsound
	gender = target.gender
	pronouns = target.pronouns
	real_name = target.real_name
	voice_color = target.voice_color
	voice_pitch = target.voice_pitch
	voice_type = target.voice_type
	vocal_bark = target.vocal_bark ? sound(target.vocal_bark) : null
	vocal_bark_id = target.vocal_bark_id
	vocal_pitch = target.vocal_pitch
	vocal_pitch_range = target.vocal_pitch_range
	vocal_speed = target.vocal_speed
	vocal_volume = target.vocal_volume
	vocal_current_bark = null
	detail_color = target.detail_color
	skin_tone = target.skin_tone
	lip_style = target.lip_style
	lip_color = target.lip_color
	age = target.age
	if(!istype(underwear, /obj/item/dildo) && !istype(target.underwear, /obj/item/dildo))
		underwear = target.underwear
	shavelevel = target.shavelevel
	socks = target.socks
	has_stubble = target.has_stubble
	flavortext = target.flavortext
	temporary_flavortext = null
	rumour = target.rumour
	noble_gossip = target.noble_gossip
	clear_gallery_images()

	var/obj/item/bodypart/head/target_head = target.get_bodypart(BODY_ZONE_HEAD)
	if(!isnull(target_head))
		var/obj/item/bodypart/head/user_head = get_bodypart(BODY_ZONE_HEAD)
		if(user_head)
			user_head.bodypart_features = target_head.bodypart_features?.Copy()

	regenerate_icons()

/mob/living/carbon/human/proc/clear_gallery_images()
	headshot_link = null
	reset_gallery_frame(src)
	headshot_frame_chat = FALSE
	image_backdrop = GALLERY_BACKDROP_TAVERN
	ooc_extra_img = null
	ooc_extra_img_link = null
	nsfw_ooc_extra_img = null
	nsfw_ooc_extra_img_link = null
	img_gallery = list()
	nsfw_img_gallery = list()
	card_backgrounds = list()
	art_view_settings = list()

/mob/living/carbon/human/proc/chat_headshot_markup()
	if(!headshot_frame_chat)
		return chat_headshot(GALLERY_ATTRIBUTE_LINK(headshot_link))
	return "<div class='chat_headshot'><div class='chat_headshot_frame'><img src='[GALLERY_ATTRIBUTE_LINK(headshot_link)]' style='[headshot_picture_style(headshot_zoom, headshot_x, headshot_y)]'/></div></div>"


/mob/living/carbon/human/proc/copy_bodyparts(mob/living/carbon/human/target)
	var/mob/living/carbon/human/self = src
	var/list/target_missing = target.get_missing_limbs()
	var/list/my_missing = self.get_missing_limbs()

	// Store references to bodyparts
	var/list/original_parts = list()
	var/list/target_parts = list()

	var/list/full = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
	)

	for(var/zone in full)
		original_parts[zone] = self.get_bodypart(zone)
		target_parts[zone] = target.get_bodypart(zone)

	bodyparts = list()

	// Rebuild bodyparts list with typepaths
	for(var/zone_2 in full)
		var/obj/item/bodypart/target_part = target_parts[zone_2]
		var/obj/item/bodypart/my_part = original_parts[zone_2]

		if(zone_2 in my_missing)
			continue
		else if(zone_2 in target_missing)
			if(my_part)
				bodyparts += my_part.type
		else
			if(target_part)
				bodyparts += target_part.type

	create_bodyparts()

/mob/living/carbon/human/species
	var/race = null

/mob/living/carbon/human/species/Initialize(mapload)
	. = ..()
	if(race)
		set_species(race)

//Vrell - Moving this here to fix load order bugs
/mob/living/carbon/human/has_penis()
	return getorganslot(ORGAN_SLOT_PENIS)

/mob/living/carbon/human/has_testicles()
	return getorganslot(ORGAN_SLOT_TESTICLES)

/mob/living/carbon/human/has_vagina()
	return getorganslot(ORGAN_SLOT_VAGINA)

/mob/living/carbon/human/has_breasts()
	RETURN_TYPE(/obj/item/organ/breasts)
	return getorganslot(ORGAN_SLOT_BREASTS)

/mob/living/carbon/human/proc/is_fertile(orifice = SEX_PART_CUNT)
	if(orifice & SEX_PART_TAIL_MAW)
		var/obj/item/organ/tail/manticore/tail = get_manticore_tail(src)
		return tail?.fertility
	var/obj/item/organ/vagina/vagina = getorganslot(ORGAN_SLOT_VAGINA)
	return vagina?.fertility

/mob/living/carbon/human/proc/is_virile()
	var/obj/item/organ/testicles/testicles = getorganslot(ORGAN_SLOT_TESTICLES)
	return testicles.virility

/mob/living/carbon/human/update_mobility()
	. = ..()
	if(!(mobility_flags & MOBILITY_CANSTAND) && mouth?.spitoutmouth)
		visible_message(span_warning("[src] spits out [mouth]."))
		dropItemToGround(mouth, silent = FALSE)

/mob/living/carbon/human/proc/cold_warn()
	if(src.bodytemperature <= BODYTEMP_COLD_LEVEL_ONE_MAX)
		to_chat(src, span_danger("I feel so cold and numb, I can't stop shivering."))
	else
		to_chat(src, span_warning("Everything is cold."))
	return
/mob/living/carbon/human/proc/heat_warn()
	if(src.bodytemperature >= BODYTEMP_HEAT_LEVEL_ONE_MAX)
		to_chat(src, span_danger("My lips feel cracked and dry, and it is unbearably hot."))
	else
		to_chat(src, span_warning("Sweat drips down my brow."))
	return

/mob/living/carbon/human/proc/apply_hypothermia()
	if(bodytemperature >= BODYTEMP_COLD_LEVEL_ONE_MAX)
		return
	src.hypothermia_timer_id = null
	var/list/zones = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG
	)

	var/list/valid = list()

	for(var/zone in zones)
		var/obj/item/bodypart/BP = get_bodypart(zone)
		if(!BP)
			continue

		var/has_hypo = FALSE
		for(var/datum/wound/W in BP.wounds)
			if(istype(W, /datum/wound/hypothermia) || istype(W, /datum/wound/frostbite))
				has_hypo = TRUE

		if(!has_hypo)
			valid += zone

	if(!length(valid))
		return

	var/def_zone = pick(valid)
	var/obj/item/bodypart/BP = get_bodypart(def_zone)

	if(BP)
		to_chat(src, span_warning("I feel painfully cold in my [BP]..."))
		BP.add_wound(/datum/wound/hypothermia)


/mob/living/carbon/human/proc/apply_heatexhaust()
	var/mob/living/carbon/human/H = src
	if(H.bodytemperature <= BODYTEMP_HEAT_LEVEL_ONE_MAX)	//if not hot enough after timer, kill
		return
	H.heatstroke_timer_id = null
	var/def_zone = BODY_ZONE_HEAD
	var/obj/item/bodypart/BP = H.get_bodypart(def_zone)
	if(!BP)
		return
	for(var/datum/wound/W in BP.wounds)
		if(istype(W, /datum/wound/heatexhaustion)||istype(W, /datum/wound/heatstroke))
			return
	if(BP)
		to_chat(H, span_userdanger("My head is spinning and I feel terrible!"))
		BP.add_wound(/datum/wound/heatexhaustion)
		BP.update_disabled()

/mob/living/carbon/human/proc/relieve_heatstroke_from_cold()
	var/found = FALSE
	clear_fullscreen("heatstroke")
	for(var/obj/item/bodypart/BP in bodyparts)
		if(!length(BP.wounds))
			continue

		for(var/datum/wound/W in BP.wounds)
			if(istype(W, /datum/wound/heatstroke))
				W.remove_from_bodypart()
				found = TRUE

	if(found)
		visible_message(
			span_notice("[src]'s breathing steadies as the heat leaves their body."),
			span_notice("The cold helps draw the heat out of your body.")
		)

/mob/living/carbon/human/proc/apply_weather_temperature(base_delta, exposure_temp = null)

	if(!base_delta)
		return 0

	var/current_temp = bodytemperature
	var/new_temp = current_temp + base_delta

	// If caller didn't supply exposure temp, assume resulting temp
	if(isnull(exposure_temp))
		exposure_temp = new_temp

	var/protection = 0

	if(base_delta > 0)
		// Only apply protection if:
		// Normal temperature to overheating
		if(current_temp >= BODYTEMP_NORMAL_MIN || new_temp > BODYTEMP_NORMAL_MIN)
			protection = get_heat_protection(exposure_temp)

	else if(base_delta < 0)
		// Only apply protection if:
		// Normal temperature to cold
		if(current_temp <= BODYTEMP_NORMAL_MAX || new_temp < BODYTEMP_NORMAL_MAX)
			protection = get_cold_protection(exposure_temp)

	// ---------------------------
	// APPLY PROTECTION SCALING
	// ---------------------------
	var/final_delta = base_delta
	var/three_quarter_delta = (base_delta * 0.75)
	if(protection > 0)
		(final_delta -= (three_quarter_delta * protection))

	if(base_delta < 0 && HAS_TRAIT(src, TRAIT_COLD_RESISTANCE))
		final_delta *= 0.75
	else if(base_delta > 0 && HAS_TRAIT(src, TRAIT_HEAT_RESISTANCE))
		final_delta *= 0.5

	adjust_bodytemperature(final_delta)

	return final_delta

/mob/living/carbon/human/adjust_bodytemperature(amount, min_temp = 0, max_temp = 600)
	. = ..()
	update_temperature_hud()

/*/mob/living/carbon/human/proc/update_heretic_commune()
	if(HAS_TRAIT(src, TRAIT_COMMIE) || HAS_TRAIT(src, TRAIT_CABAL) || HAS_TRAIT(src, TRAIT_HORDE) || HAS_TRAIT(src, TRAIT_DEPRAVED))
		verbs |= /mob/living/carbon/human/verb/commune
		verbs |= /mob/living/carbon/human/verb/show_heretics
		verbs |= /mob/living/carbon/human/verb/bad_omen
	else
		verbs -= /mob/living/carbon/human/verb/commune
		verbs -= /mob/living/carbon/human/verb/show_heretics
		verbs -= /mob/living/carbon/human/verb/bad_omen*/

/// Reapplies the player's saved preferences to this character, as the VV "Reapply Preferences" option does.
/// admin is told if their saved name could not be applied.
/mob/living/carbon/human/proc/reapply_preferences(mob/admin)
	if(!client?.prefs)
		return FALSE
	var/datum/preferences/prefs = client.prefs
	var/form_type = character_form_type()
	if(!form_type)
		reapply_live_preferences()
		take_saved_name(prefs.real_name, admin)
		return TRUE

	var/form_slot = roleplay_ad_slot
	if(!form_slot && istype(src, /mob/living/carbon/human/species/werewolf))
		var/mob/living/carbon/human/original = stored_mob
		if(istype(original))
			form_slot = original.roleplay_ad_slot
	prefs = prefs.preferences_for_form_slot(form_slot)
	if(!prefs)
		to_chat(admin, span_warning("Could not load the saved preferences for [src]'s form in character slot [form_slot]."))
		return FALSE
	var/result = reapply_form_preferences(prefs, form_type, admin)
	if(istype(prefs, /datum/preferences/form_refresh_snapshot))
		qdel(prefs)
	return result

/mob/living/carbon/human/proc/reapply_form_preferences(datum/preferences/prefs, form_type, mob/admin)
	var/datum/preferences/form_customization/form = prefs.get_form_customization(form_type)
	var/saved_name
	var/form_voice_color
	switch(form.type)
		if(/datum/preferences/form_customization/gnoll)
			var/datum/gnoll_prefs/gnoll = prefs.gnoll_prefs
			if(!gnoll)
				return FALSE
			statpack = form.statpack
			apply_gnoll_profile(prefs, live_refresh = TRUE)
			form_voice_color = gnoll.gnoll_voice_color
			dna.species.apply_villain_drain_preference(src, dna.species, prefs, GNOLL_DRAIN_ENERGY)
			roleplay_ad = gnoll.roleplay_ad
			roleplay_ad_tags = gnoll.roleplay_ad_tags
			saved_name = gnoll.ensure_gnoll_name()
		if(/datum/preferences/form_customization/dragon)
			var/datum/preferences/form_customization/dragon/dragon = form
			gender = dragon.form_body_type || prefs.gender
			pronouns = dragon.form_pronouns || prefs.pronouns
			statpack = dragon.statpack
			form_voice_color = dragon.form_voice_color
			var/datum/species/dragon/dragon_species = dna.species
			dragon_species.set_dragon_colors(dragon.dragon_colors)
			dragon.apply_champion_profile(src)
			apply_form_anatomy(prefs, dragon.form_anatomy, live_refresh = TRUE)
			dna.species.apply_villain_drain_preference(src, dna.species, prefs, GNOLL_DRAIN_STAT)
			saved_name = dragon.form_name || prefs.real_name
		if(/datum/preferences/form_customization/familiar)
			var/mob/living/carbon/human/species/familiar/familiar = src
			var/datum/familiar_prefs/familiar_prefs = prefs.familiar_prefs
			if(!istype(familiar) || !familiar.apply_familiar_preferences(familiar_prefs))
				return FALSE
			form_voice_color = familiar_prefs.familiar_voice_color
			familiar.apply_familiar_anatomy(familiar_prefs, live_refresh = TRUE)
			familiar.add_atom_colour("#[familiar_prefs.familiar_color]", FIXED_COLOUR_PRIORITY)
			statpack = form.statpack
			saved_name = familiar_prefs.familiar_name
		if(/datum/preferences/form_customization/werewolf)
			var/datum/preferences/form_customization/werewolf/wolf = form
			var/mob/living/carbon/human/original = stored_mob
			if(!istype(original))
				original = null
			gender = wolf.form_body_type || original?.gender || prefs.gender
			pronouns = wolf.form_pronouns || original?.pronouns || prefs.pronouns
			form_voice_color = wolf.form_voice_color || original?.voice_color
			wolf.apply_champion_profile(src)
			var/list/anatomy = wolf.form_anatomy.Copy()
			if(original)
				// Transformation starts with these organs present only if the original body has them.
				if(anatomy["penis"] == "default")
					anatomy["penis"] = !!original.getorganslot(ORGAN_SLOT_PENIS)
				if(anatomy["vagina"] == "default")
					anatomy["vagina"] = !!original.getorganslot(ORGAN_SLOT_VAGINA)
				if(anatomy["breasts"] == "default")
					anatomy["breasts"] = !!original.getorganslot(ORGAN_SLOT_BREASTS)
			apply_form_anatomy(prefs, anatomy, live_refresh = TRUE)
			dna.species.apply_villain_drain_preference(src, dna.species, prefs, GNOLL_DRAIN_ENERGY)
			var/datum/antagonist/werewolf/curse = mind?.has_antag_datum(/datum/antagonist/werewolf)
			saved_name = wolf.form_name || curse?.wolfname
		else
			return FALSE

	refresh_live_vocal_preferences(form_voice_color, use_saved_bark = TRUE, prefs = prefs)
	if(!form.customization_traits_only)
		form.apply_form_vices(src)
		form.apply_form_languages(src)

	if(saved_name && !CONFIG_GET(flag/force_random_names) && !is_banned_from(ckey, "Appearance") && !check_nameban(ckey) && client.blacklisted() != 1)
		if(take_saved_name(saved_name, admin, prefs))
			dna.real_name = real_name
	regenerate_icons()
	publish_roleplay_ad(FALSE)
	return TRUE

/// real_name with saved_name in place of the saved name it was built from, keeping what roles added around it,
/// so "Ser John" becomes "Ser Jon". Null if the name was replaced outright, as by a villain's chosen name or a marriage.
/mob/living/carbon/human/proc/get_refreshed_name(saved_name)
	// Padded so the old name only matches as whole words
	var/base_at = findtextEx(" [real_name] ", " [pref_base_name] ")
	if(!base_at)
		return null
	return copytext(real_name, 1, base_at) + saved_name + copytext(real_name, base_at + length(pref_base_name))

/// Replace or release this body's entry in the round's reserved names.
/mob/living/carbon/human/proc/set_spawn_name_reservation(new_name)
	if(reserved_spawn_name)
		var/name_index = GLOB.chosen_names.Find(reserved_spawn_name)
		if(name_index)
			GLOB.chosen_names.Cut(name_index, name_index + 1)
	reserved_spawn_name = new_name
	if(new_name)
		GLOB.chosen_names += new_name

/// Renames a character already in the round to their saved name, keeping any title or surname a role gave them. Returns TRUE if it did.
/mob/living/carbon/human/proc/take_saved_name(saved_name, mob/admin, datum/preferences/prefs = client?.prefs)
	if(!saved_name || saved_name == pref_base_name)
		return FALSE
	// Not spawned from their preferences, such as an admin-made character, so the name is not theirs to replace
	if(!pref_base_name)
		to_chat(admin, span_warning("[real_name] was not spawned from a saved character, so they keep their name."))
		return FALSE
	var/list/randomise = prefs.randomise
	if(randomise[RANDOM_NAME] || (randomise[RANDOM_NAME_ANTAG] && mind?.special_role))
		to_chat(admin, span_warning("[ckey] has random names on, so [real_name] keeps their name."))
		return FALSE
	var/new_name = get_refreshed_name(saved_name)
	if(!new_name)
		to_chat(admin, span_warning("[real_name] was renamed in the round, so they keep that name rather than their saved [saved_name]."))
		return FALSE
	// Spawning refuses a saved name already in the round, so this does too
	if((new_name in GLOB.chosen_names) || (saved_name in GLOB.chosen_names))
		to_chat(admin, span_warning("Another character is already named [saved_name], so [real_name] keeps their name."))
		return FALSE
	var/old_name = real_name
	if(istype(src, /mob/living/carbon/human/species/werewolf))
		// The transformed body has its own name and shares the original character's mind.
		real_name = new_name
		name = new_name
	else
		// Some titles are part of the reservation, while others only change the displayed name.
		if(reserved_spawn_name == old_name)
			set_spawn_name_reservation(new_name)
		else if(reserved_spawn_name == pref_base_name)
			set_spawn_name_reservation(saved_name)
		fully_replace_character_name(old_name, new_name)
		rename_character_records(old_name, new_name)
	pref_base_name = saved_name
	log_admin("[key_name(admin)]'s preferences refresh renamed [old_name] to [new_name].")
	to_chat(admin, span_notice("[old_name] now goes by [new_name]."))
	return TRUE

/// Keep legal records attached to the character across normal human renames.
/proc/rename_bounty_records(old_name, new_name, preserve_notice = FALSE)
	var/posted_name = FALSE
	for(var/list/names as anything in list(GLOB.outlawed_players, GLOB.excommunicated_players))
		var/index = names.Find(old_name)
		if(index)
			// A decree is also a public poster. Retain its announced name through surgery.
			var/announced_name = names[old_name]
			names[index] = new_name
			if(names == GLOB.outlawed_players && (preserve_notice || announced_name))
				names[new_name] = announced_name || old_name
				if(names[new_name] == old_name)
					posted_name = TRUE
	if(GLOB.castifico_completed_penance[old_name])
		GLOB.castifico_completed_penance -= old_name
		GLOB.castifico_completed_penance[new_name] = TRUE
	for(var/datum/bounty/bounty as anything in GLOB.head_bounties)
		bounty.rename_subject(old_name, new_name, preserve_notice)
		if(bounty.target == old_name || bounty.target_hidden == old_name)
			posted_name = TRUE
	var/datum/castifico_penance_record/record = GLOB.castifico_penance_records[old_name]
	if(record)
		GLOB.castifico_penance_records -= old_name
		record.subject_name = new_name
		GLOB.castifico_penance_records[new_name] = record
		for(var/datum/bounty/claimed_bounty as anything in record.claimed_bounties)
			claimed_bounty.rename_subject(old_name, new_name, preserve_notice)
			if(claimed_bounty.target == old_name || claimed_bounty.target_hidden == old_name)
				posted_name = TRUE
	return posted_name

/// Carry preference and recognition records across a saved-name refresh.
/proc/rename_character_records(old_name, new_name)
	for(var/list/names as anything in list(GLOB.apostasy_players, GLOB.court_agents))
		var/index = names.Find(old_name)
		if(index)
			names[index] = new_name
	if(old_name in GLOB.lord_titles)
		GLOB.lord_titles[new_name] = GLOB.lord_titles[old_name]
		GLOB.lord_titles -= old_name
	// Kept under both, as logs from before the rename name them the old way
	if(old_name in GLOB.character_ckey_list)
		GLOB.character_ckey_list[new_name] = GLOB.character_ckey_list[old_name]
	for(var/datum/mind/knower as anything in SSticker.minds)
		var/list/known = knower.known_people
		if(known && (old_name in known))
			known[new_name] = known[old_name]
			known -= old_name

/// Admin preferences refresh from VV, the player panel and the ticket window.
/mob/living/carbon/human/proc/admin_pref_refresh(mob/admin)
	if(!client?.prefs)
		to_chat(admin, span_warning("[src] has no connected player whose preferences can be reapplied."))
		return FALSE
	var/is_werewolf = istype(src, /mob/living/carbon/human/species/werewolf) && istype(dna?.species, /datum/species/werewolf)
	if(is_shapeshift_shell() && !is_werewolf)
		to_chat(admin, span_warning("[src] is shapeshifted. Wait until they return to their own body."))
		return FALSE
	// Logged before acting so the record survives a runtime partway through copy_to
	log_admin("[key_name(admin)] refreshed the preferences of [key_name(src)].")
	message_admins(span_adminnotice("[key_name_admin(admin)] refreshed the preferences of [key_name_admin(src)]."))
	admin_ticket_log(src, "<font color='green'>[key_name_admin(admin)] refreshed the preferences of [key_name_admin(src)].</font>")
	return reapply_preferences(admin)

/// Everything but the name, which reapply_preferences() sets. copy_to would hand them a random one, as theirs is always in GLOB.chosen_names mid-round
/mob/living/carbon/human/proc/reapply_live_preferences()
	if(!client?.prefs)
		return FALSE

	var/datum/language_holder/language_holder = get_language_holder()
	var/list/preserved_languages = language_holder?.languages?.Copy()
	var/selected_default_language = language_holder?.selected_default_language

	var/datum/charflaw/noeyeall/old_blindness = get_flaw(/datum/charflaw/noeyeall)
	// Random or No Flaw stores its roll in charflaw, outside the selected vices.
	var/rolled_blindness = old_blindness && !(old_blindness in vices) && get_flaw(/datum/charflaw/randflaw)
	client.prefs.copy_to(src, TRUE, FALSE, keep_name = TRUE, apply_free_use_default = FALSE)
	// copy_to rebuilds vices but can leave the old primary when slot one is empty.
	if(old_blindness)
		if(charflaw == old_blindness)
			charflaw = null
		if(!get_flaw(/datum/charflaw/noeyeall))
			if(rolled_blindness && get_flaw(/datum/charflaw/randflaw))
				charflaw = old_blindness
			else
				remove_transformation_vice(old_blindness)
	refresh_live_vocal_preferences()

	if(language_holder && length(preserved_languages))
		for(var/language_type in preserved_languages)
			grant_language(language_type)
		language_holder.selected_default_language = selected_default_language

	return TRUE

/mob/living/carbon/human/proc/refresh_live_vocal_preferences(form_voice_color, use_saved_bark = FALSE, datum/preferences/prefs = client?.prefs)
	if(!prefs)
		return FALSE

	if(dna?.species)
		var/default_soundpack_m = initial(dna.species.soundpack_m)
		var/default_soundpack_f = initial(dna.species.soundpack_f)
		if(default_soundpack_m)
			dna.species.soundpack_m = new default_soundpack_m()
		if(default_soundpack_f)
			dna.species.soundpack_f = new default_soundpack_f()

	voice_color = form_voice_color || prefs.voice_color
	voice_pitch = prefs.voice_pitch
	voice_type = prefs.voice_type
	var/sound/saved_bark = set_bark(prefs.bark_id)
	saved_bark_species = use_saved_bark && saved_bark ? dna?.species : null
	vocal_current_bark = null
	vocal_speed = prefs.bark_speed
	vocal_pitch = prefs.bark_pitch
	vocal_pitch_range = prefs.bark_variance
	apply_voicepacks(src, client, use_saved_bark, prefs)
	if(!saved_bark_species)
		apply_dragon_bark()
	if(using_second_voice)
		apply_second_voice()
	return TRUE

/mob/living/carbon/human/Topic(href, href_list)
	..()

/mob/living/carbon/human/Stat()
	..()
	if(!client || client.browser_stat_panel_active)
		return
	if(get_vampire_generation() && statpanel("Stats"))
		stat("Vitae:", bloodpool)
	if(mind)
		if((mind.assigned_role == "Shepherd") || (mind.assigned_role == "Inquisitor"))
			if(statpanel("Status"))
				stat("Confessions sent: [GLOB.confessors.len]")

	return //RTchange
