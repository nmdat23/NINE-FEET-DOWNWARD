class_name ShopStock
extends Resource
## What a shop can sell and what a price unit costs (GDD 3.8, D-20). One `.tres`:
## `resources/shop/shop_stock.tres`.

## Every item a shop may offer. Each id appears once.
@export var items: Array[ShopItemData] = []
## Gems in one price unit (1x). The working value is 60 until the first playtest (GDD 3.8).
@export var gems_per_unit: int = 60
## Prices are rounded to a multiple of this, so 1.7x is 100 gems and not 102 (GDD 3.8).
@export var round_to: int = 10
