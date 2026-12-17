class_name ShopItemData
extends Resource
## One item a shop sells (GDD 3.8, D-20). One `.tres` per item in `resources/shop/`.
##
## A shop sells consumables only, never upgrades. Each item does one or more of: heal, raise the
## maximum health, raise the maximum ammo. ShopStation applies them; this class holds the numbers.

## Unique name. Lower snake_case.
@export var id: StringName = &""
## Shown on the choice panel. English (D-25).
@export var display_name: String = ""
## Shown under the name. English (D-25).
@export_multiline var description: String = ""
## Price in price units (1x = `ShopStock.gems_per_unit` gems, GDD 3.8).
@export var price_units: float = 1.0
## Health given back, up to the maximum.
@export var heal: int = 0
## Added to the maximum health. The new slot is filled by `heal`.
@export var max_health: int = 0
## Added to the maximum ammo for the rest of the run. The new slots come filled.
@export var max_ammo: int = 0
## True for the plain repair kit: slot 1 always offers it when the cat has 1 health or less.
@export var is_basic_heal: bool = false
## Drawn on the choice panel. Empty until the Artist's icons exist (VS-32).
@export var icon: Texture2D
