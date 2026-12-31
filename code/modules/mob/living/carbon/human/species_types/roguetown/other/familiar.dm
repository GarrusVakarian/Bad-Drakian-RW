/*
	Player-controlled familiars. Non-sentient familiars stay simple animals
	(see simple_animal/friendly/familiars.dm); GLOB.familiar_player_types maps each
	of them to the human-based mob used when a player takes over.
*/
/mob/living/carbon/human/species/familiar
	name = "familiar"
	race = /datum/species/familiar
	gender = MALE
	mob_size = MOB_SIZE_SMALL
	density = FALSE
	pass_flags = PASSMOB
	see_in_dark = FAMILIAR_SEE_IN_DARK
	faction = list("rogueanimal", "neutral")
	base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB)
	ambushable = FALSE
	footstep_type = FOOTSTEP_MOB_BAREFOOT
	butcher_results = list(/obj/item/natural/stone = 1)

	var/mob/living/familiar_summoner
	var/buff_given
	var/list/inherent_spell = list()
	var/summoning_emote
	/// Sound for the shared *sniff emote.
	var/sniff_emote_sound = 'sound/vo/sniff.ogg'
	var/flight_capable = FALSE
	var/flight_time = 2 SECONDS
	/// Icon state used on familiars.dmi; the human icon_state is cleared on init, so it is kept here.
	var/familiar_icon_state
	/// DMI holding familiar_icon_state; override for familiars whose sprite lives outside familiars.dmi.
	var/familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	var/list/stored_books = list()
	var/storage_limit = 5
	var/list/saved_trails = list()
	var/stoneform = FALSE
	var/free_spawn_ckey

/mob/living/carbon/human/species/familiar/Initialize(mapload)
	. = ..()
	if(flight_capable)
		enable_familiar_flight()

/mob/living/carbon/human/species/familiar/proc/enable_familiar_flight()
	flight_capable = TRUE
	flying = TRUE
	setMovetype(movement_type | FLYING)
	update_turf_movespeed(loc)
	apply_status_effect(/datum/status_effect/debuff/winged_flight/innate, flight_time)
	add_verb(src, list(
		/mob/living/carbon/human/species/familiar/proc/fly_up,
		/mob/living/carbon/human/species/familiar/proc/fly_down
	))

/// Grant this body's starting abilities after the player's mind arrives.
/mob/living/carbon/human/species/familiar/proc/grant_awakening_abilities()
	for(var/spell_path in inherent_spell)
		mind.AddSpell(new spell_path)

/mob/living/carbon/human/species/familiar/death(gibbed, nocutscene = FALSE)
	var/was_alive = (stat != DEAD)
	. = ..()
	if(!was_alive)
		return
	if(familiar_summoner)
		to_chat(familiar_summoner, span_warning("[real_name] has fallen, and your bond dims. Yet in the quiet beyond, a flicker of their essence remains."))
	if(stoneform)
		revert_from_stoneform()
	drop_stored_books()

/mob/living/carbon/human/species/familiar/Destroy()
	if(familiar_summoner)
		if(buff_given)
			familiar_summoner.remove_status_effect(buff_given)
		if(familiar_summoner.mind)
			familiar_summoner.mind.RemoveSpell(/obj/effect/proc_holder/spell/self/message_familiar)
	drop_stored_books()
	return ..()

/mob/living/carbon/human/species/familiar/Move(atom/newloc, direct)
	if(stoneform)
		return FALSE
	return ..()

/mob/living/carbon/human/species/familiar/get_emote_pitch()
	return clamp(voice_pitch, 0.5, 2)

/// Emote sounds for familiars... Mostly!
/mob/living/carbon/human/species/familiar/get_sound(input)
	switch(input)
		if("aggro", "rage", "warcry")
			return pick('sound/vo/mobs/vw/aggro (1).ogg', 'sound/vo/mobs/vw/aggro (2).ogg')
		if("pain", "paincrit", "painscream", "agony", "firescream", "scream")
			return pick('sound/vo/mobs/vw/pain (1).ogg', 'sound/vo/mobs/vw/pain (2).ogg', 'sound/vo/mobs/vw/pain (3).ogg')
		if("idle", "cidle", "chuckle", "laugh", "giggle", "whimper", "sigh")
			return pick('sound/vo/mobs/vw/idle (1).ogg', 'sound/vo/mobs/vw/idle (2).ogg', 'sound/vo/mobs/vw/idle (3).ogg', 'sound/vo/mobs/vw/idle (4).ogg')

