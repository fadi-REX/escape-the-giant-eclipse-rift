-- Client command bar in fresh Studio play. Presentation-only seeks, no server results.
-- For actual collision and steering use FlightRoutes on the server and FlightSync on client.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient())
local p=game.Players.LocalPlayer
local rules=require(game.ReplicatedStorage.RiftFlight)
assert(p:GetAttribute("InLobby") and not p:GetAttribute("FerryFilm"))
local old={p:GetAttribute("CourseId"),p:GetAttribute("Stage"),p:GetAttribute("EquippedRocket")}
local report={}
local function check()
    for id,set in {rules,rules.Forge} do
        for stage=5,25,5 do
            local F=set[stage]
            p:SetAttribute("CourseId",id)
            p:SetAttribute("Stage",stage)
            p:SetAttribute("EquippedRocket",stage==25 and 9 or 1)
            p:SetAttribute("FlightRelay",false)
            p:SetAttribute("FlightStart",workspace:GetServerTimeNow()+1)
            task.wait(.2)
            local scene=assert(workspace:FindFirstChild("RiftTunnel"),"Tunnel missing")
            local ship=assert(scene:FindFirstChild(stage==25 and "Seraph" or "Sparrow"),"Skin missing")
            for _,part in ship:GetChildren() do
                assert(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery)
            end
            local peak=0
            local seen=0
            for _,w in F.waves do
                p:SetAttribute("FlightStart",workspace:GetServerTimeNow()-w.time+.17)
                for _=1,3 do run.RenderStepped:Wait() end
                local count=0
                for _,obj in scene:GetChildren() do
                    local rim=obj:FindFirstChild("Danger")
                    if rim and math.abs(rim.Position.Z+1920+w.d)<.1 then count+=1 end
                end
                assert(count==#w.parts,("Missing visual %d/%d @ %.3f (%d/%d)"):format(id,stage,w.time,count,#w.parts))
                peak=math.max(peak,#scene:GetDescendants())
                seen+=1
            end
            p:SetAttribute("FlightRelay",true)
            p:SetAttribute("FlightStart",workspace:GetServerTimeNow()+.8)
            task.wait(.58)
            assert(math.abs(ship:GetPivot().Position.Z+1920+F.relay)<.1,"Relay restart mismatch")
            assert(scene:GetAttribute("MissingWaves")==0 and scene:GetAttribute("PeakWaveSlots")<=3)
            table.insert(report,{id,stage,seen,peak,scene:GetAttribute("ReusedWaves")})
            p:SetAttribute("FlightStart",nil)
            task.wait(.08)
            assert(not scene.Parent and not ship.Parent)
        end
    end
end
local ok,msg=pcall(check)
p:SetAttribute("FlightStart",nil)
p:SetAttribute("FlightRelay",nil)
p:SetAttribute("CourseId",old[1])
p:SetAttribute("Stage",old[2])
p:SetAttribute("EquippedRocket",old[3])
assert(ok,msg)
return report
