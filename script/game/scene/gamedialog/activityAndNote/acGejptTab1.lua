acGejptTab1 = commonDialog:new()

function acGejptTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.curPage = 0
    
    return nc
end

function acGejptTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    return self.bgLayer
end

function acGejptTab1:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acGejptTab1:initView()
    local acVo = acGejptVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local acVo = acGejptVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local fsize = 20
    local timeLb1 = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 175), getlocal("activity_timeLabel"), fsize, {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})
    local timeLb2 = G_addLb(self.bgLayer, ccp(G_getPx(timeLb1), G_getPy(timeLb1)-G_getH(timeLb1)/2-5), timeStr, fsize, {anchorCcp=ccp(0.5, 1)})
    
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 50), getlocal("activity_v" .. acVo.appear .. "_gejpt_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 300))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(255, 227, 122))
    desLabel:setFontSize(20)
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-195), 4, "activity_v" .. acVo.appear .. "_gejpt_tab1_notice",{childNum=3,touchNum=5,anchorCcp=ccp(0.5,0.5)})
    
    ------------------------------------------------------------------
    local function boxClickHandler(object, name, tag)
        if(self.curPage == tag - 1000)then
            return
        end
        for i = 1, 3 do
            local btnDown = tolua.cast(self.bgLayer:getChildByTag(1000 + i), "CCSprite")
            btnDown:setVisible(false)
        end
        local btnDown = tolua.cast(self.bgLayer:getChildByTag(tag), "CCSprite")
        btnDown:setVisible(true)
        
        self.curPage = tag - 1000
        print(self.curPage)
        self:updateUI()
    end
    
    local startPosX = 118
    local startPosY = G_VisibleSizeHeight - 392
    local interval = 205
    local subTitle = {"activity_v" .. acVo.appear .. "_gejpt_tab1_subtab1", "activity_v" .. acVo.appear .. "_gejpt_tab1_subtab2", "activity_v" .. acVo.appear .. "_gejpt_tab1_subtab3"}
    for i = 1, 3 do
        local btn = CCSprite:createWithSpriteFrameName("tabBtnBig.png")
        btn:setAnchorPoint(ccp(0.5, 0.5))
        btn:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btn)
        btn:setScaleX(200 / btn:getContentSize().width)
        -- btn:setScaleY(50/btn:getContentSize().height)
        
        local btnDown = LuaCCSprite:createWithSpriteFrameName("tabBtnBig_Selected.png", boxClickHandler)
        btnDown:setAnchorPoint(ccp(0.5, 0.5))
        btnDown:setTag(1000 + i)
        btnDown:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btnDown)
        btnDown:setScaleX(200/ btnDown:getContentSize().width)
        btnDown:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        -- btnDown:setScaleY(50/btnDown:getContentSize().height)
        
        local btnLb = GetTTFLabel(getlocal(subTitle[i]), G_t5)
        btnLb:setAnchorPoint(ccp(0.5, 0.5))
        btnLb:setPosition(ccp(startPosX + interval * (i - 1), startPosY))
        self.bgLayer:addChild(btnLb, 1)
    end
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 430 - 30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    boxClickHandler(_, _, 1000 + 1)
    self.tvOriginPoint = self.tv:getRecordPoint()
    self:updateUI()
end

-- 任务信息排序
function acGejptTab1:getTaskInfo()
    local acVo = acGejptVoApi:getAcVo()
    local cfgData = acVo.signList
    local userData = acVo.sign
    if(self.curPage == 2)then
        cfgData = acVo.taskList1
        userData = acVo.tk1
    elseif(self.curPage == 3)then
        cfgData = acVo.taskList2
        userData = acVo.tk2
    end

    local temp = {}
    for k, cfg in pairs(cfgData) do
        local taskIdx = k
        local sortIdx = k

        local user = userData[taskIdx]
        if(self.curPage == 1)then
            if(taskIdx <= acVo.sn)then -- 已签到
                sortIdx = 1000+taskIdx
            elseif(taskIdx == acVo.sn + 1 and G_isToday(acVo.snt) == false)then -- 可签到
                sortIdx = taskIdx-1000
            else --不可签到
                sortIdx = taskIdx
            end
        elseif (self.curPage == 2 or self.curPage == 3)then
            local isGet = user[2]
            sortIdx = k
            if(isGet > 0)then -- 可领取且未领取
                sortIdx = taskIdx-1000
            elseif(user[3] >= cfg.limit)then --全部完成
                sortIdx = 1000+taskIdx
            end
        end

        local tb = {taskIdx=taskIdx, sortIdx=sortIdx, cfg=cfg, user=user}

        table.insert(temp, tb)
    end

    local function sortFunc(a, b)
        if a and b and a.sortIdx and b.sortIdx then
            return a.sortIdx<b.sortIdx
        end
    end
    table.sort(temp, sortFunc)

    return temp
end

