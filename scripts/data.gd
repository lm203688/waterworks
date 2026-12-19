extends RefCounted
## Static content for Hidden Ones: The Waterworks.
## Story, cast, six chapters, twenty-four 7x7 rotating-pipe panels and two endings.

const LevelData = preload("res://scripts/level_data.gd")

const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const OPEN_NEEDED := 4
const GRID := 7
const CELLS := 49

const STORE_COPY := {
	"tagline": "The river keeps what the valves let through.",
	"line": "A story-rich pressure mystery at Hollow Carr",
}

const CHARACTERS := {
	"nora": {
		"name": "NORA QUILL",
		"role": "Hydraulic engineer - Arthur Quill's daughter",
		"bio": "Thirty-one. Nora was nineteen when her father Arthur died in the Northmoor valve hall and the inquest called him a drunk who opened the flood gate on a typhoid reservoir. She left Hollow Carr the same week, trained as a hydraulic engineer in Manchester, and has spent eleven years designing clean mains for towns that never heard her surname. Then a brass valve tag arrived in a solicitor's envelope with four words in her father's hand: OPEN THE THIRD GATE. She crossed the moors on the midnight mail train.",
		"coat": Color(0.12, 0.19, 0.22),
		"skin": Color(0.94, 0.81, 0.69),
		"hair": Color(0.46, 0.20, 0.12),
		"hat": Color(0.16, 0.30, 0.34),
		"color": Color(0.56, 0.84, 0.90),
	},
	"silas": {
		"name": "SILAS MOTE",
		"role": "Night stoker - Twenty years at the pumps",
		"bio": "Forty-six. Silas has fed the boilers at Northmoor since he was a lad of twenty. On the night of 14 January 1921 he was on the pump floor when Hensley Talbot's clerk came down with a coal chit and turned the Black Fen valve by hand. Silas said so at the inquest. The record of his evidence was later lost. He has kept the brass coal ticket in his boot ever since and has never once let the boiler fire go out before dawn.",
		"coat": Color(0.23, 0.16, 0.12),
		"skin": Color(0.88, 0.73, 0.60),
		"hair": Color(0.16, 0.13, 0.12),
		"hat": Color(0.34, 0.20, 0.12),
		"color": Color(0.98, 0.66, 0.38),
	},
	"beatrice": {
		"name": "DR. BEATRICE RYE",
		"role": "Medical officer - Keeper of the true death list",
		"bio": "Forty. Dr. Rye was the young district physician who attended Hollow Carr's wells in the winter of 1921. Hensley Talbot's solicitor laid a forged note of her father's debts on her desk and asked her to sign forty-three certificates as winter fever. She signed them, then copied every true name in a private blue book. She has attended the anniversary vigil at the empty reservoir every January since and has never once opened that book in public - until tonight.",
		"coat": Color(0.15, 0.23, 0.23),
		"skin": Color(0.95, 0.84, 0.74),
		"hair": Color(0.15, 0.13, 0.14),
		"hat": Color(0.10, 0.16, 0.18),
		"color": Color(0.62, 0.88, 0.78),
	},
	"talbot": {
		"name": "HENSLEY TALBOT",
		"role": "Chairman of the Water Board - Owner of Talbot's Tannery",
		"bio": "Fifty-seven. The man who was young treasurer of the Water Board in 1921 and is now its chairman. His tannery paid eleven shillings a night to draw unfiltered water from the Black Fen line, saving coal for the town while he blamed a dead engineer for the sickness that followed. At a quarter to four this morning he will open the new reservoir with a brass ribbon and a speech already printed in the county paper.",
		"coat": Color(0.14, 0.15, 0.19),
		"skin": Color(0.88, 0.76, 0.64),
		"hair": Color(0.62, 0.60, 0.58),
		"hat": Color(0.09, 0.10, 0.14),
		"color": Color(0.92, 0.76, 0.48),
	},
}

