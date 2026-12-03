-- 周年集运字图收集记录的弹板
acZnjyLogDialog=smallDialog:new()

function acZnjyLogDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.selectedTabIndex = 1

    return nc
end

function acZnjyLogDialog:init(layerNum,dialogSize,logList, closeCallback)
    local vo = acZnjyVoApi:getAcVo()
    self.layerNum = layerNum
    self.contentTvTb = {}

    self.recLog = {}
    self.giveLog = {}
    self.closeCallback = closeCallback
    if logList then
        self.recLog = logList.rec
        self.giveLog = logList.give
    end

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(dialogSize)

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
        if closeCallback then
            closeCallback()
        end
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 15,self.bgSize.height-closeBtnItem:getContentSize().height - 10))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("ac_znjy_lb12")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    -- titleLb:setColor(G_ColorYellowPro)
    
    local strSize2 = G_getLS(20,16)

    local blackBgPosY = 100

    -- 底下的黑背景
    local blackBgHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 20 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    -- tabBtn
    self.allTabs={}
    local tabBtn=CCMenu:create()
    local tabStrTb = {getlocal("ac_znjy_lb10"),getlocal("ac_znjy_lb11")}

    local btnW1=260
    local midW1=5
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_gold_1.png","newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), blackBgHeight - 10 - tabBtnItem:getContentSize().height + blackBgPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    self.bgLayer:addChild(tabBtn, 2)

    self.allTabNum = SizeOfTable(self.allTabs)

    self.tvH = blackBgHeight - 10 - 85

    self:initContent() -- 主体内容

    self:tabClick(1)

    -- 关闭
    local menuItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",close,1000,getlocal("fight_close"),strSize2)
    menuItem:setEnabled(true);
    local menu=CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width/2,50))
    menu:setTouchPriority(-(self.layerNum-1)*20-7);
    self.bgLayer:addChild(menu,3)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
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

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
    
end

