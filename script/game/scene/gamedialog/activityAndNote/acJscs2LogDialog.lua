
-- 金色传说抽奖记录弹板
acJscs2LogDialog = smallDialog:new()
function acJscs2LogDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 600
    
    return nc
end

function acJscs2LogDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
end

function acJscs2LogDialog:init(layerNum, parent, recordList)
    
    self.layerNum = layerNum
    self.parent = parent
    self.recordList = recordList
    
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
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("ac_jscs_lb6"), G_t4)
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 15 - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    self:initTableView()
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(bgWidth, self.dialogHeight - self.contentBg:getPositionY()))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getPositionX(), self.contentBg:getPositionY())
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
    
    local touchCloseUpSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), close)
    touchCloseUpSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchCloseUpSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    touchCloseUpSp:setAnchorPoint(ccp(0.5, 0))
    touchCloseUpSp:setPosition(self.dialogWidth / 2, self.dialogHeight)
    touchCloseUpSp:setVisible(false)
    self.bgLayer:addChild(touchCloseUpSp)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
end

--设置对话框里的tableView
function acJscs2LogDialog:initTableView()
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = 150
    self.cellNum = SizeOfTable(self.recordList)
    if self.cellNum > 0 then
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.contentBg:getContentSize().height - 10), nil)
        self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 5))
        self.tv:setPosition(0, 5)
        self.contentBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    else
        local noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"), G_t4, CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        noNumLb:setAnchorPoint(ccp(0.5, 0.5))
        noNumLb:setPosition(self.cellWidth / 2, self.contentBg:getContentSize().height / 2)
        self.contentBg:addChild(noNumLb)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acJscs2LogDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellData = self.recordList[idx + 1]
        if cellData then
            
            local bgSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 2, 2), function()end)
            bgSprite:setContentSize(CCSizeMake(self.cellWidth, self.cellHeight))
            bgSprite:setAnchorPoint(ccp(0.5, 0.5))
            bgSprite:setPosition(ccp(self.cellWidth / 2, self.cellHeight / 2))
            bgSprite:setOpacity(0)
            cell:addChild(bgSprite)
            
            local lineSp = CCSprite:createWithSpriteFrameName("common_line_2.png")
            lineSp:setAnchorPoint(ccp(0.5, 0))
            lineSp:setPosition(ccp(bgSprite:getContentSize().width / 2, 0))
            bgSprite:addChild(lineSp)
            
            local dateLb = GetTTFLabel(G_getDataTimeStr(cellData[1]), G_getLS(20, 16))
            dateLb:setAnchorPoint(ccp(1, 1))
            dateLb:setPosition(ccp(bgSprite:getContentSize().width - 30, self.cellHeight - 10))
            bgSprite:addChild(dateLb, 2)
            
            -- 进度值增加的点数
            local addProStr = ""
            if cellData[5] then
                addProStr = "("..getlocal("ac_jscs2_lb2", {cellData[5]})..")"
            end

            local descStr = getlocal("ac_jscs_lb10", {cellData[2]})
            if base.harmonyversion == 1 then
                descStr = getlocal("sh_alienArms__getBtn", {cellData[2]})
            end
            descStr = descStr..addProStr
            local descLb = GetTTFLabelWrap(descStr, G_getLS(20, 16), CCSizeMake(dateLb:getPositionX() - dateLb:getContentSize().width - 40, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0, 1))
            descLb:setPosition(20, dateLb:getPositionY())
            descLb:setColor(G_subTitleColor)
            bgSprite:addChild(descLb, 2)
            
            local rewardsAum = self:formatUniformList(cellData[3])
            local rewardCount = SizeOfTable(rewardsAum) -- 军装奖励数量

            local rewardsHarmony -- 审核版奖励
            local tempParam = 0
            if base.harmonyversion == 1 and cellData[4] then
                rewardsHarmony = FormatItem(cellData[4])[1]
                tempParam = 100
            end
            
            local rewardTv
            local function initRewards(parent, rewardPanelH)
                local iconSize = 160
                local spaceW = 10
                if rewardsAum then  -- 军装奖励
                    for k, itemData in pairs(rewardsAum) do
                        if itemData then
                            -- 检查tableview是否滑动
                            local function clickIcon()
                                armyUniformVoApi:showUniformInfoSD(self.layerNum + 1, self, itemData, {showType = 0})
                            end
                            local icon, iconBg = armyUniformVoApi:getIconSp(itemData, {touch = clickIcon, bg = 1, layerNum = self.layerNum + 1, showType = 0})
                            if icon then
                                local px, py =  tempParam + 20 + iconSize/2 + (k - 1 ) * (iconSize + spaceW), rewardPanelH * 0.6
                                icon:setPosition(px, py)
                                icon:setAnchorPoint(ccp(0.5, 0.5))
                                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                                icon:setIsSallow(false)
                                icon:setScale(80 / icon:getContentSize().height)
                                parent:addChild(icon, 1)
                            end
                        end
                    end

                end

                -- 和谐奖励
                if rewardsHarmony then
                    local iconX =  20 + 50  --(iconSize + spaceW) * rewardCount
                    local icon, iconScale = G_getItemIcon(rewardsHarmony, 80, true, self.layerNum)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(ccp(iconX, rewardPanelH * 0.6))
                    parent:addChild(icon)
                    
                    local numLabel = GetTTFLabel("x"..FormatNumber(rewardsHarmony.num), 20 / iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(icon:getContentSize().width - 10, 5)
                    icon:addChild(numLabel, 1)
                end
            end
            if rewardCount > 1 then
                local function eventHandler(handler, fn, index, cel)
                    if fn == "numberOfCellsInTableView" then
                        return 1
                    elseif fn == "tableCellSizeForIndex" then
                        local tmpSize
                        local totalWidth = rewardCount * 170 + 40
                        if base.harmonyversion == 1 and rewardsHarmony then
                            totalWidth = totalWidth + 90
                        end
                        tmpSize = CCSizeMake(totalWidth, self.cellHeight - 50)
                        return tmpSize
                    elseif fn == "tableCellAtIndex" then
                        local cell = CCTableViewCell:new()
                        cell:autorelease()
                        initRewards(cell, self.cellHeight - 50, true, idx + 1)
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
                rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(bgSprite:getContentSize().width, self.cellHeight - 50), nil)
                rewardTv:setPosition(ccp(0, 0))
                rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
                bgSprite:addChild(rewardTv, 2)
                rewardTv:setMaxDisToBottomOrTop(50)
            else
                initRewards(bgSprite, (self.cellHeight - 50))
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acJscs2LogDialog:formatUniformList(list)
    local bRet = {}
    for k, v in pairs(list) do
        local vo = armyUniformVo:new()
        vo:initWithData(k, v)
        table.insert(bRet, vo)
    end
    return bRet
end
