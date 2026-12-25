# **NINE FEET DOWNWARD**

**GAME DESIGN DOCUMENT**

Prepared by: Wawa Cat  
Document version: v1.15  
Last updated: 25-12-2026  
Status: Final design, with decisions D-01 to D-12 from the post-v1.0 review, D-13 to D-17 from the mechanics prototype D-18 from First Playable D-19 to D-21 from the economy design (FP-07) D-22 from the upgrade list (FP-07c) D-23 to D-25 from the vertical slice plan and D-26 to D-28 from the shop and gem vein decisions D-29 from the enemy roster review, D-30 from the Frenzy look, D-31 from the menus, D-32 from the HUD look, D-33 from the hit reaction, D-34 from the death effects and D-35 from the Frenzy rework merged in (see 15.4). Open questions are tracked in 15.1.

Document Control & Purpose

## **Project identity**

Nine Feet Downward is a short, single-player 2D action-platformer inspired by the downward-descent structure of Downwell. The player controls a cat in a mechanical combat suit, descending through underground biomes to rescue its kidnapped owner from an alien threat.

## **Purpose and audience**

This document defines the player experience, game rules, content, presentation and production scope for designers, programmers, artists, audio contributors and testers. Technical implementation belongs in a separate technical design document.

## **Status conventions**

* Established: explicitly selected by the project owner.  
* Proposed: a design recommendation that still needs approval or testing.  
* To be determined: a value or detail that should be set after a playable prototype exists.

## **Core decisions**

| Topic | Current decision |
| :---- | :---- |
| **Camera** | Vertical scrolling; the camera follows the cat up and down with a fixed offset, without looking ahead by fall speed (D-18). It scrolls upward during the final escape. |
| **Shooting** | Downward-only shooting. One button (Space or Shift, D-14): on the ground it jumps, in the air it fires downward. Each shot uses ammo and its recoil cancels the fall, which is how the player brakes (D-03, D-04). With no ammo, the button gives a small brake instead (D-16). |
| **Falling speed** | Falling speed is capped (D-01). Landing is never punished (D-13). |
| **Upgrade progression** | Gameplay upgrades are run-based and disappear on death. |
| **Death** | Restart from the beginning; no checkpoint respawns. |
| **Run currency / meta rewards** | Gems are the shop currency during a run (D-08). Collected gems also count toward cosmetic unlocks, even after a failed run (D-21). There is no score (D-09). |
| **Level construction** | Each biome is assembled from hand-made chunks picked at random each run. Biome order and the critical path stay fixed (D-10). |
| **Campaign scope** | A short, complete campaign with several biomes and a final boss (scope unchanged, D-11). |
| **Failure** | Health reaches zero (D-13). |
| **Playfield** | A narrow well about one third of the screen wide, centred, with the HUD on the sides (D-15), except the gem streak meter at its top (D-32). |

# **1\. Game Overview & High Concept**

## **1.1 High concept**

Nine Feet Downward is a 2D vertical action-platformer with bullet-hell and roguelike influences. The player controls a cat in a mechanical combat suit, descending through alien-infested underground biomes, shooting downward, collecting gems and buying temporary upgrades to rescue its kidnapped owner.

## **1.2 Design vision and player fantasy**

The player fantasy is a small but determined cat piloting an improvised combat machine in a world far larger than itself. Each run produces a slightly different build, while the fixed campaign provides a clear destination and ending.

## **1.3 Design pillars**

* Descent is the main verb: the player is always navigating downward, and the camera reinforces the sense of depth.  
* Movement is combat: positioning above enemies is essential because weapons fire downward only. Shooting is also how the cat brakes and hovers.  
* Risk and reward: gems, shops and upgrades encourage players to take optional risks, while health makes careless play costly.  
* A compact complete adventure: the game has a defined sequence of biomes and a final boss rather than an endless mode as its main campaign.

## **1.4 Non-goals**

* No multiplayer or online competitive mode in the initial release.  
* No open-world exploration or branching narrative campaign.  
* No permanent statistical upgrades that make the cat stronger at the start of every run.  
* No complex inventory, crafting or equipment-management system unless later required by the core loop.

## **1.5 Genre, perspective and player role**

2D action-platformer with bullet-hell combat and run-based roguelike progression. The player controls a single cat in a side-view playfield with a vertically scrolling camera.

## **1.6 Platform and play context**

Primary platform: Windows PC with keyboard input; controller support if time permits. The campaign should be completable in a few focused sessions; exact length is to be determined through testing.

## **1.7 Unique selling proposition**

The hook is that the gun is also the brake: every downward shot cancels the fall, ammo refills only on landing or stomping, so the player keeps choosing between attacking, hovering and touching down.

# **2\. Player Experience, Goals & Game Flow**

## **2.1 Player objective and victory/failure states**

**Primary objective**  
Control the cat in its mechanical combat suit and descend through the underground biomes to reach the alien stronghold, defeat the final boss and rescue the kidnapped owner.

**Victory conditions**  
Descend through the four underground biomes.

Defeat the final boss in The Nest.

Rescue the owner and escape to the surface.

In the vertical slice, which has only one biome, reaching the bottom of the biome ends the run as a win (D-24).

**Failure conditions**  
Health Depletion: health reaches zero from enemy attacks, hazards or other damage.

Health depletion ends the run. Run upgrades are lost, collected gems are added to unlock progress (D-21), and the player restarts from the beginning with no checkpoints.

## **2.2 Core gameplay loop**

Descend through the environment → position above threats → shoot downward to defeat enemies and brake the fall → land or stomp to refill ammo → collect gems → fill the Gem High meter (Frenzy mode), spend gems in shops on recovery items and take a free upgrade in power-up rooms → continue descending.

**2.3 Secondary and long-term loops**  
Gem collection: gems from breakable objects and defeated enemies fill the Gem High meter, are spent in shops and count toward unlocks after a run.

Weapon and upgrade experimentation: try different weapons and temporary upgrade combinations during each attempt.

Unlock pursuit: accumulated gem totals unlock additional modes or non-essential content (list and costs to be determined).

**2.4 Minute-to-minute play flow**  
The cat descends a vertically scrolling section, moving and jumping between platforms while gravity pulls it down.

Enemies and hazards appear above, beside and below. The player positions above enemies so downward shots connect, and defeated enemies and breakable objects release gems.

Along the way the player may find a shop, a huge gem vein or a weapon module, and chooses between a safer route and a riskier optional route with greater rewards.

**2.5 Game-state and screen flow**  
Mouth of the well (title screen, already playable) → fall in → Gameplay → Pause/Settings → Gameplay. If health reaches zero: Gameplay → Game Over/Run Results → gem tally and unlock progress update → Start New Run, back at the mouth of the well. Defeating the final boss leads to the rescue sequence, ending and credits.

**2.6 Difficulty curve and onboarding**  
The opening area teaches movement, jumping, downward shooting and braking, and gems. Later biomes add new enemy types, denser encounters and trickier terrain; difficulty rises through new combinations and patterns, not just larger enemy health.

**2.7 Feedback and reward cadence**

| Action | Player feedback |
| :---- | :---- |
| Fire weapon | Clear projectile animation and firing sound. |
| Hit enemy | Visible hit reaction and impact sound. A bullet on the turtle breaks with a spark (D-29); a bullet on the terrain leaves a small impact. |
| Defeat enemy | Defeat animation and reward drop, where applicable: a flash and a puff of smoke where the enemy was, and the gems at once. A dead turtle leaves its shell, which fades out (D-34). |
| Collect gem | Collection effect (a short flash where the gem was, D-34), sound and gem counter update. |
| Gem High meter increases | Meter visibly fills and communicates progress. |
| Buy/acquire upgrade | Purchase confirmation and clear indication of the upgrade effect. |
| Take damage | Health display changes with a readable damage reaction: a white flash and a burst of shards where the cat was hit, then the cat tumbles in the air and blinks while invulnerable (D-33). |
| Land | Landing effect; ammo refills. |
| Enter new biome | Distinct environmental palette, enemy presentation and music/ambience change. |
| Defeat final boss | Boss defeat feedback followed by the rescue sequence. |

