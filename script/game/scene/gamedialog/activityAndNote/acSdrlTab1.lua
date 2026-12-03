acSdrlTab1 = commonDialog:new()

function acSdrlTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.todayIdx = 1
    
    return nc
end

function acSdrlTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acSdrlTab1:initTableView()
    local acVo = acSdrlVoApi:getAcVo()
    
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160 - 10))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    backSprite:setScaleX((G_VisibleSizeWidth - 40) / backSprite:getContentSize().width)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acSdrlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195 - 10))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_sdrl_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275 - 10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_sdrl_tab1_notice4"), " ", getlocal("activity_sdrl_tab1_notice3", {}), " ", getlocal("activity_sdrl_tab1_notice2"), " ", getlocal("activity_sdrl_tab1_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20 - 10))
    self.bgLayer:addChild(menuDesc, 1)

    local ssize=G_getLS(18,16)
    ------------------------------------------------------------------------
    local midLeftBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSdrl_little_bg.png", CCRect(260, 30, 1, 1), function()end)
    midLeftBg:setContentSize(CCSizeMake(290, 129))
    midLeftBg:setAnchorPoint(ccp(0, 1))
    midLeftBg:setPosition(ccp(20, G_VisibleSizeHeight - 270 - 25 - 5))
    self.bgLayer:addChild(midLeftBg)
    
    local titleLeftLb = GetTTFLabel(getlocal("activity_sdrl_tab1_mid_left_title", {}), ssize)
    titleLeftLb:setAnchorPoint(ccp(0, 0.5))
    titleLeftLb:setPosition(ccp(22, G_VisibleSizeHeight - 288 - 20 - 5))
    self.bgLayer:addChild(titleLeftLb)
    
    local t = {name = getlocal(propCfg[acVo.needItem].name), desc = propCfg[acVo.needItem].description, pic = propCfg[acVo.needItem].icon, iconbg = propCfg[acVo.needItem].iconbg}
    local picIcon = G_getItemIcon(t, 80, true, self.layerNum)
    picIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    picIcon:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(picIcon)
    picIcon:setPosition(ccp(65, G_VisibleSizeHeight - 350 - 25 - 5))
    
    local numLabel = GetTTFLabel("x"..0, 20)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(picIcon:getContentSize().width, 0)
    picIcon:addChild(numLabel, 1)
    self.numLabel = numLabel
    
    local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    picLbBg:setAnchorPoint(ccp(1, 0))
    picLbBg:setPosition(ccp(picIcon:getContentSize().width, 0))
    picIcon:addChild(picLbBg)
    picLbBg:setContentSize(CCSizeMake(numLabel:getContentSize().width + 5, 18))
    
    local leftDescLb = GetTTFLabelWrap(getlocal(t.desc), ssize, CCSizeMake(200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    leftDescLb:setAnchorPoint(ccp(0, 0.5))
    leftDescLb:setPosition(ccp(112, G_VisibleSizeHeight - 327 - 45 - 5))
    self.bgLayer:addChild(leftDescLb)
    
    ------------------------------------------------------------------------
    local midRightBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSdrl_little_bg.png", CCRect(260, 30, 1, 1), function()end)
    midRightBg:setContentSize(CCSizeMake(290, 129))
    midRightBg:setAnchorPoint(ccp(1, 1))
    midRightBg:setPosition(ccp(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 270 - 25 - 5))
    self.bgLayer:addChild(midRightBg)
    
    local picIcon = G_getItemIcon(t, 80, true, self.layerNum)
    picIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    picIcon:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(picIcon)
    picIcon:setPosition(ccp(381, G_VisibleSizeHeight - 350 - 25 - 5))
    
    local numLabel = GetTTFLabel("x"..acVo.signGet, 20)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(picIcon:getContentSize().width, 0)
    picIcon:addChild(numLabel, 1)
    
    local picLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    picLbBg:setAnchorPoint(ccp(1, 0))
    picLbBg:setPosition(ccp(picIcon:getContentSize().width, 0))
    picIcon:addChild(picLbBg)
    picLbBg:setContentSize(CCSizeMake(numLabel:getContentSize().width + 5, 18))
    
    local titleRightLb = GetTTFLabel(getlocal("activity_sdrl_tab1_mid_right_title", {}), ssize)
    titleRightLb:setAnchorPoint(ccp(0, 0.5))
    titleRightLb:setPosition(ccp(340, G_VisibleSizeHeight - 288 - 20 - 5))
    self.bgLayer:addChild(titleRightLb)
    self.titleRightLb = titleRightLb
    
    local signUpLb = GetTTFLabel(getlocal("signDay", {}), ssize)
    signUpLb:setAnchorPoint(ccp(0.5, 0.5))
    signUpLb:setPosition(ccp(G_VisibleSizeWidth - 110, G_VisibleSizeHeight - 380 - 25 - 5))
    self.bgLayer:addChild(signUpLb)
    self.signUpLb = signUpLb
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        local dayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "sdrl_signin")
            if ret == true then
                acVo:updateSpecialData(sData.data.sdrl)
                FormatItem2(sData.data.sdrl.reward, true, true)
                -- smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_sdrl_tab2_signup_success"), 30)
                acSdrlVoApi:daDian(1)
                self:updateUI()
            end
        end
        socketHelper:sdrl_signin(dayIdx, getRewardCallback)
    end
    local btnItem = GetButtonItem("acZjbjd_btn1.png", "acZjbjd_btn2.png", "acZjbjd_btn1.png", btnCallback, nil, getlocal("signBtn"), 18, 6)
    btnItem:setScaleX(140 / btnItem:getContentSize().width)
    btnItem:setScaleY(60 / btnItem:getContentSize().height)
    self.signBtn = btnItem
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 110, G_VisibleSizeHeight - 342 - 20 - 5))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    ------------------------------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 400 - 20 - 40), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acSdrlTab1:eventHandler(handler, fn, idx, cel)
    self.cellHeight = 136
    if fn == "numberOfCellsInTableView" then
        local acVo = acSdrlVoApi:getAcVo()
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 20, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, self.cellHeight - 5))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local acVo = acSdrlVoApi:getAcVo()
        local cfg = acVo.taskList[idx + 1]
        local user = acVo.tasks[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight - 5))
        itemBg:setPosition(0, 5)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        if(cfg.type == 1)then
            local t = {name = getlocal(propCfg[acVo.needItem].name), desc = propCfg[acVo.needItem].description, pic = propCfg[acVo.needItem].icon, iconbg = nil}--propCfg[acVo.needItem].iconBg}
            local picIcon = G_getItemIcon(t, 80, true, self.layerNum)
            picIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            picIcon:setAnchorPoint(ccp(0, 0.5))
            backSprie:addChild(picIcon)
            picIcon:setPosition(ccp(20, self.cellHeight / 2))
            
            local descLb = GetTTFLabelWrap(getlocal("activity_sdrl_tab1_task_1_"..acVo.taskLib[user[1]].id), 18, CCSizeMake(450, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0, 0.5))
            descLb:setPosition(ccp(120, self.cellHeight / 2))
            backSprie:addChild(descLb)
        else
            local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
            titleBg:setPosition(0, self.cellHeight)
            titleBg:setAnchorPoint(ccp(0, 1))
            backSprie:addChild(titleBg)
            
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            
            local award = FormatItem(cfg.r, true, true)
            for j = 1, #award do
                local icon, iconScale = G_getItemIcon(award[j], 65, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(15 + (j - 1) * 70, 50))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end
            
            local btnType = 1 --1不可 2可 3已
            local btnStr = ""
            local type3Num = 0
            if(cfg.type == 2)then
                local descLb = GetTTFLabelWrap(getlocal("activity_sdrl_tab1_task_2", {user[2], cfg.limit}), 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
                descLb:setPosition(20, self.cellHeight - 20)
                descLb:setAnchorPoint(ccp(0, 0.5))
                backSprie:addChild(descLb)
                
                local subLb = GetTTFLabel(getlocal("daily_award_tip_3", {cfg.price}), 20)
                subLb:setAnchorPoint(ccp(0.5, 0.5))
                subLb:setPosition(ccp(510, 110))
                backSprie:addChild(subLb)
                
                btnStr = getlocal("buy")
                if(user[2] < cfg.limit)then
                    btnType = 2
                end
            elseif(cfg.type == 3)then -- 修改这里同时要修改acSdrlVoApi的canReward函数
                local curGems, curNeed = 0, 0
                local canGetTimes = 0
                if(user[2] < 1)then
                    curGems = user[1]
                    curNeed = cfg.gems
                    if(curGems >= curNeed) then
                        canGetTimes = math.min(cfg.max - user[2], 1 + math.floor((curGems - curNeed) / cfg.step))
                    end
                else
                    curGems = user[1] - cfg.gems - (user[2] - 1) * cfg.step
                    curNeed = cfg.step--cfg.gems + user[2] * cfg.step
                    canGetTimes = math.min(cfg.max - user[2], math.floor(curGems / cfg.step))
                end
                local descLb = GetTTFLabelWrap(getlocal("activity_sdrl_tab1_task_3", {curGems, curNeed}), 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
                descLb:setPosition(20, self.cellHeight - 20)
                descLb:setAnchorPoint(ccp(0, 0.5))
                backSprie:addChild(descLb)
                
                local subLb = GetTTFLabel(getlocal("activity_sdrl_tab1_task_3_sub", {cfg.max - user[2]}), 20)
                subLb:setAnchorPoint(ccp(0.5, 0.5))
                subLb:setPosition(ccp(510, 110))
                backSprie:addChild(subLb)
                
                btnStr = getlocal("daily_scene_get")
                if(canGetTimes > 0 and user[2] < cfg.max)then
                    btnType = 2
                end
                
                type3Num = canGetTimes
            end
            
            local function listBtnCallback()
                PlayEffect(audioCfg.mouseClick)
                
                if(cfg.type == 2)then
                    if playerVo.gems < cfg.price then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughGem"), 30)
                        return
                    end
                    
                    local function goBuy(useNum)
                        local function getRewardCallback(fn, serverdata)
                            local ret, sData = base:checkServerData(serverdata)
                            print_r(sData, "sdrl_buy")
                            if ret == true then
                                acVo:updateSpecialData(sData.data.sdrl)
                                FormatItem2(sData.data.sdrl.reward, true, true)
                                playerVoApi:setGems(playerVoApi:getGems() - cfg.price * useNum)
                                acSdrlVoApi:daDian(2, useNum)
                                self:updateUI()
                            end
                        end
                        socketHelper:sdrl_buy(useNum, getRewardCallback)
                    end
                    local maxNum = math.min(cfg.limit - user[2], math.floor(playerVo.gems / cfg.price))
                    smallDialog:showUsePropsDialog2("TankInforPanel.png", CCSizeMake(550, 550), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, award[1], goBuy, maxNum, true, "activity_czzj_need_point", cfg.price)
                elseif(cfg.type == 3)then
                    local function getRewardCallback(fn, serverdata)
                        local ret, sData = base:checkServerData(serverdata)
                        print_r(sData, "sdrl_prize")
                        if ret == true then
                            acVo:updateSpecialData(sData.data.sdrl)
                            FormatItem2(sData.data.sdrl.reward, true, true)
                            acSdrlVoApi:daDian(3, type3Num)
                            self:updateUI()
                        end
                    end
                    socketHelper:sdrl_prize(type3Num, getRewardCallback)
                end
            end
            local btnItem
            -- if(btnType == 1)then
            btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
            -- else
            --     btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, " ", G_t8)
            -- end
            btnItem:setScaleX(140 / btnItem:getContentSize().width)
            btnItem:setScaleY(63 / btnItem:getContentSize().height)
            local btnMenu = CCMenu:createWithItem(btnItem);
            btnMenu:setPosition(ccp(510, 60))
            btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
            backSprie:addChild(btnMenu)
            
            local btnLabel = GetTTFLabel(btnStr, 25)
            btnLabel:setAnchorPoint(ccp(0.5, 0.5))
            btnLabel:setPosition(510, 60)
            backSprie:addChild(btnLabel, 1)
            
            if(btnType == 2)then
                btnItem:setEnabled(true)
            else
                btnItem:setEnabled(false)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        -- local recordPoint = self.tv:getRecordPoint()
        -- print (recordPoint.y)
    end
end

function acSdrlTab1:updateUI()
    local acVo = acSdrlVoApi:getAcVo()
    self.tv:reloadData()
    self.numLabel:setString("x"..bagVoApi:getItemNumId(tonumber(RemoveFirstChar(acVo.needItem))))
    
    local dayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    self.titleRightLb:setString(getlocal("activity_sdrl_tab1_mid_right_title", {dayIdx, #acVo.signin}))
    local function getSignDayNum()
        local dayNum = 0
        for k, v in pairs(acVo.signin) do
            if(v == 1)then
                dayNum = dayNum + 1
            end
        end
        return dayNum
    end
    self.signUpLb:setString(getlocal("signDay", {getSignDayNum()}))
    
    local signBtnLb = tolua.cast(self.signBtn:getChildByTag(6), "CCLabelTTF")
    if(acVo.signin[dayIdx] ~= nil and acVo.signin[dayIdx] == 0)then -- 可签到
        self.signBtn:setEnabled(true)
        signBtnLb:setString(getlocal("signBtn"))
    elseif(acVo.signin[dayIdx] ~= nil and acVo.signin[dayIdx] == 1)then --已签到
        self.signBtn:setEnabled(false)
        signBtnLb:setString(getlocal("activity_sdrl_tab1_signed_btn"))
    else
        self.signBtn:setEnabled(false)
        signBtnLb:setString(getlocal("signBtn"))
    end
end

function acSdrlTab1:tick()
    local vo = acSdrlVoApi:getAcVo()
    if not G_isToday(vo.t) then
        local function realSwitchSubTab(fn, cfg)
            local ret, sData = base:checkServerData(cfg)
            if ret == true and sData.data.sdrl then
                acSdrlVoApi:updateData(sData.data.sdrl)
                self:updateUI()
            end
        end
        socketHelper:sdrl_refresh(realSwitchSubTab)
    end
end

function acSdrlTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
