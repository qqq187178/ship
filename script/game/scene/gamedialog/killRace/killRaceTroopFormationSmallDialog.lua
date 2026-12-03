-- 夺海奇兵 阵型小面板
killRaceTroopFormationSmallDialog=smallDialog:new()

function killRaceTroopFormationSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
    self.__index=self

	nc.troopType = 40
    nc.isShowTank = 1

	return nc
end

function killRaceTroopFormationSmallDialog:init(layerNum,parentCallBack,parentLayer)
	self.isTouch = nil
	self.isUseAmi = true
	self.layerNum = layerNum

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(550,700)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	dialogBg:setTouchPriority(-(layerNum-1)*20-2)

	local alphaBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	alphaBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	alphaBg:setAnchorPoint(ccp(0.5,0.5))
	alphaBg:setPosition(ccp(0,0))
	alphaBg:setOpacity(220)
    alphaBg:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:addChild(alphaBg,1)

	local titleLb = GetTTFLabel(getlocal("formation"),35)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-40))
	dialogBg:addChild(titleLb)

	local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-8)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-85))
    topForbidSp:setTouchPriority(-(layerNum-1)*20-7)
    topForbidSp:setVisible(false)
    dialogBg:addChild(topForbidSp,1)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setAnchorPoint(ccp(0.5,1))
    bottomForbidSp:setPosition(ccp(self.bgSize.width/2,5))
    bottomForbidSp:setTouchPriority(-(layerNum-1)*20-7)
    bottomForbidSp:setVisible(false)
    dialogBg:addChild(bottomForbidSp,1)

	-- 内容
	self:initContent(parentCallBack,parentLayer)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function killRaceTroopFormationSmallDialog:initContent(parentCallBack,parentLayer)

    local bgWidth = self.bgSize.width
    local bgHeight = self.bgSize.height

	-- 背景
	local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
    backSprie:setContentSize(CCSize(bgWidth-10,bgHeight-80-12))
   	backSprie:setAnchorPoint(ccp(0,0))
   	backSprie:setPosition(ccp(5,6))
    self.bgLayer:addChild(backSprie,2)
	
    local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end

	local tableView
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return killRaceCfg.formationNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(bgWidth-20,180)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellWidth=bgWidth-20
            local cellHeight=180

            local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
            bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
            bgSprie:setAnchorPoint(ccp(0.5,0.5))
            bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            cell:addChild(bgSprie)

            local headerSp=CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
            headerSp:setAnchorPoint(ccp(0.5,1))
            headerSp:setPosition(ccp(cellWidth/2,bgSprie:getContentSize().height))
            bgSprie:addChild(headerSp)

            local headerLb = GetTTFLabelWrap(getlocal("formation_index",{idx+1}),fontSize,CCSizeMake(headerSp:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            headerLb:setPosition(getCenterPoint(headerSp))
            headerSp:addChild(headerLb)

            local isSaved,fleetInfo=killRaceVoApi:getFormationByIndex(idx+1,self.troopType)
            local function storageHandler()
                if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local tankTab=tankVoApi:getTanksTbByType(self.troopType)
                    killRaceVoApi:saveFormationByIndex(idx+1,tankTab,self.troopType)
                    if tableView then
                        local recordPoint=tableView:getRecordPoint()
                        tableView:reloadData()
                        tableView:recoverToRecordPoint(recordPoint)
                    end
                    self:close()
                end
            end
            local saveItem
            if isSaved==true then
                saveItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",storageHandler,nil,getlocal("cover"),25)
                saveItem:setPosition(ccp(cellWidth/2-120,60))
            else
                saveItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",storageHandler,nil,getlocal("storage"),25)
                saveItem:setPosition(ccp(cellWidth/2,60))
            end
            local saveMenu=CCMenu:createWithItem(saveItem)
            saveMenu:setPosition(ccp(0,0))
            saveMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            bgSprie:addChild(saveMenu,2)

            if isSaved==true then
                local function readHandler()
                    if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        -- 检查阵型内是否有限制兵种
                        if killRaceVoApi:checkTroopGradeLock(fleetInfo)==false then
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("killRace_troop_formation_lock"),nil,self.layerNum+1)
                            do return end
                        end
                        local function loadHandler()
                            for k,v in pairs(fleetInfo) do
                                if v and SizeOfTable(v)>0 then
                                    tankVoApi:setTanksByType(self.troopType,k,v[1],v[2])
                                else
                                    tankVoApi:deleteTanksTbByType(self.troopType,k)
                                end
                            end
                            -- 找到类对象，更新阵型
                            local editTroopTd = killRaceVoApi:getEditTroopDialog()
                            if editTroopTd then
                                editTroopTd:updateSelect(self.troopType,parentLayer,self.layerNum-1,self.isShowTank,fleetInfo)
                            end
                            if parentCallBack then
                                parentCallBack(fleetInfo)
                            end
                            self:close()
                        end

                        -- 兵池数据
                        local troopPool = killRaceVoApi:getTroopPool()
                        -- 创建数组，key为fleetId，value为num
                        local fleetNumTb = {}
                        -- 处理兵池数据
                        for k,v in pairs(troopPool) do
                            fleetNumTb[v[1]] = tonumber(v[2]) 
                        end
                        -- 兵池是否足够
                        local isEnough = true
                        -- 需要兑换的舰船数组
                        local needBuyTb = {}
                        -- 遍历阵型，如果有不足的舰船需要提示是否兑换 
                        for k,v in pairs(fleetInfo) do
                            if v and SizeOfTable(v)>0 then
                                if fleetNumTb[v[1]] and fleetNumTb[v[1]]>=v[2] then
                                    fleetNumTb[v[1]] = fleetNumTb[v[1]] - v[2]
                                else -- 不足以兑换
                                    isEnough = false
                                    table.insert(needBuyTb,"a"..v[1])
                                end
                            end
                        end
                        if SizeOfTable(needBuyTb)>0 then
                            -- 是否可以兑换
                            local canExchange=true
                            local hasCostFleetTb = {}
                            for k,v in pairs(needBuyTb) do
                                local fleetId = tonumber(RemoveFirstChar(v))
                                -- 需要的数量
                                local needNum = killRaceVoApi:getTroopExchangeCostNum(k) or 0
                                -- 当前拥有的全部数量
                                local hasNum = tankVoApi:getTankCountByItemId(fleetId)
                                -- 如果之前已经有此舰船的兑换需求，则计算剩余数量
                                if hasCostFleetTb[fleetId] then
                                    hasNum = hasNum - hasCostFleetTb[fleetId]
                                end
                                if hasNum<needNum then
                                    canExchange = false
                                    do break end
                                else
                                    -- 可兑换，记录数量，方便后面统计判断
                                    if hasCostFleetTb[fleetId]==nil then
                                        hasCostFleetTb[fleetId] = needNum
                                    else
                                        hasCostFleetTb[fleetId] = hasCostFleetTb[fleetId] + needNum
                                    end
                                end
                            end
                            if canExchange==true then
                                -- 请求一键补兵
                                local function oneKeyCallBack()
                                    local function oneKeyHandler()
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_ok_title"),30)
                                        loadHandler()
                                    end
                                    local sendData = {}
                                    for k,v in pairs(needBuyTb) do
                                        local needNum = killRaceVoApi:getTroopExchangeCostNum(k) or 0
                                        table.insert(sendData,{v,needNum})
                                    end
                                    killRaceVoApi:requestTroopExchange(oneKeyHandler,sendData)
                                end
                                -- 已经设置自动补兵
                                if killRaceVoApi:checkAutoExchange()==true then
                                    oneKeyCallBack()
                                else
                                    killRaceVoApi:showKillRaceTroopOneKeyDialog(self.layerNum+1,needBuyTb,oneKeyCallBack)
                                end
                            else
                                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("killRace_troop_formation_no_fleet"),nil,self.layerNum+1)
                            end
                        else
                            loadHandler()
                        end
                    end
                end
                local readItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",readHandler,nil,getlocal("read"),25)
                readItem:setPosition(ccp(cellWidth/2+120,60))
                local readMenu=CCMenu:createWithItem(readItem)
                readMenu:setPosition(ccp(0,0))
                readMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                bgSprie:addChild(readMenu,2)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth-20,bgHeight-80-20-10),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tableView:setPosition(ccp(10,14))
    self.bgLayer:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(120)
end

function killRaceTroopFormationSmallDialog:dispose()
    self.troopType = nil
    self.isShowTank = nil
end







