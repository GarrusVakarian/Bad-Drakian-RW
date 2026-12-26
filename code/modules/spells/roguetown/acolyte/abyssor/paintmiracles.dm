/obj/effect/proc_holder/spell/invoked/abyssor_modal
	var/current_mode = 1
	var/list/modes = list()

/obj/effect/proc_holder/spell/invoked/abyssor_modal/on_gain(mob/living/grant_to)
	. = ..()
	apply_mode(current_mode)

/obj/effect/proc_holder/spell/invoked/abyssor_modal/proc/apply_mode(index)
	if(!length(modes))
		return
	var/list/mode = modes[index]
	var/mode_invocation = mode["invocation"]
	if(islist(mode_invocation))
		var/list/invocation_list = mode_invocation
		invocations = invocation_list.Copy()
	else if(mode_invocation)
		invocations = list(mode_invocation)
	if(mode["invocation_type"])
		invocation_type = mode["invocation_type"]
	if(action?.button)
		action.button.maptext_width = 32
		action.button.maptext_height = 11
		action.button.maptext = {"<span style='display:block;text-align:center;font-family:Arial;font-size:7px;color:#fff;-dm-text-outline:1 #000;'>[mode["tag"]]</span>"}

/obj/effect/proc_holder/spell/invoked/abyssor_modal/proc/toggle_alt_mode(mob/user)
	if(!length(modes))
		return FALSE
	current_mode = (current_mode % length(modes)) + 1
	apply_mode(current_mode)
	to_chat(user, span_notice("[name]: [modes[current_mode]["name"]] mode."))
	return TRUE

/obj/effect/proc_holder/spell/invoked/ink_presence
	parent_type = /obj/effect/proc_holder/spell/invoked/abyssor_modal
	name = "Ink Presence"
	desc = "Start leaving paint trails as you move in TRAIL mode, or lob a ball of ink to coat a 3x3 area in SPLASH mode. You and those with paint affinity are sped up and regain a smidge of nutrition for walking over paint, everyone else is slowed."
	miracle = TRUE
	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "paint"
	sound = 'sound/magic/abyssor_splash.ogg'

	releasedrain = 20

	invocations = list(
	)
	invocation_type = "shout"
	chargetime = 0.1 SECONDS
	recharge_time = 22 SECONDS
	devotion_cost = 25
	associated_skill = /datum/skill/magic/holy

	modes = list(
		list("tag" = "TRAIL", "name" = "Trail", "invocation" = list("Shogg sp'gai! Swift steps from beyond!", "Y'gathil mor, speed my step!"), "color" = COLOR_PATRON_ABYSSOR),
		list("tag" = "SPLSH", "name" = "Splash", "invocation" = list("N'gai, n'gha'ghaa, fhtagn!", "K'rnul, the painter bleeds!"), "color" = COLOR_PATRON_ABYSSOR),
	)

/obj/effect/proc_holder/spell/invoked/ink_presence/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/ink_presence/proc/try_paint_cast(list/targets, mob/living/user)
	var/atom/cast_on = length(targets) ? targets[1] : null
	if(!user)
		return FALSE

	if(current_mode == 1)
		user.apply_status_effect(/datum/status_effect/buff/ink_presence)
		return TRUE

	var/turf/origin = get_turf(user)
	var/turf/target_turf = get_turf(cast_on)
	if(!origin || !target_turf)
		to_chat(user, span_warning("I need to pick a spot to splash."))
		return FALSE

	var/obj/projectile/paint_splat/myorb = new /obj/projectile/paint_splat(origin)
	myorb.firer = user
	myorb.arcshot = TRUE
	myorb.range = max(1, get_dist_euclidian(origin, target_turf))
	myorb.original = target_turf
	myorb.fire(Get_Angle(origin, target_turf))
	return TRUE

/obj/projectile/paint_splat
	icon_state = "pulse1"
	var/splashed = FALSE

/obj/projectile/paint_splat/proc/splash()
	if(splashed)
		return
	splashed = TRUE
	for(var/turf/open/ground in range(1, get_turf(src)))
		var/obj/effect/ink_trail/existing_trail = locate(/obj/effect/ink_trail) in ground

		if(existing_trail)
			existing_trail.refresh_lifetime()
		else
			new /obj/effect/ink_trail(ground, firer)

/obj/projectile/paint_splat/on_range()
	splash()
	. = ..()

/obj/projectile/paint_splat/on_hit(atom/target, blocked)
	. = ..()
	splash()

