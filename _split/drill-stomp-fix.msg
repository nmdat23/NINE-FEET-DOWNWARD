fix(player): let a drill-stomped block drop its gems

The block freed itself before its GemDropper could drop the gems, because
take_hit() ran in the middle of the physics tick. Player now calls it
deferred, so the drop is queued first.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
