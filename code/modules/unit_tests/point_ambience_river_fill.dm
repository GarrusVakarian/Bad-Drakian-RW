/// Checks weighted river reach, blockers, local rebuilding and live tuning
/datum/unit_test/point_ambience_river_fill
	/// Isolated fill instance that leaves the live subsystem's river data untouched
	var/datum/point_ambience_river_fill/fill
	var/list/saved_turfs = list()

/// Drains dirty boxes to complete the rebuild synchronously for assertions
/datum/unit_test/point_ambience_river_fill/proc/rebuild_dirty()
	while(length(fill.dirty))
		fill.rebuild_box()

/datum/unit_test/point_ambience_river_fill/Run()
	fill = new
	var/turf/seed = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/turf/north = get_step(seed, NORTH)
	var/turf/east = get_step(seed, EAST)
	var/turf/diagonal = get_step(seed, NORTHEAST)
	TEST_ASSERT(diagonal && !diagonal.opacity, "The fixture needs an open corner")
	for(var/turf/changed as anything in list(seed, north, east))
		saved_turfs[changed] = list(changed.sound_door_count, changed.sound_opening_count)
		changed.sound_door_count = 0
		changed.sound_opening_count = 0
	fill.tile_added(seed)
	fill.tile_added(seed)
	TEST_ASSERT_EQUAL(length(fill.seeds), 1, "Seed registration must be idempotent")
	fill.build()
	TEST_ASSERT_EQUAL(fill.marks[seed], 0, "Zero must remain an audible seed, not an absent mark")
	TEST_ASSERT(RIVER_FILL_AUDIBLE(fill.marks[seed]), "The seed must play")
	TEST_ASSERT_EQUAL(RIVER_FILL_COST(fill.marks[north]), 2, "Cardinal steps cost two half-steps")
	TEST_ASSERT_EQUAL(RIVER_FILL_COST(fill.marks[diagonal]), 3, "Diagonal steps cost three half-steps")
	for(var/turf/marked as anything in fill.marks)
		TEST_ASSERT_EQUAL(marked.z, seed.z, "A fill must never cross floors")
		TEST_ASSERT(RIVER_FILL_COST(fill.marks[marked]) <= POINT_AMBIENCE_RIVER_FILL_BUDGET, "No mark may exceed the budget")
	for(var/list/bucket as anything in fill.buckets)
		TEST_ASSERT_EQUAL(length(bucket), 0, "Reusable buckets must release their turf references")

	fill.turf_changed(north)
	TEST_ASSERT_EQUAL(length(fill.dirty), 1, "A terrain notification should wait for the final blocker state")
	TEST_ASSERT_EQUAL(fill.dirty[north], FALSE, "A new terrain change should still need a blocker check")
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.rebuilds, 0, "An open tile with unchanged acoustics should not rebuild")
	north.sound_door_count = 1
	fill.turf_changed(north)
	north.sound_door_count = 0
	fill.turf_changed(north)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.rebuilds, 0, "Blocker changes that cancel before processing should not rebuild")
	TEST_ASSERT_EQUAL(RIVER_FILL_COST(fill.marks[diagonal]), 3, "Skipping a no-op must preserve the path cost")

	// Door counters alone block river reach, even if the underlying turf is transparent
	north.sound_door_count = 1
	fill.turf_changed(north)
	rebuild_dirty()
	TEST_ASSERT_NOTNULL(fill.marks[north], "A boundary blocker must retain invalidation metadata")
	TEST_ASSERT(!RIVER_FILL_AUDIBLE(fill.marks[north]), "Doorway tiles must be silent")
	TEST_ASSERT_EQUAL(RIVER_FILL_COST(fill.marks[diagonal]), 3, "One open flank permits the diagonal")
	var/rebuilds_before_recount = fill.rebuilds
	north.sound_door_count = 2
	fill.turf_changed(north)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.rebuilds, rebuilds_before_recount, "A higher door count on a blocked tile should not rebuild")
	east.sound_opening_count = 1
	fill.turf_changed(east)
	rebuild_dirty()
	TEST_ASSERT(RIVER_FILL_COST(fill.marks[diagonal]) > 3, "Two blocked flanks must force a detour")
	var/list/regional = fill.marks.Copy()
	fill.build()
	for(var/turf/marked as anything in (regional | fill.marks))
		TEST_ASSERT_EQUAL(regional[marked], fill.marks[marked], "Local barrier reconstruction must match a fresh build")
		TEST_ASSERT_EQUAL(isnull(regional[marked]), isnull(fill.marks[marked]), "A zero-cost mark must not compare equal to missing coverage")

	north.sound_door_count = 0
	east.sound_opening_count = 0
	fill.turf_changed(north)
	fill.turf_changed(east)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(RIVER_FILL_COST(fill.marks[diagonal]), 3, "Removing barriers must restore the shorter path")
	seed.sound_opening_count = 1
	fill.turf_changed(seed)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.marked_tiles, 1, "A blocked seed must not expand, and old reach must be cleared")
	TEST_ASSERT(!RIVER_FILL_AUDIBLE(fill.marks[seed]), "A blocked seed must be silent")
	fill.tile_removed(seed)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.marked_tiles, 0, "Removing the final seed must clear its marks")
	TEST_ASSERT_NULL(fill.marks[seed], "The removed seed must not remain audible")
	seed.sound_opening_count = 0
	fill.tile_added(seed)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.marks[seed], 0, "Adding water to an unmarked region must restore coverage")

	// A plain new, since allocate() builds atoms on a turf and runtimes on a datum
	var/datum/point_ambience_category/river/river = new
	TEST_ASSERT(!river.vv_edit_var("range", 12), "Range edits must not diverge from the fixed fill budget")
	TEST_ASSERT_EQUAL(river.range, POINT_AMBIENCE_RIVER_FILL_RANGE, "Refused edits must preserve reach")
	TEST_ASSERT(!river.vv_edit_var("falloff_exponent", 0), "The live curve cannot have a zero exponent")
	TEST_ASSERT(river.vv_edit_var("falloff_exponent", 1), "A positive river exponent must remain editable")
	TEST_ASSERT_EQUAL(river.inv_falloff_exponent, 1, "A curve edit must refresh the send's reciprocal")
	TEST_ASSERT(river.vv_edit_var("min_volume", 4.5), "River floor must remain editable")
	TEST_ASSERT_EQUAL(river.floor_ratio, 0.1, "A floor edit must update the ratio used by the send")
	qdel(river)

