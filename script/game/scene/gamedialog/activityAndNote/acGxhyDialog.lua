-- 高效还原
acGxhyDialog=commonDialog:new()

function acGxhyDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acGxhyDialog:initTableView()
    local function realSwitchSubTab()
        self:initTitle()
    end
    acGxhyVoApi:requestInitData(realSwitchSubTab) -- 活动数据刷新

    -- AI部队数据初始化
    if AITroopsFleetVoApi:isOpen() == 1 then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)
            end
        end
        socketHelper:aitroop_init(realSwitchSubTab)
    end

end

function acGxhyDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self == nil or self.bgLayer == nil then
        do return end
    end

    local vo=acGxhyVoApi:getAcVo()
    local cfg=vo.acCfg
    local fontSize = G_getLS(20, 16)

    local sy=G_VisibleSizeHeight-80
    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acGxhy/ac_gxhy_bkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=4, childNum=1})
    local bkgW=bkg:getContentSize().width
    self.cellWidth=bkgW
    local bkgH=bkg:getContentSize().height

    -- 刷新时间
    local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy -5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_VisibleSizeWidth - 20 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acGxhyVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    -- 一行描述
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 5), getlocal("ac_aliencampsite_tab2_desc"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    local info2Key = "ac_gxhy_lb4"
    if cfg.taskReset == 0 then
        botDescLb:setString("")
        info2Key = "ac_gxhy_lb5"
    end

    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), 3, "ac_gxhy_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={{}, {getlocal(info2Key)}}})


    self.tvH2 = sy - bkgH - 25 - (G_getH(botDescLb) + 10)

    local cellH = sy - (bkgH * 0.5) - 25 - (G_getH(botDescLb) + 10)
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp((G_VisibleSizeWidth - bkgW)/2, 25), nil, CCSizeMake(bkgW, cellH), callFun, callFun2, cellH, len, {childNum=2})

end

