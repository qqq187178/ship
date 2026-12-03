
-- 军装 选择军装 小面板
armyUniformSelectSD = smallDialog:new()
function armyUniformSelectSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 550
    nc.dialogHeight = 700
    
    return nc
end

function armyUniformSelectSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
end

-- selectId：当前已选择的军装id
function armyUniformSelectSD:init(layerNum, parent, params)
    
    self.layerNum = layerNum
    self.parent = parent
    self.partId = params.partId
    self.quality = params.quality
    self.selectId = params.selectId
    self.selectOkCallBack = params.callBack
    self.showType = params.showType
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("armyUniform_info"), G_t4)
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 15 - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    self:initTableView()
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(bgWidth, self.dialogHeight - self.contentBg:getPositionY()))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getPositionX(), self.contentBg:getPositionY())
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
    
    local touchCloseUpSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
    touchCloseUpSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchCloseUpSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    touchCloseUpSp:setAnchorPoint(ccp(0.5, 0))
    touchCloseUpSp:setPosition(self.dialogWidth / 2, self.dialogHeight)
    touchCloseUpSp:setVisible(false)
    self.bgLayer:addChild(touchCloseUpSp)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
end

--设置对话框里的tableView
function armyUniformSelectSD:initTableView()
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = 150
    if self.quality then
        self.cellList = armyUniformVoApi:getUniformByClass({0,0,self.quality,0,0})
    else
        self.cellList = armyUniformVoApi:getCanSelectUniformList(self.partId, self.selectId)
    end
    self.oneRowNum = 3
    self.cellNum = SizeOfTable(self.cellList)
    self.iconWidth = (self.cellWidth / self.oneRowNum)
    if self.cellNum > 0 then
        self.cellNum = math.ceil(self.cellNum / self.oneRowNum)
        self.posXTb = G_getIconSequencePosx(1, (self.iconWidth - 10), 15 + (self.iconWidth - 10) / 2, self.oneRowNum)
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.contentBg:getContentSize().height - 10), nil)
        self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 4))
        self.tv:setPosition(0, 5)
        self.contentBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    else
        local noNumLb = GetTTFLabelWrap(getlocal("armyUniform_noUniformPrompt"), G_t4, CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        noNumLb:setAnchorPoint(ccp(0.5, 0.5))
        noNumLb:setPosition(self.cellWidth / 2, self.contentBg:getContentSize().height / 2)
        self.contentBg:addChild(noNumLb)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyUniformSelectSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function checkTvScroll()
            if self.bgLayer and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        for k = 1, self.oneRowNum do
            local cellIdx = idx * self.oneRowNum + k
            local cellData = self.cellList[cellIdx]
            if cellData then
                local iconSp, iconBgSp = armyUniformVoApi:getIconSp(cellData, {layerNum = self.layerNum + 1, parent = self, bg = 1, showType = self.showType, checkTvScroll = checkTvScroll})
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                iconSp:setAnchorPoint(ccp(0.5, 1))
                iconSp:setPosition(self.posXTb[k], self.cellHeight - 8)
                cell:addChild(iconSp)
                
                iconBgSp:setScale((self.iconWidth - 10) / iconBgSp:getContentSize().width)
                iconSp:setScale(iconBgSp:getScale() * 0.95)
                
                local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(cellData), G_getLS(20, 16), CCSizeMake(self.iconWidth - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5, 1))
                nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height * iconSp:getScale() - 5)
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
