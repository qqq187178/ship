crazytankTaskSD=newSmallDialog:new()

function crazytankTaskSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self
    self.bkg = "crazytank_sdcommonBg.png"
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function crazytankTaskSD:initContent()
    crazytankVoApi:addShowedDialog(self)
    G_ap("public/crazytank/crazytank_battlePassImgs")
    G_ap("public/yellowFlicker", 1)

    -- self.bgLayer:setOpacity(0)
    -- self.titleBg:setOpacity(0)
    -- self.closeBtnItem:setPosition(9999,9999)

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    self.bgWidth = bgWidth
    self.bgHeight = bgHeight

    local bgSprie=self.bgLayer

    self.tabBtnTb = {}
    self.tabBtnLbTb = {}
    self.redPointTipTb = {}
    local function clickTab(tag,obj)
        self:clickTab(tag)

	end
    for i = 1, 2, 1 do
        self.tabBtnTb[i] = G_addBtn(bgSprie, self.layerNum, ccp(255*(i-1)+23,self.bgHeight-60), "", "crazytank_taskTab0.png", "crazytank_taskTab1.png", clickTab, {tag=i,anchorCcp=ccp(0,1),nPic="crazytank_taskTab1.png",isgray=false,scale=1,clickWait=false, fsize=G_getLS(22,16)/1,touchNum=9})
        self.tabBtnLbTb[i] = G_addWrapLb2(self.tabBtnTb[i], getCenterPoint(self.tabBtnTb[i]), getlocal("crazytank_task_title"..i), G_getLS(22, 16), 257, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
        if i == self.tabIdx then
            self.tabBtnTb[i]:setEnabled(false)
            self.tabBtnLbTb[i]:setColor(ccc3(0,0,0))
        else
            self.tabBtnTb[i]:setEnabled(true)
            self.tabBtnLbTb[i]:setColor(G_ColorGray)
        end
        -- 
        self.redPointTipTb[i] = G_addSp3(self.tabBtnTb[i], ccp(G_getW(self.tabBtnTb[i]),45), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
        self.redPointTipTb[i]:setVisible(false)
        self.tabBtnTb[i]:setVisible(false)
        self.tabBtnLbTb[i]:setVisible(false)
    end
    self:initBanner()
    self:refreshTaskList()

    local cellH = 90
    local function getLenFun()
        return #self.taskList
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,15), self.layerNum, CCSizeMake(self.bgWidth,self.bgHeight-250 - 18), callFun, callFun2, cellH, len, {childNum = 2,anchorPoint=ccp(0,0),touchNum=6,getLenFun=getLenFun})


    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 206 then
        crazyTankGuideMgr:setGuideStepField(207, nil)
        crazyTankGuideMgr:toNextStep()
    end
end

