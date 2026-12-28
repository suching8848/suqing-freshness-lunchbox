-- Run with integration_bootstrap.lua, Core.lua, Batch.lua and WeightLimit.lua.
local C=SuQingFreshnessLunchbox
local W=C.WeightLimit
assert(C.version=="0.2.0-rc.6" and C.releaseVersion=="0.2.0-rc.7")
local target={value=1,writes=0}
function target:getFullName() return C.FullType end
function target:getMaxItemSize() return self.value end
function target:DoParam(key,value)
    assert(key=="MaxItemSize")
    self.value=assert(tonumber(value))
    self.writes=self.writes+1
end
function getScriptManager()
    return {getItem=function(_,name) assert(name==C.FullType) return target end}
end
local old={BaseCapacity=7,AllowRotten=false,RecipeMode=2,BatchHours=0.25}
SandboxVars={SuQingFreshnessLunchbox=old}
local function apply(v,expected,bound)
    old.MaxItemWeight=v
    W.OnStart()
    assert(W.active==expected and math.abs(target.value-bound)<1e-12)
    local n=target.writes
    W.OnStart()
    assert(target.writes==n and old.BaseCapacity==7 and old.AllowRotten==false)
    assert(old.BatchHours==0.25 and old.RecipeMode==2 and old.MaxItemWeight==v)
end
apply(nil,1,1+2^-23)
apply(3,3,3+2^-22)
apply(0.1,0.1,0.10000000894069672)
apply(0.25,0.25,0.25+2^-25)
apply(0.5,0.5,0.5+2^-24)
apply(2,2,2+2^-22)
apply(30,30,30+2^-19)
for _,v in ipairs({0,-1,0.09,30.01,"3",false,math.huge}) do apply(v,1,1+2^-23) end
apply(3,3,3+2^-22)
SandboxVars={}
W.OnStart()
assert(W.active==1 and target.value==1+2^-23)
local oldValue=target.value
function target:getFullName() return "Base.Lunchbox" end
SandboxVars.SuQingFreshnessLunchbox={MaxItemWeight=30}
assert(not W.Apply() and target.value==oldValue)
return "Weight limit settings, reload and unrelated scripts OK"
