-- Client-only geometry tests in Studio with no player data writes.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient())
local lib=require(game.ReplicatedStorage.RiftSkins.RocketSkins)
local preview=Instance.new("ViewportFrame")
local h=lib.new(preview)
local count=0
local pose=CFrame.new(5,7,9)*CFrame.Angles(.1,.2,.3)
h:move(pose)
for i=1,9 do
    local name,accent,n=lib.info(i)
    for c=1,5 do
        assert(h:equip(i,c))
        local model=h.model
        assert(#model:GetChildren()==n and model.Name==name)
        assert((model:GetPivot().Position-pose.Position).Magnitude<.01)
        for _,p in model:GetChildren() do
            assert(p.Anchored and not p.CanQuery and not p.CanTouch and not p.CanCollide)
        end
        count+=1
    end
end
assert(not h:equip(10,1) and not h:equip(2,0))
h:destroy()
assert(#preview:GetChildren()==0)
preview:Destroy()
return count
