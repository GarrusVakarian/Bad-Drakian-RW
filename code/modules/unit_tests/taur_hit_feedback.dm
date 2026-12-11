/mob/living/carbon/human/consistent/hit_feedback_test
	var/last_hit_message
	var/last_hit_self_message

/mob/living/carbon/human/consistent/hit_feedback_test/visible_message(message, self_message, blind_message, vision_distance = DEFAULT_MESSAGE_RANGE, list/ignored_mobs, runechat_message = null, log_seen = NONE, log_seen_msg = null)
	. = ..()
	last_hit_message = message
	last_hit_self_message = self_message

/datum/unit_test/taur_hit_feedback/Run()
	var/turf/site = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/hit_feedback_test/target = allocate(/mob/living/carbon/human/consistent/hit_feedback_test, site)
	var/mob/living/carbon/human/consistent/attacker = allocate(/mob/living/carbon/human/consistent, get_step(site, EAST))
	var/obj/item/rogueweapon/sword/iron/weapon = allocate(/obj/item/rogueweapon/sword/iron)
	weapon.force_dynamic = 20
	var/list/labels = list(
		BODY_ZONE_L_LEG = "left leg",
		BODY_ZONE_R_LEG = "right leg",
		BODY_ZONE_PRECISE_L_FOOT = "left foot",
		BODY_ZONE_PRECISE_R_FOOT = "right foot",
	)
	target.send_item_attack_message(weapon, attacker, BODY_ZONE_L_LEG, target.get_bodypart(BODY_ZONE_L_LEG))
	TEST_ASSERT(findtext(target.last_hit_self_message, "left leg"), "Ordinary melee must still name the resolved leg")
	target.Taurize(/obj/item/bodypart/taur/equine)
	var/obj/item/bodypart/taur/lower_body = target.get_taur_tail()
	for(var/zone in labels)
		var/label = labels[zone]
		target.send_item_attack_message(weapon, attacker, zone, lower_body)
		TEST_ASSERT(findtext(target.last_hit_message, label), "Taur melee chat must name the resolved leg or foot")
		TEST_ASSERT(findtext(target.last_hit_self_message, label), "The taur must see the same resolved zone")
		TEST_ASSERT_EQUAL(target.hit_zone_name(zone), label, "Projectile hit labels must continue to use the resolved zone")
		TEST_ASSERT_EQUAL(parse_zone(zone, lower_body), "tauric half", "Other callers must keep the shared limb label")
	target.send_item_attack_message(weapon, attacker, BODY_ZONE_TAUR, lower_body)
	TEST_ASSERT(findtext(target.last_hit_message, "tauric half"), "Hits with no specific zone must use the shared limb label")
