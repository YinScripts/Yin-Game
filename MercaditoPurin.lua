-- Mercadito de Purin | standalone
-- Las automatizaciones comienzan apagadas. La reventa automatica permanece deshabilitada.
if game.PlaceId ~= 86473586185495 then warn("Mercadito: juego incorrecto"); return end
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local player=Players.LocalPlayer
local folder=RS:WaitForChild("EggGame")
local config=require(folder:WaitForChild("Config"))
local registry=require(folder:WaitForChild("PetRegistry"))
local market=folder:WaitForChild("Remotes"):WaitForChild("Market")
local locked=require(RS:WaitForChild("Shared"):WaitForChild("RobuxPets"))
local marketSettings=require(RS:WaitForChild("Shared"):WaitForChild("Config")).Market
local env=getgenv()
if env.PurinTrainTempStop then pcall(env.PurinTrainTempStop);env.PurinTrainTempStop=nil end
if env.PurinMercadoStop then pcall(env.PurinMercadoStop) end
local alive=true
local S={buy=false,sell=false,priority=false,train=false,fruit=false,fruitResale=true,fruitRev=0,fruitMax=30,fruitBudget=9999,fruitPrice=50,fruitSpent=0,fruitReserved=0,petReserved=0,fruitSelected={["Gravity Papaya"]=true,["Quantum Berry"]=true},parallel=false,buyTier={},sellTier={},income=false,buyMin=1e12,sellMin=1e15,maxPrice=20,budget=9999,sellPrice=30,spent=0,reserved=0,scanBusy=false,buyBusy=false,resale=false,tracking=false,repricing=false,sellBusy=false,revision=0,unit=4,quantity=1,sellUnit=5,sellQuantity=1}
local resalePrices={secretLow=26,secret500B=35,secretT=31,secretQi=40,supremeLow=30,supremeT=35,supremeQi=40,celestialLow=35,celestialT=40}
local units={"K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc","Ud","Dd","Td","Qad","Qid","Sxd","Spd","Ocd","Nod","Vg","UVg","DVg","TVg","QaVg","QiVg","SxVg","SpVg","OcVg","NoVg","Tg"}
local levels={"Mythic","Secret","Supreme","Celestial","Cosmic"}
local known={}
for tier,pool in pairs(config.PetPools) do for _,name in ipairs(pool) do known[name]=tier end end
for name,info in pairs(registry.Gen2) do if info.Income>0 then known[name]=info.Tier end end
local parent=(type(gethui)=="function" and gethui()) or player:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui");gui.Name="MercaditoPurinStandalone";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=1000;gui.Parent=parent
local links={}
local function connect(sig,fn)local c=sig:Connect(fn);table.insert(links,c);return c end
local function stop()alive=false;S.buy=false;S.sell=false;S.priority=false;S.train=false;S.fruit=false;S.fruitRev+=1;S.revision+=1;for _,c in ipairs(links)do c:Disconnect()end;if gui then gui:Destroy()end end
env.PurinMercadoStop=stop
local cream=Color3.fromRGB(255,250,230);local white=Color3.fromRGB(255,253,244);local gold=Color3.fromRGB(255,207,96);local brown=Color3.fromRGB(99,61,39);local muted=Color3.fromRGB(158,116,80);local green=Color3.fromRGB(138,177,100)
local function round(x,n)local a=Instance.new("UICorner");a.CornerRadius=UDim.new(0,n or 12);a.Parent=x end
local function label(parent,t,size)local a=Instance.new("TextLabel");a.BackgroundTransparency=1;a.Text=t;a.Font=Enum.Font.Gotham;a.TextColor3=brown;a.TextSize=size or 13;a.TextXAlignment=Enum.TextXAlignment.Left;a.Parent=parent;return a end
local root=Instance.new("Frame");root.Size=UDim2.fromOffset(540,306);root.AnchorPoint=Vector2.new(.5,.5);root.Position=UDim2.fromScale(.5,.5);root.BackgroundColor3=cream;root.Active=true;root.Draggable=true;root.Parent=gui;round(root,18)
local sc=Instance.new("UIScale",root)
local function resize()local v=workspace.CurrentCamera.ViewportSize;sc.Scale=math.min(1,(v.X-14)/540,(v.Y-14)/306)end;resize()
local h=Instance.new("Frame");h.Size=UDim2.new(1,0,0,60);h.BackgroundColor3=gold;h.Parent=root;round(h,18)
local icon=Instance.new("ImageLabel");icon.Position=UDim2.fromOffset(8,1);icon.Size=UDim2.fromOffset(64,57);icon.BackgroundTransparency=1;icon.Image="rbxassetid://115089430559347";icon.ScaleType=Enum.ScaleType.Fit;icon.Parent=h
local title=label(h,"Mercadito de Purin",18);title.Font=Enum.Font.GothamBold;title.Position=UDim2.fromOffset(76,8);title.Size=UDim2.fromOffset(300,24)
local sub=label(h,"Compra y venta de mascotas",12);sub.TextColor3=muted;sub.Position=UDim2.fromOffset(77,33);sub.Size=UDim2.fromOffset(300,18)
local close=Instance.new("TextButton");close.Text="X";close.Font=Enum.Font.GothamBold;close.TextColor3=brown;close.Size=UDim2.fromOffset(34,34);close.Position=UDim2.new(1,-43,0,12);close.BackgroundColor3=Color3.fromRGB(255,235,178);close.Parent=h;round(close,10);connect(close.Activated,stop)
local bar=Instance.new("Frame");bar.Position=UDim2.fromOffset(12,67);bar.Size=UDim2.new(1,-24,0,34);bar.BackgroundTransparency=1;bar.Parent=root
local body=Instance.new("Frame");body.Position=UDim2.fromOffset(12,107);body.Size=UDim2.new(1,-24,1,-119);body.BackgroundTransparency=1;body.Parent=root
local friend=Instance.new("ImageLabel");friend.BackgroundTransparency=1;friend.Image="rbxassetid://75674142776992";friend.ImageTransparency=.91;friend.Size=UDim2.fromOffset(130,130);friend.Position=UDim2.new(1,-130,1,-130);friend.Parent=body
local tabs,pages={},{}
local statusLabels={}
local function status(t)for _,x in ipairs(statusLabels)do x.Text=t end end
local function page(name,i)
 local tab=Instance.new("TextButton");tab.Position=UDim2.new((i-1)/6,0,0,0);tab.Size=UDim2.new(1/6,-5,1,0);tab.Font=Enum.Font.GothamBold;tab.TextSize=13;tab.TextColor3=brown;tab.Text=name;tab.Parent=bar;round(tab,10);tabs[i]=tab
 local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundTransparency=1;f.Visible=i==1;f.Parent=body;pages[i]=f
 local st=label(f,"Pausado. Elegi las opciones para comenzar.",12);st.TextColor3=muted;st.Size=UDim2.new(1,0,0,20);st.Position=UDim2.fromOffset(3,0);table.insert(statusLabels,st)
 local scroll=Instance.new("ScrollingFrame");scroll.Position=UDim2.fromOffset(0,23);scroll.Size=UDim2.new(1,0,1,-23);scroll.BackgroundTransparency=1;scroll.ScrollBarThickness=4;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new();scroll.Parent=f
 local grid=Instance.new("UIGridLayout");grid.CellSize=UDim2.new(.5,-5,0,46);grid.CellPadding=UDim2.fromOffset(8,8);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=scroll
 connect(tab.Activated,function()for j,p in ipairs(pages)do p.Visible=j==i;tabs[j].BackgroundColor3=j==i and Color3.fromRGB(255,225,148) or white end end)
 return scroll
