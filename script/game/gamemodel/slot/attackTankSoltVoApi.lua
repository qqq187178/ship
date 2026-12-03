require "luascript/script/config/gameconfig/alienMineCfg"

attackTankSoltVoApi={
     allAttackTankSlots={},
     refreshTimeTab={[1]=1,[5]=5,[15]=15,[30]=30,[60]=60},
     refreshTime={},
     -- 异星矿场的队列
     alienMinesTankSlots={},

     goldMineRefreshTime={}, --处理金矿消失

     adCollectIsRefreshTime = 0, -- 军团海域采集上一次同步数据的时间戳

     aD_sync_time = {}, -- 海域争夺战队列返回数据错误之后重新请求次数

     allAttackTankSlotsHasGather = nil, -- 新的出征队列，包含全服所有军团大队伍的已经出征的集结队列

     gatherSyncLastTime = nil, -- 集结队列同步时间戳

     cronAttackFlag = false, -- 是否正在等待加速请求返回，防止多次请求

     require "luascript/script/game/gamemodel/slot/attackTankSoltVo"
}
function attackTankSoltVoApi:clear()
    
    for k,v in pairs(self.allAttackTankSlots) do
        v=nil
    end
    self.allAttackTankSlots=nil
    self.allAttackTankSlots={}

    if self.allAttackTankSlotsHasGather then
        for k,v in pairs(self.allAttackTankSlotsHasGather) do
            self.allAttackTankSlotsHasGather[k] = nil
            v = nil
        end
        self.allAttackTankSlotsHasGather=nil
    end

    self.goldMineRefreshTime={} --处理金矿消失
    for k,v in pairs(self.alienMinesTankSlots) do
        v=nil
    end
    self.alienMinesTankSlots=nil
    self.alienMinesTankSlots={}
	self.adCollectIsRefreshTime = 0
    self.aD_sync_num = {}
    self.cronAttackFlag = false
end

-- aGather=true 返回自己的出征队列+全服的集结出征队列
function attackTankSoltVoApi:getAllAttackTankSlots(aGather)
    if aGather==true then
        if self.allAttackTankSlotsHasGather==nil then
            self.allAttackTankSlotsHasGather = G_clone(self.allAttackTankSlots)
            armyGatherVoApi:addAllGatherSlotToAttackSlot(self.allAttackTankSlotsHasGather)
            return self.allAttackTankSlotsHasGather
        end
        return self.allAttackTankSlotsHasGather
    else
        return self.allAttackTankSlots
    end
end

-- 刷新包含全服集结队列的所有队列
function attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
    self.allAttackTankSlotsHasGather = nil
    self:getAllAttackTankSlots(true)
end

function attackTankSoltVoApi:sortAllAttackTankSlots()
    if self.allAttackTankSlots~=nil then
        table.sort(self.allAttackTankSlots,function(a,b) return a.slotId<b.slotId end)
    end
end

function attackTankSoltVoApi:getAllAttackTankSlotsHelpNum()
    local num=0 
    
    for k,v in pairs(self.allAttackTankSlots) do
        if v.isHelp==1 then
            num=num+1
        end
    end
    return num
end

-- 同步出征队列
function attackTankSoltVoApi:syncAttackSlotData(list)
    -- 先处理自己的个人行军队列
    for k,v in pairs(list) do
        local slotId=tonumber(RemoveFirstChar(k))
        self:add(slotId,v)
    end
    -- -- 数据回来之后，将集结的大队伍出征队列加入到自己的attackSlot里面，用于展示行军队列
    -- local gatherId = armyGatherVoApi:getMyTeamId()
    -- if gatherId then
    --     local slotVo = armyGatherVoApi:getAllGatherSlot(gatherId)
    --     if slotVo then
    --         self:add(tonumber(RemoveFirstChar(gatherId)),slotVo)
    --     end
    --     self:refreshAllAttackTankSlotsHasGather()
    -- end
    self:refreshAllAttackTankSlotsHasGather()
end