/obj/effect/proc_holder/spell/invoked/paint_attunement
	name = "Paint Attunement"
	desc = "Conduct a lengthy attunement miracle to bind an ally to your paint trails. Targets must be within melee range and cannot move during the ritual. Casting without a direct target allows you to manage or revoke existing blessings."
	miracle = TRUE
	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "paint_bless"
	sound = 'sound/magic/abyssor_splash.ogg'
	range = 1

	releasedrain = 20

	invocations = list(
		"Tha'lass-vax, maro det'us!",
		"Vrek'hen-dyll, khoro!",
		"zul-morn, dra'yne the light!"
	)
	invocation_type = "shout"
	chargetime = 1.5 SECONDS
	recharge_time = 1 SECONDS
	devotion_cost = 30
	associated_skill = /datum/skill/magic/holy

	// Soft references (weakrefs) mapping [Target Ref String] -> [Weakref to Target]
	var/list/beneficiaries = list()

/obj/effect/proc_holder/spell/invoked/paint_attunement/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/paint_attunement/proc/try_paint_cast(list/targets, mob/living/user)
	var/atom/cast_on = length(targets) ? targets[1] : null
	if(!user)
		return FALSE

	for(var/ref_str in beneficiaries)
		var/datum/weakref/ref = beneficiaries[ref_str]
		var/mob/living/beneficiary = ref?.resolve()
		if(!beneficiary || QDELETED(beneficiary) || beneficiary.stat == DEAD)
			beneficiaries -= ref_str

	var/mob/living/target = cast_on
	if(!istype(target) || target == user)
		if(!length(beneficiaries))
			to_chat(user, span_warning("You are not currently sustaining any paint affinity blessings."))
			return FALSE

		var/list/revoke_options = list()
		for(var/ref_str in beneficiaries)
			var/datum/weakref/ref = beneficiaries[ref_str]
			var/mob/living/beneficiary = ref.resolve()
			if(beneficiary && !(beneficiary.patron?.type == /datum/patron/divine/abyssor))
				revoke_options[beneficiary.name] = ref_str
			else if(beneficiary)
				revoke_options[beneficiary.real_name] = ref_str

		var/chosen_name = tgui_input_list(user, "Select a blessing to revoke:", "Manage Paint Blessings", revoke_options)
		if(!chosen_name || QDELETED(user) || QDELETED(src))
			return FALSE

		var/target_ref_str = revoke_options[chosen_name]
		var/datum/weakref/target_ref = beneficiaries[target_ref_str]
		var/mob/living/revoked_mob = target_ref?.resolve()

		beneficiaries -= target_ref_str
		if(revoked_mob)
			REMOVE_TRAIT(revoked_mob, TRAIT_INK_AFFINITY, TRAIT_MIRACLE)
			to_chat(revoked_mob, span_userdanger("Your paint affinity has been dissolved by your patron!"))
		user.visible_message(span_warning("[user] severs the canvas binding [chosen_name]!"))
		return TRUE

	if(target.stat == DEAD)
		to_chat(user, span_warning("The dead cannot hold the pigment of Abyssor."))
		return FALSE
	if(HAS_TRAIT(target, TRAIT_INK_AFFINITY))
		to_chat(user, span_warning("[target] is already attuned to holy paints."))
		return FALSE
	if(!user.Adjacent(target))
		to_chat(user, span_warning("[target] is too far away to be attuned!"))
		return FALSE

	var/max_beneficiaries = 1
	var/holy_skill = user.get_skill_level(/datum/skill/magic/holy)

	switch(holy_skill)
		if(3)
			max_beneficiaries = 2
		if(4, 5)
			max_beneficiaries = 3
		if(6)
			max_beneficiaries = 4
		else
			max_beneficiaries = 1

	if(length(beneficiaries) >= max_beneficiaries)
		to_chat(user, span_warning("Your current holy skill only allows you to sustain [max_beneficiaries] blessing\s at a time. Revoke an old one first."))
		return FALSE

	user.visible_message(span_notice("[user] begins painting beneath [target]'s feet!"))

	if(!do_after(user, 1 SECONDS, target = target))
		to_chat(user, span_warning("The attunement ritual was broken by movement!"))
		return FALSE

	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || target.stat == DEAD || HAS_TRAIT(target, TRAIT_INK_AFFINITY) || !user.Adjacent(target))
		return FALSE

	var/display_name = target.name
	beneficiaries[REF(target)] = WEAKREF(target)
	ADD_TRAIT(target, TRAIT_INK_AFFINITY, TRAIT_MIRACLE)

	user.visible_message(span_nicegreen("[user] successfully completes the ritual! [display_name] is now attuned to holy paints."))
	to_chat(target, span_purple("<b>Your lux has been coated in sacred pigments. You can now walk safely through abyssal paints!</b>"))
	return TRUE

/obj/effect/proc_holder/spell/invoked/paint_attunement/Destroy()
	for(var/ref_str in beneficiaries)
		var/datum/weakref/ref = beneficiaries[ref_str]
		var/mob/living/beneficiary = ref?.resolve()
		if(beneficiary)
			REMOVE_TRAIT(beneficiary, TRAIT_INK_AFFINITY, TRAIT_MIRACLE)
	beneficiaries.Cut()
	return ..()

