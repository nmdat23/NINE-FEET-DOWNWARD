test(upgrades): make the Chain break tests independent of the plain block

The tests preloaded breakable_block_plain.tscn, which is not on every
branch yet. They now use the gem block only.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
