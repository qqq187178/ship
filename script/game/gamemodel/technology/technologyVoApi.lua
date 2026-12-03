
require "luascript/script/game/gamemodel/technology/technologyVo"
technologyVoApi={
    allTechTbs={},
    techValueCfg=nil,
}


function technologyVoApi:init(techTb)
    local techCfgLocal=Split(buildingCfg[8].buildPropSids,",")
    local unlockIndex=1
    for kk=2,#techCfgLocal,2 do
        if (tonumber(techCfgLocal[kk])==26 or tonumber(techCfgLocal[kk])==27) then
            if base.allianceHelpSwitch==1 then
                local tvo=technologyVo:new()
                tvo:initWithData(tonumber(techCfgLocal[kk]),(techTb[tonumber(techCfgLocal[kk])]==nil and 0 or techTb[tonumber(techCfgLocal[kk])]))
                -- tvo.unlockIndex=unlockIndex
                tvo.unlockIndex=tonumber(techCfgLocal[kk-1])
                table.insert(self.allTechTbs,tvo)
                unlockIndex=unlockIndex+1
            end
        else
            local tvo=technologyVo:new()
            tvo:initWithData(tonumber(techCfgLocal[kk]),(techTb[tonumber(techCfgLocal[kk])]==nil and 0 or techTb[tonumber(techCfgLocal[kk])]))
            -- tvo.unlockIndex=unlockIndex
            tvo.unlockIndex=tonumber(techCfgLocal[kk-1])
            table.insert(self.allTechTbs,tvo)
            unlockIndex=unlockIndex+1
        end
    end
end

function technologyVoApi:getAllTech()
    return self.allTechTbs
end

-- 获取当前正在升级的vo
function technologyVoApi:getCurLvTech()
    local techVo
    local techVoTb={}
    for k,v in pairs(self.allTechTbs) do
        if v.status==1 then
            techVo=v
        elseif v.status==2 then
            table.insert(techVoTb, v)
        end
    end
    return techVo, techVoTb
end

function technologyVoApi:update(techTb)
    for k,v in pairs(self.allTechTbs) do
        if techTb[v.id]~=nil then
            v.level=techTb[v.id]
            
        end
        v.status=0
    end
end

function technologyVoApi:resetStatus()
    local slotVo
    for k,v in pairs(self.allTechTbs) do
            slotVo=technologySlotVoApi:getSlotByTid(v.id)
            if slotVo~=nil then
                    v.status=slotVo.status
            else
                v.status=0
            end
    end

end

function technologyVoApi:setIsFinishedUpgrade(id,flag)
    for k,v in pairs(self.allTechTbs) do
        if id and id==v.id then
            self.allTechTbs[k].isFinishedUpgrade=flag
        end
    end
end

function technologyVoApi:getAllInfo2(isLeft)
    local redTb={}
    local blueTb={}
    local allTb=self:getAllInfo()

    for k,v in pairs(allTb) do
        if isLeft==true and tonumber(techCfg[v.id].baseType)>200 then
            table.insert(blueTb, v)
        elseif isLeft==false and tonumber(techCfg[v.id].baseType)<=200 then
            table.insert(redTb, v)
        end
    end
    
    local tb=(isLeft and blueTb or redTb)

    local function sortFun(a,b)
        if a.unlockIndex>b.unlockIndex then
            return true
        end
    end
    table.sort(tb, sortFun)

    return tb
end

