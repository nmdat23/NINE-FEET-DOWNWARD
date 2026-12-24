feat(shop): add the shop station with gems held and gems collected (VS-14)

- RunState: gems (held, spendable) and gems_collected (only grows); spend_gems()
  and add_max_ammo(). SaveData and Run Results use gems_collected (GDD D-27).
- HealthComponent: heal() and raise_max().
- ShopItemData, ShopStock and 4 items from GDD 3.8 (prices 60/100/60/180, proposed).
- ShopStation: 3 random items, slot 1 cheap (Repair Kit at 1 health), exit slot,
  sold-out slots, biome price_scale. Not placed in a chunk yet (VS-23).
- Tests: tests/unit/test_shop.gd. Docs: TDD 5.8, prototype parameters, plan.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
