
buildingVoApi={
    allBuildings={},
    jsTb=nil,
    upgradeRequire={b=7,r1=1,r2=2,r3=3},
    --serverChangeData=false  --存起来的数据在服务器更新数据后需要重新获取新数据

    autoUpgradeBuilds=0, -- 是否开启自动升级建筑
    autoUpgradeExpire=0, -- 自动升级建筑的剩余时间
    movingBuildId = nil,--移动中的建筑ID
}

function buildingVoApi:clear()
    --self.serverChangeData=true
    for k,v in pairs(self.allBuildings) do
         v=nil
    end
    self.allBuildings={}
end

function buildingVoApi:init()
    require "luascript/script/game/gamemodel/building/buildingVo"    
    for k,v in pairs(homeCfg.buildingUnlock) do
      self.allBuildings[k]=buildingVo:new(k)
    end
end

function buildingVoApi:initBuild(id,t,l)
     local tmpVo=self.allBuildings[id]
     local s=1
     --[[
     if buildingSlotVoApi.allBuildingSlots[id]~=nil then
         s=2
     end
     ]]
     tmpVo:initWithData(t,l,s)
     if id == 1 and t == 7 then
        G_updatePlayerEnergyMax()
     end
end

function buildingVoApi:remove(id)
     self.allBuildings[id]=nil
end

function buildingVoApi:getBuildiingVoByBId(id)
     local tmpVo=self.allBuildings[id]
     if tmpVo~=nil then
         return tmpVo
     else
         return nil
     end
end
function buildingVoApi:getBuildingVoHaveByBtype(type)
     local resultTb={}
     for k,v in pairs(self.allBuildings) do
         if v.type==type and v.level>0 then
             --resultTb[k]=v
             table.insert(resultTb,v)
         end
     end
     return resultTb
end
function buildingVoApi:getBuildingVoByBtype(type)
     local resultTb={}
     for k,v in pairs(self.allBuildings) do
         if v.type==type then
             --resultTb[k]=v
             table.insert(resultTb,v)
         end
     end
     return resultTb
end

--得到某类型建筑正在升级的最大等级的vo
function buildingVoApi:getMaxLevelingBuildingVoByBtype(type)
     local buildingVo
     for k,v in pairs(self.allBuildings) do
         if v.type==type and v.status == 2 then
              if buildingVo and v.level > buildingVo.level then
                buildingVo = v
              else
                buildingVo = v
              end
         end
     end
     return buildingVo
end

--判断是否有某种建筑
function buildingVoApi:getBuildingVoIsBuildByBtype(type)
    local resultTb={}
    local result=false
     for k,v in pairs(self.allBuildings) do
         if v.type==type then
             --resultTb[k]=v
             table.insert(resultTb,v)
         end
     end
     for k,v in pairs(resultTb) do
        if v.level>0 then
            result=true;
        end
     
     end
     
     return result

end
function buildingVoApi:isHaveResBuilding()

  local isHave = false
  for i=1,4 do
    if self:getBuildingVoIsBuildByBtype(i)==true then
       isHave=true
       break
    end
  end
  return isHave

end


function buildingVoApi:unlockBuildingByCommanderCenterLevel()
    local buildVo=self:getBuildingVoByBtype(7)[1]
    local jsAreas= homeCfg.pIndexArrayByLevel
    for k,v in pairs(jsAreas) do
        local infoTb=v
        if k<=buildVo.level then 
            for i=1,#infoTb do
                local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
                if tmpBuild and tmpBuild:getStatus() == -1 and tmpBuild.id<16 then --指挥中心达到等级，解锁建筑
                    tmpBuild:setStatus(0)
                end
                --如果是地库的话, 只有本账号以前做过地库引导, 地库才会出现
                if(tmpBuild.id==15)then
                    if self:checkDiKuOpen()==true then
                        tmpBuild:setStatus(1)
                    else
                        tmpBuild:setStatus(-1)
                    end
                end
            end
        end
    end
end

function buildingVoApi:unlockTankProduceTip(bid)
    local buildVo=self:getBuildingVoByBtype(6)[bid%10]
    if buildVo==nil then
        do return end
    end
    local jsAreas= homeCfg.pIndexArrayByTankFactoryLevel
    for k,v in pairs(jsAreas) do
        local infoTb=v
        if k==buildVo.level then 
            local tankName = getlocal("sample_ship_name_"..v)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tank_factory_un_lock",{tankName}),28)
        end
    end
end

function buildingVoApi:unlockBuildingTip()
    local buildVo=self:getBuildingVoByBtype(7)[1]
    local jsAreas= homeCfg.pIndexArrayByLevel
    for k,v in pairs(jsAreas) do
        local infoTb=v
        if k==buildVo.level then 
              for i=1,#infoTb do
                  local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
                  if tmpBuild.id<16 then

                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("command_finish_tip_"..buildVo.level),28)
                  end
                  
              end
        end
    end
end
--主基地升级解锁描述
function buildingVoApi:unlockBuildingDesc()
	local descStr=""
    local buildVo=self:getBuildingVoByBtype(7)[1]
    local jsAreas= homeCfg.pIndexArrayByLevel
	local commonMineNum=0
	local taiMineNum=0
    for k,v in pairs(jsAreas) do
        local infoTb=v
        if k==buildVo.level then 
			for i=1,#infoTb do
				local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
				if tmpBuild.id<16 or tmpBuild.id>100 then
					descStr=getlocal("command_finish_tip_"..buildVo.level)..","
				end
				if (tonumber(infoTb[i]))>15 and (tonumber(infoTb[i]))<45 then
					commonMineNum=commonMineNum+1
				end
				if (tonumber(infoTb[i]))>=45 then
					taiMineNum=taiMineNum+1
				end
			end
        end
    end
	if commonMineNum>0 then
		descStr=descStr..getlocal("unlockCommonMine",{commonMineNum})..","
	end
	if taiMineNum>0 then
		descStr=descStr..getlocal("unlockTaiMine",{taiMineNum})..","
	end
	if descStr~="" then
		descStr=getlocal("upgradeUnlock")..descStr
		descStr=string.sub(descStr,1,-2)
	end
	return descStr
end

function buildingVoApi:getPortBuilding()
    local resultTb={}

    for k,v in pairs(self.allBuildings) do
        if v.status>0 and (v.id<16 or v.id>100 ) then
            resultTb[v.id]=v
        end
    end

    local buildVo=self:getBuildingVoByBtype(7)[1]
    local jsAreas= homeCfg.pIndexArrayByLevel
    for k,v in pairs(jsAreas) do
        local infoTb=v
        if k<=buildVo.level then
            for i=1,#infoTb do
                local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
                if tmpBuild and tmpBuild.id<16 or tmpBuild.id>100 then
                    resultTb[tmpBuild.id]=tmpBuild
                end
            end
        else --未解锁的也要显示
            for i=1,#infoTb do
                local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
                if tmpBuild and tmpBuild.id<16 or tmpBuild.id>100 then
                    resultTb[tmpBuild.id]=tmpBuild
                end
            end
        end
    end
    return resultTb
