

/*Enchantment scrolls here. Here enchantment scroll has a component. Refer to magic_items.dm, and it's various subfolders for differant enchantment datums.
T1 Enchantments below here*/

/obj/item/enchantmentscroll
	name = "scroll of enchanting"
	desc = "A scroll imbued with an arcane enchantment. Can be used on certain items to imbue them."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "enchantment"
	var/component
	possible_item_intents = list(/datum/intent/use)
	grid_width = 64
	grid_height = 32
	dropshrink = 0.8
	obj_flags_ignore = TRUE

/obj/item/enchantmentscroll/attack_obj(obj/item/O, mob/living/user)
	if(!isitem(O) || O.unenchantable)
		to_chat(user, span_warning("You cannot enchant this item."))
		return FALSE
	var/datum/component/magic_item/M = O.GetComponent(/datum/component/magic_item, component)
	if(M)
		if(length(M.magical_effects) >= M.enchanting_capacity)
			to_chat(user, span_warning("This item is already enchanted to its full capacity."))
			return FALSE
	return TRUE

/obj/item/enchantmentscroll/basic/woodcut
	name = "enchanting scroll of woodcutting"
	desc = "Enchant a compatible axe to deal extra damage to trees and other flora."
	component = /datum/magic_item/mundane/woodcut

/obj/item/enchantmentscroll/basic/woodcut/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon/stoneaxe))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of woodcutting"
		qdel(src)
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/basic/mining
	name = "enchanting scroll of mining"
	desc = "Enchant a pick to break rocks faster. Holding it grants +1 Willpower and up to one Mining rank."
	component = /datum/magic_item/mundane/mining

/obj/item/enchantmentscroll/basic/mining/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon/pick))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of mining"
		qdel(src)
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/basic/xylix
	name = "enchanting scroll of xylix's grace"
	desc = "Wear the enchanted clothing for +1 Fortune."
	component = /datum/magic_item/mundane/xylix

/obj/item/enchantmentscroll/basic/xylix/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of xylixs grace"
		qdel(src)
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/basic/light
	name = "enchanting scroll of unyielding light"
	desc = "Doubles the light range of a torch or lamptern once per item. Light it as usual."
	component = /datum/magic_item/mundane/unyieldinglight

/obj/item/enchantmentscroll/basic/light/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(!istype(O, /obj/item/flashlight/flare/torch) || O.light_power <= 0 || O.light_outer_range <= 0)
		to_chat(user, span_notice("I can apply this scroll to a torch or lamptern that gives off light."))
		return
	var/obj/item/flashlight/flare/torch/light_source = O
	if(light_source.fuel <= 0 && !istype(light_source, /obj/item/flashlight/flare/torch/lantern/pumpkin))
		to_chat(user, span_warning("[O] is out of fuel."))
		return
	var/datum/component/magic_item/enchantments = O.GetComponent(/datum/component/magic_item)
	if(enchantments && (locate(/datum/magic_item/mundane/unyieldinglight) in enchantments.magical_effects))
		to_chat(user, span_warning("[O] already has Unyielding Light."))
		return
	to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
	var/magiceffect = new component
	O.AddComponent(/datum/component/magic_item, magiceffect)
	O.name += " of unyielding light"
	O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
	qdel(src)

/obj/item/enchantmentscroll/basic/holding
	name = "enchanting scroll of storage"
	desc = "Adds room for two columns in the storage window. Containers limited to Small items can take Normal items. The item-count and total-weight limits stay the same."
	component = /datum/magic_item/mundane/holding
	w_class = WEIGHT_CLASS_HUGE

/obj/item/enchantmentscroll/basic/holding/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O, /obj/item/storage) || istype(O, /obj/item/natural/saddle))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of storage"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/basic/revealing
	name = "enchanting scroll of revealing"
	desc = "Gives clothing or a weapon a white light. Right-click the enchanted item while holding or wearing it to turn the light on or off."
	component = /datum/magic_item/mundane/revealing

