/mob/living/carbon/proc/carbon_modular_examine_extension(mob/user, t_He, m1, m2, m3)
	var/list/lines = list()
	var/ssd_text = get_ssd_examine_text(m3)
	if(ssd_text)
		lines += ssd_text
	if(sexcon?.has_chastity_cage() && (user == src || (modular_chastity_exposed(src) && modular_chastity_observer_on(user))))
		lines += "[t_He] is wearing a chastity device!\n"
	return lines

/mob/living/carbon/human/proc/human_modular_examine_extension(mob/user, observer_privilege, m1, m2, m3)
	var/list/lines = list()
	var/ssd_text = get_ssd_examine_text(m3) || get_away_examine_text()
	if(ssd_text)
		lines += ssd_text
	if(has_gnoll_scent_this_round || has_werewolf_scent_this_round)
		var/mob/living/carbon/human/viewer = ishuman(user) ? user : null
		var/viewer_species = viewer?.dna?.species?.id
		if(viewer && (HAS_TRAIT(viewer, TRAIT_INQUISITION) || (viewer.mind?.assigned_role in GLOB.inquisition_positions)))
			if(has_gnoll_scent_this_round && has_werewolf_scent_this_round)
				lines += span_warning("They reek of an overwhelming mixture of beast-taint. This demands scrutiny.")
			else if(has_gnoll_scent_this_round)
				lines += span_warning("They reek of the Gorestar's beast-taint. This demands scrutiny.")
			else
				lines += span_warning("They reek of Dendor's beast-taint. This demands scrutiny.")
		else if(has_gnoll_scent_this_round && viewer_species == "gnoll")
			lines += span_cultsmall("They have gnoll scent, a breeder!")
		else if(has_werewolf_scent_this_round && viewer_species == "werewolf")
			lines += span_cultsmall("They have verevolf scent, a breeder!")
		else if(viewer && (viewer.mind?.assigned_role in GLOB.church_positions))
			lines += span_warning("A profane, feral scent clings to them.")
		else
			lines += span_warning("They have a strange scent about them...")

	return lines

/mob/living/carbon/human/proc/human_chastity_toy_examine_line(mob/user, m2, m3)
	if(!chastity_device?.attached_toy)
		return null
	if(user != src && (!modular_chastity_exposed(src) || !modular_chastity_observer_on(user)))
		return null
	var/perception_level = 15
	if(isliving(user))
		var/mob/living/L = user
		perception_level = L.STAPER
	if(!isobserver(user) && !get_location_accessible(src, BODY_ZONE_PRECISE_GROIN))
		return null
	if(!isobserver(user) && perception_level < 8)
		return null
	return "[m3] [get_examine_item_name_with_hover(user, chastity_device.attached_toy)] attached to [m2] chastity device. "
