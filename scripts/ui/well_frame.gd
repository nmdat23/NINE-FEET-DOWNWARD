class_name WellFrame
extends CanvasLayer
## Covers the screen outside the 224 px well with dark strips (D-15), each with a thin white
## line along the well that separates the playfield from the HUD.
## The well fills screen x 208..432. Health, ammo and gems are drawn on top of the
## strips by the HUD (FP-14), not here.

## Not used any more. Kept only because game.tscn still assigns it; remove it together
## with that assignment (game.tscn is the Lead's file).
@export var player: Player
