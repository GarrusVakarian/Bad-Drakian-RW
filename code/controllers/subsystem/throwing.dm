#define MAX_THROWING_DIST 1280 // 5 z-levels on default width
#define MAX_TICKS_TO_MAKE_UP 3 //how many missed ticks will we attempt to make up for this run.

SUBSYSTEM_DEF(throwing)
	name = "Throwing"
	priority = FIRE_PRIORITY_THROWING
	wait = 1
	ss_flags = SS_NO_INIT|SS_KEEP_TIMING|SS_TICKER
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME

	var/list/currentrun
	var/list/processing = list()

/datum/controller/subsystem/throwing/stat_entry(msg)
	return ..("P:[processing.len]")


/datum/controller/subsystem/throwing/fire(resumed = 0)
	if (!resumed)
		src.currentrun = processing.Copy()

	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun

	while(length(currentrun))
		var/atom/movable/AM = currentrun[currentrun.len]
		var/datum/thrownthing/TT = currentrun[AM]
		currentrun.len--
		if (QDELETED(AM) || QDELETED(TT))
			processing -= AM
			if (MC_TICK_CHECK)
				return
			continue

		TT.tick()

		if (MC_TICK_CHECK)
			return

	currentrun = null

/datum/thrownthing
	var/atom/movable/thrownthing
	///Weakref to the original intended target of the throw, to prevent hardDels
	var/datum/weakref/initial_target
	var/turf/target_turf
	/// Travel along the original aim line until impact or maxrange, even past the aimed tile.
	var/through_target = FALSE
	var/target_zone
	var/init_dir
	var/maxrange
	var/speed
	///If a mob is the one who has thrown the object, then it's moved here. This can be null and must be null checked before trying to use it.
	var/datum/weakref/thrower
	var/diagonals_first
	var/dist_travelled = 0
	/// right now just used by the throwingarm trait, adds extra damage on hit, go figure
	var/bonus_throwforce = 0
	var/start_time
	var/dist_x
	var/dist_y
	var/dx
	var/dy
	var/force = MOVE_FORCE_DEFAULT
	var/pure_diagonal
	var/diagonal_error
	var/datum/callback/callback
	var/paused = FALSE
	var/delayed_time = 0
	var/last_move = 0
	var/extra = FALSE
	var/jumping = FALSE

/datum/thrownthing/New(thrownthing, target, target_turf, init_dir, maxrange, speed, thrower, diagonals_first, force, callback, target_zone, extra)
	. = ..()
	src.thrownthing = thrownthing
	RegisterSignal(thrownthing, COMSIG_QDELETING, PROC_REF(on_thrownthing_qdel))
	if(target)
		src.initial_target = WEAKREF(target)
	src.target_turf = target_turf
	src.init_dir = init_dir
	src.maxrange = maxrange
	src.speed = speed
	if(thrower)
		src.thrower = WEAKREF(thrower)
	src.diagonals_first = diagonals_first
	src.force = force
	src.callback = callback
	src.target_zone = target_zone
	src.extra = extra

/// Detach before impact handlers can start another throw of the same item.
/datum/thrownthing/proc/detach_throw()
	if(!thrownthing || thrownthing.throwing != src)
		return
	thrownthing.throwing = null
	SSthrowing.processing -= thrownthing
	SSthrowing.currentrun -= thrownthing

/datum/thrownthing/Destroy()
	detach_throw()
	thrownthing = null
	initial_target = null
	thrower = null
	if(callback)
		QDEL_NULL(callback) //It stores a reference to the thrownthing, its source. Let's clean that.
	return ..()

/// Returns the thrower, or null
/datum/thrownthing/proc/get_thrower()
	. = thrower?.resolve()
	if(isnull(.))
		thrower = null

/datum/thrownthing/proc/get_effective_throwforce()//total our throwface including trait bonuses
	return thrownthing.throwforce + bonus_throwforce

///Defines the datum behavior on the thrownthing's qdeletion event.
/datum/thrownthing/proc/on_thrownthing_qdel(atom/movable/source, force)
	SIGNAL_HANDLER
	qdel(src)

