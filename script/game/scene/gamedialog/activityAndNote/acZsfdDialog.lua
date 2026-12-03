-- 赠送福袋
-- create by wangdongqi 2021/06/15
acZsfdDialog = commonDialog:new()

function acZsfdDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.stantSimple = nil -- 刷新table标示
    self.clickSendBtn = nil

    G_ap("public/acZsfd/acZsfd")
    G_ap("public/acZsfd/acZsfd2")
    G_ap("public/acfgtx")
    G_ap("public/acFgtxV2")
    G_ap("public/acZnjy/acZnjy")
    G_ap("public/acTbtzz/acTbdzzImages2")
    G_ap("public/acTbtzz/acTbdzzImages")
    G_ap("public/acTzdhImages")
    G_ap("public/optimizeImage")
    G_ap("public/acXsndV2/acXsndV2")
    return nc
end 

function acZsfdDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zsfd then
            acZsfdVoApi:updateData(sData.data.zsfd)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:zsfd_refresh(realSwitchSubTab)
end

function acZsfdDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acZsfdVoApi:getAcVo()
    local cfg = vo.acCfg
    -- 顶上的banner

    local  bgstr = "public/acZsfd/ac_zsfd_banner".."_"..cfg.version..".jpg"

    if cfg.version == 5 then
        bgstr = "public/acZsfd/ac_zsfd_banner".."_1.jpg"
    end
    local bkg = G_addSp_noPlist(self.bgLayer, bgstr, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, touchNum=6})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- 活动时间下面的背景
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(10, 10, 1, 40),function()end)
    topBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topBg:setAnchorPoint(ccp(0,1))
    topBg:setContentSize(CCSizeMake(bkgW, 60))
    topBg:setPosition(ccp(0, bkgH))
    topBg:setOpacity(0)

    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setColor(ccc3(255, 217, 138))
	acLabel:setPosition(bkgW/2, topBg:getContentSize().height - 5)
    topBg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,0))
    timeLabel:setColor(ccc3(255, 217, 138))
	timeLabel:setPosition(ccp(bkgW/2, 0))
    topBg:addChild(timeLabel)
    
    -- 更多按钮
    local infostr = "ac_zsfd_info"
    if vo and vo.version == 2 then
        infostr = "ac_zsfd_v2_info"
    elseif vo and vo.version == 3 then
        infostr = "ac_zsfd_v3_info"
    elseif vo and vo.version == 4 then
        infostr = "ac_zsfd_v4_info"
    end
    G_addInfoBtn(topBg, self.layerNum, ccp(topBg:getContentSize().width - 30, topBg:getContentSize().height/2), 8, infostr,{touchNum=7, scale=1, paramTb={{},{},{},{vo.acCfg.bagLimit},{vo.acCfg.playerLimit},{GetTimeStrWithMinUnit(vo.acCfg.bagTime)}}})

    bkg:addChild(topBg)
    local fontSize = G_getLS(20, 18)
    --已经赠送的数量
    local lb1str = "ac_zsfd_fdlb1"
    local lb2str = "ac_zsfd_fdlb2"
    if vo and vo.version == 2 then
        lb1str = "ac_zsfd_fdlb1_v2"
        lb2str = "ac_zsfd_fdlb2_v2"
    elseif vo and vo.version == 3 then
        lb1str = "ac_zsfd_fdlb1_v3"
        lb2str = "ac_zsfd_fdlb2_v3"
    elseif vo and vo.version == 4 then
        lb1str = "ac_zsfd_fdlb1_v4"
        lb2str = "ac_zsfd_fdlb2_v4"
    end
    self.areadySendLb = G_addWrapLb(bkg, ccp(20, 50), getlocal(lb2str, {vo.sendNum}), fontSize, bkg:getContentSize().width/ 2 - 120, {anchorCcp=ccp(0, 0.5), lbType="left"})
    if cfg.version == 1 then
        self.areadySendLb:setColor(ccc3(45, 29, 29))
    end
    -- 拥有的可以赠送的数量
    self.haveSendNumLb = G_addWrapLb(bkg, ccp(20, 15), getlocal(lb1str,{vo.fudaiNum}), fontSize, bkg:getContentSize().width/ 2 -120, {anchorCcp=ccp(0, 0.5), lbType="left"})
    local function handsel() -- 赠送福袋按钮点击事件
        local function sendSuccess(channeltype, fudaiId)
            if self then
                self:updateUI()
                local channel = channeltype
                local fudaiKey = fudaiId
                acZsfdVoApi:setFudaiInformation(fudaiKey, 1)
                local function showInfoFun(fn, data)
                    local ret, sData = base:checkServerData(data)

                    if ret == true and sData.data.zsfd then
                        acZsfdVoApi:updateData(sData.data.zsfd)
                    end
                    if self:checkCanRefresh() == true then
                        if self and self.tv then
                            local recordPoint=self.tv:getRecordPoint()
                            self.tv:reloadData()
                            self.tv:recoverToRecordPoint(recordPoint)
                        end
                    end

                    if ret == true and sData.data.fudaiInfo then
                        smallDialog:showLuckyBagDetailDialog(self.layerNum+1,sData.data.fudaiInfo)
                    end
                end
                socketHelper:zsfd_reciveLuckBag(channel, fudaiKey , showInfoFun)
            end
        end

        if self.clickSendBtn ~= nil and self:checkClickEnable() == false then
            if vo and vo.version == 2 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_btn_enableTip_v2", {math.ceil((5000 - (G_getCurDeviceMillTime() -  self.clickSendBtn))/1000)}),30)
            elseif vo and vo.version == 3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_btn_enableTip_v3", {math.ceil((5000 - (G_getCurDeviceMillTime() -  self.clickSendBtn))/1000)}),30)
            elseif vo and vo.version == 4 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_btn_enableTip_v4", {math.ceil((5000 - (G_getCurDeviceMillTime() -  self.clickSendBtn))/1000)}),30)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_btn_enableTip", {math.ceil((5000 - (G_getCurDeviceMillTime() -  self.clickSendBtn))/1000)}),30)
            end
            do return end
        else
            self.clickSendBtn  = G_getCurDeviceMillTime()
        end

        if vo.fudaiNum  > 0 then
            acZsfdVoApi:showSelectRedBagDialog(self.layerNum+1, 3306, sendSuccess)
        else
            if vo and vo.version == 2 then 
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_buzu_v2"),30)
            elseif vo and vo.version == 3 then 
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_buzu_v3"),30)
            elseif vo and vo.version == 4 then 
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_buzu_v4"),30)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_buzu"),30)
            end
            do return end
        end
    end
    self.zsbtn = G_addBtn(bkg, self.layerNum, ccp(bkgW/2, 0), "", "acZnjy_exchangeBtn.png", "acZnjy_exchangeBtn_down.png", handsel, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 15})
    local btnLb = G_addWrapLb(self.zsbtn, ccp(self.zsbtn:getContentSize().width/2, 40), getlocal("activity_zsfd_btn_give"), 22, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    btnLb:setColor(ccc3(45, 29, 29))
    if  vo.version == 2 or vo.version == 3 or vo.version == 4 then 
        self.zsbtn:setPosition( ccp(self.zsbtn:getPositionX()+ 15,self.zsbtn:getPositionY()+ 20))
        self.areadySendLb:setPositionY(60)
        self.haveSendNumLb:setPositionY(40)
        btnLb:setString(getlocal("activity_zsfd_btn_give_v2"))
        if vo.version == 3 then
            btnLb:setString(getlocal("activity_zsfd_btn_give_v3")) 
        elseif vo.version == 4 then
            btnLb:setString(getlocal("activity_zsfd_btn_give_v4")) 
        end
    end

     -- banner上展示的奖励宝箱
     self.tvW = G_VisibleSizeWidth
     self.tvH = bkg:getPositionY()- 20


    local cellH = self.tvH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH-20), callFun, callFun2, cellH, 1)

    -- -- item
    local sy = self.tvH - 280
    if  vo.version == 2 or vo.version == 3 or vo.version == 4 then
        sy = self.tvH - 260
    end
    local len2 = #vo.acCfg.taskList
    local cellH2 = 170
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(self.bgLayer, ccp(0,20), self.layerNum, CCSizeMake(self.tvW, sy), callFun, callFun2, cellH2, len2)
    if  vo.version == 2 or vo.version == 3 or vo.version == 4 then 
        self.tv2:setPositionY(25)
    end
