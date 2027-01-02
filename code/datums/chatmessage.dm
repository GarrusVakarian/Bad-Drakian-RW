#define CHAT_MESSAGE_SPAWN_TIME		0.1 SECONDS
#define CHAT_MESSAGE_LIFESPAN		5 SECONDS
#define CHAT_MESSAGE_EOL_FADE		0.7 SECONDS
#define CHAT_MESSAGE_EXP_DECAY		0.7 // Messages decay at pow(factor, idx in stack)
#define CHAT_MESSAGE_HEIGHT_DECAY	0.9 // Increase message decay based on the height of the message
#define CHAT_MESSAGE_APPROX_LHEIGHT	11 // Approximate height in pixels of an 'average' line, used for height decay
#define CHAT_MESSAGE_WIDTH			96 // pixels
//#define WXH_TO_HEIGHT(x)			text2num(copytext((x), findtextEx((x), "x") + 1)) // thanks lummox
#define WXH_TO_HEIGHT(measurement, return_var) \
	do { \
		var/_measurement = measurement; \
		return_var = text2num(copytext(_measurement, findtextEx(_measurement, "x") + 1)); \
	} while(FALSE);
#define LAZYREMOVEASSOC(L, K, V) if(L) { if(L[K]) { L[K] -= V; if(!length(L[K])) L -= K; } if(!length(L)) L = null; }
#define LAZYADDASSOC(L, K, V) if(!L) { L = list(); } L[K] += list(V);

/client/var/list/runechat_height_limits = list()
/client/var/runechat_sequence = 0

/mob
	/// Active messages shown over this speaker, across the clients who can see them.
	var/list/datum/chatmessage/active_runechat_messages

/**
 * # Chat Message Overlay
 *
 * Datum for generating a message overlay on the map
 */
/datum/chatmessage
	/// The visual element of the chat messsage
	var/image/message
	/// The speaker used for message replacement, even if the image follows a temporary sprite.
	var/atom/message_loc
	/// Restore the usual height when a speaker leaves a shared container.
	var/base_pixel_y
	/// The client who heard this message
	var/client/owned_by
	var/sequence
	/// Contains the scheduled destruction time
	var/scheduled_destruction
	/// Contains the approximate amount of lines for height decay
	var/approx_lines
	/// Callback to finish_image_generation passed to SSrunechat
	var/datum/callback/finish_callback

/**
 * Constructs a chat message overlay
 *
 * Arguments:
 * * text - The text content of the overlay
 * * target - The target atom to display the overlay at
 * * owner - The mob that owns this overlay, only this mob will be able to view it
 * * extra_classes - Extra classes to apply to the span that holds the text
 * * lifespan - The lifespan of the message in deciseconds
 */
/datum/chatmessage/New(text, atom/target, mob/owner, list/extra_classes = list(), lifespan = CHAT_MESSAGE_LIFESPAN, voice_color)
	. = ..()
	if(!text && !target && !owner)
		return
	if (!istype(target))
		CRASH("Invalid target given for chatmessage")
	if(QDELETED(owner) || !istype(owner) || !owner.client)
		stack_trace("/datum/chatmessage created with [isnull(owner) ? "null" : "invalid"] mob owner")
		qdel(src)
		return
	INVOKE_ASYNC(src, PROC_REF(generate_image), text, target, owner, extra_classes, lifespan, voice_color)

/datum/chatmessage/Destroy()
	if(ismob(message_loc))
		var/mob/speaker = message_loc
		speaker.active_runechat_messages?.Remove(src)
		if(!length(speaker.active_runechat_messages))
			speaker.active_runechat_messages = null
	if (owned_by)
		if (owned_by.seen_messages)
			LAZYREMOVEASSOC(owned_by.seen_messages, message_loc, src)
		owned_by.images.Remove(message)

	if (finish_callback)
		SSrunechat.message_queue -= finish_callback
		finish_callback = null

	owned_by = null
	message_loc = null
	message = null
	return ..()

/**
 * Calls qdel on the chatmessage when its parent is deleted, used to register qdel signal
 */
/datum/chatmessage/proc/on_parent_qdel()
	qdel(src)

