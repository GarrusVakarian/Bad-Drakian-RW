////////////////ENCHANTING RITUALS///////////////////
/datum/runeritual/enchanting
	name = "Enchanting"
	desc = "Parent enchanting."
	category = "Enchanting"
	abstract_type = /datum/runeritual/enchanting
	blacklisted = TRUE

/datum/runeritual/enchanting/woodcut
	name = "Woodcutting"
	desc = "Good for cutting wood."
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/elemental/mote = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/woodcut)

/datum/runeritual/enchanting/mining
	name = "Mining"
	desc = "Good for mining rock."
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/elemental/mote = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/mining)

/datum/runeritual/enchanting/xylix
	name = "Xylix's Grace"
	desc = "How fortunate!"
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/fae/dust = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/xylix)

/datum/runeritual/enchanting/light
	name = "Unyielding Light"
	desc = "Doubles the light range of a torch or lamptern."
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/infernal/ash = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/light)

/datum/runeritual/enchanting/holding
	name = "Compact Storing"
	desc = "Makes things hold more!"
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/fae/dust = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/holding)

/datum/runeritual/enchanting/fairseeming
	name = "Fair Seeming"
	desc = "Lets enchanted clothing or a hand mirror wash away grime."
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/fae/dust = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/fairseeming)

/datum/runeritual/enchanting/revealing
	name = "Revealing Light"
	desc = "Gives clothing or a weapon a white light you can toggle with right-click."
	blacklisted = FALSE
	tier = 1
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/infernal/ash = 4)
	result_atoms = list(/obj/item/enchantmentscroll/basic/revealing)

//T2 Below here


/datum/runeritual/enchanting/nightvision
	name = "Dark Vision"
	desc = "Provides dark sight!"
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/fae/scale = 2)
	result_atoms = list(/obj/item/enchantmentscroll/superior/nightvision)

/datum/runeritual/enchanting/unbreaking
	name = "Unbreaking"
	desc = "Adds 50 integrity to clothing or a melee weapon."
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1,/obj/item/paper/scroll = 1,/obj/item/magic/artifact = 1, /obj/item/magic/elemental/shard = 1, /obj/item/magic/manacrystal = 1, /obj/item/magic/melded/t1 = 1)
	result_atoms = list(/obj/item/enchantmentscroll/superior/unbreaking)

/datum/runeritual/enchanting/featherstep
	name = "Feather Step"
	desc = "Makes your step lighter and speedier!"
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/fae/scale = 2)
	result_atoms = list(/obj/item/enchantmentscroll/superior/featherstep)

/datum/runeritual/enchanting/fireresist
	name = "Fire Resistance"
	desc = "Protects the wearer from catching fire unless they are weak to silver."
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1,/obj/item/paper/scroll = 1,/obj/item/magic/infernal/fang = 1, /obj/item/magic/infernal/ash = 1, /obj/item/magic/melded/t1 = 1)
	result_atoms = list(/obj/item/enchantmentscroll/superior/fireresist)

/datum/runeritual/enchanting/climbing
	name = "Spider movements"
	desc = "Better climbing!"
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/fae/scale = 2)
	result_atoms = list(/obj/item/enchantmentscroll/superior/climbing)

/datum/runeritual/enchanting/thievery
	name = "Thievery"
	desc = "Better pickpocketting and lockpicks!"
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/infernal/fang = 2)
	result_atoms = list(/obj/item/enchantmentscroll/superior/thievery)

/datum/runeritual/enchanting/trekk
	name = "Longstriding"
	desc = "Provides easy movement through rough terrain."
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/elemental/shard = 2, /obj/item/magic/artifact = 1)
	result_atoms = list(/obj/item/enchantmentscroll/superior/trekk)

/datum/runeritual/enchanting/smithing
	name = "Smithing"
	desc = "Better smithing."
	blacklisted = FALSE
	tier = 2
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/elemental/shard = 2)
	result_atoms = list(/obj/item/enchantmentscroll/superior/smithing)

//T3 below here

/datum/runeritual/enchanting/lifesteal
	name = "Lyfestealing"
	desc = "Steals health from foes."
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/infernal/core = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/lifesteal)

/datum/runeritual/enchanting/lightning
	name = "Lightning"
	desc = "Shocks foes."
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/infernal/core = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/lightning)

/datum/runeritual/enchanting/frostveil	//armor enchantment
	name = "Frostveil"
	desc = "Chills foes."
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/elemental/fragment = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/frostveil)

/datum/runeritual/enchanting/phoenixguard	//armor enchantment
	name = "Phoenixguard"
	desc = "Sets foes on fire"
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/infernal/core = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/phoenixguard)

/datum/runeritual/enchanting/returningweapon
	name = "Returning Weapon"
	desc = "Summons weapons."
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/fae/core = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/returningweapon)

/datum/runeritual/enchanting/woundclosing
	name = "WoundClosing"
	desc = "Closes wounds."
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/fae/core = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/woundclosing)

/datum/runeritual/enchanting/sharshooting
	name = "Sharshooting"
	desc = "Of ranged combat."
	blacklisted = FALSE
	tier = 3
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/infernal/core = 1)
	result_atoms = list(/obj/item/enchantmentscroll/greater/sharpshooter)


//T4 Below here


/datum/runeritual/enchanting/briars
	name = "Briar's Curse"
	desc = "Harder hitting weapons at a cost."
	blacklisted = FALSE
	tier = 4
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/fae/essence = 1)
	result_atoms = list(/obj/item/enchantmentscroll/mythic/briars)

/datum/runeritual/enchanting/infernalflame	//weapon enchantment
	name = "Infernal Flame"
	desc = "Sets foes aflame."
	blacklisted = FALSE
	tier = 4
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/infernal/flame = 1)
	result_atoms = list(/obj/item/enchantmentscroll/mythic/infernalflame)


/datum/runeritual/enchanting/freeze	//weapon enchantment
	name = "Freezing"
	desc = "Freezes Foes into cubes of ice."
	blacklisted = FALSE
	tier = 4
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/elemental/relic = 1)
	result_atoms = list(/obj/item/enchantmentscroll/mythic/freeze)


/datum/runeritual/enchanting/chaosstorm
	name = "Chaos Storm"
	desc = "A damaging melee hit can unleash one of five chaotic effects."
	blacklisted = FALSE
	tier = 4
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/obsidian = 1, /obj/item/magic/manacrystal = 1, /obj/item/magic/melded/t4 = 1)
	result_atoms = list(/obj/item/enchantmentscroll/mythic/chaos_storm)


/datum/runeritual/enchanting/rewind
	name = "Temporal Rewind"
	desc = "Rewinds time."
	blacklisted = FALSE
	tier = 4
	required_atoms = list(/obj/item/rogueore/cinnabar = 1, /obj/item/paper/scroll = 1, /obj/item/magic/leyline = 1, /obj/item/magic/fae/essence = 1)
	result_atoms = list(/obj/item/enchantmentscroll/mythic/rewind)
