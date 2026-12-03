--闹元宵主面板（202 7 服）
acNyxDialog=commonDialog:new()

function acNyxDialog:new(acId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.initFlag = nil
    self.spTb = nil
    self.boxSp = nil
    self.boxSpPlaying = nil
    return nc
end

function acNyxDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:removeFromParentAndCleanup(true)
        self.panelLineBg = nil
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.panelLineBg = LuaCCScale9Sprite:create("public/newYear_bigBg.jpg",CCRect(0, 0, 640, 960),CCRect(320, 940, 1, 1),function()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.panelLineBg)

    if self.titleLabel then
        self.titleLabel:setPositionY(G_VisibleSizeHeight - 30)
        self.titleLabel:setColor(G_PropertyColor26)
    end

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
    self.closeBtnItem = GetButtonItem("newYear_btn_close.png","newYear_btnDown_close.png","newYear_btnDown_close.png",close,nil,nil,nil);
    self.closeBtnItem:setPosition(1, 1)
    self.closeBtn = CCMenu:createWithItem(self.closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-30))
    self.bgLayer:addChild(self.closeBtn)

    local function nilFun( ... )
        -- body
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg=LuaCCSprite:createWithFileName("public/ac_nyx_bigBg.jpg",nilFun)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local addH = 0
    if G_isIphoneX() == true then
        topBg:setAnchorPoint(ccp(0.5,0))
        topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
        addH = 40
    else
        if G_isIphone5() == true then
            addH = 40
        end 
        topBg:setAnchorPoint(ccp(0.5,1))
        topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-58))
    end
    topBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(topBg,1)

    local timeBg = G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-68), "newYear_bar3.png", CCRect(22, 18, 2, 1), CCSizeMake(G_VisibleSizeWidth - 10, 70), {anchorCcp=ccp(0.5,1), childNum=2})
    local timeLabel = GetTTFLabel(acNyxVoApi:getTimeStr(), 20)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(timeBg:getContentSize().width*0.5,timeBg:getContentSize().height*0.5))
    timeBg:addChild(timeLabel)
    timeLabel:setColor(G_PropertyColor21)

    local gold = acNyxVoApi:getRechargeCfg()
    G_addInfoBtn(timeBg, self.layerNum, ccp(timeBg:getContentSize().width-50,timeBg:getContentSize().height * 0.5), 3, "ac_nyx_info",{touchNum=5, scale=1.2, anchorCcp=ccp(0.5,0.5),paramTb={{gold},{gold}},btnPic="yellow_info_btn.png",btnPicDown="yellow_info_btnDown.png"})
    
    local lbBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ac_nyx_lbBg_box.png",CCRect(48, 30, 1, 1),function()end)
    lbBgSp:setContentSize(CCSizeMake(400, 100))
    lbBgSp:setAnchorPoint(ccp(1,0.5))
    lbBgSp:setPosition(ccp(topBg:getContentSize().width-20,topBg:getContentSize().height - 140))
    topBg:addChild(lbBgSp)

    G_addLabelView(lbBgSp, self.layerNum, ccp(40,20), CCSizeMake(lbBgSp:getContentSize().width-50,lbBgSp:getContentSize().height - 40), getlocal("ac_nyx_desc"), {fontsize=G_getLS(20,16), lbType="left",fColor=ccc3(229,190,126)})

    local barBg = CCSprite:createWithSpriteFrameName("ac_nyx_lbBg_bar.png")
    barBg:setAnchorPoint(ccp(0.5,0.5))
    barBg:setPosition(topBg:getContentSize().width*0.5,450-addH)
    topBg:addChild(barBg)

    local barLb=GetTTFLabelWrap(getlocal("ac_nyx_recharge",{gold}),G_getLS(20,18),CCSizeMake(barBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    barLb:setAnchorPoint(ccp(0.5,0.5))
    barLb:setPosition(getCenterPoint(barBg))
    barBg:addChild(barLb)

    local lightSp = CCSprite:createWithSpriteFrameName("ac_nyx_light.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    topBg:addChild(lightSp)

    
    local function backFun()
        self:updateShow()
    end
    local function showDailyReward()
        acNyxVoApi:showDailyRewardSDialog(self.layerNum+1,backFun)
    end
    self.boxSp = LuaCCSprite:createWithSpriteFrameName("ac_nyx_rewardBox.png",showDailyReward)
    self.boxSp:setAnchorPoint(ccp(0.5,0.5))
    self.boxSp:setPosition(ccp(topBg:getContentSize().width*0.5, barBg:getPositionY()-100-addH*0.5))
    self.boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topBg:addChild(self.boxSp)

    lightSp:setPosition(ccp(self.boxSp:getPositionX()+5, self.boxSp:getPositionY()+5))


    local function rechargeFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local rechargeItem=GetButtonItem("ac_nyx_btn.png","ac_nyx_btnDown.png","ac_nyx_btnDown.png",rechargeFun,nil,getlocal("recharge"),G_getLS(20,18),11)
    local rechargeBtn=CCMenu:createWithItem(rechargeItem)
    rechargeBtn:setPosition(ccp(topBg:getContentSize().width * 0.5,self.boxSp:getPositionY()-110-addH*0.5))
    rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    topBg:addChild(rechargeBtn)

    local doLb = tolua.cast(rechargeItem:getChildByTag(11),"CCLabelTTF")
    if doLb then
        doLb:setColor(G_PropertyColor29)
    end

    local function refreshBack()
        self.initFlag = true
        local len = acNyxVoApi:getRewardCfgSize()
        if len > 0 then
            local posTb = {ccp(404.5, 763.5),ccp(531.5, 762.5),ccp(532.5, 639.5),ccp(403.5, 640.5),ccp(465.5, 701.5)}
            len = math.max(len,5)--最多5天
            self.spTb = {}
            local function showTotalReward(object, name, tag)
                acNyxVoApi:showTotalRewardSDialog(tag,self.layerNum+1,backFun)
            end
            for i=1,len do
                local sp = LuaCCSprite:createWithSpriteFrameName("ac_nyx_circle1.png",showTotalReward)
                sp:setTag(i)
                sp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                sp:setAnchorPoint(ccp(0.5,0.5))
                sp:setPosition(posTb[i])
                topBg:addChild(sp)
                self.spTb[i] = {1,sp}
            end
            self:updateShow()
        end
    end
    acNyxVoApi:getAcData(refreshBack)
end

function acNyxDialog:update()
    --不走这里为了减少刷新次数
end
function acNyxDialog:updateShow()
    if self.boxSp then
        if acNyxVoApi:checkIfCanGetDailyReward() == true then
            if self.boxSpPlaying == nil then
                self.boxSpPlaying = true
                local time = 0.1
                local rotate1 = CCRotateTo:create(time, 30)
                local rotate2 = CCRotateTo:create(time, -30)
                local rotate3 = CCRotateTo:create(time, 20)
                local rotate4 = CCRotateTo:create(time, -20)
                local rotate5 = CCRotateTo:create(time, 0)
                local delay = CCDelayTime:create(1)
                local acArr = CCArray:create()
                acArr:addObject(rotate1)
                acArr:addObject(rotate2)
                acArr:addObject(rotate3)
                acArr:addObject(rotate4)
                acArr:addObject(rotate5)
                acArr:addObject(delay)
                local seq = CCSequence:create(acArr)
                local repeatForever = CCRepeatForever:create(seq)
                self.boxSp:runAction(repeatForever)
            end
        elseif self.boxSpPlaying == true then
            self.boxSp:stopAllActions()
            self.boxSpPlaying = nil
        end
    end
    self:updateSp()
end

function acNyxDialog:updateSp()
    local vo = acNyxVoApi:getAcVo()
    if self.spTb and vo then
        local startDay = acNyxVoApi:getStartDays()--活动已开始时间
        local cfg
        local status,supplementFlag
        for k,v in pairs(self.spTb) do
            status,supplementFlag = acNyxVoApi:getTotalRewardStatus(k)
            -- print("~~~~~~~updateSp: ", k, status, supplementFlag)
            local sp = tolua.cast(v[2],"CCSprite")
            if sp then
                if status ~= v[1] then
                    sp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_nyx_circle"..status..".png"))
                    self.spTb[k][1] = status
                end
                local flagIcon = tolua.cast(sp:getChildByTag(1),"CCSprite")
                if supplementFlag == true then
                    if flagIcon == nil then
                        flagIcon=CCSprite:createWithSpriteFrameName("ac_nyx_supplement.png")
                        flagIcon:setAnchorPoint(ccp(0.5,0.5))
                        flagIcon:setPosition(ccp(sp:getContentSize().width*0.5,sp:getContentSize().height*0.5))
                        sp:addChild(flagIcon)
                        flagIcon:setTag(1)
                    end
                elseif flagIcon then
                    flagIcon:removeFromParentAndCleanup(true)
                    flagIcon = true
                end
            end
        end
    end
end

function acNyxDialog:tick()
    local vo=acNyxVoApi:getAcVo()
    if vo and activityVoApi:isStart(vo) == true then
        if self.initFlag == true and acNyxVoApi:checkIfNeedRefreshAcData() == true then
            acNyxVoApi:setRefreshTs()
            local function refreshBack( ... )
                self:updateShow()
            end
            acNyxVoApi:getAcData(refreshBack)
        end
    else
        self:close()
    end
end

function acNyxDialog:dispose()
    self.initFlag = nil
    self.spTb = nil
    self.boxSp = nil
    self.boxSpPlaying = nil
    self = nil
end