#define ARROW_MODE_SHARD 1
#define ARROW_MODE_COAT 2
#define ARROW_MODE_GRASP 3

/obj/effect/proc_holder/spell/invoked/dreamwakers_bow
	parent_type = /obj/effect/proc_holder/spell/invoked/abyssor_modal
	name = "Dreamwaker's Bow"
	desc = "Imagine a short-lived bow preloaded with a single arrow; the mode determines arrow type. SHARD mode fires a dream shard, which harms and causes anyone hit to bleed paint trails. COAT mode fires a glob of shielding paint, which coats the target, absorbing the next hit they take; however, it can't affect those with skin armor or wards. GRASP mode fires an abyssal tendril which yanks the target to you; however, it can only affect those with paint affinity, such as allies you've granted Paint Attunement."
	miracle = TRUE
	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "paint_blade"
	sound = 'sound/magic/abyssor_splash.ogg'

	releasedrain = 20

	invocations = list(
		"Tha'lass-vax, blacken the iron!",
		"Cri'morah, let the edges weep!",
		"kra'khen, coat this steel!"
	)
	invocation_type = "shout"
	chargetime = 0.5 SECONDS
	recharge_time = 35 SECONDS
	devotion_cost = 25
	associated_skill = /datum/skill/magic/holy

	modes = list(
		list("tag" = "SHARD", "name" = "Shard", "color" = COLOR_PATRON_ABYSSOR, "bow" = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint),
		list("tag" = "COAT", "name" = "Coat", "color" = COLOR_PATRON_ABYSSOR, "bow" = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/coat),
		list("tag" = "GRASP", "name" = "Grasp", "color" = COLOR_PATRON_ABYSSOR, "bow" = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/grasp),
	)

/obj/effect/proc_holder/spell/invoked/dreamwakers_bow/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/dreamwakers_bow/proc/try_paint_cast(list/targets, mob/living/user)
	if(!user)
		return FALSE

	var/bow_type = modes[current_mode]["bow"]
	var/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/bow = new bow_type(user.loc)
	if(user.put_in_hands(bow))
		user.visible_message(span_purple("Shimmering, abyssal paint coalesces in [user]'s empty hand, forming a volatile bow!"))
		return TRUE
	qdel(bow)
	return FALSE

/obj/effect/proc_holder/spell/invoked/dreamwakers_bow/single_use
	name = "Invoke Dream Bow"
	miracle = FALSE
	devotion_cost = 0
	desc = "Call upon your gifted umbral energy to form a volatile bow, with a single preloaded dream arrow. Switch mode to swap between three possible types: SHARD (harm target and make them bleed paint), COAT (coat target with shielding paint, conflicts with skin armor and wards), or GRASP (yanks the target to you, but only if they are attuned to sacred paints). This is a one-time use manifestation."
	recharge_time = 1 HOURS

/obj/effect/proc_holder/spell/invoked/dreamwakers_bow/single_use/cast(list/targets, mob/living/user)
	. = ..()
	if(.)
		addtimer(CALLBACK(src, PROC_REF(self_consume), user), 1)

/obj/effect/proc_holder/spell/invoked/dreamwakers_bow/single_use/proc/self_consume(mob/living/caster)
	if(caster?.mind)
		caster.mind.RemoveSpell(src)

#undef ARROW_MODE_GRASP
#undef ARROW_MODE_COAT
#undef ARROW_MODE_SHARD

/obj/effect/proc_holder/spell/invoked/ink_blessing
	parent_type = /obj/effect/proc_holder/spell/invoked/abyssor_modal
	name = "Ink Blessing"
	desc = "In Bless mode, manage your dream fragments: brief glimpses of dream you recall upon waking. Each time you sleep, you may choose one of three fragments to remember, replacing an older fragment if you had one. These dreams contain guidance, which can be bestowed upon another by casting this miracle on them. Cast on yourself to recall your currently-held fragment.\nIn Transmute mode, purify nearby abyssal paint trails within your immediate surroundings, turning them into healing trails for the attuned. In Spike mode they become spiked trails that pierce those who tread upon them, and in Refresh mode they become invigorating trails that restore energy. The more paint affected (up to 10), the longer the cooldown. If you pull targets, those attuned will get healed in your stead. If you use a paint brush staff, you can heal via pulling regardless."
	miracle = TRUE
	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "paint_heal"
	sound = 'sound/magic/abyssor_splash.ogg'
	range = 1 // no blessing from far away

	releasedrain = 20

	modes = list(
		list("tag" = "TRNS", "name" = "Transmute", "trail" = /obj/effect/ink_trail/healing, "kind" = "healing", "invocation" = list("Prash'ik, nar'n. Heal the faithful!","Ya'shna vin'thu rasa. Fruits of the sea!","Hu'maw, A'ferta'nu. Rejuvenate!"), "invocation_type" = "shout"),
		list("tag" = "BLESS", "name" = "Fragment", "invocation" = "Had'aal, let the depths guide us.", "invocation_type" = "whisper"),
		list("tag" = "SPIKE", "name" = "Spike", "trail" = /obj/effect/ink_trail/evil, "kind" = "spiked", "invocation" = list("Cri'morah, let the edges weep!", "Kra'khen, the painter bleeds!"), "invocation_type" = "shout"),
		list("tag" = "REF", "name" = "Refresh", "trail" = /obj/effect/ink_trail/invigorating, "kind" = "invigorating", "invocation" = list("Y'gathil mor, vigor of the tide!", "Ha'maw, rise and be refreshed!"), "invocation_type" = "shout")
	)
	// Hefty cooldown given we can heal a lot of people.
	// Up to double the cooldown with no int modifiers if a lot of puddles are made into healing stuff.
	recharge_time = 28 SECONDS
	chargetime = 0.5 SECONDS
	associated_skill = /datum/skill/magic/holy
	var/transmute_range = 4
	var/temp_cooldown_multiplier = 1.0
	var/dream_prompt_open = FALSE
	var/next_dream_prompt = 0