end
local buy=page("Comprar",1);local sell=page("Vender",2);local priority=page("Prioridad",3);local prices=page("Reventa",4);local training=page("Entrenar",5);local fruitPage=page("Frutas",6)
tabs[1].BackgroundColor3=Color3.fromRGB(255,225,148);tabs[2].BackgroundColor3=white;tabs[3].BackgroundColor3=white;tabs[4].BackgroundColor3=white;tabs[5].BackgroundColor3=white;tabs[6].BackgroundColor3=white
local function card(parent)local a=Instance.new("Frame");a.BackgroundColor3=white;a.BorderSizePixel=0;a.Parent=parent;round(a,10);return a end
local controls={}
local function toggle(parent,title,read,write)
 local box=card(parent);local text=label(box,title,13);text.Font=Enum.Font.GothamBold;text.Position=UDim2.fromOffset(9,4);text.Size=UDim2.new(1,-62,1,-8);text.TextWrapped=true
 local sw=Instance.new("Frame");sw.Size=UDim2.fromOffset(42,22);sw.AnchorPoint=Vector2.new(1,.5);sw.Position=UDim2.new(1,-9,.5,0);sw.Parent=box;round(sw,11)
 local knob=Instance.new("Frame");knob.Size=UDim2.fromOffset(16,16);knob.BackgroundColor3=white;knob.Parent=sw;round(knob,9)
 local function refresh()local on=read();sw.BackgroundColor3=on and green or Color3.fromRGB(215,203,182);knob.Position=UDim2.fromOffset(on and 23 or 3,3)end
 local b=Instance.new("TextButton");b.BackgroundTransparency=1;b.Text="";b.Size=UDim2.fromScale(1,1);b.Parent=box;connect(b.Activated,function()write(not read());refresh();for _,fn in ipairs(controls)do fn()end end);table.insert(controls,refresh);refresh()
end
local function field(parent,title,value,change,integer,minimum)
 local box=card(parent);local t=label(box,title,11);t.TextColor3=muted;t.Position=UDim2.fromOffset(8,1);t.Size=UDim2.new(1,-16,0,17)
 local b=Instance.new("TextBox");b.Position=UDim2.fromOffset(8,20);b.Size=UDim2.new(1,-16,0,22);b.Text=tostring(value);b.ClearTextOnFocus=false;b.Font=Enum.Font.GothamBold;b.TextSize=14;b.TextColor3=brown;b.BackgroundColor3=Color3.fromRGB(255,246,222);b.Parent=box;round(b,6);local last=value
 connect(b.FocusLost,function()local n=tonumber((b.Text:gsub(",",".")));if n and n==n and n>0 and n<=1000000 then if integer then n=math.floor(n)end;if n>=(minimum or 0.0000001) then last=n;change(n)end end;b.Text=tostring(last)end)
