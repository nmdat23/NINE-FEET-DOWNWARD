feat(upgrades): add the Drill stomp upgrade

Extra upgrade, not in GDD 3.9 (proposed to the Lead). Landing on a breakable
block breaks it: Player asks RunState.has_upgrade right after landed and
calls Breakable.take_hit() on the blocks under the cat. The cat lands as
usual (ammo refills) and then falls through the hole; the block drops its
gems. Damage 100 is a proposal.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
