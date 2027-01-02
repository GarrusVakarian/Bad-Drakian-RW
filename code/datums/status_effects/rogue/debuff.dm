/datum/status_effect/debuff
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/debuff/milk_haze
	id = "milk_haze"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/milk_haze
	effectedstats = list(STATKEY_INT = -1)
	duration = 10 MINUTES

/atom/movable/screen/alert/status_effect/debuff/milk_haze
	name = "Milk Haze"
	desc = "I keep thinking about another sip. It’s hard to focus on much else. −1 Intelligence."

/atom/movable/screen/alert/status_effect/debuff/milk_haze/Initialize(mapload)
	. = ..()
	var/static/icon/milk_glass = icon('icons/obj/drinks.dmi', "glass_white")
	add_overlay(milk_glass)

///////////////////////////

/datum/status_effect/debuff/hungryt1
	id = "hungryt1"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hungryt1
	effectedstats = list(STATKEY_CON = -1)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/hungryt1
	name = "Hungry"
	desc = "Hunger weakens this living body."
	icon_state = "hunger1"

/datum/status_effect/debuff/hungryt2
	id = "hungryt2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hungryt2
	effectedstats = list(STATKEY_STR = -2, STATKEY_CON = -2, STATKEY_WIL = -1)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/hungryt2
	name = "Hungry"
	desc = "This living body suffers heavily from hunger."
	icon_state = "hunger2"

/datum/status_effect/debuff/hungryt3
	id = "hungryt3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hungryt3
	effectedstats = list(STATKEY_STR = -5, STATKEY_CON = -3, STATKEY_WIL = -2)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/hungryt3
	name = "Hungry"
	desc = "My body can barely hold it!"
	icon_state = "hunger3"

/datum/status_effect/debuff/thirstyt1
	id = "thirsty1"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/thirstyt1
	effectedstats = list(STATKEY_WIL = -1)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/thirstyt1
	name = "Thirsty"
	desc = "I need water."
	icon_state = "thirst1"

/datum/status_effect/debuff/thirstyt2
	id = "thirsty2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/thirstyt2
	effectedstats = list(STATKEY_SPD = -1, STATKEY_WIL = -2)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/thirstyt2
	name = "Thirsty"
	desc = "My mouth feels much drier."
	icon_state = "thirst2"

/datum/status_effect/debuff/thirstyt3
	id = "thirsty3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/thirstyt3
	effectedstats = list(STATKEY_STR = -1, STATKEY_SPD = -2, STATKEY_WIL = -3)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/thirstyt3
	name = "Thirsty"
	desc = "I urgently need water!"
	icon_state = "thirst3"

/////////

/datum/status_effect/debuff/uncookedfood
	id = "uncookedfood"
	effectedstats = null
	duration = 1

/mob/living/proc/can_eat_raw_food()
	return HAS_TRAIT(src, TRAIT_NASTY_EATER) || HAS_TRAIT(src, TRAIT_ORGAN_EATER) || HAS_TRAIT(src, TRAIT_WILD_EATER) || HAS_TRAIT(src, TRAIT_RAW_EATER)

/datum/status_effect/debuff/uncookedfood/on_apply()
	if(owner.can_eat_raw_food())
		return ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.add_nausea(100)
	return ..()

/datum/status_effect/debuff/badmeal
	id = "badmeal"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/badmeal/on_apply()
	owner.add_stress(/datum/stressevent/badmeal)
	return ..()

/datum/status_effect/debuff/burnedfood
	id = "burnedfood"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/burnedfood/on_apply()
	if(HAS_TRAIT(owner, TRAIT_NASTY_EATER))
		return ..()
	owner.add_stress(/datum/stressevent/burntmeal)
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.add_nausea(100)
	return ..()

/datum/status_effect/debuff/rotfood
	id = "rotfood"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/rotfood/on_apply()
	if(HAS_TRAIT(owner, TRAIT_NASTY_EATER) || HAS_TRAIT(owner, TRAIT_ROT_EATER))
		return ..()
	owner.add_stress(/datum/stressevent/rotfood)
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.add_nausea(200)
	return ..()

/datum/status_effect/debuff/bleeding
	id = "bleedingt1"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/bleedingt1
	effectedstats = list(STATKEY_SPD = -1)
	duration = -1
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/bleedingt1
	name = "Dizzy"
	desc = ""
	icon_state = "bleed1"

/datum/status_effect/debuff/bleedingworse
	id = "bleedingt2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/bleedingt2
	effectedstats = list(STATKEY_STR = -1, STATKEY_SPD = -2)
	duration = -1
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/bleedingt2
	name = "Faint"
	desc = ""
	icon_state = "bleed2"

/datum/status_effect/debuff/bleedingworst
	id = "bleedingt3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/bleedingt3
	effectedstats = list(STATKEY_STR = -3, STATKEY_SPD = -4)
	duration = -1
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/bleedingt3
	name = "Drained"
	desc = ""
	icon_state = "bleed3"

/datum/status_effect/debuff/sleepytime
	id = "sleepytime"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sleepytime
	needs_processing = FALSE

/datum/status_effect/debuff/sleepytime/t2
	id = "sleepytime2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sleepytimet2

/datum/status_effect/debuff/sleepytime/t3
	id = "sleepytime3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sleepytimet3

/datum/status_effect/debuff/sleepytime/t3/on_apply()
	. = ..()
	// Bad Drakian adjustment: no stamina recovery penalty and not movement speed loss
	// owner.add_movespeed_modifier("SLEEP_TIER3", update=TRUE, priority=100, multiplicative_slowdown=1.25)

/datum/status_effect/debuff/sleepytime/t3/on_remove()
	owner.remove_movespeed_modifier("SLEEP_TIER3")
	return ..()

/atom/movable/screen/alert/status_effect/debuff/netted
	name = "Net"
	desc = "A net was thrown on me... My movment is hampered!"
	icon_state = "muscles"

/datum/status_effect/debuff/netted
	id = "net"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/netted
	effectedstats = list(STATKEY_SPD = -5, STATKEY_WIL = -2)
	duration = 30 SECONDS

/atom/movable/screen/alert/status_effect/debuff/sleepytime
	name = "Tired"
	desc = "I should get some rest."
	icon_state = "sleepy"

/atom/movable/screen/alert/status_effect/debuff/sleepytimet2
	name = "Fatigued"
	desc = "When was the last time I even slept...?"
	icon_state = "sleepy2"

/atom/movable/screen/alert/status_effect/debuff/sleepytimet3
	name = "Exhausted"
	desc = "Just... one little quick nap... five minute rest... please..."
	icon_state = "sleepy3"

/datum/status_effect/debuff/muscle_sore
	id = "muscle_sore"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/muscle_sore
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1)

/atom/movable/screen/alert/status_effect/debuff/muscle_sore
	name = "Muscle Soreness"
	desc = "My muscles need some sleep to recover."
	icon_state = "muscles"

/datum/status_effect/debuff/sunder_stacks
	id = "sundered"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sunder_stacks
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)	//Slightly punishing.
	duration = 10 SECONDS	//Punishing and tied to the duration of your sundering stacks.

/atom/movable/screen/alert/status_effect/debuff/sunder_stacks
	name = "Sundered!"
	desc = "Something has been taken from me, and it will take time to recover."
	icon_state = "luxstrain"

/datum/status_effect/debuff/devitalised
	id = "devitalised"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/devitalised
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)	//Slightly punishing.
	duration = 15 MINUTES	//Punishing, same time as revival, but mildly less punishing than revival itself.

/datum/status_effect/debuff/devitalised/lux_ripped
	id = "lux_ripped"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/devitalised/lux_ripped
	effectedstats = list(STATKEY_STR = -5, STATKEY_WIL = -5, STATKEY_CON = -5, STATKEY_SPD = -5, STATKEY_LCK = -5)	//apparently zizite miraclists killing people is BAD so we have to make the debuff so much worse than death to encourage people to just lacrima rather than remove gorget neck chop. this also prevents necromancers from doing a lacrima circle-jerk to farm lux. have fun.
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/debuff/devitalised
	name = "Devitalised"
	desc = "Something has been taken from me, and it will take time to recover."

/atom/movable/screen/alert/status_effect/debuff/devitalised/lux_ripped
	name = "Lux Ripped"
	desc = "The very essence of my lyfe was roughly torn from me."

/datum/status_effect/buff/seelie/sad
	id = "Seelie Curse"
	alert_type = /atom/movable/screen/alert/status_effect/buff/seelie/sad
	effectedstats = list(STATKEY_LCK = -2)
	duration = 60 SECONDS

/atom/movable/screen/alert/status_effect/buff/seelie/sad
	name = "Seelie Curse"
	desc = "A nearby Seelie has spread their poor mood unto me."
	icon_state = "stressb"

/datum/status_effect/debuff/seelie_wing_curse
	id = "seelie_wing_curse"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/seelie_wing_curse
	effectedstats = list(STATKEY_LCK = -2)
	duration = 4 MINUTES

