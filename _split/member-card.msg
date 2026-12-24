feat(upgrades): add the Member card upgrade

Shop prices are 10% lower (GDD 3.9 row 12). RunState.shop_price_scale is set
by the upgrade and cleared by reset(); ShopStation.price_at() multiplies it with
the biome price_scale. Tests: test_upgrade_member_card.gd.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