**3\. Gameplay Mechanics & Game Rules**

**3.1 Rule taxonomy and glossary**

| Term | Definition |
| :---- | :---- |
| Run | One attempt to complete the campaign from its beginning. |
| Descent | The player's downward progression through the underground. |
| Gem | A collectible resource dropped as a pickup by eligible enemies and breakable objects. The player must collect it. Gems are also the run currency. |
| Gem High meter | A meter filled by collecting gems. When full, the cat enters Frenzy mode. |
| Frenzy mode | A temporary state triggered by a full Gem High meter that rewards continuous combat (see 3.8). |
| Run currency | Gems. There is no separate currency (D-08). |
| Run-based upgrade | A temporary improvement that is lost when the run ends. |
| Biome | A distinct underground region with its own environment, hazards and enemy set. |
| Chunk | A hand-made level piece. A biome is built by stacking chunks (see 3.10). |
| Max fall speed | The highest speed the cat can fall at. Gravity stops accelerating the cat beyond it. It only limits speed; landing is never punished (D-13). |
| Recoil | The upward push of each downward shot. It cancels the fall and lifts the cat slightly. |
| Ammo | The limited number of shots available before the cat must land or stomp to refill. |
| Stomp | Landing on top of a stompable enemy from above to defeat it. |

**3.2 Movement and traversal (MEC-01)**  
The player moves left and right, jumps, and is pulled down by gravity whenever airborne. Horizontal air control is subject to tuning. Movement must support navigating platforms, avoiding hazards and positioning above enemies. Holding the button makes a higher jump; letting go early cuts it (variable jump height). Input bindings are listed in section 8.3; speed, acceleration, jump strength and gravity are to be determined through prototyping.

**3.3 Downward shooting and weapons (MEC-02)**  
The mech suit's weapons fire downward only. The player does not freely aim in four directions. The player must use horizontal movement, jumping and falling position to align shots with enemies below.

* Projectiles travel downward from the player or the suit's weapon mount.  
* One button does both jobs (D-14): Space or Shift jumps on the ground. In the air, pressing it and holding it fires continuously. The press that was used to jump must be released and pressed again before it fires.  
* Weapons may differ in damage, fire rate, projectile count, spread, speed, **recoil** and special behavior.  
* The baseline weapon is to be confirmed in the prototype.

**Recoil (D-03)**

* Each shot cancels the falling speed and lifts the cat slightly (prototype: up to 35 px/s).  
* Upward speed from recoil is capped, so the player cannot climb back up the level by firing repeatedly.  
* Recoil is a weapon stat like damage and fire rate. For example, a spread gun brakes hard but fires slowly, while a rapid-fire gun brakes weakly but steadily. Choosing a weapon therefore affects movement as well as combat (supports H-04).

**Dry brake (D-16)**

* With no ammo, an in-air press brakes the cat a little instead of firing: a push upward (prototype: 240 px/s, never lifting above 60 px/s). At max fall speed it roughly halves the fall speed for a moment, clearly weaker than a real shot.  
* The press that fires the last bullet never brakes. The next press brakes at once, and holding the button repeats the brake at most once every 0.35 s.  
* Landing resets the timer. The press that started a jump never brakes.

**Ammo (D-04)**

* Weapons have limited ammo.  
* Ammo refills completely when the cat lands on a standable surface or stomps an enemy.  
* With no ammo the cat cannot fire; the button only gives a small dry brake (D-16).  
* The HUD shows ammo (see 8.1).  
* Design consequence: players land often to refill.

Ammo count, recoil strength and the upward-speed cap are tuned in the prototype (Q-06).

**3.4 Combat and enemies (MEC-03)**  
Combat is based on positioning and projectile timing. The player attempts to remain above enemies so downward shots can hit them, while avoiding enemy contact and attacks.

Enemy roster is listed in section 6.3. Enemies are defeated by shooting, stomping or both: landing on a stompable enemy from above damages or defeats it. Some enemies can only be stomped, others can only be shot, and spiked enemies and hazards cannot be stomped.

**Damage scale (D-19)**

* The basic weapon deals **10 damage** per bullet, and **15 in Frenzy** (3.8).  
* A common enemy has **15 health**: two shots normally, one shot in Frenzy. The basic weapon should never kill a common enemy with one shot outside Frenzy.  
* A breakable block has **10 health**, so one shot still breaks it and the pace stays fast.  
* Rule for new enemies: give them health in **multiples of 15** (15, 30, 45…), so Frenzy always saves at least one shot.  
* Getting hit without dying must show clear feedback (2.7): a short flash or freeze on every hit, not only on death.  
* A stomp still defeats an enemy at once, whatever its health (D-06).  
* Stomp-only enemies such as the turtle ignore bullets, so this scale and Frenzy do not apply to them (D-29).  
* The player's health uses its own small scale (3 health, an enemy hit costs 1). It does not follow the weapon damage scale.

The spiked enemy (D-17) is a patrol enemy with a spiked top. Two shots kill it (one in Frenzy), but landing on it costs 1 health and knocks the cat up without refilling ammo, so the player has to brake and choose where to land. It is the crawler of 6.3 (D-29).

The turtle can only be stomped (6.3, D-29). A bullet that hits it breaks on its shell with a spark and a clang and deals no damage, so the player sees at once that shooting does not work. Together, the turtle and the crawler teach when to stomp and when to shoot.

**Stomp rules (D-06)**

* Stomping a stompable enemy defeats it.  
* A stomp defeats the enemy at any speed, costs no health, refills ammo and bounces the cat as high as a jump; holding the button keeps the full bounce, letting go cuts it.  
* Stomp, bounce, shoot and stomp again is an air combo.

Enemy health, damage, speed, attack patterns and gem-drop rates are to be balanced in playtesting.

**3.5 Breakable objects and collectibles (MEC-04)**  
Some environmental objects can be destroyed by the player's attacks and may release gems or other rewards. They must look clearly breakable and give clear feedback when destroyed.

Gems drop from both defeated enemies and breakable objects as pickups, and the player must collect them (D-07).

**3.6 Health, damage and death (MEC-05)**  
The player has a limited health pool. Enemy attacks, contact with dangerous enemies and environmental hazards may reduce health. The maximum and starting health values are to be determined.

* When health reaches zero, the run ends immediately.  
* All run-based upgrades and unbanked run resources are cleared, except that collected gems are counted toward the specified unlock progression.

**3.7 Falling speed (MEC-06)**  
Landing at any speed is safe (D-13). The max fall speed (D-01) only limits how fast the cat can fall. Touching down refills ammo (D-04).

**3.8 Economy, gems and purchases (MEC-07)**  
Gems come from eligible breakable objects and defeated enemies, as pickups the player must collect (D-07). Each gem:

* fills the Gem High meter;  
* is currency for shop purchases during the run (D-08);  
* counts toward persistent unlock progress, even if the run ends (D-21). This unlock tally is separate from temporary gameplay upgrades, and gems spent in shops still count toward it (D-27).

There is **no score system** (D-09). Gems are the only resource the player counts.

Each system has one job, so players can tell them apart (12.5): **shops sell recovery, power-up rooms give upgrades** (D-20).

**Shops (D-20)**

