extends GutTest
## The log strip under the maze (`ADR-0019`): one cell per effect, its cause as a badge,
## and the program's view switch deciding how each cell reads.


func _strip() -> LogStrip:
	var strip := LogStrip.new()
	strip.add_move(Vector2i.UP, true, 0)
	strip.add_move(Vector2i.RIGHT, false, 2)
	strip.add_chalk(1)
	strip.add_goal()
	return strip


func _texts(strip: LogStrip, view: String) -> Array:
	var texts := []
	for index in strip.entry_count():
		texts.append(strip.entry_text(index, view))
	return texts


func test_each_view_reads_the_same_entries_its_own_way():
	var strip := _strip()
	assert_eq(
		_texts(strip, "code"),
		["hero.move_up()", "hero.move_right()  # bonk", "hero.chalk_here()", "hero.goal_reached()"],
		"the same calls as the program's Code view (ADR-0018)"
	)
	assert_eq(_texts(strip, RuleCard.VIEW_WORDS), ["up", "bonk", "chalk", "goal"])
	assert_eq(_texts(strip, RuleCard.VIEW_PICTURES), ["", "", "", ""], "pictures draw, no words")
	strip.free()


func test_describe_names_each_cause_and_the_lit_cell():
	var strip := _strip()
	assert_eq(
		strip.describe(),
		(
			"key: hero.move_up() | rule 2: hero.move_right()  # bonk"
			+ " | rule 1: hero.chalk_here() | hero.goal_reached()"
		)
	)
	strip.set_highlight(1)
	assert_true(strip.describe().contains("> rule 2: hero.move_right()"), "the lit cell is marked")
	strip.free()


func test_a_cell_without_a_cause_has_no_badge():
	# The bear's walk: its moves are the bear's, not caused by a key or a rule.
	var strip := LogStrip.new()
	strip.add_move(Vector2i.DOWN, true, LogStrip.NO_CAUSE)
	assert_eq(strip.describe(), "hero.move_down()")
	strip.free()


func test_clear_empties_it_and_drops_the_light():
	var strip := _strip()
	strip.set_highlight(2)
	strip.clear()
	assert_eq(strip.entry_count(), 0)
	assert_eq(strip.get_highlight(), -1)
	strip.free()


func test_the_view_is_remembered_for_drawing():
	var strip := _strip()
	assert_eq(strip.get_view(), RuleCard.VIEW_PICTURES, "pictures first, like the cards")
	strip.set_view("code")
	assert_eq(strip.get_view(), "code")
	strip.free()


func test_the_newest_cell_always_shows_when_the_strip_overflows():
	var strip := LogStrip.new()
	for step in 6:
		strip.add_move(Vector2i.RIGHT, true, 0)
	assert_eq(strip.visible_range(10), Vector2i(0, 6), "all fit")
	assert_eq(strip.visible_range(5), Vector2i(2, 4), "+2, then the last four, newest included")
	strip.set_highlight(0)
	assert_eq(strip.visible_range(5), Vector2i(0, 4), "the bear's lit step stays in view")
	strip.free()


# ADR-0026: the Go cell in each view, and its "nothing happened" form.
func test_a_go_cell_reads_go_and_can_say_nothing_happened():
	var strip := LogStrip.new()
	strip.add_go()
	strip.add_move(Vector2i.RIGHT, true, 2)
	strip.add_go()
	assert_eq(strip.entry_text(0, "code"), "# Go")
	assert_eq(strip.entry_text(0, RuleCard.VIEW_WORDS), "Go")
	strip.mark_last_go_empty()
	assert_eq(strip.entry_text(0, "code"), "# Go", "only the last Go is marked")
	assert_eq(strip.entry_text(2, "code"), "# Go: nothing happened")
	assert_eq(strip.entry_text(2, RuleCard.VIEW_WORDS), "nothing")
	assert_eq(strip.entry_text(2, RuleCard.VIEW_PICTURES), "", "pictures draw an icon instead")
	strip.free()
