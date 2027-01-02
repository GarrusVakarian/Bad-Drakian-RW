
/// Names of absent organs expected by this patient's species and customized anatomy.
/mob/living/carbon/human/proc/get_missing_organs()
	var/list/missing_organs = list()
	var/datum/species/species = dna?.species
	if(!species)
		return missing_organs
	var/list/expected_organs = species.organs.Copy()
	for(var/slot in dna.organ_dna)
		var/datum/organ_dna/organ_dna = dna.organ_dna[slot]
		expected_organs[slot] = organ_dna.can_create_organ() ? organ_dna.organ_type : null
	// A detached Dullahan head stores its organs directly.
	var/list/detached_head_slots
	var/datum/species/dullahan/dullahan = species
	if(istype(dullahan) && dullahan.headless && !QDELETED(dullahan.my_head))
		for(var/obj/item/organ/organ in dullahan.my_head.contents)
			LAZYSET(detached_head_slots, organ.slot, TRUE)
	for(var/slot in expected_organs)
		if(getorganslot(slot) || detached_head_slots?[slot] || !species.is_organ_slot_allowed(src, slot))
			continue
		var/obj/item/organ/organ_type = expected_organs[slot]
		if(!organ_type)
			continue
		missing_organs += initial(organ_type.name)
	return missing_organs

/mob/living/carbon/human/proc/change_name(new_name)
	real_name = new_name

/mob/living/carbon/human/restrained(ignore_grab = TRUE)
	. = ((wear_armor && wear_armor.breakouttime) || ..())

/mob/living/carbon/human/check_language_hear(language, apply_stress = TRUE)
	if(!language)
		return
	if(wear_neck)
		if(istype(wear_neck, /obj/item/clothing/neck/roguetown/talkstone))
			return TRUE
	if(apply_stress && !has_language(language))
		if(has_flaw(/datum/charflaw/paranoid))
			add_stress(/datum/stressevent/paratalk)


/mob/living/carbon/human/canBeHandcuffed()
	if(get_num_arms(FALSE) >= 2)
		return TRUE
	else
		return FALSE

//gets assignment from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_assignment(if_no_id = "No id", if_no_job = "No job", hand_first = TRUE)
	return if_no_job

//gets name from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_authentification_name(if_no_id = "Unknown")
	return if_no_id

//repurposed proc. Now it combines get_id_name() and get_face_name() to determine a mob's name variable. Made into a separate proc as it'll be useful elsewhere
/mob/living/carbon/human/get_visible_name()
	var/face_name = get_face_name("")
	var/id_name = get_id_name("")
	if(name_override)
		return name_override
	if(face_name)
		if(id_name && (id_name != face_name))
			return "Unknown [(gender == FEMALE) ? "Woman" : "Man"]"
		return face_name
	if(id_name)
		return id_name
	return get_anonymous_descriptor_name(get_mob_descriptors()) || "Unknown"

/mob/living/carbon/human/proc/get_anonymous_descriptor_name(list/descriptors)
	// The coalescer consumes descriptors, but the preview still needs its full list.
	var/list/remaining_descriptors = descriptors.Copy()
	var/trait_desc = capitalize(trim(build_coalesce_description_nofluff(remaining_descriptors, src, list(MOB_DESCRIPTOR_SLOT_TRAIT), "%DESC1%")))
	var/stature_desc = capitalize(trim(build_coalesce_description_nofluff(remaining_descriptors, src, list(MOB_DESCRIPTOR_SLOT_STATURE), "%DESC1%")))
	if(trait_desc && stature_desc)
		return "[trait_desc] [stature_desc]"
	return trait_desc || stature_desc

/mob/living/carbon/human/proc/has_active_ownership_mark()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(bodypart.enslavement_mark)
			return TRUE
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(organ.enslavement_mark)
			return TRUE
	return FALSE

