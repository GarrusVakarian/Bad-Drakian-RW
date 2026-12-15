// Necrite
/obj/effect/proc_holder/spell/invoked/shatter_profane_binds
	name = "Shatter the Binds"
	desc = "Place a profane dagger on the ground and invoke this rite beside it after its master dies. This frees the souls it holds so they can be revived by other means."
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	overlay_state = "consecrateburial"
	range = 1
	human_req = TRUE
	miracle = TRUE
	devotion_cost = 15
	recharge_time = 30 SECONDS
	associated_skill = /datum/skill/magic/holy

/obj/effect/proc_holder/spell/invoked/shatter_profane_binds/cast(list/targets, mob/living/user)
	if(QDELETED(user))
		return FALSE
	var/obj/item/rogueweapon/huntingknife/idagger/steel/profane/dagger = length(targets) ? targets[1] : null
	if(!istype(dagger) || !can_shatter_dagger(user, dagger))
		to_chat(user, span_warning("I need a soul-bearing profane dagger on the ground beside me. Its master must be dead."))
		revert_cast(user)
		return FALSE
	user.visible_message(span_notice("[user] begins invoking Necra over [dagger]."), span_notice("I start calling the bound souls into Necra's keeping."))
	var/datum/mind/ritualist = user.mind
	if(!do_after(user, 20 SECONDS, target = dagger, extra_checks = CALLBACK(src, PROC_REF(can_shatter_dagger), user, dagger)) || !can_shatter_dagger(user, dagger) || user.mind != ritualist)
		if(!QDELETED(src) && !QDELETED(user) && user.mind == ritualist)
			revert_cast(user)
		return FALSE
	user.visible_message(span_notice("[dagger] shatters and the bound souls slip free."))
	qdel(dagger)
	return TRUE

/obj/effect/proc_holder/spell/invoked/shatter_profane_binds/proc/can_shatter_dagger(mob/living/user, obj/item/rogueweapon/huntingknife/idagger/steel/profane/dagger)
	if(QDELETED(user) || QDELETED(dagger) || !user.client || user.incapacitated() || !istype(user.patron, /datum/patron/divine/necra) || !isturf(dagger.loc) || !length(dagger.bound_souls))
		return FALSE
	var/datum/mind/master = dagger.dagger_owner?.resolve()
	var/mob/master_body = master?.current
	var/master_alive = considered_alive(master, enforce_human = FALSE) && !istype(master_body, /mob/living/carbon/spirit)
	return user.Adjacent(dagger) && can_see(user, dagger, 1) && !master_alive

/obj/effect/proc_holder/spell/targeted/burialrite
	name = "Burial Rites"
	desc = "Consecrate a coffin or a grave. Sending any spirits within to Necras realm."
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	range = 5
	overlay_state = "consecrateburial"
	releasedrain = 30
	recharge_time = 30 SECONDS
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	max_targets = 0
	cast_without_targets = TRUE
	sound = 'sound/magic/churn.ogg'
	associated_skill = /datum/skill/magic/holy
	invocations = list("Undermaiden grant thee passage forth and spare the trials of the forgotten.")
	invocation_type = "whisper" //can be none, whisper, emote and shout
	miracle = TRUE
	devotion_cost = 5 //very weak spell, you can just make a grave marker with a literal stick

/obj/effect/proc_holder/spell/targeted/burialrite/cast(list/targets, mob/user = usr)
	. = ..()
	var/success = FALSE
	for(var/obj/structure/closet/crate/coffin/coffin in view(1))
		success = pacify_coffin(coffin, user)
		if(success)
			user.visible_message("[user] consecrates [coffin]!", "My funeral rites have been performed on [coffin]!")
			return
	for(var/obj/structure/closet/dirthole/hole in view(1))
		success = pacify_coffin(hole, user)
		if(success)
			user.visible_message("[user] consecrates [hole]!", "My funeral rites have been performed on [hole]!")
			record_round_statistic(STATS_GRAVES_CONSECRATED)
			return
	to_chat(user, span_red("I failed to perform the rites."))