end

function buildingVoApi:getHomeBuilding()
     local resultTb={}
     for k,v in pairs(self.allBuildings) do
         if v.status>0 and (v.id>=16 and v.id<=100) then
                resultTb[v.id]=v
         end
     end
     local buildVo=self:getBuildingVoByBtype(7)[1]
     local jsAreas= homeCfg.pIndexArrayByLevel
     for k,v in pairs(jsAreas) do
         local infoTb=v
         if k<=buildVo.level then
              for i=1,#infoTb do
                    
                  local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
                  if tmpBuild.status==-1 and (tmpBuild.id>=16 and tmpBuild.id<=100) then --指挥中心达到等级，解锁建筑
                     tmpBuild.status=0
                  end
                  if tmpBuild.status==0 and (tmpBuild.id>=16 and tmpBuild.id<=100) then
                      resultTb[tmpBuild.id]=tmpBuild
                  end
              end
         end
     end
     return resultTb
end

function buildingVoApi:getUpgradeBuildRequire(bid,btype)
      if bid~=nil then
          local bvo=self:getBuildiingVoByBId(bid)
    
          if bvo.type==-1 then 
              if bid<16 and btype==-1 then
                  btype=homeCfg.buildingUnlock[bid].type
              end
              local bcfg=buildingCfg[btype]
              return {1,Split(bcfg.metalConsumeArray,",")[1],Split(bcfg.oilConsumeArray,",")[1],Split(bcfg.siliconConsumeArray,",")[1]}
          else
              local curLevel=bvo.level
              local nextLevel=curLevel+1
              local bcfg=buildingCfg[bvo.type]
              if bvo.type==7 then
                  return {curLevel,Split(bcfg.metalConsumeArray,",")[nextLevel],Split(bcfg.oilConsumeArray,",")[nextLevel],Split(bcfg.siliconConsumeArray,",")[nextLevel]}
              else
                    local bRet = {nextLevel,Split(bcfg.metalConsumeArray,",")[nextLevel],Split(bcfg.oilConsumeArray,",")[nextLevel],Split(bcfg.siliconConsumeArray,",")[nextLevel]}

                    -- 深海秘宝建筑升级需要额外的道具
                    if bvo.type==21 then
                        table.insert(bRet,Split(bcfg.propConsumeArray,",")[nextLevel])
                    end

                    return bRet
              end
          end

      end
end

function buildingVoApi:checkUpgradeRequire(bid,btype)
      local buffData = G_findBuffData("b4")
      local buffData9 = G_findBuffData("b9")
      if buffData9 and buffData9.building==btype then
          buffData=buffData9
      end

      local require=self:getUpgradeBuildRequire(bid,btype)
      local results={}
      local result=true
      local have={}
      local needTb={}
      if require[1]>self:getBuildingVoByBtype(7)[1].level then
              results[1]=false
              result=false
              
      else
              results[1]=true
      end
      have[1]=self:getBuildingVoByBtype(7)[1].level
      needTb[1]=self:getBuildingVoByBtype(7)[1].level
      
      local desVate = 1
      local levelVo = activityVoApi:getActivityVo("leveling")
      if levelVo ~= nil and activityVoApi:isStart(levelVo) == true and bid == 1 then
        desVate = acLevelingVoApi:getDesVate()
      end

      local level2Vo = activityVoApi:getActivityVo("leveling2")
      if level2Vo ~= nil and activityVoApi:isStart(level2Vo) == true and bid == 1 then
        if acLeveling2VoApi:checkIfDesVate() == true then
          desVate = acLeveling2VoApi:getDesVate()
        end
      end

      local addValue1=1
      local addValue2=1
      local addValue3=1
      if buffData then
          addValue1=1-buffData.rate[1]
          addValue2=1-buffData.rate[2]
          addValue3=1-buffData.rate[3]
      end

      needTb[2]=tonumber(math.ceil(require[2] * desVate * addValue1) )
      if needTb[2]>playerVoApi:getR1() then
              results[2]=false
              result=false
      else
              results[2]=true
      end
      have[2]=playerVoApi:getR1()

      needTb[3]=tonumber(math.ceil(require[3] * desVate * addValue2))
      if needTb[3]>playerVoApi:getR2() then
              results[3]=false
              result=false
      else
              results[3]=true
      end
      have[3]=playerVoApi:getR2()

      needTb[4]=tonumber(math.ceil(require[4] * desVate * addValue3))
      if needTb[4]>playerVoApi:getR3() then
              results[4]=false
              result=false
      else
              results[4]=true
      end
      have[4]=playerVoApi:getR3()

        if require[5] then
            local bcfg = buildingCfg[btype]
            local needItem = FormatItem(bcfg.pid,nil,true)[1]
            needTb[5]=tonumber(math.ceil(require[5]))
            have[5]=relicVoApi:getPropNum(needItem.key)
            if needTb[5]>have[5] then
                results[5]=false
                result=false
            else
                results[5]=true
            end
        end
      return result,results,have,needTb
end

function buildingVoApi:checkUpgradeBeforeSendServer(bid,btype)
    local bvo=buildingVoApi:getBuildiingVoByBId(bid)
    if bvo and bvo.level==0 then
        local result= self:checkUpgradeRequire(bid,btype)
        if result==false then
            do return 2 end
        end
        return 0
    elseif buildingSlotVoApi:getFreeSlotNum()<=0 then
        if(G_vipQueueOpen()==false)then
            local desStr=getlocal("build_deque_prompt");
            if playerVoApi:getBuildingSlotNum()==7 then
                desStr=getlocal("build_deque_prompt2");
            end
            local smallD=smallDialog:new()
            smallD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),desStr,nil,10)
        end
        do
            return 1
        end
    end
    local result= self:checkUpgradeRequire(bid,btype)
    if result==false then
        do
            return 2
        end
    end
    return 0
end
function buildingVoApi:upgrade(bid,btype,st,et)
    local bvo=self:getBuildiingVoByBId(bid)
    if mainUI and mainUI.m_mtRefresh ~= true then
        mainUI.m_mtRefresh=true--刷新主线任务显示
    end
    return true
end

function buildingVoApi:removeBuild(bid)
    local bvo=self:getBuildiingVoByBId(bid)
    bvo:initWithData(-1,0,0)
    buildings:removeBuild(bid)--移除建筑
    portScene:removeNightLight(bid) -- 移除灯光
end
--获取正常的建筑升级下一级的信息
function buildingVoApi:getUpgradeTotalTimeByBid(bid)
    local bvo=self:getBuildiingVoByBId(bid)
    return  tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1])