// For adding roundstart slavery mark, this has explicit fallbacks to ensure the owner is always the slaver. Does not apply to ownership marks after the fact
/mob/living/carbon/human/proc/update_owned_slave_trait()
	if(has_active_ownership_mark())
		ADD_TRAIT(src, TRAIT_OWNED_SLAVE, "ownership_mark")
	else
		// Clear all non-roundstart sources to avoid stale ownership flags from legacy source keys.
		REMOVE_TRAIT(src, TRAIT_OWNED_SLAVE, null)

/proc/get_current_slaver_owner()
	for(var/mob/living/carbon/human/slaver in GLOB.human_list)
		if(slaver.mind?.assigned_role == "Slaver")
			return slaver
	return null

/proc/is_slaver_owner(mob/living/owner)
	return istype(owner) && owner.mind?.assigned_role == "Slaver"

/mob/living/carbon/human/proc/apply_ownership_mark(mob/living/owner, branding_text = "", owner_name = null, use_slaver_fallback = TRUE)
	var/obj/item/bodypart/head/neck_bodypart = get_bodypart(BODY_ZONE_HEAD)
	if(!neck_bodypart)
		return FALSE

	var/mob/living/owner_to_use = owner
	if(use_slaver_fallback && !owner_to_use)
		owner_to_use = get_current_slaver_owner()

	var/owner_display_name = owner_name
	if(!length(owner_display_name))
		if(owner_to_use)
			owner_display_name = owner_to_use.real_name || owner_to_use.name
		else if(use_slaver_fallback)
			owner_display_name = "the Slaver"
		else
			owner_display_name = ""

	neck_bodypart.branded_writing_on_neck = branding_text
	neck_bodypart.enslavement_mark = TRUE
	neck_bodypart.brand_owner_name = owner_display_name
	neck_bodypart.brand_owner = WEAKREF(owner_to_use)

	branded = TRUE
	update_owned_slave_trait()
	return TRUE

/mob/living/carbon/human/proc/update_ownership_marks_for_slaver(mob/living/owner)
	var/mob/living/owner_to_use = owner || get_current_slaver_owner()
	var/owner_display_name = owner_to_use ? (owner_to_use.real_name || owner_to_use.name) : "the Slaver"
	for(var/mob/living/carbon/human/slave in GLOB.human_list)
		if(slave == owner_to_use)
			continue
		for(var/obj/item/bodypart/bodypart as anything in slave.bodyparts)
			if(!bodypart.enslavement_mark)
				continue
			var/mob/living/previous_owner = bodypart.brand_owner?.resolve()
			if(!previous_owner || is_slaver_owner(previous_owner) || bodypart.brand_owner_name == "the Slaver" || !length(bodypart.brand_owner_name))
				bodypart.brand_owner_name = owner_display_name
				bodypart.brand_owner = WEAKREF(owner_to_use)
		for(var/obj/item/organ/organ as anything in slave.internal_organs)
			if(!organ.enslavement_mark)
				continue
			var/mob/living/previous_owner = organ.brand_owner?.resolve()
			if(!previous_owner || is_slaver_owner(previous_owner) || organ.brand_owner_name == "the Slaver" || !length(organ.brand_owner_name))
				organ.brand_owner_name = owner_display_name
				organ.brand_owner = WEAKREF(owner_to_use)

	return TRUE

/mob/living/carbon/human/proc/get_active_ownership_brand_info()
	var/list/info = list("name" = "", "owner" = null)
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(bodypart.enslavement_mark)
			if(length(bodypart.brand_owner_name))
				info["name"] = bodypart.brand_owner_name
				info["owner"] = bodypart.brand_owner?.resolve()
				return info
			if(!bodypart.brand_owner?.resolve())
				info["name"] = "the Slaver"
				info["owner"] = null
				return info
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(organ.enslavement_mark)
			if(length(organ.brand_owner_name))
				info["name"] = organ.brand_owner_name
				info["owner"] = organ.brand_owner?.resolve()
				return info
			if(!organ.brand_owner?.resolve())
				info["name"] = "the Slaver"
				info["owner"] = null
				return info
	return info