/obj/item/enchantmentscroll/basic/revealing/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(isclothing(O) || istype(O, /obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of revealing light"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/basic/fairseeming
	name = "enchanting scroll of fair seeming"
	desc = "Right-click the enchanted clothing or hand mirror while holding or wearing it. After two seconds, it washes away grime and eases sewer-related stress."
	component = /datum/magic_item/mundane/fairseeming

/obj/item/enchantmentscroll/basic/fairseeming/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(!isclothing(O) && !istype(O, /obj/item/handmirror))
		to_chat(user, span_notice("I can apply this scroll to clothing or a hand mirror."))
		return
	var/datum/magic_item/effect = new component
	O.AddComponent(/datum/component/magic_item, effect)
	O.name += " of fair seeming"
	to_chat(user, span_notice("[O] shimmers, and the scroll crumbles to dust."))
	qdel(src)

//T2 Enchantments below

/obj/item/enchantmentscroll/superior/nightvision
	name = "enchanting scroll of darkvision"
	desc = "Wear the enchanted clothing to see better in the dark."
	component = /datum/magic_item/superior/nightvision

/obj/item/enchantmentscroll/superior/nightvision/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of darkvision"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/unbreaking
	name = "enchanting scroll of unbreaking"
	desc = "Adds 50 current and maximum integrity to clothing or a compatible melee weapon."
	component = /datum/magic_item/superior/unbreaking

/obj/item/enchantmentscroll/superior/unbreaking/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing)|| istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of unbreaking"
		qdel(src)
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/featherstep
	name = "enchanting scroll of featherstep"
	desc = "Wear the enchanted shoes, ring, or psicross for +1 Speed and lighter steps while sneaking."
	component = /datum/magic_item/superior/featherstep

/obj/item/enchantmentscroll/superior/featherstep/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O, /obj/item/clothing/shoes) || istype(O, /obj/item/clothing/ring) || istype(O, /obj/item/clothing/neck/roguetown/psicross))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of featherstep"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/fireresist
	name = "enchanting scroll of fire resistance"
	desc = "Wear the enchanted clothing to avoid catching fire. Silver weakness prevents this protection."
	component = /datum/magic_item/superior/fireresist

/obj/item/enchantmentscroll/superior/fireresist/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of fire resistance"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/climbing
	name = "enchanting scroll of spider-climbing"
	desc = "Wear the enchanted clothing for up to two ranks in Climbing, capped at Legendary."
	component = /datum/magic_item/superior/climbing

/obj/item/enchantmentscroll/superior/climbing/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of spider-climbing"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/thievery
	name = "enchanting scroll of nimble fingers"
	desc = "Wear the enchanted gloves, ring, or psicross for up to two ranks in Stealing and one in Lockpicking, capped at Legendary."
	component = /datum/magic_item/superior/thievery

/obj/item/enchantmentscroll/superior/thievery/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O, /obj/item/clothing/gloves) || istype(O, /obj/item/clothing/ring) || istype(O, /obj/item/clothing/neck/roguetown/psicross))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of nimble fingers"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/trekk
	name = "enchanting scroll of longstriding"
	desc = "Wear the enchanted shoes, ring, or psicross to reduce slowdown on rough dirt."
	component = /datum/magic_item/superior/trekk

/obj/item/enchantmentscroll/superior/trekk/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O, /obj/item/clothing/shoes) || istype(O, /obj/item/clothing/ring) || istype(O, /obj/item/clothing/neck/roguetown/psicross))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of longstriding"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/superior/smithing
	name = "enchanting scroll of smithing"
	desc = "Doubles a compatible hammer’s quality, improving the effectiveness of its strikes on an anvil."
	component = /datum/magic_item/superior/smithing

/obj/item/enchantmentscroll/superior/smithing/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon/hammer))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of smithing"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

//T3 Enchantments below

/obj/item/enchantmentscroll/greater/lifesteal
	name = "enchanting scroll of lyfestealing"
	desc = "A damaging melee hit on a living foe can heal up to 25 brute, burn, or suffocation damage. This can occur once every 10 seconds."
	component = /datum/magic_item/greater/lifesteal

/obj/item/enchantmentscroll/greater/lifesteal/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of lyfestealing"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/greater/lightning
	name = "enchanting scroll of lightning"
	desc = "A damaging melee hit shocks the target and can arc to allies or foes within two tiles. This can occur once every 40 seconds."
	component = /datum/magic_item/greater/lightning

/obj/item/enchantmentscroll/greater/lightning/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of lightning"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/greater/frostveil
	name = "enchanting scroll of frostveil"
	desc = "Damaging melee hits chill your target. Worn enchanted clothing can chill a melee attacker. The chill reduces Speed by 2 for 12 seconds and can trigger once every 20 seconds."
	component = /datum/magic_item/greater/frostveil

/obj/item/enchantmentscroll/greater/frostveil/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing)|| istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of frostveil"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))
/obj/item/enchantmentscroll/greater/phoenixguard
	name = "enchanting scroll of phoenix guard"
	desc = "Worn enchanted clothing can set a melee attacker on fire. This can occur once per minute."
	component = /datum/magic_item/greater/phoenixguard

/obj/item/enchantmentscroll/greater/phoenixguard/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of phoenix guard"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/greater/woundclosing
	name = "enchanting scroll of wound closure"
	desc = "Wear the enchanted ring to cast Wound Closure on a nearby organic body part. It seals eligible wounds. Remove embedded objects other than leeches first."
	component = /datum/magic_item/greater/woundclosing