end

--取消建筑升级 返回值 0:已经升级完成
function buildingVoApi:checkCancleUpgradeBuildBeforeServer(bid)
    local bvo=self:getBuildiingVoByBId(bid)
    if bvo.status==1 then
        local tsD=smallDialog:new()
        tsD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisfinish"),nil,10)
        do
            return false
        end
    end
    return true
end
--取消建筑升级 返回值 0:已经升级完成
function buildingVoApi:cancleUpgradeBuild(bid)
    do
        return true
    end
    local bvo=self:getBuildiingVoByBId(bid)
    G_cancelPush("b"..bid,G_BuildUpgradeTag)
    if bvo.status==1 then
        local tsD=smallDialog:new()
        tsD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisfinish"),nil,10)
        do
            return false
        end
    elseif bvo.status==2 then
        if bvo.level>0 then
           bvo.status=1 --修改建筑状态
        else
           bvo.status=0
        end
        buildingSlotVoApi:remove(bvo.id) --移除升级队列
        --退还部分资源
        local require=buildingVoApi:getUpgradeBuildRequire(bid,bvo.type)
        local th=0.5
            playerVoApi:useResource(-math.ceil(require[2]*th),-math.ceil(require[3]*th),-math.ceil(require[4]*th),0,0,0)
        
    end
    return true
end

function buildingVoApi:checkSuperUpgradeBuildBeforeServer(bid)
    local bvo=self:getBuildiingVoByBId(bid)
    if bvo.status==1 then
        local tsD=smallDialog:new()
        tsD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisSpeed"),nil,10)
        do
            return false
        end
    elseif bvo.status==2 then
    end
    return true
end

function buildingVoApi:superUpgradeBuild(bid,cost,discount,showTipsWait)
    buildingSlotVoApi:upgradeSuccess(bid,cost,discount,showTipsWait)
    return true
end

function buildingVoApi:getTotalProduceCapacity()
    local r1,r2,r3,r4,gd
    local r1Cfg,r2Cfg,r3Cfg,r4Cfg,gdCfg=buildingCfg[1],buildingCfg[2],buildingCfg[3],buildingCfg[4],buildingCfg[5]
    local c1,c2,c3,c4,c5=0,0,0,0,0
    for k,v in pairs(self.allBuildings) do
         if v.level>0 then
              if v.type==1 then
                    c1=c1+tonumber(Split(r1Cfg.capacity,",")[v.level])
              elseif v.type==2 then
                    c2=c2+tonumber(Split(r2Cfg.capacity,",")[v.level])
              elseif v.type==3 then
                    c3=c3+tonumber(Split(r3Cfg.capacity,",")[v.level])
              elseif v.type==4 then
                    c4=c4+tonumber(Split(r4Cfg.capacity,",")[v.level])
              elseif v.type==5 then
                    c5=c5+tonumber(Split(gdCfg.capacity,",")[v.level])
              end
         end
    end
    local commandCenter=self:getBuildingVoByBtype(7)[1] --指挥中心只有一个且等级至少是一级
    local cbCfg=buildingCfg[7]
    local ccenter=tonumber(Split(cbCfg.capacity,",")[commandCenter.level])
    c1=c1+ccenter
    c2=c2+ccenter
    c3=c3+ccenter
    c4=c4+ccenter
    c5=c5+ccenter
    local restores=self:getBuildingVoByBtype(10)  --仓库有可能没有
    local cCfg=buildingCfg[10]
    local cc=0
    for k,v in pairs(restores) do
         if v.level>0 then
            cc=tonumber(Split(cCfg.capacity,",")[v.level])
            c1=c1+cc
            c2=c2+cc
            c3=c3+cc
            c4=c4+cc
            c5=c5+cc
         end
    end

    local addNum=0
    local buffData18 = G_findBuffData("b18")
    if buffData18 then
        addNum=buffData18.rate
    end

    --全资源容量提升x%（增加类）
    local resAdd=G_addBuff("b37") or 0
    -- 船坞
    resAdd = resAdd + dockRefitVoApi:getResCapacityAddBuff()
    local addNumTb={c1*resAdd, c2*resAdd, c3*resAdd, c4*resAdd, c5*resAdd}
    
    local techVo2=technologyVoApi:getTechVoByTId(25)
    if techVo2~=nil then
        if techVo2.level~=nil and techVo2.level>0 then
           local upPercent=0.05*techVo2.level*(1+addNum)
           c1=math.floor(c1*upPercent)+c1
           c2=math.floor(c2*upPercent)+c2
           c3=math.floor(c3*upPercent)+c3
           c4=math.floor(c4*upPercent)+c4
           c5=math.floor(c5*upPercent)+c5
        end
    end

    c1=c1+addNumTb[1]
    c2=c2+addNumTb[2]
    c3=c3+addNumTb[3]
    c4=c4+addNumTb[4]
    c5=c5+addNumTb[5]

    return c1,c2,c3,c4,c5
end


