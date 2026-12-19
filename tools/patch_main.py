import io
p = r'C:\Users\xing\ho-review\waterworks\app\scripts\main.gd'
s = io.open(p, encoding='utf-8').read()
reps = [
    ('Hidden Ones: The Dark Room — scene shell, story flow, overlays,\n## audio and pointer UI for the 7x7 silver-gelatine silver square plates.',
     'Hidden Ones: The Waterworks — scene shell, story flow, overlays,\n## audio and pointer UI for the 7x7 rotating brass valve panels.'),
    ('PlateState = preload("res://scripts/plate_state.gd")', 'PipeState = preload("res://scripts/pipe_state.gd")'),
    ('var state: PlateState', 'var state: PipeState'),
    ('user://dark_room_capture_save.json', 'user://waterworks_capture_save.json'),
    ('user://dark_room_test_save.json', 'user://waterworks_test_save.json'),
    ('TAP: expose silver · AGAIN: scratch a cross · AGAIN: clear · Fill to the row and column clues', 'TAP a tile to turn its brass pipe 90° · Connect INTAKE to OUTFALL'),
    ('No timer · No ads · No in-app purchases · Offline', 'No timer · No ads · No in-app purchases · Plays offline'),
    ('"HIDDEN ONES"', '"HIDDEN ONES"'),
    ('"The Dark Room", _fs(22)', '"The Waterworks", _fs(22)'),
    ('A story-rich picture mystery · 6 chapters · 24 silver plates', 'A story-rich pressure mystery · 6 chapters · 24 brass valve panels'),
    ('"BEGIN THE DEVELOPING"', '"BEGIN THE NIGHT WATCH"'),
    ('"CHAPTER %s · PLATE %d OF %d"', '"CHAPTER %s · VALVE %d OF %d"'),
    ('"PLATE %02d / %d"', '"PANEL %02d / %d"'),
    ('"PLATE %d OF %d  ·  %s"', '"PANEL %d OF %d  ·  %s"'),
    ('"BEGIN THE PLATES"', '"BEGIN THE PANELS"'),
    ('"HINT and UNDO are free · No timer · No fail state · Every plate has one unique picture"', '"HINT and UNDO are free · No timer · No fail state · Every panel has one exact flow route"'),
    ('str(cast[0]) if cast.size() > 0 else "edith"', 'str(cast[0]) if cast.size() > 0 else "nora"'),
    ('str(cast[1]) if cast.size() > 1 else "gideon"', 'str(cast[1]) if cast.size() > 1 else "silas"'),
]
for a, b in reps:
    if a not in s:
        print('MISS:', a[:70])
    s = s.replace(a, b)
io.open(p, 'w', encoding='utf-8', newline='\n').write(s)
print('ok', len(s))