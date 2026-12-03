--tableviewLayer
local newPageLayer = {
    
}

function newPageLayer:new()
    local nc = {
        layerNum = nil,
        bgLayer = nil,
        size = nil,
        pos = nil,
        previousPos = nil,
        scrollLayer = nil,
        cellSize = nil,
        originX = 0,
        index = 0,
        cellNum = 0,
        cellInterval = 30,
        scale = 0,
        sType = 0,
        sprites = {},
        smooth = 0.15,
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function newPageLayer:touchEvent(fn, x, y, touch)
    local pos = self.pos
    local rect = self.size
    if fn == "began" then
        if(x > pos.x and y > pos.y and x < (pos.x + rect.width) and y < (pos.y + rect.height))then
            self.previousPos = ccp(x, y)
            self.scrollLayer:stopAllActions()
            self.scrollLayer:setPositionX(G_VisibleSizeWidth / 2 - self.cellSize.width / 2 - self.cellSize.width * (self.index - 1))
            self.originX = self.scrollLayer:getPositionX()
            return true
        end
        return false
    elseif fn == "moved" then
        self.scrollLayer:setPosition(ccp(self.scrollLayer:getPositionX() + (x - self.previousPos.x), self.scrollLayer:getPositionY()--[[+(y-self.previousPos.y)]]))
        
        self.previousPos = ccp(x, y)
    elseif fn == "ended" then
        local moveDistance = self.scrollLayer:getPositionX() - self.originX
        local moveStep = G_roundOff(moveDistance / self.cellSize.width)
        
        if(moveDistance < 5 and moveDistance > -5)then -- 点击而不是拖动
            if(x > G_VisibleSizeWidth * (4 / 5) and self.index + 1 <= self.cellNum)then -- 向左滑动一格
                self.index = self.index + 1
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX - self.cellSize.width * 1, self.scrollLayer:getPositionY())))
            elseif(x < G_VisibleSizeWidth * (1 / 5) and self.index - 1 >= 1)then -- 向右滑动一格
                self.index = self.index - 1
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX + self.cellSize.width * 1, self.scrollLayer:getPositionY())))
            else
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX, self.scrollLayer:getPositionY())))
            end
        else
            if(self.index - moveStep > self.cellNum)then -- 向左拖动到头
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(G_VisibleSizeWidth / 2 - self.size.width + self.cellSize.width / 2, self.scrollLayer:getPositionY())))
                self.index = self.cellNum
            elseif(self.index - moveStep < 1)then -- 向右拖动到头
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(G_VisibleSizeWidth / 2 - self.cellSize.width / 2, self.scrollLayer:getPositionY())))
                self.index = 1
            else
                self.index = self.index - moveStep
                self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(self.originX + self.cellSize.width * moveStep, self.scrollLayer:getPositionY())))
            end
        end
        
        self.callback(self.index)
    end
end

-- 该控件只能使用左下角为锚点 pos:接收触摸事件的区域原点
function newPageLayer:initTableViewLayer(pos, size, pages, callback, touchPrior)
    self.callback = callback
    self.pos = pos
    self.index = 1
    self.scale = scale
    self.sType = sType
    
    self.cellInterval = 10
    self.size = CCSizeMake((size.width) * #pages, size.height)
    self.cellSize = CCSizeMake(size.width, size.height)
    self.cellNum = #pages
    
    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setContentSize(self.size)
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler, false, touchPrior, false)
    self.scrollLayer:setTouchPriority(touchPrior)
    self.scrollLayer:setPositionX(G_VisibleSizeWidth / 2 - self.cellSize.width / 2)
    
    for i = 1, self.cellNum do
        pages[i]:setPosition((i - 1) * self.cellSize.width + self.cellSize.width / 2, self.cellSize.height / 2)
        self.scrollLayer:addChild(pages[i], 1)
    end
    
    local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(1, 1, 1, 1), function ()end)
    infoBgSp:setContentSize(self.size)
    infoBgSp:setAnchorPoint(ccp(0, 0))
    infoBgSp:setPosition(ccp(0, 0))
    infoBgSp:setVisible(false)
    
    self.scrollLayer:addChild(infoBgSp)
    
    self.bgLayer = CCLayer:create()
    self.bgLayer:addChild(self.scrollLayer)
    
    return self.bgLayer
