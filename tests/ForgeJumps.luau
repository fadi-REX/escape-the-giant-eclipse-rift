-- Run on the Studio play server. Static takeoff and landing clearance only.
-- Moving decks are checked at rest. Timing, hazards and the giant require playtesting.
assert(game:GetService("RunService"):IsStudio())
local modules=game.ServerScriptService.Bellwater
local stages=require(modules.Stages).Forge
local course=require(modules.Course)
local sandbox=Instance.new("Folder")
course.new(sandbox,3264)
local forge=sandbox.ForgeCourse
local count,maxGap,types=0,0,{}
for i=1,24 do
    local zone=forge[string.format("Stage%02d",i)]
    local rows,ordered={},{}
    local function add(d,p)
        if not rows[d] then rows[d]={} table.insert(ordered,d) end
        table.insert(rows[d],p)
    end
    local function landing(x,y,w,l)
        return {x=x,y=y,w=w,l=l}
    end
    add(5,landing(0,0,26,12))
    add(101,landing(0,0,26,12))
    for _,p in zone:GetChildren() do
        types[p.Name]=true
        if p.CanCollide then
            local d=-p.Position.Z-3264-(i-1)*96
            add(d,landing(p.Position.X,p.Position.Y+p.Size.Y/2,p.Size.X,p.Size.Z))
            count+=1
        end
    end
    table.sort(ordered)
    assert(#ordered>=8,stages[i][1])
    local last=rows[5]
    for j=2,#ordered do
        local nextRow={}
        local dz=ordered[j]-ordered[j-1]
        for _,b in rows[ordered[j]] do
            local best=math.huge
            for _,a in last do
                local dx=math.max(0,math.abs(b.x-a.x)-(a.w+b.w)/2)
                local z=math.max(0,dz-(a.l+b.l)/2)
                local range=20*(50+math.sqrt(2500-2*workspace.Gravity*(b.y-a.y)))/workspace.Gravity
                local gap=math.sqrt(dx*dx+z*z)
                if gap<range-1 then best=math.min(best,gap) end
            end
            if best<math.huge then
                table.insert(nextRow,b)
                maxGap=math.max(maxGap,best)
            end
        end
        assert(#nextRow>0,stages[i][1].." has no reachable landing at row "..j)
        last=nextRow
    end
end
assert(types.Hammer and types.Fuse and types.Lava and types.Laser and types.Flow)
assert(forge.Stage25:FindFirstChild("Runway"))
sandbox:Destroy()
return {stages=25,landings=count,largestGap=maxGap}