/obj/effect/proc_holder/spell/targeted/churn
	name = "Churn Undead"
	desc = "Stuns and explodes undead."
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	range = 8//We return it, up from 4...
	overlay_state = "necra_ult"//Temp.
	releasedrain = 30
	chargetime = 6 SECONDS//Up from 2.
	recharge_time = 2 MINUTES//Up from 60.
	max_targets = 2//... in exchange for max targets...
	cast_without_targets = TRUE
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/churn.ogg'
	associated_skill = /datum/skill/magic/holy
	invocations = list("The Undermaiden rebukes!!")
	invocation_type = "shout"
	miracle = TRUE
	devotion_cost = 150//... with a higher devotion cost, at +100, from 50.

/obj/effect/proc_holder/spell/targeted/churn/cast(list/targets,mob/living/user = usr)
	var/prob2explode = 100
	if(user && user.mind)
		prob2explode = 0
		for(var/i in 1 to user.get_skill_level(/datum/skill/magic/holy))
			prob2explode += 30
	for(var/mob/living/L in targets)
		var/isvampire = FALSE
		var/iszombie = FALSE
		if(L.stat == DEAD)
			continue
		if(L.mind)
			var/datum/antagonist/vampire/V = L.mind.has_antag_datum(/datum/antagonist/vampire)
			if(V && !SEND_SIGNAL(L, COMSIG_DISGUISE_STATUS))
				isvampire = TRUE
			if(L.mind.has_antag_datum(/datum/antagonist/zombie))
				iszombie = TRUE
			if(L.mind.special_role == "Vampire Lord" || L.mind.special_role == "Lich")	//Won't detonate Lich's or VLs but will fling them away.
				user.visible_message(span_warning("[L] overpowers being churned!"), span_userdanger("[L] is too strong, I am churned!"))
				user.Stun(50)
				user.throw_at(get_ranged_target_turf(user, get_dir(user,L), 7), 7, 1, L, spin = FALSE)
				return
		if((L.mob_biotypes & MOB_UNDEAD) || isvampire || iszombie)
			var/vamp_prob = prob2explode
			if(isvampire)
				vamp_prob -= 59
			if(prob(vamp_prob))
				L.visible_message("<span class='warning'>[L] has been churned by Necra's grip!", "<span class='danger'>I've been churned by Necra's grip!")
				explosion(get_turf(L), light_impact_range = 1, flame_range = 1, smoke = FALSE)
				L.Stun(50)
			else
				L.visible_message(span_warning("[L] resists being churned!"), span_userdanger("I resist being churned!"))
	..()
	return TRUE


/*
	DEATH'S DOOR
*/
/obj/effect/proc_holder/spell/invoked/deaths_door
	name = "Death's Door"
	desc = "Opens a one-way portal into a realm on the edge of death, People can be dragged into the portal to prevent their decay. Undead with be set aflame. Those whom enter the domain will find their Will to continue heavily weaken. <br>Necras domain can be left through a portal within to a shrine, or a grave/psycross marked with necra's sight."
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	range = 6
	no_early_release = TRUE
	chargedrain = 0
	overlay_state = "necraportal"
	action_icon_state = "necraportal"
	charging_slowdown = 1
	chargetime = 2 SECONDS
	recharge_time = 30 SECONDS
	antimagic_allowed = TRUE
	sound = 'sound/misc/deadbell.ogg'
	invocations = list("Necra, show me my destination!")
	invocation_type = "shout"
	miracle = TRUE
	devotion_cost = 30

/obj/effect/proc_holder/spell/invoked/deaths_door/cast(list/targets, mob/living/user)
	var/turf/T = get_turf(targets[1])
	if(!isopenturf(T))
		return FALSE

	if(locate(/obj/structure/deaths_door_portal) in T)
		to_chat(user, span_warning("A gate already stands here."))
		return FALSE

	new /obj/structure/deaths_door_portal(T, user)
	return TRUE


