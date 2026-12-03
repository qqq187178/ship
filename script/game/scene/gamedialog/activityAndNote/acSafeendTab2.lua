acSafeendTab2 = commonDialog:new()

function acSafeendTab2:new(gotoHandler)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.gotoHandler = gotoHandler
    return nc
end 

function acSafeendTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end
function acSafeendTab2:updateUI()
    local acVo = acSafeendVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acSafeendTab2:initTableView()
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
    backSprie:setContentSize(CCSizeMake(600,100))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie)

    local acVo = acSafeendVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, 20)
    messageLabel:setAnchorPoint(ccp(0, 0.5))
    messageLabel:setPosition(ccp(G_getLS(160,120), G_VisibleSizeHeight - 180))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_PropertyColor26)

    local showItem = FormatItem(acVo.taskExtra)[1]
    local desTv, desLabel = G_LabelTableView(CCSizeMake(350, 70), getlocal("activity_safeend_desc2",{showItem.name}), 18, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(160, G_VisibleSizeHeight - 265))
    -- desTv:setAnchorPoint(ccp(0,0.5))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(5)
    -- desLabel:setColor(G_PropertyColor26)
    -- desLabel:setFontSize(20)

    local icon, iconScale = G_getItemIcon(showItem, 80, true, self.layerNum)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(40,G_VisibleSizeHeight-210)
    self.bgLayer:addChild(icon)

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)

        local tabStr = {" ", getlocal("activity_safeend_notice2_2"), " ", getlocal("activity_safeend_notice1_2", {showItem.name}), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil} 
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 55, G_VisibleSizeHeight - 200 + 10))
    self.bgLayer:addChild(menuDesc)
    -------------------------------------------------------------------
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 280 - 20), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, 35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acSafeendTab2:eventHandler(handler, fn, idx, cel)
    self.cellHeght = 150
    local acVo = acSafeendVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(acVo.taskList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png", CCRect(20, 20, 10, 10), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeght - 5))
        backSprie:setPosition(ccp((G_VisibleSizeWidth - 60) / 2, self.cellHeght / 2))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)

        local listType = acVo.taskList[idx + 1][1].type
        local data = acVo.task[listType]
        local cfg = acVo.taskList[idx + 1][data.p]

        local cmSize = 25
        if G_isLongLanguage() == true then
            cmSize = 20
        end
        local titleLb = GetTTFLabelWrap(getlocal("activity_safeend_task_"..listType, {data.cur, data.con}), cmSize,CCSizeMake(550,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0, 1))
        titleLb:setPosition(ccp(10, self.cellHeght - 10))
        -- titleLb:setColor(G_ColorYellowPro)
        backSprie:addChild(titleLb)

        local proLb = GetTTFLabel(getlocal("ac_catchmouse_tab2_progress"), 22)
        proLb:setAnchorPoint(ccp(1, 0))
        proLb:setPosition(ccp(backSprie:getContentSize().width - 80, 75))
        backSprie:addChild(proLb)

        for i = 1, #acVo.taskList[idx + 1] do
            local picName = "acCM_mouse_t1.png"
            if i <= data.p then
                picName = "acCM_mouse_t2.png"
            end
            local picSp = CCSprite:createWithSpriteFrameName(picName)
            backSprie:addChild(picSp)
            picSp:setAnchorPoint(ccp(0, 0))
            picSp:setPosition(ccp(proLb:getPositionX() + 5 + (i - 1) * (picSp:getContentSize().width + 2), proLb:getPositionY() + 6))
        end

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        for k, v in pairs(FormatItem(cfg.reward)) do
            local icon, iconScale
            icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(10 + (k - 1) * 90, self.cellHeght * 0.5 - 20)
            backSprie:addChild(icon)
            local numLb = GetTTFLabel("x"..FormatNumber(v.num), 20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setTag(88)
            numLb:setScale(1 / iconScale)
            numLb:setPosition(icon:getContentSize().width - 5, 5)
            icon:addChild(numLb)
            -- G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88)
        end

        local function onClick(tag, object)
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end 
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                PlayEffect(audioCfg.mouseClick)
            end

            local function realSwitchSubTab(fn, serverData)
                local ret, sData = base:checkServerData(serverData)
                print_r(sData, "realSwitchSubTab")
                if ret == true and sData.data then
                    if(data.p>=3)then
                        acSafeendVoApi:daDian(2+idx+1)
                    end
                    acVo:updateSpecialData(sData.data)
                    local award = FormatItem(sData.data.reward, true)
                    for k, v in pairs(award) do
                        if v.type == "h" then
                            heroVoApi:addSoul(v.key, v.num)
                        else
                            G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), nil, true)
                        end
                    end
                    G_showRewardTip(award, true)
                    self:updateUI()
                end
            end
            socketHelper:safeend_taskreward(cfg.type, data.p, realSwitchSubTab)
        end

        local function gotoFun(tag, object)
            -- self.gotoHandler()
            G_closeAllCommonDialog()
            planeVoApi:showMainDialog(4)
        end

        local function clkHandler(tag, object)
            if data.r == 0 then
                gotoFun(tag, object)
            elseif data.r == 1 then
                onClick(tag, object)
            end
        end

        local btnStr = ""
        if data.r == 0 then
            btnStr = getlocal("activity_heartOfIron_goto")
        elseif data.r == 1 then
            btnStr = getlocal("superEquipLimit_tab1_drawBtn")
        elseif data.r == 2 then
            btnStr = getlocal("activity_wanshengjiedazuozhan_complete")
        end
        local buyItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall.png", clkHandler, idx, btnStr, 25)
        buyItem:setScale(0.8)
        buyItem:setAnchorPoint(ccp(0.5, 0))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth - 135, 15))
        buyBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        backSprie:addChild(buyBtn)

        if data.r == 2 then
            buyItem:setEnabled(false)
        else
            buyItem:setEnabled(true)
        end

        cell:addChild(backSprie, 1)
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acSafeendTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