/mob/living/carbon/human/proc/has_face_covering()
	return (wear_mask?.flags_inv & HIDEFACE) || (head?.flags_inv & HIDEFACE) || (wear_neck?.flags_inv & HIDEFACE)

/mob/living/carbon/human/proc/aghost_bypasses_masked_examine(mob/viewer)
	if(!istype(viewer, /mob/dead/observer/admin) || !viewer.client?.holder || !has_face_covering())
		return FALSE
	var/obj/shapeshift_holder/ooze_death/ooze_holder = loc
	if(istype(ooze_holder) && ooze_holder.stored == src)
		return !ooze_holder.shape?.client?.prefs?.masked_examine
	return !client?.prefs?.masked_examine

//Returns "Unknown" if facially disfigured and real_name if not. Useful for setting name when Fluacided or when updating a human's name variable
/mob/living/carbon/human/proc/get_face_name(if_no_face="Unknown")
	if(has_face_covering())
		return if_no_face
	if( istype(buckled, /obj/structure/bondage/gloryhole) ) // gloryhole buckled mobs should always remain masked/anonymous
		return if_no_face
	if( istype(src, /mob/living/carbon/human/species/skeleton)) //SPOOKY BONES
		return real_name
	var/obj/item/bodypart/O = get_bodypart(BODY_ZONE_HEAD)
	if( !O || (HAS_TRAIT(src, TRAIT_DISFIGURED) && !HAS_TRAIT(src, TRAIT_SCARRED)) || !real_name || (O.skeletonized && !mind?.has_antag_datum(/datum/antagonist/lich)))	//disfigured. use id-name if possible (but scarred people are still recognizable)
		return if_no_face
	return real_name

GLOBAL_LIST_INIT(unknown_examine_names, list("Unknown", "Unknown Man", "Unknown Woman"))

/// The name shown in the examine header after its face-visibility checks.
/mob/living/carbon/human/proc/get_examine_display_name(mob/viewer)
	if(name in GLOB.unknown_examine_names)
		return name
	if(!isobserver(viewer) && HAS_TRAIT(src, TRAIT_SCARRED))
		var/descriptor_name = get_anonymous_descriptor_name(get_mob_descriptors())
		return descriptor_name || "Unknown [(gender == FEMALE) ? "Woman" : "Man"]"
	var/visible_name = isobserver(viewer) ? real_name : name
	if(visible_name == real_name && is_baronial_heir(job) && !migrant_type)
		return "The Honourable [visible_name]"
	return visible_name

GLOBAL_LIST_INIT(antagonist_secret_roles, list(
	"Assassin" = /datum/antagonist/assassin,
	"Bandit" = /datum/antagonist/bandit,
	"Dragon" = /datum/antagonist/dragon,
	"Dreamwalker" = /datum/antagonist/dreamwalker,
	"Gnoll" = /datum/antagonist/gnoll,
	"Rebel" = /datum/antagonist/prebel,
	"Vampire" = /datum/antagonist/vampire,
	"Werewolf" = /datum/antagonist/werewolf,
	"Wretch" = /datum/antagonist/wretch,
))

