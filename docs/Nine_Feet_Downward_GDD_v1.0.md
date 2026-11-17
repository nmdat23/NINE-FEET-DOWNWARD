# **NINE FEET DOWNWARD**

**GAME DESIGN DOCUMENT**

Prepared by: Wawa Cat  
Document version: v1.0 — Final  
Last updated: 14-11-2026  
Status: Final design.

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
| **Camera** | Vertical scrolling; camera follows the cat downward (upward during the final escape). |
| **Shooting** | Downward-only shooting. |
| **Upgrade progression** | Gameplay upgrades are run-based and disappear on death. |
| **Death** | Restart from the beginning; no checkpoint respawns. |
| **Run currency / meta rewards** | Collected gems contribute to unlocks, even after a failed run. |
| **Campaign scope** | A short, complete campaign with several biomes and a final boss. |
| **Failure** | Health reaches zero, or the player lands at critical falling speed. |

# **1\. Game Overview & High Concept**

## **1.1 High concept**

Nine Feet Downward is a 2D vertical action-platformer with bullet-hell and roguelike influences. The player controls a cat in a mechanical combat suit, descending through alien-infested underground biomes, shooting downward, collecting gems and buying temporary upgrades to rescue its kidnapped owner.

## **1.2 Design vision and player fantasy**

The player fantasy is a small but determined cat piloting an improvised combat machine in a world far larger than itself. Each run produces a slightly different build, while the fixed campaign provides a clear destination and ending.

## **1.3 Design pillars**

* Descent is the main verb: the player is always navigating downward, and the camera reinforces the sense of depth.  
* Movement is combat: positioning above enemies is essential because weapons fire downward only.  
* Risk and reward: gems, shops and upgrades encourage players to take optional risks, while health and dangerous landings make careless play costly.  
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

The hook is downward-only shooting combined with a dangerous vertical descent: the player must track both where enemies are and how fast the cat is falling, because a landing can be as lethal as an enemy.

# **2\. Player Experience, Goals & Game Flow**

## **2.1 Player objective and victory/failure states**

**Primary objective**  
Control the cat in its mechanical combat suit and descend through the underground biomes to reach the alien stronghold, defeat the final boss and rescue the kidnapped owner.

**Victory conditions**  
Descend through the four underground biomes.

Defeat the final boss in The Nest.

Rescue the owner and escape to the surface.

**Failure conditions**  
Health Depletion: health reaches zero from enemy attacks, hazards or other damage.

Critical Landing: the cat lands at or above the critical falling speed, which is fatal.

Either condition ends the run. Run upgrades are lost, collected gems are added to unlock progress, and the player restarts from the beginning with no checkpoints.

## **2.2 Core gameplay loop**

Descend through the environment → position above threats → shoot downward and defeat enemies → collect gems → build the Gem High meter and/or gather currency → buy items and temporary upgrades → continue descending.

**2.3 Secondary and long-term loops**  
Gem collection: gems from breakable objects and defeated enemies fill the Gem High meter and count toward unlocks after a run.

Weapon and upgrade experimentation: try different weapons and temporary upgrade combinations during each attempt.

Unlock pursuit: accumulated gem totals unlock additional modes or non-essential content (list and costs to be determined).

**2.4 Minute-to-minute play flow**  
The cat descends a vertically scrolling section, moving and jumping between platforms while gravity pulls it down.

Enemies and hazards appear above, beside and below. The player positions above enemies so downward shots connect, and defeated enemies and breakable objects release gems.

Along the way the player may find a shop, a huge gem vein or a weapon module, and chooses between a safer route and a riskier optional route with greater rewards.

**2.5 Game-state and screen flow**  
Main Menu → Start Run → Gameplay → Pause/Settings → Gameplay. If health reaches zero or a critical landing occurs: Gameplay → Game Over/Run Results → gem tally and unlock progress update → Start New Run or return to Main Menu. Defeating the final boss leads to the rescue sequence, ending and credits.

**2.6 Difficulty curve and onboarding**  
The opening area teaches movement, jumping, downward shooting, gems and landing danger. Later biomes add new enemy types, denser encounters and trickier terrain; difficulty rises through new combinations and patterns, not just larger enemy health.

**2.7 Feedback and reward cadence**

