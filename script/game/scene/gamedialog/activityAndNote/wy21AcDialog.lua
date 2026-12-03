-- 活动入口汇总界面
wy21AcDialog = commonDialog:new()

function wy21AcDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.refreshZsfd = nil
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    spriteController:addPlist("public/acWyjz/acWyjz.plist")
    spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz3.plist")
    spriteController:addTexture("public/acWyjz/acWyjz3.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz4.plist")
    spriteController:addTexture("public/acWyjz/acWyjz4.pvr.ccz")
    G_ap("public/acsznczfl")
    G_ap("public/acWyjz/acWyjz5")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    return nc;
end

function wy21AcDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end

     -- 添加一个事件监听器
    local  function refreshZsfd(event, data)
        self:updateUI()
    end
    self.refreshZsfd = refreshZsfd
    eventDispatcher:addEventListener("recharge_zsfdred_refresh", refreshZsfd)


    -- 七夕活动先加一个背景
    local bkgW=G_VisibleSizeWidth
    local bkgH=G_VisibleSizeHeight
    local qxbkg = LuaCCScale9Sprite:createWithSpriteFrameName("acsznczfl_qx_bkg.png",CCRect(1, 1, 1, 1),function()end)
    qxbkg:setContentSize(CCSizeMake(bkgW,bkgH))
    qxbkg:setAnchorPoint(ccp(0.5,0.5))
    qxbkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5 - 80))
    self.bgLayer:addChild(qxbkg)
    
    -- self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    -- self.bgLayer:setOpacity(0)
    self.titleLabel:setString(getlocal("activity_qxhd21_title"))

    self.bkgW=G_SW
    self.bkgH=G_SH

    -- local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    -- local rect = CCSizeMake(self.bkgW, self.bkgH)
    -- touchDialogBg:setContentSize(rect)
    -- touchDialogBg:setPosition(ccp(0, 0))
    -- touchDialogBg:setAnchorPoint(ccp(0, 0))
    -- self.bgLayer:addChild(touchDialogBg)
    
    -- 背景
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(303, 65, 2, 10), function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW, self.bkgH))
    bkg:setAnchorPoint(ccp(0.5, 0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    self.bgLayer:addChild(bkg, 2)
    bkg:setOpacity(0)

    -- 标题背景图
    --G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1)})
    local titleBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", CCRect(300,200,20,20), CCSizeMake(637 , G_SH), {anchorCcp=ccp(0.5,1)} )
    titleBg:setOpacity(0)
    -- 标题
    -- local tlb = GetTTFLabel(getlocal("activity_wy21_title"),G_getLS(28,24))
    -- tlb:setAnchorPoint(ccp(0.5, 0.5))
    -- tlb:setPosition(ccp(G_getW(titleBg)*0.5, G_getH(titleBg)-30))
    -- tlb:setColor(ccc3(244, 216, 156))
    -- titleBg:addChild(tlb)
    
    -- 关闭按钮
    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)
    --     if self.closeCallFunc then
    --         self.closeCallFunc()
    --     end
    --     self:close()
    -- end
    -- local closeBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    -- closeBkg:setContentSize(CCSizeMake(50, 50))
    -- closeBkg:setAnchorPoint(CCPointMake(1,1))
    -- closeBkg:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
    -- closeBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- titleBg:addChild(closeBkg, 3)
    -- closeBkg:setOpacity(0)
    -- local closeBtnItem = GetButtonItem("ac_wyjz_closeBtn2.png", "ac_wyjz_closeBtn1.png", "ac_wyjz_closeBtn1.png", close, nil, nil, nil);
    -- closeBtnItem:setPosition(0, 0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    -- self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
    -- titleBg:addChild(self.closeBtn, 3)

    -- G_addSp(titleBg, ccp(G_SW/2,G_SH-80), "ac_wy21_Banner.png", {anchorCcp=ccp(0.5,1)})
    G_addSp_noPlist(titleBg, "public/acWyjz/ac_frnd21_qxhd_Banner.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1)})

    -- 七夕活动底部适配
    G_addSp_noPlist(self.bgLayer, "public/acWyjz/ac_qx21_bottom.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0)})

    -- G_addSp(titleBg, ccp(0,G_SH-G_is5x(450,250)), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    -- G_addSp(titleBg, ccp(0,G_SH-G_is5x(830,630)), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    -- local sidePic1 = G_addSp(titleBg, ccp(G_SW,G_SH-G_is5x(450,250)-176), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    -- local sidePic2 = G_addSp(titleBg, ccp(G_SW,G_SH-G_is5x(830,630)-176), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    -- sidePic1:setRotation(180)
    -- sidePic2:setRotation(180)

    G_addSp(titleBg, ccp(0,G_SH-G_is5x(650,550)), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    G_addSp(titleBg, ccp(0,G_SH-G_is5x(1030,930)), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    local sidePic1 = G_addSp(titleBg, ccp(G_SW,G_SH-G_is5x(650,550)-176), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    local sidePic2 = G_addSp(titleBg, ccp(G_SW,G_SH-G_is5x(1030,930)-176), "ac_wy21_sideIcon.png", {anchorCcp=ccp(0,1)})
    sidePic1:setRotation(180)
    sidePic2:setRotation(180)
       
    -------------------------------------------------------------------
    local pfzmTitle="activity_pfzm_title_v18_1"
    if acPfzmVoApi then
        local vo=acPfzmVoApi:getAcVo()
        if vo and vo.version and vo.version == 33 then
            pfzmTitle="activity_pfzm_title_v18_2"
        end
    end
    
    self.data = {
        {key = "jntt", name = "activity_jntt_title_v6", icon = "ac_qxhd21_jntt.png"}, -- 金牛踏蹄配置5
        {key = "wyhd", page = 1, name = "activity_wyhd1_title_v2", icon = "ac_qxhd21_tzjw.png"}, -- 五一活动1
        {key = "xsnd", name = "activity_xsnd_title_v6", icon = "ac_qxhd21_xsnd.png"}, -- 小试牛刀配置5
        {key = "wyhd", page = 2, name = "activity_wyhd2_title_v2", icon = "ac_qxhd21_wxsd.png"}, -- 五一活动2  
        {key = "zsfd", name = "activity_zsfd_title_v2", icon = "ac_qxhd21_zsfd.png"}, -- 赠送福袋 
        {key = "sznczfl", name = "ac_sznczfl_title_v5", icon = "ac_frnd21_sznczfl.png"}, -- 三周年充值返利配置4
        {key = "zzjx2", name = "activity_zzjx2_title_v6", icon = "ac_qxhd21_zzjx2.png"}, -- 至臻精选2配置7
        {key = "pfzm", name = "activity_pfzm_title_v20", icon = "ac_qxhd21_pfzm.png"}, -- 皮肤专卖    
       -- {key = "hdlz", name = "activity_hdlz_title_v8", icon = "ac_frnd21_hdlz.png"}, -- 环岛龙舟配置8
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
    self.tv = G_addTv(bkg, ccp(0,0), nil, CCSizeMake(self.bkgW, self.contentBeginPosY), callFun, callFun2, self.contentBeginPosY, 1, {childNum = 9})

end

function wy21AcDialog:tvHandler(cell,idx,cellH)
    self:initMainContent(cell, cellH, 0)
end

function wy21AcDialog:initMainContent(parent, beginY, sx)
    local padPosY = 100
    --local padPosY = 200
    --七个
    -- local iconPosTb = {
    --     ccp(sx + 215, beginY - G_is5x(190,190-padPosY)), 
    --     ccp(sx + 425, beginY - G_is5x(190,190-padPosY)), 
    --     ccp(sx + 130, beginY - G_is5x(380,380-padPosY)),
    --     ccp(sx + 320, beginY - G_is5x(380,380-padPosY)), 
    --     ccp(sx + 510, beginY - G_is5x(380,380-padPosY)), 
    --     ccp(sx + 215, beginY - G_is5x(570,570-padPosY)),
    --     ccp(sx + 425, beginY - G_is5x(570,570-padPosY)),
    --     ccp(sx + 510, beginY - 760), 
    -- }

    --八个
    local iconPosTb = {
        ccp(sx + 130, beginY - G_is5x(100,100-padPosY)),
        ccp(sx + 320, beginY - G_is5x(100,100-padPosY)), 
        ccp(sx + 510, beginY - G_is5x(100,100-padPosY)),

        ccp(sx + 215, beginY - G_is5x(290,290-padPosY)), 
        ccp(sx + 425, beginY - G_is5x(290,290-padPosY)), 
        ccp(sx + 130, beginY - G_is5x(480,480-padPosY)),
        ccp(sx + 320, beginY - G_is5x(480,480-padPosY)), 
        ccp(sx + 510, beginY - G_is5x(480,480-padPosY)), 
    }
    for k, v in pairs(self.data) do
        local cellData = self.data[k]
        local acVo = activityVoApi:getActivityVo(cellData.key)
        local voApi = activityVoApi:getVoApiByType(cellData.key)
        local hasReward = false -- 有没有奖励，只有有活动数据的时候这个红点才能做处理
        if voApi and acVo then
            if cellData.key == "wyhd" then
                if cellData.page == 1 then
                    hasReward = voApi:canReward1()
                elseif cellData.page == 2 then
                    hasReward = voApi:canReward2()
                end
            else
                hasReward = voApi:canReward()
            end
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

            if cellData.key == "wyhd" then
                if cellData.page == 1 then
                    acWyhdVoApi:showDialog1(5, closeCallFunc)
                elseif cellData.page == 2 then
                    acWyhdVoApi:showDialog2(5, closeCallFunc)
                end
            elseif cellData.key == "wyjz" then
                acWyjzVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "xsnd" then
                acXsndVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "zzjx2" and acZzjx2VoApi then
                acZzjx2VoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "jntt" then
                acJnttVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "pfzm" then
                acPfzmVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "sznczfl" then
                acSznczflVoApi:showDialogFullSrc(5, closeCallFunc)
            elseif cellData.key == "nqct" then
                acNqctVoApi:showDialog(5, closeCallFunc)
            elseif cellData.key == "mrdlzx" then
                acMrdlzxVoApi:showDialog(5, getlocal("activity_mrdlzx_title"),closeCallFunc)
            elseif cellData.key == "hdlz" then
                acHdlzVoApi:showDialog(5,cellData.name,closeCallFunc)
            elseif cellData.key == "zsfd" then
                acZsfdVoApi:showDialog(5,closeCallFunc)
            end
        end
        local backSprie = LuaCCSprite:createWithSpriteFrameName(cellData.icon, callback)
        backSprie:setPosition(iconPosTb[k])
        backSprie:setAnchorPoint(ccp(0.5, 1))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        parent:addChild(backSprie, 2)

        -- 红点
        local redPointIcon = G_addSp(backSprie, ccp(110, 160), "NumBg.png", {anchorCcp=ccp(0, 0.5), childNum = 1})
        redPointIcon:setScale(0.8)
        redPointIcon:setVisible(hasReward)
        
        -- 活动名字
        G_addWrapLb(parent, ccp(backSprie:getPositionX(), backSprie:getPositionY() - G_getH(backSprie)+50), getlocal(cellData.name), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor=G_ColorBlue,childNum=3})

    end

end

function wy21AcDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self ~= nil and self.tv ~= nil then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function wy21AcDialog:hideMainUI()

end

function wy21AcDialog:dispose()
    eventDispatcher:removeEventListener("recharge_zsfdred_refresh", self.refreshZsfd)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.refreshZsfd = nil 
    G_rp("public/acsznczfl")
    G_rp("public/acWyjz/acWyjz5")
    spriteController:removePlist("public/acWyjz/acWyjz.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz3.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz3.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz4.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz4.pvr.ccz")
    G_rj("public/acWyjz/ac_frnd21_qxhd_Banner.jpg")
    G_rj("public/acWyjz/ac_qx21_bottom.jpg")
end