--添加坦克进攻队列
function attackTankSoltVoApi:add(slotId,data)
    -- -- 如果集结队列（大队伍）已经出发，则需要扣掉队员的驻扎队列，换成大队伍出征队列
    -- if armyGatherVoApi:checkAllianceGatherSlotFlag(data)==2 then
    --     if data.gatheret and data.bs==nil then -- data.bs=返航时间戳，没有代表前进
    --         -- gatheret=集结队伍出发时间，如果小于当前时间，说明大队伍已经出征，需要去请求queue
    --         if data.gatheret<=base.serverTime then
    --             armyGatherVoApi:addWaitProcessSlot(data)
    --             do return end
    --         end
    --     end
    -- end
    local wslotVo = self:newAttackSlotVo(slotId,data)
    table.insert(self.allAttackTankSlots,wslotVo)
end

function attackTankSoltVoApi:newAttackSlotVo(slotId,data)
    local wslotVo=attackTankSoltVo:new()
    wslotVo:initData(slotId,data)
    if self.refreshTime[slotId]==nil then
        self.refreshTime[slotId]=0
    end
    if data.goldMine then --有goldMine字段的话，说明该矿当前是金矿
        self.goldMineRefreshTime[slotId]=0
    end
    return wslotVo
end
function attackTankSoltVoApi:getLeftResAndTotalResBySlotId(id)
    local attackVo;
    for k,v in pairs(self.allAttackTankSlots) do
        if v.slotId==id then
            attackVo=v
        end
    end

    require "luascript/script/config/gameconfig/island"
    local type=tonumber(attackVo.type)
    local adSpeed = attackVo.speed
    local level=tonumber(attackVo.level)
    local scoutRes=nil
    local richLvAdd=worldBaseVoApi:getRichMineAdd(attackVo.heatLv)
    if type==9 and adSpeed then -- 军团领地矿点采集
        scoutRes=math.ceil(tonumber(adSpeed)/3600)
        scoutRes=scoutRes*richLvAdd
    elseif islandCfg ~= nil and islandCfg[type] ~=nil and islandCfg[type][level] ~=nil and islandCfg[type][level].resource ~= nil then
        scoutRes=math.ceil(tonumber(islandCfg[type][level].resource)/3600)
        scoutRes=scoutRes*richLvAdd
    end

    --vate后台传的采集速度，已经计算过除了活动外的各种加成
    if attackVo.vate then
        scoutRes=math.ceil(tonumber(islandCfg[type][level].resource)/3600*(1+attackVo.vate))
    end

    --活动期间资源采集倍数
    --勤劳致富活动对资源加成，判断只有类型是资源才走
    --bug，type=6，玩家驻防的时候，开着活动会报错，scoutRes=nil
    if type<6 and activityVoApi:getActivityVo("hardGetRich")~=nil and activityVoApi:getActivityVo("hardGetRich").Multiple~=nil then
        scoutRes=math.ceil(scoutRes*(1+activityVoApi:getActivityVo("hardGetRich").Multiple))
    end
    local k,maxRes=nil 
    if attackVo and attackVo.maxRes then
        k,maxRes = next(attackVo.maxRes)    
    end
    local time=nil 
    if attackVo and attackVo.gts then
        time = base.serverTime-attackVo.gts
    end
    
    local k,nowRes=nil 
    if attackVo and attackVo.res then
        k,nowRes = next(attackVo.res)
    end
    if attackVo.bs==nil then
        if time and nowRes and scoutRes then
            nowRes=nowRes+scoutRes*time
        end
    end
    if nowRes and maxRes and nowRes>maxRes then
        nowRes = maxRes
    end
    -- local k,maxRes=next(attackVo.maxRes)    
    -- local time=base.serverTime-attackVo.gts
    -- local k,nowRes=next(attackVo.res)
    --print("attackVo",time,base.serverTime,attackVo.gts,nowRes,maxRes)
    -- nowRes=nowRes+scoutRes*time
    return nowRes,maxRes    
end
function attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(id)
    local attackVo
    for k,v in pairs(self.allAttackTankSlots) do
        if v.slotId==id then
            attackVo=v
        end
    end
    if attackVo==nil then
        return 0,0
    end
    local totalTime,leftTime=0,0;
    if armyGatherVoApi:checkIsAllianceGather(attackVo) then
        leftTime = armyGatherVoApi:getSlotEndTime(attackVo) - base.serverTime
        totalTime = armyGatherVoApi:getSlotEndTime(attackVo) - attackVo.st
    elseif attackVo.bs~=nil then
        totalTime=attackVo.bs-attackVo.st--回家
        leftTime=attackVo.bs-base.serverTime
    elseif attackVo.isGather~=2 then
        if attackVo.isGather==0 or attackVo.isGather==1 or attackVo.isGather==8 then
            totalTime=attackVo.dist-attackVo.st--航行
            leftTime=attackVo.dist-base.serverTime
            if leftTime<=0 then
                leftTime=0;
            end
        elseif attackVo.isGather==3 or attackVo.isGather==4 or attackVo.isGather==5 then
            leftTime=0
        end
    else
        totalTime=attackVo.ges-attackVo.gts--采资源
        leftTime=attackVo.ges-base.serverTime
        if leftTime<=0 then
            leftTime=0;
        end
    end
    return leftTime,totalTime