/// Explicit emotes whose sounds depend on the familiar's current form.
/mob/living/carbon/human/species/familiar/proc/get_form_emote_sound(key)
	switch(key)
		if("blink")
			return 'sound/vo/blink.ogg'
		if("sniff")
			return sniff_emote_sound
	switch(type)
		if(/mob/living/carbon/human/species/familiar/ripplefox, /mob/living/carbon/human/species/familiar/cerberus, /mob/living/carbon/human/species/familiar/bigdog, /mob/living/carbon/human/species/familiar/planar/infernal)
			return get_canine_emote_sound(key)
		if(/mob/living/carbon/human/species/familiar/emberdrake, /mob/living/carbon/human/species/familiar/planar/drakeling)
			return get_draconic_emote_sound(key)
		if(/mob/living/carbon/human/species/familiar/mist_lynx, /mob/living/carbon/human/species/familiar/magicat)
			switch(key)
				if("meow")
					return pick('sound/vo/mobs/cat/cat_meow1.ogg', 'sound/vo/mobs/cat/cat_meow2.ogg', 'sound/vo/mobs/cat/cat_meow3.ogg', 'sound/vo/mobs/cat/cat_meow4.ogg')
				if("purr")
					return pick('sound/vo/mobs/cat/cat_purr1.ogg', 'sound/vo/mobs/cat/cat_purr2.ogg', 'sound/vo/mobs/cat/cat_purr3.ogg', 'sound/vo/mobs/cat/cat_purr4.ogg')
		if(/mob/living/carbon/human/species/familiar/ashcoiler, /mob/living/carbon/human/species/familiar/gravemoss_serpent)
			if(key == "hiss")
				return 'sound/vo/mobs/snake/hiss.ogg'
		if(/mob/living/carbon/human/species/familiar/rune_rat)
			if(key == "squeak")
				return 'sound/vo/mobs/mouse/squeak.ogg'
		if(/mob/living/carbon/human/species/familiar/starfield_crow)
			if(key == "caw")
				return pick('sound/vo/mobs/bird/CROW_01.ogg', 'sound/vo/mobs/bird/CROW_03.ogg')

/mob/living/carbon/human/species/familiar/proc/has_clapping_form()
	var/static/list/forms_with_hands = list(
		/mob/living/carbon/human/species/familiar/imp,
		/mob/living/carbon/human/species/familiar/planar/sprite,
		/mob/living/carbon/human/species/familiar/planar/elemental,
		/mob/living/carbon/human/species/familiar/planar/infernal/armour,
	)
	return type in forms_with_hands

/mob/living/carbon/human/species/familiar/proc/get_snake_sound(input)
	switch(input)
		if("aggro", "rage", "warcry", "pain", "paincrit", "painscream", "agony", "firescream", "scream")
			return 'sound/vo/mobs/snake/hiss.ogg'

/mob/living/carbon/human/species/familiar/proc/apply_familiar_anatomy(datum/familiar_prefs/preferences, live_refresh = FALSE)
	if(!preferences)
		return FALSE
	apply_form_anatomy(preferences.prefs, preferences.genitals, live_refresh = live_refresh)
	return TRUE

/// Replacement system for old familiar preferences proc. It's worth noting this is based of of existing 
/// gnoll systems.
/mob/living/carbon/human/species/familiar/proc/apply_familiar_preferences(datum/familiar_prefs/preferences)
	if(!preferences)
		return FALSE
	headshot_link = valid_headshot_link(null, preferences.familiar_headshot_link, TRUE) ? preferences.familiar_headshot_link : null
	headshot_zoom = HEADSHOT_ZOOM_MIN
	headshot_x = HEADSHOT_X_DEFAULT
	headshot_y = HEADSHOT_Y_DEFAULT
	headshot_framed = FALSE
	flavortext = preferences.familiar_flavortext
	nsfwflavortext = preferences.nsfwflavortext
	ooc_notes = preferences.familiar_ooc_notes
	erpprefs = preferences.erpprefs
	rumour = preferences.rumour
	noble_gossip = preferences.noble_gossip
	ooc_extra = null
	ooc_extra_img = preferences.familiar_ooc_extra
	ooc_extra_img_link = preferences.familiar_ooc_extra_link
	nsfw_ooc_extra_img = null
	nsfw_ooc_extra_img_link = null
	song_title = null
	song_artist = null
	img_gallery = list()
	nsfw_img_gallery = list()
	pronouns = preferences.familiar_pronouns
	voice_color = preferences.familiar_voice_color
	if(preferences.prefs)
		var/datum/preferences/form_customization/familiar/form = preferences.prefs.get_form_customization(/datum/preferences/form_customization/familiar)
		form.apply_champion_profile(src)
	return TRUE

