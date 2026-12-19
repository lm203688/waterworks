import io
p = r'C:\Users\xing\ho-review\waterworks\app\scripts\main.gd'
s = io.open(p, encoding='utf-8').read()

def rep(a, b):
    global s
    if a not in s:
        print('MISS:', a[:90].replace('\n', '\\n'))
    s = s.replace(a, b)

rep('state = PlateState.new()', 'state = PipeState.new()')
rep('chapter_label = _make_label("CHAPTER I · PLATE 1 OF 4", 8, COL_ACCENT, FONT_BOLD)', 'chapter_label = _make_label("CHAPTER I · VALVE 1 OF 4", 8, COL_ACCENT, FONT_BOLD)')
rep('scene_counter_label = _make_label("PLATE 01 / 24", 8, COL_GREEN, FONT_BOLD)', 'scene_counter_label = _make_label("PANEL 01 / 24", 8, COL_GREEN, FONT_BOLD)')
rep('goal_step_label = _make_label("PLATE 1 OF 24", 7, COL_ACCENT, FONT_BOLD)', 'goal_step_label = _make_label("PANEL 1 OF 24", 7, COL_ACCENT, FONT_BOLD)')
rep('# Header: chapter, title, plate counter and two compact action buttons.', '# Header: chapter, title, panel counter and two compact action buttons.')
rep('# Square cedar silver-gelatine plate, then the flight rail directly beneath it.', '# Square brass valve panel, then the pressure tray directly beneath it.')

rep('''	_ov_label(vbox, "PLATE DEVELOPED · %d OF 24" % state.current_level_number(), _fs(8), COL_ACCENT, FONT_BOLD)
	_ov_label(vbox, str(lv["name"]), _fs(17), COL_TEXT, FONT_SERIF)
	if state.clean_develop:
		_ov_label(vbox, "CLEAN DEVELOP · no hints used · +%d" % state.score, _fs(9), COL_ACCENT, FONT_BOLD)
	else:
		_ov_label(vbox, "%d silver squares · %d hint%s · score %d" % [state.par, state.level_hints, "" if state.level_hints == 1 else "s", state.score], _fs(9), COL_GREEN, FONT_BOLD)''',
'''	_ov_label(vbox, "PANEL RESTORED · %d OF 24" % state.current_level_number(), _fs(8), COL_ACCENT, FONT_BOLD)
	_ov_label(vbox, str(lv["name"]), _fs(17), COL_TEXT, FONT_SERIF)
	if state.clean_flow:
		_ov_label(vbox, "CLEAN FLOW · no hints · %d turns · score %d" % [state.par, state.score], _fs(9), COL_ACCENT, FONT_BOLD)
	else:
		_ov_label(vbox, "%d turns · %d hint%s · score %d" % [state.moves, state.level_hints, "" if state.level_hints == 1 else "s", state.score], _fs(9), COL_GREEN, FONT_BOLD)''')

rep('''	_ov_button(vbox, "FACE THE CHOICE" if is_last else "NEXT PLATE", _on_complete_next, true, _fs(10), COL_ACCENT)
	_ov_label(vbox, "Chapter %s · %d %s behind you" % [str(state.current_chapter()["num"]), state.current_level_number(), "plate" if state.current_level_number() == 1 else "plates"], _fs(8), COL_FAINT, FONT_SERIF)''',
'''	_ov_button(vbox, "FACE THE CHOICE" if is_last else "NEXT PANEL", _on_complete_next, true, _fs(10), COL_ACCENT)
	_ov_label(vbox, "Chapter %s · %d %s behind you" % [str(state.current_chapter()["num"]), state.current_level_number(), "panel" if state.current_level_number() == 1 else "panels"], _fs(8), COL_FAINT, FONT_SERIF)''')

rep('"Plates developed %d %s so far · %d needed for the light ending"', '"Panels opened %d %s so far · %d needed for the clean ending"')

rep('''		if end_id == "develop":
			backdrop.tint = Color(0.13, 0.10, 0.09)
			backdrop.glow = Color(1.0, 0.78, 0.48)
		else:
			backdrop.tint = Color(0.05, 0.07, 0.13)
			backdrop.glow = Color(0.50, 0.56, 0.84)
	var vbox := _start_overlay("ending", 338.0, 0.86)
	_ov_label(vbox, "THE DARK ROOM · ENDING", _fs(9), COL_ACCENT, FONT_BOLD)''',
'''		if end_id == "develop":
			backdrop.tint = Color(0.05, 0.085, 0.100)
			backdrop.glow = Color(0.62, 0.90, 0.92)
		else:
			backdrop.tint = Color(0.04, 0.055, 0.100)
			backdrop.glow = Color(0.48, 0.56, 0.78)
	var vbox := _start_overlay("ending", 338.0, 0.86)
	_ov_label(vbox, "THE WATERWORKS · ENDING", _fs(9), COL_ACCENT, FONT_BOLD)''')