| Action | Player feedback |
| :---- | :---- |
| Fire weapon | Clear projectile animation and firing sound. |
| Hit enemy | Visible hit reaction and impact sound. |
| Defeat enemy | Defeat animation and reward drop, where applicable. |
| Collect gem | Collection effect, sound and gem counter update. |
| Gem High meter increases | Meter visibly fills and communicates progress. |
| Buy/acquire upgrade | Purchase confirmation and clear indication of the upgrade effect. |
| Take damage | Health display changes with a readable damage reaction. |
| Land at high speed | Impact effect and damage feedback; fatal impact triggers the game-over sequence. |
| Enter new biome | Distinct environmental palette, enemy presentation and music/ambience change. |
| Defeat final boss | Boss defeat feedback followed by the rescue sequence. |

**3\. Gameplay Mechanics & Game Rules**

**3.1 Rule taxonomy and glossary**

| Term | Definition |
| :---- | :---- |
| Run | One attempt to complete the campaign from its beginning. |
| Descent | The player's downward progression through the underground. |
| Gem | A collectible resource obtained from eligible enemies and breakable objects. |
| Gem High meter | A meter filled by collecting gems. Its exact gameplay effect and activation rules are to be finalized. |
| Run currency | A resource used to buy items or upgrades during the current run; exact relationship to gems must be confirmed. |
| Run-based upgrade | A temporary improvement that is lost when the run ends. |
| Biome | A distinct underground region with its own environment, hazards and enemy set. |
| Critical landing | A landing made at or above the fatal falling-speed threshold. |
| Stomp | Landing on top of a stompable enemy from above to damage or defeat it. |

**3.2 Movement and traversal (MEC-01)**  
The player moves left and right, jumps, and is pulled down by gravity whenever airborne. Horizontal air control is subject to tuning. Movement must support navigating platforms, avoiding hazards and positioning above enemies. Input bindings are listed in section 8.3; speed, acceleration, jump strength and gravity are to be determined through prototyping.

**3.3 Downward shooting and weapons (MEC-02)**  
The mech suit's weapons fire downward only. The player does not freely aim in four directions. The player must use horizontal movement, jumping and falling position to align shots with enemies below.

* Projectiles travel downward from the player or the suit's weapon mount.  
* Weapons may differ in damage, fire rate, projectile count, spread, speed and special behavior.  
* The baseline weapon and the method of firing (hold or press) are to be confirmed in the prototype.

**3.4 Combat and enemies (MEC-03)**  
Combat is based on positioning and projectile timing. The player attempts to remain above enemies so downward shots can hit them, while avoiding enemy contact and attacks.

Enemy roster is listed in section 6.3. Enemies are defeated by shooting, stomping or both: landing on a stompable enemy from above damages or defeats it. Some enemies can only be stomped, others can only be shot, and spiked enemies and hazards cannot be stomped. How stomping affects falling speed, bounce and critical landings is to be determined. Enemy health, damage, speed, attack patterns and gem-drop rates are to be balanced in playtesting.

**3.5 Breakable objects and collectibles (MEC-04)**  
Some environmental objects can be destroyed by the player's attacks and may release gems or other rewards. They must look clearly breakable and give clear feedback when destroyed.

**3.6 Health, damage and death (MEC-05)**  
The player has a limited health pool. Enemy attacks, contact with dangerous enemies and environmental hazards may reduce health. The maximum and starting health values are to be determined.

* When health reaches zero, the run ends immediately.  
* All run-based upgrades and unbanked run resources are cleared, except that collected gems are counted toward the specified unlock progression.

**3.7 Falling speed and landing damage (MEC-06)**  
The player's falling speed determines the danger of landing. Gravity increases downward velocity while the player is airborne, subject to any eventual maximum-speed rule. On contact with a valid landing surface, the game evaluates the player's impact speed.

| Landing condition | Result |
| :---- | :---- |
| Safe falling speed | The player lands without impact damage. |
| High falling speed | The player receives impact damage; exact threshold and damage are to be tuned. |
| Critical falling speed | The landing is fatal and ends the run. |

The game must communicate dangerous speed clearly enough for players to understand why a landing caused damage. Exact thresholds, damage scaling and any ability to reduce falling speed are not yet established.

**3.8 Economy, gems and purchases (MEC-07)**  
Gems come from eligible breakable objects and defeated enemies. Each gem fills the Gem High meter and counts toward persistent unlock progress, even if the run ends. This unlock tally is separate from temporary gameplay upgrades.

Shops may appear as random special encounters offering items, supplies or temporary upgrades; a huge gem vein is a separate reward that yields a large number of gems when broken. Inventory, purchase currency, prices and shop frequency are to be decided. Until confirmed, the gem/unlock tally and in-run purchases are treated as separate systems (see section 15.1).

