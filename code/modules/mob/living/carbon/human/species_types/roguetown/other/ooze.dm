/datum/species/ooze
	name = "Ooze"
	id = "ooze"
	/// Only the appearance survives severance. Equipment stays on the discarded limb.
	var/list/lost_taur
	race_groups = list("Construct")
	desc = "<b>Ooze</b><br>\
	In the dungeons and ruins of the duchy of Rockhill, corpses both ancient and fresh litter the ground. \
	With the appearance of Rot in our realm there was a reactionary substance formed by the natural world, the Ooze. \
	Taking the form of unintelligent slimes that act as agents of renewal, they digest dead remains and neutralize the Rot where it can be found. \
	Tied to no singular god they seem to be the planet's immune system come to life, yet in the cursed loam of the vale there has been a unique result at times.. \
	When an ooze consumes a corpse fresh, mummified, or skeletal, they retain the memories and skills of the fallen adventurers or commoners that litter the ruins. \
	Taking on new life, they adopt the mannerisms of this formative meal even if they can realize and mentally separate from their template, although many think of themselves as these dead peoples, insisting this is but a second chance at life..<br>\
	(+1 CON | +1 WIL | -1 INT) <br>\
	<a href='byond://winset?command=Racial-Features%20ooze'>Racial Features: Oozes</a><br>"


	default_color = "79F299"
	species_traits = list(EYECOLOR,HAIR,FACEHAIR,LIPS,STUBBLE,OLDGREY,MUTCOLORS)
	default_features = MANDATORY_FEATURE_LIST
	use_skintones = FALSE
	possible_ages = ALL_AGES_LIST
	disliked_food = NONE
	liked_food = NONE
	changesource_flags = MIRROR_BADMIN | WABBAJACK | MIRROR_MAGIC | MIRROR_PRIDE | RACE_SWAP | SLIME_EXTRACT
	restricted_virtues = list(/datum/virtue/thinblood)
	limbs_icon_m = 'icons/roguetown/mob/bodies/m/mt.dmi'
	limbs_icon_f = 'icons/roguetown/mob/bodies/f/fm.dmi'
	dam_icon = 'icons/roguetown/mob/bodies/dam/dam_male.dmi'
	dam_icon_f = 'icons/roguetown/mob/bodies/dam/dam_female.dmi'
	soundpack_m = /datum/voicepack/male
	soundpack_f = /datum/voicepack/female
	offset_features = list(
		OFFSET_ID = list(0,1), OFFSET_GLOVES = list(0,1), OFFSET_WRISTS = list(0,1),\
		OFFSET_CLOAK = list(0,1), OFFSET_FACEMASK = list(0,1), OFFSET_HEAD = list(0,1), \
		OFFSET_FACE = list(0,1), OFFSET_BELT = list(0,1), OFFSET_BACK = list(0,1), \
		OFFSET_NECK = list(0,1), OFFSET_MOUTH = list(0,1), OFFSET_PANTS = list(0,1), \
		OFFSET_SHIRT = list(0,1), OFFSET_ARMOR = list(0,1), OFFSET_HANDS = list(0,1), OFFSET_UNDIES = list(0,1), \
		OFFSET_ID_F = list(0,-1), OFFSET_GLOVES_F = list(0,0), OFFSET_WRISTS_F = list(0,0), OFFSET_HANDS_F = list(0,0), \
		OFFSET_CLOAK_F = list(0,0), OFFSET_FACEMASK_F = list(0,-1), OFFSET_HEAD_F = list(0,-1), \
		OFFSET_FACE_F = list(0,-1), OFFSET_BELT_F = list(0,0), OFFSET_BACK_F = list(0,-1), \
		OFFSET_NECK_F = list(0,-1), OFFSET_MOUTH_F = list(0,-1), OFFSET_PANTS_F = list(0,0), \
		OFFSET_SHIRT_F = list(0,0), OFFSET_ARMOR_F = list(0,0), OFFSET_UNDIES_F = list(0,-1), \
		OFFSET_TAUR = list(-16,0), OFFSET_TAUR_F = list(-16,0), \
		)
	race_bonus = list(STAT_CONSTITUTION = 1, STAT_WILLPOWER = 1, STAT_INTELLIGENCE = -1)
	inherent_traits = list(
						TRAIT_WATERBREATHING,
						TRAIT_NOFALLDAMAGE2,
						TRAIT_ZOMBIE_IMMUNE,
						TRAIT_EASYDISMEMBER,
						TRAIT_REGROW_LIMBS,
						TRAIT_NASTY_EATER,
						)
	allowed_taur_types = list(
		/obj/item/bodypart/taur/biglegs,
		/obj/item/bodypart/taur/biglegsstanced,
		/obj/item/bodypart/taur/otie,
		/obj/item/bodypart/taur/canine,
		/obj/item/bodypart/taur/venard,
		/obj/item/bodypart/taur/drake,
		/obj/item/bodypart/taur/dragon,
		/obj/item/bodypart/taur/noodle,
		/obj/item/bodypart/taur/horse,
		/obj/item/bodypart/taur/goat,
		/obj/item/bodypart/taur/deer,
		/obj/item/bodypart/taur/redpanda,
		/obj/item/bodypart/taur/bunny,
		/obj/item/bodypart/taur/rat,
		/obj/item/bodypart/taur/skunk,
		/obj/item/bodypart/taur/kitsune,
		/obj/item/bodypart/taur/feline,
		/obj/item/bodypart/taur/snep,
		/obj/item/bodypart/taur/tiger,
		/obj/item/bodypart/taur/spider,
		/obj/item/bodypart/taur/centipede,
		/obj/item/bodypart/taur/tentacle,
		/obj/item/bodypart/taur/sloog,
		/obj/item/bodypart/taur/ant,
		/obj/item/bodypart/taur/wasp,
		/obj/item/bodypart/taur/insect,
		/obj/item/bodypart/taur/mermaid,
		/obj/item/bodypart/taur/lamia,
		/obj/item/bodypart/taur/lamiastriped,
		/obj/item/bodypart/taur/fatlamia,
		/obj/item/bodypart/taur/orca,
		OCHRE_TAUR_TYPES
	)
	enflamed_icon = "widefire"
	customizers = list(
		/datum/customizer/organ/eyes/humanoid,
		/datum/customizer/bodypart_feature/hair/head/humanoid,
		/datum/customizer/bodypart_feature/hair/facial/humanoid,
		/datum/customizer/bodypart_feature/accessory,
		/datum/customizer/bodypart_feature/face_detail,
		/datum/customizer/bodypart_feature/underwear,
		/datum/customizer/bodypart_feature/legwear,
		/datum/customizer/organ/penis/anthro,
		/datum/customizer/organ/breasts/ooze,
		/datum/customizer/organ/vagina/human_anthro,
		/datum/customizer/organ/testicles/anthro,
		/datum/customizer/bodypart_feature/pubes,
		/datum/customizer/bodypart_feature/pits,
		/datum/customizer/organ/tail/anthro,
		/datum/customizer/organ/tail/manticore/tailed,
		/datum/customizer/organ/tail_feature/anthro,
		/datum/customizer/organ/snout/anthro,
		/datum/customizer/organ/ears/anthro,
		/datum/customizer/organ/horns/anthro,
		/datum/customizer/organ/frills/anthro,
		/datum/customizer/organ/wings/anthro,
		/datum/customizer/organ/neck_feature/anthro,
		)
	body_marking_sets = list(
		/datum/body_marking_set/none,
		/datum/body_marking_set/construct_plating_light,
		/datum/body_marking_set/construct_plating_medium,
		/datum/body_marking_set/construct_plating_heavy,
		/datum/body_marking_set/belly,
		/datum/body_marking_set/bellysocks,
		/datum/body_marking_set/tiger,
		/datum/body_marking_set/tiger_dark,
		/datum/body_marking_set/gradient,
		)
	body_markings = list(
		/datum/body_marking/eyeliner,
		/datum/body_marking/tall_eyes,
		/datum/body_marking/outer_tall_eyes,
		/datum/body_marking/blank_face,
		/datum/body_marking/tonage,
		/datum/body_marking/nose,
		/datum/body_marking/construct_plating_light,
		/datum/body_marking/construct_plating_medium,
		/datum/body_marking/construct_plating_heavy,
		/datum/body_marking/construct_head_standard,
		/datum/body_marking/construct_head_round,
		/datum/body_marking/construct_standard_eyes,
		/datum/body_marking/construct_visor_eyes,
		/datum/body_marking/construct_psyclops_eye,
		/datum/body_marking/flushed_cheeks,
		/datum/body_marking/plain,
		/datum/body_marking/tiger,
		/datum/body_marking/tiger/dark,
		/datum/body_marking/sock,
		/datum/body_marking/socklonger,
		/datum/body_marking/tips,
		/datum/body_marking/bellyscale,
		/datum/body_marking/bellyscaleslim,
		/datum/body_marking/bellyscalesmooth,
		/datum/body_marking/bellyscaleslimsmooth,
		/datum/body_marking/buttscale,
		/datum/body_marking/belly,
		/datum/body_marking/bellyslim,
		/datum/body_marking/butt,
		/datum/body_marking/tie,
		/datum/body_marking/tiesmall,
		/datum/body_marking/backspots,
		/datum/body_marking/front,
		/datum/body_marking/drake_eyes,
		/datum/body_marking/spotted,
		/datum/body_marking/harlequin,
		/datum/body_marking/harlequinreversed,
		/datum/body_marking/bangs,
		/datum/body_marking/bun,
		/datum/body_marking/gradient,
	)
	organs = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain/ooze,
		ORGAN_SLOT_HEART = /obj/item/organ/heart/ooze,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs/ooze,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/ooze,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/wild_tongue/ooze,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver/ooze,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach/ooze,
		)

