/datum/intent/fan
	name = "FAN"
	desc = "Fan yourself or another person with a cool breeze."
	icon_state = "infan"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	misscost = 0
	no_attack = TRUE
	releasedrain = 0
	blade_class = BCLASS_PUNCH

/obj/item/rogueweapon/shield/paperfan
	force = 6
	force_wielded = 6
	throwforce = 5
	name = "paper fan"
	desc = "An eastern handheld paper fan. The grip at the bottom is made of wood so that you don't tear the paper. It's often used by courtesans and bath attendants."
	icon = 'icons/roguetown/items/paperfans32.dmi'
	icon_state = "paperfan1"
	wbalance = WBALANCE_SWIFT
	wdefense = 9
	coverage = 10
	associated_skill = /datum/skill/combat/shields
	possible_item_intents = list(/datum/intent/use, /datum/intent/fan, /datum/intent/shield/block, /datum/intent/shield/bash)
	gripped_intents = null
	smeltresult = /obj/item/ash
	anvilrepair = /datum/skill/craft/sewing
	max_integrity = 150 // The working courtesan's fan
	minstr = 1
	resistance_flags = FLAMMABLE
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	wlength = WLENGTH_SHORT
	w_class = WEIGHT_CLASS_SMALL
	grid_width = 32
	grid_height = 64
	dropshrink = 0.75
	var/folded = FALSE
	var/unfolded_icon_state = "paperfan1"
	COOLDOWN_DECLARE(fan_cooldown)

/obj/item/rogueweapon/shield/paperfan/New()
	..()
	unfolded_icon_state = "paperfan[rand(1,6)]"
	apply_fold_state()

/obj/item/rogueweapon/shield/paperfan/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				if(folded)
					return list("shrink" = 0.5,"sx" = -10,"sy" = 2,"nx" = 11,"ny" = 2,"wx" = -5,"wy" = 2,"ex" = 5,"ey" = 2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
				return list("shrink" = 0.5,"sx" = -5,"sy" = 2,"nx" = 6,"ny" = 2,"wx" = -5,"wy" = 2,"ex" = 5,"ey" = 2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.5,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/paperfan/can_edit_heraldry(mob/user)
	return FALSE

/obj/item/rogueweapon/shield/paperfan/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the projectile", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	if(folded)
		return FALSE
	return ..()

/obj/item/rogueweapon/shield/paperfan/obj_fix()
	..()
	apply_fold_state()

/obj/item/rogueweapon/shield/paperfan/proc/apply_fold_state()
	if(folded)
		icon_state = "paperfanfolded1"
		associated_skill = /datum/skill/combat/maces
		possible_item_intents = list(/datum/intent/use, /datum/intent/mace/strike/wood)
		force = 6
		force_wielded = 6
		wdefense = 1
		coverage = 0
		grid_width = 32
		grid_height = 32
		parrysound = list('sound/combat/parry/parrygen.ogg')
		swingsound = BLUNTWOOSH_MED
	else
		icon_state = unfolded_icon_state
		associated_skill = /datum/skill/combat/shields
		possible_item_intents = list(/datum/intent/use, /datum/intent/fan, /datum/intent/shield/block, /datum/intent/shield/bash)
		force = 6
		force_wielded = 6
		wdefense = 9
		coverage = 10
		grid_width = 32
		grid_height = 64
		parrysound = list('sound/combat/parry/shield/towershield (1).ogg', 'sound/combat/parry/shield/towershield (2).ogg', 'sound/combat/parry/shield/towershield (3).ogg')
		swingsound = null
	if(obj_broken)
		force /= 5
		force_wielded /= 5
		wdefense /= 2
		can_parry = FALSE
	else
		can_parry = TRUE
	update_force_dynamic()
	wdefense_dynamic = wdefense
	onprop = null
	cached_appearances = null

/obj/item/rogueweapon/shield/paperfan/proc/toggle_fold(mob/living/user)
	if(!isliving(user) || user.incapacitated())
		return FALSE
	folded = !folded
	apply_fold_state()
	user.changeNext_move(CLICK_CD_MELEE)
	playsound(user, 'sound/foley/equip/scabbard_holster.ogg', 100, TRUE)
	if(folded)
		user.visible_message(span_notice("[user] snaps \the [src] shut."), span_notice("I fold \the [src] shut."))
	else
		user.visible_message(span_notice("[user] snaps \the [src] open."), span_notice("I unfold \the [src] open."))
	user.update_a_intents()
	user.update_inv_hands()
	update_icon()
	return TRUE

/obj/item/rogueweapon/shield/paperfan/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Use the USE intent on the fan in hand to fold it.")
	. += span_info("While unfolded, use the FAN intent on yourself, another person, or click the fan in your hand to fan them and cool them down.")

/obj/item/rogueweapon/shield/paperfan/pre_attack(atom/A, mob/living/user, params)
	if(..())
		return TRUE
	if(istype(user.used_intent, /datum/intent/use) && A == user)
		toggle_fold(user)
		return TRUE
	if(!folded && istype(user.used_intent, /datum/intent/fan) && isliving(A))
		fan_mob(A, user)
		return TRUE
	return FALSE

/obj/item/rogueweapon/shield/paperfan/attack_self(mob/user)
	if(isliving(user))
		var/datum/intent/active_intent = (user.get_active_held_item() == src) ? user.a_intent : user.o_intent
		if(istype(active_intent, /datum/intent/use))
			toggle_fold(user)
			return
		if(!folded && istype(active_intent, /datum/intent/fan))
			fan_mob(user, user)
			return
	return ..()

/obj/item/rogueweapon/shield/paperfan/proc/fan_mob(mob/living/target, mob/living/user)
	if(folded)
		return FALSE
	if(!isliving(target) || !isliving(user) || user.incapacitated() || !user.Adjacent(target))
		return FALSE
	if(obj_broken)
		to_chat(user, span_warning("\The [src] is too torn to fan anyone!"))
		return FALSE
	if(!COOLDOWN_FINISHED(src, fan_cooldown))
		return FALSE
	COOLDOWN_START(src, fan_cooldown, 1.5 SECONDS)
	user.changeNext_move(CLICK_CD_MELEE)
	playsound(target, "clothwipe", 50, TRUE)
	if(target == user)
		user.visible_message(span_notice("[user] fans [user.p_them()]self with \the [src]."), span_notice("I fan myself with \the [src]."))
	else
		user.visible_message(span_notice("[user] fans [target] with \the [src]."), span_notice("I fan [target] with \the [src]."))
	if(target.bodytemperature > BODYTEMP_NORMAL)
		target.adjust_bodytemperature(-20, min_temp = BODYTEMP_NORMAL)
		to_chat(target, span_notice("The cool breeze from \the [src] refreshes me."))
	return TRUE
