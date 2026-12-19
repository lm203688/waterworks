extends SceneTree
## Drives the real Main scene through title, overlays, 24 brass valve panels by
## legal taps and hints, undo/restart, both endings, resume and restart chapter.

const Data = preload("res://scripts/data.gd")
const PipeState = preload("res://scripts/pipe_state.gd")

var checks := 0
var failures := 0
var main: Node


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	OS.set_environment("DECK_TEST", "1")
	_run.call_deferred()


func _run() -> void:
	var path := "user://waterworks_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_test_title_and_overlays()
	await _test_new_game_and_controls()
	await _test_stuck_recovery_flow()
	await _test_chapter_completion_and_resume()
	await _test_full_campaign_develop_ending()
	await _test_full_campaign_dark_ending()
	print("PLAYTHROUGH ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	main.queue_free()
	await process_frame
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(0 if failures == 0 else 1)


func _overlay_has_text(fragment: String) -> bool:
	if main.overlay_vbox == null:
		return false
	for child in main.overlay_vbox.get_children():
		if child is Label or child is Button:
			if child.text.contains(fragment):
				return true
	return false


func _solve_current_board_clean() -> void:
	var safety := 0
	var st = main.state
	var num: int = st.current_level_number()
	while not st.level_complete and safety < 200:
		var placed := false
		for flat in range(PipeState.CELLS):
			if int(st.active[flat]) == 1 and int(st.rots[flat]) != int(st.solution_rot[flat]):
				main._on_cell_pressed(flat)
				placed = true
				safety += 1
				break
		if not placed:
			break
	check(st.level_complete, "panel %d solved by legal taps" % num)
	check(st.level_hints == 0 and st.clean_flow and st.score == 100, "panel %d solved clean for 100" % num)
	check(st.moves == st.par and st.flow_done and int(st.wet[48]) == 1, "panel %d reaches outfall at par" % num)
	main.complete_delay = 0.0
	if main.overlay_kind != "level_complete":
		main._on_level_completed()
	check(main.overlay_kind == "level_complete", "panel complete overlay shown")
	await process_frame


func _play_chapter_with_choice(choice_id: String) -> void:
	for li in range(4):
		check(main.state.level_index == li and not main.state.level_complete, "panel %d ready" % li)
		await _solve_current_board_clean()
		main._on_complete_next()
		await process_frame
	check(main.overlay_kind == "choice", "choice overlay after chapter")
	check(_overlay_has_text(str(Data.chapter(main.state.chapter_index)["choice"]["left"]["label"])), "open option shown")
	check(_overlay_has_text(str(Data.chapter(main.state.chapter_index)["choice"]["right"]["label"])), "keep option shown")
	main._on_choice(choice_id)
	check(main.overlay_kind == "chapter_outro", "chapter outro opens")
	check(_overlay_has_text("CHAPTER %s CLOSES" % str(Data.chapter(main.state.chapter_index)["num"])), "outro heading shown")
	main._on_outro_continue()
	await process_frame


func _test_title_and_overlays() -> void:
	check(main.screen == "title", "starts on title")
	check(main.overlay_kind == "title", "title overlay open")
	check(main.scene_view.visible == false and main.board_view.visible == false and main.tray_view.visible == false, "gameplay hidden on title")
	check(main._title_cta_text() == "BEGIN THE NIGHT WATCH", "fresh CTA")
	check(_overlay_has_text("The Waterworks"), "title name shown")
	check(_overlay_has_text("The river keeps what the valves let through."), "title tagline shown")
	check(_overlay_has_text("24 brass valve panels"), "title scope shown")
	check(_overlay_has_text("6 chapters"), "title chapter count shown")
	main._on_open_howto()
	check(main.overlay_kind == "howto", "howto opens")
	check(_overlay_has_text("seven-by-seven grid of brass valve tiles"), "howto explains board")
	check(_overlay_has_text("Tap any tile to turn it 90 degrees clockwise"), "howto explains rotation")
	check(_overlay_has_text("one exact route"), "howto explains exact route")
	check(_overlay_has_text("CLEAN FLOW"), "howto explains clean flow")
	check(_overlay_has_text("two endings"), "howto explains branching endings")
	main._on_sub_back()
	check(main.overlay_kind == "title", "howto returns to title")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens")
	check(_overlay_has_text("NORA QUILL"), "nora listed")
	check(_overlay_has_text("SILAS MOTE"), "silas listed")
	check(_overlay_has_text("DR. BEATRICE RYE"), "beatrice listed")
	check(_overlay_has_text("HENSLEY TALBOT"), "talbot listed")
	check(_overlay_has_text("Not yet met"), "later cast teased as unmet")
	check(_overlay_has_text("Who turned the valves?"), "cast heading shown")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters returns to title")
	main._on_open_settings()
	check(main.overlay_kind == "settings", "settings opens")
	check(main.meta.get_setting("reduce_motion") == false, "motion default off")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "reduce motion toggled")
	check(main.backdrop.reduce_motion == true and main.board_view.reduce_motion == true and main.scene_view.reduce_motion == true and main.tray_view.reduce_motion == true, "motion applied to all views")
	main._on_toggle_setting("high_contrast")
	check(main.meta.get_setting("high_contrast") == true and main.backdrop.high_contrast == true and main.board_view.high_contrast == true and main.scene_view.high_contrast == true and main.tray_view.high_contrast == true, "high contrast applied")
	main._on_toggle_setting("large_text")
	check(main.meta.get_setting("large_text") == true, "large text toggled")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == false, "sound toggled off")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == true, "sound toggled on")
	main._on_toggle_setting("reduce_motion")
	main._on_toggle_setting("high_contrast")
	main._on_toggle_setting("large_text")
	check(not main.meta.get_setting("reduce_motion") and not main.meta.get_setting("high_contrast") and not main.meta.get_setting("large_text"), "settings restored")
	main._on_sub_back()
	check(main.overlay_kind == "title", "settings returns to title")