function technologyVoApi:getAllInfo(isSort)
    if base.allianceHelpSwitch==1 then
        if isSort==nil then
            isSort=true
        end
        if isSort==true then
            -- 1.建造中（同为建造中按照建造顺序排序）
            -- '2.资源够可建造（同为资源够可建造，按照科技ID排序）
            -- 3.资源不足，但已解锁（同为资源鼓足但已解锁，按照科技ID排序）
            -- 4.未解锁（同为未解锁，按照解锁等级高低排序，先排列优先解锁的）
            -- 5.科技ID
            for k,v in pairs(self.allTechTbs) do
                if v.status==0 then
                    -- local sortId=tonumber(v.id)
                    local isUpgrade=0
                    local isUnlock=0
                    local upgradeInfo,infos=self:getUpgradeInfo(v)
                    if upgradeInfo==true and infos~=-1 then
                        isUnlock=1
                        local result,results,have=self:checkUpgradeRequire(v.id)
                        if result==true then
                            isUpgrade=1
                        end
                    end
                    v.isUnlock=isUnlock
                    v.isUpgrade=isUpgrade
                    -- v.sortId=sortId
                    v.sortStatus=v.status
                    -- print("v.id,v.isUnlock,v.isUpgrade,v.unlockIndex~~~",v.id,v.isUnlock,v.isUpgrade,v.unlockIndex)
                else
                    if v.status==1 then
                        v.sortStatus=2
                    else
                        v.sortStatus=1
                    end
                    local slotVo=technologySlotVoApi:getSlotByTid(v.id)
                    v.sortAddTime=slotVo.addTime
                end
            end
            if self.allTechTbs and SizeOfTable(self.allTechTbs)>0 then
                local function sortFunc(a,b)
                    if a.sortStatus==0 and b.sortStatus==0 then
                        if a.isUnlock==1 and b.isUnlock==1 then
                            if a.isUpgrade and b.isUpgrade and a.isUpgrade~=b.isUpgrade then
                                return a.isUpgrade>b.isUpgrade
                            else
                                return a.id<b.id
                            end
                        elseif a.isUnlock==0 and b.isUnlock==0 then
                            if a.unlockIndex~=b.unlockIndex then
                                return a.unlockIndex<b.unlockIndex
                            else
                                return a.id<b.id
                            end
                        else
                            return a.isUnlock>b.isUnlock
                        end
                    elseif a.sortStatus~=b.sortStatus then
                        return a.sortStatus>b.sortStatus
                    else
                        return a.sortAddTime<b.sortAddTime
                    end
                end
                table.sort(self.allTechTbs,sortFunc)
            end
        end
        local resultTb=G_clone(self.allTechTbs)
        return resultTb
    else
        local techSlots=technologySlotVoApi:getAllSlotSortBySt()

        local resultTb={}  --在升级队列或等待队列里的要排到前面
        
        for k,v in pairs(techSlots) do
            table.insert(resultTb,self:getTechVoByTId(v.tid))
        end

        for k,v in pairs(self.allTechTbs) do
            
            if  v.status==0 then
                table.insert(resultTb,v)
            end
        end

        return resultTb
    end

end

--升级成功调用
function technologyVoApi:upgradeSuccess(id)
    local  tvo
    for k,v in pairs(self.allTechTbs) do
         if v.id==id then
            tvo=v
         end
    end
    if tvo~=nil then
        tvo.level=tvo.level+1
        tvo.status=0
    end
    G_cancelPush("tc"..id,G_TechUpgradeTag)
    if chapterTaskVoApi then
        chapterTaskVoApi:addTaskProgressByType("jq8")
    end
end


function technologyVoApi:getUpgradeInfo(techVo, addValue)
     local techBuildVo =buildingVoApi:getBuildingVoByBtype(8)[1]
     
     local tmpBuildVo
     if techBuildVo==nil then
            tmpBuildVo={level=0}
     else
            tmpBuildVo=techBuildVo
     end
     if techVo.level>=playerVoApi:getMaxLvByKey("techMaxLevel") or techVo.level>=tonumber(techCfg[techVo.id].maxLevel) then
        return true,-1
     end

      --区域战buff
      local buffValue=0
      if localWarVoApi then
          local buffType=2
          local buffTab=localWarVoApi:getSelfOffice()
          if G_getHasValue(buffTab,buffType)==true then
              buffValue=G_getLocalWarBuffValue(buffType)
          end
      end
      
      --超级装备技能提升
      local sEquipValue = 0
      if base.superEquipSwitch == 1 then
          sEquipValue = superEquipVoApi:getSkillValue(1)
      end


      local warStatueBuff=0 --战争塑像的加成
      local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("studySpeed")
      warStatueBuff=skillBuff.studySpeed or 0

      if base.baseSkinSwitch2 == 1 then--皮肤
          local baseSkillBuff = baseSkinVoApi:getBuffValueByKey("studySpeed")
          if baseSkillBuff > 0 then
            warStatueBuff = warStatueBuff + baseSkillBuff
          end
      end

    -- 称号系统
    if roleTitleVoApi:checkOpen() then
        local buffValue = roleTitleVoApi:getBuffTechSpeed()
        if buffValue and buffValue > 0 then
            warStatueBuff = warStatueBuff + buffValue
        end
    end

      if addValue==nil then
        addValue=0
      end

     local baseTime=tonumber(Split(techCfg[techVo.id].timeConsumeArray,",")[techVo.level+1])
     local tecSpeed=playerCfg.tecSpeed[playerVoApi:getVipLevel()+1]
     local realTime=math.ceil(baseTime/(1+(tmpBuildVo.level-1)*0.05+tecSpeed+buffValue+sEquipValue+warStatueBuff+addValue))

     if techVo.unlockIndex>tmpBuildVo.level then
         return false,realTime
     else
         return true,realTime
     end
