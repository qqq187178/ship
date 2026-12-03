heroAdjutantDialog = commonDialog:new()

function heroAdjutantDialog:new(layerNum)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.layerNum = layerNum

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:addPlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")

    return nc
end

function heroAdjutantDialog:resetTab()
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

function heroAdjutantDialog:initTableView()

    self.heroList1 = {}
    local heroList = heroVoApi:getHeroList()
    for k, v in pairs(heroList) do
        if heroAdjutantVoApi:isCanEquipAdjutant(v) then
            table.insert(self.heroList1, v)
        end
    end
        
    local posY1,posY2 = 90,138
    local tableViewBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    tableViewBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - posY1 - posY2))
    tableViewBg:setAnchorPoint(ccp(0.5, 1))
    tableViewBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - posY1)
    tableViewBg:setOpacity(0)
    self.bgLayer:addChild(tableViewBg)
    
    self.cellNum = SizeOfTable(self.heroList1)
    self.cellHeight = 170
    self.tvSize = CCSizeMake(tableViewBg:getContentSize().width - 6, tableViewBg:getContentSize().height - 6)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, self.tvSize, nil)
    self.tv:setPosition(ccp(3, 3))
    self.tv:setTableViewTouchPriority( - (self.layerNum - 1) * 20 - 3)
    self.tv:setMaxDisToBottomOrTop(50)
    tableViewBg:addChild(self.tv)

    self.noCellLb=GetTTFLabelWrap(getlocal("adjutant_nocell_prompt"),G_t4,CCSizeMake(self.tvSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noCellLb:setAnchorPoint(ccp(0.5,0.5))
    self.noCellLb:setPosition(self.tv:getPositionX()+self.tvSize.width/2,self.tv:getPositionY()+self.tvSize.height/2)
    tableViewBg:addChild(self.noCellLb)
    if self.cellNum<=0 then
        self.noCellLb:setVisible(true)
    else
        self.noCellLb:setVisible(false)
    end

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

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,1))
    line:setPosition(tableViewBg:getContentSize().width/2,-5)
    tableViewBg:addChild(line,1)

    local function linkHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        heroAdjutantVoApi:showAdjutantLinkDialog(self.layerNum+1)
    end
    local linkItem = GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",linkHandler,nil,getlocal("adjutant_link_title"),G_getLS(22,16))
    linkItem:setAnchorPoint(ccp(0.5,0.5))
    linkItem:setPosition(G_VisibleSizeWidth*0.5,65)

    local btnMenu=CCMenu:createWithItem(linkItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,1)

    self.refreshListener = function(event, data)
    	if data == nil then
    		return
    	end
    	self:setAdjutantUI(self.selectedCell, data.hid)
	end
    eventDispatcher:addEventListener("heroAdjutant.list.refresh", self.refreshListener)
end

function heroAdjutantDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvSize.width, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellW, cellH = self.tvSize.width, self.cellHeight
        cell:setContentSize(CCSizeMake(cellW, cellH))
        local fontSize = G_getLS(22,16)
        
        local index = idx + 1
        local data = self.heroList1[index]
        if data == nil then
            do return cell end
        end

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
        backSprie:setContentSize(CCSizeMake(self.tvSize.width-4,self.cellHeight-8))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(2,4)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(backSprie)
        
        local heroIcon = heroVoApi:getHeroIcon(data.hid, data.productOrder,nil,nil,nil,nil,nil,{showAjt=false})
        heroIcon:setAnchorPoint(ccp(0.5, 0.5))
        heroIcon:setScale(0.75)
        heroIcon:setPosition(50 + heroIcon:getContentSize().width * heroIcon:getScale() / 2, cellH/2)
        cell:addChild(heroIcon)
        
        local titleBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        titleBg:setAnchorPoint(ccp(0, 1))
        titleBg:setPosition(203, cellH - 15)
        titleBg:setTag(10)
        titleBg:setOpacity(0)
        cell:addChild(titleBg)
        local heroName = getlocal(heroListCfg[data.hid].heroName)
        if heroVoApi:isInQueueByHid(data.hid) then
            heroName = heroName .. getlocal("designate")
        end
        heroName = heroName .. " " .. (G_LV() .. data.level)
        local nameLb = GetTTFLabel(heroName, fontSize, true)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        nameLb:setPosition(2, titleBg:getContentSize().height / 2)
        nameLb:setColor(heroVoApi:getHeroColor(data.productOrder))
        titleBg:addChild(nameLb)
        
        if index <= self.cellNum then
        	local clickSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    heroAdjutantVoApi:showAdjutantInfoDialog(self.layerNum + 1, data)
                    self.selectedCell = cell    
                end
            end)
            clickSp:setContentSize(CCSizeMake(cellW, cellH))
            clickSp:setPosition(cellW / 2, cellH / 2)
            clickSp:setTouchPriority( - (self.layerNum - 1) * 20 - 1)
            clickSp:setOpacity(0)
            cell:addChild(clickSp)

        	self:setAdjutantUI(cell, data.hid)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function heroAdjutantDialog:setAdjutantUI(cell, hid)
	local cell = tolua.cast(cell, "CCTableViewCell")
	if cell then
		local titleBg = tolua.cast(cell:getChildByTag(10), "CCSprite")
		local cellW = cell:getContentSize().width
		local cellH = cell:getContentSize().height
		local adjTotalLv = heroAdjutantVoApi:getAdjutantTotalLevel(hid)
		local adjData = heroAdjutantVoApi:getAdjutant(hid)
	    local propIconFirstPosX
	    local propIconScapeW = 3
	    for i = 1, 4 do
	    	local propIconTag = 100 + i
	    	local adjutantIconTag = 200 + i
	    	local oldPropIcon = tolua.cast(cell:getChildByTag(propIconTag), "CCSprite")
	    	if oldPropIcon then
	    		oldPropIcon:removeFromParentAndCleanup(true)
	    		oldPropIcon = nil
	    	end
	    	local oldAdjutantIcon = tolua.cast(cell:getChildByTag(adjutantIconTag), "CCSprite")
	    	if oldAdjutantIcon then
	    		oldAdjutantIcon:removeFromParentAndCleanup(true)
	    		oldAdjutantIcon = nil
	    	end
	    	local propIconName = "adj_propertyIcon_lock.png"
	    	if adjTotalLv >= heroAdjutantVoApi:getAdjutantCfg().chainEffectList[i].totalLv then
	    		propIconName = "adj_property_icon"..i..".png"
	    	end
	        local propIcon = CCSprite:createWithSpriteFrameName(propIconName)
	        propIcon:setScale(0.3)
	        if propIconFirstPosX == nil then
	            propIconFirstPosX = cellW - (propIcon:getContentSize().width * propIcon:getScale() * 4 + (4 - 1) * propIconScapeW) - 18
	        end
	        propIcon:setAnchorPoint(ccp(0, 0.5))
	        propIcon:setPosition(propIconFirstPosX + (i - 1) * (propIcon:getContentSize().width * propIcon:getScale() + propIconScapeW), titleBg:getPositionY() - titleBg:getContentSize().height / 2)
	        propIcon:setTag(propIconTag)
	        cell:addChild(propIcon)
	        local adjId, adjActivateState
	        if adjData and adjData[i] then
	        	if adjData[i][3] then
	        		adjId = adjData[i][3]
	        	end
	        	if adjData[i][1] == 1 then
	        		adjActivateState = true
	        	end
	        end
	        local adjutantIcon = heroAdjutantVoApi:getAdjutantIcon(adjId, adjActivateState, nil, nil, nil, i)
	        adjutantIcon:setScale(0.47)
	        adjutantIcon:setAnchorPoint(ccp(0, 1))
	        adjutantIcon:setPosition(titleBg:getPositionX()-3 + (i - 1) * (adjutantIcon:getContentSize().width * adjutantIcon:getScale() + 8), titleBg:getPositionY() - titleBg:getContentSize().height - 5)
	        adjutantIcon:setTag(propIconTag)
	        cell:addChild(adjutantIcon)
	    end
	end
end

function heroAdjutantDialog:doUserHandler()
end

function heroAdjutantDialog:tick()
end

function heroAdjutantDialog:dispose()
	if self.refreshListener then
    	eventDispatcher:removeEventListener("heroAdjutant.list.refresh", self.refreshListener)
    	self.refreshListener = nil
    end
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:removePlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")

    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end
