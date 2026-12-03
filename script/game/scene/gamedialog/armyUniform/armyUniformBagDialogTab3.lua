-- 军装 材料库
armyUniformBagDialogTab3 = {}

function armyUniformBagDialogTab3:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.oneRowNum = 4
    
    return nc
end

function armyUniformBagDialogTab3:dispose()

    eventDispatcher:removeEventListener("armyUniform.prop.refresh", self.refreshListener)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function armyUniformBagDialogTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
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
    eventDispatcher:addEventListener("armyUniform.prop.refresh", refreshListener)

    -- 刷新军装制作技术道具信息
    local function refreshNum()
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true and self.tv then
            self:refreshTv()
        end
    end
    if armyUniformTechVoApi:checkSwitchOpen() == true then
        armyUniformTechVoApi:requestInit(refreshNum)
    end
    
    return self.bgLayer
end

function armyUniformBagDialogTab3:refreshTv()
    self.dataList = armyUniformVoApi:formatPropList()
    self.tvNum = #self.dataList
    self.tvNum = math.ceil(self.tvNum / self.oneRowNum)
    if self.bgLayer and self.tv then
        -- local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        -- self.tv:recoverToRecordPoint(recordPoint)
    end
end

function armyUniformBagDialogTab3:initContent()
    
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
    
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = 156
    self.iconWidth = (self.cellWidth - 50) / self.oneRowNum
    self.posXTb = G_getIconSequencePosx(1, self.iconWidth, 45, self.oneRowNum)
    
    self:refreshTv()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, G_VisibleSizeHeight - 160 - 25), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(0, 25)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv)
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getContentSize().width / 2, G_VisibleSizeHeight - 170)
    topForbidSp:setVisible(false)
    self.contentBg:addChild(topForbidSp)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyUniformBagDialogTab3:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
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
            local cellData = self.dataList[cellIdx]
            if cellData then
                local iconSp = G_getItemIcon(cellData, 100, true, self.layerNum + 1, checkTvScroll, nil, nil, nil, nil, nil, nil, 20)
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                iconSp:setAnchorPoint(ccp(0, 1))
                iconSp:setPosition(self.posXTb[k], self.cellHeight - 3)
                cell:addChild(iconSp)

                -- 数量
                local numLabel = GetTTFLabel("x"..FormatNumber(cellData.num), 20)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(iconSp:getPositionX()+G_getW(iconSp) - 5, iconSp:getPositionY()-G_getW(iconSp)+5)
                cell:addChild(numLabel, 1)
                
                local nameLb = GetTTFLabelWrap(cellData.name, G_getLS(20, 16), CCSizeMake(self.iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5, 1))
                nameLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width / 2, iconSp:getPositionY() - iconSp:getContentSize().height - 10)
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