end
function attackTankSoltVoApi:getLeftTimeAll()
    local leftTimeAll={}
    for k,v in pairs(self.allAttackTankSlots) do
        local attackVo=v
        local type
        local leftTime=0
		local startTime=0
		local totalTime=0
        local isBegan=false
        local place={x=attackVo.targetid[1],y=attackVo.targetid[2]}
        local isGather=false
		local percentRes=0
        if armyGatherVoApi:checkIsAllianceGather(attackVo) then
            type = 6
            leftTime = armyGatherVoApi:getSlotEndTime(attackVo)-base.serverTime
            startTime = attackVo.st
        elseif attackVo.bs~=nil then
            --回家
            type=2
            leftTime=attackVo.bs-base.serverTime
			startTime=attackVo.st
        elseif attackVo.isHelp==1 and attackVo.isGather~=4 and attackVo.isGather~=5 then
            --协防过程中
            type=4
            leftTime=attackVo.dist-base.serverTime
            startTime=attackVo.st
        elseif attackVo.isGather==4 or attackVo.isGather==5 then
            --正在协防
            type=5

        elseif attackVo.isGather~=2 and attackVo.isGather~=3 and attackVo.isGather~=4 and attackVo.isGather~=5 then
            --航行
            type=1
            leftTime=attackVo.dist-base.serverTime
            startTime=attackVo.st
            if attackVo.isGather==1 then
                isGather=true
            end
        else
            --采资源
            type=3
			if attackVo.isGather==3 or attackVo.isGather==4 or attackVo.isGather==5 then
                percentRes=100
			else
	            leftTime=attackVo.ges-base.serverTime
				startTime=attackVo.gts
				totalTime=attackVo.ges-attackVo.gts
	            local nowRes,maxRes=self:getLeftResAndTotalResBySlotId(attackVo.slotId)
				percentRes=math.floor(nowRes/maxRes*100)
				if percentRes<=0 then
					percentRes=1
				end
			end
        end
        if leftTime>=0 or attackVo.isGather==3 then
            table.insert(leftTimeAll,{type=type,startTime=startTime,time=leftTime,place=place,isGather=isGather,percentRes=percentRes})
        end
    end
    if SizeOfTable(leftTimeAll)>0 then
        local function sortAsc(a, b)
			if a.type==b.type then
				if a.startTime and b.startTime then
					return a.startTime > b.startTime
				end
			else
				return a.type<b.type
            end
        end
		table.sort(leftTimeAll,sortAsc)
    end
    return leftTimeAll
end

-- 请求超时，回调方法
function attackTankSoltVoApi:timeOutCallBack()
    self.cronAttackFlag = false
end

--临时解决后台队列卡死的方法（时间到自动加速队列）
function attackTankSoltVoApi:cronAttackAccelerate(slotVo)
    if slotVo.allianceGather~=nil then -- 军团集结队列 不自动加速
        do return end
    end
    if self.cronAttackFlag == true then
        do return end
    end
    local function cronAttackCallBack(fn,data)
        local retTb=G_Json.decode(tostring(data))
        if base:checkServerData(data)==true then
            self.cronAttackFlag = false
            if base.heroSwitch==1 then
                --请求英雄数据
                local function heroGetlistHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if base.he==1 and sData and sData.data and sData.data.equip and heroEquipVoApi then
                            heroEquipVoApi:formatData(sData.data.equip)
                            heroEquipVoApi.ifNeedSendRequest=true
                        end
                    end
                end
                socketHelper:heroGetlist(heroGetlistHandler)
            end
        end
    end
    local cronidSend = slotVo.slotId
    local targetSend = slotVo.targetid
    local attackerSend=playerVoApi:getUid()
    socketHelper:cronAttack(cronidSend,targetSend,attackerSend,0,cronAttackCallBack)
    self.cronAttackFlag = true
    base:addTimeOutEvent(self)
