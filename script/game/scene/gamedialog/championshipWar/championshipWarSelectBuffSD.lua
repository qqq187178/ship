-- 军团锦标赛个人战选择buff的弹板
championshipWarSelectBuffSD = newSmallDialog:new()

function championshipWarSelectBuffSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    require "luascript/script/componet/pageDialog"
    nc.selectPageIdx = 1
	return nc
end


function championshipWarSelectBuffSD:refreshInfo() 
    self.buffList = championshipWarVoApi:getPBattleBuff() -- 当前可以选择的buff

    self.showData = self.buffList[self.curPage]

    self.pageNum = SizeOfTable(self.buffList)

    self.selectPageIdx = math.min(self.pageNum, self.selectPageIdx)

    self.cellHeight = 135
end


function championshipWarSelectBuffSD:dispose()
    self.buffList = nil
    self.cellHeight = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    self = nil
end

function championshipWarSelectBuffSD:initContent()
    local bgWidth = self.dialogWidth
    local bgHeight = self.dialogHeight
    self.pageTvH = bgHeight - 190
    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, bgHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1)})

    self:refreshInfo()
    -- 代币数量
    self:refreshCoinNum()
    
    -- 属性总览按钮
    local function showOverviewSD()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        championshipWarVoApi:showAttTotalDialog(self.layerNum+1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 40), getlocal("battlebuff_overview"), "newUI_btn4.png", "newUI_btn4.png", showOverviewSD, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})

    local function callBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, self.pageTvH)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local layerList = {}
            for i = 1, self.pageNum, 1 do
                local buffInfo = championshipWarVoApi:formatBuffInfo(self.buffList[i].buffRange)

                local layer = self:getPageLayer(buffInfo, i)
                layer:setPosition(0, 0)
                cell:addChild(layer, 1)
                layerList[i] = layer
            end
            local pageTd = pageDialog:new()
            local function onPage(topage)
                for i1 = 1, self.pageNum, 1 do
                    if i1 == topage then
                        self.selectPageIdx = topage
                    end
                end
            end
            local specialTb = {}
            specialTb[3] = {}
            specialTb[3][5] = true
            pageTd:create("panelItemBg.png", CCSizeMake(bgWidth, self.pageTvH), CCRect(20, 20, 10, 10), cell, ccp(0, 0), self.layerNum, self.selectPageIdx, layerList, false, true, onPage, ccp(40, self.pageTvH-22), ccp(bgWidth - 40, self.pageTvH-22), nil, nil, nil, "newUI_arrow_left.png", nil, specialTb)
            
            return cell
        elseif fn == "ccTouchBegan" then
            self.isMoved = false
            return true
        elseif fn == "ccTouchMoved" then
            self.isMoved = true
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.pageTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, self.pageTvH), nil)
    self.pageTv:setPosition(0, 110)
    self.pageTv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.pageTv, 1)
end

