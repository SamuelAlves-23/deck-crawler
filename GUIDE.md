# 🎮 Deck Crawler - Guía de Uso

## Quick Start

1. **Abrir Godot 4.x**
2. **Importar proyecto** → `C:\Workspaces\Godot\deck-crawler\project.godot`
3. **Ejecutar** → F5 o botón Play

---

## Flujo del Juego

```
MainMenu → DeckBuilder → Game (Mazmorra) → Victory/GameOver
```

### 1. MainMenu
- Nueva Partida → DeckBuilder
- Opciones (pendiente)
- Salir

### 2. DeckBuilder
1. Elegir **Personaje** (Wizard/Rogue/Soldier)
2. Elegir **Mazo** (dificultad)
3. Click "Comenzar Aventura"

### 3. Game (Mazmorra)
- **Cartas en mano** → Click para usar
- **End Turn** → Fin turno jugador
- **Siguiente sala** → Robar carta del mazo

---

## Sistema de Combate

### Turno del Jugador
1. Usar acciones (si hay AP)
2. Click "End Turn" → Turno enemigo

### Turno Enemigo
- Enemigos actúan en orden
- Dañan al jugador

### Victoria
- Derrotar todos los enemigos
- Gold + XP
- Continuar a siguiente sala

### Derrota
- HP llega a 0
- Screen Game Over

---

## Stats

| Stat | Descripción |
|------|----------|
| HP | Salud del jugador |
| AP | Puntos de acción por turno |
| Gold | Moneda para tienda |
| XP | Experiencia para nivel up |

---

## Items (Sin Slots)

Los items se equipan directamente al obtenerlos:
- `stat_mods` → Modifican HP,Damage,Armor,etc.
- `dice_mods` → Modifican tiradas de dados

---

## Comandos Útiles

```gdscript
# Obtener stats del jugador
GameManager.current_character_stats.current_health

# Añadir oro
GameManager.add_gold(50)

# Añadir XP
GameManager.gain_xp(25)

# Equipar item
GameManager.equip_item(mi_item)

# Cambiar estado
GameManager.change_state(GameManager.GameState.VICTORY)
```

---

## Señales Importantes

```gdscript
# Conectar al EventBus
EventBus.hp_changed.connect(_on_hp_changed)

# Señales disponibles:
- player_turn_started
- ap_changed(current, max)
- damage_dealt(amount, target)
- enemy_died(enemy)
- combat_ended(victory)
- game_won
- game_lost
```

---

## Estructura del Proyecto

```
autoload/      → GameManager, EventBus, CardLibrary, SaveManager
components/    → HealthComponent, APComponent, CooldownComponent, DiceComponent
resources/   → CharacterData, ActionData, EnemyData, ItemData
scenes/       → Menú, Game, UI
scripts/      → TurnManager, DeckManager, CombatResolver
```

---

## Añadir Nuevo Contenido

### Personaje
1. Crear recurso en `resources/character/`
2. Definir: base_hp, base_armor, base_damage, max_ap, ap_per_turn
3. Añadir starting_actions

### Acción
1. Crear recurso en `resources/action/`
2. Definir: ap_cost, cooldown, dice_amount/dice_type, target_type

### Enemigo
1. Crear recurso en `resources/enemy/`
2. Definir: base_hp, dice_amount/dice_type, ai_type
3. Añadir a EnemyDeck

### Item
1. Crear recurso en `resources/item/`
2. Definir: stat_mods, dice_mods, rarity, price

---

## Tips

- **Debug**: Usar `print()` para logs
- **Test**: Crear acción básica con D6 y probarla
- **Assets**: Sprites en `assets/placeholders/`
- **Input**: `click` = mouse izq, `ui_cancel` = ESC