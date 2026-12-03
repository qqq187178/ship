
-- 挂机玩法 竞技场排行榜弹板
tankAdventureRankSD=newSmallDialog:new()

function tankAdventureRankSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acLzjs/acLzjsImages")

	return nc
end

function tankAdventureRankSD:disposeOther()
    G_rp("public/acLzjs/acLzjsImages")

    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
        self.overDayEventListener = nil
    end

end

function tankAdventureRankSD:initOtherParams(params)
    if params.rankData then
        self.rankData = params.rankData
    end

    -- self.rankData = {
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 12},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "asc", 1, "", "", 10},
    --     {"", "", "ad", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaadcdcaa", 1, "", "", 10},
    --     {"", "", "aaaa", 1, "", "", 10},
    --     {"", "", "aaaada", 1, "", "", 10},
    --     {"", "", "aaa", 1, "", "", 13},
    -- }
end

function tankAdventureRankSD:initContent()
    self.tabIdx = 1
    self.lbXTb = {70, 205, self.dialogWidth-70}

    self.bgLayer:setOpacity(0)
    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self:close()
    end

    local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 0), "tankAdventure_sdBg.png", CCRect(240, 25, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp = ccp(0.5,0), childNum=0})
    local mw,mh = G_getW(bg), G_getH(bg)

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(mw/2+2,G_getH(bg) + 4), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(self.dialogWidth, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg), self.titleStr,G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self.overDayEventListener = function()
        
    end
    if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end

    -- 页签
    self.lbTb = {}
    local tabStrTb = {getlocal("alienMines_rank"), getlocal("crazytank_rankreward")}
	local tabBtn=CCMenu:create()
	local tabNum = 2
	local btnW1=273
	local midW1=1
	local sx=G_getCenterSx(self.dialogWidth, btnW1, tabNum, midW1)
	local tabPosY = self.dialogHeight - 40
	for i=1,tabNum,1 do
		local btnX = sx + (i-1)*(btnW1 + midW1)
		local function tabClick()
            if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
                self.tabIdx=2
                self.tab1Btn:setEnabled(true)
                self.tab2Btn:setEnabled(false)
                if self.lbTb[1] and self.lbTb[1].setColor then
                    self.lbTb[1]:setColor(ccc3(151, 151, 151))
                end
                if self.lbTb[2] and self.lbTb[2].setColor then
                    self.lbTb[2]:setColor(ccc3(16, 38, 40))
                end
            elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
                self.tabIdx=1
                self.tab2Btn:setEnabled(true)
                self.tab1Btn:setEnabled(false)
                if self.lbTb[1] and self.lbTb[1].setColor then
                    self.lbTb[1]:setColor(ccc3(16, 38, 40))
                end
                if self.lbTb[2] and self.lbTb[2].setColor then
                    self.lbTb[2]:setColor(ccc3(151, 151, 151))
                end
            end
            self:refresh()
		end
		local picName,picNameDown = "tankAdventure_sdTab1.png","tankAdventure_sdTab1_down.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		self["tab"..i.."Btn"]=tabBtnItem

		local lb=GetTTFLabelWrap(tabStrTb[i],G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX,tabPosY-G_getH(tabBtnItem)/2))
		self.bgLayer:addChild(lb, 3)

        self.lbTb[i] = lb
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)

    if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
		self.tab1Btn:setEnabled(false)
		self.tab2Btn:setEnabled(true)
        if self.lbTb[1] and self.lbTb[1].setColor then
            self.lbTb[1]:setColor(ccc3(16, 38, 40))
        end
        if self.lbTb[2] and self.lbTb[2].setColor then
            self.lbTb[2]:setColor(ccc3(151, 151, 151))
        end
	elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
		self.tab2Btn:setEnabled(false)
		self.tab1Btn:setEnabled(true)
        if self.lbTb[1] and self.lbTb[1].setColor then
            self.lbTb[1]:setColor(ccc3(151, 151, 151))
        end
        if self.lbTb[2] and self.lbTb[2].setColor then
            self.lbTb[2]:setColor(ccc3(16, 38, 40))
        end
	end

    self:refresh()

    local tvY = 20
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 90), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function tankAdventureRankSD:refresh()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    if self.tabIdx==1 then
        self:showRankInfo(self.thisNode) 
    elseif self.tabIdx==2 then
        self:showRankRewardInfo(self.thisNode) 
    end
