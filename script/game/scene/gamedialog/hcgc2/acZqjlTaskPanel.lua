acZqjlTaskPanel = smallDialog:new()
function acZqjlTaskPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 780

    G_ap("public/acZzft/acZzftImages")
    return nc
end


function acZqjlTaskPanel:dispose()
    if acZqjlGuide:isStep13()==true then
        acZqjlGuide:toNextStep()
    end
    G_setCache("acZqjlTaskPanel", self.isTab1 and "1" or "0")
    if self.callBack then
        self.callBack()
    end
    self.thisW = nil
    self.thisH = nil
end

function acZqjlTaskPanel:init(layerNum, callBack, unlockEffFun)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.unlockEffFun=unlockEffFun

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    local function closeFun()
        self:close()
    end
    G_addScale9Sp(self.dialogLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, callFun=closeFun, touchNum=2, opacity=0} )

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acZqjlBkg.png", CCRect(270, 140, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_btn_lb1"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), closeFun)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()

    if acZqjlGuide:isStep12()==true then
        acZqjlGuide:toNextStep()
    end
end

--设置对话框里的tableView
function acZqjlTaskPanel:initTableView()
    self.isTab1=over1==false
    self.tabBtn1=nil
    self.tabBtn2=nil

    self.tab1Panel = CCNode:create()
    self.tab1Panel:setAnchorPoint(ccp(0,0))
    self.tab1Panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.tab1Panel:setPosition(0, 0)
    self.bgLayer:addChild(self.tab1Panel)

    self.tab2Panel = CCNode:create()
    self.tab2Panel:setAnchorPoint(ccp(0,0))
    self.tab2Panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.tab2Panel:setPosition(0, 0)
    self.bgLayer:addChild(self.tab2Panel)

    local function tabClkFun(a, b, tag)
        self.isTab1=tag==0
        if tag==0 then
            self.tabBtn1:initWithSpriteFrameName("acZqjlTab2.png")
            self.tabBtn2:initWithSpriteFrameName("acZqjlTab1.png")
            self.tabLb2:setColor(ccc3(255,255,255))
            self.tabLb1:setColor(ccc3(53, 81, 103))
            self.tab1Panel:setPosition(0,0)
            self.tab2Panel:setPosition(9999,9999)
        else
            self.tabBtn1:initWithSpriteFrameName("acZqjlTab1.png")
            self.tabBtn2:initWithSpriteFrameName("acZqjlTab2.png")
            self.tabLb2:setColor(ccc3(53, 81, 103))
            self.tabLb1:setColor(ccc3(255,255,255))
            self.tab2Panel:setPosition(0,0)
            self.tab1Panel:setPosition(9999,9999)
        end
    end

    self.tvH=self.thisH-120
    local btnW=262
    self.tabBtn1=G_addSp(self.bgLayer, ccp(self.thisW*0.5-100, self.thisH-80), "acZqjlTab1.png", {anchorCcp=ccp(1,0.5), layerNum=self.layerNum, touchNum=6, callFun=tabClkFun, tag=0})
    self.tabLb1=G_addLb(self.tabBtn1, G_getC(self.tabBtn1), getlocal("acZqjl_task_tab1"), 20, {anchorCcp=ccp(0.5,0.5)})
    self.tabBtn2=G_addSp(self.bgLayer, ccp(self.thisW*0.5+100, self.thisH-80), "acZqjlTab2.png", {anchorCcp=ccp(0,0.5), layerNum=self.layerNum, touchNum=6, callFun=tabClkFun, tag=1})
    self.tabLb2=G_addLb(self.tabBtn2, G_getC(self.tabBtn1), getlocal("acZqjl_task_tab2"), 20, {anchorCcp=ccp(0.5,0.5)})

    self:initTab1()
    self:initTab2()
    self:updateNewTips()

    if self.leftRedIcon==nil then
        if self.rightRedIcon then
            tabClkFun(nil, nil, 1)
        else
            local lastNum=G_getCache("acZqjlTaskPanel") or "0"
            if lastNum=="1" then
                tabClkFun(nil, nil, 0)
            else
                tabClkFun(nil, nil, 1)
            end
        end
    else
        tabClkFun(nil, nil, 0)
    end
end

