# SuQing's Freshness Lunchbox

In Sandbox, choose Default or Simple under Crafting recipe. Simple skips only the pocket watch for both routes. Reload your save after switching. Supports the attachment guard in Container Upgrades 1.1.0-rc.2. `SuQingFreshnessLunchbox.RecipeMode`

### Default recipe
Smells good—dig in! A portable food container that gradually restores freshness. Carry it in either hand or keep it in a bag, furniture, vehicle or loaded ground storage. No batteries or power are needed. Eligible food restores together.

## Craft and use

- Use the native crafting category “SuQing's Freshness Lunchbox.” Both recipes make the same container.
- Convert: 1 empty vanilla lunchbox + 1 pocket watch + 1 digital watch + 1 classic wristwatch + 2 electric wires.
- Build: 2 small metal sheets + one each of those three watch families + 2 electric wires.
- Both need a screwdriver, which is kept. The source lunchbox must be empty, out of both hands, unfavorited and free of upgrade/refrigeration records. The three watches must be distinct items.
- Place food directly inside; right-click for the switch and status. Loaded positions work normally. Unloaded game time is credited only with verifiable original food, box and enabled-session records. Real time outside the game never counts.


## Defaults and sandbox settings
Capacity 4, weight 1.0, weight reduction 50%. Separate settings: restoration enabled; initial capacity 4 (1–30); restoration time 10 game hours (0.25–1000); rotten-food support enabled. Each 10 credited hours restores one of each food's own complete fresh-life intervals; completion time varies with age. Initial capacity applies once and never overwrites existing boxes or upgrades.

## Compatibility and limits

- No external mod is required. Ordinary Container Upgrades 1.0.3 onward optionally supports this box, without a separate lunchbox compatibility mod. Empty and unhand it before upgrading. This does not add EX or Auto support.
- Only directly stored standard perishable Food is processed. The vanilla item-size limit remains. Burnt food, fertilized eggs and unsupported shelf lives are excluded. Portions, cooking state, poison and contamination are unchanged.
- Already rotten food requires a negative world “Rotten Food Removal” setting; otherwise it is skipped with an explanation. World settings are never changed automatically.
- For 42.21 single-player; multiplayer restoration is not provided. The rc.5 fallback ground outline is a fixed-direction approximation. Rotation, extended placement and Viewpoint visuals require gameplay confirmation.
- Remove food and dispose of custom containers before disabling, then save and exit normally.

Held and ground models are independently derived from vanilla lunchbox assets. Cover and small icons are separately created series artwork.
**Mod ID: SuQingFreshnessLunchbox**

## 0.1.0-rc.8-perf.8 (2026-11-07)

Includes the deployed backpack-bottom attachment, vehicle Set iteration, model-registration and concise-tooltip fixes, retaining rc.8’s0.08 upward adjustment of the regular bottom slot. Uses an existing normal/large/ALICE bedroll or tent slot, shared with its original item, without new slots or a mandatory backpack mod. Attached food access/restoration remain; detach and empty before ordinary upgrades/restoration. Supports exactly audited Coolingperf.1–8, avoiding unrelated lunchbox write scopes for ordinary cold food while preserving protected-food scopes and every hook-identity check.

Offline native model/vehicle-collection, attachment and Cooling combination checks pass; the user reported the rc.7 model displaying. Exact rc.8 fit, animations, Viewpoint, special equipment conversion and complete save/reload still need user acceptance. Lunchbox restoration rules, IDs, save records and selected cover/icon remain; no Java dependency is added. Optional native takeover belongs to the refrigeration base’s separate companion.
