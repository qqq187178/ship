-- 超时空补给舰 执行任务选船面板(所有船均可选择，满足分数即可)
tenderTaskExecuteSelectDialog=commonDialog:new()

function tenderTaskExecuteSelectDialog:new(parent,cellIdx,taskId)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.parent = parent
    nc.cellIdx = cellIdx -- 第几个任务
    nc.taskId = taskId -- 任务id
    
    nc.selectTb = {} -- 已经选择的舰船
    nc.selectPoint = 0 -- 已经选择舰船的总分数
    nc.selectTypeNum = 0 -- 已经选择的舰船种类数
    nc.cellNum = 0 -- tableview行数
    nc.oneRowNum = 4 -- tableview一行显示几个舰船

    nc.tv = nil
    nc.selectShipLb = nil

    return nc
end

function tenderTaskExecuteSelectDialog:resetTab()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    
    self:initContent()
end

function tenderTaskExecuteSelectDialog:initContent()
    
    local taskCfg = tenderCfg.taskList[self.taskId]
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setScale(2)
    topBg:setPosition(G_VisibleSizeWidth / 2, 0)
    topBg:setVisible(false)
    self.bgLayer:addChild(topBg)
    
    local topBg2=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
    if G_VisibleSizeHeight==960 then
        topBg2:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,100))
    else
        topBg2:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,150))
    end
    topBg2:setAnchorPoint(ccp(0.5,1))
    topBg2:setPosition(G_VisibleSizeWidth / 2,G_VisibleSizeHeight - 90)
    self.bgLayer:addChild(topBg2)

    local executeTimeLb = GetTTFLabelWrap(getlocal("tender_task_do_time", {GetTimeStr(taskCfg.timeNeed)}), 23, CCSizeMake(G_VisibleSizeWidth - 180, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    executeTimeLb:setAnchorPoint(ccp(0, 0.5))
    executeTimeLb:setPosition(35, topBg2:getContentSize().height*2/3+10)
    topBg2:addChild(executeTimeLb)
    
    self.selectShipLb = GetTTFLabelWrap("", G_getLS(23,18), CCSizeMake(G_VisibleSizeWidth - 180, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    self.selectShipLb:setAnchorPoint(ccp(0, 0.5))
    self.selectShipLb:setPosition(35, topBg2:getContentSize().height/3-10)
    topBg2:addChild(self.selectShipLb)
    self:refreshSelectShipLb()

    local function infoHandler()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",getlocal("tender_task_select_info_1"),getlocal("tender_task_select_info_2"),getlocal("tender_task_select_info_3"),getlocal("tender_task_select_info_4")}
        for k,v in pairs(tenderCfg.main.shipScore) do
            local str = getlocal("tender_task_select_info_5",{getlocal("serverCompetition_ship_color_"..G_shipColorMap[v.lv]),v.score})
            table.insert(tabStr,str)
        end
        table.insert(tabStr,"\n")
        tabStr = G_reverseTable(tabStr)
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(topBg2:getContentSize().width-25,topBg2:getContentSize().height/2)
    
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    infoMenu:setPosition(0,0)
    topBg2:addChild(infoMenu)

    local selectBgPosY = topBg2:getPositionY() - topBg2:getContentSize().height - 10
    local selectBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png", CCRect(24, 24, 2, 2), function()end)
    selectBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, selectBgPosY - 300))
    selectBg:setAnchorPoint(ccp(0.5, 1))
    selectBg:setPosition(G_VisibleSizeWidth / 2, selectBgPosY)
    self.bgLayer:addChild(selectBg)

    topBg:setVisible(true)
    topBg:setPosition(topBg:getPositionX(),selectBg:getPositionY()-100)
        
    local promptLb = GetTTFLabelWrap(getlocal("tender_task_select_limit"),G_t11,CCSizeMake(selectBg:getContentSize().width,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    promptLb:setAnchorPoint(ccp(0.5,0.5))
    promptLb:setPosition(selectBg:getContentSize().width/2, 20)
    selectBg:addChild(promptLb,1)

  	self:initTableView(selectBg)

    local promptLb2 = GetTTFLabelWrap(getlocal("tender_task_do_bottom_desc"),G_t15,CCSizeMake(selectBg:getContentSize().width,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    promptLb2:setAnchorPoint(ccp(0.5,0.5))
    promptLb2:setPosition(G_VisibleSizeWidth/2, 150)
    self.bgLayer:addChild(promptLb2,1)
    
    local function selectShipHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
    	local function selectCallBack(id,num)
            self:addSelectShip(id,num)
    		self:refreshTv()
        end
        -- 判断当前选择数量
        if self.selectPoint>=taskCfg.shipScore then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_full"),28)
            do return end
        end
        -- 最多选择十种舰船
        if SizeOfTable(self.selectTb)>=10 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_limit"),28)
            do return end
        end
        local keyTb,shipTb = tenderVoApi:getCanSelectShips(self.selectTb,nil,nil,1)
        if SizeOfTable(keyTb)<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_no_fleet"),28)
            do return end
        end
        tenderVoApi:showTaskSelectShipDialog(self.layerNum+1,selectCallBack,keyTb,shipTb,1,self.selectPoint,taskCfg.shipScore)
    end
    local selectShipItem = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge.png",selectShipHandler,nil,getlocal("choiceFleet"),25,nil)
    selectShipItem:setAnchorPoint(ccp(0.5,0.5))
    selectShipItem:setPosition(G_VisibleSizeWidth/2,230)

    local function oneKeyHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tankVoApi:isHasTank()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_no_fleet"),28)
            do return end
        end
        if self.selectPoint>=taskCfg.shipScore then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_full"),28)
            do return end
        end
        -- 最多选择十种舰船
        if SizeOfTable(self.selectTb)>=10 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_limit"),28)
            do return end
        end
        local selectTb = tenderVoApi:getShipForPoint(self.selectTb,taskCfg.shipScore-self.selectPoint,10-self.selectTypeNum)
        for k,v in pairs(selectTb) do
            if v>0 then
                self:addSelectShip(tonumber(RemoveFirstChar(k)),v)
            end
        end
        self:refreshTv()
    end
    local oneKeyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",oneKeyHandler,nil,getlocal("tender_task_do_oneKey"),25,nil)
    oneKeyItem:setAnchorPoint(ccp(0.5,0.5))
    oneKeyItem:setPosition(G_VisibleSizeWidth/4+10,70)

    local function executeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if (self.selectPoint-taskCfg.shipScore)>tenderCfg.main.scoreLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_task_select_limit_point"),28)
            do return end
        end
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            local parent = self.parent
            self:close()
            if parent then
                parent:refreshTv()
            end
        end
        local costTb = {}
        local costLackTb = {}
        for k,v in pairs(self.selectTb) do
            costTb["a"..v.key] = v.num
        end
        local function requestHandler(costGems)
            if costGems>0 then
                local needGems = costGems - playerVoApi:getGems()
                if needGems>0 then
                    GemsNotEnoughDialog(nil,nil,needGems,self.layerNum + 1,costGems)
                else
                    tenderVoApi:requestTaskExecute(requestCallBack,self.cellIdx,self.taskId,costGems,costTb,costLackTb)
                end
            else
                tenderVoApi:requestTaskExecute(requestCallBack,self.cellIdx,self.taskId,costGems,costTb,costLackTb)
            end
        end
        if self.selectPoint<taskCfg.shipScore then
            costLackTb = tenderVoApi:getShipForPoint(self.selectTb,taskCfg.shipScore-self.selectPoint,10-self.selectTypeNum,true)
            local costGems = tenderVoApi:getTaskCostGems("o",costLackTb)
            costGems = math.ceil(costGems)
            local function okHandler()
                requestHandler(costGems)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("tender_task_cost_prompt",{costGems}),nil,self.layerNum+1)
        else
            requestHandler(0)
        end
    end
    local executeItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",executeHandler,nil,getlocal("tender_task_do"),25,nil)
    executeItem:setAnchorPoint(ccp(0.5,0.5))
    executeItem:setPosition(G_VisibleSizeWidth/4*3-10,70)

    local btnMenu = CCMenu:createWithItem(selectShipItem)
    btnMenu:addChild(oneKeyItem)
    btnMenu:addChild(executeItem)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    btnMenu:setPosition(0,0)
    self.bgLayer:addChild(btnMenu)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,selectBg:getPositionY())
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,selectBg:getPositionY()-selectBg:getContentSize().height)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)
end

function tenderTaskExecuteSelectDialog:refreshSelectShipLb()
    if self.selectShipLb then
        local taskCfg = tenderCfg.taskList[self.taskId]
        self.selectShipLb:setString(getlocal("tender_task_select_type_desc", {"", self.selectPoint, taskCfg.shipScore}))
    end
end

function tenderTaskExecuteSelectDialog:addSelectShip(id,num)
    local find = false
    local addPoint = 0
    for k,v in pairs(self.selectTb) do
        if v.key==id then
            v.num = v.num + num
            find = true
            do break end
        end
    end
    if find==false then
        table.insert(self.selectTb,{key=id,num=num})
    end
    local cost = {}
    self.selectTypeNum = 0
    for k,v in pairs(self.selectTb) do
        cost["a"..v.key] = v.num
        self.selectTypeNum = self.selectTypeNum + 1
    end
    self.selectPoint = tenderVoApi:getTaskCostGems("o",cost,1)
    self:refreshSelectShipLb()
end 

function tenderTaskExecuteSelectDialog:removeSelectShip(id)
    for k,v in pairs(self.selectTb) do
        if v.key==id then
            table.remove(self.selectTb,k)
            do break end
        end
    end
    local cost = {}
    self.selectTypeNum = 0
    for k,v in pairs(self.selectTb) do
        cost["a"..v.key] = v.num
        self.selectTypeNum = self.selectTypeNum + 1
    end
    self.selectPoint = tenderVoApi:getTaskCostGems("o",cost,1)
    self:refreshSelectShipLb()
end         

function tenderTaskExecuteSelectDialog:refreshTv()
    self.cellNum = SizeOfTable(self.selectTb)
	self.cellNum = math.ceil(self.cellNum/self.oneRowNum)
	if self.tv then
		self.tv:reloadData()
	end
end

function tenderTaskExecuteSelectDialog:initTableView(parent)
	if parent then
		-- 显示宝石
	    local function showTvCallBack(...)
	        return self:eventHandler(...)
	    end
	    local hd1 = LuaEventHandler:createHandler(showTvCallBack)
	    self.tv = LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(parent:getContentSize().width - 10, parent:getContentSize().height - 50), nil)
	    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
	    self.tv:setAnchorPoint(ccp(0,0))
	    self.tv:setPosition(ccp(5,45))
	    self.tv:setMaxDisToBottomOrTop(80)
	    parent:addChild(self.tv,1)
	end
end

function tenderTaskExecuteSelectDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-50,180)
    elseif fn=="tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellWidth = G_VisibleSizeWidth-50
        local cellHeight = 180

        local function clickShipHandler(param1,param2,param3)
            if self and self.tv and self.tv:getIsScrolled()==true then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                 base.setWaitTime=G_getCurDeviceMillTime()
            end
        	local tag = param3-1000
            self:removeSelectShip(self.selectTb[tag].key)
            self:refreshTv()
        end
        local iconHeight = 120
        local posXTb = G_getIconSequencePosx(2,140,cellWidth/2,self.oneRowNum)
        for k = 1,self.oneRowNum do
            local shipIdx = idx * self.oneRowNum + k
            if self.selectTb[shipIdx] then
                local shipItem = self.selectTb[shipIdx]
                local shipCfg = tankCfg[shipItem.key]
                local iconSp = LuaCCSprite:createWithSpriteFrameName(shipCfg.icon,clickShipHandler)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setScale(iconHeight/iconSp:getContentSize().height)
                iconSp:setPosition(posXTb[k],cellHeight/2+10)
                iconSp:setTag(1000+shipIdx)
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                cell:addChild(iconSp,1)
                
                local shipNameLb = GetTTFLabelWrap(getlocal(shipCfg.name),20,CCSizeMake(iconHeight+10,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                shipNameLb:setAnchorPoint(ccp(0.5,1))
                shipNameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconHeight/2 - 5)
                cell:addChild(shipNameLb,1)

				local numSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
				numSprie:setContentSize(CCSizeMake(iconHeight,36))
				numSprie:setAnchorPoint(ccp(0.5,0))
				numSprie:setPosition(iconSp:getContentSize().width/2,5)
				iconSp:addChild(numSprie,1)

                local selectNumLb = GetTTFLabelWrap(shipItem.num,23,CCSizeMake(iconHeight+10,0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                selectNumLb:setAnchorPoint(ccp(0.5,0.5))
                selectNumLb:setPosition(getCenterPoint(numSprie))
                numSprie:addChild(selectNumLb,1)

                local spDelect=CCSprite:createWithSpriteFrameName("IconFault.png")
                spDelect:setAnchorPoint(ccp(0.5,0.5))
                spDelect:setPosition(iconSp:getContentSize().width-8,iconSp:getContentSize().height-8)
                iconSp:addChild(spDelect,1)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end

function tenderTaskExecuteSelectDialog:dispose()

    self.parent = nil
    self.cellIdx = nil -- 第几个任务
    self.taskId = nil -- 任务id
    
    self.selectTb = nil -- 已经选择的舰船
    self.selectPoint = nil -- 已经选择舰船的总数
    self.selectTypeNum = nil
    self.cellNum = nil -- tableview行数
    self.oneRowNum = nil -- tableview一行显示几个舰船

    self.tv = nil
    self.selectShipLb = nil

    self = nil
    
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_contentBg.jpg")
end