/// Use the same current visibility and role checks for the examine entry and its chat link.
/mob/living/carbon/human/proc/get_examine_antagonist_secrets(mob/living/carbon/human/viewer)
	if(!length(antagonist_secrets) || !istype(viewer) || viewer == src || !viewer.client || viewer.stat == DEAD)
		return null
	var/datum/mind/viewer_mind = viewer.mind
	if(!length(viewer_mind?.antag_datums) || viewer_mind.current != viewer)
		return null
	if(!isturf(loc) || !isturf(viewer.loc) || invisibility > viewer.see_invisible || is_blind(viewer))
		return null
	if(get_face_name("") != real_name || HAS_TRAIT(viewer, TRAIT_PROSOPAGNOSIA))
		return null

	var/list/readable
	for(var/audience in antagonist_secrets)
		if(!viewer_mind.has_antag_datum(GLOB.antagonist_secret_roles[audience]))
			continue
		switch(audience)
			if("Assassin")
				if(!HAS_TRAIT(src, TRAIT_ASSASSIN_TARGET))
					continue
			if("Dreamwalker")
				var/datum/component/dreamwalker_mark/mark = viewer.GetComponent(/datum/component/dreamwalker_mark)
				if(mark?.marked_target != src)
					continue
			if("Gnoll")
				if(!HAS_TRAIT(src, TRAIT_GNOLL_HUNTED))
					continue
		LAZYSET(readable, audience, antagonist_secrets[audience])
	if(length(readable) && (src in view(viewer.client.view, viewer)))
		return readable
	return null

/// Ref numbers can be recycled after a link's datum is deleted.
/proc/next_antagonist_recall_link_id()
	var/static/next_id = 0
	return ++next_id

/// A short-lived, viewer-bound link created by a role action that can reveal a Secret.
/datum/antagonist_secret_recall
	var/audience
	var/link_id
	var/datum/weakref/viewer_ref
	var/datum/weakref/role_ref
	var/datum/weakref/target_ref
	var/datum/weakref/marked_body_ref
	var/datum/weakref/awe_ref
	var/scent_revision
	var/expires_at
	var/required_trait

/datum/antagonist_secret_recall/New(mob/living/viewer, datum/antagonist/role, mob/living/carbon/human/target, mob/living/marked_body, secret_audience, datum/coven_power/presence/awe/awe)
	audience = secret_audience
	link_id = next_antagonist_recall_link_id()
	viewer_ref = WEAKREF(viewer)
	role_ref = WEAKREF(role)
	target_ref = WEAKREF(target)
	marked_body_ref = WEAKREF(marked_body)
	var/duration = 2 MINUTES
	switch(audience)
		if("Gnoll")
			var/datum/antagonist/gnoll/gnoll = role
			scent_revision = gnoll.tracked_target_revision
			required_trait = TRAIT_GNOLL_HUNTED
		if("Assassin")
			RegisterSignal(marked_body, SIGNAL_REMOVETRAIT(TRAIT_ASSASSIN_TARGET), PROC_REF(revoke))
			if(target != marked_body)
				RegisterSignal(target, SIGNAL_REMOVETRAIT(TRAIT_ASSASSIN_TARGET), PROC_REF(revoke))
		if("Vampire")
			awe_ref = WEAKREF(awe)
			duration = 30 SECONDS
	expires_at = world.time + duration
	RegisterSignal(viewer, list(COMSIG_LIVING_DEATH, COMSIG_MIND_TRANSFER, COMSIG_QDELETING), PROC_REF(revoke))
	RegisterSignal(marked_body, list(COMSIG_LIVING_DEATH, COMSIG_MIND_TRANSFER, COMSIG_QDELETING), PROC_REF(revoke))
	if(required_trait)
		RegisterSignal(marked_body, SIGNAL_REMOVETRAIT(required_trait), PROC_REF(revoke))
	QDEL_IN(src, duration)

/datum/antagonist_secret_recall/proc/revoke()
	SIGNAL_HANDLER
	qdel(src)