/atom/movable/screen/alert/status_effect/debuff/seelie_wing_curse
	name = "Curse of the Seelie"
	desc = "I've been cursed for my horrific deed..."
	icon_state = "stressb"

/datum/status_effect/debuff/vamp_dreams
	id = "sleepytime"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/vamp_dreams
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/vamp_dreams
	name = "Insight"
	desc = "With some sleep in a coffin I feel like I could become better."
	icon_state = "sleepy"

/datum/status_effect/debuff/ritualdefiled
	id = "ritualdefiled"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritualdefiled
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)
	duration = 30 MINUTES // Punishing AS FUCK, but not as punishing as being dead.


/atom/movable/screen/alert/status_effect/debuff/ritualdefiled
	name = "Tainted Lux"
	desc = "My Lux has been tainted in a vile heretic ritual."

/// SURRENDERING DEBUFFS

/datum/status_effect/debuff/breedable
	id = "breedable"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/breedable
	duration = 60 SECONDS

/datum/status_effect/debuff/breedable/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_CRITICAL_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_BLOOD_RESISTANCE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/breedable/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_CRITICAL_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_BLOOD_RESISTANCE, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/debuff/breedable
	name = "Obedient"
	desc = "They won't hurt me too much..."

/datum/status_effect/debuff/submissive
	id = "submissive"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/submissive
	duration = 60 SECONDS

/datum/status_effect/debuff/submissive/on_apply()
	. = ..()
	owner.add_movespeed_modifier("SUBMISSIVE", multiplicative_slowdown = 6)

/datum/status_effect/debuff/submissive/on_remove()
	. = ..()
	owner.remove_movespeed_modifier("SUBMISSIVE")

/atom/movable/screen/alert/status_effect/debuff/submissive
	name = "Conformable"
	desc = "Falling in line is my only choice."

/datum/status_effect/debuff/yield_prompt
	id = "yieldprompt"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/yield_prompt
	duration = 20 SECONDS

/datum/status_effect/debuff/yield_prompt/on_apply()
	if(isliving(owner) && owner.has_flaw(/datum/charflaw/compliant))
		var/mob/living/living_owner = owner
		living_owner.submit(TRUE)
		return FALSE
	return ..()

/atom/movable/screen/alert/status_effect/debuff/yield_prompt
	name = "Yield?"
	desc = "I am being told to yield, shall I comply? Or will I continue to fight!"
	icon_state = "compliance"
	alert_group = ALERT_DEBUFF

/atom/movable/screen/alert/status_effect/debuff/yield_prompt/handle_click(location, control, params)
	if(!usr || !usr.client)
		return FALSE
	var/mob/user = usr
	var/paramslist = params2list(params)
	if(paramslist["shift"] && paramslist["left"]) // screen objects don't do the normal Click() stuff so we'll cheat
		examine_ui(user)
		return FALSE
	var/mob/living/L = usr
	if(!istype(L))
		return
	L.submit()
	L.remove_status_effect(attached_effect)

/datum/status_effect/debuff/chilled
	id = "chilled"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/chilled
	effectedstats = list(STATKEY_SPD = -5, STATKEY_STR = -2, STATKEY_WIL = -2)
	duration = 15 SECONDS

/atom/movable/screen/alert/status_effect/debuff/chilled
	name = "Chilled"
	desc = "I can barely feel my limbs!"
	icon_state = "chilled"


/datum/status_effect/debuff/ritesexpended
	id = "ritesexpended"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritesexpended
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/debuff/ritesexpended
	name = "Rites Complete"
	desc = "It will take time before I can next perform a rite."
	icon_state = "ritesexpended"

/datum/status_effect/debuff/ritesexpended_heavy
	id = "ritesexpended_heavy"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritesexpended_heavy
	duration = 1 HOURS

/atom/movable/screen/alert/status_effect/debuff/ritesexpended_heavy
	name = "Rites Complete"
	desc = "It will take a lot of time before I can perform a next rite. I am drained."
	icon_state = "ritesexpended"

/datum/status_effect/debuff/ritesexpended_lesser
	id = "ritesexpended_lesser"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritesexpended_lesser
	duration = 5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/ritesexpended_lesser
	name = "Rites Complete"
	desc = "It will be a short period before I can perform another rite."
	icon_state = "ritesexpended"

/datum/status_effect/debuff/call_to_arms
	id = "call_to_arms"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/call_to_arms
	effectedstats = list(STATKEY_WIL = -2, STATKEY_CON = -2)
	duration = 2.5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/call_to_arms
	name = "Ravox's Call to Arms"
	desc = "His voice keeps ringing in your ears, rocking your soul.."
	icon_state = "call_to_arms"

/datum/status_effect/debuff/ravox_burden
	id = "ravox_burden"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ravox_burden
	effectedstats = list(STATKEY_SPD = -2, STATKEY_WIL = -3)
	duration = 12 SECONDS

/atom/movable/screen/alert/status_effect/debuff/ravox_burden
	name = "Ravox's Burden"
	desc = "My arms and legs are restrained by divine chains!\n"
	icon_state = "restrained"

/datum/status_effect/debuff/call_to_slaughter
	id = "call_to_slaughter"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/call_to_slaughter
	effectedstats = list(STATKEY_WIL = -2, STATKEY_CON = -2)
	duration = 2.5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/call_to_slaughter
	name = "Call to Slaughter"
	desc = "A putrid rotting scent fills your nose as Graggar's call for slaughter rattles you to your core.."
	icon_state = "call_to_slaughter"

//For revive - your body DIDN'T rot, but it did suffer damage. Unlike being rotted, this one is only timed. Not forever.
/datum/status_effect/debuff/revived
	id = "revived"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/revived
	effectedstats = list(STATKEY_STR = -1, STATKEY_PER = -1, STATKEY_INT = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)
	duration = 15 MINUTES		//Should be long enough to stop someone from running back into battle. Plus, this stacks with body-rot debuff. RIP.

/atom/movable/screen/alert/status_effect/debuff/revived
	name = "Revival Sickness"
	desc = "You felt lyfe itself course through you, restoring your lux and your essance. You.. live - but your body aches. It still needs time to recover.."
	icon_state = "revived"

//For de-rot - your body ROTTED. Harsher penalty for longer, can be fully off-set with a cure-rot potion.
/datum/status_effect/debuff/rotted
	id = "rotted_body"
	examine_text = "<font color='#2c8b00'>SUBJECTPRONOUN is frail and unnaturally pale, moving with the hesitant stiffness of one whose body has only recently remembered how to live.</font>"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/rotted
	effectedstats = list(STATKEY_STR = -2, STATKEY_PER = -2, STATKEY_INT = -2, STATKEY_WIL = -2, STATKEY_CON = -2, STATKEY_SPD = -2, STATKEY_LCK = -2)
	duration = 30 MINUTES	//Back to a temporary 30 min duration. It hurts.

/atom/movable/screen/alert/status_effect/debuff/rotted
	name = "Body Rot Paralysis"
	desc = "You came back from death, but everything aches.. you can feel it in your muscles. Even in your nose, you can smell something putrid and foul. You live yet, but at what cost..?"
	icon_state = "rotted_body"

//Replaces the flat-stat change, this should ONLY apply to zombies who have been dead for some time. Makes them easier to kill.
/datum/status_effect/debuff/rotted_zombie
	id = "rotted_zombie"
	examine_text = "<font color='#2c8b00'>SUBJECTPRONOUN is marked by unmistakable signs of unnatural decay. An ill omen whispers that this corpse may yet walk again.</font>"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/rotted_zombie
	effectedstats = list(STATKEY_CON = -8)
	//No duration = infinate in time - this is removed on de-rot miricle OR de-rot surgery. Won't be applied unless you've been a zombie for ~20 min.

/atom/movable/screen/alert/status_effect/debuff/rotted_zombie
	name = "Decomposing Corpse"
	desc = "You've been dead for some time.. your body is finally starting to give out on you."
	icon_state = "rotted_body"	//Temp holdover, no idea what I'd do for a new icon for this.

/datum/status_effect/debuff/dazed
	id = "dazed"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed
	effectedstats = list(STATKEY_PER = -2, STATKEY_INT = -2)
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/debuff/dazed/shield
	effectedstats = list(STATKEY_PER = -3, STATKEY_LCK = -1)
	duration = 8 SECONDS

/datum/status_effect/debuff/dazed/unarmed
	effectedstats = list(STATKEY_INT = -2, STATKEY_LCK = -1)
	duration = 10 SECONDS

/atom/movable/screen/alert/status_effect/debuff/dazed
	name = "Dazed"
	desc = "You've been smacked on the head very hard. Which way is left, again?"
	icon_state = "dazed"

/// wrestler verison of daze////
/datum/status_effect/debuff/dazed/stunner
	id = "discombobulated"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed
	effectedstats = list(STATKEY_CON = -2, STATKEY_INT = -2)
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/debuff/cold
	id = "Frostveiled"
	alert_type =  /atom/movable/screen/alert/status_effect/debuff/cold
	effectedstats = list(STATKEY_SPD = -2)
	duration = 12 SECONDS
	var/cold_color = "#88BFFF"

