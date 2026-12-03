
-- 巅峰竞技场 竞技场介绍：规则 and 参赛服务器
serverSeaWarTeamIntroduceDialog=commonDialog:new()

function serverSeaWarTeamIntroduceDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function serverSeaWarTeamIntroduceDialog:resetTab()

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width, G_VisibleSizeHeight - 90 - 25))
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 90))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

function serverSeaWarTeamIntroduceDialog:initTableView()
    self:initServerContent()
    self:initRuleContent()
end

function serverSeaWarTeamIntroduceDialog:initServerContent()

    self.serverList = serverSeaWarTeamVoApi:getServerList()
    self.cellNum1 = math.ceil(SizeOfTable(self.serverList)/2)
    self.tvWidth = G_VisibleSizeWidth - 40
    self.tvHeight1 = 195
    self.cellHeight = 70
    local posY = G_VisibleSizeHeight - 90 - 5

    local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("HelpHeaderBg.png",CCRect(20,20,10,10),function()end)
    titleBg:setContentSize(CCSizeMake(titleBg:getContentSize().width,45))
    titleBg:setScaleX(self.tvWidth/titleBg:getContentSize().width)
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("world_war_introTitle1"), G_getLS(22,18), CCSizeMake(titleBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setColor(G_ColorYellowPro)
    titleLb:setPosition(getCenterPoint(titleBg))
    titleLb:setScaleX(1/(self.tvWidth/titleBg:getContentSize().width))
    titleBg:addChild(titleLb)
    
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.serverTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvWidth, self.tvHeight1), nil)
    self.serverTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.serverTv:setPosition(20, titleBg:getPositionY() - titleBg:getContentSize().height - 5 -self.tvHeight1)
    self.bgLayer:addChild(self.serverTv, 2)
    self.serverTv:setMaxDisToBottomOrTop(80)
end