end

function tankAdventureRankSD:showRankInfo(parent)
    local tvY = 130
    local tvH = self.dialogHeight-90-tvY
    if SizeOfTable(self.rankData) <= 0 then
        local noDataLb = G_addLb(parent, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(51, 51, 51)})
        do return end
    end
    self.cellHeight = 112
    local function callBack(...)
        return self:eventHandler_rank(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv_rank=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv_rank:setPosition(ccp(0, tvY))
    self.tv_rank:setMaxDisToBottomOrTop(80)
    self.tv_rank:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    parent:addChild(self.tv_rank,1)

    -- 自己的排行信息
    local bgSp = G_addSp(parent,ccp(self.dialogWidth/2, 20),"tankAdventure_myRankBg.png",{anchorCcp=ccp(0.5, 0), childNum=1, noTouch=true})
    local myRankBg = G_addScale9Sp(bgSp, getCenterPoint(bgSp), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_getH(bgSp)), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})

    local rIdx = -1
    local passNum
    for k, v in pairs(self.rankData) do
        if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
            rIdx = k
            passNum = v[7]
            do break end
        end
    end
    if passNum == nil then
        passNum = tankAdventureVoApi:getMaxLevel()
    end
    local pic2 = playerVoApi:getPicOther()
    local myData = {"", "", G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()), playerVoApi:getPic() or 1, pic2[1] or "", pic2[2] or "", passNum}
    self:showRank(myData, rIdx, myRankBg, G_getH(myRankBg)/2)
end