/mob/living/carbon/human/species/familiar/proc/drop_stored_books()
	for(var/obj/item/stored_item in stored_books)
		stored_item.forceMove(drop_location())
	stored_books.Cut()

/mob/living/carbon/human/species/familiar/proc/enter_stoneform()
	stoneform = TRUE
	name_override = "Stone"
	name = get_visible_name()
	regenerate_icons()

/mob/living/carbon/human/species/familiar/proc/revert_from_stoneform()
	if(!stoneform)
		return
	stoneform = FALSE
	name_override = null
	name = get_visible_name()
	visible_message(
		span_notice("[src] shifts back into a more animated, toad-like form."),
		span_notice("You shift back into your natural form.")
	)
	regenerate_icons()

/mob/living/carbon/human/species/familiar/proc/fly_up()
	set category = "Flight"
	set name = "Fly Up"
	try_flight_move(UP)

/mob/living/carbon/human/species/familiar/proc/fly_down()
	set category = "Flight"
	set name = "Fly Down"
	try_flight_move(DOWN)

/datum/species/familiar
	name = "familiar"
	id = "familiar"
	species_traits = list(NO_UNDERWEAR, NO_ORGAN_FEATURES, NO_BODYPART_FEATURES)
	enflamed_icon = "Generic_mob_burning"
	inherent_traits = list(
		TRAIT_NOFALLDAMAGE1,
		TRAIT_INFINITE_STAMINA,
		TRAIT_NOHUNGER,
		TRAIT_HARDDISMEMBER, //Decapping animal-shaped humans bugs them out, same as wildshapes.
		TRAIT_ZOMBIE_IMMUNE,
	)
	inherent_biotypes = MOB_ORGANIC|MOB_BEAST|MOB_HUMANOID
	no_equip = list(SLOT_SHIRT, SLOT_WEAR_MASK, SLOT_ARMOR, SLOT_GLOVES, SLOT_SHOES, SLOT_PANTS, SLOT_CLOAK, SLOT_BELT, SLOT_BACK_R, SLOT_BACK_L, SLOT_S_STORE)
	nojumpsuit = 1
	sexes = 1
	changesource_flags = MIRROR_BADMIN
	offset_features = list(OFFSET_HANDS = list(0,2), OFFSET_HANDS_F = list(0,2))
	organs = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/night_vision,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/wild_tongue,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach,
		ORGAN_SLOT_APPENDIX = /obj/item/organ/appendix,
		ORGAN_SLOT_GUTS = /obj/item/organ/guts,
	)

	var/bloodless = FALSE

/datum/species/familiar/New()
	. = ..()
	if(bloodless)
		species_traits |= NOBLOOD
		inherent_traits |= TRAIT_BLOODLOSS_IMMUNE

/datum/species/familiar/proc/cancel_default_bark(mob/living/carbon/human/source, list/hearers, distance, volume, pitch)
	SIGNAL_HANDLER
	return source.saved_bark_species != src

/datum/species/familiar/on_species_gain(mob/living/carbon/C, datum/species/old_species, datum/preferences/pref_load)
	. = ..()
	RegisterSignal(C, COMSIG_MOVABLE_BARK, PROC_REF(cancel_default_bark))

/datum/species/familiar/on_species_loss(mob/living/carbon/C)
	. = ..()
	UnregisterSignal(C, COMSIG_MOVABLE_BARK)

