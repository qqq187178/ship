-- 幸运骰子奖励预览弹板
acXytzRewardPreviewSD = newSmallDialog:new()
function acXytzRewardPreviewSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acXytzRewardPreviewSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function acXytzRewardPreviewSD:initContent()
    self:initTableView()
end

--设置对话框里的tableView
function acXytzRewardPreviewSD:initTableView()
    self.tvWidth = G_getW(self.contentBg)
    self.cellHeight = 125
    self.cellNum = acXytzVoApi:getMaxRewardSize()
    if self.cellNum > 0 then
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvWidth, self.contentBg:getContentSize().height - 10), nil)
        self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
        self.tv:setPosition(0, 5)
        self.contentBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acXytzRewardPreviewSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellData = acXytzVoApi:getRewardListByIndex(self.cellNum - idx)

        if cellData then
            -- 底图
            local bgSprite = G_addScale9Sp(cell, ccp(10, self.cellHeight), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvWidth - 20, 115), {anchorCcp=ccp(0, 1), childNum=1})
            local bgH = G_getH(bgSprite)
            -- 奖励标题（第几个奖池）
            local titleBg = G_addSp(bgSprite, ccp(0, bgH), "common_titleBg_blue.png", {anchorCcp=ccp(0, 1)})
            G_addLb(titleBg, ccp(20, G_getH(titleBg)/2), getlocal("ac_xytz_lb_rewardTilte_"..(self.cellNum - idx)), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})

            local rewards = FormatItem(cellData, nil, true)
            local rewardCount = SizeOfTable(rewards)
            
            local rewardTv
            local tvX = 20
            local iconSize = 65
            local spaceW = 8
            local function initRewards(parent, rewardPanelH)
                if rewards then
                    for k, item in pairs(rewards) do
                        if item then
                            local px, py = tvX + iconSize/2 + (k - 1) * (iconSize + spaceW), 40
                            local icon, iconScale = G_getItemIcon(item,iconSize,true,self.layerNum)
                            icon:setTouchPriority(-(self.layerNum-1)*20-3)
                            icon:setPosition(px, py)
                            parent:addChild(icon)

                            local numLabel=GetTTFLabel("x"..FormatNumber(item.num), 20)
                            numLabel:setAnchorPoint(ccp(1,0))
                            numLabel:setPosition(G_getW(icon)-5, 5)
                            numLabel:setScale(1/iconScale)
                            icon:addChild(numLabel,1)
                        end
                    end
                end
            end
            if rewardCount > 5 then
                local function eventHandler(handler, fn, index, cel)
                    if fn == "numberOfCellsInTableView" then
                        return 1
                    elseif fn == "tableCellSizeForIndex" then
                        local tmpSize
                        tmpSize = CCSizeMake(rewardCount * 100 + 40, self.cellHeight)
                        return tmpSize
                    elseif fn == "tableCellAtIndex" then
                        local cell = CCTableViewCell:new()
                        cell:autorelease()

                        local sx = 0
                        for k, item in pairs(rewards) do
                            if item then
                                local px, py = sx + iconSize/2 + (k - 1) * (iconSize + spaceW), 40
                                local icon = G_getItemIcon(item,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,true)
                                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                                icon:setPosition(px, py)
                                cell:addChild(icon)
                            end
                        end
                        return cell
                    elseif fn == "ccTouchBegan" then
                        return true
                    elseif fn == "ccTouchMoved" then
                    elseif fn == "ccTouchEnded" then
                    end
                end
                local function callback(...)
                    return eventHandler(...)
                end
                local hd = LuaEventHandler:createHandler(callback)
                rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(bgSprite:getContentSize().width - tvX - 10, self.cellHeight), nil)
                rewardTv:setPosition(ccp(tvX, 0))
                rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
                rewardTv:setAnchorPoint(ccp(0, 0))
                bgSprite:addChild(rewardTv, 2)
                rewardTv:setMaxDisToBottomOrTop(50)
            else
                initRewards(bgSprite, (self.cellHeight))
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end