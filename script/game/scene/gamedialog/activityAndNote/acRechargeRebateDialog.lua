acRechargeRebateDialog=commonDialog:new()

function acRechargeRebateDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum

    self.height1=nil
    self.height2=nil
    self.height3=nil

    self.rewardBtn=nil
    self.cellWidth=570

    return nc
end

function acRechargeRebateDialog:initTableView()
    local vo=acRechargeRebateVoApi:getAcVo()
    local function callFun()
        if vo.version and vo.version==4 then
            self:init2()
        else
            self:init1()
        end
    end

    local function realSwitchSubTab(fn,data)
          local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.rechargeRebate then
            acRechargeRebateVoApi:updateData(sData.data.rechargeRebate)
            callFun()
        end
    end

    local vo=acRechargeRebateVoApi:getAcVo()
    if vo and vo.c and vo.c>=0 then
        socketHelper:activeRechargerebate(2, realSwitchSubTab)
    else
        callFun()
    end
end

function acRechargeRebateDialog:init2()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acChunjiepansheng.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acHappyday.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acrr2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local bigBg=CCSprite:createWithSpriteFrameName("acHappyday_bigBg.png")
    bigBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(bigBg)
    bigBg:setScaleX(G_VisibleSizeWidth/bigBg:getContentSize().width)
    bigBg:setScaleY((G_VisibleSizeHeight)/bigBg:getContentSize().height)
    bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acHappyday_Bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setScaleX(600/xxBkg:getContentSize().width)
    xxBkg:setScaleY((G_VisibleSizeHeight-16-90)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-90))
    self.bgLayer:addChild(xxBkg)

    local pointBg=LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_caidai.png",CCRect(85,26,2,2),function()end)
    pointBg:setContentSize(CCSizeMake(400,60))
    pointBg:setAnchorPoint(ccp(0.5,1))
    pointBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-100))
    self.bgLayer:addChild(pointBg)

    local awardLb=GetTTFLabel(getlocal("activity_timeLabel"),20)
    awardLb:setAnchorPoint(ccp(0.5,0.5))
    pointBg:addChild(awardLb)
    awardLb:setPosition(ccp(pointBg:getContentSize().width*0.5,pointBg:getContentSize().height*0.5+10))
    awardLb:setColor(ccc3(243,209,92))

    local acVo=acRechargeRebateVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,22)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, pointBg:getPositionY()-70))
    self.bgLayer:addChild(messageLabel)

    local leftLightSp=CCSprite:createWithSpriteFrameName("acrr2_light.png")
    leftLightSp:setAnchorPoint(ccp(0,1))
    leftLightSp:setFlipX(true)
    self.bgLayer:addChild(leftLightSp)
    leftLightSp:setPosition(ccp(20,G_VisibleSizeHeight-90))

    local rightLightSp=CCSprite:createWithSpriteFrameName("acrr2_light.png")
    rightLightSp:setAnchorPoint(ccp(1,1))
    self.bgLayer:addChild(rightLightSp)
    rightLightSp:setPosition(ccp(G_VisibleSizeWidth-20,G_VisibleSizeHeight-90))

    local bkg1=LuaCCScale9Sprite:createWithSpriteFrameName("acHappyday_listBg.png",CCRect(15, 15, 20, 20),function()end)
    bkg1:setContentSize(CCSizeMake(536,300))
    bkg1:setAnchorPoint(ccp(0.5,1))
    bkg1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-195))
    self.bgLayer:addChild(bkg1)

    local lb1=GetTTFLabel(getlocal("ac_rechargeRebate_new_lb1"),25)
    lb1:setAnchorPoint(ccp(0.5,1))
    bkg1:addChild(lb1)
    lb1:setPosition(ccp(bkg1:getContentSize().width*0.5,bkg1:getContentSize().height-20))
    lb1:setColor(ccc3(254,246,206))

    local lb2=GetTTFLabel(getlocal("activity_rechargeRebate_rebate_1"),25)
    lb2:setAnchorPoint(ccp(0,0.5))
    bkg1:addChild(lb2)
    lb2:setPosition(ccp(20,bkg1:getContentSize().height*0.5))
    lb2:setColor(ccc3(254,246,206))

    local discount=acRechargeRebateVoApi:getDiscount()*100
    local lb3 = GetBMLabel(getlocal("ac_ghost_lb3",{discount}),G_FontAlliance)
    lb3:setScale(0.8)
    lb3:setAnchorPoint(ccp(0,0.5))
    bkg1:addChild(lb3)
    lb3:setPosition(ccp(lb2:getPositionX()+lb2:getContentSize().width+5,bkg1:getContentSize().height*0.5))
    lb3:setColor(ccc3(254,246,206))

    -- local lb3=GetTTFLabel(getlocal("ac_ghost_lb3",{discount}),25)
    -- lb3:setAnchorPoint(ccp(0,0.5))
    -- bkg1:addChild(lb3)
    -- lb3:setPosition(ccp(lb2:getPositionX()+lb2:getContentSize().width+5,bkg1:getContentSize().height*0.5))
    -- lb3:setColor(ccc3(254,246,206))

    local lb4=GetTTFLabel(getlocal("activity_rechargeRebate_rebate_2"),25)
    lb4:setAnchorPoint(ccp(0,0.5))
    bkg1:addChild(lb4)
    lb4:setPosition(ccp(lb3:getPositionX()+lb3:getContentSize().width-20,bkg1:getContentSize().height*0.5))
    lb4:setColor(ccc3(254,246,206))

    local boxSp=CCSprite:createWithSpriteFrameName("acrr2_box.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setScale(1.5)
    self.bgLayer:addChild(boxSp)
    boxSp:setPosition(ccp(G_VisibleSizeWidth*0.5,bkg1:getPositionY()-bkg1:getContentSize().height-50))

    local bkg2=LuaCCScale9Sprite:createWithSpriteFrameName("acHappyday_listBg.png",CCRect(15, 15, 20, 20),function()end)
    bkg2:setContentSize(CCSizeMake(536,280))
    bkg2:setAnchorPoint(ccp(0.5,1))
    bkg2:setPosition(ccp(G_VisibleSizeWidth/2,bkg1:getPositionY()-bkg1:getContentSize().height-160))
    self.bgLayer:addChild(bkg2)

    local lb10=GetTTFLabel(getlocal("ac_rechargeRebate_new_lb4"),25)
    lb10:setAnchorPoint(ccp(0.5,1))
    bkg2:addChild(lb10)
    lb10:setPosition(ccp(bkg2:getContentSize().width*0.5,bkg2:getContentSize().height-20))
    lb10:setColor(ccc3(254,246,206))

    local lb11=GetTTFLabelWrap(getlocal("ac_rechargeRebate_new_lb5"),25,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb11:setAnchorPoint(ccp(0.5,1))
    lb11:setPosition(ccp(lb10:getPositionX(),lb10:getPositionY()-50))
    bkg2:addChild(lb11)

    local lb12=GetTTFLabelWrap(getlocal("ac_rechargeRebate_new_lb6",{discount}),25,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lb12:setAnchorPoint(ccp(0.5,1))
    lb12:setPosition(ccp(lb11:getPositionX(),lb11:getPositionY()-lb11:getContentSize().height-20))
    bkg2:addChild(lb12)

    local function rewardCallback(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if acRechargeRebateVoApi:canReward()==true then
            local function rewardHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data and sData.data.gld then
                        playerVoApi:setGems(playerVoApi:getGems()+tonumber(sData.data.gld))
                        local awardTab={u={gems=tonumber(sData.data.gld)}}
                        local award=FormatItem(awardTab)
                        G_showRewardTip(award)
                    end
                    self.rewardBtn:setEnabled(false)
                    tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
                    acRechargeRebateVoApi:updateRecharge()
                end
            end
            socketHelper:activeRechargerebate(1,rewardHandler)
        end
    end
    self.rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardCallback,1,getlocal("newGiftsReward"),25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,40))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(rewardMenu,2)
    local vo = acRechargeRebateVoApi:getAcVo()
    if acRechargeRebateVoApi:canReward()==true then
        self.rewardBtn:setEnabled(true)
    else
        self.rewardBtn:setEnabled(false)
        if vo and vo.c and vo.c>0 then
            tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
        else
        end
    end
end

function acRechargeRebateDialog:init1()
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-105))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.panelLineBg:getContentSize().height/2+20))

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-205),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,105))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

        local function rewardCallback(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if acRechargeRebateVoApi:canReward()==true then
                local function rewardHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.gld then
                            playerVoApi:setGems(playerVoApi:getGems()+tonumber(sData.data.gld))
                            local awardTab={u={gems=tonumber(sData.data.gld)}}
                            local award=FormatItem(awardTab)
                            G_showRewardTip(award)
                        end
                        self.rewardBtn:setEnabled(false)
                        tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
                        acRechargeRebateVoApi:updateRecharge()
                    end
                end
                socketHelper:activeRechargerebate(1,rewardHandler)
            end
        end
        self.rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardCallback,1,getlocal("newGiftsReward"),25,11)
        self.rewardBtn:setAnchorPoint(ccp(0.5,0))
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(self.panelLineBg:getContentSize().width/2+10,7))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.panelLineBg:addChild(rewardMenu,2)
        local vo = acRechargeRebateVoApi:getAcVo()
        if acRechargeRebateVoApi:canReward()==true then
            self.rewardBtn:setEnabled(true)
        else
            self.rewardBtn:setEnabled(false)
            if vo and vo.c and vo.c>0 then
                tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
            else
            end
        end
