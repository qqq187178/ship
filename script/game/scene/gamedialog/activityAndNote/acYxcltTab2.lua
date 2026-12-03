acYxcltTab2 = {}
function acYxcltTab2:new(callFun)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.callFun = callFun
    return nc;
end

function acYxcltTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.isToday = acYxcltVoApi:isToday()
    self:initTableView()
    return self.bgLayer
end

function acYxcltTab2:initTableView()
    self:initTitle()
end

function acYxcltTab2:initTitle()
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acYxcltVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_yxclt_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    -- local function touch(tag, object)
    --     local sd = smallDialog:new()
    --     local tabStr = {"\n", getlocal("ac_hyhx_tab1_info3"), "\n", getlocal("ac_hyhx_tab1_info2"), "\n", getlocal("ac_hyhx_tab1_info1")}
    --     local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
    --     sceneGame:addChild(dialogLayer, self.layerNum + 1)
    --     dialogLayer:setPosition(ccp(0, 0))
    -- end
    -- local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    -- menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    -- local menuDesc = CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 135))
    -- self.bgLayer:addChild(menuDesc, 1)
    
    self.cellLen = SizeOfTable(acVo.taskList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 330), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self:updateUI()
end

function acYxcltTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellLen
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth, 155)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cH = 150
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(25, 25, 5, 5), function () end)
        bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, cH))
        bkg:setPosition(ccp(30, 5))
        bkg:setAnchorPoint(ccp(0, 0))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        cell:addChild(bkg)
        
        local cmSize = G_getLS(25, 20)
        local acVo = acYxcltVoApi:getAcVo()
        local cfg = acVo.taskList[idx + 1]
        local bkgW = bkg:getContentSize().width
        local bkgH = bkg:getContentSize().height
        
        local titleLb = GetTTFLabelWrap(getlocal("activity_yxclt_"..cfg.type.."_title", {acVo.task[idx + 1][1], cfg.num}), G_getLS(22, 16), CCSizeMake(380, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        titleLb:setPosition(ccp(20, bkgH - 30))
        titleLb:setAnchorPoint(ccp(0, 0.5))
        titleLb:setColor(ccc3(101, 227, 254))
        bkg:addChild(titleLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local rd = cfg.r
        for k2, v2 in pairs(FormatItem(rd, true, true)) do
            local icon, iconScale
            icon, iconScale = G_getItemIcon(v2, 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0))
            icon:setPosition(20 + (k2 - 1) * 90, 10)
            bkg:addChild(icon)
            local numLb = GetTTFLabel("x"..FormatNumber(v2.num), 20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setScale(1 / iconScale)
            numLb:setPosition(icon:getContentSize().width - 5, 0)
            icon:addChild(numLb)
        end
        
        local function drawHandler()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yxclt then
                    acYxcltVoApi:updata(sData.data.yxclt)
                    acYxcltVoApi:daDian(3+idx)
                    FormatItem2(sData.data.yxclt.reward, true, true)
                    self:updateUI()
                end
            end
            socketHelper:yxclt_tasks(idx + 1, realSwitchSubTab)
        end
        
        local function gotoFun()
            self.callFun()
        end
        
        local buyItem2 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", gotoFun, 1, getlocal("activity_heartOfIron_goto", {}), 25)
        if acVo.task[idx + 1][2] == 1 then
            buyItem2 = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", drawHandler, 1, getlocal("daily_scene_get"), 25)
        elseif acVo.task[idx + 1][2] == 2 then
            buyItem2 = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", gotoFun, 1, getlocal("activity_hadReward"), 25)
            buyItem2:setEnabled(false)
        end
        buyItem2:setScale(0.85)
        buyItem2:setAnchorPoint(ccp(0.5, 0.5))
        local buyBtn2 = CCMenu:createWithItem(buyItem2)
        buyBtn2:setPosition(ccp(bkg:getContentSize().width - 100, bkgH / 2))
        buyBtn2:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        bkg:addChild(buyBtn2)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acYxcltTab2:tick()
    local acVo = acYxcltVoApi:getAcVo()
    if(G_getWeeTs(base.serverTime) ~= acVo.ct)then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if self and self.bgLayer and ret == true and sData.data.yxclt then
                acYxcltVoApi:updata(sData.data.yxclt)
                self:updateUI()
            end
        end
        socketHelper:hyhx_refresh(realSwitchSubTab)
    end
end

function acYxcltTab2:updateUI()
    local vo = acYxcltVoApi:getAcVo()
    
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acYxcltTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
