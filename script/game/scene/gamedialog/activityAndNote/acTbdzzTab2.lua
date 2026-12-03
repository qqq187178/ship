-- 探宝大作战第二页 任务
acTbdzzTab2={}

function acTbdzzTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil

	return nc
end

function acTbdzzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    self:refreshTaskData()
	self:initTitle()
	self:initTableView()

	return self.bgLayer
end

function acTbdzzTab2:initTitle()
    self.tv1addH = 0
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- bottomBg:setAnchorPoint(ccp(0.5, 0))
    -- bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    -- if G_isIphoneX()==true then
    --     bottomBg:setScaleY(2)
    -- elseif G_isIphone5()==true then
    --     bottomBg:setScaleY(1.5)
    -- end
    -- self.bgLayer:addChild(bottomBg, 1)

    local vo=acTbdzzVoApi:getAcVo()
    local cfg=vo.acCfg
    local fontSize = G_getLS(20,18)

	local sy=G_VisibleSizeHeight-155
	-- 顶上的banner	
    local bannerPic = "public/acTbtzz/ac_tbdzzBanner_tab2.jpg"
    if vo.appear and vo.appear == 3 then
        bannerPic = "public/acTbtzz/ac_tbdzzBanner_tab2_v3.jpg"
    end
	local bkg = G_addSp_noPlist(self.bgLayer, bannerPic, ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, childNum=1})
	local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    self.bkgW = bkgW
    -- i
    local infoStr = "ac_tbdzz_tab2_info"
    local bannerDescStr = getlocal("ac_tbdzz_lb2")
    if vo.appear and vo.appear ~= 1 then
        infoStr = "ac_tbdzz_tab2_v"..vo.appear.."_info"
        bannerDescStr = getlocal("ac_tbdzz_lb2_v"..vo.appear)
    end
	G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 25, sy - 5), 3, infoStr, {childNum=5, anchorCcp=ccp(1, 1), paramTb={{},{},{}}})

    -- 活动时间
	local timebg=G_addScale9Sp(bkg, ccp(0, bkg:getContentSize().height), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(bkgW, 60), {anchorCcp=ccp(0,1)} )
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acTbdzzVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
	
	-- banner上的一行描述
	local descBg = G_addScale9Sp(bkg, ccp(0, bkgH-timebg:getContentSize().height), "ac_tbdzz_tab2DescBg.png", CCRect(180,12,1,1), CCSizeMake(bkgW, 25), {anchorCcp=ccp(0,1)} )
    local descLb = G_addWrapLb(descBg, ccp(5, descBg:getContentSize().height/2), bannerDescStr, fontSize, descBg:getContentSize().width - 10, {anchorCcp=ccp(0, 0.5), lbType="center"})
    
    -- 页面底下的一行描述
    local descLb2 = G_addWrapLb(self.bgLayer, ccp(G_VisibleSizeWidth/2, 5), getlocal("ac_hdlz_lb3_v4"), fontSize, descBg:getContentSize().width - 10, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=5})
	-- tv
    if vo.appear and vo.appear == 3 then --针对v3界面进行调整
        timebg:setOpacity(0)
        descBg:setOpacity(0)
        --descLb:setPosition(ccp(G_SW/2-100, descBg:getContentSize().height/2))
        descLb2:setColor(G_subTitleColor)
        self.bkgW = 600
        bkgH = 800
    end
    self.cellH1 = sy - (bkgH * 0.25) - 35
	self.tvH2 = self.cellH1 - 115 -- 任务tv的height
end

function acTbdzzTab2:refreshTaskData()
	self.taskList = acTbdzzVoApi:getTaskInfo()
    self.tvNum = SizeOfTable(self.taskList)
end

function acTbdzzTab2:initTableView()
    local vo=acTbdzzVoApi:getAcVo()
	if self.tv==nil then
		local len=1
		local function callFun(cell,idx,cellH)
			self:tvHandler(cell,idx,cellH)
		end
		local function callFun2(isMoved)
			self.isMoved = isMoved
		end
		--self.tv = G_addTv(self.bgLayer, ccp((G_VisibleSizeWidth - self.bkgW)/2, 35), nil, CCSizeMake(self.bkgW, self.cellH1), callFun, callFun2, self.cellH1, len, {childNum=2})	
        self.tv = G_addTv(self.bgLayer, ccp(5, 35), nil, CCSizeMake(G_SW-10, G_SH), callFun, callFun2, G_SH, len, {childNum=2})	--&&

	else
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
end

