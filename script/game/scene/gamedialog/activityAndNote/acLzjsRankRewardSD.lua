-- 龙舟竞赛 排行奖励预览弹板
acLzjsRankRewardSD=newSmallDialog:new()

function acLzjsRankRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acLzjsRankRewardSD:initContent()
    self.allTabs = nil
    self.selectedTabIndex = 1
	self.tv = nil

	local tabArr = self.dataTb.tabArr
    self.stageNum = self.dataTb.stageNum
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acLzjsRankRewardSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

	local btnW1=(self.dialogWidth - 20)/tabNum - 10
	local midW1=10
	local sx=G_getCenterSx(self.dialogWidth, btnW1, tabNum, midW1)
	local tabPosY = self.dialogHeight - 50
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
		local picName,picNameDown = "ac_lzjs_tabBtn.png", "ac_lzjs_tabBtnDown.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setScaleX(btnW1/G_getW(tabBtnItem))
		tabBtnItem:setScaleY(60/G_getH(tabBtnItem))
		self.allTabs[k]=tabBtnItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX,self.dialogHeight-76))
		self.bgLayer:addChild(lb, 3)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)

	self:tabClick(self.selectedTabIndex)

    -- 一行描述
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 18), getlocal("ac_lzjs_lb_rewardSendDesc"), G_getLS(20, 18), self.dialogWidth-10, {anchorCcp=ccp(0.5,0),lbType="center",fColor=G_tabTitleColorSelected, childNum=1})

    -- 排名展示
    local rankStr = ""
    if self.selectedTabIndex == 1 then -- 个人排行
        local rankInfo = acLzjsVoApi:getPersonalRankData(self.stageNum)
        local rankNum = rankInfo and rankInfo[4] or nil -- 排名值
        local rankNeed = acLzjsVoApi:getAcCfg("pRankScoreLimit")
        if rankNum and rankInfo[3]>=rankNeed then
            rankStr = getlocal("ac_lzjs_lb_personalRank", {rankNum})
        else
            rankStr = getlocal("dimensionalWar_out_of_rank")
        end 
    else -- 军团排行
        local rankInfo = acLzjsVoApi:getAllianceRankData(self.stageNum)
        local rankNum = rankInfo and rankInfo[4] or nil -- 排名值
        local rankNeed = acLzjsVoApi:getAcCfg("aRankDistanceLimit")
        if rankNum and rankInfo[3]>=rankNeed then
            rankStr = getlocal("ac_lzjs_lb_allianceRank", {rankNum})
        else
            rankStr = getlocal("dimensionalWar_out_of_rank")
        end 
    end
    self.topDescLb = G_addLb(self.bgLayer, ccp(10, self.dialogHeight-110), rankStr, G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=2})

    -- tableView
    local topH = 135
    local tvY = botDescLb:getPositionY() + G_getH(botDescLb) + 5
    local tvH = self.dialogHeight - topH - tvY
    self.showTb = self:getRewardData()     
	self.cellHight = 95

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 1)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvH+tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, topH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, tvY), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

end


function acLzjsRankRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.showTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth,self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx + 1

        local rInfo = self.showTb[rIndex]

        -- 背景
        local bgStr = "ac_lzjs_rank_"..rIndex..".png"
        if idx >= 3 then
            bgStr = "ac_lzjs_rank_4.png"
        end
        local cellBkg
        if idx < 3 then 
            cellBkg = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHight), bgStr, {anchorCcp=ccp(0.5, 1)})
        else 
            cellBkg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHight), bgStr, CCRect(14,14,1,1), CCSizeMake(538, self.cellHight-10), {anchorCcp=ccp(0.5, 1), childNum=1})
        end

        -- 排名值
        local rankValue = rInfo.rank
        local rankSpX = 37
        local rankSpY = G_getH(cellBkg)/2
        if rIndex >= 1 and rIndex <= 3 then
            local rankicon = "common_rank"..rIndex.."Icon.png"
            local rankNumIcon = G_addSp(cellBkg, ccp(rankSpX, rankSpY), rankicon, {anchorCcp=ccp(0.5, 0.5)})
        else
            local numBg = G_addSp(cellBkg, ccp(rankSpX, rankSpY), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5)})
            local numStr = rankValue[1].."-"..rankValue[2]
            if rankValue[2] == 999999 then
                numStr = rankValue[1].."+"
            end
            if rankValue[1] == rankValue[2] then
                numStr = rankValue[1]
            end
            G_addWrapLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), numStr, 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        end

        -- 奖励展示
        local iconBeginX = 100
        local rewardInfo = FormatItem(rInfo.r, nil, true)
        local iconSize = 65
        local iconInterval = 10
        local iconY = G_getH(cellBkg)/2
        for i = 1, SizeOfTable(rewardInfo), 1 do
            local itemInfo = rewardInfo[i]
            local iconX = iconBeginX + (i-1)*(iconSize + iconInterval)
            local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
            -- 图标
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconX, iconY))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBkg:addChild(itemIcon,1)
            if itemInfo.type=="p" then
                G_showPropDetail2(itemInfo.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
            end

            -- 数量
            local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..itemInfo.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
        end
		
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acLzjsRankRewardSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end

    self.showTb = self:getRewardData()

	if self.tv ~= nil then
		self.tv:reloadData()
	end

    -- 排名展示
    if self.topDescLb and tolua.cast(self.topDescLb, "CCLabelTTF") then
        local rankStr = ""
        if self.selectedTabIndex == 1 then -- 个人排行
            local rankInfo = acLzjsVoApi:getPersonalRankData(self.stageNum)
            local rankNum = rankInfo and rankInfo[4] or nil -- 排名值
            local rankNeed = acLzjsVoApi:getAcCfg("pRankScoreLimit")
            if rankNum and rankInfo[3]>=rankNeed then
                rankStr = getlocal("ac_lzjs_lb_personalRank", {rankNum})
            else
                rankStr = getlocal("dimensionalWar_out_of_rank")
            end
        else -- 军团排行
            local rankInfo = acLzjsVoApi:getAllianceRankData(self.stageNum)
            local rankNum = rankInfo and rankInfo[4] or nil -- 排名值
            local rankNeed = acLzjsVoApi:getAcCfg("aRankDistanceLimit")
            if rankNum and rankInfo[3]>=rankNeed then
                rankStr = getlocal("ac_lzjs_lb_allianceRank", {rankNum})
            else
                rankStr = getlocal("dimensionalWar_out_of_rank")
            end 
        end
        self.topDescLb:setString(rankStr)
    end
end

function acLzjsRankRewardSD:getRewardData()
    local rCfg
    if self.selectedTabIndex == 1 then -- 个人排行奖励
        rCfg = acLzjsVoApi:getAcCfg("pRankList")[self.stageNum]
    elseif self.selectedTabIndex == 2 then -- 军团排行奖励
        rCfg = acLzjsVoApi:getAcCfg("aRankList")[self.stageNum]
    end
	return rCfg
end

function acLzjsRankRewardSD:dispose()
    self.layerNum = nil
    self.allTabNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