function serverSeaWarTeamIntroduceDialog:eventHandler1(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        for i=1,2 do
            if self.serverList[idx*2 + i] then
                local nameBg=LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",CCRect(42, 26, 10, 10),function()end)
                nameBg:setAnchorPoint(ccp(i%2,0.5))
                nameBg:setContentSize(CCSizeMake((self.tvWidth-70)/2,self.cellHeight-10))
                nameBg:setPosition(self.tvWidth/2+math.pow(-1,i)*15,40)
                cell:addChild(nameBg)

                local serverNameLb=GetTTFLabelWrap(GetServerNameByID(self.serverList[idx*2 + i]), G_getLS(22,18), CCSizeMake(nameBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                serverNameLb:setPosition(getCenterPoint(nameBg))
                nameBg:addChild(serverNameLb)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    elseif fn == "ccScrollEnable" then
    end
end

function serverSeaWarTeamIntroduceDialog:initRuleContent()

    local posY = self.serverTv:getPositionY() - 10
    self.helpList, self.helpColorList = serverSeaWarTeamVoApi:getHelpContentList()
    self.cellNum2 = SizeOfTable(self.helpList)
        
    local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("HelpHeaderBg.png",CCRect(20,20,10,10),function()end)
    titleBg:setContentSize(CCSizeMake(titleBg:getContentSize().width,45))
    titleBg:setScaleX(self.tvWidth/titleBg:getContentSize().width)
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("allianceDomain_shop_info_1"), G_getLS(22,18), CCSizeMake(titleBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setColor(G_ColorYellowPro)
    titleLb:setPosition(getCenterPoint(titleBg))
    titleLb:setScaleX(1/(self.tvWidth/titleBg:getContentSize().width))
    titleBg:addChild(titleLb)

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.ruleTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvWidth, posY - titleBg:getContentSize().height - 5 - 25 - 5), nil)
    self.ruleTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.ruleTv:setPosition(20, 25)
    self.bgLayer:addChild(self.ruleTv, 2)
    self.ruleTv:setMaxDisToBottomOrTop(80)
end

function serverSeaWarTeamIntroduceDialog:eventHandler2(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum2
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize
        if self.helpList[idx + 1] and self["cellH"..idx] == nil then
            local totalH = 120
            local item = self.helpList[idx + 1]
            for subTitleIndex = 1, 10 do
                if item["subtitle"..subTitleIndex] then
                    local subtitleLb = GetTTFLabelWrap(item["subtitle"..subTitleIndex], 25, CCSizeMake(self.tvWidth - 20 - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                    totalH = totalH + subtitleLb:getContentSize().height + 10
                    local contentIndex = 1
                    while item["content"..subTitleIndex.."_"..contentIndex] do
                        local contentLb = GetTTFLabelWrap(item["content"..subTitleIndex.."_"..contentIndex], 22, CCSizeMake(self.tvWidth - 20 - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                        totalH = totalH + contentLb:getContentSize().height + 10
                        contentIndex = contentIndex + 1
                    end
                end
            end
            tmpSize = CCSizeMake(self.tvWidth, totalH)
            self["cellH"..idx] = totalH
        else
            if self["cellH"..idx] then
                tmpSize = CCSizeMake(self.tvWidth, self["cellH"..idx])
            end
        end
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellW = self.tvWidth - 20
        local cellH = self["cellH"..idx] - 40--550
        if self.helpList[idx + 1] then
            local item = self.helpList[idx + 1]
            
            local titleLb = GetTTFLabelWrap(item.title, 22, CCSizeMake(cellW - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(0, 0.5))
            titleLb:setPosition(ccp(40, cellH + titleLb:getContentSize().height / 2))
            titleLb:setColor(ccc3(205, 253, 255))
            cell:addChild(titleLb, 2)
            
            local titleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
            titleBg:setAnchorPoint(ccp(0, 0.5))
            titleBg:setPosition(ccp(20, cellH + titleLb:getContentSize().height / 2))
            cell:addChild(titleBg, 1)
            
            local nextLbY = titleLb:getPositionY() - titleLb:getContentSize().height / 2 - 10
            local subTitleIndex = 1
            for subTitleIndex = 1, 10 do
                if item["subtitle"..subTitleIndex] then
                    local subtitleLb = GetTTFLabelWrap(item["subtitle"..subTitleIndex], 25, CCSizeMake(cellW - 30, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                    cell:addChild(subtitleLb)
                    subtitleLb:setAnchorPoint(ccp(0, 0.5))
                    subtitleLb:setColor(ccc3(101, 227, 254))
                    subtitleLb:setPosition(ccp(30, nextLbY - subtitleLb:getContentSize().height / 2 - 10))
                    
                    nextLbY = subtitleLb:getPositionY() - subtitleLb:getContentSize().height / 2
                    
                    local contentIndex = 1
                    while item["content"..subTitleIndex.."_"..contentIndex] do
                        local contentkey = "content"..subTitleIndex.."_"..contentIndex
                        local contentLb = GetTTFLabelWrap(item[contentkey], 22, CCSizeMake(cellW - 30, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                        cell:addChild(contentLb)
                        contentLb:setAnchorPoint(ccp(0, 0.5))
                        contentLb:setPosition(ccp(30, nextLbY - contentLb:getContentSize().height / 2 - 10))
                        if self.helpColorList and self.helpColorList["content_color_" .. (idx + 1) .. "_"..subTitleIndex.."_"..contentIndex] then
                            contentLb:setColor(self.helpColorList["content_color_" .. (idx + 1) .. "_"..subTitleIndex.."_"..contentIndex])
                        end
                        nextLbY = contentLb:getPositionY() - contentLb:getContentSize().height / 2
                        contentIndex = contentIndex + 1
                    end
                end
            end
        end
        return cell
        
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    elseif fn == "ccScrollEnable" then
        
    end
end

function serverSeaWarTeamIntroduceDialog:dispose()

    self.bgLayer = nil
    self = nil
end
