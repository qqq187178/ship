commanderCenterDialog=commonDialog:new()

function commanderCenterDialog:new(bid,isShowPoint,taskFinishNeedLv)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
  self.bid=bid
    self.isShowPoint=isShowPoint
    self.taskFinishNeedLv = taskFinishNeedLv
    self.expandIdx={}
  self.normalHeight=155
  self.expandHeight=G_VisibleSize.height-140
  self.requires={}
  self.allCellsBtn={}
  self.progressTag=100
  self.upgradeBtnTag=101
  self.removeBuildBtnTag=102
  self.cancleUpgradeTag=103
  self.superUpgradeTag=104
  self.upgradeTextTag=105
  self.bgSpriteTag=106
  self.exBg=nil
  self.fourBtns={}
  self.tmLb=nil
  self.bDescLb=nil
  --说明面板
  self.titleHeight = 65
  self.itemHeight = 70
  self.itemNum = 10
  self.childrenTab=nil
  return nc
end

--设置或修改每个Tab页签
function commanderCenterDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
    else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
    local currentIdx = math.ceil(bvo.level/self.itemNum)-1
    self.expandIdx["k"..currentIdx] = currentIdx
end

--设置对话框里的tableView
function commanderCenterDialog:initTableView()
    self.childrenTab={}
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    if self.selectedTabIndex == 0 then
      self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-190),nil)
      self.tv:setTableViewTouchPriority(1)
      self.tv:setPosition(ccp(30,30))
    else
      self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-250),nil)
      self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
      self.tv:setPosition(ccp(5,30))
    end
    self.bgLayer:setTouchPriority(-41)
    
    
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
    
    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function commanderCenterDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
      if self.selectedTabIndex == 0 then
          return 1
      else
          local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
          return math.ceil(maxLv/self.itemNum) + 15
      end
   elseif fn=="tableCellSizeForIndex" then
      if self.selectedTabIndex == 0 then
          return CCSizeMake(600,self.expandHeight)
      else
          if self.expandIdx["k"..idx]~=nil then
              return CCSizeMake(self.bgLayer:getContentSize().width-10,self.titleHeight + self.itemNum * self.itemHeight)
          else
              return CCSizeMake(self.bgLayer:getContentSize().width-10,self.titleHeight)
          end
      end
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local maxLv = tonumber(playerVoApi:getMaxLvByKey("buildingMaxLevel"))
        if idx>=math.ceil(maxLv/self.itemNum) then
            return cell
        end
        self:loadCCTableViewCell(cell,idx)
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function commanderCenterDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
         else
            v:setEnabled(true)
         end
    end
    self.tv:removeFromParentAndCleanup(true)
    self.tv=nil
    self:initTableView()
    if self.selectedTabIndex == 0 then
      if self.lvTip then
          self.lvTip:setVisible(false)
      end
      if self.produceTip then
          self.produceTip:setVisible(false)
      end
      if self.capacityTip then
          self.capacityTip:setVisible(false)
      end
      if self.unlockTip then
          self.unlockTip:setVisible(false)
      end
    else
      local fsize = G_t4
      if G_getCurChoseLanguage=="ru" then
        fsize =16
      elseif G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
          fsize = 18
      elseif G_getCurChoseLanguage=="ru" then
         fsize = 16
      end
      if self.lvTip == nil then
        self.lvTip = GetTTFLabel(getlocal("RankScene_level"),fsize)
        self.lvTip:setPosition(ccp(G_VisibleSizeWidth * 0.08,G_VisibleSizeHeight - 190))
        self.bgLayer:addChild(self.lvTip)
        self.lvTip:setColor(G_ColorGreen)
      else
        self.lvTip:setVisible(true)
      end

      if self.produceTip == nil then
        self.produceTip = GetTTFLabelWrap(getlocal("player_boom_resource_name"),fsize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.produceTip:setPosition(ccp(G_VisibleSizeWidth * 0.26,G_VisibleSizeHeight - 190))
        self.bgLayer:addChild(self.produceTip)
        self.produceTip:setColor(G_ColorGreen)
      else
        self.produceTip:setVisible(true)
      end

      if self.capacityTip == nil then
        self.capacityTip = GetTTFLabelWrap(getlocal("resourcesCapacity"),fsize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.capacityTip:setPosition(ccp(G_VisibleSizeWidth * 0.47,G_VisibleSizeHeight - 190))
        self.bgLayer:addChild(self.capacityTip)
        self.capacityTip:setColor(G_ColorGreen)
      else
        self.capacityTip:setVisible(true)
      end

      if self.unlockTip == nil then
        self.unlockTip = GetTTFLabel(getlocal("unlockContent"),fsize)
        self.unlockTip:setPosition(ccp(G_VisibleSizeWidth * 0.79,G_VisibleSizeHeight - 190))
        self.bgLayer:addChild(self.unlockTip)
        self.unlockTip:setColor(G_ColorGreen)
      else
        self.unlockTip:setVisible(true)
      end

    end
end

--点击了cell或cell上某个按钮
function commanderCenterDialog:cellClick(idx)
    if self.selectedTabIndex==0 then
        return
    end
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,self.titleHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            if self.childrenTab and self.childrenTab["k"..(idx-1000)] then
              local childrens = self.childrenTab["k"..(idx-1000)]
              for k,v in pairs(childrens) do
                  if v then
                      v:runAction(CCFadeOut:create(0.3))
                  end
              end
            end
            self.tv:closeByCellIndex(idx-1000,self.titleHeight + self.itemHeight * self.itemNum)
        end
    end
end

--创建或刷新CCTableViewCell
function commanderCenterDialog:loadCCTableViewCell(cell,idx,refresh)
   if self.selectedTabIndex==0 then
       require "luascript/script/componet/buildingUpgradeCommon"
       self.upgradeDialog=buildingUpgradeCommon:new()
       self.upgradeDialog:init(cell,self.bgLayer,self.bid,self,nil,self.isShowPoint)
   else --“说明”页签
       -- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.expandHeight))
       -- local smInfo=""
       -- for m=1,10 do
       --    smInfo=smInfo..getlocal("command_scene_info_"..tostring(m)).."\n"
       -- end
       -- local infoLb=GetTTFLabelWrap(smInfo,25,CCSize(self.bgLayer:getContentSize().width-60,self.expandHeight),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       -- infoLb:setAnchorPoint(ccp(0,1))
       -- infoLb:setPosition(ccp(0,self.expandHeight-10))
       -- cell:addChild(infoLb)
       -- print("~~~~~~smInfo: ",smInfo)



      local expanded=false
      local num
      if self.expandIdx["k"..idx]==nil then
           expanded=false
           num = 0
      else
           expanded=true
           num = self.itemNum
      end
      local cellHeight = self.titleHeight + self.itemHeight * num
      cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-10, cellHeight))
      local rect = CCRect(0, 0, 50, 50);
      local capInSet = CCRect(20, 20, 10, 10);

      local function cellClick(hd,fn,idx)
          return self:cellClick(idx)
      end
      -- local headerSprie =LuaCCSprite:createWithSpriteFrameName("newUI_task_title_bg.png",cellClick)
      local headerSprie = LuaCCSprite:createWithSpriteFrameName("newRankSelfItemBg.png",cellClick)
      headerSprie:ignoreAnchorPointForPosition(false)
      headerSprie:setAnchorPoint(ccp(0.5,0))
      headerSprie:setTag(1000+idx)
      headerSprie:setIsSallow(false)
      headerSprie:setTouchPriority(-(self.layerNum-1)*20-2)
      headerSprie:setPosition(ccp((self.bgLayer:getContentSize().width-10)/2,cellHeight-headerSprie:getContentSize().height))
      cell:addChild(headerSprie)

      local startIndex = idx * self.itemNum

      local titleLb=GetTTFLabel(getlocal("commandershowTitle",{startIndex+1, startIndex+self.itemNum}),G_t5)
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setPosition(getCenterPoint(headerSprie))
      headerSprie:addChild(titleLb)

      self.childrenTab["k"..idx] = {}

      if expanded then
          local posIndex = 0
          local posY
          local index,tspeed,tcapacity,unlock
          local cbCfg=buildingCfg[7]
          for i=num,1,-1 do

              index = startIndex + i
              
              tspeed=tonumber(Split(cbCfg.produceSpeed,",")[index])
              tcapacity=tonumber(Split(cbCfg.capacity,",")[index])
              -- 48级之前，每2级会开放1个普通资源点
              -- 60级之前，每10级开放1个石油点
              -- 3级开放：稀土工厂
              -- 5级开放：科研中心,军团
              -- 6级开放：第1个仓库
              -- 7级开放：装置车间
              -- 11级开放：第2个仓库
              -- 13级开放：第2个造船厂和改船厂

              unlock=""
              if index == 3 then
                unlock = getlocal("help3_t1_t6")
              elseif index == 5 then
                unlock = getlocal("sample_build_name_08")..","..getlocal("sample_build_name_15")
              elseif index == 6 then
                unlock = getlocal("commanderWarehouseUnlock",{1})
              elseif index == 7 then
                unlock = getlocal("propBuilding")
              elseif index == 11 then
                unlock = getlocal("commanderWarehouseUnlock",{2})
              elseif index == 13 then
                unlock = getlocal("commandershipBuildingUnlock",{2})..",\n"..getlocal("sample_build_name_14")
              end
              if index <= 48  and (index%2) == 0 then
                if unlock == "" then
                    unlock = getlocal("commanderResourceUnlock",{math.ceil(index/2) + 5})
                else
                    unlock = unlock..",\n"..getlocal("commanderResourceUnlock",{math.ceil(index/2)+5})
                end
              end

              if index <= 60 and (index%10) == 0 then
                if unlock == "" then
                   unlock = getlocal("commanderOilUnlock",{math.ceil(index/10)})
                else
                   unlock = unlock..",\n"..getlocal("commanderOilUnlock",{math.ceil(index/10)})
                end
              end

              if base.upperEnergyLimit == 1 then
                --当指挥中心等级分别在15/19/23/27级时,体力上限各增加5点,max为50点
                local cfg = {15,19,23,27}
                for i=1,SizeOfTable(cfg) do
                  if index == cfg[i] then
                    if unlock == "" then
                       unlock = getlocal("energy_upperLimit",{5})
                    else
                      unlock = unlock..",\n"..getlocal("energy_upperLimit",{5})
                    end
                    break
                  end
                end
              end
              

              if unlock == "" then
                 unlock = "------"
              end

              posY = posIndex * self.itemHeight + self.itemHeight/2

              local lvLb=GetTTFLabel(index,G_t5)
              lvLb:setAnchorPoint(ccp(0.5,0.5))
              lvLb:setPosition(ccp(40+5,posY))
              cell:addChild(lvLb) 
              -- lvLb:setColor(G_ColorGreen)
              table.insert(self.childrenTab["k"..idx],lvLb)


              local produceLb=GetTTFLabel(tspeed,G_t6)
              produceLb:setAnchorPoint(ccp(0.5,0.5))
              produceLb:setPosition(ccp(150,posY))
              cell:addChild(produceLb) 
              table.insert(self.childrenTab["k"..idx],produceLb)



              local capacityLb=GetTTFLabel(tcapacity,G_t6)
              capacityLb:setAnchorPoint(ccp(0.5,0.5))
              capacityLb:setPosition(ccp(295,posY))
              cell:addChild(capacityLb) 
              table.insert(self.childrenTab["k"..idx],capacityLb)


              local unlockLb=GetTTFLabelWrap(unlock,G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
              unlockLb:setAnchorPoint(ccp(0.5,0.5))
              unlockLb:setPosition(ccp(500,posY))
              cell:addChild(unlockLb) 
              table.insert(self.childrenTab["k"..idx],unlockLb)

              local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
              lineSp:setScale(600/lineSp:getContentSize().width)
              lineSp:setPosition(ccp(320,posIndex * self.itemHeight))
              cell:addChild(lineSp)
              table.insert(self.childrenTab["k"..idx],lineSp)

              posIndex = posIndex + 1
          end

      end

   end
end

function commanderCenterDialog:tick()
      local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)
      --从任务面板跳转过来之前任务完成所需要的等级(self.taskFinishNeedLv)，达到所需等级后面板直接关闭
      if self.isShowPoint == true and self.taskFinishNeedLv and bvo.level >= self.taskFinishNeedLv then
        self:close()
        do return end
      end
      -- local bcfg=buildingCfg[bvo.type]
      if self.selectedTabIndex==0 then
            self.upgradeDialog:tick()
      else --"说明页签"
          
      end
