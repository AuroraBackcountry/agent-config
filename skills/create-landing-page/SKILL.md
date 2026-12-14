---
name: "create-landing-page"
description: "Build a landing page for ads, SEO, or backlink traffic. Interviews the user with 5-6 questions, builds with Taste Skill, then reviews and refines with Impeccable."
---

# Create a landing page

Use when the user wants a landing page for paid ads, organic search, or inbound links.

Taste Skill and Impeccable run in separate stages, never on the same generation. Both carry a full build procedure, their font and motion rules disagree, and both add hooks in Claude Code. Taste builds. Impeccable sets context before the build, then reviews and refines after it.

## Step 0: Check dependencies

Run in Claude Code, in the project where the page will live. Confirm:

- Taste Skill, `design-taste-frontend` (tasteskill 2.5 or later). Needs Node 22+ and Chrome, Edge or Chromium.
- Impeccable.

Both install as local-scope plugins for this repo with `bash ~/.agents/plugins.sh --site`. Never `npx skills add`: it writes into `~/.agents/skills`, around the plugin manager.

If one is missing, name it, give the install command, and ask whether to install it or use the built-in frontend-design skill for that stage. Never skip a stage silently.

If the installed Taste Skill uses DESIGN_VARIANCE, MOTION_INTENSITY and VISUAL_DENSITY dials, it is v1 or v2-experimental. Say so, and set the dials from the brief in place of the dealt tokens in Step 3.

## Step 1: Interview

Ask all of these in one round (one AskUserQuestion call or one message). Skip any the user already answered. Push back once on a vague answer.

1. Traffic: paid ads, organic search, backlinks, or a mix? For ads, the ad headline and offer the page must match. For search, the target keyword and intent.
2. Conversion: the single action a visitor should take.
3. Audience: who arrives, what they already believe, and the main objection.
4. Facts: offer, prices, dates, inclusions, guarantees, and the proof that exists (reviews, numbers, credentials, permits).
5. Brand and pictures: an existing site or brand to match (URL or repo path) or a new look; real photos or screenshots available; three words for the voice; anything to avoid.
6. Target: repo or folder, route, stack, and deploy target. Prefer what the project files show.

Write up three things: a brief of 10 lines or fewer, a fact sheet from question 4 (nothing outside it is stated as fact), and a voice card from question 5. Continue without waiting unless answers conflict.

## Step 2: Context (Impeccable, no building)

1. If PRODUCT.md is missing, run `/impeccable init` and give it the brief so it does not repeat the interview.
2. Landing pages are brand register. If PRODUCT.md says product, add a per-route override (`## Register overrides: /<route> is brand`) rather than changing the project register.
3. If the page joins an existing site, run `/impeccable document` to capture its visual system in DESIGN.md, and pull the brand colours and type from it for Step 3.
4. Disable Impeccable's design hook for the build (see `/impeccable hooks`) so Taste's finish gate is the only gate running.

## Step 3: Build (Taste Skill only)

1. Declare the business kind Taste routes on: software, gaming, tech, product, service, or place.
2. Tokens:
   - Existing brand: pass its colours, and type if DESIGN.md defines it, through `start.mjs brand`. Never take a dealt palette here. Taste deals a different palette each run by design, so dealt tokens make every page in a campaign look unrelated.
   - New brand: take the dealt palette, font pairing and hero layout per Taste's rules.
3. Give Taste's copy layer the fact sheet and voice card. Use the user's own photos; any stand-in stays marked as a draft.
4. In an existing project, Taste copies its kit into the public folder and maps the starter's markup onto the project's components. Check its CSS does not leak into the rest of the site.
5. Add the traffic requirements:
   - Ads: headline matches the ad, no site navigation, primary action above the fold or one scroll down.
   - Search: one H1 using the keyword naturally, title, meta description, canonical, semantic headings, alt text, schema markup where it fits.
   - Backlinks: the first screen answers the context the visitor came from.
   - All: one primary action, repeated at natural scroll points.
6. Let Taste's finish gate run until it reports GATE: PASS.

## Step 4: Review (Impeccable, after the gate passes)

1. Re-enable Impeccable's design hook.
2. Run `npx impeccable detect` against the local URL (rules that need a rendered page only run on URLs), then `/impeccable audit`.
3. Fix technical failures directly: contrast, focus states, overflow, tap targets.
4. Run `/impeccable critique` and give the user the scored findings as options. Do not auto-apply taste calls; they can undo the direction Taste set.
5. Re-run Taste's `gate.mjs` once to confirm the fixes broke none of its checks.
6. New brand only: run `/impeccable document` now, so DESIGN.md records this system and the next landing page matches it.

## Step 5: Refine (Impeccable)

Offer the steer commands (bolder, quieter, distill, colorize, typeset, layout, animate, delight, overdrive) and `/impeccable live` for picking an element in the browser and cycling variants. Give each command a narrow target. Apply only what the user flags.

## Output

Write the page into the target project. Leave no scratch files in the user's folders. Finish with the file path, the deploy step, and one next step.