//Choosing between skulls/respite
/* /obj/effect/proc_holder/spell/self/necra_spirits
	name = "Necra's Spirits"
	overlay_state = "consecrateburial"
	desc = "The undermaiden holds vengefulspirits within her grasp, allowing you to choose between <b>Her</b> allies."
	miracle = TRUE
	devotion_cost = 100
	recharge_time = 10 MINUTES
	chargetime = 0
	chargedrain = 0
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	associated_skill = /datum/skill/magic/holy

/obj/effect/proc_holder/spell/self/necra_spirits/cast(list/targets, mob/user)
	. = ..()
	var/choice = alert(user, "WHOM ANSWERS THE BELL?", "BRING FORTH SPIRITS", "Skulls", "Respite")
	switch(choice)
		if("Skulls")
			if(user.mind?.has_spell(/obj/effect/proc_holder/spell/invoked/raise_spirits_vengeance))//No stacking.
				revert_cast()
			else
				user.mind?.AddSpell(new /obj/effect/proc_holder/spell/invoked/raise_spirits_vengeance)
				if(user.mind?.has_spell(/obj/effect/proc_holder/spell/invoked/raise_spirit_respite))//No, thanks.
					user.mind?.RemoveSpell(/obj/effect/proc_holder/spell/invoked/raise_spirit_respite)
		if("Respite")
			if(user.mind?.has_spell(/obj/effect/proc_holder/spell/invoked/raise_spirit_respite))//No stacking. Again. As funny as a dozen of these were.
				revert_cast()
			else
				user.mind?.AddSpell(new /obj/effect/proc_holder/spell/invoked/raise_spirit_respite)
				if(user.mind?.has_spell(/obj/effect/proc_holder/spell/invoked/raise_spirits_vengeance))//Nope.
					user.mind?.RemoveSpell(/obj/effect/proc_holder/spell/invoked/raise_spirits_vengeance)
		else
			revert_cast() */

// Speak with dead

/obj/effect/proc_holder/spell/invoked/speakwithdead
	name = "Speak with Dead"
	desc = "Call upon the Undermaiden to let your words reach a departed soul, and hear their whisper in return."
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	range = 5
	overlay_state = "speakwithdead"
	releasedrain = 30
	recharge_time = 30 SECONDS
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/churn.ogg'
	associated_skill = /datum/skill/magic/holy
	invocations = list("The echoes of the departed stir, speak, O fallen one.")
	invocation_type = "whisper"
	miracle = TRUE
	devotion_cost = 30

/obj/effect/proc_holder/spell/invoked/speakwithdead/cast(list/targets, mob/user = usr)
	if(!targets || !length(targets))
		to_chat(user, "<font color='red'>To perform a miracle, you are supposed to stay next to their fallen body. If there no soul in the body, there will be no responce.</font>")
		return FALSE

	var/mob/living/target = targets[1]

	if(isliving(target) && target.stat == DEAD)
		return speakwithdead(user, target)
	if(isliving(target) && target.looks_dead())
		to_chat(user, "<span style='color:#aaaaaa'><i>No spirit answers your call.</i></span>")
		return FALSE
	to_chat(user, "<font color='red'>They are not dead. Yet.</font>")
	return FALSE

/proc/speakwithdead(mob/user, mob/living/target)
	if(target.stat == DEAD && target.mind)
		var/message = input(user, "You speak to the spirit of [target.real_name]. What will you say?", "Speak with the Dead") as text|null

		if(message)
			if(target.mind.current)
				to_chat(target.mind.current, "<span style='color:gold'><b>[user.real_name]</b> says: \"[message]\"</span>")

			var/mob/dead/observer/ghost = null

			for (var/mob/dead/observer/G in world)
				if (G.mind == target.mind)
					ghost = G
					break

			if (!ghost && target.mind && target.mind.key)
				var/expected_ckey = ckey(target.mind.key)
				for (var/mob/dead/observer/G2 in world)
					if (G2.client && ckey(G2.key) == expected_ckey)
						ghost = G2
						break

			if (ghost && ghost != target.mind.current)
				to_chat(ghost, "<span style='color:gold'><b>[user.real_name]</b> says: \"[message]\"</span>")

			to_chat(user, "<span style='color:gold'>You say to the spirit: \"[message]\"</span>")

			var/mob/replier = null
			if (ghost && ghost.client)
				replier = ghost
			else if (target.mind.current && target.mind.current.client)
				replier = target.mind.current

			if(replier)
				var/spirit_message = input(replier, "An acolyte of Necra named [user.real_name] seeks your attention. What is your reply?", "Spirit's Response") as text|null
				if(spirit_message)
					to_chat(user, "<span style='color:silver'><i>The spirit whispers:</i> \"[spirit_message]\"</span>")
				else
					to_chat(user, "<span style='color:#aaaaaa'><i>The spirit chooses to remain silent...</i></span>")
			else
				to_chat(user, "<span style='color:#aaaaaa'><i>The spirit cannot answer right now...</i></span>")
		else
			to_chat(user, "<span style='color:#aaaaaa'><i>You choose not to speak.</i></span>")
	else
		to_chat(user, "<span style='color:#aaaaaa'><i>No spirit answers your call.</i></span>")