/datum/antagonist_secret_recall/proc/get_secret(mob/living/viewer, mob/living/carbon/human/target)
	if(!istype(viewer) || QDELETED(viewer) || !viewer.client || viewer.stat == DEAD || viewer_ref.resolve() != viewer)
		return null
	if(QDELETED(target) || target_ref.resolve() != target || world.time >= expires_at)
		return null
	var/datum/antagonist/role = role_ref.resolve()
	if(QDELETED(role) || viewer.mind?.current != viewer || viewer.mind.has_antag_datum(GLOB.antagonist_secret_roles[audience]) != role)
		return null
	var/mob/living/marked_body = marked_body_ref.resolve()
	if(QDELETED(marked_body) || marked_body.stat == DEAD || (required_trait && !HAS_TRAIT(marked_body, required_trait)))
		return null
	switch(audience)
		if("Gnoll")
			var/datum/antagonist/gnoll/gnoll = role
			if(gnoll.get_tracked_target() != marked_body || gnoll.tracked_target_revision != scent_revision || gnoll_tracking_owner(marked_body) != target)
				return null
		if("Assassin")
			var/mob/living/carbon/assassin_mark = marked_body
			if(!istype(assassin_mark) || target.get_shapeshift_actor() != assassin_mark || !get_assassin_mark_type(assassin_mark))
				return null
		if("Vampire")
			var/datum/coven_power/presence/awe/awe = awe_ref?.resolve()
			if(QDELETED(awe) || awe.owner != viewer || awe.secret_recall_ref?.resolve() != src)
				return null

	var/secret = target.antagonist_secrets?[audience]
	return istext(secret) && length(secret) ? secret : null

/datum/antagonist_secret_recall/proc/chat_link()
	return " (<a href='?src=[REF(target_ref.resolve())];task=recall_linked_antagonist_secret;recall=[REF(src)];recall_id=[link_id]'>Recall Secrets</a>)"

/proc/antagonist_secret_recall_link(mob/living/viewer, mob/living/marked_body, secret_audience)
	if(!istype(viewer) || !viewer.client || !istype(marked_body) || viewer == marked_body || marked_body.stat == DEAD)
		return ""
	var/mob/living/carbon/human/target = gnoll_tracking_owner(marked_body)
	if(!istype(target) || QDELETED(target) || target == viewer || !length(target.antagonist_secrets?[secret_audience]))
		return ""
	var/datum/antagonist/role = viewer.mind?.has_antag_datum(GLOB.antagonist_secret_roles[secret_audience])
	if(!istype(role))
		return ""
	var/datum/antagonist_secret_recall/recall = new(viewer, role, target, marked_body, secret_audience)
	if(!recall.get_secret(viewer, target))
		qdel(recall)
		return ""
	return recall.chat_link()

/proc/format_antagonist_secrets(list/secrets)
	var/list/sections = list()
	for(var/audience in secrets)
		if(!(audience in GLOB.antagonist_secret_roles))
			continue
		var/secret_text = secrets[audience]
		if(istext(secret_text) && length(secret_text))
			sections += "<b>[audience]</b><br>[parsemarkdown_basic(html_encode(secret_text))]"
	return jointext(sections, "<br><br>")

/mob/living/carbon/human/proc/can_show_pq_sapling(mob/viewer)
	if(!client || (!client.has_pq_sapling && !client.prefs?.always_show_sapling_badge))
		return FALSE
	if(!viewer || name != real_name || istype(src, /mob/living/carbon/human/species/wildshape))
		return FALSE
	if(HAS_TRAIT(viewer, TRAIT_PROSOPAGNOSIA) || HAS_TRAIT(src, TRAIT_SCARRED))
		return FALSE
	return get_face_name("") == real_name

//gets name from ID or PDA itself, ID inside PDA doesn't matter
//Useful when player is being seen by other mobs
/mob/living/carbon/human/proc/get_id_name(if_no_id = "Unknown")
	. = if_no_id	//to prevent null-names making the mob unclickable
	return

/mob/living/carbon/human/IsAdvancedToolUser()
	if(HAS_TRAIT(src, TRAIT_MONKEYLIKE))
		return FALSE
	return TRUE//Humans can use guns and such

/mob/living/carbon/human/reagent_check(datum/reagent/R)
	return dna.species.handle_chemicals(R,src)
	// if it returns 0, it will run the usual on_mob_life for that reagent. otherwise, it will stop after running handle_chemicals for the species.