////// ORGAN SPRITES, provided by VelSlime
/obj/item/organ/brain/ooze
	desc = "A dense knot of concentrated ooze, serving as the central processing hub for the creature's thoughts, memories, and instincts. Despite its seemingly primitive composition, it is capable of remarkably complex cognition."
	name = "Ooze Neural Core"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	organ_flags = ORGAN_ORGANIC
	decoy_override = TRUE

/obj/item/organ/lungs/ooze
	name = "Ooze Breathing Sac"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	icon_state = "liver" //No lungs sprite, re-using the liver sprite instead.
	desc = "A porous, gelatinous sac that absorbs and processes gases through its permeable membrane. Its internal structure constantly shifts and contracts to facilitate respiration."
	organ_flags = ORGAN_ORGANIC

/obj/item/organ/heart/ooze
	desc = "A pulsing mass of dense, viscous fluid that circulates nutrients and vital compounds throughout the body. Its rhythmic contractions keep the creature's amorphous form alive and cohesive."
	name = "Ooze Fluid Pump"
	icon_state = "heart"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	organ_flags = ORGAN_ORGANIC

// The pump uses a single sprite whether beating or stopped.
/obj/item/organ/heart/ooze/update_icon()
	icon_state = initial(icon_state)

/obj/item/organ/heart/ooze/prepare_eat(mob/living/carbon/human/user)
	var/obj/item/reagent_containers/food/snacks/organ/snack = ..()
	snack.icon_state = initial(icon_state)
	return snack

