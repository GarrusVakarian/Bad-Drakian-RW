/datum/keybinding/client/communication
	category = CATEGORY_COMMUNICATION

/datum/keybinding/client/communication/say
	hotkey_keys = list("T")
	name = "Say"
	full_name = "Say"
	clientside = "say_typing_indicator"

/datum/keybinding/client/communication/say/down(client/user)
	var/mob/M = user.mob
	M.say_typing_indicator()
	return TRUE

/datum/keybinding/client/communication/me
	hotkey_keys = list("M")
	name = "Me"
	full_name = "Me (emote)"
	clientside = "me_typing_indicator"

/datum/keybinding/client/communication/me/down(client/user)
	var/mob/M = user.mob
	M.me_typing_indicator()
	return TRUE

/datum/keybinding/client/communication/say_second_voice
	hotkey_keys = list()
	name = "Say (Second Voice)"
	full_name = "Say (Second Voice)"
	clientside = "say_second_voice_indicator"

/datum/keybinding/client/communication/say_second_voice/down(client/user)
	user.mob.say_second_voice_typing_indicator()
	return TRUE

/datum/keybinding/client/communication/me_second_voice
	hotkey_keys = list()
	name = "Me (Second Voice)"
	full_name = "Me (Second Voice emote)"
	clientside = "me_second_voice_indicator"

/datum/keybinding/client/communication/me_second_voice/down(client/user)
	user.mob.me_second_voice_typing_indicator()
	return TRUE

/datum/keybinding/client/communication/me_big
	hotkey_keys = list(",")
	name = "Me (big)"
	full_name = "Me (big emote)"
	clientside = "me_big_verb_indicator"

/datum/keybinding/client/communication/me_big/down(client/user)
	var/mob/M = user.mob
	M.me_big_verb_indicator()
	return TRUE

/datum/keybinding/client/communication/subtle
	hotkey_keys = list()
	name = "Subtle"
	full_name = "Subtle (emote)"

/datum/keybinding/client/communication/subtle/down(client/user)
	var/mob/M = user.mob
	M.subtle_verb()
	return TRUE

/datum/keybinding/client/communication/subtle_big
	hotkey_keys = list()
	name = "Subtle (big)"
	full_name = "Subtle (big emote)"

/datum/keybinding/client/communication/subtle_big/down(client/user)
	var/mob/M = user.mob
	M.subtle_big_verb()
	return TRUE