/mob/living/carbon/human/can_track(mob/living/user)
	if(istype(head, /obj/item/clothing/head))
		var/obj/item/clothing/head/hat = head
		if(hat.blockTracking)
			return 0

	return ..()

/mob/living/carbon/human/can_use_guns(obj/item/G)
	. = ..()
	if(G.trigger_guard == TRIGGER_GUARD_NORMAL)
		if(HAS_TRAIT(src, TRAIT_CHUNKYFINGERS) || HAS_TRAIT(src, TRAIT_GNARLYDIGITS))
			to_chat(src, span_warning("My meaty finger is much too large for the trigger guard!"))
			return FALSE
	if(HAS_TRAIT(src, TRAIT_NOGUNS))
		to_chat(src, span_warning("I can't bring myself to use a ranged weapon!"))
		return FALSE

/mob/living/carbon/human/get_policy_keywords()
	. = ..()
	. += "[dna.species.type]"

/mob/living/carbon/human/can_see_reagents()
	. = ..()
	if(.) //No need to run through all of this if it's already true.
		return
	if(isclothing(glasses) && (glasses.clothing_flags & SCAN_REAGENTS))
		return TRUE
	if(isclothing(head) && (head.clothing_flags & SCAN_REAGENTS))
		return TRUE
	if(isclothing(wear_mask) && (wear_mask.clothing_flags & SCAN_REAGENTS))
		return TRUE

/mob/living/carbon/human/get_punch_dmg()

	var/damage
	if(STASTR > UNARMED_DAMAGE_DEFAULT || STASTR < 10)
		damage = STASTR
	else
		damage = UNARMED_DAMAGE_DEFAULT

	var/used_str = STASTR

	var/obj/G = get_item_by_slot(SLOT_GLOVES)
	if(domhand)
		used_str = get_str_arms(used_hand)

	if(used_str >= 11)
		var/bonus = 0

		if(used_str <= 14)
			// Normal scaling: +20% per point over 10
			bonus = (used_str - 10) * 0.2
		else
			// Diminishing returns after 14
			// Start with the full +0.8 from 14 STR
			bonus = 0.8
			var/extra = used_str - 14
			// Each point beyond 14 gives a smaller bonus than the last:
			// e.g., +0.1, +0.075, +0.05625, etc.
			var/next_bonus = 0.1
			for(var/i = 1, i <= extra, i++)
				bonus += next_bonus
				next_bonus *= 0.75 // reduces 25% each time
		damage = max(damage + (damage * bonus), 1)

	if(used_str <= 9)
		damage = max(damage - (damage * ((10 - used_str) * 0.1)), 1)

	if(istype(G, /obj/item/clothing/gloves/roguetown))
		var/obj/item/clothing/gloves/roguetown/GL = G
		damage = (damage * GL.unarmed_bonus)

	if(mind)
		if(mind.has_antag_datum(/datum/antagonist/werewolf))
			return 50

	damage += dna.species.punch_damage
	return damage

/mob/living/carbon/human/is_floor_hazard_immune()
	. = ..()
	if(dna?.species?.is_floor_hazard_immune(src))
		return TRUE