/obj/item/organ/eyes/ooze
	desc = "Clusters of light-sensitive cells suspended within a translucent gelatinous membrane. They allow the creature to perceive its surroundings, though their appearance bears little resemblance to conventional eyes."
	name = "Ooze Ocular Sensors"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	organ_flags = ORGAN_ORGANIC

/obj/item/organ/tongue/wild_tongue/ooze
	desc = "A small collection of specialized sensory cells capable of detecting and distinguishing a wide variety of tastes."
	name = "Ooze Taste Buds"
	icon_state = "tongue"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	organ_flags = ORGAN_ORGANIC

/obj/item/organ/stomach/ooze
	desc = "A remarkably elastic chamber capable of dissolving and breaking down ingested matter within a bath of digestive fluids. Its walls continually reshape themselves to accommodate whatever the creature happens to consume."
	name = "Ooze Digestive Chamber"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	organ_flags = ORGAN_ORGANIC

/obj/item/organ/liver/ooze
	desc = "A dense, sponge-like organelle responsible for filtering harmful substances and processing toxins throughout the body."
	name = "Ooze Detoxification Organelle"
	icon = 'modular_ochrevalley/icons/obj/velslime.dmi'
	organ_flags = ORGAN_ORGANIC

/datum/species/ooze/check_roundstart_eligible()
	return TRUE

/datum/species/ooze/intercept_death(mob/living/carbon/human/human, gibbed)
	// Gibbing and dusting delete the body a suffering blob would need to restore.
	if(gibbed)
		return FALSE
	if(HAS_TRAIT(human, TRAIT_OOZE_SUFFERING))
		return istype(human.loc, /obj/shapeshift_holder/ooze_death)
	if(istype(human.loc, /obj/shapeshift_holder))
		var/obj/shapeshift_holder/old_form = human.loc
		old_form.restore()
	var/datum/component/amorphous_landing/landing = human.GetComponent(/datum/component/amorphous_landing)
	if(landing?.is_landing)
		landing.restore_landing_sprite()
	var/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/shape = new(human.loc)
	shape.color = "#[human.dna.features["mcolor"]]"
	new /obj/shapeshift_holder/ooze_death(shape, human)
	shape.name = "[human]"
	if(shape.mind)
		shape.apply_status_effect(/datum/status_effect/debuff/deadite_grace/ooze)
	return TRUE

