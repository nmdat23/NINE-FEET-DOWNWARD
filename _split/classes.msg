feat(classes): add four character classes

CharacterClass resource and four classes (balanced, sturdy, lucky, prospector):
health, damage scale, heal on a kill, gem drops and how often power-up rooms
and shops appear. RunState.selected_class is kept across runs; reset() applies
it to this run's copies. No class screen yet (proposal, docs in TDD 5.9).

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