func _test_new_game_and_controls() -> void:
	main._on_title_primary()
	check(main.overlay_kind == "chapter_intro", "new game opens chapter intro")
	check(_overlay_has_text("The Intake Gate"), "chapter I title in intro")
	check(_overlay_has_text("BEGIN THE PANELS"), "chapter intro CTA")
	check(_overlay_has_text("CHAPTER I"), "chapter numeral in intro")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "chapter intro closes into play")
	check(main.board_view.visible and main.tray_view.visible and main.scene_view.visible, "gameplay visible")
	check(main.meta.has_progress(), "progress saved")
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "chapter I panel 1")
	check(main.chapter_label.text == "CHAPTER I · VALVE 1 OF 4", "chapter label")
	check(main.scene_counter_label.text == "PANEL 01 / 24", "counter label")
	check(main.goal_title_label.text == "The Intake Gate", "panel name label")
	check(main.dialogue_label.text.contains("seven-by-seven grid of brass valve tiles"), "panel story line")
	check(main.speaker_label.text == "THE WATERWORKS", "narrator speaker label")
	# Hint before any press marks the exact tile, then undo and restart stay free.
	var want_hint := int(main.state.find_hint()["cell"])
	main._on_hint_pressed()
	check(main.board_view.hint_anchor == want_hint, "hint marks exact tile")
	check(main.board_view.hint_state == int(main.state.rots[want_hint]), "hint carries new rotation")
	check(main.info_label.text.contains("Hint: turned row"), "hint text shown")
	check(main.state.hints_used == 1 and main.state.level_hints == 1, "hint counter")
	check(main.state.moves == 1, "hint counts as one quarter-turn")
	main._on_undo_pressed()
	await process_frame
	check(main.state.moves == 0 and main.state.history.is_empty(), "undo after hint restores board")
	check(main.state.hints_used == 1, "total hints used is remembered")
	check(main.info_label.text.contains("One quarter-turn wound back"), "undo text")
	main._on_undo_pressed()
	check(main.info_label.text.contains("Nothing to undo yet."), "empty undo notice")
	main._on_restart_plate()
	await process_frame
	check(main.state.moves == 0 and main.state.hints_used == 0 and main.state.level_hints == 0 and main.overlay_kind == "", "restart clears panel and hint counters")
	check(main.info_label.text.contains("panel is reset"), "restart text")
	# Quarter-turn tap cycle on a route tile with clear feedback.
	var tile := -1
	for i in range(49):
		if int(main.state.active[i]) == 1 and int(main.state.rots[i]) != int(main.state.solution_rot[i]):
			tile = i
			break
	check(tile >= 0, "misaligned route tile exists")
	var rotary := int(main.state.rots[tile])
	main._on_cell_pressed(tile)
	check(int(main.state.rots[tile]) == (rotary + 1) % 4 and main.state.moves == 1, "tap 1 turns one quarter")
	check(main.info_label.text.contains("Turned row") or main.info_label.text.contains("FLOW ADVANCE"), "turn info shown")
	main._on_cell_pressed(tile)
	check(int(main.state.rots[tile]) == (rotary + 2) % 4 and main.state.moves == 2, "tap 2 turns second quarter")
	main._on_cell_pressed(tile)
	check(int(main.state.rots[tile]) == (rotary + 3) % 4 and main.state.moves == 3, "tap 3 turns third quarter")
	main._on_cell_pressed(tile)
	check(int(main.state.rots[tile]) == rotary and main.state.moves == 4, "tap 4 returns tile to start")
	check(main.board_view.hint_anchor == -1, "hint cleared after taps")
	# Blind stub spins without altering flow.
	var stub := -1
	for i in range(49):
		if int(main.state.active[i]) == 0:
			stub = i
			break
	if stub >= 0:
		var flow_before: int = main.state.flow_count
		main._on_cell_pressed(stub)
		check(main.state.flow_count == flow_before and main.state.moves == 5, "stub tap keeps flow")
	main._on_restart_plate()
	await process_frame
	check(main.state.moves == 0, "restart after cycle")