end

function technologyVoApi:getTechVoByTId(tid)
    for  k,v in pairs(self.allTechTbs) do
         if v.id==tid then
             do
                return v
             end
         end
    end
    return nil
end
function technologyVoApi:getUpgradeRequire(tid, addLevel)
          local tvo=self:getTechVoByTId(tid)
          local results={}
          local techLv=tvo.level+(addLevel or 1)
          local maxLv = self:maxLv(tid)
          techLv = math.min(maxLv, techLv)

          if tvo~=nil then
              local tCfg=techCfg[tid]
              table.insert(results,math.max(tvo.unlockIndex, techLv))
              local honorLevel=techLv
              if tCfg.needhonors then
                 local honorTab=Split(tCfg.needhonors,",")
                 local honorPoint=tonumber(honorTab[techLv])
                 honorLevel=playerVoApi:getHonorInfo(honorPoint)
              end
              table.insert(results,honorLevel)

              local money=tonumber(Split(tCfg.moneyConsumeArray,",")[techLv])
              if money>0 then
                 table.insert(results,{"money",money})
              end

              local metal=tonumber(Split(tCfg.metalConsumeArray,",")[techLv])
              if metal>0 then
                 table.insert(results,{"metal",metal})
              end
              
              local oil=tonumber(Split(tCfg.oilConsumeArray,",")[techLv])
              if oil>0 then
                 table.insert(results,{"oil",oil})
              end
              
              local silicon=tonumber(Split(tCfg.siliconConsumeArray,",")[techLv])
              if silicon>0 then
                 table.insert(results,{"silicon",silicon})
              end
              
              local uranium=tonumber(Split(tCfg.uraniumConsumeArray,",")[techLv])
              if uranium>0 then
                 table.insert(results,{"uranium",uranium})
              end
              
              
              return results
          end
          
        return nil
end



function technologyVoApi:checkUpgradeRequire(tid)
      local require=self:getUpgradeRequire(tid)
      local results={}
      local result=true
      local have={}
      local needTb={}
      if require[1]>buildingVoApi:getBuildingVoByBtype(8)[1].level then --科研中心等级
              results[1]=false
              result=false
      else
              results[1]=true
      end
      local honorRank=playerVoApi:getHonorInfo()
      if require[2]>honorRank then --声望等级
           results[2]=false
           result=false
      else
           results[2]=true
      end
      have[1]=buildingVoApi:getBuildingVoByBtype(8)[1].level
      have[2]=honorRank
      -- local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
      local buffData = G_findBuffData("b5")
      local stb={0,0,0,0,0}
      if buffData then
          stb=buffData.rate
      end
      for i=3,SizeOfTable(require) do
          local curHave
          local costNum=tonumber(require[i][2])
          if require[i][1]=="money" then
                curHave=playerVoApi:getGold()
                costNum=costNum*(1-stb[5])
          elseif require[i][1]=="metal" then
                curHave=playerVoApi:getR1()
                costNum=costNum*(1-stb[1])
          elseif require[i][1]=="oil" then
                curHave=playerVoApi:getR2()
                costNum=costNum*(1-stb[2])
          elseif require[i][1]=="silicon" then
                curHave=playerVoApi:getR3()
                costNum=costNum*(1-stb[3])
          elseif require[i][1]=="uranium" then
                curHave=playerVoApi:getR4()
                costNum=costNum*(1-stb[4])
          end
          if costNum>curHave then
              results[i]=false
              result=false
          else
              results[i]=true
          end
          have[i]=curHave
          needTb[i]=costNum
      end
      
      return result,results,have,needTb
end