end

function acRechargeRebateDialog:getCellHeight(idx)
    if idx then
        if self["height"..idx]==nil then
            local discount=acRechargeRebateVoApi:getDiscount()*100

            local cellWidth=self.cellWidth
            local cellHeight=0
            local wSpace=30
            local hSpace=30

            local titleStr
            if idx==0 then
                titleStr=getlocal("activity_timeLabel")
            elseif idx==1 then
                titleStr=getlocal("activity_contentLabel")
            elseif idx==2 then
                titleStr=getlocal("activity_ruleLabel")
            end
            local titleLb=GetTTFLabelWrap(titleStr,30,CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            cellHeight=cellHeight+titleLb:getContentSize().height+10

            if idx==0 then
                self["height"..idx]=120
            elseif idx==1 then
                local rebateLb1=GetTTFLabelWrap(getlocal("activity_rechargeRebate_rebate_1"),25,CCSizeMake(cellWidth-15-wSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                local numLb=GetTTFLabel(discount.."%",90)
                local rightSpace=50
                local rebateLb2=GetTTFLabelWrap(getlocal("activity_rechargeRebate_rebate_2"),25,CCSizeMake(cellWidth-15-wSpace-rightSpace,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)

                self["height"..idx]=cellHeight+rebateLb1:getContentSize().height+hSpace+numLb:getContentSize().height/2+hSpace+rebateLb2:getContentSize().height+hSpace*2
            elseif idx==2 then
                local descLb=GetTTFLabelWrap(getlocal("activity_rechargeRebate_desc1",{"20"}),25,CCSizeMake(cellWidth-15-wSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

                self["height"..idx]=cellHeight+descLb:getContentSize().height+hSpace*3
            end
        end
        return self["height"..idx]
    end
    return 0
end

function acRechargeRebateDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num=3
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local height=self:getCellHeight(idx)
        tmpSize=CCSizeMake(self.cellWidth,height)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo=acRechargeRebateVoApi:getAcVo()
        local discount=acRechargeRebateVoApi:getDiscount()*100
        
        local cellWidth=self.cellWidth
        local cellHeight=self:getCellHeight(idx)
        local wSpace=30
        local hSpace=30

        local titleStr
        if idx==0 then
            titleStr=getlocal("activity_timeLabel")
        elseif idx==1 then
            titleStr=getlocal("activity_contentLabel")
        elseif idx==2 then
            titleStr=getlocal("activity_ruleLabel")
        end
        local titleLb=GetTTFLabelWrap(titleStr,30,CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        titleLb:setAnchorPoint(ccp(0,1))
        titleLb:setPosition(ccp(10,cellHeight-10))
        cell:addChild(titleLb,1)
        titleLb:setColor(G_ColorGreen)

        if idx==0 then
            local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
            local timeLb=GetTTFLabelWrap(timeStr,25,CCSizeMake(cellWidth-15-wSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            timeLb:setAnchorPoint(ccp(0,0.5))
            timeLb:setPosition(ccp(15+wSpace,cellHeight-titleLb:getContentSize().height-hSpace-timeLb:getContentSize().height/2))
            cell:addChild(timeLb,1)
        elseif idx==1 then
            local rebateLb1=GetTTFLabelWrap(getlocal("activity_rechargeRebate_rebate_1"),25,CCSizeMake(cellWidth-15-wSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            
            rebateLb1:setAnchorPoint(ccp(0,0.5))
            rebateLb1:setPosition(ccp(15+wSpace,cellHeight-titleLb:getContentSize().height-hSpace-rebateLb1:getContentSize().height/2))
            cell:addChild(rebateLb1,1)

            local numLb=GetTTFLabel(discount.."%",90)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(ccp(cellWidth/2,cellHeight-titleLb:getContentSize().height-rebateLb1:getContentSize().height-hSpace-numLb:getContentSize().height/2-hSpace/2))
            cell:addChild(numLb,1)
            numLb:setColor(G_ColorYellowPro)

            local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            goldIcon:setPosition(ccp(cellWidth/2+numLb:getContentSize().width/2+goldIcon:getContentSize().width/2*2,cellHeight-titleLb:getContentSize().height-rebateLb1:getContentSize().height-hSpace-numLb:getContentSize().height/2-hSpace/2))
            goldIcon:setScale(2)
            cell:addChild(goldIcon,1)

            local rightSpace=50
            local rebateLb2=GetTTFLabelWrap(getlocal("activity_rechargeRebate_rebate_2"),25,CCSizeMake(cellWidth-15-wSpace-rightSpace,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            rebateLb2:setAnchorPoint(ccp(1,0.5))
            rebateLb2:setPosition(ccp(cellWidth-5-rightSpace,30+rebateLb2:getContentSize().height/2))
            cell:addChild(rebateLb2,1)
        elseif idx==2 then
            local descLb=GetTTFLabelWrap(getlocal("activity_rechargeRebate_desc1",{discount}),25,CCSizeMake(cellWidth-15-wSpace,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(ccp(15+wSpace,cellHeight-titleLb:getContentSize().height-hSpace))
            cell:addChild(descLb,1)
        end


        if idx~=2 then
            local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(ccp(cellWidth/2,0))
            cell:addChild(lineSp,1)
        end


        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acRechargeRebateDialog:tick()
    local vo=acRechargeRebateVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acRechargeRebateDialog:dispose()
    local vo=acRechargeRebateVoApi:getAcVo()
    if vo.version==4 then
    else
        self.bgLayer=nil
        self.layerNum=nil
        self.height1=nil
        self.height2=nil
        self.height3=nil
        self.rewardBtn=nil
        self.cellWidth=nil
    end
    self=nil
end