// this does more than marriage Technically
/mob/living/carbon/human/proc/MarryTo(mob/living/carbon/human/spouse, relation = "spouse")
	if(!ishuman(spouse))
		return null

	// Set basic spouse relationship
	if(relation == "spouse")
		spouse_mob = spouse
		spouse.spouse_mob = src

	// Handle family integration
	var/datum/heritage/primary_family = null
	//var/datum/heritage/secondary_family = null
	var/datum/family_member/primary_member = null
	var/datum/family_member/secondary_member = null

	// Determine which family takes precedence
	if(family_datum && !spouse.family_datum)
		// Spouse joins our family
		primary_family = family_datum
		primary_member = family_member_datum
		secondary_member = primary_family.CreateFamilyMember(spouse)

	else if(!family_datum && spouse.family_datum)
		// We join spouse's family
		primary_family = spouse.family_datum
		primary_member = spouse.family_member_datum
		secondary_member = primary_family.CreateFamilyMember(src)

	else if(family_datum && spouse.family_datum)
		// Both have families - keep separate but mark as married
		primary_family = family_datum
		primary_member = family_member_datum
		secondary_member = spouse.family_member_datum

	else
		// Neither has family - create new one
		primary_family = new /datum/heritage(src, null, null, spouse)
		SSfamilytree.families += primary_family
		primary_member = primary_family.founder
		secondary_member = primary_family.CreateFamilyMember(spouse)

	if(primary_family.housename && secondary_member?.person && secondary_member.person.take_house_name && (relation == "spouse" || relation == "sibling" || relation == "parent") && secondary_member.family == primary_family && secondary_member != primary_family.founder)
		secondary_member.person.TakeHouseName(primary_family.housename)

	// Add spouse relationship in family system
	if(primary_member && secondary_member && primary_family)
		switch(relation)
			if("spouse")
				primary_family.MarryMembers(primary_member, secondary_member)
			if("sibling")
				family_member_datum.AddSibling(spouse.family_member_datum)
				if(!length(dna.species.race_groups & spouse.dna.species.race_groups))
					secondary_member.adoption_status = TRUE
				to_chat(src, span_love("[spouse.real_name] is now my sibling."))
				to_chat(spouse, span_love("[real_name] is now my sibling."))
			if("parent")
				family_member_datum.AddChild(spouse.family_member_datum)
				if(!length(dna.species.race_groups & spouse.dna.species.race_groups))
					spouse.family_member_datum.adoption_status = TRUE
				to_chat(src, span_love("[spouse.real_name] is now my offspring."))
				to_chat(spouse, span_love("[real_name] is now my parent."))
			if("lover", "friend", "cousin")
				family_member_datum.other_relations[spouse.family_member_datum] = relation
				spouse.family_member_datum.other_relations[family_member_datum] = relation
				if(relation == "lover")
					family_member_datum.lover = spouse.family_member_datum
					spouse.family_member_datum.lover = family_member_datum
				mind?.i_know_person(spouse)
				spouse.mind?.i_know_person(src)
				to_chat(src, span_love("[spouse.real_name] is now my [relation]."))
				to_chat(spouse, span_love("[real_name] is now my [relation]."))

	return primary_family

/mob/living/carbon/human/proc/do_invisibility(timeinvis)
	animate(src, alpha = 0, time = 0 SECONDS, easing = EASE_IN)
	var/expires_at = world.time + timeinvis
	set_invisibility_expiry(expires_at)
	addtimer(CALLBACK(src, PROC_REF(finish_timed_invisibility), expires_at), timeinvis)

/mob/living/carbon/human/proc/finish_timed_invisibility(expires_at)
	if(mob_timers[MT_INVISIBILITY] != expires_at)
		return FALSE
	if(stat == DEAD)
		invisibility = initial(invisibility)
		animate(src, alpha = initial(alpha), time = 1 SECONDS, easing = EASE_IN)
		addtimer(CALLBACK(src, PROC_REF(regenerate_icons)), 1 SECONDS)
		sneak_faded = FALSE
		rogue_sneaking = FALSE
	update_sneak_invis(TRUE)
	visible_message(span_warning("[src] fades back into view."), span_notice("You become visible again."))
	return TRUE

/mob/living/carbon/human/proc/create_walk_to(duration, mob/living/walk_to)
	ADD_TRAIT(src, TRAIT_MOVEMENT_BLOCKED, VAMPIRE_TRAIT)
	walk_to_target = walk_to
	walk_to_duration = duration
	walk_to_steps_taken = 0
	walk_to_last_pos = get_turf(src)
	walk_to_cached_path = null

	// Start the walking process
	walk_to_caster()
	addtimer(CALLBACK(src, PROC_REF(remove_walk_to_trait)), 10 SECONDS)

