buildingUpgradeCommon={

}

function buildingUpgradeCommon:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

  self.normalHeight=155
  self.expandHeight=G_VisibleSize.height-140
  self.requires={}
  self.allCellsBtn={}
  self.buildBtn=nil
  self.progressTag=100
  self.upgradeBtnTag=101
  self.removeBuildBtnTag=102
  self.cancleUpgradeTag=103
  self.superUpgradeTag=104
  self.upgradeTextTag=105
  self.bgSpriteTag=106
  self.buildBtnTag=107
  self.moveBuildBtnTag=108
  self.exBg=nil
  self.fourBtns={}
  self.tmIco = nil
  self.tmLb=nil
  self.acDis = nil
  self.acDisBg = nil
  self.bDescLb=nil
  self.arriveMaxLevel=false
  self.upgradeBtnItem=nil

  self.isShowPoint=nil
  self.flickSp=nil
  self.arowSp=nil
  self.lastState=nil
  self.canSpeedTime=0
  self.speedUpSmallDialog=nil--选择加速升级道具进行加速升级的小面板
    return nc
end

--container:父容器 bgLayer:背景层 bid:建筑ID  dialog:对话框
function buildingUpgradeCommon:init(container,bgLayer,bid,dialog,layerNum,isShowPoint)
      print("bid=====",bid,buildingVoApi:getBuildiingVoByBId(bid).status)

      local cell=container
      self.bgLayer=bgLayer
      self.dialog=dialog
      self.bid=bid
      if G_phasedGuideOnOff() then
          local tb={[2]=101,[3]=103,[4]=104,[6]=105,[13]=106}
          for k,v in pairs(tb) do
            if k==self.bid and phasedGuideMgr:getInsideKey(self.bid)==0 then
               phasedGuideMgr:insidePanel(v)
               phasedGuideMgr:setInsideKeyDone(self.bid)
            end
             
          end
      end

      if base.fs==1 then
        self.canSpeedTime=playerVoApi:getFreeTime()
      end
      


      self.isShowPoint=isShowPoint
      if layerNum then
        self.layerNum=layerNum
      else
        self.layerNum=3
      end
      local idx=1
      local function cellClick(hd,fn,idx)
           
       end
       local expanded=true
        local hei=30

        cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.expandHeight))
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local headerName = "panelItemBg.png"
        if base.newMainUi==1 then
            headerName = "newUI_panelItemBg.png"
        end
         local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName(headerName,capInSet,cellClick)
         headerSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.normalHeight))
         headerSprie:ignoreAnchorPointForPosition(false);
         headerSprie:setAnchorPoint(ccp(0,0));
         headerSprie:setTag(1000+idx)
         headerSprie:setIsSallow(false)
         headerSprie:setTouchPriority(-(self.layerNum-1)*20-2)
         headerSprie:setPosition(ccp(0,cell:getContentSize().height-headerSprie:getContentSize().height));
         cell:addChild(headerSprie)
         local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
         local curBuildType=bvo.type
         if self.bid<16 and curBuildType==-1 then
             curBuildType=homeCfg.buildingUnlock[self.bid].type
         end
         local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
         if self.bid==6 then
            maxLv=1
         end
         if self.bid==106 then
            maxLv=buildingVoApi:canUpgradeMaxLevel(18)
         end
         if bvo.level>=maxLv then --已经达到最大等级
              self.arriveMaxLevel=true
         end
         local btype=curBuildType
         local bcfg=buildingCfg[btype]
         local itemPic = buildingCfg[btype].icon
         if btype == 7 then
            local iconPic = baseSkinVoApi:getUseBuildingPicIcon()
            if iconPic then
              itemPic = iconPic
            elseif base.worldCupSwitch == 1 then
               itemPic = "worldCup_zhu_ji_di.png"
            end
         end
         local itemImgContainer=CCSprite:createWithSpriteFrameName(itemPic)
         
         itemImgContainer:setAnchorPoint(ccp(0,0));
         itemImgContainer:setPosition(ccp(10,self.normalHeight-itemImgContainer:getContentSize().height-hei))
         
         headerSprie:addChild(itemImgContainer)
         headerSprie:setOpacity(0)
         --建造时间
         if self.arriveMaxLevel==false then
            self.tmIco=CCSprite:createWithSpriteFrameName("IconTime.png")
            self.tmIco:setAnchorPoint(ccp(0,0))
            self.tmIco:setScale(0.8)
            self.tmIco:setPosition(ccp(10,self.normalHeight-itemImgContainer:getContentSize().height-self.tmIco:getContentSize().height*0.8-hei))
            headerSprie:addChild(self.tmIco)
             
            self.tmLb= GetTTFLabel(GetTimeStr(buildingVoApi:getBuildingTime(btype,bvo.level)),G_t11)
            self.tmLb:setAnchorPoint(ccp(0,0.5))
            self.tmLb:setPosition(ccp(10+self.tmIco:getContentSize().width*0.8,self.normalHeight-itemImgContainer:getContentSize().height-self.tmIco:getContentSize().height*0.8+self.tmIco:getContentSize().height*0.8/2-hei))
            headerSprie:addChild(self.tmLb)
             
            self.acDisBg = headerSprie 
            self:showAcDis()
            
            local function listener(event,data)
              self:onActivityChangeListener(event,data)
            end
            self.listener = listener
            if(eventDispatcher:hasEventHandler("activity.levelingOpenOrClose",listener)==false) and self.bid == 1 then
              eventDispatcher:addEventListener("activity.levelingOpenOrClose",listener)
            end
            
         end
         --建筑名称 
         local bNameCon
         if base.newMainUi==1 then
            bNameCon=CCSprite:createWithSpriteFrameName("newUI_building_title_bg.png")
            bNameCon:setOpacity(180)
            bNameCon:setPosition(120,self.normalHeight-bNameCon:getContentSize().height-hei)
         else
            bNameCon=LuaCCScale9Sprite:createWithSpriteFrameName("HeaderBg.png",CCRect(17, 17, 2, 2),cellClick)
            bNameCon:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-200,48))
            bNameCon:setPosition(130,self.normalHeight-bNameCon:getContentSize().height-hei)
         end
         bNameCon:setAnchorPoint(ccp(0,0))
         headerSprie:addChild(bNameCon)
          
         local bNameLb= GetTTFLabel(getlocal(bcfg.buildName),G_t4) 
         bNameLb:setAnchorPoint(ccp(0,0.5))
          if base.newMainUi==1 then
              bNameLb:setColor(G_ColorYellowTask)
              bNameLb:setPosition(ccp(10,bNameCon:getContentSize().height/2))
          else
              bNameLb:setPosition(ccp(5,bNameCon:getContentSize().height/2))
          end
         bNameCon:addChild(bNameLb)
         --描述文字
         local descStr
         local tmpLv=(bvo.level<1 and 1 or bvo.level)
         if curBuildType<=5 or curBuildType==7 then
            descStr=getlocal(bcfg.buildDescription,{FormatNumber(Split(bcfg.produceSpeed,",")[tmpLv]),FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
         elseif curBuildType==10 then
            descStr=getlocal(bcfg.buildDescription,{FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
         else
            descStr=getlocal(bcfg.buildDescription)
         end
         self.bDescLb=GetTTFLabelWrap(descStr,G_t5,CCSizeMake(bNameCon:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
         self.bDescLb:setAnchorPoint(ccp(0,1))
         self.bDescLb:setPosition(130,self.normalHeight-bNameCon:getContentSize().height-hei-5)
         headerSprie:addChild(self.bDescLb)

         --展开后的内容
         if expanded then
              local rect = CCRect(0, 0, 50, 50);
              local capInSet = CCRect(20, 20, 10, 10);
              local function touchHander()

              end

              local exName = "panelItemBg.png"
              if base.newMainUi==1 then
                  exName = "newUI_panelItemBg.png"
              end
              local exBg=LuaCCScale9Sprite:createWithSpriteFrameName(exName,capInSet,touchHander)
              self.exBg=exBg
              exBg:setAnchorPoint(ccp(0,0))
              exBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-80,380))
              exBg:setPosition(ccp(10,G_VisibleSize.height-730))
              exBg:setTag(2)
              cell:addChild(exBg)

              --建造条件
              if self.arriveMaxLevel==false then
                  require "luascript/script/componet/upgradeRequire"
                  self.requires[idx+1]=upgradeRequire:new()
                  self.result=self.requires[idx+1]:create(exBg,"build",self.bid,curBuildType,self.layerNum)

                  self:resetBtn(exBg)
              else
                  local arriveMaxLevelLb=GetTTFLabelWrap(getlocal("maxBuildLevel"),G_t5,CCSizeMake(bNameCon:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                  arriveMaxLevelLb:setAnchorPoint(ccp(0.5,0.5))
                  arriveMaxLevelLb:setPosition(exBg:getContentSize().width/2,self.exBg:getContentSize().height/2)
                  exBg:addChild(arriveMaxLevelLb)


                  if bvo.type == 7 and base.baseSkinSwitch2 == 1 then
                    -- 进入基地皮肤装扮界面
                    local function onEnterBaseSkin()
                      if G_checkClickEnable()==false then
                        do return end
                      else
                        base.setWaitTime=G_getCurDeviceMillTime()
                      end
                      baseSkinVoApi:showMainDialog(self.layerNum+1)
                    end
                    local skinItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onEnterBaseSkin,nil,getlocal("baseSkin_title"),G_t8)
                    local skinBtn=CCMenu:createWithItem(skinItem)
                    skinBtn:setPosition(ccp(exBg:getContentSize().width/2,-100))
                    skinBtn:setTouchPriority(-(self.layerNum-1)*20-4)
                    exBg:addChild(skinBtn)
                  elseif bvo.type < 5 then
                    --拆除按钮
                    local function chaiHandler()
                         PlayEffect(audioCfg.mouseClick)
                         self:setPointSpHide()
                         local function chai()
                             local function serverRemove(fn,data)
                                 if base:checkServerData(data)==true then
                                        buildingVoApi:removeBuild(self.bid)
                                        self.dialog:close()
                                 end
                             end
                             socketHelper:removeBuild(self.bid,bvo.type,serverRemove)    
                         end
                        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                        allianceSmallDialog:initOKDialog(chai,getlocal("BuildBoard_remove_prompt"),self.layerNum+1)       
                    end
                    local chaiItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",chaiHandler,nil,getlocal("removeBuild"),G_t8)
                    local chaiMenu=CCMenu:createWithItem(chaiItem)
                    chaiMenu:setPosition(ccp(100,-100))
                    chaiMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                    chaiMenu:setTag(self.removeBuildBtnTag)
                    exBg:addChild(chaiMenu)
                    
                    if bvo.type == 4 then
                      chaiMenu:setPositionX(exBg:getContentSize().width*0.5)
                    else
                      --移动按钮
                      local function moveHandler()
                          PlayEffect(audioCfg.mouseClick)
                          -- self:setPointSpHide()
                          --todo 移动资源建筑
                          if bvo.status == 1 then
                            buildingVoApi:setMovingBuildId(bvo.id)
                            self.dialog:close()
                          end
                      end
                      local moveItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",moveHandler,nil,getlocal("resourceBuilding_moveBtn"),G_t8)
                      local moveMenu=CCMenu:createWithItem(moveItem)
                      moveMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
                      moveMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                      moveMenu:setTag(self.moveBuildBtnTag)
                      exBg:addChild(moveMenu)
                    end
                  end
              end
         end
         self:tick()
end

function buildingUpgradeCommon:showAcDis()
  local function removeAcDis()
    if self.acDis ~= nil then
      for k,v in pairs(self.acDis) do
        if v ~= nil then
          v:removeFromParentAndCleanup(true)
        end
      end
      self.acDis = nil
    end
  end

  if self.arriveMaxLevel == true then
    removeAcDis()
  else
    local canDis = false
    local desVate = 1

    if self.bid ~= 1 then -- 只有指挥中心才走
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

    local addValue=nil

    local buffData = G_findBuffData("b1")
    if buffData then
        canDis = true
        addValue=buffData.rate
    end
    if canDis == true then
      local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
      local curBuildType=bvo.type
      if self.acDis == nil then
        self.acDis = {}
        local line = CCSprite:createWithSpriteFrameName("redline.jpg")
        line:setScaleX((self.tmLb:getContentSize().width  + self.tmIco:getContentSize().width + 10) / 4)
        line:setPosition(ccp(10 + (self.tmIco:getContentSize().width + self.tmLb:getContentSize().width)/2, self.tmLb:getPositionY()))
        self.acDisBg:addChild(line)

        table.insert(self.acDis, line)

        local tmIcoDis=CCSprite:createWithSpriteFrameName("IconTime.png")
        tmIcoDis:setAnchorPoint(ccp(0,0))
        tmIcoDis:setPosition(ccp(10,self.tmIco:getPositionY() - 35))
        self.acDisBg:addChild(tmIcoDis)
        
        table.insert(self.acDis, tmIcoDis)

        local tmLbDis= GetTTFLabel(GetTimeStr(math.ceil(buildingVoApi:getBuildingTime(curBuildType,bvo.level,addValue) * desVate)),G_t11)
        tmLbDis:setAnchorPoint(ccp(0,0.5))
        tmLbDis:setPosition(ccp(10+self.tmIco:getContentSize().width,self.tmLb:getPositionY() - 35 ))
        self.acDisBg:addChild(tmLbDis)

        table.insert(self.acDis, tmLbDis)
      else
        self.acDis[1]:setScaleX((self.tmLb:getContentSize().width  + self.tmIco:getContentSize().width + 10) / 4)
        self.acDis[3]:setString(GetTimeStr(math.ceil(buildingVoApi:getBuildingTime(curBuildType,bvo.level,addValue) *  desVate)))
      end

    else
      removeAcDis()
    end
  end
end

function buildingUpgradeCommon:onActivityChangeListener(event,data)
    if self.requires~=nil then
      for k,v in pairs(self.requires) do
        v:updateAcDis()
      end
    end
    self:showAcDis()
end

function buildingUpgradeCommon:tick()
   if self.arriveMaxLevel==true then
        do
            return
        end
   end

   if self==nil or self.bgLayer==nil then
        do return end
   end
   
   local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
   local curBuildType=bvo.type
   if self.bid<16 and curBuildType==-1 then
       curBuildType=homeCfg.buildingUnlock[self.bid].type
   end

   local bcfg=buildingCfg[curBuildType]
   local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
   if self.bid==6 then
      maxLv=1
   end
   if self.bid==106 then
      maxLv=buildingVoApi:canUpgradeMaxLevel(18)
   end
   if bvo.level>=maxLv then --已经达到最大等级
         self.arriveMaxLevel=true
         if self.tmLb~=nil then
            self.tmLb:setVisible(false)
         end
         self:showAcDis()

         if self.requires~=nil then
             for k,v in pairs(self.requires) do
                v:dispose()
             end
             self.requires=nil
         end
         self.exBg:removeAllChildrenWithCleanup(true)

         local capInSet = CCRect(20, 20, 10, 10)
         local function touchHander()
         
         end
         local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touchHander)
          exBg:setAnchorPoint(ccp(0,0))
          local bgWidth =G_VisibleSizeWidth-80
          if self.bgLayer and self.bgLayer:getContentSize().width then
             bgWidth=self.bgLayer:getContentSize().width-80
          end
          exBg:setContentSize(CCSizeMake(bgWidth,380))
          exBg:setPosition(ccp(10,G_VisibleSize.height-730))
          self.exBg:getParent():addChild(exBg)
            local arriveMaxLevelLb=GetTTFLabelWrap(getlocal("maxBuildLevel"),G_t5,CCSizeMake(420,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
               arriveMaxLevelLb:setAnchorPoint(ccp(0.5,0.5))
               arriveMaxLevelLb:setPosition(exBg:getContentSize().width/2,exBg:getContentSize().height/2)
          exBg:addChild(arriveMaxLevelLb)
          if bvo.type == 7 and base.baseSkinSwitch2 == 1 then
            -- 进入基地皮肤装扮界面
            local function onEnterBaseSkin()
              if G_checkClickEnable()==false then
                do return end
              else
                base.setWaitTime=G_getCurDeviceMillTime()
              end
              baseSkinVoApi:showMainDialog(self.layerNum+1)
            end
            local skinItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onEnterBaseSkin,nil,getlocal("baseSkin_title"),G_t8)
            local skinBtn=CCMenu:createWithItem(skinItem)
            skinBtn:setPosition(ccp(exBg:getContentSize().width/2,-100))
            skinBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            exBg:addChild(skinBtn)
          elseif bvo.type < 5 then
            --拆除按钮
            local function chaiHandler()
                 PlayEffect(audioCfg.mouseClick)
                 self:setPointSpHide()
                 local function chai()
                     local function serverRemove(fn,data)
                         if base:checkServerData(data)==true then
                                buildingVoApi:removeBuild(self.bid)
                                self.dialog:close()
                         end
                     end
                     socketHelper:removeBuild(self.bid,bvo.type,serverRemove)    
                 end
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                allianceSmallDialog:initOKDialog(chai,getlocal("BuildBoard_remove_prompt"),self.layerNum+1)       
            end
            local chaiItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",chaiHandler,nil,getlocal("removeBuild"),G_t8)
            local chaiMenu=CCMenu:createWithItem(chaiItem)
            chaiMenu:setPosition(ccp(100,-100))
            chaiMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            chaiMenu:setTag(self.removeBuildBtnTag)
            exBg:addChild(chaiMenu)
            if bvo.type == 4 then
              chaiMenu:setPositionX(exBg:getContentSize().width*0.5)
            else
              --移动按钮
              local function moveHandler()
                  PlayEffect(audioCfg.mouseClick)
                  -- self:setPointSpHide()
                  --todo 移动资源建筑
                  if bvo.status == 1 then
                    buildingVoApi:setMovingBuildId(bvo.id)
                    self.dialog:close()
                  end
              end
              local moveItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",moveHandler,nil,getlocal("resourceBuilding_moveBtn"),G_t8)
              local moveMenu=CCMenu:createWithItem(moveItem)
              moveMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
              moveMenu:setTouchPriority(-(self.layerNum-1)*20-2)
              moveMenu:setTag(self.moveBuildBtnTag)
              exBg:addChild(moveMenu)
            end
          end
          if self.dialog.titleLabel~=nil then
              self.dialog.titleLabel:setString(getlocal(buildingCfg[curBuildType].buildName).."("..G_LV()..bvo.level..")")
          end
         do
             return
         end
   end
    --建筑等级发生改变时才需要刷新
    self.tmLb=tolua.cast(self.tmLb,"CCLabelTTF")
    self.tmLb:setString(GetTimeStr(buildingVoApi:getBuildingTime(curBuildType,bvo.level)))
    self:showAcDis()
  
    local descStr
    local tmpLv=(bvo.level<1 and 1 or bvo.level)
    if curBuildType<=5 or curBuildType==7 then
        descStr=getlocal(bcfg.buildDescription,{FormatNumber(Split(bcfg.produceSpeed,",")[tmpLv]),FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    elseif curBuildType==10 then
        descStr=getlocal(bcfg.buildDescription,{FormatNumber(Split(bcfg.capacity,",")[tmpLv])})
    else
        descStr=getlocal(bcfg.buildDescription)
    end
    self.bDescLb:setString(descStr)

   if self.dialog.titleLabel~=nil then
            local leftParth = "("
            if G_getCurChoseLanguage() =="tu" then --土耳其要求
                leftParth =" ("
            end 
        self.dialog.titleLabel:setString(getlocal(buildingCfg[curBuildType].buildName)..leftParth..G_LV()..bvo.level..")")
   end

   local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
   if bvo.status==2 then
        local progress= tolua.cast(self.exBg:getChildByTag(self.progressTag),"CCProgressTimer")
        --local totalTime=buildingVoApi:getUpgradeTotalTimeByBid(self.bid)
        --local leftTime= (totalTime-(base.serverTime-buildingSlotVoApi:getSlotByBid(self.bid).st))
        local leftTime=buildingVoApi:getUpgradeLeftTime(self.bid)
        local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(self.bid)
        if progress~=nil then
            progress:setPercentage((1-leftTime/totalTime)*100)
        tolua.cast(progress:getChildByTag(self.upgradeTextTag),"CCLabelTTF"):setString(GetTimeStr(leftTime))
        end

        if self.fourBtns[1]~=nil then
            local temMenu=tolua.cast(self.fourBtns[1],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[2]~=nil then
            local temMenu=tolua.cast(self.fourBtns[2],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        
        if self.fourBtns[3]~=nil then
            local temMenu=tolua.cast(self.fourBtns[3],"CCMenu")
            temMenu:setVisible(true)
            temMenu:setEnabled(true)
        end
        local isFree=false
        if base.fs==1 then
            if leftTime<=self.canSpeedTime then
              if self.fourBtns[4]~=nil then
                  local temMenu=tolua.cast(self.fourBtns[4],"CCMenu")
                  temMenu:setVisible(false)
                  temMenu:setEnabled(false)
              end
              if self.fourBtns[6]~=nil then
                  local temMenu=tolua.cast(self.fourBtns[6],"CCMenu")
                  temMenu:setVisible(true)
                  temMenu:setEnabled(true)
                  self:setPointSpShow()
                  isFree=true
              end
            else
              if self.fourBtns[4]~=nil then
                  local temMenu=tolua.cast(self.fourBtns[4],"CCMenu")
                  temMenu:setVisible(true)
                  temMenu:setEnabled(true)

                  self:setPointSpShow()
              end
              if self.fourBtns[6]~=nil then
                  local temMenu=tolua.cast(self.fourBtns[6],"CCMenu")
                  temMenu:setVisible(false)
                  temMenu:setEnabled(false)
              end
            end
        else
          if self.fourBtns[4]~=nil then
              local temMenu=tolua.cast(self.fourBtns[4],"CCMenu")
              temMenu:setVisible(true)
              temMenu:setEnabled(true)

              self:setPointSpShow()
          end
        end
        if base.allianceHelpSwitch==1 then
            if self.fourBtns[7]~=nil and self.fourBtns[4]~=nil then
                local buildingSlotVo=buildingSlotVoApi:getSlotByBid(bvo.id)
                local selfAlliance=allianceVoApi:getSelfAlliance()
                if selfAlliance and buildingSlotVo and buildingSlotVo.hid==nil and isFree==false then
                    local seekHelpBtn=tolua.cast(self.fourBtns[7],"CCMenu")
                    seekHelpBtn:setVisible(true)
                    seekHelpBtn:setEnabled(true)
                    local temMenu=tolua.cast(self.fourBtns[4],"CCMenu")
                    temMenu:setVisible(false)
                    temMenu:setEnabled(false)
                else
                    local seekHelpBtn=tolua.cast(self.fourBtns[7],"CCMenu")
                    seekHelpBtn:setVisible(false)
                    seekHelpBtn:setEnabled(false)
                end
            end
        end
        
        if self.fourBtns[5]~=nil then
            local temMenu=tolua.cast(self.fourBtns[5],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[8]~=nil then
            local temMenu=tolua.cast(self.fourBtns[8],"CCMenu")
            if temMenu:getPositionX() ~= self.exBg:getContentSize().width/2 then
              temMenu:setPositionX(self.exBg:getContentSize().width/2)
            end
            if temMenu:isVisible() == false then
              temMenu:setVisible(true)
              temMenu:setEnabled(true)
            end
        end
        if self.fourBtns[9]~=nil then
            local temMenu=tolua.cast(self.fourBtns[9],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
    elseif bvo.status==1 then
        
        local temSp=tolua.cast(self.exBg,"CCNode")
        if temSp:getChildByTag(self.progressTag)~=nil then
             tolua.cast(temSp:getChildByTag(self.progressTag),"CCProgressTimer"):removeFromParentAndCleanup(true)
             tolua.cast(temSp:getChildByTag(self.bgSpriteTag),"CCSprite"):removeFromParentAndCleanup(true)
        end
        if self.fourBtns[1]~=nil then
            local temMenu=tolua.cast(self.fourBtns[1],"CCMenu")
            if temMenu then
                temMenu:setVisible(true)
                temMenu:setEnabled(true)
            end
        end
        if self.fourBtns[2]~=nil then
            local temMenu=tolua.cast(self.fourBtns[2],"CCMenu")
            if temMenu then
                temMenu:setVisible(true)
                temMenu:setEnabled(true)
            end
            self:setPointSpShow()
        end
        
        if self.fourBtns[3]~=nil then
            local temMenu=tolua.cast(self.fourBtns[3],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[4]~=nil then
            local temMenu=tolua.cast(self.fourBtns[4],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[5]~=nil then
            local temMenu=tolua.cast(self.fourBtns[5],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[6]~=nil then
            local temMenu=tolua.cast(self.fourBtns[6],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[7]~=nil then
            local temMenu=tolua.cast(self.fourBtns[7],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[8]~=nil then
            local temMenu=tolua.cast(self.fourBtns[8],"CCMenu")
            if temMenu:getPositionX() ~= 100 then
              temMenu:setPositionX(100)
            end
            if temMenu:isVisible() == false then
              temMenu:setVisible(true)
              temMenu:setEnabled(true)
            end
        end
        if self.fourBtns[9]~=nil then
            local temMenu=tolua.cast(self.fourBtns[9],"CCMenu")
            if temMenu then
                temMenu:setVisible(true)
                temMenu:setEnabled(true)
            end
        end
    elseif bvo.status==0 then
        if self.exBg:getChildByTag(self.progressTag)~=nil then
       tolua.cast(self.exBg:getChildByTag(self.progressTag),"CCProgressTimer"):removeFromParentAndCleanup(true)
           tolua.cast(self.exBg:getChildByTag(self.bgSpriteTag),"CCSprite"):removeFromParentAndCleanup(true)
        end
        if self.fourBtns[1]~=nil then
            local temMenu=tolua.cast(self.fourBtns[1],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[2]~=nil then
            local temMenu=tolua.cast(self.fourBtns[2],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        
        if self.fourBtns[3]~=nil then
            local temMenu=tolua.cast(self.fourBtns[3],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[4]~=nil then
            local temMenu=tolua.cast(self.fourBtns[4],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[5]~=nil then
            local temMenu=tolua.cast(self.fourBtns[5],"CCMenu")
            temMenu:setVisible(true)
            temMenu:setEnabled(true)

            self:setPointSpShow()
        end
        if self.fourBtns[6]~=nil then
            local temMenu=tolua.cast(self.fourBtns[6],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[7]~=nil then
            local temMenu=tolua.cast(self.fourBtns[7],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[8]~=nil then
            local temMenu=tolua.cast(self.fourBtns[8],"CCMenu")
            if temMenu:isVisible() == true then
              temMenu:setVisible(false)
              temMenu:setEnabled(false)
            end
        end
        if self.fourBtns[9]~=nil then
            local temMenu=tolua.cast(self.fourBtns[9],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
   end
   if bvo.id<16 or bvo.id==106 then
        if self.fourBtns[1]~=nil then
            local temMenu=tolua.cast(self.fourBtns[1],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
        if self.fourBtns[9]~=nil then
            local temMenu=tolua.cast(self.fourBtns[9],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
   end
   if curBuildType==4 then
        if self.fourBtns[1]~=nil then
            local temMenu=tolua.cast(self.fourBtns[1],"CCMenu")
            temMenu:setVisible(false)
            temMenu:setEnabled(false)
        end
   end
   for k,v in pairs(self.requires) do
         local result=v:tick()
         if self.allCellsBtn[k]~=nil then
            self.allCellsBtn[k]:setEnabled(result)
            self.buildBtn:setEnabled(result)
         end
         if result==false then
            if self.fourBtns[2]~=nil then
                if self.upgradeBtnItem~=nil then
                    self.upgradeBtnItem:setEnabled(false)
                end
                local temMenu=tolua.cast(self.fourBtns[2],"CCMenu")
                temMenu:setEnabled(false)

                self:setPointSpHide()
            end
          else
            if self.fourBtns[2]~=nil then
                if self.upgradeBtnItem~=nil then
                    self.upgradeBtnItem:setEnabled(true)
                end
                local temMenu=tolua.cast(self.fourBtns[2],"CCMenu")
                temMenu:setEnabled(true)
            end
         end
   end
   if self.lastState==nil then
      self.lastState=bvo.status
   end
   if self.lastState~=bvo.status then
      -- if self.lastState==2 and bvo.status==1 then
          self:setPointSpHide()
      -- end
   end
   if self.speedUpSmallDialog ~= nil then
      self.speedUpSmallDialog:tick()
   end

end


function buildingUpgradeCommon:setPointSpShow()
    if self and self.isShowPoint==true then
        if self.halo then
            self.halo:setVisible(true)
        end
        if self.pointerSp then
            self.pointerSp:setVisible(true)
        end
    end
end
function buildingUpgradeCommon:setPointSpHide()
    if self then
        if self.halo then
            self.halo:setVisible(false)
        end
        if self.pointerSp then
            self.pointerSp:setVisible(false)
        end
        self.isShowPoint=false
    end
end

function buildingUpgradeCommon:resetBtn(exBg)
    
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)

            --拆除按钮
            local function chaiHandler()
                 PlayEffect(audioCfg.mouseClick)
                 self:setPointSpHide()
                 local function chai()
                     local function serverRemove(fn,data)
                         --local retTb=OBJDEF:decode(data)
                         if base:checkServerData(data)==true then
                                buildingVoApi:removeBuild(self.bid)
                                self.dialog:close()
                         end
                     end
                     socketHelper:removeBuild(self.bid,bvo.type,serverRemove)    
                 end
                 --local smallD=smallDialog:new()
                 --smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),chai,getlocal("dialog_title_prompt"),getlocal("BuildBoard_remove_prompt"),nil,self.layerNum+1)
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                allianceSmallDialog:initOKDialog(chai,getlocal("BuildBoard_remove_prompt"),self.layerNum+1)
                 
            end
            local chaiItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",chaiHandler,nil,getlocal("removeBuild"),G_t8)
            local chaiMenu=CCMenu:createWithItem(chaiItem);
            chaiMenu:setPosition(ccp(100,-100))
            chaiMenu:setTouchPriority(-(self.layerNum-1)*20-2);
            chaiMenu:setTag(self.removeBuildBtnTag)
            exBg:addChild(chaiMenu)
            self.fourBtns[1]=chaiMenu
            
            --升级按钮
            local function touch1(tag,object)
                PlayEffect(audioCfg.mouseClick)
                self:setPointSpHide()
                if self.bid == 1 and newGuidMgr.toNextAfterUpgradeCommanderCenter then
                  newGuidMgr:toNextAfterUpgradeCommanderCenter()
                end
                local function serverUpgrade(fn,data)
                                  --local retTb=OBJDEF:decode(data)
                                  if base:checkServerData(data)==true then
                                      if buildingVoApi:upgrade(self.bid,bvo.type) then
                                            local leftTime= GetTimeStr(buildingVoApi:getUpgradeLeftTime(self.bid))
                                            if self and self.bgLayer then
deviceHelper:luaPrint("buildingUpdradeCommon 1111")
                                                if self.exBg then
                                                    AddProgramTimer(self.exBg,ccp(self.exBg:getContentSize().width/2,-30),self.progressTag,self.upgradeTextTag,leftTime,"PanelBuildUpBarBg.png","PanelBuildUpBar.png",self.bgSpriteTag)
                                                end
deviceHelper:luaPrint("buildingUpdradeCommon 2222")
                                                if self then
                                                    self:tick()
                                                end
deviceHelper:luaPrint("buildingUpdradeCommon 3333")
                                            end
                                             
                                      end
                                  end
                end
                local checkResult=buildingVoApi:checkUpgradeBeforeSendServer(self.bid,bvo.type)
                if(checkResult==0)then
                    socketHelper:upgradeBuild(self.bid,bvo.type,serverUpgrade)
                elseif(checkResult==1 and G_vipQueueOpen())then
                    local function onSpeed()
                        socketHelper:upgradeBuild(self.bid,bvo.type,serverUpgrade)
                    end
                    vipVoApi:showQueueFullDialog(1,self.layerNum+1,onSpeed)
                end
            end
            local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch1,nil,getlocal("upgradeBuild"),G_t8)
            self.allCellsBtn[1]=menuItem
            if self.result==false then
                menuItem:setEnabled(false)
            end
            local upgradeMenu=CCMenu:createWithItem(menuItem);
            upgradeMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
            upgradeMenu:setTouchPriority(-(self.layerNum-1)*20-4);
            upgradeMenu:setTag(self.upgradeBtnTag)
            exBg:addChild(upgradeMenu)
            self.upgradeBtnItem=menuItem
            self.fourBtns[2]=upgradeMenu
            --升级进度条
            if bvo.status==2 then
                local leftTime= GetTimeStr(tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1]))
                AddProgramTimer(exBg,ccp(exBg:getContentSize().width/2,-30),self.progressTag,self.upgradeTextTag,leftTime,"PanelBuildUpBarBg.png","PanelBuildUpBar.png",self.bgSpriteTag)
            end
      
            --取消升级按钮
            local function cancleHandler()
                 PlayEffect(audioCfg.mouseClick)
                 self:setPointSpHide()
                 local function cancleUpgrade()
                        
                        local function serverCancleUpgrade(fn,data)
                            
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                if buildingVoApi:cancleUpgradeBuild(self.bid)==false then --取消失败

                                else--取消成功
                                    base:tick()
                                     --self:tick()
                                end
                            end
                        end
                        if buildingVoApi:checkCancleUpgradeBuildBeforeServer(self.bid)==true then
                                socketHelper:cancleUpgradeBuild(self.bid,bvo.type,serverCancleUpgrade)
                        end
                 end
                 local smallD=smallDialog:new()
                 local contenStr
                 if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
                    contenStr = getlocal("BuildBoard_cancel_prompt")..getlocal("building_auto_upgrade_cancle")
                 else
                    contenStr = getlocal("BuildBoard_cancel_prompt")
                 end
                 smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancleUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+1)
                 
            end
            local cancleItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",cancleHandler,nil,getlocal("cancelBuild"),G_t8)
            local cancleMenu=CCMenu:createWithItem(cancleItem);
            cancleMenu:setPosition(ccp(100,-100))
            cancleMenu:setTouchPriority(-(self.layerNum-1)*20-4);
            cancleMenu:setTag(self.cancleUpgradeTag)
            exBg:addChild(cancleMenu)
            self.fourBtns[3]=cancleMenu
            --加速升级按钮
            local function superHandler()
                PlayEffect(audioCfg.mouseClick)
                self:setPointSpHide()
                local function superUpgradeHandler()
                    local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
                    if bsv==nil then
                        return
                    end
                    local function superUpgrade()
                        
                        local function serverSuperUpgrade(fn,data)
                            --local retTb=OBJDEF:decode(data)
                            if base:checkServerData(data)==true then
                                local cost,discount
                                local vo =activityVoApi:getActivityVo("speedupdisc")
                                if vo and activityVoApi:isStart(vo) then
                                    local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                                    if open and vo.currentCost>0 and vo.rand>0 then
                                       cost = vo.currentCost
                                       discount = vo.rand
                                       vo:resetDiscountAndCost()
                                    end
                                end 
                                if self.speedUpSmallDialog ~= nil then
                                    self.speedUpSmallDialog:close()
                                    self.speedUpSmallDialog = nil
                                end
                                if buildingVoApi:superUpgradeBuild(self.bid,cost,discount) then --加速成功
                                    base:tick()
                                    --self:tick()
                                    -- self:setPointSpHide() 
                                end
                            end
                        end
                        
                        if buildingVoApi:checkSuperUpgradeBuildBeforeServer(self.bid)==true then
                               socketHelper:superUpgradeBuild(self.bid,bvo.type,serverSuperUpgrade)
                        end
                    end
                   
                    --local leftTime=base.serverTime-bsv.st-tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1])
                    local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
                    if leftTime>0 then
                        if newGuidMgr.toNextAfterQuickUpgradeCommander then
                          superUpgrade()
                          newGuidMgr:toNextAfterQuickUpgradeCommander()
                          do return end
                        end
                        local needGemsNum=TimeToGems(leftTime)
                        local needGems=getlocal("speedUp",{needGemsNum})
                        if needGemsNum>playerVoApi:getGems() then --金币不足
                          GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
                        else
                          local addContent
                          local vo =activityVoApi:getActivityVo("speedupdisc")
                          if vo and activityVoApi:isStart(vo) then
                              local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                              if open and vo.speedup and vo.speedup["building"] then
                                local speedCfg = vo.speedup["building"]
                                addContent = getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                              end
                          end

                          local contenStr
                          if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
                              contenStr = needGems..getlocal("building_auto_upgrade_quick")
                          else
                              contenStr = needGems
                          end
                          if addContent then
                              smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,addContent,nil,self.layerNum+2)
                          else
                              smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+2)
                          end
                        end
                    end
                end

                --使用加速道具
                if base.speedUpPropSwitch == 1 and newGuidMgr:isNewGuiding() == false then
                    if self.speedUpSmallDialog ~= nil then
                        self.speedUpSmallDialog:close()
                        self.speedUpSmallDialog = nil
                    end
                    require "luascript/script/componet/speedUpPropSmallDialog"
                    self.speedUpSmallDialog=speedUpPropSmallDialog:new(1,self.bid,superUpgradeHandler)
                    self.speedUpSmallDialog:init(self.layerNum+1)
                else
                  superUpgradeHandler()
                end
            end
            local fontSize = G_t8
            if G_getCurChoseLanguage()=="de" then
                fontSize = G_t8
            end
            local superItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",superHandler,nil,getlocal("accelerateBuild"),fontSize)
            local superMenu=CCMenu:createWithItem(superItem);
            superMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
            superMenu:setTouchPriority(-(self.layerNum-1)*20-4);
            superMenu:setTag(self.superUpgradeTag)
            exBg:addChild(superMenu)
            self.fourBtns[4]=superMenu
            
            --建造按钮
            local function buildHandler(tag,object)
                PlayEffect(audioCfg.mouseClick)
                self:setPointSpHide()
                local function serverUpgrade(fn,data)
                                  --local retTb=OBJDEF:decode(data)
                                  if base:checkServerData(data)==true then
                                      if buildingVoApi:upgrade(self.bid,bvo.type) then
                                            -- self:setPointSpHide()
                                            local leftTime= GetTimeStr(buildingVoApi:getUpgradeLeftTime(self.bid))
                                            if self and self.bgLayer then
                                                AddProgramTimer(exBg,ccp(exBg:getContentSize().width/2,-30),self.progressTag,self.upgradeTextTag,leftTime,"PanelBuildUpBarBg.png","PanelBuildUpBar.png",self.bgSpriteTag)
                                                self:tick()
                                            end
                                      end
                                      
                                  end
                 end
                local checkResult=buildingVoApi:checkUpgradeBeforeSendServer(self.bid,bvo.type)
                if(checkResult==0)then
                    socketHelper:upgradeBuild(self.bid,bvo.type,serverUpgrade)
                elseif(checkResult==1 and G_vipQueueOpen())then
                    local function onSpeed()
                        socketHelper:upgradeBuild(self.bid,bvo.type,serverUpgrade)
                    end
                    vipVoApi:showQueueFullDialog(1,self.layerNum+1,onSpeed)
                end
                 
            end
            local buildItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buildHandler,nil,getlocal("startBuild"),G_t8)
            self.buildBtn=buildItem
            if self.result==false then
                buildItem:setEnabled(false)
            end
            local buildMenu=CCMenu:createWithItem(buildItem);
            buildMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
            buildMenu:setTouchPriority(-(self.layerNum-1)*20-4);
            buildMenu:setTag(self.buildBtnTag)
            exBg:addChild(buildMenu)
            self.fourBtns[5]=buildMenu

            --免费加速按钮
            -- base.fs=0
            if base.fs==1 then
                local function freeAccHandler(tag,object)
                    PlayEffect(audioCfg.mouseClick)
                    self:setPointSpHide()

                    local function superUpgrade()
                          local function serverSuperUpgrade(fn,data)
                              --local retTb=OBJDEF:decode(data)
                              if base:checkServerData(data)==true then  
                                  if buildingVoApi:superUpgradeBuild(self.bid) then --加速成功
                                      base:tick()
                                      --self:tick()
                                      -- self:setPointSpHide() 
                                  end
                              end
                          end
                          
                          if buildingVoApi:checkSuperUpgradeBuildBeforeServer(self.bid)==true then
                                 socketHelper:freeUpgradeBuild(self.bid,bvo.type,serverSuperUpgrade)
                          end
                    end
                    local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
                    if bsv==nil then
                        return
                    end
                    --local leftTime=base.serverTime-bsv.st-tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1])
                    local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
                    if leftTime and leftTime > 0 and leftTime<=self.canSpeedTime then
                          -- 这里写免费加速的请求
                          superUpgrade()
                          if newGuidMgr.toNextAfterQuickUpgradeCommander then
                            newGuidMgr:toNextAfterQuickUpgradeCommander()
                          end
                    end
                end
                local freeAccItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",freeAccHandler,nil,getlocal("freeAccelerate"),G_t8)
                local freeAccMenu=CCMenu:createWithItem(freeAccItem);
                freeAccMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
                freeAccMenu:setTouchPriority(-(self.layerNum-1)*20-4);
                freeAccMenu:setTag(self.buildBtnTag)
                exBg:addChild(freeAccMenu)
                self.fourBtns[6]=freeAccMenu
            end
           
            if base.allianceHelpSwitch==1 then
                local function seekHelpHandler()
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
                                base:tick()
                            end
                        end
                    end
                    local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
                    local buildingSlotVo=buildingSlotVoApi:getSlotByBid(bvo.id)
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    if selfAlliance and leftTime and leftTime>0 and buildingSlotVo and buildingSlotVo.hid==nil then
                        if base.fs==1 then
                            local canSpeedTime=playerVoApi:getFreeTime()
                            if leftTime>canSpeedTime then
                                local bid=bvo.id
                                local btype=bvo.type
                                socketHelper:buildingAlliancehelp(bid,btype,helpCallback)
                            end
                        else
                            local bid=bvo.id
                            local btype=bvo.type
                            socketHelper:buildingAlliancehelp(bid,btype,helpCallback)
                        end
                    end
                end
                local seekHelpItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",seekHelpHandler,nil,getlocal("alliance_help"),G_t8)
                local seekHelpMenu=CCMenu:createWithItem(seekHelpItem)
                seekHelpMenu:setPosition(ccp(exBg:getContentSize().width-100,-100))
                seekHelpMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                seekHelpMenu:setTag(self.buildBtnTag)
                exBg:addChild(seekHelpMenu)
                self.fourBtns[7]=seekHelpMenu
            end

            if bvo.type == 7 and base.baseSkinSwitch2 == 1 then
                -- 进入基地皮肤装扮界面
                local function onEnterBaseSkin()
                  if G_checkClickEnable()==false then
                    do return end
                  else
                    base.setWaitTime=G_getCurDeviceMillTime()
                  end
                  baseSkinVoApi:showMainDialog(self.layerNum+1)
                end
                local skinItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onEnterBaseSkin,nil,getlocal("baseSkin_title"),G_t8)
                local skinBtn=CCMenu:createWithItem(skinItem)
                skinBtn:setPosition(ccp(exBg:getContentSize().width/2,-100))
                skinBtn:setTouchPriority(-(self.layerNum-1)*20-4)
                exBg:addChild(skinBtn)
                self.fourBtns[8]=skinBtn
            end

            if bvo.type < 4 then
              --移动按钮
              local function moveHandler()
                  PlayEffect(audioCfg.mouseClick)
                  -- self:setPointSpHide()
                  --todo 移动资源建筑
                  if bvo.status == 1 then
                    buildingVoApi:setMovingBuildId(bvo.id)
                    self.dialog:close()
                  end
              end
              local moveItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",moveHandler,nil,getlocal("resourceBuilding_moveBtn"),G_t8)
              local moveMenu=CCMenu:createWithItem(moveItem)
              moveMenu:setPosition(ccp(exBg:getContentSize().width/2,-100))
              moveMenu:setTouchPriority(-(self.layerNum-1)*20-2)
              moveMenu:setTag(self.moveBuildBtnTag)
              exBg:addChild(moveMenu)
              self.fourBtns[9]=moveMenu
            end

            if self.isShowPoint==true then
                local function nilFunc()
                end
                self.halo=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),nilFunc)
                self.halo:setContentSize(CCSizeMake(buildItem:getContentSize().width+10,buildItem:getContentSize().height+10))
                self.halo:setAnchorPoint(ccp(0.5,0.5))
                self.halo:setTouchPriority(-(self.layerNum-1)*20-1)
                self.halo:setPosition(ccp(exBg:getContentSize().width-100-1,-100+1))
                exBg:addChild(self.halo,5)
                self.halo:setVisible(false)

                self.pointerSp=CCSprite:createWithSpriteFrameName("ArowShape.png")
                self.pointerSp:setPosition(ccp(exBg:getContentSize().width-100,-100+100))
                exBg:addChild(self.pointerSp,5)
                local up=CCMoveBy:create(0.35,CCPointMake(0,50/2))
                local down=CCMoveBy:create(0.35,CCPointMake(0,-50/2))
                local seq=CCSequence:createWithTwoActions(up,down)
                self.pointerSp:runAction(CCRepeatForever:create(seq))
                self.pointerSp:setVisible(false)
            end

            self:tick()
end

function buildingUpgradeCommon:dispose()
  if self.speedUpSmallDialog then
      self.speedUpSmallDialog:close()
      self.speedUpSmallDialog = nil
  end
  if(eventDispatcher:hasEventHandler("activity.levelingOpenOrClose",self.listener)==true)then
    eventDispatcher:removeEventListener("activity.levelingOpenOrClose",self.listener)
  end
  self.listener = nil
  
   for k,v in pairs(self.requires) do
     v=nil
   end
  self.layerNum=nil
  self.requires=nil
  self.allCellsBtn=nil
  self.buildBtn=nil
  self.exBg=nil
  self.fourBtns=nil
  self.tmIco = nil
  self.tmLb=nil
  self.acDis = nil
  self.acDisBg = nil
  self.bDescLb=nil
  self.upgradeBtnItem=nil
  self.isShowPoint=nil
  self.halo=nil
  self.pointerSp=nil
  self.lastState=nil
  self.bgLayer=nil
end


