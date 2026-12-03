-- 新年活动组各活动入口汇总界面
newYearAcMainDialog = commonDialog:new()

function newYearAcMainDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    spriteController:addPlist("public/acAnniversary5/wxtmImages.plist")
    spriteController:addTexture("public/acAnniversary5/wxtmImages.png")

    spriteController:addPlist("public/newYearImages_2021/newYearImages_2021.plist")
    spriteController:addTexture("public/newYearImages_2021/newYearImages_2021.png")

    spriteController:addPlist("public/newYearImages_2021/newYearImages2_2021.plist")
    spriteController:addTexture("public/newYearImages_2021/newYearImages2_2021.png")

    spriteController:addPlist("public/acEaster2021/acEaster2021.plist")
    spriteController:addTexture("public/acEaster2021/acEaster2021.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acpfzm.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acPdd.plist")
    G_ap("public/acZzjx/acZzjx")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achhjj.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    return nc;
end

function newYearAcMainDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.titleLabel:setString("")

    self.bkgW=610
    self.bkgH=810

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setPosition(ccp(0, 0))
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchDialogBg)
    
    -- 底图
    local bigBg = G_addSp_noPlist(self.bgLayer, "public/acEaster2021/ac_easter2021_bg.jpg", ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight*0.5 - 20), {anchorCcp=ccp(0.5,0.5),childNum=1})

    -- 背景
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(303, 65, 2, 10), function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW, self.bkgH))
    bkg:setAnchorPoint(ccp(0.5, 0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayer:addChild(bkg, 2)
    bkg:setOpacity(0)

    -- 标题背景图
    local titleBg = G_addSp(bkg, ccp(self.bkgW/2, self.bkgH), "ac_easter2021_titleBg.png", {anchorCcp=ccp(0.5, 1), childNum = 1})
    -- 标题
    local tlb = GetTTFLabel(getlocal("activity_anniversary4_title"),G_getLS(28,24))
    tlb:setAnchorPoint(ccp(0.5, 0.5))
    tlb:setPosition(ccp(G_getW(titleBg)*0.5, G_getH(titleBg)*0.5 - 3))
    tlb:setColor(ccc3(244, 216, 156))
    titleBg:addChild(tlb)
    
    -- 关闭按钮
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_easter2021_closeBtn.png","ac_easter2021_closeBtn_down.png","ac_easter2021_closeBtn_down.png",exitCallback,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.closeBtn:setPosition(ccp(G_getW(bkg) - 50, G_getH(bkg) - 35))
    bkg:addChild(self.closeBtn, 1)
       
    -------------------------------------------------------------------
    local pfzmTitle="activity_pfzm_title_v16"
    if acPfzmVoApi then
        local vo=acPfzmVoApi:getAcVo()
        if vo and vo.appear and vo.appear>1 then
            pfzmTitle="activity_pfzm_title_v"..vo.appear
        end
    end
    
    self.data = {
        {key = "nqct", name = "activity_nqct_title", icon = "ac_easter2021_nqct.png"}, -- 牛气冲天
        {key = "jntt", name = "activity_jntt_title", icon = "ac_easter2021_jntt.png"}, -- 金牛踏蹄
        {key = "xsnd", name = "activity_xsnd_title", icon = "ac_easter2021_xsnd.png"}, -- 小试牛刀
        {key = "sznczfl", name = "ac_sznczfl_title", icon = "ac_easter2021_sznczfl.png"}, -- 充值返利
        {key = "pfzm", name = pfzmTitle, icon = "ac_easter2021_jnhs.png"}, -- 皮肤专卖
        {key = "zzjx2", name = "activity_zzjx2_title", icon = "ac_easter2021_zzjx2.png"} -- 至臻精选
    }
    
    -------------------------------------------------------------------
    
    self.contentBeginPosY = self.bkgH - 355
    -- self:initMainContent(bkg, 0)
    self:updateUI()

    -- tv
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(bkg, ccp(0,0), nil, CCSizeMake(self.bkgW, self.contentBeginPosY), callFun, callFun2, self.contentBeginPosY, 1, {childNum = 2})

end

function newYearAcMainDialog:tvHandler(cell,idx,cellH)
    self:initMainContent(cell, cellH, 0)
end

function newYearAcMainDialog:initMainContent(parent, beginY, sx)
    local iconPosTb = {
        ccp(sx + 120, beginY), 
        ccp(sx + 305, beginY - 70), 
        ccp(sx + 475, beginY),
        ccp(sx + 115, beginY - 190),
        ccp(sx + 305, beginY - 265),
        ccp(sx + 490, beginY - 190)
    }
    for k, v in pairs(self.data) do
        local cellData = self.data[k]
        local acVo = activityVoApi:getActivityVo(cellData.key)
        local voApi = activityVoApi:getVoApiByType(cellData.key)
        local hasReward = false -- 有没有奖励，只有有活动数据的时候这个红点才能做处理
        if voApi and acVo then
            hasReward = voApi:canReward()
        end
        local function callback(...)
            PlayEffect(audioCfg.mouseClick)
            
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end

            local function closeCallFunc()
                self:updateUI()
            end

            if cellData.key == "nqct" then
                acNqctVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "jntt" then
                acJnttVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "xsnd" then
                acXsndVoApi:showDialog(5)
            elseif cellData.key == "sznczfl" then
                acSznczflDialog:showDialog(5)
            elseif cellData.key == "pfzm" and acPfzmVoApi then
                acPfzmVoApi:showDialog(5)
            elseif cellData.key == "zzjx2" and acZzjx2VoApi then
                acZzjx2VoApi:showDialog(5, closeCallFunc)
            end
        end
        local backSprie = LuaCCSprite:createWithSpriteFrameName(cellData.icon, callback)
        backSprie:setPosition(iconPosTb[k])
        backSprie:setAnchorPoint(ccp(0.5, 1))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        parent:addChild(backSprie, 2)

        -- 红点
        local redPointIcon = G_addSp(backSprie, ccp(85, 105), "IconTip.png", {anchorCcp=ccp(0, 0.5), childNum = 1})
        redPointIcon:setScale(0.8)
        redPointIcon:setVisible(hasReward)
        
        -- 活动名字
        G_addWrapLb(parent, ccp(backSprie:getPositionX(), backSprie:getPositionY() - G_getH(backSprie)), getlocal(cellData.name), G_getLS(20, 18), 150, {anchorCcp=ccp(0.5, 1), lbType="center"})

    end

end

function newYearAcMainDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function newYearAcMainDialog:hideMainUI()

end

function newYearAcMainDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    spriteController:removePlist("public/acAnniversary5/wxtmImages.plist")
    spriteController:removeTexture("public/acAnniversary5/wxtmImages.png")

    spriteController:removePlist("public/newYearImages_2021/newYearImages_2021.plist")
    spriteController:removeTexture("public/newYearImages_2021/newYearImages_2021.png")
    spriteController:removePlist("public/newYearImages_2021/newYearImages2_2021.plist")
    spriteController:removeTexture("public/newYearImages_2021/newYearImages2_2021.png")
    spriteController:removePlist("public/acEaster2021/acEaster2021.plist")
    spriteController:removeTexture("public/acEaster2021/acEaster2021.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acpfzm.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acPdd.plist")

    G_rp("public/acZzjx/acZzjx")
end
