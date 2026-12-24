feat(upgrades): add the Slow moment upgrade (VS-13)

A hit that does not kill slows the world for about 1 s (GDD 3.9) while the
cat keeps her normal speed. SlowMomentUpgrade sets the duration and scale
in RunState; Player calls RunState.start_slow_moment() on Health.damaged;
RunState publishes world_speed and counts the time in _process, so it
waits out pauses and HitStop; PatrolEnemy multiplies its delta and
animation speed by it. The 0.4 scale is a proposal for the Lead.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
