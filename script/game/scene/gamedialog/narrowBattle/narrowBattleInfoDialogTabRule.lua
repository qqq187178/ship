-- 狭路相逢 规则
narrowBattleInfoDialogTabRule={}
function narrowBattleInfoDialogTabRule:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function narrowBattleInfoDialogTabRule:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function narrowBattleInfoDialogTabRule:initTabLayer()

    G_addSp_noPlist(self.bgLayer, "public/narrowBattle/narrow_bkg_2.png", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/narrowBattle/narrow_bkg_3.png", ccp(G_SW/2,G_SH-960), {anchorCcp=ccp(0.5,0), childNum=0})

    self.cellWidth = G_SW-110
    self.helpList, self.helpColorList = narrowBattleVoApi:getHelpContentList()
    self.cellNum = SizeOfTable(self.helpList)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, 500),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(55,G_SH-880)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function narrowBattleInfoDialogTabRule:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self:getCellHeight(idx))
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellW = self.cellWidth - 20
        local cellH = self:getCellHeight(idx)
        if self.helpList[idx + 1] then
            local item = self.helpList[idx + 1]
            
            local titleLb = GetTTFLabelWrap(item.title, 24, CCSizeMake(cellW, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            titleLb:setAnchorPoint(ccp(0, 1))
            titleLb:setPosition(ccp(0, cellH))
            titleLb:setColor(ccc3(101, 227, 254))
            cell:addChild(titleLb, 2)
            
            local nextLbY = titleLb:getPositionY() - titleLb:getContentSize().height - 10
            local subTitleIndex = 1
            for subTitleIndex = 1, 10 do
                if item["subtitle"..subTitleIndex] then
                    local subtitleLb = GetTTFLabelWrap(item["subtitle"..subTitleIndex], 22, CCSizeMake(cellW - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                    cell:addChild(subtitleLb)
                    subtitleLb:setAnchorPoint(ccp(0, 0.5))
                    subtitleLb:setColor(ccc3(101, 227, 254))
                    subtitleLb:setPosition(ccp(20, nextLbY - subtitleLb:getContentSize().height / 2 - 10))
                    
                    nextLbY = subtitleLb:getPositionY() - subtitleLb:getContentSize().height / 2
                    
                    local contentIndex = 1
                    while item["content"..subTitleIndex.."_"..contentIndex] do
                        local contentkey = "content"..subTitleIndex.."_"..contentIndex
                        local contentLb = GetTTFLabelWrap(item[contentkey], 20, CCSizeMake(cellW - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                        cell:addChild(contentLb)
                        contentLb:setAnchorPoint(ccp(0, 0.5))
                        contentLb:setPosition(ccp(20, nextLbY - contentLb:getContentSize().height / 2 - 10))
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
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function narrowBattleInfoDialogTabRule:getCellHeight(idx)
    if self.helpList[idx + 1] and self["cellH"..idx] == nil then
        local totalH = 100
        local item = self.helpList[idx + 1]
        for subTitleIndex = 1, 10 do
            if item["subtitle"..subTitleIndex] then
                local subtitleLb = GetTTFLabelWrap(item["subtitle"..subTitleIndex], 22, CCSizeMake(self.cellWidth - 20 - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                totalH = totalH + subtitleLb:getContentSize().height + 10
                local contentIndex = 1
                while item["content"..subTitleIndex.."_"..contentIndex] do
                    local contentLb = GetTTFLabelWrap(item["content"..subTitleIndex.."_"..contentIndex], 20, CCSizeMake(self.cellWidth - 20 - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                    totalH = totalH + contentLb:getContentSize().height + 10
                    contentIndex = contentIndex + 1
                end
            end
        end
        self["cellH"..idx] = totalH
    end
    return self["cellH"..idx] or 0
end

function narrowBattleInfoDialogTabRule:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
