-- --营救行动 成就界面（已用）
acYjxdTaskDialog = commonDialog:new()

function acYjxdTaskDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.bgLayer1 = nil
    self.bgLayer2 = nil
    self.bgLayer3 = nil
    self.allTabs = {}
    self.allTabreds = {}
    return nc
end 

function acYjxdTaskDialog:initTableView()
    self:initTitle()
end

function acYjxdTaskDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    self.tableIndex = 1 
    self:addTabBtn()

    -- 添加一个倒计时文本 
    local time = 2*86400 - (base.serverTime - (vo.st + (acYjxdVoApi:getNowThemId() - 1) * 2 * 86400))
    self.lasttimeLb = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth/2 ,G_VisibleSizeHeight - 160), getlocal("ac_yjxd_lastTime",{GetTimeStrWithMinUnit(time)}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor= ccc3( 107, 237, 113)})


    self.bgLayer1 = CCLayer:create()
    self.bgLayer2 = CCLayer:create()
    self.bgLayer3 = CCLayer:create()
    self.bgLayer:addChild(self.bgLayer1)
    self.bgLayer:addChild(self.bgLayer2)
    self.bgLayer:addChild(self.bgLayer3)

    self.bgLayer1:setVisible(true) 
    self.bgLayer2:setVisible(false)
    self.bgLayer3:setVisible(false)  

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv1 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 210),nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv1:setPosition(ccp(0,20))
    self.bgLayer1:addChild(self.tv1,2)
end

function acYjxdTaskDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return #cfg.taskList[self.tableIndex]
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(640, 140)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskTb = acYjxdVoApi:getTaskInfo(self.tableIndex)
        local cfg = taskTb[idx + 1].cfg
        local info = taskTb[idx + 1].info
         -- 任务名下面的背景
        local bkg = G_addSp(cell, ccp(320,70), "ac_yjxd_task_bg.png", {anchorCcp=ccp(0.5,0.5)})
       -- G_addSp(bkg, ccp(bkg:getContentSize().width, 0), "ac_yjxd_task_tiaowen.png", {anchorCcp=ccp(1,0),childNum = 0})
        local iconbgStr = "ac_yjxd_task_iconbg"..cfg.quality..".png"

        local taskIconbg = G_addSp(bkg, ccp(50,75), iconbgStr, {anchorCcp=ccp(0.5,0.5)})
        local iconstr = "ac_yjxd_task_icon_"..cfg.type..".png"
        local taskiconsp = G_addSp(taskIconbg, ccp(taskIconbg:getContentSize().width/2,taskIconbg:getContentSize().height/2), iconstr, {anchorCcp=ccp(0.5,0.5)}) 
        -- if  cfg.type == "yj2" or cfg.type == "yj3" or cfg.type == "yj4" or cfg.type == "yj5" then
        --     G_addLb(taskiconsp, ccp(taskiconsp:getContentSize().width/2 ,taskiconsp:getContentSize().height/2 + 10), getlocal(cfg.value1), 20, {anchorCcp=ccp(0.5,0.5)})                
        --  end
        --任务名
        local shipname = getlocal("tanke")
        if cfg.value2 ~= nil and cfg.type == "yj5" then
            if cfg.value2 ==  1 then
                shipname = getlocal("tanke")
            elseif cfg.value2 ==  2 then
                shipname = getlocal("jianjiche")
            elseif cfg.value2 ==  4 then
                shipname = getlocal("zixinghuopao")
            elseif cfg.value2 ==  8 then
                shipname = getlocal("huojianche")
            end
        end
        if cfg.value2 ~= nil and cfg.type == "yj7" then
            shipname = cfg.value2 * 100
        end
        local taskName = getlocal("ac_yjxd_taskname_"..cfg.type, {cfg.value1, shipname})
        G_addWrapLb(bkg, ccp(120 ,135), taskName, G_getLS(22, 18), 480, {anchorCcp=ccp(0, 1), fColor= ccc3( 136, 236, 249),lbType="left"})
        -- local tasklb = G_addLb(bkg, ccp(140 ,130), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1), fColor= ccc3( 136, 236, 249)})
        -- tasklb:setDimensions(CCSizeMake(500, 0))
        --任务奖励
        local rd = FormatItem(cfg.r, nil, true)
        G_dayin(rd)
        local itemW1 = 70
        local midW1 = 10
        local sx = 180

        for k,v in pairs(rd) do
            local icon,iconScale
            local function checkTvScroll()
                if self.tv1:getScrollEnable() == true and self.tv1:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),20))
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
            end
        end
        ---按钮
        local function drawFun(tag)
            local taskTb = acYjxdVoApi:getTaskInfo(self.tableIndex)
            local cfg = taskTb[tag].cfg
            local index
            if self.tableIndex == 1 then
                index = cfg.index
            elseif self.tableIndex == 2 then
                index = cfg.index + SizeOfTable(vo.acCfg.taskList[1])
            elseif self.tableIndex == 3 then
                index = cfg.index + SizeOfTable(vo.acCfg.taskList[1]) + SizeOfTable(vo.acCfg.taskList[2])
            end
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
                    self.allTabreds[self.tableIndex]:setVisible(acYjxdVoApi:ishaveFinish(self.tableIndex))
                    FormatItem2(sData.data.yjxd.rewards, true, true)
                    self:updateUI()
                end
            end
            socketHelper:yjxd_task(index, realSwitchSubTab)   
        end
        local function attackPass()
            self:close()
        end
        local btn
        local finishnum = cfg.value1
        if cfg.type == "yj7" or cfg.type == "yj8" then
            local taskcindex = 0
            local accfg = vo.acCfg
            if self.tableIndex == 1 then
                taskcindex = cfg.index
            elseif self.tableIndex == 2 then
                taskcindex = cfg.index + SizeOfTable(vo.acCfg.taskList[1])
            elseif self.tableIndex == 3 then
                taskcindex = cfg.index + SizeOfTable(vo.acCfg.taskList[1]) + SizeOfTable(vo.acCfg.taskList[2])
            end
            finishnum = accfg.taskListC[taskcindex].value1
        end
        local canDraw = info[1] >= finishnum and info[2] < 1
        if info[2] > 0 then
            btn = G_addBtn(bkg, self.layerNum, ccp(bkg:getContentSize().width - 10, 20), getlocal("ac_yxrq_btn_recieved"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yl.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
            btn:setEnabled(false)
        elseif canDraw then
            btn = G_addBtn(bkg, self.layerNum, ccp(bkg:getContentSize().width-10, 20), getlocal("ac_yxrq_btn_canRecieve"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yl.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        else
            btn = G_addBtn(bkg, self.layerNum, ccp(bkg:getContentSize().width-10, 20), getlocal("ac_yxrq_btn_goto"), "ac_yjxd_btn_bn.png", "ac_yjxd_btn_bl.png", attackPass, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        end
        --进度描述
        local taskPro = getlocal("super_weapon_challenge_troops_schedule", {info[1], finishnum})
        G_addLb(btn, ccp(btn:getContentSize().width/ 2 ,btn:getContentSize().height + 20), taskPro, G_getLS(18,16), {anchorCcp=ccp(0.5,0.5)})

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end



function acYjxdTaskDialog:addTabBtn()
    for i = 1, 3 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_yjxd_tab_click.png", "ac_yjxd_tab_click.png","ac_yjxd_tab_enable.png")
        tabBtnItem:setPosition(0,0)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(i)
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        local function tabClick()
             self.tableIndex = i
            for k,v in pairs(self.allTabs) do
                if v:getTag() == self.tableIndex then
                   v:setEnabled(false)
                    if  k == 1 then
                        self.lasttimeLb:setVisible(true)
                        self.bgLayer1:setVisible(true) 
                        self.bgLayer2:setVisible(false)
                        self.bgLayer3:setVisible(false)  

                        self.bgLayer1:setPositionX(0)
                        self.bgLayer2:setPositionX(9999)
                        self.bgLayer3:setPositionX(9999)

                    elseif  k == 2 then
                        self.lasttimeLb:setVisible(false)
                        self.bgLayer2:setVisible(true) 
                        self.bgLayer1:setVisible(false)
                        self.bgLayer3:setVisible(false) 

                        self.bgLayer2:setPositionX(0)
                        self.bgLayer1:setPositionX(9999)
                        self.bgLayer3:setPositionX(9999)
                        if self.tv2 == nil then
                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv2 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 210),nil)
                            self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv2:setPosition(ccp(0,20))
                            self.bgLayer2:addChild(self.tv2,2)
                        end 
                    elseif  k == 3 then
                        self.lasttimeLb:setVisible(false)
                        self.bgLayer3:setVisible(true) 
                        self.bgLayer1:setVisible(false)
                        self.bgLayer2:setVisible(false)  

                        self.bgLayer3:setPositionX(0)
                        self.bgLayer2:setPositionX(9999)
                        self.bgLayer1:setPositionX(9999)
                        if self.tv3 == nil then
                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv3 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 210),nil)
                            self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv3:setPosition(ccp(0,20))
                            self.bgLayer3:addChild(self.tv3,2)
                        end
                    end
                else
                   v:setEnabled(true)
                end
           end
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_yjxd_task_tab_"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        local redSp = G_addSp(tabBtnItem, ccp(tabBtnItem:getContentSize().width - 20, 50), "newNumBg.png",{scale=1, childNum= 5})
        self.allTabreds[i] = redSp
        redSp:setVisible(acYjxdVoApi:ishaveFinish(i))
        acYjxdVoApi:ishaveFinish(tag)
        tabBtn:setPosition(20+(i-1) * 200, G_VisibleSizeHeight-150)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        tabBtn:setBSwallowsTouches(true)
        if self.tableIndex == i then
            tabBtnItem:setEnabled(false)
        else
            tabBtnItem:setEnabled(true)
        end
        self.allTabs[i] = tabBtnItem
        self.bgLayer:addChild(tabBtn)
    end
end


function acYjxdTaskDialog:tick()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    local time = 2*86400 - (base.serverTime - (vo.st + (acYjxdVoApi:getNowThemId() - 1) * 2 * 86400))
    if time < 0 then
        time = 0
    end
    if tolua.cast(self.lasttimeLb,"CCLabelTTF") then
        self.lasttimeLb:setString(getlocal("ac_yjxd_lastTime",{GetTimeStrWithMinUnit(time)}))
    end
end

function acYjxdTaskDialog:updateUI()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.tableIndex == 1 then
        if self.tv1 then
            local recordPoint=self.tv1:getRecordPoint()
            self.tv1:reloadData()
            self.tv1:recoverToRecordPoint(recordPoint)
        end
    elseif self.tableIndex == 2 then
        if self.tv2 then
            local recordPoint=self.tv2:getRecordPoint()
            self.tv2:reloadData()
            self.tv2:recoverToRecordPoint(recordPoint)
        end
    elseif self.tableIndex == 3 then
        if self.tv3 then
            local recordPoint=self.tv3:getRecordPoint()
            self.tv3:reloadData()
            self.tv3:recoverToRecordPoint(recordPoint)
        end
    end
end

function acYjxdTaskDialog:dispose()
    self.tableIndex = nil 
    for k,v in pairs(self.allTabs) do
        self.allTabs[k] = nil
    end
    self.allTabs = nil

    for k,v in pairs(self.allTabreds) do
        self.allTabreds[k] = nil
    end
    self.allTabreds = nil
    self.lasttimeLb = nil

    self.bgLayer1 = nil
    self.bgLayer2 = nil
    self.bgLayer3 = nil
    self.tv1 = nil 
    self.tv2 = nil 
    self.tv3 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end