acScczDialog = commonDialog:new()

function acScczDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.timesLbs = {}
    
    return nc;
end

function acScczDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acScczDialog:initTableView()
    self.panelLineBg:setVisible(false)
    if(self.bgLayer == nil)then
        return
    end
    
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/acFzjk_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 73 - 10))
    -- bottomBg:setScaleX((G_VisibleSizeWidth - 50) / bottomBg:getContentSize().width)
    self.bgLayer:addChild(bottomBg)
    
    -- local picSp = CCSprite:createWithSpriteFrameName("acSccz_pic.png")
    -- picSp:setAnchorPoint(ccp(1, 0.5))
    -- picSp:setPosition(ccp(245, G_VisibleSizeHeight - 200))
    -- self.bgLayer:addChild(picSp)
    
    local acVo = acScczVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") .. " "..timeStr, 20)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(435, G_VisibleSizeHeight - 140 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(340, 154), getlocal("activity_sccz_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(265, G_VisibleSizeHeight - 420 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_sccz_notice3"), " ", getlocal("activity_sccz_notice2"), " ", getlocal("activity_sccz_notice1"), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 34, G_VisibleSizeHeight - 120 + 10))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("activity_sccz_up_title", {3}), 30)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(440, G_VisibleSizeHeight - 222 - 10))
    self.bgLayer:addChild(titleLb)
    titleLb:setColor(G_PropertyColor23)
    
    local function hitCallback(...)
        PlayEffect(audioCfg.mouseClick)
        self:daDian(#acVo.shopList + 1)
        G_goToDialog("gb", self.layerNum, true)
    end
    local hitBtn = GetButtonItem("acFzjk_btn1.png", "acFzjk_btn2.png", "acFzjk_btn1.png", hitCallback, 6, getlocal("activity_pjdhk_down_btn"), 25, 9)
    hitBtn:setAnchorPoint(ccp(0.5, 0.5))
    self.hitBtn = hitBtn
    local hitMenu = CCMenu:createWithItem(hitBtn)
    hitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    hitMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 510 - 10))
    self.bgLayer:addChild(hitMenu)
    
    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                print_r(sData, "getReportLog")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_sccz_log_tip"), 30)
                    do return end
                end
                
                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        if v[2] then
                            desc = getlocal("activity_zjbjd_bottom_btn_txt", {v[2]})
                        end
                        reward = {}
                        for m, n in pairs(v[3]) do
                            for kk, vv in pairs(FormatItem(n)) do
                                table.insert(reward, vv)
                            end
                        end
                        local colorTb = {nil, G_ColorYellowPro, nil}
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_sccz_log_tip"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:sccz_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acSdrl_log_btn1.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(50 / logSp:getContentSize().width)
    logSp:setAnchorPoint(ccp(1, 0.5))
    logSp:setPosition(G_VisibleSizeWidth - 15, G_VisibleSizeHeight - 566 - 10)
    self.bgLayer:addChild(logSp, 1)
    
    local function VIPlbRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "VIPlbRefreshCallback")
        if ret == true then
            local acVo = acScczVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.sccz)
            self:initVIPlbDialog()
        end
    end
    socketHelper:sccz_refresh(VIPlbRefreshCallback)
end