const ENDINGS := {
	"develop": {
		"title": "RESTORE THE WATERWORKS",
		"sub": "The town drinks from an honest pipe.",
		"body": "At 3:45 Nora opens the last brass valve and allows the clean water to take the pressure. In the pump hall the twenty-four record panels rise bright and certain, each one showing the gate it connected to, each one signed by the man who had turned it. Hensley Talbot walks in with the county reporter and his printed speech, and Silas Mote answers him by holding up the coal ticket from 1921: eleven shillings, one night, the Black Fen valve open. Dr. Rye opens her blue book on the inspection table and reads forty-three names that were never winter fever. The town clerk, the coroner's man and the newspaper telephonist all write down the same numbers. The Third Gate stays open, but to a filtered main now; the Black Fen culvert is bricked shut before noon. Arthur Quill's name is restored to the plaque in the pump hall in letters that do not come off. The old works are not auctioned; they become a public trust with Nora as chief engineer, Silas as keeper of the fires, and Dr. Rye as medical officer. Every winter they test the water together before the town drinks it, and every January the forty-three names are read from the pump steps. The river keeps nothing now; whatever it carries, the valves show it. CLEAN WATER, HONEST PIPE.",
	},
	"dark": {
		"title": "SEAL THE WATERWORKS",
		"sub": "Some pipes must stay dry until the right hands turn them.",
		"body": "At 3:45 Nora closes the Third Gate and lets the pressure fall into the dark. The twenty-four panels go cold one by one while the boilers bank their fires. Hensley Talbot arrives with the reporter and finds a sealed plant; he cuts the ribbon himself and declares the new reservoir open, while Nora, Silas and Dr. Rye carry the valve records out through the flood arch in a boiler crate. The truth does not go to the county paper, but it does not stay in a forged ledger either: Dr. Rye's blue book, the coal ticket and the twenty-four brass record plates travel north to a Manchester solicitor who once hired Nora as a clerk. The old works are locked behind iron gates and the town drinks from the new main for a winter. One day the inquiry is reopened, the names are read, and the Third Gate turns in the right hands. Until then the sealed pipes hold their evidence dry behind cold brass. The river keeps what the valves let through; tonight it lets nothing through to Talbot's men. THE PRESSURE WAITS.",
	},
}