/datum/species/ooze/on_species_gain(mob/living/carbon/C, datum/species/old_species, datum/preferences/pref_load)
	. = ..()
	RegisterSignal(C, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	if(ishuman(C))
		var/datum/action/cooldown/regrow_limb/regrowth = new()
		regrowth.Grant(C)
		C.AddSpell(new /obj/effect/proc_holder/spell/self/oozing)

/datum/species/ooze/on_species_loss(mob/living/carbon/human/C, datum/species/new_species, pref_load)
	. = ..()
	UnregisterSignal(C, COMSIG_MOB_SAY)
	C.RemoveSpell(/obj/effect/proc_holder/spell/self/oozing)
	for(var/datum/action/cooldown/regrow_limb/regrowth in C.actions)
		qdel(regrowth)
	qdel(C.GetComponent(/datum/component/amorphous_landing))

//SLIME FORM WOOO

/obj/effect/proc_holder/spell/targeted/shapeshift/ooze
	name = "Blob Form"
	desc = ""
	overlay_state = ""
	gesture_required = TRUE
	chargetime = 5 SECONDS
	recharge_time = 50
	cooldown_min = 50
	die_with_shapeshifted_form = FALSE
	shapeshift_type = /mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/transformed
	convert_damage = FALSE
	do_gib = FALSE
	/// Cooldown applied when the blob form is killed, instead of the normal recharge_time.
	var/death_recharge_time = 120 SECONDS

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/transformed
	melee_damage_lower = 9
	melee_damage_upper = 14
	del_on_deaggro = null
	defprob = 70

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/transformed/death(gibbed)
	var/obj/shapeshift_holder/ooze_blob/form = locate() in src
	if(!form)
		return ..()
	form.shapeDeath()

/obj/shapeshift_holder/ooze_blob

/obj/shapeshift_holder/ooze_blob/shapeDeath()
	var/obj/effect/proc_holder/spell/targeted/shapeshift/ooze/blob_spell = source
	if(blob_spell)
		// Set the fixed penalty after start_recharge recalculates the normal cooldown.
		blob_spell.start_recharge()
		blob_spell.charge_counter = blob_spell.recharge_time - blob_spell.death_recharge_time
	return ..()

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering
	name = "suffering ooze"
	health = 200
	maxHealth = 200
	melee_damage_lower = 0
	melee_damage_upper = 0
	del_on_deaggro = null
	defprob = 70
	move_to_delay = 20
	STASTR = 2
	STASPD = 2

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_PACIFISM, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_SPELLCOCKBLOCK, INNATE_TRAIT)

// Block the inherited chomp, including its knockdown and breath damage.
/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/AttackingTarget()
	return FALSE

// Spell actions have no clicked target, including spells that bypass ordinary silence.
/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/can_perform_combat_action(atom/target, show_warning = TRUE)
	return !isnull(target) && !isliving(target) && ..()

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/attackby(obj/item/tool, mob/user, params)
	if(!istype(tool, /obj/item/reagent_containers/lux))
		return ..()
	var/datum/surgery_step/absorb_lux/step = locate() in GLOB.surgery_steps
	step.try_op(user, src, null, tool)
	return TRUE

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/UnarmedAttack(atom/A)
	if(!istype(A, /obj/item/reagent_containers/lux))
		return ..()
	var/datum/surgery_step/absorb_lux/step = locate() in GLOB.surgery_steps
	return step.try_op(src, src, null, A)

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/fully_heal(admin_revive = FALSE, break_restraints = FALSE)
	. = ..()
	if(admin_revive)
		var/obj/shapeshift_holder/ooze_death/H = get_ooze_revival_holder()
		var/mob/living/carbon/human/body = H?.stored
		body?.regrow_missing_limb(BODY_ZONE_TAUR)

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/revive(full_heal = FALSE, admin_revive = FALSE, bypass_foreign_brain_check = FALSE)
	var/obj/shapeshift_holder/ooze_death/H = get_ooze_revival_holder()
	if(!H)
		return FALSE
	var/mob/living/carbon/human/body = H.stored
	if(full_heal && admin_revive)
		body.regrow_missing_limb(BODY_ZONE_TAUR)
	H.restore(death = FALSE)
	return !QDELETED(body) && body.loc != H && !body.notransform && body.stat != DEAD

/// Restore a miracle's suffering patient and redirect its aftereffects to the humanoid.
/obj/shapeshift_holder/ooze_death/proc/revive_patient(list/targets)
	var/mob/living/patient = targets[1]
	if(QDELETED(patient) || patient.get_ooze_revival_holder() != src)
		return null
	var/mob/living/body = stored
	if(!patient.revive())
		return null
	targets[1] = body
	return body

/// Ordinary mobs and voluntary blob forms are not collapsed Ooze patients.
/mob/living/proc/get_ooze_revival_holder()
	return null

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/get_ooze_revival_holder()
	var/obj/shapeshift_holder/ooze_death/H = locate() in src
	if(QDELETED(H) || H.restoring || H.shape != src || QDELETED(H.stored) || !ishuman(H.stored) || H.stored.loc != H || !HAS_TRAIT(H.stored, TRAIT_OOZE_SUFFERING))
		return null
	return H

