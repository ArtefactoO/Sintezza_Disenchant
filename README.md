# Sintezza Disenchant

![Sintezza Disenchant project logo](Docs/CurseForge/Logo.png)

Queue gear for disenchanting, inspect possible materials and their value, and track what you recover in WoW Forever. Each press of the disenchant button processes one item.

**Requires [Sintezza Theme](https://github.com/ArtefactoO/Sintezza_Theme).** The queue and statistics work without a price source. [Auctionator](https://www.curseforge.com/wow/addons/auctionator), [Mastercraft](https://www.curseforge.com/wow/addons/mastercraft), and [TradeSkillMaster](https://www.curseforge.com/wow/addons/tradeskill-master) (TSM) can supply market prices. [Baganator](https://www.curseforge.com/wow/addons/baganator) can provide a shortcut to the queue. Choose English or Russian in the theme settings.

## Queue and mailing

- Open the queue from the Enchanting profession window, the minimap, or `/sde`. In bags, use the shard icon at the bottom left in the Blizzard backpack, combined bags, and Baganator, or beside search in EllesmereUI Bags. Select gear and process the queue one item at a time.
- Drag a piece of gear from your bags onto the item list, queue, or compact bar to add it. Press **Disenchant** when you are ready to process it.
- Right-click eligible gear in your bags while the queue or compact bar is open to add it. Hover a queue row to inspect the estimated material value.
- Each queued item shows the same material icons, chances, and quantities as the item list when material previews are enabled.
- Switch to **Compact** for a small bar showing the current item, its material preview, and the next item. Use **Full** to return to the complete list.
- The item list and queue fit their visible rows to the window size. Use the mouse wheel or scrollbar to reach the remaining items; selections stay active when their rows are offscreen.
- Protect gear sets, set item-level and price cutoffs, or skip items without a price when adding gear in bulk. You can still select protected gear manually. Use the button beside an item to exclude or restore all copies; excluded items remain visible but cannot enter the queue until restored.
- Select a market price source in **Settings > Queue protection**. Mastercraft uses the lowest unit buyouts saved by its auction scan for your server and faction. With a specific source selected, missing quotes stay unknown. Automatic looks for quotes in TSM, Auctionator, then Mastercraft.
- **Mark best picks** replaces the queue selection with items that return strictly more from disenchanting than from either available sale option. It applies bulk-selection protections and compares net auction proceeds. Automatic mode uses enabled Mastercraft loot advice when available. Selecting a specific source uses the addon's material forecast and that source's market quotes. Manual selection is available for items with incomplete prices.
- Open the gear-mailing screen from the disenchant icon in the inbox or with `/sde mail` to send gear to an enchanter.
- Set a disenchanting hotkey in **Settings > Window and minimap**. Each press processes one queued item while the window or compact bar is open.

## Results and estimates

The Forever material forecast combines local results with a snapshot of observed disenchants from [Everloot contributors](https://everloot.app/tools/disenchanting), dated November 30, 2026. [ForeverDisenchantData.lua](ForeverDisenchantData.lua) adapts the API aggregates into Lua rows under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Classic Era estimates cover bands where the snapshot has no published observations.

The statistics panel counts queued disenchants, records materials reported by the client, and tracks manual casts separately. It can record results without market prices. When a pricing addon has data, Sintezza Disenchant can estimate the value of the materials and share that estimate with Sintezza Vendor.

Export session or all-time statistics as CSV. After validation and confirmation, import replaces the totals for the period described by the file. **Manage data** lets you clear session totals, all-time statistics, and learned results separately.

| Command | Opens |
| --- | --- |
| `/sde` | Gear list and disenchant queue |
| `/sde open` | Disenchant tab in the profession window |
| `/sde mail` | Gear mailing window |
| `/sde options` | Settings |
| `/sde check` | Diagnostics |
| `/sde copy` | Copyable diagnostics report |

## Gallery

![Selected gear with material chances and quantities, and the queue order.](Docs/CurseForge/01-disenchant-queue.png)

**Disenchanting queue.** Preview materials and chances, select gear, and process items in order.

![Compact queue with the current item's materials and the next item.](Docs/CurseForge/02-compact-queue.png)

**Compact queue.** Keep the current item's materials, the next item, and the remaining count in a small bar.

![Standalone settings for quality, equipment sets, item level, and value.](Docs/CurseForge/03-queue-protection.png)

**Queue protection.** Configure bulk-selection rules in a standalone settings window.

![Excluded gear and the per-item restore buttons.](Docs/CurseForge/04-excluded-items.png)

**Excluded gear.** Items stay visible and dimmed until restored with the per-item button.

![Standalone exclusions list with per-item removal and Clear all.](Docs/CurseForge/05-item-exclusions.png)

**Item exclusions.** Review exclusions in their own window and remove individual entries or clear the list.

![Standalone window, minimap, and disenchanting hotkey settings.](Docs/CurseForge/06-window-settings.png)

**Window and hotkey.** Show the standalone Window and minimap tab, including the disenchanting key.

## Credits and license

Inspired by [Disenchant Helper](https://www.curseforge.com/wow/addons/disenchant-helper) by Rokzan (formerly Rakuga). [MIT License and code credits](LICENSE).

[CurseForge listing fields](CURSEFORGE.md)
