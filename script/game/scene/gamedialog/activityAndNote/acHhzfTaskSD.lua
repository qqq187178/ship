acHhzfTaskSD = smallDialog:new()

function acHhzfTaskSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=550
    self.thisH=680
	return nc
end

function acHhzfTaskSD:dispose()
    base:removeFromNeedRefresh(self)
    self = nil
end

function acHhzfTaskSD:init(layerNum)
    base:addNeedRefresh(self)
    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    G_addScale9Sp(self.bgLayer, ccp(0,self.thisH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=layerNum, callFun=touchLuaSpr, touchNum=10, opacity=1} )
    G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,1), childNum=100, layerNum=layerNum, callFun=touchLuaSpr, touchNum=10, opacity=1} )

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)

    -- local jpgBgSp = CCSprite:createWithSpriteFrameName("ac_hhzf_skill_banner.png")
    -- jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    -- jpgBgSp:setPosition(self.thisW/2,self.thisH-55)
    -- self.bgLayer:addChild(jpgBgSp, 0)
    
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_btn_lb_task"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local vo = acHhzfVoApi:getAcVo()
    self.taskList = G_clone(acHhzfVoApi:getCfg().taskList)
    for k,v in pairs(self.taskList) do
        v.sortIdx = k
        v.index = tonumber(k)
        if k<=vo.tr then
            v.sortIdx = 1000+k
        elseif vo.point>=v.n then
            v.sortIdx = k-1000
        end
    end
    table.sort( self.taskList, function(a,b)
        return a.sortIdx<b.sortIdx
    end)

    self.timeLb = G_addWrapLb(self.bgLayer, ccp(10, self.thisH-68), getlocal("ac_hhzf_task_time", {""}), G_getLS(20,18), self.thisW-20, {anchorCcp=ccp(0, 0.5), lbType="center"})
    self.tvH = self.thisH-20-100
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,5)
end

function acHhzfTaskSD:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        return #self.taskList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, 126)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acHhzfVoApi:getAcVo()
        local taskCfg = self.taskList[idx+1]
        local curNum = vo.point or 0
        local needNum = taskCfg.n
        local isDrawed = taskCfg.index<=vo.tr

        local function drawFun(a,b,tag)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    acHhzfVoApi:updateSpecialData(sData.data)
                    FormatItem2(sData.data.reward, true, true)
                    self:updateUI()
                end
            end
            socketHelper:seawar_taskreward(realSwitchSubTab)
        end

        local function gotoFun(a,b,tag)
            self:close()
        end

        local bkgSp = G_addSp(cell, ccp(self.thisW*0.5, 126), "ac_hhzf_join_log_cell_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
        local taskName = G_addWrapLb(bkgSp, ccp(10, G_getH(bkgSp)-18), getlocal("ac_hhzf_task_name", {FormatNumber(curNum), FormatNumber(needNum)}), G_getLS(20,18), self.thisW-20, {anchorCcp=ccp(0, 0.5)})
        local function selectFun(tag)
            self.curSelectIdx = tag
            self:updataUI()
        end
        local btnX = self.thisW-100
        local btnY = 45
        if isDrawed == true then
            -- G_addLb(bkgSp, ccp(btnX, btnY), getlocal("activity_hadReward"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorRed})
            local btn=G_addBtn(bkgSp, self.layerNum, ccp(btnX, btnY), getlocal("activity_hadReward"), "newUI_btn6.png", "newUI_btn6.png", drawFun, {anchorCcp=ccp(0.5,0.5), childNum=4, touchNum=3, scale=0.8})
            btn:setEnabled(false)
        elseif curNum>=needNum then
            G_addBtn(bkgSp, self.layerNum, ccp(btnX, btnY), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", drawFun, {anchorCcp=ccp(0.5,0.5), childNum=4, touchNum=3, scale=0.8})
        else
            G_addBtn(bkgSp, self.layerNum, ccp(btnX, btnY), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", gotoFun, {anchorCcp=ccp(0.5,0.5), childNum=4, touchNum=3, scale=0.8})
        end
        
        local rdTb = FormatItem(taskCfg.r, true, true)
        for k, v in pairs(rdTb) do
            G_addItem(bkgSp,self.layerNum,ccp(20+(k-1)*90, btnY),80,v,{anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true})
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

function acHhzfTaskSD:tick()
    if self.timeLb then
        local nextZeroTime = G_getWeeTs(base.serverTime)+24*3600
        local timeStr = G_formatActiveDate(nextZeroTime - base.serverTime)
        self.timeLb:setString(getlocal("ac_hhzf_task_time", {timeStr}))
    end
end

function acHhzfTaskSD:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end



