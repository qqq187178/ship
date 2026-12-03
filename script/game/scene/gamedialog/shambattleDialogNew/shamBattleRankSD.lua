-- 新版军演排行数据和排行奖励小面板 
shamBattleRankSD=smallDialog:new()

function shamBattleRankSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.selectedTabIndex = 1

    return nc
end

function shamBattleRankSD:init(layerNum,dialogSize,tbArr)
    self.layerNum = layerNum

    -- 排行数据
    self.rankList=arenaVoApi:getArenaVo().ranklist

    -- 排行奖励配置
    self.rankCfg = arenaVoApi:getRankRewardCfg() or {}
    self.bgSize = dialogSize

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("shanBattleReward_title")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)

    -- 底下的黑背景
    local blackBgPosY = 10
    local blackHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 10 - blackBgPosY
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, blackBgPosY), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width - 10, blackHeight), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=120})

    -- tabBtn
    self.allTabs={}
    local tabBtn=CCMenu:create()
    local tabPicName,tabPicNameDown = G_getTabPicName(2)

    local btnW1=220
    local midW1=10
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local tabY = titleLb:getPositionY() - G_getH(titleLb)/2 - 10
    for k,v in pairs(tbArr) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    self.bgLayer:addChild(tabBtn, 100)

    self.allTabNum = SizeOfTable(self.allTabs)

    self:show()

    self:initContent() -- 主体内容

    self:switchTab(1)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height - 50))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)


	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
    
end

function shamBattleRankSD:initContent()
    local fontSize = G_getLS(20,18)
    self.noDataLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height/2), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=2})
    -- self.noDataLb:setVisible(self.numCell <= 0)

    local layerW = self.bgSize.width

    -- 顶上的描述信息
    local backSprie=G_addScale9Sp(self.bgLayer, ccp(layerW/2, self.bgSize.height - 120), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(layerW-10, 55), {anchorCcp=ccp(0.5, 1), childNum=1} )
    self.descLb = G_addWrapLb(backSprie, getCenterPoint(backSprie), "", fontSize, G_getW(backSprie) - 10, {fColor=G_ColorWhite, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center"})

    local tvY = 10
    local tvHeight = backSprie:getPositionY() - G_getH(backSprie) - 10 - tvY
    local cellHeight = 100

    local function callBack(...)
        return self:eventHandler(...)
     end
     local hd= LuaEventHandler:createHandler(callBack)
     self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(layerW, tvHeight),nil)
     self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
     self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
     self.tv:setPosition(ccp(0, tvY))
     self.bgLayer:addChild(self.tv, 2)
     self.tv:setMaxDisToBottomOrTop(120)
end

function shamBattleRankSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)

    self.selectedTabIndex=idx

    if self.tv ~= nil then
        self.tv:reloadData()
    end

    self:switchTab(idx)
end

function shamBattleRankSD:switchTab(idx)
    if self.descLb then
        local descStr = ""
        if self.selectedTabIndex == 1 then
            descStr = getlocal("shamBattle_top100Des")
        else
            descStr =  getlocal("shanBattle_myRank",{arenaVoApi:getRanking()})
        end
        self.descLb:setString(descStr)
    end

    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            end
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
        end
    end


    local hasNoData = false
    self.noDataLb:setVisible(hasNoData)
end