function acZnjyLogDialog:initContent()
    local vo = acZnjyVoApi:getAcVo()
    local fontSize = G_getLS(20,18)
    self.noDataLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.tvH/2 + 100), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5)})

    if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 2
        local tvWidth = self.bgSize.width - 20
        local tvHeight = self.tvH

	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(tvWidth, tvHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 105)
            
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(10)
	            layer:setVisible(true)
			end

			local layerTv = nil
            local cellHeight = 145

            local function recLogTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return self:getCellNum(1)
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(tvWidth,cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local cellIndex = idx + 1
                    local vo = acZnjyVoApi:getAcVo()
                    local cellData = self.recLog[idx + 1]
            
                    -- 背景
                    local cellBkgStr = "ac_znjy_qz_cellbg.png"
                    local str1 = getlocal("ac_znjy_lb10")
                    local headId = cellData[5] or playerVoApi:getDefaultPic(1)-- 头像
                    local apic = cellData[6] or ""
                    local bpic = cellData[7] or ""

                    local cellBkg = G_addScale9Sp(cell, ccp(0, cellHeight - 5), cellBkgStr, CCRect(13, 13, 2, 2), CCSizeMake(G_getW(self.bgLayer) - 20, 139), {anchorCcp=ccp(0, 1)})
                    G_addSp(cellBkg, ccp(0, G_getH(cellBkg)), "ac_znjy_smalltitlebg.png", {anchorCcp=ccp(0, 1), layerNum=self.layerNum})

                    -- 标题
                    local titleLb = G_addLb(cellBkg, ccp(15, G_getH(cellBkg) - 5), str1, G_getLS(22,16), {anchorCcp=ccp(0, 1)})
                    
                    -- 玩家头像框
                    local posY = 50
                    local playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
            
                    if playerIcon then
                        playerIcon:setAnchorPoint(ccp(0, 0.5))
                    	playerIcon:setPosition(titleLb:getPositionX(), posY)
                    	cellBkg:addChild(playerIcon,2)
                    	playerIcon:setScale(80/playerIcon:getContentSize().height)
                    end
                    -- 玩家名字
                    local playerName = cellData[2] or "" -- 玩家名字
                    local nameLb = G_addWrapLb(cellBkg, ccp(playerIcon:getPositionX() + 90, posY), playerName, G_getLS(20,16), 140, {anchorCcp=ccp(0, 0.5), lbType="left"})

                    -- 字图的图片
                    local rewardTb = FormatItem(vo.acCfg.p1, nil, true)
                    local itemKey = tonumber(string.sub(cellData[3], string.len("znjy_p") + 1))
                    if vo.appear == 2 then
                        itemKey = itemKey - 6
                    elseif vo.appear == 3 then
                        itemKey = itemKey - 12
                    elseif  vo.appear == 4 then
                        itemKey = itemKey - 19
                    elseif  vo.appear == 5 then
                        itemKey = itemKey - 26
                    elseif  vo.appear == 6 then
                        itemKey = itemKey - 32
                    end
                    local icon, iconScale = G_getItemIcon(rewardTb[itemKey], 80, true, self.layerNum)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                    icon:setAnchorPoint(ccp(0, 0.5))
                    icon:setPosition(ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, posY))
                    cellBkg:addChild(icon)
            
                    -- 收取按钮
                    local hasGot = (cellData[4] == 1)
                    local function clkHandler()
                        local function requestCallback()
                            self:refreshLogData()
                        end
                        acZnjyVoApi:getWord(cellData[8], itemKey, requestCallback)
                    end
                    local btnStr = getlocal("ac_anniversary2_btn_get")
                    if hasGot then -- 已领取
                        btnStr=getlocal("ac_anniversary2_btn_got")
                    end
                    local btn=G_addBtn(cellBkg, self.layerNum, ccp(G_getW(cellBkg) - 10,  posY), btnStr, "ac_znjy_btg.png", "ac_znjy_btg.png", clkHandler,{anchorCcp=ccp(1, 0.5)})
                    btn:setEnabled(hasGot == false)

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end

            local function giveLogTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return self:getCellNum(2)
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(tvWidth,cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local cellIndex = idx + 1
                    local vo = acZnjyVoApi:getAcVo()
                    local cellData = self.giveLog[idx + 1]
            
                    -- 背景
                    local cellBkgStr = "ac_znjy_qz_cellbg.png"
                    local str1 = getlocal("ac_znjy_lb11")
                    local headId = cellData[4] or playerVoApi:getDefaultPic(1) -- 头像
                    local apic = cellData[5] or ""
                    local bpic = cellData[6] or ""

                    local cellBkg = G_addScale9Sp(cell, ccp(0, cellHeight - 5), cellBkgStr, CCRect(13, 13, 2, 2), CCSizeMake(G_getW(self.bgLayer) - 20, 139), {anchorCcp=ccp(0, 1)})
                    G_addSp(cellBkg, ccp(0, G_getH(cellBkg)), "ac_znjy_smalltitlebg.png", {anchorCcp=ccp(0, 1), layerNum=self.layerNum})
                    -- 标题
                    local titleLb = G_addLb(cellBkg, ccp(15, G_getH(cellBkg) - 5), str1, G_getLS(22,16), {anchorCcp=ccp(0, 1)})
                    
                    -- 玩家头像框
                    local posY = 50
                    local playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
            
                    if playerIcon then
                        playerIcon:setAnchorPoint(ccp(0, 0.5))
                    	playerIcon:setPosition(titleLb:getPositionX(), posY)
                    	cellBkg:addChild(playerIcon,2)
                    	playerIcon:setScale(80/playerIcon:getContentSize().height)
                    end
                    -- 玩家名字
                    local playerName = cellData[2] or "" -- 玩家名字
                    local nameLb = G_addWrapLb(cellBkg, ccp(playerIcon:getPositionX() + 90, posY), playerName, G_getLS(20,16), 140, {anchorCcp=ccp(0, 0.5), lbType="left"})

                    -- 字图的图片
                    local rewardTb = FormatItem(vo.acCfg.p1, nil, true)
                    local itemKey = tonumber(string.sub(cellData[3], string.len("znjy_p") + 1))
                    if vo.appear == 2 then
                        itemKey = itemKey - 6
                    elseif vo.appear == 3 then
                        itemKey = itemKey - 12
                    elseif  vo.appear == 4 then
                        itemKey = itemKey - 19
                    elseif  vo.appear == 5 then
                        itemKey = itemKey - 26
                    elseif  vo.appear == 6 then
                        itemKey = itemKey - 32
                    end
                    local icon, iconScale = G_getItemIcon(rewardTb[itemKey], 80, true, self.layerNum)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                    icon:setAnchorPoint(ccp(0, 0.5))
                    icon:setPosition(ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, posY))
                    cellBkg:addChild(icon)

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end

            local hd1
            if kk == 1 then
                hd1 = LuaEventHandler:createHandler(recLogTvCallBack)
            else
                hd1 = LuaEventHandler:createHandler(giveLogTvCallBack)
            end
            
            layerTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(tvWidth, tvHeight),nil)
            layerTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            layerTv:setAnchorPoint(ccp(0,0))
            layerTv:setPosition(ccp(0, 0))
            layerTv:setMaxDisToBottomOrTop(80)

            layer:addChild(layerTv, 2)

	        self.contentTvTb[kk] = layerTv
	    end
	else
        if self.contentTvTb then
			for k,v in pairs(self.contentTvTb) do
				if k == 1 and v then
					local recordPoint = v:getRecordPoint()
					v:reloadData()
					v:recoverToRecordPoint(recordPoint)
				else
					v:reloadData()
				end
			end
		end
	end
end

function acZnjyLogDialog:refreshLogData()
    local function requestCallback(logList)
        self.recLog = {}
        self.giveLog = {}
        if logList then
            self.recLog = logList.rec
            self.giveLog = logList.give
        end
        self:updateUI()
    end
    acZnjyVoApi:log(requestCallback)
end

function acZnjyLogDialog:getCellNum(kk)
    local cellNum = #self.recLog
    if kk == 2 then
        cellNum = #self.giveLog
    end
    return cellNum
end

function acZnjyLogDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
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
    self:switchTab(idx)
end

function acZnjyLogDialog:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(10, 105))
                self.layerTb[i]:setVisible(true)
            end
            
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999333,0))
                self.layerTb[i]:setVisible(false)
            end
        end
    end

    local hasNoData = true
    if tabIdx == 1 then
        if #self.recLog > 0 then
            hasNoData = false 
        end
    elseif tabIdx == 2 then
        if #self.giveLog > 0 then
            hasNoData = false 
        end
    end
    self.noDataLb:setVisible(hasNoData)
end

function acZnjyLogDialog:updateUI()
    if self.contentTvTb and self.contentTvTb[1] then
        local recordPoint = self.contentTvTb[1]:getRecordPoint()
        self.contentTvTb[1]:reloadData()
        self.contentTvTb[1]:recoverToRecordPoint(recordPoint)
    end
end

function acZnjyLogDialog:dispose()
    self.recLog = nil
    self.giveLog = nil
	self.layerNum = nil
	self.bgSize = nil
    self.allTabs = nil
    self.noDataLb = nil
    for k=1,self.allTabNum do
        if self.layerTb[k]~=nil then
            self.contentTvTb[k] = nil
            self.layerTb[k] = nil
        end
    end
    self.contentTvTb = nil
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

