--闹元宵（元旦版本）
acNyxDialog_v2=commonDialog:new()

function acNyxDialog_v2:new(acId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.initFlag = nil
    self.spTb = nil
    self.boxSp = nil
    self.boxSpPlaying = nil
    self.effSp = nil
    spriteController:addPlist("public/signTotal/signTotalImage.plist")
    spriteController:addTexture("public/signTotal/signTotalImage.pvr.ccz")
    return nc
end

function acNyxDialog_v2:initTableView()
    self.panelLineBg:setVisible(false)

    local function nilFun( ... )
        -- body
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg=LuaCCSprite:createWithFileName("public/ac_nyx_bigBg_v2.jpg",nilFun)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))
    topBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(topBg,1)

    local timeBg = G_addScale9Sp(topBg, ccp(G_getW(topBg)*0.5,G_getH(topBg) - 5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_getW(topBg) - 10, 80), {anchorCcp=ccp(0.5,1), childNum=1})
    local timeLabel = GetTTFLabel(acNyxVoApi:getTimeStr(), 20)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(timeBg:getContentSize().width*0.5,timeBg:getContentSize().height*0.5))
    timeBg:addChild(timeLabel)
    -- timeLabel:setColor(G_PropertyColor21)

    local gold = acNyxVoApi:getRechargeCfg()
    G_addInfoBtn(timeBg, self.layerNum, ccp(timeBg:getContentSize().width-50,timeBg:getContentSize().height * 0.5), 4, "ac_nyx_info_v2_",{touchNum=5, scale=1.2, anchorCcp=ccp(0.5,0.5),paramTb={{gold},{gold}},btnPic="yellow_info_btn.png",btnPicDown="yellow_info_btnDown.png"})
    
    local lbBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ac_nyx_lbBg_box.png",CCRect(48, 30, 1, 1),function()end)
    lbBgSp:setContentSize(CCSizeMake(340, 100))
    lbBgSp:setAnchorPoint(ccp(1,0.5))
    lbBgSp:setPosition(ccp(70,topBg:getContentSize().height - 240))
    lbBgSp:setRotationY(180)
    topBg:addChild(lbBgSp)

    -- 上面的描述
    G_addLabelView(topBg, self.layerNum, ccp(90,lbBgSp:getPositionY() - (G_getH(lbBgSp)/2) + 5), CCSizeMake(lbBgSp:getContentSize().width-50,lbBgSp:getContentSize().height - 10), getlocal("ac_nyx_desc_v2"), {fontsize=G_getLS(20,16), lbType="left",fColor=ccc3(229,190,126)})

    -- 下面的一行描述
    local descBg = G_addScale9Sp(topBg, ccp(410, 442), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(320, 36), {anchorCcp=ccp(0.5, 1), opacity=100, childNum=1} )
    G_addWrapLb(descBg, ccp(G_getW(descBg)/2, G_getH(descBg)/2), getlocal("ac_nyx_recharge",{gold}), G_getLS(20,18), G_getW(descBg) - 10, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    -- 按钮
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
    rechargeItem:setAnchorPoint(CCPointMake(0.5, 0)) 
    local rechargeBtn=CCMenu:createWithItem(rechargeItem)
    rechargeBtn:setPosition(ccp(descBg:getPositionX(), descBg:getPositionY() + 5))
    rechargeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    topBg:addChild(rechargeBtn, 3)

    local doLb = tolua.cast(rechargeItem:getChildByTag(11),"CCLabelTTF")
    if doLb then
        doLb:setColor(G_PropertyColor29)
    end

    -- 箱子
    local function backFun()
        self:updateShow()
    end
    local function showDailyReward()
        acNyxVoApi:showDailyRewardSDialog(self.layerNum+1,backFun)
    end
    self.boxSp = G_addScale9Sp(topBg, ccp(descBg:getPositionX(), rechargeBtn:getPositionY() + G_getH(rechargeItem) - 40), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(345, 230), {anchorCcp=ccp(0.5, 0), opacity=0, callFun=showDailyReward, layerNum=self.layerNum, touchNum=3, childNum=2} )

    -- 刷新
    local bgHeight = G_getH(topBg)
    local sx = 0
    local sy = 0
    local function refreshBack()
        self.initFlag = true
        local len = acNyxVoApi:getRewardCfgSize()
        if len > 0 then
            local posTb = {ccp(83 + sx, bgHeight - 390 + sy),ccp(228 + sx, bgHeight - 390 + sy),ccp(83 + sx, bgHeight - 530 + sy),ccp(228 + sx, bgHeight - 530 + sy),ccp(83 + sx, bgHeight - 670 + sy)}
            len = math.max(len,5)--最多5天
            self.spTb = {}
            local function showTotalReward(object, name, tag)
                acNyxVoApi:showTotalRewardSDialog(tag,self.layerNum+1,backFun)
            end
            for i=1,len do
                local sp = LuaCCSprite:createWithSpriteFrameName("ac_nyx_circle_v2_1.png",showTotalReward)
                sp:setTag(i)
                sp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                sp:setAnchorPoint(ccp(0.5,0.5))
                sp:setPosition(posTb[i])
                topBg:addChild(sp)

                -- 光圈
                local selectFrame = G_addSp(topBg, posTb[i], "ac_nyx_frame_select.png", {anchorCcp=ccp(0.5, 0.5)})

                -- 图标
                local icon = G_addSp(sp, getCenterPoint(sp), "ac_nyx_icon_"..i..".png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})

                -- 遮罩
                local maskSp = G_addScale9Sp(sp, getCenterPoint(sp), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), sp:getContentSize(), {anchorCcp=ccp(0.5, 0.5), opacity=180} )

                -- 已领取文字
                local hasGotLb = G_addLb(sp, getCenterPoint(sp), getlocal("activity_hadReward"), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(220, 199, 143), childNum = 3})
                hasGotLb:setVisible(false)

                self.spTb[i] = {1, sp, selectFrame, icon, hasGotLb, maskSp}
            end
            self:updateShow()
        end
    end
    acNyxVoApi:getAcData(refreshBack)
