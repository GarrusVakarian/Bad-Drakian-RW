/obj/item/quicksilver
	name = "quicksilver poultice"
	icon_state = "quicksilver"
	possible_item_intents = list(/datum/intent/use)
	icon = 'modular_azurepeak/icons/obj/items/quicksilver.dmi'
	desc = "A daring blend of alchemy, aberrant blood, and divine silver. This panacea fortifies the anointed's body with blessed silverdust, protecting them from the curses of vampyrism and lycanthropy."
	w_class = WEIGHT_CLASS_TINY
	dropshrink = 1
	drop_sound = 'sound/items/gem.ogg'
	resistance_flags = FIRE_PROOF
	is_silver = TRUE
	var/miracle_use = 0

/obj/item/quicksilver/luxinfused
	name = "absolving silver"
	icon_state = "quicksilverlux"
	desc = "A daring blend of trace amounts of purifying lux, aberrant blood, and divine silver. This panacea fortifies the anointed's body with blessed silverdust, protecting them from the curses of vampyrism and lycanthropy."

/obj/item/quicksilver/examine(mob/user)
	. = ..()
	if(miracle_use)
		. += span_notice("Through some miraculous happenstance, there is enough for one more use.")

/obj/item/quicksilver/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Select Use intent and use the poultice on another living person. You cannot anoint yourself or someone already blessed with silver.")
	. += span_info("You need Expert Holy magic, unless you are an Otavan Emissary or an Inquisition member who can manipulate lux. Inhumen followers cannot apply it.")
	. += span_info("Start the rite within five tiles of a visible, placed pantheon cross or crucifix. A crafted wooden pantheon cross works. A worn cross does not count. Stand on a different tile from the cross.")
	. += span_info("Anointing takes 10 seconds. Vampires and werewolves burn during the ritual and require another 10 seconds to complete it.")
	. += span_info("The blessing protects against vampyrism and lycanthropy. Anointment can lift either curse. Elder werewolves and vampires must accept the cure.")
	. += span_info("A completed anointment uses a dose even if the curse resists removal.")
	. += span_info("Otavan Emissaries and Inquisition members who can manipulate lux can get two uses from a fresh poultice. Other users get one.")

/obj/item/quicksilver/attack(mob/living/carbon/human/M, mob/living/carbon/human/user)
	anoint(M, user)

/obj/item/quicksilver/proc/anoint(mob/living/carbon/human/M, mob/living/carbon/human/user) //Time to deconvert some antagonists
	var/inquisitor = FALSE
	if(!ishuman(M) || !ishuman(user) || !user.mind)
		return
	if(HAS_TRAIT(user, TRAIT_PURITAN))
		inquisitor = TRUE
	if(HAS_TRAIT(user, TRAIT_LUX_FREAK) && HAS_TRAIT(user, TRAIT_INQUISITION))
		inquisitor = TRUE

	if(!M.mind) //Stopping null lookup runtimes
		to_chat(user, span_warning("[M] does not have the mind to benefit from the holy anointment."))
		return

	if(HAS_TRAIT(M, TRAIT_SILVER_BLESSED))
		to_chat(user, span_warning("Upon closer inspection, [M] is already anointed with quicksilver."))
		return

	if(!inquisitor && user.get_skill_level(/datum/skill/magic/holy) < SKILL_LEVEL_EXPERT)
		to_chat(user, span_warning("I do not have the divine knowledge to properly apply [src]."))
		return

	if(user.patron in ALL_INHUMEN_PATRONS)
		to_chat(user, span_warning("This whole anointing stuff seems like TEN nonsense. Why prevent the chaos? Besides, this paste burns my fingers."))
		return

	if(user == M)
		to_chat(user, span_warning("I cannot anoint myself with this. I must find someone else to perform the rites."))
		return

	if(M.stat == DEAD)
		to_chat(user, span_warning("With their lux departed, the ritual will have no purchase upon them. It would be a waste."))
		return

	var/found = null
	for(var/obj/structure/fluff/psycross/S in oview(5, user))
		found = S
	if(!found)
		to_chat(user, span_warning("I need a holy cross nearby to properly apply this.")) //Like Anastasis
		return

	var/datum/mind/recipient_mind = M.mind
	var/datum/antagonist/werewolf/Were = M.mind.has_antag_datum(/datum/antagonist/werewolf)
	var/datum/antagonist/vampire/Vamp = M.mind.has_antag_datum(/datum/antagonist/vampire)

	user.visible_message(span_notice("[user] begins to anoint [M] with [src]."))
	if(!do_after(user, 10 SECONDS, target = M) || QDELETED(src) || !anointment_target_valid(M, recipient_mind, Were, Vamp))
		return
	if(!Were && !Vamp)
		user.visible_message(span_notice("[user] anoints [M]'s brow with [src]."))
		ADD_TRAIT(M, TRAIT_SILVER_BLESSED, POULTICE_TRAIT)
	else
		to_chat(M, span_userdanger("This silver concoction burns! It threatens to undo me!"))
		M.emote("agony", forced = TRUE)
		M.adjustFireLoss(25)
		M.fire_act(3, 3)
		user.visible_message(span_danger("[src] bursts into flames on [M]'s brow, yet [user] vies to complete the anointment."))
		if(!do_after(user, 10 SECONDS, target = M) || QDELETED(src) || !anointment_target_valid(M, recipient_mind, Were, Vamp))
			return
		user.visible_message(span_danger("[user] anoints [M]'s brow with [src]."))

	//Delete the item, or if you're the inquisitor, you squeeze another dose out of it.
	miracle_use += 1
	if((miracle_use && !inquisitor) || miracle_use > 1)
		to_chat(user, span_notice("That's all of the poultice. Only the binding cloth remains."))
		new /obj/item/natural/cloth(user.loc)
		qdel(src)
	else
		icon_state = "[initial(icon_state)]_half"
		to_chat(user, span_notice("My inquisitorial training leaves just enough of the poultice left for one more anointment."))

	if(Were || Vamp)
		M.try_silver_cure(user)