rep('"You developed %d of 6 plates in the light."', '"You opened %d of 6 gates before the inspector."')
rep('"Both readings discovered. Crosskeys Wharf remembers both."', '"Both readings discovered. Northmoor remembers both."')
rep('"One other reading waits beyond the glass."', '"One other reading waits behind the brass wheels."')

old_hint = '''		var h: Dictionary = state.find_hint()
		var cell := int(h.get("cell", -1))
		if cell < 0:
			if board_view != null:
				board_view.clear_hint()
			_sfx("deny")
			_set_info("No hint needed — the plate is already exposed.")
			return
		var prev_lines := state.lines_done
		var res: Dictionary = state.apply_hint(cell)
		if str(res.get("result", "")) == "invalid":
			return
		if str(res.get("result", "")) == "hinted":
			res["line_gain"] = state.lines_done - prev_lines
		var st := int(res.get("state", 0))
		_handle_press_result(res)
		if str(res.get("result", "")) == "hinted" and board_view != null:
			board_view.play_hint(cell, st)
		if str(res.get("result", "")) != "level_complete":
			_set_info("Hint: row %d, col %d · %s · %d/%d silver · %d/14 lines · %d hint%s used" % [cell / 7 + 1, cell % 7 + 1, "expose silver" if st == 1 else "scratch a cross", state.filled_count, state.par, state.lines_done, state.level_hints, "" if state.level_hints == 1 else "s"])
		if str(res.get("result", "")) == "hinted":
			_meta_save_soft()'''
new_hint = '''		var h: Dictionary = state.find_hint()
		var cell := int(h.get("cell", -1))
		if cell < 0:
			if board_view != null:
				board_view.clear_hint()
			_sfx("deny")
			_set_info("No hint needed — every open pipe is already turned true.")
			return
		var res: Dictionary = state.apply_hint(cell)
		if str(res.get("result", "")) == "invalid":
			return
		var rot := int(res.get("rot", 0))
		_handle_press_result(res)
		if str(res.get("result", "")) != "level_complete" and board_view != null:
			board_view.play_hint(cell, rot)
		if str(res.get("result", "")) == "hinted":
			_meta_save_soft()'''
rep(old_hint, new_hint)

rep('"One mark wound back. The plate is as it was. UNDO is free."', '"One quarter-turn wound back. The pipes are as they were. UNDO is free."')
rep('_ov_label(vbox, "The Dark Room", _fs(17), COL_TEXT, FONT_SERIF)', '_ov_label(vbox, "The Waterworks", _fs(17), COL_TEXT, FONT_SERIF)')
rep('"Chapter %s · Plate %d of %d"', '"Chapter %s · Panel %d of %d"')
rep('"RESTART THIS PLATE"', '"RESTART THIS PANEL"')
rep('"The plate is reset. Every other opened plate stays open."', '"The panel is reset. Every other restored panel stays open."')

old_stuck = '''	_ov_label(vbox, "THE PLATE WAITS", _fs(9), COL_ACCENT, FONT_BOLD)
	_ov_label(vbox, "Nothing is lost in the dark room.", _fs(16), COL_TEXT, FONT_SERIF)
	_ov_label(vbox, "No mark costs you anything and every plate is solvable by logic alone. UNDO and RESTART PLATE are always free: step back one mark, or begin this plate again with every other developed plate kept safe.", _fs(9), COL_DIM, FONT_ITALIC, HORIZONTAL_ALIGNMENT_LEFT, 3)
	_ov_spacer(vbox, 3)
	_ov_button(vbox, "UNDO ONE MARK", _on_stuck_undo, true, _fs(10), COL_ACCENT)
	_ov_button(vbox, "RESTART THIS PLATE", _on_stuck_restart, false, _fs(10), COL_DIM)
	_ov_label(vbox, "The red lamp stays lit. So does the silver.", _fs(8), COL_FAINT, FONT_ITALIC)'''
new_stuck = '''	_ov_label(vbox, "THE PANEL WAITS", _fs(9), COL_ACCENT, FONT_BOLD)
	_ov_label(vbox, "Nothing is lost in the valve hall.", _fs(16), COL_TEXT, FONT_SERIF)
	_ov_label(vbox, "Every quarter-turn is free to take back and every panel has one exact route from Intake to Outfall. UNDO and RESTART PANEL are always free: step back one turn, or begin this panel again with every other restored panel kept safe.", _fs(9), COL_DIM, FONT_ITALIC, HORIZONTAL_ALIGNMENT_LEFT, 3)
	_ov_spacer(vbox, 3)
	_ov_button(vbox, "UNDO ONE TURN", _on_stuck_undo, true, _fs(10), COL_ACCENT)
	_ov_button(vbox, "RESTART THIS PANEL", _on_stuck_restart, false, _fs(10), COL_DIM)
	_ov_label(vbox, "The river is patient. So is the brass.", _fs(8), COL_FAINT, FONT_ITALIC)'''
rep(old_stuck, new_stuck)
rep('_set_info("One mark wound back. UNDO is free.")', '_set_info("One quarter-turn wound back. UNDO is free.")')

