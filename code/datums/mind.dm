GLOBAL_LIST_EMPTY(personal_objective_minds)

/*	Note from Carnie:
		The way datum/mind stuff works has been changed a lot.
		Minds now represent IC characters rather than following a client around constantly.

	Guidelines for using minds properly:

	-	Never mind.transfer_to(ghost). The var/current and var/original of a mind must always be of type mob/living!
		ghost.mind is however used as a reference to the ghost's corpse

	-	When creating a new mob for an existing IC character (e.g. cloning a dead guy or borging a brain of a human)
		the existing mind of the old mob should be transfered to the new mob like so:

			mind.transfer_to(new_mob)

	-	You must not assign key= or ckey= after transfer_to() since the transfer_to transfers the client for you.
		By setting key or ckey explicitly after transferring the mind with transfer_to you will cause bugs like DCing
		the player.

	-	IMPORTANT NOTE 2, if you want a player to become a ghost, use mob.ghostize() It does all the hard work for you.

	-	When creating a new mob which will be a new IC character (e.g. putting a shade in a construct or randomly selecting
		a ghost to become a xeno during an event). Simply assign the key or ckey like you've always done.

			new_mob.key = key

		The Login proc will handle making a new mind for that mobtype (including setting up stuff like mind.name). Simple!
		However if you want that mind to have any special properties like being a traitor etc you will have to do that
		yourself.

*/


/datum/mind
	var/assassin_mark_type = ASSASSIN_MARK_DEATH
	var/assassin_mark_resolved = FALSE
	var/datum/weakref/assassin_warning_due
	var/datum/weakref/assassin_warning_body
	var/assassin_warning_at = 0
	var/key
	var/name				//replaces mob/var/original_name
	var/ghostname			//replaces name for observers name if set
	var/mob/living/current
	var/active = 0
	/// One critical-condition yielding tutorial per character, including across body transfers.
	var/critical_yield_reminded = FALSE

	var/memory
	/// Plain-text notes written by the player through the IC tab.
	var/player_notes
	/// Cache the formatted view against its editable source.
	var/cached_player_notes_source
	var/cached_player_notes_html

	var/datum/job/assigned_role
	/// The Herald's personal instrument, even when it is in someone else's hands.
	var/datum/weakref/herald_ztratocaster
	var/special_role
	var/list/restricted_roles = list()

	var/list/spell_list = list() // Includes spells granted through Modify Spells.
	/// Class limit for Eclectic study, kept if a rite replaces the body's devotion.
	var/eclectic_miracle_tier_limit

	var/spell_points
	var/used_spell_points
	var/movemovemovetext = "Move!!"
	var/takeaimtext = "Take aim!!"
	var/holdtext = "Hold!!"
	var/onfeettext = "On your feet!!"
	var/focustargettext = "Focus target!!"
	var/retreattext = "Fall back!!"
	var/bolstertext = "Hold the line!!"
	var/brotherhoodtext = "Stand proud, for the Brotherhood!!"
	var/chargetext = "Chaaaaaarge!!"

	//Prince champion vars.
	var/mob/living/carbon/champion = null
	var/mob/living/carbon/ward = null
	//Knight squire vars.
	var/mob/living/carbon/knight = null
	var/mob/living/carbon/squire = null

	var/linglink
	var/datum/martial_art/martial_art
	var/static/default_martial_art = new/datum/martial_art
	var/miming = 0 // Mime's vow of silence
	var/list/antag_datums
	var/antag_hud_icon_state = null //this mind's ANTAG_HUD should have this icon_state
	var/datum/atom_hud/antag/antag_hud = null //this mind's antag HUD
	var/damnation_type = 0
	var/datum/mind/soulOwner //who owns the soul.  Under normal circumstances, this will point to src
	var/hasSoul = TRUE // If false, renders the character unable to sell their soul.
	var/isholy = FALSE //is this person a chaplain or admin role allowed to use bibles

	var/mob/living/enslaved_to //If this mind's master is another mob (i.e. adamantine golems)
	var/datum/language_holder/language_holder
	var/unconvertable = FALSE
	var/late_joiner = FALSE

	var/last_death = 0

	var/force_escaped = FALSE  // Set by Into The Sunset command of the shuttle manipulator

	var/list/learned_recipes //List of learned recipe TYPES.

	var/list/special_items = list()

	var/list/areas_entered = list()

	var/list/known_people = list() //contains person, their job, and their voice color

	var/list/notes = list() //RTD add notes button

	var/active_quest = 0 //if you dont take any quest its 0. Max 2 quests for one player

	var/cosmetic_class_title //cosmetic title for advclasses that support it

	var/lastrecipe

	var/datum/sleep_adv/sleep_adv = null

	var/heretic_nickname 	// Nickname used for heretic commune

	var/picking = FALSE		// Variable that lets the event picker see if someones getting chosen or not

	var/job_bitflag = NONE	// the bitflag our job applied

	var/list/personal_objectives = list() // List of personal objectives not tied to the antag roles
	var/list/special_people = list() // For characters whose text will display in a different colour when seen by this Mind
	var/list/curses = list()
	/// Weakref to this character's severed head, set on decapitation and cleared on reattachment.
	/// Never qdel it, weakref/Destroy() qdels its target
	var/datum/weakref/severed_head_ref
	/// The player's OOC card and identity, captured from their body so it follows the mind through transplants
	var/datum/player_card/player_card

/datum/mind/New(key)
	src.key = key
	soulOwner = src
	martial_art = default_martial_art
	sleep_adv = new /datum/sleep_adv(src)
	set_assigned_role(SSjob.GetJobType(/datum/job/unassigned))

/datum/mind/Destroy()
	SSticker.minds -= src
	GLOB.personal_objective_minds -= src
	QDEL_NULL(player_card)
	QDEL_NULL(language_holder)
	if(islist(antag_datums))
		QDEL_LIST(antag_datums)
	RemoveAllSpells()
	if(current)
		if(current.mind == src)
			current.mind = null
		if(iscarbon(current))
			var/mob/living/carbon/carbon_current = current
			if(carbon_current.last_mind == src)
				carbon_current.last_mind = null
	current = null
	QDEL_NULL(sleep_adv)
	soulOwner = null
	martial_art = null
	champion = null
	ward = null
	knight = null
	squire = null
	enslaved_to = null
	special_items.Cut()
	special_people.Cut()
	return ..()

/proc/get_minds(role)
	. = list()
	for(var/datum/mind/M in SSticker.minds)
		var/is_role = TRUE
		if(role)
			is_role = FALSE
			if(M.special_role == role)
				is_role = TRUE
			else
				if(M.assigned_role == role)
					is_role = TRUE
		if(is_role)
			. += M