function acZqjlTaskPanel:tvHandler_tab1(cell,idx,cellH)
    local key="dt"..(idx+1)
    local cfg=acZqjlVoApi:getAcVo().acCfg.dailyTaskList[key]
    local taskName,taskState=acZqjlVoApi:tab1TaskInfo(key, cfg.value)

    local cellBkg = G_addScale9Sp(cell, ccp(self.thisW*0.5, cellH), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.thisW-10, cellH-5), {anchorCcp=ccp(0.5, 1)})
    local bkgW=G_getW(cellBkg)
    local bkgH=G_getH(cellBkg)
    G_addScale9Sp(cellBkg, ccp(0, bkgH), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(bkgW, 35), {anchorCcp=ccp(0, 1)})
    
    G_addWrapLb(cellBkg, ccp(10, bkgH-15), taskName, G_getLS(20,18), G_getW(cellBkg)-10, {anchorCcp=ccp(0, 0.5)})

    local award = FormatItem(cfg.r, true, true)
    for j = 1, #award do
        local icon=G_addItem(cellBkg, self.layerNum, ccp(10+90*(j-1), 10), 60, award[j], {anchorCcp=ccp(0,0), touchNum=3, isShowNum=true})
    end

    local function listBtnCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if taskState==2 then
            if self and self.tv1 and self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data.zqjl~=nil then
                            acZqjlVoApi:refreshData(sData.data.zqjl)

                            self.allTaskList = acZqjlVoApi:getNtask()
                            if self.tv1 then
                                -- local recordPoint=self.tv1:getRecordPoint()
                                self.tv1:reloadData()
                                -- self.tv1:recoverToRecordPoint(recordPoint)
                            end
                            FormatItem2(sData.data.reward, true, true)
                            
                            self:updateNewTips()
                        end
                    end
                end
                socketHelper:zqjl_daily(key, onRequestEnd)
            end
        elseif idx==1 then
            acZqjlVoApi:showShopPanel(self.layerNum)
            self:close()
        else
            self:close()
        end
    
    end
    local btnPosX = bkgW*0.5
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn4.png", "newUI_btn4.png"
    local btnPic2,btnDownPic2 = "newUI_btn5.png","newUI_btn5.png"

    if taskState==1 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, getlocal("activity_hadReward"), 22)
        btnItem:setEnabled(false)
    elseif taskState==2 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, getlocal("daily_scene_get"), 22)
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, getlocal("ac_zjzb_lb8"), 22)
    end
    btnItem:setScale(0.8)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(bkgW-80, 50))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    cellBkg:addChild(btnMenu, 1)
end

