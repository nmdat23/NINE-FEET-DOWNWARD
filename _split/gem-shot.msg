feat(upgrades): add the Gem shot upgrade (VS-13)

Each gem collected fires one extra bullet straight down (10 damage, GDD 3.9)
using no ammo and no recoil. GemShotUpgrade sets WeaponData.gem_shot_damage
on the run copy; WeaponMount fires deferred on Events.gem_collected, because
gems are collected inside a physics callback. Piercing rounds applies to
these bullets. Bullets per pickup and speed are proposals for the Lead.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