/datum/status_effect/debuff/cold/on_apply()
	if(!..())
		return FALSE
	if(type == /datum/status_effect/debuff/cold/greater || !owner.has_status_effect(/datum/status_effect/debuff/cold/greater))
		owner.add_atom_colour(cold_color, TEMPORARY_COLOUR_PRIORITY)
	return TRUE

/datum/status_effect/debuff/cold/on_remove()
	if(owner.atom_colours?[TEMPORARY_COLOUR_PRIORITY] == cold_color)
		var/other_type = type == /datum/status_effect/debuff/cold/greater ? /datum/status_effect/debuff/cold : /datum/status_effect/debuff/cold/greater
		var/datum/status_effect/debuff/cold/other = owner.has_status_effect(other_type)
		if(istype(other) && !QDELETED(other))
			owner.add_atom_colour(other.cold_color, TEMPORARY_COLOUR_PRIORITY)
		else
			owner.remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, cold_color)
	return ..()

/atom/movable/screen/alert/status_effect/debuff/cold
	name = "Cold"
	desc = "Something has chilled me to the bone! It's hard to move."
	icon_state = "muscles"

/datum/status_effect/debuff/cold/greater
	id = "Frozen"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/cold/greater
	effectedstats = list(STATKEY_SPD = -3)
	duration = 20 SECONDS
	cold_color = "#64A0FF"

/atom/movable/screen/alert/status_effect/debuff/cold/greater
	name = "Frozen"
	desc = "An intense cold has seized my body! I can barely move."
	icon_state = "muscles"

/datum/status_effect/debuff/blackvitae
	id = "blackvitae"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/blackvitae
	duration = 20 SECONDS

/atom/movable/screen/alert/status_effect/debuff/blackvitae
	name = "Bloodrot"
	desc = span_bloody("BLACKENED ROT SEEPS INTO MY WOUNDS! IT HURTS, IT HURTS, IT HURTS, IT HURTS!!")
	icon_state = "ritesexpended"

/datum/status_effect/debuff/blackvitae/on_apply()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/human/target = owner
		var/newcolor = rgb(67, 67, 67)
		var/datum/physiology/phy = target.physiology
		phy.bleed_mod *= 2
		phy.pain_mod *= 2
		target.add_atom_colour(newcolor, TEMPORARY_COLOUR_PRIORITY)
		addtimer(CALLBACK(target, TYPE_PROC_REF(/atom, remove_atom_colour), TEMPORARY_COLOUR_PRIORITY, newcolor), 20 SECONDS)

/datum/status_effect/debuff/blackvitae/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/human/target = owner
		var/datum/physiology/phy = target.physiology
		phy.bleed_mod /= 2
		phy.pain_mod /= 2

/*/atom/movable/screen/alert/status_effect/debuff/dazed/shield
	name = "Dazed by fencer's wrap"
	desc = "That stupid piece of cloth is so distracting! It pisses me off!"
	icon_state = "dazed" */

///// Freifechter Daze Variants /////
/datum/status_effect/debuff/dazed/longsword
	id = "durchlauffen"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/longsword
	effectedstats = list(STATKEY_SPD = -3, STATKEY_INT = -1)
	duration = 10 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/longsword
	name = "CAN'T FUCKING BREATHE"
	desc = "HOW THE FUCK DID THEY DO THAT?! MY EARS RING, MY BREATHING IS HEAVY."
	icon_state = "mstrike"

/datum/status_effect/debuff/dazed/longsword2h
	id = "zorn ort"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/longsword2h
	effectedstats = list(STATKEY_PER = -4, STATKEY_LCK = -3)
	duration = 16 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/longsword2h
	name = "CAN'T FUCKING SEE"
	desc = "HOW THE FUCK DID THEY DO THAT?! MY EYE!!"
	icon_state = "mstrike"

/datum/status_effect/debuff/dazed/freisabre
	id = "uszkodzić"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/freisabre
	effectedstats = list(STATKEY_STR = -2, STATKEY_SPD = -3)
	duration = 16 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/freisabre
	name = "Master Strike"
	desc = "How the fuck did they do that!? My wrist!"
	icon_state = "mstrike"

/datum/status_effect/debuff/dazed/swipe
	id = "clinch & swipe"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/swipe
	effectedstats = list(STATKEY_CON = -4, STATKEY_STR = -1)
	duration = 1.5 SECONDS	//Should last BARELY ENOUGH for someone who's actively grappling and swiping you to get a constant refresh of the dedbuff, otherwise it's useless.
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/swipe
	name = "Clinched and Swiped!"
	desc = "Urgh! My face! My grip is weakened!"
	icon_state = "swiped"

/datum/status_effect/debuff/dazed/saigasplitter
	id = "saigasplitter"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/saigasplitter
	effectedstats = list(STATKEY_LCK = -3, STATKEY_INT = -3)
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/saigasplitter
	name = "THROAT-CHECKED"
	desc = "THAT PIECE OF SHIT BARBARIAN! MY LUNGS ARE ON FIRE - I CAN'T THINK STRAIGHT."
	icon_state = "mstrike"

/datum/status_effect/debuff/staggered
	id = "staggered"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/staggered
	effectedstats = list(STATKEY_PER = -2, STATKEY_SPD = -2, STATKEY_CON = -2)
	duration = 10 SECONDS

/atom/movable/screen/alert/status_effect/debuff/staggered
	name = "Staggered"
	desc = "You've been smacked by something big. The force of impact has left you staggered."
	icon_state = "dazed"

/datum/status_effect/debuff/staggered/on_apply()
		. = ..()
		var/mob/living/carbon/C = owner
		C.add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, multiplicative_slowdown = 1.5)

/datum/status_effect/debuff/staggered/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)

/datum/status_effect/debuff/excomm
	id = "Excommunicated!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/excomm
	effectedstats = list(STATKEY_LCK = -2, STATKEY_INT = -2, STATKEY_SPD = -1, STATKEY_WIL = -1, STATKEY_CON = -1)
	duration = -1

/atom/movable/screen/alert/status_effect/debuff/excomm
	name = "Excommunicated!"
	desc = "The Ten have forsaken me!"
	icon_state = "muscles"
	color ="#6d1313"

/datum/status_effect/debuff/apostasy
	id = "Apostasy!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/apostasy
	effectedstats = list(STATKEY_LCK = -5, STATKEY_INT = -3, STATKEY_PER = -2, STATKEY_SPD = -2, STATKEY_WIL = -2, STATKEY_CON = -2)
	duration = -1
	var/resistant = FALSE
	var/original_devotion = 0
	var/original_prayer_effectiveness = 0
	var/original_passive_devotion_gain = 0
	var/original_passive_progression_gain = 0

/datum/status_effect/debuff/apostasy/on_creation(mob/living/new_owner, resistant = FALSE)
	src.resistant = resistant
	return ..()

/datum/status_effect/debuff/apostasy/on_apply()
	. = ..()
	if(!ishuman(owner))
		return FALSE
	var/mob/living/carbon/human/H = owner
	if(!H.devotion)
		return FALSE

	var/datum/devotion/D = H.devotion
	original_devotion = D.devotion
	original_prayer_effectiveness = D.prayer_effectiveness
	original_passive_devotion_gain = D.passive_devotion_gain
	original_passive_progression_gain = D.passive_progression_gain

	if(resistant)
		D.devotion = original_devotion * 0.5
		D.prayer_effectiveness = original_prayer_effectiveness * 0.5
		D.passive_devotion_gain = original_passive_devotion_gain * 0.5
		D.passive_progression_gain = original_passive_progression_gain * 0.5
	else
		D.devotion = 0
		D.prayer_effectiveness = 0
		D.passive_devotion_gain = 0
		D.passive_progression_gain = 0

	to_chat(H, span_boldnotice("I have been excommunicated. I am now unable to gain devotion."))
	return ..()

/datum/status_effect/debuff/apostasy/on_remove()
	. = ..()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(H.devotion)
			var/datum/devotion/D = H.devotion
			D.devotion = original_devotion
			D.prayer_effectiveness = original_prayer_effectiveness
			D.passive_devotion_gain = original_passive_devotion_gain
			D.passive_progression_gain = original_passive_progression_gain

		to_chat(H, span_boldnotice("I have been welcomed back to the Church. I am now able to gain devotion again."))

/atom/movable/screen/alert/status_effect/debuff/apostasy
	name = "Apostasy!"
	desc = "Shame upon the member of clergy!"
	icon_state = "debuff"
	color ="#7a0606"

/datum/status_effect/debuff/hereticsermon
	id = "Heretic on sermon!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hereticsermon
	effectedstats = list(STATKEY_INT = -2, STATKEY_SPD = -2, STATKEY_LCK = -2)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/debuff/hereticsermon
	name = "Heretic on sermon!"
	desc = "I was on the sermon. My patron is not proud of me."
	icon_state = "debuff"
	color ="#af9f9f"

/datum/status_effect/debuff/necrandeathdoorwilloss
	id = "Necran Deathly calm!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/necranwilloss
	effectedstats = list(STATKEY_WIL = -4)
	tick_interval = 5 SECONDS

