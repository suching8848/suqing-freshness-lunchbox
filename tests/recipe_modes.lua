local C,F=SuQingFreshnessLunchbox,SuQingFreshnessLunchbox.Crafting
local checks,cases=0,0
local function check(v,label)checks=checks+1;assert(v,label)end
local function eq(a,b,label)checks=checks+1;assert(a==b,(label or 'equal')..': '..tostring(a)..' ~= '..tostring(b))end
local function case(name,fn)cases=cases+1;local ok,why=pcall(fn);assert(ok,name..': '..tostring(why))end
C.Runtime={ready=true,operational=true,Register=function()return true end,Toggle=function(box)local s=C.BoxState(box);s.on=not s.on;return true end}
local function prepare(mode,digital,classic)
    mode=mode or 'lunchbox'
    local a=actor();local materials={};local source
    local function add(id,kind)local v=item(id,kind);a.inventory:AddItem(v);materials[#materials+1]=v;return v end
    if mode=='lunchbox' then source=add('Base.Lunchbox','InventoryContainer')
    else add('Base.SmallSheetMetal');add('Base.SmallSheetMetal') end
    add(digital or 'Base.WristWatch_Left_DigitalBlack')
    add('Base.Pocketwatch');add(classic or 'Base.WristWatch_Right_ClassicGold')
    add('Base.ElectricWire');add('Base.ElectricWire')
    local tool=add('Base.Screwdriver');tool.screwdriver=true;tool.favorite=true
    local recipe={getScriptObjectFullType=function()return 'SuQingFreshnessLunchbox.MakeFreshnessLunchboxFrom'..(mode=='metal' and 'Metal' or 'Lunchbox')end}
    local data={inputs=list(materials),created=list(),consumed=list(),paid=0,performed=0}
    function data:getRecipe()return recipe end
    function data:getAllInputItems()return self.inputs end
    function data:getAllCreatedItems()return self.created end
    function data:getAllConsumedItems()return self.consumed end
    function data:luaCallOnCreate(character)F.OnCreate(self,character)end
    function data:processDestroyAndUsedItems(character)
        self.paid=self.paid+1
        for _,v in ipairs(materials)do if v~=tool then a.inventory:Remove(v);self.consumed:add(v)end end
    end
    local logic={getRecipeData=function()return data end,performCurrentRecipe=function()
        data.performed=data.performed+1
        if data.nativeFailure then return false end
        local out=item(C.FullType,'InventoryContainer');out.condition=source and source.condition or 10
        data.created:add(out);return true
    end,getCreatedOutputItems=function(_,outputs)for _,v in ipairs(data.created.values)do outputs:add(v)end end}
    local action=setmetatable({character=a,logic=logic,craftRecipe=recipe},{__index=ISHandcraftAction})
    return a,source,materials,tool,data,action
end
local recipes={}
local function native(id)
    local pocket={getItems=function()return list({'Base.Pocketwatch'})end,getAmount=function()return 1 end,isDestroy=function()return true end}
    local src,watch,classic,wire,tool,out={},{},{},{},{},{}
    local inputs=list({src,watch,pocket,classic,wire,tool})
    local lines=list({src,watch,pocket,classic,wire,tool,out})
    return {getScriptObjectFullType=function()return id end,getInputs=function()return inputs end,
        getIoLines=function()return lines end,watch=pocket,tool=tool,out=out}
end
for id in pairs(F.recipeModes) do recipes[id]=native(id) end
function getScriptManager()return {getCraftRecipe=function(_,id)return recipes[id]end}end
local function shape(simple)
    for id,r in pairs(recipes) do
        eq(r:getInputs():size(),simple and 5 or 6,id)
        eq(r:getIoLines():size(),simple and 6 or 7)
        eq(r:getInputs():contains(r.watch),not simple)
        eq(r:getIoLines():contains(r.watch),not simple)
        eq(r:getInputs():get(simple and 4 or 5),r.tool)
        eq(r:getIoLines():get(simple and 5 or 6),r.out)
    end
end
local function switch(value)
    SandboxVars.SuQingFreshnessLunchbox.RecipeMode=value
    emit('OnGameStart')
end
local function drop(items,what)
    for i,v in ipairs(items) do
        if v:getFullType()==what then table.remove(items,i);return v end
    end
end
for _,mode in ipairs({'lunchbox','metal'}) do
    case(mode..' both sandbox modes',function()
        switch(nil);shape(false)
        local a,_,items,tool,data,action=prepare(mode)
        local watch=drop(items,'Base.Pocketwatch')
        check(not F.Preflight(data,a));ISHandcraftAction.performRecipe(action);eq(data.paid,0)
        switch(2);shape(true);switch(2);shape(true)
        check(F.Preflight(data,a));ISHandcraftAction.performRecipe(action)
        eq(data.paid,1);eq(data.created:size(),1)
        eq(data.consumed:size(),mode=='metal' and 6 or 5)
        eq(data.created:get(0):getModData()['Base.Pocketwatch'],nil)
        check(a.inventory:getItems():contains(watch));check(a.inventory:getItems():contains(tool))
        a,_,items,tool,data,action=prepare(mode)
        check(not F.Preflight(data,a));ISHandcraftAction.performRecipe(action);eq(data.paid,0)
        drop(items,'Base.Pocketwatch')
        items[2].favorite=true;check(not F.Preflight(data,a));items[2].favorite=false
        check(F.Preflight(data,a));switch(1);shape(false)
        ISHandcraftAction.performRecipe(action);eq(data.paid,0)
        for _,id in ipairs({'Base.WristWatch_Left_DigitalBlack','Base.WristWatch_Right_ClassicGold','Base.ElectricWire','Base.Screwdriver'}) do
            switch(2)
            a,_,items,tool,data,action=prepare(mode);drop(items,'Base.Pocketwatch');drop(items,id)
            check(not F.Preflight(data,a));ISHandcraftAction.performRecipe(action);eq(data.paid,0)
        end
        switch('2');shape(true);switch(42);shape(false)
        a,_,items,tool,data,action=prepare(mode);check(F.Preflight(data,a))
        ISHandcraftAction.performRecipe(action);eq(data.paid,1);eq(data.created:get(0):getModData()['Base.Pocketwatch'],1)
    end)
end
case('rollback and server guard',function()
    for _,r in pairs(recipes) do r:getIoLines().failAdd=true;break end
    switch(2);shape(false);check(not F.simpleRecipe)
    local sp=C.SP;C.SP=function()return false end;switch(2);shape(false);C.SP=sp
    switch(2);shape(true);switch(nil);shape(false)
end)
return 'SANDBOX_RECIPE cases='..cases..' assertions='..checks..' failures=0'
