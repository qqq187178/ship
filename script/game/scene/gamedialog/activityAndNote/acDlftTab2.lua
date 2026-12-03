-- 点亮飞艇活动 tab2
acDlftTab2=commonDialog:new()

function acDlftTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acDlftTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acDlftTab2:initTableView()
    -- banner
    local bannerBkg = G_addSp_noPlist(self.bgLayer, "public/acDlft/ac_dlft_taskBanner.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
    -- 时间、i
    self:addInfoAndTimeLb()
    -- 一行描述
    local descY = bannerBkg:getPositionY() - G_getH(bannerBkg) - 5
    local descLb = G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, descY), getlocal("killRace_reward_daily_prompt"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

    local tvY = 10
    self.tvH = descLb:getPositionY() - G_getH(descLb) - 5 - tvY

    -- 防止点穿
    local touchBlockBkg=G_addScale9Sp(self.bgLayer, ccp(0, tvY+self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 470), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=3})

    -- tv
    local allTaskList = acDlftVoApi:getAllTaskInfo()
    self.allTaskList = allTaskList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)
end

function acDlftTab2:addInfoAndTimeLb()
    local sy=G_SH-165
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acDlftVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 12})
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 5, "ac_dlft_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{},{},{acDlftVoApi:getAcCfg("tipsValue1")}}})
end

function acDlftTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.allTaskList
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 150
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = 150
        local allCfg=self.allTaskList[idx + 1]
        local cfg=allCfg.cfg
        local info=allCfg.info
        
        local curNum=info[1] -- 总进度
        local maxNum=cfg.value -- 每次完成任务需要的进度
        local curDNum=info[2] -- 已经领取的次数
        local maxDNum=cfg.limit -- 完成任务次数的上限
        
        if maxDNum and curDNum>=maxDNum then -- 完成任务次数达到上限
            curNum=maxNum
        else
            curNum = curNum-curDNum*maxNum
        end

        local titleBkgStr = "ac_common_titleBkg2.png" -- 任务标题的背景图片名
        local bkgPic="newUI_bkg3.png" -- 奖励内容的背景
        local rectSize = CCRect(14,14,1,1)
        local fontSize = G_getLS(20, 16)

        local bkgSizeHeight = cellHeight
        local backSprie = G_addScale9Sp(cell, ccp(10, bkgSizeHeight), bkgPic, rectSize, CCSizeMake(G_SW - 20, bkgSizeHeight - 10), {anchorCcp=ccp(0, 1), childNum=1})

        local bkgW=backSprie:getContentSize().width
        local bkgH=backSprie:getContentSize().height

        local titleBg = G_addSp(backSprie, ccp(0, bkgH), titleBkgStr, {anchorCcp=ccp(0, 1), childNum=1})
        
        local taskName=G_getTaskName(cfg.task,{FormatNumber(curNum),FormatNumber(maxNum)})
        local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(20, 18), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        taskNameLb:setPosition(20, G_getH(titleBg)/2)
        taskNameLb:setAnchorPoint(ccp(0, 0.5))
        titleBg:addChild(taskNameLb)
    
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r,true, true)
        local iconPosY = 15

        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0))
            icon:setPosition(ccp(15 + (j - 1) * 90, iconPosY))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)
        end
    
        local taskStatus = acDlftVoApi:getTaskAwardState(allCfg.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
        local lbColor = ccc3(150, 24, 30)
        local btnStr = getlocal("activity_heartOfIron_goto")
        local btnEnable = true
        if cfg.task == "dl2" then
            btnStr = getlocal("local_war_incomplete")
            btnEnable = false
        end

        if taskStatus == 1 then -- 可领取且未领取
            btnStr = getlocal("daily_scene_get")
            lbColor = G_ColorWhite
            btnEnable = true
        elseif taskStatus == 2 then --已领取
            btnStr = getlocal("activity_hadReward")
            btnEnable = false
        end
    
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            if taskStatus == 0 then
                G_goToDialog(cfg.task, self.layerNum + 1, true)
            elseif taskStatus == 1 then
                local function refreshFunc()
                    self.allTaskList = acDlftVoApi:getAllTaskInfo()
                    self:updateUI()
                end
                acDlftVoApi:getTaskReward(allCfg.originIndex, refreshFunc)
            end
        
        end
        local btnPosX = bkgW - 90
        local btnPosY = 55
        local btnItem
        local btnPic1,btnDownPic1 = "newUI_btn1.png", "newUI_btn1.png"
        local btnPic2,btnDownPic2 = "newUI_btn2.png", "newUI_btn2.png"

        if taskStatus == 0 then
            btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
        else
            btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
        end
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(btnPosX, btnPosY))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnPosX, btnPosY)
        backSprie:addChild(btnLabel, 1)

        btnItem:setEnabled(btnEnable)

        local redPointSp = G_addSp(btnItem, ccp(G_getW(btnItem) - 5, G_getH(btnItem) - 5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), opacity=0})
        if taskStatus == 1 then
            redPointSp:setOpacity(255)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acDlftTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        if self and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acDlftTab2:dispose()
    G_rj("public/acDlft/ac_dlft_taskBanner.jpg")
    self.allTaskList = nil
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
