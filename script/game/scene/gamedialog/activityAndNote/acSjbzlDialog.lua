acSjbzlDialog=commonDialog:new()

function acSjbzlDialog:new()
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.acTab1=nil
  self.acTab2=nil
  self.acTab3=nil
  self.acTab4=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.layerTab3=nil
  self.layerTab4=nil
  self.tabDisplayType="worldCup22"
     
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")

  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon2.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon3.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon4.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon5.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon6.plist")

  G_ap("public/acryml",1)
  G_ap("public/acWorldCup22/board")
  G_ap("public/acWorldCup22/acSjbzl")
  return nc
end

function acSjbzlDialog:resetTab()
  local index=0
    for k,v in pairs(self.allTabs) do
          local  tabBtnItem=v
          if index==0 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2-20,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)
          elseif index==1 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2-75+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)
          elseif index==2 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2-130+tabBtnItem:getContentSize().width*2,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)
          elseif index==3 then
              tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2-185+tabBtnItem:getContentSize().width*3,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)
          end

          if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
          end
          index=index+1
    end
    self.selectedTabIndex = 0

    self:tabClick(0,false)
end

function acSjbzlDialog:initTopContent()
  if self.panelLineBg then
      self.panelLineBg:setVisible(false)
  end
  
  local vo=acSjbzlVoApi:getAcVo()
  if not vo then
    do return end
  end
  local cfg=vo.acCfg
  G_addSp_noPlist(self.bgLayer,"public/acWorldCup22/worldCup_bkg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
  if self.closeBtn then
      self.closeBtn:setVisible(false)
  end
  if self.closeBtnItem then
      self.closeBtnItem:setEnabled(false)
  end

  local function close()
      PlayEffect(audioCfg.mouseClick,self.resetVolume)    
      return self:close()
  end
  local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-25,G_SH-10), "", "worldCup_close2.png", "worldCup_close2.png", close, {anchorCcp=ccp(1, 1), childNum=1, touchNum=4})
  self.closeBtnItem = btnClose
  self.closeBtn = btnMenu
  G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-120),"acSjbzl_banner.png",{anchorCcp=ccp(0.5,1),childNum=0})
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local backSprite=LuaCCSprite:createWithFileName("public/ac_ryml_bkg.jpg",function ( ... )end)
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  backSprite:setAnchorPoint(ccp(0.5,1))
  backSprite:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-130)
  self.bgLayer:addChild(backSprite)
  backSprite:setTag(111)
  backSprite:setTouchPriority(-(self.layerNum-1)*20-5)
  backSprite:setOpacity(0)

  local bkgW=backSprite:getContentSize().width
  local bkgH=backSprite:getContentSize().height

  local enerySp1=CCSprite:createWithSpriteFrameName("ac_ryml_flag1.png")
  enerySp1:setAnchorPoint(ccp(0,0))
  enerySp1:setPosition(10,10)
  backSprite:addChild(enerySp1)
  self.enerySp1=enerySp1

  local leftLb = GetTTFLabelWrap(getlocal("ac_ryml_lb13"), G_getLS(22,16), CCSizeMake(enerySp1:getContentSize().width-10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
  leftLb:setAnchorPoint(ccp(0.5, 0.5))
  -- leftLb:setColor(ccc3(205,201,198))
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
  local timeLb=GetTTFLabel(getlocal("ac_ryml_lb7",{timeStr}),G_getLS(18,18))
  timeLb:setAnchorPoint(ccp(0,0))
  timeLb:setPosition(120, 100)
  backSprite:addChild(timeLb)

  local eneryLb = GetTTFLabelWrap("",G_getLS(18,18),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
  eneryLb:setAnchorPoint(ccp(0,0.5))
  -- eneryLb:setColor(ccc3(101,227,254))
  eneryLb:setPosition(ccp(120, 70))
  backSprite:addChild(eneryLb)
  self.eneryLb=eneryLb

  AddProgramTimer(backSprite, ccp(280,30), 101, 102, "", "acSjbzl_barBg.png", "acSjbzl_bar.png", 103)
  local timerSprite = tolua.cast(backSprite:getChildByTag(101), "CCProgressTimer")
  local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
  local timerSpriteBg = tolua.cast(backSprite:getChildByTag(103), "CCProgressTimer")
  self.timerSprite=timerSprite

  local function callFun()
      self:update(true)
  end
  local function lockFun()
    require("luascript/script/game/scene/gamedialog/activityAndNote/acSjbzlUnlockDialog")
      local td = acSjbzlUnLockDialog:new(callFun)
      td:init(self.layerNum+1)
  end
  local lockBtn=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",lockFun,2,getlocal("ac_ryml_lb8"),G_getLS(25,22))
  lockBtn:setAnchorPoint(ccp(1,0))
  local lockMenu=CCMenu:createWithItem(lockBtn)
  lockMenu:setPosition(backSprite:getContentSize().width-20,15)
  lockMenu:setTouchPriority(-(self.layerNum-1)*20-6);
  backSprite:addChild(lockMenu)
  self.lockBtn=lockMenu

  local lockBtn2=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",lockFun,2,getlocal("ac_ryml_lb22"),G_getLS(25,22))
  lockBtn2:setAnchorPoint(ccp(1,0))
  local lockMenu2=CCMenu:createWithItem(lockBtn2)
  lockMenu2:setPosition(backSprite:getContentSize().width-20,15)
  lockMenu2:setTouchPriority(-(self.layerNum-1)*20-6);
  backSprite:addChild(lockMenu2)
  self.lockBtn2=lockMenu2

  local function buyFun()
      -- local function callFun()
      --     self:updateUI()
      --     -- self.tv:reloadData()
      -- end
      -- local td = acSjbzlBuyDialog:new()
      -- td:init(self.layerNum+1,callFun)
      if self.selectedTabIndex ~= 2 then
        self.oldSelectedTabIndex=self.selectedTabIndex
        self:tabClickColor(2)
        self:tabClick(2,false)
      end
  end
  local buyBtn=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyFun,2,getlocal("ac_ryml_lb9"),G_getLS(25,22))
  buyBtn:setAnchorPoint(ccp(1,0))
  local buyMenu=CCMenu:createWithItem(buyBtn)
  buyMenu:setPosition(backSprite:getContentSize().width-20,15)
  buyMenu:setTouchPriority(-(self.layerNum-1)*20-6);
  backSprite:addChild(buyMenu)
  self.buyBtn=buyMenu

  local function touch(tag,object)
      local sd=smallDialog:new()
      local tabStr={"\n",getlocal("ac_ryml_info4"),"\n",getlocal("ac_ryml_info3"),"\n",getlocal("ac_ryml_info2"),"\n",getlocal("ac_ryml_info1")}
      local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
      sceneGame:addChild(dialogLayer,self.layerNum+1)
      dialogLayer:setPosition(ccp(0,0))
      
  end
  local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-7)
  menuDesc:setPosition(ccp(bkgW - 50, bkgH - 30))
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
      require "luascript/script/game/scene/gamedialog/activityAndNote/acSjbzlRewardViewSDialog"
      local sd=acSjbzlRewardViewSDialog:new()
      local dialog= sd:init(self.layerNum+1,rewardDialogCb)
  end
  local rewardBtn=GetButtonItem("acSjbzl_reward.png","acSjbzl_reward.png","acSjbzl_reward.png",rewardCallback)
  local rewardMenu = CCMenu:createWithItem(rewardBtn)
  rewardMenu:setPosition(bkgW - 120, bkgH - 30)
  rewardMenu:setTouchPriority(-(self.layerNum-1)*20-7)
  backSprite:addChild(rewardMenu)

end
function acSjbzlDialog:tabClick(idx,isEffect)
    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sjbzl then
          acSjbzlVoApi:updateData(sData.data.sjbzl) 
          print(self.bgLayer==nil)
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
              self.acTab1=acSjbzlTab1:new(backSprite)
            elseif idx == 1 then
              self.acTab2=acSjbzlTab2:new(backSprite)
            elseif idx == 2 then
              self.acTab3=acSjbzlTab3:new(backSprite)
            elseif idx == 3 then
              self.acTab4=acSjbzlTab4:new(backSprite)
            end
            self["layerTab"..tabIndex]=self["acTab"..tabIndex]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIndex])
            isNewAdd = true
          end
          for i=1,4 do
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
    socketHelper:sjbzl_refresh(realSwitchSubTab)