// BODY INTO COIN

/obj/effect/proc_holder/spell/invoked/fieldburials
	name = "Collect Coins"
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	overlay_state = "consecrateburial"
	antimagic_allowed = TRUE
	devotion_cost = 10
	miracle = TRUE
	invocation_type = "whisper"

/obj/effect/proc_holder/spell/invoked/fieldburials/cast(list/targets, mob/living/user)
	. = ..()

	if(!isliving(targets[1]))
		revert_cast()
		return FALSE

	var/mob/living/target = targets[1]
	if(!target.looks_dead())
		to_chat(user, span_warning("They're still alive!"))
		revert_cast()
		return FALSE

	if(target.stat < DEAD || world.time <= target.mob_timers["lastdied"] + 15 MINUTES)
		to_chat(user, span_warning("The body is too fresh for the rite."))
		revert_cast()
		return FALSE

	var/obj/item/roguecoin/silver/silver_coin = new(get_turf(target))
	silver_coin.pixel_x = rand(-6, 6)
	silver_coin.pixel_y = rand(-6, 6)

	to_chat(user, span_notice("You gather coins from [target.real_name]'s remains."))
	to_chat(target, span_danger("Your worldly wealth slips away with the rite..."))

	qdel(target)

	return TRUE

/*
	SOUL SPEAK OLD LEGACY
	Not used anymore, but kept for reference.
*/

/*
/obj/effect/proc_holder/spell/targeted/soulspeak
	name = "Speak with Soul"
	range = 5
	overlay_state = "speakwithdead"
	releasedrain = 30
	recharge_time = 30 SECONDS
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	max_targets = 0
	cast_without_targets = TRUE
	sound = 'sound/magic/churn.ogg'
	associated_skill = /datum/skill/magic/holy
	invocations = list("She-Below brooks thee respite, be heard, wanderer.")
	invocation_type = "whisper" //can be none, whisper, emote and shout
	miracle = TRUE
	devotion_cost = 30

/obj/effect/proc_holder/spell/targeted/soulspeak/cast(list/targets,mob/user = usr)
	var/mob/living/carbon/spirit/capturedsoul = null
	var/list/souloptions = list()
	var/list/itemstore = list()
	for(var/mob/living/carbon/spirit/S in GLOB.mob_list)
		if(S.summoned)
			continue
		if(!S.client)
			continue
		souloptions += S.livingname
	var/pickedsoul = input(user, "Which wandering soul shall I commune with?", "Available Souls") as null|anything in souloptions
	if(!pickedsoul)
		to_chat(user, span_warning("I was unable to commune with a soul."))
		return
	for(var/mob/living/carbon/spirit/P in GLOB.mob_list)
		if(P.livingname == pickedsoul)
			to_chat(P, "<font color='blue'>You feel yourself being pulled out of the Underworld.</font>")
			sleep(2 SECONDS)
			if(QDELETED(P) || P.summoned)
				to_chat(user, "<font color='blue'>Your connection to the soul suddenly disappears!</font>")
				return
			capturedsoul = P
			break
	if(capturedsoul)
		for(var/obj/item/I in capturedsoul.held_items) // this is still ass
			capturedsoul.temporarilyRemoveItemFromInventory(I, force = TRUE)
			itemstore += I.type
			qdel(I)
		capturedsoul.loc = user.loc
		capturedsoul.summoned = TRUE
		capturedsoul.beingmoved = TRUE
		capturedsoul.invisibility = INVISIBILITY_OBSERVER
		capturedsoul.status_flags |= GODMODE
		capturedsoul.Stun(61 SECONDS)
		capturedsoul.density = FALSE
		addtimer(CALLBACK(src, PROC_REF(return_soul), user, capturedsoul, itemstore), 60 SECONDS)
		addtimer(CALLBACK(src, PROC_REF(return_soul_warning), user, capturedsoul), 50 SECONDS)
		to_chat(user, "<font color='blue'>I feel a cold chill run down my spine, a ghastly presence has arrived.</font>")
		return ..()

/obj/effect/proc_holder/spell/targeted/soulspeak/proc/return_soul_warning(mob/user, mob/living/carbon/spirit/soul)
	if(!QDELETED(user))
		to_chat(user, span_warning("The soul is being pulled away..."))
	if(!QDELETED(soul))
		to_chat(soul, span_warning("I'm starting to be pulled away..."))

/obj/effect/proc_holder/spell/targeted/soulspeak/proc/return_soul(mob/user, mob/living/carbon/spirit/soul, list/itemstore)
	to_chat(user, "<font color='blue'>The soul returns to the Underworld.</font>")
	if(QDELETED(soul))
		return
	to_chat(soul, "<font color='blue'>You feel yourself being transported back to the Underworld.</font>")
	soul.drop_all_held_items()
	for(var/obj/effect/landmark/underworld/A in shuffle(GLOB.landmarks_list))
		soul.loc = A.loc
		for(var/I in itemstore)
			soul.put_in_hands(new I())
		break
	soul.beingmoved = FALSE
	soul.fully_heal(FALSE)
	soul.invisibility = initial(soul.invisibility)
	soul.status_flags &= ~GODMODE
	soul.density = initial(soul.density) */