function technologyVoApi:leftTime(tid)
    --local tvo=self:getTechVoByTId(tid)
    --return tonumber(Split(techCfg[tvo.id].timeConsumeArray,",")[tvo.level+1])-(base.serverTime-slotVo.st),tonumber(Split(techCfg[tvo.id].timeConsumeArray,",")[tvo.level+1])
    local slotVo=technologySlotVoApi:getSlotByTid(tid)
    if slotVo and slotVo.et then
        return  slotVo.et-base.serverTime,slotVo.timeConsume
    end
    return  0,0
end




function technologyVoApi:cancleUpgrade(tid)
    --退资源
    --[[
    local require=self:getUpgradeRequire(tid)
     local m,o,s,u,g=0,0,0,0,0
     for kk=3,SizeOfTable(require) do
         if require[kk][1]=="metal" then
               m=tonumber(require[kk][2])
         elseif require[kk][1]=="oil" then
            o=tonumber(require[kk][2])
         elseif require[kk][1]=="silicon" then
            s=tonumber(require[kk][2])
         elseif require[kk][1]=="uranium" then
            u=tonumber(require[kk][2])
         elseif require[kk][1]=="money" then
            g=tonumber(require[kk][2])
         end
     end
     local leftTime,totalTime=self:leftTime(tid)
     local rate=leftTime/totalTime
     playerVoApi:useResource(-math.ceil(m*rate),-math.ceil(o*rate),-math.ceil(s*rate),-math.ceil(u*rate),-math.ceil(g*rate),0)
     ]]
    --修改Vo状态   
     local tvo=self:getTechVoByTId(tid)
     if tvo~=nil then
        tvo.status=0
     end
     G_cancelPush("tc"..tid,G_TechUpgradeTag)
    --删除队列
     technologySlotVoApi:cancleByTid(tid)
end

-- notCheckGems:是否不检测金币数量，在免费加速时传true
function technologyVoApi:checkSuperUpgradeBeforeSendServer(tid,notCheckGems)
        local tvo=self:getTechVoByTId(tid)
    if tvo.status==0 then
        do
            return false,1 --已经完成
        end
    end
     local leftTime,totalTime=self:leftTime(tid)

    if notCheckGems and notCheckGems==true then
    else
        if tvo.status==1 then
            local gems=TimeToGems(leftTime-playerVoApi:getFreeTime())
            if gems>playerVoApi:getGems() then --宝石不足
                 GemsNotEnoughDialog(nil,nil,gems-playerVoApi:getGems(),10,gems)
                 do
                    return false,2
                 end
            end
        end
    end
    return true
end

function technologyVoApi:superUpgrade(tid,cost,discount,showTipsWait)
    if chapterTaskVoApi then
        chapterTaskVoApi:addTaskProgressByType("jq8")
    end
    local tvo=self:getTechVoByTId(tid)
    tvo.status=0 --修改vo状态
    tvo.isFinishedUpgrade=true
    --tvo.level=tvo.level+1 --升级
    technologySlotVoApi:cancleByTid(tid) --移除队列
    G_cancelPush("tc"..tid,G_TechUpgradeTag)
    local tipStr = getlocal("promptResearchFinish",{getlocal(techCfg[tvo.id].name)})
    if cost and discount then
      tipStr=tipStr..getlocal("activity_speedupdisc_realDis",{cost,discount})
    end
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28,nil,showTipsWait)
    return true
end

function technologyVoApi:checkUpgradeBeforeSendServer(tid)
     local result=self:checkUpgradeRequire(tid)
     if result==false then
         do
             return false,1
         end
     end
     if technologySlotVoApi:checkIsFull()==true then
           
          do
            return false,2
          end
     end
     return true
end

