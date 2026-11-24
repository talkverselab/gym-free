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
            'Bent over holding the kettlebell on the floor between her feet with a flat back, she tightens her back and pulls the slack out of the bell, hips rising a few centimetres, the kettlebell still on the floor. Almost no movement.',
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
            'Left hand braced on the bench, feet staggered on the floor and torso flat, the kettlebell hanging from her straight right arm, she rows it up toward her hip, elbow driving back.',
            'She finishes the row with the kettlebell at the side of the ribs and the elbow above the back. Torso and supporting limbs do not move.',
        ],
    },
    # ---------------------------------------------------------------- 2026-09-21 expansion (Grok 19-22)
    'knee_pushup': {'muscles': 'chest, front shoulders, triceps', 'pairs': [
        'Kneeling with feet lifted and hands under the shoulders, arms straight, she bends her elbows and lowers her chest halfway to the floor, body straight from knees to head.',
        'She lowers the rest of the way until the chest is a hand-width from the floor, elbows bent. Knees and hands do not move.']},
    'wide_pushup': {'muscles': 'outer chest, front shoulders, triceps', 'pairs': [
        'In a straight-arm plank with hands set wide, she bends her elbows out to the sides and lowers her chest halfway.',
        'She lowers until the chest is a hand-width from the floor, elbows flared wide. Hands and toes stay planted.']},
    'decline_pushup': {'muscles': 'upper chest, front shoulders, triceps', 'pairs': [
        'Feet on the chair behind her, hands on the floor, arms straight, she bends her elbows and lowers her body halfway.',
        'She lowers until her forehead is a hand-width from the floor. Feet stay on the chair, hands stay planted.']},
    'archer_pushup': {'muscles': 'chest, triceps, front shoulders', 'pairs': [
        'Hands set very wide in a plank, she keeps the left arm straight out to the side and bends the right elbow, lowering the chest toward the right hand.',
        'She lowers fully over the right hand, chest a hand-width from the floor, the left arm still straight. Both hands stay on the floor.']},
    'plank_shoulder_tap': {'muscles': 'abdominals, obliques, shoulders', 'pairs': [
        'In a straight-arm plank with feet wide, she lifts the right hand and taps the left shoulder, hips staying level.',
        'She returns the right hand to the floor and taps the right shoulder with the left hand. Hips do not rock.']},
    'bear_crawl_hold': {'muscles': 'abdominals, shoulders, quadriceps', 'pairs': [
        'On hands and knees with the toes tucked, she braces the core and shifts her weight slightly forward onto her hands, knees still touching the floor. Almost no movement.',
        'She lifts both knees a hand-width off the floor, back flat, weight on hands and toes.']},
    'handstand_hold': {'muscles': 'shoulders, triceps, core', 'pairs': [
        'Hands on the floor facing away from the wall, she walks her feet up the wall until her body is at forty-five degrees.',
        'She walks the feet higher until she is in a vertical handstand against the wall, arms locked, body straight.']},
    'crunch': {'muscles': 'upper abdominals', 'pairs': [
        'Lying with knees bent and hands by her ears, she curls her shoulder blades a few centimetres off the floor, lower back staying down.',
        'She curls further up until the upper back is clearly off the floor, chin toward the chest, lower back still on the floor. Feet stay flat.']},
    'reverse_crunch': {'muscles': 'lower abdominals', 'pairs': [
        'Lying on her back with the legs straight up, she bends the knees to ninety degrees, shins parallel to the floor.',
        'She curls the pelvis off the floor and draws the knees over the chest. Shoulders and arms stay down.']},
    'v_up': {'muscles': 'abdominals, hip flexors', 'pairs': [
        'Lying extended on her back with arms overhead, she lifts her straight legs about thirty degrees off the floor while the arms stay overhead.',
        'She folds into a V, hands reaching the toes, only the hips on the floor.']},
    'russian_twist': {'muscles': 'obliques, abdominals', 'pairs': [
        'Seated leaning back with feet lifted and hands together in front, she rotates her torso to the right until the hands are beside the right hip.',
        'She rotates through the centre to the left until the hands are beside the left hip. Feet stay lifted.']},
    'flutter_kick': {'muscles': 'lower abdominals, hip flexors', 'pairs': [
        'Lying on her back with straight legs on the floor, she raises both legs off the floor, the far leg a little higher than the near one, upper body flat.',
        'She lowers both straight legs until they hover a hand-width above the floor, feet close together. Upper body stays flat.']},
    'hanging_knee_raise': {'muscles': 'lower abdominals, hip flexors, forearms', 'pairs': [
        'Hanging from the bar with straight legs, she bends her knees and raises them to hip height.',
        'She draws the knees up in front of the chest and holds. The bar and hands do not move; no swinging.']},
    'hanging_leg_raise': {'muscles': 'abdominals, hip flexors, forearms', 'pairs': [
        'Hanging from the bar, she raises her straight legs until they are parallel to the floor.',
        'She raises the straight legs higher toward the bar, past parallel, and holds. Bar and hands stay fixed.']},
    'dead_hang': {'muscles': 'forearms, grip, shoulder stabilisers', 'pairs': [
        'Hanging from the bar with shoulders shrugged up by the ears, she pulls the shoulders down so the neck lengthens.',
        'She holds the hang with shoulders packed down and bends the knees slightly. Almost no movement.']},
    'hip_thrust_bw': {'muscles': 'glutes, hamstrings', 'pairs': [
        'Upper back on the bench and feet flat, hips a hand-width off the floor, she drives through the heels and lifts the hips halfway to knee height.',
        'She lifts until the hips are at knee height and the torso is parallel to the floor, glutes squeezed. Feet and shoulders stay put.']},
    'fire_hydrant': {'muscles': 'gluteus medius', 'pairs': [
        'On hands and knees, she lifts the right knee out to the side about twenty degrees, knee bent.',
        'She lifts the bent right leg out to the side to hip height and holds. Hands and left knee do not move.']},
    'glute_kickback_bw': {'muscles': 'glutes, hamstrings', 'pairs': [
        'On hands and knees, she lifts the bent right leg back until the thigh is parallel to the floor, sole facing the ceiling.',
        'She kicks the leg higher until the thigh is in line with the torso, sole to the ceiling. Hands and left knee stay planted.']},
    'sumo_squat': {'muscles': 'adductors, glutes, quadriceps', 'pairs': [
        'Standing wide with toes turned out, she sits down into a squat until the knees reach ninety degrees, knees tracking over the toes.',
        'She continues down until the thighs are parallel to the floor, chest up, hands together at the chest. Feet stay planted.']},
    'jump_squat': {'muscles': 'quadriceps, glutes, calves', 'pairs': [
        'From a squat with knees at ninety degrees, she drives up and leaves the floor, body extending straight in the air.',
        'She lands softly and sinks back into the squat with knees at ninety degrees, arms forward. Feet land where they left.']},
    'pistol_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Standing on the right leg with the left leg extended forward and arms forward, she bends the right knee to ninety degrees.',
        'She continues down into a deep single-leg squat, hips low just above the right heel, the left leg still straight out in front, arms forward for balance.']},
    'reverse_lunge': {'muscles': 'glutes, quadriceps, hamstrings', 'pairs': [
        'Standing with hands on hips, she steps the right foot back a long stride and bends both knees to forty-five degrees.',
        'She lowers until the rear knee is just above the floor and the front knee is at ninety degrees, torso upright.']},
    'side_lunge': {'muscles': 'adductors, glutes, quadriceps', 'pairs': [
        'Standing tall with arms forward, she steps the left foot far out to the side into a wide stance, both legs straight.',
        'She bends the right knee to ninety degrees and sits her hips toward the right, the left leg straight with the foot flat. Torso stays upright.']},
    'step_up': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Right foot on the chair, left foot on the floor, she drives through the right foot and rises halfway, knee at ninety degrees.',
        'She stands fully on the chair, both feet on it, body upright. The chair does not move.']},
    'nordic_curl': {'muscles': 'hamstrings', 'pairs': [
        'Kneeling upright with the ankles anchored, she leans the whole body forward to thirty degrees, hands in front of the chest, knees on the floor.',
        'She leans to sixty degrees, hands about to reach the floor, knees still on the floor and ankles anchored.']},
    'jumping_jack': {'muscles': 'calves, quadriceps, shoulders', 'pairs': [
        'From standing with feet together and arms at the sides, she jumps the feet to shoulder width and raises the arms to shoulder height.',
        'She jumps the feet wider and brings the hands together above her head. Lands lightly on the balls of the feet.']},
    'high_knees': {'muscles': 'hip flexors, quadriceps, calves', 'pairs': [
        'Standing, she drives the right knee up to hip height while the left arm swings forward, running on the spot.',
        'She switches: the right foot drops and the left knee drives up to hip height with the right arm forward.']},
    'skater_jump': {'muscles': 'gluteus medius, quadriceps', 'pairs': [
        'Facing the camera on one foot with the other leg crossed behind, she pushes off sideways and is in the air moving to the viewer\'s right.',
        'She lands on one foot further to the viewer\'s right, knee bent, the other leg sweeping behind, arms swinging for balance.']},
    'chin_up': {'muscles': 'biceps, latissimus dorsi, upper back', 'pairs': [
        'Hanging from the bar with an underhand grip and straight arms, seen from behind, she pulls up until the elbows are at ninety degrees and the eyes reach the bar.',
        'She pulls until the chin is above the bar, elbows down and back. The bar stays fixed; the body rises.']},
    'band_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Standing on the band with the ends held at the shoulders, she sits back into a squat with the knees at ninety degrees; the band slackens.',
        'She continues down until the thighs are parallel to the floor, chest up, band still held at the shoulders.']},
    'band_lateral_walk': {'muscles': 'gluteus medius', 'pairs': [
        'In a quarter squat with the band above the knees, she steps the right foot out to the side until the band is taut.',
        'She brings the left foot in to shoulder width again, the whole body one step further to the right, band under tension.']},
    'band_glute_bridge': {'muscles': 'glutes, gluteus medius', 'pairs': [
        'Lying on her back with the band above the knees, she drives through the heels and lifts the hips a hand-width off the floor, knees pressing outward.',
        'She lifts until shoulders, hips and knees form a straight line, knees pushed out against the band. Feet and shoulders stay down.']},
    'band_face_pull': {'muscles': 'rear shoulders, mid trapezius', 'pairs': [
        'Holding the band anchored at face height with arms straight forward, she pulls it toward her face, elbows bending to ninety degrees.',
        'She finishes with the hands beside the ears and the elbows behind the shoulders, band taut. Torso stays still.']},
    'band_lat_pulldown': {'muscles': 'latissimus dorsi, biceps', 'pairs': [
        'Kneeling under the band looped over the bar with arms straight up, she pulls the elbows down and out until the hands are level with her head.',
        'She finishes with the elbows at the ribs and the hands at chest height, chest up. Knees stay on the floor.']},
    'band_chest_press': {'muscles': 'chest, triceps, front shoulders', 'pairs': [
        'With the band around her back and hands beside the chest, she presses both hands forward until the elbows reach ninety degrees.',
        'She presses until both arms are fully extended in front of the chest, band taut. Feet and torso stay fixed.']},
    'band_curl': {'muscles': 'biceps, forearms', 'pairs': [
        'Standing on the band with arms straight down, she curls the hands up until the elbows are at ninety degrees, elbows pinned to the sides.',
        'She curls until the hands are in front of the shoulders, elbows still at the sides. Torso stays still.']},
    'band_triceps_ext': {'muscles': 'triceps', 'pairs': [
        'Holding the band anchored overhead with elbows at ninety degrees at the sides, she pushes the hands down until the elbows open to one hundred thirty-five degrees.',
        'She extends the arms fully down beside the thighs, elbows staying at the sides. Band taut at the bottom.']},
    'db_lunge': {'muscles': 'quadriceps, glutes, hamstrings', 'pairs': [
        'Standing with a dumbbell in each hand, she steps the right foot forward a long stride and bends both knees to forty-five degrees.',
        'She lowers until the front knee is at ninety degrees and the rear knee is just above the floor, torso upright, dumbbells at the sides.']},
    'db_rdl': {'muscles': 'hamstrings, glutes, lower back', 'pairs': [
        'Standing with dumbbells in front of the thighs, she pushes the hips back and hinges the flat torso forward to forty-five degrees, dumbbells sliding to knee height.',
        'She hinges until the torso is nearly parallel to the floor and the dumbbells reach mid-shin, back flat, knees soft.']},
    'db_step_up': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Right foot on the box holding dumbbells, she drives through the right foot and rises halfway, knee at ninety degrees.',
        'She stands fully on the box with both feet, dumbbells at the sides. The box does not move.']},
    'db_floor_press': {'muscles': 'chest, triceps, front shoulders', 'pairs': [
        'Lying on the floor with knees bent and elbows on the floor holding dumbbells beside the chest, she presses them up until the elbows open to one hundred thirty-five degrees.',
        'She presses until both arms are fully extended with the dumbbells over the shoulders. Head and hips stay on the floor.']},
    'db_lateral_raise': {'muscles': 'side shoulders', 'pairs': [
        'Standing with dumbbells at her sides, she raises the upper arms out to the sides with the elbows bent to ninety degrees, bringing the dumbbells up to shoulder height.',
        'She opens the elbows and raises until the straight arms are parallel to the floor in a T, then holds. Torso stays still.']},
    'db_front_raise': {'muscles': 'front shoulders', 'pairs': [
        'Standing with dumbbells in front of the thighs, she raises the straight arms forward to just below shoulder height.',
        'She raises the arms slightly above shoulder height straight in front, then holds. No leaning back.']},
    'db_hammer_curl': {'muscles': 'biceps, brachialis, forearms', 'pairs': [
        'Standing with dumbbells at her sides and palms facing in, she curls until the elbows are at ninety degrees, elbows at the sides.',
        'She curls until the dumbbells are in front of the shoulders, palms still facing in. Torso stays still.']},
    'db_triceps_kickback': {'muscles': 'triceps', 'pairs': [
        'Hinged forward with the upper arm pinned at her side and the elbow at ninety degrees, she extends the forearm back until the elbow opens to one hundred thirty-five degrees.',
        'She extends the arm fully straight behind her, dumbbell at hip height. The upper arm does not move.']},
    'db_shrug': {'muscles': 'upper trapezius', 'pairs': [
        'Standing with dumbbells at her sides, she shrugs the shoulders halfway up toward the ears, arms straight.',
        'She shrugs the shoulders as high as they go and holds. Arms stay straight, dumbbells at the sides.']},
    'db_thruster': {'muscles': 'quadriceps, glutes, shoulders, triceps', 'pairs': [
        'From a squat with dumbbells racked at the shoulders, she stands up, the dumbbells rising to chin height as she straightens.',
        'She presses the dumbbells overhead to fully locked arms while standing tall. Feet stay planted.']},
    'db_renegade_row': {'muscles': 'latissimus dorsi, abdominals, shoulders', 'pairs': [
        'In a plank on two dumbbells with feet wide, she rows the right dumbbell up until the elbow is at ninety degrees, hips staying level.',
        'She finishes the row with the dumbbell at the ribs and the elbow above the back. Left hand and feet stay planted.']},
    'squat_hold': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Holding a squat with the knees at about one hundred degrees, she sinks a little lower to ninety degrees, thighs parallel.',
        'She holds the parallel squat and extends the arms forward for balance. Almost no movement.']},
    'side_plank_hip_dip': {'muscles': 'obliques, gluteus medius', 'pairs': [
        'In a straight-arm side plank, she lowers the hip until it sags close to the floor.',
        'She lifts the hip back up past the straight line, a hand-width above it. Supporting hand and feet stay planted.']},
    'inchworm': {'muscles': 'abdominals, shoulders, hamstrings', 'pairs': [
        'Bent over with the hands on the floor in front of the feet, she walks the feet back two steps so the hips rise into an inverted V; hands stay planted.',
        'She walks the hands further until she is in a straight-arm plank. Feet stay where they were.']},
    'bird_dog_crunch': {'muscles': 'abdominals, glutes', 'pairs': [
        'On hands and knees with the right arm and left leg extended, she draws the elbow and knee halfway toward each other under the body.',
        'She brings the elbow and knee together under the belly, back rounding. Supporting hand and knee stay planted.']},
    'crab_walk': {'muscles': 'triceps, glutes, core', 'pairs': [
        'Sitting with hands behind her and hips lifted a hand-width, she steps the right hand and left foot forward.',
        'She steps the left hand and right foot forward, hips still lifted. The body moves one step forward.']},
    'box_jump': {'muscles': 'quadriceps, glutes, calves', 'pairs': [
        'From a squat in front of the box with arms swung back, she jumps up, knees tucking toward the chest above the box.',
        'She lands on top of the box with both feet and knees softly bent, then stands.']},
    'broad_jump': {'muscles': 'glutes, quadriceps, hamstrings', 'pairs': [
        'From a squat with arms swung back, she leaps forward in the direction she faces, body extended in a long diagonal in the air.',
        'She lands clearly further forward with knees bent in a squat, absorbing the landing, arms swinging back.']},
    'hindu_pushup': {'muscles': 'chest, shoulders, triceps', 'pairs': [
        'From a high inverted V, she dives the head forward and down until it is a hand-width from the floor between the hands, elbows at ninety degrees.',
        'She pushes through to straight arms with the chest lifted and hips low, like a cobra.']},
    'clap_pushup': {'muscles': 'chest, triceps', 'pairs': [
        'From the bottom of a push-up, she presses up explosively so the whole body leaves the floor, the hands lifting off and spreading wide at shoulder height.',
        'She lands with the hands back on the floor and the elbows bending to absorb it, body straight.']},
    'l_sit': {'muscles': 'abdominals, hip flexors, triceps', 'pairs': [
        'Sitting with hands on the floor beside the hips and knees bent, she presses down through straight arms and lifts the feet just off the floor, hips hovering.',
        'She straightens the legs out in front, parallel to the floor, holding the L on locked arms.']},
    'muscle_up': {'muscles': 'latissimus dorsi, chest, triceps', 'pairs': [
        'Hanging from the bar, seen from behind, she pulls explosively until the chin passes the bar with the elbows driving behind her.']},
    'tuck_jump': {'muscles': 'quadriceps, hip flexors', 'pairs': [
        'From a slight knee bend, she jumps up and pulls both knees to the chest in the air, hands held open beside the knees.',
        'She lands on the balls of the feet with the knees bent, absorbing the landing.']},
    'superman_hold': {'muscles': 'lower back, glutes', 'pairs': [
        'Lying face down with arms extended, she lifts the arms, chest and legs a few centimetres off the floor.',
        'She lifts them a hand-width and holds, only the hips on the floor.']},
    'plank_leg_lift': {'muscles': 'abdominals, glutes', 'pairs': [
        'In a forearm plank, she lifts the straight right leg a hand-width off the floor, hips level.',
        'She lifts the straight leg to hip height and holds. Forearms and left foot stay planted.']},
    'pilates_hundred': {'muscles': 'abdominals', 'pairs': [
        'Lying with head and shoulders lifted and legs at forty-five degrees, she raises the straight arms from the floor to about seventy degrees.',
        'She raises the arms further to vertical, pointing at the ceiling; head and legs hold still.']},
    'bridge_march': {'muscles': 'glutes, hamstrings', 'pairs': [
        'Holding a glute bridge, she lifts the right knee toward the chest to forty-five degrees, hips staying level.',
        'She straightens the lifted leg to point at the ceiling, knee locked. Hips stay high.']},
    'bicycle_hold': {'muscles': 'lower abdominals', 'pairs': [
        'Lying on her back, she lifts the right leg to tabletop, knee bent at ninety degrees.',
        'She lifts the left leg to join it, both shins parallel to the floor, lower back pressed down.']},
    'db_bent_row': {'muscles': 'latissimus dorsi, rhomboids, biceps', 'pairs': [
        'Hinged to forty-five degrees with a flat back and dumbbells hanging from straight arms, she rows them up until the elbows are at ninety degrees.',
        'She finishes with the dumbbells at the ribs and elbows above the back. Torso and legs stay fixed.']},
    'db_arnold_press': {'muscles': 'shoulders, triceps', 'pairs': [
        'With dumbbells in front of the chest and palms facing her, she presses them up to ear height while rotating the palms outward.',
        'She presses to fully locked arms overhead with the palms facing forward. Torso stays still.']},
    'db_fly_floor': {'muscles': 'chest', 'pairs': [
        'Lying on the floor with dumbbells together over the chest, she opens the arms wide with soft elbows, halfway down toward the floor.',
        'She keeps lowering until the upper arms rest on the floor in a T.']},
    'db_pullover': {'muscles': 'latissimus dorsi, chest', 'pairs': [
        'Lying with one dumbbell held over the chest in both hands, she lowers it back over the head to forty-five degrees, elbows slightly bent.',
        'She lowers the dumbbell behind the head close to the floor, ribs staying down.']},
    'db_sumo_deadlift': {'muscles': 'glutes, adductors, hamstrings', 'pairs': [
        'In a wide stance holding one dumbbell between the legs on the floor, knees at ninety degrees, she lifts it to knee height, back flat.',
        'She stands fully, the dumbbell hanging between the thighs, hips locked out.']},
    'db_goblet_lunge': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Holding a dumbbell upright at the chest, she steps the right foot forward and bends both knees to forty-five degrees.',
        'She lowers until the front knee is at ninety degrees and the rear knee is just above the floor, dumbbell still at the chest.']},
    'db_snatch': {'muscles': 'glutes, hamstrings, shoulders', 'pairs': [
        'From a squat holding the dumbbell on the floor in the right hand, back flat, she drives up and pulls the dumbbell to chest height with the elbow high.',
        'She punches the dumbbell overhead to a fully locked arm while standing tall.']},
    'kb_clean': {'muscles': 'glutes, hamstrings, forearms', 'pairs': [
        'From the hinge with the kettlebell hanging at the shins in the right hand, she pulls the bell up close to the body to hip height, elbow bent and tucked, torso still hinged.',
        'The bell rolls into the rack position at the right shoulder, resting on the outside of the forearm, standing tall.']},
    'kb_snatch': {'muscles': 'glutes, hamstrings, shoulders', 'pairs': [
        'From the hinge with the kettlebell behind the legs in the right hand, she snaps the hips and the bell rises to chest height, elbow high.',
        'She punches the bell overhead to a locked arm, the bell resting on the back of the wrist, standing tall.']},
    'kb_turkish_getup': {'muscles': 'core, shoulders, glutes', 'pairs': [
        'Lying on her back with the kettlebell pressed to the ceiling in the right hand, she rolls up onto the left elbow and straightens the left leg along the floor, bell still pointing up.',
        'She pushes onto the left hand, bends the left leg back in and plants both feet, lifting the hips, the arm holding the bell still vertical.']},
    'kb_halo': {'muscles': 'shoulders, triceps, core', 'pairs': [
        'Holding the kettlebell upside down at the chest with both hands, she circles it to beside the right ear.',
        'She continues the circle until the bell is behind the head, elbows pointing up. Torso stays still.']},
    'kb_windmill': {'muscles': 'obliques, shoulders, hamstrings', 'pairs': [
        'With the kettlebell locked out overhead, she pushes the hips to the side and slides the free hand down the opposite leg to the knee, eyes on the bell.',
        'She slides the free hand down to the ankle, the kettlebell arm still vertical, eyes on the bell.']},
    'band_pull_through': {'muscles': 'glutes, hamstrings', 'pairs': [
        'Standing tall holding the band that is fixed low at her feet, hands at the hips, she pushes the hips back and hinges to forty-five degrees.',
        'She hinges until the torso is nearly parallel to the floor, hands at the knees, back flat.']},
    'band_woodchop': {'muscles': 'obliques', 'pairs': [
        'With the band anchored high to her right and both hands above the right shoulder, she pulls it diagonally to the centre of the chest, torso turning.',
        'She pulls through to beside the left knee, torso rotated left, band taut. Feet stay planted.']},
    'band_upright_row': {'muscles': 'side shoulders, upper trapezius', 'pairs': [
        'Standing on the band with hands together in front of the thighs, she lifts the elbows out to the sides halfway to shoulder height.',
        'She pulls until the hands reach chest height with the elbows above the shoulders, band taut.']},
    'band_lateral_raise': {'muscles': 'side shoulders', 'pairs': [
        'Standing on the band holding the ends at her sides, she raises the arms out to about thirty degrees.',
        'She raises until the arms are at shoulder height in a T, band taut. Torso stays still.']},
    'band_deadlift': {'muscles': 'hamstrings, glutes, lower back', 'pairs': [
        'Hinged to forty-five degrees standing on the band with the hands at the knees, she begins to stand, torso rising to twenty degrees.',
        'She stands fully upright with the band taut, hips locked out.']},
    # ---------------------------------------------------------------- cardio machines (Grok 24)
    'm_treadmill': {'muscles': 'quadriceps, hamstrings, calves', 'pairs': [
        'Running on the treadmill, the right foot lands in front on the belt while the left leg trails behind, left arm forward; she moves into mid-stride with both feet under the body.',
        'The left foot swings through and lands in front while the right leg trails behind, right arm forward. The treadmill stays fixed.']},
    'm_bike': {'muscles': 'quadriceps, hamstrings, calves', 'pairs': [
        'Seated on the exercise bike holding the handlebars, she pedals: the right pedal moves from the top of the circle to the front, the left from the bottom to the back.',
        'The right pedal continues down to the bottom of the circle and the left comes up to the top. Torso and hands stay still.']},
    'm_rowing': {'muscles': 'latissimus dorsi, quadriceps, glutes, biceps', 'pairs': [
        'At the catch on the rowing machine, knees bent and arms straight to the handle, she drives with the legs until they are half extended, torso coming upright, arms still straight.',
        'She finishes the stroke: legs fully extended, torso leaning slightly back, handle pulled to the lower chest with the elbows behind her.']},
    'm_elliptical': {'muscles': 'quadriceps, glutes, calves', 'pairs': [
        'On the elliptical holding the handles with one foot plate ahead of the other, she glides so the two plates pass each other and come level under her body.',
        'The front plate travels forward and up, that knee lifting, while the rear plate goes back and down. The machine frame stays fixed.']},
    'm_stepper': {'muscles': 'quadriceps, glutes, calves', 'pairs': [
        'On the stair stepper holding the rails, she presses through the front leg on the upper step, the rear heel and foot lifting a little off the lower step. The machine, its steps and rails stay completely fixed; she does not step over or swap legs.',
        'She presses a little higher through the front leg, the rear foot lifting clearly above the lower step. The machine, its steps and rails stay completely fixed; she does not swap legs. Hands stay on the rails.']},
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
    # ------------------------------------------------ added 2026-11-25 (two key frames)
    'cossack_squat': {'muscles': 'quadriceps, glutes, inner thighs', 'pairs': [
        'She shifts her weight to her right and sits deep over the right heel: the right knee bends fully, the left leg stays straight out to the side with the toes pointing up, chest up, hands still clasped.',
    ]},
    'plank_updown': {'muscles': 'abdominals, triceps, shoulders', 'pairs': [
        'She has pushed up onto both hands: a high plank with straight arms, hands where the elbows were, body in one straight line.',
    ]},
    'toe_touch_crunch': {'muscles': 'abdominals', 'pairs': [
        'She curls the shoulders and upper back off the floor and reaches both hands up to touch the toes; legs stay vertical.',
    ]},
    'prone_y_raise': {'muscles': 'lower trapezius, rear shoulders', 'pairs': [
        'Both straight arms lift off the floor as high as they go in the Y shape, thumbs up, chest lifting only slightly; legs stay on the floor.',
    ]},
    'db_side_bend': {'muscles': 'obliques', 'pairs': [
        'She bends sideways at the waist toward the dumbbell side so the dumbbell slides down to the outside of the knee; hips stay still, no leaning forward.',
    ]},
    'db_skull_crusher': {'muscles': 'triceps', 'pairs': [
        'She bends only the elbows and lowers the dumbbells beside her forehead; upper arms stay vertical.',
    ]},
    'db_concentration_curl': {'muscles': 'biceps', 'pairs': [
        'She curls the dumbbell up to her shoulder by bending the elbow; the elbow stays braced against the inner thigh.',
    ]},
    'db_bulgarian_split_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'She lowers straight down on the front leg until the front thigh is parallel to the floor; the back foot stays on the bench.',
    ]},
    'db_hip_thrust': {'muscles': 'glutes, hamstrings', 'pairs': [
        'She drives her hips up until the torso and thighs form a straight horizontal line, shins vertical.',
    ]},
    'kb_russian_twist': {'muscles': 'obliques, abdominals', 'pairs': [
        'She rotates her torso and brings the kettlebell down beside her hip on one side.',
    ]},
    'm_face_pull': {'muscles': 'rear shoulders, upper back', 'pairs': [
        'She pulls the rope to her face, elbows high and wide, hands beside her ears.',
    ]},
    'db_overhead_triceps_ext': {'muscles': 'triceps', 'pairs': [
        'Her upper arms stay vertical beside her ears. She bends only the elbows so the dumbbell goes down behind her head, forearms pointing back and down, elbows pointing at the ceiling.',
    ]},
    'db_russian_twist': {'muscles': 'obliques, abdominals', 'pairs': [
        'She rotates her torso and brings the dumbbell down beside her hip on one side; feet stay off the floor.',
    ]},
    'db_deadlift': {'muscles': 'glutes, hamstrings, quadriceps, lower back', 'pairs': [
        'She stands up fully upright, hips and knees straight, dumbbells hanging in front of her thighs.',
    ]},
    'db_woodchop': {'muscles': 'obliques, abdominals', 'pairs': [
        'She swings the dumbbell diagonally up across the body to above the opposite shoulder with straight arms, rotating the torso.',
    ]},
    'm_barbell_row': {'muscles': 'lats, upper back', 'pairs': [
        'She pulls the barbell up to her lower ribs, elbows travelling back past the torso; the torso angle stays the same.',
    ]},
    'm_barbell_curl': {'muscles': 'biceps', 'pairs': [
        'She curls the barbell up to her shoulders by bending the elbows; elbows stay at her sides.',
    ]},
    'm_barbell_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'She squats down until the thighs are parallel to the floor, the bar stays on her upper back, chest up.',
    ]},
    'm_overhead_press': {'muscles': 'shoulders, triceps', 'pairs': [
        'She presses the barbell straight overhead until the arms are locked out.',
    ]},
    'single_leg_calf_raise': {'muscles': 'calves', 'pairs': [
        'Nothing changes except the standing foot: its heel lifts high off the floor so she stands on the ball of that foot. The other leg stays bent behind her exactly as before, hands stay on the wall.',
    ]},
    'toes_to_bar': {'muscles': 'abdominals, hip flexors', 'pairs': [
        'Her hands stay on the bar in the same place and her head stays the same size. She folds at the hips and lifts both straight legs up until her toes touch the bar between her hands.',
    ]},
    'm_straight_arm_pulldown': {'muscles': 'lats', 'pairs': [
        'Machine and shoes unmoved; the same short straight bar. With straight arms she sweeps the bar down in an arc until it touches her thighs. The lat on the side of her ribcage stays bright red and visible behind the arm.',
    ]},
    'band_good_morning': {'muscles': 'hamstrings, glutes, lower back', 'pairs': [
        'Same rear three-quarter camera — we still see her back. Shoes in exactly the same place. The band stays behind her neck and under her feet. She hinges forward at the hips with a flat back until the torso is almost parallel to the floor, knees slightly bent.',
    ]},
    'band_straight_arm_pulldown': {'muscles': 'lats', 'pairs': [
        'Shoes unmoved. With straight arms she pulls both hands down in an arc until they are beside her thighs. The band runs from the top of the page down to her fists and ends inside her fists; nothing hangs below the hands.',
    ]},
    'band_front_raise': {'muscles': 'front shoulders', 'pairs': [
        'Shoes unmoved, the band stays under her feet. Each hand holds one free end of the band; there is no bar, strap or handle between the hands. She raises both straight arms forward, toward the viewer, to shoulder height.',
    ]},
    'db_reverse_fly': {'muscles': 'rear shoulders, upper back', 'pairs': [
        'Her torso angle and feet do not change. She raises both arms out to the sides like wings, elbows slightly bent, until the dumbbells are level with her shoulders: the near dumbbell comes toward the viewer in front of her shoulder, the far arm is mostly hidden behind the torso.',
    ]},
    'kb_high_pull': {'muscles': 'glutes, hamstrings, shoulders, trapezius', 'pairs': [
        'Pure side view exactly as before, shoes unmoved. She stands up and pulls the kettlebell up to chest height with both hands; elbows end high, above the hands, pointing out. The arms do not cross the face.',
    ]},
    'm_cable_crunch': {'muscles': 'abdominals', 'pairs': [
        'Her knees stay where they are and her hips do not move back. Her hands stay beside her head gripping the rope, and the rope and cable follow her head down as she curls her torso, rounding the spine, until the elbows reach mid-thigh.',
    ]},
    'db_split_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Both shoes stay exactly where they are. She lowers straight down until the back knee is just above the floor and the front thigh is parallel to the floor; torso upright, dumbbells at her sides.',
    ]},
    'split_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Both shoes stay exactly where they are. She lowers straight down until the back knee is just above the floor and the front thigh is parallel to the floor; torso upright, hands on hips.',
    ]},
    'kb_goblet_lunge': {'muscles': 'quadriceps, glutes', 'pairs': [
        'The foot nearer the viewer does not move. The other foot steps far back and she lowers into a deep lunge, back knee just above the floor, kettlebell still held at the chest, torso upright.',
    ]},
    'm_front_squat': {'muscles': 'quadriceps, glutes', 'pairs': [
        'Her shoes stay where they are. The bar stays on the front of her shoulders with the elbows high. She squats down until the thighs are parallel to the floor, torso upright.',
    ]},
}


def check(raster: dict[str, int]) -> list[str]:
    """Names of exercises whose pair count does not match the widget's frame count."""
    bad = []
    for ex, n in raster.items():
        m = MOTIONS.get(ex)
        if m is None or len(m['pairs']) != n - 1:
            bad.append(ex)
    return bad