/proc/necra_dir_arrow(dir)
	switch(dir)
		if(NORTH)      return "↑"
		if(SOUTH)      return "↓"
		if(EAST)       return "→"
		if(WEST)       return "←"
		if(NORTHEAST)  return "↗"
		if(NORTHWEST)  return "↖"
		if(SOUTHEAST)  return "↘"
		if(SOUTHWEST)  return "↙"
	return "•"

/proc/necra_repeat_arrow(arrow, count)
	var/result = ""
	for(var/i in 1 to count)
		result += arrow
	return result

/obj/effect/proc_holder/spell/targeted/locate_dead
	name = "Locate Corpse"
	desc = "Call upon the Undermaiden to guide you to a lost soul's corpse or find them after they rise as a deadite."
	overlay_icon = 'icons/mob/actions/necramiracles.dmi'
	action_icon = 'icons/mob/actions/necramiracles.dmi'
	overlay_state = "locatecorpse"
	action_icon_state = "locatecorpse"
	sound = 'sound/magic/whiteflame.ogg'
	releasedrain = 30
	chargedrain = 0.5
	miracle = TRUE
	associated_skill = /datum/skill/magic/holy
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	invocations = list("Undermaiden, guide my hand to those who have lost their way.")
	invocation_type = "whisper"
	recharge_time = 5 SECONDS
	devotion_cost = 15

/obj/effect/proc_holder/spell/targeted/locate_dead/choose_targets(mob/user = usr)
	perform(null, user = user)

