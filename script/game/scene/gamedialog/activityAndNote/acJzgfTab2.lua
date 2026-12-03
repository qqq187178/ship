acJzgfTab2 = commonDialog:new()

function acJzgfTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    return nc
end 

function acJzgfTab2:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end

function acJzgfTab2:initTableView()
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    --G_addSp(self.bgLayer, ccp(G_SW*0.5, 0), "ac_zzjx_contentBg_v1.jpg", {anchorCcp=ccp(0.5, 0), childNum = 0})

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jzgf_task_bg_1.png", CCRect(16,15,1,1), function()end)
    backSprie:setContentSize(CCSizeMake(G_SW - 20, 140))
    backSprie:setPosition(ccp(10, G_VisibleSizeHeight - 160))
    backSprie:setAnchorPoint(ccp(0, 1))
    self.bgLayer:addChild(backSprie)

    local backSprie1 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jzgf_task_bg_1.png", CCRect(16,15,1,1), function()end)
    backSprie1:setContentSize(CCSizeMake(G_SW - 20, 140))
    backSprie1:setPosition(ccp(10, G_VisibleSizeHeight - 160))
    backSprie1:setAnchorPoint(ccp(0, 1))
    backSprie1:setOpacity(0)
    self.bgLayer:addChild(backSprie1)

    G_addSp(backSprie1, ccp(0,120), "ac_jzgf_task_title_1.png", {anchorCcp=ccp(0,0.5)})

    local taskName = G_getTaskName(cfg.taskList[1][1].task, {FormatNumber(vo.task[1][1][1]- cfg.taskList[1][1].value * (vo.task[1][1][2])),FormatNumber(cfg.taskList[1][1].value)}, "")
    G_addLb(backSprie1, ccp(10,135), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})

    local award = FormatItem(cfg.taskList[1][1].r, true, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        backSprie:addChild(icon)

        if award[j].type=="p" then
            G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum,nil,0)
        end
            
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local function drawFun(tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.jzgf then
                acJzgfVoApi:updateData(sData.data.jzgf)
                FormatItem2(sData.data.reward, false, true)
                self:refreshFirst(backSprie1)
                self:updateUI()
            end
        end
        socketHelper:jzgf_task(realSwitchSubTab, 1, cfg.taskList[1][1].index)
    end
    local function tofinish()
        if cfg.taskList[1][1].task == "ms" then -- 任意内政官或技能升级一次
            G_goToDialog("ms_minister", self.layerNum+1, true)
        else
            G_goToDialog(cfg.taskList[1][1].task, self.layerNum+1, true)
        end
    end
    local canDraw = vo.task[1][1][1] >= cfg.taskList[1][1].value * (vo.task[1][1][2] + 1)
    
    -- if canDraw == false  then
    --     local btn=G_addBtn(backSprie, self.layerNum, ccp(backSprie:getContentSize().width -10, 25), getlocal("ac_yxrq_btn_recieved"), "ac_yxrq_btn_enable.png", "ac_yxrq_btn_enabledown.png", drawFun, {anchorCcp=ccp(1,0), 1, childNum=2})
    --     btn:setEnabled(false)
    -- else
    if canDraw then
        local drawNum = math.floor((vo.task[1][1][1] - cfg.taskList[1][1].value * vo.task[1][1][2]) / cfg.taskList[1][1].value)
        G_addBtn(backSprie, self.layerNum, ccp(backSprie:getContentSize().width-10, 25), getlocal("ac_redbagback_lb5",{drawNum}), "ac_jzgf_btn_yellow.png", "ac_jzgf_btn_yellow.png", drawFun, {anchorCcp=ccp(1,0), 1, childNum=2})
    else
        G_addBtn(backSprie, self.layerNum, ccp(backSprie:getContentSize().width-10, 25), getlocal("ac_yxrq_btn_goto"), "ac_jzgf_btn_blue.png", "ac_jzgf_btn_blue.png", tofinish, {anchorCcp=ccp(1,0), 1, childNum=2})
    end


    local titlesp =  G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 330), "ac_task_title_zu.png", {anchorCcp=ccp(0.5,0.5)})
    local titlelab = G_addLb(titlesp, ccp(titlesp:getContentSize().width*0.5,titlesp:getContentSize().height*0.5), getlocal("ac_jzgf_task_refresh"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    titlelab:setDimensions(CCSizeMake(600, 0))
    local sy = G_VisibleSizeHeight - 370
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth, sy-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,3)
end

function acJzgfTab2:refreshFirst(parent)
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    parent:removeAllChildrenWithCleanup(true)
    G_addSp(parent, ccp(0,120), "ac_jzgf_task_title_1.png", {anchorCcp=ccp(0,0.5)})

    local taskName = G_getTaskName(cfg.taskList[1][1].task, {FormatNumber(vo.task[1][1][1]- cfg.taskList[1][1].value * (vo.task[1][1][2])),FormatNumber(cfg.taskList[1][1].value)}, "")
    G_addLb(parent, ccp(10,135), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})

    local award = FormatItem(cfg.taskList[1][1].r, true, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        parent:addChild(icon)

        if award[j].type=="p" then
            G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum,nil,0)
        end
            
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local function drawFun(tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.jzgf then
                acJzgfVoApi:updateData(sData.data.jzgf)
                FormatItem2(sData.data.reward, true, true)
                --self:refreshFirst(parent)
                self:updateUI()
            end
        end
        socketHelper:jzgf_task(realSwitchSubTab, 1, cfg.taskList[1][1].index)
    end
    local function tofinish()
        if cfg.taskList[1][1].task == "ms" then -- 任意内政官或技能升级一次
            G_goToDialog("ms_minister", self.layerNum+1, true)
        else
            G_goToDialog(cfg.taskList[1][1].task, self.layerNum+1, true)
        end
    end
    local canDraw = vo.task[1][1][1] >= cfg.taskList[1][1].value * (vo.task[1][1][2] + 1)
    if canDraw then
        local drawNum = math.floor((vo.task[1][1][1] - cfg.taskList[1][1].value * vo.task[1][1][2]) / cfg.taskList[1][1].value)
        G_addBtn(parent, self.layerNum, ccp(parent:getContentSize().width-10, 25), getlocal("ac_redbagback_lb5",{drawNum}), "ac_jzgf_btn_yellow.png", "ac_jzgf_btn_yellow.png", drawFun, {anchorCcp=ccp(1,0), 1, childNum=2})
    else
        G_addBtn(parent, self.layerNum, ccp(parent:getContentSize().width-10, 25), getlocal("ac_yxrq_btn_goto"), "ac_jzgf_btn_blue.png", "ac_jzgf_btn_blue.png", tofinish, {anchorCcp=ccp(1,0), 1, childNum=2})
    end




end

function acJzgfTab2:eventHandler(handler,fn,idx,cel)
    local vo = acJzgfVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(cfg.taskList[2])
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 150
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskTb = acJzgfVoApi:getTaskInfo()[idx+1]
        local cfg = taskTb.cfg
        local info = taskTb.info

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jzgf_task_bg_2.png", CCRect(14,14,1,1), function()end)
        backSprie:setContentSize(CCSizeMake(G_SW - 20, 140))
        backSprie:setPosition(ccp(10, 150))
        backSprie:setAnchorPoint(ccp(0, 1))
        cell:addChild(backSprie)

        G_addSp(backSprie, ccp(0,120), "ac_jzgf_task_title_2.png", {anchorCcp=ccp(0,0.5)})

        local taskName = G_getTaskName(cfg.task, {FormatNumber(info[1]),FormatNumber(cfg.value)}, "")
        G_addLb(backSprie, ccp(10,135), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local award = FormatItem(cfg.r, true, true)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0))
            icon:setPosition(ccp(15 + (j - 1) * 90, 15))
            backSprie:addChild(icon)

            if award[j].type=="p" then
                G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum,nil,0)
            end
                
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)
        end


        local function drawFun(tag)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.jzgf then
                    acJzgfVoApi:updateData(sData.data.jzgf)
                    FormatItem2(sData.data.reward, false, true)
                    self:updateUI()
                end
            end
            socketHelper:jzgf_task(realSwitchSubTab, 2, cfg.index)
        end
        local function tofinish()
            if cfg.task == "ms" then -- 任意内政官或技能升级一次
                G_goToDialog("ms_minister", self.layerNum+1, true)
            else
                G_goToDialog(cfg.task, self.layerNum+1, true)
            end
        end
        local canDraw = info[1] >= cfg.value and info[2] < 1
        if info[2] > 0 then
            local btn=G_addBtn(backSprie, self.layerNum, ccp(backSprie:getContentSize().width -10, 25), getlocal("ac_yxrq_btn_recieved"), "ac_jzgf_btn_yellow.png", "ac_jzgf_btn_yellow.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
            btn:setEnabled(false)
        elseif canDraw then
            G_addBtn(backSprie, self.layerNum, ccp(backSprie:getContentSize().width-10, 25), getlocal("ac_yxrq_btn_canRecieve"), "ac_jzgf_btn_yellow.png", "ac_jzgf_btn_yellow.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        else
            G_addBtn(backSprie, self.layerNum, ccp(backSprie:getContentSize().width-10, 25), getlocal("ac_yxrq_btn_goto"), "ac_jzgf_btn_blue.png", "ac_jzgf_btn_blue.png", tofinish, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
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

function acJzgfTab2:updateUI()
    local vo = acJzgfVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acJzgfTab2:dispose()
    self.lb1 = nil
    self.lb2  =nil
    self.layerNum = nil
    self.parent = nil
    self.tv = nil
    if self.bgLayer ~= nil  and tolua.cast(self.bgLayer,"CCLayer") then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self = nil
end
