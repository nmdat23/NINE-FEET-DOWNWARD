feat(upgrades): add the Gem magnet upgrade

Extra upgrade, not in GDD 3.9 (proposed to the Lead). Gems fly to the cat
from twice as far away (48 px becomes 96 px). The scale lives in
RunState.gem_magnet_scale; Gem reads it in _ready and on upgrades_changed,
so gems already on the ground grow too. It never changes how many gems the
cat gets. The 2.0 scale is a proposal.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