/obj/item/quicksilver/proc/anointment_target_valid(mob/living/carbon/human/target, datum/mind/recipient_mind, datum/antagonist/werewolf/werewolf, datum/antagonist/vampire/vampire)
	return !QDELETED(target) && !QDELETED(recipient_mind) && target.mind == recipient_mind && target.stat != DEAD \
		&& !HAS_TRAIT(target, TRAIT_SILVER_BLESSED) \
		&& recipient_mind.has_antag_datum(/datum/antagonist/werewolf) == werewolf \
		&& recipient_mind.has_antag_datum(/datum/antagonist/vampire) == vampire

/datum/antagonist/werewolf/proc/cure_with_silver(mob/living/carbon/human/target, message)
	if(QDELETED(target) || !owner || owner.current != target || target.stat == DEAD)
		return FALSE
	if(transformed)
		var/mob/living/carbon/human/original_body = target.stored_mob
		if(!target.werewolf_untransform())
			return FALSE
		target = original_body
	if(transforming)
		abort_transformation(target)
	on_removal()
	target.apply_silver_cure_aftermath(message)
	return TRUE

/datum/antagonist/vampire/proc/cure_with_silver(mob/living/carbon/human/target, message)
	if(QDELETED(target) || owner?.current != target || target.stat == DEAD)
		return FALSE
	if(HAS_TRAIT(target, TRAIT_BLOODPOOL_BORN))
		if(!owner.has_antag_datum(/datum/antagonist/skeleton/knight))
			SSmapping.retainer.death_knights -= owner
		REMOVE_TRAIT(target, TRAIT_BLOODPOOL_BORN, TRAIT_GENERIC)
	on_removal()
	target.adjust_bloodpool(-target.get_bloodpool(), visible = FALSE)
	target.apply_silver_cure_aftermath(message)
	return TRUE

/// Both cures use the same consent rules once their own ceremony has been completed.
/mob/living/carbon/human/proc/try_silver_cure(mob/living/officiant, obj/structure/ritualcircle/psydon/rite)
	if(!mind || stat == DEAD || HAS_TRAIT(src, TRAIT_SILVER_BLESSED))
		return FALSE
	var/datum/antagonist/werewolf/werewolf = mind.has_antag_datum(/datum/antagonist/werewolf)
	var/datum/antagonist/vampire/vampire = mind.has_antag_datum(/datum/antagonist/vampire)
	var/datum/antagonist/curse = werewolf || vampire
	if(!curse)
		return FALSE

	var/resists_silver = werewolf ? !istype(werewolf, /datum/antagonist/werewolf/lesser) : (vampire.generation >= GENERATION_METHUSELAH || HAS_TRAIT(src, TRAIT_BLOODPOOL_BORN))
	if(resists_silver || vampire)
		var/datum/mind/recipient_mind = mind
		var/client/recipient_client = client
		var/title = rite ? "Rite of Admonishment" : "Silver Poultice"
		var/accepted
		if(resists_silver)
			accepted = accept_silver_cure("Does my body accept the cure?", title, "Yes", "No")
		else
			var/message = rite ? "The rite is burning my nature from my veins! Do I resist the anointment?" : "The poultice is burning my nature from my veins! Do I resist the anointment?"
			accepted = accept_silver_cure(message, title)
		if(QDELETED(src) || QDELETED(curse) || mind != recipient_mind || curse.owner != mind || curse.owner.current != src || stat == DEAD || client != recipient_client || HAS_TRAIT(src, TRAIT_SILVER_BLESSED))
			return FALSE
		if(rite && (QDELETED(rite) || loc != rite.loc))
			return FALSE
		if(!accepted)
			reject_silver_cure(officiant, rite, !!werewolf, resists_silver)
			return FALSE

	if(werewolf)
		return werewolf.cure_with_silver(src, rite ? "THIS FOUL RITE! IT BURNS ME TO MY CORE!" : "THE FOUL SILVER! IT BURNS ME TO MY CORE!")
	return vampire.cure_with_silver(src, rite ? "THIS FOUL RITE! MY STILL HEART QUICKENS ONCE MORE!" : "THE FOUL SILVER! MY STILL HEART QUICKENS ONCE MORE!")

