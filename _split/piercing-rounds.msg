feat(upgrades): add the Piercing rounds upgrade (VS-13)

A bullet passes through one enemy before it is spent. PiercingRoundsUpgrade
adds pierce_count (1, proposed) to WeaponData.pierce on the run copy;
WeaponMount hands it to each PlayerBullet, which counts it down. Only
enemy hurtboxes (Area2D) are passed through: blocks and walls still stop it.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
