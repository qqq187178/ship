--公海领地建筑升级队列管理
allianceDomainSlotVoApi={
     allBuildingSlots={},
}

function allianceDomainSlotVoApi:judgeAndShowSlot(bTb)--同步之前判断后台先完成 然后飘板
    if SizeOfTable(bTb)~=SizeOfTable(self.allBuildingSlots) then
        for k,v in pairs(self.allBuildingSlots) do
            if bTb[k]==nil then
                self:upgradeSuccess(v.bid)
            end
        end   
    end
end

function allianceDomainSlotVoApi:clear()
    for k,v in pairs(self.allBuildingSlots) do
        v=nil
    end
    self.allBuildingSlots=nil
    self.allBuildingSlots={}
end

function allianceDomainSlotVoApi:add(bid,st,et,slotid) --添加队列成功返回 true 否则 false
    require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainSlotVo"
    local tmpSlot=allianceDomainSlotVo:new()
    tmpSlot:initWithData(bid,st,et,slotid)
    self.allBuildingSlots[bid]=tmpSlot
    -- print("~~~~~~~~~~add: ", bid, SizeOfTable(self.allBuildingSlots))
end

function allianceDomainSlotVoApi:remove(bid)
    if self.allBuildingSlots[bid]~=nil then
        self.allBuildingSlots[bid]=nil
    end
end

function allianceDomainSlotVoApi:getSlotByBid(bid)
    -- print("~~~~~~~~~~~getSlotByBid: ", bid, SizeOfTable(self.allBuildingSlots))
    -- for k,v in pairs(self.allBuildingSlots) do
    --     print(k,v.bid,v.st,v.et)
    -- end
    return self.allBuildingSlots[bid]
end

function allianceDomainSlotVoApi:getSlotLeftTimeByBid(bid)
    local svo=self:getSlotByBid(bid)
    if svo then
      local result=svo.et-base.serverTime
      if result<0 then
          result=0
      end
      return  result
    end
    return 0
end

function allianceDomainSlotVoApi:tick()
    for k,v in pairs(self.allBuildingSlots) do
        local  buildVo=allianceDomainVoApi:getBuildiingVoByBId(v.bid)
        if buildVo and base.serverTime>=v.et then
            if buildVo.level<allianceDomainVoApi:getBuildingMaxLvByType(buildVo.type) then
                buildVo.level=buildVo.level+1
                self.allBuildingSlots[k]=nil --前台先把队列移除了
                self:upgradeSuccess(v.bid)
            end
        end
    end
end


function allianceDomainSlotVoApi:upgradeSuccess(bid)
    -- print("~~~~~~~~~~~upgradeSuccess~~~~~~~~~")
    self.allBuildingSlots[bid]=nil
    local bvo=allianceDomainVoApi:getBuildiingVoByBId(bid)
    if bvo and bvo.type~=-1 then
        local bcfg=buildingCfg[bvo.type]
        local bName = allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(bid)),bvo.level)
        local tipStr=getlocal("promptBuildFinish",{bName,bvo.level})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(400,300),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,25)
    end
    allianceDomainVoApi:afterBuildUpgrade(bid)


     -- if bid==1 then -- 主基地
     --    local schedulerShow
     --    local function showUnLockBuilding()
     --        -- 停止循环显示
     --        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(schedulerShow)
     --        -- 显示已解锁建筑
     --        allianceDomainVoApi:unlockBuildingTip()
     --    end
     --    -- 1.5秒之后调用方法
     --    schedulerShow = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(showUnLockBuilding,1.5,false)
     -- end   
end

function allianceDomainSlotVoApi:checkPaoTaCanUpgrade()
    local flag = true
    for k=6,9 do
        if self:getSlotByBid("b"..k)~=nil then
            flag = false
            do break end
        end
    end
    return flag
end