function crazytankTaskSD:tvHandler(cell,idx,cellH)
    local taskCfg = self.taskList[idx+1]
    local state,pro,okPro = crazytankVoApi:checkTaskState(self.tabIdx,taskCfg.type)
    local fixPosY = -20
    local cellBg = G_addSp3(cell, ccp(self.bgWidth/2,cellH/2), "crazytank_taskCellBg"..((state == 1) and 1 or 2)..".png", {anchorCcp = Anchor.MiddleCenter, scale = 1})
    G_addLb(cellBg, ccp(60,67+fixPosY), getlocal("crazytank_task_lb1"), G_getLS(20, 16), {anchorCcp = ccp(0.5,0), fColor = G_ColorYellowPro})
    G_addLb(cellBg, ccp(60,63+fixPosY), "+"..taskCfg.point, G_getLS(18, 16), {anchorCcp = ccp(0.5,1), fColor = G_ColorYellowPro})
    -- local taskName=G_getTaskName(taskCfg.type,{taskCfg.value1},nil,nil,"_noPro")
    local taskName=getlocal("ac_kxz_task_" .. taskCfg.type,{[1] = pro,[2] = taskCfg.value1})
    local oknum,limitLb
    if taskCfg.limit then
        -- local maxLimit = math.floor(taskCfg.limit / taskCfg.value1)
        oknum =getlocal("ac_kxz_task_tips",{[1] = okPro,[2] = taskCfg.limit})
        limitLb = G_addLb(cellBg, ccp(G_getW(cellBg)-75, 67+fixPosY + 12), oknum, G_getLS(20, 16), {anchorCcp = ccp(0.5,0), fColor = nil})
    end

    G_addLb(cellBg, ccp(130,67+fixPosY), taskName, G_getLS(20, 16), {anchorCcp = ccp(0,0), fColor = nil})

    AddProgramTimer(cellBg, ccp(250, 48+fixPosY), 11, 22, pro.."/"..taskCfg.value1, "crazytank_newPro1Bg.png", "crazytank_newPro1.png", 33, 310/399,nil,nil,nil,24*0.9)
    taskPro = tolua.cast(cellBg:getChildByTag(11), "CCProgressTimer")
    taskPro:setPercentage(pro/taskCfg.value1*100)
    tolua.cast(taskPro:getChildByTag(22), "CCLabelTTF"):setScaleX(1/(310/399))

    local function gotoFun()
        crazytankVoApi:taskGoto(taskCfg.type, self.layerNum + 1)
    end
    local function getReward()
        -- local function socketCallback(fn, data)
        --     local ret, sData = base:checkServerData(data)
        --     if ret == true then
        --         if sData and sData.data then
        --             crazytankVoApi:updateActiveData(sData.data)
        --             -- if sData.data.reward then
        --             --     FormatItem2(sData.data.reward, true, true)
        --             -- end
        --         end
        --     end
        -- end
        -- socketHelper:crazyTankTask_reward(self.tabIdx,taskCfg.index,socketCallback)
        crazytankVoApi:sockRequest("war.rwdraw", {t=self.tabIdx,s=taskCfg.index}, function (data)
            if data and data.reward then
                FormatItem2(data.reward,false,true)
            end
            self:refresh()
        end)
    end
    local btnPic1,btnPic2 = "crazytank_taskBtn.png","crazytank_taskBtn.png"
    local btnFunc = gotoFun
    local btnEnabled = true
    local btnStr = getlocal("activity_heartOfIron_goto")
    local clickSound = nil --audioCrazypetCfg.cellClick--nil
    if state == 1 then
        btnPic1,btnPic2 = "crazytank_taskBtn.png", "crazytank_taskBtn.png"
        btnFunc = getReward
        btnStr = getlocal("daily_scene_get")
        -- clickSound = audioCrazypetCfg.cellClick
    elseif state == 2 then
        btnEnabled = false
        btnStr = getlocal("activity_hadReward")
    end

    if state ~= 0 then
        local btn = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-75, G_getH(cellBg)/2 - 10), btnStr, btnPic1, btnPic2, btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, clickWait=true,clickSound=clickSound, touchNum=4,scale=1,fsize= G_getLS(20, 16) / 1,enabled=btnEnabled})
    else
        G_addScale9Sp2(cellBg, ccp(G_getW(cellBg)-75, G_getH(cellBg)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(130,45), {anchorCcp = ccp(0.5,0.5),clickWait=true, clickSound=clickSound, opacity = 0, priority = -(self.layerNum-1)*20-4, callFun = gotoFun})
        
        local gotoLb = G_addLb(cellBg, ccp(G_getW(cellBg)-75, G_getH(cellBg)/2), getlocal("activity_heartOfIron_goto")..">>>", G_getLS(20, 16), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorGreen})
        if taskCfg.limit then
            gotoLb:setPositionY(G_getH(cellBg)/2 - 15)
            limitLb:setPositionY(67+fixPosY  - 3)
        end
        local underline = G_addSp3(gotoLb, ccp(G_getW(gotoLb) * 0.5, 0), "croodsline.png", {anchorCcp = Anchor.MiddleCenter, color = G_ColorGreen})
        underline:setScaleX(G_getW(gotoLb) / G_getW(underline))
    end
