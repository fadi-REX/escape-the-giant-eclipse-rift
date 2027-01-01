-- Studio server only. Run the live rule module with synthetic members.
assert(game:GetService("RunService"):IsStudio())
local Rules=require(game:GetService("ServerScriptService").RiftGroups.PartyRules)
local checks=0
local function check(v)
    checks=checks+1
    assert(v,"check "..checks.." failed")
end
local function player(id,bay,clears)
    return {DisplayName="Player "..id,location=bay,progress=clears or 0}
end
local function harness()
    local calls={}
    local adapter={
        inLobby=function(p) return not p.busy end,
        completed=function(p,n) return p.progress>=n end,
        pad=function(p) return p.location end,
        reserve=function(t,n,id)
            calls[#calls+1]={team=t,n=n,id=id}
            for _,p in ipairs(t) do p.busy=true end
            return true
        end,
        log=function(e) calls.error=e end,
        notice=function() calls.notices=(calls.notices or 0)+1 end,
    }
    local rules=Rules.new(adapter)
    local function act(p,key,v,stamp)
        local s=rules:snapshot(p)
        return rules:action(p,s.id,stamp or (key=="ready" and s.selection or s.version),key,v,100)
    end
    return rules,act,calls,adapter
end
do
    local r,act,calls=harness()
    local accepted=0
    for i=1,100 do
        local id=(i-1)%5+1
        local p=player(i,id,2)
        local ok=r:enter(p,id)
        check(ok==(i<=20))
        if ok then accepted=accepted+1 end
    end
    check(accepted==20)
    for i,z in ipairs(r.zones) do
        local host=z.players[1]
        check(#z.players==4 and not r:enter(host,i))
        check(act(host,"choose",2))
        check(not act(host,"start"))
        local stamp=z.selection
        for j=2,4 do check(act(z.players[j],"ready",true,stamp)) end
        check(act(host,"start"))
        check(not act(host,"choose",1))
        check(not act(host,"start"))
    end
    r:step(104.99)
    check(#calls==0)
    r:step(105)
    r:step(110)
    check(#calls==5 and not next(r.membership))
    for i,c in ipairs(calls) do
        check(c.n==2 and #c.team==4 and c.id==i)
        for _,p in ipairs(c.team) do check(p.location==i and not r:enter(p,i)) end
        check(r:enter(player(200+i,i),i))
    end
end
do
    local r,act,calls=harness()
    local a,b,c=player(1,1,99),player(2,1),player(3,2)
    check(not r:enter(c,1))
    check(r:enter(a,1))
    check(not r:action(a,2,1,"choose",1,100))
    for n=3,12 do check(not act(a,"choose",n)) end
    for _,v in ipairs({0,-1,"1",true,{},1.5,0/0}) do check(not act(a,"choose",v)) end
    check(act(a,"choose",2))
    check(not r:enter(b,1))
    check(act(a,"choose",1))
    check(r:enter(b,1))
    check(not act(b,"choose",2) and not act(b,"start") and not act(a,"choose",2))
    check(not r:snapshot(a).canForge and r:snapshot(a).personalForge and not r:snapshot(b).personalForge)
    local old=r:snapshot(a).selection
    check(act(b,"ready",true))
    b.progress=1
    r:step(99)
    check(r:snapshot(a).canForge)
    check(act(a,"choose",2))
    check(not r:snapshot(b).ready and not act(b,"ready",true,old))
    check(not act(b,"ready","yes"))
    check(act(b,"ready",true))
    check(act(a,"start"))
    check(not r:enter(player(7,1,1),1))
    check(act(b,"cancel"))
    check(not act(a,"start"))
    check(act(b,"ready",true) and act(a,"start"))
    b.progress=0
    r:step(105)
    check(#calls==0 and r:snapshot(a).level==nil)
    check(act(a,"choose",1) and act(b,"ready",true) and act(a,"start"))
    a.location=2
    r:step(105)
    check(r:snapshot(b).host and not r:snapshot(b).deadline and #calls==0)
    check(r:enter(a,2) and r:leave(a))
    check(act(b,"start"))
    r:step(105)
    check(#calls==1 and calls[1].team[1]==b and #calls[1].team==1)
end
do
    local r,act,calls,adapter=harness()
    local a=player(1,5,1)
    check(r:enter(a,5) and act(a,"choose",2) and act(a,"start"))
    local reserve=adapter.reserve
    adapter.reserve=function() return false end
    r:step(105)
    check(#calls==0 and calls.notices==1 and not r:snapshot(a).deadline)
    adapter.reserve=function() error("simulated failure") end
    check(act(a,"start"))
    r:step(105)
    check(calls.error and calls.notices==2 and r:snapshot(a).host)
    adapter.reserve=reserve
    check(act(a,"start"))
    a.busy=true
    r:step(105)
    check(not r.membership[a] and #calls==0)
end
return checks.." party checks passed"
