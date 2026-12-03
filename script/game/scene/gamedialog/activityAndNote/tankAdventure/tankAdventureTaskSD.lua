tankAdventureTaskSD=newSmallDialog:new()

function tankAdventureTaskSD:new(tabIdx)
    local nc={
        tabIdx = tabIdx,--1每日任务 2赛季任务
        taskTypeTb = {1,3}
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureTaskSD:initContent()
    base:addNeedRefresh(self)
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    self.bgLayer:setOpacity(0)
    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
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

    self.openTime = base.serverTime

    self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = 2
	local btnW1=273
	local midW1=5
	local sx=G_getCenterSx(self.dialogWidth, btnW1, tabNum, midW1)
	local tabPosY = self.dialogHeight - 40
	for i=1,tabNum,1 do
		local btnX = sx + (i-1)*(btnW1 + midW1)
		local function tabClick()
            if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
                self.tabIdx=2
                self.tab1Btn:setEnabled(true)
                self.tab2Btn:setEnabled(false)
                local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
                local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
                if lb1 and lb1.setColor then
                    lb1:setColor(ccc3(151, 151, 151))
                end
                if lb2 and lb2.setColor then
                    lb2:setColor(ccc3(16, 38, 40))
                end
            elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
                self.tabIdx=1
                self.tab2Btn:setEnabled(true)
                self.tab1Btn:setEnabled(false)
                local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
                local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
                if lb1 and lb1.setColor then
                    lb1:setColor(ccc3(16, 38, 40))
                end
                if lb2 and lb2.setColor then
                    lb2:setColor(ccc3(151, 151, 151))
                end
            end
            self:refresh() 
            -- if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 302) then
            --     otherGuideMgr:toNextStep()
            -- end
		end
		local picName,picNameDown = "tankAdventure_sdTab1.png","tankAdventure_sdTab1_down.png"
		local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
		tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
		tabBtnItem:registerScriptTapHandler(tabClick)
		tabBtnItem:setPosition(ccp(btnX, tabPosY))
		tabBtn:addChild(tabBtnItem)

        local tabStr = i == 1 and getlocal("acZqjl_task_tab1") or getlocal("ac_yjxd_task_tab_2")
		local lb=GetTTFLabelWrap(tabStr,G_getLS(20,18),CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setAnchorPoint(ccp(0.5, 0.5))
        lb:setPosition(ccp(G_getW(tabBtnItem)/2,G_getH(tabBtnItem)/2))
        lb:setTag(111)
		tabBtnItem:addChild(lb, 3)

        self["tab"..i.."Btn"]=tabBtnItem

        -- 红点
        self["rp"..i] = G_addSp(self.bgLayer, ccp(btnX+btnW1/2, tabPosY), "newNumBg.png", {childNum = 4, anchorCcp=ccp(0.5, 0.5)})
	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 2)

    if self.tabIdx==1 and self.tab1Btn and self.tab2Btn then
		self.tab1Btn:setEnabled(false)
		self.tab2Btn:setEnabled(true)
        local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
        local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
        if lb1 and lb1.setColor then
            lb1:setColor(ccc3(16, 38, 40))
        end
        if lb2 and lb2.setColor then
            lb2:setColor(ccc3(151, 151, 151))
        end
	elseif self.tabIdx==2 and self.tab1Btn and self.tab2Btn then
		self.tab2Btn:setEnabled(false)
		self.tab1Btn:setEnabled(true)
        local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
        local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
        if lb1 and lb1.setColor then
            lb1:setColor(ccc3(151, 151, 151))
        end
        if lb2 and lb2.setColor then
            lb2:setColor(ccc3(16, 38, 40))
        end
	end

    self:refresh()
end

function tankAdventureTaskSD:getTaskList() 
    local taskCfg = self:getCfg() 
    local result = {}
    local temp1 = {}
    local temp2 = {}
    for k, v in pairs(taskCfg) do
        local taskName,taskState = self:getTaskData(k)
        if taskState == 0 then
            table.insert(temp1,k)
        elseif taskState == 1 then
            table.insert(result,k)
        elseif taskState == 2 then
            table.insert(temp2,k)
        end
    end
    for k, v in pairs(temp1) do
        table.insert(result,v)
    end
    for k, v in pairs(temp2) do
        table.insert(result,v)
    end
    return result
end

function tankAdventureTaskSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end
    self.taskList = self:getTaskList()

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    if self.tabIdx==1 then
        self:showDailyTask(self.thisNode) 
    elseif self.tabIdx==2 then
        self:showSeasonTask(self.thisNode) 
    end
    self:refreshRedPoint() 