/datum/mind/proc/i_know_person(person) //they are added to ours
	if(!person)
		return
	if(person == src || person == src.current)
		return
	if(istype(person, /datum/mind))
		var/datum/mind/M = person
		person = M.current
	if(ishuman(person))
		var/mob/living/carbon/human/H = person
		if(!known_people[H.real_name])
			known_people[H.real_name] = list()
		known_people[H.real_name]["VCOLOR"] = H.voice_color
		var/used_title = H.get_role_title()
		if(!used_title)
			used_title = "unknown"
		known_people[H.real_name]["FJOB"] = used_title
		var/referred_gender
		switch(H.pronouns)
			if(HE_HIM)
				referred_gender = "Male"
			if(SHE_HER)
				referred_gender = "Female"
			else
				referred_gender = "Androgynous"
		known_people[H.real_name]["FGENDER"] = referred_gender
		if(H.dna && H.dna.species)
			known_people[H.real_name]["FSPECIES"] = H.dna.species.name
		known_people[H.real_name]["FAGE"] = H.age
		known_people[H.real_name]["FRANK"] = H.social_rank_color()
		known_people[H.real_name]["FMOB"] = WEAKREF(H)
		if(H.family_datum)
			known_people[H.real_name]["FHOUSE"] = H.family_datum.housename
		if(ishuman(current))
			var/mob/living/carbon/human/C = current
			var/heretic_text = H.get_heretic_symbol(C)
			if (heretic_text)
				known_people[H.real_name]["FHERESY"] = heretic_text

/datum/mind/proc/person_knows_me(person) //we are added to their lists
	if(!person)
		return
	if(person == src || person == src.current)
		return
	if(ishuman(person))
		var/mob/living/carbon/human/guy = person
		person = guy.mind
	if(istype(person, /datum/mind))
		var/datum/mind/M = person
		if(M.known_people)
			if(ishuman(current))
				var/mob/living/carbon/human/H = current
				if(!M.known_people[H.real_name])
					M.known_people[H.real_name] = list()
				M.known_people[H.real_name]["VCOLOR"] = H.voice_color
				var/used_title = H.get_role_title()
				if(!used_title)
					used_title = "unknown"
				M.known_people[H.real_name]["FJOB"] = used_title
				var/referred_gender
				switch(H.pronouns)
					if(HE_HIM)
						referred_gender = "Male"
					if(SHE_HER)
						referred_gender = "Female"
					else
						referred_gender = "Androgynous"
				M.known_people[H.real_name]["FGENDER"] = referred_gender
				M.known_people[H.real_name]["FSPECIES"] = H.dna.species.name
				M.known_people[H.real_name]["FAGE"] = H.age
				M.known_people[H.real_name]["FRANK"] = H.social_rank_color()
				M.known_people[H.real_name]["FMOB"] = WEAKREF(H)
				if(H.family_datum)
					M.known_people[H.real_name]["FHOUSE"] = H.family_datum.housename

/datum/mind/proc/do_i_know(datum/mind/person, name)
	if(!person && !name)
		return
	if(person)
		var/mob/living/carbon/human/H = person.current
		if(!istype(H))
			return
		for(var/P in known_people)
			if(H.real_name == P)
				return TRUE
	if(name)
		for(var/P in known_people)
			if(name == P)
				return TRUE

/datum/mind/proc/become_unknown_to(person) //we are removed from mind
	if(!person)
		return
	if(person == src)
		return
	var/datum/mind/M = person
	var/mob/living/carbon/human/H = current
	if(M.known_people && istype(H))
		M.known_people -= H.real_name


/datum/mind/proc/unknow_all_people()
	known_people = list()


/datum/mind/proc/display_known_people(mob/user)
	if(!user)
		return
	if(!known_people.len)
		return
	known_people = sortList(known_people)
	var/contents = "<center>People that [name] knows:</center><BR>"
	for(var/P in known_people.Copy())
		var/datum/weakref/fmob = known_people[P]["FMOB"]
		if(fmob && !fmob.resolve())
			known_people -= P
			continue
		var/fcolor = known_people[P]["VCOLOR"]
		if(!fcolor)
			continue
		var/fjob = known_people[P]["FJOB"]
		var/fgender = known_people[P]["FGENDER"]
		var/fspecies = known_people[P]["FSPECIES"]
		var/fage = known_people[P]["FAGE"]
		var/fhouse = known_people[P]["FHOUSE"]
		var/fheresy = known_people[P]["FHERESY"]
		var/frank = known_people[P]["FRANK"]
		var/ficon = ""
		if(frank && !HAS_TRAIT(user, TRAIT_OUTLANDER))
			var/mob/living/carbon/human/target = fmob?.resolve()
			var/glyph = "⛭"
			if(fhouse)
				glyph = "⛯"
			ficon = " <font color='[frank]'>[glyph]</font>"
			if(target)
				ficon = " <a href='?src=[REF(target)];social_strata=1' style='color:[frank]'>[glyph]</a>"
		if(fcolor && fjob)
			if (fheresy)
				contents +="<B><font color=#f1d669>[fheresy]</font></B> "
			contents += "<B><font color=#[fcolor];text-shadow:0 0 10px #8d5958, 0 0 20px #8d5958, 0 0 30px #8d5958, 0 0 40px #8d5958, 0 0 50px #e60073, 0 0 60px #8d5958, 0 0 70px #8d5958;>[P]</font></B>[ficon]<BR>[fjob],[fspecies], [capitalize(fgender)], [fage][fhouse ? "<br><b>House [fhouse]</b>" : ""]"
			contents += "<BR>"
	var/datum/browser/popup = new(user, "PEOPLEIKNOW", "", 260, 400)
	popup.set_content(contents)
	popup.open()


/datum/mind/proc/get_language_holder()
	if(!language_holder)
		var/datum/language_holder/L = current.get_language_holder(shadow=FALSE)
		language_holder = L.copy(src)

	return language_holder

/datum/mind/proc/set_current(mob/new_current)
	if(new_current && QDELETED(new_current))
		CRASH("Tried to set a mind's current var to a qdeleted mob, what the fuck")
	if(current)
		UnregisterSignal(src, COMSIG_QDELETING)
	current = new_current
	if(current)
		RegisterSignal(src, COMSIG_QDELETING, PROC_REF(clear_current))

/datum/mind/proc/clear_current(datum/source)
	SIGNAL_HANDLER
	if(current?.mind == src)
		current.mind = null
	set_current(null)