function buildingVoApi:getTotalProduceSpeedAndCapacityByBType(btype)
    local allBuildVo=self:getBuildingVoByBtype(btype)
    local tspeed=0
    local tcapacity=0
    for k,v in pairs(allBuildVo) do
         if v.level>0 then
             local bCfg=buildingCfg[btype]
             tspeed=tspeed+ tonumber(Split(bCfg.produceSpeed,",")[v.level])
             tcapacity=tcapacity+tonumber(Split(bCfg.capacity,",")[v.level])
         end
    end
    
    local commandCenter=self:getBuildingVoByBtype(7)[1] --指挥中心只有一个且等级至少是一级
    local cbCfg=buildingCfg[7]
    tspeed=tspeed+ tonumber(Split(cbCfg.produceSpeed,",")[commandCenter.level])
    tcapacity=tcapacity+tonumber(Split(cbCfg.capacity,",")[commandCenter.level])
    local baseSpeed=tspeed
    local restores=self:getBuildingVoByBtype(10)  --仓库有可能没有
    
    for k,v in pairs(restores) do
         if v.level>0 then
            local bCfg=buildingCfg[10]
            tcapacity=tcapacity+tonumber(Split(bCfg.capacity,",")[v.level])
         end
    end

    local tcapacity_base=tcapacity

    local addNum=0
    local buffData18 = G_findBuffData("b18")
    if buffData18 then
        addNum=buffData18.rate
    end

    local techIDs={15,16,17,18,19}
    local techId=techIDs[tonumber(btype)]
    local techVo=technologyVoApi:getTechVoByTId(techId)
    local addSpeed=0
    if techVo~=nil then
         if techVo.level~=nil and techVo.level>0 then
               local upPercent=0.05*techVo.level*(1+addNum)
               addSpeed=math.floor(baseSpeed*upPercent)
         end
    end
    
    for k,v in pairs(useItemSlotVoApi:getAllSlots()) do
        if propCfg["p"..k].buffType==btype then
            addSpeed=addSpeed+math.floor(baseSpeed*(propCfg["p"..k].buffValue/100))
            break
        end

    end
    tspeed=tspeed+addSpeed
    local result,baseNum = allianceVoApi:isAllianceWarBuff()
    if result then
        tspeed=tspeed+math.floor(baseSpeed*(baseNum/100))
    end
    if  acCrystalYieldVoApi~=nil and acCrystalYieldVoApi:getAcVo()~=nil and base.serverTime > acCrystalYieldVoApi:getAcVo().st and base.serverTime<acCrystalYieldVoApi:getAcVo().et and btype==5 then
        tspeed=tspeed*2
    end

    local techVo2=technologyVoApi:getTechVoByTId(25)
    if techVo2~=nil then
        if techVo2.level~=nil and techVo2.level>0 then
           local warehouseStorage=playerCfg.warehouseStorage[playerVoApi:getVipLevel()+1]
           local upPercent=0.05*techVo2.level*(1+addNum)+warehouseStorage
           tcapacity=math.floor(tcapacity*upPercent)+tcapacity
        else
        	local warehouseStorage=playerCfg.warehouseStorage[playerVoApi:getVipLevel()+1]
	        tcapacity=math.floor(tcapacity*warehouseStorage)+tcapacity
        end
    else
       local warehouseStorage=playerCfg.warehouseStorage[playerVoApi:getVipLevel()+1]
       tcapacity=math.floor(tcapacity*warehouseStorage)+tcapacity

    end

    if checkPointVoApi then
        local addPercent=checkPointVoApi:getResAddPercent()
        tspeed=tspeed+math.floor(baseSpeed*addPercent)
    end

    --区域战buff
    local buffValue=0
    if localWarVoApi then
        local buffType=7
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            buffValue=G_getLocalWarBuffValue(buffType)
        end
        tspeed=tspeed+math.floor(baseSpeed*buffValue)
    end
    
    local warStatueBuff=0 --战争塑像的加成
    local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("madeSpeed")
    warStatueBuff=skillBuff.madeSpeed or 0
    if warStatueBuff>0 then
      warStatueBuff=baseSpeed*warStatueBuff
      tspeed=tspeed+warStatueBuff
    end
    if base.baseSkinSwitch2 == 1 then
        local buffValue = baseSkinVoApi:getBuffValueByKey("madeSpeed")
        if buffValue > 0 then
          tspeed=tspeed+baseSpeed*buffValue
        end
    end

    -- 称号系统
    if roleTitleVoApi:checkOpen() then
        local buffValue = roleTitleVoApi:getBuffMadeSpeed()
        if buffValue and buffValue > 0 then
            tspeed=tspeed+baseSpeed*buffValue
        end
    end

    if medalVoApi:isOpenMedal() == 1 then
      local speedBuffValue = medalVoApi:getSuitValueForProduceSpeed()
      tspeed=tspeed+baseSpeed*speedBuffValue
    end
    
    -- 繁荣度提升资源产量
    if base.switchBoom==1 and base.boomRes==1 then
        local resAdd = boomVoApi:getResAdd()
        tspeed = math.floor(tspeed*(1+resAdd))
    end

    --国土保卫战期间buff
    if invaderVoApi then
        local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_3)
        if buffEffected == true then
            local buffValueCfg = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_3)
            tspeed = tspeed - tspeed*buffValueCfg
        end
    end

    -- 王者之争科技加成
    if kingBattleVoApi:isOpen() then
        local techAddSpeed = baseSpeed * kingBattleVoApi:getTechValue("t201")
        tspeed = tspeed + techAddSpeed
    end

    --全部资源产量提升x%（增加类）
    local resAdd=G_addBuff("b36") or 0
    tspeed = math.floor(tspeed*(1+resAdd))

    -- 机甲控制室加成
    local mechaControlAdd = mechaVoApi:getControlBuffValue(5)
    if mechaControlAdd and mechaControlAdd > 0 then
        tspeed = math.floor(tspeed*(1+mechaControlAdd))
    end

    -- 船坞w4武器s412炮弹加成
    local dockRefitAdd = dockRefitVoApi:getResProduceSpeedAddBuff()
    if dockRefitAdd and dockRefitAdd > 0 then
        tspeed = math.floor(tspeed*(1+dockRefitAdd))
    end

    if warLandVoApi:checkOpen() == true then
        -- 战地孤岛加成
        local warLandMadeSpeed = warLandVoApi:getMadeSpeed()
        if warLandMadeSpeed and warLandMadeSpeed > 0 then
            tspeed = math.floor(tspeed*(1+warLandMadeSpeed))
        end
    end

    --全资源容量提升x%（增加类）
    local addCapactity=0
    local resAdd=G_addBuff("b37") or 0
    -- 船坞改造厂
    resAdd = resAdd + dockRefitVoApi:getResCapacityAddBuff()
    tcapacity = tcapacity+math.floor(tcapacity_base*resAdd)

    return tspeed,tcapacity
end


function buildingVoApi:getBuildingsEnableUpgrade()
    local buildTab={};
    for k,v in pairs(self.allBuildings) do
         if tonumber(v.status)==1 then
            if v.level>0 and v.type~=-1 and v.type~=9 and v.type~=19 then
                if tonumber(v.level)<tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel")) then
                    if v.type==18 and v.level>=buildingVoApi:canUpgradeMaxLevel(18) then
                    elseif v.type==20 and v.level>=buildingCfg[v.type].maxLevel then
                    else
                        table.insert(buildTab,v)
                    end
                end
            end
         end
    end
    table.sort(buildTab,function(a,b) return a.level<b.level end)

    for k,v in pairs(buildingSlotVoApi:sortBuilding()) do
        table.insert(buildTab,1,buildingVoApi:getBuildiingVoByBId(v.bid))
        end
    
    
    return buildTab;

end


--判断是否是资源建筑
function buildingVoApi:checkIsResource(bid)
  if (bid>=16 and bid<=100) then
    return true
  end
  return false
end

