-- 王者之争 王者之证（战令）
kingBattleOrderDialog=commonDialog:new()

function kingBattleOrderDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.acTab1=nil
    nc.acTab2=nil
    nc.acTab3=nil
    nc.acTab4=nil
    nc.acTab5=nil
    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil
    nc.layerTab5=nil
    nc.titleSize = 22

    G_ap("public/acryml",1)
    G_ap("public/acWorldCup22/acSjbzl")
    G_ap("public/heroMinister",1)
    return nc
end

function kingBattleOrderDialog:dispose()

    base:removeFromNeedRefresh(self)
    
    if self.bgLayer ~= nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/acryml")
    G_rp("public/acWorldCup22/acSjbzl")
    G_rp("public/heroMinister",1)
end

function kingBattleOrderDialog:resetTab()
    local index=0
    local posXTb = G_getIconSequencePosx(2,(G_SW-10)/5,G_SW/2,5)
    for k,v in pairs(self.allTabs) do
        v:setScale(0.9)
        v:setPosition(posXTb[k],self.bgSize.height-v:getContentSize().height/2-80)
        if index==self.selectedTabIndex then
           v:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    self:initTopContent()

    base:addNeedRefresh(self)
end

function kingBattleOrderDialog:initTopContent()
    local vo = kingBattleVoApi:getAcVo()
    local cfg=vo.acCfg
    
    local backSprite=LuaCCSprite:createWithFileName("public/ac_ryml_bkg.jpg",function ( ... )end)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-130)
    backSprite:setTag(111)
    backSprite:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(backSprite)
    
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

    local st,et = kingBattleVoApi:getOrderActiveTime()
    local timeStr=getlocal("ac_ryml_lb7",{GetTimeStrWithMinUnit(et-base.serverTime)})
    if kingBattleVoApi:getStatus() == 3 then
        timeStr = getlocal("acOver")
    end
    local timeLb=GetTTFLabel(timeStr,G_getLS(18,18))
    timeLb:setAnchorPoint(ccp(0,0))
    timeLb:setPosition(120, 100)
    backSprite:addChild(timeLb)

    local eneryLb = GetTTFLabelWrap("",G_getLS(18,18),CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    eneryLb:setAnchorPoint(ccp(0,0.5))
    -- eneryLb:setColor(ccc3(101,227,254))
    eneryLb:setPosition(ccp(120, 70))
    backSprite:addChild(eneryLb)
    self.eneryLb=eneryLb

    AddProgramTimer(backSprite, ccp(280,30), 101, 102, "", "newUI_proBkg.png", "newUI_pro.png", 103)
    local timerSprite = tolua.cast(backSprite:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(backSprite:getChildByTag(103), "CCProgressTimer")
    self.timerSprite=timerSprite

    local function callFun()
        self:update(true)
    end
    local function lockFun()
        if G_checkClickEnable()==false then
            do return end 
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if kingBattleVoApi:getStatus() == 3 then
            G_showTipsDialog(getlocal("kingBattle_orderPrompt1"))
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
        require("luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderUnLockDialog")
        local td = kingBattleOrderUnLockDialog:new(callFun)
        td:init(self.layerNum+1)
    end
    local lockBtn=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",lockFun,2,getlocal("ac_ryml_lb8"),G_getLS(20,16))
    lockBtn:setAnchorPoint(ccp(1,0))
    local lockMenu=CCMenu:createWithItem(lockBtn)
    lockMenu:setPosition(backSprite:getContentSize().width-20,15)
    lockMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    backSprite:addChild(lockMenu)
    self.lockBtn=lockMenu

    local lockBtn2=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",lockFun,2,getlocal("ac_ryml_lb22"),G_getLS(20,16))
    lockBtn2:setAnchorPoint(ccp(1,0))
    local lockMenu2=CCMenu:createWithItem(lockBtn2)
    lockMenu2:setPosition(backSprite:getContentSize().width-20,15)
    lockMenu2:setTouchPriority(-(self.layerNum-1)*20-6);
    backSprite:addChild(lockMenu2)
    self.lockBtn2=lockMenu2

    local function buyFun()
        if G_checkClickEnable()==false then
            do return end 
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectedTabIndex ~= 2 then
          self.oldSelectedTabIndex=self.selectedTabIndex
          self:tabClickColor(2)
          self:tabClick(2,false)
        end
    end
    local buyBtn=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyFun,2,getlocal("ac_ryml_lb9"),G_getLS(22,18))
    buyBtn:setAnchorPoint(ccp(1,0))
    local buyMenu=CCMenu:createWithItem(buyBtn)
    buyMenu:setPosition(backSprite:getContentSize().width-20,15)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-6);
    backSprite:addChild(buyMenu)
    self.buyBtn=buyMenu

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do return end 
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("kingBattle_orderInfo4"),"\n",getlocal("kingBattle_orderInfo3"),"\n",getlocal("kingBattle_orderInfo2"),"\n",getlocal("kingBattle_orderInfo1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(22,18))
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
        if G_checkClickEnable()==false then
            do return end 
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rewardDialogCb()
            lockFun()
        end
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderRewardViewSDialog"
        local sd=kingBattleOrderRewardViewSDialog:new()
        local dialog= sd:init(self.layerNum+1,rewardDialogCb)
    end
    local rewardBtn=GetButtonItem6("newUI_box.png",rewardCallback)
    rewardBtn:setScale(1.1)
    local rewardMenu = CCMenu:createWithItem(rewardBtn)
    rewardMenu:setPosition(bkgW - 120, bkgH - 30)
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    backSprite:addChild(rewardMenu)
end

function kingBattleOrderDialog:initTableView()
end
function kingBattleOrderDialog:tabClick(idx,isEffect)

    if idx ~= 0 and kingBattleVoApi:getStatus() == 3 then
        G_showTipsDialog(getlocal("kingBattle_orderPrompt1"))
        self:tabClickColor(self.oldSelectedTabIndex)
        do return end
    end

    if(isEffect)then
      PlayEffect(audioCfg.mouseClick)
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
    local backSprite = tolua.cast(self.bgLayer:getChildByTag(111),"LuaCCSprite")
    if tabIndex == 5 then
      backSprite:setVisible(false)
    else
      backSprite:setVisible(true)
    end
    if self["acTab"..tabIndex] == nil then
      if idx == 0 then
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderDialogTab1"
        self.acTab1=kingBattleOrderDialogTab1:new(backSprite)
      elseif idx == 1 then
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderDialogTab2"
        self.acTab2=kingBattleOrderDialogTab2:new(backSprite)
      elseif idx == 2 then
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderDialogTab3"
        self.acTab3=kingBattleOrderDialogTab3:new(backSprite)
      elseif idx == 3 then
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderDialogTab4"
        self.acTab4=kingBattleOrderDialogTab4:new(backSprite)
      elseif idx == 4 then
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderDialogTab5"
        self.acTab5=kingBattleOrderDialogTab5:new(backSprite)
      end
      self["layerTab"..tabIndex]=self["acTab"..tabIndex]:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabIndex])
      isNewAdd = true
    end
    for i=1,5 do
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