/datum/mind/proc/transfer_to(mob/new_character, force_key_move = 0, defer_enchantments = FALSE)
	var/mob/living/destination = new_character
	if(current != destination)
		if(isliving(current) && current.enchantment_bonuses)
			current.set_enchantment_grants(FALSE)
		if(isliving(destination) && destination.enchantment_bonuses)
			destination.set_enchantment_grants(FALSE)
	if(current)	// remove ourself from our old body's mind variable
		// The card rides the mind, captured leaving a body and restamped entering one. Shapeshift shells are
		// skipped both ways, or the shell's empty fields overwrite it and animals show the player's notes
		if(ishuman(current))
			var/mob/living/carbon/human/old_human = current
			if(!old_human.is_shapeshift_shell() && !istype(old_human, /mob/living/carbon/human/species/familiar))
				if(!player_card)
					player_card = new
				player_card.capture_from(old_human)
		current.mind = null
		UnregisterSignal(current, COMSIG_MOB_DEATH)
		SStgui.on_transfer(current, new_character)

	if(!language_holder)
		var/datum/language_holder/mob_holder = new_character.get_language_holder(shadow = FALSE)
		language_holder = mob_holder.copy(src)

	if(key)
		if(new_character.key != key)					//if we're transferring into a body with a key associated which is not ours
			if(new_character.key)
				testing("ghostizz")
				new_character.ghostize(1)						//we'll need to ghostize so that key isn't mobless.
	else
		key = new_character.key

	if(new_character.mind)								//disassociate any mind currently in our new body's mind variable
		new_character.mind.current = null

	var/datum/atom_hud/antag/hud_to_transfer = antag_hud//we need this because leave_hud() will clear this list
	var/mob/living/old_current = current
	if(current)
		current.transfer_observers_to(new_character)	//transfer anyone observing the old character to the new one
		if(current != new_character)
			hud_to_transfer?.leave_hud(current)
	current = new_character								//associate ourself with our new body
	if(curses && curses.len)
		apply_curses_to_mob(current, src)
	new_character.mind = src							//and associate our new body with ourself
	if(ishuman(new_character) && player_card && !istype(new_character, /mob/living/carbon/human/species/familiar))
		var/mob/living/carbon/human/new_human = new_character
		player_card.apply_card_to(new_human)
	for(var/datum/antagonist/A in antag_datums)	//Makes sure all antag datums effects are applied in the new body
		A.on_body_transfer(old_current, current)
	if(iscarbon(new_character))
		var/mob/living/carbon/C = new_character
		C.last_mind = src
	transfer_antag_huds(hud_to_transfer)				//inherit the antag HUD
	transfer_actions(new_character)
	transfer_martial_arts(new_character)
	if(old_current?.skills)
		old_current.skills.set_current(new_character)
	if(!defer_enchantments && old_current != destination && isliving(destination) && destination.enchantment_bonuses)
		destination.set_enchantment_grants(TRUE)

	RegisterSignal(new_character, COMSIG_MOB_DEATH, PROC_REF(set_death_time))
	if(active || force_key_move)
		testing("dotransfer to [new_character]")
		new_character.key = key		//now transfer the key to link the client to our new body
		// A slumbering player carried into a new body (a werewolf at dawn, a shapeshift ending) gets no Login or Logout,
		// so move the deep slumber over here or the body is never alerted on or listed.
		if(isliving(new_character) && new_character.ckey && !new_character.client)
			var/mob/living/slumbering = new_character
			var/old_is_living = isliving(old_current)
			slumbering.mark_disconnected(old_is_living && old_current.last_logout_time ? old_current.last_logout_time : world.time)
			if(old_is_living && old_current != slumbering)
				old_current.clear_disconnected()
	new_character.update_fov_angles()
	if(old_current)
		SEND_SIGNAL(old_current, COMSIG_MIND_TRANSFER, new_character)
	update_spawn_refund_indicator(old_current)

// adjusts the amount of available spellpoints
/datum/mind/proc/adjust_spellpoints(points)
	spell_points += points
	if(!has_spell(/obj/effect/proc_holder/spell/targeted/touch/prestidigitation))
		AddSpell(new /obj/effect/proc_holder/spell/targeted/touch/prestidigitation)
	check_learnspell() //check if we need to add or remove the learning spell

/datum/mind/proc/set_death_time()
	last_death = world.time

/datum/mind/proc/store_memory(new_text)
	var/newlength = length(memory) + length(new_text)
	if (newlength > MAX_MESSAGE_LEN * 100)
		memory = copytext(memory, -newlength-MAX_MESSAGE_LEN * 100)
	memory += "[new_text]<BR>"

/datum/mind/proc/wipe_memory()
	memory = null
	player_notes = null
	cached_player_notes_source = null
	cached_player_notes_html = null

/datum/mind/proc/append_player_note(note)
	var/notes = length(player_notes) ? "[player_notes]\n[note]" : note
	var/limit = MAX_MESSAGE_LEN * 100
	var/excess = length_char(notes) - limit
	player_notes = excess > 0 ? copytext_char(notes, excess + 1) : notes

// Datum antag mind procs
/datum/mind/proc/add_antag_datum(datum_type_or_instance, team, admin_panel)
	if(!datum_type_or_instance)
		return
	var/datum/antagonist/A
	if(!ispath(datum_type_or_instance))
		A = datum_type_or_instance
		if(!istype(A))
			return
	else
		A = new datum_type_or_instance()
	//Choose snowflake variation if antagonist handles it
	var/datum/antagonist/S = A.specialization(src)
	if(S && S != A)
		qdel(A)
		A = S
	if(!A.can_be_owned(src))
		qdel(A)
		return
	A.owner = src
	LAZYADD(antag_datums, A)
	A.create_team(team)
	var/datum/team/antag_team = A.get_team()
	if(antag_team)
		antag_team.add_member(src)
	if(admin_panel) //Admin panelled has special behaviour with zombie
		A.on_gain(TRUE)
	else
		A.on_gain()
	log_game("[key_name(src)] has gained antag datum [A.name]([A.type])")
	var/client/picked_client = src.current?.client
	picked_client?.mob?.mind.picking = FALSE
	return A

/datum/mind/proc/remove_antag_datum(datum_type)
	if(!datum_type)
		return
	var/datum/antagonist/A = has_antag_datum(datum_type)
	if(A)
		A.on_removal()
		return TRUE


/datum/mind/proc/remove_all_antag_datums() //For the Lazy amongst us.
	for(var/a in antag_datums)
		var/datum/antagonist/A = a
		A.on_removal()

/datum/mind/proc/has_antag_datum(datum_type, check_subtypes = TRUE)
	if(!datum_type)
		return
	. = FALSE
	for(var/a in antag_datums)
		var/datum/antagonist/A = a
		if(check_subtypes && istype(A, datum_type))
			return A
		else
			if(istype(A))
				if(A.type == datum_type)
					return A


/datum/mind/proc/remove_traitor()
	remove_antag_datum(/datum/antagonist/traitor)


/datum/mind/proc/remove_all_antag() //For the Lazy amongst us.
	remove_traitor()

/datum/mind/proc/equip_traitor(employer = "The Syndicate", silent = FALSE, datum/antagonist/uplink_owner)
	return


//Link a new mobs mind to the creator of said mob. They will join any team they are currently on, and will only switch teams when their creator does.

