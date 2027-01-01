-- Run in Studio. Repeat the same Stage 15 turns with fixed network schedules.
-- The recorded phone FPS and ping are unknown. These are synthetic inputs.
local F=require(game.ReplicatedStorage.RiftFlight)[15]
local function replay(hz,delay,old)
    local pilot=F.new(100,false)
    local f,server=F.new(100,false),F.new(100,false)
    local incoming,outgoing={},{}
    local nextSync,lastSend,previous=0,-1,-1
    local maxKick,sumKick,maxError,totalError,gate=0,0,0,0,1
    local steps=12*hz
    for i=1,steps do
        local t=i/hz
        local now=100+t
        local g=F.gates[gate]
        if t>F.timeAt(g[1])+.11 then gate+=1 g=F.gates[gate] end
        local cmd=Vector2.new((g[4]-pilot.z-pilot.u/9)/19,(g[2]-pilot.y-pilot.v/9)/18)*11
        if cmd.Magnitude>1 then cmd=cmd.Unit end
        pilot.input=cmd
        F.advance(pilot,now,true)
        if t-lastSend>.16 or (t-lastSend>.033 and f.sent~=cmd) then
            f.sent,lastSend=cmd,t
            table.insert(outgoing,{at=t+delay,input=cmd})
        end
        while outgoing[1] and outgoing[1].at<=t do
            server.input=table.remove(outgoing,1).input
        end
        assert(F.advance(server,now)~="crash","hit gate "..gate.." at "..t)
        if t>=nextSync then
            nextSync=t+.08
            local sample=table.clone(server)
            sample.at=t+delay+(delay>0 and (.5+.5*math.sin(27*t))*.04 or 0)
            table.insert(incoming,sample)
        end
        local expected=table.clone(f)
        expected.input=cmd
        F.advance(expected,now,true)
        while incoming[1] and incoming[1].at<=t do
            local s=table.remove(incoming,1)
            if s.x<=previous then continue end
            previous=s.x
            if old then
                s.input=f.input
                F.advance(s,now,true)
                for _,k in {"y","z","v","u"} do f[k]+=(s[k]-f[k])*.46 end
            else
                F.snapshot(f,s.x,s.y,s.v,s.z,s.u)
            end
        end
        f.input=cmd
        if old then F.advance(f,now,true) else F.predict(f,now,1/hz) end
        local kick=Vector2.new(f.z-expected.z,f.y-expected.y).Magnitude
        local err=Vector2.new(f.z-server.z,f.y-server.y).Magnitude
        maxKick=math.max(maxKick,kick)
        sumKick+=kick*kick
        totalError+=err
        maxError=math.max(maxError,err)
    end
    return {peak=maxKick,rms=math.sqrt(sumKick/steps),meanError=totalError/steps,peakError=maxError,gates=gate-1}
end
local report={"Peak and RMS correction, mean and peak server error (studs), gates passed"}
for _,hz in {20,30,60} do
    for _,delay in {0,.05,.1} do
        local a=replay(hz,delay,true)
        local b=replay(hz,delay,false)
        assert(b.gates==8 and b.peak<a.peak and b.peakError<=a.peakError,"Flight correction regression at "..hz.." Hz, delay "..delay)
        local function fmt(v) return string.format("%.3f %.3f %.3f %.3f %d",v.peak,v.rms,v.meanError,v.peakError,v.gates) end
        table.insert(report,hz.." Hz, "..delay.."s each way: "..fmt(a).." -> "..fmt(b))
    end
end
-- Coalesced packets, relay restart, a long frame and convergence on all routes.
local flights=require(game.ReplicatedStorage.RiftFlight)
for _,group in {flights,flights.Forge} do
    for stage,route in group do
        if type(stage)~="number" then continue end
        for _,relay in {false,true} do
            local f=route.new(100,relay)
            assert(not f.target and not f.times)
            f.input=Vector2.new(.2,-.18)
            route.predict(f,100.2,.2)
            route.snapshot(f,f.x,20,0,-10,0)
            route.snapshot(f,f.x,f.y,f.v,f.z,f.u)
            local exact=table.clone(f)
            route.advance(exact,100.6,true)
            route.predict(f,100.6,.4)
            assert(math.abs(exact.z-f.z)<.00001 and math.abs(exact.y-f.y)<.00001)
            route.snapshot(f,f.x,f.y+1,f.v,f.z-1,f.u)
            for i=1,60 do route.predict(f,100.6+i/60,1/60) end
            assert(math.abs(f.z-f.target.z)<.003 and math.abs(f.y-f.target.y)<.003)
            assert(#f.times==16 and #f.inputs==16)
        end
    end
end
return table.concat(report,"\n")