* A shop sells **consumables only**, never upgrades. Each shop shows 3 items picked at random from the list below, without repeats.  
* Slot 1 always holds a cheap item (1×). If the cat has 1 health or less, slot 1 is always "+1 health".  
* Prices are given in price units (1×). One unit is about **one quarter of the gems an average player collects in a biome**. The working value is **1× = 60 gems** (60 / 100 / 60 / 180 for the items below), replaced after the first playtest with filled chunks. Prices rise in each later biome.

| Item | Effect | Price |
| :---- | :---- | :---- |
| Repair kit | +1 health | 1× |
| Large repair kit | +2 health | 1.7× |
| Extra magazine | +1 max ammo for the rest of the run | 1× |
| Armour plate | +1 max health, and heals 1 | 3× |

**Choosing in shops and power-up rooms (D-26)**

* While the cat stands still on the ground at a shop or power-up room, the one button (D-14) opens a choice panel instead of jumping.  
* Left and right move the selection; the button buys or takes the selected item. The shop panel also has an exit slot. The power-up panel has none, because the upgrade is free.  
* The whole game pauses while the panel is open, including enemies, bullets and the gem streak timer, so choosing never costs the player health or their Frenzy.

**Placement of special chunks (D-20)**

* Every biome has exactly **1 shop**, placed in the second half of the biome.  
* Every biome has **1–2 power-up rooms**, spaced apart, so no biome leaves the player without an upgrade.  
* A huge gem vein has 30 health and drops 30 gems when broken (D-28), more than half of the streak Frenzy needs (D-35). A biome has 0–3 of them, spaced apart.  
* Special rooms sit only between zones, in fixed positions; the chances of the optional ones are tuned in playtests (`level_metrics.md` 6.7).

**Unlocks (D-21)**

* Every gem collected adds to a lifetime gem total, which is saved even when the run ends in death.  
* The total passes about 4–5 milestones. Each milestone unlocks a **cosmetic** item: a colour palette for the cat or the mech. Milestone values are set once the price unit is known.  
* Finishing the campaign unlocks a **hard mode**.  
* Unlocks never give permanent stats (3.9). Play styles like Downwell's are out of scope.

**Gem High and Frenzy mode (D-09)**

* Purpose: keep the combat tempo up and reward continuous play.  
* The Gem High meter is a **gem streak**. Each gem collected adds to it and restarts a short timer. When the timer runs out, the streak drops to 0.  
* The timer stands still while a choice panel is open (D-26) and during the fall between two zones, where no gem can be collected (D-35).  
* When the streak reaches the threshold, Frenzy starts **automatically**, with no input. Frenzy ends when the timer runs out. Taking damage or landing does not end it.  
* Starting values (tuned in playtests): threshold **50 gems**, timer **4 s** (D-35).  
* Effect: the weapon deals more damage (basic weapon: 10 → 15, D-19). Fire rate and recoil do not change, so braking feels the same (D-03). A common enemy (15 health) then dies to one shot instead of two, so the cat spends less ammo and less time hovering per kill and keeps falling.  
* Frenzy shows on the muzzle flash, which turns from yellow to orange-red (D-30), and on the bullets, which are **1.5 times as big**. Their hitbox grows by the same amount, so they reach wider and the picture stays honest (D-35). A bullet is never wider than the cat, or it would break on the wall she slides along.  
* Frenzy bullets also fly faster (D-30). The multiplier is still open: at the cat's top fall speed a faster bullet can skip a thin enemy between two physics ticks, so the value waits for that check.  
* Each weapon declares its own Frenzy damage.  
* The HUD shows both the streak and the time left (8.1).

**3.9 Player abilities and upgrades (MEC-08)**  
Upgrades improve the cat's mech suit for the current run only. There are five categories (D-22): offensive, projectile, defensive, mobility and utility (gems, Frenzy, shops, power-up rooms).

Upgrades come only from **power-up rooms**, not from shops (D-20). A power-up room offers 3 upgrades at random. The player takes 1 for free, and each upgrade can be taken only once per run.

**Upgrade list (D-22)**

A run has at most 8 power-up rooms (4 biomes × 2), so the pool needs at least 10 upgrades for the last room to still offer 3. Most ideas come from Downwell's upgrades, adapted to this game's rules (damage scale D-19, recoil braking D-03, refill on landing D-04, dry brake D-16). Names are working titles. Numbers are starting values, tuned in playtests. "VS" marks the upgrades built for the vertical slice; the others come after it.