function acZqjlTaskPanel:initTab1()
    local tvH = self.thisH-120
    local cfg=acZqjlVoApi:getAcVo().acCfg.dailyTaskList

    local cellHeight = 132
    local function callFun(cell,idx,cellH)
        self:tvHandler_tab1(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv1 = G_addTv(self.tab1Panel, ccp(0, 10), self.layerNum, CCSizeMake(self.thisW, tvH), callFun, callFun2, cellHeight, SizeOfTable(cfg), {childNum = 4})
end

function acZqjlTaskPanel:initTab2()
    self:refreshChargeBar()
    -- -- 其他任务
    local tvH = self.thisH-300
    local vo=acZqjlVoApi:getAcVo()
    self.allTaskList = acZqjlVoApi:getNtask()

    local cellHeight = 235
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function getLenFun()
        self.allTaskList = acZqjlVoApi:getNtask()
        local len=SizeOfTable(self.allTaskList)
        return len
    end
    self.tv = G_addTv(self.tab2Panel, ccp(0, 10), self.layerNum, CCSizeMake(self.thisW, tvH), callFun, callFun2, cellHeight, SizeOfTable(self.allTaskList), {childNum = 4, getLenFun=getLenFun})
end

function acZqjlTaskPanel:updateNewTips()
    local vo=acZqjlVoApi:getAcVo()
    local cfg=acZqjlVoApi:getAcVo().acCfg.dailyTaskList
    local canOk=false
    for k,v in pairs(cfg) do
        local taskName,taskState=acZqjlVoApi:tab1TaskInfo(k, v.value)
        if taskState==2 then
            canOk=true
        end
    end
    if canOk and self.leftRedIcon==nil then
        self.leftRedIcon=G_addSp(self.tabBtn1, ccp(G_getW(self.tabBtn1), G_getH(self.tabBtn1)), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
    elseif canOk==false and self.leftRedIcon then
        self.leftRedIcon:removeFromParentAndCleanup(true)
        self.leftRedIcon=nil
    end


    local allTaskList = acZqjlVoApi:getNtask()
    local cfg=vo.acCfg.taskList
    local canOk=true
    if SizeOfTable(allTaskList)<1 then
        canOk=false
    else
        for k,v in pairs(allTaskList) do
            local tcfg=cfg[k]
            if tcfg.needP==nil then
                canOk=false
                break
            end
            local needTb=FormatItem(tcfg.needP, true, true)
            for j = 1, #needTb do
                local hasNum=acZqjlVoApi:findCellNum(needTb[j].key)
                local needNum=needTb[j].num
                if hasNum<needNum then
                    canOk=false
                end
            end
            if canOk==true then
                break
            end
        end
    end
    
    if canOk and self.rightRedIcon==nil then
        self.rightRedIcon=G_addSp(self.tabBtn2, ccp(G_getW(self.tabBtn1), G_getH(self.tabBtn1)), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
    elseif canOk==false and self.rightRedIcon then
        self.rightRedIcon:removeFromParentAndCleanup(true)
        self.rightRedIcon=nil
    end

end

function acZqjlTaskPanel:tvHandler(cell,idx,cellH)
    local fColor=ccc3(53, 81, 103)
    local tid=0
    local isOk=false
    local lidx=0
    for k,v in pairs(self.allTaskList) do
        if lidx==idx then
            tid=k
            isOk=v==1
            break
        end
        lidx=lidx+1
    end
    local cfg=acZqjlVoApi:getAcVo().acCfg.taskList[tid]

    local backSprite = G_addScale9Sp(cell, ccp(self.thisW*0.5, cellH), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.thisW-10, cellH-5), {anchorCcp=ccp(0.5, 1)})
    
    local bkgW=G_getW(backSprite)
    local bkgH=G_getH(backSprite)
    local leftBkg = G_addScale9Sp(backSprite, ccp(12, bkgH-10), "acZqjlCellTitleBkg2.png", CCRect(9, 9, 2, 2), CCSizeMake(220, 135), {anchorCcp=ccp(0, 1)})
    G_addScale9Sp(leftBkg, ccp(0, 135), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(220, 35), {anchorCcp=ccp(0, 1)})
    
    G_addWrapLb(leftBkg, ccp(G_getW(leftBkg)*0.5, G_getH(leftBkg)-15), getlocal("acZqjl_task_tips"), G_getLS(20,18), G_getW(leftBkg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    local needTb=FormatItem(cfg.needP, true, true)
    local ixTb=#needTb==1 and {G_getW(leftBkg)*0.5} or {G_getW(leftBkg)*0.25, G_getW(leftBkg)*0.75}
    for j = 1, #needTb do
        if needTb[j].type=="zqjl" then
            G_addSp(leftBkg, ccp(ixTb[j] or 0, 66), "acZqjl_cell1.png", {anchorCcp=ccp(0.5, 0.5), scale=0.72})
        end
        local icon=G_addItem(leftBkg, self.layerNum, ccp(ixTb[j] or 0, 66), 60, needTb[j], {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=false, isHideInfoPanelNum=true})

        -- if needTb[j].type == "p" then
        --     G_showPropDetail2(needTb[j].key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        -- end
        local hasNum=acZqjlVoApi:findCellNum(needTb[j].key)
        local needNum=needTb[j].num
        local fColor=hasNum<needNum and G_ColorRed or G_ColorEquipGreen
        G_addLb(leftBkg, ccp(G_getPx(icon), 5), hasNum.."/"..needNum, 20, {anchorCcp=ccp(0.5,0), fColor=fColor})
    end

    G_addSp(cell, ccp(bkgW*0.5+5, bkgH-80), "acZqjl_arrow.png", {anchorCcp=ccp(0.5, 0.5)})

    -- right
    local rightBkg = G_addScale9Sp(backSprite, ccp(bkgW-12, bkgH-10), "acZqjlCellTitleBkg2.png", CCRect(9, 9, 2, 2), CCSizeMake(220, 135), {anchorCcp=ccp(1, 1)})
    G_addScale9Sp(rightBkg, ccp(0, 135), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(220, 35), {anchorCcp=ccp(0, 1)})
    
    G_addWrapLb(rightBkg, ccp(G_getW(rightBkg)*0.5, G_getH(rightBkg)-15), getlocal("huode"), G_getLS(20,18), G_getW(leftBkg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center"})


    local award = FormatItem(cfg.r, nil, true)
    local ixTb=#award==1 and {G_getW(rightBkg)*0.5} or {G_getW(rightBkg)*0.25, G_getW(rightBkg)*0.75}
    for j = 1, #award do
        if award[j].type=="zqjl" then
            G_addSp(rightBkg, ccp(ixTb[j] or 0, 66), "acZqjl_cell1.png", {anchorCcp=ccp(0.5, 0.5), scale=0.72})
        end
        local icon=G_addItem(rightBkg, self.layerNum, ccp(ixTb[j] or 0, 66), 60, award[j], {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=false, isHideInfoPanelNum=true})

        -- if award[j].type == "p" then
        --     G_showPropDetail2(award[j].key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        -- end
        G_addLb(rightBkg, ccp(G_getPx(icon), 5), "x"..FormatNumber(award[j].num), 20, {anchorCcp=ccp(0.5,0), fColor=fColor})
    end


    if cfg.needP==nil then
        return
    end


    local canOk=acZqjlVoApi:taskHasDraw(needTb)
    local function listBtnCallback()
        print("fjdslfjdslfjdsflsd", 1)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("fjdslfjdslfjdsflsd", 2, canOk, self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false)
        if canOk then
            local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data.zqjl~=nil then
                            acZqjlVoApi:refreshData(sData.data.zqjl)

                            self.allTaskList = acZqjlVoApi:getNtask()
                            if self.tv then
                                -- local recordPoint=self.tv:getRecordPoint()
                                self.tv:reloadData()
                                -- self.tv:recoverToRecordPoint(recordPoint)
                            end
                            FormatItem2(sData.data.reward, true, true)
                            for k,v in pairs(needTb) do
                                acZqjlVoApi:delTaskCell(v.key, v.num)
                            end

                            local vo=acZqjlVoApi:getAcVo()
                            local gidx=acZqjlVoApi:getGroup()
                            local hasNum=acZqjlVoApi:getPc()
                            local cfg=vo.acCfg.progressList[gidx]
                            local hasNum=acZqjlVoApi:getPc()

                            local rechargeBar = tolua.cast(self.barBg:getChildByTag(11),"CCProgressTimer")
                            rechargeBar:setPercentage(hasNum/cfg[#cfg].nums*100)
                            self.proLb:setString(hasNum)
                            
                            self:updateNewTips()

                            if acZqjlGuide:isStep12_5()==true then
                                acZqjlGuide:toNextStep()
                            end
                        end
                    end
                end
                socketHelper:zqjl_newtask(tid, onRequestEnd)
        else
            self:close()
        end
    
    end
    local btnPosX = bkgW*0.5
    local btnItem
    local btnPic1,btnDownPic1 = "newUI_btn4.png", "newUI_btn4.png"
    local btnPic2,btnDownPic2 = "newUI_btn5.png","newUI_btn5.png"

    if canOk then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, getlocal("acZqjl_task_btn1"), 22)
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, getlocal("ac_zjzb_lb8"), 22)
    end
    -- btnItem:setScale(0.7)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, 35))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    backSprite:addChild(btnMenu, 1)
end

function acZqjlTaskPanel:updateUI()
    local acVo = acZqjlVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if self ~= nil and self.tv ~= nil then
            self.allTaskList = acZqjlVoApi:getAllTaskInfo()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

-- 累计充值的进度条
function acZqjlTaskPanel:refreshChargeBar()
    if self.barBg and tolua.cast(self.barBg, "LuaCCScale9Sprite") then
        self.barBg:removeFromParentAndCleanup(true)
        self.barBg = nil
    end
    self.barBg = G_addSp(self.tab2Panel, ccp(self.thisW*0.5,self.thisH-105), "acZqjl_banner.png", {anchorCcp=ccp(0.5,1)})
    local bh=G_getH(self.barBg)

    local vo=acZqjlVoApi:getAcVo()
    local gidx=acZqjlVoApi:getGroup()
    local hasNum=acZqjlVoApi:getPc()
    local cfg=vo.acCfg.progressList[gidx]
    local hasNum=acZqjlVoApi:getPc()

    AddProgramTimer(self.barBg,ccp(self.thisW*0.5, 50),11,12,nil,"acZqjl_taskProBkg.png","acZqjl_taskPro.png",13,1,1)
    local rechargeBar = tolua.cast(self.barBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(hasNum/cfg[#cfg].nums*100)

    local barBkg = self.barBg:getChildByTag(13)
     
    local function showRewardFun(p1, p2, tag)
        -- G_showReward_new(self.layerNum+1, CCSizeMake(540, 500), nil, nil, {}, {cfg[tag].r}, getlocal("award"))
        -- -- G_showReward3(self.layerNum+1,cfg[tag].r)
        local item=FormatItem(cfg[tag].r)[1]
        acZqjlVoApi:showCellInfoPanel(self.layerNum, item.key)
    end
    
    local el = self.thisW/#cfg
    for i=1, #cfg do -- 充值进度
        local bx = (i - 1) * el + el*0.5
        local boxY = 90

        local item=FormatItem(cfg[i].r)[1]
        local btn = G_addSp(self.barBg, ccp(bx, boxY-12), item.pic, {anchorCcp=ccp(0.5, 0), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum=5})

        -- 需要数量
        G_addLb(self.barBg, ccp(bx, boxY), cfg[i].nums, 20, {anchorCcp=ccp(0.5,1), childNum = 6})
    end

    -- 当前充值进度
    G_addSp(self.barBg, ccp(G_getW(self.barBg)*0.5-5, 20), "zqjl_icon_p9999.png", {anchorCcp=ccp(1, 0.5), scale=0.36})
    self.proLb=G_addLb(self.barBg, ccp(G_getW(self.barBg)*0.5-5, 20), hasNum, G_getLS(20,18), {fColor=ccc3(255, 255, 255), anchorCcp=ccp(0, 0.5), childNum = 1})

end