end

function crazytankTaskSD:refresh()
    self:tabRedPointTipShow()
    self:initBanner()
    self:refreshTaskList()
    if self.tv then
        self.tv:reloadData()
    end
end

function crazytankTaskSD:refreshTaskList()
    local vo = crazytankVoApi:getActiveVo()
    local activeCfg = crazytankVoApi:getActivityCfg()
    self.taskList = {}
    local tempList,temp1,temp2 = {},{},{}
    if self.tabIdx == 1 then
        tempList = activeCfg.dailyrw
    else
        tempList = activeCfg.weeklyrw
    end
    for k, v in pairs(tempList) do
        v.index = k
        local state,pro = crazytankVoApi:checkTaskState(self.tabIdx,v.type)
        if state == 1 then
            table.insert(self.taskList,v)
        elseif state == 0 then
            table.insert(temp1,v)
        elseif state == 2 then
            table.insert(temp2,v)
        end
    end
    for k, v in pairs(temp1) do
        table.insert(self.taskList,v)
    end
    for k, v in pairs(temp2) do
        table.insert(self.taskList,v)
    end
end

function crazytankTaskSD:setNumPicture(num,size)
	local scale = size
	local pictureName = "crazytank_task_num_"
    local numNode = CCNode:create()
    local len = string.len(tostring(num))
    local total = tonumber(num)
    local px = 0
    for i = 1, len do
        local lastNum = math.floor(total / math.pow(10, len - i))
        total = math.floor(total) % math.pow(10, len - i)
        local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
        numspr:setAnchorPoint(ccp(0, 0.5))
        numNode:addChild(numspr)

        if lastNum == 1 then
        	px = px - 2
        end
        numspr:setPositionX(px)
        if lastNum == 1 then
        	px = px + 2
        end        
        px = px + G_getW(numspr) * 0.67
    end 
    numNode:setScale(scale)
    return numNode,px
end

