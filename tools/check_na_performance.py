"""Run isolated NA UI and transport checks. No commands or downloads are executed."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--luau", required=True)
parser.add_argument("--baseline", help="Compare UI output with a local Git revision")
args = parser.parse_args()


def section(part, first, last, rev=None):
    path = f"NA-split/common/part-{part:03d}.lua" if isinstance(part, int) else part
    if rev:
        data = subprocess.check_output(["git", "show", f"{rev}:{path}"], cwd=root).decode()
    else:
        data = (root / path).read_text(encoding="utf-8-sig")
    data = data.replace("\r\n","\n")
    i = data.index(first)
    return re.sub(r"\bconst\b", "local", data[i:data.index(last, i)])


def run(code):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "check.luau"
        path.write_text(code, encoding="utf-8")
        return subprocess.check_output([args.luau, str(path)], encoding="utf-8")


def quote(s):
    return json.dumps(s, ensure_ascii=False)


catalog = json.loads((root / "commands.json").read_text(encoding="utf-8"))["commands"]
rows = []
for command in catalog:
    aliases = ", ".join(map(quote, command.get("aliases", [])))
    rows.append("add(%s, %s, {%s})" % (quote(command["name"]), quote(command["desc"]), aliases))


def ui(rev=None):
    return run("""
local NAmanage,NAStuff,NAgui,NAUIMANAGER={},{},{},{commandsList={}}
local IsOnMobile=true
local Sub,Find,Lower,Concat,Insert=string.sub,string.find,string.lower,table.concat,table.insert
local Vector2={new=function() return 0 end}
local function isAprilFools() return false end
local function countDictNA(d) local n=0 for _ in d do n+=1 end return n end
local cmds={Commands={},Aliases={},NASAVEDALIASES={sample="help"}}
local function add(name,desc,aliases)
    local data={{},{name,desc},false,{}}
    cmds.Commands[name]=data
    for _,a in aliases do cmds.Aliases[a]=data end
end
local defaultBarCommands={"help","settings","example"}
NAStuff.CmdIntegrationCommands={{name="Example",aliases={"MixedAlias"},desc="Sample"}}
NAStuff.IYIntegrationCommands={{name="Demo",aliases={"Mixed2"},desc="Test"}}
NAmanage.stripMarkup=function(s) return (s:gsub("<[^>]+>","")) end
NAmanage.Commands_UpdateCategories=function() end
NAmanage.syncVisibleCommandRows=function() end
NAmanage.ensureCommandListState=function() return NAStuff.CommandListState end
NAgui.normalizeCommandFilter=Lower
local waits=0
local function Wait() waits+=1 end
""" + "\n".join(rows) + "\n" +
        section(5, "NAmanage.HiddenBySFW =", "NAmanage.ShowSFWSetting =") +
        section(20, "NAmanage._commandWorkStates =", "NAmanage.buildCommandEntries=", rev) +
        section(22, "NAmanage.computeScore=", "NAmanage.performSearch =", rev) +
        section(24, "NAgui.filterCommandList =", "commandFilterTick = 0", rev) +
        """