/datum/status_effect/debuff/necrandeathdoorwilloss/on_apply()
	. = ..()
	owner.add_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING, multiplicative_slowdown = PULL_PRONE_SLOWDOWN)
	ADD_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/necrandeathdoorwilloss/on_remove()
	. = ..()
	owner.remove_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING)
	REMOVE_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/necrandeathdoorwilloss/process()
	.=..()
	owner.energy_add(-1)	//being in death's edge drains energy from people
	var/area/rogue/our_area = get_area(owner)
	if(isnull(our_area) || !(our_area.necra_area))
		owner.remove_status_effect(src)

/atom/movable/screen/alert/status_effect/debuff/necranwilloss
	name = "Necran Deathly calm!"
	desc = "I am on the edge of my lady's realm. My motivation slackens with such deathly tranquility."
	icon_state = "debuff"
	color ="#af9f9f"

/datum/status_effect/debuff/deathdoorwilloss
	id = "Deathly calm!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/deathdoorwilloss
	effectedstats = list(STATKEY_WIL = -8)
	tick_interval = 5 SECONDS

/datum/status_effect/debuff/deathdoorwilloss/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/deathdoorwilloss/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/deathdoorwilloss/process()
	.=..()
	owner.energy_add(-1)	//being in death's edge drains energy from people
	var/area/rogue/our_area = get_area(owner)
	if(isnull(our_area) || !(our_area.necra_area))
		owner.remove_status_effect(src)

/atom/movable/screen/alert/status_effect/debuff/deathdoorwilloss
	name = "Deathly calm!"
	desc = "I am on the edge of Death's realm. It is hard to feel motivated with such deathly tranquility."
	icon_state = "debuff"
	color ="#af9f9f"

/atom/movable/screen/alert/status_effect/emberwine
	name = "Aphrodesiac"
	desc = "The warmth is spreading through my body..."
	icon_state = "emberwine"

/datum/status_effect/debuff/emberwine
	id = "emberwine"
	effectedstats = list("strength" = -1, "willpower" = -2, "speed" = -2, "intelligence" = -3)
	duration = 1 MINUTES
	alert_type = /atom/movable/screen/alert/status_effect/emberwine

/* Kockout */
/datum/status_effect/debuff/knockout
	id = "knockout"
	effectedstats = null
	alert_type = null
	duration = 12 SECONDS
	var/time = 0

/datum/status_effect/debuff/knockout/tick()
	time += 1
	switch(time)
		if(3)
			if(prob(50)) //You don't always know...
				var/msg = pick("I feel sleepy...", "I feel relaxed.", "My eyes feel a little heavy.")
				to_chat(owner, span_warn(msg))

		if(5)
			if(prob(50))
				owner.Slowdown(20)
			else
				owner.Slowdown(10)
		if(8)
			if(iscarbon(owner))
				var/mob/living/carbon/C = owner
				var/msg = pick("yawn", "cough", "clearthroat")
				C.emote(msg, forced = TRUE)
		if(12)
			// it's possible that stacking effects delay this.
			// If we hit 12 regardless we end
			Destroy()

/datum/status_effect/debuff/knockout/on_remove()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		if(C.IsSleeping()) //No need to add more it's already pretty long.
			return ..()
		C.SetSleeping(20 SECONDS)
	..()

/atom/movable/screen/alert/status_effect/debuff/knockout
	name = "Drowsy"

/datum/status_effect/debuff/lost_naledi_mask
	id = "naledimask"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/naledimask
	effectedstats = list(STATKEY_WIL = -3, STATKEY_LCK = -3)

/atom/movable/screen/alert/status_effect/debuff/naledimask
	name = "Lost Mask"
	desc = "Djinns and daemons may claim me at any moment without the mask. It is not safe."
	icon_state = "muscles"

/datum/status_effect/debuff/lost_shaman_hood
	id = "shaman_hood"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/shamanhood
	effectedstats = list(STATKEY_WIL = -3, STATKEY_LCK = -3)

/atom/movable/screen/alert/status_effect/debuff/shamanhood
	name = "Lost Hood"
	desc = "The sacred hood is lost. I feel frail and sapped without it."

/datum/status_effect/debuff/lost_oath_ring
	id = "oath_ring"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/oath_ring
	effectedstats = list(STATKEY_PER = -2, STATKEY_INT = -2)

/atom/movable/screen/alert/status_effect/debuff/oath_ring
	name = "Lost Oathmark"
	desc = "The proof of my oath... it's gone!"

///////////////////////
/// CLIMBING STUFF ///
/////////////////////

/// OPEN SPACE TURF BASED CLIMBING, MOB DRAG-DROP TILE
/datum/status_effect/debuff/climbing_lfwb
	id = "climbing_lfwb"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/climbing_lfwb
	tick_interval = 10
	var/stamcost = 30
	var/stamcost_final = 30
	var/mob/living/carbon/human/climber

/datum/status_effect/debuff/climbing_lfwb/on_creation(mob/living/new_owner, new_stamcost)
	stamcost = new_stamcost
	return ..()

/datum/status_effect/debuff/climbing_lfwb/on_apply()
	. = ..()
	climber = owner
	climber.climbing = TRUE
	climber.put_in_hands(new /obj/item/clothing/wall_grab, TRUE, FALSE, TRUE) // gotta have new before /obj/... , otherwise its gonna die

/datum/status_effect/debuff/climbing_lfwb/tick() // do we wanna do this shit every single second? I guess we do boss
	. = ..()
	climber = owner
	if((istype(climber.backr, /obj/item/clothing/climbing_gear)) || (istype(climber.backl, /obj/item/clothing/climbing_gear)))
		stamcost_final = stamcost / 2
		climber.stamina_add(stamcost_final) // every tick interval this much stamina is deducted
	else
		stamcost_final = stamcost
		climber.stamina_add(stamcost_final) // every tick interval this much stamina is deducted
//	to_chat(climber, span_warningbig("[stamcost_final] REMOVED!")) // debug msg
	var/turf/tile_under_climber = climber.loc
	var/list/random_shit_under_climber = list()
	for(var/obj/structure/flora/newbranch/branch in climber.loc)
		random_shit_under_climber += branch
	for(var/obj/machinery/light/rogue/chand/chandelier in climber.loc)
		random_shit_under_climber += chandelier
	for(var/obj/structure/kybraxor/fucking_hatch in climber.loc)
		random_shit_under_climber += fucking_hatch
	if(!istype(tile_under_climber, /turf/open/transparent/openspace))// if we aren't on open space turf, remove debuff (aka our feet are on solid shi or water)
		climber.remove_status_effect(/datum/status_effect/debuff/climbing_lfwb)
	if(random_shit_under_climber.len) // branches dont remove open space turf, so we have to check for it separately
		climber.remove_status_effect(/datum/status_effect/debuff/climbing_lfwb)
	else if(climber.stamina >= climber.max_stamina) // if we run out of green bar stamina, we fall
		to_chat(climber, span_dead("I can't hold onto the ledge for any longer!"))
		climber.remove_status_effect(/datum/status_effect/debuff/climbing_lfwb)
		tile_under_climber.zFall(climber)


/datum/status_effect/debuff/climbing_lfwb/on_remove()
	. = ..()
	climber = owner
	climber.climbing = FALSE
	climber.reset_offsets("wall_press")
	if(climber.is_holding_item_of_type(/obj/item/clothing/wall_grab)) // the slop slops itself holy shit
		for(var/obj/item/clothing/wall_grab/I in climber.held_items)
			if(istype(I, /obj/item/clothing/wall_grab))
				qdel(I)
				return

/atom/movable/screen/alert/status_effect/debuff/climbing_lfwb
	name = "Climbing..."
	desc = "Guess what, you are climbing, buddy."
	icon_state = "muscles"

/datum/status_effect/debuff/mesmerised
	id = "mesmerised"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/mesmerised
	effectedstats = list(STATKEY_STR = -2, STATKEY_LCK = -2, STATKEY_PER = -2, STATKEY_SPD = -2)
	duration = 30 SECONDS

/atom/movable/screen/alert/status_effect/debuff/mesmerised
	name = "Mesmerised"
	desc = span_warning("Their beauty is otherworldly..")
	icon_state = "acid"

/////////////////////////
///HARPY FLIGHT STUFF///
///////////////////////

/// Handles altitude changes for mobs in flight.
/datum/status_effect/debuff/winged_flight
	var/changing_altitude = FALSE

/datum/status_effect/debuff/winged_flight/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_MOB_FLIGHT_MOVE, PROC_REF(on_flight_move))

/datum/status_effect/debuff/winged_flight/on_remove()
	UnregisterSignal(owner, COMSIG_MOB_FLIGHT_MOVE)
	return ..()

/datum/status_effect/debuff/winged_flight/proc/on_flight_move(datum/source, direction)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(change_altitude), direction)
	return COMPONENT_HANDLED_FLIGHT_MOVE

/datum/status_effect/debuff/winged_flight/proc/can_change_altitude(direction)
	return owner.is_flying() && owner.stat == CONSCIOUS && !owner.resting && (owner.mobility_flags & MOBILITY_STAND) && !owner.buckled && !owner.pulledby && isturf(owner.loc)

