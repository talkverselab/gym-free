"""Per-exercise prompt material for ``ai_animate.py``.

``MOTIONS[id]`` has

- ``muscles``: the muscle groups shaded red in this exercise's plates. Named in
  every clip's prompt so the red shading stays put instead of wandering.
- ``pairs``: one sentence per key-frame pair (plate N -> plate N+1), i.e.
  ``len(pairs) == rasterFrames[id] - 1``. Each describes exactly and only the
  motion between those two plates; the video model fills 3 s with whatever the
  prompt allows, so everything that must stay still is said explicitly.

Written from the plates themselves (``art/plates``), not from the exercise's
textbook form, so the text matches what the model is asked to connect.
"""

STILL = 'Everything not mentioned stays exactly still.'

MOTIONS: dict[str, dict] = {
    # ---------------------------------------------------------------- bands
    'band_press': {
        'muscles': 'front and side shoulders, triceps, quadriceps',
        'pairs': [
            'Standing on the band, hands at shoulder height holding the ends, she presses both hands straight up to just above head height, elbows extending.',
            'She finishes the press: both arms lock out fully overhead, the band pulled taut in a straight line from her feet. Feet and torso stay fixed.',
        ],
    },
    'band_pullapart': {
        'muscles': 'rear shoulders, upper back between the shoulder blades',
        'pairs': [
            'Arms extended straight forward at shoulder height holding the band; she begins to pull the ends apart, hands moving outward, elbows staying straight.',
            'She completes the pull-apart: arms open wide to a T, band stretched across the chest, shoulder blades squeezed together. Torso and legs stay fixed.',
        ],
    },
    'band_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Seated on the floor, legs straight, band looped around the feet, arms extended forward; she pulls the band toward her body, elbows bending and travelling back.',
            'She finishes the row: hands reach the sides of the ribs, elbows behind the torso, shoulder blades squeezed. Legs and upright torso stay still.',
        ],
    },
    # ---------------------------------------------------------------- bodyweight
    'bicycle_crunch': {
        'muscles': 'abdominals, obliques, hip flexors',
        'pairs': [
            'Lying on her back, hands behind her head, she twists her torso and brings one elbow toward the opposite knee while that knee draws in and the other leg extends.',
            'She switches sides: the torso twists the other way, the opposite elbow and knee come together, the first leg extends straight. Head stays off the floor.',
        ],
    },
    'bird_dog': {
        'muscles': 'lower back, glutes, abdominals',
        'pairs': [
            'On hands and knees with a flat back, she extends one arm straight forward and the opposite leg straight back until both are level with the torso.',
            'She holds the extended line and stretches it slightly further, arm and leg fully straight and parallel to the floor. Supporting hand and knee do not move.',
        ],
    },
    'bulgarian_split_squat': {
        'muscles': 'quadriceps, glutes, hamstrings of the front leg',
        'pairs': [
            'Standing in a split stance with the rear foot resting on the bench behind her, hands on hips, she bends the front knee and lowers her hips straight down.',
            'She continues down until the front thigh is parallel to the floor and the rear knee nearly touches the floor, torso upright. Feet and bench do not move.',
        ],
    },
    'burpee': {
        'muscles': 'quadriceps, glutes, chest, front shoulders, triceps, abdominals',
        'pairs': [
            'From standing upright, she bends her knees and hips and lowers into a deep crouch, placing both palms flat on the floor just in front of her feet. Her feet stay planted the whole time; no hop, no jump.',
            'From the crouch with palms on the floor, she jumps both feet straight back together and lands in a straight-arm plank, body in one straight line from head to heels. Her hands do not move.',
        ],
    },
    'calf_raise_bw': {
        'muscles': 'calves',
        'pairs': [
            'Standing tall with hands on hips, she rises onto the balls of her feet, heels lifting off the floor, body moving straight up.',
            'She rises to the very top, heels as high as possible, ankles fully extended, balance steady. Hips, torso and arms do not change.',
        ],
    },
    'chair_dip': {
        'muscles': 'triceps, front shoulders, chest',
        'pairs': [
            'Hands on the edge of the bench behind her, legs extended forward with heels on the floor, arms straight; she bends her elbows and lowers her hips straight down.',
            'She lowers until the elbows are bent near ninety degrees, hips just above the floor, then holds the bottom. Hands and heels do not move.',
        ],
    },
    'dead_bug': {
        'muscles': 'abdominals, hip flexors',
        'pairs': [
            'Lying on her back with knees bent over the hips and arms pointing at the ceiling, she extends one arm overhead toward the floor and the opposite leg straight out, low over the floor.',
            'She returns that arm and leg to the start and extends the other arm overhead and the other leg out, lower back pressed to the floor.',
        ],
    },
    'diamond_pushup': {
        'muscles': 'triceps, inner chest',
        'pairs': [
            'In a straight-arm plank with hands together under the chest, thumbs and index fingers forming a diamond, she bends her elbows and lowers her chest toward her hands, body in one straight line.',
        ],
    },
    'glute_bridge': {
        'muscles': 'glutes, hamstrings',
        'pairs': [
            'Lying on her back with knees bent and feet flat, arms at her sides, she drives through her heels and lifts her hips off the floor.',
            'She lifts until hips, knees and shoulders form a straight line, glutes squeezed at the top. Shoulders and feet stay on the floor.',
        ],
    },
    'good_morning_bw': {
        'muscles': 'hamstrings, glutes, lower back',
        'pairs': [
            'Standing tall with hands behind her head, she hinges at the hips, pushing them back and bowing the flat torso forward, knees only slightly bent.',
            'She continues the hinge until the torso is nearly parallel to the floor, back flat, hips pushed far back. Feet stay planted.',
        ],
    },
    'hollow_hold': {
        'muscles': 'abdominals, hip flexors',
        'pairs': [
            'Lying flat on her back with arms overhead, she lifts her shoulders and straight legs a little off the floor, lower back pressed down.',
            'She raises the arms and legs slightly higher into a shallow banana shape and holds it, body tense. Nothing else moves.',
        ],
    },
    'incline_pushup': {
        'muscles': 'chest, front shoulders, triceps',
        'pairs': [
            'Hands on the bench, body in a straight incline line, arms straight; she bends her elbows and lowers her chest toward the bench.',
            'She lowers until the chest nearly touches the bench, elbows bent, body still straight from head to heels. Feet and hands do not move.',
        ],
    },
    'inverted_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Hanging under the bar with arms straight, body in a rigid line and heels on the floor, she pulls her chest up toward the bar, elbows bending back.',
            'She finishes the pull with the chest at the bar and elbows behind the torso, body still straight. Bar and feet do not move.',
        ],
    },
    'legraise': {
        'muscles': 'abdominals, hip flexors',
        'pairs': [
            'Lying flat with hands at her sides and legs straight, she lifts both straight legs together off the floor to about forty-five degrees.',
            'She keeps lifting the straight legs until they point at the ceiling, hips flat on the floor. Upper body stays flat.',
        ],
    },
    'lunge': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Standing tall with hands on hips, she steps one foot forward into a long stride and begins to bend both knees.',
            'She lowers until the front thigh is parallel to the floor and the rear knee is just above the floor, torso upright. Front foot stays planted.',
        ],
    },
    'mountain_climber': {
        'muscles': 'abdominals, hip flexors, shoulders',
        'pairs': [
            'In a straight-arm plank, she drives one knee forward toward her chest, the other leg staying extended. Hands stay planted.',
            'She switches legs: the bent knee shoots back to the plank while the other knee drives forward to the chest. Hips stay level.',
        ],
    },
    'pike_pushup': {
        'muscles': 'shoulders, triceps',
        'pairs': [
            'In an inverted V with hips high, hands and feet on the floor, she bends her elbows and lowers the top of her head toward the floor.',
            'She lowers until the head is just above the floor between the hands, hips still high, then holds. Feet and hands do not move.',
        ],
    },
    'plank': {
        'muscles': 'abdominals, shoulders',
        'pairs': [
            'From hands and knees, she extends both legs back one after the other, coming onto her toes into a straight-arm plank.',
            'She lowers from her hands onto her forearms, elbows under the shoulders, body in one straight line, and holds. Feet stay in place.',
        ],
    },
    'pullup': {
        'muscles': 'latissimus dorsi, rear shoulders, biceps, upper back',
        'pairs': [
            'Hanging from the bar with straight arms, seen from behind, she pulls her body up until her chin passes the bar, elbows driving down and back, shoulder blades squeezing together, legs hanging still.',
            'She holds the top position with the chin above the bar and shoulder blades squeezed, arms bent, body still. Almost no movement.',
        ],
    },
    'pushup': {
        'muscles': 'chest, front shoulders, triceps',
        'pairs': [
            'In a straight-arm plank with hands under the shoulders, she bends her elbows and lowers her body halfway to the floor, body in one straight line.',
            'She lowers the rest of the way until the chest is just above the floor, elbows bent, body still straight. Hands and toes do not move.',
        ],
    },
    'side_plank': {
        'muscles': 'obliques, abdominals, shoulders',
        'pairs': [
            'Lying on her side propped on one forearm, she lifts her hips off the floor into a straight side plank, top hand resting on the hip.',
            'Holding the side plank, she raises the top arm straight up to the ceiling, body in one straight line from head to feet. Feet stay stacked.',
        ],
    },
    'single_leg_bridge': {
        'muscles': 'glutes, hamstrings',
        'pairs': [
            'Lying on her back with one foot flat and the other leg extended toward the ceiling, she drives through the planted heel and lifts her hips off the floor.',
            'She lifts the hips until the torso and planted thigh form a straight line, the raised leg still pointing up. Shoulders stay on the floor.',
        ],
    },
    'situp': {
        'muscles': 'abdominals, hip flexors',
        'pairs': [
            'Lying on her back with knees bent and feet flat, hands behind her head, she curls her head and shoulders off the floor.',
            'She continues curling up until the upper back is off the floor, elbows moving toward the knees. Feet stay flat, knees stay bent.',
        ],
    },
    'squat': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Arms stay extended straight forward at shoulder height. She sits back: hips move down and back, knees bend to a quarter squat, heels stay flat on the floor, torso leans slightly forward.',
            'Continuing the squat, she lowers further to a half squat, thighs approaching parallel, knees tracking over the toes, back straight, arms still extended forward.',
            'She lowers to a full squat, thighs parallel to the floor, hips just below the knees, heels down, chest up, arms extended forward.',
            'She settles into the deepest squat position, hips low between the heels, balance steady, arms extended forward. Very little movement.',
        ],
    },
    'superman': {
        'muscles': 'lower back, glutes, rear shoulders',
        'pairs': [
            'Lying face down with arms extended overhead, she lifts her arms, chest and straight legs a little off the floor.',
            'She lifts the arms, chest and legs higher, holding the arched position with only the hips on the floor.',
        ],
    },
    'towel_row': {
        'muscles': 'latissimus dorsi, mid back, biceps',
        'pairs': [
            'Leaning back holding a towel looped around a post, arms straight and body in a rigid line, she pulls herself toward the post, elbows bending back.',
            'She finishes the pull with the chest at the post and elbows behind the body, body still straight. Feet and post do not move.',
        ],
    },
    'underhand_row': {
        'muscles': 'biceps, latissimus dorsi, mid back',
        'pairs': [
            'Hanging under the bar with an underhand grip, arms straight and body rigid, she pulls her chest toward the bar, elbows tucking back past the ribs.',
            'She finishes with the chest at the bar and elbows behind the torso, body still straight. Bar and feet do not move.',
        ],
    },
    'wall_sit': {
        'muscles': 'quadriceps, glutes',
        'pairs': [
            'Standing with her back against the wall, hands on hips, she slides down the wall, bending the knees and walking the feet slightly forward.',
            'She slides down until the thighs are parallel to the floor and knees are at ninety degrees, back flat on the wall, and holds. Feet stay planted.',
        ],
    },
    # ---------------------------------------------------------------- dumbbells
    'db_curl': {
        'muscles': 'biceps, forearms',
        'pairs': [
            'Standing with a dumbbell in each hand at her sides, palms forward, she curls both dumbbells up until the forearms are parallel to the floor, elbows pinned to the sides.',
            'She finishes the curl, dumbbells rising to shoulder height, biceps squeezed, elbows still at the sides. Torso and legs stay still.',
        ],
    },
    'db_goblet_squat': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Holding a dumbbell vertically at her chest with both hands, she sits back and down into a half squat, heels flat.',
            'She continues down to a full squat with thighs parallel to the floor, elbows inside the knees, chest up. The dumbbell stays at the chest.',
        ],
    },
    'db_press': {
        'muscles': 'front and side shoulders, triceps',
        'pairs': [
            'Standing with a dumbbell in each hand at shoulder height, palms forward, she presses both dumbbells upward past the top of her head.',
            'She finishes the press with both arms fully extended overhead, dumbbells close together. Torso and legs stay still.',
        ],
    },
    'db_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Leaning over the bench with one hand and knee on it, torso flat, the dumbbell hanging from the straight arm, she rows the dumbbell upward toward her hip, elbow driving back.',
            'She finishes the row with the dumbbell at the side of the ribs and the elbow above the back. Torso, supporting hand and knee do not move.',
        ],
    },
    # ---------------------------------------------------------------- kettlebell
    'kb_swing': {
        'muscles': 'glutes, hamstrings, lower back',
        'pairs': [
            'Standing with the kettlebell hanging between her thighs, she snaps her hips forward and the kettlebell swings up to waist height on straight arms.',
            'The swing continues up to shoulder height, arms straight, hips fully locked out, standing tall. Feet stay planted.',
        ],
    },
    'kb_goblet_squat': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Holding the kettlebell at her chest with both hands, she sits back and down into a half squat, heels flat.',
            'She continues down to a full squat with thighs parallel to the floor, elbows inside the knees, chest up. The kettlebell stays at the chest.',
        ],
    },
    'kb_deadlift': {
        'muscles': 'hamstrings, glutes, lower back',
        'pairs': [
            'Bent over holding the kettlebell on the floor between her feet with a flat back, she begins to lift it, hips rising slightly.',
            'She stands all the way up with the kettlebell hanging in front of her thighs, hips and knees locked out, shoulders back.',
        ],
    },
    'kb_press': {
        'muscles': 'front and side shoulders, triceps',
        'pairs': [
            'With the kettlebell racked at her right shoulder and left hand on her hip, she presses it up until the elbow is at ninety degrees beside her head.',
            'She finishes the press with the arm fully locked out overhead, kettlebell above the shoulder. Torso and legs stay still.',
        ],
    },
    'kb_row': {
        'muscles': 'latissimus dorsi, rhomboids, rear shoulders, biceps',
        'pairs': [
            'Left hand and knee on the bench, torso flat, the kettlebell hanging from her straight right arm, she rows it up toward her hip, elbow driving back.',
            'She finishes the row with the kettlebell at the side of the ribs and the elbow above the back. Torso and supporting limbs do not move.',
        ],
    },
    # ---------------------------------------------------------------- machines
    'm_ab_crunch': {
        'muscles': 'abdominals',
        'pairs': [
            'Seated in the crunch machine holding the handles at her chest, she curls her torso forward and down, rounding the upper back.',
            'She crunches fully forward, elbows moving toward the knees, abdominals contracted. Hips stay on the seat.',
        ],
    },
    'm_abductor': {
        'muscles': 'outer hips and glutes',
        'pairs': [
            'Seated in the machine with the pads outside her knees, she pushes her knees apart against the pads, legs opening outward.',
            'She opens the legs fully wide against the pads and holds, hands on the handles. Torso stays upright on the seat.',
        ],
    },
    'm_assisted_dip': {
        'muscles': 'chest, triceps, front shoulders',
        'pairs': [
            'Kneeling on the assist platform with hands on the dip bars and arms straight, she bends her elbows and lowers her body straight down.',
            'She lowers until the elbows are bent near ninety degrees and the chest is between the bars, then holds. Knees stay on the platform.',
        ],
    },
    'm_assisted_pullup': {
        'muscles': 'latissimus dorsi, rear shoulders, biceps, upper back',
        'pairs': [
            'Kneeling on the assist platform holding the overhead handles with straight arms, seen from behind, she pulls her body up, elbows driving down.',
            'She finishes the pull-up with the chin near the handles and shoulder blades squeezed. Knees stay on the platform.',
        ],
    },
    'm_back_extension': {
        'muscles': 'lower back, glutes, hamstrings',
        'pairs': [
            'Bent forward over the pad of the back-extension bench with arms crossed on her chest and legs anchored, she raises her torso, hinging at the hips.',
            'She raises the torso until it is in line with the legs, back flat, and holds. Legs and feet stay anchored.',
        ],
    },
    'm_bench_press': {
        'muscles': 'chest, front shoulders, triceps',
        'pairs': [
            'Lying on the bench holding the bar over her chest with arms straight, she lowers the bar toward the middle of her chest, elbows bending.',
            'She lowers the bar until it almost touches the chest, forearms vertical, then holds. Head, hips and feet stay in place.',
        ],
    },
    'm_biceps_curl': {
        'muscles': 'biceps, forearms',
        'pairs': [
            'Standing at the cable machine holding the bar with arms straight down, palms forward, she curls the bar up until the forearms are parallel to the floor, elbows at her sides.',
            'She finishes the curl with the bar at shoulder height and biceps squeezed, elbows still pinned. Torso and legs stay still.',
        ],
    },
    'm_cable_crossover': {
        'muscles': 'chest, front shoulders',
        'pairs': [
            'Standing between the cable towers with arms open wide holding the handles, she sweeps both hands forward and together in a wide arc in front of her chest.',
            'She brings the hands together in front of her chest, elbows slightly bent, chest squeezed. Feet and torso stay fixed.',
        ],
    },
    'm_cable_woodchop': {
        'muscles': 'obliques, abdominals',
        'pairs': [
            'Standing side-on to the high cable with both hands on the handle above one shoulder, she pulls the handle diagonally down across her body, rotating the torso.',
            'She finishes the chop with the handle beside the opposite hip, torso rotated and arms extended. Feet stay planted.',
        ],
    },
    'm_calf_raise': {
        'muscles': 'calves',
        'pairs': [
            'Standing on the edge of the calf block with hands on hips, heels lowered below the toes, she rises up onto the balls of her feet.',
            'She rises to the top with heels as high as possible, ankles fully extended, and holds. Hips, torso and arms do not change.',
        ],
    },
    'm_chest_press': {
        'muscles': 'chest, front shoulders, triceps',
        'pairs': [
            'Seated in the chest-press machine with hands on the handles at chest level, elbows back, she pushes the handles forward, arms extending.',
            'She finishes the press with both arms fully extended in front of the chest, and holds. Back stays on the pad.',
        ],
    },
    'm_deadlift': {
        'muscles': 'hamstrings, glutes, lower back',
        'pairs': [
            'Bent over holding the bar near the floor with a flat back and slightly bent knees, she lifts the bar up along her shins, hips beginning to rise.',
            'She stands all the way up with the bar at the thighs, hips and knees locked out, torso upright. Feet stay planted.',
        ],
    },
    'm_decline_press': {
        'muscles': 'lower chest, triceps, front shoulders',
        'pairs': [
            'Seated in the decline-press machine holding the handles at the lower chest, she pushes the handles forward and slightly down, arms extending.',
            'She finishes the press with both arms fully extended, and holds. Back stays on the pad, feet on the floor.',
        ],
    },
    'm_dip_machine': {
        'muscles': 'triceps, chest, front shoulders',
        'pairs': [
            'Seated in the dip machine holding the handles at chest height with elbows bent, she pushes the handles straight down, arms extending.',
            'She finishes with both arms fully extended down beside her hips, and holds. Torso stays upright on the seat.',
        ],
    },
    'm_glute_kickback': {
        'muscles': 'glutes, hamstrings',
        'pairs': [
            'Standing at the kickback machine holding the handles, one foot on the platform, she pushes the other foot back and up against the lever, hip extending.',
            'She extends the leg fully back and up, glute squeezed at the top, and holds. Standing leg and torso stay fixed.',
        ],
    },
    'm_hack_squat': {
        'muscles': 'quadriceps, glutes',
        'pairs': [
            'Lying back on the hack-squat sled with feet on the platform and legs bent, she pushes the platform away, knees extending.',
            'She pushes until the legs are almost straight, then holds. Back and shoulders stay on the pads.',
        ],
    },
    'm_high_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Seated with arms extended up and forward holding the high handles, she pulls the handles down and back toward her upper chest, elbows driving down.',
            'She finishes the row with the handles at the chest and elbows behind the torso, shoulder blades squeezed. Hips stay on the seat.',
        ],
    },
    'm_hip_thrust': {
        'muscles': 'glutes, hamstrings',
        'pairs': [
            'Upper back on the bench, feet flat, the pad across her hips, she drives through the heels and lifts the hips upward.',
            'She lifts until the torso and thighs form a straight line, glutes squeezed, and holds. Shoulders and feet stay in place.',
        ],
    },
    'm_incline_press': {
        'muscles': 'upper chest, front shoulders, triceps',
        'pairs': [
            'Seated on the incline-press machine holding the handles at the upper chest, she pushes the handles up and forward, arms extending.',
            'She finishes the press with both arms fully extended above the upper chest, and holds. Back stays on the pad.',
        ],
    },
    'm_lat_pulldown': {
        'muscles': 'latissimus dorsi, biceps, rear shoulders',
        'pairs': [
            'Seated with a wide grip on the overhead bar and arms straight up, she pulls the bar down toward the upper chest, elbows driving down and back.',
            'She finishes the pulldown with the bar at the upper chest and elbows behind the torso, shoulder blades squeezed. Hips stay on the seat.',
        ],
    },
    'm_lateral_raise': {
        'muscles': 'side shoulders',
        'pairs': [
            'Standing with a dumbbell in each hand at her sides, she raises both arms out to the sides with slightly bent elbows to about halfway up.',
            'She raises the arms until they are parallel to the floor in a T, and holds. Torso and legs stay still.',
        ],
    },
    'm_leg_curl': {
        'muscles': 'hamstrings',
        'pairs': [
            'Seated in the leg-curl machine with legs extended and the pad above her ankles, she curls her legs down and back, bending the knees.',
            'She curls the legs fully under the seat until the knees are bent near ninety degrees, and holds. Torso stays on the backrest.',
        ],
    },
    'm_leg_extension': {
        'muscles': 'quadriceps',
        'pairs': [
            'Seated in the leg-extension machine with knees bent and the pad on her shins, she extends her legs forward and up, straightening the knees.',
            'She extends the legs fully straight and parallel to the floor, quadriceps squeezed, and holds. Hips stay on the seat.',
        ],
    },
    'm_leg_press': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Lying back in the leg-press machine with feet on the platform and knees bent toward the chest, she pushes the platform away, knees extending.',
            'She pushes until the legs are almost straight, and holds. Back and head stay on the pad.',
        ],
    },
    'm_low_row': {
        'muscles': 'latissimus dorsi, mid back, biceps',
        'pairs': [
            'Seated at the low-row machine with arms extended forward holding the handles, she pulls the handles back toward her stomach, elbows bending.',
            'She finishes the row with the handles at the stomach and elbows behind the torso, chest up. Hips stay on the seat.',
        ],
    },
    'm_pec_deck': {
        'muscles': 'chest, front shoulders',
        'pairs': [
            'Seated in the pec-deck machine with arms open wide against the pads, she brings both arms forward and together in an arc in front of her chest.',
            'She brings the pads together in front of the chest, chest squeezed, and holds. Back stays on the pad.',
        ],
    },
    'm_preacher_curl': {
        'muscles': 'biceps, forearms',
        'pairs': [
            'Seated at the preacher bench with upper arms on the pad and arms extended holding the bar, she curls the bar up until the forearms are vertical.',
            'She finishes the curl with the bar near the shoulders, biceps squeezed, upper arms still on the pad. Torso stays still.',
        ],
    },
    'm_rdl': {
        'muscles': 'hamstrings, glutes, lower back',
        'pairs': [
            'Standing upright holding the bar at her thighs, she pushes her hips back and lowers the bar along her thighs, knees only slightly bent, back flat.',
            'She continues the hinge until the bar is just below the knees and the torso is nearly parallel to the floor, back flat. Feet stay planted.',
        ],
    },
    'm_rear_delt': {
        'muscles': 'rear shoulders, upper back',
        'pairs': [
            'Seated facing the machine pad with arms extended forward holding the handles, she pulls the handles outward and back, arms opening.',
            'She opens the arms fully wide to the sides, shoulder blades squeezed, and holds. Chest stays on the pad.',
        ],
    },
    'm_reverse_hyper': {
        'muscles': 'glutes, hamstrings, lower back',
        'pairs': [
            'Lying face down on the reverse-hyper bench with legs hanging down and hands on the handles, she swings both straight legs backward and up.',
            'She raises the legs until they are in line with the torso, glutes squeezed, and holds. Torso stays on the bench.',
        ],
    },
    'm_seated_calf': {
        'muscles': 'calves',
        'pairs': [
            'Seated with the pad on her knees and the balls of her feet on the block, heels down, she raises her heels, pushing the pad up.',
            'She raises the heels as high as possible, ankles fully extended, and holds. Torso stays upright.',
        ],
    },
    'm_seated_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Seated at the cable row with arms extended forward holding the handle, she pulls the handle back toward her stomach, elbows bending.',
            'She finishes the row with the handle at the stomach and elbows behind the torso, chest up. Hips stay on the seat.',
        ],
    },
    'm_seated_row_machine': {
        'muscles': 'latissimus dorsi, mid back, biceps',
        'pairs': [
            'Seated with the chest against the pad and arms extended forward holding the handles, she pulls the handles back, elbows bending past the torso.',
            'She finishes the row with the handles at the sides of the ribs and shoulder blades squeezed. Chest stays on the pad.',
        ],
    },
    'm_shoulder_press': {
        'muscles': 'front and side shoulders, triceps',
        'pairs': [
            'Seated in the shoulder-press machine holding the handles at shoulder height, she presses the handles upward, arms extending.',
            'She finishes the press with both arms fully extended overhead, and holds. Back stays on the pad.',
        ],
    },
    'm_smith_bench': {
        'muscles': 'chest, front shoulders, triceps',
        'pairs': [
            'Lying on the bench under the Smith machine holding the bar over her chest with straight arms, she lowers the bar toward the chest, elbows bending.',
            'She lowers the bar until it almost touches the chest and holds. Head, hips and feet stay in place.',
        ],
    },
    'm_smith_deadlift': {
        'muscles': 'hamstrings, glutes, lower back',
        'pairs': [
            'Bent over holding the Smith bar near the shins with a flat back, she lifts the bar up along her legs, hips starting to rise.',
            'She stands all the way up with the bar at the thighs, hips locked out, torso upright. Feet stay planted.',
        ],
    },
    'm_smith_incline_press': {
        'muscles': 'upper chest, front shoulders, triceps',
        'pairs': [
            'On the incline bench under the Smith machine holding the bar above her upper chest with straight arms, she lowers the bar toward the upper chest.',
            'She lowers the bar until it almost touches the upper chest and holds. Back stays on the bench.',
        ],
    },
    'm_smith_lunge': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Standing in a split stance under the Smith bar resting on her shoulders, she bends both knees and lowers her hips straight down.',
            'She lowers until the front thigh is parallel to the floor and the rear knee is just above the floor, torso upright. Feet stay planted.',
        ],
    },
    'm_smith_overhead_press': {
        'muscles': 'front and side shoulders, triceps',
        'pairs': [
            'Seated under the Smith machine holding the bar at the upper chest, she presses the bar straight up past her face.',
            'She finishes the press with both arms fully extended overhead, and holds. Back stays on the bench.',
        ],
    },
    'm_smith_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Bent over with a flat back holding the Smith bar with straight arms below her chest, she rows the bar up toward her stomach, elbows driving back.',
            'She finishes the row with the bar at the stomach and elbows behind the back, shoulder blades squeezed. Torso and legs stay fixed.',
        ],
    },
    'm_smith_shrug': {
        'muscles': 'upper trapezius',
        'pairs': [
            'Standing holding the Smith bar at her thighs with straight arms, she shrugs both shoulders straight up toward her ears, arms staying straight.',
        ],
    },
    'm_smith_squat': {
        'muscles': 'quadriceps, glutes, hamstrings',
        'pairs': [
            'Standing under the Smith bar resting on her shoulders, she sits back and down into a half squat, heels flat.',
            'She continues down until the thighs are parallel to the floor, chest up, and holds. Feet stay planted.',
        ],
    },
    'm_tbar_row': {
        'muscles': 'latissimus dorsi, mid back, rear shoulders, biceps',
        'pairs': [
            'Bent over the T-bar with a flat back holding the handle with straight arms, she rows the handle up toward her chest, elbows driving back.',
            'She finishes the row with the handle at the chest and elbows behind the back, shoulder blades squeezed. Torso and legs stay fixed.',
        ],
    },
    'm_triceps_extension': {
        'muscles': 'triceps',
        'pairs': [
            'Seated with upper arms on the pad and elbows bent, hands at the shoulders holding the handles, she pushes the handles forward and down, elbows extending.',
            'She extends the arms fully straight, triceps squeezed, upper arms still on the pad. Torso stays still.',
        ],
    },
    'm_triceps_pushdown': {
        'muscles': 'triceps',
        'pairs': [
            'Standing at the cable machine holding the bar at chest height with elbows bent and pinned to the sides, she pushes the bar down, elbows extending.',
            'She pushes the bar all the way down to the thighs, arms fully straight, triceps squeezed. Elbows stay at the sides, torso still.',
        ],
    },
}


def check(raster: dict[str, int]) -> list[str]:
    """Names of exercises whose pair count does not match the widget's frame count."""
    bad = []
    for ex, n in raster.items():
        m = MOTIONS.get(ex)
        if m is None or len(m['pairs']) != n - 1:
            bad.append(ex)
    return bad
