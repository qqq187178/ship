-- 金色传说 奖池预览
acJscs2DisplaySD = smallDialog:new()

function acJscs2DisplaySD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    
    return nc
end

function acJscs2DisplaySD:init(layerNum, parent, rewardTb, closeCallBack)
    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function closeHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        closeHandler()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1, 1))
    closeBtnItem:setPosition(ccp(self.dialogWidth - 2, self.dialogHeight + 5))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(0, 0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("ac_ryml_tab1"), G_getLS(24, 20))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183, 247, 255))
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local selectBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth - 4, self.dialogHeight - 75))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5, 1))
    selectBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 55))
    dialogBg:addChild(selectBg)
    
    local oneRowNum = 3
    local tvWidth = selectBg:getContentSize().width - 10
    local tvHeight = (selectBg:getContentSize().height - 80) / 2
    local cellHeight = 120
    local showNum = SizeOfTable(rewardTb)
    self.tvWidth = tvWidth
    self.rewardTb = rewardTb
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(selectBg, ccp(5, 7), nil, CCSizeMake(tvWidth, selectBg:getContentSize().height - 14), callFun, callFun2, cellHeight, math.ceil(showNum / oneRowNum), {childNum = 2})
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)

    local forbidSpTop = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    forbidSpTop:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    forbidSpTop:setOpacity(0)
    forbidSpTop:setAnchorPoint(ccp(0.5, 0))
    forbidSpTop:setPosition(G_VisibleSizeWidth / 2, selectBg:getPositionY())
    forbidSpTop:setTouchPriority(-(layerNum - 1) * 20 - 5)
    dialogBg:addChild(forbidSpTop, 1)
    
    local forbidSpBottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    forbidSpBottom:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    forbidSpBottom:setOpacity(0)
    forbidSpBottom:setAnchorPoint(ccp(0.5, 1))
    forbidSpBottom:setPosition(G_VisibleSizeWidth / 2, selectBg:getPositionY() - selectBg:getContentSize().height)
    forbidSpBottom:setTouchPriority(-(layerNum - 1) * 20 - 5)
    dialogBg:addChild(forbidSpBottom, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function acJscs2DisplaySD:tvHandler(cell,idx,cellH)
    local oneRowNum = 3
    local iconWidth = (self.tvWidth - 20) / oneRowNum
    local iconPosXTb = G_getIconSequencePosx(1, iconWidth, iconWidth / 2 + 10, oneRowNum)
    for index = 1, oneRowNum do
        local cellIdx = idx * oneRowNum + index
        local cellData
        if self.rewardTb[cellIdx] then
            cellData = {key=self.rewardTb[cellIdx].key}
        end
        if cellData then
            local function checkTvScroll()
                if self.bgLayer and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            local iconSp, iconBgSp = armyUniformVoApi:getIconSp(cellData, {layerNum = self.layerNum + 1, bg = 1, showType = 0, checkTvScroll = checkTvScroll})
            if iconSp then
                iconSp:setAnchorPoint(ccp(0.5, 1))
                iconSp:setPosition(iconPosXTb[index], cellH - 5)
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                cell:addChild(iconSp)
                
                iconBgSp:setScale(iconWidth / iconBgSp:getContentSize().width)
                iconSp:setScale(iconBgSp:getScale() * 0.95)
                
                local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(cellData), G_getLS(20, 16), CCSizeMake(iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5, 1))
                nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height * iconSp:getScale() - 5)
                cell:addChild(nameLb)
            end
        end
    end
end

function acJscs2DisplaySD:dispose()
    self.rewardTb = nil
    self.tvWidth = nil
    self.tv = nil
    self.bgLayer = nil
    self = nil
end