/obj/effect/proc_holder/spell/targeted/shapeshift/ooze/Shapeshift(mob/living/caster)
	if(locate(/obj/shapeshift_holder) in caster)
		to_chat(caster, span_warning("You're already shapeshifted!"))
		return

	var/mob/living/shape = new shapeshift_type(caster.loc)
	if(ishuman(caster))
		var/mob/living/carbon/human/human_caster = caster
		shape.color = "#[human_caster.dna.features["mcolor"]]"
	new /obj/shapeshift_holder/ooze_blob(shape, src, caster)
	shape.name = "[shape]"
	shape.faction = caster.faction

	clothes_req = FALSE
	human_req = FALSE

	if(do_gib)
		playsound(caster.loc, pick('sound/combat/gib (1).ogg','sound/combat/gib (2).ogg'), 200, FALSE, 3)
		caster.spawn_gibs(FALSE)

/obj/shapeshift_holder/ooze_death
	/// Collapse time for miracles that only restore a recently lost life.
	var/collapsed_at
	var/absorbing_lux = FALSE

/obj/shapeshift_holder/ooze_death/Initialize(mapload,mob/living/caster)
	if(!caster)
		return ..()
	collapsed_at = world.time
	shape = loc
	if(!istype(shape))
		CRASH("shapeshift holder created outside mob/living")
	stored = caster
	ADD_TRAIT(stored, TRAIT_OOZE_SUFFERING, REF(src))
	if(stored.mind)
		stored.mind.transfer_to(shape)
	stored.forceMove(src)
	stored.notransform = TRUE
	shape.visible_message(span_warning("[stored] has lost their form, they are vulnerable and near death."),span_warningbig("In a last ditch effort to keep me alive, my body has regressed into a primal, pure state. I can regain my form by clicking purified lux on the ground within reach, or I can have someone feed it to me. I cannot absorb lux while I have Revival Sickness."))
	playsound(shape.loc, pick('sound/combat/gib (1).ogg','sound/combat/gib (2).ogg'), 200, FALSE, 3)
	slink = soullink(/datum/soullink/shapeshift, stored , shape)
	slink.source = src

/obj/shapeshift_holder/ooze_death/Destroy()
	var/mob/living/held = stored
	. = ..()
	if(held)
		REMOVE_TRAIT(held, TRAIT_OOZE_SUFFERING, REF(src))

/obj/shapeshift_holder/ooze_death/restore(death=TRUE, knockout=0)
	if(restoring || QDELETED(src))
		return
	if(death || !stored)
		return ..()

	restoring = TRUE
	qdel(slink)
	if (stored)
		stored.forceMove(get_turf(src))
		stored.notransform = FALSE

		// leave a track to indicate something has shifted out here
		var/obj/effect/track/the_evidence = new(stored.loc)
		the_evidence.handle_creation(stored)
		the_evidence.track_type = "expanding animal tracks into humanoid footprints"
		the_evidence.ambiguous_track_type = "curious footprints"
		the_evidence.base_diff = 6

	if(shape && shape.mind)
		shape.mind?.transfer_to(stored)
	stored.revive(full_heal = TRUE, admin_revive = FALSE)
	stored.set_nutrition(200)
	to_chat(stored, span_notice("Bug notice: If you can no longer see emotes, move to a different z level and back (up/down a level). This is a known bug."))
	stored.Knockdown(200)
	stored.Stun(200)
	stored.apply_status_effect(/datum/status_effect/debuff/revived)
	stored.adjust_fire_stacks(2)
	qdel(shape)
	shape = null

//B.D. edit, Ooze beautification. AKA: Why cant slimes be slimey
/obj/effect/proc_holder/spell/self/oozing
	name = "Ooze Reshape"
	desc = "Allows you to transform yourself without a mirror."
	overlay_state = "trap2"
	releasedrain = 10
	chargetime = 1
	recharge_time = 0 SECONDS // It will take them much longer to actually decide what to pick
	warnie = "spellwarning"
	movement_interrupt = FALSE
	no_early_release = FALSE
	chargedloop = null
	sound = 'sound/misc/nutriment.ogg'
	chargedloop = /datum/looping_sound/invokegen
	cost = 0
	miracle = FALSE

/obj/effect/proc_holder/spell/self/oozing/cast(list/targets, mob/user = usr)
	if(!isooze(user))
		return

	var/mob/living/carbon/human/H = user
	to_chat(H, span_info("You start considering what to change about yourself..."))
	if(do_after(H, 2 SECONDS) && !QDELETED(src) && isooze(H))
		perform_mirror_transform(H, ooze_reshape = TRUE)
	return
