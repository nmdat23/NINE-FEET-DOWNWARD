feat(breakables): make gem blocks random when the level is built

Every chunk used only the gem block, so no breakable was ever plain.
breakable_block.tscn now has random_gems = true; ChunkStack keeps each
such block with chance gem_block_chance (0.6, a proposal) and turns the
rest into plain blocks through Breakable.remove_gems(). Hand-placed plain
blocks, the huge gem vein and chunks with a BigGem marker are not changed.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