end
local function unitButton(parent,which)
 local box=card(parent);local b=Instance.new("TextButton");b.BackgroundTransparency=1;b.TextColor3=brown;b.Font=Enum.Font.GothamBold;b.TextSize=13;b.Size=UDim2.fromScale(1,1);b.Parent=box
 local function ref()local i=which=="buy" and S.unit or S.sellUnit;b.Text="Unidad: "..units[i].."/s  ›" end
 connect(b.Activated,function()if which=="buy"then S.unit=S.unit%#units+1;S.buyMin=S.quantity*10^(3*S.unit)else S.sellUnit=S.sellUnit%#units+1;S.sellMin=S.sellQuantity*10^(3*S.sellUnit)end;ref()end);ref()
end
toggle(buy,"Iniciar compra",function()return S.buy end,function(v)S.buy=v;if v then S.priority=false;status("Iniciando busqueda...") else status("Compra automatica pausada") end;S.revision+=1 end)
for _,tier in ipairs({"Secret","Supreme","Celestial"})do local t=tier;toggle(buy,t,function()return S.buyTier[t]==true end,function(v)S.buyTier[t]=v end)end
toggle(buy,"Filtro de ingresos",function()return S.income end,function(v)S.income=v end)
toggle(buy,"Revender compras nuevas",function()return S.resale end,function(v)S.resale=v;if v then status("Reventa activa: solo compras nuevas")else S.buy=false;S.priority=false;S.revision+=1;status("Compra de mascotas pausada: reventa apagada")end end)
field(buy,"Ingreso minimo",1,function(n)S.quantity=n;S.buyMin=n*10^(3*S.unit)end,false);unitButton(buy,"buy")
field(buy,"Maximo por compra (P)",20,function(n)S.maxPrice=n end,true);field(buy,"Presupuesto total (P)",9999,function(n)S.budget=n end,true)
toggle(sell,"Venta de mi mochila",function()return S.sell end,function(v)S.sell=v end)
for _,tier in ipairs(levels)do local t=tier;toggle(sell,t,function()return S.sellTier[t]==true end,function(v)S.sellTier[t]=v end)end
field(sell,"Ingreso minimo",1,function(n)S.sellQuantity=n;S.sellMin=n*10^(3*S.sellUnit)end,false);unitButton(sell,"sell");field(sell,"Precio de venta (P)",30,function(n)S.sellPrice=n end,true)
toggle(priority,"Compra prioritaria",function()return S.priority end,function(v)S.priority=v;if v then S.buy=false end;S.revision+=1 end)
toggle(priority,"Hasta dos a la vez",function()return S.parallel end,function(v)S.parallel=v end)
local info=card(priority);local il=label(info,"Usa los filtros y presupuesto de Comprar. Compara ofertas semejantes.",12);il.Size=UDim2.new(1,-16,1,-8);il.Position=UDim2.fromOffset(8,4);il.TextWrapped=true
local warn=card(priority);local wl=label(warn,"Reventa: identifica compras nuevas; si hay duda, no vende.",12);wl.Size=UDim2.new(1,-16,1,-8);wl.Position=UDim2.fromOffset(8,4);wl.TextWrapped=true
toggle(prices,"Revender compras nuevas",function()return S.resale end,function(v)S.resale=v;if v then status("Reventa activa: solo compras nuevas")else S.buy=false;S.priority=false;S.revision+=1;status("Compra de mascotas pausada: reventa apagada")end end)
local repricingCard=card(prices);local repricingInfo=label(repricingCard,"Rebaja automatica: 1 P cada 10 min, si deja ganancia",12);repricingInfo.Size=UDim2.new(1,-16,1,-8);repricingInfo.Position=UDim2.fromOffset(8,4);repricingInfo.TextWrapped=true
local priceFields={
 {"Secret: hasta 500 B/s (P)","secretLow"},
 {"Secret: mas 500 B y menos 1 T (P)","secret500B"},
 {"Secret: 1 T hasta 1 Qi/s (P)","secretT"},
 {"Secret: mas de 1 Qi/s (P)","secretQi"},
 {"Supreme: hasta 1 T/s (P)","supremeLow"},
 {"Supreme: mas 1 T hasta 1 Qi/s (P)","supremeT"},
 {"Supreme: mas de 1 Qi/s (P)","supremeQi"},
 {"Celestial: hasta 1 T/s (P)","celestialLow"},
 {"Celestial: mas de 1 T/s (P)","celestialT"}
}
for _,entry in ipairs(priceFields)do
 local title,key=entry[1],entry[2]
 field(prices,title,resalePrices[key],function(n)resalePrices[key]=n end,true,10)
end
toggle(fruitPage,"Comprar frutas",function()return S.fruit end,function(v)S.fruit=v;if v then S.fruitPauseReason=nil else S.fruitPauseReason="Frutas pausadas" end;S.fruitRev+=1 end)
field(fruitPage,"Maximo por fruta (P)",30,function(n)S.fruitMax=n;S.fruitRev+=1 end,true)
field(fruitPage,"Presupuesto frutas (P)",9999,function(n)S.fruitBudget=n;S.fruitRev+=1 end,true)
toggle(fruitPage,"Revender frutas compradas",function()return S.fruitResale end,function(v)S.fruitResale=v;S.fruitRev+=1 end)
field(fruitPage,"Precio reventa fruta (P)",50,function(n)S.fruitPrice=n;S.fruitRev+=1 end,true,10)
local fruitCard=card(fruitPage);local fruitInfo=label(fruitCard,"Apagado; elegi frutas",12);fruitInfo.Size=UDim2.new(1,-16,1,-8);fruitInfo.Position=UDim2.fromOffset(8,4);fruitInfo.TextWrapped=true
local fruitList={}
for _,v in ipairs(config.Fruits)do if type(v)=="table" and type(v.Name)=="string" and type(v.XP)=="number" then table.insert(fruitList,v)end end
table.sort(fruitList,function(a,b)return a.XP>b.XP end)
local selectTop=card(fruitPage);local selectButton=Instance.new("TextButton");selectButton.Name="SeleccionarTopFrutas";selectButton.Size=UDim2.fromScale(1,1);selectButton.BackgroundTransparency=1;selectButton.TextColor3=brown;selectButton.Font=Enum.Font.GothamBold;selectButton.TextSize=12;selectButton.TextWrapped=true;selectButton.Text="Seleccionar solo las 2 mejores";selectButton.Parent=selectTop
connect(selectButton.Activated,function()
 for _,fruit in ipairs(fruitList)do S.fruitSelected[fruit.Name]=false end
 for i=1,math.min(2,#fruitList)do S.fruitSelected[fruitList[i].Name]=true end
 S.fruitRev+=1;for _,fn in ipairs(controls)do fn()end
end)
for _,v in ipairs(fruitList)do
 local name=v.Name
 local ok,xp=pcall(config.formatNumber,v.XP)
 local caption=name.." · "..tostring(ok and xp or v.XP).." XP"
 toggle(fruitPage,caption,function()return S.fruitSelected[name]==true end,function(value)S.fruitSelected[name]=value;S.fruitRev+=1 end)
end
toggle(training,"Entrenamiento automatico",function()return S.train end,function(v)S.train=v end)
local trainCard=card(training);local trainInfo=label(trainCard,"Apagado",12);trainInfo.Size=UDim2.new(1,-16,1,-8);trainInfo.Position=UDim2.fromOffset(8,4);trainInfo.TextWrapped=true
local trainHelp=card(training);local trainHelpText=label(trainHelp,"Camina al tronco de tu parcela y equipa el hacha. No compra mejoras.",12);trainHelpText.Size=UDim2.new(1,-16,1,-8);trainHelpText.Position=UDim2.fromOffset(8,4);trainHelpText.TextWrapped=true
local lastTrainingHit=0
local trainingRemote=folder.Remotes:FindFirstChild("TrainHit")
if trainingRemote and trainingRemote:IsA("RemoteEvent") then
 connect(trainingRemote.OnClientEvent,function(_,who)
  if tostring(who)==player.Name then lastTrainingHit=os.clock() end
 end)
end
task.spawn(function()
 local lastMove=0
 while alive do
  if not S.train then trainInfo.Text="Apagado";task.wait(1)
  else
   local char=player.Character
   local hum=char and char:FindFirstChildOfClass("Humanoid")
   local rootPart=char and char:FindFirstChild("HumanoidRootPart")
   local plotId=player:GetAttribute("PlotId")
   local plots=workspace:FindFirstChild("Plots")
   local plot=plots and plotId and plots:FindFirstChild("Plot"..tostring(plotId))
   local base=plot and plot:FindFirstChild("Base")
   local area=base and base:FindFirstChild("Training")
   local spot=area and area:FindFirstChild("TrainingSpot")
   if not (char and hum and hum.Health>0 and rootPart and spot and spot:IsA("BasePart"))then
    trainInfo.Text="Esperando personaje y tronco de tu parcela"
   else
    local delta=Vector3.new(rootPart.Position.X-spot.Position.X,0,rootPart.Position.Z-spot.Position.Z)
    if delta.Magnitude>8 then
     trainInfo.Text="Caminando al tronco de entrenamiento"
     if os.clock()-lastMove>4 then
      local direction=delta.Magnitude>.1 and delta.Unit or Vector3.new(0,0,1)
      local target=spot.Position+direction*6.5
      hum:MoveTo(Vector3.new(target.X,rootPart.Position.Y,target.Z))
      lastMove=os.clock()
     end
    else
     local axe=char:FindFirstChild("Axe")
     if not axe then
      local bag=player:FindFirstChildOfClass("Backpack")
      axe=bag and bag:FindFirstChild("Axe")
      if axe and axe:IsA("Tool")then hum:EquipTool(axe)end
     end
     if not axe or not axe:IsA("Tool")then trainInfo.Text="No se encontro el hacha"
     elseif os.clock()-lastTrainingHit<3 then trainInfo.Text="Entrenando: fuerza aumentando"
     else trainInfo.Text="Junto al tronco; esperando entrenamiento"end
    end
   end
   task.wait(1)
  end
 end
end)
local function ask(...)local ok,r=pcall(market.InvokeServer,market,...);return ok and r or nil end
-- El historial de costos se guarda en el dispositivo y por cuenta.
local HttpService=game:GetService("HttpService")
local journalPath="PurinReprice_"..tostring(player.UserId)..".json"
local journal={version=1,account=player.UserId,sequence=0,entries={}}
local journalReady=false
local function repricingNotice(message)
 repricingInfo.Text=message
 status(message)
end
local function saveRepricingJournal()
 if not journalReady then return false end
 journal.sequence=(tonumber(journal.sequence) or 0)+1
 local ok=pcall(function()
  local bytes=HttpService:JSONEncode(journal)
  writefile(journalPath,bytes)
  local check=HttpService:JSONDecode(readfile(journalPath))
  assert(type(check)=="table" and check.account==player.UserId and check.sequence==journal.sequence and type(check.entries)=="table","verificacion de archivo")
 end)
 if not ok then journalReady=false;repricingNotice("Rebaja pausada: no se pudo guardar el registro local") end
 return ok
end
do
 if type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function" then
  local ok,result=pcall(function()
   if isfile(journalPath) then
    local decoded=HttpService:JSONDecode(readfile(journalPath))
    assert(type(decoded)=="table" and decoded.version==1 and decoded.account==player.UserId and type(decoded.entries)=="table","archivo invalido")
    return decoded
   end
   return journal
  end)
  if ok then
   journal=result;journalReady=true
   if saveRepricingJournal() then
    local pending=false
    for _,entry in pairs(journal.entries)do if type(entry)=="table" and entry.phase~="listed" then pending=true;break end end
    if pending then repricingNotice("Revisa la mochila o el buzon: hay una rebaja pendiente")
    else repricingInfo.Text="Rebaja automatica: 1 P cada 10 min, si deja ganancia" end
   end
  else repricingNotice("Rebaja pausada: no se pudo leer el registro local")end
 else repricingNotice("Rebaja pausada: el executor no permite guardar el costo")end
end
local function listingFee(price)
 local rate=tonumber(marketSettings.ListFee)
 if not rate or rate<0 or rate~=rate then return nil end
 return rate>0 and math.max(1,math.ceil(price*rate)) or 0
end
local function profitableAfterReduction(entry,nextPrice)
 local tax=tonumber(marketSettings.Tax)
 local fee=listingFee(nextPrice)
 local minimum=tonumber(marketSettings.MinPrice) or 10
 if not tax or tax<0 or tax>=1 or not fee or type(entry.cost)~="number" or type(entry.feesPaid)~="number" or nextPrice<minimum then return false end
 return math.floor(nextPrice*(1-tax))-entry.cost-entry.feesPaid-fee>0
end
local function recordNewListing(listed,g,tier,cost,target)
 if not journalReady or type(listed.id)~="string" or type(cost)~="number" then return false end
 local fee=listingFee(target)
 if not fee then repricingNotice("Rebaja pausada: comision desconocida");return false end
 journal.entries[listed.id]={phase="listed",cost=cost,feesPaid=fee,price=target,postedAt=math.floor(workspace:GetServerTimeNow()),item={Name=g.Name,Tier=tier,Mutation=g.Mutation or "Normal",Giant=g.Giant or 0}}
 return saveRepricingJournal()
end
local function income(g)if known[g.Name]~=g.Tier then return nil end;local ok,v=pcall(config.petIncome,g.Tier,g.Mutation or "Normal",g.Giant or 0,g.Name);if ok and type(v)=="number" and v==v then return v end end
local function qualifies(g,tier)
 -- Solo comprar rarezas que tengan una regla de reventa cuando la reventa este activa.
 if S.resale then
  if tier~="Secret" and tier~="Supreme" and tier~="Celestial" then return false end
  if type(g.Name)~="string" then return false end
  local ok,isLocked=pcall(locked.isPetLocked,g.Name)
  if not ok or isLocked or registry.isTitan(g.Name) then return false end
 end
 local price=g.Lowest;local inc=income(g)
 return (S.buyTier[tier] or (S.income and inc and inc>S.buyMin)) and type(price)=="number" and price>=10 and price<=S.maxPrice and type(g.Key)=="string" and (g.Count or 0)>(g.Mine or 0)
end
local recent={}
local function resalePrice(tier,amount)
 if type(amount)~="number" or amount~=amount or amount<0 then return nil end
 if tier=="Secret" then
  if amount>1e18 then return resalePrices.secretQi elseif amount>=1e12 then return resalePrices.secretT elseif amount>5e11 then return resalePrices.secret500B else return resalePrices.secretLow end
 elseif tier=="Supreme" then
  if amount>1e18 then return resalePrices.supremeQi elseif amount>1e12 then return resalePrices.supremeT else return resalePrices.supremeLow end
 elseif tier=="Celestial" then
  if amount>1e12 then return resalePrices.celestialT else return resalePrices.celestialLow end
 end
 return nil
end
local function petSnapshot()
 local bag=player:FindFirstChildOfClass("Backpack")
 if not bag then return nil end
 local ids={}
 for _,container in pairs({bag,player.Character})do
  if container then for _,t in ipairs(container:GetChildren())do
   if t:IsA("Tool") then local id=t:GetAttribute("PetId");if type(id)=="string" then ids[id]=t end end
  end end
 end
 return ids
end
local function identifyBought(before,g,tier)
 if not before then return nil,"mochila no disponible" end
 for i=1,48 do
  if not alive or not S.resale then return nil,"reventa detenida" end
  local after=petSnapshot()
  if after then
   local found,count=nil,0
   for id,t in pairs(after)do if not before[id] then count+=1;found=t end end
   if count>1 then return nil,"llegaron varias mascotas; identifica manualmente" end
   if count==1 then
    if found:GetAttribute("PetSpecies")~=g.Name or found:GetAttribute("PetTier")~=tier
     or (found:GetAttribute("PetMutation") or "Normal")~=(g.Mutation or "Normal")
     or (found:GetAttribute("PetGiant") or 0)~=(g.Giant or 0) then
     return nil,"la mascota nueva no coincide con la compra"
    end
    local value=found:GetAttribute("PetIncome")
    if type(value)=="number" and value==value then return found end
   end
  end
  task.wait(.25)
 end
 return nil,"mascota aun no identificada"
end
local function waitForMarketSpace(keepWaiting)
 local configured=tonumber(marketSettings.MaxListings)
 local maximum=(configured and configured>=1) and math.floor(configured) or 10
 while alive and keepWaiting() do
  local mine=ask("mine",true)
  if not alive or not keepWaiting() then return false end
  if mine and mine.ok and type(mine.listings)=="table" then
   local count=#mine.listings
   if count<maximum and mine.pending~=true then return true end
   if count>=maximum then status("Mercado lleno ("..count.."/"..maximum.."); esperando espacio")
   else status("Mercado procesando cambios; esperando espacio")end
  else
   status("Esperando respuesta del Mercado antes de publicar")
  end
  task.wait(8)
 end
 return false
end
local function fruitSnapshot()
 local bag=player:FindFirstChildOfClass("Backpack")
 if not bag then return nil end
 local ids={}
 for _,container in pairs({bag,player.Character})do if container then
  for _,t in ipairs(container:GetChildren())do if t:IsA("Tool") then
   local id=t:GetAttribute("Uid")
   if type(id)=="string" and type(t:GetAttribute("Fruit"))=="string" then ids[id]=t end
  end end
 end end
 return ids
end
local function findBoughtFruit(before,g)
 if not before then return nil,"mochila no disponible" end
 for i=1,48 do
  if not alive or not S.fruitResale then return nil,"reventa desactivada" end
  local after=fruitSnapshot()
  if after then
   local item,count=nil,0
   for id,t in pairs(after)do if not before[id]then count+=1;item=t end end
   if count>1 then return nil,"llego mas de una fruta" end
   if count==1 then
    if item:GetAttribute("Fruit")~=g.Name or (item:GetAttribute("Mutation") or "Normal")~=(g.Mutation or "Normal") or (item:GetAttribute("Giant") or 0)~=(g.Giant or 0) then return nil,"la fruta no coincide con la compra" end
    if item:GetAttribute("Secured")==true then return item end
   end
  end
  task.wait(.25)
 end
 return nil,"revisa mochila y buzon"
end
local function pauseFruit(message)
 S.fruit=false;S.fruitRev+=1;S.fruitPauseReason=message;fruitInfo.Text=message
 for _,refresh in ipairs(controls)do refresh()end
end
local function resellFruit(before,g,cost,target)
 local item,reason=findBoughtFruit(before,g)
 if not item then pauseFruit("Compra pausada: "..tostring(reason));return end
 local bag=player:FindFirstChildOfClass("Backpack");local id=item:GetAttribute("Uid")
 if not bag or item.Parent~=bag or type(id)~="string" or before[id] or item:GetAttribute("Locked")==true or item:GetAttribute("GiantEggId")~=nil or item:GetAttribute("Secured")~=true then pauseFruit("Fruta no disponible para publicar");return end
 local fee=listingFee(target);local tax=tonumber(marketSettings.Tax);local min=tonumber(marketSettings.MinPrice) or 10
 if not fee or not tax or target<min or math.floor(target*(1-tax))-fee-cost<=0 then pauseFruit("Reventa omitida: sin margen");return end
 fruitInfo.Text="Publicando "..g.Name.." por "..target.." P"
 local answer;local saving=0
 while alive and S.fruitResale do
  if item.Parent~=bag or item:GetAttribute("Uid")~=id or item:GetAttribute("Locked")==true then pauseFruit("Fruta ya no disponible; revisa mochila");return end
  answer=ask("sell",item,"Fruit","Points",target)
  if not answer then pauseFruit("Publicacion incierta; revisa el Mercado");return end
  if answer.ok and answer.code=="Listed" then break end
  if answer.code=="Saving" then saving+=1;if saving>=10 then break end;fruitInfo.Text="Esperando que se guarde la fruta";task.wait(2)
  elseif answer.code=="Full" then
   fruitInfo.Text="Mercado lleno; esperando espacio";task.wait(8)
   local space=waitForMarketSpace(function()return S.fruitResale and item.Parent==bag and item:GetAttribute("Uid")==id end)
   if not space then pauseFruit("Revisa la fruta pendiente en mochila");return end
  else break end
 end
 if not alive or not S.fruitResale then return end
 if not answer or not answer.ok or answer.code~="Listed" then pauseFruit("No se publico la fruta: "..tostring(answer and answer.code));return end
 fruitInfo.Text="Publicada "..g.Name.." por "..target.." P"
 task.wait(2)
 local mine=ask("mine",true)
 if mine and mine.ok then for _,v in ipairs(mine.listings or {})do if v.Id==answer.id then
  if v.Shown==true then fruitInfo.Text="Publicada "..g.Name..": visible"
  elseif v.Shown==false then fruitInfo.Text="Publicada "..g.Name..": oculta; "..tostring(v.Ahead or 0).." delante" end
  break
 end end end
end
task.spawn(function()
 local i=0
 local fruitRecent={}
 while alive do
  if not S.fruit then fruitInfo.Text=S.fruitPauseReason or "Frutas pausadas";task.wait(.5)
  elseif S.repricing then fruitInfo.Text="Esperando republicacion";task.wait(.5)
  elseif S.fruitResale and S.tracking then fruitInfo.Text="Esperando operacion anterior";task.wait(.5)
  else
   local selected={}
   for _,f in ipairs(fruitList)do if S.fruitSelected[f.Name]then table.insert(selected,f)end end
   local left=math.max(0,S.fruitBudget-S.fruitSpent-S.fruitReserved)
   local wallet=math.max(0,(tonumber(player:GetAttribute("TimePoints"))or 0)-S.reserved)
   if #selected==0 then fruitInfo.Text="Selecciona al menos una fruta";task.wait(1)
   elseif S.fruitMax<10 then fruitInfo.Text="Precio maximo minimo: 10 P";task.wait(1)
   elseif left<10 then fruitInfo.Text="Presupuesto insuficiente: "..left.." P";task.wait(1)
   elseif wallet<10 then fruitInfo.Text="Saldo disponible insuficiente";task.wait(1)
   else
    i=i%#selected+1;local f=selected[i];local rev=S.fruitRev
    fruitInfo.Text="Buscando "..f.Name
    local response=ask("groups","Fruit","Points",f.Name,true)
    if alive and S.fruit and not S.repricing and rev==S.fruitRev and response and response.ok and type(response.groups)=="table"then
     for _,g in ipairs(response.groups)do
      local price=g.Lowest;local key=f.Name.."|"..tostring(g.Key)
      local cap=math.floor(math.min(S.fruitMax,S.fruitBudget-S.fruitSpent-S.fruitReserved,(tonumber(player:GetAttribute("TimePoints"))or 0)-S.reserved))
      local fee=listingFee(S.fruitPrice);local tax=tonumber(marketSettings.Tax)
      local profitable=not S.fruitResale or (fee and tax and math.floor(S.fruitPrice*(1-tax))-fee-cap>0)
      if S.fruitSelected[f.Name] and g.Name==f.Name and type(g.Key)=="string" and type(price)=="number" and price>=10 and price<=cap and (g.Count or 0)>(g.Mine or 0) and profitable and (not fruitRecent[key] or os.clock()-fruitRecent[key]>4) and not (S.fruitResale and S.tracking)then
       local track=S.fruitResale;local before
       if track then
        S.tracking=true
        local space=waitForMarketSpace(function()return S.fruit and S.fruitResale and rev==S.fruitRev end)
        if not space then S.tracking=false;break end
        if not alive or not S.fruit or not S.fruitResale or rev~=S.fruitRev then S.tracking=false;break end
        before=fruitSnapshot()
        if not before then S.tracking=false;pauseFruit("Mochila no disponible");break end
       end
       cap=math.floor(math.min(S.fruitMax,S.fruitBudget-S.fruitSpent-S.fruitReserved,(tonumber(player:GetAttribute("TimePoints"))or 0)-S.reserved))
       if cap<price or cap<10 then if track then S.tracking=false end;break end
       local target=S.fruitPrice
       local fee2=listingFee(target);local tax2=tonumber(marketSettings.Tax)
       if track and (not fee2 or not tax2 or math.floor(target*(1-tax2))-fee2-cap<=0)then S.tracking=false;fruitInfo.Text="Precio de reventa sin margen";break end
       fruitRecent[key]=os.clock();S.fruitReserved+=cap;S.reserved+=cap
       fruitInfo.Text="Comprando "..f.Name.." por hasta "..cap.." P"
       local used=price
       local result=ask("buyCheapest","Fruit","Points",f.Name,g.Key,price)
       if result and (result.code=="Gone" or result.code=="PriceUp") and alive and S.fruit and rev==S.fruitRev then
        local offers=ask("offers","Fruit","Points",f.Name,g.Key,1)
        if offers and offers.ok then
         local best
         for _,o in ipairs(offers.entries or {})do if not o.Mine and type(o.Id)=="string" and type(o.Price)=="number" and o.Price>=10 and o.Price<=cap and (not best or o.Price<best.Price)then best=o end end
         if best and alive and S.fruit and rev==S.fruitRev then used=best.Price;result=ask("buy",best.Id,"Points",best.Price)end
        end
       end
       if result and (result.code=="Bought" or result.code=="Inbox")then
        S.fruitSpent+=used;fruitInfo.Text="Comprada "..f.Name.." · "..used.." P"
        if track and result.code=="Bought" and S.fruitResale then
         local ok,err=pcall(resellFruit,before,g,used,target)
         if not ok then pauseFruit("Error en reventa; revisa la mochila");warn(err)end
        elseif track and result.code=="Inbox"then pauseFruit("Fruta en buzon; revisa antes de revender")end
       elseif not result then
        S.fruit=false;S.buy=false;S.priority=false;S.fruitRev+=1;S.revision+=1;S.fruitPauseReason="Compra incierta; revisa saldo e inventario";fruitInfo.Text=S.fruitPauseReason
        for _,refresh in ipairs(controls)do refresh()end
       else fruitInfo.Text="Fruta: "..tostring(result.code)end
       S.fruitReserved-=cap;S.reserved-=cap;if track then S.tracking=false end
       task.wait(1.5);break
      end
     end
    elseif alive and S.fruit and rev==S.fruitRev and (not response or not response.ok)then fruitInfo.Text="Mercado ocupado; reintentando";task.wait(1)end
    task.wait(math.max(.5,2.1/math.min(#selected,5)))
   end
  end
 end
end)
local function resellBought(before,g,tier,cost)
 local item,reason=identifyBought(before,g,tier)
 if not item then S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada; reventa omitida: "..tostring(reason));for _,fn in ipairs(controls)do fn()end;return end
 local bag=player:FindFirstChildOfClass("Backpack")
 local id=item:GetAttribute("PetId")
 local amount=item:GetAttribute("PetIncome")
 local target=resalePrice(tier,amount)
 if not alive or not S.resale then return end
 if not bag or item.Parent~=bag or type(id)~="string" or before[id] or item:GetAttribute("Locked")==true then
  S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada: mascota no disponible en mochila");for _,fn in ipairs(controls)do fn()end;return
 end
 local valid,unavailable=pcall(locked.isPetLocked,g.Name)
 if not valid or unavailable or registry.isTitan(g.Name) or not target then S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada: mascota no habilitada");for _,fn in ipairs(controls)do fn()end;return end
 local conservativeNet=target-math.max(1,math.ceil(target*.02))-math.ceil(target*.05)-cost
 if conservativeNet<=0 then S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada: reventa sin margen");for _,fn in ipairs(controls)do fn()end;return end
 status("Publicando "..g.Name.." por "..target.." P")
 local listed
 local savingAttempts=0
 while alive and S.resale do
  if item.Parent~=bag or item:GetAttribute("PetId")~=id or item:GetAttribute("Locked")==true then
   S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada: mascota ya no disponible");for _,fn in ipairs(controls)do fn()end;return
  end
  listed=ask("sell",id,"Pet","Points",target)
  if not listed then S.resale=false;S.buy=false;S.priority=false;S.revision+=1;status("Compra y reventa pausadas: respuesta incierta");for _,fn in ipairs(controls)do fn()end;return end
  if listed.ok and listed.code=="Listed" then break end
  if listed.code=="Full" then
   status("Mercado lleno; esperando espacio para "..g.Name)
   task.wait(8)
   local available=waitForMarketSpace(function()
    return S.resale and item.Parent==bag and item:GetAttribute("PetId")==id and item:GetAttribute("Locked")~=true
   end)
   if not available then status("Reventa detenida: mascota pendiente en mochila");return end
   status("Espacio disponible; reintentando "..g.Name)
  elseif listed.code=="Saving" then
   savingAttempts+=1
   if savingAttempts>=10 then break end
   status("Esperando que el juego guarde "..g.Name.." ("..savingAttempts.."/10)")
   task.wait(2)
  else break end
 end
 if not alive or not S.resale then return end
 if not listed.ok or listed.code~="Listed" then
  S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada; no se publico "..g.Name..": "..tostring(listed.code));for _,fn in ipairs(controls)do fn()end;return
 end
 status("Publicado "..g.Name.." por "..target.." P")
 if not recordNewListing(listed,g,tier,cost,target) then repricingNotice("Publicada; no se guardo el costo para la rebaja automatica") end
 task.wait(2)
 local mine=ask("mine",true)
 if mine and mine.ok and type(mine.listings)=="table" then
  for _,v in ipairs(mine.listings)do if v.Id==listed.id then
   if v.Shown==true then status("Publicado "..g.Name..": visible")
   elseif v.Shown==false then status("Publicado "..g.Name..": oculto; hay "..tostring(v.Ahead or 0).." ofertas delante")
   end
   break
  end end
 end
end
local function submit(g,tier,rev)
 if not alive or S.repricing or rev~=S.revision or not (S.buy or S.priority)then return end
 local price=g.Lowest;local limit=math.min(S.budget-S.spent-S.petReserved,(tonumber(player:GetAttribute("TimePoints"))or 0)-S.reserved);if price>limit then return end
 local track=S.resale
 if track and S.tracking then return end
 local before
 if track then
  S.tracking=true
  local available=waitForMarketSpace(function()
   return S.resale and rev==S.revision and (S.buy or S.priority)
  end)
  if not available then S.tracking=false;return end
  if not alive or not S.resale or rev~=S.revision or not (S.buy or S.priority) then S.tracking=false;return end
  local currentLimit=math.min(S.budget-S.spent-S.petReserved,(tonumber(player:GetAttribute("TimePoints"))or 0)-S.reserved)
  if price>currentLimit or price>S.maxPrice then S.tracking=false;return end
  before=petSnapshot()
  if not before then S.tracking=false;status("Compra pausada: mochila no disponible");return end
 end
 S.petReserved+=price;S.reserved+=price;status("Comprando "..g.Name.." por "..price.." P")
 local answer=ask("buyCheapest","Pet","Points",tier,g.Key,price)
 if answer and (answer.code=="Bought" or answer.code=="Inbox")then
  S.spent+=price;status("Comprado "..g.Name.." · "..price.." P · "..answer.code)
  if track and S.resale and answer.code=="Bought" then
   local ok,err=pcall(resellBought,before,g,tier,price)
   if not ok then S.resale=false;S.buy=false;S.priority=false;S.revision+=1;status("Compra y reventa pausadas por error");for _,fn in ipairs(controls)do fn()end;warn(err)end
  elseif track and answer.code=="Inbox" then S.buy=false;S.priority=false;S.revision+=1;status("Compra pausada: mascota en buzon; reventa omitida");for _,fn in ipairs(controls)do fn()end end
 elseif not answer then S.buy=false;S.priority=false;S.fruit=false;S.fruitPauseReason="Compra de mascota incierta; revisa el inventario";S.fruitRev+=1;S.revision+=1;status("Respuesta incierta; revisa tu inventario");for _,fn in ipairs(controls)do fn()end
 else status("Compra: "..tostring(answer.code))end
 S.petReserved-=price;S.reserved-=price
 if track then S.tracking=false end
end
task.spawn(function()
 local i=0
 while alive do
  if S.buy and not S.repricing then
   local remaining=math.max(0,S.budget-S.spent-S.petReserved)
   local balance=math.max(0,tonumber(player:GetAttribute("TimePoints")) or 0)
   local hasFilter=S.income or S.buyTier.Secret or S.buyTier.Supreme or S.buyTier.Celestial
   if not hasFilter then
    status("Activa una rareza o el filtro de ingresos para buscar")
    task.wait(1)
   elseif S.maxPrice<10 then
    status("El maximo por compra debe ser al menos 10 P")
    task.wait(1)
   elseif remaining<10 then
    status("Esperando presupuesto: quedan "..remaining.." P; minimo 10 P")
    task.wait(1)
   elseif balance<10 then
    status("Esperando saldo: tienes "..balance.." P; minimo 10 P")
    task.wait(1)
   else
    i=i%#levels+1;local tier=levels[i]
    if (S.buyTier[tier] or S.income) and (not S.resale or tier=="Secret" or tier=="Supreme" or tier=="Celestial") then
     local revision=S.revision
     status("Buscando "..tier.." · presupuesto disponible: "..remaining.." P")
     local r=ask("groups","Pet","Points",tier,true)
     if alive and S.buy and revision==S.revision and r and r.ok then
      for _,g in ipairs(r.groups or {})do
       local key=tier.."|"..tostring(g.Key)
       if qualifies(g,tier) and not S.buyBusy and (not recent[key] or os.clock()-recent[key]>2.5) then
        recent[key]=os.clock();S.buyBusy=true;submit(g,tier,revision);S.buyBusy=false
        task.wait(1.5)
        break
       end
      end
     elseif alive and S.buy and revision==S.revision and (not r or not r.ok) then
      status("Mercado ocupado; reintentando...")
      task.wait(1)
     end
    end
    task.wait(.5)
   end
  else
   task.wait(.4)
  end
 end
end)
task.spawn(function()
 while alive do
  if S.priority and not S.repricing then
   local revision=S.revision;local candidates={}
   for _,tier in ipairs(levels)do if not alive or not S.priority or revision~=S.revision then break end;if (S.buyTier[tier] or S.income) and (not S.resale or tier=="Secret" or tier=="Supreme" or tier=="Celestial") then local r=ask("groups","Pet","Points",tier,true);if r and r.ok then for _,g in ipairs(r.groups or {})do if qualifies(g,tier)then table.insert(candidates,{g=g,tier=tier})end end end;task.wait(2.1)end end
   local ranked={}
   for i=1,math.min(#candidates,8)do if not alive or not S.priority or revision~=S.revision then break end;local x=candidates[i];local r=ask("offers","Pet","Points",x.tier,x.g.Key,1);local prices={};if r and r.ok then for _,o in ipairs(r.entries or {})do if not o.Mine and type(o.Price)=="number" and o.Price>x.g.Lowest then table.insert(prices,o.Price)end end end;if #prices>=2 then table.sort(prices);local ref=prices[math.ceil(#prices/2)];x.score=(ref-x.g.Lowest)/ref;table.insert(ranked,x)end;task.wait(2.1)end
   table.sort(ranked,function(a,b)return a.score>b.score end)
   if alive and S.priority and revision==S.revision then
    local chosen={};local reserve=0;local available=math.min(S.budget-S.spent-S.petReserved,(tonumber(player:GetAttribute("TimePoints"))or 0)-S.reserved)
    for _,x in ipairs(ranked)do if #chosen>=((S.parallel and not S.resale) and 2 or 1)then break end;if reserve+x.g.Lowest<=available then reserve+=x.g.Lowest;table.insert(chosen,x)end end
    if #chosen==0 then status("Sin ofertas comparables dentro del presupuesto")else local left=#chosen;for _,x in ipairs(chosen)do task.spawn(function()submit(x.g,x.tier,revision);left-=1 end)end;while alive and left>0 do task.wait(.2)end end
   end
   task.wait(3)
  else task.wait(.5)end
 end
end)
local attempted={}
task.spawn(function()
 while alive do
  if S.sell and not S.repricing then
   local bag=player:FindFirstChildOfClass("Backpack");local chosen
   if bag then for _,t in ipairs(bag:GetChildren())do if t:IsA("Tool")then local id=t:GetAttribute("PetId");local name=t:GetAttribute("PetSpecies");local tier=t:GetAttribute("PetTier");local inc=t:GetAttribute("PetIncome");local ok,l=pcall(locked.isPetLocked,name);if type(id)=="string" and not attempted[id] and S.sellTier[tier] and t:GetAttribute("Locked")~=true and ok and not l and not registry.isTitan(name) and type(inc)=="number" and inc==inc and inc>=S.sellMin then chosen={id=id,name=name};break end end end end
   if chosen and S.sellPrice>=10 then
    attempted[chosen.id]=true;status("Publicando "..chosen.name.." por "..S.sellPrice.." P")
    S.sellBusy=true
    local r=ask("sell",chosen.id,"Pet","Points",S.sellPrice)
    S.sellBusy=false
    if r and not r.ok and (r.code=="Full" or r.code=="Saving") then
     attempted[chosen.id]=nil
     if r.code=="Full" then
      status("Mercado lleno; esperando espacio para vender")
      task.wait(8)
      waitForMarketSpace(function()return S.sell end)
     else
      status("Esperando que se guarde la mascota")
     end
    elseif not r or not r.ok then
     S.sell=false;status("Venta pausada: "..tostring(r and r.code or "sin respuesta"));for _,fn in ipairs(controls)do fn()end
    else status("Publicacion: "..tostring(r.code))end
   elseif S.sellPrice<10 then S.sell=false;status("Precio minimo: 10 P");for _,fn in ipairs(controls)do fn()end
   else status("Sin mascotas de mochila que coincidan")end
   task.wait(3.5)
  else task.wait(.5)end
 end
end)
-- Solo toca publicaciones con costo registrado por este script en este dispositivo.
local function markRepricingForReview(entry,message)
 S.buy=false;S.priority=false;S.revision+=1;for _,fn in ipairs(controls)do fn()end
 entry.phase="review"
 if journalReady then saveRepricingJournal()end
 repricingNotice(message)
end
local function waitForReturnedPet(before,expected)
 if not before then return nil,"mochila no disponible" end
 for i=1,48 do
  if not alive then return nil,"script cerrado" end
  local after=petSnapshot()
  if after then
   local found,count=nil,0
   for id,t in pairs(after)do if not before[id] then count+=1;found=t end end
   if count>1 then return nil,"llegaron varias mascotas" end
   if count==1 then
    if found:GetAttribute("PetSpecies")~=expected.Name or found:GetAttribute("PetTier")~=expected.Tier
     or (found:GetAttribute("PetMutation") or "Normal")~=(expected.Mutation or "Normal")
     or (found:GetAttribute("PetGiant") or 0)~=(expected.Giant or 0) then return nil,"la mascota no coincide" end
    return found
   end
  end
  task.wait(.25)
 end
 return nil,"revisa la mochila y el buzon"
end
local function repriceOne(oldId,entry,listing)
 if not journalReady or type(entry)~="table" or entry.phase~="listed" or type(entry.item)~="table" then return end
 local oldPrice=tonumber(entry.price)
 if not oldPrice or oldPrice~=listing.Price or listing.Currency~="Points" then return end
 local nextPrice=oldPrice-1
 if not profitableAfterReduction(entry,nextPrice) then repricingInfo.Text="Precio minimo rentable alcanzado para "..tostring(entry.item.Name);return end
 local before=petSnapshot()
 if not before then repricingNotice("Rebaja en espera: mochila no disponible");return end
 entry.phase="cancelling";entry.nextPrice=nextPrice
 if not saveRepricingJournal() then return end
 if not alive then return end
 repricingNotice("Quitando "..entry.item.Name.." para bajar 1 P")
 local result=ask("cancel",oldId)
 if not result then markRepricingForReview(entry,"Rebaja incierta: revisa el Mercado y la mochila");return end
 if result.code=="Sold" then
  journal.entries[oldId]=nil;saveRepricingJournal();repricingNotice(entry.item.Name.." se vendio antes de la rebaja");return
 end
 if not result.ok or result.code~="Returned" then markRepricingForReview(entry,"Revisa "..entry.item.Name..": "..tostring(result.code));return end
 entry.phase="returned"
 if not saveRepricingJournal() then return end
 local item,reason=waitForReturnedPet(before,entry.item)
 if not item then markRepricingForReview(entry,"Rebaja detenida: "..tostring(reason));return end
 local bag=player:FindFirstChildOfClass("Backpack")
 local id=item:GetAttribute("PetId")
 if not bag or item.Parent~=bag or type(id)~="string" or before[id] or item:GetAttribute("Locked")==true then markRepricingForReview(entry,"Revisa la mascota devuelta antes de publicarla");return end
 entry.phase="relisting"
 if not saveRepricingJournal() then return end
 local answer
 local saving=0
 while alive do
  if item.Parent~=bag or item:GetAttribute("PetId")~=id or item:GetAttribute("Locked")==true then markRepricingForReview(entry,"Mascota devuelta no disponible; revisa la mochila");return end
  answer=ask("sell",id,"Pet","Points",nextPrice)
  if not answer then markRepricingForReview(entry,"Publicacion incierta: revisa el Mercado y la mochila");return end
  if answer.ok and answer.code=="Listed" then break end
  if answer.code=="Saving" then
   saving+=1;if saving>=10 then break end
   repricingInfo.Text="Esperando que se guarde "..entry.item.Name;task.wait(2)
  elseif answer.code=="Full" then
   repricingInfo.Text="Mercado lleno; esperando para volver a publicar";task.wait(8)
   if not waitForMarketSpace(function()return item.Parent==bag and item:GetAttribute("PetId")==id and item:GetAttribute("Locked")~=true end) then markRepricingForReview(entry,"Revisa la mascota pendiente en tu mochila");return end
  else break end
 end
 if not alive then return end
 if not answer or not answer.ok or answer.code~="Listed" or type(answer.id)~="string" then markRepricingForReview(entry,"No se pudo volver a publicar: "..tostring(answer and answer.code));return end
 local fee=listingFee(nextPrice)
 if not fee then markRepricingForReview(entry,"Revisa la publicacion: comision desconocida");return end
 journal.entries[oldId]=nil
 entry.phase="listed";entry.nextPrice=nil;entry.price=nextPrice;entry.feesPaid+=fee;entry.postedAt=math.floor(workspace:GetServerTimeNow())
 journal.entries[answer.id]=entry
 if saveRepricingJournal() then repricingNotice(entry.item.Name.." publicada a "..nextPrice.." P") end
end
task.spawn(function()
 while alive do
  task.wait(20)
  if alive and journalReady and not S.repricing and not S.tracking and not S.buyBusy and not S.sellBusy and S.reserved==0 then
   local hasCandidate=false
   for _,entry in pairs(journal.entries)do if type(entry)=="table" and entry.phase=="listed" then hasCandidate=true;break end end
   if hasCandidate then
    local mine=ask("mine",true)
    if mine and mine.ok and type(mine.listings)=="table" and not mine.pending then
     local now=tonumber(mine.now) or math.floor(workspace:GetServerTimeNow())
     for _,listing in ipairs(mine.listings)do
      local id=listing.Id
      local entry=type(id)=="string" and journal.entries[id] or nil
      if type(entry)=="table" and entry.phase=="listed" and listing.Step=="Open" and type(entry.postedAt)=="number" and now-entry.postedAt>=600 and profitableAfterReduction(entry,(tonumber(entry.price) or 0)-1) then
       if not S.tracking and not S.buyBusy and not S.sellBusy and S.reserved==0 then
        S.repricing=true
        local ok,err=pcall(repriceOne,id,entry,listing)
        S.repricing=false
        if not ok then markRepricingForReview(entry,"Rebaja detenida; revisa la publicacion");warn(err)end
       end
       break
      end
     end
    end
   end
  end
 end
end)
connect(Run.Heartbeat,function()if alive then resize()end end)