end

function acNyxDialog_v2:update()
    --不走这里为了减少刷新次数
end

-- 宝箱上面的动画
function acNyxDialog_v2:updateShow()
    if self.boxSp then
        if acNyxVoApi:checkIfCanGetDailyReward() == true then
            if self.boxSpPlaying == nil then
                self.boxSpPlaying = true
                if self.effSp == nil then
                    self.effSp = G_addOneEff(self.boxSp, ccp(G_getW(self.boxSp)/2, G_getH(self.boxSp)/2), 12, "baoxiang",{delay=0.07,isblend=false,scale=1.25})
                    G_setBlendFunc(self.effSp,GL_SRC_ALPHA,GL_ONE)
                end
            end
        elseif self.boxSpPlaying == true then
            if self.effSp ~= nil then
                self.effSp:stopAllActions()
            end
            self.boxSpPlaying = nil
        end
    end
    self:updateSp()
end

function acNyxDialog_v2:updateSp()
    local vo = acNyxVoApi:getAcVo()
    if self.spTb and vo then
        local startDay = acNyxVoApi:getStartDays()--活动已开始时间
        local cfg
        local status,supplementFlag
        for k,v in pairs(self.spTb) do
            status,supplementFlag = acNyxVoApi:getTotalRewardStatus(k)
            local sp = tolua.cast(v[2],"CCSprite")
            local frame = tolua.cast(v[3],"CCSprite")
            frame:setVisible(false)
            -- local hasGotLb = tolua.cast(v[5],"CCLabelTTF")
            local maskSp = tolua.cast(v[6],"LuaCCScale9Sprite")
            -- hasGotLb:setVisible(false)
            maskSp:setVisible(false)
            if sp then
                sp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_nyx_circle_v2_1.png"))
                if status ~= v[1] then
                    self.spTb[k][1] = status
                end
                if status == 2 then -- 能领奖的
                    sp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_nyx_circle_v2_3.png"))
                    frame:setVisible(true)
                elseif status == 1 then -- 不能领的
                    maskSp:setVisible(true)
                else
                    if status == 3 then -- 已经领过了
                        -- hasGotLb:setVisible(true)
                    end
                end
                local flagIcon = tolua.cast(sp:getChildByTag(1),"CCSprite")
                if supplementFlag == true then
                    if flagIcon == nil then
                        flagIcon=CCSprite:createWithSpriteFrameName("sign_supplement.png")
                        flagIcon:setAnchorPoint(ccp(1, 0))
                        flagIcon:setPosition(ccp(sp:getContentSize().width - 5, 5))
                        sp:addChild(flagIcon, 4)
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

function acNyxDialog_v2:tick()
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

function acNyxDialog_v2:dispose()
    spriteController:removePlist("public/signTotal/signTotalImage.plist")
    spriteController:removeTexture("public/signTotal/signTotalImage.pvr.ccz")
    self.initFlag = nil
    self.spTb = nil
    self.boxSp = nil
    self.boxSpPlaying = nil
    self = nil
end
