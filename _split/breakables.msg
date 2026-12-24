feat(breakables): add a second block that drops no gems (GDD 3.5)

breakable_block.tscn stays the block with gems and gets a cyan gem mark.
breakable_block_plain.tscn is new: same size, layer and health, no GemDropper,
no mark, a different colour. Kinds differ by shape and not by colour alone.
Placeholder shapes only; the Artist replaces them (style_guide.md updated).

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
