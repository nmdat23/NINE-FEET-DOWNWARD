feat(upgrades): add the Chain break upgrade (VS-13)

A block that breaks also breaks the blocks touching it (up, down, left,
right), one after another every Breakable.chain_delay (0.08 s, GDD 3.9).
Breakable joins the group breakable_blocks to find its neighbours and
kills each one through Health.kill(), so gems still drop. Behaviour
upgrade: Breakable asks RunState.has_upgrade.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
