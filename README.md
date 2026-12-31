# Hunter Mount Set

Automatically equip riding gear when you mount and mining gloves when you hover over a vein in **World of Warcraft Forever**. When you're done, get back the exact items you were wearing.

[Download the beta ZIP](https://github.com/maxitoon/HunterMountSet/releases/download/v1.0.1-beta.1/HunterMountSet-1.0.1-beta.1.zip) · [Required addon](https://www.curseforge.com/wow/addons/equipment-forever) · [Report a problem](https://github.com/maxitoon/HunterMountSet/issues)

## Install

1. Install and enable [Equipment Forever](https://www.curseforge.com/wow/addons/equipment-forever). This beta was tested with version 0.5.4 on Forever 1.60.1 (interface 16001).
2. Extract **HunterMountSet-1.0.1-beta.1.zip** into `World of Warcraft/_forever_/Interface/AddOns/`. Check that the manifest is at `AddOns/HunterMountSet/HunterMountSet.toc`.
3. Start or restart WoW. Enable both addons for the character you want to use.

## Set up your gear

Each character starts with both switches off. You can use either feature on its own. Keep the spare items bound and in your bags.

1. Open Equipment Forever with `/ef`. Equip the riding items you want to use and save a set named **Mount**. Include only the slots you need from the table below. Ignore all others.
2. For mining, put on your mining gloves and save a set named **Mining** with only the hands slot included. Use these exact set names.
3. Put your normal gear back on. Type `/mountkit on` to enable both switches, or use `/mountkit mount on` or `/mountkit mining on` for one.
4. Type `/mountkit` out of combat to check the settings and whether your riding gloves and boots are ready.

| Set | Slot | What to save |
| --- | --- | --- |
| Mount | Trinket 1 | Carrot on a Stick or your chosen riding trinket |
| Mount | Hands | Gloves enchanted with Riding Skill |
| Mount | Feet | Boots fitted with Mithril Spurs |
| Mining | Hands | Your preferred mining gloves |

You can start with just the Carrot. Automatic swaps skip riding gloves and boots until they have the matching enchant. Enchant the same pair and the addon will recognize it on the next mount. Equipping the entire Mount set manually bypasses those checks.

## How swaps work

- **Mount up.** The addon remembers each original item and swaps only the eligible slots. Your second trinket stays equipped. Flight paths are skipped.
- **Hover over a vein.** Pause briefly before clicking. Mining gloves take priority over riding gloves, even while mounted. You still start mining yourself. Only recognized English world tooltips trigger this feature.
- **Move the pointer away.** After a 0.65-second delay and once casting finishes, your riding gloves return if you're still mounted. Otherwise your original gloves return.
- **Dismount.** The addon restores the items it replaced, including the correct pair if you own duplicates. A manual replacement takes priority. If you're still hovering over a vein, the mining gloves stay on until you move away.

**In battlegrounds, dismount before engaging.** Gear changes wait until combat ends. Getting attacked while mounted can leave you fighting in riding gear. An empty equipment slot is skipped. Pinning gear in Equipment Forever pauses temporary swaps.

## Commands

| Command | Action |
| --- | --- |
| `/mountkit` | Show enabled switches, pending restores, item IDs and riding enchant status |
| `/mountkit on` or `/mountkit off` | Enable or disable both switches |
| `/mountkit mount on` or `/mountkit mount off` | Toggle riding gear |
| `/mountkit mining on` or `/mountkit mining off` | Toggle mining gloves |
| `/mountkit test` | Briefly equip real items, then restore them and print the results. Run outdoors in the open world, dismounted and out of combat. |

Before disabling or removing the addon, type `/mountkit off`, then check `/mountkit` for **saved 0**. Your saved equipment sets remain available in Equipment Forever.

## Beta coverage

Mounting, dismounting and restoring gear from two different loadouts were checked in game. Vein hover and battleground behavior have been tested in simulation. Reports from real veins and battlegrounds are welcome. Include your client language, Equipment Forever version and the items that changed.

This companion uses your own saved sets. Full PvP and PvE activity rules are configured separately in Equipment Forever.
