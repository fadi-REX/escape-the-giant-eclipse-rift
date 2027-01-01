-- Studio Play, Server command bar. Read-only. No production data.
assert(game:GetService("RunService"):IsStudio())
local modules=game.ServerScriptService.Bellwater
local plaza=require(modules.CyberLobby)
local stages=require(modules.Stages)
local map=workspace:WaitForChild("BellwaterFork")
local lobby=workspace:WaitForChild("CyberLobby")
local min=math.huge
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={lobby}
for i=1,100 do
    local pos=plaza.spawn(i)
    assert(plaza.contains(pos),"Slot outside plaza")
    local hit=workspace:Raycast(pos+Vector3.new(0,12,0),Vector3.new(0,-18,0),filter)
    assert(hit and hit.Instance==lobby.LobbyDeck,"Blocked arrival "..i)
    for j=1,i-1 do min=math.min(min,(pos-plaza.spawn(j)).Magnitude) end
end
assert(min>=7)
local plazaGroup=workspace:WaitForChild("RiftPartyPlaza",5)
assert(plazaGroup and #plazaGroup:GetChildren()==5)
for i=1,5 do
    local bay=plazaGroup["Bay0"..i]
    assert(plaza.contains(bay.Floor.Position) and bay.Floor.Size==Vector3.new(22,.065,16))
    assert(bay.GroupBoard:FindFirstChildOfClass("SurfaceGui"))
    for j=1,100 do
        local v=bay.Floor.CFrame:PointToObjectSpace(plaza.spawn(j))
        assert(math.abs(v.X)>11 or math.abs(v.Z)>8)
    end
end
assert(not lobby:FindFirstChildWhichIsA("ProximityPrompt",true))
for id,course in {map.SkylineCourse,map.ForgeCourse} do
    assert(#course:GetChildren()==25)
    local prefix=id==1 and "Checkpoint" or "ForgeCheckpoint"
    local route=id==1 and stages or stages.Forge
    assert(#route==25)
    local portals={}
    for _,p in map:GetChildren() do
        if p.Name=="Launch" and p:GetAttribute("CourseId")==id then
            local index=p:GetAttribute("FlightStage")
            assert(index%5==0 and not portals[index])
            portals[index]=p
        end
    end
    for i=1,25 do
        local group=course:FindFirstChild(string.format("Stage%02d",i))
        local deck=map[prefix..i]
        assert(group and #group:GetChildren()>0 and deck.CanCollide)
        assert(deck.Position.Z==-(id-1)*3264-(i-1)*96-5)
        if i%5==0 then
            assert(portals[i] and portals[i].Position.Z==deck.Position.Z-(i==25 and 18 or 90))
        end
    end
end
return {slots=100,bays=5,minSpacing=min,checkpoints=50,portals=10}