end



function newPageLayer:setIndex(index)
    self.scrollLayer:stopAllActions()
    self.index = index
    self.scrollLayer:runAction(CCMoveTo:create(self.smooth, ccp(G_VisibleSizeWidth / 2 - self.cellSize.width / 2 - self.cellSize.width * (index - 1), self.scrollLayer:getPositionY())))
end

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

acWwyfDialogFullSrc = commonDialog:new()

function acWwyfDialogFullSrc:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    self.curIdx = 1
    self.pageBtn = {}
    self.pageBtnCur = {}
    
    self.actionSign = {0, 0, 0, 0, 0}-- 0未播放动画 1已播放
    self.textBgs = {{}, {}, {}, {}, {}}
    self.textLbs = {{}, {}, {}, {}, {}}
    self.jpgBgTb = {}
    
    G_ap("public/acCND21/acCND21")
    G_ap("public/acNewUI")
    -- spriteController:addPlist("public/acTthq/acTthqImage.plist")--领取道具背景框 acWwyf_cell1 acCND21_wwyf_rewardBg1
    -- spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")
    spriteController:addPlist("public/acAnniversary5/anniversary5Images.plist") --文字背景框 ac_xllc_txtBkg.png acCND21_wwyf_txtBg
    spriteController:addTexture("public/acAnniversary5/anniversary5Images.png")
    spriteController:addPlist("public/acAnniversary5/wxtmImages.plist") --页签dot ac_wxtm_dotLight
    spriteController:addTexture("public/acAnniversary5/wxtmImages.png")
    return nc;
end

function acWwyfDialogFullSrc:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.panelLineBg:setVisible(false)
    
    local acVo = acWwyfVoApi:getAcVo()
    if(playerVoApi:getPlayerLevel() < acVo.levelLimit)then
        local titleLb = GetTTFLabel(getlocal("activity_wwyf_level", {acVo.levelLimit}), 30)
        titleLb:setAnchorPoint(ccp(0.5, 0.5))
        titleLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(495, 495)))
        self.bgLayer:addChild(titleLb, 11)
        -- titleLb:setColor(ccc3(255, 255, 255))
        
        local function taskBtnCallback(tag, object)
            PlayEffect(audioCfg.mouseClick)
            G_goToDialog("cn", self.layerNum + 1, true)
        end
        local taskBtn = GetButtonItem("ac_common_btn1.png", "ac_common_btn2.png", "ac_common_btn2.png", taskBtnCallback, 6, getlocal("ac_anniversary2_Up"), 24, 7)
        taskBtn:setAnchorPoint(ccp(0.5, 0.5))
        local taskMenu = CCMenu:createWithItem(taskBtn)
        taskMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 20)
        taskMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(595, 595)))
        self.bgLayer:addChild(taskMenu, 11)
        
        local maskBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
        local rect = CCSizeMake(G_SW, G_SH)
        maskBg:setContentSize(rect)
        maskBg:setPosition(ccp(G_SW / 2, G_SH-80))
        maskBg:setAnchorPoint(ccp(0.5, 1))
        self.bgLayer:addChild(maskBg, 10)
        maskBg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
    end
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "ac_newBkg.jpg", {anchorCcp=ccp(0.5,0), childNum=0})
    local timeBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "acCND21_wwyf_timeBg.png", {anchorCcp=ccp(0.5,1), childNum=10})
    local temp1,temp2 = G_addAcTime(timeBg, acVo.st, acVo.acEt, ccp(G_getW(timeBg)/2,G_getH(timeBg)/2+12), {anchorCcp=ccp(0.5,0.5), type=1,fColor=ccc3(255,255,255)})
    temp1:setColor(ccc3(255,255,255))
    temp2:setColor(ccc3(255,255,255))
    -- G_addInfoBtn(timeBg, self.layerNum, ccp(G_getW(timeBg)-10,G_getH(timeBg)/2), 3, "ac_wwyf_info",{anchorCcp=ccp(1,0.5)})
    
    -------------------------------------------------------------------
    
    local function wwyfRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "wwyfRefreshCallback")
        if ret == true then
            local acVo = acWwyfVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.wwyf)
            self:initWwyfDialog()
        end
    end
    socketHelper:wwyf_refresh(wwyfRefreshCallback)