**3.9 Player abilities and upgrades (MEC-08)**  
Upgrades improve the cat's mech suit for the current run only. Proposed categories are offensive (damage, fire rate), projectile (extra projectiles, spread), defensive (health, damage reduction) and mobility (jump, air control). Weapon modules are special pickups that grant a new weapon or modify the current one; whether they replace, add to or modify it is to be determined.

* Upgrade combinations should create different viable playstyles.  
* No permanent statistical upgrades are planned for the initial design. Unlockables may provide additional modes or content, but should not undermine the run-based upgrade model.

**3.10 Randomness and determinism**  
Randomized elements may include some upgrade offerings, collectible placement, encounter variations and special encounters (shops, huge gem veins, weapon modules); spawn rates are to be determined. The biome order, objective, critical path and final boss stay fixed. Randomness must never create unavoidable damage, impossible landings or unwinnable encounters.

**3.11 Saving, loading and replay**  
Gem tallies, unlocked modes/content and settings persist between sessions; run upgrades and temporary run state do not. The save system must keep persistent unlock data separate from run data.

**4\. Missions, Levels & Progression**

**4.1 Campaign structure**  
The campaign is a sequential downward journey through several underground biomes. The working structure contains four areas; names and exact count are provisional.

| Order | Biome | Purpose |
| :---- | :---- | :---- |
| 1 | The Upper Caverns | Teach movement, jumping, downward shooting, gems and basic landing risk. |
| 2 | The Occupied Depth | Introduce more complex terrain, new enemy variations and traps. |
| 3 | The CORE | Increase enemy density and introduce advanced alien attack patterns. |
| 4 | The Nest | Final biome; ends with the boss fight, then a playable jetpack ascent to the surface. |

**4.2 Tutorial / first playable**  
The first playable begins in a relatively safe part of The Upper Caverns. It introduces movement and jumping first, then downward shooting against a simple enemy, then gems and a breakable object, then an upgrade or purchase opportunity. A controlled landing sequence at the end teaches that excessive falling speed is fatal. It succeeds if a new player can do all of this without external explanation.

**4.3 Biome synopsis and objectives**

**LVL-01 — The Upper Caverns**  
The entrance to the underground world. The environment is open and readable, with simple platforms, basic creatures and the first breakable objects. The goal is to teach the core controls and establish the descent.

Introduces: movement, jumping, downward shooting, stomping, gems, breakable objects, the first shop or upgrade, and landing-speed danger. Enemies: bats, alien jellies, turtles, crawlers and giant spiked snails (see 6.3), which teach when to shoot and when to stomp.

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
The campaign ends when the final boss is defeated, the owner is rescued and the cat escapes to the surface. Replayability comes from run-based upgrade combinations, varied encounters and rewards, optional gem collection, unlockable modes and growing mastery. The initial release prioritizes a complete, balanced campaign over extensive procedural generation.

# **5\. Game World, Geography & Environment**

## **5.1 World premise and spatial organization**

The game takes place in a large underground environment occupied by aliens. The world is organized vertically: each biome sits deeper than the last and signals growing proximity to the alien stronghold where the owner is held.

## **5.2 Areas and locations**

The four biomes are described in section 4.3: The Upper Caverns (tutorial entrance), The Occupied Depth (spreading alien growth), The CORE (alien headquarters) and The Nest (final area and boss arena). Each biome needs a distinct silhouette, palette, platform language and enemy identity.

## **5.3 World scale, travel and navigation**

The vertically scrolling camera follows the cat downward and keeps enough of the area below visible for the player to anticipate platforms, enemies and hazards. Follow offset, look-ahead distance and scroll speed are to be tuned in a playable prototype; movement should be smooth and avoid abrupt jumps. Camera shake, if used, is brief and adjustable. During the escape sequence the camera scrolls upward. Navigation relies on readable terrain and visual landmarks rather than a world map.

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
| **Turtle (Upper Caverns)** | Moves horizontally along a platform. Can only be stomped. |
| **Crawler (Upper Caverns)** | Moves horizontally and vertically along platforms and walls, faster than the turtle. Can only be shot. |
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
* Critical landing impact.  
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

The gameplay HUD should prioritize the player's health, current gem count, Gem High meter and any active run currency or upgrade information. A falling-speed or landing-risk indicator is recommended because critical landing is a unique failure condition. The HUD should remain compact so it does not hide upcoming platforms or enemies.

## **8.2 Menu hierarchy**