function technologyVoApi:upgrade(tid)
     --[[
             local result=self:checkUpgradeRequire(tid)
             if result==false then
                 do
                     return false,1
                 end
             end
             if technologySlotVoApi:add(tid)==false then
                   
                  do
                    return false,2
                  end
             end
     
             local require=self:getUpgradeRequire(tid)
             local m,o,s,u,g=0,0,0,0,0
             for kk=3,5 do
                 if require[kk][1]=="metal" then
                       m=tonumber(require[kk][2])
                 elseif require[kk][1]=="oil" then
                    o=tonumber(require[kk][2])
                 elseif require[kk][1]=="silicon" then
                    s=tonumber(require[kk][2])
                 elseif require[kk][1]=="uranium" then
                    u=tonumber(require[kk][2])
                 elseif require[kk][1]=="money" then
                    g=tonumber(require[kk][2])
                 end
             end
             playerVoApi:useResource(m,o,s,u,g,0)  --扣资源
     ]]
     local tvo=self:getTechVoByTId(tid) --修改Vo状态
     if tvo~=nil then
         local tslotVo=technologySlotVoApi:getSlotByTid(tid)
         tvo.status=tslotVo.status
         tvo.startTime=tslotVo.st
         tvo.isFinishedUpgrade=false
     end
     return true
end

function technologyVoApi:getAddPerById(tid)
    local tecVo = technologyVoApi:getTechVoByTId(tid)
    if tecVo==nil then
        do
         return 0
        end
    end
    if self.techValueCfg==nil then
        self.techValueCfg=Split(techCfg[tid].value,",")
    end
    local addPer= tonumber(self.techValueCfg[tecVo.level])
    if addPer==nil then
        addPer=0
    end
    return addPer
end

--检查取消升级 返回值 false:已经升级完成
function technologyVoApi:checkCancleUpgradeBeforeServer(tid)
    local tecVo = technologyVoApi:getTechVoByTId(tid)
    if tecVo.status==0 then
        local tsD=smallDialog:new()
        tsD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisfinish"),nil,4)
        do
            return false
        end
    end
    
    return true
end

--是否有10级或以上的科技，钢铁之心活动用
function technologyVoApi:getMaxLevel()
    local allInfo=self:getAllInfo()
    local maxLevel=0
    if allInfo then
        for k,v in pairs(allInfo) do
            if v and v.level then
                if maxLevel<v.level then
                    maxLevel=v.level
                end

            end
        end
    end
    return maxLevel
end

function technologyVoApi:isAllTechnologyMaxLv()
    local isAllMax=true
    for k,v in pairs(self.allTechTbs) do
        if v.level<tonumber(playerVoApi:getMaxLvByKey("techMaxLevel")) and v.level<tonumber(techCfg[v.id].maxLevel) then
            isAllMax=false
            break
        end
    end
    return isAllMax
end

function technologyVoApi:maxLv(id)
    local maxLv1=tonumber(playerVoApi:getMaxLvByKey("techMaxLevel"))
    local maxLv2=tonumber(techCfg[id].maxLevel)
    return math.min(maxLv1, maxLv2)
end

function technologyVoApi:getHigherLevelNums(lv)
    local num = 0
    for k,v in pairs(self.allTechTbs) do
        if v and v.level >= lv then
            num = num + 1
        end
    end
    return num
end

function technologyVoApi:cancelFun(techVo, layerNum, callFun)
    local function realCancleHandler()
          local function cancleUpgradeServer(fn,data)
                if base:checkServerData(data)==true then
                     if callFun then
                        callFun()
                    end
                end
          end
          if technologyVoApi:checkCancleUpgradeBeforeServer(techVo.id)==true then
              socketHelper:cancleUpgradeTech(techVo.id,cancleUpgradeServer)
          end
    end
    if techVo.status==1 then
       local smallD=smallDialog:new()
       smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realCancleHandler,getlocal("dialog_title_prompt"),getlocal("research_cancel_prompt"),nil,layerNum+1)
    else
        realCancleHandler()
    end
end

