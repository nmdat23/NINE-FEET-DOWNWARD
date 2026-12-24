feat(upgrades): add the Big magazine upgrade

Extra upgrade, not in GDD 3.9 (proposed to the Lead). The gun holds 4 more
bullets (8 becomes 12). BigMagazineUpgrade raises max_ammo on the run copy;
WeaponMount follows RunState.upgrades_changed, fills the new slots and
tells the HUD through ammo_changed.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