func _test_stuck_recovery_flow() -> void:
	main._on_cell_pressed(int(main.state.find_hint()["cell"]))
	await process_frame
	main._open_overlay("stuck")
	check(main.overlay_kind == "stuck", "stuck overlay opens manually")
	check(_overlay_has_text("THE PANEL WAITS"), "stuck title")
	check(_overlay_has_text("UNDO ONE TURN"), "stuck undo button")
	check(_overlay_has_text("RESTART THIS PANEL"), "stuck restart button")
	check(_overlay_has_text("always free"), "stuck explanation")
	main._on_stuck_undo()
	await process_frame
	check(main.overlay_kind == "" and main.state.moves == 0, "stuck undo works")
	main._on_cell_pressed(int(main.state.find_hint()["cell"]))
	main._open_overlay("stuck")
	main._on_stuck_restart()
	await process_frame
	check(main.overlay_kind == "" and main.state.moves == 0, "stuck restart works")
	# Menu overlay controls.
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu opens")
	check(_overlay_has_text("PAUSED"), "menu title")
	check(_overlay_has_text("RESTART THIS PANEL"), "menu restart panel")
	check(_overlay_has_text("RESTART CHAPTER"), "menu restart chapter")
	main._on_resume()
	check(main.overlay_kind == "", "menu resumes")
	main._on_menu_pressed()
	main._on_menu_settings()
	check(main.overlay_kind == "settings", "menu settings opens")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "settings returns to menu")
	main._on_menu_howto()
	check(main.overlay_kind == "howto", "menu howto opens")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "howto returns to menu")
	main._on_menu_characters()
	check(main.overlay_kind == "characters", "menu characters opens")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "characters returns to menu")
	main._on_resume()


func _test_chapter_completion_and_resume() -> void:
	for li in range(4):
		await _solve_current_board_clean()
		if li < 3:
			check(_overlay_has_text("PANEL RESTORED"), "panel complete heading")
			check(_overlay_has_text("CLEAN FLOW"), "clean flow label")
			check(_overlay_has_text("NEXT PANEL"), "next panel button")
			main._on_complete_next()
			await process_frame
		else:
			check(_overlay_has_text("CLEAN FLOW"), "fourth panel clean label")
			check(_overlay_has_text("FACE THE CHOICE"), "final panel button")
			main._on_complete_next()
			await process_frame
	check(main.overlay_kind == "choice", "chapter I choice opens")
	check(main.state.chapter_complete, "chapter complete flag")
	check(_overlay_has_text("WHAT WILL YOU DO?"), "choice heading")
	check(_overlay_has_text("OPEN THE INTAKE GATE"), "chapter I open label")
	check(_overlay_has_text("KEEP THE INTAKE SHUT"), "chapter I keep label")
	# Resume from pending choice: save then title then continue reopens the choice.
	main.meta.save_progress(main.state)
	main.show_title()
	check(main._title_cta_text() == "CONTINUE CHAPTER I", "continue CTA mid campaign")
	main._on_title_primary()
	check(main.overlay_kind == "choice", "resume reopens pending choice")
	main._on_choice("dark")
	check(main.overlay_kind == "chapter_outro", "chapter I outro opens")
	check(_overlay_has_text("CHAPTER I CLOSES"), "outro heading")
	check(_overlay_has_text("Panels opened 0 times so far · 4 needed for the clean ending"), "open tally in outro")
	main._on_outro_continue()
	check(main.overlay_kind == "chapter_intro", "chapter II intro opens")
	check(_overlay_has_text("The Filter Beds"), "chapter II title in intro")
	main._on_chapter_begin()
	check(main.state.chapter_index == 1 and main.state.level_index == 0, "chapter II panel 1 ready")
	# Restart chapter returns to intro and clears current chapter progress only.
	main._on_cell_pressed(int(main.state.find_hint()["cell"]))
	main._on_menu_pressed()
	main._on_restart_chapter()
	check(main.overlay_kind == "chapter_intro" and main.state.level_index == 0 and main.state.moves == 0, "restart chapter resets panel")
	check(main.state.choices == ["dark"], "earlier chapter choice kept")
	main._on_chapter_begin()


