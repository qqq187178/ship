acCwzsTab2={}

function acCwzsTab2:new()
    local nc = {
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc, self)
    self.selectedTabIndex = 1
	self.__index=self
	return nc
end	

function acCwzsTab2:init(layerNum, parent)
    G_ap("public/acXwlk/acXwlkImage")
    G_ap("public/acSrcx/acSrcxImages")

    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    -- 页签按钮
    local tabArr = {getlocal("dailyTaskPage"),getlocal("ac_cwzs_task_tab")}
	self:initTabBtn(tabArr)
    self:initTableView()
    return self.bgLayer
end

function acCwzsTab2:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1= 295
    local midW1= 6
    local sx = btnW1 / 2 + 25
	local tabPosY = G_SH - 178
	for k,v in pairs(tabArr) do
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_blue1_2.png","newUI_tab_blue1_1.png","newUI_tab_blue1_1.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        if k == 1 then
            tabBtnItem:setEnabled(false)
        end

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(k)
        tabBtnItem:addChild(lb)
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 3)

    -- if self.selectedTabIndex then
	-- 	self:tabClick(self.selectedTabIndex)
	-- else
	-- 	self:tabClick(1)
	-- end
end

function acCwzsTab2:initTableView()
    local vo = acCwzsVoApi:getAcVo()
    local cfg = acCwzsVoApi:getAcCfg()
    local tvY = 0
    local tvH = G_SH-270
    self.cellHeight = 163
    self.taskList = acCwzsVoApi:getSortData(self.selectedTabIndex)
    self.tvNum = #self.taskList

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)
    -- G_addLb(self.bgLayer, ccp(G_SW*0.5, 35), getlocal("ac_hdlz_lb3_v3"), G_getLS(20, 16), {anchorCcp=ccp(0.5,0.5), childNum=11, fColor=G_ColorYellow})
end

function acCwzsTab2:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
	self:getDataByIdx(idx)
end

function acCwzsTab2:getDataByIdx(tabType)
    if tabType == nil then
        tabType = 1
    end
    self:refreshTv()
end

function acCwzsTab2:refreshTv(tabType)
    self.taskList = acCwzsVoApi:getSortData(self.selectedTabIndex)
    self.tvNum = #self.taskList
    if self.tv then
        self.tv:reloadData()
    end
end

function acCwzsTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
        local cellIdx = idx + 1
        local cellData = self.taskList[cellIdx]
  
        -- 背景 
        local bkgPic = cellData.type=="lc" and "acSrcx_orderBg2.png" or "acSrcx_orderBg1.png"
        local cellBg = G_addSp(cell,ccp(G_SW/2,self.cellHeight/2),bkgPic,{anchorCcp=ccp(0.5,0.5), noTouch=true})
        --任务状态 当前进度 需要的进度 已完成次数 最大可完成次数
        local taskStatus, taskSchedule,taskNeed,dnum,limit = acCwzsVoApi:getTaskState(self.selectedTabIndex, cellData.index)
        
        local canDrawNum = math.floor(taskSchedule / taskNeed)
        -- canDrawNum = math.min(canDrawNum, taskNeed or canDrawNum)

        -- taskSchedule = math.min(taskSchedule, taskNeed)
        -- local cur =  math.floor((taskSchedule - dnum * taskNeed))
        local parm = {FormatNumber(taskSchedule),FormatNumber(taskNeed)}
        if cellData.para1 and type(cellData.para1) == "string" then
            parm = {cellData.para1,FormatNumber(taskSchedule),FormatNumber(taskNeed)}
        end
        local taskName = G_getTaskName(cellData.type, parm)
        local titleLb = G_addLb(cellBg, ccp(20, G_getH(cellBg)-21), taskName, G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=1})
        if cellData.limit and cellData.limit > 0 then
            G_addLb(cellBg, ccp(G_getW(cellBg)-98,105),dnum .. "/" .. limit , G_getLS(20, 16), {fColor1=ccc3(168,168,168),anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        -- 奖励
        local rd = FormatItem(cellData.reward, nil, true) or {}
        local itemW1 = 90
        local posXTb = G_getIconSequencePosx(1,100,20,#rd)
        for k,v in pairs(rd) do
            local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
            G_addItem(cellBg, self.layerNum, ccp(posXTb[k],60), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0.5),touchNum=2,isShowNum=true})
        end
        
        local function clickHandler()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if canDrawNum > 0 then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.cwzs then
                            acCwzsVoApi:updateData(sData.data.cwzs)
                            FormatItem2(sData.data.cwzs.reward, true, true)
                            self:refreshTv()
                            G_dadian2("ac_cwzs_task_".. self.selectedTabIndex .. cellData.index, 1)
                            if self.parent and self.parent.refreshRedPoint then
                                self.parent:refreshRedPoint()
                            end
                        end
                    end
                    socketHelper:cwzs_receive(self.selectedTabIndex,cellData.index,realSwitchSubTab)
                elseif taskStatus == 1 then
                    G_goToDialog(cellData.type, 3, true)
                end
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic = "newUI_btn5.png"
        local btnClick = true
        if taskStatus == 2 then
            if canDrawNum>1 then
                btnStr = getlocal("ac_redbagback_lb5", {canDrawNum})
            else
                btnStr = getlocal("daily_scene_get")
            end
            btnPic = "newUI_btn6.png"
        elseif taskStatus == 3 then
            btnClick = false
            btnStr = getlocal("activity_hadReward")
        end
        local btnItem = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-20,60), btnStr, btnPic, btnPic, clickHandler, {touchNum=3,anchorCcp=ccp(1,0.5),childNum=1})
        btnItem:setEnabled(btnClick)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acCwzsTab2:dispose()
    G_rp("public/acXwlk/acXwlkImage")
    G_rp("public/acSrcx/acSrcxImages")

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
