-- Exercise the film renderer without awarding any credit.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient())
local gui=game.Players.LocalPlayer.PlayerGui
assert(not gui:FindFirstChild("RiftVictory"))
local victory=require(game.ReplicatedStorage.RiftVictory)
for _,pair in {{1,true},{1,false},{2,true}} do
    local callback
    local finish=victory.play(gui,{course=pair[1],nextLevelUnlocked=pair[2],reducedMotion=true,
        onFinished=function(reason) callback=reason end})
    task.wait(.25)
    local found=false
    local movie=assert(gui:FindFirstChild("RiftVictory"))
    for _,obj in movie:GetDescendants() do
        if obj:IsA("TextLabel") and obj.Visible and obj.Text=="NEXT LEVEL UNLOCKED" then found=true end
    end
    assert(found==(pair[1]==1 and pair[2]),"Unexpected unlock message")
    finish("cancelled")
    task.wait(.06)
    assert(not movie.Parent and callback=="cancelled")
end
return "Unlock, replay, final course and cleanup passed"