* Main Menu: Start Run, Settings, Credits and Quit.  
* Pause Menu: Resume, Settings and Return to Main Menu.  
* Game Over / Run Results: show cause of death, gems collected, unlock progress and options to retry or return to the menu.  
* Ending: rescue, escape sequence and credits.

## **8.3 Input mapping**

| Action | Proposed default input |
| :---- | :---- |
| **Move left** | A / Left Arrow |
| **Move right** | D / Right Arrow |
| **Jump** | Space |
| **Fire weapon** | Left mouse button or designated keyboard key — to be confirmed |
| **Pause** | Esc |

The final firing input and any controller mapping must be confirmed during the prototype. Remappable controls are desirable if scope permits.

## **8.4 Tutorials and prompts**

Brief contextual prompts teach movement, jumping, downward shooting, gems, purchases and critical landing risk, and do not repeat once a mechanic is learned. A controls/help screen is available from the pause menu.

## **8.5 Feedback and error states**

The UI clearly communicates insufficient currency, successful purchases, damage, critical falling speed and run failure, using a short message or visual cue when an action cannot be performed.

## **8.6 Accessibility**

* Allow adjustment of music and sound-effect volume.  
* Provide readable UI text and clear contrast.  
* Avoid relying on audio alone for critical warnings.  
* Provide an option to reduce camera shake and intense screen effects.  
* Use distinct visual cues for hazards, pickups and critical landing warnings.

## **8.7 Localization**

Launch language is to be confirmed. Text is kept separate from art so more languages can be added later.

# **9\. Audio, Music & Dialogue**

## **9.1 Audio identity**

Audio should reinforce the feeling of descending into increasingly unfamiliar and dangerous underground regions. The cat's mech suit should have recognizable mechanical sounds, while alien environments should use distinct ambience.

## **9.2 Music states**

Proposed music states include Main Menu, standard descent, combat-heavy encounters, biome transitions, boss encounter, Game Over and Ending. Music should transition clearly without masking important gameplay sounds.

## **9.3 Dialogue and voice**

Extensive voice acting is not required for the initial scope. The story can be communicated through short text, visual scenes and sound effects. If dialogue is added, subtitles should be available.

# **10\. Single-Player, Multiplayer & Online Features**

## **10.1 Single-player session**

Nine Feet Downward is a single-player offline game. Multiplayer, co-op, leaderboards and online services are out of scope.

# **11\. Technical Constraints & Dependencies**

## **11.1 Performance and platform**

The target is a small-scale PC game. The game should maintain responsive controls and stable performance during projectile-heavy encounters. Exact resolution, frame-rate target, engine and hardware requirements are to be documented after the technology stack is selected.

## **11.2 Dependencies**

The level design depends on tested movement, jump, gravity and landing rules. Enemy design depends on a reliable projectile and damage system. Economy and unlock implementation depend on a finalized distinction between gems, Gem High meter, shop currency and persistent unlock totals.

# **12\. Scope, Production & Milestones**

## **12.1 Feature priorities**

| Priority | Features |
| :---- | :---- |
| **P0 — Core playable** | Player movement, jumping, gravity, vertical camera, downward shooting, basic enemy, health, landing damage/death, restart. |
| **P1 — Complete campaign** | Gem collection, Gem High meter, run purchases/upgrades, several biomes, multiple enemy types, final boss, ending and persistent unlock tally. |
| **P2 — Optional polish** | Additional unlockable modes, extra enemy variations, achievements, controller remapping, optional challenge content. |

## **12.2 MVP / first playable**

The first playable should contain one grey-box underground section, the cat/mech placeholder, horizontal movement, jumping, gravity, vertical camera follow, one downward weapon, one enemy, one breakable object, gem collection, health and landing-speed evaluation. It must demonstrate both failure conditions: health depletion and critical landing.

## **12.3 Vertical slice**

The vertical slice should contain one short, representative biome with final-target art direction, one or two enemy types, the gem and upgrade loop, a shop or upgrade opportunity, environmental hazards, a complete start-to-exit section and a tested game-over/restart flow.

## **12.4 Milestones**

* Concept lock: confirm core pillars, controls, camera and failure rules.  
* Mechanics prototype: validate movement, downward shooting, falling speed and landing damage.  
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
| **Critical landing feels unfair** | Players may die without understanding why. | Show falling-speed feedback and provide enough visibility and control before landing. |
| **Camera reveals hazards too late** | Players may be unable to react. | Tune camera look-ahead and test reaction time with unfamiliar players. |
| **Gem, Gem High and shop systems overlap confusingly** | Players may not understand what each resource does. | Give each system a clear purpose and distinct UI; finalize the economy before content production. |
| **Campaign scope grows too large** | The team may not finish all biomes and boss content. | Prioritize a short complete campaign and limit optional systems. |