/datum/status_effect/debuff/winged_flight/proc/get_flight_passenger()
	return null

/datum/status_effect/debuff/winged_flight/proc/get_altitude_travel_time(direction)
	return direction == UP ? 1.5 SECONDS : 0.75 SECONDS

/datum/status_effect/debuff/winged_flight/proc/get_altitude_stamina_cost(direction)
	return direction == UP ? max(10 - owner.get_skill_level(/datum/skill/misc/athletics), 1) : 0

/datum/status_effect/debuff/winged_flight/proc/prepare_altitude_change(direction, travel_time)
	return move_after(owner, travel_time, target = owner)

/datum/status_effect/debuff/winged_flight/proc/change_altitude(direction)
	if(changing_altitude || (direction != UP && direction != DOWN) || !can_change_altitude(direction))
		return FALSE
	var/mob/living/flyer = owner
	var/mob/living/passenger = get_flight_passenger()
	if(length(flyer.buckled_mobs) != (passenger ? 1 : 0) || (flyer.pulling && flyer.pulling != passenger))
		to_chat(flyer, span_warning("I cannot change altitude with this load."))
		return FALSE
	var/turf/destination = get_step_multiz(flyer, direction)
	if(!flyer.canZMove(direction, destination))
		to_chat(flyer, span_warning("There is no clear passage in that direction."))
		return FALSE

	var/travel_time = get_altitude_travel_time(direction)
	var/stamina_cost = get_altitude_stamina_cost(direction)
	if(passenger)
		travel_time *= 2
		stamina_cost *= 2
	if(stamina_cost && flyer.stamina + stamina_cost >= flyer.max_stamina)
		to_chat(flyer, span_warning("I am too tired to climb higher."))
		return FALSE

	changing_altitude = TRUE
	var/start_z = flyer.z
	var/atom/movable/initial_pull = flyer.pulling
	var/prepared = prepare_altitude_change(direction, travel_time)
	if(QDELETED(src) || QDELETED(flyer))
		return FALSE
	changing_altitude = FALSE
	if(!prepared || !can_change_altitude(direction) || flyer.z != start_z || flyer.pulling != initial_pull || passenger != get_flight_passenger() || length(flyer.buckled_mobs) != (passenger ? 1 : 0))
		return FALSE
	// Use our current tile so we can steer during the climb or descent.
	destination = get_step_multiz(flyer, direction)
	if(!flyer.canZMove(direction, destination))
		return FALSE
	if(stamina_cost && flyer.stamina + stamina_cost >= flyer.max_stamina)
		return FALSE

	// Move the carrier first so moving the rider onto them preserves the grab.
	flyer.forceMove(destination)
	if(!QDELETED(passenger) && passenger.buckled == flyer && flyer.loc == destination)
		passenger.forceMove(destination)
	if(stamina_cost)
		flyer.stamina_add(stamina_cost)
	return TRUE

/// Altitude controls for forms that are already airborne. Their bodies own the movement flags.
/datum/status_effect/debuff/winged_flight/innate
	id = "innate_flight"
	alert_type = null
	status_type = STATUS_EFFECT_UNIQUE
	needs_processing = FALSE
	on_remove_on_mob_delete = TRUE
	var/altitude_travel_time

/datum/status_effect/debuff/winged_flight/innate/on_creation(mob/living/new_owner, travel_time)
	altitude_travel_time = travel_time
	return ..()

/datum/status_effect/debuff/winged_flight/innate/get_altitude_travel_time(direction)
	return altitude_travel_time

/datum/status_effect/debuff/winged_flight/innate/get_altitude_stamina_cost(direction)
	return 0

/datum/status_effect/debuff/winged_flight/innate/prepare_altitude_change(direction, travel_time)
	owner.visible_message(span_notice("[owner] begins to [direction == UP ? "ascend" : "descend"]!"), span_notice("You take flight..."))
	return ..()

/datum/status_effect/debuff/seelie_flight
	parent_type = /datum/status_effect/debuff/winged_flight
	id = "seelie_flight"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/seelie_flight
	var/started_flight = FALSE

/datum/status_effect/debuff/seelie_flight/on_apply()
	if(!is_seelie_hovering(owner) || owner.flying || (owner.movement_type & FLYING) || owner.pulling || owner.pulledby || length(owner.buckled_mobs) || !isturf(owner.loc))
		return FALSE
	. = ..()
	started_flight = TRUE
	owner.flying = TRUE
	owner.movement_type |= FLYING
	owner.remove_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD)
	RegisterSignal(owner, COMSIG_MOVABLE_PREBUCKLE, PROC_REF(block_rider))

/datum/status_effect/debuff/seelie_flight/proc/block_rider()
	SIGNAL_HANDLER
	return COMPONENT_BLOCK_BUCKLE

/datum/status_effect/debuff/seelie_flight/can_change_altitude()
	return ..() && is_seelie_hovering(owner)

/datum/status_effect/debuff/seelie_flight/tick()
	if(!can_change_altitude() || owner.stamina >= owner.max_stamina)
		qdel(src)
		return
	owner.stamina_add(2)

/datum/status_effect/debuff/seelie_flight/on_remove()
	. = ..()
	if(!started_flight)
		return
	UnregisterSignal(owner, COMSIG_MOVABLE_PREBUCKLE)
	owner.flying = FALSE
	owner.movement_type &= ~FLYING
	if(isturf(owner.loc))
		var/turf/landing = owner.loc
		if(!landing.zFall(owner))
			owner.check_ground_traps()
	if(isopenturf(owner.loc))
		owner.update_turf_movespeed(owner.loc)

/atom/movable/screen/alert/status_effect/debuff/seelie_flight
	name = "Seelie Flight"
	desc = "Use Fly Up or Fly Down to change altitude."
	icon_state = "muscles"

/datum/status_effect/debuff/harpy_flight
	parent_type = /datum/status_effect/debuff/winged_flight
	id = "harpy_flight"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/harpy_flight
	tick_interval = 10
	var/obj/effect/flyer_shadow/shadow
	var/mob/living/carbon/human/harpy
	var/mob/living/carbon/human/passenger
	var/stamcost = 9
	var/obj/item/organ/wings/harpy/harpy_wings
	/// Buckled mob if someone decides to mount the flying harpy
	var/datum/weakref/buckled_mob

	var/takeoff_armor

/datum/status_effect/debuff/harpy_flight/on_creation(mob/living/new_owner, new_stamcost, armor_class = ARMOR_CLASS_NONE)
	takeoff_armor = armor_class
	if(armor_class > ARMOR_CLASS_NONE)
		duration = 30 SECONDS - (10 SECONDS * (armor_class - 1))
	stamcost = new_stamcost
	harpy_wings = new_owner.getorganslot(ORGAN_SLOT_WINGS)
	return ..()

/datum/status_effect/debuff/harpy_flight/on_apply()
	. = ..()
	harpy = owner
	animate(harpy, pixel_y = harpy.pixel_y + 3, time = 6, loop = -1) // thank you shadowdeath6
	animate(pixel_y = harpy.pixel_y - 3, time = 6) // thank you oog
	harpy.drop_all_held_items()
	for(var/obj/item/rogueweapon/huntingknife/idagger/harpy_talons/talons in harpy_wings.nullspace_items)
		var/talons_final = talons
		harpy.put_in_hands(talons_final, TRUE, FALSE, TRUE)
		break
	harpy.movement_type |= FLYING
	harpy.dna.species.speedmod += 0.3
	harpy.remove_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD) // If they are slowed down (like being in water) remove it
	harpy.add_movespeed_modifier(MOVESPEED_ID_SPECIES, TRUE, 100, override=TRUE, multiplicative_slowdown = harpy.dna.species.speedmod)
	harpy.apply_status_effect(/datum/status_effect/debuff/flight_sound_loop)
	ADD_TRAIT(harpy, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	harpy.flying = TRUE
	init_signals()
	if(!length(harpy.buckled_mobs))
		return
	var/mob/buckled_rider = harpy.buckled_mobs[1]
	buckled_mob = WEAKREF(buckled_rider)
	buckled_rider.movement_type |= FLYING

/datum/status_effect/debuff/harpy_flight/can_change_altitude(direction)
	if(!..() || QDELETED(harpy_wings) || harpy.getorganslot(ORGAN_SLOT_WINGS) != harpy_wings)
		return FALSE
	if(direction == UP && (takeoff_armor || harpy.highest_ac_worn()))
		to_chat(harpy, span_warning("I'm too heavy to fly up like this!!"))
		return FALSE
	return TRUE

/datum/status_effect/debuff/harpy_flight/get_flight_passenger()
	var/mob/living/rider = buckled_mob?.resolve()
	if(rider?.buckled == harpy && rider.loc == harpy.loc)
		return rider

/datum/status_effect/debuff/harpy_flight/tick()
	. = ..()
	harpy = owner
	if(harpy.highest_ac_worn() > takeoff_armor)
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
		return
	var/stamcost_final = stamcost
	if(harpy.pulling)
		stamcost_final = stamcost * 2
	harpy.stamina_add(stamcost_final)
//	to_chat(harpy, span_warningbig("[stamcost_final] REMOVED!")) // debug msg
	if(harpy.pulledby)
		passenger = harpy.pulling
		if(harpy.pulledby != passenger)
			to_chat(harpy, span_bloody("I can't fly while someone's grabbing me like this, AGHH!!"))
			harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
	if(harpy.buckled)
		to_chat(harpy, span_bloody("Ha-ha, time to rest my wings!"))
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
	if(harpy.mind)
		harpy.mind.add_sleep_experience(/datum/skill/misc/athletics, (harpy.STAINT*0.03), FALSE)
	if(!(harpy.mobility_flags & MOBILITY_STAND))
		to_chat(harpy, span_bloody("I can't flap my wings while imbalanced like this! AGHH!!"))
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
	if(harpy.stamina >= harpy.max_stamina)
		to_chat(harpy, span_bloody("I can't flap my wings for much more! AGHH!!"))
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)

