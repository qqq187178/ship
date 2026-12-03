
-- 将领副官 连锁反应
heroAdjutantLinkDialog=commonDialog:new()

function heroAdjutantLinkDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function heroAdjutantLinkDialog:initTableView()

	self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local posY1,posY2 = 105,90

    self.cellWidth = G_VisibleSizeWidth-30
    self.cellHeight = 160
    local cfg = heroAdjutantVoApi:getAdjutantCfg()
    self.linkList = cfg.achieveEffectList
    self.tvNum = SizeOfTable(self.linkList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(15,posY2+5)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    local descLb = GetTTFLabelWrap(getlocal("adjutant_link_bottomDesc"),G_t15,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(G_VisibleSizeWidth/2,52)
    self.bgLayer:addChild(descLb)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroAdjutantLinkDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        -- 属性id 前面加上"s"就是key
        local linkCfg = self.linkList[index]
        local activeFlag = heroAdjutantVoApi:checkLinkActive(index)
        if linkCfg then

            local backSprie = nil
            local iconBgSp = nil
            local iconSp = nil
            local status = getlocal("serverwarteam_notActivated")
            local statusColor = G_ColorRedFlower
            if activeFlag==true then
                backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_bar.png",CCRect(245, 70, 2, 2),function()end)
                iconBgSp = CCSprite:createWithSpriteFrameName("adj_link_iconBg.png")
                iconSp = CCSprite:createWithSpriteFrameName(linkCfg.icon)
                status = getlocal("serverwarteam_activated")
                statusColor = G_ColorEquipGreen
            else
                backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("adj_link_grayBg.png",CCRect(245, 70, 2, 2),function()end)
                iconBgSp = GraySprite:createWithSpriteFrameName("adj_link_iconBg.png")
                iconSp = GraySprite:createWithSpriteFrameName(linkCfg.icon)
            end
            backSprie:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight-6))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(0,3)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            iconBgSp:setAnchorPoint(ccp(0,0.5))
            iconBgSp:setPosition(20,bgHeight/2+15)
            iconBgSp:setScale(0.85)
            backSprie:addChild(iconBgSp)

            iconSp:setPosition(getCenterPoint(iconBgSp))
            iconSp:setScale(0.8)
            iconBgSp:addChild(iconSp,1)

            local statusLb = GetTTFLabelWrap(status,G_getLS(20,20),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            statusLb:setAnchorPoint(ccp(0.5,1))
            statusLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width/2*iconBgSp:getScale(),iconBgSp:getPositionY()-iconBgSp:getContentSize().height/2*iconBgSp:getScale()-10)
            statusLb:setColor(statusColor)
            backSprie:addChild(statusLb)

            local conditionFontLb = GetTTFLabelWrap(getlocal("adjutant_link_condition"),G_getLS(20,20),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            conditionFontLb:setAnchorPoint(ccp(0,1))
            conditionFontLb:setPosition(iconBgSp:getPositionX()+iconBgSp:getContentSize().width+20,iconBgSp:getPositionY()+iconBgSp:getContentSize().height/2)
            backSprie:addChild(conditionFontLb)

            local conditionLb = GetTTFLabelWrap(heroAdjutantVoApi:getLinkActiveCondition(index),G_getLS(20,20),CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            conditionLb:setAnchorPoint(ccp(0,0.5))
            conditionLb:setPosition(conditionFontLb:getPositionX()+conditionFontLb:getContentSize().width,conditionFontLb:getPositionY()-conditionFontLb:getContentSize().height/2)
            backSprie:addChild(conditionLb)
            conditionLb:setColor(statusColor)

            local effectFontLb = GetTTFLabelWrap(getlocal("effect"),G_getLS(20,20),CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            effectFontLb:setAnchorPoint(ccp(0,0))
            effectFontLb:setPosition(conditionFontLb:getPositionX(),iconBgSp:getPositionY()-iconBgSp:getContentSize().height/2)
            backSprie:addChild(effectFontLb)

            local posX = conditionLb:getPositionX()
            local posY = effectFontLb:getPositionY()+effectFontLb:getContentSize().height/2
            local attUp = superEquipVoApi:getEquipAttUpForShow(linkCfg.cEffect)
            for k,v in pairs(attUp) do
                local buffNameLb  = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,20))
                buffNameLb:setAnchorPoint(ccp(0,0.5))
                buffNameLb:setPosition(posX,posY)
                backSprie:addChild(buffNameLb)

                local valueLb  = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,20))
                valueLb:setAnchorPoint(ccp(0,0.5))
                valueLb:setPosition(posX+buffNameLb:getContentSize().width+5,buffNameLb:getPositionY())
                valueLb:setColor(G_subTitleColor)
                backSprie:addChild(valueLb)

                posX = valueLb:getPositionX() + valueLb:getContentSize().width + 30
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function heroAdjutantLinkDialog:showCompleted()
end

function heroAdjutantLinkDialog:dispose()
    G_displayAllCommonDialog()
	self.bgLayer = nil
	self = nil

end
