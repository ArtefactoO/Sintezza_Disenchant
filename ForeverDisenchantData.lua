-- SPDX-License-Identifier: CC-BY-SA-4.0
-- Disenchant observations by Everloot contributors (https://everloot.app/tools/disenchanting).
-- https://creativecommons.org/licenses/by-sa/4.0/
-- Snapshot: 2026-11-30T17:31:05.477Z; item-level bands from Forever 1.60.1.71139 (Blizzard Entertainment).
-- Adapted from https://everloot.app/api/rollups/disenchant to numeric Lua rows.
local _, ns = ...

-- Armor/weapon, quality, min/max item level, disenchants, { item ID, drops, units, min/max quantity }.
ns.ForeverDisenchantBands = {
    { "A", 2, 5, 15, 116, { { 10940, 95, 150, 1, 2 }, { 10938, 21, 30, 1, 2 } } },
    { "A", 2, 16, 20, 106, { { 10940, 75, 190, 2, 3 }, { 10939, 26, 36, 1, 2 }, { 10978, 5, 5, 1, 1 } } },
    { "A", 2, 21, 25, 10, { { 10940, 6, 32, 4, 6 }, { 10998, 3, 5, 1, 2 }, { 10978, 1, 1, 1, 1 } } },
    { "A", 2, 26, 30, 88, { { 11083, 64, 99, 1, 2 }, { 11082, 18, 24, 1, 2 }, { 11084, 6, 6, 1, 1 } } },
    { "A", 2, 31, 35, 35, { { 11083, 29, 98, 2, 5 }, { 11134, 5, 6, 1, 2 }, { 11138, 1, 1, 1, 1 } } },
    { "A", 2, 36, 40, 52, { { 11137, 36, 54, 1, 2 }, { 11135, 11, 16, 1, 2 }, { 11139, 5, 5, 1, 1 } } },
    { "A", 2, 41, 45, 29, { { 11137, 25, 79, 2, 5 }, { 11174, 3, 6, 2, 2 }, { 11177, 1, 1, 1, 1 } } },
    { "W", 2, 5, 15, 7, { { 10938, 6, 10, 1, 2 }, { 10940, 1, 2, 2, 2 } } },
}