old_howto = '''	_ov_label(vbox, "HOW TO DEVELOP A PLATE", _fs(9), COL_ACCENT, FONT_BOLD)
	_ov_label(vbox, "Let the silver rise out of the glass", _fs(18), COL_TEXT, FONT_SERIF)
	_ov_label(vbox, "Each plate is a seven-by-seven silver-gelatine glass negative. The numbers at the left of every row and above every column tell you which runs of silver cells belong in that line, in order — for example 2 1 2 means two silver, a gap, one silver, a gap, then two silver.", _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "Tap a cell once to expose it as silver. Tap it again to scratch a copper cross and rule it out. Tap a third time to clear it. When a row and a column meet its clues, you place the next run by logic — crossing out the gaps is as useful as filling the silver.", _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "A row or column clue turns gold when its run is exactly right. Every plate has one unique picture and exactly one solution. When all forty-nine cells match it and all fourteen lines are gold, the plate is developed and the picture rises.", _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "No timer, no move limit and no way to lose: UNDO, RESTART PLATE and HINT are always free. HINT fills the next correct cell for you. Finish without a hint for a CLEAN DEVELOP.", _fs(9), COL_GREEN, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "Every fourth plate completes a chapter and asks what Edith will do with the evidence she has uncovered: DEVELOP the plate before the whole wharf, or keep it DARK for a slower court. Six choices decide which of two endings Crosskeys Wharf remembers.", _fs(9), COL_DIM, FONT_ITALIC, HORIZONTAL_ALIGNMENT_LEFT, 2)'''
new_howto = '''	_ov_label(vbox, "HOW TO RESTORE A PANEL", _fs(9), COL_ACCENT, FONT_BOLD)
	_ov_label(vbox, "Turn the brass until the river finds the outfall", _fs(17), COL_TEXT, FONT_SERIF)
	_ov_label(vbox, "Each panel is a seven-by-seven grid of brass valve tiles. Every tile holds a pipe with openings on some of its four sides — two openings on the true route, one capped stub off it. Water enters at the INTAKE in the top-left corner and must reach the OUTFALL in the bottom-right.", _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "Tap any tile to turn it 90 degrees clockwise. A wet pipe glows bright cyan; it fills the next tile only when both facing ends are open. Work upstream from the Intake: the glowing water shows you exactly where the route has reached, and the dark tiles beside it show where a cap is blocking the line.", _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "When water reaches the OUTFALL the panel is restored and the pressure gauge fills. Every panel has one exact route. Fewer turns give a better score, and finishing in the par number of turns with no hint earns a CLEAN FLOW.", _fs(9), COL_TEXT, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "No timer, no move limit and no way to lose: UNDO, RESTART PANEL and HINT are always free. HINT turns one misaligned route tile a quarter-turn toward its true position.", _fs(9), COL_GREEN, FONT_SERIF, HORIZONTAL_ALIGNMENT_LEFT, 2)
	_ov_label(vbox, "Every fourth panel completes a chapter and asks what Nora will do with the evidence she has uncovered: OPEN the waterworks before the whole town, or KEEP the gate sealed for a slower inquiry. Six choices decide which of two endings Northmoor remembers.", _fs(9), COL_DIM, FONT_ITALIC, HORIZONTAL_ALIGNMENT_LEFT, 2)'''
rep(old_howto, new_howto)

rep('''	if cid == "edith" or cid == "gideon":
		return true''', '''	if cid == "nora" or cid == "silas":
		return true''')
rep('_ov_label(vbox, "THE PEOPLE OF CROSSKEYS WHARF", _fs(9), COL_ACCENT, FONT_BOLD)', '_ov_label(vbox, "THE PEOPLE OF NORTHMOOR", _fs(9), COL_ACCENT, FONT_BOLD)')
rep('_ov_label(vbox, "Who kept the negative?", _fs(18), COL_TEXT, FONT_SERIF)', '_ov_label(vbox, "Who turned the valves?", _fs(18), COL_TEXT, FONT_SERIF)')
rep('for cid in ["edith", "gideon", "hester", "aurelian"]:', 'for cid in ["nora", "silas", "beatrice", "talbot"]:')
rep('"Not yet met. Release more silver squares to learn their part in what happened on Crosskeys Wharf in 1899."', '"Not yet met. Restore more panels to learn their part in what happened at Northmoor Waterworks in 1921."')
rep('"Still safelight, steady silver dust, no pulsing clues or drifting particles."', '"Still water, no flowing highlights, no pulsing tiles or drifting droplets."')
rep('"Stronger borders around silver cells, the glass plate and story scenes."', '"Stronger borders around valve tiles, the brass panel and story scenes."')
rep('"Darkroom hum, water in the trays, silver ticks and low chimes."', '"Storm drone, turning brass, running water and low chimes."')

io.open(p, 'w', encoding='utf-8', newline='\n').write(s)
print('done', len(s))