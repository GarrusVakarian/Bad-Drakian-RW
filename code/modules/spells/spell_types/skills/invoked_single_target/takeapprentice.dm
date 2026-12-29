/obj/effect/proc_holder/spell/invoked/takeapprentice
	name = "Take Apprentice"
	desc = "Teach an apprentice a trait and bring the corresponding skills up to Novice. Combat classes cannot become apprentices. Each character can have one mentor and one apprentice per round."
	overlay_state = "craft_buff"
	releasedrain = 50
	chargedrain = 0
	chargetime = 3 SECONDS // A charge time mostly to render it useless for putting an input on someone's screen mid combat. 
	recharge_time = 30 SECONDS
	antimagic_allowed = TRUE
	range = 1
	// Miserere mei, Deus, secundum magnam misericordiam tuam
	var/list/traits_to_skills = list (
		TRAIT_HOMESTEAD_EXPERT = list( 
			/datum/skill/labor/fishing,
			/datum/skill/labor/butchering,
			/datum/skill/labor/lumberjacking,
			/datum/skill/labor/farming,
			/datum/skill/craft/cooking,
			/datum/skill/craft/ceramics
		),
		TRAIT_SMITHING_EXPERT = list(
			/datum/skill/craft/blacksmithing,
			/datum/skill/craft/armorsmithing,
			/datum/skill/craft/weaponsmithing,
			/datum/skill/craft/ceramics,
			/datum/skill/craft/engineering,
			/datum/skill/labor/mining
		),
		TRAIT_SURVIVAL_EXPERT = list(
			/datum/skill/craft/cooking,
			/datum/skill/craft/tanning,
			/datum/skill/labor/butchering,
			/datum/skill/labor/fishing,
		),
		TRAIT_SEWING_EXPERT = list(
			/datum/skill/craft/sewing,
			/datum/skill/craft/tanning,
			/datum/skill/labor/butchering
		),
		TRAIT_ALCHEMY_EXPERT = list(
			/datum/skill/craft/alchemy
		),
		TRAIT_MEDICINE_EXPERT = list(
			/datum/skill/misc/medicine
		),
		TRAIT_SEEPRICES = list(
			/datum/skill/misc/reading, // I dunno what skills to give them as this is not a true
			/datum/skill/misc/lockpicking, // Yes I hate thieves but this should come with something
			/datum/skill/misc/stealing // Gating trait so I just give them some that make sense
		),
		TRAIT_ENGINEER = list(
			/datum/skill/craft/ceramics,
			/datum/skill/craft/engineering,
			/datum/skill/labor/lumberjacking,
			/datum/skill/labor/mining,
			/datum/skill/craft/masonry,
			/datum/skill/craft/carpentry,
			/datum/skill/craft/crafting
		)
	)

/obj/effect/proc_holder/spell/invoked/takeapprentice/proc/can_take_apprentice(mob/user, mob/living/target)
	if(!isliving(target) || QDELETED(user) || QDELETED(target))
		return FALSE
	// A stored weak reference keeps the slot used even after the other body is deleted.
	if(user.ensure_skills().my_apprentice)
		to_chat(user, span_warning("You already have an apprentice and cannot take another."))
		return FALSE
	if(target.ensure_skills().mentor)
		to_chat(user, span_warning("[target.name] already has a mentor and cannot take another."))
		return FALSE
	if(user == target)
		to_chat(user, span_warning("You cannot take yourself as an apprentice."))
		return FALSE

	// Transformed characters may keep their role only on their original body.
	var/mob/living/role_body = target.get_real_body() || target
	var/datum/job/job = SSjob.GetJob(role_body.job)
	var/datum/migrant_role/migrant = MIGRANT_ROLE(role_body.migrant_type)
	// Outfit prompts can delay advjob even after the class menu closes.
	if(role_body.advsetup || (!role_body.advjob && (length(job?.advclass_cat_rolls) || length(migrant?.advclass_cat_rolls))))
		to_chat(user, span_warning("[target.name] must finish choosing a class before becoming an apprentice."))
		return FALSE
	var/datum/advclass/subclass = role_body.advjob ? SSrole_class_handler.get_advclass_by_name(role_body.advjob) : null
	if(job?.combat_role || migrant?.combat_role || subclass?.combat_role)
		to_chat(user, span_warning("You cannot take someone with a combat class as an apprentice."))
		return FALSE
	return TRUE

/obj/effect/proc_holder/spell/invoked/takeapprentice/proc/offer_apprenticeship(mob/user, mob/living/target, list/choices)
	var/chosen_trait = input(user, "Choose a trait for [target.name] to learn.", "IMPART YOUR KNOWLEDGE") as null|anything in choices
	if(!chosen_trait || QDELETED(user) || QDELETED(target))
		return
	var/response = alert(target, "[user.name] is offering to take you as an apprentice, teaching you the basics of being a [chosen_trait]. Do you accept?", "Apprenticeship", "SERVE AND LEARN", "I REFUSE")
	if(QDELETED(user) || QDELETED(target) || !response)
		return
	if(response != "SERVE AND LEARN")
		to_chat(user, span_warning("[target.name] has declined your offer to take them as an apprentice."))
		return
	return chosen_trait

/obj/effect/proc_holder/spell/invoked/takeapprentice/cast(list/targets, mob/user = usr)
	. = ..()
	var/mob/living/target = targets[1]
	if(!can_take_apprentice(user, target))
		revert_cast()
		return

	var/list/choices = list()
	for(var/trait in traits_to_skills)
		if(HAS_TRAIT(user, trait) && !HAS_TRAIT(target, trait))
			choices += trait
	if(!length(choices))
		to_chat(user, span_warning("You do not have any traits that [target.name] can learn."))
		revert_cast()
		return

	var/chosen_trait = offer_apprenticeship(user, target, choices)
	// Roles and existing bonds can change while either player is answering.
	if(!chosen_trait || !can_take_apprentice(user, target))
		revert_cast()
		return

	ADD_TRAIT(target, chosen_trait, TRAIT_GENERIC)
	target.set_mentor(user)
	user.set_apprentice(target)
	for(var/skill in traits_to_skills[chosen_trait])
		target.adjust_skillrank_up_to(skill, SKILL_LEVEL_NOVICE)
	to_chat(target, span_greentext("[user] has taken you as an apprentice, teaching you the basics of [chosen_trait]."))
