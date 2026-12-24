feat(game): add gem streak and Frenzy (VS-10)

RunState counts gems in a row (30 gems, 5 s between gems) and emits
Events.frenzy_started/frenzy_ended. In Frenzy WeaponMount fires bullets with
WeaponData.frenzy_damage (15 for the basic blaster) and PlayerBullet draws
them bigger and brighter; the hitbox, fire rate and recoil do not change.
The streak timer runs in _process, so it stops while the game is paused.

Proposed numbers (for the Lead to approve): frenzy_scale 1.6, frenzy_color (1, 1, 0.8).

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