| # | Category | Upgrade | Effect | VS |
| :---- | :---- | :---- | :---- | :---- |
| 1 | Offensive | Blast stomp | A stomp sets off a small blast (radius about 24 px, 15 damage), enough to kill a common enemy next to the one stomped. | Yes |
| 2 | Offensive | Chain break | Breaking a block also breaks the blocks touching it, one after another (about 0.08 s apart). | Yes |
| 3 | Offensive | Corpse bomb | A defeated enemy leaves a corpse for a few seconds; shooting the corpse makes it explode. | Later |
| 4 | Projectile | Gem shot | Each gem collected fires one extra bullet downward (10 damage), using no ammo. | Yes |
| 5 | Projectile | Piercing rounds | A bullet passes through one enemy before it is spent. Blocks and walls still stop it. | Yes |
| 6 | Defensive | Scavenger | Touching an enemy corpse eats it; every 8 corpses restore 1 health. | Later |
| 7 | Defensive | Slow moment | Taking damage slows everything around the cat for about 1 s, giving time to escape. | Yes |
| 8 | Mobility | Spring legs | Jumps and stomp bounces are about 15% higher. | Yes |
| 9 | Mobility | Jet brake | With no ammo, holding the button brakes the fall continuously, like a jetpack, instead of the small repeated dry brake (D-16). | Yes |
| 10 | Utility | Gem reload | Collecting gems refills ammo by half the gems collected (a common enemy's 3 gems give back 1–2 shots). | Yes |
| 11 | Utility | Long streak | The gem streak timer lasts longer than the normal 4 s (length open since D-35), so Frenzy is easier to reach and keep. | Later (needs Frenzy) |
| 12 | Utility | Member card | Shop prices are 10% lower. | Later (needs shops) |
| 13 | Utility | Extra choice | Power-up rooms offer 4 upgrades instead of 3. | Yes |

* Corpse bomb and Scavenger need a new mechanic: defeated enemies leave a corpse for a short time. They are built after the vertical slice.  
* Combinations meant to create different playstyles (H-04): hovering (Gem reload, Jet brake), stomping (Blast stomp, Spring legs), clearing paths (Chain break, Piercing rounds).  
* Considered and left out: a stronger gem magnet (gems already fly to the cat within 48 px), damaging bullet casings, drones (costly; possible in content production), and upgrades for systems this game does not have (bullet spread, water, decoys).  
* No upgrade adds plain damage (it would let the basic weapon kill a common enemy in one shot, D-19), max ammo or max health (shops sell those, D-20).

Weapon modules are special pickups that grant a new weapon or modify the current one; whether they replace, add to or modify it is to be determined. Because recoil is a weapon stat (D-03), a weapon module also changes how well the cat can brake.

* Upgrade combinations should create different viable playstyles.  
* No permanent statistical upgrades are planned for the initial design. Unlockables may provide additional modes or content, but should not undermine the run-based upgrade model.

**3.10 Randomness and determinism**  
Randomized elements may include some upgrade offerings, collectible placement, encounter variations and special encounters (shops, power-up rooms, huge gem veins, weapon modules). How many shops, power-up rooms and gem veins a biome has is set in 3.8 (D-20); weapon module rates are to be determined. The biome order, objective, critical path and final boss stay fixed. Randomness must never create unavoidable damage, impossible landings or unwinnable encounters.

**Level construction from chunks (D-10)**

* Each biome is made of many hand-made **chunks**. Each run picks some of the biome's chunks at random and stacks them in sequence.  
* Proposed chunk standard: every chunk has the same width (the playfield width), is about 1–2 screens tall, and has its entrance on the top edge and exit on the bottom edge at agreed positions, so any chunk can connect to any other.  
* Chunk types:  
  * **regular chunks**: about 8–12 per biome (proposed);  
  * **special chunks**: shop, power-up room, huge gem vein, weapon module;  
  * **fixed chunks**: the opening tutorial, biome transitions, the boss arena.  
* Every chunk is checked to make sure it has no unavoidable damage and no impossible drop.

**3.11 Saving, loading and replay**  
Gem tallies, unlocked modes/content and settings persist between sessions (unlock list: D-21); run upgrades and temporary run state do not. The save system must keep persistent unlock data separate from run data.

**4\. Missions, Levels & Progression**

**4.1 Campaign structure**  
The campaign is a sequential downward journey through several underground biomes. The working structure contains four areas; names and exact count are provisional.

| Order | Biome | Purpose |
| :---- | :---- | :---- |
| 1 | The Upper Caverns | Teach movement, jumping, downward shooting, braking, and gems. |
| 2 | The Occupied Depth | Introduce more complex terrain, new enemy variations and traps. |
| 3 | The CORE | Increase enemy density and introduce advanced alien attack patterns. |
| 4 | The Nest | Final biome; ends with the boss fight, then a playable jetpack ascent to the surface. |

**4.2 Tutorial / first playable**  
The first playable begins in a relatively safe part of The Upper Caverns. It introduces movement and jumping first, then stomping a simple enemy (the turtle, D-29), then downward shooting, gems and a breakable object, then an upgrade or purchase opportunity. A shaft at the end teaches braking and hovering by shooting, over a crawler that can only be shot. It succeeds if a new player can do all of this without external explanation.

**4.3 Biome synopsis and objectives**

**LVL-01 — The Upper Caverns**  
The entrance to the underground world. The environment is open and readable, with simple platforms, basic creatures and the first breakable objects. The goal is to teach the core controls and establish the descent.

Introduces: movement, jumping, downward shooting, stomping, gems, breakable objects, and the first shop or upgrade. Hazard: fixed spikes on the terrain; touching them from any side costs 1 health and knocks the cat up without refilling ammo. Shots pass through and never break them (D-23). Enemies: bats, alien jellies, turtles, crawlers and giant spiked snails (see 6.3), which teach when to shoot and when to stomp.

**LVL-02 — The Occupied Depth**  
A region where alien flora and fauna are spreading through the caves. The terrain is trickier, with spike traps and more varied alien creatures.

Introduces: spiked platforms, more complex terrain, faster enemies (flying eyeballs, larger alien jellies), UFOs that track the player and break blocks, and robot soldiers that fire arcing shots. Special encounters (shops, weapon modules, gem veins) begin appearing regularly.

**LVL-03 — The CORE**  
The player enters a highly advanced alien headquarters. Metallic, mechanical architecture replaces natural rock, and encounters are denser and faster.

Introduces: advanced aliens with ranged attacks (turrets firing horizontal lasers, matured alien jellies shooting slow projectiles), very fast mini UFOs and more numerous UFOs. Denser enemy placement demands better falling-speed control.

**LVL-04 — The Nest**

The deepest region and the center of the alien threat, leading to the final boss arena. Enemy roles from earlier biomes appear in combination, testing everything the player has learned.

Contains: the final boss encounter. After the boss, the player escapes upward in a playable ascent (see 4.4).

**4.4 Final boss and escape sequence**

Proposed. The final boss is the alien leader at the heart of The Nest. Because weapons fire downward only, the fight takes place in a vertical arena where the boss stays below the player's firing position and attacks upward, so the player must keep positioning above it while avoiding its patterns. Exact phases, health and attack patterns are to be designed and tuned in prototyping.

* Phase 1 – Learn the patterns: slow, readable attacks with a clear vulnerable moment after each pattern.  
* Phase 2 – Arena pressure: platforms shift or break and minions join the fight, forcing controlled descents and landings.  
* Phase 3 – Final stand: faster, combined patterns and shorter vulnerability windows.

Escape sequence: once the boss is defeated and the owner rescued, the suit's jetpack, which is unavailable during the descent, activates and the game switches from descent to ascent. This is the final playable section and a deliberate gameplay switch-up: the camera scrolls upward and the cat rises toward the surface instead of falling, so the rules the player mastered during the descent are inverted. It ends at the surface, followed by the ending and credits. Exact controls (thrust, firing direction, hazards) are to be determined.

**4.5 Critical path and optional routes**

The critical path is a continuous descent through the required biomes. Optional side paths may hold extra gems, breakable objects, shops or harder encounters, and must offer worthwhile rewards without making completion depend on them. Levels must give enough visibility and reaction time to see upcoming platforms and landing surfaces. Optional challenges (such as clearing an enemy group or finishing an encounter without damage) are P2 content, included only if scope allows.

**4.6 Encounter pacing**

* Early campaign: teach one mechanic or enemy behavior at a time.  
* Middle campaign: combine enemy roles, platforms and hazards; give players opportunities to use their run build. Special encounters such as shops, huge gem veins and weapon modules can provide optional recovery, rewards or build changes between demanding sections.  
* Late campaign: test positioning, falling-speed awareness and upgrade synergy through more complex encounters.  
* Final boss: combines the central mechanics in a multi-phase encounter (see 4.4).

* Escape: the final playable section, which flips the descent into an ascent so the ending feels distinct from the rest of the campaign.

**4.7 Completion and replayability**  
The campaign ends when the final boss is defeated, the owner is rescued and the cat escapes to the surface. Replayability comes from run-based upgrade combinations, varied encounters and rewards, optional gem collection, unlockable modes and growing mastery. The initial release prioritizes a complete, balanced campaign over extensive procedural generation: run-to-run variety comes from shuffling hand-made chunks (3.10), not from generated terrain.

# **5\. Game World, Geography & Environment**

## **5.1 World premise and spatial organization**

The game takes place in a large underground environment occupied by aliens. The world is organized vertically: each biome sits deeper than the last and signals growing proximity to the alien stronghold where the owner is held.

## **5.2 Areas and locations**

The four biomes are described in section 4.3: The Upper Caverns (tutorial entrance), The Occupied Depth (spreading alien growth), The CORE (alien headquarters) and The Nest (final area and boss arena). Each biome needs a distinct silhouette, palette, platform language and enemy identity.

## **5.3 World scale, travel and navigation**

The vertically scrolling camera follows the cat up and down with a fixed offset below it (D-18), so a braking shot never jerks the view, and keeps enough of the area below visible for the player to anticipate platforms, enemies and hazards. The offset and smoothing are tuned in playtesting; movement should be smooth and avoid abrupt jumps. Camera shake, if used, is brief and adjustable. During the escape sequence the camera scrolls upward. Navigation relies on readable terrain and visual landmarks rather than a world map.

## **5.4 Environmental storytelling**

Changes in architecture, alien structures and abandoned equipment suggest the player is nearing the alien center. Storytelling stays visual and lightweight so it does not interrupt the fast descent.

# **6\. Characters, AI & Narrative**

## **6.1 Player character**

The protagonist is a cat piloting a mechanical combat suit that provides its weapons and defensive equipment. The small cat contrasts with the vast, hostile world, emphasizing its determination to rescue its owner. The cat's name and personality are not yet specified.

## **6.2 Owner**

The owner's kidnapping motivates the descent. The owner is introduced early through a short opening scene or image; their name and appearance are to be decided.

## **6.3 Enemies and AI roles**

| Enemy (zone) | Behavior and how to defeat |
| :---- | :---- |
| **Bat (Upper Caverns)** | Fast; tracks the player's movement. Can be shot or stomped. |
| **Alien Jelly (Upper Caverns)** | Very slow; tracks the player's movement. Can be shot or stomped. |
| **Turtle (Upper Caverns)** | Moves horizontally along a platform. Can only be stomped: bullets break on its shell without damage (D-29). |
| **Crawler (Upper Caverns)** | Moves horizontally and vertically along platforms and walls, faster than the turtle. Can only be shot: landing on it costs 1 health and knocks the cat up (D-17). The vertical slice uses the spiked enemy, a crawler that stays on its platform; wall crawling comes in content production (D-29). |
| **Giant Spiked Snail (Upper Caverns)** | Moves vertically along walls only; large health. Can only be shot. |
| **Spiked Platform (Occupied Depth)** | Static hazard that damages the player on contact. |
| **Flying Eyeball (Occupied Depth)** | Tracks the player like the bat, but faster. Can be shot or stomped. |
| **Large Alien Jelly (Occupied Depth)** | A bigger, faster alien jelly. Can be shot or stomped. |
| **UFO (Occupied Depth)** | Fast; tracks the player and can break blocks; large health. Can be shot or stomped. |
| **Robot Soldier (Occupied Depth)** | Fires a shot slightly upward that curves down toward the player's position. Can be shot or stomped. |
| **UFO (The CORE)** | Same as the Occupied Depth UFO, but appears in greater numbers. |
| **Mini UFO (The CORE)** | Moves side to side at very high speed. Can be shot or stomped. |
| **Turret (The CORE)** | Fires a laser horizontally toward the player. Defeat method to be determined. |
| **Matured Alien Jelly (The CORE)** | Shoots slow-moving projectiles. Can be shot or stomped. |
| **Enemy mix (the CORE)** | Enemies from earlier zones appear in combination (final roster to be confirmed). |
| **Final boss (The Nest)** | Major encounter that tests the player's mastery of descent and combat (see 4.4). |

**Vertical slice roster (D-29):** the turtle and the crawler only. The bat, the alien jelly and the giant spiked snail come in content production.

Each zone adds new behaviors on top of the previous one. Detection ranges, movement speeds, attack intervals, health and damage are to be defined per enemy once the first combat prototype is available.

## **6.4 Backstory and plot outline**

An alien force kidnaps the cat's owner. Wearing a mechanical combat suit, the cat descends through increasingly hostile biomes to the alien nest, defeats the boss, rescues its owner and escapes to the surface using the suit's jetpack. Further lore is optional and should not distract from the rescue story.

## **6.5 Cutscenes and presentation**

A short, skippable opening establishes the kidnapping and the cat's decision to descend. Biome transitions may use brief title cards. The rescue and escape sequence is the campaign's emotional payoff.

## **6.6 Essential character animations**

* Idle and movement.  
* Jump, fall and landing.  
* Weapon firing and recoil.  
* Taking damage and defeat.  
* Collecting gems and acquiring an upgrade.  
* Victory, rescue and jetpack escape.

# **7\. Art Direction & Asset Design**

## **7.1 Art direction**

Proposed direction: stylized 2D pixel art with strong silhouettes and readable animation. The cat and mech suit should be the most recognizable visual element. Underground backgrounds can be detailed and atmospheric, but should use lower contrast than gameplay-critical objects. The tone mixes danger and action with the charm of a small animal on an oversized rescue mission.

## **7.2 Character and environment specifications**

The cat/mech sprite must clearly communicate facing, airborne state, firing and damage. Enemies need distinct silhouettes that allow players to recognize their role quickly. Platforms must have clear edges and readable collision boundaries. Breakable objects should look different from solid scenery.

## **7.3 Lighting, color and legibility**

Biome palettes may become darker or more unusual with depth, but the player, enemies, projectiles, gems and hazards must remain distinguishable. Do not rely on color alone to communicate danger or pickup status; use shape, animation or icons as additional cues.

## **7.4 Asset inventory**

The production asset list should include player sprites, enemy sprites, boss sprites, biome backgrounds, platforms, breakable objects, gems, projectiles, pickups, upgrade/shop props, UI icons, effects and menu art. Asset IDs and final naming conventions can be added when the production tracker is established.

# **8\. User Interface, Controls & Accessibility**

## **8.1 HUD**

The gameplay HUD should prioritize the player's health, ammo (D-04), current gem count, Gem High meter and any active upgrade information. The HUD should remain compact so it does not hide upcoming platforms or enemies. Health and ammo are bars divided into one part per point, and the gem streak meter sits at the top of the well (D-32).

## **8.2 Menu hierarchy**

* Title screen: the mouth of the well, with the game title above the cat. The player controls the cat at once and starts the run by falling in. There is no separate main menu (D-31).  
* Pause Menu: Resume, Restart, Settings and Quit, with the total gem tally. Restart and Quit ask for confirmation and warn that the gems of the run are lost (D-31). At the mouth of the well there is no Restart and no warning.  
* Settings: screen shake, sound volume and full screen. Credits come later.  
* Game Over / Run Results: show "GAME OVER" or "CLEARED!" (D-24), then the gems collected, the total counting up and an option to retry. Unlock progress comes with the unlocks.  
* Ending: rescue, escape sequence and credits.

## **8.3 Input mapping**

| Action | Proposed default input |
| :---- | :---- |
| **Move left** | A / Left Arrow |
| **Move right** | D / Right Arrow |
| **Jump** | Space or Shift on the ground |
| **Fire weapon** | Space or Shift while airborne (D-14) |
| **Pause** | Esc |

Holding the button in the air fires continuously (D-14). Controller mapping is to be confirmed. Remappable controls are desirable if scope permits.

## **8.4 Tutorials and prompts**

Brief contextual prompts teach movement, jumping, downward shooting, braking, gems and purchases, and do not repeat once a mechanic is learned. A controls/help screen is available from the pause menu.

## **8.5 Feedback and error states**

The UI clearly communicates insufficient currency, successful purchases, damage and run failure, using a short message or visual cue when an action cannot be performed.

## **8.6 Accessibility**

* Allow adjustment of music and sound-effect volume.  
* Provide readable UI text and clear contrast.  
* Avoid relying on audio alone for critical warnings.  
* Provide an option to reduce camera shake and intense screen effects.  
* Use distinct visual cues for hazards and pickups.

## **8.7 Localization**

All in-game text is in English (D-25). Text is kept separate from art so more languages can be added later.

# **9\. Audio, Music & Dialogue**

## **9.1 Audio identity**

Audio should reinforce the feeling of descending into increasingly unfamiliar and dangerous underground regions. The cat's mech suit should have recognizable mechanical sounds, while alien environments should use distinct ambience.

## **9.2 Music states**

Proposed music states include Title Screen, standard descent, combat-heavy encounters, biome transitions, boss encounter, Game Over and Ending. Music should transition clearly without masking important gameplay sounds.

## **9.3 Dialogue and voice**

Extensive voice acting is not required for the initial scope. The story can be communicated through short text, visual scenes and sound effects. If dialogue is added, subtitles should be available.

# **10\. Single-Player, Multiplayer & Online Features**

## **10.1 Single-player session**

Nine Feet Downward is a single-player offline game. Multiplayer, co-op, leaderboards and online services are out of scope.

# **11\. Technical Constraints & Dependencies**

## **11.1 Performance and platform**

The target is a small-scale PC game. The game should maintain responsive controls and stable performance during projectile-heavy encounters. Exact resolution, frame-rate target, engine and hardware requirements are to be documented after the technology stack is selected.

## **11.2 Dependencies**

The level design depends on tested movement, jump, gravity and braking rules. Enemy design depends on a reliable projectile and damage system. Economy and unlock implementation depend on a finalized distinction between gems, Gem High meter, shop currency and persistent unlock totals.

# **12\. Scope, Production & Milestones**

## **12.1 Feature priorities**

| Priority | Features |
| :---- | :---- |
| **P0 — Core playable** | Player movement, jumping, gravity, vertical camera, downward shooting, basic enemy, health, death, restart. |
| **P1 — Complete campaign** | Gem collection, Gem High meter, run purchases/upgrades, several biomes, multiple enemy types, final boss, ending and persistent unlock tally. |
| **P2 — Optional polish** | Additional unlockable modes, extra enemy variations, achievements, controller remapping, optional challenge content. |

## **12.2 MVP / first playable**

The first playable should contain one grey-box underground section, the cat/mech placeholder, horizontal movement, jumping, gravity, vertical camera follow, one downward weapon, one enemy, one breakable object, gem collection and health. It must demonstrate the failure condition: health depletion.

## **12.3 Vertical slice**

The vertical slice should contain one short, representative biome with final-target art direction, two enemy types (the turtle and the crawler, D-29), the gem and upgrade loop, a shop or upgrade opportunity, environmental hazards, a complete start-to-exit section and a tested game-over/restart flow.

## **12.4 Milestones**

* Concept lock: confirm core pillars, controls, camera and failure rules.  
* Mechanics prototype: validate movement, downward shooting and braking by recoil (scope in 12.6).  
* First playable: complete the MVP feature set.  
* Vertical slice: prove that one biome is fun, readable and visually representative.  
* Content production: build remaining biomes, enemy roster and boss.  
* Alpha: all campaign content is playable from beginning to end.  
* Beta: balance, fix defects, improve onboarding and finalize presentation.  
* Release candidate: verify the complete campaign, save/unlock behavior and final build.

## **12.5 Risks and mitigations**

| Risk | Impact | Mitigation |
| :---- | :---- | :---- |
| **Downward-only shooting feels restrictive** | Combat may become repetitive or frustrating. | Prototype enemy placement and movement early; ensure positioning creates meaningful choices. |
| **Braking by shooting feels weak or too strong** | Falls become trivial or uncontrollable. | Tune recoil and ammo in the prototype; check that players choose between attacking, hovering and landing. |
| **Camera reveals hazards too late** | Players may be unable to react. | Tune the camera offset (D-18) and test reaction time with unfamiliar players. |
| **Gem, Gem High and shop systems overlap confusingly** | Players may not understand what each resource does. | Give each system a clear purpose and distinct UI; finalize the economy before content production. |
| **Campaign scope grows too large** | The team may not finish all biomes and boss content. | Prioritize a short complete campaign and limit optional systems. Scope stays as in v1.0: four biomes, the full enemy roster, a three-phase boss and the escape sequence (D-11). Recommended, not yet established: finish the core enemies and biomes 1–2 first, so a complete build always exists if production runs late. |

## **12.6 Mechanics prototype scope (D-12)**

**Question to answer:** is the loop "fall, shoot downward to defeat enemies and brake, land or stomp to refill" fun? (H-01, H-02)

**In the prototype:**

* Placeholder character: left/right movement, jump, gravity, max fall speed.  
* Downward shooting on one button (Space or Shift, D-14), with recoil cancelling the fall; ammo refills on landing or stomping.  
* Variable jump height; landing is always safe (D-13).  
* Health; the run ends at zero health.  
* Two enemy types: the patrol enemy (patrols back and forth, dies to a shot or a stomp; it became the stomp-only turtle in D-29) and the spiked patrol enemy (dies to a shot only; landing on it costs health and knocks the cat up, D-17).  
* One hand-built grey-box level with short drops, long drops, platforms and enemies.  
* A camera that follows downward with look-ahead (replaced in First Playable by D-18).  
* R restarts from the beginning.

**Not in the prototype:** gems, breakable objects, shops, Frenzy, score, unlocks, multiple weapons, more enemy types, chunk assembly, art, audio, menus.

**Starting values** (exposed with `@export` so they can be tuned in the Inspector):

| Parameter | Starting value |
| :---- | :---- |
| Ammo | 8 shots |
| Recoil per shot | enough to cancel the max fall speed |
| Upward-speed cap from recoil | 35 px/s: holding fire in mid-air sinks slowly, about 3 px per shot |
| Bounce after a stomp | equal to jump strength |
| Temporary resolution | 640×360, 16×16 tiles, 224 px well (D-15) |

**Done when:** 3–5 people who have never played it try it, and observation shows that they:

* understand on their own that they can only shoot downward;  
* understand that landing is safe and refills ammo;  
* shoot to brake on purpose;  
* want to play again.

# **13\. Playtesting, QA & Evaluation**

## **13.1 Design hypotheses**

* H-01: players understand that weapons fire downward and learn to position above enemies.  
* H-02: players discover that shooting slows the fall and use it to hover and choose where to land.  
* H-03: gem collection and the Gem High meter provide understandable feedback and motivation.  
* H-04: temporary upgrade combinations make separate runs feel meaningfully different.  
* H-05: the camera shows enough of the upcoming environment for players to make informed decisions.  
* H-06: the campaign's difficulty increases without relying only on inflated enemy health.

## **13.2 Playtest tasks**

1. Start a new run and complete the movement/jumping introduction.  
2. Defeat an enemy using downward shooting.  
3. Collect gems from an enemy or breakable object.  
4. Observe the Gem High meter and explain what the player believes it does.  
5. Acquire or buy an upgrade.  
6. Fall from different heights, shoot to brake, and describe how it feels.  
7. Play until a run-ending condition occurs and inspect the results screen.

## **13.3 Metrics and observations**

Record tutorial completion, time to first successful shot, missed shots caused by positioning, damage taken, whether players used shooting to brake, gems collected, upgrades selected, and player-reported clarity and enjoyment.

## **13.4 Functional QA cases**

| Test ID | Procedure | Expected result |
| :---- | :---- | :---- |
| **QA-MOVE-01** | Move left/right and jump on flat ground and platforms. | Movement responds consistently; collisions prevent passing through solid terrain. |
| **QA-CMB-01** | Fire at an enemy below the player. | Downward projectile can hit and damage the enemy. |
| **QA-CMB-02** | Attempt to fire toward an enemy above the player. | The weapon does not fire upward; the design limitation is consistent. |
| **QA-GEM-01** | Collect a gem. | Gem counter and Gem High meter update correctly. |
| **QA-LAND-01** | Land at max fall speed. | No damage; ammo refills. |
| **QA-DEATH-01** | Reduce health to zero. | Run ends and the player enters the game-over flow. |
| **QA-RESET-01** | Die after collecting gems and upgrades. | Run upgrades are cleared; gems are tallied toward persistent unlock progress. |
| **QA-CAM-01** | Descend through a test section. | Camera follows downward and keeps upcoming gameplay sufficiently visible. |
|  |  |  |

## **13.5 Release criteria**

* No known blocker defects in movement, shooting, landing, death, restart or gem tally.  
* The failure condition works consistently and communicates its cause.  
* The campaign can be completed from beginning to end.  
* The final boss, rescue and escape sequence function correctly.  
* Persistent unlock progress is not accidentally erased when a run ends.  
* Essential gameplay information is readable at the target resolution.

# **14\. Release & Postmortem**

## **14.1 Release readiness**

The release build contains the complete campaign, final boss, rescue ending, menus, settings, game-over flow and persistent unlock tracking. The target platform and distribution method are to be confirmed before release.

## **14.2 Postmortem**

After completion, compare the planned scope with the delivered game. Review which mechanics required the most iteration, whether braking by recoil was understandable, whether the downward-only combat remained engaging, and whether the campaign length was appropriate. Record evidence from playtests separately from personal impressions.

# **15\. Appendices & Open Design Questions**

## **15.1 Current open questions**

Answered in v1.1: the player can brake by shooting (D-03), gems are the shop currency (D-08), and a full Gem High meter triggers Frenzy mode (D-09).

Answered in v1.2: Q-01 (D-13), Q-05 (D-14), Q-08 (D-06), Q-04 (D-15).

Answered in v1.5 (FP-07c): the upgrade list (D-22).

Answered in v1.4 (FP-07): Q-02 and Q-07 (D-09), Q-03 (D-21), and what shops sell, their prices and how often they appear (D-20). Still to be determined: how many gems one price unit is, and the unlock milestone values (3.8).

| # | Question | Notes |
| :---- | :---- | :---- |
| **Q-06** | Ammo count, recoil strength and the upward-speed cap | Tuned in the prototype |

Other open questions:

* What are the exact starting/max health values?  
* How many biomes and enemy types can be completed within the production schedule?  
* How does the escape section play in detail (jetpack controls, firing direction, hazards, length)? Why is the jetpack unavailable during the descent?

## **15.2 Design references**

Downwell is the primary reference for vertical descent, downward-oriented combat and compact run-based action. Spelunky can inform readable hazards and risk/reward routes. Enter the Gungeon can inform weapon variety and enemy attack readability. These are design references only; Nine Feet Downward should use its own characters, art, level layouts, enemy designs and content.

Shooting downward to brake, the one-button jump and fire, and refilling ammo by landing or stomping come from Downwell. Nine Feet Downward's own identity is the cat-in-a-mech rescue story and a fixed campaign of biomes that ends in a boss fight and a playable jetpack escape, plus Frenzy mode.

## **15.3 Change history**

| Version | Date | Changes |
| :---- | :---- | :---- |
| **v0.1** | 1 November 2026 | Initial project document and early game-design draft. |
| **v1.0** | 14 November 2026 | Completed Section 4 (biomes, boss, escape sequence); aligned biome names across sections; removed duplicated and low-value content. |
| **v1.1** | 25 November 2026 | Merged decisions D-01 to D-12 (see 15.4): max fall speed, landing switch, recoil braking, ammo, fire key J, stomp rules, gems as pickups and currency, Frenzy mode, chunk-based levels, scope, mechanics prototype scope (12.6). Open questions renumbered Q-01 to Q-08 (15.1). |
| **v1.2** | 25–26 November 2026 | Mechanics prototype decisions D-13 to D-17: no landing penalty, one-button jump/fire, narrow centred well, dry brake, spiked enemy; D-02 and D-05 superseded; Q-01, Q-04, Q-05, Q-08 closed. |
| **v1.3** | 9 December 2026 | D-18: the camera follows the cat up and down with a fixed offset, no look-ahead by fall speed (Core decisions, 5.3, 12.5). Recoil cap 35 px/s in 3.3. |
| **v1.4** | 9 December 2026 | Economy (FP-07): no score, Frenzy triggered by a gem streak and boosting weapon damage (D-09); damage scale 10/15 with 15-health enemies (D-19, D-17 updated); shops sell consumables, power-up rooms give upgrades (D-20); cosmetic unlocks and hard mode (D-21). Q-02, Q-03, Q-07 closed. |
| **v1.5** | 10 December 2026 | Upgrade list (FP-07c, D-22): 13 upgrades in five categories, adding utility; 9 marked for the vertical slice (3.9). |
| **v1.6** | 10 December 2026 | Vertical slice plan: spike hazard in The Upper Caverns (D-23), reaching the bottom of the biome wins the vertical slice run (D-24), English in-game text (D-25). |
| **v1.7** | 13 December 2026 | Choice panel for shops and power-up rooms (D-26), spent gems still count toward unlocks (D-27), huge gem vein values (D-28), working price unit of 60 gems (3.8). Terrain spikes hurt from any side and ignore shots (D-23). The results screen says "Game over" without a cause of death (8.2). |
| **v1.8** | 14 December 2026 | The whole game pauses while the choice panel is open (D-26). |
| **v1.9** | 15 December 2026 | Enemy roster (D-29): the turtle can only be stomped and bullets break on its shell; the spiked enemy (D-17) is the crawler; the vertical slice has these two enemies only; the tutorial teaches stomping on the turtle (3.4, 4.2, 6.3, 12.3). |
| **v1.10** | 17 December 2026 | Frenzy look (D-30): bullets stay white and the same size, the muzzle flash turns orange-red, Frenzy bullets fly faster (multiplier open) (3.8). |
| **v1.11** | 19 December 2026 | Title screen, pause menu and settings (D-31): the mouth of the well is the title screen, no separate main menu (2.5, 8.2). |
| **v1.12** | 19 December 2026 | HUD look (D-32): the streak meter sits at the top of the well, choices are one row of icons, the results show step by step (8.1, 8.2, D-15). |
| **v1.13** | 23 December 2026 | Hit reaction (D-33): flash, shards, a tumble and a knockback away from an enemy's body; a stomp also tumbles the cat (2.7). |
| **v1.14** | 24 December 2026 | Death effects (D-34): a flash and smoke where an enemy dies or a block breaks, rubble from blocks, a flash where a gem is picked up, a dead turtle leaves a shell that fades out; the gems still drop at once (2.7). |
| **v1.15** | 25 December 2026 | Frenzy rework (D-35): 50 gems, 4 s timer, bullets 1.5 times as big with a hitbox to match, the timer waits between zones (3.8). |

## **15.4 Decision log (v1.11)**

Code and other documents refer to these IDs.

| # | Topic | Decision | Status | Sections |
| :---- | :---- | :---- | :---- | :---- |
| **D-01** | Falling speed | Falling speed is capped. | Established | 3.7 |
| **D-02** | Too-fast landing | A switch in code tests both "costs health" and "fatal". | Superseded by D-13 | Core decisions, 2.1, 3.7 |
| **D-03** | Braking | Shooting downward pushes the cat up (recoil) and can lift it slightly. Recoil differs per weapon. | Established | 3.3, 3.7, 3.9 |
| **D-04** | Ammo | Weapons use ammo, refilled completely on landing or stomping. | Established | 3.3, 8.1 |
| **D-05** | Fire key | **J** | Superseded by D-14 | 3.3, 8.3 |
| **D-06** | Stomp | A stomp defeats the enemy at any speed, costs no health, refills ammo and bounces the cat as high as a jump; holding the button keeps the full bounce, letting go cuts it. | Established | 3.4 |
| **D-07** | Gem sources | Gems drop from both enemies and breakable objects as pickups the player collects. | Established | 3.5, 3.8 |
| **D-08** | Shop currency | Gems are the currency for in-run shop purchases. | Established | 3.1, 3.8 |
| **D-09** | Gem High | No score system. A gem streak (each gem restarts a short timer) that reaches the threshold starts Frenzy automatically; Frenzy ends when the timer runs out, not when hit or landing. In Frenzy the weapon deals more damage (basic: 10 → 15) with unchanged fire rate and recoil; the look of Frenzy bullets is set by D-30. Replaces "faster horizontal movement and more points per kill" (Lead, 9 December 2026, FP-07). | Established | 3.1, 3.8 |
| **D-10** | Level construction | Hand-made chunks assembled at random each run. | Established | 3.10, 4.7 |
| **D-11** | Scope | Unchanged from v1.0. | Established | 12.5 |
| **D-12** | Prototype scope | The mechanics prototype is defined in 12.6. | Established | 12.4, 12.6 |
| **D-13** | Landing | No landing penalty at any speed. | Established | 2.1, 3.7 |
| **D-14** | Controls | One button: jump on the ground, fire in the air (Space or Shift). | Established | 3.3, 8.3 |
| **D-15** | Playfield | 224 px well centred in 640×360, HUD in the side strips, except the gem streak meter at the top of the well (D-32). | Established | 3.2, 8.1 |
| **D-16** | Dry brake | With no ammo, an in-air press (held: repeated, at most every 0.35 s) brakes slightly instead of firing. | Established | 3.3 |
| **D-17** | Spiked enemy | A patrol enemy with a spiked top: dies to two shots (one in Frenzy, D-19); landing on it costs 1 health and knocks the cat up (165 px/s) without a refill. Gives players a reason to brake and choose where to land (H-02). It is the crawler of 6.3 (D-29). | Established | 3.4, 12.6 |
| **D-18** | Camera | The camera follows the cat up and down with a fixed offset below it and no look-ahead by fall speed, like Downwell, so a braking shot never jerks the view (Lead, 8 December 2026, FP-05). | Established | Core decisions, 5.3 |
| **D-19** | Damage scale | Basic weapon 10 damage (15 in Frenzy), common enemy 15 health, breakable block 10 health. New enemies use multiples of 15. Non-lethal hits show feedback. Stomps still kill at once. Player health keeps its own scale (Lead, 9 December 2026, FP-07). | Established | 3.4, 3.8 |
| **D-20** | Shops and power-up rooms | Shops sell consumables only (3 random items, priced in units of about a quarter of a biome's gems); upgrades come only from power-up rooms (pick 1 of 3, free, once per run each). Each biome: 1 shop in its second half, 1–2 power-up rooms, 0–3 huge gem veins (Lead, 9 December 2026, FP-07). | Established | 3.8, 3.9, 3.10 |
| **D-21** | Unlocks | Gems count toward a lifetime total even after death; 4–5 milestones unlock cosmetic palettes; finishing the campaign unlocks hard mode; no permanent stats, no play styles (Lead, 9 December 2026, FP-07). | Established | Core decisions, 3.8, 3.11 |
| **D-22** | Upgrade list | 13 run upgrades in five categories (offensive, projectile, defensive, mobility, utility), most adapted from Downwell; 9 built for the vertical slice; the two corpse upgrades wait for a corpse mechanic; no plain damage, max ammo or max health upgrades (Lead, 10 December 2026, FP-07c). | Established | 3.9 |
| **D-23** | Biome 1 hazard | Fixed spikes on the terrain: touching them from any side (landing, walking or jumping in) costs 1 health and knocks the cat up without a refill, with the same damage and force as the spiked enemy's top (D-17). Shots pass through and never break them (Lead, 10 December 2026; any side and shots added 13 December 2026, VS-03). | Established | 4.3 |
| **D-24** | End of the vertical slice | Reaching the bottom of the biome ends the run as a win: the results screen shows it and the run's gems are banked. In content production this becomes the transition to the next biome (Lead, 10 December 2026). | Established | 2.1 |
| **D-25** | Language | All in-game text is in English; team documents stay in Vietnamese (Lead, 10 December 2026). | Established | 8.7 |
| **D-26** | Choice panel | At a shop or power-up room, standing still on the ground turns the one button into "open the panel"; left/right select, the button confirms. The shop has an exit slot, the power-up room does not. The whole game pauses while the panel is open, including the gem streak timer (Lead, 13 and 14 December 2026). | Established | 3.8 |
| **D-27** | Spent gems and unlocks | The run keeps two counts: gems held (spent in shops) and gems collected. Only gems collected are added to the lifetime total, so buying never slows unlocks (Lead, 13 December 2026). | Established | 3.8 |
| **D-28** | Huge gem vein | 30 health (three basic shots), drops 30 gems (the Frenzy threshold until D-35). Starting values, tuned in playtests (Lead, 13 December 2026). | Established | 3.8 |
| **D-29** | Enemy roster | The turtle (the patrol enemy) can only be stomped: a bullet breaks on its shell with a spark and a clang and deals no damage, so Frenzy does not help against it. The spiked enemy (D-17) is the crawler of 6.3; in the vertical slice it stays on its platform, wall crawling comes later. The vertical slice has these two enemies only; the bat, the alien jelly and the giant spiked snail come in content production. The tutorial teaches stomping on the turtle and shooting on the crawler (Lead, 15 December 2026). | Established | 3.4, 4.2, 6.3, 12.3 |
| **D-30** | Frenzy look | (Bullet size replaced by D-35.) Frenzy bullets keep the weapon's normal bullet art and size, so the picture never suggests a wider hitbox; this replaces "bullets look bigger" in D-09. Frenzy shows on the muzzle flash, which turns from yellow to orange-red, and every weapon gets this for free. Frenzy bullets also fly faster, each weapon declaring its own speed; the multiplier is open until a fast bullet is sure to hit the thinnest enemy (Lead, 17 December 2026, VS-31a). | Established | 3.8 |
| **D-31** | Title screen and pause | The mouth of the well is the title screen: the cat can be controlled at once and falling in starts the run, so there is no separate main menu and no "return to menu". Esc opens the pause menu. Restart and Quit during a run ask first, with the cursor on Yes, and the gems of that run are lost; only death or a win banks gems. Settings: screen shake, sound volume, full screen, all saved (Lead, 19 December 2026, VS-04). | Established | 2.5, 8.2, 8.6 |
| **D-32** | HUD look | Health bar in the left strip; gem counter and an ammo column in the right strip, next to the well. The gem streak meter is the one HUD part inside the well, at its top centre, above the cat, so it hides no danger below: it grows towards the threshold, turns into "GEM FRENZY", shrinks with the time left and blinks when the streak is about to end. Choices show as one row of icons where only the selected one has a name, price and description (Lead, 19 December 2026, VS-32). | Established | 3.8, 8.1, 8.2 |
| **D-33** | Hit reaction | A hit that does not kill shows a one-frame white flash and a burst of white and red shards where the cat was hit, drawn under the cat and the enemies. The cat tumbles once in the air (about 0.43 s, rolling the way it is knocked) and blinks 20 times a second while invulnerable. Touching an enemy's body pushes the cat away from it (120 px/s) and knocks it up (200 px/s), so the tumble plays in the air; spikes keep their own bounce (D-17, D-23). A stomp also tumbles the cat, rolling the way it moves, without the flash. Landing or firing ends the tumble at once, so it never takes away control (Lead, 23 December 2026, VS-35). | Established | 2.7, 3.6 |
| **D-34** | Death effects | Where an enemy dies or a block breaks, a short flash and a puff of smoke show it; a block also throws a few pieces of rubble, and a bullet that breaks on the terrain leaves a small impact, and a gem leaves a short flash where it is picked up. A dead turtle leaves its shell in its place: only a picture, drawn under the cat, that stays for a moment and fades out. The shell gives nothing and hurts no one: the turtle's gems drop the moment it is stomped, as before. This replaces the idea of a shell that held the gems until touched or shot (Lead, 24 December 2026, VS-35). | Established | 2.7 |
| **D-35** | Frenzy rework | Frenzy is harder to reach and stronger. The streak needs 50 gems (was 30) and each gem keeps it for 4 s (was 5 s). Frenzy bullets are 1.5 times as big, picture and hitbox together (4×8 → 6×12 px), so they hit enemies a normal bullet misses; this replaces "normal art and size" in D-30, whose reason (the picture must not lie about the hitbox) still holds. A Frenzy bullet stays narrower than the cat. The streak timer stands still during the fall between two zones. A huge gem vein still drops 30 gems (D-28), so it no longer starts Frenzy alone (Lead, 25 December 2026). | Established | 3.8 |