/// Shorten maptext by visible characters while keeping entities and formatting intact.
/datum/chatmessage/proc/clip_text(text, max_length)
	max_length = round(max_length)
	if(length_char(text) <= max_length)
		return text
	if(!findtextEx(text, "<") && !findtextEx(text, "&"))
		return copytext_char(text, 1, max_length + 1) + "..."

	// Scan whole tags (including quoted attributes) and entities before counting text.
	var/static/regex/markup = new(@"&(?:#[0-9]+|#[xX][0-9a-fA-F]+|[A-Za-z][A-Za-z0-9]*);|<(/?)([A-Za-z][A-Za-z0-9]*)(?=[\s/>])(?:[^<>\x22']|\x22[^\x22]*\x22|'[^']*')*>")
	var/static/list/standalone_tags = list("br", "hr", "img", "wbr")
	var/list/open_tags
	var/start = 1
	var/token_start
	var/cutoff

	while((token_start = markup.Find(text, start)))
		var/plain_text = copytext(text, start, token_start)
		var/plain_length = length_char(plain_text)
		if(plain_length > max_length)
			if(!cutoff)
				cutoff = start + length(copytext_char(plain_text, 1, max_length + 1))
			break
		max_length -= plain_length
		if(!max_length && !cutoff)
			cutoff = token_start

		var/token = markup.match
		var/token_end = token_start + length(token)
		var/tag = copytext(token, 1, 2) == "<" ? LOWER_TEXT(markup.group[2]) : null
		if(!tag || (tag in standalone_tags))
			// An entity, line break or image occupies one position in the visible text.
			if(!max_length)
				break
			max_length--
			if(!max_length)
				cutoff = token_end
		else if(max_length)
			if(markup.group[1] == "/")
				for(var/index = length(open_tags); index > 0; index--)
					if(open_tags[index] == tag)
						open_tags.Cut(index, index + 1)
						break
			else if(copytext(token, -2) != "/>")
				LAZYADD(open_tags, tag)
		start = token_end

	if(!token_start)
		var/tail = copytext(text, start)
		if(length_char(tail) <= max_length)
			return text
		if(!cutoff)
			cutoff = start + length(copytext_char(tail, 1, max_length + 1))

	var/clipped = copytext(text, 1, cutoff) + "..."
	for(var/index = length(open_tags); index > 0; index--)
		clipped += "</[open_tags[index]]>"
	return clipped

/**
 * Generates a chat message image representation
 *
 * Arguments:
 * * text - The text content of the overlay
 * * target - The target atom to display the overlay at
 * * owner - The mob that owns this overlay, only this mob will be able to view it
 * * extra_classes - Extra classes to apply to the span that holds the text
 * * lifespan - The lifespan of the message in deciseconds
 */
/datum/chatmessage/proc/generate_image(text, atom/target, mob/owner, list/extra_classes, lifespan, voice_color)
	// Register client who owns this message
	owned_by = owner.client
	sequence = ++owned_by.runechat_sequence
	RegisterSignal(owned_by, COMSIG_QDELETING, PROC_REF(on_parent_qdel))

	// Clip message
	text = clip_text(text, owned_by.prefs.max_chat_length)
	var/line_limit = owned_by.prefs.max_chat_lines

	// Calculate target color if not already present
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		if(H.voice_color && (target.chat_color != H.voice_color))
			target.chat_color = "#[H.voice_color]"
			target.chat_color_darkened = target.chat_color
			target.chat_color_name = target.name
	if(!target.chat_color)
		target.chat_color = colorize_string(target.name)
		target.chat_color_darkened = colorize_string(target.name, 0.85, 0.85)
		target.chat_color_name = target.name
	if(target.voicecolor_override)
		target.chat_color = "#[target.voicecolor_override]"
		target.chat_color_darkened = target.chat_color

	// Get rid of any URL schemes that might cause BYOND to automatically wrap something in an anchor tag
	var/static/regex/url_scheme = new(@"[A-Za-z][A-Za-z0-9+-\.]*:\/\/", "g")
	text = replacetext(text, url_scheme, "")

	// Reject whitespace
	var/static/regex/whitespace = new(@"^\s*$")
	if (whitespace.Find(text))
		qdel(src)
		return

	// Non mobs speakers can be small
	if (!ismob(target))
		extra_classes |= "small"

	// Append radio icon if from a virtual speaker
	if (extra_classes.Find("virtual-speaker"))
		var/image/r_icon = image('icons/UI_Icons/chat/chat_icons.dmi', icon_state = "radio")
		text =  "\icon[r_icon]&nbsp;" + text

	// We dim italicized text to make it more distinguishable from regular text
	var/tgt_color = extra_classes.Find("italics") ? target.chat_color_darkened : target.chat_color

	if(voice_color && !target.voicecolor_override)
		tgt_color = "#[voice_color]"

	var/font_size = 8
	if(extra_classes.Find("emote"))
		font_size = 7
		tgt_color = "#adadad"

	// Construct text for measurement and display.
	var/span_start = "<span class='center maptext [extra_classes.Join(" ")]' style='color: [tgt_color]; font-size:[font_size]pt; font-family:\"Pterra\"; text-shadow:0 0 5px #000,0 0 5px #000,0 0 5px #000,0 0 5px #000; vertical-align:top; text-overflow:ellipsis;'>"
	var/complete_text = "[span_start][text]</span>"

	var/mheight
	WXH_TO_HEIGHT(owned_by.MeasureText(complete_text, null, CHAT_MESSAGE_WIDTH), mheight)
	if(!owned_by)
		return
	// Measure whole rows with the same styling so both wraps and explicit breaks count.
	var/height_key = "[font_size]-[line_limit]"
	var/height_limit = owned_by.runechat_height_limits[height_key]
	if(!height_limit)
		var/sample_lines = "M" + repeat_string(line_limit - 1, "\nM")
		WXH_TO_HEIGHT(owned_by.MeasureText("[span_start][sample_lines]</span>", null, CHAT_MESSAGE_WIDTH), height_limit)
		if(!owned_by || !height_limit)
			return qdel(src)
		owned_by.runechat_height_limits[height_key] = height_limit
	mheight = min(mheight, height_limit)
	if(!VERB_SHOULD_YIELD)
		return finish_image_generation(mheight, target, owner, complete_text, lifespan)
	finish_callback = CALLBACK(src, PROC_REF(finish_image_generation), mheight, target, owner, complete_text, lifespan)
	SSrunechat.message_queue += finish_callback
	return