-- showType 1 显示全部  2 仅显示核心建筑
function buildingVoApi:getBuildingsEnableUpgradeForShow(showType)
    local buildTab={};
    --先添加所有已解锁并且建筑完成的建筑
    for k,v in pairs(self.allBuildings) do
        if tonumber(v.status)==1 then
          if v.level>0 and v.type~=-1 and v.type~=9 and v.type~=19 then
              if tonumber(v.level)<tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel")) then
                if showType ~= 2 or (showType == 2 and self:checkIsResource(v.id) == false) then
                    -- 等级限制：飞机场，精锐训练场
                    if (v.type==18 or v.type==20) and v.level>=buildingVoApi:canUpgradeMaxLevel(v.type) then
                    else
                        table.insert(buildTab,v)
                    end
                end
              end
          end 
        end
    end    
    --若不是仅显示核心建筑，那么如果有已解锁的空地需要添加空地图标
    if showType ~= 2 then
      local isAddHome,isAddOil = false,false

      local buildVo=self:getBuildingVoByBtype(7)[1]
      local jsAreas= homeCfg.pIndexArrayByLevel
      for k,v in pairs(jsAreas) do
          if isAddHome == true and isAddOil == true then
              break
          end
          if k<=buildVo.level then
              for i=1,#v do
                  if isAddHome == true and isAddOil == true then
                      break
                  end
                  
                  local tmpBuild=self.allBuildings[tonumber(v[i])]
                  if tmpBuild.status == 0 and self:checkIsResource(tmpBuild.id) == true then --指挥中心达到等级，解锁资源空地
                      local bCfg = homeCfg.buildingUnlock[tmpBuild.id]
                      if type(bCfg.type) == "number" and bCfg.type == 4 and isAddOil == false then
                         table.insert(buildTab,tmpBuild)
                         isAddOil = true
                      elseif type(bCfg.type) == "table" and isAddHome == false then
                         table.insert(buildTab,tmpBuild)
                         isAddHome = true
                      end
                  end
              end
          end
      end
    end

    local function sortFunc(a,b)
      if a.status == 0 and b.status == 0 then
        local bCfg = homeCfg.buildingUnlock[a.id]
        if type(bCfg.type) == "number" and bCfg.type == 4 then
           return false
        elseif type(bCfg.type) == "table" then
           return true
        end
      end
      return a.level<b.level
    end
    table.sort(buildTab,sortFunc)

    for k,v in pairs(buildingSlotVoApi:sortBuilding()) do
        local bvo = buildingVoApi:getBuildiingVoByBId(v.bid)
        if showType ~= 2 or (showType == 2 and self:checkIsResource(bvo.id) == false) then
          table.insert(buildTab,1,bvo)
        end
    end    

    return buildTab;

end
--取出每种资源所占百分比
function buildingVoApi:getResourcePercent()
    local r1,r2,r3,r4,rG=0,0,0,0,0;
    local r1t,r2t,r3t,r4t,rGt=self:getTotalProduceCapacity()
    --local a,r1Total=self:getTotalProduceSpeedAndCapacityByBType(1)
    r1=(playerVoApi:getR1()/r1t)*100
    
    --local b,r2Total=self:getTotalProduceSpeedAndCapacityByBType(2)
    r2=(playerVoApi:getR2()/r2t)*100
    
    --local c,r3Total=self:getTotalProduceSpeedAndCapacityByBType(3)
    r3=(playerVoApi:getR3()/r3t)*100
    
    --local d,r4Total=self:getTotalProduceSpeedAndCapacityByBType(4)
    r4=(playerVoApi:getR4()/r4t)*100
    
    --local e,rGTotal=self:getTotalProduceSpeedAndCapacityByBType(5)
    rG=(playerVoApi:getGold()/rGt)*100
    
    return r1,r2,r3,r4,rG;

end

function buildingVoApi:getProtectResource()
    local tab=self:getBuildingVoByBtype(10)
    local ret=0
    for k,v in pairs(tab) do
      if v.level>0 then
       ret=ret+tonumber(Split(buildingCfg[v.type].capacity,",")[v.level])
      end

    end
    local tecVo = technologyVoApi:getTechVoByTId(25)
        
    --区域战buff
    if localWarVoApi then
        local buffType=9
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            local buffValue=G_getLocalWarBuffValue(buffType)
            ret=ret*(1-buffValue)
        end
    end

    local addNum=0
    local buffData18 = G_findBuffData("b18")
    if buffData18 then
        addNum=buffData18.rate
    end

    local num=0
    if tecVo.level>0 then
        num=math.floor(ret*tonumber(Split(techCfg[25].value,",")[tecVo.level])/100)*(1+addNum)
    end

    --仓库保护资源提升x%（增加类）
    local resAdd=G_addBuff("b38") or 0
    local num2=0
    if resAdd and resAdd>0 then
      num2=math.floor(ret*resAdd)
    end
    ret=math.floor(ret+num+num2)

    -- if tecVo.level>0 then
    --      ret=ret+math.floor(ret*tonumber(Split(techCfg[25].value,",")[tecVo.level])/100)
         
    -- end
    
    return ret

end

--获取正在升级的建筑剩余时间
function buildingVoApi:getUpgradeLeftTime(bid)
    local svo=buildingSlotVoApi:getSlotByBid(bid)
    if svo then
      local result=svo.et-base.serverTime
      if result<0 then
          result=0
      end
      return  result
    end
    return 0
end

--获取正在升级的建筑总升级时长
function buildingVoApi:getUpgradingTotalUpgradeTime(bid)
    local svo=buildingSlotVoApi:getSlotByBid(bid)
    if svo==nil then
        do
            return nil
        end
    end
    return  svo.et-svo.st
end
--获取建造时间(需要考虑科技)
function buildingVoApi:getBuildingTime(btype,level,addValue)
    local bcfg=buildingCfg[btype]
    local tcf=tonumber(Split(bcfg.timeConsumeArray,",")[level+1])
    
    --区域战buff
    local buffValue=0
    if localWarVoApi then
        local buffType=1
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            buffValue=G_getLocalWarBuffValue(buffType)
        end
    end

    --超级装备技能提升
    local sEquipValue = 0
    if base.superEquipSwitch == 1 then
        sEquipValue = superEquipVoApi:getSkillValue(4)
    end

    local totalValue=1+buffValue+sEquipValue

    local addNum=0
    local buffData18 = G_findBuffData("b18")
    if buffData18 then
        addNum=buffData18.rate
    end
    local jzxTechVo=technologyVoApi:getTechVoByTId(23)
    if jzxTechVo~=nil and jzxTechVo.level>0 then
      totalValue = totalValue + 0.05*jzxTechVo.level*(1+addNum)
    end

    local warStatueBuff=0 --战争塑像的加成
    local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("buildSpeed")
    warStatueBuff=skillBuff.buildSpeed or 0
    totalValue=totalValue+warStatueBuff

    if base.baseSkinSwitch2 == 1 then--皮肤
        local buffValue = baseSkinVoApi:getBuffValueByKey("buildSpeed")
        if buffValue > 0 then
          totalValue = totalValue + buffValue
        end
    end

    -- 称号系统
    if roleTitleVoApi:checkOpen() then
        local buffValue = roleTitleVoApi:getBuffBuildSpeed()
        if buffValue and buffValue > 0 then
            totalValue = totalValue + buffValue
        end
    end

    if addValue and addValue>0 then
      totalValue = totalValue + addValue
    end

    tcf = math.ceil(tcf/totalValue)
    
    return tcf
