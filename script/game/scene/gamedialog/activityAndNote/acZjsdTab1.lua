acZjsdTab1 = commonDialog:new()

function acZjsdTab1:new(gotoTab2Func)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    self.gotoTab2Func = gotoTab2Func
    
    return nc
end

function acZjsdTab1:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acZjsdTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acZjsdVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acZjsdTab1:initView()
    local acVo = acZjsdVoApi:getAcVo()
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acZjsdVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_zjsd_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_zjsd_tab1_notice5"), " ", getlocal("activity_zjsd_tab1_notice4"), " ", getlocal("activity_zjsd_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_zjsd_tab1_notice2"), " ", getlocal("activity_zjsd_tab1_notice1"), " "}
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20))
    self.bgLayer:addChild(menuDesc, 1)
    
    -----------------------------------------------------------------------------------
    local scoreLb = GetTTFLabel(getlocal("activity_zjsd_a1_name") .. ":" .. acVo.zjsd_a1, 22)
    scoreLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(scoreLb)
    scoreLb:setPosition(ccp(G_VisibleSizeWidth / 2 + 5, G_VisibleSizeHeight - 308))
    self.scoreLb = scoreLb

    local s1BgSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    s1BgSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1BgSp)
    s1BgSp:setPosition(ccp(G_VisibleSizeWidth / 2 - scoreLb:getContentSize().width / 2 - 5, G_VisibleSizeHeight - 308))
    s1BgSp:setScale(40 / s1BgSp:getContentSize().width)
    
    local t = {name = getlocal("activity_zjsd_a1_name"), desc = "activity_zjsd_a1_desc", pic = "acZjsd_zjsd_a1.png", iconbg = "Icon_BG.png"}
    local s1Sp = G_getItemIcon(t, 40, true, self.layerNum)
    s1Sp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    s1Sp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(s1Sp)
    s1Sp:setPosition(ccp(G_VisibleSizeWidth / 2 - scoreLb:getContentSize().width / 2 - 5, G_VisibleSizeHeight - 308))
    -- s1Sp:setScale(40/s1Sp:getContentSize().width)
end

function acZjsdTab1:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 340 - 30 + 10), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(20, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self.tvOriginPoint = self.tv:getRecordPoint()
    self:updateUI()
end

function acZjsdTab1:eventHandler(handler, fn, idx, cel)
    self.cellHeight = 146
    if fn == "numberOfCellsInTableView" then
        local acVo = acZjsdVoApi:getAcVo()
        return #acVo.taskList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 128))
        backSprie:setPosition(ccp(0, 128 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        backSprie:setOpacity(0)
        
        local acVo = acZjsdVoApi:getAcVo()
        local data = acVo.taskList[idx + 1]
        
        local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 140))
        itemBg:setPosition(0, 0)
        itemBg:setAnchorPoint(ccp(0, 0))
        backSprie:addChild(itemBg)
        
        local titleBg = LuaCCSprite:createWithSpriteFrameName("acxscz_t2.png", function()end)
        titleBg:setPosition(0, 140)
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local strDesc = getlocal("activity_zjsd_"..data.type, {data.num})
        local descLb = GetTTFLabelWrap(strDesc, 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(20, 140 - 26 + 5)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        -- descLb:setColor(ccc3(101, 227, 254))
        
        local scheduleStr = getlocal("activity_zjsd_schedule", {acVo.tk[idx + 1][1], data.num})
        local descLb = GetTTFLabel(scheduleStr, 20)
        descLb:setPosition(G_VisibleSizeWidth - 30 - 20 - 10, 128 - 26 + 5)
        descLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(descLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(data.r)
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
        
        local isGet = acVo.tk[idx + 1][2]
        local btnType = 1 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_heartOfIron_goto")
        if(acVo.tk[idx + 1][1] >= data.num and isGet == 0)then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif(isGet == 1)then --已领取
            btnStr = getlocal("activity_hadReward")
            btnType = 3
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(btnType == 1)then
                -- acZjsdVoApi:daDian(idx + 1)
                G_closeAllCommonDialog()
                G_goToDialog("pl", self.layerNum + 1, true)
                -- planeVoApi:showMainDialog(4, 2)
                acZjsdVoApi:daDian(idx+1)
            elseif(btnType == 2)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "listBtnCallback")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.zjsd)
                        acZjsdVoApi:daDian(#acVo.taskList + idx+1)
                        FormatItem2(sData.data.zjsd.reward, true, true)
                        -- acZjsdVoApi:daDian(#acVo.taskList + idx + 1)
                        self:updateUI()
                    end
                end
                socketHelper:zjsd_treward(idx + 1, getRewardCallback)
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
        
        if(btnType == 3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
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

function acZjsdTab1:updateUI()
    local acVo = acZjsdVoApi:getAcVo()
    self.scoreLb:setString(getlocal("activity_zjsd_a1_name") .. ":" .. acVo.zjsd_a1)
    
    local curShowIdx = 0
    for i = 1, #acVo.tk do
        if(acVo.tk[i][1] >= acVo.taskList[i].num and acVo.tk[i][2] == 0)then -- 可领取且未领取
            curShowIdx = i - 1
            break
        end
    end
    
    local curShowIdx = #acVo.taskList - curShowIdx
    local hideNum = math.ceil((-self.tvOriginPoint.y) / self.cellHeight)
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    -- print("cjlaaa ", curShowIdx, #acVo.taskList - hideNum, hideNum, self.tvOriginPoint.y)
    if(curShowIdx > #acVo.taskList - hideNum)then
        recordPoint.y = self.tvOriginPoint.y + (#acVo.taskList - curShowIdx) * self.cellHeight
        self.tv:recoverToRecordPoint(recordPoint)
    else
        recordPoint.y = 0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acZjsdTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