/datum/chatmessage/proc/finish_image_generation(mheight, atom/target, mob/owner, complete_text, lifespan)
	finish_callback = null
	if(!owned_by || QDELETED(owned_by))
		return qdel(src)
	if(!target || QDELETED(target))
		return qdel(src)
	approx_lines = max(1, mheight / CHAT_MESSAGE_APPROX_LHEIGHT)
	message_loc = target
	// The first measurement for a font can finish after a newer message.
	for(var/datum/chatmessage/previous as anything in owned_by.seen_messages?[message_loc])
		if(previous.sequence > sequence)
			return qdel(src)
		qdel(previous)

	build_image(owner, complete_text, mheight)

	// View the message
	LAZYADDASSOC(owned_by.seen_messages, message_loc, src)
	owned_by.images |= message
	animate(message, alpha = 150, time = CHAT_MESSAGE_SPAWN_TIME)

	// Prepare for destruction
	scheduled_destruction = world.time + (lifespan - CHAT_MESSAGE_EOL_FADE)
	addtimer(CALLBACK(src, PROC_REF(end_of_life)), lifespan - CHAT_MESSAGE_EOL_FADE, TIMER_UNIQUE|TIMER_OVERRIDE, SSrunechat)

/datum/chatmessage/proc/build_image(mob/owner, complete_text, mheight)
	var/atom/anchor = message_loc
	if(ismob(message_loc))
		var/mob/speaker = message_loc
		if(!QDELETED(speaker.overhead_indicator_anchor))
			anchor = speaker.overhead_indicator_anchor
		LAZYADD(speaker.active_runechat_messages, src)
	message = image(loc = anchor, layer = ABOVE_HUD_LAYER)
	message.plane = ABOVE_HUD_PLANE
	message.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA | KEEP_APART
	message.alpha = 0
	var/list/indicator_offset = get_mob_indicator_offset(message_loc)
	message.pixel_x = indicator_offset[1]
	base_pixel_y = owner.bound_height * 0.95 + indicator_offset[2]
	message.maptext_width = CHAT_MESSAGE_WIDTH
	message.maptext_height = mheight
	message.maptext_x = (CHAT_MESSAGE_WIDTH - owner.bound_width) * -0.5
	message.maptext = complete_text
	position_chat_image(anchor)

/// Stack only messages that this client can see on the same shared object.
/datum/chatmessage/proc/position_chat_image(atom/anchor)
	message.loc = anchor
	message.pixel_y = base_pixel_y
	if(ismob(anchor))
		var/mob/host = anchor
		if(!host.overhead_guest_count)
			return
	else if(!istype(anchor, /obj/structure/closet) && !istype(anchor, /obj/structure/handcart))
		return
	var/next_y = base_pixel_y + message.maptext_height
	for(var/other in owned_by?.seen_messages)
		for(var/datum/chatmessage/line as anything in owned_by.seen_messages[other])
			if(line != src && line.message?.loc == anchor)
				line.message.pixel_y = next_y
				next_y += line.message.maptext_height