/datum/status_effect/debuff/harpy_flight/on_remove()
	. = ..()
	harpy = owner
	if(harpy.pulling)
		harpy.stop_pulling()
	harpy.remove_status_effect(/datum/status_effect/debuff/flight_sound_loop)
	harpy.dna.species.speedmod -= 0.3
	harpy.remove_movespeed_modifier(MOVESPEED_ID_SPECIES, TRUE)
	var/turf/tile_under_harpy = get_turf(harpy)
	harpy.movement_type &= ~FLYING
	tile_under_harpy?.zFall(harpy)
	remove_signals()
	animate(harpy)
	REMOVE_TRAIT(harpy, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	harpy.flying = FALSE
	if(harpy.is_holding_item_of_type(/obj/item/rogueweapon/huntingknife/idagger/harpy_talons))
		for(var/obj/item/rogueweapon/huntingknife/idagger/harpy_talons/talons in harpy.held_items)
			harpy.dropItemToGround(talons, TRUE)
			break
	var/mob/buckled_rider = buckled_mob?.resolve()
	if(!isnull(buckled_rider))
		buckled_rider.movement_type &= ~FLYING
	buckled_mob = null
	if(harpy.loc == tile_under_harpy)
		harpy.check_ground_traps()

/atom/movable/screen/alert/status_effect/debuff/harpy_flight
	name = "Flying..."
	desc = "Tehee!!"
	icon_state = "muscles"

/obj/effect/flyer_shadow
	name = "humanoid shadow"
	desc = "A shadow cast from something flying above."
	icon = 'icons/effects/effects.dmi'
	icon_state = "shadow"
	anchored = TRUE
	layer = BELOW_MOB_LAYER
	alpha = 130
	pixel_y = -5
	var/datum/weakref/flying_ref

/obj/effect/flyer_shadow/Initialize(mapload, flying_mob)
	. = ..()
	if(flying_mob)
		flying_ref = WEAKREF(flying_mob)
	transform = matrix() * 0.8 // Make the shadow slightly smaller

/obj/effect/flyer_shadow/Destroy()
	flying_ref = null
	return ..()

/datum/status_effect/debuff/harpy_flight/proc/init_signals()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(check_movement))
	RegisterSignal(owner, COMSIG_LIVING_UPDATE_TURF_MOVESPEED, PROC_REF(on_turf_movespeed_update))
	RegisterSignal(owner, COMSIG_MOVABLE_BUCKLE, PROC_REF(harpy_mob_buckled))
	RegisterSignal(owner, COMSIG_MOVABLE_UNBUCKLE, PROC_REF(harpy_mob_unbuckle))

/datum/status_effect/debuff/harpy_flight/proc/check_movement(datum/source) // rewritten by @tmyqlfpir
	SIGNAL_HANDLER

	var/turf/cur_turf = get_turf(owner)
	if(!cur_turf)
		return
	if(!shadow)
		shadow = new /obj/effect/flyer_shadow(cur_turf, owner)
	while(isopenspace(cur_turf))
		var/turf/temp_turf = GET_TURF_BELOW(cur_turf)
		if(!temp_turf || isclosedturf(temp_turf))
			break
		cur_turf = temp_turf
	shadow.forceMove(cur_turf)

/datum/status_effect/debuff/harpy_flight/proc/on_turf_movespeed_update()
	SIGNAL_HANDLER
	return TURF_MOVESPEED_BLOCKED // Flying harpies do not get slowed down from turfs

/// Updates flight when a mob is buckled as a harpy is already in flight
/datum/status_effect/debuff/harpy_flight/proc/harpy_mob_buckled(datum/source, mob/living/M, force = FALSE)
	SIGNAL_HANDLER
	if(isnull(M))
		return
	buckled_mob = WEAKREF(M)
	M.movement_type |= FLYING

/// Updates flight when a mob is unbuckled as a harpy is already in flight
/datum/status_effect/debuff/harpy_flight/proc/harpy_mob_unbuckle(datum/source, mob/living/M, force = FALSE)
	SIGNAL_HANDLER
	var/mob/living/unbuckling_mob = buckled_mob?.resolve()
	if(!unbuckling_mob || unbuckling_mob != M)
		return
	buckled_mob = null
	unbuckling_mob.end_passenger_flight()

/datum/status_effect/debuff/harpy_flight/proc/remove_signals()
	UnregisterSignal(owner, list(
		COMSIG_MOVABLE_MOVED,
		COMSIG_LIVING_UPDATE_TURF_MOVESPEED,
		COMSIG_MOVABLE_BUCKLE,
		COMSIG_MOVABLE_UNBUCKLE,
	))
	QDEL_NULL(shadow)

/datum/status_effect/debuff/harpy_passenger
	id = "harpy_passenger"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/harpy_passenger
	tick_interval = 5
	var/mob/living/carbon/human/passenger
	var/mob/living/carbon/human/harpy

/datum/status_effect/debuff/harpy_passenger/on_apply()
	. = ..()
	passenger = owner
	animate(passenger, pixel_y = passenger.pixel_y + 3, time = 6, loop = -1) // thank you shadowdeath6
	animate(pixel_y = passenger.pixel_y - 3, time = 6) // thank you oog
	passenger.movement_type |= FLYING
	passenger.drop_all_held_items() // think fast chucklenuts
	passenger.put_in_hands(new /obj/item/harpy_leg, TRUE, FALSE, TRUE) // will have to make it so ppl can't dismount themselves

/datum/status_effect/debuff/harpy_passenger/tick()
	. = ..()
	passenger = owner
	if(!passenger.pulledby)
		passenger.remove_status_effect(/datum/status_effect/debuff/harpy_passenger)

/datum/status_effect/debuff/harpy_passenger/on_remove()
	. = ..()
	passenger = owner
	animate(passenger)
	if(passenger.is_holding_item_of_type(/obj/item/harpy_leg))
		for(var/obj/item/harpy_leg/I in passenger.held_items)
			if(istype(I, /obj/item/harpy_leg))
				qdel(I)
	if(passenger.pulledby)
		harpy = passenger.pulledby
		harpy.stop_pulling()
	// A flying carrier owns the landing until the rider actually unbuckles.
	var/mob/living/carrier = passenger.buckled
	if(!istype(carrier) || !carrier.has_status_effect(/datum/status_effect/debuff/harpy_flight))
		passenger.end_passenger_flight()

/// A passenger may be released both by unbuckling and by losing their carry effect.
/mob/living/proc/end_passenger_flight()
	if(!(movement_type & FLYING))
		return
	movement_type &= ~FLYING
	var/turf/below = get_turf(src)
	if(below && !below.zFall(src) && !buckled)
		check_ground_traps()

/atom/movable/screen/alert/status_effect/debuff/harpy_passenger
	name = "Being carried..."
	desc = "ARGHHHH GET ME DOWN!!"
	icon_state = "muscles"

//////////////////////////////////////
///FLIGHT SOUND LOOP STATUS EFFECT///
////////////////////////////////////

///I MEAN it's the easiest fucking way to do so in my mind LOL
/datum/status_effect/debuff/flight_sound_loop
	id = "flight_sound_loop"
	tick_interval = 16
	alert_type = null
	var/list/wing_flap_sound = list(
		'sound/foley/footsteps/flight_sounds/wingflap1.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap2.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap3.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap4.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap5.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap6.ogg',
	)

/datum/status_effect/debuff/flight_sound_loop/tick()
	. = ..()
	var/mob/living/carbon/human/harpy = owner
	playsound(harpy, pick(wing_flap_sound), 100)

/////////////////////////////
///HARPY FLIGHT STUFF END///
///////////////////////////

/datum/status_effect/debuff/specialcd
	id = "specialcd"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/specialcd
	duration = 30 SECONDS
	status_type = STATUS_EFFECT_UNIQUE

/datum/status_effect/debuff/specialcd/on_creation(mob/living/new_owner, new_dur)
	if(new_dur)
		duration = new_dur
	return ..()

