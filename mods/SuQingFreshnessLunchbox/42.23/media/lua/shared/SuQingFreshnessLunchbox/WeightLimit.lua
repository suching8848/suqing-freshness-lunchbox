-- The limit belongs to the lunchbox script, not to the individual save item.
-- Existing boxes keep their upgraded capacity, contents and sealed batches.
require "SuQingFreshnessLunchbox/Core"
local C=SuQingFreshnessLunchbox
if C.WeightLimit then return C.WeightLimit end
-- Fridge rc.22 uses C.version to identify the seal API. Keep the shared
-- core and runtime byte-identical for existing performance patches.
C.releaseVersion="0.2.0-rc.7"
local W={}
C.WeightLimit=W

local function setting()
    local s=SandboxVars and SandboxVars.SuQingFreshnessLunchbox
    local value=s and s.MaxItemWeight
    if not C.Finite(value) or value<0.1 or value>30 then return 1 end
    return value
end

-- Food.getActualWeight multiplies and divides single-precision hunger.
-- At 1.0, the next float is 1.0000001192092896. Don't round to UI digits.
local function upper(value)
    local base=1
    while value>=base*2 do base=base*2 end
    while value<base do base=base*0.5 end
    local step=base/8388608
    local mantissa=math.floor(value/step+0.5)
    -- Rounding immediately below the next power of two changes the spacing.
    if mantissa==16777216 then return base*2+step*2 end
    return (mantissa+1)*step
end

function W.Apply()
    if not C.SP() then return false end
    local script=getScriptManager():getItem(C.FullType)
    if not script or script:getFullName()~=C.FullType then return false end
    local requested=setting()
    local limit=upper(requested)
    if script:getMaxItemSize()~=limit then
        script:DoParam("MaxItemSize",tostring(limit))
    end
    if script:getMaxItemSize()~=limit then return false end
    W.active=requested
    return true
end

function W.OnStart()
    W.active=nil
    local ok,applied=pcall(W.Apply)
    if ok and applied then
        print("[SuQingFreshnessLunchbox] "..C.releaseVersion.." item weight limit "..tostring(W.active).." (seal API "..C.version..")")
    else
        if C.SP() then print("[SuQingFreshnessLunchbox] item weight limit unavailable, retaining native limit") end
    end
end

-- Total capacity is checked separately, even in an empty capacity-1 box.
-- Retry only a one-float boundary rejection. Never patch food, its hunger
-- or the box capacity. The native scalar overload rechecks space and floor.
local function retry(native,inv,player,incoming,delta)
    if not W.active or incoming==nil then return false end
    local box=inv and inv:getContainingItem()
    if not box or box:getFullType()~=C.FullType or not C.SP()
        or not C.Batch or C.Batch.IsLockedContainer(inv) then return false end
    local parent=box:getContainer()
    if parent and parent:getVehiclePart() then return false end
    local weight
    if type(incoming)=="number" then
        weight=incoming
    elseif incoming and instanceof(incoming,"Food") and delta==nil then
        if not inv:isItemAllowed(incoming) then return false end
        local owner=box:getEquipParent()
        if owner and (not owner:getInventory() or not owner:getInventory():contains(incoming)) then
            return false
        end
        weight=incoming:getUnequippedWeight()
    else return false end
    if not C.Finite(weight) or weight<=0 or weight>box:getMaxItemSize() then return false end
    local remaining=inv:getEffectiveCapacity(player)-ItemContainer.floatingPointCorrection(inv:getCapacityWeight())
    if not C.Finite(remaining) or remaining<=0 or weight<=remaining or weight>upper(remaining) then return false end
    return native(inv,player,remaining,delta or weight)
end

-- Install at shared-load time only under the stock Java overload. Other
-- container mods can then wrap it normally. Never replace an existing Lua
-- policy or rebind on world start. Return successful checks unchanged.
local meta=__classmetatables and ItemContainer and __classmetatables[ItemContainer.class]
local idx=meta and meta.__index
local native=idx and idx.hasRoomFor
if C.SP() and type(native)=="function" and tostring(native):match("^function 0x%-?%x+$") then
    W.room=function(inv,...)
        if native(inv,...) then return true end
        return retry(native,inv,...)
    end
    idx.hasRoomFor=W.room
end
if Events and Events.OnGameStart then Events.OnGameStart.Add(W.OnStart) end
return W
