extends TestCase
## Ranking de demostración: jugadores inventados + el jugador real, ordenados por XP.


func test_carga_los_inventados() -> void:
	check(Leaderboard.demo_players().size() >= 5, "hay aprendices de demo")


func test_ordena_por_xp_e_incluye_al_jugador() -> void:
	var list: Array = Leaderboard.entries(2000, 4)
	var yous := list.filter(func(e: Dictionary) -> bool: return e["you"])
	check_eq(yous.size(), 1, "el jugador aparece una vez")
	for i in range(1, list.size()):
		check(list[i - 1]["xp"] >= list[i]["xp"], "ordenado por XP")


func test_sin_archivo_queda_solo_el_jugador() -> void:
	var list: Array = Leaderboard.entries(10, 0, "res://no_existe.json")
	check_eq(list.size(), 1, "solo el jugador")
	check_eq(list[0]["name"], Leaderboard.YOU, "es el jugador")