/obj/item/enchantmentscroll/greater/woundclosing/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing/ring))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of wound closure"
		qdel(src)
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/greater/returningweapon
	name = "enchanting scroll of returning weapon"
	desc = "Wear the enchanted ring, psicross, or gloves to cast Summon Weapon. Bind a compatible weapon while holding it, then cast again to recall it."
	component = /datum/magic_item/greater/returningweapon

/obj/item/enchantmentscroll/greater/returningweapon/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing/ring)|| istype(O,/obj/item/clothing/neck/roguetown/psicross)||istype(O,/obj/item/clothing/gloves))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of returning weapon"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/greater/sharpshooter
	name = "enchanting scroll of sharpshooting"
	desc = "Wear the enchanted ring, psicross, gloves, or bracers for +2 Perception and up to two ranks each in Bows, Crossbows, and Slings."
	component = /datum/magic_item/greater/sharpshooter

/obj/item/enchantmentscroll/greater/sharpshooter/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing/ring)|| istype(O,/obj/item/clothing/neck/roguetown/psicross)||istype(O,/obj/item/clothing/gloves)|| istype(O, /obj/item/clothing/wrists/roguetown/bracers))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of sharpshooting"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

//T4 below here

/obj/item/enchantmentscroll/mythic/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return FALSE
	if(isclothing(O) && (component == /datum/magic_item/mythic/infernalflame || component == /datum/magic_item/mythic/freezing))
		var/datum/component/magic_item/enchantments = O.GetComponent(/datum/component/magic_item)
		if(enchantments && (locate(component) in enchantments.magical_effects))
			to_chat(user, span_warning("[O] already has this enchantment."))
			return FALSE
	return TRUE

/obj/item/enchantmentscroll/mythic/infernalflame
	name = "enchanting scroll of infernalflame"
	desc = "A damaging hit with an enchanted melee weapon, bow, crossbow, or sling can ignite the target once every 20 seconds. Worn clothing or armor can ignite a melee attacker once per minute."
	component = /datum/magic_item/mythic/infernalflame

/obj/item/enchantmentscroll/mythic/infernalflame/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/gun/ballistic/revolver/grenadelauncher)|| istype(O,/obj/item/rogueweapon)|| istype(O,/obj/item/clothing))	//bow and crossbows included
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of infernal flame"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/mythic/freeze
	name = "enchanting scroll of freezing"
	desc = "A damaging hit with an enchanted melee weapon, bow, crossbow, or sling can trap the target in ice for up to 10 seconds. Worn clothing or armor instead reduces a melee attacker's Speed by 3 for 20 seconds. Either effect can trigger once every 20 seconds."
	component = /datum/magic_item/mythic/freezing

/obj/item/enchantmentscroll/mythic/freeze/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/gun/ballistic/revolver/grenadelauncher)||istype(O,/obj/item/clothing)|| istype(O,/obj/item/rogueweapon))//bow and crossbows included
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of freezing"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/mythic/chaos_storm
	name = "enchanting scroll of chaos storm"
	desc = "A damaging melee hit can ignite, knock down, shock, unbalance, or confuse the target once every 10 seconds. A target knocked down by Chaos Storm can start getting up immediately."
	component = /datum/magic_item/mythic/chaos_storm

/obj/item/enchantmentscroll/mythic/chaos_storm/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of chaos storm"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))


/obj/item/enchantmentscroll/mythic/rewind
	name = "enchanting scroll of temporal rewind"
	desc = "Attacking with the enchanted weapon or taking a melee attack while wearing enchanted clothing marks your position. You return to that spot five seconds later."
	component = /datum/magic_item/mythic/rewind

/obj/item/enchantmentscroll/mythic/rewind/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/clothing)|| istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of temporal rewind"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))

/obj/item/enchantmentscroll/mythic/briars
	name = "enchanting scroll of briar's curse"
	desc = "Adds 10 force to a melee weapon, whether held in one hand or wielded in both. Attacking a living target deals 10 brute damage to you."
	component = /datum/magic_item/mythic/briarcurse

/obj/item/enchantmentscroll/mythic/briars/attack_obj(obj/item/O, mob/living/user)
	if(!..())
		return
	if(istype(O,/obj/item/rogueweapon))
		to_chat(user, span_notice("You open [src] and place [O] within. Moments later, it flashes blue with arcana, and [src] crumbles to dust."))
		var/magiceffect= new component
		O.AddComponent(/datum/component/magic_item, magiceffect)
		O.name += " of briar's curse"
		O.filters += filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,255),rand(1,255),rand(1,255)))
		qdel(src)
	else
		to_chat(user, span_notice("Nothing happens. Perhaps you can't enchant [O] with this?"))