const CHAPTERS := [
	{
		"num": "I",
		"title": "The Intake Gate",
		"room": "The Intake House - 2:05 a.m.",
		"tint": Color(0.045, 0.085, 0.110),
		"accent": Color(0.54, 0.86, 0.90),
		"intro": [
			["narrator", "The midnight mail train leaves Nora Quill at Hollow Carr Halt in a rain that tastes of iron. Northmoor Waterworks stands on the ridge above the old reservoir, its intake house black against the clouds. A single gas lamp burns over the brass doors. At 3:45 Hensley Talbot will open the new reservoir with a speech and the whole county will read his version of 1921 in the morning paper."],
			["nora", "My father's valve tag arrived at my office last week, wrapped in a page torn from an engineering notebook: OPEN THE THIRD GATE. Eleven years ago this town buried him a drunk, and forty-three of its people before him. One night engineer cannot flick a valve by accident. A pipe either lines up or it does not."],
			["silas", "Miss Quill. I am Silas Mote - I stoked the boilers the night they wrote your father's name in the record. The valve hall has been left dry since the closing order, but somebody has turned every brass panel in the intake house. I saw a light down here Tuesday. They are not all the way back to the old line yet."],
			["nora", "Then we turn them back one panel at a time. Each tile carries a brass tube with two openings or a capped stub. Tap it to turn it a quarter-turn. When a wet pipe meets an open end, the river shows us the way. When it reaches the outfall at the far corner, the panel breathes again."],
		],
		"choice": {
			"prompt": "Behind the fourth panel a brass tally ticket drops out: the Intake Gate wheel has been loosened on purpose, and the rising main from Black Fen still holds water. If you open the intake and let the town draw from its own old main tonight, every pump in Hollow Carr will knock and every cistern will fill before dawn. If you leave it shut, the evidence stays dry and no one has to explain a dead engineer opening a dead valve.",
			"left": {
				"label": "OPEN THE INTAKE GATE",
				"desc": "Lift the old intake sluice and let the town main take pressure again. Every tap in Hollow Carr will sputter at once, and the night watchman will know the old works are awake.",
			},
			"right": {
				"label": "KEEP THE INTAKE SHUT",
				"desc": "Leave the sluice down and work in the valve hall's own water. The town will sleep on the new main until Talbot's speech, and no one will see a light on the ridge.",
			},
		},
		"outro": {
			"develop": [
				["silas", "The gallery is shaking! The old main has just come up to pressure, Miss Quill. Somebody up by the market will turn on a tap and hear the difference before Talbot has finished breakfast."],
				["narrator", "Down in the town, a single window lights up across the reservoir road. Then another. The old pumps knock twice against the cold brass, a sound no one has heard from Northmoor in eleven years."],
			],
			"dark": [
				["silas", "Not a drop past the intake. Smart, for now. The watchman will report a dry house and Talbot will sleep through his own speech."],
				["narrator", "You draw the sluice shut and wrap the tally ticket in your handkerchief. Above the valve hall the ridge is silent, but the old water is awake in the pipes below, waiting to be asked."],
			],
		},
	},
	{
		"num": "II",
		"title": "The Filter Beds",
		"room": "The Filter Beds - 2:28 a.m.",
		"tint": Color(0.050, 0.105, 0.100),
		"accent": Color(0.62, 0.90, 0.78),
		"intro": [
			["narrator", "The filter beds lie in a long glass-roofed hall over a field of clean sand and gravel. Every bed has been raked white for the inspection. One bed at the far end is still dark and wet, and when Nora lifts its inspection hatch the smell of the river comes up black and sour - not reservoir water at all."],
			["nora", "This water is from the old Black Fen drain. Someone has run a temporary main straight into the filtered side. The new reservoir is not filtering what the town will drink; it is filtering whatever Talbot's tannery leaves in the fen."],
			["silas", "That is the line we used to call the Tannery Pipe. It was never on the town plans. It has been here all along, and it draws eleven feet from the bottom of the fen where the pauper graves drain."],
			["beatrice", "Miss Quill - I am Beatrice Rye. I signed the certificates after the flood, and I have known for eleven years that every one of them was written false. If that drain ran in 1921, then forty-three people died not of winter fever but of what these filter beds were built to stop."],
		],
		"choice": {
			"prompt": "At the second panel a chain of brass sample bottles has been left hanging above the wet bed, each one stamped with the date 14 JAN 1921. The bed's storm bell hangs beside the walkway, connected to every filter house on the ridge. Ring it and the night crews will leave their fires and come up to see what has been running under the clean sand; stay silent and the beds keep their secret until the morning inspection.",
			"left": {
				"label": "RING THE FILTER BELL",
				"desc": "Strike the storm bell and bring the night crews to the beds. Men who have raked sand for twenty years will know at one smell what water is under the filters.",
			},
			"right": {
				"label": "KEEP THE BELL SILENT",
				"desc": "Bottle the sample and let the night crews keep their fires. When the doors open at dawn, the inspection party will find the filter hall quiet and spotless.",
			},
		},
		"outro": {
			"develop": [
				["beatrice", "Listen to them running on the gravel. The men know that smell. One of them has already taken off his coat to reach the pump wrench."],
				["narrator", "Lanterns come across the filter yard in a long line. The storm bell swings above the beds and the wet black sand lies open to every eye beneath its light."],
			],
			"dark": [
				["silas", "The bell rope is slack. Nobody comes. The inspector will walk across in his good boots and smell nothing but washing powder."],
				["narrator", "You lay the brass sample bottle in your coat and step back into the shadow of the glass roof. Below the clean sand, the Black Fen line goes on pulling its dark water."],
			],
		},
	},
	{
		"num": "III",
		"title": "The Lime Loft",
		"room": "The Dosing Loft - 2:52 a.m.",
		"tint": Color(0.095, 0.090, 0.060),
		"accent": Color(0.98, 0.76, 0.40),
		"intro": [
			["narrator", "The dosing loft smells of chalk and wet iron. A great tin hopper hangs above the main with its lime chute bolted shut by a padlock new enough to shine. Nobody has dosed this water since the new reservoir began filling. On the wall a chalk board records the weekly doses in a neat hand from last year: every number crossed out and rewritten smaller."],
			["nora", "Clearing a cloudy reservoir needs lime and filtration. Without them the water carries whatever the fen carries. On a clear day, the inspector might pass a bed. On a flood night it would kill. Talbot knew that when he shut the hopper."],
			["beatrice", "I wrote the winter-fever certificates a week after the flood. The sick came from streets nearest the old main; the richest house on Reservoir Road, which drew bottled water, had not a single case. I knew what that meant and still signed. I would like to be useful to the truth tonight."],
			["silas", "The boiler men all know the dosing hopper. There is a spare chute behind it. But the lime will burn a man's hands if he is careless. We will not open it unless you say the word."],
		],
		"choice": {
			"prompt": "Behind the third panel, the ledger of lime deliveries is still hanging from the loft rail. The entries for January 1921 have been razored out. If you open the dosing hopper and dump the reserve lime now, the main runs cloudy white for ten minutes and every drain on the ridge will show it; if you leave it sealed, Talbot's inspection sees a dry loft and a clean story.",
			"left": {
				"label": "OPEN THE LIME HOPPER",
				"desc": "Break the new padlock and let twenty-four tons of reserve lime fall into the main. The water will run white enough for every window in Hollow Carr to see.",
			},
			"right": {
				"label": "LEAVE THE HOPPER SEALED",
				"desc": "Pocket the razored ledger and keep your hands clean. The inspection party will find a bolted hopper; no one can claim you tampered with the works.",
			},
		},
		"outro": {
			"develop": [
				["silas", "Aye, that is how good lime goes down. White as milk! Look at the vents - it is coming out of every pore in the building."],
				["narrator", "The dosing loft fills with a soft chalk-dust glow. From the ridge road, a woman in a night shawl stops under the lamp and stares as white water pours from the old overflow pipe."],
			],
			"dark": [
				["beatrice", "Sealed and silent. But a razored ledger is itself a witness. I have learned to keep such things where they cannot be razored again."],
				["narrator", "You fold the ledger leaf into Dr. Rye's blue book. The hopper hangs above the dark main like a closed bell, and somewhere below the pipes knock once and go still."],
			],
		},
	},
	{
		"num": "IV",
		"title": "The Pump Hall",
		"room": "The Pump Hall - 3:08 a.m.",
		"tint": Color(0.075, 0.070, 0.095),
		"accent": Color(0.86, 0.72, 0.98),
		"intro": [
			["narrator", "The pump hall is the heart of Northmoor: two great beam engines painted dark green, their flywheels tall as a house. The fires have been banked low for the closing, but the brass makers' plates on the cylinders carry new screws. Someone has lifted them tonight. Behind the first plate, where the works number should be, sits a folded carbon copy of an instruction letter."],
			["nora", "This letter carries Hensley Talbot's signature. 'When the new reservoir fills, draw the town supply from the Black Fen line and keep the pumps on low. Charge all coal to the night engineer.' My father never had a coal allowance. Talbot did."],
			["silas", "I was standing on these flags when the clerk turned the Black Fen valve. He gave me a coal ticket to carry and told me to forget it. I kept it instead. Twenty years feeding these boilers, and not once did I see a Talbot pay for his own heat."],
			["nora", "The main from the low lift is still live. If I set the pumps to their old sequence, the town's water comes up to pressure clean. If I reverse them, I can pull the fen water back out of the beds and hold it in the reservoir for the inspector."],
		],
		"choice": {
			"prompt": "At the fourth panel the flywheel brake is tied with a strip of Tarran's Ribbon - the ceremonial cord from the new works. A pressure whistle sits on the pump head. Sound it and the market fire brigade, the clerks and the newspaper man will come up the ridge thinking the new reservoir has burst; keep it quiet and let Talbot's ceremony be the first word anyone hears.",
			"left": {
				"label": "SOUND THE PRESSURE WHISTLE",
				"desc": "Pull the brass whistle cord and let the pump hall roar across Hollow Carr. Men will run up the ridge expecting a burst main and arrive to see the record for themselves.",
			},
			"right": {
				"label": "STAY IN THE PUMP HALL",
				"desc": "Keep the whistle silent and the plans hidden. The morning ceremony will look orderly, and you will still have the carbon copy in your pocket.",
			},
		},
		"outro": {
			"develop": [
				["silas", "There she goes! The old whistle woke every dog from the market to the mill. That is the sound I hired on for, Miss Quill."],
				["narrator", "The pressure whistle cuts through the rain. Lights come on up Reservoir Road, and a knot of men in fire brigade coats begins to climb the ridge road at a run."],
			],
			"dark": [
				["silas", "Quiet yet. Only the flywheel hears you. Still, a carbon copy keeps better than a memory."],
				["narrator", "You fold the letter into the blue book and lay your hand on the cold brake wheel. Above the pump hall the rain moves across the county like an audience leaving early."],
			],
		},
	},
	{
		"num": "V",
		"title": "The Flood Arch",
		"room": "The Flood Arch - 3:28 a.m.",
		"tint": Color(0.085, 0.060, 0.080),
		"accent": Color(0.98, 0.62, 0.58),
		"intro": [
			["narrator", "The flood arch is the oldest part of Northmoor: a brick tunnel under the reservoir wall, black with moss, where the overflow has run for a hundred years. A low iron door at its end is chained with three locks. On the third lock hangs a brass tally tag - the same shape as the one in Nora's hand."],
			["nora", "Three locks, three keys. The Water Board kept one, the town one, and my father one. No single man could open the Black Fen culvert alone. Talbot needed two men on this chain, and he needed a dead engineer to hang it on."],
			["beatrice", "When the flood came, I was called up from the village to certify the dead. Forty-three bodies laid out along this wall. The coroner's sheet said winter fever because the register said the reservoir was clean. Here is the true list - four names, then forty more."],
			["silas", "The arch water is clean rain off the moors. It never went through the fen. If the old works were reopened, this would be the first honest water in Hollow Carr since 1921."],
		],
		"choice": {
			"prompt": "Behind the fifth panel, the chained flood door is loose enough to swing. Beyond it the overflow drops down to the town's old service basin. In an hour Talbot will stand on the new reservoir wall with his ribbon and his inspector. If you unlock the arch and let the clean overflow into the town basin, the town gets one last honest flood tonight; if you leave the chain, the door stays shut for a later court.",
			"left": {
				"label": "UNLOCK THE FLOOD ARCH",
				"desc": "Strike the three locks and let the moor water down the old arch into Hollow Carr's basin. Every well and horse trough will run clean before dawn.",
			},
			"right": {
				"label": "LEAVE THE ARCH CHAINED",
				"desc": "Close the iron door and keep the arch dry. The clean rain continues down the overflow outside the town's pipes, and the chain remains for another hand.",
			},
		},
		"outro": {
			"develop": [
				["beatrice", "The water is going down the old arch. Look at the moss - it is running green and clean. Forty-three names, Nora. Tonight the town gets to know the difference."],
				["narrator", "The first of the three locks falls open with a blow from the stoker's hammer. Cold moor water lifts the moss from the brick and carries it toward the basin in a bright dark ribbon."],
			],
			"dark": [
				["silas", "Chained and silent. It will take a court to open this door. Perhaps it should."],
				["narrator", "You lay the third lock back against the iron and listen to the clean rain run unseen down the outer overflow. Above, on the reservoir wall, a hammer begins to fix the ceremonial ribbon."],
			],
		},
	},
	{
		"num": "VI",
		"title": "The Third Gate",
		"room": "The Valve Hall - 3:42 a.m.",
		"tint": Color(0.060, 0.080, 0.105),
		"accent": Color(1.00, 0.80, 0.50),
		"intro": [
			["narrator", "At the end of the valve hall stands the Third Gate: a wheel of brass the height of a man, its spokes polished by thirty years of hands. Beside it, in an open iron case, hang the twenty-four record panels Nora has brought back to life, each one a thin brass sheet etched with the route of a gate. In the hall outside, the inspector's motor is already in the yard."],
			["talbot", "Miss Quill. I was told an engineer had come up from Manchester. I did not expect Arthur's daughter. Your father opened that gate in 1921, and forty-three poor souls paid for his drink. Be sensible now. Step aside so the inspector can see a closed works, and I will see about a place for you in the new company."],
			["nora", "Four men could turn this wheel alone, Mr. Talbot, and you had two on the arch chain and a clerk on the fen valve. Here are the coal ticket, the carbon letter, and forty-three names my father did not kill. The water does not lie when the valves line up."],
			["beatrice", "The inspector is at the door. Whatever you do with the Third Gate, do it now. The morning paper is with him, and I have brought my blue book."],
		],
		"choice": {
			"prompt": "3:44 a.m. Your hand is on the Third Gate wheel. Twenty-four record panels stand open behind you and the inspection party waits in the hall. Open the gate and send the full clean main into Hollow Carr before Talbot speaks; close it and take the whole record north to a later inquiry, leaving the works sealed and the town to its new reservoir.",
			"left": {
				"label": "OPEN THE THIRD GATE",
				"desc": "Turn the great wheel and send the clean filtered main into Hollow Carr in front of the inspector, the reporter and Hensley Talbot. Let the town drink an honest answer.",
			},
			"right": {
				"label": "KEEP THE THIRD GATE SEALED",
				"desc": "Turn the wheel back to the closed mark and carry the record plates, leaf and blue book north. Let the old works stand dry as a sealed witness for a later court.",
			},
		},
		"outro": {
			"develop": [
				["talbot", "That wheel has not turned in eleven years - you have no authority to - inspector, he has brought a journalist up here, I demand you stop the main at once."],
				["narrator", "The Third Gate turns under Nora's hand with a sound like a cathedral bell. Along the record case the twenty-four brass panels glow clean and gold, every route bright, every lie exposed."],
			],
			"dark": [
				["talbot", "A wise decision, Miss Quill. The inspector will see a sealed gate and a clean new reservoir. This is how a town moves on."],
				["narrator", "You set the wheel at the closed mark and take down the brass record plates. Behind you Talbot welcomes the inspector in; before you, the yard gate opens on the dark road north."],
			],
		},
	},
]