end

function acZsfdDialog:tvHandler(cell,idx,cellH)
    local vo = acZsfdVoApi:getAcVo()
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    bkg1:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg1:setContentSize(CCSizeMake(631, 237))
    bkg1:setOpacity(0)
    bkg1:setAnchorPoint(ccp(0.5,1))
    bkg1:setPosition(G_VisibleSizeWidth*0.5, self.tvH + 20)
    cell:addChild(bkg1, 8)
    local bkg1W=bkg1:getContentSize().width
    local bkg1H=bkg1:getContentSize().height

    -- 进度条
    local rechargeValue = vo.sendNum
    local minGems,maxGems = 0, vo.acCfg.proList[#vo.acCfg.proList].num
    local stageNum = 4
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return vo.acCfg.proList[i].num
    end

    local function getPer()
        local pW = 100/(stageNum -1)
        local per = 0
        for i=2, stageNum do
            local preNum = gerNexNum(i-1)
            local curNum = gerNexNum(i)
            
            if rechargeValue >= curNum then
                per = per + pW
            else
                per = per + (rechargeValue - preNum) / (curNum - preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if rechargeValue >= maxGems then
        percent = 1
    elseif rechargeValue > minGems then
        percent = (rechargeValue - minGems)/(maxGems - minGems)
    end

    local barX,barY = bkg1:getContentSize().width*0.5, bkg1:getContentSize().height*0.5 - 5
    local barScaleX = 1.4
    local barName1 = "ac_tzdh_barBg.png"
    local barName2 = "ac_tzdh_bar.png"
    AddProgramTimer(bkg1,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(bkg1:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    local function showRewardFun(tag)
        if vo and vo.version == 2 then
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.proList[tag].r}, getlocal("activity_zsfd_rewardpag_title_v2"))
        elseif vo and vo.version == 3 then
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.proList[tag].r}, getlocal("activity_zsfd_rewardpag_title_v3"))
        elseif vo and vo.version == 4 then
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.proList[tag].r}, getlocal("activity_zsfd_rewardpag_title_v4"))
        else
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.proList[tag].r}, getlocal("activity_zsfd_rewardpag_title"))
        end
    end

    local function drawFun(tag)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.zsfd then
                acZsfdVoApi:updateData(sData.data.zsfd)
                FormatItem2(sData.data.zsfd.rewards, true, true)
                G_dadian2("ac_zsfd_fudai_"..tag,1)
                self.stantSimple = 1
                self:updateUI()
            end
        end
        socketHelper:zsfd_luckBagReward(tag, realSwitchSubTab)
    end

    for i=1, #vo.acCfg.proList do -- 宝箱展示
        local need = vo.acCfg.proList[i].num
        local bx = 10 + (i - 1) * 160
        local boxY = bkg1H / 2 + 10

        local boxPic="ac_zsfd_fd_normal.png"
        if  vo.version == 2 then 
            boxPic="ac_zsfd_fd_normal_2.png"
        elseif vo.version == 3 then 
            boxPic="ac_zsfd_fd_normal_3.png"
        elseif vo.version == 4 then 
            boxPic="ac_zsfd_fd_normal_4.png"
        end
        if rechargeValue >= need then
            boxPic = "ac_zsfd_fd_light.png"
            if  vo.version == 2 then 
                boxPic="ac_zsfd_fd_light_2.png"
            elseif vo.version == 3 then 
                boxPic="ac_zsfd_fd_light_3.png"
            elseif vo.version == 4 then 
                boxPic="ac_zsfd_fd_light_4.png"
            end
        end
        if vo.proList[i] > 0 then
            boxPic = "ac_zsfd_fd_deep.png"
            if  vo.version == 2 then 
                boxPic="ac_zsfd_fd_deep_2.png"
            elseif vo.version == 3 then 
                boxPic="ac_zsfd_fd_deep_3.png"
            elseif vo.version == 4 then 
                boxPic="ac_zsfd_fd_deep_4.png"
            end
        end

        local btn = nil
        if need > vo.sendNum or vo.proList[i] > 0 then
            btn = G_addBtn(bkg1, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=1, anchorCcp=ccp(0,0.5), tag=i, childNum=5, touchNum=10}) 
        else
            btn = G_addBtn(bkg1, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, drawFun, {scale=1, anchorCcp=ccp(0,0.5), tag=i, childNum=5, touchNum=10})
            G_addOneEff(bkg1, ccp(bx +btn:getContentSize().width/2 , boxY), 10, "ac_zsfd_reward_li_", {startIdx = 1,isOne = false,delay = 0.1, scale = 1, childNum=6,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end

        local needNumLb = G_addLb(bkg1, ccp(bx + 75, boxY - 35), need, 22, {fColor=fColor, anchorCcp=ccp(1,0.5), childNum = 6}) -- 需要数量
        if vo.version == 2 or vo.version == 3 or vo.version == 4 then 
            needNumLb:setColor(ccc3(0, 0, 0))
            needNumLb:setPositionX(needNumLb:getPositionX()+ 35)
            if  vo.version == 4 then
                needNumLb:setPositionX(needNumLb:getPositionX()+ 15)
                needNumLb:setPositionY(needNumLb:getPositionY()- 10)
            end
            btn:setPositionY(btn:getPositionY() + 10)
        end
    end

end

function acZsfdDialog:tvHandler2(cell,idx,cellH)
    local vo = acZsfdVoApi:getAcVo()
    local taskTb = acZsfdVoApi:getTaskInfo()[idx+1]
    local cfg = taskTb.cfg
    local info = taskTb.info
    local taskBgstr = "acTbdzz_v3_cellBkg4.png"
    if  vo.version == 2 or vo.version == 3 then
        taskBgstr = "ac_xsnd_v6_taskBg.png"
    elseif vo.version == 4 then
        taskBgstr = "ac_zsfd_v4_taskBg.png"   
    end
    local bkg = G_addScale9Sp(cell, ccp(self.tvW*0.5, cellH), taskBgstr, CCRect(50, 70, 1, 1), CCSizeMake(self.tvW - 20, 160), {anchorCcp=ccp(0.5,1)} )
    local bkgW = bkg:getContentSize().width
    local bkgH = bkg:getContentSize().height

    -- 任务名下面的背景
    if vo.version == 1 or vo.version == 5 then
        G_addSp(bkg, ccp(5,cellH-15), "ac_tbdzz_tasknameBkg2_v3.png", {anchorCcp=ccp(0,1), layerNum=self.layerNum})
    end
    -- 任务名
    local para1
    if info[1] > cfg.para then
       para1 = cfg.para
    else
        para1 = info[1]
    end

    local taskName = G_getTaskName(cfg.task, {FormatNumber(para1),FormatNumber(cfg.para)}, "")
    local taskNameLb = G_addLb(bkg, ccp(10,cellH-20), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})
    if vo.version == 2 or vo.version == 3 or vo.version == 4 then
        taskNameLb:setPositionY(taskNameLb:getPositionY()+ 8) 
    end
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

    local function drawFun(tag)
        local taskTb = acZsfdVoApi:getTaskInfo()[tag]
        local cfg = taskTb.cfg
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.zsfd then
                acZsfdVoApi:updateData(sData.data.zsfd)
                FormatItem2(sData.data.zsfd.rewards, true, true)
                G_dadian2("ac_zsfd_task_"..cfg.index,1)
                self.stantSimple = 2
                self:updateUI()
            end
        end
        socketHelper:zsfd_luckBagTask(cfg.index, realSwitchSubTab)
    end
    local function goto()
        if cfg.task == "ms" then -- 任意内政官或技能升级一次
            G_goToDialog("ms_minister", self.layerNum+1, true)
        else
            G_goToDialog(cfg.task, self.layerNum+1, true)
        end
    end
    local canDraw = info[1] >= cfg.para and info[2] < 1
    if info[2] > 0 then
        local btn=G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 20), getlocal("activity_zsfd_btn_recived"), "BtnGraySmall.png", "BtnGraySmall_Down.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        btn:setEnabled(false)
    elseif canDraw then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 20), getlocal("activity_zsfd_btn_recive"), "activity_zsfd_btn_recive.png", "activity_zsfd_btn_recivedown.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
    else
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 20), getlocal("activity_zsfd_btn_goto"), "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", goto, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
    end
