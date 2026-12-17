class_name Leaderboard
extends RefCounted
## Ranking de DEMOSTRACIÓN: mezcla aprendices inventados de data/leaderboard_demo.json
## con el jugador real (su XP y racha) y los ordena por XP. No es compartido entre jugadores.

const DEMO_PATH := "res://data/leaderboard_demo.json"
const YOU := "Vos"


static func demo_players(path: String = DEMO_PATH) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and (parsed as Dictionary).get("players") is Array:
		return (parsed as Dictionary)["players"]
	return []


## Devuelve [{name, xp, streak, you}] ordenado por XP (y racha si empatan).
static func entries(xp: int, streak: int, path: String = DEMO_PATH) -> Array:
	var out: Array = []
	for p: Variant in demo_players(path):
		if p is Dictionary:
			out.append({"name": str(p.get("name", "?")), "xp": int(p.get("xp", 0)), "streak": int(p.get("streak", 0)), "you": false})
	out.append({"name": YOU, "xp": xp, "streak": streak, "you": true})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["xp"] != b["xp"]:
			return a["xp"] > b["xp"]
		if a["streak"] != b["streak"]:
			return a["streak"] > b["streak"]
		return a["you"] and not b["you"])
	return out
