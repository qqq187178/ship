buildingSlotVoApi={
     allBuildingSlots={},

     pushTimeInterval = 0, -- 建筑升级推送的时间戳

     tab3NeedRefresh = false, -- 建造页签是否需要刷新
}
function buildingSlotVoApi:getAllBuildingSlots()

    return self.allBuildingSlots;

end
function buildingSlotVoApi:judgeAndShowSlot(bTb)--同步之前判断后台先完成 然后飘板
    
    if SizeOfTable(bTb)~=SizeOfTable(self.allBuildingSlots) then
        for k,v in pairs(self.allBuildingSlots) do
            if bTb[k]==nil then
                
                self:upgradeSuccess(v.bid)
            end
        end
        
    
    end

end

function buildingSlotVoApi:clear()
    for k,v in pairs(self.allBuildingSlots) do
         v=nil
    end
    self.allBuildingSlots=nil
    self.allBuildingSlots={}
    self.pushTimeInterval = 0
    self.tab3NeedRefresh = false
end

function buildingSlotVoApi:add(bid,st,et,hid,isPushMsg) --添加队列成功返回 true 否则 false

    if self:getFreeSlotNum()<=0 then
        return false
    else
        require "luascript/script/game/gamemodel/slot/buildingSlotVo"
        local tmpSlot=buildingSlotVo:new()
        tmpSlot:initWithData(bid,st,et,hid)
        local bVo=buildingVoApi:getBuildiingVoByBId(bid)
        bVo.status=2
        if bVo.type~=-1 and isPushMsg~=false then
            if self.pushTimeInterval<base.serverTime then
                self.pushTimeInterval = base.serverTime + 10
                G_pushMessage(getlocal("build_finish",{getlocal(buildingCfg[bVo.type].buildName),"("..G_LV()..(bVo.level+1)..")"}),et-base.serverTime,"b"..bid,G_BuildUpgradeTag)
            end
        end
        self.allBuildingSlots[bid]=tmpSlot
        return true
    end
end

function buildingSlotVoApi:remove(bid)
    if self.allBuildingSlots[bid]~=nil then
        self.allBuildingSlots[bid]=nil
    end
end

function buildingSlotVoApi:getSlotByBid(bid)
     return self.allBuildingSlots[bid]
end

function buildingSlotVoApi:getFreeSlotNum() --空闲队列数量
    return   (playerVoApi:getBuildingSlotNum()-SizeOfTable(self.allBuildingSlots))
end
function buildingSlotVoApi:remove(bid)
    self.allBuildingSlots[bid]=nil
end

function buildingSlotVoApi:getCanHaveSlotsMaxNum() --与VIP等级相关
    local vipLv=playerVo.vip
    local vipCfg=playerCfg.vip4BuildQueue
    return tonumber(Split(vipCfg,",")[vipLv+1])
end

function buildingSlotVoApi:getShortestSlot()
    
    local tab={}
    for k,v in pairs(self.allBuildingSlots) do
        table.insert(tab,v)
    end
    table.sort(tab,function(a,b) return a.et<b.et end)
    return tab[1]
    
end


function buildingSlotVoApi:tick()

    for k,v in pairs(self.allBuildingSlots) do
         local  buildVo=buildingVoApi:getBuildiingVoByBId(v.bid)
         if buildVo.status==0 or buildVo.status==1 then
            buildVo.status=2
         end
         if buildVo.type==nil or buildVo.type==-1 then
                self.allBuildingSlots[k]=nil --前台先把队列移除了
                buildVo.status=1
                buildVo.upgradePercent=1
         else
         
                 local  buildCfg=buildingCfg[buildVo.type]

                 buildVo.upgradePercent=(base.serverTime-v.st)/(v.et-v.st)
                 if base.serverTime>=v.et then
                     buildVo.upgradePercent=1
                     buildVo.status=1
                     if buildVo.level<tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel")) then
                         buildVo.level=buildVo.level+1
                         self.allBuildingSlots[k]=nil --前台先把队列移除了
                         self:upgradeSuccess(v.bid)
                         G_SyncData() --前台自己完成后需要和后台同步下
                     end
                 end
         end
    end
end