end

--判断是否所有建筑等级全是最高级别
function buildingVoApi:isAllBuildingsMax()
    -- local isAllMax=true
    -- for k,v in pairs(self.allBuildings) do
    --     if v.type<=0 or v.type==9 or (v.type>=11 and v.type<=13) or (v.type>=15 and v.type<=17) or v.type==101 or v.type==102 or v.type==103 or v.type==104 or v.type==105 then
    --     else   
    --         if v.level~=tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel")) then
    --             isAllMax=false
    --             break
    --         end
    --     end 
    -- end
    -- return isAllMax

    local isAllMax=true
    local buildingsNum=0
    for k,v in pairs(self.allBuildings) do
        --判断是否是可以建造和升级的建筑
        if v and v.type and v.type>0 and (v.type<=10 or v.type==14) then
            buildingsNum=buildingsNum+1
            -- print('k,v.type,',k,v.type)
            -- print('getlocal(buildingCfg[v.type].buildName),v.level,playerVoApi:getMaxLvByKey("buildingMaxLevel")',getlocal(buildingCfg[v.type].buildName),v.level,playerVoApi:getMaxLvByKey("buildingMaxLevel"))
            local maxLevel=buildingCfg[v.type].maxLevel
            -- print("maxLevel",maxLevel)
            if v.level<tonumber(maxLevel) and v.level<tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel")) then
                isAllMax=false
                break
            end
        end
    end
    -- print("buildingsNum,homeCfg.canBuildNumber",buildingsNum,homeCfg.canBuildNumber)
    if buildingsNum<homeCfg.canBuildNumber then
        isAllMax=false
    end
    return isAllMax
end

--同一类type的，等级level最高的建筑
function buildingVoApi:getBuildingVoByLevel(type)
    local bvo=nil
    local haveTypeTab=self:getBuildingVoHaveByBtype(type)
    if haveTypeTab and SizeOfTable(haveTypeTab)>0 then
        for k,v in pairs(haveTypeTab) do
            if v and v.level and v.level>0 then
                if bvo==nil then
                    bvo=v
                else
                    if bvo.level and bvo.level<v.level then
                        bvo=v
                    end
                end
            end
        end
    end
    return bvo
end

--解锁的资源地块的数量
function buildingVoApi:unlockResourcePortNum()
    local portNum=0
    local buildVo=self:getBuildingVoByBtype(7)[1]
    local jsAreas= homeCfg.pIndexArrayByLevel
    for k,v in pairs(jsAreas) do
        local infoTb=v
        if k<=buildVo.level then 
            for i=1,#infoTb do
                local portId=infoTb[i]
                if portId and (tonumber(portId)>=16 and tonumber(portId)<=100 )then
                    portNum=portNum+1
                end
            end
        end
    end
    return portNum
end

--是否还有空的资源地块
function buildingVoApi:isHasEmptyPort()
    local portNum=self:unlockResourcePortNum()
    local hasResourcePortNum=0
    for i=1,4 do
        local haveTypeTab=self:getBuildingVoHaveByBtype(i)
        if haveTypeTab then
            hasResourcePortNum=hasResourcePortNum+SizeOfTable(haveTypeTab)
        end
    end
    if portNum==hasResourcePortNum then
        return false
    end
    return true
end

--是否还有没建造的建筑
function buildingVoApi:isHasNOBuild()
  local isHas=false
  for k,v in pairs(self.allBuildings) do
    if v.status==0 then
       isHas=true
       break
    end
  end
  return isHas
end

-- 设置是否开启自动升级建筑
function buildingVoApi:setAutoUpgradeBuilding(value) 
    self.autoUpgradeBuilds = tonumber(value)
end

-- 获取是否开启自动升级建筑
function buildingVoApi:getAutoUpgradeBuilding()
    return (self.autoUpgradeBuilds==nil and 0 or self.autoUpgradeBuilds)
end

-- 设置自动升级建筑的剩余时间
function buildingVoApi:setAutoUpgradeExpire(value)
    self.autoUpgradeExpire = tonumber(value)
end

-- 获取自动升级建筑的剩余时间  自动升级开启时：功能截止时间   自动升级关闭时：功能剩余时间
function buildingVoApi:getAutoUpgradeExpire()
    if self.autoUpgradeExpire==nil or self.autoUpgradeExpire<=0 then
        self.autoUpgradeExpire = 0
    end
    return self.autoUpgradeExpire
end

--获得自动升级下一个要升级的建筑
function buildingVoApi:getNextUpgradeVo( ... )
    local bid=nil 
    local buildTab={};
    for k,v in pairs(self.allBuildings) do
         if tonumber(v.status)==1 then
            if v.level>0 and v.type~=-1 and v.type~=19 then -- type=19是精锐训练基地，不能自动升级
                local t =v.type
                -- print("建筑类型==="..t)
                local sortid=tonumber(buildingCfg[t].sortId)
                local bvo=v
                -- print("sortid=="..sortid)
                bvo:setSortId(sortid)
                if tonumber(bvo.level)<tonumber(self:canUpgradeMaxLevel(bvo.type)) and self:checkUpgradeRequire(bvo.id,bvo.type) then  
                    table.insert(buildTab,bvo)
                end
                -- if tonumber(v.level)<tonumber(buildingCfg[v.type].maxLevel) then
                -- local result=self:checkUpgradeRequire(bvo.id,bvo.type)
                -- if result==true and tonumber(bvo.level)<tonumber(self:canUpgradeMaxLevel(bvo.type)) then  
                --   table.insert(buildTab,bvo)
                -- end
            end
         end
    end
    table.sort(buildTab,function(a,b)    
      
            return a.level<b.level
      end
      )
    local nextTab={}
    local nextVo=nil 
    if SizeOfTable(buildTab)>0 then 
      table.insert(nextTab,buildTab[1])
      nextVo=buildTab[1]
    else
      return nextVo  
    end
    --检测除此之外还有没有相同等级的建筑
    for k,v in pairs(buildTab) do 
      local vo=v 
      if vo.level==nextTab[1].level then 
        table.insert(nextTab,vo)
      end  
    end  

     table.sort(nextTab,function(a,b)    
      
            return a.sortId<b.sortId
      end
      )
    nextVo=nextTab[1]
    return nextVo
end

-- 获取建筑最高可以升级的等级
function buildingVoApi:canUpgradeMaxLevel(btype)
    local bcfg = buildingCfg[btype]
    local maxLevel
    if btype==19 then
        maxLevel = eliteShipVoApi:getBuildMaxLv()
    else
        maxLevel = math.min(bcfg.maxLevel,playerVoApi:getMaxLvByKey("buildingMaxLevel"))
    end
    return maxLevel