function acGejptTab1:eventHandler(handler, fn, idx, cel)
    local acVo = acGejptVoApi:getAcVo()
    local allTaskInfo = self:getTaskInfo()
    
    self.cellHeight = 165
    if fn == "numberOfCellsInTableView" then
        return #allTaskInfo
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 60, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = G_addScale9Sp(cell, ccp(G_SW/2, self.cellHeight), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, self.cellHeight-10), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})
        
        local taskInfo = allTaskInfo[idx + 1]
        
        local taskIdx = taskInfo.taskIdx
        local cfg = taskInfo.cfg
        local user = taskInfo.user
        
        local titleBg = LuaCCSprite:createWithSpriteFrameName("newUI_taskTitleBg.png", function()end)
        titleBg:setPosition(0, G_getH(backSprie))
        titleBg:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(titleBg)
        
        local strDesc = getlocal("activity_v" .. acVo.appear .. "_gejpt_"..cfg.type, {taskIdx})
        if(self.curPage == 2 or self.curPage == 3)then
            strDesc = getlocal("activity_v1_gejpt_"..cfg.type, {user[1], cfg.num})
            
            local scheduleStr = getlocal("ac_redbagback_lb3", {user[3], cfg.limit})
            local descLb = GetTTFLabel(scheduleStr, 20)
            descLb:setAnchorPoint(ccp(0.5, 0.5))
            descLb:setPosition(G_getW(backSprie) - 90, 82)
            backSprie:addChild(descLb)
        end
        
        local descLb = GetTTFLabelWrap(strDesc, 20, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        descLb:setPosition(15, G_getH(titleBg)/2)
        descLb:setAnchorPoint(ccp(0, 0.5))
        titleBg:addChild(descLb)
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 100, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(20 + (j - 1) * 105, 60))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 0)
            icon:addChild(numLabel, 1)
        end
        
        local btnStr, btnType
        if(self.curPage == 2 or self.curPage == 3)then
            local isGet = user[2]
            btnType = 1 --1前往 2可领取 3已领取
            btnStr = getlocal("activity_heartOfIron_goto")
            if(isGet > 0)then -- 可领取且未领取
                btnStr = getlocal("daily_scene_get")
                -- getlocal("activity_silentHunter_drawBtn", {user[2]})
                btnType = 2
            elseif(user[3] >= cfg.limit)then --全部完成
                btnStr = getlocal("activity_hadReward")
                btnType = 3
            end
        elseif(self.curPage == 1)then
            btnStr = getlocal("signBtn")
            if(taskIdx <= acVo.sn)then -- 已签到
                btnType = 3
            elseif(taskIdx == acVo.sn + 1 and G_isToday(acVo.snt) == false)then -- 可签到
                btnType = 2
            else --不可签到
                btnType = 1
            end
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            
            if(self.curPage == 2 or self.curPage == 3)then
                if(btnType == 1)then
                    G_closeAllCommonDialog()
                    G_goToDialog(cfg.type, self.layerNum + 1, true)
                elseif(btnType == 2)then
                    local function getRewardCallback(fn, serverdata)
                        local ret, sData = base:checkServerData(serverdata)
                        if ret == true then
                            acVo:updateSpecialData(sData.data.gejpt)
                            FormatItem2(sData.data.gejpt.reward, true, true)
                            if(self.curPage == 2)then
                                acGejptVoApi:daDian(#acVo.signList + taskIdx)
                            elseif(self.curPage == 3)then
                                acGejptVoApi:daDian(#acVo.signList + #acVo.taskList1 + taskIdx)
                            end
                            
                            self:updateUI()
                        end
                    end
                    socketHelper:gejpt_treward(self.curPage - 1, taskIdx, getRewardCallback)
                end
            elseif(self.curPage == 1)then
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    print_r(sData, "gejpt_sign")
                    if ret == true then
                        acVo:updateSpecialData(sData.data.gejpt)
                        FormatItem2(sData.data.gejpt.reward, true, true)
                        acGejptVoApi:daDian(taskIdx)
                        self:updateUI()
                    end
                end
                socketHelper:gejpt_sign(getRewardCallback)
            end
        end
        local btnItem
        -- 可领取的
        if btnType == 2 and (self.curPage == 2 or self.curPage == 3) then
            btnItem = GetButtonItem("newUI_btn6.png", "newUI_btn6.png", "newUI_btn6.png", listBtnCallback, nil, " ", 20)
        elseif (btnType == 1) then
            btnItem = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", listBtnCallback, nil, " ", 20)
        else
            btnItem = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", listBtnCallback, nil, " ", 20)
        end
        btnItem:setScale(0.8)
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(G_getW(backSprie)-90, 45))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, 20)
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(G_getW(backSprie)-90, 45)
        backSprie:addChild(btnLabel, 1)
        
        if(self.curPage == 1)then
            btnMenu:setPosition(ccp(510, 128 / 2))
            btnLabel:setPosition(510, 128 / 2)
            
            if(btnType == 1)then -- 不可签到
                btnItem:setEnabled(false)
                btnLabel:setVisible(true)
            elseif(btnType == 2)then -- 可签到
                btnItem:setEnabled(true)
                btnLabel:setVisible(true)
            elseif(btnType == 3)then -- 已签到
                local rightIcon = CCSprite:createWithSpriteFrameName("acGejpt_gou.png")
                rightIcon:setAnchorPoint(ccp(0.5, 0.5))
                rightIcon:setPosition(ccp(510, 128 / 2))
                backSprie:addChild(rightIcon, 1)
                
                btnItem:setVisible(false)
                btnLabel:setVisible(false)
            end
        elseif(self.curPage == 2 or self.curPage == 3)then
            if(btnType == 1)then -- 前往
                btnItem:setEnabled(true)
            elseif(btnType == 2)then -- 可领取
                btnItem:setEnabled(true)
            elseif(btnType == 3)then -- 已领取
                btnItem:setEnabled(false)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        -- local recordPoint = self.tv:getRecordPoint()
        -- print (recordPoint.y)
    end
end

function acGejptTab1:tick()
    if acGejptVoApi:isEnd() == true then
        self:close()
        do return end
    end
    
    local vo = acGejptVoApi:getAcVo()
    if not G_isToday(vo.t) then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.gejpt then
                acGejptVoApi:updateData(sData.data.gejpt)
                self:updateUI()
            end
        end
        socketHelper:gejpt_refresh(realSwitchSubTab)
    end
end

function acGejptTab1:updateUI()
    local acVo = acGejptVoApi:getAcVo()
    
    self.tv:reloadData()
end

function acGejptTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
