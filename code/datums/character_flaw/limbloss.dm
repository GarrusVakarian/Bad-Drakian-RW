/datum/charflaw/limbloss
	var/lost_zone
	var/prosthetic_type

/datum/charflaw/limbloss/fits_prosthetic_preferences(datum/preferences/prefs)
	return prefs.pref_species?.can_fit_prosthetic(prosthetic_type, !!prefs.taur_type)

/datum/charflaw/limbloss/on_mob_creation(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/recipient = user
	recipient.fit_starting_prosthetic(prosthetic_type)

/datum/charflaw/limbloss/arm_r
	name = "Wood Arm (R)"
	desc = "I lost my right arm long ago. I use a wooden prosthetic in its place."
	lost_zone = BODY_ZONE_R_ARM
	prosthetic_type = /obj/item/bodypart/r_arm/prosthetic/woodright/fitted
	point_value = 2

/datum/charflaw/limbloss/arm_l
	name = "Wood Arm (L)"
	desc = "I lost my left arm long ago. I use a wooden prosthetic in its place."
	lost_zone = BODY_ZONE_L_ARM
	prosthetic_type = /obj/item/bodypart/l_arm/prosthetic/woodleft/fitted
	point_value = 2

/datum/charflaw/limbloss/leg_r
	name = "Wood Leg (R)"
	desc = "I lost my right leg long ago. I use a wooden prosthetic in its place."
	lost_zone = BODY_ZONE_R_LEG
	prosthetic_type = /obj/item/bodypart/r_leg/prosthetic/fitted
	point_value = 2

/datum/charflaw/limbloss/leg_l
	name = "Wood Leg (L)"
	desc = "I lost my left leg long ago. I use a wooden prosthetic in its place."
	lost_zone = BODY_ZONE_L_LEG
	prosthetic_type = /obj/item/bodypart/l_leg/prosthetic/fitted
	point_value = 2
