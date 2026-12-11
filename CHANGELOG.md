# Changelog

## 0.1.8

- New: a party member's raid marker shows just left of their name, centred with it
- Fixed: raid markers never showed on the party frames. They used to sit above the orb and now sit by the name, the same as on DibsUI's frames

## 0.1.7

- New theme: Gunmetal, the same as DibsUI's. The Default look in dark grey and dark bronze, with black behind the bars and orb. Pick it under Party Frames > Theme

## 0.1.6

- New: hover a party member or pet to see their tooltip. Turn on Hide tooltip in combat on the Party Frames page to keep it out of the way in fights
- New: buffs and debuffs you list on the new Hidden Auras tab are hidden on the party frames. Needs DibsUI-Options 0.2.5

## 0.1.5

- DibsUI-Party now shows the DibsUI logo next to its name in the AddOns list, the same as DibsUI and DibsUI-Options

## 0.1.4

- New Buffs setting: all buffs, all buffs with yours larger, or only buffs you can cast (the default). "Yours" means buffs from spells you know, whoever cast them
- New Debuffs setting: all debuffs (the default), all with the ones you can remove larger, or only the ones you can remove
- Masque now skins the debuff borders too, and they keep their dispel-type colour
- New Show last names switch on the Party Frames page. It used to follow DibsUI's Last names setting, and starts out matching it
- Width now runs from 0.5 to 1.3, and the default 1.0 is wider than before so "First Last" fits. If you had changed Width, it is converted so your bars keep their length

## 0.1.3

- New Theme setting on the Party Frames page: Default or Bronze, the same themes as DibsUI. Each profile keeps its own theme
- With DibsUI installed, changing the theme in either addon asks whether to use it for the other one too
- With Show player in party on, your own frame goes away as soon as the rest of the party leaves, in combat too, instead of staying behind on its own

## 0.1.2

- Names show in full as soon as a member joins or changes, without toggling a setting
- The default font is now Barlow Semi Condensed Bold, to match DibsUI

## 0.1.1

- No changes in the game. Released again with DibsUI-Options 0.2.1 and DibsUI 0.3.2

## 0.1.0

- First beta: party frames in DibsUI's style that replace Blizzard's. Each member has an orb with their portrait (or class icon) and a ring for their power, a class-colored health bar with heal and absorb prediction, their name, level, leader, role, raid marker and ready check
- Party pets get a small bar under their owner's health bar, with the pet's name on mouseover
- Your buffs on each member under their frame, and all their debuffs beside it, dispellable ones first. Masque can skin both
- Members out of range fade to 30%
- Layouts: vertical growing up or down, or horizontal growing left, right or from the center, with scale and bar width sliders. You can show yourself in the party too
- Test frames to set everything up alone. Unlock frames in the DibsUI window to drag them
- Settings are the Party Frames tab of the DibsUI window: type `/dui party`. They're saved in the shared DibsUI profiles
- With DibsUI installed, the party frames use its master font and last names
- Blizzard's party frames and its raid frame manager tab are hidden while you're in a party. In a raid, Blizzard's raid frames take over
- Needs DibsUI-Options 0.2.0