const LEVEL_AFTER = [
	"The Intake Gate clears. Behind the wheel, a brass tally ticket is wedged into the mortar; its date has been scratched out.",
	"The Black Fen Arrow drops from the panel's frame. It points not to the town main, but to a hidden culvert that still runs under fifteen feet of clean sand.",
	"The Brass Tag is restored. Its reverse carries a tiny scratched line of numbers: 3.35 - the last hour of Arthur Quill's shift.",
	"The First Valve turns clean. In its casing lies a folded inspection slip - 11 DEC 1926 - with the word BLACK FEN written twice.",
	"The Sand Bed settles. On the glass inspection hatch a smeared thumbprint of soot belongs to no filter man; it smells of tannery dye.",
	"The Broken Weir shows its gap. A stream of black water is visible through the notch, coming from the old drain.",
	"The Lime Sack opens. Inside the sack, carefully folded, is a shipping receipt signed by Hensley Talbot for forty tons of lime returned unused.",
	"The Overflow Pipe appears. Somebody has fitted a second branch to it, aimed at the Tannery Pipe; the solder is still bright.",
	"The Paper Log comes free. The carbon sheets beneath the torn page show a list of all the water taken by Talbot's Tannery during the flood.",
	"The Pump Crank turns. Behind it, a maker's brass plate has been turned face down; the new screw marks were made tonight.",
	"The Good Coat rises. In its pocket is a coal ticket, dated 14 January 1921, paid from the Water Board's own purse.",
	"The Night Ledger opens. Twelve entries list valves turned at midnight; eleven initials are genuine, the twelfth is a copied hand.",
	"The False Register clears. One page still shows the razor's edge, and four names survive below it in pencil.",
	"The Dead List rises. On its margin Dr. Rye has written beside each entry the well the family drew from.",
	"The Coal Ticket is fixed. Across the back in Silas's hand: 'They paid me 1s 6d to forget this. I never did.'",
	"The Tannery Line drains. In its mouth lies an unused seal, dated 1926, that Talbot's clerk meant to fix to the new reservoir.",
	"The Chained Wheel appears. All three locks hang open by a hair; someone has tried the chain in the last month.",
	"The Black Fold rises. It is a plan of the town's new main; one pipe has been inked over in fresh black ink and marked 'OLD LINE - CLOSE'.",
	"The Flood Arch clears. A line of old lamp brackets runs down the brickwork where lanterns were hung for the dead.",
	"The Third Gate Key turns. Its shank is worn bright on one side, as if used many times in the dark by one stubborn hand.",
	"The Witness Pipe shows a clean seam inside the black iron. The clean water has been waiting behind a single closed valve.",
	"The Drowned List appears in the tray. Forty-three names are etched one beneath another; at the bottom in Nora's hand is Arthur Quill's.",
	"The Last Valve opens and the whole panel glows. All twenty-four brass routes are connected, one bright road from Intake to Outfall.",
	"The First Clean Turn rises clear and white. Behind the panel the full pressure of the clean main begins to move, with one wheel left to decide.",
]