/obj/effect/proc_holder/spell/invoked/ink_blessing/on_gain(mob/living/grant_to)
	. = ..()
	ADD_TRAIT(grant_to, TRAIT_DREAM_FRAGMENTS, TRAIT_MIRACLE) // there's a more bespoke way to add this to "only abyssorites of t3 or above who chose painted path" but like, we can also just do this and it's simpler
	RegisterSignal(grant_to, COMSIG_CARBON_HANDLE_SLEEP, PROC_REF(on_mob_sleep))

/obj/effect/proc_holder/spell/invoked/ink_blessing/Destroy()
	var/mob/living/remove_from = action?.owner
	if(!remove_from)
		return ..()
	REMOVE_TRAIT(remove_from, TRAIT_DREAM_FRAGMENTS, TRAIT_MIRACLE)
	UnregisterSignal(remove_from, COMSIG_CARBON_HANDLE_SLEEP)
	return ..()

/obj/effect/proc_holder/spell/invoked/ink_blessing/proc/on_mob_sleep(mob/living/owner) // we handle dream fragment gain/overwrite here
	set waitfor = FALSE
	if(!owner || dream_prompt_open || world.time < next_dream_prompt)
		return
	if(!owner.IsSleeping())
		return
	var/list/frags = GLOB.dream_fragments.Copy()
	if(!length(frags))
		return
	dream_prompt_open = TRUE
	next_dream_prompt = world.time + 10 MINUTES
	var/datum/component/dream_fragment/current_fragment = owner.GetComponent(/datum/component/dream_fragment)
	var/list/options = list()
	for(var/i in 1 to min(3, length(frags)))
		var/datum/component/dream_fragment/path = pick(frags)
		frags -= path
		options["...[path::dream_blurb]..."] = path
	if(current_fragment)
		options["Keep current fragment."] = /datum/component/dream_fragment // dummy value
	var/choice = tgui_input_list(owner, "Which dream are you drawn to?", "DREDGE THE DEPTHS", options, "Keep current fragment.", 30 SECONDS)
	dream_prompt_open = FALSE
	if(QDELETED(src) || QDELETED(owner) || action?.owner != owner)
		return
	if(choice && choice != "Keep current fragment.")
		qdel(owner.GetComponent(/datum/component/dream_fragment))
		owner.AddComponent(options[choice])
	return

/obj/effect/proc_holder/spell/invoked/ink_blessing/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/ink_blessing/proc/try_paint_cast(list/targets, mob/living/user)
	var/atom/cast_on = length(targets) ? targets[1] : null
	if(current_mode == 2 ? bless(cast_on, user) : trans())
		return TRUE
	return FALSE

/obj/effect/proc_holder/spell/invoked/ink_blessing/proc/trans() // classic functionality: turn paint puddles around you into healing paint
	var/mob/living/user = action?.owner
	if(!user)
		return FALSE

	var/turf/center = get_turf(user)
	if(!center)
		return FALSE

	var/obj/effect/ink_trail/trail_type = modes[current_mode]["trail"]
	var/trail_kind = modes[current_mode]["kind"]

	var/affected_count = 0
	for(var/obj/effect/ink_trail/trail in range(transmute_range, center))
		trail.apply_custom_effect(
			new_buff = trail_type::buff_payload,
			new_debuff = trail_type::debuff_payload,
			new_icon_state = trail_type::icon_state,
			new_color = trail_type::color,
			consume = trail_type::consume_buff,
			deny = trail_type::deny_buff,
			new_duration = 15 SECONDS,
			to_pulled = trail_type::apply_to_pulled
		)
		affected_count++

	if(affected_count > 0)
		to_chat(user, span_nicegreen("I have successfully converted [affected_count] puddles into [trail_kind] paint!"))
		temp_cooldown_multiplier = clamp(1.0 + (affected_count * 0.08), 1.0, 2.0)
		return TRUE
	else
		to_chat(user, span_warning("There were no abyssal paint puddles nearby to transmute."))
		return FALSE