/mob/living/carbon/human/proc/accept_silver_cure(message, title, accept = "YIELD", reject = "RESIST")
	return client && alert(src, message, title, accept, reject) == accept

/mob/living/carbon/human/proc/reject_silver_cure(mob/living/officiant, obj/structure/ritualcircle/psydon/rite, werewolf, resists_silver)
	var/personal = rite ? "This wretched rite weighs heavy on my soul." : "This wretched silver weighs heavy on my brow."
	if(werewolf)
		personal += rite ? " Dendor's blessing shall not be quit of me so easily" : " Dendor's blessing shall not be quit of me so easily."
	else if(resists_silver)
		personal += " An insult I shall never forget, for as long as I die."
	else
		personal += " But I am consigned to my reverie, and my heart remains still."
	to_chat(src, span_userdanger(personal))

	if(rite)
		var/outcome = resists_silver ? "They cannot be saved." : "They refuse to be saved."
		rite.loc.visible_message(span_danger("[src] viscerally rejects the One's admonishment. [outcome]"))
	else
		var/reaction = werewolf ? "boils" : (resists_silver ? "effortlessly boils" : "viciously boils")
		var/mob/living/speaker = QDELETED(officiant) ? src : officiant
		speaker.visible_message(span_danger("The quicksilver poultice [reaction] away from [src]'s brow, viscerally rejecting the divine anointment."))
	Stun(30)
	Knockdown(30)

/mob/living/carbon/human/proc/apply_silver_cure_aftermath(message)
	fullscreen_redflash("redflash3")
	emote("agony", forced = TRUE)
	to_chat(src, span_userdanger(message))
	ADD_TRAIT(src, TRAIT_SILVER_BLESSED, POULTICE_TRAIT)
	poultice_pacify()
	Stun(30)
	Knockdown(30)
	Jitter(30)

//A letter to give info on how to make this thing.
/obj/item/paper/inquisition_poultice_info
	name = "Inquisitorial Missive"
	desc = "A letter from the Grand Cathedral in Otava. It reeks of zig smoke."
	info = {"
		<font face=\"Segoe Script\" color=#00000>Greetings to ye, distant missionaries in these lands<br><br>This missive serves to inform of a breakthrough of alchemy.
		Enclosed is a substance, <b>Quicksilver</b>, that may be of keen use in the preservation of lyfe against those unholy creechers that are repelled by divine silver.
		We speak of the werevolf and the vampyre. Herein lies the method.<br><br>Gather an ore of silver, a vessel of blessed water- a bottle's worth shall suffice, and a
		simple strip of cloth to add structure to the poultice. Take the warm bud of a fyritius flower, and immerse it in the bleeding wound of an unholy creecher. The warmth
		of the bud will congeal this foul ichor- but make haste, as it doth soon burn itself to ash. Induce the bloodied flower to your materials- grind the silver ore into dust
		via the mortar and pestle. Any expert of the craft of alchemy may intuit the process.<br><br>The ritual anointment is complex, and must be performed by a learned holy
		cleric in proximity of a cross of the pantheon. Inquisitor, your training doth empower you, as well. When the work is finished, the recipient now is inundated with holy
		silver- and shall be fortified against the fell turning of these unholy creechers.<br><br>Take heed! This act may also lift the curse of vampyrism or lycanthropy, even from the eldest. Their body's accursed resistance excites the Quicksilver to fire.
		Complete the rite, and they too may be saved. Elder werevolves and all vampyres, even those born of a bloodpool, must accept the cure.<br><br>Share of this missive with any agents or
		employs that need direction in this rite.<br><br><b>PSYDON ENDURES,</b><br><i>Holy Fellowship of Research, the Grand Cathedral, the Sovereignty of Otava.</i></font>
		"}

//Pacifism callback, like adventurer spawn

/mob/living/carbon/human/proc/poultice_pacify()
	to_chat(src, span_warning("My mind is a silvered fog... I cannot muster the will to fight."))
	ADD_TRAIT(src, TRAIT_PACIFISM, POULTICE_TRAIT)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/mob/living/carbon/human, poultice_unpacify)), 30 MINUTES)

/mob/living/carbon/human/proc/poultice_unpacify()
	if(QDELETED(src))
		return
	REMOVE_TRAIT(src, TRAIT_PACIFISM, POULTICE_TRAIT)
	to_chat(src, span_warning("The silvered fog in my mind has cleared. My will to fight has returned."))