/datum/mind/proc/enslave_mind_to_creator(mob/living/creator)
	enslaved_to = creator

	current.faction |= creator.faction
	creator.faction |= current.faction

	if(creator.mind.special_role)
		message_admins("[ADMIN_LOOKUPFLW(current)] has been created by [ADMIN_LOOKUPFLW(creator)], an antagonist.")
		to_chat(current, span_danger("Despite my creators current allegiances, my true master remains [creator.real_name]. If their loyalties change, so do yours. This will never change unless my creator's body is destroyed."))

/// Format single-line spans, escaping all player text before emitting it.
/datum/mind/proc/format_player_note_line(line)
	var/static/regex/emphasis = regex(@"(?<!\*)\*\*(?!\s)([^*\r\n]+?)(?<!\s)\*\*(?!\*)|(?<!\*)\*(?!\s)([^*\r\n]+?)(?<!\s)\*(?!\*)|(?<!~)~~(?!\s)([^~\r\n]+?)(?<!\s)~~(?!~)")
	var/start = 1
	var/match_at = emphasis.Find(line, start)
	if(!match_at)
		return html_encode(line)
	var/list/html = list()
	while(match_at)
		html += html_encode(copytext(line, start, match_at))
		if(emphasis.group[1])
			html += "<strong>[html_encode(emphasis.group[1])]</strong>"
		else if(emphasis.group[2])
			html += "<em>[html_encode(emphasis.group[2])]</em>"
		else
			html += "<del>[html_encode(emphasis.group[3])]</del>"
		start = match_at + length(emphasis.match)
		match_at = emphasis.Find(line, start)
	html += html_encode(copytext(line, start))
	return html.Join()

/// Format the Notes window from the unchanged, editable source.
/datum/mind/proc/render_player_notes()
	if(!length(player_notes))
		return ""
	if(cached_player_notes_source == player_notes)
		return cached_player_notes_html

	var/static/regex/carriage_return = regex(@"\r\n?", "g")
	var/static/regex/line_prefix = regex(@"^(?:(#{1,6}) +|([-+*]) +(?:\[([ xX])\] +)?|([0-9]{1,9})[.] +|(>) ?)(.*)$")
	var/list/lines = splittext(carriage_return.Replace(player_notes, "\n"), "\n")
	var/list/html = list()
	var/open_block
	for(var/index in 1 to length(lines))
		var/line = lines[index]
		var/heading_level
		var/list_start
		var/checkmark
		var/block
		if(line_prefix.Find(line))
			heading_level = length(line_prefix.group[1])
			list_start = line_prefix.group[4]
			if(line_prefix.group[2])
				block = "ul"
				var/task_state = line_prefix.group[3]
				if(task_state)
					checkmark = task_state == " " ? "&#9744;" : "&#9745;"
			else if(list_start)
				block = "ol"
			else if(line_prefix.group[5])
				block = "blockquote"
			line = line_prefix.group[6]

		var/continuing_block = block && open_block == block
		if(block != open_block)
			if(open_block)
				html += "</[open_block]>"
			if(block)
				html += list_start ? "<ol start='[list_start]'>" : "<[block]>"
			open_block = block

		var/rendered_line = format_player_note_line(line)
		if(heading_level)
			html += "<h[heading_level]>[rendered_line]</h[heading_level]>"
		else if(block == "blockquote")
			if(continuing_block)
				html += "<br>"
			html += rendered_line
		else if(block)
			html += checkmark ? "<li style='list-style-type:none'>[checkmark] [rendered_line]</li>" : "<li>[rendered_line]</li>"
		else
			html += rendered_line
			if(index < length(lines))
				html += "<br>"
	if(open_block)
		html += "</[open_block]>"
	cached_player_notes_source = player_notes
	cached_player_notes_html = html.Join()
	return cached_player_notes_html

/datum/mind/proc/show_memory(mob/recipient, window=1)
	if(!recipient)
		recipient = current
	var/output = "<B>[current.real_name]'s Memories:</B><br>"
	output += memory
	if(length(player_notes))
		var/rendered_notes = window ? render_player_notes() : sanitize_preserve_newlines(player_notes)
		output += "<b>Personal Notes:</b><br>[rendered_notes]<br>"
	if(window && recipient == current && recipient?.mind == src)
		output += "<a href='?src=[REF(src)];edit_player_notes=1'>Edit Personal Notes</a><br>"
		output += "<small>Formatting: <code>**bold**</code>, <code>*italics*</code>, <code>~~strikethrough~~</code><br>"
		output += "At the start of a line: <code># Heading</code>, <code>- Bullet</code>, <code>1. Numbered item</code>, <code>&gt; Quote</code><br>"
		output += "Checklist: <code>- \[ \] To do</code>, <code>- \[x\] Done</code></small><br>"

	if(personal_objectives.len)
		output += "<B>Personal Objectives:</B>"
		var/personal_count = 1
		for(var/datum/objective/objective in personal_objectives)
			output += "<br><B>Personal Goal #[personal_count]</B>: [objective.explanation_text][objective.completed ? " (COMPLETED)" : ""]"
			personal_count++
		output += "<br>"

	var/list/all_objectives = list()
	for(var/datum/antagonist/A in antag_datums)
		output += A.antag_memory
		all_objectives |= A.objectives

	if(all_objectives.len)
		output += "<B>Objectives:</B>"
		var/antag_obj_count = 1
		for(var/datum/objective/objective in all_objectives)
			output += "<br><B>[objective.flavor] #[antag_obj_count]</B>: [objective.explanation_text][objective.completed ? " (COMPLETED)" : ""]"
			antag_obj_count++

	if(window)
		recipient << browse(browser_html_document(output), "window=memory")
	else if(all_objectives.len || memory || player_notes || personal_objectives.len)
		to_chat(recipient, "<i>[output]</i>")

/// output current targets to the player
/datum/mind/proc/recall_targets(mob/recipient, window=1)
	var/output = "<B>[recipient.real_name]'s Hitlist:</B><br>"
	var/mob/living/carbon/recipient_identity = recipient
	if(ishuman(recipient))
		var/mob/living/carbon/human/human_recipient = recipient
		recipient_identity = human_recipient.get_shapeshift_owner()
	for(var/mob/living/carbon/target in GLOB.mob_living_list)
		if(QDELETED(target) || target.stat == DEAD)
			continue
		var/mark_type = get_assassin_mark_type(target)
		if(!mark_type)
			continue
		var/mob/living/carbon/original = target
		if(ishuman(target))
			var/mob/living/carbon/human/human_target = target
			var/mob/living/carbon/human/identity = human_target.get_shapeshift_owner()
			if(human_target != identity?.get_shapeshift_actor())
				continue
			original = identity
		if(original == recipient_identity || original == recipient || istype(original, /mob/living/carbon/human/dummy))
			continue
		output += "<br>[html_encode(original.real_name)] — [mark_type]"
		if(original.job)
			output += " - [html_encode(original.job)]"
		var/mob/living/carbon/human/human_original = original
		if(istype(human_original))
			output += antagonist_secret_recall_link(recipient, human_original.get_shapeshift_actor(), "Assassin")
	output += "<br>Use the profane dagger to track a mark and learn the terms of their contract."

	if(window)
		recipient << browse(browser_html_document(output), "window=memory")
	return output

