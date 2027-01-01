// Palette and sprite masks adapted from UristQwerty's Ratwood dragon recoloring tool.
// Channels are scale highlights, shadows, markings, then a shared horn and claw color.
/proc/default_dragon_colors() as /list
	return list("#897b6b", "#322a33", "#690b0b", "#e8d3be")

/proc/valid_dragon_color(value)
	var/static/regex/valid = regex("^#\[0-9a-fA-F\]{6}$")
	return istext(value) && length(value) == 7 && valid.Find(value)

/proc/normalize_dragon_colors(list/saved)
	var/list/colors = default_dragon_colors()
	// Earlier test palettes had a fifth color for horn shadows. Ignore that entry.
	if(!islist(saved) || (length(saved) != length(colors) && length(saved) != 5))
		return colors
	for(var/i in 1 to length(colors))
		var/value = saved[i]
		if(valid_dragon_color(value))
			colors[i] = LOWER_TEXT(value)
	return colors

// Map three original RGB samples to their chosen colors, keeping black fixed.
// Each row of weights is a row of the inverse source palette times its determinant.
/proc/dragon_color_matrix(first, second, third, list/weights, determinant)
	var/list/a = rgb2num(first)
	var/list/b = rgb2num(second)
	var/list/c = rgb2num(third)
	var/list/result = list()
	for(var/offset in list(0, 3, 6))
		for(var/channel in 1 to 3)
			result += (weights[offset+1] * a[channel] + weights[offset+2] * b[channel] + weights[offset+3] * c[channel]) / determinant
	result += list(0, 0, 0)
	return result

/datum/dragon_palette
	var/list/scales
	var/list/horns

/datum/dragon_palette/New(list/colors)
	var/static/list/scale_weights = list(-99, -176, 1779, 4805, -9728, -1637, -3860, 11408, -396)
	var/static/list/horn_weights = list(255, -53805, 21, -255, 59160, -42, 0, 0, 21)
	scales = dragon_color_matrix(colors[1], colors[2], colors[3], scale_weights, 164432)
	// Map #e8d3be to the selected color while keeping near-black and blue fixed.
	horns = dragon_color_matrix(colors[4], "#010101", "#0000ff", horn_weights, 5355)

/datum/dragon_palette/proc/frame(state, direction)
	var/icon/body = icon('icons/roguetown/mob/monster/player_dragon.dmi', state, direction)
	body.MapColors(arglist(scales))
	if(state == "dragon" || state == "dragon_dead")
		var/icon/bone = icon('icons/roguetown/mob/monster/dragon_horns_claws.dmi', state, direction)
		bone.MapColors(arglist(horns))
		body.Blend(bone, ICON_OVERLAY)
		body.Blend(icon('icons/roguetown/mob/monster/dragon_notint.dmi', state, direction), ICON_OVERLAY)
	return body

/datum/dragon_palette/proc/build_sprite()
	var/icon/sprite = icon('icons/roguetown/mob/monster/player_dragon.dmi')
	for(var/direction in GLOB.cardinals)
		sprite.Insert(frame("dragon", direction), "dragon", direction)
	// The playable Dragon uses the same art for lying down and death.
	var/icon/prone = frame("dragon_dead", SOUTH)
	sprite.Insert(prone, "dragon_dead")
	sprite.Insert(prone, "dragon_down")
	for(var/state in list("dragon_swoop", "landing"))
		sprite.Insert(frame(state, SOUTH), state)
	return sprite

/datum/preferences/form_customization/dragon
	var/list/dragon_colors
	var/list/pending_colors
	var/preview_direction = SOUTH
	var/color_revision = 0

/datum/preferences/form_customization/dragon/proc/preview_dragon(list/colors, direction, size)
	var/datum/dragon_palette/palette = new(colors)
	var/icon/preview = palette.frame("dragon", direction)
	return "<img src='data:image/png;base64,[icon2base64(preview)]' width='[size]' height='[size]' style='image-rendering:pixelated'>"

/datum/preferences/form_customization/dragon/render_appearance_preview(mob/user)
	return "<a href='byond://?src=[REF(src)];dragon_color=open'>Customize Colors</a><br>[preview_dragon(dragon_colors, SOUTH, 192)]<br>"