/obj/effect/proc_holder/spell/invoked/ink_blessing/proc/bless(atom/cast_on, mob/living/owner) // newer addition: manage dream fragments
	var/datum/component/dream_fragment/current_fragment = owner.GetComponent(/datum/component/dream_fragment)
	if(!current_fragment)
		to_chat(owner, span_warning("I don't have a remembered fragment of dream to bestow! I may find one in the depths of dream..."))
		return FALSE
	if(!ishuman(cast_on) || cast_on == owner) // cast on yourself, or an invalid target: remember your current dream fragment, but don't gain any buffs or consume it
		to_chat(owner, span_info("I slip into a brief waking dream, recalling my tightly-held fragment..."))
		to_chat(owner, span_purple(current_fragment.dream_text))
		return FALSE // no cooldown/cost for just recalling your fragment
	else // cast on a humanmob: give them the buff
		var/mob/living/carbon/human/human_target = cast_on
		if(human_target.cmode)
			to_chat(owner, span_warning("They are too tense!"))
			return FALSE
		cast_on.TakeComponent(current_fragment)
		return TRUE

/obj/effect/proc_holder/spell/invoked/ink_blessing/start_recharge()
	recharge_time = initial(recharge_time)
	..()
	recharge_time *= temp_cooldown_multiplier
	temp_cooldown_multiplier = 1.0

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend
	name = "Wake Dreamfiend"
	desc = "Summons a Dreamfiend to hound your target. Its power depends on your connection to the depths: Heretics and Painters will call stronger fiends than Acolytes or Missionaries. Point in combat mode to change its target; cast the spell again to banish it. The cooldown starts once it dies or is banished."
	miracle = TRUE
	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "dreamfiend"
	range = 7
	chargetime = 1.5 SECONDS
	sound = 'sound/foley/bubb (1).ogg'
	invocations = list("Wake the dream, consume what Is!") // differentiate from normal call dreamfiend
	invocation_type = "shout"
	recharge_time = 10 MINUTES // twice normal call dreamfiend, plus it only starts once the fiend is gone

	devotion_cost = 100
	associated_skill = /datum/skill/magic/holy

	// Teleport parameters
	var/inner_tele_radius = 1
	var/outer_tele_radius = 2
	var/include_dense = FALSE
	var/include_teleport_restricted = FALSE

	var/mob/living/simple_animal/hostile/rogue/dreamfiend/fiend
	var/static/list/ancient_roles = list("Painter")
	var/static/list/ancient_advjobs = list("Heretic", "Heretic Spy")

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend/proc/try_paint_cast(list/targets, mob/living/user)
	var/atom/cast_on = length(targets) ? targets[1] : null
	var/mob/living/carbon/human/human_owner = user
	if(!ishuman(user) || fiend || user.energy < 50)
		return FALSE
	var/mob/living/target = cast_on

	if(!istype(target) || target.stat == DEAD)
		to_chat(user, span_warning("This spell only works on lyving creatures!"))
		return FALSE

	fiend = summon_dreamfiend(
		target = target,
		user = user,
		F = ((human_owner.job in ancient_roles) || (human_owner.advjob in ancient_advjobs)) ? /mob/living/simple_animal/hostile/rogue/dreamfiend/ancient/summoned : /mob/living/simple_animal/hostile/rogue/dreamfiend/major,
		outer_tele_radius = outer_tele_radius,
		inner_tele_radius = inner_tele_radius,
		include_dense = FALSE,
		include_teleport_restricted = FALSE
	)
	if(!fiend)
		fiend = null
		to_chat(user, span_warning("No valid space to manifest the dreamfiend!"))
		return FALSE
	RegisterSignal(user, COMSIG_MOB_POINTED, PROC_REF(handle_point))
	ADD_TRAIT(fiend, TRAIT_INK_AFFINITY, TRAIT_MIRACLE) // it's a friend!
	RegisterSignal(fiend, COMSIG_MOB_DEATH, PROC_REF(handle_death))
	RegisterSignal(fiend, COMSIG_QDELETING, PROC_REF(handle_death)) // despite the name this is a generic proc for 'the fiend is gone'; if it vanishes on its own it gets qdel'd without calling death()
	user.energy_add(-50)
	return TRUE

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend/start_recharge()
	if(fiend)
		finish_recharge()
		return
	return ..()

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend/Click()
	if(fiend && action?.owner == usr)
		fiend.visible_message(span_notice("\The [fiend] <i>snaps</i> out of reality as it is forcibly banished!"))
		qdel(fiend)
		return
	return ..()

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend/proc/handle_point(mob/living/carbon/human/source, atom/target)
	SIGNAL_HANDLER
	if(fiend && fiend.ai_controller && isliving(target) && source.cmode && target != fiend)
		fiend.visible_message(span_warning("[fiend] abruptly changes targets, lunging at [target]!"))
		fiend.ai_controller.CancelActions()
		fiend.ai_controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, target)
		fiend.ai_controller.set_blackboard_key(BB_MAIN_TARGET, target)
		fiend.ai_controller.insert_blackboard_key_lazylist(BB_BASIC_MOB_RETALIATE_LIST, target)