//End BD edit

/datum/species/ooze/regenerate_icons(mob/living/carbon/human/H)
	var/datum/component/amorphous_landing/landing = H.GetComponent(/datum/component/amorphous_landing)
	if(!landing || !landing.is_landing)
		return FALSE
	H.cut_overlays()
	H.icon = 'modular_ochrevalley/icons/mob/ooze_blob.dmi'
	H.icon_state = "ooze_dead"
	H.color = "#[H.dna.features["mcolor"]]"
	return TRUE

/mob/living/carbon/human/onZImpact(turf/T, levels)
	if(!isooze(src) || HAS_TRAIT(src, TRAIT_DEADITE))
		return ..()
	if(!isgroundlessturf(T))
		var/datum/component/amorphous_landing/landing = LoadComponent(/datum/component/amorphous_landing)
		landing.amorphous_landing(levels)

/datum/component/amorphous_landing
	var/landing_timer
	var/is_landing = FALSE
	var/original_icon
	var/original_icon_state
	var/original_color
	var/original_rotate_on_lying

/datum/component/amorphous_landing/Initialize()
	. = ..()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/amorphous_landing/Destroy()
	if(is_landing)
		restore_landing_sprite()
	return ..()

/datum/component/amorphous_landing/proc/amorphous_landing(levels)
	var/mob/living/carbon/human/owner = parent
	if(!owner)
		return
	var/fall_levels = max(levels - 1, 1) // zImpact starts at level 1 and increments before the first drop.
	var/landing_duration = min(fall_levels * 5 SECONDS, 15 SECONDS)
	var/has_acrobatics = HAS_TRAIT(owner, TRAIT_LEAPER)
	if(has_acrobatics)
		landing_duration /= 2
	if(landing_timer)
		deltimer(landing_timer)
	else
		RegisterSignal(owner, COMSIG_LIVING_OVERLAYS_APPLIED, PROC_REF(hide_landing_overlays))
		original_icon = owner.icon
		original_icon_state = owner.icon_state
		original_color = owner.color
		original_rotate_on_lying = owner.rotate_on_lying
		if(original_rotate_on_lying)
			var/matrix/landing_transform = matrix(owner.transform)
			landing_transform.TurnTo(owner.lying_prev, 0)
			owner.transform = landing_transform
			owner.rotate_on_lying = FALSE

	is_landing = TRUE
	owner.Stun(landing_duration, ignore_canstun = TRUE)
	owner.regenerate_icons()
	owner.visible_message(
		span_warning("[owner] splats against the ground, flattening into a puddle of ooze!"),
		span_warning("I splat against the ground, my body flattening!"),
	)
	if(isturf(owner.loc))
		playsound(owner.loc, "bodyfall", 100, TRUE)
	playsound(owner.loc, 'sound/magic/splat.ogg', 50, TRUE)
	landing_timer = addtimer(CALLBACK(src, PROC_REF(finish_landing)), landing_duration, TIMER_STOPPABLE)

/datum/component/amorphous_landing/proc/hide_landing_overlays(mob/living/source)
	SIGNAL_HANDLER
	source.cut_overlays()

/datum/component/amorphous_landing/proc/finish_landing()
	landing_timer = null
	restore_landing_sprite()
	var/mob/living/carbon/human/owner = parent
	if(!owner)
		return
	owner.visible_message(
		span_notice("[owner]'s body reforms, taking shape once more."),
		span_notice("My body slowly reforms, taking shape once more."),
	)
	playsound(owner.loc, 'sound/magic/slimesquish.ogg', 50, TRUE)
	owner.Knockdown(2 SECONDS, ignore_canstun = TRUE)

/datum/component/amorphous_landing/proc/restore_landing_sprite()
	var/mob/living/carbon/human/owner = parent
	if(landing_timer)
		deltimer(landing_timer)
		landing_timer = null
	is_landing = FALSE
	if(!owner)
		return
	UnregisterSignal(owner, COMSIG_LIVING_OVERLAYS_APPLIED)
	if(original_rotate_on_lying)
		var/matrix/restored_transform = matrix(owner.transform)
		if(!owner.dna?.species?.custom_rotation_icon)
			restored_transform.TurnTo(0, owner.lying_prev)
		owner.transform = restored_transform
		owner.rotate_on_lying = original_rotate_on_lying
	original_rotate_on_lying = null
	owner.icon = original_icon
	owner.icon_state = original_icon_state
	owner.color = original_color
	original_icon = null
	original_icon_state = null
	original_color = null
	if(!QDELETED(owner))
		owner.regenerate_icons()

