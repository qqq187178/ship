-- info 信息小面板(通用，可滑动)
commonInfoTvSD = smallDialog:new()
function commonInfoTvSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 600

    return nc
end

function commonInfoTvSD:init(layerNum,strTb,colorTb,sizeHeight)

    self.layerNum = layerNum
    self.dialogHeight = sizeHeight or self.dialogHeight
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png", CCRect(168, 86, 10, 10), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local cellWidth = self.dialogWidth-50
    local cellHeightTb = {}
    local strNum = #strTb
    for k,v in pairs (strTb) do
        local label = GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local height = label:getContentSize().height
        table.insert(cellHeightTb,height+20)
    end

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return strNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeightTb[idx+1])
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx+1
            local strLb = GetTTFLabelWrap(strTb[cellIdx],G_getLS(20,18),CCSizeMake(cellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            strLb:setAnchorPoint(ccp(0.5,0.5))
            strLb:setPosition(cellWidth/2,cellHeightTb[cellIdx]/2)
            if colorTb and colorTb[cellIdx] then
                strLb:setColor(colorTb[cellIdx])
            end
            cell:addChild(strLb)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.dialogHeight-30),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tableView:setPosition(25,15)
    tableView:setMaxDisToBottomOrTop(50)
    dialogBg:addChild(tableView,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
    topForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.dialogWidth/2,self.dialogHeight)
    topForbidSp:setVisible(false)
    dialogBg:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
    bottomForbidSp:setContentSize(CCSizeMake(self.dialogWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.dialogWidth/2,0)
    bottomForbidSp:setVisible(false)
    dialogBg:addChild(bottomForbidSp)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function commonInfoTvSD:dispose()
    
    self.bgLayer = nil
    self = nil

end
