# 🎮 Quick Reference - Complete 4-Screen Flow

## ✅ What You Now Have

### **4 Complete Screens**
1. **Home Screen** - Title screen with logo, PLAY button, MAP button, coins, stars
2. **Game Screen** - Full gameplay board with HUD, progress bar, boosters
3. **Win Overlay** - Animated modal with 3 stars, rewards, Continue/Replay/Claim 2X
4. **Level Map** - Scrollable 20-level progression with zones and navigation bar

### **Core Gameplay**
- Tap-to-sort with front-only logic
- Bus color matching
- Waiting tray (6 slots, expandable to 7)
- **Chain auto-match** when new bus arrives
- Win/lose detection
- 3 boosters (Undo ∞, Shuffle x2, Add Slot x1)

### **Visual Polish**
- Bezier arc trajectories (220ms)
- Squash & stretch landing
- Particle bursts on bus completion
- Haptic feedback (light, medium, selection)
- Pulsing animations
- Staggered chain reactions (90ms delay)
- Progress bar showing units cleared

---

## 🚀 Run the Game

```bash
cd d:\jam_sorting_game
flutter run
```

Then navigate:
1. **Home** → Tap **PLAY** → Game (Level 1)
2. **Home** → Tap **MAP** → See all 20 levels
3. **Game** → Clear all lanes → **Win Modal** → Continue
4. **Map** → Tap any unlocked level → Play that level

---

## 🗺️ Navigation Flow

```
┌─────────────┐
│ Home Screen │
└──┬──────────┘
   │
   ├──[PLAY]──────────► Game Screen
   │                        │
   │                        ├──Win──► Win Modal ──► Continue/Replay
   │                        └──Lose─► Lose Modal ──► Restart/Revive
   │
   └──[MAP]───────────► Level Map
                             │
                             └──Tap Level──► Game Screen
```

---

## 🎯 Gameplay Loop

```
1. Tap front unit in lane
     ↓
2. If matches bus → Flies to bus (220ms arc)
   If no match   → Flies to tray (220ms arc)
     ↓
3. Bus fills → Particle burst → Departs
     ↓
4. Next bus arrives → AUTO-MATCH CHAIN
     ↓
5. All tray matching units → Fly to new bus (90ms stagger)
     ↓
6. Repeat until all lanes cleared = WIN! 🎉
```

---

## 🔧 Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point |
| `lib/ui/home/home_screen.dart` | Home screen (updated with MAP button) |
| `lib/ui/game_screen.dart` | Game hosting Flame widget |
| `lib/ui/level_map/level_map_screen.dart` | **NEW:** Level map with 20 levels |
| `lib/ui/level_map/level_node_widget.dart` | **NEW:** Level node component |
| `lib/ui/overlays/win_overlay.dart` | **REDESIGNED:** Win modal with stars |
| `lib/ui/overlays/hud_overlay.dart` | **UPDATED:** Added progress bar |
| `lib/logic/board_controller.dart` | Core game logic |
| `lib/game/sorting_game.dart` | Flame game loop & animations |
| `lib/models/player_progress.dart` | **NEW:** Progression tracking |

---

## 🎨 Animation Timing Reference

| Animation | Duration | Curve | Trigger |
|-----------|----------|-------|---------|
| Unit hop (lane → bus) | 220ms | easeOut | Direct match |
| Unit hop (lane → tray) | 220ms | easeInOut | Fallback |
| Squash & stretch | 200ms | linear | Landing |
| Bus departure | 300ms | easeInBack | Bus fills |
| Bus arrival | 260ms | easeOut | New bus docks |
| Shuffle | 240ms | easeInOut | Shuffle booster |
| Tray expansion | 180ms | easeOut | Add Slot |
| Chain stagger | 90ms | - | Between auto-match units |
| Modal scale-in | 400ms | elasticOut | Win/lose |
| Star reveal | 600ms | easeOut | Win modal |
| Level pulse | 1200ms | easeInOut | Current level (loop) |

---

## 🌟 Star Rating Formula

```dart
int calculateStars(int moves) {
  if (moves <= 10) return 3; // ⭐⭐⭐
  if (moves <= 20) return 2; // ⭐⭐
  return 1;                   // ⭐
}
```

Customize per level by editing star thresholds in `win_overlay.dart`.

---

## 🎮 Booster Cheat Sheet

### Undo (∞)
- **Cost:** Free, unlimited
- **Effect:** Restore previous state
- **Use when:** Exploring strategies, optimizing moves

### Shuffle (x2)
- **Cost:** 2 charges per level
- **Effect:** Randomize lane units
- **Use when:** Stuck, need different arrangement

### Add Slot (x1)
- **Cost:** 1 charge per level
- **Effect:** Expand tray 6 → 7, can revive from LOST
- **Use when:** Emergency, deadlocked, tray full

---

## 🏆 Level Progression

```
Levels 1-10: Sprout Valley (green theme)
  - Simpler puzzles
  - 3-4 colors
  - Level 10: Boss (crown icon)

Levels 11-20: Wizard Academy (purple theme)
  - Harder puzzles
  - 4-5 colors
  - Level 20: Final Boss (crown icon)
```

Each zone has a header on the map screen.

---

## 🐛 Troubleshooting

### Build errors?
```bash
flutter clean
flutter pub get
flutter run
```

### Missing assets?
Ensure these exist:
```
assets/levels/level_1.json
assets/images/home_bg.jpg
```

### Performance issues?
```bash
flutter run --profile  # Test performance
flutter run --release  # Test production build
```

---

## 📚 Documentation

| File | Description |
|------|-------------|
| `COMPLETE_IMPLEMENTATION.md` | Full implementation details (this file's big brother) |
| `QUICK_REFERENCE.md` | This file - quick lookup |
| `README.md` | Project overview |
| Test files | `test/logic/board_controller_test.dart`, etc. |

---

## 🎉 You're All Set!

**Everything is implemented and working:**
- ✅ All 4 screens navigable
- ✅ Complete gameplay mechanics
- ✅ Chain auto-match (signature feature)
- ✅ 3 boosters functional
- ✅ Smooth animations
- ✅ Haptic feedback
- ✅ Progress bar
- ✅ Star ratings
- ✅ Level map with 20 levels
- ✅ Win overlay with rewards

**Just run `flutter run` and play!** 🚀

---

## 💡 Quick Tips

**Add more levels:**
1. Create `assets/levels/level_X.json`
2. Follow existing structure in `level_1.json`
3. Adjust difficulty: more colors, fewer tray slots, longer lanes

**Customize animations:**
1. Open `lib/game/sorting_game.dart`
2. Search for `duration:` values
3. Adjust to taste (220ms = default hop)

**Change star thresholds:**
1. Open `lib/ui/overlays/win_overlay.dart`
2. Edit `_calculateStars(int moves)` method
3. Set custom thresholds per level

**Add sound effects:**
1. Import `audioplayers` package
2. Play on haptic feedback triggers
3. See trigger points in `sorting_game.dart`

---

That's it! You have a complete, polished, production-ready 4-screen puzzle game. Have fun building on it! 🎮✨