/datum/thrownthing/proc/tick()
	var/atom/movable/AM = thrownthing
	if (!isturf(AM.loc) || AM.throwing != src)
		finalize()
		return

	if(paused)
		delayed_time += world.time - last_move
		return

	if (dist_travelled && hitcheck()) //to catch sneaky things moving on our tile while we slept
		return

	var/atom/step

	last_move = world.time

	//calculate how many tiles to move, making up for any missed ticks.
	var/tilestomove = CEILING(min(((((world.time+world.tick_lag) - start_time + delayed_time) * speed) - (dist_travelled ? dist_travelled : -1)), speed*MAX_TICKS_TO_MAKE_UP) * (world.tick_lag * SSthrowing.wait), 1)
	while (tilestomove-- > 0)
		if (dist_travelled >= maxrange || (!through_target && AM.loc == target_turf))
			finalize()
			return

		if(through_target)
			// BD moves one cardinal tile per step. Keep the aim slope after passing the target.
			if(diagonal_error < 0)
				step = get_step(AM, dy)
				diagonal_error += dist_x
			else
				step = get_step(AM, dx)
				diagonal_error -= dist_y
		else
			if (dist_travelled <= max(dist_x, dist_y)) //if we haven't reached the target yet we home in on it, otherwise we use the initial direction
				step = get_step(AM, get_dir(AM, target_turf))
			else
				step = get_step(AM, init_dir)

			if (!pure_diagonal && !diagonals_first) // not a purely diagonal trajectory and we don't want all diagonal moves to be done first
				if (diagonal_error >= 0 && max(dist_x,dist_y) - dist_travelled != 1) //we do a step forward unless we're right before the target
					step = get_step(AM, dx)
				diagonal_error += (diagonal_error < 0) ? dist_x/2 : -dist_y

		if (!step) // going off the edge of the map makes get_step return null, don't let things go off the edge
			finalize()
			return

		AM.Move(step, get_dir(AM, step), DELAY_TO_GLIDE_SIZE(1 / speed))

		if (AM.throwing != src) // Impact, deletion or a new throw during Move.
			return

		dist_travelled++

		if (dist_travelled > MAX_THROWING_DIST)
			finalize()
			return

/datum/thrownthing/proc/finalize(hit = FALSE, target=null)
	set waitfor = FALSE
	if(!thrownthing || thrownthing.throwing != src)
		return
	detach_throw()
	// Bottles can shatter before hitby reads their throwforce. Keep the
	// throw data until impact returns, then finish cleanup here.
	UnregisterSignal(thrownthing, COMSIG_QDELETING)
	if(!hit || target)
		thrownthing.throw_impact(target ? target : get_turf(thrownthing), src)

	if(callback && !QDELETED(thrownthing))
		callback.Invoke()

	if(extra && !QDELETED(thrownthing) && !thrownthing.throwing)
		thrownthing.throw_at(get_step(thrownthing, thrownthing.dir), 1, 1, ismob(thrownthing) ? thrownthing : null, spin = FALSE)

	if(!QDELETED(thrownthing) && !thrownthing.throwing && !thrownthing.zfalling)
		var/turf/T = get_turf(thrownthing)
		if(T)
			T.zFall(thrownthing)

	qdel(src)

/datum/thrownthing/proc/hit_atom(atom/A)
	finalize(hit=TRUE, target=A)

/datum/thrownthing/proc/hitcheck()
	var/atom/thrower = get_thrower()
	for (var/thing in get_turf(thrownthing))
		var/atom/movable/AM = thing
		if (AM == thrownthing || (AM == thrower && !ismob(thrownthing)))
			continue
		// Attached passengers travel with their thrown/jumping mount.
		if(AM in thrownthing.buckled_mobs)
			continue
		if(isliving(thrownthing))
			var/mob/living/thrown_mob = thrownthing
			if(thrown_mob.buckled == AM)
				continue
		if (AM.density && !(AM.pass_flags & LETPASSTHROW) && !(AM.flags_1 & ON_BORDER_1))
			finalize(hit=TRUE, target=AM)
			return TRUE
