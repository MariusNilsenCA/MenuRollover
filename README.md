# MenuRollover

A World of Warcraft addon for playing WoW Forever with a controller.

## What it does

Controller menus wrap around. Press up on the first entry and the cursor goes to the last one. Press down on the last entry and it goes to the first.

If you hold the direction, the cursor stops at the end of the menu. A new press takes it around.

It works in:

- the game's own menus: a target's menu (Y with a target selected), right-click menus and dropdowns
- the item menu in [Sorted-Forever](https://github.com/MariusNilsenCA/Sorted-Forever) (Y on an item)

Ordinary windows, such as bags or the character window, are not changed.

## Limits

- **Not in combat.** The game doesn't let addons move the controller cursor in combat. The menus still work, they just don't wrap until the fight is over.
- **Not in menus that scroll.** The entries at the far end don't exist until you scroll to them.

There are no settings. To turn it off, disable the addon.

## Install

Copy the `MenuRollover` folder into your game's `Interface/AddOns/` folder, then type `/reload`.

## Install with WoWDeck (Steam Deck)

In WoWDeck, go to **Get Addons → Manual Install** and paste:

```
MariusNilsenCA/MenuRollover
```

WoWDeck installs the latest release and finds updates by itself.

## Making a release

1. On GitHub, open **Releases → Draft a new release**.
2. Type a new tag such as `v1.0.1` and click **Create new tag**, then **Publish release**.
3. About a minute later, GitHub Actions attaches `MenuRollover-v1.0.1-forever.zip` and a `release.json` to the release. WoWDeck needs these two files.