function technologyVoApi:speedFun(techVo, callFun, layerNum, isUseProp)
    local function superUpgradeHandler()
        local function realSuperHandler()
            local function superServerHandler(fn,data)
                if base:checkServerData(data)==true then
                    local cost,discount
                    local vo =activityVoApi:getActivityVo("speedupdisc")
                    if vo and activityVoApi:isStart(vo) then
                        local open = acSpeedUpDiscVoApi:checkIfOpen("tech")
                        if open and vo.currentCost>0 and vo.rand>0 then
                           cost = vo.currentCost
                           discount = vo.rand
                           vo:resetDiscountAndCost()
                        end
                    end 
                    technologyVoApi:superUpgrade(techVo.id,cost,discount)
                    if callFun then
                        callFun()
                    end
                end
            end
            
            local result,reason=technologyVoApi:checkSuperUpgradeBeforeSendServer(techVo.id)
            if result==false then
                if reason==1 then --升级已完成
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisSpeed"),nil,layerNum+2)
                end
            else
                socketHelper:superUpgradeTech(techVo.id,superServerHandler) --通知服务器
            end
        end
        local leftTime,totalTime=technologyVoApi:leftTime(techVo.id)
        if leftTime==0 and totalTime==0 then
            local slotVo=technologySlotVoApi:getSlotByTid(techVo.id)
           if slotVo and slotVo.timeConsume then
                leftTime=slotVo.timeConsume
            end
        end
        local needGemsNum=math.max(0, TimeToGems(leftTime-playerVoApi:getFreeTime()))
        local needGems=getlocal("speedUp",{needGemsNum})
        if needGemsNum>playerVoApi:getGems() then --宝石不足
            GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+2,needGemsNum)
        else
            local addContent
            local vo =activityVoApi:getActivityVo("speedupdisc")
            if vo and activityVoApi:isStart(vo) then
                local open = acSpeedUpDiscVoApi:checkIfOpen("tech")
                if open and vo.speedup and vo.speedup["tech"] then
                  local speedCfg = vo.speedup["tech"]
                  addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                end
            end
            if addContent then
                smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realSuperHandler,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+2)
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realSuperHandler,getlocal("dialog_title_prompt"),needGems,nil,layerNum+2)
            end
        end
    end
    --使用加速道具
    if base.speedUpPropSwitch == 1 and isUseProp==nil then
        require "luascript/script/componet/speedUpPropSmallDialog"
        local speedUpSmallDialog=speedUpPropSmallDialog:new(2,techVo.id,superUpgradeHandler)
        speedUpSmallDialog:init(layerNum+1, callFun)
        return speedUpSmallDialog
    end
    superUpgradeHandler()
end

function technologyVoApi:freeAccHandler(techVo, layerNum, callFun)
    local function realSuperHandler()
        local function superServerHandler(fn,data)
            if base:checkServerData(data)==true then
                technologyVoApi:superUpgrade(techVo.id)
                if callFun then
                    callFun()
                end
            end
        end
        local result,reason=technologyVoApi:checkSuperUpgradeBeforeSendServer(techVo.id,true)
        if result==false then
            if reason==1 then --升级已完成
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisSpeed"),nil,layerNum+1)
            end
        else
            socketHelper:freeUpgradeTech(techVo.id,superServerHandler) --通知服务器
        end
    end
    local leftTime=technologyVoApi:leftTime(techVo.id) or 0
    if leftTime>0 and leftTime<=playerVoApi:getFreeTime() then
        realSuperHandler()
    end
end

function technologyVoApi:seekHelpHandler(techVo, layerNum, callFun)
    if G_checkClickEnable()==false then
        do
            return
        end
    else
        base.setWaitTime=G_getCurDeviceMillTime()
    end
    PlayEffect(audioCfg.mouseClick)

    local function helpCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.newhelp then
                allianceHelpVoApi:noticeOthersHelpMessage(sData)
                if callFun then
                    callFun()
                end
            end
        end
    end
    local tid=techVo.id
    local techSlotVo1=technologySlotVoApi:getSlotByTid(tid)
    local techVo1=technologyVoApi:getTechVoByTId(tid)
    if techVo1 and techVo1.status==1 and techSlotVo1 and techSlotVo1.hid==nil then
        if base.fs==1 then
            local canSpeedTime=playerVoApi:getFreeTime()
            local leftTime1=technologyVoApi:leftTime(tid)
            if leftTime1>canSpeedTime then
                local slotid=techSlotVo1.slotid
                socketHelper:techAlliancehelp(slotid,helpCallback)
            end
        else
            local slotid=techSlotVo1.slotid
            socketHelper:techAlliancehelp(slotid,helpCallback)
        end
    end
end

function technologyVoApi:clear()
    self.allTechTbs={}
    self.techValueCfg=nil
end

function technologyVoApi:refreshChapterTask(tid, addValue)
  if chapterTaskVoApi then
      local tvo=self:getTechVoByTId(tid)
      local lv=tvo.level+(addValue or 0)
      chapterTaskVoApi:addTaskProgressByType("jq36", {tvo.id, lv})
  end
end