/datum/species/familiar/regenerate_icons(mob/living/carbon/human/H)
	var/mob/living/carbon/human/species/familiar/familiar_mob = H
	if(!istype(familiar_mob))
		return FALSE
	if(familiar_mob.stoneform)
		H.icon = 'icons/roguetown/items/natural.dmi'
		H.icon_state = "stone1"
	else
		H.icon = familiar_mob.familiar_icon_file
		H.icon_state = familiar_mob.familiar_icon_state
	H.update_damage_overlays()
	return TRUE

/datum/species/familiar/update_damage_overlays(mob/living/carbon/human/H)
	H.remove_overlay(DAMAGE_LAYER)
	return TRUE

/datum/species/familiar/pondstone_toad
	id = "familiar_pondstone_toad"

/datum/species/familiar/mist_lynx
	id = "familiar_mist_lynx"

/datum/species/familiar/rune_rat
	id = "familiar_rune_rat"

/datum/species/familiar/vaporroot_wisp
	id = "familiar_vaporroot_wisp"
	bloodless = TRUE

/datum/species/familiar/ashcoiler
	id = "familiar_ashcoiler"

/datum/species/familiar/glimmer_hare
	id = "familiar_glimmer_hare"

/datum/species/familiar/hollow_antlerling
	id = "familiar_hollow_antlerling"

/datum/species/familiar/gravemoss_serpent
	id = "familiar_gravemoss_serpent"

/datum/species/familiar/starfield_crow
	id = "familiar_starfield_crow"

/datum/species/familiar/emberdrake
	id = "familiar_emberdrake"

/datum/species/familiar/ripplefox
	id = "familiar_ripplefox"

/datum/species/familiar/whisper_stoat
	id = "familiar_whisper_stoat"

/datum/species/familiar/thornback_turtle
	id = "familiar_thornback_turtle"

/datum/species/familiar/cerberus
	id = "familiar_cerberus"

/datum/species/familiar/imp
	id = "familiar_imp"

/datum/species/familiar/bigdog
	id = "familiar_bigdog"

/datum/species/familiar/magicat
	id = "familiar_magicat"
	bloodless = TRUE
	offset_features = list(
		OFFSET_HANDS = list(0, 0),
		OFFSET_HANDS_F = list(0, 0),
		OFFSET_HEAD_BY_DIR = list(
			"east" = list(8, -10),
			"north" = list(0, -8),
			"south" = list(0, -13),
			"west" = list(-7, -10),
		),
		OFFSET_FACEMASK = list(0, 0),
		OFFSET_FACEMASK_F = list(0, 0),
		OFFSET_CLOAK = list(0, 0),
		OFFSET_CLOAK_F = list(0, 0),
	)

/datum/species/familiar/sprite
	id = "familiar_sprite"

/datum/species/familiar/hellhound
	id = "familiar_hellhound"

/datum/species/familiar/warden
	id = "familiar_warden"
	bloodless = TRUE

/datum/species/familiar/void_drakeling
	id = "familiar_void_drakeling"

/datum/species/familiar/brass_thrum
	id = "familiar_brass_thrum"
	bloodless = TRUE

/datum/species/familiar/gemspire_beetle
	id = "familiar_gemspire_beetle"
	bloodless = TRUE

/datum/species/familiar/infernal_armour
	id = "familiar_infernal_armour"
	bloodless = TRUE

/datum/species/familiar/infernal_blade
	id = "familiar_infernal_blade"
	bloodless = TRUE

/mob/living/carbon/human/species/familiar/pondstone_toad
	race = /datum/species/familiar/pondstone_toad
	parent_type = /mob/living/carbon/human/species/familiar/planar/elemental
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Pondstone Toad"
	desc = "This damp, heavy toad pulses with unseen strength. Its skin is cool and lined with mineral veins."
	familiar_icon_state = "pondstone"
	summoning_emote = "A deep thrum echoes beneath your feet, and a mossy toad pushes itself free from the earth, humming low."
	buff_given = /datum/status_effect/buff/familiar/settled_weight
	inherent_spell = list(/obj/effect/proc_holder/spell/self/stillness_of_stone)
	STASTR = 11
	STAPER = 7
	STAINT = 9
	STACON = 11
	STASPD = 5
	STALUC = 9

