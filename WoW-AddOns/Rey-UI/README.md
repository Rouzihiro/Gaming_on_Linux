# Rey-UI
This addon aims to preserve the blizzard look/design but with a modern touch, some quality of life features and as lightweight as possible.

<b>Turtle WoW compatible.</b>
<img src="https://i.imgur.com/R2FI64k.png" align="right" width="28%">
## Third-Party Addon Support

- Healcomm support, https://github.com/Aviana/HealComm --->
- MobHealth support, http://addons.us.to/addon/mobhealth
- TurtleMail
- SuperMacro (Arcane Surge proc can be read from macros, see Mage section)

## Screenshots

<img src="https://github.com/user-attachments/assets/ff88f139-0a02-41df-8287-e51d3fbb4a18" align="right" width="48%">

<div style="display:grid; grid-template-columns:1fr 1fr; gap:8px;">
  <img src="https://i.imgur.com/hSGbk0m.png" style="width:100%">
  <img src="https://i.imgur.com/scZmqWO.png" style="width:100%">
  <img src="https://i.imgur.com/sFAAYis.png" style="width:100%">
  <img src="https://i.imgur.com/s3PJ4Z4.png" style="width:100%">
  <img src="https://i.imgur.com/7wnHxOw.png" style="width:100%">
  <img src="https://i.imgur.com/Pa58jJI.png" style="width:100%">
  <img src="https://i.imgur.com/xhJFI08.png" style="width:100%">
  <img src="https://i.imgur.com/MhNVPyl.png" style="width:100%">
  <img src="https://i.imgur.com/AQ86XrM.png" style="width:100%">
  <img src="https://i.imgur.com/K0Pv46b.png" style="width:100%">
  <img src="https://i.imgur.com/eKY9Mo7.png" style="width:100%">
  <img src="https://i.imgur.com/zPzAD2M.png" style="width:100%">
  <img src="https://i.imgur.com/qbfhrFr.png" style="width:100%">
  <img src="https://i.imgur.com/ujAVvQ9.png" style="width:100%">
</div>


<img src="https://i.imgur.com/eUQKn0T.png" align="center">

## Features
There are a lot of different features in this UI and the user can choose to disable any component that they dont want to use without
having any issues becuase of it.
All the components work independently and the user can choose to disable anything you see here.
### Theme
- Change color on almost any frame, bar or text.
- Hide end caps option (gryphons)
- Global dark theme with some new background textures.
- Quality colored borders on gear/items in bag/bank/character etc
- Clock under minimap, scroll on minimap to zoom in our out
### Unitframes
- Compact or Extended Unitframes
- Move by holding [Left-Shift] click and drag
- Class portraits
- Rogue energy bar
- Druid extra mana bar while shapeshifted
- Buff/Debuffs timers, movable with nice borders
- Color gradient HP text
- Colored power text
- MobHealth3 or Mobinfo2 support
### Nameplates
- Compact designed nameplates
- Castbar option
- Debuff option with timers
### Raidframes
- Compact designed raidframes
- Range check on your allies
- Colored border if you can dispel this unit i.e purple if mage with "Remove lesser curse" ability trained.
- Healcomm support
- TODO: Make sizeable
### Castbar
- Player and enemy castbars
- Modify size/color and placement
### Loot & Roll
- Compact designed loot and roll frames with quality borders
- See what your allies rolled by hovering over the "need, greed or pass" -buttons
### Map
- Change size or opacity with "CTRL + scroll" or "Shift + Scroll"
- Reveal unexplored areas checkbox
- Coordinates
- Pins can be places with "Shift-click" possible to add notes to pin as well
- TODO: doesnt save pins over sessions yet
### Mage
- **Arcane Surge proc tracker** (Turtle WoW): shows an icon when Arcane Surge becomes usable after a resisted spell
- Surge duration bar under the icon and cooldown bar + timer above it
- Icon only appears when Arcane Surge is on one of your action bars
- Movable: type `/lockicon` to unlock, then hold Shift and drag. Type `/lockicon` again to lock. The position is saved
- Macro support: the proc state is exposed as the global variable `activeSurge` (`true` while the proc is active), so SuperMacro / Lua macros can react to it, for example:

```lua
function SmartFrostbolt()
    if not IsAltKeyDown() then
        CastSpellByName("Frostbolt")
        return
    end
    if activeSurge then
        CastSpellByName("Arcane Surge")
    else
        CastSpellByName("Frostbolt(Rank 1)")
    end
end
```
### Quality of Life
- Instacast spells on key down instead of key up
- Range indication on each spell with clear red tinted ability icons when out of range
- Cooldown text on all abilities
- Auto-dismount when trying to use abilities
- Keybind feature lets you place the mouse over a actionbar/stance/pet -button then simply press the key or mouse-button you wanna use
- Hotkey text on each button, change size/color
- Compare any equipment with current when holding down "Shift-key" hovering over an item
- Swing-timer available, properly working with "Slam", "Mortal Strike", Parry etc
- CC-indicator when loss of control, heavily inspired from LoseControl, prioritizing your worst debuff
- Circular action menu possible, remember to bind a key to this in blizzard "Keybinds". I use this to see all my portals on a mage for example on "Middle mouse" -click. RingMenu inspired
- Sell values included on all items at all times

### Turtle WoW Hp/Mp duplicate fix
- This addon will hide TurtleWoW status text on target frame automatically

## Commands
- /zui - Open zUI configs
- /kb - Go into keybind mode (hover mouse over button and press key to set)
- /rl - Reload addons
- /lockicon - Lock/unlock the Arcane Surge icon for moving (mages)

## Changelog
### 0.2.9
- Added: Arcane Surge proc tracker component for mages, ported from the standalone ArcaneSurgeWarning addon and integrated into the UI (icon, surge duration bar, cooldown bar and text, saved position)
- Added: `activeSurge` is now readable from SuperMacro / Lua macros
- Fixed: visibility issues in the RingMenu
- Removed: calculator

## Heritage
This addon started out as a fork of Ko0z zUI. The general idea at first was just to tweak some things to have it look exactly as I wanted, and as time moved on I started to add other features with the purpose of having the most crucial features under the same "roof" and as light-weight as possible. I've always wanted to preserve the blizzard UI in some ways.

## Special thanks to
Ko0z, https://github.com/Ko0z/zUI
Shagu, www.gitlab.com/Shagu
Modernist, www.github.com/obble
EinBaum, www.github.com/EinBaum
millanzarreta, Kouri82 https://wow.curseforge.com/projects/losecontrol
