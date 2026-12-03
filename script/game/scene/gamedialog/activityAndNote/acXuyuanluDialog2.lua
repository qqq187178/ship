acXuyuanluDialog2 = commonDialog:new()

function acXuyuanluDialog2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    return nc;
end

function acXuyuanluDialog2:initTableView()
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.zysc then
    --         acZyscVoApi:updata(sData.data.zysc)
    --         self:initShenHe()
            self:initTitle()
    --     end
    -- end
    -- socketHelper:zysc_refresh(realSwitchSubTab)
end

function acXuyuanluDialog2:initTitle()
    self.TodayNum = acXuyuanluVoApi:getGoldTimesToday()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 180
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-80))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acXuyuanluVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,120),getlocal("activity_xuyuanlu_goldContent"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local times = acXuyuanluVoApi:getGoldTimesCfg()
        tabStr = {"\n",getlocal("activity_xuyuanlu_goldTip3"),"\n",getlocal("activity_xuyuanlu_goldTip2",{times[1]}),"\n",getlocal("activity_xuyuanlu_goldTip1",{acXuyuanluVoApi:getMaxGoldWishTimes()}),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

    local sy=G_VisibleSizeHeight-260
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/ac_xuyuanlu2_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth*0.5, sy)
    self.bgLayer:addChild(bg)

    self.canWishNumLb = GetTTFLabelWrap(getlocal("activity_xuyuanlu_todayNum",{}),G_getLS(25,20),CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.canWishNumLb:setAnchorPoint(ccp(0.5,1))
    self.canWishNumLb:setPosition(G_VisibleSizeWidth*0.5,sy-10)
    self.bgLayer:addChild(self.canWishNumLb)

    self:xxx(sy)
    self:updateUI()
end

function acXuyuanluDialog2:xxx(sy)
    local scale = 1.2

    self.stoveSp=CCSprite:createWithSpriteFrameName("ac_xuyuanlu2.png")
    self.stoveSp:setAnchorPoint(ccp(0.5,0.5))
    self.stoveSp:setPosition(self.bgLayer:getContentSize().width/2,sy-320)
    self.bgLayer:addChild(self.stoveSp)

    local btnX = self.bgLayer:getContentSize().width-120
    local btnY = 80

    local function history( ... )
        PlayEffect(audioCfg.mouseClick)
        acXuyuanluHistory:create(self.layerNum+1)
    end

    local historyBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",history,11,getlocal("activity_xuyuanlu_goldHistoryBtn"),25)
    local historyMenu = CCMenu:createWithItem(historyBtn);
    historyMenu:setPosition(ccp(btnX-180,btnY))
    historyMenu:setTouchPriority(-(self.layerNum-1)*20-4);
    self.bgLayer:addChild(historyMenu,3)

    local function wishHandler( ... )
        PlayEffect(audioCfg.mouseClick)
        local goldCost = acXuyuanluVoApi:getGoldCost()
        if acXuyuanluVoApi:getGoldHadWishTimes()>=acXuyuanluVoApi:getMaxGoldWishTimes() then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_xuyuanlu_tenOver",{acXuyuanluVoApi:getMaxGoldWishTimes()}),28) 
            do return end
        elseif acXuyuanluVoApi:getTodayLeftGoldWishNum()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_xuyuanlu_todayNil"),28) 
            do return end
        elseif playerVoApi:getGems() < goldCost then
            GemsNotEnoughDialog(nil,nil,goldCost-playerVoApi:getGems(),self.layerNum+1,goldCost)
            do return end
        end

        local function wishCallback(fn,data)


            
            local ret,sData = base:checkServerData(data)
            if ret==true then

                if sData.data.xuyuanlu.history then
                    acXuyuanluVoApi:setGoldHistory(sData.data.xuyuanlu.history)
                end
                if sData.data.xuyuanlu.rewardGems then

                    if acXuyuanluVoApi:checkIsChat()==true and  (sData.data.xuyuanlu.rewardGems-goldCost)/goldCost>=acXuyuanluVoApi:getSpeakVate() then
                        local message={key="activity_tankjianianhua_rewardChatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),sData.data.xuyuanlu.rewardGems}}
                        chatVoApi:sendSystemMessage(message)
                    end

                    acXuyuanluVoApi:addGoldHadWishTimes()

                    if acXuyuanluVoApi:getGoldHadWishTimes()>=acXuyuanluVoApi:getMaxGoldWishTimes() then
                        local message={key="activity_tankjianianhua_GoldChatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),acXuyuanluVoApi:getMaxGoldWishTimes()}}
                        chatVoApi:sendSystemMessage(message)
                    end
                    
                    playerVoApi:setGems(playerVoApi:getGems()+sData.data.xuyuanlu.rewardGems-goldCost)
                    acXuyuanluVoApi:updateShow()

                    self.wishBtn:setEnabled(false)
                    historyBtn:setEnabled(false)

                    
                    if self.goldIcon then
                        self.goldIcon:removeFromParentAndCleanup(true)
                        self.goldIcon = nil 
                    end
                    local function endHandler()
                        if self.tankBoomSp then
                            self.tankBoomSp:removeFromParentAndCleanup(true)
                            self.tankBoomSp = nil 
                        end


                        if self then
                            self:updateUI()

                            if self.goldIcon then
                                self.goldIcon:removeFromParentAndCleanup(true)
                                self.goldIcon = nil 
                            end
                            local function goldClick()
                                if self.goldIcon then
                                    self.goldIcon:removeFromParentAndCleanup(true)
                                    self.goldIcon = nil 
                                end
                                
                                self.wishBtn:setEnabled(true)
                                historyBtn:setEnabled(true)

                                local str =getlocal("activity_xuyuanlu_wishReward",{sData.data.xuyuanlu.rewardGems})
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28) 
                            end
                            self.goldIcon = LuaCCSprite:createWithSpriteFrameName("GoldImage.png",goldClick)
                            self.goldIcon:setAnchorPoint(ccp(0.5,0.5))
                            self.goldIcon:setTouchPriority(-(self.layerNum-1)*20-5)
                            self.goldIcon:setPosition(self.stoveSp:getContentSize().width/2,self.stoveSp:getContentSize().height-30)
                            self.stoveSp:addChild(self.goldIcon,10)

                            local function showIconAction()
                                local mvTo=CCMoveTo:create(0.5,ccp(self.stoveSp:getContentSize().width/2,self.stoveSp:getContentSize().height))
                                local mvBack=CCMoveTo:create(0.5,ccp(self.stoveSp:getContentSize().width/2,self.stoveSp:getContentSize().height-30))
                                local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
                                self.goldIcon:runAction(CCRepeatForever:create(seq))
                            end
                            local fadeIn=CCFadeIn:create(0.3)
                            --arrow:setOpacity(0)
                            local ffunc=CCCallFuncN:create(showIconAction)
                            local fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
                            self.goldIcon:runAction(fseq)

                        end
                    end
                    local callFunc=CCCallFunc:create(endHandler)
                    local delay=CCDelayTime:create(1.33)
                    local acArr=CCArray:create()
                    acArr:addObject(delay)
                    acArr:addObject(callFunc)
                    local seq=CCSequence:create(acArr)
                    sceneGame:runAction(seq)

                    local tankBoomFrameName = "ac_xuyuanlu2_eff1.png"
                    local tankBoomSp = CCSprite:createWithSpriteFrameName(tankBoomFrameName)
                    tankBoomSp:setScale(2)

                    local blendFunc = ccBlendFunc:new()
                    blendFunc.src = GL_ONE
                    blendFunc.dst = GL_ONE
                    tankBoomSp:setBlendFunc(blendFunc)
                    local fireArr = CCArray:create()
                    for kk = 1, 19 do
                        local nameStr = "ac_xuyuanlu2_eff"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        if frame then
                            fireArr:addObject(frame)
                        end
                    end
                    local animation = CCAnimation:createWithSpriteFrames(fireArr)
                    animation:setDelayPerUnit(0.07)
                    local animate = CCAnimate:create(animation)
                    tankBoomSp:setAnchorPoint(ccp(0.5,0.5))
                    tankBoomSp:setPosition(self.stoveSp:getPositionX(),self.stoveSp:getPositionY()+self.stoveSp:getContentSize().height*0.5-30)
                    self.tankBoomSp=tankBoomSp
                    self.bgLayer:addChild(tankBoomSp,2)
                    local acArr = CCArray:create()
                    acArr:addObject(animate)
                    local seq = CCSequence:create(acArr)
                    tankBoomSp:runAction(seq)
                end
            end
        end

        socketHelper:activityXuyuanluGoldWish(wishCallback)
      

    end

    self.wishBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",wishHandler,11,getlocal("activity_xuyuanlu_wishing"),25)
    local wishMenu = CCMenu:createWithItem(self.wishBtn);
    wishMenu:setPosition(ccp(btnX,btnY))
    wishMenu:setTouchPriority(-(self.layerNum-1)*20-4);
    self.bgLayer:addChild(wishMenu,3)

    self.goldCostLb = GetTTFLabel("",25)
    self.goldCostLb:setAnchorPoint(ccp(1,0.5))
    self.goldCostLb:setPosition(btnX,btnY+60)
    self.bgLayer:addChild(self.goldCostLb)

    self.goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    self.goldSp:setAnchorPoint(ccp(0,0.5))
    self.goldSp:setPosition(btnX+10,btnY+60)
    self.bgLayer:addChild(self.goldSp)

    local lbPosH = btnY+40
    self.wishGetLb=GetTTFLabelWrap(getlocal("activity_xuyuanlu_wishCenGet"),G_getLS(25,20),CCSizeMake(self.bgLayer:getContentSize().width-300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.wishGetLb:setAnchorPoint(ccp(0,0))
    self.wishGetLb:setPosition(40,lbPosH)
    self.bgLayer:addChild(self.wishGetLb)

    self.canGetGoldLb = GetTTFLabel("",35)
    self.canGetGoldLb:setAnchorPoint(ccp(0,0.5))
    self.canGetGoldLb:setPosition(40,btnY)
    self.bgLayer:addChild(self.canGetGoldLb)
    self.canGetGoldLb:setColor(G_ColorYellow)

    self.goldSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.goldSp1:setAnchorPoint(ccp(0,0.5))
    self.goldSp1:setScale(1.5)
    self.goldSp1:setPosition(40+self.canGetGoldLb:getContentSize().width+10,btnY)
    self.bgLayer:addChild(self.goldSp1)
end

function acXuyuanluDialog2:updateUI()
    if self.canWishNumLb then
      local canWish= acXuyuanluVoApi:getTodayLeftGoldWishNum()
      if canWish and canWish>=0 then
        self.canWishNumLb:setString(getlocal("activity_xuyuanlu_todayNum",{canWish}))
      end
      self:updateGold()
    end
end


function acXuyuanluDialog2:updateGold()

  if self.goldCostLb then
    local goldCost = acXuyuanluVoApi:getGoldCost()
    self.goldCostLb:setString(tostring(goldCost))
    if playerVoApi:getGems() < goldCost then
      self.goldCostLb:setColor(G_ColorRed)
    else
      self.goldCostLb:setColor(G_ColorYellow)
    end

  end
  if self.canGetGoldLb and self.goldSp1 then
    local getgold1,getgold2 = acXuyuanluVoApi:getCanGetGoldNum()
    self.canGetGoldLb:setString(getgold2)
    self.goldSp1:setPosition(40+self.canGetGoldLb:getContentSize().width+10,80)
  end
    if acXuyuanluVoApi:getGoldHadWishTimes()>=acXuyuanluVoApi:getMaxGoldWishTimes() then
        if self.goldCostLb then
            self.goldCostLb:setVisible(false)
        end
        if self.canGetGoldLb then
            self.canGetGoldLb:setVisible(false)
        end
        if self.goldSp1 then
            self.goldSp1:setVisible(false)
        end
        if self.goldSp then
            self.goldSp:setVisible(false)
        end
        if self.wishGetLb then
            self.wishGetLb:setVisible(false)
        end
    else
       if self.goldCostLb then
            self.goldCostLb:setVisible(true)
        end
        if self.canGetGoldLb then
            self.canGetGoldLb:setVisible(true)
        end
        if self.goldSp1 then
            self.goldSp1:setVisible(true)
        end
        if self.goldSp then
            self.goldSp:setVisible(true)
        end
        if self.wishGetLb then
            self.wishGetLb:setVisible(true)
        end
    end
end

function acXuyuanluDialog2:tick()
  local todayNum = acXuyuanluVoApi:getGoldTimesToday()
  if todayNum ~= self.TodayNum then
    self:updateUI()
    self.TodayNum = todayNum
  end
end

function acXuyuanluDialog2:dispose()
    self.TodayNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

