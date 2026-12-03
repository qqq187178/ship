--天梯帮助
oceanExpeditionHelpDialog = commonDialog:new()
function oceanExpeditionHelpDialog:new(showType)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.helpList = nil
    nc.helpColorList = nil
    nc.showType = showType
    
    return nc
end

function oceanExpeditionHelpDialog:doUserHandler()
    
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width, G_VisibleSizeHeight - 115))
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 95))
    
end

--设置对话框里的tableView
function oceanExpeditionHelpDialog:initTableView()
    self.helpList, self.helpColorList = oceanExpeditionVoApi:getHelpContentList(self.showType)
    self.tvW = self.bgLayer:getContentSize().width - 20
    self.tvH = self.bgLayer:getContentSize().height - 125
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(10, 25))
    self.bgLayer:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(80)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionHelpDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        local listNum = SizeOfTable(self.helpList)
        return listNum
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize
        
        if self.helpList[idx + 1] and self["cellH"..idx] == nil then
            local totalH = 120
            local item = self.helpList[idx + 1]
            for subTitleIndex = 1, 10 do
                if item["subtitle"..subTitleIndex] then
                    local subtitleLb = GetTTFLabelWrap(item["subtitle"..subTitleIndex], 25, CCSizeMake(self.tvW - 20 - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                    totalH = totalH + subtitleLb:getContentSize().height + 10
                    local contentIndex = 1
                    while item["content"..subTitleIndex.."_"..contentIndex] do
                        local contentLb = GetTTFLabelWrap(item["content"..subTitleIndex.."_"..contentIndex], 22, CCSizeMake(self.tvW - 20 - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                        
                        totalH = totalH + contentLb:getContentSize().height + 10
                        contentIndex = contentIndex + 1
                    end
                end
            end
            tmpSize = CCSizeMake(self.tvW, totalH)
            self["cellH"..idx] = totalH
        else
            if self["cellH"..idx] then
                tmpSize = CCSizeMake(self.tvW, self["cellH"..idx])
            end
        end
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellW = self.tvW - 20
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

function oceanExpeditionHelpDialog:dispose()
    self.helpList = nil
    self.helpColorList = nil

    self = nil
end