function acGxhyDialog:tvHandler(cell,idx,cellH)
    local proX=self.cellWidth/2 - 288
    local vo = acGxhyVoApi:getAcVo()
    -- 积分lb
    local scoreNum = acGxhyVoApi:getCurScore()
    local todayScoreLb = G_addWrapLb(cell, ccp(proX, cellH - 150), getlocal("ac_gxhy_lb1", {scoreNum}), G_getLS(20,16), 200, {fColor=G_ColorBlue, anchorCcp=ccp(0, 0), lbType="left", childNum=1})
    -- 宝箱进度条
    local proY = cellH - 65
    -- 宝箱
    local boxNum = #vo.acCfg.scoreRewardList
    local canGetBoxNum = acGxhyVoApi:getDailyBoxPro() -- 可领取奖励的宝箱

    local acPoint=acGxhyVoApi:getCurScore() -- 积分
    local maxPoint=vo.acCfg.scoreRewardList[boxNum].score
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return vo.acCfg.scoreRewardList[i].score
    end

    local function getPer()
        local pW=100/boxNum
        local per=0
        for i=1,boxNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if acPoint>=curNum then
                per=per+pW
            else
                per=per+(acPoint-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local per = getPer() 
    -- 进度条
    local loadingBg = CCSprite:createWithSpriteFrameName("ac_hgwj_proBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(proX, proY);
    cell:addChild(loadingBg,1);

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_hgwj_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(per);
    loadingProgress:setPosition(proX, proY);
    cell:addChild(loadingProgress,2)

    -- 显示宝箱中的奖励信息
    local function showRewardFun(tag)
        local canGetBoxReward = acGxhyVoApi:checkCanGetBoxReward(tag) -- 是否能领箱子奖励
        local btnStr = ""
        if tag > canGetBoxNum then -- 不能领的（积分不够）
            btnStr = getlocal("fight_close")
            G_showReward(vo.acCfg.scoreRewardList[tag].reward, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_gxhy_lb2"), getlocal("ac_gxhy_lb3"), btnStr, function()end)
            do return end
        else
            -- 领取宝箱奖励i
            local function drawFun()
                local function requestCallBack()
                    self:updateUI()
                end
                acGxhyVoApi:getBoxReward(tag, requestCallBack)
            end
            
            if canGetBoxReward then -- 没领的
                btnStr = getlocal("daily_scene_get")
                G_showReward(vo.acCfg.scoreRewardList[tag].reward, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_gxhy_lb2"), getlocal("ac_gxhy_lb3"), btnStr, drawFun)
                do return end
            else -- 领过的
                btnStr = getlocal("activity_hadReward")
                G_showReward(vo.acCfg.scoreRewardList[tag].reward, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_gxhy_lb2"), getlocal("ac_gxhy_lb3"), btnStr, function()end)
                do return end
            end
        end
    end

    local proW=loadingBg:getContentSize().width
    for i=1, boxNum do
        local need=vo.acCfg.scoreRewardList[i].score
        local bx=proX+proW/boxNum*(i)
        local fColor=G_ColorBlue
        -- 判断领没领过
        local canGet = acGxhyVoApi:checkCanGetBoxReward(i)

        local boxPic="ac_fgtx_box"..i..".png"
        if i > canGetBoxNum then -- 不能领的
            G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
        else
            if canGet then -- 没领的
                fColor=G_ColorEquipGreen

                local boxSp=LuaCCSprite:createWithSpriteFrameName(boxPic,function()end)
                boxSp:setTouchPriority(-(self.layerNum-1)*20-4)
                boxSp:setPosition(ccp(bx, proY))
                boxSp:setScale(100/150)
                cell:addChild(boxSp,6)
                
                -- 箱子晃来晃去的动画
                local time = 0.1
		        local rotate1=CCRotateTo:create(time, 30)
		        local rotate2=CCRotateTo:create(time, -30)
		        local rotate3=CCRotateTo:create(time, 20)
		        local rotate4=CCRotateTo:create(time, -20)
		        local rotate5=CCRotateTo:create(time, 0)
		        local delay=CCDelayTime:create(1)
		        local acArr=CCArray:create()
		        acArr:addObject(rotate1)
		        acArr:addObject(rotate2)
		        acArr:addObject(rotate3)
		        acArr:addObject(rotate4)
		        acArr:addObject(rotate5)
		        acArr:addObject(delay)
		        local seq=CCSequence:create(acArr)
		        local repeatForever=CCRepeatForever:create(seq)
                boxSp:runAction(repeatForever)
                
                local boxBtn = G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                boxBtn:setOpacity(0)
            else --领过的
                local btn=G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                btn:setEnabled(false)
            end
        end
        G_addWrapLb(cell, ccp(bx, proY-50), need, 22, 100, {fColor=fColor, anchorCcp=ccp(0.5, 0.5), lbType="center",childNum=6})
    end

    local lbPosY = loadingBg:getPositionY() - 90    

    -- 任务TV
    self.allTaskList = acGxhyVoApi:getAllTaskInfo()
    local len2 = #self.allTaskList -- todo
    local cellH2 = 150
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0,0), self.layerNum, CCSizeMake(self.cellWidth, self.tvH2), callFun, callFun2, cellH2, len2)
end

function acGxhyDialog:tvHandler2(cell,idx,cellH)
    local vo=acGxhyVoApi:getAcVo()
    local allCfg=self.allTaskList[idx + 1]
    local cfg=allCfg.cfg
    local info=allCfg.info
    
    local curNum=info[1] or 0 -- 总进度
    local maxNum=cfg.value -- 每次完成任务需要的进度
    local curDNum=info[2] or 0 -- 已经领取的次数
    local maxDNum=cfg.limit -- 完成任务次数的上限
    
    if maxDNum and curDNum>=maxDNum then -- 完成任务次数达到上限
        curNum=maxNum
    else
        curNum = curNum-curDNum*maxNum
        -- curNum = curNum - math.floor(curNum/maxNum) * maxNum
    end

    -- 可以领取奖励的次数
    local taskFinishNum = math.floor((info[1] or 0)/maxNum) -- 任务完成次数
    local canGetNum = taskFinishNum - curDNum -- 可领取奖励的次数
    if cfg.limit then
        canGetNum = math.min(taskFinishNum, cfg.limit) - curDNum
    end

    local bkgPic="ac_jtczyl_cell.png" -- 奖励内容的背景
    local rectSize = CCRect(300,100,1,1)
    local fontSize = G_getLS(20, 16)

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bkgPic, rectSize, function()end)
    backSprie:setContentSize(CCSizeMake(G_SW - 40, cellH - 10))
    backSprie:setPosition(ccp(20, cellH))
    backSprie:setAnchorPoint(ccp(0, 1))
    cell:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(bkgW - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    taskNameLb:setPosition(10, bkgH-5)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    
    backSprie:addChild(taskNameLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    
    local award = FormatItem(cfg.reward, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        backSprie:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum+1,88,0)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = acGxhyVoApi:getTaskAwardState(allCfg.originIndex) -- 0 未完成 1 可领取但是没领取 2 完成了
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 1 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end

    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        if taskStatus == 0 then
            G_goToDialog(cfg.type, self.layerNum + 1, true)
        elseif taskStatus == 1 then
            local function refreshFunc()
                self:updateUI()
            end
            acGxhyVoApi:getTaskReward(allCfg.originIndex, canGetNum, refreshFunc)
        end
    
    end
    local btnPosX = 490
    local btnPosY = 45
    local btnItem
    local btnPic1,btnDownPic1 = "ac_common_btn15.png", "ac_common_btn16.png"
    local btnPic2,btnDownPic2 = "ac_common_btn17.png","ac_common_btn18.png"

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

    local finishStr
    if cfg.limit == nil then
        finishStr=""
    else
        finishStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
    end
    local btnLabel = GetTTFLabel(finishStr, G_getLS(22,18))
    btnLabel:setAnchorPoint(ccp(1, 0))
    btnLabel:setPosition(560, bkgH/2)
    backSprie:addChild(btnLabel, 1)
    
    if taskStatus == 2 then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acGxhyDialog:updateUI()
    local vo = acGxhyVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acGxhyDialog:tick()
    local vo = acGxhyVoApi:getAcVo()
    if acGxhyVoApi:isToday()==false then
        local function realSwitchSubTab()
            self:updateUI()
        end
        acGxhyVoApi:requestInitData(realSwitchSubTab)
    end
end

function acGxhyDialog:dispose()
    self.layerNum = nil
    self.tvH2 = nil
    self.cellWidth = nil
    self.tv2 = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