function buildingSlotVoApi:checkNeedRefreshForPlayerDialogTab3()
    return self.tab3NeedRefresh
end

function buildingSlotVoApi:setTab3NeedRefresh()
    self.tab3NeedRefresh = true
end

function buildingSlotVoApi:resetTab3NeedRefresh()
    self.tab3NeedRefresh = false
end

function buildingSlotVoApi:upgradeSuccess(bid,cost,discount,showTipsWait)
     -- 刷新主界面快捷按钮的状态
     if mainUI then
        mainUI:refreshQuickBtnState(3)
     end
     self.allBuildingSlots[bid]=nil
     local bvo=buildingVoApi:getBuildiingVoByBId(bid)
     G_cancelPush("b"..bid,G_BuildUpgradeTag)

     self:setTab3NeedRefresh()

     if bvo.type~=-1 then
         bvo.status=1
        if bvo.type==8 or bvo.type==6 or bvo.type==9 then
            if bvo.level==1 then --建造完成
                mainUI:pushSmallMenu()
                mainUI:pushSmallMenu()
            end
        end
        
        local bcfg=buildingCfg[bvo.type]
        local tipStr=getlocal("promptBuildFinish",{getlocal(bcfg.buildName),bvo.level})
        if cost and discount then
            tipStr=tipStr..getlocal("activity_speedupdisc_realDis",{cost,discount})
        end
        
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(400,300),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,25,nil,showTipsWait)
        
     end

     if bid==1 then -- 指挥中心

        local schedulerShow
        local function showUnLockBuilding()
            -- 停止循环显示
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(schedulerShow)
            -- 显示已解锁建筑
            activityVoApi:updateByBaseUpgradeSuccess()
            buildingVoApi:unlockBuildingTip()
        end
        -- 1.5秒之后调用方法
        schedulerShow = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(showUnLockBuilding,1.5,false)
        if newGuidMgr.toNextAfterUpgradeCommanderSuccess then
            newGuidMgr:toNextAfterUpgradeCommanderSuccess()
        end
     elseif bid==11 or bid==12 then -- 造船厂
        local schedulerShow
        local function showUnLockBuilding()
            -- 停止循环显示
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(schedulerShow)
            buildingVoApi:unlockTankProduceTip(bid)
        end
        -- 1.5秒之后调用方法
        schedulerShow = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(showUnLockBuilding,1.5,false)
     
     elseif bid==13 then
        if elitePointVoApi and elitePointVoApi:getElitePointSwitch()==true then
            local schedulerShow
            local function showUnLockBuilding()
                -- 停止循环显示
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(schedulerShow)
                -- 改装厂升级之后，需要刷新精英关卡数据
                if elitePointVoApi~=nil then
                    elitePointVoApi:refreshEliteData()
                end
            end
            -- 1.5秒之后调用方法
            schedulerShow = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(showUnLockBuilding,1,false)
        end
    elseif bid==106 then
        eventDispatcher:dispatchEvent("plane.unlock.refresh")
    end

    
end

function buildingSlotVoApi:sortBuilding()
    --[[
    for k,v in pairs(self.allBuildingSlots) do
          local remainingTime=buildingVoApi:getUpgradeTotalTimeByBid(v.bid)-(base.serverTime-v.st)
          v.leftTime=remainingTime
    end
    table.sort(self.allBuildingSlots,function(a,b) return a.leftTime>b.leftTime end)
    return self.allBuildingSlots
    ]]
    local tmpTb={}
    local tmpIndex=1
    local inserted=false
    for k,v in pairs(self.allBuildingSlots) do
        v.leftTime=buildingVoApi:getUpgradeTotalTimeByBid(v.bid)-(base.serverTime-v.st)
        if #tmpTb==0 then
            table.insert(tmpTb,1,v)
        else
            inserted=false    
            for kk,vv in pairs(tmpTb) do
                if inserted==false and v.leftTime>=vv.leftTime then
                    inserted=true
                    tmpIndex=kk
                end
            end
            if inserted==false then
                --table.insert(tmpTb,v)
                tmpIndex=#tmpTb+1
            end
            table.insert(tmpTb,tmpIndex,v)
        end
    end
    return tmpTb
end