end

--金矿消失后强制队伍回家
function attackTankSoltVoApi:forceTroopBack(attackVo)
    if attackVo==nil or type(attackVo)~="table" then
        do return end
    end
    local function serverBack(fn,data)
        if base:checkServerData(data)==true then
            enemyVoApi:deleteEnemy(attackVo.targetid[1],attackVo.targetid[2])
            if attackVo.goldMine then
                attackVo.goldMine=nil
            end
        end
    end
    socketHelper:troopBack(attackVo.slotId,serverBack,1)
end

function attackTankSoltVoApi:tick()
    local isOrderChange=false
    local needRefreshMineTb={}    
    local allianceCollectNeedRefresh = false
    for k,v in pairs(self.allAttackTankSlots) do
        local leftTime,totalTime=self:getLeftTimeAndTotalTimeBySlotId(tonumber(v.slotId))
        if allianceDomainVoApi:checkIsisDomainWarSlot(v)==false then
            if v.bs==nil then
                local gatherStatus = armyGatherVoApi:checkIsAllianceGather(v)
                if gatherStatus then -- 军团集结队列 逻辑处理
                    if leftTime < -1 and gatherStatus ~= armyGatherVoApi:getPartnerWaitStatus() then
                        isOrderChange=true
                        table.insert(needRefreshMineTb,{x=v.targetid[1],y=v.targetid[2]})
                        G_SyncData()
                    end
                elseif v.isGather~=3 and v.isGather~=4 and v.isGather~=5 then
                    if leftTime<=0 then --当前队列完成
                       leftTime=0
                       if v.isGather~=2 then
                           if  self.refreshTimeTab[self.refreshTime[v.slotId]]~=nil then
                                if self.refreshTime[v.slotId]==1 then
                                    --print("^*^*^*^*^*^*^*^*^*^*^*^*^* 1111111")
                                    G_SyncData()
                                else
                                    -- print("^*^*^*^*^*^*^*^*^*^*^*^*^* 2222222")
                                    self:cronAttackAccelerate(v)
                                end
                            end
                            self.refreshTime[v.slotId]=self.refreshTime[v.slotId]+1
                            if self.refreshTime[v.slotId]>=60 then
                                self.refreshTime[v.slotId]=60;
                            end
                        end
                        -- 等于0的时候是打玩家
                        if v.isGather==1 or v.isGather==0 then
                            if(v.targetid and v.targetid[1] and v.targetid[2])then
                                table.insert(needRefreshMineTb,{x=v.targetid[1],y=v.targetid[2]})
                            end
                        end
                        if v.isGather==2 and v.type==9 then
                            allianceCollectNeedRefresh = true
                        elseif v.isGather == 2 and leftTime <= 0 then -- 采集完成前端先把状态改了
                            v:resIsOver()
                        end
                    end
                end
                if v.isGather==2 and v.goldMine and base.wl==1 and base.goldmine==1 then --如果当前是采集中并且该矿当前是金矿，当金矿消失后强制返回部队
                    local disappearTime=0
                    if v.goldMine[2] then
                        disappearTime=(tonumber(v.goldMine[2])-tonumber(base.serverTime))
                        if disappearTime<=0 then
                            disappearTime=0
                        end
                    end
                    if disappearTime==0 then
                        if self.refreshTimeTab[self.goldMineRefreshTime[v.slotId]]~=nil then
                            if self.goldMineRefreshTime[v.slotId]>=1 then
                                self:forceTroopBack(v) --调用部队返回接口，强制返回部队
                                if(v.targetid and v.targetid[1] and v.targetid[2])then
                                    table.insert(needRefreshMineTb,{x=v.targetid[1],y=v.targetid[2]})
                                end
                            end
                        end
                        self.goldMineRefreshTime[v.slotId]=self.goldMineRefreshTime[v.slotId]+1
                        if self.goldMineRefreshTime[v.slotId]>=60 then
                            self.goldMineRefreshTime[v.slotId]=60
                        end
                    end
                end
            else
                if leftTime<=0 then
                     self.allAttackTankSlots[k]=nil
                     isOrderChange=true
                     G_SyncData()

                     dyTime=0
                     if leftTime<=0 then
                         dyTime=leftTime --当前队列完成 刷晚了，用户后台运行游戏可以导致此现象
                     end

                    -- 集结队列返航结束，需要判断是否移除队长id
                    armyGatherVoApi:checkNeedRemoveMyTeamId(v)
                end
            end
        else
            -- 海域争夺战 如果返回队列剩余时间为0，则同步数据
            if v.bs~=nil and leftTime<=0 then
                local canSync = false
                if self.aD_sync_num[v.slotId]==nil then
                    canSync = true
                    self.aD_sync_num[v.slotId] = 1
                else
                    if self.aD_sync_num[v.slotId]<3 then
                        canSync = true
                        self.aD_sync_num[v.slotId] = self.aD_sync_num[v.slotid] + 1
                    end
                end
                if canSync==true then
                    self.allAttackTankSlots[k]=nil
                    isOrderChange=true
                    G_SyncData()
                end
            end
        end
    end
    if(#needRefreshMineTb > 0)then
        eventDispatcher:dispatchEvent("worldScene.mineChange",needRefreshMineTb)
    else
        -- 军团海域采集完成，需要同步
        if base.allianceDomainSwitch==1 and allianceCollectNeedRefresh==true then
            if (base.serverTime-self.adCollectIsRefreshTime)>15 then
                self.adCollectIsRefreshTime = base.serverTime
                G_SyncData()
            end
        end
    end
    if isOrderChange==true then
        local newTab ={}
        for k,v in pairs(self.allAttackTankSlots) do
            table.insert(newTab,v);
        end
        self.allAttackTankSlots={}
        self.allAttackTankSlots=newTab
    end
    
    
end
--刷新对应的队列
function attackTankSoltVoApi:updateSlotByIdAndVo(id,vo)
    for k,v in pairs(self.allAttackTankSlots) do
        local slotid="c"..v.slotId
        if slotid==id then
            v=nil
            local newSlotVo=self:newAttackSlotVo(tonumber(RemoveFirstChar(slotid)),vo)
            self.allAttackTankSlots[k]=newSlotVo
            do return end
        end
    end
end

-- 解析出当前行军路线的状态和时间数据
function attackTankSoltVoApi:getSlotStateAndTime(vo)
    if vo==nil then
        do return end
    end
    local attackVo = vo
    local slotState = 0
    local totalTime,leftTime = 0,0
    if attackVo.bs~=nil then
        slotState = 4 --回家航行
        totalTime=attackVo.bs-attackVo.st
        leftTime=attackVo.bs-base.serverTime
    elseif attackVo.isGather~=2 then
        if attackVo.isGather==0 or attackVo.isGather==1 or armyGatherVoApi:checkSlotIsGoStatus(attackVo) then
            slotState = 1 -- 前进航行
            totalTime=(attackVo.dist or 0)-attackVo.st
            leftTime=(attackVo.dist or 0)-base.serverTime
            if leftTime<=0 then
                leftTime=0
            end
        elseif attackVo.isGather==3 or attackVo.isGather==4 or attackVo.isGather==5 then
            slotState = 3 -- 采集满 协防到达 待命状态
            leftTime=0
        end
    else
        slotState = 2 -- 采资源中
        totalTime=attackVo.ges-attackVo.gts
        leftTime=attackVo.ges-base.serverTime
        if leftTime<=0 then
            leftTime=0
        end
    end
    return slotState,leftTime,totalTime
end

function attackTankSoltVoApi:getSlotIndexById(slotId)
    local list = attackTankSoltVoApi:getAllAttackTankSlots(true)
    for k,v in pairs(list) do
        if v.slotId==slotId then
            return k,v
        end
    end
    return nil
end

-- 异星矿场队列
function attackTankSoltVoApi:getlienMinesTankSlots()
    table.sort(self.alienMinesTankSlots,function(a,b) return a.slotId<b.slotId end)
    return self.alienMinesTankSlots
end

-- 得到总队列个数
function attackTankSoltVoApi:getAllTankSlotsNum()
    return SizeOfTable(self:getAllAttackTankSlots())
end

function attackTankSoltVoApi:getSlotIdBytargetid(x,y)
   for k,v in pairs(self.alienMinesTankSlots) do
       if v.targetid[1]==x and  v.targetid[2]==y then
        return v.slotId
       end
   end
end

function attackTankSoltVoApi:getAlienResBySlot(tankSlotVo,baseRes,key,rate)
    local count=0
    if tankSlotVo and baseRes and key and rate then
        count=tonumber(baseRes)*rate
        if tankSlotVo.AcRate and tankSlotVo.AcRate[2] then
            count=math.floor(count+count*tankSlotVo.AcRate[2])
        end
    end
    return count
end

-- 异星矿场 剩余资源
function attackTankSoltVoApi:getLeftResAndTotalResBySlotIdForAlienMines(id)
    local attackVo;
    for k,v in pairs(self.alienMinesTankSlots) do
        if v.slotId==id then
            attackVo=v
        end
    end

    local type=tonumber(attackVo.type)
    local level=tonumber(attackVo.level)
    local scoutRes=math.ceil(tonumber(mapCfg[4][level].resource)/3600)

    if attackVo.vate then
        scoutRes=math.ceil(tonumber(mapCfg[4][level].resource)/3600*(1+attackVo.vate))
    end

    local k,maxRes=next(attackVo.maxRes)    
    local time=base.serverTime-attackVo.gts

    local k,nowRes=next(attackVo.res)
    nowRes=nowRes+scoutRes*time
    local alienNowRes=alienMineCfg.collect[type].rate*nowRes
    local alienMaxRes=alienMineCfg.collect[type].rate*maxRes
    return nowRes,maxRes,alienNowRes,alienMaxRes
    
end

-- 获取采集的矿产图标
function attackTankSoltVoApi:getAttackIconName(attackVo)

    local picName = nil
    if attackVo.type==9 then
        for k,v in pairs(attackVo.res) do
            picName = "aD_"..k..".png"
        end
    else
        local tb = {"resourse_normal_metal.png","resourse_normal_oil.png","resourse_normal_silicon.png","resourse_normal_uranium.png","resourse_normal_gold.png",}
        picName = tb[attackVo.type] or "resourse_normal_metal.png"
    end
    return picName
end

-- 获取采集的矿产名字(只负责军团领地的矿产)
function attackTankSoltVoApi:getAttackLandName(attackVo)

    local name = ""
    if attackVo.type==9 then
        if attackVo.seaWarFlag==nil then
            if attackVo.mType=="b4" then
                name = getlocal("allianceDomain_Res_uranium")
            else
                name = getlocal("allianceDomain_Res_naturalGas")
            end
        else
            name = allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(attackVo.mType)))
        end
    end
    return name