// Graggar culling event - tells people where the other is.
/datum/mind/proc/recall_culling(mob/recipient, window=1)
	var/output = "<B>[recipient.real_name]'s Rival:</B><br>"
	for(var/datum/culling_duel/D in GLOB.graggar_cullings)
		var/mob/living/carbon/human/challenger = D.challenger.resolve()
		var/mob/living/carbon/human/target = D.target.resolve()
		var/obj/item/organ/heart/target_heart = D.target_heart.resolve()
		var/obj/item/organ/heart/challenger_heart = D.challenger_heart.resolve()
		var/target_heart_location
		var/challenger_heart_location

		if(target_heart)
			target_heart_location = target_heart.owner ? target_heart.owner.prepare_deathsight_message() : LOWER_TEXT(get_area_name(target_heart))

		if(challenger_heart)
			challenger_heart_location = challenger_heart.owner ? challenger_heart.owner.prepare_deathsight_message() : LOWER_TEXT(get_area_name(challenger_heart))

		if(recipient == challenger)
			if(target)
				if(target_heart && target_heart.owner && target_heart.owner != target) // Rival is not gone but their heart is in someone else
					output += "<br>[target.real_name], the [target.job]"
					output += "<br>Your rival's heart beats in [target_heart.owner.real_name]'s chest in [target_heart_location]"
					output += "<br>Retrieve and consume it to claim victory! Graggar will not forgive failure."
				else
					output += "<br>[target.real_name], the [target.job]"
					output += "<br>Eat your rival's heart before they eat YOURS! Graggar will not forgive failure."
			else if(target_heart)
				if(target_heart.owner && target_heart.owner != recipient)
					output += "<br>Rival's Heart"
					output += "<br>It's currently inside [target_heart.owner.real_name]'s chest in [target_heart_location]"
					output += "<br>Your rival's heart beats in another's chest. Retrieve and consume it to claim victory!"
				else
					output += "<br>Rival's Heart"
					output += "<br>It's somewhere in the [target_heart_location]"
					output += "<br>Your rival's heart is exposed bare! Consume it to claim victory!"
			else
				continue

		else if(recipient == target)
			if(challenger)
				if(challenger_heart && challenger_heart.owner && challenger_heart.owner != challenger) // Rival is not gone but their heart is in someone else
					output += "<br>[challenger.real_name], the [challenger.job]"
					output += "<br>Your rival's heart beats in [challenger_heart.owner.real_name]'s chest in [challenger_heart_location]"
					output += "<br>Retrieve and consume it to claim victory! Graggar will not forgive failure."
				else
					output += "<br>[challenger.real_name], the [challenger.job]"
					output += "<br>Eat your rival's heart before he eat YOURS! Graggar will not forgive failure."
			else if(challenger_heart)
				if(challenger_heart.owner && challenger_heart.owner != recipient)
					output += "<br>Rival's Heart"
					output += "<br>It's currently inside [challenger_heart.owner.real_name]'s chest in [challenger_heart_location]"
					output += "<br>Your rival's heart beats in another's chest. Retrieve and consume it to claim victory!"
				else
					output += "<br>Rival's Heart"
					output += "<br>It's somewhere in the [challenger_heart_location]"
					output += "<br>Your rival's heart is exposed bare! Consume it to claim victory!"
			else
				continue

	if(window)
		recipient << browse(browser_html_document(output), "window=memory")

/datum/mind/Topic(href, href_list)
	if(href_list["edit_player_notes"])
		var/mob/editor = usr
		var/client/editor_client = editor?.client
		if(!editor_client || editor != current || editor.mind != src)
			return
		var/original_notes = player_notes
		var/updated_notes = input(editor, "Edit your personal notes.", "Personal Notes", original_notes) as null|message
		if(isnull(updated_notes) || QDELETED(src) || QDELETED(editor) || editor.client != editor_client || editor != current || editor.mind != src)
			return
		if(player_notes != original_notes)
			to_chat(editor, span_warning("Your notes changed while the editor was open. Open it again to edit the latest version."))
			return
		player_notes = copytext_char(updated_notes, 1, MAX_MESSAGE_LEN * 100 + 1)
		show_memory(editor)
		return

	if(!check_rights(R_ADMIN))
		return

	var/self_antagging = usr == current

	if(href_list["add_antag"])
		add_antag_wrapper(text2path(href_list["add_antag"]),usr)
	if(href_list["remove_antag"])
		var/datum/antagonist/A = locate(href_list["remove_antag"]) in antag_datums
		if(!istype(A))
			to_chat(usr,span_warning("Invalid antagonist ref to be removed."))
			return
		A.admin_remove(usr)

	if (href_list["role_edit"])
		var/new_role = input("Select new role", "Assigned role", assigned_role) as null|anything in sortList(get_all_jobs())
		if (!new_role)
			return
		assigned_role = new_role

	else if (href_list["memory_edit"])
		var/new_memo = copytext(sanitize(input("Write new memory", "Memory", memory) as null|message),1,MAX_MESSAGE_LEN)
		if (isnull(new_memo))
			return
		memory = new_memo

	else if (href_list["obj_edit"] || href_list["obj_add"])
		var/objective_pos //Edited objectives need to keep same order in antag objective list
		var/def_value
		var/datum/antagonist/target_antag
		var/datum/objective/old_objective //The old objective we're replacing/editing
		var/datum/objective/new_objective //New objective we're be adding

		if(href_list["obj_edit"])
			for(var/datum/antagonist/A in antag_datums)
				old_objective = locate(href_list["obj_edit"]) in A.objectives
				if(old_objective)
					target_antag = A
					objective_pos = A.objectives.Find(old_objective)
					break
			if(!old_objective)
				to_chat(usr,"Invalid objective.")
				return
		else
			if(href_list["target_antag"])
				var/datum/antagonist/X = locate(href_list["target_antag"]) in antag_datums
				if(X)
					target_antag = X
			if(!target_antag)
				switch(antag_datums.len)
					if(0)
						target_antag = add_antag_datum(/datum/antagonist/custom)
					if(1)
						target_antag = antag_datums[1]
					else
						var/datum/antagonist/target = input("Which antagonist gets the objective:", "Antagonist", "(new custom antag)") as null|anything in sortList(antag_datums) + "(new custom antag)"
						if (QDELETED(target))
							return
						else if(target == "(new custom antag)")
							target_antag = add_antag_datum(/datum/antagonist/custom)
						else
							target_antag = target

		if(!GLOB.admin_objective_list)
			generate_admin_objective_list()

		if(old_objective)
			if(old_objective.name in GLOB.admin_objective_list)
				def_value = old_objective.name

		var/selected_type = input("Select objective type:", "Objective type", def_value) as null|anything in GLOB.admin_objective_list
		selected_type = GLOB.admin_objective_list[selected_type]
		if (!selected_type)
			return

		if(!old_objective)
			//Add new one
			new_objective = new selected_type
			new_objective.owner = src
			new_objective.admin_edit(usr)
			target_antag.objectives += new_objective
			message_admins("[key_name_admin(usr)] added a new objective for [current]: [new_objective.explanation_text]")
			log_admin("[key_name(usr)] added a new objective for [current]: [new_objective.explanation_text]")
		else
			if(old_objective.type == selected_type)
				//Edit the old
				old_objective.admin_edit(usr)
				new_objective = old_objective
			else
				//Replace the old
				new_objective = new selected_type
				new_objective.owner = src
				new_objective.admin_edit(usr)
				target_antag.objectives -= old_objective
				target_antag.objectives.Insert(objective_pos, new_objective)
			message_admins("[key_name_admin(usr)] edited [current]'s objective to [new_objective.explanation_text]")
			log_admin("[key_name(usr)] edited [current]'s objective to [new_objective.explanation_text]")

	else if (href_list["obj_delete"])
		var/datum/objective/objective
		for(var/datum/antagonist/A in antag_datums)
			objective = locate(href_list["obj_delete"]) in A.objectives
			if(istype(objective))
				A.objectives -= objective
				break
		if(!objective)
			to_chat(usr,"Invalid objective.")
			return
		//qdel(objective) Needs cleaning objective destroys
		message_admins("[key_name_admin(usr)] removed an objective for [current]: [objective.explanation_text]")
		log_admin("[key_name(usr)] removed an objective for [current]: [objective.explanation_text]")

	else if(href_list["obj_completed"])
		var/datum/objective/objective
		for(var/datum/antagonist/A in antag_datums)
			objective = locate(href_list["obj_completed"]) in A.objectives
			if(istype(objective))
				objective = objective
				break
		if(!objective)
			to_chat(usr,"Invalid objective.")
			return
		objective.completed = !objective.completed
		log_admin("[key_name(usr)] toggled the win state for [current]'s objective: [objective.explanation_text]")
	else if (href_list["common"])
		switch(href_list["common"])
			if("undress")
				for(var/obj/item/W in current)
					current.dropItemToGround(W, TRUE) //The 1 forces all items to drop, since this is an admin undress.
	else if (href_list["obj_announce"])
		announce_objectives()

	//Something in here might have changed my mob
	if(self_antagging && (!usr || !usr.client) && current.client)
		usr = current
	traitor_panel()