/// The first box can publish a blocker from the next box while missing its furthest affected turf.
/datum/unit_test/point_ambience_river_fill/overlapping_boxes
	var/list/saved_floor_types = list()

/datum/unit_test/point_ambience_river_fill/overlapping_boxes/Run()
	fill = new
	var/turf/origin = run_loc_floor_bottom_left
	var/reach = POINT_AMBIENCE_RIVER_FILL_RANGE
	var/turf/first = origin
	var/turf/left_seed = locate(origin.x + 1, origin.y, origin.z)
	var/turf/second = locate(origin.x + 2 * reach, origin.y, origin.z)
	var/turf/right_seed = locate(second.x + 1, origin.y, origin.z)
	var/turf/last = locate(right_seed.x + 1, origin.y, origin.z)
	var/turf/far = locate(right_seed.x + reach, origin.y, origin.z)
	TEST_ASSERT_NOTNULL(far, "The test level must fit both rebuild boxes")

	// The unit-test room is too short for this case, so extend its floor on the test z-level.
	for(var/turf/tile as anything in block(origin, far))
		if(!isfloorturf(tile))
			saved_floor_types[tile] = tile.type
			tile.ChangeTurf(/turf/open/floor/rogue/blocks)

	for(var/turf/changed as anything in list(first, second, last))
		saved_turfs[changed] = list(changed.sound_door_count, changed.sound_opening_count)
	fill.tile_added(left_seed)
	fill.tile_added(right_seed)
	fill.build()
	TEST_ASSERT(RIVER_FILL_AUDIBLE(fill.marks[far]), "The far tile should start exactly within reach of the right seed")
	for(var/turf/changed as anything in list(first, second, last))
		changed.sound_door_count++
		fill.turf_changed(changed)

	fill.rebuild_box()
	TEST_ASSERT_EQUAL(fill.rebuilds, 1, "The first call should rebuild one box")
	TEST_ASSERT_EQUAL(length(fill.dirty), 1, "The change outside that box must stay queued")
	TEST_ASSERT_NOTNULL(fill.marks[last], "The overlap should already publish the last blocker's mark")
	TEST_ASSERT(!RIVER_FILL_AUDIBLE(fill.marks[last]), "The overlap should already publish the last blocker's new state")
	TEST_ASSERT(RIVER_FILL_AUDIBLE(fill.marks[far]), "The first box should not reach the far tile")

	sleep(world.tick_lag)
	// A later notification must not reset an already confirmed change.
	fill.turf_changed(last)
	rebuild_dirty()
	TEST_ASSERT_EQUAL(fill.rebuilds, 2, "The second box must rebuild even though the blocker now matches")
	TEST_ASSERT_NULL(fill.marks[far], "The second rebuild must remove the stale river sound")

/datum/unit_test/point_ambience_river_fill/overlapping_boxes/Destroy()
	for(var/turf/tile as anything in saved_floor_types)
		tile.ChangeTurf(saved_floor_types[tile])
	return ..()

/datum/unit_test/point_ambience_river_fill/Destroy()
	for(var/turf/changed as anything in saved_turfs)
		var/list/state = saved_turfs[changed]
		changed.sound_door_count = state[1]
		changed.sound_opening_count = state[2]
	QDEL_NULL(fill)
	return ..()
