# LionPet — New Animation Asset Generation Guide

Generate four independent transparent PNG sprite sheets. The reward sheet is an optional fourth atlas for level-based care and celebration animations. The program is being kept asset-independent until the new art is ready. The app currently draws a temporary native lion symbol when no artwork is installed.

## Global art direction — paste into every generation prompt

Create a clean, readable 2D pixel-art sprite animation for the exact same cute white lion cub mascot from the LionPet project. The cub has fluffy ivory-white fur, a slightly oversized head, round ears, a small muzzle, a soft cream-and-gold luxury outfit, tiny paws and a friendly expressive face. Keep the character design, outfit, proportions, outline thickness, pixel density, lighting and palette identical in every frame and every sheet. The character faces RIGHT in every frame. Use a polished high-quality pixel-art game-sprite style with crisp intentional pixel clusters, not photorealism and not 3D.

Technical output rules:
- One complete sprite sheet image, PNG, RGBA with a genuinely transparent alpha channel.
- Every frame cell must be exactly the specified dimensions.
- Exact number of columns and rows. Do not add a title, labels, frame numbers, grid, dividers, gutters, padding, border or watermark.
- One full character pose centered in every cell, with the full tail, ears and paws inside the cell.
- Keep at least 4 px of fully transparent safety padding inside every cell edge. No outline, sparkle, motion mark, hand or neighboring character fragment may touch or cross the cell boundary.
- Keep the character's scale and baseline consistent. Keep enough transparent breathing room so no body part is clipped.
- Animation order is left-to-right within each row, then top-to-bottom.
- No camera movement, no perspective changes, no background, no props, no ground plane, no cast shadow.
- Do not invent extra frames, extra rows or extra columns. Output the sheet only.

IMPORTANT: Image generators sometimes ignore exact sprite-sheet grids. If the output is not exactly the specified pixel dimensions and grid, regenerate or split/repack the cells in an image editor before using it. Do not stretch the character to force a fit.

---

## Sheet A — Main movement and everyday actions

**Exact filename:** `spritesheet.png`

**Save location:** `lion-desktop-pet/Resources/spritesheet.png`

**Grid:** 4 columns × 6 rows = 24 frames

**Cell size:** 128 × 128 px

**Whole sheet:** 512 × 768 px

### Generation prompt

[GLOBAL ART DIRECTION]

Create exactly a 4-column by 6-row sprite sheet. Each cell is exactly 128 × 128 pixels. The complete canvas is exactly 512 × 768 pixels. All 24 frames show the same white lion cub, facing right, in side three-quarter view. Use transparent background.

Rows and exact frame order:

ROW 1 — IDLE AND BLINK (4 frames)
1. Relaxed standing idle, eyes open, tail gently curved.
2. Same pose, eyelids beginning to close.
3. Same pose, eyes fully closed in a natural blink.
4. Same pose, eyes open again, tiny return movement.

ROW 2 — WALK CYCLE (4 frames)
1. Right-facing walk contact pose, front right paw forward.
2. Passing pose, legs beneath body.
3. Opposite contact pose, opposite front paw forward.
4. Opposite passing pose, body returns toward first pose.
The four frames must form a seamless loop.

ROW 3 — RUN / CHASE CYCLE (4 frames)
1. Run contact pose, front paws extended, rear paws pushing off.
2. Airborne running pose, all paws briefly off ground.
3. Opposite run contact pose.
4. Opposite airborne pose.
Energetic but readable; seamless loop.

ROW 4 — JUMP (4 frames)
1. Crouch and compress body in anticipation.
2. Strong push-off, paws leave the ground.
3. Mid-air jump, paws tucked, happy focused face.
4. Descent with front paws reaching toward the ground.
This is a one-shot action, not a loop.

ROW 5 — SLEEP (4 frames)
1. Cub curled down, eyes gently closing.
2. Lying comfortably with eyes closed.
3. Sleeping with a subtle breathing body pose.
4. Same sleeping pose with tiny relaxed breathing variation.
Keep all four frames calm and suitable for a slow loop.

ROW 6 — HAPPY REACTION (4 frames)
1. Happy expression, mouth slightly smiling.
2. Bright open smile, ears lifted.
3. Small joyful bounce with front paws raised.
4. Return to happy standing pose.
Loop gently without changing character identity.

No text or visual separators. Output exactly 512 × 768 pixels, 4 columns × 6 rows, 24 cells.

---

## Sheet B — Mouse interactions, carrying and physics

**Exact filename:** `lionpet_interaction_atlas.png`

**Save location:** `lion-desktop-pet/Resources/Animations/lionpet_interaction_atlas.png`

**Grid:** 8 columns × 5 rows = 40 frames

**Cell size:** 128 × 128 px

**Whole sheet:** 1024 × 640 px

### Generation prompt

