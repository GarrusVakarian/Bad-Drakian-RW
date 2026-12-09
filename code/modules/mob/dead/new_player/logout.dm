/mob/dead/new_player/Logout()
	if(!spawning)
		release_unspawned_wild_familiar_slot()
	set_lobby_ready(PLAYER_NOT_READY)
	..()
	if(!spawning)//Here so that if they are spawning and log out, the other procs can play out and they will have a mob to come back to.
		key = null//We null their key before deleting the mob, so they are properly kicked out.
		qdel(src)
	return