/// Gets only antagonist objectives
/datum/mind/proc/get_antag_objectives()
	var/list/antag_objectives = list()
	for(var/datum/antagonist/antag_datum_ref in antag_datums)
		antag_objectives |= antag_datum_ref.objectives
	return antag_objectives

/// Gets only personal objectives
/datum/mind/proc/get_personal_objectives()
	return personal_objectives?.Copy() || list()

/// Gets all objectives (both types)
/datum/mind/proc/get_all_objectives()
	return get_personal_objectives() + get_antag_objectives()

/// Announces only antagonist objectives
/datum/mind/proc/announce_antagonist_objectives()
	var/obj_count = 1
	for(var/datum/antagonist/antag_datum_ref in antag_datums)
		if(length(antag_datum_ref.objectives))
			to_chat(current, span_notice("Your [antag_datum_ref.name] objectives:"))
			for(var/datum/objective/O in antag_datum_ref.objectives)
				O.update_explanation_text()
				to_chat(current, "<B>[O.flavor] #[obj_count]</B>: [O.explanation_text]")
				obj_count++

/// Announces only personal objectives
/datum/mind/proc/announce_personal_objectives()
	if(length(personal_objectives))
		var/personal_count = 1
		for(var/datum/objective/O in personal_objectives)
			O.update_explanation_text()
			to_chat(current, "<B>Personal Goal #[personal_count]</B>: [O.explanation_text]")
			personal_count++

/// Announce all objectives (both types)
/datum/mind/proc/announce_objectives()
	announce_personal_objectives()
	announce_antagonist_objectives()

/datum/mind/proc/make_Traitor()
	if(!(has_antag_datum(/datum/antagonist/traitor)))
		add_antag_datum(/datum/antagonist/traitor)


/datum/mind/proc/AddSpell(obj/effect/proc_holder/spell/S, mob/living/user)
	if(!S)
		return
	spell_list += S
	S.action.Grant(current)
	if(user)
		S.on_gain(user)

/datum/mind/proc/check_learnspell()
	if(!has_spell(/obj/effect/proc_holder/spell/self/learnspell)) //are we missing the learning spell?
		if((spell_points - used_spell_points) > 0) //do we have points?
			AddSpell(new /obj/effect/proc_holder/spell/self/learnspell(null)) //put it in
			return

	if((spell_points - used_spell_points) <= 0) //are we out of points?
		RemoveSpell(/obj/effect/proc_holder/spell/self/learnspell) //bye bye spell
		return
	return

/datum/mind/proc/has_spell(spell_type, specific = FALSE)
	if(istype(spell_type, /obj/effect/proc_holder))
		var/obj/instanced_spell = spell_type
		spell_type = instanced_spell.type
	for(var/obj/effect/proc_holder/spell as anything in spell_list)
		if((specific && spell.type == spell_type) || istype(spell, spell_type))
			return TRUE
	return FALSE

/datum/mind/proc/get_spell(spell_type, specific = FALSE)
	var/spell_path = spell_type
	if(istype(spell_type, /obj/effect/proc_holder))
		var/obj/effect/proc_holder/instanced_spell = spell_type
		spell_path = instanced_spell.type
	for(var/obj/effect/proc_holder/spell as anything in spell_list)
		if(specific && (spell.type == spell_path))
			return spell
		else if(!specific && istype(spell, spell_path))
			return spell
	return FALSE

/datum/mind/proc/owns_soul()
	return soulOwner == src

//To remove a specific spell from a mind
/datum/mind/proc/RemoveSpell(obj/effect/proc_holder/spell/spell)
	if(!spell)
		return FALSE
	for(var/X in spell_list)
		var/obj/effect/proc_holder/spell/S = X
		if(S.name == spell.name && S.type == spell.type) //match by name and type to avoid issues with multiple instances of the same spell
			spell_list -= S
			qdel(S)
			return TRUE // We're deleting only one spell
	return FALSE

/datum/mind/proc/RemoveAllSpells()
	. = FALSE
	for(var/obj/effect/proc_holder/S as anything in spell_list)
		spell_list -= S
		qdel(S)
		. = TRUE

//removes spells that have miracle = true on them
/datum/mind/proc/RemoveAllMiracles()
	for(var/obj/effect/proc_holder/spell/spell in spell_list)
		if(spell.miracle)
			RemoveSpell(spell)