/atom/movable/screen/alert/status_effect/debuff/specialcd
	name = "Special Manouevre Cooldown"
	desc = "I used it. I must wait."
	icon_state = "debuff"

/datum/status_effect/debuff/liver_failure
	id = "liver_failure"
	alert_type = null
	tick_interval = -1
	status_type = STATUS_EFFECT_UNIQUE

/datum/status_effect/debuff/liver_failure/on_apply()
	if(!iscarbon(owner))
		return FALSE

	RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	return ..()

/datum/status_effect/debuff/liver_failure/on_remove()
	UnregisterSignal(owner, COMSIG_LIVING_LIFE)
	return ..()

/datum/status_effect/debuff/liver_failure/proc/on_life(mob/living/carbon/carbon, seconds, times_fired)
	SIGNAL_HANDLER

	INVOKE_ASYNC(carbon, TYPE_PROC_REF(/mob/living/carbon, liver_failure))

/datum/status_effect/debuff/vampbite
	id = "Vampire Bite"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/vampbite
	duration = 30 SECONDS

/datum/status_effect/debuff/vampbite/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_DRUQK, TRAIT_STATUS_EFFECT(id))
	owner.add_stress(/datum/stressevent/high)
	to_chat(owner, span_love("Momentarily, you feel a sharp pain but it quickly shifts into a pleasant feeling washing over you..."))
	owner.overlay_fullscreen("vampirebite", /atom/movable/screen/fullscreen/weedsm)
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)

/datum/status_effect/debuff/vampbite/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_DRUQK, TRAIT_STATUS_EFFECT(id))
	owner.remove_stress(/datum/stressevent/high)
	owner.clear_fullscreen("vampirebite")
	owner.visible_message("[owner]'s eyes appear to return to normal.")
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)

/atom/movable/screen/alert/status_effect/debuff/vampbite
	name = "Vampire biten"
	desc = "You are feeling something... Interesting.."
	icon_state = "acid"

/datum/status_effect/debuff/hobbled
	id = "hobbled"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hobbled
	effectedstats = list(STATKEY_SPD = -2)
	duration = 8 SECONDS

/atom/movable/screen/alert/status_effect/debuff/hobbled
	name = "Hobbled"
	desc = "You've been struck in the leg! The force has left you staggered!"
	icon_state = "dazed"

/datum/status_effect/debuff/hobbled/on_apply()
		. = ..()
		var/mob/living/carbon/C = owner
		C.add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, multiplicative_slowdown = 1.5)

/datum/status_effect/debuff/hobbled/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)

/datum/status_effect/debuff/freezing
	id = "freezing"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/freezing
	effectedstats = list(STATKEY_CON = -1)
	duration = 100

/atom/movable/screen/alert/status_effect/debuff/freezing
	name = "Freezing"
	desc = "It's so cold!"
	icon_state = "chilled"

/datum/status_effect/debuff/brittle
	id = "brittle cold"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/brittle
	duration = 10 SECONDS

/datum/status_effect/debuff/brittle/on_apply()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_warning("My joints stiffen as the cold hardens my frame."))
	ADD_TRAIT(C, TRAIT_CRITICAL_WEAKNESS, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/brittle/on_remove()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_notice("My frame loosens as warmth returns."))
	REMOVE_TRAIT(C, TRAIT_CRITICAL_WEAKNESS, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/debuff/brittle
	name = "brittle cold"
	desc = "My frame is so cold it's brittle!"
	icon_state = "chilled"

/datum/status_effect/debuff/overheat
	id = "overheating"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/overheat
	duration = 10 SECONDS
	effectedstats = list(STATKEY_SPD = 2, STATKEY_WIL = -4)

/datum/status_effect/debuff/overheat/on_apply()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_userdanger("My core temperature rises, overheating my frame."))

/datum/status_effect/debuff/overheat/on_remove()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_userdanger("My core temperature returns to normal."))

/atom/movable/screen/alert/status_effect/debuff/overheat
	name = "overheating"
	desc = "My frame is overheating!"
	icon_state = "fire"

/datum/status_effect/debuff/kiss_ecstasy
	id = "kiss_ecstasy"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/kiss_ecstasy
	effectedstats = list(STATKEY_CON = -2, STATKEY_WIL = -2)
	duration = 30 SECONDS

/atom/movable/screen/alert/status_effect/debuff/kiss_ecstasy
	name = "The Kiss"
	desc = "A terrible sweetness floods my senses."
	icon_state = "vampirebite"

/datum/status_effect/debuff/redolent_stink
	id = "redolent_stink"
	duration = 999 MINUTES
	alert_type = null

	mob_effect_icon = 'icons/effects/effects.dmi'
	mob_effect_icon_state = "mob_smell"
	mob_effect_layer = ABOVE_MOB_LAYER

/datum/status_effect/debuff/stinky_contact
	id = "stinky_contact"
	// Each scent expires independently. One effect owns the alert and the tick for this character.
	duration = -1
	tick_interval = 5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/debuff/stinky_contact
	var/list/scents = list()
	COOLDOWN_DECLARE(scent_pulse)

/datum/status_effect/debuff/stinky_contact/proc/add_scent(scent_type, scent)
	var/key = "[scent_type]:[scent]"
	var/list/scent_data = scents[key]
	if(scent_data)
		scent_data[3] = world.time + 15 MINUTES
		return
	// New exposures take precedence over the earliest-expiring scent if the list fills.
	if(length(scents) >= 8)
		var/earliest_key = scents[1]
		for(var/candidate in scents)
			if(scents[candidate][3] < scents[earliest_key][3])
				earliest_key = candidate
		scents -= earliest_key
	scents[key] = list(scent_type, scent, world.time + 15 MINUTES)
	switch(scent_type)
		if("Pleasant")
			to_chat(owner, span_notice("I share someone else's pleasant scent now!"))
		if("Neutral")
			to_chat(owner, span_notice("I smell like someone else now."))
		else
			to_chat(owner, span_warning("I reek of someone else's stench now!"))
	tick()

/datum/status_effect/debuff/stinky_contact/tick()
	var/list/active_types = list()
	for(var/index = length(scents), index >= 1, index--)
		var/key = scents[index]
		var/list/scent_data = scents[key]
		if(scent_data[3] <= world.time)
			scents -= key
		else
			active_types |= scent_data[1]
	if(!length(scents) || !ishuman(owner))
		qdel(src)
		return
	var/mob/living/carbon/human/wearer = owner
	var/can_smell = wearer.can_smell()
	var/visible = can_smell && (("Gross" in active_types) || ("Neutral" in active_types))
	if(wearer.redolent_contact_visible != visible)
		wearer.redolent_contact_visible = visible
		wearer.handle_redolent_scent()
	if(!can_smell || !COOLDOWN_FINISHED(src, scent_pulse))
		return
	COOLDOWN_START(src, scent_pulse, 30 SECONDS)
	for(var/scent_type in active_types)
		redolent_visual_effect(wearer, scent_type)
		redolent_stink_aura(wearer, scent_type)

/datum/status_effect/debuff/stinky_contact/on_remove()
	if(!QDELETED(owner) && ishuman(owner))
		var/mob/living/carbon/human/wearer = owner
		wearer.redolent_contact_visible = FALSE
		wearer.handle_redolent_scent()
		to_chat(wearer, span_notice("The borrowed scents have faded."))
	return ..()

/datum/status_effect/debuff/stinky_contact/proc/get_examine_lines()
	. = list()
	for(var/key in scents)
		var/list/scent_data = scents[key]
		if(scent_data[3] > world.time)
			. |= redolent_examine_text(scent_data[1], scent_data[2])

/atom/movable/screen/alert/status_effect/debuff/stinky_contact
	name = "Musked"
	desc = "Someone else's scent rubbed off on me. I can wash it off or wait for it to fade."
	icon_state = "debuff"

/datum/status_effect/debuff/enchantmenttriggered
	id = "enchantmenttriggered"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/enchantmenttriggered
	duration = -1 // set explicitly when applied, see below

/datum/status_effect/debuff/enchantmenttriggered/on_creation(mob/living/new_owner, new_dur)
	if(new_dur)
		duration = new_dur
	return ..()

/atom/movable/screen/alert/status_effect/debuff/enchantmenttriggered
	name = "Enchantment Dormant"
	desc = "The Enchantments you wear have activated and are temporarily Dormant!"
	icon_state = "dazed"

//Heretics in rite armour / with rite buffs being punished, for lingering on hallowed ground.
//If they're captured, it's a moot point.
/atom/movable/screen/alert/status_effect/overt_punishment
	name = "Hallowed Ground"
	desc = "The Ten have taken notice. I should not linger here!"
	icon_state = "muscles"

/datum/status_effect/debuff/overt_punishment
	id = "overtpunish"
	alert_type = /atom/movable/screen/alert/status_effect/overt_punishment
//Extreme since it's just the cathedral. If you're seeing this frequently, you may be the issue.
	effectedstats = list(STATKEY_STR = -6, STATKEY_PER = -4, STATKEY_INT = -4, STATKEY_WIL = -4, STATKEY_CON = -4, STATKEY_SPD = -4, STATKEY_LCK = -8)

