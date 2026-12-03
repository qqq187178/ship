acCztgTab1 = commonDialog:new()

function acCztgTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.curPage = 1
    self.todayIdx = 1
    self.noticeSps = {}
    
    return nc
end

function acCztgTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acCztgTab1:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acCztgTab1:initView()
    local acVo = acCztgVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local aliExistOffset = 0
    if(acVo.aliExist == 2)then
        aliExistOffset = 75
    end
    
    -- local function bgClick(...)
    -- end
    local backSprite = CCSprite:createWithSpriteFrameName("acCztg_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 150 - 10 + aliExistOffset))
    -- backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acCztgVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") .. "\n"..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(437, G_VisibleSizeHeight - 227 - 10 + aliExistOffset))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(380, 90), getlocal("activity_cztg_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(230, G_VisibleSizeHeight - 368 - 10 + aliExistOffset))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_cztg_tab1_notice3"), " ", getlocal("activity_cztg_tab1_notice2"), " ", getlocal("activity_cztg_tab1_notice1"), " "}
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
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 205 + 5 + aliExistOffset))
    self.bgLayer:addChild(menuDesc)
    
    ------------------------------------------------------------------
    
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_cardFrame.png", CCRect(1, 1, 8, 8), function()end)
    maskSp:setAnchorPoint(ccp(0, 0))
    maskSp:setPosition(ccp(20, 20))
    self.bgLayer:addChild(maskSp, 10)
    maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 460 - 25 + aliExistOffset))
    maskSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6);
    
    local maskLb = GetTTFLabelWrap(getlocal("activity_cztg_qf_notice", {acVo.playerNum[self.curPage]}), G_t16, CCSizeMake(560, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setPosition(ccp(maskSp:getContentSize().width / 2, maskSp:getContentSize().height / 2))
    maskSp:addChild(maskLb, 10)
    
    ------------------------------------------------------------------
    local function setBtnVisible(idx)
        for i = 1, 4 do
            local btnDown = tolua.cast(self.bgLayer:getChildByTag(1000 + i), "CCSprite")
            btnDown:setVisible(false)
        end
        local btnDown = tolua.cast(self.bgLayer:getChildByTag(idx + 1000), "CCSprite")
        btnDown:setVisible(true)
        
        if(acVo.pnum < acVo.playerNum[self.curPage])then
            maskSp:setPositionX(20)
            maskLb:setString(getlocal("activity_cztg_qf_notice", {acVo.playerNum[self.curPage]}))
        else
            maskSp:setPositionX(99999)
        end
    end
    local function boxClickHandler(object, name, tag)
        if(self.curPage == tag - 1000)then
            return
        end
        self.curPage = tag - 1000
        setBtnVisible(self.curPage)
        print(self.curPage)
        self:updateUI()
    end
    
    local startPosX = 20
    local startPosY = G_VisibleSizeHeight - 408 + aliExistOffset
    local interval = 149
    local subTitle = "activity_cztg_tab1_subtab"
    for i = 1, 4 do
        local btn = CCSprite:createWithSpriteFrameName("tabBtnBig.png")
        btn:setAnchorPoint(ccp(0, 1))
        btn:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btn)
        btn:setScaleX(149 / btn:getContentSize().width)
        btn:setScaleY(54 / btn:getContentSize().height)
        
        local btnDown = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png", boxClickHandler)
        btnDown:setAnchorPoint(ccp(0, 1))
        btnDown:setTag(1000 + i)
        btnDown:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btnDown)
        btnDown:setScaleX(149 / btnDown:getContentSize().width)
        btnDown:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        btnDown:setScaleY(54 / btnDown:getContentSize().height)
        
        local btnLb = GetTTFLabelWrap(getlocal(subTitle, {acVo.playerNum[i]}), G_getLS(20,16), CCSizeMake(130, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        btnLb:setAnchorPoint(ccp(0.5, 0.5))
        btnLb:setPosition(ccp(startPosX + interval * (i - 1) + 75, startPosY - 25))
        self.bgLayer:addChild(btnLb, 1)
        
        local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        noticeSp:setAnchorPoint(ccp(1, 1))
        noticeSp:setPosition(ccp(btnDown:getPositionX() + interval, btnDown:getPositionY()))
        self.bgLayer:addChild(noticeSp, 10)
        self.noticeSps[i] = noticeSp
    end
    
    self.todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    if(self.todayIdx > #acVo.list1)then
        self.todayIdx = #acVo.list1
    end
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 460 - 25 + aliExistOffset), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    setBtnVisible(self.curPage)
    self.tvOriginPoint = self.tv:getRecordPoint()
    self:updateUI()
end

function acCztgTab1:eventHandler(handler, fn, idx, cel)
    local acVo = acCztgVoApi:getAcVo()
    local cfgData = acVo.list1[self.todayIdx][self.curPage]
    local userData = acVo.stask[self.curPage]
    self.cellHeight = 146
    if fn == "numberOfCellsInTableView" then
        return #cfgData
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, 128))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local cfg = cfgData[idx + 1]
        local user = userData[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight - 5))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
        titleBg:setPosition(0, self.cellHeight - 5)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        -- local titleBg = LuaCCSprite:createWithSpriteFrameName("acxscz_t2.png", function()end)
        -- titleBg:setPosition(0, 140)
        -- titleBg:setAnchorPoint(ccp(0, 1))
        -- backSprie:addChild(titleBg)
        
        -- local scheduleStr = getlocal("activity_zjbjd_schedule", {user[3], cfg.num})
        -- local descLb = GetTTFLabel(scheduleStr, 20)
        -- descLb:setPosition(G_VisibleSizeWidth - 30 - 20 - 10, 128 - 26 + 5)
        -- descLb:setAnchorPoint(ccp(1, 0.5))
        -- backSprie:addChild(descLb)
        
        local strDesc = getlocal("activity_cztg_"..cfg.type, {acVo.gems, cfg.num})
        if(cfg.type == "qf")then
            strDesc = getlocal("activity_cztg_"..cfg.type, {acVo.pnum, cfg.num})
        elseif(cfg.type == "jt")then
            strDesc = getlocal("activity_cztg_"..cfg.type, {acVo.legion, cfg.num})
        end
        local descLb = GetTTFLabelWrap(strDesc, G_t4, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, 140 - 26 + 10)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r)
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
        
        local btnStr, btnType
        local isGet = user
        btnType = 1 --1前往 2可领取 3已领取
        btnStr = getlocal("activity_heartOfIron_goto")
        if(isGet == 1)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 2)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                G_closeAllCommonDialog()
                G_goToDialog("gb", self.layerNum + 1, true)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "cztg_treward")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.cztg)
                        FormatItem2(sData.data.cztg.r, true, true)
                        acCztgVoApi:daDian(self.todayIdx, 1, self.curPage, idx + 1)
                        self:updateUI()
                    end
                end
                socketHelper:cztg_sreward(1, self.curPage, idx + 1, getRewardCallback)
            end
        end
        local btnItem
        if(btnType == 1)then
            btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", listBtnCallback, nil, " ", G_t8)
        else
            btnItem = GetButtonItem("allianceshare_green.png", "allianceshare_green2.png", "allianceshare_green2.png", listBtnCallback, nil, " ", G_t8)
        end
        btnItem:setScaleX(140 / btnItem:getContentSize().width)
        btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(510, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 25)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(510, 45)
        backSprie:addChild(btnLabel, 1)
        
        if(btnType == 1)then -- 前往
            btnItem:setEnabled(true)
        elseif(btnType == 2)then -- 可领取
            btnItem:setEnabled(true)
        elseif(btnType == 3)then -- 已领取
            btnItem:setEnabled(false)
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

function acCztgTab1:tick()
    if acCztgVoApi:isEnd() == true then
        self:close()
        do return end
    end
    
    local vo = acCztgVoApi:getAcVo()
    if not G_isToday(vo.time) then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.cztg then
                acCztgVoApi:updateData(sData.data.cztg)
                self:updateUI()
            end
        end
        socketHelper:cztg_refresh(realSwitchSubTab)
    end
end

function acCztgTab1:updateUI()
    local acVo = acCztgVoApi:getAcVo()
    
    self.tv:reloadData()
    
    for k, v in pairs(acVo.stask) do
        if(self.noticeSps and self.noticeSps[k])then
            self.noticeSps[k]:setVisible(false)
            if(v[1] ~= 0)then
                for kk, vv in pairs(v) do
                    if(vv == 1)then
                        self.noticeSps[k]:setVisible(true)
                        break
                    end
                end
            end
        end
    end
end

function acCztgTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