# **13\. Playtesting, QA & Evaluation**

## **13.1 Design hypotheses**

* H-01: players understand that weapons fire downward and learn to position above enemies.  
* H-02: players can recognize and respond to dangerous falling speed before landing.  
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
6. Attempt a landing at different falling speeds and describe the feedback.  
7. Play until a run-ending condition occurs and inspect the results screen.

## **13.3 Metrics and observations**

Record tutorial completion, time to first successful shot, missed shots caused by positioning, damage taken, critical-landing deaths and whether players understood them, gems collected, upgrades selected, and player-reported clarity and enjoyment.

## **13.4 Functional QA cases**

| Test ID | Procedure | Expected result |
| :---- | :---- | :---- |
| **QA-MOVE-01** | Move left/right and jump on flat ground and platforms. | Movement responds consistently; collisions prevent passing through solid terrain. |
| **QA-CMB-01** | Fire at an enemy below the player. | Downward projectile can hit and damage the enemy. |
| **QA-CMB-02** | Attempt to fire toward an enemy above the player. | The weapon does not fire upward; the design limitation is consistent. |
| **QA-GEM-01** | Collect a gem. | Gem counter and Gem High meter update correctly. |
| **QA-LAND-01** | Land below the safe-speed threshold. | Player lands without impact damage. |
| **QA-LAND-02** | Land at or above critical speed. | Run ends due to critical landing. |
| **QA-DEATH-01** | Reduce health to zero. | Run ends and the player enters the game-over flow. |
| **QA-RESET-01** | Die after collecting gems and upgrades. | Run upgrades are cleared; gems are tallied toward persistent unlock progress. |
| **QA-CAM-01** | Descend through a test section. | Camera follows downward and keeps upcoming gameplay sufficiently visible. |
|  |  |  |

## **13.5 Release criteria**

* No known blocker defects in movement, shooting, landing, death, restart or gem tally.  
* Both failure conditions work consistently and communicate their cause.  
* The campaign can be completed from beginning to end.  
* The final boss, rescue and escape sequence function correctly.  
* Persistent unlock progress is not accidentally erased when a run ends.  
* Essential gameplay information is readable at the target resolution.

# **14\. Release & Postmortem**

## **14.1 Release readiness**

The release build contains the complete campaign, final boss, rescue ending, menus, settings, game-over flow and persistent unlock tracking. The target platform and distribution method are to be confirmed before release.

## **14.2 Postmortem**

After completion, compare the planned scope with the delivered game. Review which mechanics required the most iteration, whether critical landing was fair and understandable, whether the downward-only combat remained engaging, and whether the campaign length was appropriate. Record evidence from playtests separately from personal impressions.

# **15\. Appendices & Open Design Questions**

## **15.1 Current open questions**

* What exactly does the Gem High meter do when filled? Does it trigger automatically, activate by player input, or affect another system?  
* Are gems also the currency used to buy items, or are gems only used for the Gem High meter and persistent unlock tally?  
* What items can be bought during a run, and where are purchases made?  
* What are the exact starting/max health values and landing-speed thresholds?  
* Can the player actively brake or otherwise influence falling speed, or is speed managed through gravity and level geometry alone?  
* What is the final firing input and does the weapon fire continuously while held?  
* How many biomes and enemy types can be completed within the production schedule?  
* What modes and unlockables are intended to be unlocked with persistent gems?

* How does the escape section play in detail (jetpack controls, firing direction, hazards, length)? Why is the jetpack unavailable during the descent?

## **15.2 Design references**

Downwell is the primary reference for vertical descent, downward-oriented combat and compact run-based action. Spelunky can inform readable hazards and risk/reward routes. Enter the Gungeon can inform weapon variety and enemy attack readability. These are design references only; Nine Feet Downward should use its own characters, art, level layouts, enemy designs and content.

## **15.3 Change history**

| Version | Date | Changes |
| :---- | :---- | :---- |
| **v0.1** | 1 November 2026 | Initial project document and early game-design draft. |
| **v1.0** | 14 November 2026 | Completed Section 4 (biomes, boss, escape sequence); aligned biome names across sections; removed duplicated and low-value content. |