/mob/living/carbon/human/species/familiar/pondstone_toad/get_sound(input)
	switch(input)
		if("idle", "cidle", "chuckle", "laugh", "giggle", "whimper", "sigh")
			return pick(SPOOKY_FROG)

/mob/living/carbon/human/species/familiar/mist_lynx
	race = /datum/species/familiar/mist_lynx
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	flight_capable = FALSE
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Mist Lynx"
	desc = "A ghostlike lynx, its eyes gleaming like twin moons. It never seems to blink, even when you're not looking."
	familiar_icon_state = "mist"
	alpha = 150
	pass_flags = PASSTABLE|PASSGRILLE|PASSMOB
	summoning_emote = "Mist coils into feline shape, resolving into a lynx with pale fur and unblinking silver eyes."
	buff_given = /datum/status_effect/buff/familiar/silver_glance
	inherent_spell = list(/obj/effect/proc_holder/spell/self/lurking_step, /obj/effect/proc_holder/spell/self/veilbound_shift)
	STASTR = 6
	STAPER = 11
	STAINT = 9
	STACON = 7
	STAWIL = 9
	STASPD = 13
	STALUC = 9

/mob/living/carbon/human/species/familiar/mist_lynx/get_sound(input)
	return get_feline_sound(input)

/mob/living/carbon/human/species/familiar/rune_rat
	race = /datum/species/familiar/rune_rat
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	flight_capable = FALSE
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Rune Rat"
	desc = "This rat leaves fading runes in the air as it twitches. The smell of old paper clings to its fur."
	familiar_icon_state = "runerat"
	summoning_emote = "A faint spark dances through the air. A rat with a softly glowing tail scampers into existence."
	buff_given = /datum/status_effect/buff/familiar/threaded_thoughts
	inherent_spell = list(/obj/effect/proc_holder/spell/self/inscription_cache, /obj/effect/proc_holder/spell/self/recall_cache)
	STASTR = 5
	STAPER = 9
	STAINT = 11
	STACON = 7
	STAWIL = 8
	STASPD = 11

/mob/living/carbon/human/species/familiar/rune_rat/get_sound(input)
	switch(input)
		if("aggro", "rage", "warcry")
			return pick('sound/vo/mobs/rat/aggro (1).ogg', 'sound/vo/mobs/rat/aggro (2).ogg', 'sound/vo/mobs/rat/aggro (3).ogg')
		if("pain", "paincrit", "painscream", "agony", "firescream", "scream")
			return pick('sound/vo/mobs/rat/pain (1).ogg', 'sound/vo/mobs/rat/pain (2).ogg', 'sound/vo/mobs/rat/pain (3).ogg')
		if("idle", "cidle", "chuckle", "laugh", "giggle", "whimper", "sigh")
			return pick('sound/vo/mobs/rat/rat_life.ogg', 'sound/vo/mobs/rat/rat_life2.ogg', 'sound/vo/mobs/rat/rat_life3.ogg')

/mob/living/carbon/human/species/familiar/vaporroot_wisp
	race = /datum/species/familiar/vaporroot_wisp
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Vaporroot Wisp"
	desc = "This vaporroot wisp shimmers and shifts like smoke but feels solid enough to lean on."
	familiar_icon_state = "vaporroot"
	alpha = 150
	pass_flags = PASSTABLE|PASSGRILLE|PASSMOB
	movement_type = FLYING
	flight_capable = TRUE
	summoning_emote = "A swirl of silvery mist gathers, coalescing into a small wisp of vaporroot."
	buff_given = /datum/status_effect/buff/familiar/quiet_resilience
	inherent_spell = list(/obj/effect/proc_holder/spell/self/soothing_bloom)
	STASTR = 4
	STACON = 11
	STAWIL = 9
	STASPD = 8

/mob/living/carbon/human/species/familiar/ashcoiler
	race = /datum/species/familiar/ashcoiler
	parent_type = /mob/living/carbon/human/species/familiar/planar/infernal
	sniff_emote_sound = 'sound/vo/sniff.ogg'
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Ashcoiler"
	desc = "This long-bodied snake coils slowly, like a heated rope. Its breath carries a faint scent of burnt herbs."
	familiar_icon_state = "ashcoiler"
	summoning_emote = "Dust rises and circles before coiling into a gray-scaled creature that radiates dry, residual warmth."
	buff_given = /datum/status_effect/buff/familiar/desert_bred_tenacity
	inherent_spell = list(/obj/effect/proc_holder/spell/self/smolder_shroud)
	STASTR = 7
	STAPER = 8
	STAINT = 9
	STACON = 9
	STAWIL = 11
	STASPD = 8
	STALUC = 8

