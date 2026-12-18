/obj/item/clothing/head/roguetown/helmet/heavy/astratan
	name = "astratan helmet"
	desc = "Gilded gold and silvered metal, the bright, vibrant colors of an Astratan crusader radiate from this blessed helmet."
	icon_state = "astratanhelm"
	item_state = "astratanhelm"
	emote_environment = 3
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDESNOUT
	block2add = FOV_BEHIND
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2

/obj/item/clothing/head/roguetown/helmet/heavy/astratan/attackby(obj/item/trim, mob/living/user, params)
	if(istype(trim, /obj/item/natural/cloth) && !get_detail_tag())
		return try_attach_ironclad_helmet_trim(trim, user)
	if(istype(trim, /obj/item/clothing/head/roguetown/veiled) && !get_altdetail_tag())
		return try_attach_ironclad_helmet_trim(trim, user, veil = TRUE)
	return ..()

/obj/item/clothing/head/roguetown/helmet/heavy/astratan/update_overlays()
	. = ..()
	. += get_ironclad_helmet_trim_overlays()

/obj/item/clothing/head/roguetown/helmet/heavy/astratan/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Use cloth to add an orle, or a nurse's veil to add a veil.")

/obj/item/clothing/head/roguetown/helmet/heavy/proc/try_attach_ironclad_helmet_trim(obj/item/trim, mob/living/user, veil = FALSE)
	var/client/original_client = user.client
	var/list/colors = veil ? GLOB.colorlist : (GLOB.colorlist + GLOB.pridelist)
	var/picked = input(user, "Choose a color.", veil ? "Veil" : "Orle") as null|anything in colors
	if(!(picked in colors) || QDELETED(src) || QDELETED(user) || QDELETED(trim) || user.client != original_client)
		return TRUE
	if(!user.Adjacent(src) || !(isturf(loc) || loc == user) || !user.is_holding(trim) || user.incapacitated())
		return TRUE
	if(veil ? get_altdetail_tag() : get_detail_tag())
		return TRUE
	if(!user.transferItemToLoc(trim, src))
		return TRUE
	if(veil)
		altdetail_color = GLOB.colorlist[picked]
		altdetail_tag = "_detailalt"
	else if(picked in GLOB.pridelist)
		detail_color = GLOB.pridelist[picked]
		detail_tag = "_detailp"
	else
		detail_color = GLOB.colorlist[picked]
		detail_tag = "_detail"
	user.visible_message(span_notice("[user] adds [trim] to [src]."))
	update_icon()
	return TRUE

/obj/item/clothing/head/roguetown/helmet/heavy/proc/get_ironclad_helmet_trim_overlays()
	. = list()
	if(get_detail_tag())
		var/mutable_appearance/trim = mutable_appearance(icon, "[icon_state][get_detail_tag()]")
		trim.appearance_flags = RESET_COLOR
		trim.color = get_detail_color()
		. += trim
	if(get_altdetail_tag())
		var/mutable_appearance/veil = mutable_appearance(icon, "[icon_state][get_altdetail_tag()]")
		veil.appearance_flags = RESET_COLOR
		veil.color = get_altdetail_color()
		. += veil

/obj/item/clothing/head/roguetown/helmet/heavy/malum
	name = "helm of malum"
	desc = "Forged in a coal-black, this helmet carries a sigiled blade upon it's visor, ever reminding it's wearer of Malum's powerful gaze."
	icon_state = "malumhelm"
	item_state = "malumhelm"
	emote_environment = 3
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDESNOUT
	block2add = FOV_BEHIND
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2


/obj/item/clothing/head/roguetown/helmet/heavy/necran
	name = "necran helmet"
	desc = "The darkest of blacks, this hooded helm is reminiscent of an executioner's head, striking fear into those who look upon it that they too may soon face the undermaiden."
	icon_state = "necranhelm"
	item_state = "necranhelm"
	emote_environment = 3
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDESNOUT
	block2add = FOV_BEHIND
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2

/obj/item/clothing/head/roguetown/helmet/heavy/pestran
	name = "pestran helmet"
	desc = "A hooded helmet worn by Her Templars, perfect for times of disease and for the heat of battle."
	icon_state = "pestranhelm"
	item_state = "pestranhelm"
	emote_environment = 3
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDESNOUT
	block2add = FOV_BEHIND
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2

/obj/item/clothing/head/roguetown/helmet/heavy/pestran/equipped(mob/living/carbon/user, slot)
	. = ..()
	if(slot == SLOT_HEAD)
		ADD_TRAIT(user, TRAIT_NOSTINK, "[type]")

/obj/item/clothing/head/roguetown/helmet/heavy/pestran/dropped(mob/living/carbon/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_NOSTINK, "[type]")

/obj/item/clothing/head/roguetown/helmet/heavy/eoran
	name = "eoran helmet"
	desc = "A visage of beauty, this helm made in soft pink and beige reminds one of the grace of Eora."
	icon_state = "eorahelm"
	item_state = "eorahelm"
	emote_environment = 3
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDESNOUT
	block2add = FOV_BEHIND
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2

/// Unused for now - Undivided rewrite pending!!
/obj/item/clothing/head/roguetown/helmet/heavy/silversallet
	name = "templar silver sallet"
	desc = "A silver-plated jousting helm, and symbol of hope worn by the Ferentian sect of the Unificationists. Those who don it have sworn to lay down their lyves for the greater good, for no cost is too great to preserve Their will."
	icon_state = "silversallet"
	item_state = "silversallet"

/obj/item/clothing/head/roguetown/helmet/heavy/silversallet/attackby(obj/item/trim, mob/living/user, params)
	if(istype(trim, /obj/item/natural/cloth) && !get_detail_tag())
		return try_attach_ironclad_helmet_trim(trim, user)
	return ..()

/obj/item/clothing/head/roguetown/helmet/heavy/silversallet/update_overlays()
	. = ..()
	. += get_ironclad_helmet_trim_overlays()

/obj/item/clothing/head/roguetown/helmet/heavy/see_alt
	name = "templar bucket helmet"
	desc = "A gold-plated bucket helm adorned with symbol of Astrata, beacon of hope worn during crusades. \
	Sacrificial Hero, fear not your enemy; it is only the first tilt."
	worn_x_dimension = 64
	worn_y_dimension = 64
	icon_state = "crusader_bucket"//Edit of a Stonekeep sprite
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/64x64/head.dmi'
	bloody_icon = 'icons/effects/blood64.dmi'
	unenchantable = TRUE
	smeltresult = null