end

function attackTankSoltVoApi:processDomainWarAttackSlot(data)
    if self.allAttackTankSlots==nil then
        do return end
    end
    for kk,vv in pairs(data) do
        self:updateSlotByIdAndVo(kk,vv)
    end
end

function attackTankSoltVoApi:getAllianceDomainWarSlotNum()
    local slotNum = 0
    if self.allAttackTankSlots==nil then
        return slotNum
    end
    for k,v in pairs(self.allAttackTankSlots) do
        if allianceDomainVoApi:checkIsisDomainWarSlot(v)==true then
            slotNum = slotNum + 1
        end
    end
    return slotNum
end

-- 行军路线变色
function attackTankSoltVoApi:getFleetLineColor(slotVo)
    if slotVo.type == G_landType_infoStation_t3 or slotVo.type == G_landType_acYlc_t3 then
        -- 自己的集结队伍则显示蓝色，军团其它人的集结队伍显示白色
        local teamId = slotVo.gatherTeamId or slotVo.slotId
        if armyGatherVoApi:checkInTeam(teamId) == true then
            if G_checkIsSameNumber(teamId, playerVoApi:getUid()) == true then
                return G_ColorGreenLine
            else
                return G_ColorEquipBlue
            end
        else
            return G_ColorWhite
        end
    else
        return G_ColorGreenLine
    end
end

-- 出征队列是否还有位置
function attackTankSoltVoApi:checkCanAttackSlot(showTips,layerNum)
    local fleetsNums=Split(playerCfg.actionFleets,",")[playerVoApi:getVipLevel()+1] 
    if self:getAllTankSlotsNum()>=tonumber(fleetsNums) then
        if showTips==true then
            if G_vipQueueOpen() then
                vipVoApi:showQueueFullDialog(6,layerNum)
            else                
                local function callBack1()
                require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
                    local td=tankDefenseDialog:new(layerNum)
                    local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,layerNum)
                    td:tabClick(1)
                    sceneGame:addChild(dialog,layerNum)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack1,getlocal("dialog_title_prompt"),getlocal("city_info_fleetLimit"),nil,layerNum)
            end
        end
        return false
    else
        return true
    end
end