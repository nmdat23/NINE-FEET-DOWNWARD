feat(breakables): add the huge gem vein (VS-16)

big_gem.tscn is a breakable with 30 health (three basic shots) that drops
30 gems, enough to start Frenzy (GDD D-28, D-09). It reuses the Breakable
script and the breakable layer, so shots and the upgrades work on it
unchanged. 32x32 px and the placeholder look are proposals for the Lead and
the Artist. Not placed in any chunk yet: VS-23 does that at the BigGem marker.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