function acTbdzzTab2:tvHandler(cell,idx,cellH)
    local vo = acTbdzzVoApi:getAcVo()
    -- 宝箱
    local boxNum = #vo.acCfg.rewardList
    local canGetBoxNum = acTbdzzVoApi:getBoxCanGetNum() -- 可领取奖励的宝箱数量

    -- 显示宝箱中的奖励信息
    local function showRewardFun(tag)
        local canGetBoxReward = acTbdzzVoApi:checkCanGetBoxReward(tag)
        local btnStr = ""
        local need = vo.acCfg.rewardList[tag].needNums
        local boxTitleStr = getlocal("ac_tbdzz_lb3")
        local boxDescStr = getlocal("ac_tbdzz_lb4", {need})
        if vo.appear and vo.appear ~= 1 then
            boxTitleStr = getlocal("ac_tbdzz_lb3_v"..vo.appear)
            boxDescStr = getlocal("ac_tbdzz_lb4_v"..vo.appear, {need})
        end
        if tag > canGetBoxNum then -- 不能领的（积分不够）
            btnStr = getlocal("fight_close")
            G_showReward(vo.acCfg.rewardList[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, boxTitleStr , boxDescStr, btnStr, function()end)
            do return end
        else
            -- 领取宝箱奖励i
            local function drawFun()
                local function requestCallBack()
                    self:refresh()
                end
                acTbdzzVoApi:getBoxReward(tag, requestCallBack)
            end
            
            if canGetBoxReward then -- 没领的
                btnStr = getlocal("daily_scene_get")
                G_showReward(vo.acCfg.rewardList[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, boxTitleStr, boxDescStr, btnStr, drawFun)
                do return end
            else --领过的
                btnStr = getlocal("activity_hadReward")
                G_showReward(vo.acCfg.rewardList[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, boxTitleStr, boxDescStr, btnStr, function()end)
                do return end
            end
        end
    end

    local boxBeginPosX=70
    local boxWidth=115
    local boxPosY=self.cellH1 - 45
    if vo.appear and vo.appear == 3 then
        boxBeginPosX=90
        boxPosY=boxPosY + 55
    end
    for i=1, boxNum do
        local need=vo.acCfg.rewardList[i].needNums
        local bx=boxBeginPosX+boxWidth*(i - 1)
        local fColor=G_ColorBlue
        -- 判断领没领过
        local canGet = acTbdzzVoApi:checkCanGetBoxReward(i)

        -- 箱子图片
        local boxPic="ac_tbdzz_box"..i..".png"
        if i > canGetBoxNum then -- 不能领的
            G_addBtn(cell, self.layerNum, ccp(bx, boxPosY), "", boxPic, boxPic, showRewardFun, {anchorCcp=ccp(0.5, 0.5), tag=i, childNum=5, touchNum=5})
        else
            if canGet then -- 没领的
                fColor=G_ColorEquipGreen                
                G_addBtn(cell, self.layerNum, ccp(bx, boxPosY), "", boxPic, boxPic, showRewardFun, {anchorCcp=ccp(0.5, 0.5), tag=i, childNum=5, touchNum=5})

                local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setPosition(ccp(bx, boxPosY))
                cell:addChild(lightSp, 4)
                lightSp:setScale(0.5)
            
                local acRotate = CCRotateBy:create(1,90)
                local acForever = CCRepeatForever:create(acRotate)
                lightSp:runAction(acForever)
            else --领过的
                local btn=G_addBtn(cell, self.layerNum, ccp(bx, boxPosY), "", boxPic, boxPic, showRewardFun, {anchorCcp=ccp(0.5, 0.5), tag=i, childNum=5, touchNum=5})
                btn:setEnabled(false)
            end
        end
        -- 数字底
        local numbgPic = "ac_tbdzz_numBg.png"
        if vo.appear and vo.appear == 3 then --针对v3界面进行调整
            numbgPic = "ac_tbdzz_numBg_v3.png"
        end
        local numbg = G_addScale9Sp(cell, ccp(bx, boxPosY - 40), numbgPic, CCRect(13,10,1,1), CCSizeMake(80, 30), {anchorCcp=ccp(0.5, 1), childNum=5})
        local curNum = math.min(vo.n, need)
        G_addWrapLb(numbg, ccp(numbg:getContentSize().width/2, numbg:getContentSize().height/2), curNum.."/"..need, 20, 100, {fColor=fColor, anchorCcp=ccp(0.5, 0.5), lbType="center",childNum=6})
    end

    -- 任务
    local len2=self.tvNum
    self.cellH2=140
    self.cellWidth = G_VisibleSizeWidth - 40
    if vo.appear and vo.appear == 3 then
        self.cellWidth = G_VisibleSizeWidth
    end
    self.cellHeight = 140
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    if vo.appear and vo.appear == 3 then
        self.tvH2 = self.cellH1 - 115 + 20
    end
    self.tv2 = G_addTv(cell, ccp(0,0), self.layerNum, CCSizeMake(self.cellWidth, self.tvH2), callFun, callFun2, self.cellH2, len2)
end

-- 任务tv
function acTbdzzTab2:tvHandler2(cell,idx,cellH)
    local vo = acTbdzzVoApi:getAcVo()
    local cellIdx = idx+1
    local cellData = self.taskList[cellIdx]
    local taskCfg = cellData.cfg
    local bkgPicName = "acJnbsd_cellBg"..((taskCfg.type=="gb" or taskCfg.type=="gs") and 2 or 1)..".png"
    
    local backSprie = CCSprite:createWithSpriteFrameName(bkgPicName)
    -- backSprie:setContentSize(CCSizeMake(self.cellWidth-10, self.cellH2-5))
    backSprie:setPosition(ccp(5, self.cellH2-5))
    backSprie:setAnchorPoint(ccp(0, 1))
    cell:addChild(backSprie)
    if vo.appear and vo.appear == 3 then
        G_addScale9Sp(backSprie, ccp(G_SW/2,cellH/2), "acTbdzz_v3_cellBkg4.png", CCRect(40, 70, 10, 10), CCSizeMake(G_SW-20,cellH-10), {anchorCcp=ccp(0.5,0.5)})
    end
    

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    -- 任务名字
    self.taskNameXadd = 0
    self.taskNameYadd = 0
    if vo.appear and vo.appear == 3 then
        backSprie:setOpacity(0)
        G_addSp(backSprie, ccp(15,G_getH(backSprie)-5), "ac_tbdzz_tasknameBkg"..((taskCfg.type=="gb" or taskCfg.type=="gs") and 1 or 2).."_v3.png", {anchorCcp=ccp(0,1)})
        --G_addScale9Sp(cell, ccp(G_SW/2,cellH/2), "acPersonnalCzheckPoint_cellBkg4.png", CCRect(40, 70, 10, 10), CCSizeMake(G_SW-20,cellH-10), {anchorCcp=ccp(0.5,0.5)})
        self.taskNameXadd = 20
        self.taskNameYadd = -5

    end
    local maxNum = taskCfg.value
    local curNum = math.min(maxNum, cellData.info[1])
    local taskName=G_getTaskName(taskCfg.type,{FormatNumber(curNum),FormatNumber(maxNum)})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(self.cellWidth-10, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    taskNameLb:setPosition(5 + self.taskNameXadd, G_getH(backSprie)-5 + self.taskNameYadd)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    backSprie:addChild(taskNameLb, 1)

    local function checkTvScroll()
        if self.tv2:getScrollEnable() == true and self.tv2:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    
    -- 奖励
    local award = FormatItem(taskCfg.r, true, true)[1]
    local icon, iconScale = G_getItemIcon(award, 80, true, self.layerNum, checkTvScroll)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0, 0))
    icon:setPosition(ccp(15, 15))
    backSprie:addChild(icon, 1)
    
    local numLabel = GetTTFLabel("x"..FormatNumber(award.num), 20 / iconScale)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(icon:getContentSize().width - 10, 5)
    icon:addChild(numLabel, 1)

    -- 按钮
    local taskIndex = taskCfg.index

     -- 0 前往 1 可领取但是没领取 2 已领取
    local taskState = acTbdzzVoApi:getTaskAwardState(taskIndex)
    local btnStr = ""
    if taskState == 0 then
        btnStr = getlocal("activity_heartOfIron_goto")
    elseif taskState == 1 then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
    elseif taskState == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        if taskState == 0 then
            -- 前往
            G_goToDialog(taskCfg.type, self.layerNum + 1, true)
        elseif taskState == 1 then
            -- 领任务奖励
            local function callBack()
                self:refresh()
            end
            acTbdzzVoApi:getTaskReward(taskIndex, callBack)
        end
    end
    local btnItem
    if taskState == 0 then
        btnItem = GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn8.png", listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem("ac_common_btn5.png","ac_common_btn6.png","ac_common_btn6.png", listBtnCallback, nil, " ", G_getLS(22,18))
    end

    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(515, 45))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4);
    backSprie:addChild(btnMenu, 3)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(25,20))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnItem:getContentSize().width/2, btnItem:getContentSize().height/2)
    btnItem:addChild(btnLabel, 2)
    
    if taskState == 2 then --已领取
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acTbdzzTab2:tick()

end

function acTbdzzTab2:refresh()
    self:refreshTaskData()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acTbdzzTab2:dispose()
	
    self.tv = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil
end