const LEVEL_STORY = [
	{"name": "The Intake Gate", "cast": ["nora", "silas"], "line": ["narrator", "The intake panel is a seven-by-seven grid of brass valve tiles. Water enters at the top-left corner and must reach the outfall at the bottom-right. Tap any tile to turn it a quarter-turn; line up the openings and the flow will show you the path."]},
	{"name": "The Black Fen Arrow", "cast": ["nora", "silas"], "line": ["silas", "The Black Fen Arrow is no town pipe. When the arrow points to the eastern culvert, unfiltered water comes in; when it points west, the reservoir keeps clean. They turned it east the winter of the flood and told the town it was the ice."]},
	{"name": "The Brass Tag", "cast": ["nora", "silas"], "line": ["nora", "This is the tag that came to me in Manchester. The reverse reads 3.35 - my father's last hour on shift. He did not open a gate, Mr. Mote. He closed the one that would have saved Talbot the cost of coal."]},
	{"name": "The First Valve", "cast": ["nora", "silas"], "line": ["silas", "The First Valve has not been touched since they closed the works. Someone has oiled the spindle. And there, under the cap - an inspection slip from this month, with BLACK FEN written twice in a clerk's hand."]},
	{"name": "The Sand Bed", "cast": ["nora", "beatrice"], "line": ["nora", "Six feet of clean sand should stop what the fen carries. A pipe laid under the sand will not. Look at the hatch: a thumbprint of tannery soot, fresh tonight. Dr. Rye, would a doctor know that smell from a sick-room?"]},
	{"name": "The Broken Weir", "cast": ["nora", "beatrice"], "line": ["beatrice", "In 1921 the district nurse told me the sick came by the old line and the rich by bottled water. I called it winter fever because a solicitor stood over me. The weir was broken then too, was it not? Look at the gap - black water still runs through."]},
	{"name": "The Lime Sack", "cast": ["nora", "silas"], "line": ["silas", "No lime means cloudy water, and cloudy water means fever. They bolted the hopper shut so the men on shift could not dose the main. Talbot even returned forty tons unused and took the rebate in his own hand. I signed for the coal that night, not for that."]},
	{"name": "The Overflow Pipe", "cast": ["nora", "silas"], "line": ["nora", "Someone soldered a second branch to this overflow so the tannery could pull clean reservoir water at night. The new solder tells the whole story: the line was built for the flood, and it was built to be hidden before the ceremony."]},
	{"name": "The Paper Log", "cast": ["nora", "beatrice"], "line": ["nora", "Each valve panel carries a record sheet with a carbon leaf. Tear one page and the leaf remains. This leaf lists water drawn for Talbot's Tannery every night of the flood. Forty-three people died drinking what he left in the fen."]},
	{"name": "The Pump Crank", "cast": ["nora", "silas"], "line": ["silas", "Twenty years I have turned this crank. The maker's plate is turned face down tonight. They want the inspector to think the pumps were maintained on low pressure for the town's own good. Low pressure was their own good."]},
	{"name": "The Good Coat", "cast": ["nora", "silas"], "line": ["silas", "This was my good coat on the night of the flood. I hung it in the pump hall and they paid me a shilling and sixpence to say I saw nothing. The coal ticket is still in the pocket. Here - read it yourself."]},
	{"name": "The Night Ledger", "cast": ["nora", "silas"], "line": ["nora", "Eleven men turned valves at midnight and signed their names honestly. The twelfth entry is the Black Fen valve, turned at 3.20 - my father's hour - and the initial is Talbot's copied hand. That is the lie they hung my father with."]},
	{"name": "The False Register", "cast": ["nora", "beatrice"], "line": ["beatrice", "This is the bound register they read at the inquest. They razored the original page and wrote WINTER FEVER across the survivor. Look at the razor edge. Four names survive beneath it in my own pencil. I am ready to read all forty-three."]},
	{"name": "The Dead List", "cast": ["nora", "beatrice"], "line": ["beatrice", "My true list. Beside each name I wrote the well the family drew from. Forty-one of the forty-three were on the Black Fen main. One was the cemetery keeper; the last was Arthur Quill."]},
	{"name": "The Coal Ticket", "cast": ["nora", "silas"], "line": ["nora", "The ticket is stamped from the Water Board's own purse, eleven shillings, one night, January 1921. Talbot did not pay my father to watch the works. He paid to make sure no one turned the Black Fen line off."]},
	{"name": "The Tannery Line", "cast": ["nora", "beatrice"], "line": ["nora", "The Tannery Line runs straight from the fen to Talbot's vats and back to the town, so his dye always ran clean. Dr. Rye, every death belongs to that pipe. We can show it without a word of accusation: the plan speaks."]},
	{"name": "The Chained Wheel", "cast": ["nora", "silas"], "line": ["silas", "Three locks on the flood arch, three keys: one for the Board, one for the town, one your father kept. The chain has been tried recently. Talbot is afraid somebody will come back and fit the key that opens his lie."]},
	{"name": "The Black Fold", "cast": ["nora", "beatrice"], "line": ["nora", "The new town main is drawn in fine ink, but here is the old line inked over in Talbot's own hand: OLD LINE - CLOSE. They plan to announce the reservoir as pure and leave the town drinking from the fen through a closed pipe."]},
	{"name": "The Flood Arch", "cast": ["nora", "silas"], "line": ["silas", "The arch is where they laid them out, forty-three in a row under lanterns. The water under the arch is clean moor rain. It has waited eleven years behind these three locks. Say the word, Miss Quill, and I will swing the hammer."]},
	{"name": "The Third Gate Key", "cast": ["nora", "beatrice"], "line": ["nora", "This is the key my father kept on his watch chain. The shank is worn on one side only: he spent his last half-hour turning this wheel toward CLOSED while their man turned the fen valve the other way."]},
	{"name": "The Witness Pipe", "cast": ["nora", "silas"], "line": ["nora", "Clean water has been waiting in the reservoir behind a single valve. When the panels line up, the Third Gate can send it to the town - no filter beds needed for rain off the moor, no tannery line, no lies."]},
	{"name": "The Drowned List", "cast": ["nora", "beatrice"], "line": ["beatrice", "Forty-three names. I have carried them eleven years and never spoken one aloud in public. At a quarter to four, if you open the gate and I open this book, they will become the town's own record, not my secret."]},
	{"name": "The Last Valve", "cast": ["nora", "silas"], "line": ["nora", "The Last Valve connects the twenty-four record panels into one bright line from Intake to Outfall. When it clears, every route is restored. The only question left is the Third Gate wheel - and who will see it turn."]},
	{"name": "The First Clean Turn", "cast": ["nora", "talbot"], "line": ["talbot", "Miss Quill. The inspector is in the yard, the morning paper is at the door, and the whole county is waiting for a ribbon. Put down that valve tag. There is still time for this to end quietly, with nobody hurt and nothing written down."]},
]


static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]


static func level(ci: int, li: int) -> Dictionary:
	var g := clampi(ci * LEVELS_PER_CHAPTER + li, 0, TOTAL_LEVELS - 1)
	var story: Dictionary = LEVEL_STORY[g]
	var raw: Dictionary = LevelData.LEVELS[g]
	return {
		"index": g,
		"number": int(raw["number"]),
		"name": str(story["name"]),
		"cast": story["cast"],
		"line": story["line"],
		"after": LEVEL_AFTER[g],
		"masks": raw["masks"],
		"initial_rot": raw["initial_rot"],
		"solution_rot": raw["solution_rot"],
		"active": str(raw["active"]),
		"path_len": int(raw["path_len"]),
		"par": int(raw["par"]),
	}


static func scene(ci: int, li: int) -> Dictionary:
	return level(ci, li)


static func speaker_name(sid: String) -> String:
	if sid == "narrator":
		return "THE WATERWORKS"
	if CHARACTERS.has(sid):
		return str(CHARACTERS[sid]["name"])
	return sid.to_upper()


static func speaker_color(sid: String) -> Color:
	if CHARACTERS.has(sid):
		return CHARACTERS[sid]["color"]
	return Color(0.54, 0.86, 0.90)