/datum/mind/proc/transfer_martial_arts(mob/living/new_character)
	if(!ishuman(new_character))
		return
	if(martial_art)
		if(martial_art.base) //Is the martial art temporary?
			martial_art.remove(new_character)
		else
			martial_art.teach(new_character)

/datum/mind/proc/transfer_actions(mob/living/new_character)
	if(current && current.actions)
		for(var/datum/action/A in current.actions)
			A.Grant(new_character)
	transfer_mindbound_actions(new_character)

/// Preserve the active order of mind-owned spells when their buttons are granted again.
/datum/mind/proc/sync_spell_order_from_actions()
	var/list/sorted_spells = list()
	for(var/datum/action/spell_action/A in current.actions)
		if(A.target in spell_list)
			sorted_spells += A.target
	spell_list = sorted_spells | spell_list

/datum/mind/proc/transfer_mindbound_actions(mob/living/new_character)
	// a spell destroyed while its action had no owner cannot remove itself from spell_list, so drop it here
	for(var/obj/effect/proc_holder/spell/S as anything in spell_list.Copy())
		if(QDELETED(S))
			spell_list -= S
			continue
		if(S.required_familiar_body && !S.can_cast_from_body(new_character))
			if(S.action?.owner)
				S.action.Remove(S.action.owner)
			continue
		S.action?.Grant(new_character)

/datum/mind/proc/disrupt_spells(delay, list/exceptions = new())
	for(var/X in spell_list)
		var/obj/effect/proc_holder/spell/S = X
		for(var/type in exceptions)
			if(istype(S, type))
				continue
		S.charge_counter = delay
		S.updateButtonIcon()
		INVOKE_ASYNC(S, TYPE_PROC_REF(/obj/effect/proc_holder/spell, start_recharge))

/datum/mind/proc/get_ghost(even_if_they_cant_reenter, ghosts_with_clients)
	for(var/mob/dead/observer/G in (ghosts_with_clients ? GLOB.player_list : GLOB.dead_mob_list))
		if(G.mind == src)
			if(G.can_reenter_corpse || even_if_they_cant_reenter)
				return G
			break

/datum/mind/proc/grab_ghost(force)
	var/mob/dead/observer/G = get_ghost(even_if_they_cant_reenter = force)
	. = G
	if(G)
		G.reenter_corpse()


/datum/mind/proc/has_objective(objective_type)
	for(var/datum/antagonist/A in antag_datums)
		for(var/O in A.objectives)
			if(istype(O,objective_type))
				return TRUE

/// Setter for the assigned_role job datum.sync_mind()
/datum/mind/proc/set_assigned_role(datum/job/new_role)
	if(!istype(new_role))
		new_role = ispath(new_role) ? SSjob.GetJobType(new_role) : SSjob.GetJob(new_role)
	if(assigned_role == new_role)
		return assigned_role
	. = assigned_role
	assigned_role = new_role

/mob/proc/sync_mind()
	mind_initialize()	//updates the mind (or creates and initializes one if one doesn't exist)
	mind.active = 1		//indicates that the mind is currently synced with a client

/datum/mind/proc/has_martialart(string)
	if(martial_art && martial_art.id == string)
		return martial_art
	return FALSE

/mob/dead/new_player/sync_mind()
	return

/mob/dead/observer/sync_mind()
	return

//Initialisation procs
/mob/proc/mind_initialize()
	if(mind)
		mind.key = key

	else
		mind = new /datum/mind(key)
		SSticker.minds += mind
	if(!mind.name)
		mind.name = real_name
	mind.current = src
	mind.load_curses()

/mob/living/carbon/mind_initialize()
	..()
	last_mind = mind

//HUMAN
/mob/living/carbon/human/mind_initialize()
	..()
	if(!mind.assigned_role)
		mind.assigned_role = "Unassigned" //default


//AI
/mob/living/silicon/ai/mind_initialize()
	..()
	mind.assigned_role = "AI"

//BORG
/mob/living/silicon/robot/mind_initialize()
	..()
	mind.assigned_role = "Cyborg"

//PAI
/mob/living/silicon/pai/mind_initialize()
	..()
	mind.assigned_role = ROLE_PAI
	mind.special_role = ""

/// Restore progression for a live mind if its auxiliary datum is missing.
/datum/mind/proc/get_sleep_advancement()
	if(QDELETED(src))
		return null
	if(QDELETED(sleep_adv))
		if(QDELETED(current) || current.mind != src)
			return null
		sleep_adv = new /datum/sleep_adv(src)
	return sleep_adv

/datum/mind/proc/add_sleep_experience(skill, amt, silent = FALSE, show_xp_popup = TRUE)
	var/datum/sleep_adv/advancement = get_sleep_advancement()
	advancement?.add_sleep_experience(skill, amt, silent, show_xp_popup = show_xp_popup)

/datum/mind/proc/add_personal_objective(datum/objective/O)
	if(!istype(O))
		return FALSE
	personal_objectives += O
	O.owner = src
	return TRUE

/datum/mind/proc/remove_personal_objective(datum/objective/O)
	personal_objectives -= O
	qdel(O)

/datum/mind/proc/clear_personal_objectives()
	for(var/O in personal_objectives)
		qdel(O)
	personal_objectives.Cut()

/// Keep the palette with the item, even if another stash grant replaces its display name.
/datum/stashed_loadout_item
	var/datum/loadout_item/selection
	var/list/palette
	var/custom_name
	var/custom_desc

/datum/stashed_loadout_item/New(datum/loadout_item/selection, datum/preferences/prefs, slot)
	src.selection = selection
	palette = prefs.get_loadout_palette(slot)
	custom_name = prefs.get_loadout_text(slot, is_name = TRUE)
	custom_desc = prefs.get_loadout_text(slot)
	return ..()

/proc/handle_special_items_retrieval(mob/user, atom/host_object)
	// Attempts to retrieve an item from a player's stash, and applies any base colors, custom names, and descriptions.
	if(!isliving(user) || !user.client)
		return
	var/area/rogue/user_area = get_area(user)
	if(user_area?.no_special_item_retrieval)
		return

	var/datum/mind/stash_mind = user.mind
	var/client/stash_viewer = user.client
	var/datum/tgui_list_input/stash/existing_picker = stash_viewer.active_stash_picker
	if(!QDELETED(existing_picker))
		if(existing_picker.can_claim(user))
			var/datum/tgui/existing_ui = SStgui.try_update_ui(user, existing_picker)
			if(existing_ui?.window)
				winset(stash_viewer, existing_ui.window.id, list("focus" = TRUE))
			return
		qdel(existing_picker)
	if(!length(stash_mind?.special_items))
		return
	var/list/offered_items = stash_mind.special_items.Copy()
	var/datum/tgui_list_input/stash/picker = new(user, "What will I take?", "Stash", offered_items, ui_state = GLOB.tgui_always_state, window_width = 440)
	if(picker.invalid)
		qdel(picker)
		return
	picker.stash_mind = stash_mind
	picker.stash_viewer = stash_viewer
	picker.host_object = host_object
	picker.offered_items = offered_items
	stash_viewer.active_stash_picker = picker
	var/datum/tgui/ui = new(user, picker, "ListInputModal")
	ui.set_autoupdate(FALSE)
	if(!ui.open())
		qdel(ui)
		qdel(picker)