func _test_full_campaign_develop_ending() -> void:
	main.start_new_game()
	check(main.overlay_kind == "chapter_intro" and main.state.chapter_index == 0 and main.state.choices.is_empty(), "new game resets campaign")
	main._on_chapter_begin()
	var picks := ["develop", "develop", "develop", "develop", "dark", "dark"]
	for ci in range(6):
		check(main.state.chapter_index == ci, "campaign chapter %d active" % ci)
		check(main.chapter_title_label.text == str(Data.chapter(ci)["title"]), "chapter %d title in HUD" % ci)
		await _play_chapter_with_choice(picks[ci])
		if ci < 5:
			check(main.overlay_kind == "chapter_intro", "chapter %d intro follows" % (ci + 1))
			check(_overlay_has_text(str(Data.chapter(ci + 1)["title"])), "chapter %d title shown" % (ci + 1))
			main._on_chapter_begin()
	check(main.overlay_kind == "ending", "restore ending overlay opens")
	check(main.state.ending == "develop" and main.state.develop_count() == 4, "restore ending with four opens")
	check(_overlay_has_text("RESTORE THE WATERWORKS"), "restore ending title shown")
	check(_overlay_has_text("The town drinks from an honest pipe."), "restore ending subtitle shown")
	check(_overlay_has_text("You opened 4 of 6 gates before the inspector."), "restore ending tally")
	check(_overlay_has_text("One other reading waits behind the brass wheels."), "other ending teased")
	check(main.meta.has_ending("develop"), "restore ending recorded in meta")
	main._on_ending_title()
	check(main.screen == "title" and main.overlay_kind == "title", "ending returns to title")
	check(main._title_cta_text() == "BEGIN AGAIN", "CTA after ending says begin again")
	main._on_title_primary()
	check(main.state.chapter_index == 0 and main.state.level_index == 0 and main.state.ending == "" and main.state.choices.is_empty(), "begin again resets story")
	check(main.overlay_kind == "chapter_intro", "begin again opens chapter I intro")
	main._on_chapter_begin()


func _test_full_campaign_dark_ending() -> void:
	for ci in range(6):
		check(main.state.chapter_index == ci, "sealed run chapter %d active" % ci)
		await _play_chapter_with_choice("dark")
		if ci < 5:
			check(main.overlay_kind == "chapter_intro", "sealed run chapter %d intro" % (ci + 1))
			main._on_chapter_begin()
	check(main.state.ending == "dark" and main.state.develop_count() == 0, "sealed ending with zero opens")
	check(_overlay_has_text("SEAL THE WATERWORKS"), "sealed ending title shown")
	check(_overlay_has_text("Some pipes must stay dry until the right hands turn them."), "sealed ending subtitle shown")
	check(_overlay_has_text("You opened 0 of 6 gates before the inspector."), "sealed ending tally")
	check(_overlay_has_text("Both readings discovered."), "both endings acknowledged")
	check(main.meta.has_ending("dark") and main.meta.has_ending("develop"), "both endings in meta")
	main._on_ending_title()
	check(main._title_cta_text() == "BEGIN AGAIN", "title after sealed ending")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens at end")
	check(_overlay_has_text("Keeper of the true death list"), "beatrice role unlocked for final roster")
	check(_overlay_has_text("turned the Black Fen valve by hand"), "silas bio unlocked")
	check(not _overlay_has_text("Not yet met"), "no locked cast entries after full campaign")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters closes back to title")
	main.meta._reset_defaults()
	check(main.meta.seen_characters.is_empty() and main.meta.endings_seen.is_empty() and not main.meta.has_progress(), "meta defaults reset")