/**
 * Applies final animations to overlay CHAT_MESSAGE_EOL_FADE deciseconds prior to message deletion
 */
/datum/chatmessage/proc/end_of_life(fadetime = CHAT_MESSAGE_EOL_FADE)
	if(QDELETED(src))
		return
//	animate(message, alpha = 0, time = fadetime, flags = ANIMATION_PARALLEL)
//	sleep(fadetime)
//	if(QDELETED(src))
//		return
	qdel(src)

/**
 * Creates a message overlay at a defined location for a given speaker
 *
 * Arguments:
 * * speaker - The atom who is saying this message
 * * message_language - The language that the message is said in
 * * raw_message - The text content of the message
 * * spans - Additional classes to be added to the message
 * * message_mode - Bitflags relating to the mode of the message
 */
/mob/proc/create_chat_message(atom/movable/speaker, datum/language/message_language, raw_message, list/spans = list(), message_mode, voice_color)
	// Ensure the list we are using, if present, is a copy so we don't modify the list provided to us
	spans = spans ? spans.Copy() : list()
	if(SPAN_ACCENT_FONT in spans)
		spans = handle_language_spans(spans)

	// Check for virtual speakers (aka hearing a message through a radio)
	var/atom/movable/originalSpeaker = speaker
	if (istype(speaker, /atom/movable/virtualspeaker))
		var/atom/movable/virtualspeaker/v = speaker
		speaker = v.source
		spans |= "virtual-speaker"

	// Ignore virtual speaker (most often radio messages) from ourself
	if (originalSpeaker != src && speaker == src)
		return

	var/text
	if(spans.Find("emote"))
		text = raw_message
	else
		text = lang_treat(speaker, message_language, raw_message, spans, null, TRUE)

	// Display visual above source
	new /datum/chatmessage(text, speaker, src, spans, voice_color = voice_color)


// Tweak these defines to change the available color ranges
#define CM_COLOR_SAT_MIN	0.6
#define CM_COLOR_SAT_MAX	0.7
#define CM_COLOR_LUM_MIN	0.65
#define CM_COLOR_LUM_MAX	0.75

/**
 * Gets a color for a name, will return the same color for a given string consistently within a round.atom
 *
 * Note that this proc aims to produce pastel-ish colors using the HSL colorspace. These seem to be favorable for displaying on the map.
 *
 * Arguments:
 * * name - The name to generate a color for
 * * sat_shift - A value between 0 and 1 that will be multiplied against the saturation
 * * lum_shift - A value between 0 and 1 that will be multiplied against the luminescence
 */
/datum/chatmessage/proc/colorize_string(name, sat_shift = 1, lum_shift = 1)
	// seed to help randomness
	var/static/rseed = rand(1,26)

	// get hsl using the selected 6 characters of the md5 hash
	var/hash = copytext(md5(name + GLOB.round_id), rseed, rseed + 6)
	var/h = hex2num(copytext(hash, 1, 3)) * (360 / 255)
	var/s = (hex2num(copytext(hash, 3, 5)) >> 2) * ((CM_COLOR_SAT_MAX - CM_COLOR_SAT_MIN) / 63) + CM_COLOR_SAT_MIN
	var/l = (hex2num(copytext(hash, 5, 7)) >> 2) * ((CM_COLOR_LUM_MAX - CM_COLOR_LUM_MIN) / 63) + CM_COLOR_LUM_MIN

	// adjust for shifts
	s *= clamp(sat_shift, 0, 1)
	l *= clamp(lum_shift, 0, 1)

	// convert to rgb
	var/h_int = round(h/60) // mapping each section of H to 60 degree sections
	var/c = (1 - abs(2 * l - 1)) * s
	var/x = c * (1 - abs((h / 60) % 2 - 1))
	var/m = l - c * 0.5
	x = (x + m) * 255
	c = (c + m) * 255
	m *= 255
	switch(h_int)
		if(0)
			return "#[num2hex(c, 2)][num2hex(x, 2)][num2hex(m, 2)]"
		if(1)
			return "#[num2hex(x, 2)][num2hex(c, 2)][num2hex(m, 2)]"
		if(2)
			return "#[num2hex(m, 2)][num2hex(c, 2)][num2hex(x, 2)]"
		if(3)
			return "#[num2hex(m, 2)][num2hex(x, 2)][num2hex(c, 2)]"
		if(4)
			return "#[num2hex(x, 2)][num2hex(m, 2)][num2hex(c, 2)]"
		if(5)
			return "#[num2hex(c, 2)][num2hex(m, 2)][num2hex(x, 2)]"
