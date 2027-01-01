-- Studio playtest only. Run on the Server in the Command Bar. No player or save data required.
-- Exercise the actual flight module with bounded steering at 60 Hz. Each pair is
-- a steering goal (lateral position, height), never a teleport.
local rules=require(game.ReplicatedStorage.RiftFlight)
-- Check the whole legal cross-section, including boundaries, from both starts.
-- Jump over empty space to reject blocked cells cheaply. Confirm every
-- surviving candidate with continuous, server-side collision integration.
local function coastScan(F)
    local halves={{},{}}
    for _,g in F.gates do table.insert(halves[g[1]<F.relay and 1 or 2],g[1]) end
    for _,w in F.waves do table.insert(halves[w.d<F.relay and 1 or 2],w.d) end
    local results={}
    for half,marks in halves do
        local resume=half==2
        local stop=resume and F.duration or F.relayTime
        local stationary=F.new(100,resume)
        local samples={}
        for _,d in marks do
            table.insert(samples,{d-.05,100+F.timeAt(d+.05)-stationary.offset})
        end
        local function survives(x,y)
            stationary.z,stationary.y=x,y
            for _,sample in samples do
                stationary.x=sample[1]
                if F.advance(stationary,sample[2])=="crash" then return false end
            end
            stationary.x=resume and F.relay or 0
            return F.advance(stationary,100+stop-stationary.offset)~="crash"
        end
        local count,example=0,nil
        for ix=-34,34 do
            for iy=2,58 do
                if survives(ix/2,iy/2) then
                    count+=1
                    example=example or {ix/2,iy/2}
                end
            end
            if ix%16==0 or count>0 then task.wait() end
        end
        table.insert(results,{count=count,example=example})
    end
    return results
end
local unsafe={}
local checked=0
for name,set in {Cyber=rules,Forge=rules.Forge} do
    for stage,F in set do
        if type(stage)~="number" then continue end
        checked+=1
        for half,result in coastScan(F) do
            if result.count>0 then
                table.insert(unsafe,string.format("%s %d half %d: %d coast positions including (%g,%g)",name,stage,half,result.count,table.unpack(result.example)))
            end
        end
    end
end
assert(checked>0,"No flight stages discovered")
assert(#unsafe==0,table.concat(unsafe," | "))

-- Reproduce the original one-drag shortcut from the Turbine Shaft relay.
local turbine=rules.Forge[15]
for _,hz in {20,30,60} do
    for _,x in {-16,16} do
        for _,y in {5,25} do
            local f=turbine.new(100,true)
            local hold=math.floor(1.25*hz+.5)
            f.input=Vector2.new(x/19,(y-15)/18)*(hz/hold)
            assert(f.input.Magnitude<=1)
            local state
            for tick=1,(turbine.duration-turbine.relayTime)*hz+1 do
                if tick>hold then f.input=Vector2.zero end
                state=turbine.advance(f,100+tick/hz)
                if state then break end
            end
            assert(state=="crash","Turbine Shaft corner shortcut at "..hz.." Hz")
        end
    end
end

local routes={
[25]={{0,15},{0,15},{9,15},{10,15},{0,22},{0,24},{-7,19},{-7,7},{0,15},{0,15},{0,22},{9,22},{10,22},{10,15},{3,7},{0,15},{-9,15},{-12,14},{-10,11},{-8,7},{0,15},{9,15},{8,20},{8,22},{2,22},{-10,22},{-7,8},{-11,15},{0,15},{0,15},{9,15},{12,16},{9,22},{7,22},{-6,18},{0,7},{3,8},{0,15},{0,24},{0,15},{-9,15},{-11,15},{-7,8}},
[5]={{8,15},{8,20},{4,10}},
[10]={{-9,15},{0,23},{9,17},{4,12},{-6,7},{-10,15}},
[15]={{0,8},{-8,8},{1,12},{-7,8},{-7,8},{-10,22},{9,22},{9,22},{8,8},{7,8}},
[20]={{9,15},{9,15},{9,22},{9,22},{-9,22},{-1,22},{4,20},{7,21},{5,7},{0,10},{-9,15},{-8,8},{-7,9},{-9,8},{-10,8},{-2,7},{4,14},{-10,14},{-10,22},{0,22},{7,22},{9,10},{-4,8},{-10,9},{-8,8},{-6,17},{7,22},{7,8}}
}
local function verify(set,forge,hz)
local outcomes={}
for stage,F in set do
 if type(stage)~="number" then continue end
 local route=routes[stage]
 assert(forge or route,"Missing steering goals for Cyber "..stage)
 if forge then
    assert(rules[stage] and F.forge and #F.gates==0 and F.title~=rules[stage].title)
    assert(F.duration>rules[stage].duration and F.waves[1].time<F.relayTime)
    assert(#F.waves>#rules[stage].waves+#rules[stage].gates)
    assert(F.advance(F.new(100,false),100+F.duration)=="crash","Idle ship passed "..stage)
 end
 for index,w in F.waves do
    assert(#w.parts>0,"Empty wave "..stage.." / "..index)
 end
 local function test(resume)
    assert(forge or #route==#F.waves, "Update wave goals for stage "..stage)
    local f=F.new(100,resume)
    local markers={}
    if not forge and not resume then
        for i,g in F.gates do table.insert(markers,{F.timeAt(g[1]),g[4],g[2],"gate"..i}) end
        table.insert(markers,{F.relayTime,0,15,"relay"})
    end
    for i,w in F.waves do
        if w.time<f.offset then continue end
        if forge then
            local lane=w.lane-1
            table.insert(markers,{w.time,(lane%3-1)*8,22-math.floor(lane/3)*7,i..w.name})
        else
            table.insert(markers,{w.time,route[i][1],route[i][2],i..w.name})
        end
    end
    local j=1
    for tick=0,(F.duration-f.offset)*hz+2 do
        local t=tick/hz+f.offset
        local goal=markers[j]
        if goal and t>goal[1]+.12 then j+=1 goal=markers[j] end
        if goal then
            local steer=Vector2.new((goal[2]-f.z-f.u/9)/19,(goal[3]-f.y-f.v/9)/18)*16
            f.input=steer.Magnitude>1 and steer.Unit or steer
        else f.input=Vector2.zero end
        local predicted=table.clone(f)
        F.advance(predicted,100+tick/hz,true)
        local result=F.advance(f,100+tick/hz)
        for _,field in {"x","y","z","u","v"} do
            assert(math.abs(predicted[field]-f[field])<1e-6,"Prediction mismatch "..stage.." "..field)
        end
        if result then return {result,goal and goal[4] or "exit",math.round(f.z),math.round(f.y),t} end
    end
 end
 outcomes[stage]={full=test(false),retry=test(true)}
 -- A delayed frame should match smaller steps with the same held input.
 for _,resume in {false,true} do
    local burst=F.new(100,resume)
    burst.input=Vector2.new(-.38,.26)
    local smooth=table.clone(burst)
    F.advance(burst,101.5,true)
    for tick=1,90 do F.advance(smooth,100+tick/60,true) end
    for _,field in {"x","y","z","u","v"} do
        assert(math.abs(burst[field]-smooth[field])<1e-6,"Stall recovery mismatch "..stage.." "..field)
    end
 end
end
for stage,pair in outcomes do
    for start,result in pair do
        assert(result[1]=="clear",string.format("Stage %d %s failed at %s",stage,start,result[2]))
    end
end
return outcomes
end
return {scanned=checked,Cyber=verify(rules,false,60),Cyber20=verify(rules,false,20),Forge=verify(rules.Forge,true,60),Forge20=verify(rules.Forge,true,20)}