end

function commanderCenterDialog:resetBtn(exBg)
    
    local bvo=buildingVoApi:getBuildiingVoByBId(self.bid)

            --拆除按钮
            local function chaiHandler()
                 PlayEffect(audioCfg.mouseClick)
                 local function chai()
                     buildingVoApi:removeBuild(self.bid)
                     self:close()
                 end
                 local smallD=smallDialog:new()
                 smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),chai,getlocal("dialog_title_prompt"),getlocal("BuildBoard_remove_prompt"),nil,4)
                 
            end
            local chaiItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",chaiHandler,nil,getlocal("removeBuild"),25)
            local chaiMenu=CCMenu:createWithItem(chaiItem);
            chaiMenu:setPosition(ccp(130,-80))
            chaiMenu:setTouchPriority(-42);
            chaiMenu:setTag(self.removeBuildBtnTag)
            exBg:addChild(chaiMenu)
            self.fourBtns[1]=chaiMenu
      if bvo.type<16 then
         chaiItem:setVisible(false)
         chaiMenu:setVisible(false)
         chaiMenu:setTouchPriority(1)
     end
            --升级按钮
            local function touch1(tag,object)
                  PlayEffect(audioCfg.mouseClick)
                  if buildingVoApi:upgrade(self.bid,bvo.type) then
                        local leftTime= GetTimeStr(tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1]))
                        AddProgramTimer(exBg,ccp(exBg:getContentSize().width/2,-20),self.progressTag,self.upgradeTextTag,leftTime,"ty_28.png","ty_29.png",self.bgSpriteTag)
                        self:tick()
                  end
            end
            local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch1,nil,getlocal("upgradeBuild"),25)
            self.allCellsBtn[1]=menuItem
            if result==false then
                menuItem:setEnabled(false)
            end
            local upgradeMenu=CCMenu:createWithItem(menuItem);
            upgradeMenu:setPosition(ccp(exBg:getContentSize().width-100,-80))
            upgradeMenu:setTouchPriority(-42);
            upgradeMenu:setTag(self.upgradeBtnTag)
            exBg:addChild(upgradeMenu)
            self.fourBtns[2]=upgradeMenu
      if bvo.status==2 then
            local leftTime= GetTimeStr(tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1]))
                        AddProgramTimer(exBg,ccp(exBg:getContentSize().width/2,-20),self.progressTag,self.upgradeTextTag,leftTime,"ty_28.png","ty_29.png",self.bgSpriteTag)
      end
      
            --取消升级按钮
            local function cancleHandler()
                 PlayEffect(audioCfg.mouseClick)
                 local function cancleUpgrade()
                        if buildingVoApi:cancleUpgradeBuild(self.bid)==false then --取消失败

                        else--取消成功
                             self:tick()
                        end
                 end
                 local smallD=smallDialog:new()
                 smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancleUpgrade,getlocal("dialog_title_prompt"),getlocal("BuildBoard_cancel_prompt"),nil,4)
                 
            end
            local cancleItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",cancleHandler,nil,getlocal("cancelBuild"),25)
            local cancleMenu=CCMenu:createWithItem(cancleItem);
            cancleMenu:setPosition(ccp(130,-80))
            cancleMenu:setTouchPriority(-42);
            cancleMenu:setTag(self.cancleUpgradeTag)
            exBg:addChild(cancleMenu)
            self.fourBtns[3]=cancleMenu
            --加速升级按钮
             local function superHandler()
                 PlayEffect(audioCfg.mouseClick)
                 local function superUpgrade()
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
                      if buildingVoApi:superUpgradeBuild(self.bid,cost,discount) then --加速成功
                         
                          self:tick()
                      end
                 end
                 local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
                 if bsv==nil then
                     return
                 end
                 local leftTime=base.serverTime-bsv.st-tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1])
                 if leftTime<0 then
                        local needGemsNum=TimeToGems(-leftTime)
                        local needGems=getlocal("speedUp",{needGemsNum})
                     if needGemsNum>playerVoApi:getGems() then --金币不足
                        GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),5,needGemsNum)
                     else
                        local addContent
                        local vo =activityVoApi:getActivityVo("speedupdisc")
                        if vo and activityVoApi:isStart(vo) then
                            local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                            if open and vo.speedup and vo.speedup["building"] then
                              local speedCfg = vo.speedup["building"]
                              addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                            end
                        end
                        if addContent then
                            smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),needGems,addContent,nil,4)
                        else
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),needGems,nil,4)
                        end
                     end
                 end

            end
            local superItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",superHandler,nil,getlocal("accelerateBuild"),25)
            local superMenu=CCMenu:createWithItem(superItem);
            superMenu:setPosition(ccp(exBg:getContentSize().width-100,-80))
            superMenu:setTouchPriority(-42);
            superMenu:setTag(self.superUpgradeTag)
            exBg:addChild(superMenu)
            self.fourBtns[4]=superMenu

            self:tick()
end

function commanderCenterDialog:dispose()
    self.upgradeDialog:dispose()
    self.expandHeight=820
    self.requires=nil
    self.allCellsBtn=nil
    self.fourBtns=nil
    self.upgradeDialog=nil
    self.isShowPoint=nil
    self.taskFinishNeedLv=nil
    self.itemHeight = nil
    self.titleHeight = nil
    self.lvTip=nil
    self.produceTip=nil
    self.capacityTip=nil
    self.unlockTip=nil
    self.itemNum = nil
    self.childrenTab=nil
end












