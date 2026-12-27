/datum/voicepack/werewolf/get_sound(soundin, modifiers)
	var/used
	switch(soundin)
		if("blink")
			if(modifiers == "silenced")
				return
			return 'sound/vo/blink.ogg'
		if("sniff")
			if(modifiers == "silenced")
				return
			return 'sound/vo/mobs/wwolf/sniff.ogg'
		if("superagony") // to bypass painless override, use responsibly
			used = pick('sound/vo/mobs/wwolf/painscream.ogg')
		if("aggro")
			used = pick('sound/vo/mobs/wwolf/roar.ogg')
		if("rage")
			used = pick('sound/vo/mobs/wwolf/roar.ogg')
		if("deathgurgle")
			used = pick('sound/vo/mobs/wwolf/death.ogg')
		if("firescream")
			used = pick('sound/vo/mobs/wwolf/painscream.ogg')
		if("painscream")
			used = pick('sound/vo/mobs/wwolf/painscream.ogg')
		if("agony")
			used = pick('sound/vo/mobs/wwolf/painscream.ogg')
		if("jump")
			used = pick('sound/vo/mobs/wwolf/jump (1).ogg','sound/vo/mobs/wwolf/jump (3).ogg','sound/vo/mobs/wwolf/jump (2).ogg')
		if("leap")
			used = pick('sound/vo/mobs/wwolf/jump (1).ogg','sound/vo/mobs/wwolf/jump (3).ogg','sound/vo/mobs/wwolf/jump (2).ogg')
		if("pain")
			used = pick('sound/vo/mobs/wwolf/pain (1).ogg','sound/vo/mobs/wwolf/pain (3).ogg','sound/vo/mobs/wwolf/pain (2).ogg')
		if("paincrit")
			used = pick('sound/vo/mobs/wwolf/pain (1).ogg','sound/vo/mobs/wwolf/pain (3).ogg','sound/vo/mobs/wwolf/pain (2).ogg')
		if("scream")
			used = pick('sound/vo/mobs/wwolf/howl (1).ogg','sound/vo/mobs/wwolf/howl (2).ogg')
		if("howl", "bark", "growl", "dgrowl", "whine", "dwhine")
			if(modifiers != "silenced")
				return get_canine_emote_sound(soundin)
		if("idle")
			used = pick('sound/vo/mobs/wwolf/idle (1).ogg','sound/vo/mobs/wwolf/idle (2).ogg','sound/vo/mobs/wwolf/sniff.ogg')


	return used

/// Selects a sound for a deliberate canine vocalization.
/proc/get_canine_emote_sound(key)
	switch(key)
		if("howl")
			return pick('sound/vo/mobs/wwolf/howl (1).ogg', 'sound/vo/mobs/wwolf/howl (2).ogg')
		if("bark")
			return pick('sound/vo/mobs/vw/bark (1).ogg', 'sound/vo/mobs/vw/bark (2).ogg', 'sound/vo/mobs/vw/bark (3).ogg', 'sound/vo/mobs/vw/bark (4).ogg', 'sound/vo/mobs/vw/bark (5).ogg', 'sound/vo/mobs/vw/bark (6).ogg', 'sound/vo/mobs/vw/bark (7).ogg')
		if("growl", "dgrowl")
			return pick('sound/vo/mobs/vw/dgrowl.ogg', 'sound/vo/mobs/vw/dgrowl2.ogg', 'sound/vo/mobs/vw/dgrowl3.ogg', 'sound/vo/mobs/vw/dgrowl4.ogg', 'sound/vo/mobs/vw/dgrowl5.ogg')
		if("whine")
			return 'sound/vo/mobs/vw/whine.ogg'
		if("dwhine")
			return pick('sound/vo/mobs/vw/dwhine.ogg', 'sound/vo/mobs/vw/dwhine2.ogg', 'sound/vo/mobs/vw/dwhine3.ogg', 'sound/vo/mobs/vw/dwhine4.ogg', 'sound/vo/mobs/vw/dwhine5.ogg')

/datum/voicepack/werewolf/dragon/get_sound(soundin, modifiers)
	switch(soundin)
		if("roar", "growl", "hiss", "lizhiss")
			if(modifiers != "silenced")
				return get_draconic_emote_sound(soundin)
			return
		if("howl", "bark", "dgrowl", "whine", "dwhine")
			return
	return ..()

/proc/get_draconic_emote_sound(key)
	switch(key)
		if("growl", "roar")
			return 'sound/vo/mobs/vdragon/drgnroar.ogg'
		if("hiss", "lizhiss")
			return 'sound/vo/LizardHiss.ogg'