end

function acWwyfDialogFullSrc:initWwyfDialog()

    local bgWidth = 594
    local bgHeight = 537

    local acVo = acWwyfVoApi:getAcVo()
    local pos = ccp(0, G_VisibleSizeHeight - self:getYPos(167, 167) - bgHeight)
    -- clipper距离世界坐标原点的位置(因为控件从self.bgLayer的子节点变为clipper的子节点,所以需要根据clipper的位置向回调整控件显示坐标,触摸区域坐标不变)
    local clipperSizeOffset = CCSizeMake(G_VisibleSizeWidth / 2 - bgWidth / 2, G_VisibleSizeHeight - self:getYPos(167, 167) - bgHeight)
    
    local clipper = CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0, 0))
    clipper:setInverted(false)
    local stencilLeft = CCDrawNode:getAPolygon(CCSizeMake(bgWidth, bgHeight), 1, 1)
    clipper:setStencil(stencilLeft) --遮罩
    clipper:setPosition(ccp(clipperSizeOffset.width, clipperSizeOffset.height))
    self.bgLayer:addChild(clipper,1)
    
    local pages = {}
    for i = 1, #acVo.careerList do
        local page = CCLayer:create()
        self:initPage(page, i)
        table.insert(pages, page)
    end
    
    local function pageMoveCallback(idx)
        if(self.curIdx ~= idx)then
            self.curIdx = idx
            print(idx)
            
            self:refreshPageSign(idx)
        end
    end
    
    local tbLayer1 = newPageLayer:new()
    local size = CCSizeMake(bgWidth, bgHeight)
    local cellLayer = tbLayer1:initTableViewLayer(pos, size, pages, pageMoveCallback, -(self.layerNum - 1) * 20 - 4)
    cellLayer:ignoreAnchorPointForPosition(false)
    cellLayer:setAnchorPoint(ccp(0, 0))
    cellLayer:setPosition(pos.x - clipperSizeOffset.width, pos.y - clipperSizeOffset.height)
    clipper:addChild(cellLayer)
    
    -------------------------------------------------------------------
    
    local function clickPageHandler(object, name, tag)
        local idx = tag - 1000
        self.curIdx = idx
        tbLayer1:setIndex(idx)
        
        self:refreshPageSign(idx)
    end
    for i = 1, #acVo.careerList do

        local pageBtn = LuaCCSprite:createWithSpriteFrameName("acCND21_wwyf_dotLight.png", clickPageHandler)
        pageBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        pageBtn:setPosition(227 + (i - 1) * 50, G_VisibleSizeHeight - self:getYPos(658, 658))
        self.bgLayer:addChild(pageBtn, 3)
        pageBtn:setVisible(false)
        pageBtn:setTag(i + 1000)
        self.pageBtn[i] = pageBtn
        
        local pageBtnCur = CCSprite:createWithSpriteFrameName("acCND21_wwyf_dotDark.png")
        pageBtnCur:setPosition(227 + (i - 1) * 50, G_VisibleSizeHeight - self:getYPos(658, 658))
        self.bgLayer:addChild(pageBtnCur,2)
        self.pageBtnCur[i] = pageBtnCur
    end
    
    local arrow1 = CCSprite:createWithSpriteFrameName("acCND21_wwyf_Rarrow.png")
    arrow1:setScaleX(-1)
    arrow1:setPosition(55, G_VisibleSizeHeight - self:getYPos(482, 482))
    self.bgLayer:addChild(arrow1,1)
    self.arrow1 = arrow1
    
    local arrow2 = CCSprite:createWithSpriteFrameName("acCND21_wwyf_Rarrow.png")
    arrow2:setPosition(G_VisibleSizeWidth - 55, G_VisibleSizeHeight - self:getYPos(482, 482))
    self.bgLayer:addChild(arrow2,1)
    self.arrow2 = arrow2
    
    -------------------------------------------------------------------
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local leftBg = LuaCCSprite:createWithSpriteFrameName("acCND21_wwyf_rewardBg1.png",function ()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    leftBg:setAnchorPoint(ccp(0, 1))
    leftBg:setPosition(10, G_VisibleSizeHeight - self:getYPos(700, 700))
    self.bgLayer:addChild(leftBg,1)
    
    local leftTitle = GetTTFLabel(getlocal("activity_wwyf_left_title"), 20)
    leftTitle:setAnchorPoint(ccp(0.5, 0.5))
    leftTitle:setPosition(158, G_VisibleSizeHeight - self:getYPos(715, 715))
    self.bgLayer:addChild(leftTitle, 2)
    
    local function leftBtnCallback(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local function wwyfRewardCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            print_r(sData, "wwyfRewardCallback")
            if ret == true then
                acVo:updateSpecialData(sData.data.wwyf)
                
                FormatItem2(sData.data.wwyf.reward, true, true)
                self:updateUI()

                -- 购买几次  打点
                G_dadian2("wwyf_rewardTimes_"..self.curIdx,1)
            end
        end
        socketHelper:wwyf_careerreward(self.curIdx, wwyfRewardCallback)
    end
    local bottomLeftBtn = GetButtonItem("newUI_btn3.png", "newUI_btn3.png", "newUI_btn3.png", leftBtnCallback, 401, getlocal("ac_anniversary2_btn_get"), 20, 402)
    bottomLeftBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.bottomLeftBtn = bottomLeftBtn
    local bottomLeftMenu = CCMenu:createWithItem(bottomLeftBtn)
    bottomLeftMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomLeftMenu:setPosition(ccp(158, G_VisibleSizeHeight - self:getYPos(930, 930)))
    self.bgLayer:addChild(bottomLeftMenu,2)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local rightBg = LuaCCSprite:createWithSpriteFrameName("acCND21_wwyf_rewardBg2.png",function ()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCSprite:createWithSpriteFrameName("acWwyf_cell2.png")
    rightBg:setAnchorPoint(ccp(1, 1))
    rightBg:setPosition(G_SW-10, G_VisibleSizeHeight - self:getYPos(700, 700))
    self.bgLayer:addChild(rightBg,1)
    
    local rightTitle = GetTTFLabel(getlocal("activity_wwyf_right_title"), 20)
    rightTitle:setAnchorPoint(ccp(0.5, 0.5))
    rightTitle:setPosition(481, G_VisibleSizeHeight - self:getYPos(715, 715))
    self.bgLayer:addChild(rightTitle, 2)
    
    local function rightBtnCallback(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local function wwyfBuy(...)
            local function wwyfRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "wwyfRewardCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.wwyf)
                    
                    FormatItem2(sData.data.wwyf.reward, true, true)
                    self:updateUI()
                    
                    playerVoApi:setGems(playerVoApi:getGems() - tonumber(acVo.giftList[self.curIdx].price))
                
                    -- 购买几次  打点
                    G_dadian2("wwyf_buyTimes_"..self.curIdx,1)
                end
            end
            socketHelper:wwyf_gift(self.curIdx, wwyfRewardCallback)
        end
        
        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function confirmBuy(...)
            if playerVo.gems < tonumber(acVo.giftList[self.curIdx].price) then
                local num = tonumber(acVo.giftList[self.curIdx].price) - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {tonumber(acVo.giftList[self.curIdx].price), playerVo.gems, num}), nil, self.layerNum + 1)
            else
                wwyfBuy()
            end
        end
        local smallD = smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmBuy, getlocal("dialog_title_prompt"), getlocal("activity_wwyf_buy_gift", {acVo.giftList[self.curIdx].price}), nil, self.layerNum + 1)
    end
    local bottomRightBtn = GetButtonItem("newUI_btn2.png", "newUI_btn2.png", "newUI_btn2.png", rightBtnCallback, 501, getlocal("buy"), 20, 502)
    bottomRightBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.bottomRightBtn = bottomRightBtn
    local bottomRightMenu = CCMenu:createWithItem(bottomRightBtn)
    bottomRightMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomRightMenu:setPosition(ccp(481, G_VisibleSizeHeight - self:getYPos(930, 930)))
    self.bgLayer:addChild(bottomRightMenu,2)
    
    -- 今天是活动第几天
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    print("todayIdx", todayIdx)
    self.curIdx = math.min(todayIdx, #acVo.careerList)
    self:refreshPageSign(self.curIdx)
    tbLayer1:setIndex(self.curIdx)
end

function acWwyfDialogFullSrc:refreshReward(idx)
    local acVo = acWwyfVoApi:getAcVo()
    for i = 1, 3 do
        local sp = tolua.cast(self.bgLayer:getChildByTag(10000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
    end
    
    local careerData = acVo.careerList[idx].r
    local reward = FormatItem(careerData, true)
    local startPosOffset = 0
    if(#reward == 2)then
        startPosOffset = 32
    end
    for j = 1, #reward do
        local icon, iconScale = G_getItemIcon(reward[j], 65, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(60 + startPosOffset + (j - 1) * 68, G_VisibleSizeHeight - self:getYPos(790, 790)))
        self.bgLayer:addChild(icon,2)
        icon:setTag(10000 + j)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(reward[j].num), 18 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 0)
        icon:addChild(numLabel, 1)
    end
    
    for i = 1, 3 do
        local sp = tolua.cast(self.bgLayer:getChildByTag(20000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
    end
    local giftData = acVo.giftList[idx].r
    local reward = FormatItem(giftData, true)
    if(#reward == 2)then
        startPosOffset = 32
    end
    for j = 1, #reward do
        local icon, iconScale = G_getItemIcon(reward[j], 65, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(378 + startPosOffset + (j - 1) * 68, G_VisibleSizeHeight - self:getYPos(790, 790)))
        self.bgLayer:addChild(icon,2)
        icon:setTag(20000 + j)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(reward[j].num), 18 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 0)
        icon:addChild(numLabel, 1)
    end
    
    for i = 1, 2 do
        local sp = tolua.cast(self.bgLayer:getChildByTag(30000 + i), "CCSprite")
        if(sp)then
            sp:removeFromParentAndCleanup(true)
        end
    end
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(oneGemsSp,2)
    oneGemsSp:setPosition(ccp(485, G_VisibleSizeHeight - self:getYPos(882, 882)))
    oneGemsSp:setTag(30001)
    
    local oneCostLb = GetTTFLabel(acVo.giftList[idx].price, 20)
    oneCostLb:setAnchorPoint(ccp(1, 0.5))
    oneCostLb:setTag(30002)
    self.bgLayer:addChild(oneCostLb,2)
    oneCostLb:setPosition(ccp(485, G_VisibleSizeHeight - self:getYPos(882, 882)))
    
    -- 今天是活动第几天
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    
    local btnOne = self.bottomLeftBtn
    local btnLbOne = tolua.cast(self.bottomLeftBtn:getChildByTag(402), "CCLabelTTF")
    local btnTwo = self.bottomRightBtn
    local btnLbTwo = tolua.cast(self.bottomRightBtn:getChildByTag(502), "CCLabelTTF")
    
    print("cjlaaa ", self.curIdx, todayIdx)
    if(acVo.cr[self.curIdx] == 1)then
        btnOne:setEnabled(false)
        btnLbOne:setString(getlocal("activity_hadReward"))
    elseif(self.curIdx > todayIdx)then
        btnOne:setEnabled(false)
        btnLbOne:setString(getlocal("receivereward_nostart"))
    else
        btnOne:setEnabled(true)
        btnLbOne:setString(getlocal("ac_anniversary2_btn_get"))
    end
    
    if(acVo.gt[self.curIdx] == 1)then --已领取
        btnTwo:setEnabled(false)
        btnLbTwo:setString(getlocal("hasBuy"))
    elseif(self.curIdx < todayIdx)then
        btnTwo:setEnabled(false)
        btnLbTwo:setString(getlocal("activity_bindcontinueRecharge_over"))
    elseif(self.curIdx > todayIdx)then
        btnTwo:setEnabled(false)
        btnLbTwo:setString(getlocal("receivereward_nostart"))
    elseif(self.curIdx == todayIdx and acVo.gt[self.curIdx] == 0)then --今日未领取
        btnTwo:setEnabled(true)
        btnLbTwo:setString(getlocal("buy"))
    end
end

function acWwyfDialogFullSrc:refreshPageSign(idx)
    for k, v in pairs(self.pageBtn) do
        v:setVisible(false)
    end
    self.pageBtn[idx]:setVisible(true)
    
    for k, v in pairs(self.jpgBgTb) do
        v:setVisible(false)
    end
    self.jpgBgTb[idx]:setVisible(true)
    
    if(idx == 1)then
        self.arrow1:setVisible(false)
    else
        self.arrow1:setVisible(true)
    end
    
    local acVo = acWwyfVoApi:getAcVo()
    if(idx >= #acVo.careerList)then
        self.arrow2:setVisible(false)
    else
        self.arrow2:setVisible(true)
    end
    self:refreshReward(idx)
    
    if(self.actionSign[idx] == 0)then
        for i = 1, 3 do
            local delay = CCDelayTime:create(0.5 * (i - 1))
            local scale = CCScaleTo:create(0.5, 1)
            local acArr = CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(scale)
            local seq = CCSequence:create(acArr)
            self.textBgs[idx][i]:runAction(seq)
            
            local delay = CCDelayTime:create(0.5 + 0.5 * (i - 1))
            local fade = CCFadeTo:create(0.5, 255)
            local acArr = CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(fade)
            local seq = CCSequence:create(acArr)
            self.textLbs[idx][i]:runAction(seq)
        end
        self.actionSign[idx] = 1
    end
end

function acWwyfDialogFullSrc:initPage(parent, i)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgIndex = i
    local textPosTb = {ccp(-185, 200),ccp(175, 210),ccp(170, 60)}
    if i==2 then
        textPosTb = {ccp(-185, 200),ccp(180, -20),ccp(30, -160)}
    elseif i==4 then
        textPosTb = {ccp(-185, 200),ccp(-170, -160),ccp(160, 200)}
    elseif i==3 or i==5 then
        textPosTb = {ccp(-185, 180),ccp(170, 200),ccp(-170, -70)}
    end
    local bg = CCSprite:create("public/acTthq/acWwyf_v2_bg"..bgIndex..".jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_SW / 2, G_SH - 80)
    self.bgLayer:addChild(bg)
    self.jpgBgTb[i] = bg
    bg:setVisible(false)

    -- 原点为层的正中心点
    local acVo = acWwyfVoApi:getAcVo()
    
    local textBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acCND21_wwyf_txtBg.png", CCRect(72, 16, 1, 2),function () end)
    textBg1:setAnchorPoint(ccp(0.5, 0.5))
    textBg1:setPosition(textPosTb[1])
    parent:addChild(textBg1,1)
    self.textBgs[i][1] = textBg1
    
    local function format(num)
        if num < 10 then
            return "0" .. num
        else
            return num
        end
    end
    
    local time
    local flag = true
    if(i == 1)then
        time = acVo.ca[i][1]
    elseif(i == 2)then
        if(next(acVo.ca[i]) == nil)then
            time = base.serverTime
            flag = false
        else
            time = acVo.ca[i][1]
        end
    elseif(i == 4 or i == 3)then
        time = base.serverTime
    else
        time = base.serverTime
    end
    local timeTab = os.date("*t", time)
    local text1 = getlocal("activity_wwyf_text"..i.."_1", {format(timeTab.year), format(timeTab.month), format(timeTab.day), format(timeTab.hour), format(timeTab.min)})
    
    local textLb1 = GetTTFLabelWrap(text1, G_getLS(20,16), CCSizeMake(130, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    textLb1:setAnchorPoint(ccp(0.5, 0.5))
    textLb1:setPosition(textPosTb[1])
    parent:addChild(textLb1, 2)
    -- textLb1:setColor(ccc3(149, 89, 3))
    self.textLbs[i][1] = textLb1
    if i>2 then
        textBg1:setVisible(false)
        textLb1:setVisible(false)
    end

    textBg1:setContentSize(CCSizeMake(textLb1:getContentSize().width+60,math.max(textLb1:getContentSize().height+40,textBg1:getContentSize().height)))
    
    local textBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("acCND21_wwyf_txtBg.png", CCRect(72, 16, 1, 2),function () end)
    textBg2:setAnchorPoint(ccp(0.5, 0.5))
    textBg2:setPosition(textPosTb[2])
    parent:addChild(textBg2,1)
    self.textBgs[i][2] = textBg2
    
    local data = ""
    if(i == 1)then
        data = ""
    elseif(i == 2)then
        data = acVo.ca[i][2]
    elseif(i == 3)then
        data = acVo.ca[i][1]
    elseif(i == 4)then
        data = acVo.ca[i][1]
        if(data == 0)then
            flag = false
        end
    elseif(i == 5)then
        data = acVo.ca[i][1]
    end
    
    local textType1 = 2
    if(flag == false)then
        textType1 = 4
    end
    local textLb2 = GetTTFLabelWrap(getlocal("activity_wwyf_text"..i.."_"..textType1, {data}), G_getLS(20,16), CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    textLb2:setAnchorPoint(ccp(0.5, 0.5))
    textLb2:setPosition(textPosTb[2])
    parent:addChild(textLb2, 2)
    self.textLbs[i][2] = textLb2
    textBg2:setContentSize(CCSizeMake(textLb2:getContentSize().width+60,math.max(textLb2:getContentSize().height+40,textBg2:getContentSize().height)))
    
    local textBg3 = LuaCCScale9Sprite:createWithSpriteFrameName("acCND21_wwyf_txtBg.png", CCRect(72, 16, 1, 2),function () end)
    textBg3:setAnchorPoint(ccp(0.5, 0.5))
    textBg3:setPosition(textPosTb[3])
    parent:addChild(textBg3,1)
    self.textBgs[i][3] = textBg3
    
    local textType2 = 3
    if(flag == false)then
        textType2 = 5
    end
    local textLb3 = GetTTFLabelWrap(getlocal("activity_wwyf_text"..i.."_"..textType2), G_getLS(20,16), CCSizeMake(150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    textLb3:setAnchorPoint(ccp(0.5, 0.5))
    textLb3:setPosition(textPosTb[3])
    parent:addChild(textLb3, 2)
    self.textLbs[i][3] = textLb3
    textBg3:setContentSize(CCSizeMake(textLb3:getContentSize().width+60,math.max(textLb3:getContentSize().height+40,textBg3:getContentSize().height)))
    
    for j = 1, 3 do
        self.textBgs[i][j]:setScale(0.01)
        self.textLbs[i][j]:setOpacity(0)
    end
end

function acWwyfDialogFullSrc:getYPos(s4, s5)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    do return s4 + yPosOffset / 2 end

    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acWwyfDialogFullSrc:updateUI()
    self:refreshReward(self.curIdx)
end

function acWwyfDialogFullSrc:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")
    spriteController:removePlist("public/acAnniversary5/wxtmImages.plist") --页签dot ac_wxtm_dotLight
    spriteController:removeTexture("public/acAnniversary5/wxtmImages.png")
end

function acWwyfDialogFullSrc:hideMainUI()

end

function acWwyfDialogFullSrc:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "activity_sjbleijichongzhi_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