function crazytankTaskSD:initBanner()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,-55)
	self.bgLayer:addChild(self.thisNode,3)

    local vo = crazytankVoApi:getActiveVo()
    local activeCfg = crazytankVoApi:getActivityCfg()
    local banner = G_addSp_noPlist(self.thisNode, "public/crazytank/crazytank_taskBanner"..self.tabIdx..".jpg", ccp(self.bgWidth/2,self.bgHeight), {anchorCcp=ccp(0.5, 1), childNum=2,layerNum=self.layerNum,touchNum=8})
    local scoreBg = G_addSp3(banner, ccp(58,G_getH(banner)/2+22), "crazytank_socreBg.png", {anchorCcp = Anchor.MiddleCenter, scale = 1})
    G_addWrapLb2(scoreBg, ccp(G_getW(scoreBg)/2,-7), getlocal("crazytank_task_lb"..(self.tabIdx + 1)), G_getLS(20, 18), G_getW(scoreBg) - 10, {anchorCcp = ccp(0.5,1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})
    --添加数字图片

    local acvo = crazytankVoApi:getVo()
    local list = crazytankVoApi:getDayList()
    local score = acvo and acvo.active.daily.p[SizeOfTable(list)] or 0
    local numpsr,numWidth = self:setNumPicture(score,0.3)
    numpsr:setAnchorPoint(ccp(0,0))
    scoreBg:addChild(numpsr)
    numpsr:setPosition(ccp(G_getW(scoreBg)/2-numWidth*0.35/2, G_getH(scoreBg)/2))

    local proValue = crazytankVoApi:getTaskPro(self.tabIdx)
    AddProgramTimer(banner, ccp(305, 50), 11, 22, "", "crazytank_newPro1Bg.png", "crazytank_newPro1.png", 33, 520/399)
    taskPro = tolua.cast(banner:getChildByTag(11), "CCProgressTimer")
    taskPro:setPercentage(proValue*100)

    local rewardCfg = (self.tabIdx == 1) and activeCfg.dailyre or activeCfg.weeklre
    local itemPosXTb = {174.95,249.65,324.35,399.05,473.75}
    for k, v in pairs(rewardCfg) do
        G_addSp3(banner, ccp(itemPosXTb[k],70), "crazytank_mark1.png", {anchorCcp = Anchor.MiddleCenter, scale = 1})
        G_addLb(banner, ccp(itemPosXTb[k],30), v.mb, 18, {anchorCcp = ccp(0.5,0.5), fColor = ccc3(255, 255, 255)})
        
        local item = G_addItem(banner, self.layerNum, ccp(itemPosXTb[k],80), 65, crazytankVoApi:FormatItem(v.free)[1], {anchorCcp = ccp(0.5,0),isShowNum=true,touchNum=9,fontSize=18})
        local function getReward()
            -- local function socketCallback(fn, data)
            --     local ret, sData = base:checkServerData(data)
            --     if ret == true then
            --         if sData and sData.data then
            --             if sData.data.crazytank and crazytankVoApi then
            --                 crazytankVoApi:formatData(sData.data.crazytank)
            --             end
            --             crazytankVoApi:updateActiveData(sData.data)
            --             self:initBanner()
            --             if sData and sData.data and sData.data.reward then
            --                 FormatItem2(sData.data.reward,false,true)
            --             end
            --         end
            --     end
            -- end
            -- socketHelper:crazyTankTask_proReward(self.tabIdx,k,socketCallback)

            crazytankVoApi:sockRequest("war.plan", {t=self.tabIdx,s=k}, function (data)
                self:initBanner()
                if data and data.reward then
                    FormatItem2(data.reward,false,true)
                end
            end)
        end
        if crazytankVoApi:checkTaskProReState(self.tabIdx,k) == 1 then
            G_addScale9Sp2(banner, ccp(itemPosXTb[k],80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp = ccp(0.5,0), opacity = 0,clickWait=true, priority = -(self.layerNum-1)*20-10, callFun = getReward})
            G_addRectFlicker2(item, 1.3, 1.3, 1, "y", nil, 10)
        elseif crazytankVoApi:checkTaskProReState(self.tabIdx,k) == 2 then
            G_addScale9Sp2(item, getCenterPoint(item), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp = ccp(0.5,0.5), opacity = 255, priority = -(self.layerNum-1)*20-1, callFun = function ()end})
            G_addSp3(item, getCenterPoint(item), "ctbp_gou.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
        end
    end
    self:tabRedPointTipShow()
end

function crazytankTaskSD:clickTab(idx)
    self.tabIdx = idx
    for i = 1, 2, 1 do
        if i == self.tabIdx then
            self.tabBtnTb[i]:setEnabled(false)
            self.tabBtnLbTb[i]:setColor(ccc3(0,0,0))
        else
            self.tabBtnTb[i]:setEnabled(true)
            self.tabBtnLbTb[i]:setColor(G_ColorGray)
        end
    end
    self:initBanner()
    self:refreshTaskList()
    if self.tv then
        self.tv:reloadData()
    end
end

function crazytankTaskSD:tabRedPointTipShow( )
    local isShow = crazytankVoApi:checkTaskRedPointInPanel(3 - self.tabIdx)
    self.redPointTipTb[self.tabIdx]:setVisible(false)
    self.redPointTipTb[3 - self.tabIdx]:setVisible(isShow)
end

function crazytankTaskSD:disposeOther() 
    crazytankVoApi:removeShowedDialog(self)
    G_rp("public/crazytank/crazytank_battlePassImgs")
    G_rp("public/yellowFlicker", 1)
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources", isneedsync = true})
end