/obj/effect/proc_holder/spell/invoked/wake_dreamfiend/proc/handle_death()
	SIGNAL_HANDLER
	if(fiend)
		UnregisterSignal(fiend, list(COMSIG_MOB_DEATH, COMSIG_QDELETING))
	if(action?.owner)
		UnregisterSignal(action.owner, COMSIG_MOB_POINTED)
	fiend = null
	charge_counter = 0
	start_recharge()

/obj/effect/proc_holder/spell/invoked/undine_projection
	name = "Undine Projection"
	desc = "Submerge yourself in water to reach through the Dream, projecting yourself into a body of water nearby a known target as a water spirit. The projection is fragile, and cannot move outside of water; nor can it deliver dream visions directly. Resist (bound to X by default) to return to your body."
	miracle = TRUE
	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "paint_infusion"
	sound = 'sound/magic/abyssor_splash.ogg'

	releasedrain = 5 // it's a t4, but you're also... knocking yourself out to use it and leaving your body defenseless. idt the stamcost matters here

	invocations = list(
		"O'khor, will of the waves!",
		"Thal'ass, shape the sea!",
		"Kyma'tist, the abyss sees all!"
	)
	invocation_type = "shout"
	chargetime = 1.5 SECONDS
	recharge_time = 45 SECONDS
	devotion_cost = 100
	associated_skill = /datum/skill/magic/holy

/obj/effect/proc_holder/spell/invoked/undine_projection/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/undine_projection/proc/try_paint_cast(list/targets, mob/living/user)
	if(!user || !user.mind)
		return FALSE

	if(!istype(get_turf(user), /turf/open/water))
		to_chat(user, span_warning("I must stand within the waves to reach the depths!"))
		return FALSE

	if(!user.mind.known_people.len)
		to_chat(user, span_warning("I don't know anyone."))
		return FALSE

	var/list/eligible_players = list()
	for(var/people in user.mind.known_people)
		eligible_players += people
	eligible_players = sortList(eligible_players)

	var/input = tgui_input_list(user, "Who do you wish to find?", "Projection", eligible_players)
	if(QDELETED(src) || !user?.mind || !istype(get_turf(user), /turf/open/water) || isnull(input))
		to_chat(user, span_warning("No target selected."))
		return FALSE

	var/turf/open/water/target_turf
	main_loop:
		for(var/mob/living/carbon/human/HL in GLOB.human_list)
			if(HL.real_name != input)
				continue
			if(LAZYLEN(HL.contents) < 4)
				to_chat(user, span_warning("I sense reaching them now might be unwise."))
				return FALSE
			for(var/turf/open/water/candidate in view(7, get_turf(HL)))
				if(!istype(candidate, /turf/open/water/bath)) // sob.
					target_turf = candidate
					break main_loop
	if(!target_turf)
		to_chat(user, span_warning("[input] is not near any water, I cannot reach them..."))
		return FALSE

	remove_ranged_ability() // otherwise our click intercept sticks around and causes issues
	if(create_undine(user, target_turf))
		return TRUE
	return FALSE

