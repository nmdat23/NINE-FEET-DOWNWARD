feat(upgrades): add the Heavy rounds upgrade

Extra upgrade, not in GDD 3.9 (proposed to the Lead). Bullets deal 50% more
damage (10 becomes 15, Frenzy 15 becomes 23). HeavyRoundsUpgrade scales
damage and frenzy_damage on the run copy of WeaponData; WeaponMount already
reads both. The 1.5 scale is a proposal.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