[GLOBAL ART DIRECTION]

Create exactly an 8-column by 5-row sprite sheet. Each cell is exactly 128 × 128 pixels. The full canvas is exactly 1024 × 640 pixels. The same white lion cub faces right in every frame. Transparent background. Keep the character fully visible in each cell. This sheet is for macOS desktop-pet mouse interactions.

Rows and exact frame order:

ROW 1 — MOTHER-LION SCRUFF CARRY (8 frames)
1. Upright standing pose, calm.
2. A gentle scruff-lift pose: body begins to rise, head and shoulders lifted.
3. Body fully suspended by the scruff, legs naturally dangling.
4. Suspended pose, front paws hanging loosely.
5. Gentle small side-to-side sway.
6. Cub blinks while being carried, relaxed and safe.
7. Tiny paw wriggle, body still suspended.
8. Stable dangling carry pose, ready to loop.
The carry must look cute and gentle, never painful or distressed. No visible human hand is needed; the app cursor represents the carry point.

ROW 2 — TWO-HAND BODY SUPPORT CARRY (8 frames)
1. Standing pose, body neutral.
2. Body lowers slightly as if being scooped.
3. Cub lifted with chest and belly supported.
4. Suspended horizontal-ish carry, all paws visible.
5. Paws dangle and tail curves naturally.
6. Small body sway.
7. Cub looks toward the cursor, curious.
8. Stable supported carry pose.
No visible human arms or hands. The animation should communicate being gently picked up.

ROW 3 — FALLING AND TUMBLING (8 frames)
1. Sudden release, surprised face, paws spread.
2. Falling upright, body slightly tilted, tail raised.
3. First gentle tumble, body rotates a little.
4. Second tumble, paws briefly above head.
5. Mid-fall with head/eyes visibly spinning or dizzy, use small curved motion marks only if they remain inside the cell.
6. Continue rotation, body turning back upright.
7. Near-ground fall pose, paws stretched downward.
8. Final pre-impact pose, ready for landing.
The lion must remain fully inside each cell with at least 4 px of transparent safety padding. Do not draw a background, ground or speed-line effects outside the character cell.

ROW 4 — HIGH-FALL DIZZY / HEAD SPIN (8 frames)
1. Landing aftermath, dazed eyes.
2. Head tilt left, dizzy expression.
3. Head tilt right, dizzy expression.
4. Head/face spin indication, eyes spiral or visibly unfocused.
5. Wobble left, body stays seated.
6. Wobble right, body stays seated.
7. Blink and begin recovering.
8. Upright but slightly dazed recovery pose.
Use expressive face and head movement; keep body silhouette consistent.

ROW 5 — LANDING AND RECOVERY (8 frames)
1. Paws make contact with the floor, body compressed.
2. Soft squash pose, paws spread for balance.
3. Gentle rebound, body rises slightly.
4. Front paws plant firmly.
5. Hindquarters settle, tail balances the body.
6. Cub lifts head and blinks.
7. Calm stable standing pose.
8. Return to neutral standing pose.
This should resemble a nimble lion cub landing on all four paws, not a human superhero landing.

No text or visual separators. Output exactly 1024 × 640 pixels, 8 columns × 5 rows, 40 cells.

---

## Sheet C — Expressions and emotional personality

**Exact filename:** `lionpet_emotions_atlas.png`

**Save location:** `lion-desktop-pet/Resources/Animations/lionpet_emotions_atlas.png`

**Grid:** 8 columns × 4 rows = 32 frames

**Cell size:** 128 × 128 px

**Whole sheet:** 1024 × 512 px

### Generation prompt

[GLOBAL ART DIRECTION]

Create exactly an 8-column by 4-row sprite sheet. Each cell is exactly 128 × 128 pixels. The full canvas is exactly 1024 × 512 pixels. The same white lion cub is shown in every frame, facing right, using a consistent side three-quarter view. Transparent background. These are expressive character animation frames, not a collection of unrelated portraits.

Rows and exact frame order:

ROW 1 — CURIOUS / OBSERVING (8 frames)
1. Neutral curious standing pose.
2. Eyes glance slightly upward.
3. Eyes glance toward the cursor/right.
4. Ears perk up.
5. Head leans forward.
6. Head tilts slightly.
7. One natural blink.
8. Return to curious neutral.
Keep motion subtle and inquisitive.

ROW 2 — EXCITED / JOYFUL (8 frames)
1. Eyes brighten, smile begins.
2. Big happy smile.
3. Mouth open in joyful excitement.
4. Body crouches in bounce anticipation.
5. Small joyful bounce upward, paws lifted.
6. Paws raised, tail excited.
7. Happy blink, delighted face.
8. Return to joyful standing pose.
Cute and energetic, not exaggerated into a different character.