/proc/create_undine(mob/living/carbon/human/user, turf/target_turf)
	if(!ishuman(user) || !user.client || !user.mind?.active || HAS_TRAIT(user, TRAIT_POSSESSED))
		return FALSE
	var/mob/living/simple_animal/undine/projection = new /mob/living/simple_animal/undine(target_turf)
	var/tmpdir = user.dir
	user.setDir(SOUTH)
	var/mutable_appearance/ico = new(user.appearance)
	user.setDir(tmpdir)
	user.set_resting(TRUE, TRUE)
	ico.color = "#6a9295"
	ico.alpha = 200 // watery effect without being TOO hard to see
	projection.appearance = ico
	var/datum/language_holder/lang = user.mind.get_language_holder()
	var/datum/skill_holder/skills = user.ensure_skills()
	var/list/user_skills = skills.known_skills.Copy()
	projection.name = user.name
	projection.key = user.key
	projection.original_body = user
	var/datum/mind/undine_mind = projection.mind
	if(undine_mind)
		var/datum/language_holder/proj_lang = undine_mind.get_language_holder()
		proj_lang.copy_known_languages_from(lang)
		undine_mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/undine_teleport, projection)
		undine_mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/projectile/waterbolt/undine, projection)
		var/datum/skill_holder/undine_skills = projection.ensure_skills()
		undine_skills.known_skills = user_skills // this is almost never going to be relevant HOWEVER it is really funny that undine can fish and this enables it (they have pacifist so wskills won't matter)
	projection.RegisterSignal(user, COMSIG_QDELETING, TYPE_PROC_REF(/mob/living/simple_animal/undine, entrap_spirit))
	projection.RegisterSignal(projection, COMSIG_MOB_DEATH, TYPE_PROC_REF(/mob/living/simple_animal/undine, come_back))
	projection.RegisterSignal(projection, COMSIG_LIVING_RESIST, TYPE_PROC_REF(/mob/living/simple_animal/undine, come_back))
	projection.RegisterSignal(user, COMSIG_MOB_DEATH, TYPE_PROC_REF(/mob/living/simple_animal/undine, alert_death))
	projection.desc = "A water spirit shaped by an Abyssorite's will. It looks fragile." // idk why this is being overridden to null if it's done any earlier
	return projection

/mob/living/simple_animal/undine
	real_name = "Undine"
	maxHealth = 1
	health = 1
	minbodytemp = 0
	maxbodytemp = INFINITY // So they do not die from cold/hot water tiles...
	pass_flags = PASS_ALL // can't leave the water, but bars/grates won't stop you
	base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB, INTENT_HARM)
	held_items = list(null, null)
	dextrous = TRUE
	cmode = FALSE
	var/last_tochat
	var/mob/living/carbon/human/original_body

/mob/living/simple_animal/undine/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_TRAM_MOVER, TRAIT_MIRACLE) // this prevents movement slowdown from water. that's all it does.
	ADD_TRAIT(src, TRAIT_PACIFISM, TRAIT_MIRACLE) // i don't. think this will be needed. but just in case because I KNOW HOW YOU PEOPLE ARE
	RegisterSignal(src, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(handle_move))

/mob/living/simple_animal/undine/ConveyorMove() // they can only be in water, so this is a river; and as a water spirit they should not be washed away by rivers!
	return

/mob/living/simple_animal/undine/proc/handle_move(mob/source, newloc)
	SIGNAL_HANDLER
	if(!istype(newloc, /turf/open/water))
		if(world.time > (last_tochat + 10 SECONDS))
			to_chat(src, span_warning("I can't leave the water!"))
			last_tochat = world.time
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

// if your main body gets actually deleted - like, through being gibbed - your undine can no longer die. this is to prevent someone whacking you and sending you to the no body zone
// this is at the cost of being a water spirit forever. resisting will still ghost you, if you change your mind about the whole "eternally bound river spirit" thing
/mob/living/simple_animal/undine/proc/entrap_spirit()
	status_traits |= GODMODE

/mob/living/simple_animal/undine/proc/alert_death()
	to_chat(src, span_danger("My link to my body fades, its lyfeforce vanishing. To dissolve my current form would surely kill me in truth."))

/mob/living/simple_animal/undine/proc/come_back()
	if(!QDELETED(original_body) && key)
		original_body.key = key
	visible_message(span_warning("[src] collapses, leaving naught but a splash of water in [p_their()] wake..."))
	playsound(get_turf(src), 'sound/magic/abyssor_splash.ogg', 70, TRUE)
	drop_all_held_items()
	qdel(src)

/mob/living/simple_animal/undine/update_sneak_invis(reset = FALSE)
	return // don't fucking remove our translucency???

/obj/effect/proc_holder/spell/invoked/projectile/waterbolt/undine
	name = "Water Bolt"
	desc = "Shoot out a magical bolt of water that extinguishes fires from a distance. Can be cast on yourself to put out flames."
	overlay_icon = 'icons/mob/actions/roguespells.dmi'
	overlay_state = "frost_bolt"
	sound = 'sound/foley/water_land1.ogg'
	range = 15
	releasedrain = 10
	recharge_time = 2 SECONDS
	projectile_type = /obj/projectile/energy/waterbolt
	invocation_type = "none"

/obj/effect/proc_holder/spell/invoked/undine_teleport
	name = "Abyssal Jaunt"
	invocation_type = "none"
	associated_skill = /datum/skill/magic/holy
	desc = "Slip beneath the waves through the Dream but for a moment, emerging in a nearby pool of water."

	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "paint_infusion"
	sound = 'sound/magic/abyssor_splash.ogg'

	recharge_time = 1 SECONDS

	chargetime = 1.5 SECONDS


