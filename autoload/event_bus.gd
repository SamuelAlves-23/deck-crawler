# EventBus.gd
# Bus de señales global - kommuniz zwischen system.
# Alle scenes und skripte können signals abonnieren ohne direkte referenzen.
# Uso: EventBus.signal_name.emit(...) para emitir.
extends Node

# === SEÑALES DEL JUGADOR ===
# Cuando empieza el turno del jugador
signal player_turn_started
# Cuando termina el turno del jugador
signal player_turn_ended
# Cuando se usa una acción (AP gastado)
signal action_used(action_resource)
# Cuando una acción sale de cooldown
signal action_recovered(action_resource)
# Cuando cambia la cantidad de AP (current, max)
signal ap_changed(current: int, max: int)
# Cuando se gastan AP
signal ap_spent(amount: int)
# Cuando se ganan AP
signal ap_gained(amount: int)
# Cuando el jugador se queda sin AP
signal ap_depleted
# Cuando el jugador tiene AP lleno
signal ap_full
# Cuando cambia el HP del jugador (current, max)
signal hp_changed(current: int, max: int)
# Cuando el jugador hace daño a un objetivo
signal damage_dealt(amount: int, target)
# Cuando el jugador recibe daño de una fuente
signal damage_received(amount: int, source)
# Cuando el jugador sube de nivel
signal player_leveled_up(new_level: int)

# === SEÑALES DE ENEMIGOS ===
# Cuando un enemigo empieza su acción
signal enemy_action_started(enemy)
# Cuando un enemigo muere
signal enemy_died(enemy)
# Cuando un enemigo se cura
signal enemy_healed(enemy, amount: int)
# Cuando cambia el HP de un enemigo
signal enemy_hp_changed(enemy, current: int, max: int)

# === SEÑALES DEL TABLERO Y DADOS ===
# Cuando se tira un dado (tipo, resultado)
signal dice_rolled(dice_type: int, result: int)
# Cuando se tira un batch de dados
signal dice_results(results: Array[int])
# Cuando se roba una carta del mazo
signal card_drawn(card_resource)
# Cuando se resuelve una carta del mazo
signal card_resolved(card_resource)
# Cuando se obtiene un item
signal item_obtained(item_resource)
# Cuando empieza un combate (enemigos)
signal combat_started(enemies: Array)
# Cuando termina un combate (victoria?)
signal combat_ended(victory: bool)
# Cuando se gana un combate
signal combat_victory
# Cuando se triggering un evento
signal event_triggered(event_resource)
# Cuando se aplica un efecto
signal effect_applied(effect_name: String, target)
# Cuando se remove un efecto
signal effect_removed(effect_name: String)
# Cuando se gana oro
signal gold_gained(amount: int)
# Cuando se gasta oro
signal gold_spent(amount: int)

# === SEÑALES DE PROGRESIÓN ===
# Cuando se gana el juego (derrotar boss)
signal game_won
# Cuando se pierde el juego
signal game_lost
# Cuando se empieza un nivel/sala
signal level_started(level_id: String)
# Cuando se completa la mazmorra
signal dungeon_completed
# Cuando se encuentra al boss
signal boss_encountered(boss)
# Cuando se derrota al boss
signal boss_defeated