end

function acSjbzlDialog:show()
    local function callBack()
        if self and self.isCloseing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setHide()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setHide()
                elseif sceneController.curIndex==2 then
                    worldScene:setHide()
                elseif sceneController.curIndex==3 then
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

function acSjbzlDialog:update(updateCurTb)
    local curLevel,curMaxNum=acSjbzlVoApi:getLevel()
    local cur,max = acSjbzlVoApi:getCurNums()
    self.eneryLb:setString(getlocal("ac_ryml_lb1",{math.min(cur,max),max}))
    self.enerySp1:setVisible(true)
    self.enerySp2:setVisible(false)
    self.levelLb:setString(curLevel)
    self.levelLb:setPositionX(self.enerySp1:getPositionX()+self.enerySp1:getContentSize().width*0.5)

    if acSjbzlVoApi:getLockState()==3  then
        self.buyBtn:setPositionX(G_VisibleSizeWidth-10)
        self.lockBtn:setPositionX(9999)
        self.lockBtn2:setPositionX(9999)

        self.enerySp1:setVisible(false)
        self.enerySp2:setVisible(true)
    elseif acSjbzlVoApi:getLockState()==0 then
        self.buyBtn:setPositionX(9999)
        self.lockBtn:setPositionX(G_VisibleSizeWidth-10)
        self.lockBtn2:setPositionX(9999)
    elseif acSjbzlVoApi:getLockState()==1 or acSjbzlVoApi:getLockState()==2 then
        self.buyBtn:setPositionX(9999)
        self.lockBtn:setPositionX(9999)
        self.lockBtn2:setPositionX(G_VisibleSizeWidth-10)
    end
    local vo=acSjbzlVoApi:getAcVo()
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
      elseif self.selectedTabIndex == 2 then
        if self.acTab3 and self.acTab3.updateUI then
          self.acTab3:updateUI()
        end
      else
        if self.acTab4 and self.acTab4.updateUI then
          self.acTab4:updateUI()
        end
      end
    end
end

function acSjbzlDialog:initTableView()
  
    self:initTopContent()
end

function acSjbzlDialog:fastTick()
    -- if self.acTab1 and self.acTab1.fastTick then
    --     self.acTab1:fastTick()
    -- end
end

function acSjbzlDialog:tick()
  local vo=acSjbzlVoApi:getAcVo()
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
function acSjbzlDialog:dispose()
  self.acTab1=nil
  self.acTab2=nil
  self.acTab3=nil
  self.acTab4=nil
  self.layerTab1=nil
  self.layerTab2=nil
  self.layerTab3=nil
  self.layerTab4=nil
  G_rp("public/acryml")
  G_rp("public/acWorldCup22/acSjbzl")
  G_rp("public/acWorldCup22/board")
end
