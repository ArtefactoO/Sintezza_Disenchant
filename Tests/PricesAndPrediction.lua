local assertions = 0
local function Check(condition, message)
    assertions = assertions + 1
    assert(condition, message)
end

local realm, faction, addonLoaded = "CAMWOW EU5 Realm 8 PvP", "Alliance", true
local region, playerGUID = 3, "Player-6950-12345678"
local tsmQuote, auctionatorQuote = 300, 200
local now, build = 1000, "1.60.1"
local locale = "enUS"
local secret = {}
local env = setmetatable({
    issecretvalue = function(value) return value == secret end,
    GetTime = function() return now end,
    GetBuildInfo = function() return build end,
    GetLocale = function() return locale end,
    UnitFactionGroup = function() return faction end,
    GetRealmName = function() return realm end,
    UnitGUID = function() return playerGUID end,
    GetCurrentRegion = function() return region end,
    C_AddOns = { IsAddOnLoaded = function() return addonLoaded, addonLoaded end },
    TSM_API = {
        ToItemString = function(link) return link end,
        GetCustomPriceValue = function() return tsmQuote end,
    },
    Auctionator = { API = { v1 = { GetAuctionPriceByItemLink = function() return auctionatorQuote end } } },
    MastercraftDB = {
        pricesUnitFixed = true,
        serverBySid = { ["3:6950"] = "CAMWOW EU5 Realm 8 PvP", ["1:6950"] = "CAMWOW US5 Realm 8 PvP" },
        prices = {
            ["eu-pvp-Alliance"] = { items = { [10940] = { p = 100 }, [42] = { p = 400 } },
                versions = { [42] = { { name = "Gear of Strength", p = 500 }, { name = "Gear of Spirit", p = 400 } } } },
            ["eu-pvp-Horde"] = { items = { [10940] = { p = 123 } } },
            ["us-pvp-Alliance"] = { items = { [10940] = { p = 999 } } },
        },
    },
}, {__index = _G})
env.wipe = function(values) for key in pairs(values) do values[key] = nil end end

local ns = {}
local function LoadModule(key)
    local chunk = assert(loadstring(AddonModules[key], "@" .. key .. ".lua"))
    setfenv(chunk, env)
    chunk("Sintezza_Disenchant", ns)
end
for _, key in ipairs({"Locales", "PriceProviders", "Mastercraft", "ForeverDisenchantData", "EraReference", "Prediction"}) do
    LoadModule(key)
end

local prices, material = ns.Prices, "item:10940"
local function Price(expected, expectedSource, link)
    local quote, source = prices.GetValue(link or material)
    Check(quote == expected and source == expectedSource, "market source or value did not match")
end
Check(prices.SetSource(nil) == "auto" and prices.SetSource("unknown") == "auto", "old and invalid profile choices use auto")
Price(300, "tsm")
prices.SetSource("auctionator")
Price(200, "auctionator")
prices.SetSource("mastercraft")
Price(100, "mastercraft")
Price(500, "mastercraft", "|Hitem:42|h[Gear of Strength]|h")
Price(nil, nil, "|Hitem:42|h[Gear of Luck]|h")
Price(nil, nil, "item:404")
Price(nil, nil, secret)
faction = "Horde"
prices.ClearCache()
Price(123, "mastercraft")
faction, realm = "Alliance", ""
prices.ClearCache()
Price(100, "mastercraft")
region = 1
prices.ClearCache()
Price(999, "mastercraft")
region, realm = 3, "Unknown realm"
prices.ClearCache()
Price(nil, nil)
realm = "CAMWOW EU5 Realm 8 PvP"

local data = env.MastercraftDB
local serverMap = data.serverBySid
data.serverBySid = nil
data.chars = { [playerGUID] = { realm = realm } }
realm = ""
prices.ClearCache()
Price(100, "mastercraft")
region = 1
prices.ClearCache()
Price(nil, nil)
region, realm = 3, "CAMWOW EU5 Realm 8 PvP"
data.serverBySid = serverMap

local entry = data.prices["eu-pvp-Alliance"].items[10940]
entry.gone = true
prices.ClearCache()
Price(nil, nil)
entry.gone, entry.p = nil, secret
prices.ClearCache()
Price(nil, nil)
entry.p, data.pricesUnitFixed = 100, false
prices.ClearCache()
Price(nil, nil)
data.pricesUnitFixed, addonLoaded = true, false
prices.ClearCache()
Check(not prices.HasAnySource(), "an unavailable explicit source does not silently switch providers")
Price(nil, nil)
prices.SetSource("auto")
Price(300, "tsm")
tsmQuote = nil
prices.ClearCache()
Price(200, "auctionator")
addonLoaded, auctionatorQuote = true, nil
prices.ClearCache()
Price(100, "mastercraft")
entry.p, now = 170, now + 61
Price(170, "mastercraft")

local reference = ns.EraReference
local function Material(estimate, id)
    for _, mat in ipairs(estimate.mats) do if mat.id == id then return mat end end