end

-- 获取所有建筑
function buildingVoApi:getAllBuildings()
    return self.allBuildings
end

--更新建筑数据
function buildingVoApi:updateBuild(bid,btype,blevel)
    if self.allBuildings then
        for k,v in pairs(self.allBuildings) do
            if v and v.id==bid then
                self.type=btype
                self.level=blevel
                self.status=1
                if bid == 1 and btype == 7 then
                  G_updatePlayerEnergyMax()
                end
            end
        end
    end
end

-- 检查地库是否开放
function buildingVoApi:checkDiKuOpen()
    local flag = false
    local allTanks = tankVoApi:getAllTanks()
    for k,v in pairs(allTanks) do
        if(tankCfg[k].inWarehouse)then
            flag = true
            break
        end
    end
    return flag
end

--得到某类型建筑正在升级的最大等级的vo
function buildingVoApi:getMaxLevelBuildingVoByBtype(btype)
     local buildingVo
     for k,v in pairs(self.allBuildings) do
        if v.type==btype then
            if buildingVo and v.level > buildingVo.level then
              buildingVo = v
            else
              buildingVo = v
            end
        end
     end
     return buildingVo
end

function buildingVoApi:setMovingBuildId(bid)
  if bid then
    self.movingBuildId = bid
  end
end

-- 检查该建筑是否解锁，解锁了返回当前等级
function buildingVoApi:isLockBuild(bid)
    if bid==11 then --异星科技
        return base.alien==1 and playerVoApi:getPlayerLevel()>=alienTechCfg.openlevel
    elseif bid==12 then
        return base.heroSwitch==1
    elseif bid==15 then
        return base.isAllianceSwitch==1
    elseif bid==101 then
        return base.ifAccessoryOpen==1 and playerVoApi:getPlayerLevel()>=8
    elseif bid==103 then
        local permitLevel = superEquipVoApi:getPermitLevel()
        return base.superEquipSwitch==1 and permitLevel and playerVoApi:getPlayerLevel()>=permitLevel
    elseif bid==104 then
        return base.alienWeaponSwitch==1 and playerVoApi:getPlayerLevel()>=alienWeaponCfg.funcOpenLv
    elseif bid==105 then
        local permitLevel = armorMatrixVoApi:getPermitLevel()
        return permitLevel and playerVoApi:getPlayerLevel()>=permitLevel
    elseif bid==107 then
        local permitLevel=tenderVoApi:getPermitLevel()
        return base.tenderSwitch==1 and permitLevel and playerVoApi:getPlayerLevel()>=permitLevel
    elseif bid==109 then
        return playerVoApi:getPlayerLevel()>=boatSkinVoApi:getOpenLevel()
    elseif bid==120 then
        return playerVoApi:getPlayerLevel()>=dormitoryVoApi:getOpenLv()
    elseif bid==122 then
        return playerVoApi:getPlayerLevel()>=mechaVoApi:getOpenLv()
    elseif bid == 123 then
        return playerVoApi:getPlayerLevel()>=warTechVoApi:getShowBuildLevel()
    elseif bid == 124 then
        return playerVoApi:getPlayerLevel()>=strategyCenterVoApi:getShowBuildLevel()
    elseif bid == 125 then
        return playerVoApi:getPlayerLevel()>=shipFormationVoApi:getShowBuildLevel()
    elseif bid == 126 then
        return playerVoApi:getPlayerLevel()>=poseidonVoApi:getShowBuildLevel()
    elseif bid == 127 then
        return playerVoApi:getPlayerLevel()>=relicVoApi:getOpenLv()
    elseif bid == 128 then
        return playerVoApi:getPlayerLevel()>=dockRefitVoApi:getOpenLv()
    elseif bid == 129 then
        return playerVoApi:getPlayerLevel()>=warLandVoApi:getOpenLv()
    end
end

--获得待移动资源矿点建筑id
function buildingVoApi:getMovingBuildId()
  return self.movingBuildId
end

function buildingVoApi:removeMovingBuildId()
  self.movingBuildId = nil
end

--移动资源矿点 将待移动的资源矿点跟toBid的矿点交换位置
function buildingVoApi:moveBuild(toBid)
    -- print("~~~~~~~~moveBuild: ", toBid, self.movingBuildId)
    if self.movingBuildId and toBid then
      local moveBvo = self:getBuildiingVoByBId(self.movingBuildId)
      local toBvo   = self:getBuildiingVoByBId(toBid)
      if moveBvo and toBvo then
        -- local moveTb = {moveBvo.status, moveBvo.level, moveBvo.upgradePercent, moveBvo.type, moveBvo.lastStatus, moveBvo.sortId}
        -- local toTb = {toBvo.status, toBvo.level, toBvo.upgradePercent, toBvo.type, toBvo.lastStatus, toBvo.sortId}

        -- moveBvo.status = toTb[1]
        -- moveBvo.level  = toTb[2]
        -- moveBvo.upgradePercent = toTb[3]
        -- moveBvo.type   = toTb[4]
        -- moveBvo.lastStatus     = toTb[5]
        -- moveBvo.sortId = toTb[6]

        -- toBvo.status = moveTb[1]
        -- toBvo.level  = moveTb[2]
        -- toBvo.upgradePercent = moveTb[3]
        -- toBvo.type   = moveTb[4]
        -- toBvo.lastStatus     = moveTb[5]
        -- toBvo.sortId = moveTb[6]

        -- print("~~~~~~~~moveBvo: ", moveBvo.status, moveBvo.level, moveBvo.upgradePercent, moveBvo.type, moveBvo.lastStatus, moveBvo.sortId)
        -- print("~~~~~~~~toBvo: ", toBvo.status, toBvo.level, toBvo.upgradePercent, toBvo.type, toBvo.lastStatus, toBvo.sortId)
        
        local moveBuilding
        local toBuilding

        if buildings.allBuildings then
          moveBuilding = buildings.allBuildings[self.movingBuildId]
          toBuilding   = buildings.allBuildings[toBid]
        end
                
        if moveBuilding then
          moveBuilding:show(moveBuilding.parent,true)
          portScene:removeNightLight(self.movingBuildId) -- 移除灯光
          if moveBvo.type > 0 then
            portScene:initNightLight(self.movingBuildId,moveBvo.type)
          end
        end
        if toBuilding then
          toBuilding:show(toBuilding.parent,true)
          portScene:removeNightLight(toBid) -- 移除灯光
          if toBvo.type > 0 then
            portScene:initNightLight(toBid,toBvo.type)
          end
        end
        --退出移动
        mainUI:hideMoveUi()
      end
    end
end

