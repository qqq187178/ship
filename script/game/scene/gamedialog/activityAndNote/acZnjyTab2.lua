-- 周年集运tab2 任务页签
acZnjyTab2=commonDialog:new()

function acZnjyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acZnjyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZnjyTab2:initTableView()
    local vo=acZnjyVoApi:getAcVo()

    local contentPosY = self.parent.contentPosY
    if vo.appear == 3 then
        contentPosY = contentPosY + 170
    elseif  vo.appear == 4 then
        contentPosY = contentPosY + 170
    elseif  vo.appear == 5 then
        contentPosY = contentPosY + 170
    elseif  vo.appear == 6 then
        contentPosY = contentPosY + 170
    end
    -- 一行描述
    local topDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, contentPosY), getlocal("ac_znjy_lb4"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    if vo.appear == 2 then
        topDescLb:setColor(ccc3(193, 172, 96))
    end

    self.tvH = contentPosY - 40 - G_getH(topDescLb)

    local taskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    taskBkg:setTouchPriority(-(self.layerNum-1)*20-1)
    taskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, self.tvH + 5))
    taskBkg:setOpacity(80)
    taskBkg:setAnchorPoint(ccp(0, 0))
    taskBkg:setPosition(15, 25)
    self.bgLayer:addChild(taskBkg, 1)

    -- tv
    local allTaskList = acZnjyVoApi:getAllTaskInfo()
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

    -- 一行描述
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 5), getlocal("ac_aliencampsite_tab2_desc"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
end

function acZnjyTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.allTaskList
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 150
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = 150
        local vo=acZnjyVoApi:getAcVo()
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
        local rectSize = CCRect(300,100,1,1)
        local fontSize = G_getLS(20, 16)
        if vo.appear == 3 or  vo.appear == 4 then
            bkgPic = "ac_jtczyl_cell_v3.png"
            rectSize = CCRect(13,13,2,2)
        end
        local bkgSizeHeight = cellHeight
        local backSprie = G_addScale9Sp(cell, ccp(10, bkgSizeHeight), bkgPic, rectSize, CCSizeMake(G_SW - 20, bkgSizeHeight - 10), {anchorCcp=ccp(0, 1), childNum=1})
        if vo.appear == 2 then
            backSprie = G_addSp_noPlist(cell, "public/newYearImages_2021/ac_jntt_taskBg.jpg", ccp(G_SW/2, bkgSizeHeight), {anchorCcp=ccp(0.5, 1), childNum=1})
        end


        local bkgW=backSprie:getContentSize().width
        local bkgH=backSprie:getContentSize().height
        if vo.appear == 3 or vo.appear == 4 then
            local titleBkgStr = "ac_znjy_task_titlebg_1_v3.png" -- 任务标题的背景图片名
            local taskStatus = acZnjyVoApi:getTaskAwardState(allCfg.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
            if taskStatus == 1 then
                titleBkgStr = "ac_znjy_task_titlebg_2_v3.png"
            end
            G_addSp(backSprie, ccp(0, bkgH - 15), titleBkgStr, {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum})


        end
        
        local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
        local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(20, 18), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        taskNameLb:setPosition(10, bkgH-5)
        taskNameLb:setAnchorPoint(ccp(0, 1))
        
        backSprie:addChild(taskNameLb, 5)
    
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.reward,true, true)
        local iconPosY = 15
        if vo.appear == 2 then
            iconPosY = 10
        end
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
    
        local taskStatus = acZnjyVoApi:getTaskAwardState(allCfg.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
        local lbColor = ccc3(150, 24, 30)
        local btnStr = getlocal("activity_heartOfIron_goto")
        if taskStatus == 1 then -- 可领取且未领取
            if canGetNum>0 then
                btnStr = getlocal("ac_allianceshare_lab4", {canGetNum})
            else
                btnStr = getlocal("daily_scene_get")
            end
            lbColor = G_ColorWhite
        elseif taskStatus == 2 then --已领取
            btnStr = getlocal("activity_hadReward")
        end
    
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            -- 是否在任务期内
            local canDraw = acZnjyVoApi:checkCanDraw()
            if canDraw then -- 到领奖期不能再做任务
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_znjy_lb15"),30)
                do return end
            else
                if taskStatus == 0 then
                    G_goToDialog(cfg.type, self.layerNum + 1, true)
                elseif taskStatus == 1 then
                    local function refreshFunc()
                        self.allTaskList = acZnjyVoApi:getAllTaskInfo()
                        self:updateUI()
                    end
                    acZnjyVoApi:getTaskReward(allCfg.originIndex, canGetNum, refreshFunc)
                end
            end
        
        end
        local btnPosX = 490
        local btnPosY = 45
        local btnItem
        local btnPic1,btnDownPic1 = "ac_common_btn15.png", "ac_common_btn16.png"
        local btnPic2,btnDownPic2 = "ac_common_btn17.png","ac_common_btn18.png"
        if vo.appear == 2 then
            btnPic1,btnDownPic1 = "ac_jntt_btn_goto.png", "ac_jntt_btn_goto_down.png"
            btnPic2,btnDownPic2 = "ac_jntt_btn_get.png","ac_jntt_btn_get_down.png"
        end
        if vo.appear == 3 or vo.appear == 4 then
            btnPic1,btnDownPic1 = "ac_znjy_btnb.png", "ac_znjy_btnb.png"
            btnPic2,btnDownPic2 = "ac_znjy_btg.png","ac_znjy_btg.png"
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
        
        local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnPosX, btnPosY)
        backSprie:addChild(btnLabel, 1)
        if vo.appear ~= 3 and vo.appear ~= 4 and vo.appear ~= 5 and vo.appear ~= 6 then
            btnLabel:setColor(lbColor)
        end

        local finishStr
        if cfg.limit == nil then
            finishStr=""
        else
            finishStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
        end
        local btnLabel = GetTTFLabel(finishStr, G_getLS(20,18))
        btnLabel:setAnchorPoint(ccp(1, 1))
        btnLabel:setPosition(560, bkgH-5)
        backSprie:addChild(btnLabel, 1)
        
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

function acZnjyTab2:updateUI()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acZnjyTab2:dispose()
    self.allTaskList = nil
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

