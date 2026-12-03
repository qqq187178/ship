-- 龙舟竞赛 阶段奖励预览弹板
acLzjsRPreviewSD=newSmallDialog:new()

function acLzjsRPreviewSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acLzjsRPreviewSD:initContent()
    self.allTabs = nil
    local curStage = acLzjsVoApi:getCurStageNum()
    self.selectedTabIndex = curStage
	self.tv = nil

	local tabArr = self.dataTb.tabArr
	-- 页签按钮
	self:initTabBtn(tabArr)
end

function acLzjsRPreviewSD:initTabBtn(tabArr)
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
		local picName,picNameDown = "ac_lzjs_tab3Btn.png", "ac_lzjs_tab3BtnDown.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setScaleX(btnW1/G_getW(tabBtnItem))
		tabBtnItem:setScaleY(60/G_getH(tabBtnItem))

		local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(ccp(btnX,self.dialogHeight-76))
		self.bgLayer:addChild(lb, 3)
        self.allTabs[k]= {tabBtn = tabBtnItem, tabLb = lb}
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)
   

	self:tabClick(self.selectedTabIndex)

    -- 一行描述
    local appearVersion = acLzjsVoApi:getAppear()
    local str = getlocal("ac_lzjsv"..appearVersion.."_lb_rewardGetDesc")
    if appearVersion == 3 then
        str = getlocal("ac_lzjsv2_lb_rewardGetDesc")
    end
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 18),str, G_getLS(20, 18), self.dialogWidth-10, {anchorCcp=ccp(0.5,0),lbType="center",fColor=G_tabTitleColorSelected, childNum=1})

    -- tableView
    local topH = 110
    local tvY = botDescLb:getPositionY() + G_getH(botDescLb) + 5
    local tvH = self.dialogHeight - topH - tvY
    local size = SizeOfTable(self.allTabs)
    if size == 1 then
        topH = 55
        tvH = self.dialogHeight - topH - tvY
        self.allTabs[1].tabBtn:setVisible(false)
        self.allTabs[1].tabLb:setVisible(false)
    else
         -- 防止点穿
        tvH = self.dialogHeight - topH - tvY
        local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvH+tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, topH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
        local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, tvY), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    end
   
    self.showTb = self:getRewardData()     
	self.cellHight = 140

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
end


function acLzjsRPreviewSD:eventHandler(handler,fn,idx,cel)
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
        local cellBkg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHight), "newUI_bkg6.png", CCRect(15,15,1,1), CCSizeMake(self.dialogWidth-20, self.cellHight-10), {anchorCcp=ccp(0.5, 1), childNum=1})

        -- 标题背景
        local titleBg = G_addSp(cellBkg, ccp(0, G_getH(cellBkg)), "ac_lzjs_titleBg.png", {anchorCcp=ccp(0, 1), childNum=1})

        local lbX = 30
        -- 前进距离
        local distanceLb = G_addLb(titleBg, ccp(lbX, G_getH(titleBg)/2), getlocal("ac_lzjs_lb_distance", {rInfo.distance}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

        -- 奖励展示
        local rewardInfo = FormatItem(rInfo.r, nil, true)
        local iconSize = 70
        local iconInterval = 15
        local iconY = 45
        for i = 1, SizeOfTable(rewardInfo), 1 do
            local itemInfo = rewardInfo[i]
            local iconX = lbX + (i-1)*(iconSize + iconInterval)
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

function acLzjsRPreviewSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v.tabBtn:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v.tabBtn:setEnabled(true)
        end
    end

    self.showTb = self:getRewardData()

	if self.tv ~= nil then
		self.tv:reloadData()
	end
end

function acLzjsRPreviewSD:getRewardData()
    local rewardList = G_clone(acLzjsVoApi:getAcCfg("rewardList"))
    local rCfg = rewardList[self.selectedTabIndex]
    -- 排序
    local function sortFunc(a,b)
        if a and b and a.distance and b.distance then
            return a.distance>b.distance
        end
    end
    table.sort(rCfg,sortFunc)

	return rCfg
end

function acLzjsRPreviewSD:dispose()
    self.layerNum = nil
    self.allTabNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
