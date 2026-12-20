function getScriptManager()
    return {getCraftRecipe=function(_,id) return registered[id] end}
end
local F=SuQingFreshnessLunchbox.Crafting
local tests=0
for _,mode in ipairs({1,2,2,1,2,1}) do
    SandboxVars.SuQingFreshnessLunchbox.RecipeMode=mode
    assert(F.ApplyRecipeMode(), 'apply failed')
    for id,r in pairs(registered) do
        local n=mode==2 and 5 or 6
        assert(r:getInputCount()==n and r:getInputs():size()==n,id)
        assert(r:getIoLines():size()==n+1,id)
        assert(r:getInputs():get(n-1):isKeep(),id)
        for i=0,n-1 do assert(r:getIndexForIO(r:getInputs():get(i))==i,id) end
        assert(r:getOutputCount()==1,id)
        tests=tests+1
    end
end
assert(tests==12)
return 'real recipe transitions='..tests