/mob/living/carbon/proc/limb_regrowth_zones()
	var/static/list/ordinary_zones = list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_R_LEG, BODY_ZONE_L_LEG)
	var/static/list/taur_zones = list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_TAUR)
	var/datum/species/ooze/slime = dna?.species
	return istype(slime) && slime.lost_taur ? taur_zones : ordinary_zones

/mob/living/carbon/proc/regrow_missing_limb(zone)
	if(get_bodypart(zone))
		return FALSE
	if(zone != BODY_ZONE_TAUR)
		return regenerate_limb(zone)
	var/datum/species/ooze/slime = dna?.species
	if(!istype(slime) || !slime.lost_taur || get_bodypart(BODY_ZONE_L_LEG) || get_bodypart(BODY_ZONE_R_LEG))
		return FALSE
	var/list/appearance_data = slime.lost_taur
	var/taur_path = appearance_data["type"]
	var/obj/item/bodypart/taur/lower_body = new taur_path()
	lower_body.taur_color = appearance_data["color"]
	lower_body.taur_markings = appearance_data["secondary"]
	lower_body.taur_tertiary = appearance_data["tertiary"]
	lower_body.markings = appearance_data["markings"]
	lower_body.attach_limb(src, TRUE)
	update_mobility()
	regenerate_icons()
	return get_bodypart(BODY_ZONE_TAUR) == lower_body

/datum/action/cooldown/regrow_limb
	name = "Regrow Limb"
	desc = "Spend 250 nutrition and 15 seconds to regrow a missing arm or leg."
	icon_icon = 'icons/mob/actions/roguespells.dmi'
	button_icon_state = "heal"
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_STUN

	var/is_regrowing = FALSE
	var/sound_timer

/datum/action/cooldown/regrow_limb/Activate(atom/target)
	var/mob/living/carbon/ooze = owner
	if(!istype(ooze) || !HAS_TRAIT(ooze, TRAIT_REGROW_LIMBS))
		return FALSE
	if(is_regrowing)
		to_chat(ooze, span_warning("I am already reshaping my body."))
		return FALSE
	if(ooze.nutrition <= NUTRITION_LEVEL_STARVING)
		to_chat(ooze, span_warning("I am too starved to regrow a limb."))
		return FALSE
	if(ooze.nutrition <= 250)
		to_chat(ooze, span_warning("I need more nutrition to regrow a limb."))
		return FALSE

	var/list/missing_limb_options = list()
	for(var/limb_zone in ooze.limb_regrowth_zones())
		if(ooze.get_bodypart(limb_zone))
			continue
		var/limb_name = limb_zone == BODY_ZONE_TAUR ? "lower body" : LOWER_TEXT(bodyzone2readablezone(limb_zone))
		missing_limb_options[limb_name] = limb_zone
	if(!length(missing_limb_options))
		to_chat(ooze, span_warning("I have no missing limbs to regrow."))
		return FALSE

	is_regrowing = TRUE
	var/selected_limb_name = tgui_input_list(ooze, "Which limb should I regrow?", name, missing_limb_options)
	if(QDELETED(src))
		return FALSE
	is_regrowing = FALSE
	if(!selected_limb_name || QDELETED(ooze) || owner != ooze || !IsAvailable() || !HAS_TRAIT(ooze, TRAIT_REGROW_LIMBS))
		return FALSE
	var/selected_limb_zone = missing_limb_options[selected_limb_name]
	if(!selected_limb_zone || ooze.get_bodypart(selected_limb_zone))
		to_chat(ooze, span_warning("That limb has already been restored."))
		return FALSE
	is_regrowing = TRUE
	ooze.visible_message(
		span_notice("[ooze] begins reshaping [ooze.p_their()] body to regrow [ooze.p_their()] [selected_limb_name]..."),
		span_notice("I begin reshaping my body to regrow my [selected_limb_name]..."),
	)
	play_regrowth_sound()
	var/completed = do_after(ooze, 15 SECONDS, target = ooze)
	if(QDELETED(src))
		return FALSE
	if(sound_timer)
		deltimer(sound_timer)
		sound_timer = null
	is_regrowing = FALSE
	if(!completed)
		if(!QDELETED(ooze) && HAS_TRAIT(ooze, TRAIT_REGROW_LIMBS))
			ooze.visible_message(
				span_notice("[ooze] stops reshaping [ooze.p_their()] body."),
				span_notice("I stop reshaping my body."),
			)
		return FALSE

	if(QDELETED(ooze) || owner != ooze || !HAS_TRAIT(ooze, TRAIT_REGROW_LIMBS))
		return FALSE
	if(!IsAvailable())
		return FALSE
	if(ooze.nutrition <= NUTRITION_LEVEL_STARVING)
		to_chat(ooze, span_warning("I became too starved to finish regrowing my limb."))
		return FALSE
	if(ooze.nutrition <= 250)
		to_chat(ooze, span_warning("I no longer have enough nutrition to finish regrowing my limb."))
		return FALSE
	if(ooze.get_bodypart(selected_limb_zone))
		to_chat(ooze, span_warning("That limb has already been restored."))
		return FALSE
	if(!(selected_limb_zone in ooze.limb_regrowth_zones()) || !ooze.regrow_missing_limb(selected_limb_zone))
		to_chat(ooze, span_warning("I cannot regrow that limb right now."))
		return FALSE

	ooze.adjust_nutrition(-250)
	playsound(ooze.loc, 'sound/magic/slimesquish.ogg', 50, TRUE)
	ooze.visible_message(
		span_notice("[ooze]'s [selected_limb_name] finishes regrowing."),
		span_notice("My [selected_limb_name] finishes regrowing."),
	)
	return TRUE

