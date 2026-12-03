-- 军装 军装库
armyUniformBagDialogTab2 = {}

function armyUniformBagDialogTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.classList = {0, 0, 0, 0} -- 分类默认选择
    nc.oneRowNum = 3

    nc.listViewTb = {}
    
    return nc
end

function armyUniformBagDialogTab2:dispose()
    
    eventDispatcher:removeEventListener("armyUniform.bag.refresh", self.refreshListener)

    spriteController:removePlist("public/armyUniform/armyUniformImage.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage.pvr.ccz")

    if self.listViewTb then
        for k,v in pairs(self.listViewTb) do
            if v then
                v:dispose()
            end
        end
        self.listViewTb = nil
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil

    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function armyUniformBagDialogTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    spriteController:addPlist("public/armyUniform/armyUniformImage.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(G_VisibleSizeWidth / 2, 0)
    self.bgLayer:addChild(bottomBg)
    
    self:initContent()
    
    local function refreshListener(event, data)
        if self.bgLayer ~= nil then
            self:refreshTv()
        end
    end
    self.refreshListener = refreshListener
    eventDispatcher:addEventListener("armyUniform.bag.refresh", refreshListener)
    
    return self.bgLayer
end

function armyUniformBagDialogTab2:getNameList(idx)
    local bRet = {}
    local numTb = {3, 8, 5, 9}
    for k = 1, numTb[idx] do
        table.insert(bRet, getlocal("armyUniform_class_"..idx.."_"..k))
    end
    return bRet
end

function armyUniformBagDialogTab2:refreshTv(recordFlag)
    self.dataList = armyUniformVoApi:getUniformByClass(self.classList)
    self.tvNum = #self.dataList
    self.tvNum = math.ceil(self.tvNum / self.oneRowNum)
    if self.bgLayer and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        if recordFlag == true then
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    if self.hasNumLb then
        self.hasNumLb:setString(getlocal("ac_qgjz_lb15", {armyUniformVoApi:getUniformNum()}))
    end
end

function armyUniformBagDialogTab2:initContent()

    if self.listViewTb then
        for k,v in pairs(self.listViewTb) do
            if v then
                v:dispose()
            end
        end
        self.listViewTb = {}
    end
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local unlockList = {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}
    local btnNum = 4
    local classWidth = (G_VisibleSizeWidth - 20) / btnNum
    local classPosXTb = G_getIconSequencePosx(1, classWidth, 12, btnNum)
    local posY = G_VisibleSizeHeight - 185
    for k = 1, btnNum do
        local function selectHandler(selectIdx)
            self.classList[k] = selectIdx - 1
            self:refreshTv()
        end
        local listParams = {showProNum = 2, pos = {classPosXTb[k], posY}, parent = self.contentBg, fontSize = G_getLS(22, 14)}
        listParams.picName = {"comboBox_blackBg.png", "comboBox_flag.png", "comboBox_flag.png"}
        local listView = G_createComboBoxBtn(nil, self:getNameList(k), selectHandler, self.layerNum, 1, unlockList, classWidth - 4, nil, 1, 1, listParams)
        table.insert(self.listViewTb, listView)
    end
    
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = 156
    self.iconWidth = (self.cellWidth - 30) / self.oneRowNum
    self.posXTb = G_getIconSequencePosx(1, self.iconWidth, 15, self.oneRowNum)
    
    self:refreshTv()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, posY - 10 - 100), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(0, 100)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv)
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getContentSize().width / 2, posY - 10)
    topForbidSp:setVisible(false)
    self.contentBg:addChild(topForbidSp)
    
    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.contentBg:getContentSize().width / 2, 100)
    bottomForbidSp:setVisible(false)
    self.contentBg:addChild(bottomForbidSp)
    
    local operateMenu = CCMenu:create()
    operateMenu:setPosition(0, 0)
    operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(operateMenu)
    
    -- 操作处理
    local function operateHandler(tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function operateCallBack()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
            if tag == 105 then
                if self.parent then
                    self.parent:close()
                end
                self:close()
                eventDispatcher:dispatchEvent("armyUniform.plan.refresh")
            elseif tag == 103 then
                self:close()
                eventDispatcher:dispatchEvent("armyUniform.plan.refresh")
            end
        end
        if tag == 101 then -- 一键锁定最高
            local function lockCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                    self:refreshTv(true)
                end
            end
            socketHelper:armyUniformLockOneKey(lockCallBack)
        elseif tag == 102 then -- 批量分解
            armyUniformVoApi:decomposeHandler(self.layerNum + 1, nil, self)
        end
    end
    -- 一键锁定最高
    local operateItem = GetButtonItem("ac_common_btn1.png", "ac_common_btn2.png", "ac_common_btn2.png", operateHandler, nil, getlocal("armyUniform_lockHigh"), G_getLS(20, 16))
    operateItem:setPosition(G_VisibleSizeWidth / 4, 55)
    operateMenu:addChild(operateItem)
    operateItem:setTag(101)
    
    -- 批量分解
    local saleItem = GetButtonItem("ac_common_btn1.png", "ac_common_btn2.png", "ac_common_btn2.png", operateHandler, nil, getlocal("bulksale"), G_getLS(20, 16))
    saleItem:setPosition(G_VisibleSizeWidth * 3 / 4, 55)
    operateMenu:addChild(saleItem)
    saleItem:setTag(102)
    
    -- 当前数量与仓库上限
    self.hasNumLb = GetTTFLabelWrap(getlocal("ac_qgjz_lb15", {armyUniformVoApi:getUniformNum()}), G_getLS(20, 16), CCSizeMake(self.iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.hasNumLb:setAnchorPoint(ccp(0.5, 0.5))
    self.hasNumLb:setPosition(G_VisibleSizeWidth / 2, saleItem:getPositionY())
    self.contentBg:addChild(self.hasNumLb)
    
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyUniformBagDialogTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        for k = 1, self.oneRowNum do
            local cellIdx = idx * self.oneRowNum + k
            local cellData = self.dataList[cellIdx]
            if cellData then
                
                local function checkTvScroll()
                    if self.bgLayer and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                
                local iconSp = armyUniformVoApi:getIconSp(cellData, {layerNum = self.layerNum + 1, parent = self, bg = 1, showType = 1, checkTvScroll = checkTvScroll})
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                iconSp:setAnchorPoint(ccp(0.5, 1))
                iconSp:setPosition(self.posXTb[k] + self.iconWidth / 2, self.cellHeight - 3)
                cell:addChild(iconSp)
                
                local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(cellData), G_getLS(20, 16), CCSizeMake(self.iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5, 1))
                nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - 10)
                cell:addChild(nameLb)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end