ROW 3 — POUTY / ANGRY-CUTE (8 frames)
1. Lower lip pout, eyebrows slightly lowered.
2. Look away with offended expression.
3. Head turns slightly away.
4. Ears droop, cheeks subtly puffed.
5. Side-eye glance, arms/paws folded or held close.
6. Eyes close in a dramatic tiny huff.
7. Head lowers with a disappointed pout.
8. Return to the main pout expression.
This is a cute childlike sulk, not an aggressive or frightening expression. Do not add tears unless tiny and subtle.

ROW 4 — STARTLED / SURPRISED (8 frames)
1. Neutral face.
2. Eyes widen suddenly.
3. Ears pop upright.
4. Head pulls back slightly.
5. Front paws lift in surprise.
6. Hold surprised expression.
7. Blink as the surprise fades.
8. Return to calm neutral.
Do not change clothing, fur, body proportions or character identity.

No text or visual separators. Output exactly 1024 × 512 pixels, 8 columns × 4 rows, 32 cells.

---


---

## Sheet D — Care, gold gifts and level-up rewards

**Exact filename:** `lionpet_rewards_atlas.png`

**Save location:** `lion-desktop-pet/Resources/Animations/lionpet_rewards_atlas.png`

**Grid:** 8 columns × 4 rows = 32 frames

**Cell size:** 128 × 128 px

**Whole sheet:** 1024 × 512 px

### Generation prompt

[GLOBAL ART DIRECTION]

Create exactly an 8-column by 4-row transparent RGBA sprite sheet for the same white lion cub mascot. The cub must retain the exact fur, face, body proportions and white-and-gold outfit from the other LionPet sheets. Always face RIGHT. Every frame is centered in its 128 × 128 cell with at least 4 px of transparent safety padding. No visible human hands, text, labels, grid lines, background, border or watermark.

Rows and exact frame order:

ROW 1 — EATING / ENJOYING FOOD (8 frames)
1. Lion looks down at a small unseen treat.
2. Head dips toward the food.
3. Gentle eating/chewing pose.
4. Tiny satisfied chew, eyes soften.
5. Licks muzzle.
6. Small happy blink.
7. Raises head with a pleased smile.
8. Returns to a relaxed standing pose.

ROW 2 — GOLD GIFT / COIN CELEBRATION (8 frames)
1. Lion notices a small golden sparkle near its paws.
2. Eyes widen with delight.
3. Gold-colored sparkle glows around the chest, fully contained in the cell.
4. Lion lifts front paws excitedly.
5. Small joyful bounce.
6. Bright grateful smile, subtle gold glints.
7. Tail swishes happily.
8. Returns to a happy standing pose.
Do not draw coins, text or UI. The app will render the gift value separately.

ROW 3 — LEVEL-UP VICTORY (8 frames)
1. Proud neutral stance.
2. Chest lifts and head rises.
3. Confident joyful expression.
4. Small victory hop.
5. Front paws raised in celebration.
6. Happy landing pose.
7. Proud blink and smile.
8. Return to neutral standing pose.

ROW 4 — HEART BURST / AFFECTION MILESTONE (8 frames)
1. Gentle affectionate smile.
2. Eyes soften and ears perk.
3. Tiny heart-shaped sparkle appears beside the cub, fully inside the cell.
4. Front paw lifts in a friendly gesture.
5. Sweet joyful expression.
6. Two small heart-shaped sparkles, fully inside the cell.
7. Warm blink.
8. Return to affectionate standing pose.

No text or visual separators. Output exactly 1024 × 512 pixels, 8 columns × 4 rows, 32 cells.

## Install and verify the new artwork

1. Generate Sheet A, Sheet B, Sheet C and Sheet D separately. Do not ask the generator to combine sheets.
2. Inspect the image dimensions and count the rows and columns before copying.
3. Confirm transparent background. A white-looking preview is acceptable only if the actual PNG has an alpha channel and transparent pixels.
4. Save each PNG using the exact filename and folder specified above.
5. Do not rename the files or put them in a different folder.
6. Keep the generated original files outside the app bundle as your editable source copies too.
7. Once the three core sheets are in place, run the asset validation and build workflow. Add the optional reward sheet whenever its artwork is ready. Do not resize or crop by eye; correct the grid first.

## Final asset checklist

- [ ] `Resources/spritesheet.png` — 512 × 768, 4 × 6
- [ ] `Resources/Animations/lionpet_interaction_atlas.png` — 1024 × 640, 8 × 5
- [ ] `Resources/Animations/lionpet_emotions_atlas.png` — 1024 × 512, 8 × 4
- [ ] `Resources/Animations/lionpet_rewards_atlas.png` — 1024 × 512, 8 × 4 (optional until reward art is ready)

Every installed PNG must be RGBA with transparency. The program should not need code changes merely because you replace the artwork with a corrected version using the same filenames and grid.