/mob/living/carbon/human/species/familiar/ashcoiler/get_sound(input)
	return get_snake_sound(input)

/mob/living/carbon/human/species/familiar/glimmer_hare
	race = /datum/species/familiar/glimmer_hare
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	flight_capable = FALSE
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Glimmer Hare"
	desc = "A quick, nervy creature. Light bends strangely around its translucent body."
	familiar_icon_state = "glimmer"
	alpha = 150
	summoning_emote = "The air glints, and a translucent hare twitches into existence."
	buff_given = /datum/status_effect/buff/familiar/lightstep
	inherent_spell = list(/obj/effect/proc_holder/spell/invoked/blink/glimmer_hare)
	STASTR = 4
	STAPER = 9
	STACON = 6
	STAWIL = 9
	STASPD = 9
	STALUC = 11

/mob/living/carbon/human/species/familiar/glimmer_hare/get_sound(input)
	switch(input)
		if("aggro", "rage", "warcry")
			return 'sound/vo/mobs/rabbit/rabbit_alert.ogg'
		if("pain", "paincrit", "painscream", "agony", "firescream", "scream")
			return pick('sound/vo/mobs/rabbit/rabbit_pain1.ogg', 'sound/vo/mobs/rabbit/rabbit_pain2.ogg')

/mob/living/carbon/human/species/familiar/hollow_antlerling
	race = /datum/species/familiar/hollow_antlerling
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	flight_capable = FALSE
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Hollow Antlerling"
	desc = "A dog-sized deer with gleaming hollow antlers that emit flute-like sounds."
	familiar_icon_state = "antlerling"
	summoning_emote = "A musical chime sounds. A tiny deer with antlers like bone flutes steps gently into view."
	buff_given = /datum/status_effect/buff/familiar/soft_favor
	inherent_spell = list(/obj/effect/proc_holder/spell/self/verdant_veil)
	STASTR = 6
	STACON = 8
	STAWIL = 9
	STASPD = 9
	STALUC = 11

/mob/living/carbon/human/species/familiar/hollow_antlerling/Move(atom/newloc, direct)
	. = ..()
	if(. && prob(60) && isturf(loc))
		var/obj/item/glow_petal/petal = new(loc)
		QDEL_IN(petal, rand(50, 60))

/mob/living/carbon/human/species/familiar/gravemoss_serpent
	race = /datum/species/familiar/gravemoss_serpent
	parent_type = /mob/living/carbon/human/species/familiar/planar/elemental
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	STACON = 10
	name = "Gravemoss Serpent"
	desc = "Its scales are flecked with lichen and grave-dust. Wherever it passes, roots twitch faintly in the soil."
	familiar_icon_state = "gravemoss"
	butcher_results = list(/obj/item/natural/dirtclod = 1)
	summoning_emote = "The ground heaves faintly as a long, moss-veiled serpent uncoils from it."
	buff_given = /datum/status_effect/buff/familiar/burdened_coil
	inherent_spell = list(/obj/effect/proc_holder/spell/self/scent_of_the_grave)
	STASTR = 11
	STAPER = 8
	STAINT = 9
	STAWIL = 11
	STASPD = 6
	STALUC = 8

/mob/living/carbon/human/species/familiar/gravemoss_serpent/get_sound(input)
	return get_snake_sound(input)

/mob/living/carbon/human/species/familiar/starfield_crow
	race = /datum/species/familiar/starfield_crow
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	STASPD = 10
	name = "Starfield Zad"
	desc = "Its glossy feathers shimmer with shifting constellations, eyes gleaming with uncanny awareness even in the darkest shadows."
	familiar_icon_state = "crow_flying"
	butcher_results = list(/obj/item/roguegem/amethyst = 1)
	pass_flags = PASSTABLE|PASSMOB
	movement_type = FLYING
	flight_capable = TRUE
	summoning_emote = "A rift in the air reveals a fragment of the starry void, from which a sleek zad with feathers like the night sky takes flight."
	buff_given = /datum/status_effect/buff/familiar/starseam
	inherent_spell = list(/obj/effect/proc_holder/spell/self/starseers_cry)
	STASTR = 4
	STAPER = 11
	STACON = 6
	STAWIL = 8
	STALUC = 11

