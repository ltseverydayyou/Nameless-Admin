TEST = "\nlocal ws=game:GetService(\"Workspace\")\nlocal run=game:GetService(\"RunService\")\nlocal light=game:GetService(\"Lighting\")\nlocal plrs=game:GetService(\"Players\")\nlocal tween=game:GetService(\"TweenService\")\nlocal char=plrs.LocalPlayer.Character\nlocal root=assert(char:FindFirstChild(\"HumanoidRootPart\"))\nlocal center=root.Position\nlocal fixture=Instance.new(\"Folder\")\nfixture.Name=\"NA_EchoTest\"\nfixture.Parent=ws\nlocal function part(pos,size)\n local p=Instance.new(\"Part\")\n p.Anchored=true\n p.CanCollide=false\n p.CanTouch=false\n p.Size=size\n p.Position=pos\n p.Parent=fixture\n return p\nend\nfor x=-10,10 do\n for z=-10,10 do\n  if math.abs(x)>2 or math.abs(z)>2 then\n   part(center+Vector3.new(x*4,2,z*4),Vector3.new(2,5,2))\n  end\n end\nend\nfor _,v in {Vector3.new(0,0,-22),Vector3.new(22,0,0),Vector3.new(-22,0,0)} do\n part(center+v+Vector3.new(0,6,0),Vector3.new(v.X==0 and 30 or 1,16,v.X==0 and 1 or 30))\nend\nlocal function context(mobile)\n local cons={}\n local mgr={\n  ensureWeakKeyTable=function(t) return t or setmetatable({},{__mode=\"k\"}) end,\n  QueryDescendants=function(r,c) return r:QueryDescendants(c) end,\n }\n local lib={}\n function lib.connect(k,c)\n  local list=cons[k] or {}; cons[k]=list; list[#list+1]=c\n end\n function lib.disconnect(k)\n  for _,c in cons[k] or {} do c:Disconnect() end\n  cons[k]=nil\n end\n function lib.reconnect(k,c) lib.disconnect(k); lib.connect(k,c) end\n lib.setProperty=function(i,k,v) i[k]=v end\n local ctx={\n  NAmanage=mgr,NAStuff={},NAlib=lib,\n  Services={Workspace=ws,Lighting=light,Players=plrs,RunService=run,TweenService=tween},\n  __lt={gs=function(n) return game:GetService(n) end},\n  InstanceNew=Instance.new,\n  getRoot=function(m) return m and (m:FindFirstChild(\"HumanoidRootPart\") or m.PrimaryPart or m:FindFirstChildWhichIsA(\"BasePart\",true)) end,\n  Spawn=task.spawn,Wait=task.wait,Defer=task.defer,IsOnMobile=mobile,DoNotif=function() end,\n }\n return ctx\nend\nlocal active\nlocal backup={}\nfor _,k in {\"Brightness\",\"Ambient\",\"OutdoorAmbient\",\"ColorShift_Top\",\"ColorShift_Bottom\",\"EnvironmentDiffuseScale\",\"EnvironmentSpecularScale\",\"ExposureCompensation\",\"ClockTime\",\"GlobalShadows\",\"FogColor\",\"FogStart\",\"FogEnd\"} do backup[k]=light[k] end\nlocal function load(src,mobile)\n local ctx=context(mobile)\n local f=assert(loadstring(src))\n setfenv(f,setmetatable(ctx,{__index=getfenv()}))\n f()\n active=ctx.NAmanage.Echolocation\n return active\nend\nlocal function sample(seconds,fn)\n local frames={}\n local start=os.clock()\n local nextAt=start\n local c=run.Heartbeat:Connect(function(dt) frames[#frames+1]=dt*1000 end)\n while os.clock()-start<seconds do\n  if fn and os.clock()>=nextAt then fn(); nextAt+=0.18 end\n  task.wait()\n end\n c:Disconnect()\n table.sort(frames)\n return {fps=math.floor(#frames/(os.clock()-start)+0.5),p95=math.floor(frames[math.max(1,math.ceil(#frames*0.95))]*100+0.5)/100,max=math.floor(frames[#frames]*100+0.5)/100,frames=#frames}\nend\nlocal function bench(src,mobile)\n local e=load(src,mobile)\n assert(e.Start(false))\n task.wait(0.25)\n local metrics=sample(4,function() e.Emit(center,74,1.5) end)\n local s=e.GetState()\n metrics.stats=s.stats\n metrics.visuals=#s.visualRoot:GetDescendants()\n if s.stats then\n  assert(s.stats.rays>0 and s.stats.hits>0,\"no raycast surface returns\")\n  assert(s.count<=s.config.maxPulses,\"pulse cap exceeded\")\n  assert(#s.points<=s.pointCap,\"point cap exceeded\")\n end\n local folder=s.visualRoot\n local savedConns=table.clone(s.conns or {})\n assert(e.Stop(false))\n assert(not folder.Parent,\"visual root leaked\")\n for _,c in savedConns do assert(not c.Connected,\"connection leaked\") end\n for k,v in backup do assert(light[k]==v,\"lighting not restored: \"..k) end\n return metrics\nend\nlocal ok,result=xpcall(function()\n local idle=sample(2)\n local old=bench(oldSrc,false)\n task.wait(0.4)\n local new=bench(newSrc,false)\n task.wait(0.4)\n local mobile=bench(newSrc,true)\n return {idle=idle,old=old,new=new,mobile=mobile}\nend,debug.traceback)\nif active then pcall(active.Stop,false) end\nfixture:Destroy()\nfor k,v in backup do pcall(function() light[k]=v end) end\nassert(ok,result)\nprint(\"NA ECHO BENCHMARK\",game:GetService(\"HttpService\"):JSONEncode(result))\nreturn result\n"


from pathlib import Path
import tempfile,subprocess
from build_split_na import tokenize
root=Path(__file__).resolve().parents[1]
def extract(s):
 a=s.index("NAmanage.Echolocation = NAmanage.Echolocation or {}")
 b=s.index('NAmanage.RegisterUnloadCleanup("echolocation_restore"',a)
 lines=s[a:b].splitlines()
 for t in reversed(tokenize(lines)):
  if t.value=="const":
   p=t.column-1
   lines[t.line-1]=lines[t.line-1][:p]+"local"+lines[t.line-1][p+5:]
 return "\n".join(lines)
def lit(s):
 n=1
 while "]"+"="*n+"]" in s:n+=1
 e="="*n
 return "["+e+"["+s+"]"+e+"]"
p="NA-split/common/part-018.lua"
old=extract(subprocess.check_output(["git","show","de126e219a6afeb6f9e81b518455176a7a046b60:"+p],cwd=root).decode("utf-8"))
new=extract((root/p).read_text(encoding="utf-8"))
out=Path(tempfile.gettempdir())/"na-echo-regression.luau"
out.write_text("local oldSrc="+lit(old)+"\nlocal newSrc="+lit(new)+"\n"+TEST,encoding="utf-8")
print(out)

