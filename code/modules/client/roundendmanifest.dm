/client/proc/view_rogue_manifest()
	var/dat
	dat += "<h3>Round ID: [GLOB.rogue_round_id]</h1>"
	for(var/X in GLOB.character_list)
		dat += "[GLOB.character_list[X]]"

	var/datum/browser/popup = new(src, "actors", "<center>Inhabitants of the Realm</center>", 387, 420)
	popup.set_content(dat)
	popup.open(FALSE)

/client/proc/view_actors_manifest()
	var/dat
	for(var/department in GLOB.actors_list)
		var/list/actors_under_department = GLOB.actors_list[department] // Used purely for a len check.
		if(actors_under_department.len)
			dat += "<h2><font color='[JCOLOR_BY_DEPARTMENT[department]]'>[department]</font></h2><hr>"
			for(var/X in GLOB.actors_list[department]) // Woe be the key value pair WITH another kv inside!!! Mwahahaha
				dat += "[GLOB.actors_list[department][X]]"

	var/datum/browser/popup = new(src, "actors", "<center>This Story's Actors</center>", 387, 420)
	popup.set_content(dat)
	popup.open(FALSE)

/// Wolves have a separate profile. Temporary disguises share the original listing.
/mob/living/carbon/human/proc/roleplay_board_owner()
	if(istype(src, /mob/living/carbon/human/species/werewolf))
		return src
	return get_shapeshift_owner()

/// Return text and tags together so cancelling never changes either field.
/proc/prompt_roleplay_ad(mob/user, message, title, current_text, mask)
	if(!user?.client)
		return
	var/text
	if(user.client.prefs.tgui_pref)
		var/datum/tgui_input_text/roleplay_ad/editor = new(user, message, title, current_text, MAX_MESSAGE_LEN, TRUE, FALSE, 0, GLOB.tgui_always_state, TRUE)
		editor.tags = mask
		editor.ui_interact(user)
		editor.wait()
		if(QDELETED(editor))
			return
		text = editor.entry
		mask = editor.tags
		qdel(editor)
	else
		text = input(user, message, title, current_text) as message|null
		if(istext(text) && length(trim(text)))
			mask = prompt_native_roleplay_tags(user, title, mask)
	if(!istext(text) || isnull(mask))
		return
	text = copytext_char(text, 1, MAX_MESSAGE_LEN + 1)
	if(!length(trim(text)))
		return list("text" = null, "tags" = 0)
	return list("text" = text, "tags" = valid_roleplay_tags(mask))

/proc/prompt_native_roleplay_tags(mob/user, title, mask)
	var/list/labels = roleplay_tag_labels()
	while(user?.client)
		var/list/options = list("Save")
		for(var/i in 1 to length(labels))
			options += "[mask & (1 << (i - 1)) ? "✓ " : ""][labels[i]]"
		var/choice = input(user, "Toggle optional tags, then choose Save.", title) as null|anything in options
		if(isnull(choice))
			return
		if(choice == "Save")
			return mask
		var/index = options.Find(choice)
		if(index > 1)
			mask ^= 1 << (index - 2)

/datum/tgui_input_text/roleplay_ad
	var/tags = 0

/datum/tgui_input_text/roleplay_ad/ui_static_data(mob/user)
	. = ..()
	.["roleplay_tags"] = roleplay_tag_labels()
	.["selected_tags"] = tags

/datum/tgui_input_text/roleplay_ad/ui_act(action, list/params, datum/tgui/ui)
	if(closed)
		return TRUE
	. = ..()
	if(action == "submit" && istext(entry))
		tags = valid_roleplay_tags(params["tags"])