/datum/action/cooldown/regrow_limb/proc/play_regrowth_sound()
	if(!is_regrowing || QDELETED(owner) || !HAS_TRAIT(owner, TRAIT_REGROW_LIMBS))
		return
	playsound(owner.loc, 'sound/foley/gross.ogg', 50, TRUE)
	sound_timer = addtimer(CALLBACK(src, PROC_REF(play_regrowth_sound)), 2 SECONDS, TIMER_STOPPABLE)

/atom/movable/screen/alert/status_effect/debuff/deadite_grace/ooze
	name = "Amorphous Grace"
	desc = "My collapsing body is protected for a short time. Being attacked by another player ends this protection."

// Share the Deadite status ID so the same PvP checks can remove either form of grace.
/datum/status_effect/debuff/deadite_grace/ooze
	alert_type = /atom/movable/screen/alert/status_effect/debuff/deadite_grace/ooze
	examine_text = null

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/attacked_by(obj/item/I, mob/living/user)
	if(I.force_dynamic > 0 && I.damtype != STAMINA)
		var/datum/status_effect/debuff/deadite_grace/grace = has_status_effect(/datum/status_effect/debuff/deadite_grace)
		grace?.end_on_player_attack(user)
	return ..()

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/attack_hand(mob/living/carbon/human/M)
	if(M.used_intent?.type == INTENT_HARM && !HAS_TRAIT(M, TRAIT_PACIFISM))
		var/datum/status_effect/debuff/deadite_grace/grace = has_status_effect(/datum/status_effect/debuff/deadite_grace)
		grace?.end_on_player_attack(M)
	return ..()

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/attack_animal(mob/living/simple_animal/M)
	if(!M.swinging && M.melee_damage_upper > 0 && !HAS_TRAIT(M, TRAIT_PACIFISM))
		var/datum/status_effect/debuff/deadite_grace/grace = has_status_effect(/datum/status_effect/debuff/deadite_grace)
		grace?.end_on_player_attack(M)
	return ..()

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/death(gibbed)
	. = ..()
	if(!QDELETED(src))
		qdel(GetComponent(/datum/component/deadite_animal_reanimation))

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/proc/visible_profile(mob/viewer)
	var/obj/shapeshift_holder/ooze_death/H = get_ooze_revival_holder()
	var/mob/living/carbon/human/body = H?.stored
	if(!body || !ismob(viewer))
		return
	if(!isobserver(viewer) && !client?.prefs?.masked_examine && (body.get_face_name() != body.real_name || HAS_TRAIT(viewer, TRAIT_PROSOPAGNOSIA)))
		return
	return body

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/examine(mob/user)
	. = ..()
	if(has_status_effect(/datum/status_effect/debuff/deadite_grace))
		. += span_warning("Their shifting form is briefly protected.")
	var/mob/living/carbon/human/body = visible_profile(user)
	if(!body)
		return
	if(body.aghost_bypasses_masked_examine(user))
		. += span_adminnotice("Aghost bypassed Masked Examine. This is [body.real_name].")
	if(body.flavortext || body.headshot_link || body.ooc_notes)
		. += "<a href='?src=[REF(src)];task=ooze_profile;'>Examine closer</a>"
	if(user.client?.prefs.chatheadshot && valid_headshot_link(body, body.headshot_link, TRUE))
		. += body.chat_headshot_markup()

/mob/living/simple_animal/hostile/retaliate/rogue/ooze_blob/suffering/Topic(href, list/href_list)
	if(href_list["task"] != "ooze_profile")
		return ..()
	var/mob/living/carbon/human/body = visible_profile(usr)
	if(!body || !usr.client || (!isobserver(usr) && !(src in view(usr))))
		return
	var/datum/examine_panel/panel = new(body)
	panel.viewing = usr
	panel.ui_interact(usr)