/obj/effect/proc_holder/spell/invoked/undine_teleport/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/invoked/undine_teleport/proc/try_paint_cast(list/targets, mob/living/user)
	var/atom/cast_on = length(targets) ? targets[1] : null
	var/turf/open/water/target_turf = get_turf(cast_on)
	if(!istype(target_turf))
		to_chat(user, span_warning("I can only jaunt to water!"))
		return FALSE
	var/mob/living/simple_animal/undine/projection = user
	projection.visible_message(span_warning("[projection] dives beneath the waves!"), span_info("I dive beneath the waves..."))
	projection.forceMove(target_turf)
	projection.visible_message(span_warning("[projection] emerges from beneath the waves!"), span_info("...and emerge somewhere else!"))
	return TRUE

// DREAM RITUAL ONLY SPELLS
/obj/effect/proc_holder/spell/self/oneiric_sanctuary
	name = "Oneiric Sanctuary"
	human_req = TRUE
	associated_skill = /datum/skill/magic/holy
	desc = "Invoke the right of sanctuary, bargained for with a great Leviathan. Draws both you and a grabbed, consenting target into a reasonably safe portion of the the Divine Dream for a private meeting."

	invocations = list("O Leviathan, I invoke the right of sanctuary!") // this technically breaks the 'no invocations in other languages' rule but it is very obvious what's happened. nothing else in the game looks like someone getting abyssordreamed; also it's not a combat miracle
	invocation_type = "shout"

	overlay_icon = 'icons/mob/actions/abyssormiracles.dmi'
	action_icon = 'icons/mob/actions/abyssormiracles.dmi'
	overlay_state = "deepheal"
	sound = 'sound/magic/abyssor_splash.ogg'

	recharge_time = 1 SECONDS


/obj/effect/proc_holder/spell/self/oneiric_sanctuary/cast(list/targets, mob/living/user)
	. = try_paint_cast(targets, user)
	if(!. && !QDELETED(src) && !QDELETED(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/self/oneiric_sanctuary/proc/try_paint_cast(list/targets, mob/living/user)
	var/mob/living/carbon/human/human_owner = user
	var/obj/item/grabbing/grab = locate() in human_owner.held_items
	if(!grab || !grab.grabbed || !ishuman(grab.grabbed))
		to_chat(human_owner, span_warning("I must be grabbing someone to pull into the Dream!"))
		return FALSE
	var/mob/living/carbon/human/target = grab.grabbed
	if(human_owner.cmode || target.cmode)
		to_chat(human_owner, span_warning("[human_owner.cmode ? "I am" : "they are"] too tense!"))
		return FALSE
	if(alert(target, "You feel a tug from [human_owner]... do you wish to enter the Divine Dream?", "THE ABYSS YAWNS", "Yes", "No") != "Yes")
		to_chat(human_owner, span_warning("[target] resists!"))
		return FALSE
	if(QDELETED(src) || QDELETED(human_owner) || QDELETED(target) || human_owner.cmode || target.cmode || QDELETED(grab) || grab.grabbed != target || !(grab in human_owner.held_items))
		return FALSE
	teleport_to_dream(human_owner, force = TRUE, silent = TRUE, weapons = FALSE)
	teleport_to_dream(target, force = TRUE, silent = TRUE, weapons = FALSE)

	addtimer(CALLBACK(src, PROC_REF(self_consume), human_owner), 1)
	return TRUE

/obj/effect/proc_holder/spell/self/oneiric_sanctuary/proc/self_consume(mob/living/target_mob)
	if(target_mob?.mind)
		target_mob.mind.RemoveSpell(src)

/obj/item/abyssal_talisman
	name = "Abyssal Talisman"
	desc = "A strange trinket crafted by an Abyssorite. It is perpetually damp, and yearns to return to the sea."
	w_class = WEIGHT_CLASS_TINY
	icon = 'icons/mob/actions/abyssormiracles.dmi'
	icon_state = "bends"
	var/mob/living/carbon/human/creator
	var/turf/valid_turf_type = /turf/open/water/ocean

/obj/item/abyssal_talisman/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Throw this into [valid_turf_type::name] to summon [creator || "its creator"]'s spirit.")

/obj/item/abyssal_talisman/greater
	name = "Greater Abyssal Talisman"
	desc = "A strange trinket crafted by an Abyssorite. It is perpetually damp, and is inexorably drawn towards water."
	valid_turf_type = /turf/open/water

/obj/item/abyssal_talisman/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(!creator || !istype(get_turf(src), valid_turf_type))
		return
	var/turf/origin = get_turf(creator)
	if(alert(creator, "You feel your spirit tugged towards the waves - will you answer the call of your talisman?", "THE WAVES SWELL", "Yes", "No") == "Yes" && !QDELETED(src) && !QDELETED(creator) && istype(get_turf(src), valid_turf_type) && create_undine(creator, get_turf(src)))
		origin.visible_message(span_warning("[creator] vanishes into the scent of the sea!"))
		qdel(src)
	else
		visible_message(span_info("The talisman remains silent, its call unanswered."))