/client/proc/view_roleplay_ads()
	if(prefs?.mark_character_sheet_feature_seen("roleplay_ad"))
		prefs.refresh_character_sheet_if_open(mob)
	var/mob/living/carbon/human/character = mob
	var/mob/living/carbon/human/owner
	if(ishuman(character))
		owner = character.roleplay_board_owner()
	var/datum/browser/popup = new(src, "roleplay_board", "Roleplay Board", 750, 600)
	popup.add_head_content({"
		<style>
		.rp-board { padding: 10px; color: #e2cfc2; }
		.rp-board p { margin: 0 0 12px; }
		.rp-board .rp-actions { margin-bottom: 16px; }
		.rp-board .rp-button { display: inline-block; margin: 0 7px 0 0; padding: 4px 12px; border: 1px solid #8e6753; background: #30231f; color: #efddcb; }
		.rp-board .rp-primary { border-color: #c69d60; background: #543922; color: #ffe5b2; }
		.rp-board .rp-button:hover, .rp-board .rp-button:focus { background: #664634; color: #fff0d5; }
		.rp-board .rp-ad { display: flex; align-items: flex-start; margin-bottom: 8px; padding: 9px 12px; border: 1px solid #75554e; border-left: 3px solid #b18a57; background: #211817; overflow-wrap: break-word; word-wrap: break-word; }
		.rp-board .rp-portrait { flex: none; align-self: center; width: 96px; height: 48px; margin-right: 4px; image-rendering: pixelated; }
		.rp-board .rp-copy { flex: 1; min-width: 0; }
		.rp-board .rp-heading { display: flex; flex-wrap: wrap; align-items: center; margin-bottom: 5px; }
		.rp-board .rp-name { display: inline-block; min-width: 0; margin: 0 10px 0 0; padding: 0; border: 0; background: transparent; color: #f2cc88; font-weight: bold; text-decoration: underline; }
		.rp-board .rp-examine { padding: 1px 8px; }
		.rp-board .rp-description { font-family: Verdana, sans-serif; font-size: 13px; line-height: 1.55; }
		.rp-board .rp-tag { display: inline-block; margin: 5px 5px 0 0; padding: 1px 6px; font: 11px/1.4 Verdana, sans-serif; border: 1px solid; border-radius: 3px; white-space: nowrap; }
		.rp-board .rp-pvp { color: #fff0eb; border-color: #ff6257; background: #911a1a; }
		.rp-board .rp-pve { color: #a2f3ac; border-color: #509b61; background: #173e25; }
		.rp-board .rp-dynamic { color: #dfb6fb; border-color: #79558d; background: #332339; }
		.rp-board .rp-position { color: #aacffa; border-color: #48688a; background: #1d2939; }
		.rp-board .rp-preference { color: #ffadb9; border-color: #934654; background: #401e27; }
		</style>
	"})
	popup.set_content(roleplay_board_content(!!owner, owner || isnewplayer(mob)))
	popup.open(FALSE)

/proc/roleplay_board_content(can_edit, can_save)
	var/list/content = list("<div class='rp-board'>", "<p>Browse this round's ads. Click a character's name or <b>View Examine</b> to learn more about them.</p>", "<div class='rp-actions'>")
	if(can_edit)
		content += "<a class='rp-button rp-primary' href='?_src_=roleplay_board;action=edit'>Set temporary ad</a>"
	else if(can_save)
		content += "<span class='rp-button' style='opacity:0.55' title='Join the round to post a temporary ad.'>Set temporary ad</span>"
	if(can_save)
		content += "<a class='rp-button' href='?_src_=roleplay_board;action=permanent'>Set permanent ad</a>"
	content += "<a class='rp-button' href='?_src_=roleplay_board;action=refresh'>Refresh</a></div>"
	if(can_edit)
		content += "<p>Tell people where to find you, what you're up to, how they can join in, or what kind of roleplay you're looking for.</p>"
	else if(can_save)
		content += "<p>Join the round to post a temporary ad. A permanent ad posts automatically when your selected character spawns.</p>"
	if(length(GLOB.roleplay_ads))
		for(var/mob_id in GLOB.roleplay_ads)
			var/list/ad = GLOB.roleplay_ads[mob_id]
			content += "<div class='rp-ad'>[ad["portrait"]][ad["content"]]</div>"
	else
		content += "<div class='rp-ad'>No roleplay ads are currently listed.</div>"
	content += "</div>"
	return content.Join()

/// Saved bit positions follow this order. Append new options at the end.
/proc/roleplay_tag_labels()
	var/static/list/labels = list("PvP", "PvE", "Dom", "Sub", "Switch", "Top", "Bottom", "Versatile", "Noncon", "No-Esc")
	return labels

/proc/valid_roleplay_tags(mask)
	if(!isnum(mask) || mask < 0 || mask >= (1 << length(roleplay_tag_labels())) || mask != round(mask))
		return 0
	return mask

/proc/read_roleplay_tags(savefile/file, key, ad_text)
	if(!length(ad_text))
		return 0
	var/mask
	file[key] >> mask
	return valid_roleplay_tags(mask)

/proc/roleplay_tag_html(mask)
	if(!mask)
		return ""
	var/static/list/styles = list("pvp", "pve", "dynamic", "dynamic", "dynamic", "position", "position", "position", "preference", "preference")
	var/list/labels = roleplay_tag_labels()
	var/list/badges = list()
	for(var/i in 1 to length(labels))
		if(mask & (1 << (i - 1)))
			badges += "<span class='rp-tag rp-[styles[i]]'>[labels[i]]</span>"
	return badges.Join()

/// Shared formatting keeps saved and manually posted ads linked to the same examine panel.
/mob/living/carbon/human/proc/publish_roleplay_ad(notify_viewers = TRUE)
	if(!length(roleplay_ad))
		LAZYREMOVE(GLOB.roleplay_ads, mobid)
		return
	var/ad_text = replacetext(html_encode(roleplay_ad), "\n", "<br>")
	var/character_name = html_encode(real_name)
	var/examine_href = "?src=[REF(src)];task=view_headshot"
	var/card = {"<div class='rp-copy'>
		<div class='rp-heading'>
			<a class='rp-name' href='[examine_href]'>[character_name]</a>
			<a class='rp-button rp-examine' href='[examine_href]' aria-label='View Examine for [character_name]'>View Examine</a>
		</div>
		<div class='rp-description'>[ad_text]</div>[roleplay_tag_html(roleplay_ad_tags)]
	</div>"}
	var/list/ad = list("name" = real_name, "content" = card)
	LAZYSET(GLOB.roleplay_ads, mobid, ad)
	update_roleplay_ad_portrait()
	if(notify_viewers)
		var/mob/living/carbon/human/actor = get_shapeshift_actor()
		var/notice = "<span class='notice' style='font-size: 90%;'>[character_name] has set a <a href='?_src_=roleplay_board;action=refresh'>roleplay ad</a>.</span>"
		for(var/client/advertisee in GLOB.clients)
			if(advertisee == actor?.client || !(advertisee.prefs.toggles & ROLEPLAY_ADS))
				continue
			to_chat(advertisee, notice)

/// Ads can post before credits finish. Update just the portrait, without reposting a removed ad or notifying viewers.
/mob/living/carbon/human/proc/update_roleplay_ad_portrait()
	var/list/ad = GLOB.roleplay_ads?[mobid]
	if(!ad || ad["name"] != real_name)
		return
	// A mind can move between bodies with separate listings, including a werewolf's two forms.
	var/mob/living/carbon/human/actor = get_shapeshift_actor()
	if(!actor?.mind)
		return
	var/list/credit = GLOB.credits_icons[REF(actor.mind)]
	if(!credit || credit["mob_id"] != mobid || credit["name"] != real_name)
		return
	if(isnull(credit["board_portrait"]))
		var/icon/headshot = SScrediticons.portrait_from_credit(credit, crop_to_upper_half = TRUE)
		var/encoded = realm_headshot_has_pixels(headshot) ? icon2base64(headshot) : null
		credit["board_portrait"] = encoded ? "<img class='rp-portrait' src='data:image/png;base64,[encoded]' alt=''>" : ""
	ad["portrait"] = credit["board_portrait"]
