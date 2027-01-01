-- Client command bar, fresh Studio Play only. Uses the practice picker and
-- client-only presentation attributes. No flight physics, persistence or awards.
assert(game.RunService:IsStudio() and game.RunService:IsClient())
local pl=game.Players.LocalPlayer
local rs=game.ReplicatedStorage
local gui=pl.PlayerGui
assert(rs:FindFirstChild("StudioStage") and pl:GetAttribute("InLobby"))
assert(not game.GuiService.ReducedMotionEnabled,"Run this check with normal motion")
local results={}
for id=1,2 do
    for _,stage in {2,5,10,15,20} do
        rs.StudioStage:FireServer(stage,nil,id)
        task.wait(.36)
        local flight=stage%5==0
        local n=flight and "FlightEscape" or "CheckpointBurst"
        assert(pl:GetAttribute("Stage")==stage)
        assert(not workspace:FindFirstChild(n),"Test jump triggered burst")
        pl:SetAttribute("Stage",stage+1)
        task.wait(.12)
        local fx=workspace:FindFirstChild(n)
        assert(fx,n.." missing at "..stage)
        local count=0
        for _,p in fx:GetDescendants() do
            if p:IsA("BasePart") then
                count+=1
                assert(not (p.CanCollide or p.CanQuery or p.CanTouch) and p.Anchored)
            end
        end
        assert(count>=30)
        assert(not flight or fx:FindFirstChild("Void hood"))
        assert(pl.Character.Humanoid.WalkSpeed==20)
        table.insert(results,{id,stage,count})
        task.wait(flight and 1.24 or .64)
        assert(not fx.Parent and workspace:FindFirstChild("CheckpointVeil"))
        pl:SetAttribute("Status","Respawning")
        task.wait(.05)
        pl:SetAttribute("Status","Running")
        task.wait(.08)
        assert(not workspace:FindFirstChild(n),"Respawn triggered burst")
    end
end
for id=1,2 do
    rs.StudioStage:FireServer(25,nil,id)
    task.wait(.5)
    assert(pl:GetAttribute("Stage")==25 and pl:GetAttribute("Practice"))
    pl:SetAttribute("Status","Escaped")
    task.wait(.38)
    local movie=assert(gui:FindFirstChild("LastDeparture"))
    local badge=(id==1 and "CYBER OBBY" or "SOLAR FORGE").."   /   25 OF 25"
    local found=false
    for _,label in movie:GetChildren() do
        if label:IsA("TextLabel") and label.Text==badge then found=true end
    end
    assert(found)
    task.wait(5.9)
    assert(not movie.Parent and not pl:GetAttribute("FerryFilm"))
    pl:SetAttribute("Status","Running")
end
rs.Action:FireServer("LeaveLevel")
return results
