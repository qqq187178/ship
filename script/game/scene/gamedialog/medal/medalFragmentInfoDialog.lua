--指挥官勋章碎片详情界面
medalFragmentInfoDialog=smallDialog:new()

function medalFragmentInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function medalFragmentInfoDialog:init(item,layerNum)
    local fragmentCfg = medalVoApi:getMedalFragmentCfgByType(item.key)
    local medalCfg
    if fragmentCfg and fragmentCfg.metal then
        medalCfg = medalVoApi:getMedalCfgByType(fragmentCfg.metal)
    end
    if medalCfg == nil then
        do return end
    end
    if medalCfg.suitType then
        self.suitId = medalCfg.suitType
        self.suitData = medalVoApi:getMedalSuitInclude(medalCfg.suitType)
    end

    local function touchHandler()
        if (self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false) or self.tv == nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png", CCRect(130, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setIsSallow(true)

    local bgWidth,bgHeight=500,400
    if self.suitData then
        bgHeight = 600
    end
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);

    local iconSp=medalVoApi:getMedalFragmentIcon(item.key,false)
    self.bgLayer:addChild(iconSp)
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(80,bgHeight - 80)
    iconSp:setScale(100/iconSp:getContentSize().width)

    local titleLb=GetTTFLabelWrap(item.name,G_t5,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(140,bgHeight-50)
    titleLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setColor(G_textColor)

    local lbNum = GetTTFLabel(getlocal("propInfoNum",{item.num}),G_t6)
    lbNum:setPosition(140,bgHeight-100)
    lbNum:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(lbNum)

    self:addPropOwnNum(item,30,bgHeight - 135)

    local descLb = GetTTFLabelWrap(item.desc,G_t5,CCSize(bgWidth-60, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setPosition(30,bgHeight - 180)
    descLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(descLb)
    
    local medalName = medalVoApi:getMedalNameByType(fragmentCfg.metal)
    local nameLb = GetTTFLabel(medalName..":",G_t4)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(30, descLb:getPositionY() - descLb:getContentSize().height - 30)
    self.bgLayer:addChild(nameLb)

    local attX,attY = 30,nameLb:getPositionY() - nameLb:getContentSize().height - 20
    for i=1,SizeOfTable(medalCfg.attType) do
        local attType = medalCfg.attType[i]
        local value = 0
        if medalCfg.att[i] then
            value=medalCfg.att[i]
        end
        if value > 0 then
            local attrStr,pic = medalVoApi:getAttrByType(attType)
            attrStr = attrStr..":+"..string.format("%.2f",value).."%"

            local medalLbDes = GetTTFLabelWrap(attrStr,G_t13,CCSizeMake(bgWidth/2 - 30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            medalLbDes:setAnchorPoint(ccp(0,0.5))
            medalLbDes:setPosition(ccp(attX,attY))
            self.bgLayer:addChild(medalLbDes)
            if i % 2 == 0 then
                attY = attY - 20
                attX = 30
            else
                attX = bgWidth/2
                if i == SizeOfTable(medalCfg.attType) then
                    attY = attY - 20
                end
            end
        end
    end

    if self.suitData then
        local tvY = 20
        local tvH = attY - tvY
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, tvH), nil)
        self.tv:setTableViewTouchPriority((-(layerNum - 1) * 20 - 5))
        self.tv:setPosition(ccp(0, tvY))
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(80)
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchHandler);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    self:show()
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end


-- 显示当前拥有数量
function medalFragmentInfoDialog:addPropOwnNum(item,posX,posY)
    local function getNumCallBack(numTb)
        local propNum = numTb[1]
        if propNum and propNum>=0 then
            local ownNumLb = GetTTFLabel(getlocal("ownedGem",{propNum}),G_t6)
            ownNumLb:setAnchorPoint(ccp(0,1))
            ownNumLb:setPosition(posX,posY)
            if self.bgLayer then
                self.bgLayer:addChild(ownNumLb,2)
            end
        end
    end
    G_getModuleNumByItemId({item},getNumCallBack)
end

function medalFragmentInfoDialog:getSuitCellHeight(cellIndex)
    local cellH = 0
    local suit = self.suitData[cellIndex]
    if suit then
        local nameStr = medalVoApi:getMedalSuitName(self.suitId,suit)
        local nameLb=GetTTFLabelWrap(nameStr..":",G_t4,CCSizeMake(self.bgSize.width - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

        local descStr = medalVoApi:getMedalSuitDesc(suit)
        local descLb=GetTTFLabelWrap(descStr,G_t13,CCSizeMake(self.bgSize.width - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        
        cellH = nameLb:getContentSize().height + descLb:getContentSize().height + 30
        if self.suitLbTb == nil then
            self.suitLbTb = {}
        end
        self.suitLbTb[cellIndex] = {nameLb,descLb,cellH}
    end
    return cellH
end

function medalFragmentInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.suitData then
            return SizeOfTable(self.suitData)
        end
        return 0 
    elseif fn=="tableCellSizeForIndex" then
        local tvHeight = self:getSuitCellHeight(idx+1)
        return  CCSizeMake(self.bgSize.width,tvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.suitLbTb then
            local lbData = self.suitLbTb[idx+1]
            local nameLb = lbData[1]
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(30,lbData[3] - 10))
            cell:addChild(nameLb)

            local icon = CCSprite:createWithSpriteFrameName("seMaster_point.png")
            icon:setAnchorPoint(ccp(1,0.5))
            cell:addChild(icon)
            icon:setPosition(ccp(nameLb:getPositionX()-5,nameLb:getPositionY() - nameLb:getContentSize().height/2))

            local descLb = lbData[2]
            descLb:setAnchorPoint(ccp(0,0))
            descLb:setPosition(ccp(30,10))
            cell:addChild(descLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function medalFragmentInfoDialog:dispose()
end