end

function tankAdventureTaskSD:getCfg() 
    if self.tabIdx==1 then
        return tankAdventureVoApi:getCfg().dadlytask
    elseif self.tabIdx==2 then
        return tankAdventureVoApi:getCfg().seasontask
    end
end

function tankAdventureTaskSD:showDailyTask(parent) 
    local taskCfg = self:getCfg()

    local len = #taskCfg
    local cellH = 115
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(parent, ccp(0, 20), self.layerNum, CCSizeMake(self.dialogWidth,self.dialogHeight-100-20), callFun, callFun2, cellH, len, {childNum=3,touchNum=7})
end

function tankAdventureTaskSD:showSeasonTask(parent) 
    local taskCfg = self:getCfg()

    local len = #taskCfg
    local cellH = 115
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(parent, ccp(0, 20), self.layerNum, CCSizeMake(self.dialogWidth,self.dialogHeight-100-20), callFun, callFun2, cellH, len, {childNum=3,touchNum=7})
end

function tankAdventureTaskSD:tvHandler(cell,idx,cellH)
    local taskIdx = self.taskList[idx+1]
    local cfg = self:getCfg()[taskIdx]
    local taskName,taskState = self:getTaskData(taskIdx)
    if cfg then
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(528, cellH-3), {anchorCcp = ccp(0.5, 1), childNum = 1})
        -- 任务标题条
        local titleBgSp = G_addSp(cellBg, ccp(0, G_getH(cellBg)), "tankAdventure_taskTitleBg.png", {childNum = 2,anchorCcp = ccp(0, 1)})
        G_addLb(titleBgSp, ccp(15, G_getH(titleBgSp)/2), taskName, G_getLS(20, 16), {anchorCcp = ccp(0,0.5), childNum = 1})

        local iconW = 60
        local startPosX = 15 + iconW/2
        local iconS = 70
        local iconPosY = 10 + iconW/2
        for k, v in pairs(FormatItem(cfg.re)) do
            G_addItem(cellBg, self.layerNum, ccp(startPosX, iconPosY), iconW, v, {childNum = 3,anchorCcp=ccp(0.5,0.5),touchNum=2,isShowNum=true})
            startPosX = startPosX + iconS
        end
        local function btnFunc()
            if taskState == 0 then
                if self.tabIdx==1 then
                    G_goToDialog(cfg.type, self.layerNum+1, true)
                elseif self.tabIdx==2 then
                    eventDispatcher:dispatchEvent("tankAdventure.taskGoTo", {taskType = cfg.type})
                end
                self:closeNew()
            elseif taskState == 1 then
                local function socketCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        tankAdventureVoApi:updateData(sData.data)
                        self:refresh()
                        if sData.data.reward then
                            FormatItem2(sData.data.reward,false,true,false)
                        end
                    end
                end	
                socketHelper:tankAdv_getTaskReward(self.taskTypeTb[self.tabIdx],taskIdx,socketCallback)
            else
                return
            end
        end
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnPic1,btnPic2 = "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png"
        local btnEnable = true
        if taskState == 1 then
            btnStr = getlocal("daily_scene_get")
            btnEnable = true
            btnPic1,btnPic2 = "ac_lhlj_btn_green.png","ac_lhlj_btn_green.png"
        elseif taskState == 2 then
            btnStr = getlocal("activity_hadReward")
            btnEnable = false
        elseif taskState == 0 and cfg.type == "dl2" then
            btnStr = getlocal("local_war_incomplete")
            btnEnable = false
        end
        local btn, menu, lb = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-80, 40), btnStr, btnPic1, btnPic2, btnFunc, {anchorCcp = ccp(0.5,0.5),enabled = btnEnable,scale=0.7,fsize=G_getLS(22,16)/0.7})
        lb:setColor(ccc3(52,39,24))
    end
end

function tankAdventureTaskSD:getTaskData(idx)
    return tankAdventureVoApi:getTaskNameAndState(self.taskTypeTb[self.tabIdx],idx)
end

function tankAdventureTaskSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 303) then
        otherGuideMgr:toNextStep()
    end
end

function tankAdventureTaskSD:refreshRedPoint()
    local temp1,temp2 = tankAdventureVoApi:taskCanReward()
    if temp2[1] == 0 then
        self.rp1:setVisible(false)
    elseif temp2[1] == 1 then
        self.rp1:setVisible(true)
    end
    if temp2[2] == 0 then
        self.rp2:setVisible(false)
    elseif temp2[2] == 1 then
        self.rp2:setVisible(true)
    end
end

function tankAdventureTaskSD:tick() 
    
end