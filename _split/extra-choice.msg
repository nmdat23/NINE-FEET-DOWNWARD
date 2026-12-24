feat(upgrades): add the Extra choice upgrade (VS-13)

Power-up rooms offer one more upgrade (4 instead of 3). ExtraChoiceUpgrade
adds extra_slots (1) to RunState.extra_choices, which reset() clears;
PowerUpStation offers choice_count + extra_choices. One .tres, added to the
upgrade pool, with its own test.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
