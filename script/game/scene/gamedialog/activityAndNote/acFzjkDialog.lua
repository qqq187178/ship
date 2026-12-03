acFzjkDialog = commonDialog:new()

function acFzjkDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    return nc;
end

function acFzjkDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acFzjkDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acFzjkDialog:initTableView()
    local function VIPlbRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acFzjkVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.fzjk)
            self:initxx()
        end
    end
    socketHelper:fzjk_refresh(VIPlbRefreshCallback)
end

function acFzjkDialog:initxx()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local acVo = acFzjkVoApi:getAcVo()

    local bottomBg=G_addSp_noPlist(self.bgLayer, "public/acFzjk_bg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    local bw = G_getW(bottomBg)
    local bh = G_getH(bottomBg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, acVo.st, acVo.acEt, ccp(G_SW/2, G_SH - 80), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-105), 3, "activity_fzjk_notice",{touchNum=9, scale=1})

    G_addSp(self.bgLayer, ccp(0,0), "acFzjk_bkg.png", {anchorCcp=ccp(0,0),childNum=1})
    
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end

    -------------------------------------------------------------------

    local xxbkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_fzjk_descBkg.png",CCRect(150, 150, 1, 1),function()end)
    xxbkg:setContentSize(CCSizeMake(335,450))
    xxbkg:setAnchorPoint(ccp(1,1))
    xxbkg:setPosition(G_VisibleSizeWidth-20,G_VisibleSizeHeight-180)
    self.bgLayer:addChild(xxbkg)
    local xxbkgW=xxbkg:getContentSize().width
    local xxbkgH=xxbkg:getContentSize().height
    
    local sy = xxbkgH-50
    local titleLb = GetTTFLabel(getlocal("activity_fzjk_sub_title", {}), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 1))
    titleLb:setPosition(xxbkgW*0.5, sy)
    xxbkg:addChild(titleLb)
    
    sy = sy-60
    local diamondSp = G_addSp(xxbkg, ccp(xxbkgW*0.5+35, sy), "acFzjk_diamond1.png", {anchorCcp=ccp(0,0.5),childNum=1})
    local signSp = G_addSp(xxbkg, ccp(diamondSp:getPositionX(),diamondSp:getPositionY()), "acGemwheel_sign2.png", {anchorCcp=ccp(1,0.5),childNum=1})
    signSp:setScale(60 / signSp:getContentSize().height)
    
    local diamondLabel = GetBMLabel("00", G_GoldFontSrc2, 25)
    diamondLabel:setAnchorPoint(ccp(1, 0.5))
    diamondLabel:setScale(60 / diamondLabel:getContentSize().height)
    diamondLabel:setPosition(signSp:getPositionX()-signSp:getContentSize().width,signSp:getPositionY())
    xxbkg:addChild(diamondLabel)
    self.diamondLabel = diamondLabel

    sy = sy - 35
    local lineSp = G_addSp(xxbkg, ccp(xxbkgW*0.5, sy), "acFzjk_line.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    lineSp:setScale(xxbkgW/lineSp:getContentSize().width)

    local desTv, desLabel = G_LabelTableView(CCSizeMake(260, 220), getlocal("activity_fzjk_desc"), 22, kCCTextAlignmentLeft)
    xxbkg:addChild(desTv)
    desTv:setPosition(ccp(50, 60))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -------------------------------------------------------------------
    sy = bh-618
    G_addSp(bottomBg, ccp(180,sy), "acFzjk_turn.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    local gsp1 = G_addSp(bottomBg, ccp(bottomBg:getContentSize().width-165, sy), "IconGold.png", {anchorCcp=ccp(0.5,0),childNum=1, scale=1.8})
    local gsp2 = G_addSp(bottomBg, ccp(gsp1:getPositionX(),gsp1:getPositionY()-20), "acFzjk_img2.png", {anchorCcp=ccp(0.5,0),childNum=1})

    self.leftNumLb = G_addWrapLb(bottomBg, ccp(170, sy-100), getlocal("activity_fzjk_left_num"), G_getLS(22,20), 260,{anchorCcp=ccp(0.5,0),lbType="center"})
    self.rightNumLb = G_addWrapLb(bottomBg, ccp(G_SW-160, sy-120), getlocal("activity_fzjk_left_num"), G_getLS(22,20), 260,{anchorCcp=ccp(0.5,0),lbType="center"})
    

    local function hitCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        if(acVo.rebateNum - acVo.c > 0 and acVo.gold < 1)then
            self:daDian(1)
            G_goToDialog("gb", self.layerNum, true)
            do return end
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "fzjk_pick")
            if ret == true then
                playerVoApi:setGems(playerVoApi:getGems() + acVo.gold)
                acVo:updateSpecialData(sData.data.fzjk)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("receivereward_received_success"), 30)
                self:updateUI()
                self:daDian(2)
            end
        end
        socketHelper:fzjk_pick(getRewardCallback)
    end
    local hitBtn = GetButtonItem("newUI_btn8.png", "newUI_btn8.png", "newUI_btn8.png", hitCallback, 6, getlocal("activity_fzjk_btn"), 25, 9)
    hitBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.hitBtn = hitBtn
    local hitMenu = CCMenu:createWithItem(hitBtn)
    hitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    hitMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 860 - 10 - yPosOffset/2))
    self.bgLayer:addChild(hitMenu)

    local timesLb = GetTTFLabel(getlocal("activity_fzjk_times", {}), G_getLS(25,20))
    timesLb:setAnchorPoint(ccp(0.5, 0.5))
    timesLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 800 - 10 - yPosOffset/2)
    self.bgLayer:addChild(timesLb)
    self.timesLb = timesLb
    
    self:updateUI()
end

function acFzjkDialog:updateUI()
    local acVo = acFzjkVoApi:getAcVo()
    
    self.timesLb:setString(getlocal("activity_fzjk_times", {acVo.rebateNum - acVo.c}))
    self.leftNumLb:setString(getlocal("activity_fzjk_left_num", {acVo.rebateLimit - acVo.gems}))
    self.rightNumLb:setString(getlocal("activity_fzjk_right_num", {acVo.gold}))
    self.diamondLabel:setString(acVo.rebateRate * 100)
    
    local btnLb = tolua.cast(self.hitBtn:getChildByTag(9), "CCLabelTTF")
    
    if(acVo.gold > 0)then
        btnLb:setString(getlocal("activity_fzjk_btn"))
        self.hitBtn:setEnabled(true)
    elseif(acVo.rebateNum - acVo.c > 0 and acVo.gold < 1)then
        btnLb:setString(getlocal("activity_pjdhk_down_btn"))
        self.hitBtn:setEnabled(true)
    else
        btnLb:setString(getlocal("activity_fzjk_btn"))
        self.hitBtn:setEnabled(false)
    end
end

function acFzjkDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_fzjk_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