function shamBattleRankSD:initRankCell(backsprite, cellIndex)
    local tlbSize=G_getLS(20, 16)
    -- 排名
    local rankPos = ccp(35, G_getH(backsprite)/2)
    local rankLb
    if cellIndex<=3 then
        local rankSp=CCSprite:createWithSpriteFrameName("top" .. cellIndex .. ".png")
        backsprite:addChild(rankSp)
        rankSp:setAnchorPoint(ccp(0.5,0.5))
        rankSp:setPosition(rankPos)
        rankSp:setScale(60/G_getW(rankSp))
    else
        local numRankStr = cellIndex
        rankLb = GetTTFLabelWrap(numRankStr,tlbSize,CCSizeMake(60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        backsprite:addChild(rankLb)
        rankLb:setPosition(rankPos)
    end

    local rankData = self.rankList[cellIndex]
    
    -- 玩家头像
    local headId = rankData[5] or 1
    local photoBoxTb = playerVoApi:getPicOther()
    local apic = rankData[6] or ""
    local bpic = rankData[7] or ""
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
    photoSp:setScale(50/G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(0, 0.5))
    photoSp:setPosition(ccp(70, G_getH(backsprite)/2))
    backsprite:addChild(photoSp, 2)

    -- 名字
    local namePos = ccp(125, G_getH(backsprite)/2)
    local nameStr = G_getShowNameForGm(rankData[1],rankData[2])
    if rankData[1]<=450 then
        nameStr=arenaVoApi:getNpcNameById(rankData[1])
    end

    local nameLb = GetTTFLabelWrap(nameStr,tlbSize,CCSizeMake(135,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(namePos);
    nameLb:setColor(G_subTitleColor)
    nameLb:setAnchorPoint(ccp(0, 0.5))
    backsprite:addChild(nameLb,2);

    -- 等级
    local lvPos = ccp(265, G_getH(backsprite)/2)
    local lvLb = GetTTFLabelWrap(G_LV()..rankData[3],tlbSize,CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lvLb:setPosition(lvPos);
    lvLb:setAnchorPoint(ccp(0, 0.5))
    backsprite:addChild(lvLb,2);

    -- 战斗力
    local powerPos = ccp(370, G_getH(backsprite)/2)
    local fightNum = getlocal("alliance_info_power")..FormatNumber(rankData[4])
    local powerLb = GetTTFLabel(fightNum,tlbSize);
    powerLb:setAnchorPoint(ccp(0, 0.5))
    powerLb:setPosition(powerPos);
    backsprite:addChild(powerLb,2);

    if rankData[1]==playerVoApi:getUid() then
        if rankLb then
            rankLb:setColor(G_ColorYellowPro)
        end
        nameLb:setColor(G_ColorYellowPro)
        lvLb:setColor(G_ColorYellowPro)
        powerLb:setColor(G_ColorYellowPro)
    end
end

function shamBattleRankSD:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
        local num = 0
        if self.selectedTabIndex == 1 then
            num=SizeOfTable(self.rankList)
        else
            num=SizeOfTable(self.rankCfg)
        end
        return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
        local lineHeight = 80
        tmpSize=CCSizeMake(self.bgSize.width, lineHeight)
        return  tmpSize

        -- if self.selectedTabIndex == 1 then
        --     tmpSize=CCSizeMake(self.bgSize.width, SizeOfTable(self.rankList) * lineHeight)
        -- else
        --     tmpSize=CCSizeMake(self.bgSize.width, SizeOfTable(self.rankCfg) * lineHeight)
        -- end
		-- return  tmpSize

	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        local cellHeight = 80
        local cellIndex = idx + 1
        local layerW = self.bgSize.width
        local cellBkgStr = "acDE_cellBkg.png"

        -- 背景
        local backsprite = G_addScale9Sp(cell, ccp(layerW/2, cellHeight), cellBkgStr, CCRect(15, 15, 1, 1), CCSizeMake(layerW - 10, cellHeight - 5), {anchorCcp=ccp(0.5, 1), touchNum=1, layerNum=self.layerNum})
        if cellIndex%2 == 0 then
            backsprite:setOpacity(0)
        end

        if self.selectedTabIndex == 1 then -- 排行榜
            if cellIndex <= 10 then
                self:initRankCell(backsprite, cellIndex)
            else
                local function delayshow()
                    self:initRankCell(backsprite, cellIndex)
                end
                local dly=CCDelayTime:create((cellIndex)*0.01)
                local callFunc=CCCallFunc:create(delayshow)
                local seq=CCSequence:createWithTwoActions(dly,callFunc)
                cell:runAction(seq)
            end

        else -- 排行奖励
            -- 排名
            local rankPos = ccp(70, G_getH(backsprite)/2)
            local fontSize = G_getLS(18, 16)
            if idx<3 then
                local rankSp=CCSprite:createWithSpriteFrameName("top" .. cellIndex .. ".png")
                backsprite:addChild(rankSp)
                rankSp:setAnchorPoint(ccp(0.5,0.5))
                rankSp:setPosition(rankPos)
            else
                local numRankStr = self:getNumRank(cellIndex)
                local rankStr = numRankStr
                if SizeOfTable(self.rankCfg) == cellIndex then
                    rankStr=getlocal("shamBattle_limitRank",{self.rankCfg[cellIndex].range[1]})
                end
                local rankLb = GetTTFLabelWrap(rankStr,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                backsprite:addChild(rankLb)
                rankLb:setPosition(rankPos)
            end

            -- 奖励展示
            local tb = self.rankCfg[cellIndex].reward
            for k,v in pairs(tb) do
                print(k,v)
            end

            local item = FormatItem(tb)
            for k,v in pairs(item) do
                local icon,scale=G_getItemIcon(v,50,true,self.layerNum+1)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setPosition(140+(k-1)*60, G_getH(backsprite)/2)
                backsprite:addChild(icon)

                local numLb = GetTTFLabel(v.num,(fontSize-2)/scale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getContentSize().width-5,5))
                icon:addChild(numLb)
            end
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

function shamBattleRankSD:getNumRank(idx)
    local rangeTb = self.rankCfg[idx].range
    if rangeTb[1]==rangeTb[2] then
        return rangeTb[1]
    end
    return (rangeTb[1] .. "-" .. rangeTb[2])
end

function shamBattleRankSD:updateUI()
    if self.noDataLb then
        -- self.noDataLb:setVisible(self.numCell <= 0)
    end

    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function shamBattleRankSD:dispose()

    -- self.numCell = nil

    self.selectedTabIndex = nil

	self.layerNum = nil
	self.bgSize = nil
    self.noDataLb = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end