acRymlDialog=commonDialog:new()

function acRymlDialog:new()
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.acTab1=nil
  self.acTab2=nil
  self.acTab3=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.layerTab3=nil
        
  G_ap("public/acryml",1)
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")

  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon2.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon3.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon4.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon5.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon6.plist")
    
  return nc
end

function acRymlDialog:resetTab()
  local index=0
    for k,v in pairs(self.allTabs) do
          local  tabBtnItem=v
          if index==0 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          elseif index==1 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          elseif index==2 then
              tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          end

          if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
          end
          index=index+1
    end
    self.selectedTabIndex = 0
end

function acRymlDialog:initTableView()
  if self.panelLineBg then
      self.panelLineBg:setVisible(false)
  end
  local vo=acRymlVoApi:getAcVo()
  local cfg=vo.acCfg
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprite=LuaCCSprite:createWithFileName("public/ac_ryml_bkg.jpg",function ( ... )end)
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprite:setAnchorPoint(ccp(0.5,1))
  backSprite:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
  self.bgLayer:addChild(backSprite)
  backSprite:setTag(111)
  backSprite:setTouchPriority(-(self.layerNum-1)*20-5)

  local bkgW=backSprite:getContentSize().width
  local bkgH=backSprite:getContentSize().height

  local enerySp1=CCSprite:createWithSpriteFrameName("ac_ryml_flag1.png")
  enerySp1:setAnchorPoint(ccp(0,0))
  enerySp1:setPosition(10,10)
  backSprite:addChild(enerySp1)
  self.enerySp1=enerySp1

  local leftLb = GetTTFLabelWrap(getlocal("ac_ryml_lb13"), G_getLS(22,16), CCSizeMake(enerySp1:getContentSize().width-10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
  leftLb:setAnchorPoint(ccp(0.5, 0.5))
  leftLb:setColor(ccc3(205,201,198))
  leftLb:setPosition(enerySp1:getContentSize().width*0.5,35)
  enerySp1:addChild(leftLb)

  local enerySp2=CCSprite:createWithSpriteFrameName("ac_ryml_flag2.png")
  enerySp2:setAnchorPoint(ccp(0,0))
  enerySp2:setPosition(enerySp1:getPositionX(),enerySp1:getPositionY())
  backSprite:addChild(enerySp2)
  self.enerySp2=enerySp2

  local rightLb = GetTTFLabelWrap(getlocal("ac_ryml_lb14"), G_getLS(22,16), CCSizeMake(enerySp2:getContentSize().width-10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
  rightLb:setAnchorPoint(ccp(0.5, 0.5))
  rightLb:setColor(ccc3(242,244,137))
  rightLb:setPosition(enerySp2:getContentSize().width*0.5,35)
  enerySp2:addChild(rightLb)

  local levelLb = GetBMLabel(1,G_GoldFontSrc2,20)
  levelLb:setAnchorPoint(ccp(0.5,0.5))
  levelLb:setScale(0.7)
  backSprite:addChild(levelLb)
  levelLb:setPosition(self.enerySp1:getPositionX()+self.enerySp1:getContentSize().width*0.5,89)
  self.levelLb=levelLb

  local timeStr=GetTimeStrWithMinUnit(vo.acEt-base.serverTime)
  local timeLb=GetTTFLabel(getlocal("ac_ryml_lb7",{timeStr}),G_getLS(22,18))
  timeLb:setAnchorPoint(ccp(0,0))
  timeLb:setPosition(120, 100)
  backSprite:addChild(timeLb)

  local eneryLb = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  eneryLb:setAnchorPoint(ccp(0,0.5))
  -- eneryLb:setColor(ccc3(101,227,254))
  eneryLb:setPosition(ccp(120, 70))
  backSprite:addChild(eneryLb)
  self.eneryLb=eneryLb

  AddProgramTimer(backSprite, ccp(280,30), 101, 102, "", "ac_ryml_proBkg.jpg", "ac_ryml_pro.jpg", 103)
  local timerSprite = tolua.cast(backSprite:getChildByTag(101), "CCProgressTimer")
  local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
  local timerSpriteBg = tolua.cast(backSprite:getChildByTag(103), "CCProgressTimer")
  self.timerSprite=timerSprite

  local function callFun()
      self:update(true)
  end
  local function lockFun()
      local td = acRymlUnLockDialog:new(callFun)
      td:init(self.layerNum+1)
  end
  local lockBtn=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",lockFun,2,getlocal("ac_ryml_lb8"),G_getLS(25,22))
  lockBtn:setAnchorPoint(ccp(1,0))
  lockBtn:setScale(0.8)
  local lockMenu=CCMenu:createWithItem(lockBtn)
  lockMenu:setPosition(backSprite:getContentSize().width-10,5)
  lockMenu:setTouchPriority(-(self.layerNum-1)*20-6);
  backSprite:addChild(lockMenu)
  self.lockBtn=lockMenu

  local lockBtn2=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",lockFun,2,getlocal("ac_ryml_lb22"),G_getLS(25,22))
  lockBtn2:setAnchorPoint(ccp(1,0))
  lockBtn2:setScale(0.8)
  local lockMenu2=CCMenu:createWithItem(lockBtn2)
  lockMenu2:setPosition(backSprite:getContentSize().width-10,5)
  lockMenu2:setTouchPriority(-(self.layerNum-1)*20-6);
  backSprite:addChild(lockMenu2)
  self.lockBtn2=lockMenu2

  local function buyFun()
      -- local function callFun()
      --     self:updateUI()
      --     -- self.tv:reloadData()
      -- end
      -- local td = acRymlBuyDialog:new()
      -- td:init(self.layerNum+1,callFun)
      if self.selectedTabIndex ~= 2 then
        self.oldSelectedTabIndex=self.selectedTabIndex
        self:tabClickColor(2)
        self:tabClick(2,false)
      end
  end
  local buyBtn=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",buyFun,2,getlocal("ac_ryml_lb9"),G_getLS(25,22))
  buyBtn:setAnchorPoint(ccp(1,0))
  buyBtn:setScale(0.8)
  local buyMenu=CCMenu:createWithItem(buyBtn)
  buyMenu:setPosition(backSprite:getContentSize().width-10,5)
  buyMenu:setTouchPriority(-(self.layerNum-1)*20-6);
  backSprite:addChild(buyMenu)
  self.buyBtn=buyMenu

  local function touch(tag,object)
      local sd=smallDialog:new()
      local tabStr={"\n",getlocal("ac_ryml_info3"),"\n",getlocal("ac_ryml_info2"),"\n",getlocal("ac_ryml_info1")}
      local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
      sceneGame:addChild(dialogLayer,self.layerNum+1)
      dialogLayer:setPosition(ccp(0,0))
      
  end
  local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-7)
  menuDesc:setPosition(ccp(bkgW - 50, bkgH - 45))
  backSprite:addChild(menuDesc,1)



  local function rewardCallback( ... )
      local function rewardDialogCb()
        lockFun()
      end
      if G_checkClickEnable()==false then
          do
              return
          end 
      else
          base.setWaitTime=G_getCurDeviceMillTime()
      end
      PlayEffect(audioCfg.mouseClick)
      require "luascript/script/game/scene/gamedialog/activityAndNote/acRymlRewardViewSDialog"
      local sd=acRymlRewardViewSDialog:new()
      local dialog= sd:init(self.layerNum+1,rewardDialogCb)
  end
  local rewardBtn=GetButtonItem("tacLottery_reward.png","tacLottery_reward.png","tacLottery_reward.png",rewardCallback)
  rewardBtn:setScale(0.8)
  local rewardMenu = CCMenu:createWithItem(rewardBtn)
  rewardMenu:setPosition(bkgW - 120, bkgH - 45)
  rewardMenu:setTouchPriority(-(self.layerNum-1)*20-7)
  backSprite:addChild(rewardMenu)

  self:tabClick(0,false)
end
function acRymlDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ryml then
          acRymlVoApi:updateData(sData.data.ryml) 
          if self.bgLayer==nil then
            do return end
          end
          for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
              v:setEnabled(false)
              self.selectedTabIndex=idx
            else
              v:setEnabled(true)
            end
          end
          local tabIndex = idx+1
          local isNewAdd = false
          if self["acTab"..tabIndex] == nil then
            local backSprite = tolua.cast(self.bgLayer:getChildByTag(111),"CCSprite")
            if idx == 0 then
              self.acTab1=acRymlTab1:new(backSprite)
            elseif idx == 1 then
              self.acTab2=acRymlTab2:new(backSprite)
            elseif idx == 2 then
              self.acTab3=acRymlTab3:new(backSprite)
            end
            self["layerTab"..tabIndex]=self["acTab"..tabIndex]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIndex])
            isNewAdd = true
          end
          for i=1,3 do
            if i == tabIndex then
              self["layerTab"..i]:setPosition(ccp(0,0))
              self["layerTab"..i]:setVisible(true)
              if isNewAdd == false and self["acTab"..i] and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
              end
            elseif self["layerTab"..i] then
              self["layerTab"..i]:setPosition(ccp(999333,0))
              self["layerTab"..i]:setVisible(false)
            end
          end
          self:update()
        end
    end
    socketHelper:ryml_refresh(realSwitchSubTab)
end

function acRymlDialog:show()
    local function callBack()
        if self and self.isCloseing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setHide()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setHide()
                elseif sceneController.curIndex==2 then
                    worldScene:setHide()
                end
                mainUI:setHide()
                self:getDataByType() --只有Email使用这个方法
            end
        end
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    callBack()
    self.bgLayer:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
end

function acRymlDialog:update(updateCurTb)
    local curLevel,curMaxNum=acRymlVoApi:getLevel()
    local cur,max = acRymlVoApi:getCurNums()
    self.eneryLb:setString(getlocal("ac_ryml_lb1",{math.min(cur,max),max}))
    self.enerySp1:setVisible(true)
    self.enerySp2:setVisible(false)
    self.levelLb:setString(curLevel)
    self.levelLb:setPositionX(self.enerySp1:getPositionX()+self.enerySp1:getContentSize().width*0.5)

    if acRymlVoApi:getLockState()==3  then
        self.buyBtn:setPositionX(G_VisibleSizeWidth-10)
        self.lockBtn:setPositionX(9999)
        self.lockBtn2:setPositionX(9999)

        self.enerySp1:setVisible(false)
        self.enerySp2:setVisible(true)
    elseif acRymlVoApi:getLockState()==0 then
        self.buyBtn:setPositionX(9999)
        self.lockBtn:setPositionX(G_VisibleSizeWidth-10)
        self.lockBtn2:setPositionX(9999)
    elseif acRymlVoApi:getLockState()==1 or acRymlVoApi:getLockState()==2 then
        self.buyBtn:setPositionX(9999)
        self.lockBtn:setPositionX(9999)
        self.lockBtn2:setPositionX(G_VisibleSizeWidth-10)
    end
    local vo=acRymlVoApi:getAcVo()
    self.timerSprite:setPercentage(math.min(vo.score/curMaxNum*100,100))
    
    if updateCurTb == true then
      if self.selectedTabIndex == 0 then
        if self.acTab1 and self.acTab1.updateUI then
          self.acTab1:updateUI()
        end
      elseif self.selectedTabIndex == 1 then
        if self.acTab2 and self.acTab2.updateUI then
          self.acTab2:updateUI()
        end
      else
        if self.acTab3 and self.acTab3.updateUI then
          self.acTab3:updateUI()
        end
      end
    end
end

function acRymlDialog:fastTick()
    -- if self.acTab1 and self.acTab1.fastTick then
    --     self.acTab1:fastTick()
    -- end
end

function acRymlDialog:tick()
  local vo=acRymlVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.acTab1 and self.acTab1.tick and self.selectedTabIndex == 0 then
          self.acTab1:tick()
        end
    end
end
function acRymlDialog:dispose()
  self.acTab1=nil
  self.acTab2=nil
  self.acTab3=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.layerTab3=nil
    G_rp("public/acryml")
end
