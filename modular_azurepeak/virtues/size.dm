// Equal steps from the original frame to twice its multiplicative bonus.
GLOBAL_LIST_INIT(frame_scales, list(
	"Large" = 1.25,
	"Huge" = 1.25 + 0.3125 / 3,
	"Towering" = 1.25 + 2 * 0.3125 / 3,
	"Colossal" = 1.5625,
))

/proc/sanitize_frame_size(value)
	return (istext(value) && (value in GLOB.frame_scales)) ? value : "Large"

// Keep a saved Giant choice when switching to Large Frame, but cap its displayed and applied size.
/proc/effective_frame_size(value, giant)
	if(!giant && (value == "Towering" || value == "Colossal"))
		return "Huge"
	return value || "Large"

/mob/living/carbon/human/proc/apply_frame_size(datum/preferences/customization, giant)
	var/scale = GLOB.frame_scales[effective_frame_size(customization?.frame_size, giant)]
	transform = transform.Scale(scale, scale)
	transform = transform.Translate(0, (scale - 1) * 16)
	update_transform()

/datum/virtue/size/giant
	name = "Giant"
	desc = "I've always been larger, stronger and hardier than the average person. I tend to lumber around a lot, and my immense size can break down frail, wooden doors."
	added_traits = list(TRAIT_BIGGUY, TRAIT_DEATHBYSNUSNU)
	incompatible_virtues = list(/datum/virtue/size/giant)
	custom_text = "Grants +1 CON and increases your sprite size. Lets you throw non-Giant characters without an aggressive grab. Incompatible with the Large Frame quirk. Click below to customize your frame."

/datum/virtue/size/giant/apply_to_human(mob/living/carbon/human/recipient, datum/preferences/customization)
	recipient.apply_frame_size(customization, TRUE)
	recipient.change_stat("constitution", 1)
