-- 五星同盟任务tab
acWxtmTab2={}

function acWxtmTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tv = nil   -- tableview
    nc.isMoved = false -- tableview是否在移动
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil

    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function acWxtmTab2:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-115)
    --self.bgLayer:setContentSize(self.bgSize)

    self:refreshTaskData()
    self:initTableView()

    return self.bgLayer
end

function acWxtmTab2:initTableView()


    self.cellHeight = 150
    self.cellWidth = 640

    -- 下面的一行描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(self.bgSize.width/2, 5), getlocal("ac_hdlz_lb3"), G_getLS(20,16), self.bgSize.width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    self.tvHeight = self.bgSize.height - G_getH(descLb) - 70

    --不在活动时间的时候的一个蒙板
    local function nilFunc()
    
    end
    local blackMaskSp = G_addScale9Sp(self.bgLayer, ccp(0, 35), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgLayer:getContentSize().width + 20,self.tvHeight + 25), {anchorCcp=ccp(0, 0), childNum = 6, touchNum=6, callFun=nilFunc, layerNum=self.layerNum})
    G_addWrapLb(blackMaskSp, ccp(G_getW(blackMaskSp)/2, G_getH(blackMaskSp)/2), getlocal("ac_wxtm_lb37"), G_getLS(24,20), G_getW(blackMaskSp) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    if acWxtmVoApi:isOver() == true then
        blackMaskSp:setPositionX(0)
    else
        blackMaskSp:setPositionX(99999)
    end
    self.blackMaskSp = blackMaskSp

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, self.bgLayer:getContentSize().height - 260),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0, 35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)
end

function acWxtmTab2:refreshTaskData()
	self.taskList = acWxtmVoApi:getTaskInfo()
    self.tvNum = SizeOfTable(self.taskList)
end

function acWxtmTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.cellWidth,150)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo=acWxtmVoApi:getAcVo()
        local fontSize = G_getLS(20,18)

        local task = self.taskList[idx+1]
        local taskCfg = task.cfg

        -- 任务状态 0 前往 1 可领取但是没领取 2 已领取
        local taskIndex = taskCfg.index
        local taskState = acWxtmVoApi:getTaskAwardState(taskIndex)

        -- 任务名字部分（背景 + 文字）
        local  titleBgStr = "ac_wxtm_taskTitleBg.png"
        if taskState == 1 then -- 可领取的
            titleBgStr = "ac_wxtm_taskTitleBg1.png"
        end
        local maxNum = taskCfg.value
        local curNum = task.info[1]%maxNum -- todo
        local finishNum = math.min(math.floor(task.info[1]/taskCfg.value), taskCfg.limit) -- 完成次数
        local taskName = G_getTaskName(taskCfg.type,{FormatNumber(curNum),FormatNumber(maxNum)})
        if taskCfg.type == "hf" then
            taskName = taskName.." ("..getlocal("daily_award_tip_3", {taskCfg.value})..")"
        end

        local titleSp = G_addScale9Sp(cell, ccp(5,self.cellHeight), titleBgStr, CCRect(350, 16, 2, 2), CCSizeMake(self.cellWidth - 10, 33), {anchorCcp=ccp(0, 1),  childNum = 3})
        G_addWrapLb(titleSp, ccp(10, G_getH(titleSp)/2), taskName, G_getLS(20,16), G_getW(titleSp) - 20, {anchorCcp=ccp(0, 0.5), lbType="left"})
        -- 任务奖励（背景 + 内容）
        -- local taskItemContentBg = G_addSp(cell, ccp(0, titleSp:getPositionY() - G_getH(titleSp)), "ac_wxtm_taskCellBg.png", {anchorCcp=ccp(0,1)})
        local taskItemContentBg = G_addScale9Sp(cell, ccp(5, titleSp:getPositionY()), "ac_wxtm_taskCellBg.png", CCRect(10, 7, 1, 1), CCSizeMake(self.cellWidth - 10, 140), {anchorCcp=ccp(0, 1)})
        local bgWidth = taskItemContentBg:getContentSize().width
        local bgHeight = taskItemContentBg:getContentSize().height

        local award = FormatItem(taskCfg.r, true, true)
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local iconWidth = 80
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], iconWidth, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(10 + (j - 1) * (iconWidth + 10), G_getH(taskItemContentBg)/2 - 20))
            taskItemContentBg:addChild(icon, 1)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)

        end

        -- 任务按钮
        local btnStr = ""
        if taskState == 0 then
            btnStr = getlocal("activity_heartOfIron_goto")
        elseif taskState == 1 then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
        elseif taskState == 2 then --已领取
            btnStr = getlocal("activity_hadReward")
        end
        if taskCfg.type=="hf" then
            btnStr=getlocal("buy")
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if taskState == 0 then
                -- 前往
                if taskCfg.type=="hf" then
                    local function callFun(buyNum)
                        local function getRewardCallback(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true then
                                acWxtmVoApi:updateData(sData.data.wxtm)
                                playerVoApi:setGems(playerVoApi:getGems()-taskCfg.value*buyNum)
                                G_dadian2("ac_wxtm_task_"..taskCfg.index,buyNum) -- 打点
                                FormatItem2(sData.data.wxtm.reward,true,true)
                                self:updateUI()
                            end
                        end
                        socketHelper:wxtm_getTaskReward(taskCfg.index, getRewardCallback, buyNum)
                    end
                    
                    local function sureToBuyHandler(buyNum)
                        local function okHandler()
                            callFun(buyNum)
                        end
                        G_checkGem(taskCfg.value,getlocal("ac_jhxg_lb4",{taskCfg.value*buyNum}),self.layerNum,okHandler)
                    end
        
                    local curBuyNum = vo.task[taskCfg.index][2]
                    local price = taskCfg.value
                    local td = acHdlzBuyDialog:new()
                    local minNum = 1
                    local leftNum = taskCfg.limit - curBuyNum -- 剩余购买数量
                    td:init(self.layerNum+1,sureToBuyHandler,minNum,leftNum,price)
                else
                    G_goToDialog(taskCfg.type, self.layerNum + 1, true)
                    -- self.parent:close()
                end
            elseif taskState == 1 then
                -- 领任务奖励
                local function getRewardCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                         acWxtmVoApi:updateData(sData.data.wxtm)
                         G_dadian2("ac_wxtm_task_"..taskCfg.index, 1) -- 打点
                         FormatItem2(sData.data.wxtm.reward,true,true)
                         self:updateUI()
                    end
                end
                socketHelper:wxtm_getTaskReward(taskCfg.index, getRewardCallback)
            end
        end
        local btnItem
        if taskState == 0 then
            btnItem = GetButtonItem("ac_wxtm_btnb.png","ac_wxtm_btnbdown.png","ac_wxtm_btnbdown.png", listBtnCallback, nil, " ", G_getLS(22,18))
        else
            btnItem = GetButtonItem("ac_wxtm_btny.png","ac_wxtm_btnydown.png","ac_wxtm_btnydown.png", listBtnCallback, nil, " ", G_getLS(22,18))
        end

        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(550, G_getH(taskItemContentBg)/2 - 20))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3);
        taskItemContentBg:addChild(btnMenu, 1)
        
        local btnLabel = GetTTFLabel(btnStr, G_getLS(25,20))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnItem:getContentSize().width/2, btnItem:getContentSize().height/2)
        btnItem:addChild(btnLabel, 2)
        
        if taskState == 2 then --已领取
            btnItem:setEnabled(false)
        elseif taskState == 0 and taskCfg.type == "dl2" then
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end

        -- 完成次数
		local finishNumLb = GetTTFLabelWrap(getlocal("ac_hdlz_lb1",{finishNum, taskCfg.limit}), G_getLS(20,16), CCSizeMake(225, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
		finishNumLb:setPosition(G_getW(titleSp) - 10, G_getH(titleSp)/2)
		finishNumLb:setAnchorPoint(ccp(1, 0.5))
        titleSp:addChild(finishNumLb, 2)
    
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acWxtmTab2:updateUI()
    self:refreshTaskData()
    if self.tv then
        self.tv:reloadData()
    end
    if self.parent and self.parent.tab1 then
        if self.parent.tab1.tv then
            self.parent.tab1.tv:reloadData()
        end
    end

    if acWxtmVoApi:isOver() == true then
        self.blackMaskSp:setPositionX(13)
    else
        self.blackMaskSp:setPositionX(99999)
    end
end


function acWxtmTab2:dispose()
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.bgSize = nil
    self.layerNum = nil
    self.isMoved = nil
    self.tv = nil
    self = nil
end