local start=os.clock()
local p=NAmanage.buildCommandDataPackage()
print("index",#p.entries,waits,(os.clock()-start)*1000)
assert(#p.entries==countDictNA(cmds.Commands)+2)
local searchIndex,aliasOwnerByAlias,savedOwnerByAlias=p.searchEntries,p.aliasOwnerMap,p.savedOwnerMap
local state={entries=p.entries}
NAStuff.CommandListState=state
for i,e in p.entries do
    assert(e.name==p.searchEntries[i].name)
    if i>1 then assert(p.entries[i-1].sortKey<=e.sortKey) end
    print(i,e.name,e.display,e.meta.category,Concat(e.meta.aliases,","))
end
local empty={}
for _,q in {"","a","e","s","he","cam","sample","test","mixed","example","ui",":","[", "%", "zzzmissing"} do
    for _,cat in {"All","Utility","Camera","Movement","Plugins"} do
        NAStuff.CommandCategory=cat
        NAgui.filterCommandList(q)
        print("filter",q,cat,#state.filteredEntries)
        for _,e in state.filteredEntries do print(e.name) end
    end
    if q=="" then continue end
    local results={}
    local suggestionLimit=5
""" + section(22, "const function pushTop(", "const function revealEntry(", rev) +
        section(22, "const len = #term\n\tconst aliasExactCache", "const topText = (results", rev)
        .replace("local len = #term","local term=q\nlocal len = #term") + """
    for _,r in results do print("rank",q,r.name,r.score,r.text) end
    for i,e in p.searchEntries do
        local score,txt=NAmanage.computeScore(e,q,#q,empty,empty,empty,empty)
        if score then print(i,score,txt) end
    end
end
""" + ("" if rev else """
do
    NAStuff.SFWHiddenCommands={Commands={hidden_example={}},Aliases={hidden_alias={}}}
    NAStuff.SFWMode=true
    NAStuff.CommandCategory="Camera"
    assert(NAmanage.HiddenBySFW("hidden_alias") and not NAmanage.HiddenBySFW("sfw"))
    for _,q in {"hidden_example","HIDDEN_ALIAS"} do
        NAgui.filterCommandList(q)
        assert(#state.filteredEntries==1 and state.filteredEntries[1].name=="sfw")
    end
    NAStuff.SFWMode=false
    NAgui.filterCommandList("hidden_example")
    assert(#state.filteredEntries==0)
end
""") + """
for _,size in {0,1,2,7,128,255,1016,4097} do
    local entries={}
    for i=1,size do entries[i]={sortKey=tostring(i*371%47),i=i} end
    assert(NAmanage.sortCommandEntries(entries)==entries)
    for i=2,size do
        local a,b=entries[i-1],entries[i]
        assert(a.sortKey<b.sortKey or (a.sortKey==b.sortKey and a.i<b.i))
    end
end
""").splitlines()


current = ui()
print("current", current[0])
assert int(current[0].split()[2]) < 100, "Excessive waits during command index build"
if args.baseline:
    previous = ui(args.baseline)
    print("baseline", previous[0])
    assert previous[1:] == current[1:], next(
        ((a, b) for a, b in zip(previous[1:], current[1:]) if a != b), "length mismatch")
    print("PASS matching catalog, categories, filters, scores and top suggestions")


transport = section("Source.lua", "local function __NA_SPLIT_USE_LOCAL", "local function __NA_SPLIT_CACHE_PART")
print(run("""
local function simulate(mode)
    local frames,running,peak,calls,retries=0,0,0,0,0
    local main=coroutine.running()
    local active=true
    local tasks={}
    local function step()
        frames+=1
        assert(frames<2000,"stalled")
        for i=#tasks,1,-1 do
            local thread=tasks[i]
            assert(coroutine.resume(thread))
            if coroutine.status(thread)=="dead" then table.remove(tasks,i) end
        end
    end
    local task={wait=step,defer=function(fn) table.insert(tasks,coroutine.create(fn)) end}
    if mode=="dropped" then task.defer=function() end end
    if mode=="serial" then task.defer=nil end
    if mode=="unsupported" then task.defer=function() error("unsupported") end end
    local __NA_SPLIT_COUNT=32
    local __NA_SPLIT_PENDING_CACHE={}
    local __NA_SPLIT_LOCAL_ROOT="root"
    local __NA_SPLIT_REMOTE_META={}
    local __NA_SPLIT_LOCAL_META={}
    local __NA_SPLIT_REMOTE_CHANGED=true
    local function name(i) return string.format("part-%03d.lua",i) end
    for i=1,32 do
        __NA_SPLIT_REMOTE_META[name(i)]=i
        if mode=="warm" or mode=="offline" or mode=="repair" or (mode=="mixed" and i%2==0) then
            __NA_SPLIT_LOCAL_META[name(i)]=i
        end
    end
    if mode=="offline" then __NA_SPLIT_REMOTE_META=nil end
    local function __NA_SPLIT_PART_FINGERPRINT(m,k) return m and m[k] end
    local function __NA_SPLIT_LOCAL_PART(_,m,k)
        if mode=="repair" and k==name(5) then return nil end
        assert(m[k])
        return k
    end
    local function __NA_SPLIT_PART_VALID(s,_,k) return s==k end
    local function __NA_SPLIT_OWNS() return active end
    local function __NA_SPLIT_YIELD() step() end
    local function __NA_SPLIT_READ_REMOTE(k,retry)
        calls+=1
        if retry then retries+=1 end
        running+=1
        peak=math.max(peak,running)
        local delay = mode=="cancel" and k==name(2) and 24 or 12
        for i=1,delay do
            if coroutine.running()==main then step() else coroutine.yield() end
        end
        running-=1
        if k==name(3) and (mode=="broken" or (mode=="retry" and not retry)) then return "corrupt" end
        if mode=="throw" and k==name(4) and not retry then error("network failed") end
        return k
    end
""" + transport + """
    for i=1,32 do
        __NA_SPLIT_PREFETCH(i)
        if mode=="cancel" and i==2 then active=false end
        local ok,body=pcall(__NA_SPLIT_READ_PART,name(i))
        if mode=="broken" and i==3 or mode=="cancel" and i==2 then
            assert(not ok and not __NA_SPLIT_PENDING_CACHE[name(i)])
            table.clear(__NA_SPLIT_AHEAD)
            while #tasks>0 do step() end
            assert(not next(__NA_SPLIT_AHEAD) and running==0)
            return frames
        end
        assert(ok and body==name(i),tostring(body))
        __NA_SPLIT_PENDING_CACHE[name(i)]=nil
        step()
    end
    assert(not next(__NA_SPLIT_AHEAD) and running==0 and peak<=3)
    if mode=="offline" or mode=="warm" then assert(calls==0)
    elseif mode=="mixed" then assert(calls==16)
    elseif mode=="repair" then assert(calls==1)
    elseif mode=="retry" or mode=="throw" then assert(calls==33 and retries==1)
    else assert(calls==32) end
    return frames
end
local serial=simulate("serial")
local concurrent=simulate("cold")
assert(concurrent < serial*0.55)
for _,mode in {"warm","mixed","offline","repair","unsupported","dropped","retry","throw","broken","cancel"} do simulate(mode) end
print("PASS transport, serial vs overlapped simulated frames",serial,concurrent)
"""))


dashboard = section(27, "NAmanage.SetManagementAutoRefresh =", 'NAgui.addSection("Command Loop Manager")')
prune = section(21, "function pruneCommandListRows(", "function applyCommandListEntry(")
print(run("""
local count,beat=0,nil
local NAlib={connect=function() end,disconnect=function() beat=nil end}
local NAmanage={IsGuiActuallyVisible=function(row) return row and row.visible end,
    RefreshManagementSummary=function() count+=1 end}
local NAUIMANAGER={SettingsFrame={Visible=false}}
local NAStuff={MgmtClientInfo={visible=false},ManagementRefreshInterval=0.5}
local Services={RunService={Heartbeat={Connect=function(_,fn) beat=fn end}}}
""" + dashboard + """
NAmanage.SetManagementAutoRefresh(true,{save=false})
for i=1,600 do beat(1/60) end
NAUIMANAGER.SettingsFrame.Visible=true
for i=1,600 do beat(1/60) end
assert(count==0)
NAStuff.MgmtClientInfo.visible=true
for i=1,16 do beat(1/60) end
assert(count==1)
for i=1,60 do beat(1/60) end
assert(count>=2 and count<=3)
NAmanage.SetManagementAutoRefresh(false,{save=false})
assert(not beat)
local function releaseCommandListLabel(_,label) label.Parent=nil end
""" + prune + """
local children={}
local canvas={GetChildren=function() return children end}
local state={virtualCanvas=canvas,activeRows={},visibleLabels={}}
local function label()
    return {Parent=canvas,IsA=function() return true end,Destroy=function(self) self.dead=true end}
end
for j=1,100 do
    local wanted={}
    table.clear(children)
    for i=j,j+30 do
        wanted[i]=true
        state.activeRows[i]=state.activeRows[i] or label()
        table.insert(children,state.activeRows[i])
    end
    local orphan=label()
    table.insert(children,orphan)
    pruneCommandListRows(state,wanted)
    assert(orphan.dead and not state.activeRows[j-1])
    for i=j,j+30 do assert(not state.activeRows[i].dead) end
end
print("PASS hidden dashboard, reactivation and recycled virtual rows")
"""))


settings = section(20, "NAmanage.SetSearch = NAmanage.SetSearch", "function NAmanage.SetSearch.schedule")
print(run("""
local NAmanage={GetAttr=function(e,k) return e[k] end}
local list,wrapper={}, {NAAllWrapper=true}
local NAUIMANAGER={SettingsList=list}
local IsOnMobile,NAgui=true,{}
local Lower,GSub,Sub,Find=string.lower,string.gsub,string.sub,string.find
local waits,clock,interrupt=0,0,false
local os={clock=function() clock+=0.002 return clock end}
local function Wait()
    waits+=1
    if interrupt then
        interrupt=false
        NAmanage.SetSearch.apply("")
    end
end
local function updateCanvasSize() end
local function typeof(v) return type(v)=="table" and "Instance" or type(v) end
local function gui(_,key) return key=="GuiObject" end
local rows={}
function list:GetChildren() return {wrapper} end
wrapper.IsA=gui
function wrapper:GetChildren() return rows end
""" + settings + """
for i=1,400 do
    rows[i]={Visible=i%9~=0,Name=i%10==1 and "SectionTitle" or "Row",
        NASearchText=i%23==0 and "test" or "different",IsA=gui}
end
NAmanage.SetSearch.apply("TEST")
for i,row in rows do
    local expected=i%23==0 or (i%10==1 and math.floor((i+9)/23)>math.floor((i-1)/23))
    assert(row.Visible==expected)
end
interrupt=true
NAmanage.SetSearch.apply("different")
assert(waits>0 and not NAmanage.SetSearch.state.active)
for i,row in rows do assert(row.Visible==(i%9~=0)) end
print("PASS settings sections, wrapped rows, interrupted search and reset")
"""))


editor = (section(23, "NAmanage.ExecutorSplitEditorLines =", "NAmanage.ExecutorRepairTabText =") +
          section(23, "NAmanage.EditorVisibleText =", "NAmanage.ExecutorRenderRange =") +
          section(23, "NAmanage.ExecutorReplaceEditorLineRange =", "NAmanage.ExecutorStripLuauLineForIndent ="))
print(run("""
local NAmanage,Concat={},table.concat
""" + editor + r"""
local text=string.rep("x\n",58649).."Z"
local lines=NAmanage.ExecutorReplaceEditorLineRange({"first","middle","last"},2,2,text)
assert(#lines==58652 and lines[1]=="first" and lines[58652]=="last")
assert(NAmanage.ExecutorJoinEditorLines(lines)=="first\n"..text.."\nlast")
local numbers={}
for i=1,58650 do numbers[i]=tostring(i) end
assert(#table.concat(numbers,"\n")==340793)
local visible,gutter=NAmanage.EditorVisibleText(text,1,58650,38,true)
assert(#visible==79 and #gutter==110 and gutter:match("40$"))
local tail,nums=NAmanage.EditorVisibleText("a\nb",58649,58650,38,true)
assert(tail=="a\nb" and nums=="58649\n58650")
assert(select(2,NAmanage.EditorVisibleText("a\n",1,2,38,false))=="")
assert(select(2,NAmanage.EditorVisibleText("a\n",1,2,38,true))=="1\n2")
print("PASS 58,650 pasted rows, original error length, bounded line numbers, retained text and final page")
"""))


font_target = section(3, "const function isFontTarget(o)", "const function isInPlayerGui(o)")
highlight = section(23, "NAmanage.ExecutorLSP_Tokenize =", "NAmanage.ExecutorSplitEditorLines =")
print(run(r"""
local FontEditor={data={targetHiddenUi=true}}
local HUI={}
local function isNAUIElement() return false end
local function isFontClassTarget(o) return o.class=="TextBox" or o.class=="TextLabel" end
local function elem(mark,class)
    return {Parent=true,class=class,GetAttribute=function(_,k) return k=="NAFontOverrideSkip" and mark end,
      IsDescendantOf=function(_,r) return r==HUI end}
end
""" + font_target + r"""
assert(isFontTarget(elem(false,"TextBox")))
assert(isFontTarget(elem(nil,"TextLabel")))
assert(not isFontTarget(elem(true,"TextBox")))
assert(not isFontTarget(elem(true,"TextLabel")))
assert(not isFontTarget(elem(false,"Frame")))
local NAmanage,NAStuff={}, {ExecutorKeywordSet={local_=false,["local"]=true},ExecutorTypeSet={}}
NAmanage.ExecutorLSP_GetLocalSymbols=function() return {} end
NAmanage.ExecutorLSP_EnsureIndex=function() return {globals={print={kind="f"},workspace={kind="v"}},data={classes={}}} end
""" + highlight + r"""
local src='local x = 123\n\tprint("test <&>", workspace.Name) -- comment\n'..utf8.char(0x0411,0x1F600)
local palette={keywords="FF0000",globals="0000FF",strings="00FF00",comments="AAAAAA",numbers="F0F000"}
local rich=NAmanage.ExecutorLSP_BuildHighlightedText(src,palette)
assert(rich:find('<font color="#FF0000">local</font>',1,true))
assert(rich:find("&lt;&amp;&gt;",1,true))
assert(rich:find(utf8.char(0x0411,0x1F600),1,true))
local stripped=rich:gsub("<[^>]+>",""):gsub("&lt;","<"):gsub("&gt;",">"):gsub("&quot;",'"'):gsub("&apos;","'"):gsub("&amp;","&")
assert(stripped==src)
assert(NAmanage.ExecutorLSP_BuildHighlightedText("",palette)=="")
assert(NAmanage.ExecutorLSP_BuildHighlightedText(string.rep("x",16001),palette)==nil)
print("PASS editor font exclusions, single escaped color stream, Unicode and paste fallback")
"""))
editor_source=(root/"NA-split/common/part-023.lua").read_text(encoding="utf-8-sig")
for name,parent in (("gutterLabel","gutterClip"),("textBox","editorScroll"),("syntaxLabel","editorScroll")):
    assert editor_source.index(f'{name}:SetAttribute("NAFontOverrideSkip", true)') < editor_source.index(f"{name}.Parent = {parent}")


controller = section(7, "NAmanage._flyForceSessionCurrent=", "NAmanage._ensureLoops=")
print(run(r"""
local NAmanage, flyVariables = {_state={mode="fly"}}, {verticalKeybindsEnabled=false}
local FLYING=true
local root={CFrame="root"}
local char={Parent=true}
local hum={}
local cam={CFrame="camera"}
local goofyFLY={Parent=true,Position="position"}
local CONTROL={}
local Vector3={new=function(a,b,c) return {a,b,c} end,zero={0,0,0}}
local CFrame={new=function() return "identity" end}
local mode="normal"
local destroyed=0
local function newObject()
    return {Destroy=function(self) self.Parent=nil; destroyed+=1 end}
end
local function InstanceNew(class,par)
    if mode=="fail" then return nil end
    if mode=="remove-gyro" and class=="BodyVelocity" then
        flyVariables.BG:Destroy(); flyVariables.BG=nil
    elseif mode=="switch" and class=="BodyVelocity" then
        NAmanage._state.mode="none"; FLYING=false
    elseif mode=="replace-helper" and class=="BodyVelocity" then
        goofyFLY={Parent=true,Position="new position"}
    elseif mode=="parallel" and class=="BodyGyro" then
        flyVariables.BG=newObject(); flyVariables.BG.Parent=goofyFLY
    end
    local obj=newObject();obj.Parent=par;return obj
end
local function getChar() return char end
local function getHum() return hum end
local function getRoot() return root end
local function getHead() return nil end
NAmanage._camera=function() return cam end
NAmanage._ensureWeldTarget=function() end
NAmanage._releaseQE=function() end
NAmanage._smoothFlyActive=function() return false end
NAmanage._destroyFlyHelper=function() end
""" + controller + r"""
local function reset(m)
    mode=m; NAmanage._state.mode="fly";FLYING=true;hum.PlatformStand=nil
    flyVariables.BG=nil;flyVariables.BV=nil
end
reset("normal")
NAmanage._ensureForces()
assert(flyVariables.BG.cframe=="camera" and flyVariables.BV.Parent==goofyFLY and hum.PlatformStand)
reset("remove-gyro")
assert(pcall(NAmanage._ensureForces))
assert(flyVariables.BG==nil and hum.PlatformStand==nil)
mode="normal";NAmanage._ensureForces()
assert(flyVariables.BG.cframe=="camera" and hum.PlatformStand)
reset("switch")
assert(pcall(NAmanage._ensureForces))
assert(flyVariables.BV==nil and not FLYING and hum.PlatformStand==nil)
reset("replace-helper")
assert(pcall(NAmanage._ensureForces))
assert(flyVariables.BV==nil and hum.PlatformStand==nil)
reset("fail")
assert(pcall(NAmanage._ensureForces))
assert(flyVariables.BG==nil and flyVariables.BV==nil and hum.PlatformStand==nil)
reset("parallel")
local before=destroyed;NAmanage._ensureForces()
assert(destroyed>before and flyVariables.BG.cframe=="camera")
reset("normal");NAmanage._state.mode="tpfly"
NAmanage._ensureForces()
assert(flyVariables.BG.maxTorque[1]==0 and hum.PlatformStand==nil)
NAmanage._state.mode="tfly";NAmanage._ensureForces()
assert(flyVariables.TFpos.position=="new position" and flyVariables.TFgyro.cframe=="camera")
print("PASS stale controller race, cancelled mode, replaced helper, creation failure and unchanged normal paths")
"""))

location = section(3, "NAmanage.ConsentErrorLocation =", "NAmanage.SendConsentError =")
binder = section(1, "_na_boot.bindChunk =", "if type(_na_boot.hostLoadstring)")
worker = section(6, "NAmanage._safeLoadQ = {}", "NAmanage.RunSource =")
clock_loop = section(25, "local nextCanvasAt = 0", "watcher.Connected = false")
print(run("""
local NAmanage,_na_boot={},{}
""" + location + binder + r"""
local owner={functionSource="@NA-split/common/part-023.lua",functionLine=16266}
local file,row=NAmanage.ConsentErrorLocation("Text too long",owner,
    "NA-split/common/part-001.lua:1096\nNA-split/common/part-023.lua:16245")
assert(file=="part-023.lua" and row=="16245")
assert(select(2,NAmanage.ConsentErrorLocation("NA-split/common/part-025.lua:5353",owner))=="5353")
assert(not NAmanage.ConsentErrorLocation("missing",{}, "NA-split/common/part-001.lua:33"))
local function stub(src) assert(src=="ok") return function() return true end end
assert(_na_boot.bindChunk(stub,nil)==nil and _na_boot.bindChunk(stub)==nil)
assert(_na_boot.bindChunk(stub,"ok")())
local calls,warnings=0,0
local function warn(s) assert(type(s)=="string") warnings+=1 end
local function Spawn(fn) fn() end
local function Wait() end
local Unpack=table.unpack
NAmanage.HttpGet=function(url)
    if url=="throw" then error("missing argument") end
    return false,nil
end
NAmanage.RawCompile=function(s)
    if s=="bad" then error("missing argument") end
    return function() calls+=1 end
end
""" + worker + """
NAmanage._safeLoadQ={{url="throw"},{url="empty"},{src="bad"},{src="good"}}
NAmanage._safeLoadStart()
assert(not NAmanage._safeLoadBusy and #NAmanage._safeLoadQ==0 and calls==1 and warnings==3)
local time=false
local watcher={Connected=true}
local mainLoopToken=1
local NAStuff={_mainLoopToken=1,pfxCache={value=";"}}
local opt={prefix=";"}
local ticks=0
Wait=function(delay)
    assert(delay>0)
    ticks+=1
    if ticks>=4 then watcher.Connected=false end
end
""" + clock_loop + """
assert(ticks==4)
print("PASS timer shadowed by boolean, missing input, queue recovery and diagnostic line selection")
"""))


device = section(2, 'const ok, platform = pcall(__lt.cm, "UserInputService", "GetPlatform")',
                 "--[[ Character helpers ]]--")
ui_keys = section(4, 'const keys = setmetatable({}, { __mode = "k" })', 'NAgui.dragger = function')
print(run("""
local function detect(platform, touch, keyboard, mouse)
    local Services={UserInputService={TouchEnabled=touch,KeyboardEnabled=keyboard,MouseEnabled=mouse}}
    local __lt={cm=function()
        if not platform then error("GetPlatform unavailable") end
        return {Name=platform}
    end}
    local typeof=function(v) if type(v)=="table" then return "EnumItem" end return type(v) end
    local IsOnMobile, IsOnPC
    do
""" + device + """
    return IsOnMobile,IsOnPC
end
local mobile,pc=detect(false,true,false,false)
assert(mobile and not pc)
mobile,pc=detect(false,true,true,true)
assert(pc and not mobile)
assert(detect("Android",true,true,false))
assert(not detect("Windows",true,false,false))
local NAgui={}
do
""" + ui_keys + """
local first,second={Name="x"},{Name="x"}
local key=NAgui.uiKey(first)
assert(key==NAgui.uiKey(first) and key~=NAgui.uiKey(second))
first.Name="renamed"
assert(key==NAgui.uiKey(first))
print("PASS platform permissions, touch fallback and stable per-object UI keys")
"""))

# A host UI capability can fail in a render callback. Use ordinary UI fallback,
# deduplicate aliases, and do not keep throwing or recursively resolve ourselves.
resolver = section(1, "do\n\tlocal resolving = false", "NAlib.distinctHuiGrabber =")
normal_ui = section(3, "local function resolveAvailableGUI()", "do\n\tconst previousPerf")
print(run("""
local now,calls,normalCalls = 0,0,0
local os={clock=function() return now end}
local NAlib,NAmanage,_na_env={},{},{}
local fakePlayerGui={instance=true}
local function typeof(v) return type(v)=="table" and v.instance and "Instance" or type(v) end
local function denied() calls+=1 error("lacking capability Plugin") end
local __NAUIProtector={huiGrabber=denied}
local gethui,gethiddenui,gethiddengui,get_hidden_ui,get_hidden_gui=denied,denied,denied,denied,denied
local __lt={cm=function() normalCalls+=1 error("lacking capability Plugin") end}
local Services={Players={LocalPlayer={FindFirstChildWhichIsA=function(_,cls) assert(cls=="PlayerGui") return fakePlayerGui end}}}
""" + resolver + normal_ui + """
assert(calls==1 and type(_na_env.gethui)=="function")
for i=1,1000 do assert(NAmanage.guiCHECKINGAHHHHH()==fakePlayerGui) end
assert(calls==1)
now=1.1
assert(NAmanage.guiCHECKINGAHHHHH()==fakePlayerGui and calls==2)
now=2.2
local actual={instance=true}
gethiddengui=function() return actual end
assert(NAmanage.guiCHECKINGAHHHHH()==actual)
-- A host alias invoking our own resolver must not recurse indefinitely.
__NAUIProtector.huiGrabber=function() return NAlib.huiGrabber() end
gethui=function() return NAlib.huiGrabber() end
gethiddenui=nil;gethiddengui=nil;get_hidden_ui=nil;get_hidden_gui=nil
assert(NAmanage.guiCHECKINGAHHHHH()==fakePlayerGui)
print("PASS 1,000 denied callbacks, alias deduplication, cooldown, normal UI fallback, later recovery, recursion guard")
"""))

resume = section(11, 'do\n\tconst key = "NamelessAdmin.RejoinOnce.v1"', '\tlocal function rejoin(snapshot)')
print(run("""
local function boot(data, active)
    local NAmanage,NAStuff,cmds={},{_gateReady=true},{Commands={}}
    local LocalPlayer,game={UserId=7},{PlaceId=31,GameId=87}
    local _na_env={NA_FPS_ACTIVE=active}
    local NAlib={isConnected=function() return false end}
    local tp={raw=data and "message" or ""}
    function tp:GetTeleportSetting(k) return self.raw end
    function tp:SetTeleportSetting(k,v) self.raw=v end
    local http={}
    function http:JSONDecode(raw) assert(raw=="message") return data end
    function http:JSONEncode(v) data=v return "message" end
    local Services={HttpService=http, TeleportService=tp}
    local calls,fov=0,nil
    local function DoNotif() end
    function NAmanage.RegisterUnloadCleanup(_,cb) NAmanage.cleanup=cb end
    function NAmanage.GetLoopFOV() return fov end
    cmds.Commands.fpsbooster={function()
        calls+=1
        _na_env.NA_FPS_ACTIVE=not _na_env.NA_FPS_ACTIVE
    end}
    cmds.Commands.loopfov={function(v) calls+=1 fov=v end}
    cmds.Commands.other={function() calls+=100 end}
""" + resume + """
        NAmanage.stage=stage
    end
    assert(tp.raw=="")
    function NAmanage.check(n)
        NAmanage.RestoreRejoin()
        assert(calls==n, tostring(calls).." callbacks, expected "..n)
        return NAmanage.RejoinSnapshot()
    end
    function NAmanage.staged() return tp.raw~="" end
    return NAmanage,NAStuff
end

local function snapshot()
    return {user=7,place=31,gameId=87,at=os.time(),values={fpsbooster=true,loopfov=76,other=true}}
end
local man,st=boot(snapshot(),false)
st._gateReady=false
man.check(0)
st._gateReady=true
local values=man.check(2)
assert(values.fpsbooster and values.loopfov==76 and not values.other)
man.check(2)
assert(man.stage(values,"a") and man.staged())
man.CancelRejoinResume("old")
assert(man.staged())
man.CancelRejoinResume("a")
assert(not man.staged())
assert(man.stage(values,"b"))
man.cleanup()
assert(not man.staged())
assert(boot(snapshot(),true).check(1).fpsbooster)
for _,change in {{place=0},{user=1},{gameId=5},{at=os.time()-181},{at=os.time()+60},
    {values=false},{values={fpsbooster="true",loopfov=301,other=true}},{values={loopfov="76"}}} do
    local data=snapshot()
    for k,v in change do data[k]=v end
    boot(data,false).check(0)
end
print("PASS single-use rejoin, active toggles, cancellation, scope, expiry and invalid arguments")
"""))
