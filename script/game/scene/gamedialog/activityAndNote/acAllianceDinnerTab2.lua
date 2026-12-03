-- 军团宴会 食材收集 tab2
acAllianceDinnerTab2=commonDialog:new()

function acAllianceDinnerTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAllianceDinnerTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acAllianceDinnerTab2:initTableView()
    -- 一行描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH - 160), getlocal("activity_ADinner_lb_materialGetDesc"), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5, 1), childNum=2,lbType="center"})
    
    local tvY = 10
    self.tvH = descLb:getPositionY() - G_getH(descLb) - 10 - tvY

    -- tv
    self.allTaskCfg = acAllianceDinnerVoApi:getMaterialTaskCfg()
    self.taskInfo = acAllianceDinnerVoApi:getMaterialTaskInfo()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 1)
end

function acAllianceDinnerTab2:eventHandler(handler,fn,idx,cel)
    local cellHeight = 135
    if fn=="numberOfCellsInTableView" then
        return #self.allTaskCfg
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskIndex = idx+1

        local taskCfg = self.allTaskCfg[taskIndex] -- 任务配置
        local taskInfo = self.taskInfo[taskIndex][3] or 0 -- 任务数据

        -- 背景
        local taskBg = G_addScale9Sp(cell, ccp(G_SW/2, cellHeight), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW - 15, cellHeight-5), {anchorCcp=ccp(0.5, 1), childNum=1})
        G_addSp(taskBg, ccp(G_getW(taskBg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
        local centerY = G_getH(taskBg)/2
        -- 奖励图标
        local rInfo = FormatItem(taskCfg.r)[1]
        local iconSize = 80
        local icon, iconScale = G_getItemIcon(rInfo, iconSize, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(20, centerY))
        taskBg:addChild(icon, 2)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(rInfo.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 0)
        icon:addChild(numLabel, 1)

        -- 前往按钮
        local btnX = G_getW(taskBg)-80
        local function gotoFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            G_goToDialog(taskCfg.type, self.layerNum + 1, true)
        end
        local gotoBtn = G_addBtn(taskBg, self.layerNum, ccp(G_getW(taskBg)-80, G_getH(taskBg)-60), "", "newUI_btn1.png", "newUI_btn1.png", gotoFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
        gotoBtn:setScaleX(135/G_getW(gotoBtn))
        local btnLb = G_addLb(taskBg, ccp(btnX, G_getH(taskBg)-60), getlocal("activity_heartOfIron_goto"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        -- 已完成次数
        local finishLb = G_addLb(taskBg, ccp(btnX, G_getH(taskBg)-105), getlocal("ac_oneshot_lb1", {taskInfo, taskCfg.limit}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_ColorGreenNew})
        if taskInfo < taskCfg.limit then
            finishLb:setColor(G_ColorWhite)
        end
        -- 任务描述
        local fontSize = G_getLS(20, 18)
        local lbX = 135
        local lbW = G_getW(taskBg) - lbX - 160
        local taskName = getlocal("ac_xsnd_taskName_"..taskCfg.type, {FormatNumber(taskCfg.value)})
        if taskCfg.type == "sc" then
            taskName = getlocal("ac_xsnd_taskName_"..taskCfg.type, {taskCfg.value, getlocal("alienArms_shipColor"..taskCfg.quality)})
        end
        G_addWrapLb(taskBg, ccp(135, G_getH(taskBg)/2), taskName, G_getLS(20,16), lbW, {anchorCcp=ccp(0,0.5), childNum=2,lbType="left"})        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acAllianceDinnerTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acAllianceDinnerTab2:dispose()
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
