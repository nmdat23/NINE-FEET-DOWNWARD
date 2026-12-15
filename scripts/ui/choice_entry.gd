class_name ChoiceEntry
extends RefCounted
## One slot of the choice panel (TDD 4.4): what the player sees, nothing about what it does.
##
## The room that opens the panel keeps its own list of what each slot means and acts on the
## index the panel reports. A power-up room fills `title` and `description` from an UpgradeData;
## a shop (VS-14) also fills `cost_text` and `enabled`.

var title: String = ""
var description: String = ""
var icon: Texture2D
## Price line, e.g. "60 gems". Empty means free (power-up rooms).
var cost_text: String = ""
## False greys the slot out and makes it refuse to be taken (a shop item the player cannot afford).
var enabled: bool = true


static func make(new_title: String, new_description: String, new_icon: Texture2D = null,
		new_cost_text: String = "", new_enabled: bool = true) -> ChoiceEntry:
	var entry: ChoiceEntry = ChoiceEntry.new()
	entry.title = new_title
	entry.description = new_description
	entry.icon = new_icon
	entry.cost_text = new_cost_text
	entry.enabled = new_enabled
	return entry
