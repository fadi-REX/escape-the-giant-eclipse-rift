-- Run on the Studio play client while standing in the plaza on a fresh join.
-- The client can retain distant parts after visiting a course, so measure before Play.
local p=game.Players.LocalPlayer
assert(game:GetService("RunService"):IsStudio() and p,"Run in Studio on the client")
assert(workspace.StreamingEnabled and workspace.StreamingTargetRadius==256)
assert(workspace.StreamingIntegrityMode==Enum.StreamingIntegrityMode.PauseOutsideLoadedArea)
assert(p:GetAttribute("Status")=="Staging" and not p:GetAttribute("RaceId"),"Use a fresh join")
local lobby=workspace:WaitForChild("CyberLobby",10)
local map=workspace:WaitForChild("BellwaterFork",10)
assert(lobby and map and lobby:WaitForChild("LobbyDeck",10),"Missing arrival deck")
assert(p.PlayerGui:WaitForChild("GiantHUD",10):WaitForChild("Action",10).Visible)
local function parts(parent)
    local count=0
    for _,obj in parent:GetDescendants() do
        if obj:IsA("BasePart") then count+=1 end
    end
    return count
end
local cyber=parts(map:WaitForChild("SkylineCourse",10))
local forge=parts(map:WaitForChild("ForgeCourse",10))
assert(cyber==0 and forge==0,"Course geometry arrived before course selection")
assert(not p.GameplayPaused and p.Character.Humanoid.FloorMaterial~=Enum.Material.Air)
return {lobby=parts(lobby),map=parts(map),cyber=cyber,forge=forge}