function championshipWarSelectBuffSD:getPageLayer(infoData, pIdx)
    local layer = CCLayer:create()
    local layerHeight = self.pageTvH
    layer:setContentSize(CCSizeMake(self.dialogWidth, layerHeight))

    local titleBg = G_addSp(layer, ccp(self.dialogWidth/2, layerHeight), "killRace_titleBg.png", {anchorCcp=ccp(0.5,1), childNum=1})

    local lbStr = getlocal("championshipWar_lbBuffSelectTitle", {self.buffList[pIdx].buffIdx*3})
    local topTitleLb = G_addLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), lbStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
    -- self.topTitleLb = topTitleLb
    local cellWidth = self.dialogWidth

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(infoData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,self.cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local buffData = infoData[idx+1]
            local bgSp = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(cellWidth-16, self.cellHeight-5), {anchorCcp=ccp(0.5,1), chilNum=1})
            
            local function touchSelectHandler()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local state = championshipWarVoApi:getWarState()
                if state ~= 10 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                    do return end
                end
    
                local ownStarNum = championshipWarVoApi:getStarNum(championshipWarVoApi:getAttackNum()) --已获得的星星数
                local surplusStarNum = ownStarNum - championshipWarVoApi:getCostStarNum(championshipWarVoApi:getAttackNum()) --剩余的星星数
                if surplusStarNum < buffData.starNum then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_starNoEnough"), 30)
                    do return end
                end

                local bIdx = self.buffList[self.selectPageIdx].buffIdx
                championshipWarVoApi:selectProperty(idx+1, function()
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_selectPropertySuccceed"), 30)
                    local pageList = championshipWarVoApi:getPBattleBuff()
                    if pageList and SizeOfTable(pageList) <= 0 then
                        self:close()
                    else
                        self:refreshShowContent()
                    end
                    eventDispatcher:dispatchEvent("championshipWarPersonalDialog.refreshUI")
                end, bIdx)
            end
            local iconSize = 100
            local icon = CCSprite:createWithSpriteFrameName(buffData.icon)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setScale(iconSize / icon:getContentSize().height)
            icon:setPosition(10 + iconSize / 2, bgSp:getContentSize().height / 2)
            bgSp:addChild(icon)
    
            local btnScale = 0.8
            local selectBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png", touchSelectHandler, nil, getlocal("dailyAnswer_tab1_btn"), 20 / btnScale)
            selectBtn:setScale(btnScale)
            local selectMenu = CCMenu:createWithItem(selectBtn)
            selectMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            selectMenu:setPosition(bgSp:getContentSize().width - selectBtn:getContentSize().width * btnScale / 2 - 10, icon:getPositionY() - selectBtn:getContentSize().height * btnScale / 2)
            bgSp:addChild(selectMenu)

            local fontSize = G_getLS(20, 16)
    
            local costLb = GetTTFLabel(getlocal("willLostNums",{""}), fontSize)
            local costNumLb = GetTTFLabel(tostring(buffData.starNum), fontSize)
            local starSp = CCSprite:createWithSpriteFrameName("champ_juan.png")
            starSp:setScale((costNumLb:getContentSize().height + 10) / starSp:getContentSize().height)
            starSp:setPosition(selectMenu:getPositionX() + 20, selectMenu:getPositionY() + selectBtn:getContentSize().height * btnScale / 2 + starSp:getContentSize().height * starSp:getScale() / 2 + 10)
            bgSp:addChild(starSp)
    
            costLb:setAnchorPoint(ccp(1, 0.5))
            costLb:setPosition(starSp:getPositionX() - starSp:getContentSize().width * starSp:getScale() / 2, starSp:getPositionY())
            bgSp:addChild(costLb)
    
            costNumLb:setAnchorPoint(ccp(0, 0.5))
            costNumLb:setPosition(starSp:getPositionX() + starSp:getContentSize().width * starSp:getScale() / 2, starSp:getPositionY())
            bgSp:addChild(costNumLb)
    
            local desclBWidth = bgSp:getContentSize().width - iconSize - selectBtn:getContentSize().width * btnScale - 50
            local descLb, descLbHeight = G_getRichTextLabel(buffData.desc, nil, fontSize, desclBWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
            descLb:setAnchorPoint(ccp(0, 1))
            descLb:setPosition(icon:getPositionX() + iconSize / 2 + 10, icon:getPositionY() + descLbHeight*0.7 / 2)
            descLb:setScale(0.7)
            bgSp:addChild(descLb)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local buffTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, 410), nil)
    buffTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    buffTv:setPosition(ccp(0, 0))
    buffTv:setMaxDisToBottomOrTop(120)

    layer:addChild(buffTv)
    return layer
end

function championshipWarSelectBuffSD:refreshShowContent()
    self:refreshInfo()
    if self.pageTv then
        self.pageTv:reloadData()
    end

    -- if self.topTitleLb and self.showData then
    --     local lbStr = getlocal("championshipWar_lbBuffSelectTitle", {self.showData.buffIdx*3})
    --     self.topTitleLb:setString(lbStr)
    -- end

    self:refreshCoinNum()
end

function championshipWarSelectBuffSD:refreshCoinNum()
    if self.coinNode then
        self.coinNode:removeAllChildrenWithCleanup(true)
        self.coinNode = nil
    end

    local coinNode = CCNode:create()
    coinNode:setAnchorPoint(ccp(0.5, 0.5))
    coinNode:setPosition(ccp(self.dialogWidth/2, self.dialogHeight-157))
    self.bgLayer:addChild(coinNode, 4)

    local nodeW = 0
    local iconW = 40
    -- 拥有代币数量
    local ownStarNum = championshipWarVoApi:getStarNum(championshipWarVoApi:getAttackNum())  
    local ownLb = G_addLb(coinNode, ccp(nodeW, 0), getlocal("activity_vipAction_had") .. "：" .. ownStarNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=1})
    nodeW = nodeW + G_getW(ownLb) + 10
    local coinSp = G_addSp(coinNode, ccp(nodeW, 0), "champ_juan.png", {anchorCcp=ccp(0,0.5), childNum=1})
    coinSp:setScale(iconW/G_getW(coinSp))
    nodeW = nodeW + iconW + 10

    -- 剩余数量
    local surplusStarNum = ownStarNum - championshipWarVoApi:getCostStarNum(championshipWarVoApi:getAttackNum()) --剩余的星星数
    local leftNumLb = G_addLb(coinNode, ccp(nodeW, 0), getlocal("expeditionSurplus") .. "：" .. surplusStarNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=1})
    nodeW = nodeW + G_getW(leftNumLb) + 10
    local coinSp1 = G_addSp(coinNode, ccp(nodeW, 0), "champ_juan.png", {anchorCcp=ccp(0,0.5), childNum=1})
    coinSp1:setScale(iconW/G_getW(coinSp1))

    coinNode:setContentSize(CCSizeMake(nodeW,1))

    self.coinNode= coinNode
end