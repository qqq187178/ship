acLjczsjbDialog = commonDialog:new()

function acLjczsjbDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.award = {}
    
    self.needSetList = true
    self.cellHeight = 67
    self.tvHeight = 200
    
    self.timesLbs = {}
    self.chooseSPs = {}
    
    return nc;
    
end

function acLjczsjbDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    self.closeBtnItem:setVisible(false)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 90))
    self.panelLineBg:setContentSize(CCSizeMake(600, 850))
    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(108, 130))
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(touchDialogBg)
    
    -- local bigBg = LuaCCScale9Sprite:createWithSpriteFrameName("acLjtscz_bg.png", CCRect(0, 71, 618, 12), function()end)
    -- bigBg:setContentSize(CCSizeMake(618, G_VisibleSizeHeight - self:getYPos(30 + 15, 65 + 70)))
    local bigBg = CCSprite:createWithSpriteFrameName("acSjb_bg.png")
    bigBg:setAnchorPoint(ccp(0.5, 1))
    bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(78, 100)))
    bigBg:setScaleY((G_VisibleSizeHeight - self:getYPos(78 + 75, 100 + 130)) / bigBg:getContentSize().height)
    self.bgLayer:addChild(bigBg)
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("acSjb_exit.png", "acSjb_exit.png", "acSjb_exit.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(1, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth, G_VisibleSizeHeight - self:getYPos(110, 130)))
    self.bgLayer:addChild(exitMenu, 1)
    
    local logoSp = CCSprite:createWithSpriteFrameName("acSjb_logo.png")
    logoSp:setAnchorPoint(ccp(0, 0.5))
    logoSp:setPosition(ccp(0, G_VisibleSizeHeight - self:getYPos(95, 120)))
    self.bgLayer:addChild(logoSp, 1)
    
    -------------------------------------------------------------------
    
    local function ljczsjbRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "ljczsjbRefreshCallback")
        if ret == true then
            local acVo = acLjczsjbVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.ljczsjb)
            self:initLjczsjbDialog()
        end
    end
    socketHelper:ljczsjb_refresh(ljczsjbRefreshCallback)
end

function acLjczsjbDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acLjczsjbDialog:initLjczsjbDialog()
    if self.bgLayer==nil then
        do return end
    end
    local acVo = acLjczsjbVoApi:getAcVo()
    
    local upBg = CCSprite:createWithSpriteFrameName("acSjb_up_bg.jpg")
    upBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(upBg)
    upBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(138, 160)))
    
    local midDescLb = GetTTFLabel(getlocal(""), G_t5)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(340, 360)))
    self.bgLayer:addChild(midDescLb)
    
    local todayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    print("todayIdx", todayIdx)
    
    local startPoint = 138
    local interval = 184
    local date = G_getWeeTs(acVo.st) -- 活动开始日子
    local startDay = 0 --每阶段起始那天
    local endDay = acVo.days[1] --每阶段结束那天
    local todayState = 0 -- 今天属于第几阶段
    for i = 1, #acVo.days do
        local curStateLb = GetTTFLabel(getlocal(""), G_t4)
        curStateLb:setPosition(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(150, 175))
        curStateLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(curStateLb)
        
        local chooseSP = CCSprite:createWithSpriteFrameName("acSjb_up_btn_choose.png")
        chooseSP:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(chooseSP, 1)
        chooseSP:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(222, 244)))
        chooseSP:setVisible(false)
        self.chooseSPs[i] = chooseSP
        
        -- print(todayIdx, startDay, endDay)
        if(todayIdx > startDay and todayIdx <= endDay)then
            self.showType = i
            self.chooseSPs[self.showType]:setVisible(true)
            todayState = i
            midDescLb:setString(getlocal("activity_ljczsjb_desc2"))
            curStateLb:setString(getlocal("activity_ljczsjb_desc2"))
        elseif(todayIdx <= startDay)then
            curStateLb:setString(getlocal("activity_ljczsjb_desc1"))
        elseif(todayIdx > endDay)then
            curStateLb:setString(getlocal("activity_ljczsjb_desc3"))
        end
        if(i ~= #acVo.days)then
            startDay = startDay + acVo.days[i]
            endDay = endDay + acVo.days[i + 1]
        end
        
        local function touch(tag, object)
            PlayEffect(audioCfg.mouseClick)
            
            self.showType = i
            -- local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            -- recordPoint.y=0
            -- self.tv:recoverToRecordPoint(recordPoint)
            
            print(tag, todayState)
            if(tag == todayState)then
                midDescLb:setString(getlocal("activity_ljczsjb_desc2"))
            elseif(todayState < tag)then
                midDescLb:setString(getlocal("activity_ljczsjb_desc1"))
            elseif(todayState > tag)then
                midDescLb:setString(getlocal("activity_ljczsjb_desc3"))
            end
            
            for j = 1, #acVo.days do
                self.chooseSPs[j]:setVisible(false)
            end
            self.chooseSPs[self.showType]:setVisible(true)
        end
        local buyBtn = GetButtonItem("acSjb_up_btn.png", "acSjb_up_btn.png", "acSjb_up_btn.png", touch, i, getlocal("activity_ljczsjb_state"..i), 22, 0)
        buyBtn:setAnchorPoint(ccp(0.5, 0.5))
        -- buyBtn:setScaleX(130 / buyBtn:getContentSize().width)
        -- buyBtn:setScaleY(56 / buyBtn:getContentSize().height)
        local buyMenu = CCMenu:createWithItem(buyBtn)
        buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        buyMenu:setPosition(ccp(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(222, 244)))
        self.bgLayer:addChild(buyMenu)
        
        date = date + 86400 * acVo.days[i] - 1
        local descLb = GetTTFLabel(getlocal("activity_ljczsjb_end_time", {G_getDataTimeStr(date, false, true)}), G_t15)
        descLb:setPosition(startPoint + (i - 1) * interval, G_VisibleSizeHeight - self:getYPos(287, 310))
        descLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(descLb)
    end
    
    -- 不在活动日子内特殊处理
    if(self.showType == nil)then
        self.showType = #acVo.days
        self.chooseSPs[self.showType]:setVisible(true)
        todayState = self.showType + 1
        midDescLb:setString(getlocal("activity_ljczsjb_desc3"))
    end
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("activity_ljczsjb_notice3"), " ", getlocal("activity_ljczsjb_notice2"), " ", getlocal("activity_ljczsjb_notice1"), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("acSjb_info.png", "acSjb_info_Down.png", "acSjb_info.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 46, G_VisibleSizeHeight - self:getYPos(294, 315)-40))
    self.bgLayer:addChild(menuDesc)
    
    self:initTableView1()
    self:updateUI()
end

function acLjczsjbDialog:initTableView1()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - self:getYPos(350 + 90, 376 + 140)), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, self:getYPos(85, 140)))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acLjczsjbDialog:eventHandler(handler, fn, idx, cel)
    local acVo = acLjczsjbVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.steps[self.showType]
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, 160)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acSjb_list_bg.png", CCRect(10, 10, 90, 90), function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, 160 - 25))
        backSprie:setPosition(ccp(0, 160 / 2))
        backSprie:setAnchorPoint(ccp(0, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(backSprie, 1)
        
        local upBg = CCSprite:createWithSpriteFrameName("acSjb_list_title_bg.png")
        upBg:setAnchorPoint(ccp(0.5, 1))
        cell:addChild(upBg)
        upBg:setPosition(ccp(0, 160 - 13))
        upBg:setScaleY(42 / upBg:getContentSize().height)
        upBg:setScaleX(backSprie:getContentSize().width / upBg:getContentSize().width)
        
        local data = acVo.steps[self.showType][idx + 1]
        
        local descLb = GetTTFLabel(getlocal("activity_ljczsjb_list_desc"), G_getLS(G_t28,18))
        descLb:setPosition(25, 160 - 45)
        descLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb)
        
        local descLb1 = GetTTFLabel(getlocal("activity_ljczsjb_list_desc1", {data.rechargeNum}), G_getLS(G_t4,18))
        descLb1:setPosition(descLb:getPositionX()+descLb:getContentSize().width, 160 - 45)
        descLb1:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(descLb1)
        
        local descRightLb = GetTTFLabel(getlocal("activity_ljczsjb_list_progress", {acVo.chargeInfo[self.showType], data.rechargeNum}), G_getLS(G_t5,18))
        descRightLb:setPosition(550, 160 - 45)
        descRightLb:setAnchorPoint(ccp(1, 0.5))
        backSprie:addChild(descRightLb)
        
        local awardLb = GetTTFLabel(getlocal("award"), G_getLS(G_t5,18))
        awardLb:setPosition(66, 43)
        awardLb:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:addChild(awardLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(data.gift)
        -- local vipItem = {num=data.vippoint,desc="activity_feedback_vip_item_desc",type="u",name=getlocal("activity_feedback_vip_item_name")--[[,iconbg="Icon_BG.png"]],pic="acFeedback_vipIcon.png"}
        -- table.insert(award,1,vipItem)
        -- print_r(award)
        for j = 1, #award do
            -- award[j].num = math.floor(award[j].num*(1+vipPlus))
            local icon, iconScale = G_getItemIcon(award[j], 60, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(120 + (j - 1) * 70, 45))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end
        
        local function getListRewardCallback(...)
            PlayEffect(audioCfg.mouseClick)
            
            local function ljczsjbRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "ljczsjbRewardCallback")
                if ret == true then
                    acVo:updateSpecialData(sData.data.ljczsjb)
                    
                    if(self.showType == 1)then
                        self:daDian(idx + 1)
                    elseif(self.showType == 2)then
                        self:daDian(idx + 1 + #acVo.steps[1])
                    elseif(self.showType == 3)then
                        self:daDian(idx + 1 + #acVo.steps[1] + #acVo.steps[2])
                    end
                    
                    local award = {}
                    for k, v in pairs(sData.data.ljczsjb.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(award, obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                    G_showRewardTip(award, true)
                    self:updateUI()
                end
            end
            socketHelper:ljczsjb_reward(self.showType, idx + 1, ljczsjbRewardCallback)
        end
        
        local btnStr = "ac_anniversary2_btn_gocharge"
        local btnType = 1 --1前往 2可领取 3已领取
        if(acVo.chargeInfo[self.showType] >= data.rechargeNum and acVo.giftlog[self.showType][idx + 1] == 0)then
            btnStr = "ac_anniversary2_btn_get"
            btnType = 2
        elseif(acVo.giftlog[self.showType][idx + 1] ~= 0)then
            btnStr = "ac_anniversary2_btn_got"
            btnType = 3
        end
        
        local btnItem
        if(btnType == 1)then
            btnItem = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", listBtnCallback, nil, " ", G_t8)
        else
            btnItem = GetButtonItem("acSjb_green.png", "acSjb_green2.png", "acSjb_green2.png", getListRewardCallback, nil, " ", G_t8)
        end
        btnItem:setScaleX(140 / btnItem:getContentSize().width)
        btnItem:setScaleY(63 / btnItem:getContentSize().height)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(490, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(getlocal(btnStr), G_getLS(25,20))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(490, 45)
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
    end
end

function acLjczsjbDialog:updateUI()
    local acVo = acLjczsjbVoApi:getAcVo()
    
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acLjczsjbDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acLjczsjbDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_sjbleijichongzhi_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