end
local armor = reference.Lookup(2, "A", 16)
local dust = Material(armor, 10940)
Check(armor.communitySamples == 106 and dust.chance == 75 / 106 and dust.avgQty == 190 / 75,
    "Forever prior uses public counts and observed quantities")
Check(reference.Lookup(2, "A", 45).communitySamples == 29 and not reference.Lookup(2, "A", 46).communitySamples,
    "the public sample stops at the actual band boundary")
Check(reference.Lookup(3, "A", 58).communitySamples == nil, "uncovered rarity uses the Era estimate")
for _, level in ipairs({21, 25, 26, 30}) do
    local weapon = reference.Lookup(2, "W", level)
    Check(Material(weapon, 10939) and not Material(weapon, 10998) and not Material(weapon, 11082),
        "Forever weapon fallback uses the documented magic essence")
end
build = "1.15.9"
Check(Material(reference.Lookup(2, "W", 25), 10998) ~= nil, "Era keeps its own essence")
Check(not reference.Lookup(2, "A", 16).communitySamples, "Era has no Forever observations")
build = "12.0.0"
Check(reference.Lookup(2, "A", 16) == nil, "unrelated clients use neither reference")

build = "1.60.1"
ns.Learn = {
    Classify = function(item) return item end,
    GetObserved = function()
        return {n = 2, mats = {{id = 10940, chance = 1, avgQty = 3, minQty = 3, maxQty = 3}}}
    end,
}
local estimate = ns.Prediction.Estimate({ quality = 2, kind = "A", ilvl = 16, link = "item:42" })
dust = Material(estimate, 10940)
Check(estimate.communitySamples == 106 and estimate.n == 2 and not estimate.foreverAssumption,
    "player observations remain separate from the community sample count")
Check(math.abs(dust.chance - 77 / 108) < 1e-12 and math.abs(dust.avgQty - 196 / 77) < 1e-12,
    "prediction combines the community and local drops and quantities")
Check(dust.price == 170 and estimate.sell == 380, "selected market prices reach the preview and net sale estimate")

local missingPrice = { n = 1, missing = 1, mats = { { id = 11177, chance = 1, minQty = 1, maxQty = 1 } } }
local function PriceMessage() return ns.Prediction.BuildLines(missingPrice)[2].text end
Check(PriceMessage() == "No market prices for these materials.", "automatic pricing uses provider-neutral guidance")
prices.SetSource("mastercraft")
Check(PriceMessage() == "Mastercraft has no prices for these materials.", "missing quotes name Mastercraft")
addonLoaded = false
Check(PriceMessage() == "Mastercraft (unavailable)", "missing addon is distinct from missing prices")
locale, addonLoaded = "ruRU", true
LoadModule("Locales")
Check(PriceMessage() == "В Mastercraft нет цен на эти материалы.", "Russian guidance names Mastercraft")
prices.SetSource("auctionator")
Check(PriceMessage() == "В Auctionator нет цен на эти материалы.", "Russian guidance follows the selected provider")

local tip = { lines = {}, hooks = {} }
local postCall
function tip:GetOwner() return self.owner end
function tip:SetOwner(owner) self.owner = owner end
function tip:HookScript(name, callback) self.hooks[name] = callback end
function tip:AddLine(left) self.lines[#self.lines + 1] = {left} end
function tip:AddDoubleLine(left, right) self.lines[#self.lines + 1] = {left, right} end
function tip:RefreshData()
    self.lines = {}
    self.hooks.OnTooltipCleared(self)
    postCall(self)
end
function tip:SetBagItem() self:RefreshData() end
env.GameTooltip = tip
env.Enum = {TooltipDataType = {Item = 0}}
env.TooltipDataProcessor = {AddTooltipPostCall = function(_, callback) postCall = callback end}
env.C_CurrencyInfo = {GetCoinTextureString = function() error("currency formatting not available") end}
ns.Learn.GetObserved = function() end
prices.SetSource("mastercraft")
data.prices["eu-pvp-Alliance"].items[11139] = {p = 10000}
LoadModule("ExternalTooltips")
ns.ExternalTooltips.Init({externalItemTooltips = false})
local owner, gear = {}, {quality = 3, kind = "A", ilvl = 38, link = "item:276898", bag = 0, slot = 1}
ns.ExternalTooltips.SetOwnedBagItem(owner, gear, "ANCHOR_RIGHT", true)
local function CurrencyLine()
    for _, line in ipairs(tip.lines) do
        if line[2] == "9500 c" then return line[1] end
    end
end
Check(CurrencyLine() == "Оценка распыления после комиссии 5%", "a priced queue tooltip uses the fallback money text")
local lineCount = #tip.lines
postCall(tip)
Check(#tip.lines == lineCount, "multiple item callbacks do not duplicate the owned tooltip")
tip:RefreshData()
Check(#tip.lines == lineCount and CurrencyLine(), "a rebuilt item tooltip restores the expected material value")
ns.ExternalTooltips.SetOwnedBagItem(owner, gear, "ANCHOR_RIGHT", false)
Check(#tip.lines == 0, "disabling the preview keeps the standard item tooltip")

return assertions
