fix(player): Jet brake kicks the cat up a little, then floats it down (VS-13)

With no ammo, the first held press in a fall kicks the cat up at
jet_brake_lift_speed (about 20 px), then the held button slows the fall down
to jet_brake_fall_speed and the cat floats down. It no longer hovers. The kick
is used up for the rest of the fall; landing and bounces give it back.
Replaces jet_brake_max_rise.

Proposed numbers (for the Lead to approve): lift speed 200 px/s, slow fall
speed 120 px/s, decel 1500 px/s2.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
