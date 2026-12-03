upgradeRequire={}
function upgradeRequire:new()
    local nc={
            container,
            require4={}, --4个需求
            require5={}, --4个需求
            pp4={}, --4个对号
            have4={},  --4个当前拥有
            id,
            type,
            isCommanderCenter,
            category,
            layerNum,
          }
    setmetatable(nc,self)
    self.__index=self
    return nc
end
--container:父容器 category:build,skill等 id:ID type:type
function upgradeRequire:create(container,category,id,type,layerNum)
    local requireResult=false
    self.id=id
    self.type=type
    self.container=container
    self.category=category
    if layerNum then
      self.layerNum = layerNum
    else
      self.layerNum = 6
    end
    if category=="build" then

        local titleLb = GetTTFLabel(getlocal("resourceRequire"),G_t4)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(container:getContentSize().width/2,container:getContentSize().height-22.5)
        titleLb:setColor(G_ColorWhite)
        container:addChild(titleLb)

          --四个名称
          local bvo=buildingVoApi:getBuildiingVoByBId(self.id)
          self.isCommanderCenter=0
          if bvo.type==-1 then
             if self.type==7 then
                self.isCommanderCenter=1
             end
          else
             if bvo.type==7 then
                self.isCommanderCenter=1
             end
          end

          local commandCenterLb=GetTTFLabel(getlocal("commandCenter"),G_t6)
          commandCenterLb:setAnchorPoint(ccp(0.5,0.5))
          commandCenterLb:setPosition(ccp(150,container:getContentSize().height-100))
          container:addChild(commandCenterLb)
          if self.isCommanderCenter==1 then
             commandCenterLb:setVisible(false)
          end
          
          local metalLb=GetTTFLabelWrap(getlocal("metal"),G_t6,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
          metalLb:setAnchorPoint(ccp(0.5,0.5))
          metalLb:setPosition(ccp(150,container:getContentSize().height-170+70*self.isCommanderCenter))
          container:addChild(metalLb)
          
          local oilLb=GetTTFLabelWrap(getlocal("oil"),G_t6,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
          oilLb:setAnchorPoint(ccp(0.5,0.5))
          oilLb:setPosition(ccp(150,container:getContentSize().height-240+70*self.isCommanderCenter))
          container:addChild(oilLb)
          
          local siliconLb=GetTTFLabelWrap(getlocal("silicon"),G_t6,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
          siliconLb:setAnchorPoint(ccp(0.5,0.5))
          siliconLb:setPosition(ccp(150,container:getContentSize().height-310+70*self.isCommanderCenter))
          container:addChild(siliconLb)

          local jidiSp = CCSprite:createWithSpriteFrameName("zhu_ji_di_building.png")
          jidiSp:setPosition(ccp(55,container:getContentSize().height-100+70*self.isCommanderCenter))
          jidiSp:setScale(0.15)
          container:addChild(jidiSp)
          
          --三个图片
          local metalSp=CCSprite:createWithSpriteFrameName("resourse_normal_metal.png")
          metalSp:setAnchorPoint(ccp(0.5,0.5))
          metalSp:setPosition(ccp(jidiSp:getPositionX(),container:getContentSize().height-170+70*self.isCommanderCenter))
          metalSp:setScale(0.5)
          container:addChild(metalSp)
          
          local oilSp=CCSprite:createWithSpriteFrameName("resourse_normal_oil.png")
          oilSp:setAnchorPoint(ccp(0.5,0.5))
          oilSp:setScale(0.5)
          oilSp:setPosition(ccp(jidiSp:getPositionX(),container:getContentSize().height-240+70*self.isCommanderCenter))
          container:addChild(oilSp)
          
          local siliconSp=CCSprite:createWithSpriteFrameName("resourse_normal_silicon.png")
          siliconSp:setAnchorPoint(ccp(0.5,0.5))
          siliconSp:setScale(0.5)
          siliconSp:setPosition(ccp(jidiSp:getPositionX(),container:getContentSize().height-310+70*self.isCommanderCenter))
          container:addChild(siliconSp)
          
          --四个需求
          local reTb=buildingVoApi:getUpgradeBuildRequire(id,type)
          
          local commandCenterValueLb=GetTTFLabel("LV "..tostring(reTb[1]),G_t6)
          commandCenterValueLb:setAnchorPoint(ccp(0.5,0.5))
          commandCenterValueLb:setPosition(ccp(150*2,container:getContentSize().height-100))
          container:addChild(commandCenterValueLb)
          self.require4[1]={commandCenterValueLb}
          if self.isCommanderCenter==1 then
            commandCenterValueLb:setVisible(false)
          end
          local metalValueLb=GetTTFLabel(FormatNumber(reTb[2]),G_t6)
          metalValueLb:setAnchorPoint(ccp(0.5,0.5))
          metalValueLb:setPosition(ccp(150*2,container:getContentSize().height-170+70*self.isCommanderCenter))
          container:addChild(metalValueLb)
          self.require4[2]={metalValueLb}
          local oilValueLb=GetTTFLabel(FormatNumber(reTb[3]),G_t6)
          oilValueLb:setAnchorPoint(ccp(0.5,0.5))
          oilValueLb:setPosition(ccp(150*2,container:getContentSize().height-240+70*self.isCommanderCenter))
          container:addChild(oilValueLb)
          self.require4[3]={oilValueLb}
          local siliconValueLb=GetTTFLabel(FormatNumber(reTb[4]),G_t6)
          siliconValueLb:setAnchorPoint(ccp(0.5,0.5))
          siliconValueLb:setPosition(ccp(150*2,container:getContentSize().height-310+70*self.isCommanderCenter))
          container:addChild(siliconValueLb)
          self.require4[4]={siliconValueLb}

          self:updateAcDis()

          --四个对号 衩号 四个当前拥有
          local result,results,have,needTb=buildingVoApi:checkUpgradeRequire(id,type)
          requireResult=result
          for k=1,4 do

              local p1Sp
              if results[k]==true then
                 p1Sp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                 if self.container:getChildByTag(k+10) then
                    self.container:getChildByTag(k+10):removeFromParentAndCleanup(true)
                 end
              else
                 p1Sp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")

                 if k~=1 then
                   local function callBack()
                        G_showBuyResDialog(self.layerNum, k-1, needTb[k])
                   end
                   local icon=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",callBack)
                   icon:setTag(k+10)
                   icon:setTouchPriority(-(self.layerNum-1)*20-1)
                   icon:setPosition(ccp(510,self.container:getContentSize().height-100-(k-1)*70+70*self.isCommanderCenter))
                   icon:setScale(1.2)
                   self.container:addChild(icon)
                 end

              end
              p1Sp:setAnchorPoint(ccp(0.5,0.5))
              
              if k==1 and self.isCommanderCenter==1 then
                   p1Sp:setVisible(false)
                   jidiSp:setVisible(false)
              end
              
              p1Sp:setPosition(ccp(400,container:getContentSize().height-100-(k-1)*70+70*self.isCommanderCenter))
              
              container:addChild(p1Sp)
              -- self.pp4[k]={results[k],p1Sp}
              local haveLb
              if k==1 then
                 haveLb=GetTTFLabel("LV"..tostring(have[k]),G_t6)
                 if self.isCommanderCenter==1 then
                     haveLb:setVisible(false)
                 end
              else
                 haveLb=GetTTFLabel(FormatNumber(have[k]),G_t6)
              end
              haveLb:setAnchorPoint(ccp(0.5,0.5))
              haveLb:setPosition(ccp(450,container:getContentSize().height-100-(k-1)*70+70*self.isCommanderCenter))
              container:addChild(haveLb)
              -- self.have4[k]={haveLb:getString(),haveLb}
          end
    elseif category=="tech" then
          local typeLb=GetTTFLabel(getlocal("resourceType"),G_t4)
          typeLb:setAnchorPoint(ccp(0.5,1))
          typeLb:setPosition(ccp(150,container:getContentSize().height-30))
          container:addChild(typeLb)
          
          local resourceLb=GetTTFLabel(getlocal("resourceRequire"),G_t4)
          resourceLb:setAnchorPoint(ccp(0.5,1))
          resourceLb:setPosition(ccp(300,container:getContentSize().height-30))
          container:addChild(resourceLb)

          local haveLb=GetTTFLabelWrap(getlocal("resourceOwned"),G_t4,CCSizeMake(G_getLS(100,120),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
          haveLb:setAnchorPoint(ccp(0.5,1))
          haveLb:setPosition(ccp(450,container:getContentSize().height-30))
          container:addChild(haveLb)
          --五个名称
          
          local require=technologyVoApi:getUpgradeRequire(id)

          local techCenterLb=GetTTFLabel(getlocal("technologyBuilding"),G_t6)
          techCenterLb:setAnchorPoint(ccp(0.5,0.5))
          techCenterLb:setPosition(ccp(150,container:getContentSize().height-100))
          container:addChild(techCenterLb)
          
          local honorRank=GetTTFLabel(getlocal("honor"),G_t6)
          honorRank:setAnchorPoint(ccp(0.5,0.5))
          honorRank:setPosition(ccp(150,container:getContentSize().height-170))
          container:addChild(honorRank)
          

          for kk=3,SizeOfTable(require) do
              local resLb=GetTTFLabelWrap(getlocal(require[kk][1]),G_t6,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
              resLb:setAnchorPoint(ccp(0.5,0.5))
              resLb:setPosition(ccp(150,container:getContentSize().height-170-70*(kk-2)))
              container:addChild(resLb)
          end


          --四个图片
          
          for kk=2,SizeOfTable(require) do
              local icoName
              if kk==2 then
                 icoName="Icon_prestige.png"
              else
                 icoName=require[kk][1]
              end
              if icoName=="money" then
                icoName="gold"
              end
              local icoSp;
              if kk==2 then
                icoSp=CCSprite:createWithSpriteFrameName(icoName)
              else
                icoSp=CCSprite:createWithSpriteFrameName("resourse_normal_"..icoName..".png")
              end
              --local icoSp=CCSprite:createWithSpriteFrameName("resourse_normal_"..icoName..".png")
              icoSp:setPosition(ccp(40,container:getContentSize().height-100-70*(kk-1)))
              icoSp:setScale(0.5)
              container:addChild(icoSp)
          end
          
          --五个需求
          for kk=1,SizeOfTable(require) do
             local rLb
             if kk<=2 then
                rLb=GetTTFLabel("LV "..tostring(require[kk]),G_t6)
             else 
                rLb=GetTTFLabel(FormatNumber(require[kk][2]),G_t6)
             end
             rLb:setAnchorPoint(ccp(0.5,0.5))
             rLb:setPosition(ccp(150*2,container:getContentSize().height-100-70*(kk-1)))
             self.require4[kk]={rLb}
             self.require5[kk]={rLb}
             container:addChild(rLb)
          end

          self:updateAcDis_tech()
          
          local lineSprite2 = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSprite2:setAnchorPoint(ccp(0.5,0.5))
            lineSprite2:setPosition(ccp(container:getContentSize().width/2,130))
            container:addChild(lineSprite2,1)
            lineSprite2:setScaleX(0.8)
            
          local tecSp= CCSprite:createWithSpriteFrameName(techCfg[id].icon)
          tecSp:setScale(0.5)
          tecSp:setAnchorPoint(ccp(0.5,0.5))
          tecSp:setPosition(ccp(40,95))
          container:addChild(tecSp,40)


          local descLb=GetTTFLabelWrap(getlocal(techCfg[id].description),G_getLS(20,16),CCSize(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(ccp(tecSp:getPositionX()+tecSp:getContentSize().width/2,tecSp:getPositionY()+20))
            container:addChild(descLb)
            
            --小于200是战斗类科技，大于200是内勤类科技
            local basetype=tonumber(techCfg[id].baseType)
            local buffData17 = G_findBuffData("b17")
            local buffData18 = G_findBuffData("b18")
            local addValue=-1
            if buffData17 and basetype<200 then
                addValue=buffData17.rate*100
            elseif buffData18 and basetype>200 then
                addValue=buffData18.rate*100
            end

            if addValue>0 then
                G_addLb(container, ccp(G_getPx(descLb), 10), getlocal("ac_dybjj_lb5",{addValue}), G_getLS(22,16), {anchorCcp=ccp(0,0), fColor=G_ColorEquipGreen})
            end

          --五个对号 衩号 五个当前拥有
          local result,results,have,needTb=technologyVoApi:checkUpgradeRequire(id)
          requireResult=result
          for k=1,SizeOfTable(require) do

              local p1Sp
              if results[k]==true then
                 p1Sp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                 
              else
                 p1Sp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                 if k~=1 and k~=2 then
                   local function callBack()
                      local rType
                      if require[k][1] == "metal" then 
                        rType=1
                      elseif require[k][1] == "oil" then 
                        rType=2
                      elseif require[k][1] == "silicon" then 
                        rType=3
                      elseif require[k][1] == "uranium" then 
                        rType=4
                      elseif require[k][1]=="money" then
                        rType=5
                      end
                      G_showBuyResDialog(self.layerNum, rType, needTb[k])
                   end
                   local icon=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",callBack)
                   icon:setTag(k+10)
                   icon:setTouchPriority(-(self.layerNum-1)*20-1)
                   icon:setPosition(ccp(510,self.container:getContentSize().height-100-(k-1)*70))
                   self.container:addChild(icon)

                   local iconTouch=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",callBack)
                   iconTouch:setScale(1.2)                   
                   iconTouch:setTouchPriority(-(self.layerNum-1)*20-2)
                   iconTouch:setPosition(getCenterPoint(icon))
                   icon:addChild(iconTouch)
                 end

              end
              p1Sp:setAnchorPoint(ccp(0.5,0.5))
              
              if k==1 and self.isCommanderCenter==1 then
                   p1Sp:setVisible(false)
              end
              
              p1Sp:setPosition(ccp(400,container:getContentSize().height-100-(k-1)*70))
              
              container:addChild(p1Sp)
              self.pp4[k]={results[k],p1Sp}
              local haveLb
              if k==1 or k==2 then
                 haveLb=GetTTFLabel("LV "..tostring(have[k]),G_t6)
              else
                 haveLb=GetTTFLabel(FormatNumber(have[k]),G_t6)
              end
              haveLb:setAnchorPoint(ccp(0.5,0.5))
              haveLb:setPosition(ccp(450,container:getContentSize().height-100-(k-1)*70))
              container:addChild(haveLb)
              self.have4[k]={have[k],haveLb}
              

          end

          
    end
    return requireResult  --满足条件返回true,否则返回false
end

function upgradeRequire:updateAcDis()
  local desVate = 1
  local canDis=false

  if self.category=="tech" then
    do return end
  end

  if self.id == 1 then -- 只有指挥中心才走
      local levelVo = activityVoApi:getActivityVo("leveling")
      if levelVo ~= nil and activityVoApi:isStart(levelVo) == true then
        canDis = true
        desVate = acLevelingVoApi:getDesVate()
      end
      local level2Vo = activityVoApi:getActivityVo("leveling2")
      if level2Vo ~= nil and activityVoApi:isStart(level2Vo) == true then
        if acLeveling2VoApi:checkIfDesVate() == true then
          canDis = true
          desVate = acLeveling2VoApi:getDesVate()
        end
      end
  end

  local buffData = G_findBuffData("b4")

  local buffData9 = G_findBuffData("b9")
  if buffData9 and buffData9.building==self.type then
      buffData=buffData9
  end

  if canDis==true or buffData then
    local reTb=buildingVoApi:getUpgradeBuildRequire(self.id,self.type)
    local lb = nil
    for i=2,4 do
      local buffValue=1
      lb = self.require4[i][1]
      if lb ~= nil then
        if buffData then
          buffValue=1-buffData.rate[i-1]
        end
        local value=FormatNumber(math.ceil(reTb[i] * desVate * buffValue))
        if self.require4[i][2] == nil or self.require4[i][3] == nil then
          local line = CCSprite:createWithSpriteFrameName("redline.jpg")
          line:setScaleX((lb:getContentSize().width  + 30) / 4)
          line:setPosition(getCenterPoint(lb))
          lb:addChild(line)
          self.require4[i][2] = line

          local valueLb=GetTTFLabel(value,G_t6)
          valueLb:setAnchorPoint(ccp(0.5,0.5))
          valueLb:setPosition(ccp(lb:getContentSize().width/2,-lb:getContentSize().height/2))
          valueLb:setColor(G_ColorGreen)
          lb:addChild(valueLb)
          self.require4[i][3] = valueLb
        else
          self.require4[i][2]:setScaleX((lb:getContentSize().width  + 30) / 4)
          self.require4[i][3]:setString(value)
        end
      end
    end
  elseif self ~= nil then-- 活动结束
    for i=2,4 do
      if self.require4[i][2] ~= nil then
        self.require4[i][2]:removeFromParentAndCleanup(true)
        self.require4[i][2] = nil
      end
      if self.require4[i][3] ~= nil then
        self.require4[i][3]:removeFromParentAndCleanup(true)
        self.require4[i][3] = nil
      end
    end
  end
end

function upgradeRequire:updateAcDis_tech()
  if self.require5==nil or self.category=="build" then
    return
  end
  local desVate = 1
  local buffData = G_findBuffData("b5")
  if buffData then
    local require=technologyVoApi:getUpgradeRequire(self.id)
    local len=SizeOfTable(require)
    local lb = nil
    local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
    for i=3,len do
      local ixs=rTb[ require[i][1] ]
      local buffValue=1-buffData.rate[ixs]
      lb = self.require5[i] and self.require5[i][1]
      if lb ~= nil then
          local value=FormatNumber(math.ceil(require[i][2] * buffValue))
          if self.require5[i][2] == nil or self.require5[i][3] == nil then
            local line = CCSprite:createWithSpriteFrameName("redline.jpg")
            line:setScaleX((lb:getContentSize().width  + 30) / 4)
            line:setPosition(getCenterPoint(lb))
            lb:addChild(line)
            self.require5[i][2] = line

            local valueLb=GetTTFLabel(value,G_t6)
            valueLb:setAnchorPoint(ccp(0.5,0.5))
            valueLb:setPosition(ccp(lb:getContentSize().width/2,-lb:getContentSize().height/2))
            valueLb:setColor(G_ColorGreen)
            lb:addChild(valueLb)
            self.require5[i][3] = valueLb
          else
            self.require5[i][2]:setScaleX((lb:getContentSize().width  + 30) / 4)
            self.require5[i][3]:setString(value)
          end
      end
    end
  elseif self ~= nil  then-- 活动结束
    local require=technologyVoApi:getUpgradeRequire(self.id)
    local len=SizeOfTable(require)
    for i=3,len do
      if self.require5[i] then
          if self.require5[i][2] ~= nil then
            self.require5[i][2]:removeFromParentAndCleanup(true)
            self.require5[i][2] = nil
          end
          if self.require5[i][3] ~= nil then
            self.require5[i][3]:removeFromParentAndCleanup(true)
            self.require5[i][3] = nil
          end
      end
    end
  end
end

function upgradeRequire:tick()
    -- 没有调用的地方 遂屏蔽以防万一
    do return end
    if self.category=="build" then
      --四个需求
      local reTb=buildingVoApi:getUpgradeBuildRequire(self.id,self.type)

      self.require4[1][1]:setString("LV "..tostring(reTb[1]))
      self.require4[2][1]:setString(FormatNumber(reTb[2]))
      self.require4[3][1]:setString(FormatNumber(reTb[3]))
      self.require4[4][1]:setString(FormatNumber(reTb[4]))

      self:updateAcDis()
      
      local result,results,have,needTb=buildingVoApi:checkUpgradeRequire(self.id,self.type)
      for k,v in pairs(self.pp4) do
           if results[k]~=self.pp4[k][1] then
                local p1Sp
                if results[k]==true then
                   p1Sp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                   if self.container:getChildByTag(k+10) then
                      self.container:getChildByTag(k+10):removeFromParentAndCleanup(true)
                   end
                   
                else
                   p1Sp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                   if k~=1 then
                     local function callBack()
                        G_showBuyResDialog(self.layerNum, k-1, needTb[k])
                     end
                     local icon=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",callBack)
                     icon:setTag(k+10)
                     icon:setTouchPriority(-(self.layerNum-1)*20-1)
                     icon:setPosition(ccp(510,self.container:getContentSize().height-100-(k-1)*70+70*self.isCommanderCenter))
                     self.container:addChild(icon)

                     local iconTouch=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",callBack)
                     iconTouch:setScale(1.2)                   
                     iconTouch:setTouchPriority(-(self.layerNum-1)*20-2)
                     iconTouch:setPosition(getCenterPoint(icon))
                     icon:addChild(iconTouch)
                     iconTouch:setOpacity(0)

                   end
                end
                if k==1 and self.isCommanderCenter==1 then
                  p1Sp:setVisible(false)
                end
                p1Sp:setAnchorPoint(ccp(0.5,0.5))
                
                p1Sp:setPosition(ccp(400,self.container:getContentSize().height-100-(k-1)*70+70*self.isCommanderCenter))
                
                self.container:addChild(p1Sp)
                self.pp4[k][2]:removeFromParentAndCleanup(true)
                self.pp4[k]=nil
                self.pp4[k]={results[k],p1Sp}
           end
      end
      
      for k,v in pairs(self.have4) do
          local lb=self.have4[k][2]
          if k==1 then
              lb:setString("LV"..tostring(have[k]))
          else
              lb:setString(FormatNumber(have[k]))
          end
      end
      
      

      return result  --满足条件返回true,否则返回false
    elseif self.category=="tech" then
      self:updateAcDis_tech()
      --五个对号 衩号 五个当前拥有
      local result,results,have=technologyVoApi:checkUpgradeRequire(self.id)
      for k,v in pairs(self.pp4) do
          if results[k] ~= v[1] then
               local p1Sp
                if results[k]==true then
                   p1Sp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                   if self.container:getChildByTag(k+10) then
                      self.container:getChildByTag(k+10):removeFromParentAndCleanup(true)
                   end
                else
                   p1Sp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                end
                if k==1 and self.isCommanderCenter==1 then
                  p1Sp:setVisible(false)
                end
                p1Sp:setAnchorPoint(ccp(0.5,0.5))
                
                p1Sp:setPosition(ccp(400,self.container:getContentSize().height-100-(k-1)*70))
                
                self.container:addChild(p1Sp)
                self.pp4[k][2]:removeFromParentAndCleanup(true)
                self.pp4[k]=nil
                self.pp4[k]={results[k],p1Sp}
          end
      end

      for k,v in pairs(self.have4) do
        if have[k] ~= v[1] then
          local lb=self.have4[k][2]
          if k==1 or k==2 then
              lb:setString("LV "..tostring(have[k]))
          else
              lb:setString(FormatNumber(have[k]))
          end
        end
      end
      return result
    end
    return false
end

function upgradeRequire:dispose() --释放方法

    self.container=nil
    -- for k,v in pairs(self.pp4) do
    --      k=nil
    --      v=nil
    -- end
    -- self.pp4=nil
    --     for k,v in pairs(self.have4) do
    --      k=nil
    --      v=nil
    -- end
    -- self.have4=nil
    self.category = nil
    self.layerNum = nil
end