/datum/status_effect/debuff/overt_punishment/process()
	.=..()
	var/area/rogue/our_area = get_area(owner)
	if(!(our_area.holy_area))
		owner.remove_status_effect(/datum/status_effect/debuff/overt_punishment)

/datum/status_effect/debuff/overt_punishment/on_apply()
		. = ..()
		var/mob/living/carbon/C = owner
		C.add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, multiplicative_slowdown = 1.5)

/datum/status_effect/debuff/overt_punishment/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)

/datum/status_effect/debuff/sun_blinded
	id = "sun_blinded"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sun_blinded
	effectedstats = list(STATKEY_PER = -2)

/atom/movable/screen/alert/status_effect/debuff/sun_blinded
	name = "Sun Blinded"
	desc = "The light smites my eyes!"
	icon_state = "debuff"

/datum/status_effect/debuff/sun_blinded/on_apply()
	. = ..()
	owner.overlay_fullscreen("sunlight", /atom/movable/screen/fullscreen/dustoverlay_light/sun_blinded)
	owner.update_fov_angles()

/datum/status_effect/debuff/sun_blinded/on_remove()
	. = ..()
	owner.clear_fullscreen("sunlight")
	owner.update_fov_angles()

/datum/status_effect/debuff/werewolf_daylight
	id = "werewolf_daylight"
	status_type = STATUS_EFFECT_UNIQUE
	needs_processing = FALSE
	alert_type = /atom/movable/screen/alert/status_effect/debuff/werewolf_daylight
	effectedstats = list(STATKEY_STR = -5, STATKEY_CON = -5, STATKEY_WIL = -5, STATKEY_SPD = -5)

/atom/movable/screen/alert/status_effect/debuff/werewolf_daylight
	name = "Daylight's Scorn"
	desc = "The sun saps my strength. I need to find cover."

/atom/movable/screen/alert/status_effect/debuff/werewolf_daylight/Initialize(mapload)
	. = ..()
	var/static/icon/sun = icon('icons/mob/werewolf_daylight.dmi', "sun")
	add_overlay(sun)

/// BAOTHA STAT DRAIN

#define STAT_DRAIN_CYCLES_PER_RANK 18

/atom/movable/screen/alert/status_effect/debuff/baothadrained
	name = "Vitality Drain Warning"
	desc = "My vitality is being drawn away. More completed cycles can weaken me."
	icon_state = "baothadrained"

/datum/status_effect/debuff/baothadrained
	id = "baothadrained"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/baothadrained
	duration = 15 MINUTES
	status_type = STATUS_EFFECT_REFRESH
	/// Progress is independent of the time left on the status effect.
	var/completed_cycles = 1
	/// Counts toward the next blocked step. A negative value means the cap notice has already been sent.
	var/cycles_at_cap = 0
	var/static/list/drain_stats = list(STATKEY_STR, STATKEY_PER, STATKEY_INT, STATKEY_CON, STATKEY_WIL, STATKEY_SPD)

/mob/living/proc/advance_panel_stat_drain(mob/living/drainer, max_loss)
	var/datum/status_effect/debuff/baothadrained/drain = has_status_effect(/datum/status_effect/debuff/baothadrained)
	if(drain)
		// Reuse the indexed effect without building an application argument list each cycle.
		drain.refresh(src, drainer, max_loss)
	else
		apply_status_effect(/datum/status_effect/debuff/baothadrained, drainer)

/datum/status_effect/debuff/baothadrained/on_creation(mob/living/new_owner, mob/living/drainer)
	. = ..()
	if(.)
		notify_drain_start(drainer)

/datum/status_effect/debuff/baothadrained/proc/notify_drain_start(mob/living/drainer)
	if(!QDELETED(drainer))
		to_chat(drainer, span_love("I shall weaken them soon..."))

/datum/status_effect/debuff/baothadrained/refresh(mob/living/current_owner, mob/living/drainer, max_loss = STAT_DRAIN_DEFAULT_LOSS)
	if(duration <= world.time)
		limit_stat_loss(0)
		notify_drain_start(drainer)
	..()
	var/max_cycles = max_loss * STAT_DRAIN_CYCLES_PER_RANK
	if(completed_cycles >= max_cycles)
		if(completed_cycles > max_cycles)
			limit_stat_loss(max_loss)
		if(cycles_at_cap >= 0 && ++cycles_at_cap == STAT_DRAIN_CYCLES_PER_RANK)
			notify_if_cap_blocks_loss(drainer)
		return
	cycles_at_cap = 0
	completed_cycles++
	if(completed_cycles % STAT_DRAIN_CYCLES_PER_RANK)
		return
	apply_stat_loss_step(drainer, max_loss)

/datum/status_effect/debuff/baothadrained/proc/notify_if_cap_blocks_loss(mob/living/drainer)
	cycles_at_cap = 0
	for(var/stat in drain_stats)
		if(owner.get_stat_level(stat) <= 1)
			continue
		cycles_at_cap = -1
		to_chat(owner, span_love("I can't get any weaker than this..."))
		if(!QDELETED(drainer))
			to_chat(drainer, span_love("They can't get any weaker than this..."))
		return

/datum/status_effect/debuff/baothadrained/proc/apply_stat_loss_step(mob/living/drainer, max_loss)
	var/stat_dropped = FALSE
	var/highest_loss = 0
	for(var/stat in drain_stats)
		var/prior_loss = -(effectedstats[stat] || 0)
		// Seelie Strength is fixed. For other stats, change_stat keeps penalties below the visible floor.
		if(prior_loss < max_loss && (stat != STATKEY_STR || !isseelie(owner)))
			var/previous = stat_dropped ? 0 : owner.get_stat_level(stat)
			owner.change_stat(stat, -1)
			prior_loss++
			effectedstats[stat] = -prior_loss
			if(previous > 1 && owner.get_stat_level(stat) < previous)
				stat_dropped = TRUE
		highest_loss = max(highest_loss, prior_loss)
	update_stat_drain_alert(highest_loss)
	if(!stat_dropped)
		return
	owner.playsound_local(owner, 'sound/misc/mat/lvldown.ogg', 100)
	to_chat(owner, span_love("I feel my vitality weaken."))
	if(!QDELETED(drainer))
		to_chat(drainer, span_love("My draining ability weakens them."))

/datum/status_effect/debuff/baothadrained/proc/limit_stat_loss(max_loss)
	var/max_cycles = max_loss * STAT_DRAIN_CYCLES_PER_RANK
	if(completed_cycles <= max_cycles)
		return
	completed_cycles = max_cycles
	cycles_at_cap = 0
	var/highest_loss = 0
	for(var/stat in effectedstats)
		var/prior_loss = -effectedstats[stat]
		var/retained_loss = min(prior_loss, max_loss)
		var/restored = prior_loss - retained_loss
		if(restored > 0)
			owner.change_stat(stat, restored)
			effectedstats[stat] = -retained_loss
		highest_loss = max(highest_loss, retained_loss)
	if(!highest_loss)
		effectedstats.Cut()
	update_stat_drain_alert(highest_loss)

/datum/status_effect/debuff/baothadrained/proc/update_stat_drain_alert(highest_loss)
	if(istype(linked_alert))
		linked_alert.name = highest_loss ? "Vitality Drained (\Roman[CEILING(highest_loss, 1)])" : initial(linked_alert.name)
		linked_alert.desc = highest_loss ? "I feel weakened by the drain." : initial(linked_alert.desc)

#undef STAT_DRAIN_CYCLES_PER_RANK

// Swallowed glass. Shards stack, and the only way out is coughing them up in blood.
/datum/status_effect/debuff/glass_gut
	id = "glass_gut"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/glass_gut
	duration = 3 MINUTES
	tick_interval = 10 SECONDS
	var/shards = 1

/atom/movable/screen/alert/status_effect/debuff/glass_gut
	name = "Glass Gut"
	desc = "I ate glass. It is still in there, cutting its way through."
	icon_state = "bleed1"

/datum/status_effect/debuff/glass_gut/refresh()
	. = ..()
	shards = min(shards + 1, 5)
	to_chat(owner, span_userdanger("Another shard joins the others. My gut screams."))

/datum/status_effect/debuff/glass_gut/tick(wait, delta_time)
	if(!iscarbon(owner) || owner.stat == DEAD)
		return
	var/mob/living/carbon/victim = owner
	victim.apply_damage(3 * shards, BRUTE, BODY_ZONE_CHEST)
	victim.bleed(5 * shards)
	if(prob(35))
		victim.vomit(0, TRUE)
		// Sometimes a shard comes up with the blood
		if(prob(30))
			shards--
			to_chat(victim, span_notice("Something sharp comes up with the blood. One less, at least."))
			if(shards <= 0)
				victim.remove_status_effect(/datum/status_effect/debuff/glass_gut)
		return
	to_chat(victim, span_danger(pick("Something tears inside my gut.", \
		"I feel every shard as it moves.", \
		"My stomach is full of knives.", \
		"Each breath sends glass deeper into me.")))
	victim.emote(pick("painmoan", "groan", "cough"))