/mob/living/carbon/human/species/familiar/emberdrake
	race = /datum/species/familiar/emberdrake
	parent_type = /mob/living/carbon/human/species/familiar/planar/infernal
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	sniff_emote_sound = 'sound/vo/mobs/wwolf/sniff.ogg'
	name = "Emberdrake"
	desc = "Tiny and warm to the touch, this drake's wingbeats stir old memories. Runes flicker behind it like afterimages."
	familiar_icon_state = "emberdrake"
	butcher_results = list(/obj/item/ash = 1)
	summoning_emote = "A hush falls as glowing ash collects into a fluttering emberdrake."
	buff_given = /datum/status_effect/buff/familiar/steady_spark
	inherent_spell = list(/obj/effect/proc_holder/spell/invoked/pyroclastic_puff)
	STASTR = 9
	STAPER = 8
	STAINT = 11
	STACON = 11
	STAWIL = 9
	STASPD = 8
	STALUC = 8

/mob/living/carbon/human/species/familiar/ripplefox
	race = /datum/species/familiar/ripplefox
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	flight_capable = FALSE
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	sniff_emote_sound = 'sound/vo/mobs/wwolf/sniff.ogg'
	name = "Ripplefox"
	desc = "They flicker when not directly observed. They leave no tracks. You're not always sure they're still nearby."
	familiar_icon_state = "ripple"
	summoning_emote = "A ripple in the air becomes a sleek fox, their fur twitching between shades of color as they pad forth."
	buff_given = /datum/status_effect/buff/familiar/subtle_slip
	inherent_spell = list(/obj/effect/proc_holder/spell/self/phantom_flicker)
	STASTR = 5
	STACON = 8
	STAWIL = 9
	STASPD = 11
	STALUC = 11

/mob/living/carbon/human/species/familiar/whisper_stoat
	race = /datum/species/familiar/whisper_stoat
	parent_type = /mob/living/carbon/human/species/familiar/planar/sprite
	flight_capable = FALSE
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	first_night_spells = list(/obj/effect/proc_holder/spell/self/natures_bounty)
	name = "Whisper Stoat"
	desc = "Its gaze is too knowing. It tilts its head as if listening to something inside your skull."
	familiar_icon_state = "whisper"
	summoning_emote = "A thought twists into form, a tiny stoat slinks into view."
	buff_given = /datum/status_effect/buff/familiar/noticed_thought
	inherent_spell = list(/obj/effect/proc_holder/spell/self/phantasm_fade)
	STASTR = 5
	STAPER = 11
	STAINT = 11
	STACON = 7
	STAWIL = 8
	STASPD = 11
	STALUC = 9

/mob/living/carbon/human/species/familiar/thornback_turtle
	race = /datum/species/familiar/thornback_turtle
	parent_type = /mob/living/carbon/human/species/familiar/planar/elemental
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Thornback Turtle"
	desc = "It barely moves, but seems unshakable. Vines twist gently around its limbs."
	familiar_icon_state = "thornback"
	summoning_emote = "The ground gives a slow rumble. A turtle with a bark-like shell emerges."
	buff_given = /datum/status_effect/buff/familiar/worn_stone
	inherent_spell = list(/obj/effect/proc_holder/spell/self/verdant_sprout)
	STAPER = 7
	STAINT = 9
	STACON = 11
	STAWIL = 12
	STASPD = 5
	STALUC = 8

/mob/living/carbon/human/species/familiar/cerberus
	race = /datum/species/familiar/cerberus
	parent_type = /mob/living/carbon/human/species/familiar/planar/infernal
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	sniff_emote_sound = 'sound/vo/mobs/wwolf/sniff.ogg'
	name = "Cerberus"
	desc = "A three-headed dog with a fearsome presence and an aura of infernal power."
	familiar_icon_state = "cerberus"
	summoning_emote = "A pit of flame opens in the ground, a three-headed dog leaping forth from the inferno."
	buff_given = /datum/status_effect/buff/familiar/infernal_rage
	STASTR = 11
	STAPER = 8
	STAINT = 8
	STACON = 11
	STAWIL = 9
	STASPD = 8
	STALUC = 8

