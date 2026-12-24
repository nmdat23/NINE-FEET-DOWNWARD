test(upgrades): fix the Chain break tests for freed blocks

_alive() took a typed Breakable, which fails for a block that was freed.
It takes a Variant now, and the gem test waits longer.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