function acScczDialog:initVIPlbDialog()
    local acVo = acScczVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local midTitleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
    midTitleBg:setPosition(ccp(15, G_VisibleSizeHeight - 586))
    midTitleBg:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(midTitleBg)
    
    local midTitleLb = GetTTFLabel(getlocal("activity_sccz_bottom_title"), G_t4)
    midTitleLb:setAnchorPoint(ccp(0, 0.5))
    midTitleLb:setPosition(ccp(15 + 20, G_VisibleSizeHeight - 586))
    self.bgLayer:addChild(midTitleLb)
    midTitleLb:setColor(G_textColor)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 610 - 20), nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(10, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acScczDialog:eventHandler(handler, fn, idx, cel)
    local cellHeight = 220
    local acVo = acScczVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return math.ceil(#acVo.shopList / 3)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth, cellHeight)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local intervalX = 220
        for i = 1, 3 do
            local listIdx = idx * 3 + i
            if(acVo.shopList[listIdx])then
                local bkg = CCSprite:createWithSpriteFrameName("ac_double112018_itemBkg.png")
                bkg:setPosition(ccp(5 + intervalX * (i - 1), 0))
                bkg:setAnchorPoint(ccp(0, 0))
                cell:addChild(bkg)
                
                local cfg = acVo.shopList[listIdx]
                local timesLb = GetTTFLabel(cfg.limit - acVo.bnum[listIdx] .. "/"..cfg.limit, G_t5)
                timesLb:setAnchorPoint(ccp(0.5, 0))
                timesLb:setPosition(91 + intervalX * (i - 1), 175)
                cell:addChild(timesLb, 1)
                self.timesLbs[listIdx] = timesLb
                
                local reward = FormatItem(cfg.r)[1]
                local award = {key = reward.key, name = getlocal("activity_sccz_box_name", {reward.name}), desc = "activity_sccz_buy_desc", pic = "openYear_box_p3334.png", iconbg = "Icon_BG.png", num = 1}
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        local t = G_clone(award)
                        t.desc = getlocal("activity_sccz_box_desc", {reward.num, reward.name, cfg.poolSection[1], cfg.poolSection[2], reward.name})
                        propInfoDialog:create(sceneGame, t, self.layerNum + 1, true)
                        return true
                    else
                        return false
                    end
                end
                local icon, iconScale, iconBg = G_getItemIcon(award, 80, false, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(91 + intervalX * (i - 1), 135)
                cell:addChild(icon)
                
                local numLabel = GetTTFLabel("x" ..award.num, 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 5, 5)
                icon:addChild(numLabel, 1)
                
                local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
                picLbBg:setAnchorPoint(ccp(1, 0))
                picLbBg:setPosition(ccp(icon:getContentSize().width - 5, 5))
                icon:addChild(picLbBg)
                picLbBg:setContentSize(CCSizeMake(numLabel:getContentSize().width + 5, 18))
                
                local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldSp:setScale(30 / goldSp:getContentSize().width)
                goldSp:setAnchorPoint(ccp(1, 0.5))
                goldSp:setPosition(ccp(91 - 5 + intervalX * (i - 1), 75))
                cell:addChild(goldSp)
                
                local priceLb2 = GetTTFLabel(cfg.value, 20)
                priceLb2:setAnchorPoint(ccp(0, 0.5))
                priceLb2:setPosition(ccp(91 - 5 + intervalX * (i - 1), 75))
                cell:addChild(priceLb2)
                
                local function checkTvScroll1()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                
                local function directBuy()
                    if(checkTvScroll1() == false)then
                        return
                    end
                    PlayEffect(audioCfg.mouseClick)
                    
                    if(cfg.limit - acVo.bnum[listIdx] < 1)then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_xpzp_tab2_prop_not_enough"), 30)
                        return
                    end
                    
                    if(playerVoApi:getGems() < cfg.value)then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                        return
                    end
                    
                    local function confirmBuy()
                        local useNum = 1
                        local function getRewardCallback(fn, serverdata)
                            local ret, sData = base:checkServerData(serverdata)
                            print_r(sData, "sccz_shop")
                            if ret == true then
                                acVo:updateSpecialData(sData.data.sccz)
                                FormatItem2(sData.data.sccz.r, true, true)
                                self:daDian(listIdx)
                                playerVoApi:setGems(playerVoApi:getGems() - useNum * cfg.value)
                                -- smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("serverwar_get_point")..sData.data.gejpt.getscore, 30)
                                self:updateUI()
                            end
                        end
                        socketHelper:sccz_shop(listIdx, useNum, getRewardCallback)
                    end
                    smallDialog:new():initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmBuy, getlocal("dialog_title_prompt"), getlocal("activity_tyczsd_confirm_buy"), nil, self.layerNum + 1)
                    -- local maxNum = math.min(cfg.limit - acVo.bnum[listIdx], math.floor(playerVoApi:getGems() / cfg.value))
                    -- smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, award, buyCallback, maxNum, true, "activity_czzj_need_point", cfg.value)
                end
                local buyItem1 = GetButtonItem("acPdd_btn1.png", "acPdd_btn2.png", "acPdd_btn1.png", directBuy, 1, getlocal("buy", {}), 25)
                -- buyItem1:setScale(0.85)
                buyItem1:setAnchorPoint(ccp(0.5, 0.5))
                local buyBtn1 = CCMenu:createWithItem(buyItem1)
                buyBtn1:setPosition(ccp(92 + intervalX * (i - 1), 38))
                buyBtn1:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                cell:addChild(buyBtn1)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acScczDialog:updateUI()
    local acVo = acScczVoApi:getAcVo()
    
    for i = 1, #acVo.shopList do
        local cfg = acVo.shopList[i]
        self.timesLbs[i]:setString(cfg.limit - acVo.bnum[i] .. "/"..cfg.limit)
    end
    
end

function acScczDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acScczDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_sccz_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