/mob/living/carbon/human/species/familiar/imp
	race = /datum/species/familiar/imp
	parent_type = /mob/living/carbon/human/species/familiar/planar/infernal
	sniff_emote_sound = 'sound/vo/sniff.ogg'
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	name = "Imp"
	desc = "A small, mischievous demon with a mystical air."
	familiar_icon_state = "imp"
	pass_flags = PASSTABLE|PASSMOB
	movement_type = FLYING
	flight_capable = TRUE
	summoning_emote = "A mass of purple energy shimmers before you, a small imp launching itself from it."
	buff_given = /datum/status_effect/buff/familiar/devils_luck
	STASTR = 8
	STAPER = 8
	STAINT = 11
	STACON = 8
	STAWIL = 8
	STASPD = 9
	STALUC = 11

/mob/living/carbon/human/species/familiar/bigdog
	race = /datum/species/familiar/bigdog
	parent_type = /mob/living/carbon/human/species/familiar/planar/elemental
	familiar_icon_file = 'icons/roguetown/mob/familiars.dmi'
	sniff_emote_sound = 'sound/vo/mobs/wwolf/sniff.ogg'
	name = "Greater Hound"
	desc = "A large, loyal canine companion. It's said these large dogs are the spirits of the hunt."
	familiar_icon_state = "bigdog"
	summoning_emote = "The wind howls and your heart drums in your ears like a stampede. You turn around, and a large hound seems to have appeared before you."
	buff_given = /datum/status_effect/buff/familiar/infernal_rage
	STASTR = 9
	STAPER = 8
	STAINT = 8
	STACON = 11
	STAWIL = 8
	STASPD = 11
	STALUC = 8

/mob/living/carbon/human/species/familiar/magicat
	race = /datum/species/familiar/magicat
	parent_type = /mob/living/carbon/human/species/familiar/planar
	planar_start_spells = list(/obj/effect/proc_holder/spell/invoked/projectile/fetch/familiar/void)
	first_night_spells = list(/obj/effect/proc_holder/spell/self/fey_shroud/penumbral)
	second_night_spells = list(/obj/effect/proc_holder/spell/invoked/projectile/aberrant_beam)
	name = "Penumbral Stalker"
	desc = "A shadowy feline that moves with an eerie grace. Its eyes gleam with an unsettling wisdom."
	familiar_icon_state = "cat"
	summoning_emote = "The darkest edges of your vision slip before you, merging into a void that takes the form of a housecat."
	familiar_icon_file = 'icons/mob/pets.dmi'
	buff_given = /datum/status_effect/buff/familiar/dark_knowledge
	STASTR = 8
	STAPER = 9
	STAINT = 11
	STACON = 8
	STAWIL = 8
	STASPD = 11
	STALUC = 8

/mob/living/carbon/human/species/familiar/magicat/get_sound(input)
	return get_feline_sound(input)

/mob/living/carbon/human/species/familiar/proc/get_feline_sound(input)
	switch(input)
		if("aggro", "rage", "warcry")
			return pick('sound/vo/mobs/cat/roar1.ogg', 'sound/vo/mobs/cat/roar2.ogg', 'sound/vo/mobs/cat/roar3.ogg', 'sound/vo/mobs/cat/roar4.ogg')
		if("pain", "paincrit", "painscream", "agony", "firescream", "scream")
			return pick('sound/vo/mobs/cat/cat_meow1.ogg', 'sound/vo/mobs/cat/cat_meow2.ogg', 'sound/vo/mobs/cat/cat_meow3.ogg', 'sound/vo/mobs/cat/cat_meow4.ogg')
		if("idle", "cidle", "chuckle", "laugh", "giggle", "whimper", "sigh")
			return pick('sound/vo/mobs/cat/cat_purr1.ogg', 'sound/vo/mobs/cat/cat_purr2.ogg', 'sound/vo/mobs/cat/mrrp.ogg', 'sound/vo/mobs/cat/trill.ogg')