--得到某类型建筑的最大等级的vo
function buildingVoApi:getMaxLevelingVoByBtype(type)
     local buildingVo
     for k,v in pairs(self.allBuildings) do
         if v.type==type then
              if buildingVo==nil then
                  buildingVo = v
              elseif v.level > buildingVo.level then
                  buildingVo = v
              end
         end
     end
     return buildingVo
end

function buildingVoApi:isMax(bvo)
    local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
    if bvo.id==6 then
        maxLv=1
    elseif bvo.id==106 then
        maxLv=buildingVoApi:canUpgradeMaxLevel(18)
    elseif bvo.id==116 then
        maxLv=buildingCfg[bvo.type].maxLevel
    end

    local isMax=bvo.level>=maxLv
    return isMax
end

function buildingVoApi:getBuidDesc(bvo)
    local descStr
    local tmpLv=(bvo.level<1 and 1 or bvo.level)
    if curBuildType<=5 or curBuildType==7 then
        descStr=getlocal(bcfg.buildDescription,{FormatNumber(Split(bcfg.produceSpeed,",")[tmpLv]),FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    elseif curBuildType==10 then
        descStr=getlocal(bcfg.buildDescription,{FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    else
        descStr=getlocal(bcfg.buildDescription)
    end
end

function buildingVoApi:getBuildingList()
    local bTb={}
    for k,v in pairs(self.allBuildings) do
        if v.status==2 then
          table.insert(bTb, v)
        end
    end

    local function sortfun(a,b)
        if a and b and tonumber(a.bid)>tonumber(b.bid) then
          return true
        end
    end
    table.insert(bTb, sortFunc)
    return bTb
end

function buildingVoApi:getBuildTypeById(bid)
    bid=tonumber(bid)
    local bvo=buildingVoApi:getBuildiingVoByBId(bid)
    local btype=bvo.type
    if bid<16 and btype==-1 then
        btype=homeCfg.buildingUnlock[bid].type
    end
    return btype
end

function buildingVoApi:getBuildPic(bType)
    local bcfg=buildingCfg[bType]
    local iconPic = bcfg.style
    if iconPic=="tie_kuang_building.png" then
        iconPic="newUi_build_style_tie.png" --铁矿
    elseif iconPic=="tai_kuang_building.png" then
        iconPic="newUi_build_style_shiyou.png" --石油
    elseif iconPic=="shi_you_building.png" then
        iconPic="newUi_build_style_lv.png" --铝矿
    elseif iconPic=="qian_kuang_building.png" then
        iconPic="newUi_build_style_tai.png" --钛矿
    end
    return iconPic
end

function buildingVoApi:refreshChapterTask(bid, addNum, buildType)
  if chapterTaskVoApi then
      local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
      local btype=buildType or buildVo.type
      local blv=buildType and 1 or buildVo.level+(addNum or 0)
      print("buildingVoApi:refreshChapterTask...", bid, btype, blv)
      if btype == 7 then--主基地
          chapterTaskVoApi:addTaskProgressByType("jq20", blv)
      elseif btype == 6 then--造船厂
          chapterTaskVoApi:addTaskProgressByType("jq21")
      elseif btype == 10 then--仓库
          chapterTaskVoApi:addTaskProgressByType("jq22", blv)
      elseif btype < 5 then--内矿资源
          chapterTaskVoApi:addTaskProgressByType("jq23", blv)
          chapterTaskVoApi:addTaskProgressByType("jq37", {btype, blv})
      elseif btype==9 then--装置车间
          chapterTaskVoApi:addTaskProgressByType("jq24", blv)
      elseif btype == 8 then--科技中心
          chapterTaskVoApi:addTaskProgressByType("jq25", blv)
      elseif btype == 5 then--稀土工厂
          chapterTaskVoApi:addTaskProgressByType("jq27", blv)
      elseif btype==14 then--改船厂
          chapterTaskVoApi:addTaskProgressByType("jq32", blv)
      end
  end
end

-- 隐藏尚未解锁的建筑
function buildingVoApi:hideLockBuildSpByTb(newGuid)
    local tb = buildings:getAllBuildingSp()
    for k, v in pairs(tb) do
        -- print("hideBuildSpByTb ",k,v:getType(),v:getStatus())
        if v:getStatus() < 1 then
            -- 不是正常状态的建筑，隐藏（包括新手引导期间的资源内矿地块）
            if v:getBuildType() ~= 1 or newGuid == true then
                if v.buildSp then
                    v.buildSp:setVisible(false)
                end
                if v.buildAnimSp then
                    v.buildAnimSp:setVisible(false)
                end
            else
                if v.buildSp then
                    v.buildSp:setVisible(true)
                end
                if v.buildAnimSp then
                    v.buildAnimSp:setVisible(true)
                end
                v:checkShowNeedAction()
            end
        end
    end
end

-- 添加建筑升级特效
function buildingVoApi:addBuildLevelUpEff(buildSp, bid, parentTmp, layerNum1, layerNum2)
    if bid == 1 then
        do return end
    end
    PlayEffect(audioCfg.jianzhushengji)
    local function overFun()
        G_rp("boatImage/newUI2/newUI_buildEff")
    end
    
    local parent=parentTmp or buildSp:getParent()
    local cfg=homeCfg.buildingUnlock[bid].effTb
    
    if cfg==nil then
        cfg={s=1, x=109, y=53}
        if parentTmp and layerNum1 and layerNum2 then
            cfg={s=0.6, x=66, y=17}
        end
    end

    local bvo=buildingVoApi:getBuildiingVoByBId(bid)
    if bvo and bvo:getType() == 4 then
        print("bvo ",bvo:getType())
        if parentTmp and layerNum1 and layerNum2 then
            cfg={s=0.6, x=81, y=55}
        else
            cfg.y=90
        end
    end

    local scale=cfg.s
    local addx=cfg.x
    local addy=cfg.y

    G_ap("boatImage/newUI2/newUI_buildEff", 1)
    local posTb=ccp(G_getPx(buildSp)-G_getW(buildSp)*0.5+addx, G_getPy(buildSp)+G_getH(buildSp)*0.5-addy)
    local eff1=G_addOneEff(parent, posTb, 20, "build_eff2_levelUp", {delay = 0.07, childNum=(layerNum1 or 1), isOne=true, callBack=overFun, scale=scale})
    local eff2=G_addOneEff(parent, posTb, 20, "build_eff_levelUp", {delay = 0.07, childNum=(layerNum2 or 10), isOne=true, scale=scale})
end

function buildingVoApi:checkAllianceUnlock()
    local bvo = self:getBuildiingVoByBId(7)
    if bvo and bvo:getStatus() == 1 then
        return true
    else
        return false
    end
end
--获取主基地等级
function buildingVoApi:getMainBuildLevel()
    local buildVo = self:getBuildingVoByBtype(7)[1]
    if buildVo == nil or buildVo.level == nil  then
        return 1
    else
        return buildVo.level
    end
end