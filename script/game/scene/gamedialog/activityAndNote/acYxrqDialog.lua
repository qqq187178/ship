-- 异形入侵
-- create by wangdongqi 2021/07/8
acYxrqDialog = commonDialog:new()

function acYxrqDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    G_ap("public/acYxrq/acYxrq")
    return nc
end 

function acYxrqDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.yxrq then
            acYxrqVoApi:updateData(sData.data.yxrq)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:yxrq_refresh(realSwitchSubTab)
end

function acYxrqDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYxrqVoApi:getAcVo()
    local cfg = vo.acCfg
    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acYxrq/ac_yxrq_banner.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=1, layerNum = self.layerNum, touchNum=4,})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setPosition(bkgW/2, bkgH - 5)
    bkg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,1))
	timeLabel:setPosition(ccp(bkgW/2, bkgH - 30))
    bkg:addChild(timeLabel)
    
    -- 更多按钮
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 30, bkgH - 30), 4, "ac_yxrq_info",{touchNum=7, scale=1})
    
    local fontSize = G_getLS(18, 16)
    -- 活动左侧描述
    local areadySendLb = G_addWrapLb(bkg, ccp(40, 40), getlocal("ac_yxrq_desc"), fontSize, bkg:getContentSize().width - 240, {anchorCcp=ccp(0, 0.5), lbType="left"})
    --底部文本
    local bottomLb = G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, 20), getlocal("ac_yxrq_desc_bottom"), fontSize, G_VisibleSizeWidth, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    -- 添加顶部两个道具
    -- 第一个
    local rd = FormatItem(vo.acCfg.dropList[1].r, nil, true)
    local function checkTvScroll()
        return true
    end
    local icon,iconScale
    icon,iconScale = G_getItemIcon(rd[1],70,true,self.layerNum,checkTvScroll)
    icon:setTouchPriority(-(self.layerNum-1)*20-20)
    icon:setAnchorPoint(ccp(0.5,0))
    icon:setPosition(ccp(bkgW - 150,10))
    bkg:addChild(icon)

    if rd[1].type == "p" then
        G_showPropDetail2(rd[1].key,icon,nil,nil,self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-21)
    end

    -- 第二个

    local lastTime = math.floor((base.serverTime - vo.st) / 86400)
    local rd = FormatItem(vo.acCfg.dropList[2].r, nil, true)
    local function checkTvScroll()
        if lastTime < cfg.dropList[1].days[2] then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yxrq_btn_diaoluo",{cfg.dropList[2].days[1]}),30)
            return false
        end
        return true
    end
    local icon1,iconScale1
    icon1,iconScale1 = G_getItemIcon(rd[2],70,true,self.layerNum,checkTvScroll)
    icon1:setTouchPriority(-(self.layerNum-1)*20-20)
    icon1:setAnchorPoint(ccp(0.5,0))
    icon1:setPosition(ccp(bkgW - 70,10))
    bkg:addChild(icon1)

    if rd[2].type == "p" then
        G_showPropDetail2(rd[2].key,icon1,nil,nil,self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-21)
    end

    if lastTime < cfg.dropList[1].days[2] then 
        icon1:setColor(G_ColorGray)
        G_addSp(icon1, ccp(icon1:getContentSize().width / 2, icon1:getContentSize().height / 2), "ac_yxrq_unlock.png", {anchorCcp=ccp(0.5,0.5), scale=1})
    end





    -- 任务
    local sy = bkg:getPositionY()- 330
    local len = #vo.acCfg.taskList
    local cellH = 140
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,30), self.layerNum, CCSizeMake(640, sy), callFun, callFun2, cellH, len)

end


function acYxrqDialog:tvHandler(cell,idx,cellH)
    local vo = acYxrqVoApi:getAcVo()
    local taskTb = acYxrqVoApi:getTaskInfo()[idx+1]
    local cfg = taskTb.cfg
    local info = taskTb.info
    local bkg = G_addScale9Sp(cell, ccp(640*0.5, cellH), "ac_yxrq_task_bg.png", CCRect(12, 12, 1, 1), CCSizeMake(640 - 20, 135), {anchorCcp=ccp(0.5,1)} )
    local bkgW = bkg:getContentSize().width
    local bkgH = bkg:getContentSize().height

    -- 任务名下面的背景
    G_addSp(bkg, ccp(5,cellH-15), "ac_yxrq_task_titleBg.png", {anchorCcp=ccp(0,1), layerNum=self.layerNum})

    -- 任务名
    local para1
    if info[1] > cfg.para1 then
       para1 = cfg.para1
    else
        para1 = info[1]
    end

    local taskName = G_getTaskName(cfg.task, {FormatNumber(para1),FormatNumber(cfg.para1)}, "")
    G_addLb(bkg, ccp(10,cellH-20), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})

    local rd = FormatItem(cfg.r, nil, true)
    local itemW1 = 70
    local midW1 = 10
    local sx = 60

    for k,v in pairs(rd) do
        local icon,iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),10))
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

    local function drawFun(tag)
        local taskTb = acYxrqVoApi:getTaskInfo()[tag]
        local cfg = taskTb.cfg
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.yxrq then
                acYxrqVoApi:updateData(sData.data.yxrq)
                FormatItem2(sData.data.yxrq.rewards, true, true)
                G_dadian2("ac_yxrq_task_"..cfg.index,1)
                self:updateUI()
            end
        end
        socketHelper:yxrq_Task(cfg.index, realSwitchSubTab)
    end
    local function goto()
        if cfg.task == "ms" then -- 任意内政官或技能升级一次
            G_goToDialog("ms_minister", self.layerNum+1, true)
        else
            G_goToDialog(cfg.task, self.layerNum+1, true)
        end
    end
    local canDraw = info[1] >= cfg.para1 and info[2] < 1
    if info[2] > 0 then
        local btn=G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 25), getlocal("ac_yxrq_btn_recieved"), "ac_yxrq_btn_enable.png", "ac_yxrq_btn_enabledown.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        btn:setEnabled(false)
    elseif canDraw then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 25), getlocal("ac_yxrq_btn_canRecieve"), "ac_yxrq_btn_recive.png", "ac_yxrq_btn_recivedown.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
    else
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 25), getlocal("ac_yxrq_btn_goto"), "ac_yxrq_btn_goto.png", "ac_yxrq_btn_gotodown.png", goto, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
    end
end


function acYxrqDialog:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end


function acYxrqDialog:dispose()
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acYxrq/acYxrq")
end

