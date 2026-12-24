feat(rooms): add the choice panel and the power-up station (VS-12)

ChoicePanel (group choice_panel, one in game.tscn) pauses the game, lets the
player pick with move_left/move_right and take with jump, and is reusable for
the shop. PowerUpStation turns the jump button into an open button when the
cat stands still next to it and offers 3 free upgrades from an UpgradePool.
The station is not placed in any chunk yet (VS-23).

Touches game.tscn (adds the ChoicePanel node).
Proposed numbers (for the Lead to approve): interact_max_speed 10 px/s,
confirm_lock 0.25 s, station zone 64x32 px.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