function tankAdventureRankSD:showRank(rankData, rIndex, parent, contentY, isOther)
    if rIndex < 1 then
        G_addWrapLb(parent, ccp(self.lbXTb[1], contentY), getlocal("ac_zlcb_wsb"), G_getLS(20, 16), 80, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    elseif rIndex <= 3 then
        G_addSp(parent, ccp(self.lbXTb[1], contentY), "tankAdventure_rank"..(rIndex)..".png", {anchorCcp=ccp(0.5,0.5),childNum=2})
    else
        local numNode = CCNode:create()
        numNode:setAnchorPoint(ccp(0.5, 0.5))

        local nodeW = 0
        local len = string.len(rIndex)
        local scaleValue = 1
        local spPic = "tankAdventure_rankNum"
        for i=1,len do
            local picStr=spPic..string.sub(rIndex, i, i)..".png"
            local sp2=G_addSp(numNode, ccp(nodeW, 0), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
            nodeW = nodeW+sp2:getContentSize().width*scaleValue
        end
        numNode:setContentSize(CCSizeMake(nodeW, 1))
        numNode:setPosition(ccp(self.lbXTb[1],contentY))
        parent:addChild(numNode)
    end

    -- 头像
    local params = {}
    params.posX = 150
    params.posY = contentY
    params.headWidth = 80
    params.parent = parent

    params.pic = rankData[4] or 1
    params.border = rankData[5] or ""
    params.add = rankData[6] or ""

    G_addPhotoCommon(params, true, 2)

    -- 玩家名字
    local nameStr = rankData[3]
    if isOther == true then
        local serverName = GetServerNameByID(rankData[1])
        nameStr = serverName .. "-" .. (rankData[3] or "")
    end
    local nameLb = G_addWrapLb(parent, ccp(self.lbXTb[2]+5, contentY+5), nameStr, G_getLS(20, 18), 330, {anchorCcp=ccp(0, 0), lbType="left", childNum=2, fColor=ccc3(51, 51, 51)})

    -- 关卡
    local levelBg = G_addSp(parent, ccp(self.lbXTb[2], contentY-2), "tankAdventure_cdBg.png",{anchorCcp = ccp(0, 1), childNum=1})
    local levelIndex = rankData[7]
    local passLevelCfg = tankAdventureVoApi:getCfg()["leavereward"][levelIndex]
    local lbStr = getlocal("alliance_info_content")
    if passLevelCfg then
        local arr = Split(passLevelCfg.level, ",")
        lbStr = string.format("%s %s-%s", getlocal("tankAdventure_levelLb"..arr[1]), arr[2], arr[3])
    end
    local valueLb = G_addLb(levelBg, ccp(10, G_getH(levelBg)/2), lbStr, G_getLS(20,18), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=ccc3(51, 51, 51)})
end

function tankAdventureRankSD:eventHandler_rank(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.rankData)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth,self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1
        local rankData = self.rankData[rIndex]
        local bgStr = "tankAdventure_rankBg"..rIndex..".png"
        if idx >= 3 then
            bgStr = "ac_lhlj_black_sc9.png"
        end

        local cellBg
        local bgW = 525
        if idx < 3 then 
            cellBg = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHeight/2), bgStr, {anchorCcp=ccp(0.5, 0.5)})
            cellBg:setScaleX(bgW/G_getW(cellBg))
        else 
            cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight/2), bgStr, CCRect(5,5,1,1), CCSizeMake(bgW, self.cellHeight-5), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        self:showRank(rankData, rIndex, cell, self.cellHeight/2, true)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function tankAdventureRankSD:showRankRewardInfo(parent)
    local tvY = 20
    local tvH = self.dialogHeight-135-tvY
    self.rewardCfg = tankAdventureVoApi:getCfg()["rankList"]

    -- 标题
    self.xTb2 = {67, 165}
    local titleBgY, bgH = self.dialogHeight - 110, 35
    G_addScale9Sp(parent, ccp(20, titleBgY), "tankAdventure_rankTitleBg.png", CCRect(5,5,1,1), CCSizeMake(90, bgH), {anchorCcp=ccp(0, 0.5), childNum=0})
    G_addScale9Sp(parent, ccp(112, titleBgY), "tankAdventure_rankTitleBg.png", CCRect(5,5,1,1), CCSizeMake(self.dialogWidth-112-20, bgH), {anchorCcp=ccp(0, 0.5), childNum=0})
    G_addLb(parent, ccp(self.xTb2[1], titleBgY), getlocal("alliance_scene_rank"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(51, 51, 51)})
    G_addLb(parent, ccp(self.xTb2[2], titleBgY), getlocal("award"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(51, 51, 51)})

    self.cellHight2 = 90
    local function callBack(...)
        return self:eventHandler_reward(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv_reward=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv_reward:setPosition(ccp(0, tvY))
    self.tv_reward:setMaxDisToBottomOrTop(80)
    self.tv_reward:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    parent:addChild(self.tv_reward,1)
end

function tankAdventureRankSD:eventHandler_reward(handler,fn,idx,cel)
    local cellHeight = 90
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.rewardCfg)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth, cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1
        local rankCfgInfo = self.rewardCfg[rIndex]

        local bgW = self.dialogWidth-40
        local cellBg = G_addScale9Sp(cell, ccp(20, cellHeight/2), "ac_lhlj_black_sc9.png", CCRect(5,5,1,1), CCSizeMake(bgW, cellHeight-8), {anchorCcp=ccp(0, 0.5), childNum=1})

        -- 排名
        local rankStr = ""
        if #rankCfgInfo.rank == 2 then
            rankStr = rankCfgInfo.rank[1].."-"..rankCfgInfo.rank[2]
        else
            rankStr = rankCfgInfo.rank[1]
        end
        G_addLb(cell, ccp(self.xTb2[1], cellHeight/2), rankStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(51, 51, 51)})
        -- 奖励
        local rInfo = FormatItem(rankCfgInfo.re, nil, true)
        local iconW = 70
        local rBeginX = self.xTb2[2]
        for k, v in pairs(rInfo) do
            G_addItem(cell, self.layerNum, ccp(rBeginX+(k-1)*(iconW+5), cellHeight/2), iconW, v, {childNum = 3,anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true, numSize=18})
        end
        -- 线
        local lineSp = G_addSp(cell, ccp(110, cellHeight/2), "tankAdventure_line.png", {anchorCcp=ccp(0.5, 0.5)})
        lineSp:setScaleY(70/G_getH(lineSp))

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end