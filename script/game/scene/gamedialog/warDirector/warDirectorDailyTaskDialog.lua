
-- 战争指挥部 每日任务
warDirectorDailyTaskDialog=commonDialog:new()

function warDirectorDailyTaskDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warDirectorDailyTaskDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    self:initContent()

    base:addNeedRefresh(self)
end

function warDirectorDailyTaskDialog:initContent()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.jpgBg=CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.jpgBg:setAnchorPoint(ccp(0.5,1))
    self.jpgBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.bgLayer:addChild(self.jpgBg,1)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for i=1,2 do
            table.insert(tabStr,getlocal("warDirect_challengeDailyTaskInfo"..i))
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(1,1))
    infoItem:setPosition(G_VisibleSizeWidth-30,G_VisibleSizeHeight-120)

    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0,0)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoBtn,2)

    local bottomDescLb = GetTTFLabelWrap(getlocal("killRace_reward_daily_prompt"),G_t15,CCSizeMake(G_VisibleSizeWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
    bottomDescLb:setPosition(G_VisibleSizeWidth/2,30)
    self.bgLayer:addChild(bottomDescLb,2)

    local completeNum,maxNum = warDirectorVoApi:getTaskCompleteAndMax()
    self.dailyTaskLb = GetTTFLabelWrap(getlocal("warDirect_dailyTaskSchedule",{completeNum,maxNum}),23,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.dailyTaskLb:setAnchorPoint(ccp(0,1))
    self.dailyTaskLb:setPosition(25,infoItem:getPositionY()-infoItem:getContentSize().height/2+5)
    self.bgLayer:addChild(self.dailyTaskLb,2)
end

function warDirectorDailyTaskDialog:formatTaskList()
    
    self.taskList = {}
    self.allianceFirstIdx = nil
    self.personFirstIdx = nil
    local list = warDirectorVoApi:getTaskList()
    local tmp = {}
    for k,v in pairs(list) do
        local cfg = warDirectorVoApi:getTaskCfg(k)
        table.insert(tmp,{k,cfg.group})
    end
    local function sortFunc(a,b)
        return a[2]<b[2]
    end
    table.sort(tmp,sortFunc)
    for k,v in pairs(tmp) do
        table.insert(self.taskList,v[1])
        if v[2]==1 then
            if self.personFirstIdx==nil then
                self.personFirstIdx = k
            end
        elseif v[2]==2 then
            if self.allianceFirstIdx==nil then
                self.allianceFirstIdx = k
            end
        end
    end
end

function warDirectorDailyTaskDialog:initTableView()

    self:formatTaskList()
    self.cellWidth = G_VisibleSizeWidth-40
    self.cellHeight = 170
    self.tvNum = SizeOfTable(self.taskList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.dailyTaskLb:getPositionY()-self.dailyTaskLb:getContentSize().height-90),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,60))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(80)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,self.dailyTaskLb:getPositionY()-self.dailyTaskLb:getContentSize().height)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,60)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

end

