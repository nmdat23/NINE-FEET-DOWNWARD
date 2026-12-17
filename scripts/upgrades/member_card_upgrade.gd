class_name MemberCardUpgrade
extends UpgradeData
## Member card (GDD 3.9 row 12): shop prices are 10% lower.
##
## A stat upgrade whose number goes to RunState, not to a copy of a tuning resource: prices belong
## to neither the cat nor the weapon. `ShopStation` reads `RunState.shop_price_scale`. It does not
## touch the gems the cat holds or collects.

## Multiplier of every shop price. 0.9 is the 10% of the GDD.
@export var price_scale: float = 0.9


func apply(run_state: Node) -> void:
	run_state.set("shop_price_scale", price_scale)