end

function acZsfdDialog:tick()

end

function acZsfdDialog:updateUI()
    eventDispatcher:dispatchEvent("recharge_zsfdred_refresh")
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.stantSimple ==1 and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        self.stantSimple = 0
    end

    if self.stantSimple == 2 and self.tv2 then

        local recordPoint=self.tv2:getRecordPoint()
        self.tv2:reloadData()
        self.tv2:recoverToRecordPoint(recordPoint)
        self.stantSimple = 0
    end
    local vo = acZsfdVoApi:getAcVo()
    --赠送的数量
    local lb1str = "ac_zsfd_fdlb1"
    local lb2str = "ac_zsfd_fdlb2"
    if vo and vo.version == 2 then
        lb1str = "ac_zsfd_fdlb1_v2"
        lb2str = "ac_zsfd_fdlb2_v2"
    elseif vo and vo.version == 3 then
        lb1str = "ac_zsfd_fdlb1_v3"
        lb2str = "ac_zsfd_fdlb2_v3"
    elseif vo and vo.version == 4 then
        lb1str = "ac_zsfd_fdlb1_v4"
        lb2str = "ac_zsfd_fdlb2_v4"
    end
    self.areadySendLb:setString(getlocal(lb2str, {vo.sendNum}))
    -- 拥有的可以赠送的数量
    self.haveSendNumLb:setString(getlocal(lb1str,{vo.fudaiNum}))

    for i=1, #vo.acCfg.proList do -- 宝箱展示
        local need = vo.acCfg.proList[i].num
        if need == vo.sendNum  and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

end

function acZsfdDialog:checkClickEnable()
    if math.abs(G_getCurDeviceMillTime() -  self.clickSendBtn) <= 5000 then
        return false
    else
        return true
    end
end

function acZsfdDialog:dispose()
    self.layerNum = nil
    self.tv = nil
    self.stantSimple = nil 
    self.areadySendLb = nil 
    self.haveSendNumLb = nil
    self.zsbtn = nil 
    self.clickSendBtn = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acZsfd/acZsfd")
    G_rp("public/acZsfd/acZsfd2")
    G_rp("public/acfgtx")
    G_rp("public/acFgtxV2")
    G_rp("public/acZnjy/acZnjy")
    G_rp("public/acTbtzz/acTbdzzImages2")
    G_rp("public/acTbtzz/acTbdzzImages")
    G_rp("public/acTzdhImages")
    G_rp("public/optimizeImage")
    G_rp("public/acXsndV2/acXsndV2")
end

