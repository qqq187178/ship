-- 旋涡探宝
acXwtbTab2=commonDialog:new()

function acXwtbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acXwtbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acXwtbTab2:initTableView()
    local vo=acXwtbVoApi:getAcVo()

    if self.parent and self.parent.contentPosY then
        self.tvH = self.parent.contentPosY - 30
    end

    -- tv
    local allTaskList = acXwtbVoApi:getAllTaskInfo()
    self.allTaskList = allTaskList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

    local taskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    taskBkg:setTouchPriority(-(self.layerNum-1)*20-1)
    taskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, self.tvH + 5))
    taskBkg:setOpacity(80)
    taskBkg:setAnchorPoint(ccp(0, 0))
    taskBkg:setPosition(15, 25)
    self.bgLayer:addChild(taskBkg, 1)

    -- 一行描述
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 5), getlocal("ac_aliencampsite_tab2_desc"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
end

function acXwtbTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.allTaskList
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight =  self:getCellHeight(idx)
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight =  self:getCellHeight(idx)
        local vo=acXwtbVoApi:getAcVo()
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
            -- curNum = curNum - math.floor(curNum/maxNum) * maxNum
        end

        -- 可以领取奖励的次数
        local taskFinishNum = math.floor(info[1]/maxNum) -- 任务完成次数
        local canGetNum = taskFinishNum - info[2] -- 可领取奖励的次数
        if cfg.limit then
            canGetNum = math.min(taskFinishNum, cfg.limit) - info[2]
        end

        local titleBkgStr = "ac_common_titleBkg.png" -- 任务标题的背景图片名
        local bkgPic="ac_jtczyl_cell.png" -- 奖励内容的背景
        if vo.appear == 2 then
            titleBkgStr = "newUI_bkg7.png"
            bkgPic="ac_xwtb2_taskBg.png" -- 奖励内容的背景
        end
        local rectSize = CCRect(300,100,1,1)
        local titleStr = "" -- 任务标题
        local fontSize = G_getLS(20, 16)
        if idx == 0 and vo.appear == 1 then -- 循环充值
            -- titleStr = getlocal("ac_xwtb_lb12")
            bkgPic="acTthq_highCell.png"
            rectSize = CCRect(178, 66, 2, 2)
        elseif (idx == 1 and vo.appear == 1) or (idx == 0 and vo.appear == 2) then -- 普通任务的第一个
            titleStr = getlocal("ac_xwtb_lb13")
        else -- 其他任务

        end
        local bkgSizeHeight = cellHeight

        local titleSp = nil
        if titleStr ~= "" then
            titleSp = G_addSp(cell, ccp(G_SW * 0.5, bkgSizeHeight), titleBkgStr, {anchorCcp=ccp(0.5, 1)})
            G_addWrapLb(titleSp, ccp(G_getW(titleSp)/2, G_getH(titleSp)/2), titleStr, fontSize, G_getW(titleSp)-20, {lbType="center", anchorCcp=ccp(0.5, 0.5)})
        end

        if titleSp then
            bkgSizeHeight = bkgSizeHeight - G_getH(titleSp) - 3
        end

        local backSprie
        if vo.appear == 1 then
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bkgPic, rectSize, function()end)
            backSprie:setContentSize(CCSizeMake(G_SW - 40, bkgSizeHeight - 10))
        elseif vo.appear == 2 then
            backSprie = LuaCCSprite:createWithSpriteFrameName(bkgPic,function()end)
        end

        backSprie:setPosition(ccp(20, bkgSizeHeight))
        backSprie:setAnchorPoint(ccp(0, 1))
        cell:addChild(backSprie)

        local bkgW=backSprie:getContentSize().width
        local bkgH=backSprie:getContentSize().height
        
        local taskName=G_getTaskName(cfg.type,{FormatNumber(curNum),FormatNumber(maxNum)})
        local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,16), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")

        if idx == 0 and vo.appear == 1 then
            -- 名字
            taskNameLb:setAnchorPoint(ccp(0.5, 0.5))
            taskNameLb:setPosition(bkgW/2, G_getH(backSprie)/2)

            -- 进度条
            AddProgramTimer(backSprie,ccp(bkgW/2 - 20, taskNameLb:getPositionY() - G_getH(taskNameLb)/2 - 15), 11, 22, nil,"dailyTask3_barBg.png","dailyTask3_bar.png",33)
            local progress= tolua.cast(backSprie:getChildByTag(11),"CCProgressTimer")
            local per = (info[1] - math.floor(info[1]/maxNum) * maxNum)/maxNum
            progress:setPercentage(per*100)

            -- 活动道具数量
            local propData = FormatItem(vo.acCfg.drawProp)[1]
            
            local itemNumStr = vo.p
            local itemNumLb = G_addLb(backSprie, ccp(G_getW(backSprie) - 15, G_getH(backSprie) - 30), "x"..itemNumStr, 20, {anchorCcp=ccp(1, 0.5), childNum=2})
            local itemIcon, iconScale = G_getItemIcon(propData, 45, false, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
            itemIcon:setAnchorPoint(ccp(1, 0.5))
            itemIcon:setPosition(itemNumLb:getPositionX() - G_getW(itemNumLb) - 10, itemNumLb:getPositionY())
            backSprie:addChild(itemIcon, 2)
            G_addScale9Sp(backSprie, ccp(G_getW(backSprie) - 5, itemNumLb:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(itemNumLb) + G_getW(itemIcon) * iconScale + 20, 40), {anchorCcp=ccp(1, 0.5), childNum=1, opacity = 180} )
        else
            taskNameLb:setPosition(10, bkgH-5)
            taskNameLb:setAnchorPoint(ccp(0, 1))
        end
        backSprie:addChild(taskNameLb)
    
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r)
        if idx == 0 and vo.appear == 1 then
            local icon, iconScale = G_getItemIcon(award[1], 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(ccp(45, 75))
            backSprie:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[1].num), 20 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)

            -- 充值任务的标题
            G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie) - 5), getlocal("ac_xwtb_lb12"), fontSize, G_getW(backSprie)-20, {lbType="center", anchorCcp=ccp(0.5, 1)})
        else
            for j = 1, #award do
                local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0))
                icon:setPosition(ccp(15 + (j - 1) * 90, 15))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)
            end
        end

    
        local taskStatus = acXwtbVoApi:getTaskAwardState(allCfg.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
        local btnStr = getlocal("activity_heartOfIron_goto")
        if taskStatus == 1 then -- 可领取且未领取
            if canGetNum>0 then
                btnStr = getlocal("ac_allianceshare_lab4", {canGetNum})
            else
                btnStr = getlocal("daily_scene_get")
            end
        elseif taskStatus == 2 then --已领取
            btnStr = getlocal("activity_hadReward")
        end

        if cfg.type == "hf" and taskStatus ~= 2 then
            taskStatus = 3
            local maxNum = math.min((maxDNum-curDNum),math.floor(playerVoApi:getGems()/cfg.value))
            if maxNum<1 then
                taskStatus=2
            end
        end
    
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    G_dayin(sData.data.xwtb)
                    acXwtbVoApi:updateData(sData.data.xwtb) 
                    FormatItem2(sData.data.xwtb.reward, true, true)
                    self.allTaskList = acXwtbVoApi:getAllTaskInfo()
                    self:updateUI()
                    
                    -- 打点
                    G_dadian2("ac_xwtb_task_"..allCfg.originIndex, canGetNum)
                end
            end
            
            if taskStatus == 0 then
                G_goToDialog(cfg.type, self.layerNum + 1, true)
            elseif taskStatus == 1 then
                -- 领任务奖励
                socketHelper:xwtb_task(allCfg.originIndex, nil,nil,requestCallBack)
            elseif taskStatus == 3 then
                local function test(p)
                    socketHelper:xwtb_task(allCfg.originIndex, p,cfg.value*p,requestCallBack)
                    playerVoApi:setGems(playerVoApi:getGems()-cfg.value*p)
                end
                local maxNum = math.min((maxDNum-curDNum),math.floor(playerVoApi:getGems()/cfg.value))
                G_showChooseBuyNumDialog({layerNum=self.layerNum+1, buyItem=award[1], costTb={cfg.value}, maxNum=maxNum},test)
            end
        end
        local btnPosX = 490
        local btnPosY = 45
        local btnItem
        local btnPic1,btnDownPic1 = "ac_common_btn15.png", "ac_common_btn16.png"
        local btnPic2,btnDownPic2 = "ac_common_btn17.png","ac_common_btn18.png"
        if idx == 0 and vo.appear == 1 then
            btnPic1,btnDownPic1 = "ac_common_btn7.png", "ac_common_btn8.png"
            btnPic2,btnDownPic2 = "ac_common_btn5.png","ac_common_btn6.png"
            btnPosX = 535
            btnPosY = 75
        elseif vo.appear == 2 then
            btnPic1,btnDownPic1 = "newUI_btn1.png", "newUI_btn1.png"
            btnPic2,btnDownPic2 = "newUI_btn3.png","newUI_btn3.png"
            btnPosX = 530
        end
        if taskStatus == 0 then
            btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
        else
            btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
        end
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(btnPosX, btnPosY))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        if cfg.type == "hf" then
            btnStr = cfg.value
            btnPosX = btnPosX + 15
        end
        local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnPosX, btnPosY)
        backSprie:addChild(btnLabel, 1)
        if cfg.type == "hf" then
            G_addSp(btnLabel, ccp(0,G_getH(btnLabel)/2), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        end

        local finishStr
        if cfg.limit == nil then
            finishStr=""
        else
            finishStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
        end

        local finishTimesLb = G_addWrapLb(backSprie, ccp(G_getW(backSprie) - 20, bkgH-5), finishStr, G_getLS(22, 18), 200, {anchorCcp=ccp(1, 1), lbType="right"})
        
        if taskStatus == 2 then
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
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

function acXwtbTab2:getCellHeight(idx)
    local vo=acXwtbVoApi:getAcVo()
    local cellHeight
    if vo.appear == 1 then
        if idx == 0 then -- 循环充值的那个任务
            cellHeight = 200
        elseif idx == 1 then
            cellHeight = 190
        else
            cellHeight = 150
        end
    elseif vo.appear == 2 then
        if idx == 0 then
            cellHeight = 185
        else
            cellHeight = 142
        end
    end
    return cellHeight
end

function acXwtbTab2:updateUI()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.parent and self.parent.itemNumLb then
        local vo=acXwtbVoApi:getAcVo()
        local itemNumStr = vo.p
        self.parent.itemNumLb:setString("x"..itemNumStr)
    end
end

function acXwtbTab2:dispose()
    self.allTaskList = nil
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