/datum/preferences/form_customization/dragon/Topic(href, href_list)
	var/action = href_list["dragon_color"]
	if(!action)
		return ..()
	var/mob/user = usr
	if(!owns_customization(user))
		return
	if(action == "open")
		pending_colors = dragon_colors.Copy()
		preview_direction = SOUTH
	else
		if(!pending_colors || href_list["revision"] != "[color_revision]")
			return
		switch(action)
			if("left", "right")
				preview_direction = turn(preview_direction, action == "left" ? -90 : 90)
			if("reset_all")
				pending_colors = default_dragon_colors()
			if("pick", "hex", "reset")
				var/index = text2num(href_list["channel"] || "")
				if(!isnum(index) || index < 1 || index > length(pending_colors) || index != round(index))
					return
				if(action == "reset")
					var/list/defaults = default_dragon_colors()
					pending_colors[index] = defaults[index]
				else
					var/revision = color_revision
					var/color
					if(action == "hex")
						color = tgui_input_text(user, "Enter a six-digit hex color.", "Dragon Color Customization", pending_colors[index], 7)
					else
						color = color_pick_sanitized(user, "Choose a color.", "Dragon Color Customization", pending_colors[index], min_tag = 0)
					if(!color || !owns_customization(user) || revision != color_revision || !pending_colors)
						return
					color = format_hex_color(color)
					if(!valid_dragon_color(color))
						to_chat(user, span_warning("Enter a six-digit color like #897B6B."))
						return
					pending_colors[index] = LOWER_TEXT(color)
			if("apply", "cancel")
				if(action == "apply")
					var/list/previous = dragon_colors
					dragon_colors = pending_colors
					if(!save_character())
						dragon_colors = previous
						to_chat(user, span_warning("Could not save Dragon colors."))
						return
				pending_colors = null
				user << browse(null, "window=dragon_colors")
				show_champion_form(user)
				return
			else
				return
	color_revision++
	show_dragon_colors(user)

/datum/preferences/form_customization/dragon/proc/show_dragon_colors(mob/user)
	var/link = "byond://?src=[REF(src)];revision=[color_revision];dragon_color="
	var/static/list/labels = list("Highlights", "Shadows", "Markings", "Color")
	var/list/page = list(
		"<div class='stage'>[preview_dragon(pending_colors, preview_direction, 288)]</div>",
		"<div class='nav'><a href='[link]left'>&#9664;</a><span>[capitalize(dir2text(preview_direction))]</span><a href='[link]right'>&#9654;</a></div>",
	)
	for(var/i in 1 to length(labels))
		if(i == 1 || i == 4)
			page += "<h2>[i == 1 ? "Scales" : "Horns and Claws"]</h2>"
		var/pick = "[link]pick;channel=[i]"
		page += "<div class='row'><span>[labels[i]]</span><a class='swatch' style='background:[pending_colors[i]]' href='[pick]'></a><a class='hex' title='Enter a hex color' href='[link]hex;channel=[i]'>[uppertext(pending_colors[i])]</a><a href='[pick]'>Change Color</a><a href='[link]reset;channel=[i]'>Reset</a></div>"
	page += "<div class='foot'><a href='[link]reset_all'>Reset All</a><a class='apply' href='[link]apply'>Apply</a><a href='[link]cancel'>Cancel</a></div>"
	var/datum/browser/menu = new(user, "dragon_colors", "Dragon Color Customization", 500, 648)
	menu.add_head_content({"
		<style>
		.uiWrapper .uiContent { padding:8px 24px }
		.stage { text-align:center; height:256px; background:radial-gradient(ellipse,#39262670,transparent 70%) }
		.stage img { transform:translateY(-48px) }
		.nav { text-align:center; position:relative }
		.nav span { display:inline-block; width:86px; vertical-align:middle }
		.uiContent .nav a { font:15px Arial!important; padding:1px 10px }
		.uiContent h2 { border-bottom:1px solid #583131; padding:9px 0 3px; margin-bottom:4px; color:#c67369 }
		.row { display:grid; grid-template-columns:1fr 36px 88px 113px 64px; align-items:center; height:32px }
		.uiContent .row a.swatch { width:29px; height:18px; border:1px solid #896969; padding:0; margin:0 }
		.uiContent .row a.hex { font:13px monospace!important; color:#ad9292; background:none; border:0; text-align:left; margin:0 }
		.uiWrapper .uiContent a { color:#c49d97; text-align:center; line-height:20px; display:inline-block; margin-left:5px; border-color:#512f2f }
		.uiWrapper .uiContent a:hover { color:#ffe6d5 }
		.foot { display:flex; justify-content:flex-end; margin-top:14px; border-top:1px solid #583131; padding-top:12px }
		.uiContent .foot a { min-width:70px; padding:3px 6px }
		.uiContent .foot a:first-child { margin:0 auto 0 0 }
		.uiContent .foot a.apply { color:#ffdfcb; background:#582020; border-color:#a45951 }
		</style>
	"})
	menu.set_content(page.Join())
	// Links target the form. Don't retain an image and a user signal for each redraw.
	menu.open(use_onclose = FALSE)
	qdel(menu)