function kingBattleOrderDialog:update(updateCurTb)
    local curLevel,curMaxNum=kingBattleVoApi:getLevel()
    local cur,max = kingBattleVoApi:getCurNums()
    self.eneryLb:setString(getlocal("ac_ryml_lb1",{math.min(cur,max),max}))
    self.enerySp1:setVisible(true)
    self.enerySp2:setVisible(false)
    self.levelLb:setString(curLevel)
    self.levelLb:setPositionX(self.enerySp1:getPositionX()+self.enerySp1:getContentSize().width*0.5)

    if kingBattleVoApi:getLockState()==3  then
        self.buyBtn:setPositionX(G_VisibleSizeWidth-10)
        self.lockBtn:setPositionX(9999)
        self.lockBtn2:setPositionX(9999)

        self.enerySp1:setVisible(false)
        self.enerySp2:setVisible(true)
    elseif kingBattleVoApi:getLockState()==0 then
        self.buyBtn:setPositionX(9999)
        self.lockBtn:setPositionX(G_VisibleSizeWidth-10)
        self.lockBtn2:setPositionX(9999)
    elseif kingBattleVoApi:getLockState()==1 or kingBattleVoApi:getLockState()==2 then
        self.buyBtn:setPositionX(9999)
        self.lockBtn:setPositionX(9999)
        self.lockBtn2:setPositionX(G_VisibleSizeWidth-10)
    end
    local vo=kingBattleVoApi:getAcVo()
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

function kingBattleOrderDialog:fastTick()
    -- if self.acTab1 and self.acTab1.fastTick then
    --     self.acTab1:fastTick()
    -- end
end

function kingBattleOrderDialog:tick()
    if self.acTab1 and self.acTab1.tick and self.selectedTabIndex == 0 then
        self.acTab1:tick()
    end
end