/obj/effect/proc_holder/spell/targeted/locate_dead/cast(list/targets, mob/living/user = usr)
	. = ..()
	var/list/bodies = list()
	var/list/body_titles = list()
	var/list/used_labels = list()
	for(var/mob/living/body in GLOB.dead_mob_list)
		add_locatable_body(body, bodies, body_titles, used_labels)
	for(var/mob/living/carbon/human/body as anything in GLOB.human_list)
		if(body.stat != DEAD && HAS_TRAIT(body, TRAIT_DEADITE))
			add_locatable_body(body, bodies, body_titles, used_labels)

	if(!length(bodies))
		to_chat(user, span_warning("The Undermaiden's grasp lets slip."))
		revert_cast(user)
		return FALSE

	var/client/casting_client = user.client
	var/selected = tgui_input_list(user, "Which body shall I seek?", "Available Bodies", bodies)
	if(QDELETED(src) || QDELETED(user) || user.stat == DEAD || (casting_client && user.client != casting_client))
		return FALSE
	var/mob/living/chosen_body = bodies[selected]

	if(!can_locate_body(chosen_body))
		to_chat(user, span_warning("The Undermaiden's grasp lets slip."))
		return .

	var/turf/turf_user = get_turf(user)
	var/turf/turf_corpse = get_turf(chosen_body)

	if(!turf_user || !turf_corpse)
		to_chat(user, span_warning("The Undermaiden's grasp lets slip."))
		return .

	var/vertical_text = null
	var/vertical_arrow = null
	var/horizontal_text = null
	var/horizontal_arrow = null

	if(turf_user.z != turf_corpse.z)
		var/z_difference = abs(turf_corpse.z - turf_user.z)

		if(turf_corpse.z > turf_user.z)
			vertical_text = "upwards"
			vertical_arrow = necra_repeat_arrow("⇧", z_difference)
		else
			vertical_text = "downwards"
			vertical_arrow = necra_repeat_arrow("⇩", z_difference)

	if(turf_user.x != turf_corpse.x || turf_user.y != turf_corpse.y)
		var/direction = get_dir(turf_user, turf_corpse)
		horizontal_arrow = necra_dir_arrow(direction)

		switch(direction)
			if(NORTH)      horizontal_text = "north"
			if(SOUTH)      horizontal_text = "south"
			if(EAST)       horizontal_text = "east"
			if(WEST)       horizontal_text = "west"
			if(NORTHEAST)  horizontal_text = "northeast"
			if(NORTHWEST)  horizontal_text = "northwest"
			if(SOUTHEAST)  horizontal_text = "southeast"
			if(SOUTHWEST)  horizontal_text = "southwest"

	var/dist = get_dist(turf_user, turf_corpse)
	var/seeking_deadite = chosen_body.stat != DEAD
	var/body_label = seeking_deadite ? "deadite" : "corpse"
	var/distance_text

	if(dist > 100)
		distance_text = "Its presence feels distant."
	else if(dist > 50)
		distance_text = "The pull grows stronger, yet remains far."
	else if(dist > 20)
		distance_text = "You feel the [body_label] is not far now."
	else if(dist > 0)
		distance_text = "The [body_label] is very near."
	else if(vertical_text)
		distance_text = "It is directly [turf_corpse.z > turf_user.z ? "above" : "below"] you."
	else
		distance_text = "It is here."

	var/direction_text = ""

	if(vertical_text)
		direction_text += "<br>Vertical: <b>[vertical_arrow]</b> [vertical_text]"

	if(horizontal_text)
		var/horizontal_distance = max(abs(turf_corpse.x - turf_user.x), abs(turf_corpse.y - turf_user.y))
		direction_text += "<br>Horizontal: <b>[horizontal_arrow]</b> [horizontal_text], [horizontal_distance] [horizontal_distance == 1 ? "pace" : "paces"]"

	if(!length(direction_text))
		direction_text = "<br><b>•</b> nowhere discernible"

	var/area/corpse_area = get_area(turf_corpse)
	var/area_text = corpse_area ? corpse_area.name : "an unknown place"

	var/location_verb = seeking_deadite ? "lurks" : "rests"
	to_chat(user, span_notice("The Undermaiden pulls on your hand.[direction_text]<br>[distance_text] The [body_titles[selected]] [location_verb] within <b>[area_text]</b>."))

/obj/effect/proc_holder/spell/targeted/locate_dead/proc/can_locate_body(mob/living/body)
	if(QDELETED(body) || !body.mind?.key || body.contract_spawned)
		return FALSE
	if(body.stat != DEAD && !HAS_TRAIT(body, TRAIT_DEADITE))
		return FALSE
	if(ishuman(body))
		var/mob/living/carbon/human/human_body = body
		if(human_body.buried)
			return FALSE
	return TRUE

/obj/effect/proc_holder/spell/targeted/locate_dead/proc/add_locatable_body(mob/living/body, list/bodies, list/body_titles, list/used_labels)
	if(!can_locate_body(body))
		return
	var/body_label = "Risen deadite"
	if(body.stat == DEAD)
		var/time_dead = body.timeofdeath ? world.time - body.timeofdeath : 0
		if(time_dead < 5 MINUTES)
			body_label = "Fresh corpse"
		else if(time_dead < 10 MINUTES)
			body_label = "Recently deceased"
		else if(time_dead < 30 MINUTES)
			body_label = "Long dead"
		else
			body_label = "Forgotten remains"

	var/list/descriptors = body.get_mob_descriptors()
	var/trait_desc = capitalize(build_coalesce_description_nofluff(descriptors, body, list(MOB_DESCRIPTOR_SLOT_TRAIT), "%DESC1%"))
	var/stature_desc = capitalize(build_coalesce_description_nofluff(descriptors, body, list(MOB_DESCRIPTOR_SLOT_STATURE), "%DESC1%"))
	var/descriptor_name = "[trait_desc] [stature_desc]"
	if(descriptor_name == " ")
		descriptor_name = "Unknown"
	var/area/body_area = get_area(body)
	var/area_label = body_area ? body_area.name : "an unknown place"
	var/label = avoid_assoc_duplicate_keys("[body_label] of \a [descriptor_name]... - [area_label]", used_labels)
	bodies[label] = body
	body_titles[label] = descriptor_name