/mob/living/carbon/human/proc/walk_to_caster()
	if(!walk_to_target || walk_to_steps_taken >= walk_to_duration)
		remove_walk_to_trait()
		return

	if(can_frenzy_move())
		var/turf/current_pos = get_turf(src)
		var/turf/target_pos = get_turf(walk_to_target)

		// Only regenerate path if we've moved to a different position or don't have a cached path
		if(!walk_to_cached_path || walk_to_last_pos != current_pos)
			walk_to_cached_path = get_path_to(src, target_pos, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), 33, 250, 1)
			walk_to_last_pos = current_pos

		var/moved = FALSE

		if(length(walk_to_cached_path))
			walk(src, 0) // Stop any existing walk
			set_glide_size(DELAY_TO_GLIDE_SIZE(total_multiplicative_slowdown()))
			step_to(src, walk_to_cached_path[1], 0)
			face_atom(walk_to_target)

			walk_to_cached_path.Cut(1, 2)
			moved = TRUE
		else
			walk_towards(src, walk_to_target, 0, total_multiplicative_slowdown())
			moved = TRUE

		if(moved)
			walk_to_steps_taken++

	addtimer(CALLBACK(src, PROC_REF(walk_to_caster)), total_multiplicative_slowdown())

/mob/living/carbon/human/proc/remove_walk_to_trait()
	REMOVE_TRAIT(src, TRAIT_MOVEMENT_BLOCKED, VAMPIRE_TRAIT)
	walk(src, 0) // Stop any walking
	walk_to_target = null
	walk_to_duration = 0
	walk_to_steps_taken = 0
	walk_to_last_pos = null
	walk_to_cached_path = null


/mob/living/carbon/human/proc/ReturnRelation(mob/living/carbon/human/stranger)
	return family_datum.ReturnRelation(src, stranger)

// Cleans all body writing off of the mob.
/mob/living/carbon/human/proc/clean_all_body_writing()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		bodypart.body_writing = ""
		if(istype(bodypart, /obj/item/bodypart/chest))
			var/obj/item/bodypart/chest/chest = bodypart
			chest.body_writing_on_buttocks = ""
			chest.body_writing_on_stomach = ""
		else if(istype(bodypart, /obj/item/bodypart/head))
			var/obj/item/bodypart/head/head = bodypart
			head.body_writing_on_neck = ""
			head.body_writing_on_mouth = ""
	for(var/obj/item/organ/organ as anything in internal_organs)
		if("body_writing" in organ.vars)
			organ.vars["body_writing"] = ""
	bodywritten = FALSE



/mob/living/carbon/human/proc/social_rank_color()
	var/rank = social_rank
	if(HAS_TRAIT(src, TRAIT_NOBLE) && rank < SOCIAL_RANK_NOBLE)
		rank = SOCIAL_RANK_MINOR_NOBLE
	switch(rank)
		if(SOCIAL_RANK_PEASANT)
			return "#91733B"
		if(SOCIAL_RANK_YEOMAN)
			return "#B1892A"
		if(SOCIAL_RANK_MINOR_NOBLE)
			return "#D09F19"
		if(SOCIAL_RANK_NOBLE)
			return "#ECB20A"
		if(SOCIAL_RANK_ROYAL)
			return "#FFBF00"
	return "#725D4C"

/mob/living/carbon/human/proc/TakeHouseName(housename)
	var/old_name = real_name
	var/first_name = real_name
	var/space = findlasttext(real_name, " ")
	if(space && !(copytext(real_name, 1, space) in GLOB.name_titles))
		first_name = copytext(real_name, 1, space)
	real_name = "[first_name] [trim(housename)]"
	name = real_name
	to_chat(src, span_notice("I am now known as [real_name]."))
	for(var/mob/living/carbon/human/M in GLOB.human_list)
		if(M.mind?.known_people?[old_name])
			M.mind.known_people -= old_name
			mind?.person_knows_me(M.mind)