function warDirectorDailyTaskDialog:getCellHeight(idx)
    local index = idx + 1
    if self.allianceFirstIdx==index or self.personFirstIdx==index then
        return self.cellHeight + 60
    else
        return self.cellHeight
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function warDirectorDailyTaskDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self:getCellHeight(idx))
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        if self.allianceFirstIdx==index or self.personFirstIdx==index then
            local aTitleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
            aTitleBg:setAnchorPoint(ccp(0,1))
            aTitleBg:setPosition(0,self:getCellHeight(idx)-10)
            cell:addChild(aTitleBg)

            local headerStr = nil
            if self.personFirstIdx==index then
                local num1,num2 = warDirectorVoApi:getTaskCompleteAndMax(1)
                headerStr = getlocal("warDirect_dailyTaskScheduleP",{num1,num2})
            else
                local num1,num2 = warDirectorVoApi:getTaskCompleteAndMax(2)
                headerStr = getlocal("warDirect_dailyTaskScheduleA",{num1,num2})
            end
            local headerLb = GetTTFLabelWrap(headerStr,G_t5,CCSizeMake(aTitleBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            headerLb:setAnchorPoint(ccp(0,0.5))
            headerLb:setPosition(25,aTitleBg:getContentSize().height/2)
            aTitleBg:addChild(headerLb)
        end

        local noTouch = self:checkIsAllianceTask(index)==true and allianceVoApi:isHasAlliance()==false
        if noTouch==true then
            local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            touchDialogBg:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight))
            touchDialogBg:setAnchorPoint(ccp(0.5,0))
            touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-3)
            touchDialogBg:setPosition(self.cellWidth/2,0)
            cell:addChild(touchDialogBg,1)

            if self.allianceFirstIdx==index then
                local promptLb = GetTTFLabelWrap(getlocal("warDirect_taskNoAlliance"),G_t4,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                promptLb:setAnchorPoint(ccp(0.5,0))
                promptLb:setPosition(self.cellWidth/2,0)
                touchDialogBg:addChild(promptLb)
            end
        end

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_challengeCell.png",CCRect(25, 25, 5, 5),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth,self.cellHeight-6))
        backSprie:setAnchorPoint(ccp(0.5,0))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setPosition(self.cellWidth/2,3)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local taskKey = self.taskList[index]

        local nameLb = GetTTFLabelWrap(warDirectorVoApi:getTaskNameStr(taskKey),G_getLS(G_t4,20),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(20,bgHeight-10)
        nameLb:setColor(G_subTitleColor)
        backSprie:addChild(nameLb)

        local reward = warDirectorVoApi:getTaskReward(taskKey)
        reward = FormatItem(reward)
        local rewardNum = #reward
        local posXTb = G_getIconSequencePosx(1,100,nameLb:getPositionX(),rewardNum)
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        for k,v in pairs(reward) do
            local iconSp = G_getItemIcon(v,90,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(posXTb[k],(nameLb:getPositionY()-nameLb:getContentSize().height)/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(iconSp)
        end

        local complete,need = warDirectorVoApi:getTaskSchedule(taskKey)

        local function operateHandler()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if noTouch==true then
                    do return end
                end
                PlayEffect(audioCfg.mouseClick)
                if complete<need then
                    warDirectorVoApi:dailyTaskGoTo(taskKey)
                else
                    local function rewardCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                            for k,v in pairs(reward) do
                                G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                            end
                            G_showRewardTip(reward,true)
                            self:refreshTv()
                        end
                    end
                    socketHelper:warDirectorTaskReward(rewardCallBack,taskKey)
                end
            end
        end
        local btnStr = getlocal("daily_scene_get")
        local btnImg = "newUI_btn6.png"
        if warDirectorVoApi:getTaskRewardFlag(taskKey)==1 then
            btnStr = getlocal("activity_hadReward")
            btnImg = "newUI_btn5.png"
        elseif complete<need then
            btnStr = getlocal("activity_heartOfIron_goto")
            btnImg = "newUI_btn5.png"
        end
        local operateItem=GetButtonItem(btnImg,btnImg,btnImg,operateHandler,nil,btnStr,G_getLS(26,22))
        operateItem:setAnchorPoint(ccp(1,0.5))
        operateItem:setPosition(bgWidth-25,bgHeight/3)
        operateItem:setScale(0.8)

        if warDirectorVoApi:getTaskRewardFlag(taskKey)==1 then
            operateItem:setEnabled(false)
        end
        
        local btnMenu = CCMenu:createWithItem(operateItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        btnMenu:setPosition(ccp(0,0))
        backSprie:addChild(btnMenu)

        local scheduleLb = GetTTFLabelWrap(getlocal("warDirect_dailyTaskDesc",{FormatNumber(complete),FormatNumber(need)}),G_getLS(20,16),CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        scheduleLb:setAnchorPoint(ccp(0.5,0))
        scheduleLb:setPosition(operateItem:getPositionX()-operateItem:getContentSize().width*operateItem:getScale()/2,operateItem:getPositionY()+operateItem:getContentSize().height*operateItem:getScale()/2+15)
        if complete<need then
            scheduleLb:setColor(G_ColorRedFlower)
        end
        backSprie:addChild(scheduleLb)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function warDirectorDailyTaskDialog:refreshTv()
    self:formatTaskList()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function warDirectorDailyTaskDialog:refreshContent()
    if self.dailyTaskLb then
        local completeNum,maxNum = warDirectorVoApi:getTaskCompleteAndMax()
        self.dailyTaskLb:setString(getlocal("warDirect_dailyTaskSchedule",{completeNum,maxNum}))
    end
end

function warDirectorDailyTaskDialog:tick()
    if warDirectorVoApi:checkIsToday()==false then
        local function initCallBack()
            self:refreshContent()
            self:refreshTv()
        end
        warDirectorVoApi:requestInitData(initCallBack)
    end
end

function warDirectorDailyTaskDialog:checkIsAllianceTask(index)
    if self.allianceFirstIdx>self.personFirstIdx then
        if index>=self.allianceFirstIdx then
            do return true end
        end
    else
        if index>=self.allianceFirstIdx and index<self.personFirstIdx then
            do return true end
        end
    end
    do return false end
end

function warDirectorDailyTaskDialog:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end