/datum/mind/proc/can_retrieve_special_items(mob/living/user, atom/host_object, client/stash_viewer)
	if(QDELETED(user) || QDELETED(host_object) || user.mind != src || !stash_viewer || user.client != stash_viewer)
		return FALSE
	if(user.incapacitated(ignore_restraints = TRUE) || !user.Adjacent(host_object))
		return FALSE
	var/area/rogue/user_area = get_area(user)
	return !user_area?.no_special_item_retrieval

/// Claim the selected entry if it is still the same one that was shown in the stash prompt.
/datum/mind/proc/retrieve_special_item(mob/living/user, item, expected_entry, put_in_hands = TRUE)
	var/entry = special_items[item]
	if(!entry || entry != expected_entry)
		return
	var/datum/stashed_loadout_item/loadout_entry = istype(entry, /datum/stashed_loadout_item) ? entry : null
	var/path2item = loadout_entry ? loadout_entry.selection.path : entry
	if(!ispath(path2item, /obj/item))
		return
	special_items -= item
	var/obj/item/I = new path2item(user.loc)
	forfeit_spawn_triumph_refund("You retrieve an item from your stash. Your character-creation triumph cost is now final.")
	if(QDELETED(I))
		return

	var/datum/loadout_item/loadout_datum = loadout_entry?.selection
	if(!loadout_datum && user.client?.prefs)
		// Keep the existing path-based handling for ordinary stash grants.
		for(var/i in 1 to LOADOUT_SLOT_COUNT)
			var/slot = i == 1 ? "loadout" : "loadout[i]"
			var/datum/loadout_item/candidate = user.client.prefs.vars[slot]
			if(candidate?.path == path2item)
				loadout_datum = candidate
				break

	// Apply modifications for loadout items (unless keep_loadout_stats is TRUE)
	if(loadout_datum && !loadout_datum.keep_loadout_stats)
		// Mark as loadout item to prevent crafting usage
		I.loadout_item = TRUE

		if(loadout_datum.sort_category == "Armor")
			if(I.desc)
				I.desc += " The overall look and feel of the item suggests this may be a mere reproduction."
			else
				I.desc = "The overall look and feel of the item suggests this may be a mere reproduction."

		// Set sellprice to 0
		I.sellprice = 0

		// Make items smelt to ash instead of original materials
		I.smeltresult = /obj/item/ash

		// Only apply armor modifications to items that actually have armor values
		// Check if this is clothing with any armor protection
		if(istype(I, /obj/item/clothing))
			var/obj/item/clothing/C = I
			var/has_armor = FALSE

			// Check if the item has any non-zero armor values by checking the datum properties directly
			if(C.armor && istype(C.armor, /datum/armor))
				if(C.armor.blunt > 0 || C.armor.slash > 0 || C.armor.stab > 0 || C.armor.piercing > 0 || C.armor.fire > 0 || C.armor.acid > 0)
					has_armor = TRUE

			// Only modify items that actually have armor protection
			if(has_armor)
				C.prevent_crits = length(C.prevent_crits) ? (C.prevent_crits & list(BCLASS_CUT, BCLASS_BLUNT)) : null
				// Set armor class to LIGHT for all loadout armor
				if(C.armor_class != ARMOR_CLASS_NONE)
					C.armor_class = ARMOR_CLASS_LIGHT
				// Apply ARMOR_MIND_PROTECTION with slight randomization (±10%)
				var/list/_baseArmor = ARMOR_MIND_PROTECTION
				var/_percent = rand(-10, 10)
				var/_scale = 1 + (_percent / 100)
				var/_ab = round(_baseArmor["blunt"] * _scale)
				var/_asl = round(_baseArmor["slash"] * _scale)
				var/_ast = round(_baseArmor["stab"] * _scale)
				var/_ap = round(_baseArmor["piercing"] * _scale)
				var/_af = round(_baseArmor["fire"] * _scale)
				var/_aa = round(_baseArmor["acid"] * _scale)
				C.armor = getArmor(_ab, _asl, _ast, _ap, _af, _aa, 0)
				// Randomize max integrity around light base by ±10% and ensure full integrity
				var/_base_int = ARMOR_INT_CHEST_LIGHT_BASE
				var/_variance = round(_base_int * 0.1)
				C.max_integrity = _base_int + rand(-_variance, _variance)
				C.obj_integrity = C.max_integrity

		// Reduce item force unless this loadout option preserves it.
		if(!loadout_datum.keep_loadout_weapon_stats && I.force > 0)
			I.force = round(I.force * 0.7)
		// Ensure non-clothing loadout items start at full integrity as well
		I.obj_integrity = I.max_integrity

		// Halve base weapon defense for other reproductions.
		if(!loadout_datum.keep_loadout_weapon_stats && I.wdefense > 0)
			I.wdefense = round(I.wdefense * 0.5)

	if(loadout_entry)
		apply_loadout_palette(I, loadout_entry.palette)
	else
		// Older and non-loadout stash entries have no saved palette.
		var/dye = user.client?.prefs.resolve_loadout_to_color(path2item)
		if(dye)
			apply_loadout_palette(I, list("Primary" = dye))

	// Apply custom name if set
	var/custom_name = loadout_entry ? loadout_entry.custom_name : user.client?.prefs.resolve_loadout_to_name(path2item)
	if (custom_name)
		I.original_name = I.name // Store original name before renaming
		I.name = custom_name // Resolved and escaped by the shared loadout formatter.
		// Log to game log
		log_game("[key_name(user)] retrieved loadout item with custom name: '[custom_name]' (original: '[I.original_name]')")
	// Apply custom description if set
	var/custom_desc = loadout_entry ? loadout_entry.custom_desc : user.client?.prefs.resolve_loadout_to_desc(path2item)
	if (custom_desc)
		I.desc = custom_desc // Same safe markup as the customization preview.
		I.loadout_desc_html = I.desc

	if(put_in_hands)
		user.put_in_hands(I)
	return I

/datum/mind/proc/load_curses()
	if(!key)
		return
	load_curses_into_mind(src, key)
	if(current)
		apply_curses_to_mob(current, src)

/datum/mind/proc/check_curse_trigger(trigger_name)
	if(!curses || !curses.len)
		return

	for(var/curse_name in curses)
		var/datum/modular_curse/C = curses[curse_name]
		if(C)
			C.check_trigger(trigger_name)
