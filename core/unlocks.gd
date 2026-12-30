class_name Unlocks
extends RefCounted
## Freigeschaltete Kartenrückseiten, Hintergründe, Musikstücke und Startdecks.
## Eine Belohnung hat die Form "art:kennung" und gehört zu genau einer Herausforderung.


## Funde aus Ereignissen statt aus Herausforderungen
const SECRET := ["track:beyond_system", "back:signal"]


static func has(reward: String) -> bool:
	if reward in SECRET: return reward in Meta.found.unlocks
	for c in Content.challenges:
		if c.reward == reward:
			return c.id in Meta.done
	return true


static func has_legend(id: String) -> bool:
	return has("legend:" + id)


## Legendäre, die in neuen Durchläufen erscheinen können
static func legends() -> Array:
	return Content.special.legend.filter(has_legend)


static func has_bg(id: String) -> bool:
	return has("bg:" + id)


static func has_deck(id: String) -> bool:
	return has("deck:" + id)


static func has_back(id: String) -> bool:
	# Die drei Deckrückseiten gehören zu ihrem Startdeck
	for d in Content.decks.values():
		if d.get("back", "") == id: return has_deck(d.id)
	return has("back:" + id)


static func backs() -> Array:
	return ["std", "sunset", "circuit", "pixel", "tape", "grid", "holo", "failure", "signal", "cursed", "glitch", "zero", "abyss"]


static func challenge_for(reward: String) -> Dictionary:
	for c in Content.challenges:
		if c.reward == reward:
			return c
	return {}


## Die Jukebox öffnet sich nach dem ersten besiegten Boss.
static func jukebox() -> bool:
	return Meta.stats.bosses > 0 or Meta.stats.boss_seen
