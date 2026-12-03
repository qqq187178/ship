-- 集结进攻 进攻奖励预览
acJjjgBossInfoDialog=commonDialog:new()

function acJjjgBossInfoDialog:new(bossType, callBack, mLv)
    local nc={
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self

    nc.bossType = bossType or 1
    nc.callback=callBack
    nc.selectLv1 = bossType == 1 and mLv or 1
    nc.selectLv2 = bossType == 2 and mLv or 1

    G_ap("public/acLzjs/acLzjsImages")
   
    return nc
end

function acJjjgBossInfoDialog:resetTab()
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    self.selectedTabIndex = (self.bossType - 1)
    local vo=acJjjgVoApi:getAcVo()

    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1.05
        tabBtnItem:setScale(sc)
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        if vo and vo.version == 3 then
            tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-70
        end
        tabBtnItem:setPosition(xTb[k],tabY)

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end

        local colorCfg = {
            G_tabTitleColorUnselected, G_tabTitleColorSelected
        }
        if vo.version == 3 then
            colorCfg = {
                ccc3(139, 137, 148), G_ColorWhite
            }
        end


        local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        if index == self.selectedTabIndex then
            tabBtnLabel:setColor(colorCfg[2])
        else
            tabBtnLabel:setColor(colorCfg[1])
        end

        index=index+1
    end
end

function acJjjgBossInfoDialog:resetForbidLayer()

end

function acJjjgBossInfoDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)

    self.allTaskCfg = acJjjgVoApi:getAcCfg("taskList")

    self:tabClick(self.bossType - 1)

    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2,0),{anchorCcp=ccp(0.5,0), childNum=0})
end

function acJjjgBossInfoDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
                self.bossType = idx+1
                self:getDataByIdx(idx+1)
            else
                v:setEnabled(true)
            end
        end
    end

    callBack()
end

function acJjjgBossInfoDialog:getDataByIdx(tabType)
    if tabType==nil then
        tabType=1
    end

    -- 顶上的进度展示部分
    self:refreshTopContent()
    -- 下面的奖池展示
    self:refreshBotContent()

end

function acJjjgBossInfoDialog:tick()
    if acJjjgVoApi:acIsStop()==true then
        self:close()
        do return end
    end

end

function acJjjgBossInfoDialog:refreshTopContent()
    if self.topLayer then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end
    self.topLayer = CCLayer:create()
    self.topLayer:setAnchorPoint(ccp(0,0))
    self.topLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topLayer, 1)

    local vo=acJjjgVoApi:getAcVo()
    local topBg = G_addScale9Sp(self.topLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), opacity=0})

    -- banner
    local bannerStr = "public/acJjjg/ac_jjjg_banner"..self.bossType..".jpg"
    local bannerY = G_SH-80
    if vo and vo.version == 3 then
        bannerY = G_SH-70
    end
    local bannerSp = G_addSp_noPlist(topBg, bannerStr, ccp(G_SW/2, bannerY), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp_noPlist(bannerSp, "public/acJjjg/ac_jjjg_bannerDec"..self.bossType..".png", ccp(G_getW(bannerSp), 0), {anchorCcp=ccp(1, 0), childNum=0})    

    if self.bossType == 1 or self.bossType == 2 then
        local descBg = G_addSp(bannerSp, ccp(0, G_getH(bannerSp)-275), "ac_jjjg_barBkg.png", {anchorCcp=ccp(0, 0), childNum=1})
        -- 一行描述
        G_addWrapLb(descBg, ccp(20, G_getH(descBg)/2), getlocal("ac_jjjg_monsterDesc"..self.bossType), G_getLS(20, 18), 360, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=2, fColor=ccc3(230,210,143)})

        -- 怪物等级信息
        local mLv = acJjjgVoApi:getMonsterLvInfo(self.bossType)
        local lvBg = G_addSp(bannerSp, ccp(55, -25), "ac_jjjg_lvBg.png", {anchorCcp=ccp(0.5, 0), childNum=2})
        -- G_addLb(lvBg, ccp(G_getW(lvBg)/2, 68), G_LV()..mLv, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

        -- 当前任务进度
        local tIdx, curSch, needSch = self:getTaskSchByType(self.bossType)
        G_addLb(lvBg, ccp(G_getW(lvBg)/2, 68), getlocal("ac_redbagback_lb3", {FormatNumber(curSch), FormatNumber(needSch)}), G_getLS(18,18), {anchorCcp=ccp(0.5, 0.5)})

        -- 宝箱进度条
        local percent = self:getPercentageValue()
        
        local barX,barY = 335, 40
        local barName1 = "ac_jjjg_barBg.png"
        local barName2 = "ac_jjjg_bar.png"
        AddProgramTimer(bannerSp,ccp(barX,barY),11,12,nil,barName1,barName2,13,1,1)
        local proBar = tolua.cast(bannerSp:getChildByTag(11),"CCProgressTimer")
        proBar:setPercentage(percent)

        -- 宝箱节点
        self:addScheduleBox(proBar)
    else
        -- 一点描述
        local descBg = G_addSp(bannerSp, ccp(0, 0), "ac_jjjg_barBkg.png", {anchorCcp=ccp(0, 0), childNum=1})
        G_addWrapLb(descBg, ccp(20, G_getH(descBg)/2), getlocal("ac_jjjg_monster3Desc"), G_getLS(20, 18), 360, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=2, fColor=ccc3(230,210,143)})
    end
end

-- 奖池展示
function acJjjgBossInfoDialog:refreshBotContent()
    if self.botLayer then
        self.botLayer:removeFromParentAndCleanup(true)
        self.botLayer = nil
    end
    self.botLayer = CCLayer:create()
    self.botLayer:setAnchorPoint(ccp(0,0))
    self.botLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.botLayer, 2)

    local botBg = G_addScale9Sp(self.botLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH-445), {anchorCcp=ccp(0.5, 0), opacity=0})

    local tvBgStr = "ac_jjjg_sdBkg"..self.bossType..".png"
    local bgH1, bgH2 = 280, 280
    local tvH1, tvH2 = 220, 220
    -- 奖池一
    local tv1
    local tvBg1 = G_addScale9Sp(botBg, ccp(G_SW/2, G_getH(botBg)), tvBgStr,CCRect(310, 73, 1, 1), CCSizeMake(G_SW-10, bgH1), {anchorCcp=ccp(0.5, 1)})
    local titleLb1 = G_addLb(tvBg1, ccp(G_getW(tvBg1)/2, bgH1-27), self.bossType == 3 and getlocal("ac_jjjg_monsterR3") or getlocal("ac_jjjg_monsterR1"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

    if self.comboBoxBtn then
        self.comboBoxBtn:dispose()
        self.comboBoxBtn = nil
    end

    -- 下拉框
    if self.bossType == 1 or self.bossType == 2 then -- 等级的下拉列表框
        local mCfg = acJjjgVoApi:getMonsterCfgByType(self.bossType)
        local maxLevel = mCfg.maxLevel
        local nameList, idList = {}, {}
        for i = 1, maxLevel, 1 do
            local nameStr = G_LV()..i
            table.insert(nameList, nameStr)
            table.insert(idList, 1)
        end

        local lvW = 155
        local function selectHandler(selectIdx)
            self["selectLv"..self.bossType] = selectIdx
            if tv1 then
                tv1:reloadData()
            end
        end
        local listParams = {showProNum = 2, pos = {465, bgH1-44}, parent = tvBg1}
        listParams.picName = {"comboBox_blackBg.png", "ac_jjjg_dropDown.png", "ac_jjjg_dropDown.png"}
        self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, self["selectLv"..self.bossType], idList, lvW, nil, nil, 1, listParams)
    else

    end

    local function tvCallBack(...)
        if self.bossType == 1 or self.bossType == 2 then
            return self:eventHandler1(...)
        else
            return self:eventHandler3(...)
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    tv1 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(tvBg1), tvH1),nil)
    tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv1:setPosition(ccp(0,5))
    tvBg1:addChild(tv1, 3)

    -- 奖池二
    local tvBg2 = G_addScale9Sp(botBg, ccp(G_SW/2, tvBg1:getPositionY() - 5 - bgH1), tvBgStr,CCRect(310, 73, 1, 1), CCSizeMake(G_SW-10, bgH2), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=7})
    local vo = acJjjgVoApi:getAcVo()
    local str = getlocal("ac_jjjg_monsterR2")
    if vo.appear > 1 then
        str = getlocal("ac_jjjg_v" .. vo.appear ..  "_monsterR2")
    end
    local titleLb2 = G_addLb(tvBg2, ccp(G_getW(tvBg2)/2, bgH2-27),str , G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local function tvCallBack(...)
        return self:eventHandler2(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local tv2 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(tvBg2), tvH2),nil)
    tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    tv2:setPosition(ccp(0,5))
    tvBg2:addChild(tv2, 3)
end

function acJjjgBossInfoDialog:addScheduleBox(parent)
    local taskList = self.allTaskCfg[self.bossType]
    local tIdx, curSch, needSch = self:getTaskSchByType(self.bossType)
    local len = SizeOfTable(taskList)
    local maxPoint = taskList[len].value
    local awardTbSize = len

    local perW = G_getW(parent)/awardTbSize
    local function boxTouch(object, name, tag)
        local boxIndex = tag - 1000
        local rFlag = acJjjgVoApi:getTaskRFlag(self.bossType, boxIndex)
        local tCfg = taskList[boxIndex]

        local tipStr = ""
        if rFlag == 0 or rFlag == 2 then
            -- 奖励预览
            local function btnCallFunc()

            end
            -- G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), getlocal("confirm"), btnCallFunc,{},{tCfg.r}, getlocal("ac_fhjtb_lb_scheduleRewardTitle"), nil, true)
            local params = {}
            local vo=acJjjgVoApi:getAcVo()
            if vo and vo.appear == 3 then
                params.bkg="panelBgSD_Christmas.png"
                params.bottomDeco="Christmas2023"
                params.closeBtnPic = "btnClose_SD.png"
            end
            G_showReward4(self.layerNum+1, CCSizeMake(540, 560), getlocal("confirm"), btnCallFunc, tCfg.r, getlocal("ac_fhjtb_lb_scheduleRewardTitle"), true, nil, params)

            do return end
        end
        
        -- 领奖
        local function getCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshTopContent()
            end
        end
        acJjjgVoApi:getTaskReward(getCallBack, self.bossType, boxIndex)
    end
    local boxY = G_getH(parent)/2
    for i = 1, awardTbSize, 1 do
        local needSchedule = taskList[i].value -- 目标进度
        local boxX = i * perW
        local rFlag = acJjjgVoApi:getTaskRFlag(self.bossType, i)

        -- 宝箱
        local boxPic = "ac_lzjs_box.png" -- 不能领取的
        if rFlag == 2 then -- 领过的
            boxPic = "ac_lzjs_boxOpend.png"
        end
        
        local boxSp = G_addSp(parent, ccp(boxX, boxY+10), boxPic, {anchorCcp=ccp(0.5, 0.5), childNum=3, tag=1000+i, layerNum=self.layerNum, callFun=boxTouch, touchNum=2})
        boxSp:setScale(70/G_getW(boxSp))
        -- 光效
        local boxEffSp = G_addOneEff(parent, ccp(boxSp:getPositionX(), boxSp:getPositionY()-10), 9, "ac_lzjs_iconEff_v1_",{startIdx=0, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=4, tag=2000+i, scale=0.8})
        G_setBlendFunc(boxEffSp, GL_SRC_ALPHA, GL_ONE)
        boxEffSp:setVisible(rFlag == 1)

        
        local numBg = G_addSp(parent, ccp(boxSp:getPositionX(), boxY-30), "ac_jjjg_lvBg2.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
        local scoreNumLb = G_addLb(numBg, getCenterPoint(numBg), needSchedule, 18, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
end

-- 当前进度百分比
function acJjjgBossInfoDialog:getPercentageValue()
    local taskList = self.allTaskCfg[self.bossType]
    local tIdx, curSch, needSch = self:getTaskSchByType(self.bossType)
    local len = SizeOfTable(taskList)
    local maxPoint = taskList[len].value

	local curPoint= math.min(curSch, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
		return taskList[i1].value
	end

	local function getPer()
		local pW=100/len
		local per=0
		for i=1,len,1 do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if curPoint>=curNum then
				per=per+pW
			else
				per=per+(curPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

-- 当前需要展示的任务进度值以及需求值
function acJjjgBossInfoDialog:getTaskSchByType(mType)
    local curSch = 0 -- 当前任务最大的进度
    local needSch = 0
    local taskData = acJjjgVoApi:getTaskData()
    local tIdx = 1

    -- 当前的任务数据
    if taskData and taskData[mType] then
        local tArr = taskData[mType]
        for k, v in pairs(tArr) do
            if v[1] >= curSch then
                curSch = v[1]
            end
        end

        for k, v in pairs(tArr) do
            local tCfg = self.allTaskCfg[mType][k]

            if tCfg.value >= curSch then
                if k == #tArr then -- 最高的那个进度
                    tIdx = k
                    needSch = tCfg.value
                else
                    if tCfg.value == curSch then -- 刚好达成条件
                    else
                        tIdx = k
                        needSch = tCfg.value
                        do break end
                    end
                end
            end
        end
    end

    return tIdx, curSch, needSch
end

-- 第一栏的奖励数据
function acJjjgBossInfoDialog:getRTop()
    local mCfg = acJjjgVoApi:getMonsterCfgByType(self.bossType)
    local poolCfg = mCfg.pool
    local poolIndex = self["selectLv"..self.bossType] or 1
    local poolKey
    if self.bossType == 3 then
        poolKey="bp1"
    else
        poolKey = mCfg.pool[poolIndex]
    end
    local rCfg = acJjjgVoApi:getAcCfg(poolKey)

    local rTb = {}
    if rCfg then
        rTb = FormatItem(rCfg, nil, true)
    end
    
    return rTb
end

-- 瓜分奖励
function acJjjgBossInfoDialog:getRTop2()
    local mCfg = acJjjgVoApi:getMonsterCfgByType(self.bossType)
    local poolCfg = mCfg.pool
    local poolIndex = self["selectLv"..self.bossType] or 1
    local poolKey = "bossRList"

    local rCfg = acJjjgVoApi:getAcCfg(poolKey)
    return rCfg
end

-- 第二栏的奖励数据
function acJjjgBossInfoDialog:getRBot()
    local mCfg = acJjjgVoApi:getMonsterCfgByType(self.bossType)
    local poolCfg = mCfg.pool
    local poolIndex = self["selectLv"..self.bossType] or 1
    local poolKey
    if self.bossType == 3 then
        poolKey="ap2"
    else
        poolKey="ap1"
    end
    local rCfg = acJjjgVoApi:getAcCfg(poolKey)

    local rTb = {}
    if rCfg then
        rTb = FormatItem(rCfg, nil, true)
    end
    return rTb
end

function acJjjgBossInfoDialog:eventHandler1(handler,fn,idx,cel)
    local cellH=95
    local eachLineNum = 5
    local midW1= 10
    local itemWidth = 80
    if fn=="numberOfCellsInTableView" then
        local rData1 = self:getRTop()
        return math.ceil((#rData1)/eachLineNum) 
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rData1 = self:getRTop()
		local sx=G_getCenterSx(G_SW, itemWidth, eachLineNum, midW1)


		for i = 1, eachLineNum, 1 do
			local itemIndex = idx*eachLineNum+i

            if rData1[itemIndex] then
                local reward = rData1[itemIndex]

				local posX = sx + (i-1)*(itemWidth + midW1) - 10
				local posY = cellH-itemWidth/2

				-- 奖励
				local icon,iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

                if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-6)
				end

                local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
                icon:addChild(numLabel, 1)
            end
        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acJjjgBossInfoDialog:eventHandler2(handler,fn,idx,cel)
    local cellH=95
    local eachLineNum = 5
    local midW1= 10
    local itemWidth = 80
    if fn=="numberOfCellsInTableView" then
        local rData2 = self:getRBot()
        return math.ceil((#rData2)/eachLineNum) 
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rData2 = self:getRBot()
		local sx=G_getCenterSx(G_SW, itemWidth, eachLineNum, midW1)

		for i = 1, eachLineNum, 1 do
			local itemIndex = idx*eachLineNum+i

            if rData2[itemIndex] then
                local reward = rData2[itemIndex]

				local posX = sx + (i-1)*(itemWidth + midW1) - 10
				local posY = cellH-itemWidth/2
                
				-- 奖励
				local icon,iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,true)
                icon:setTouchPriority(-(self.layerNum-1)*20-9)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

                if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-10)
				end

				-- local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20/iconScale)
                -- numLabel:setAnchorPoint(ccp(1, 0))
                -- numLabel:setPosition(G_getW(icon)-5, 5)
				-- icon:addChild(numLabel, 1)
            end
        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acJjjgBossInfoDialog:eventHandler3(handler,fn,idx,cel)
    local cellH=95
    local eachLineNum = 3
    local midW1=120
    local itemWidth = 80
    if fn=="numberOfCellsInTableView" then
        local rData2 = self:getRTop2()
        return math.ceil((#rData2)/eachLineNum) 
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rData2 = self:getRTop2()
		local sx=G_getCenterSx(G_SW-40, itemWidth, eachLineNum, midW1)

		for i = 1, eachLineNum, 1 do
			local itemIndex = idx*eachLineNum+i

            if rData2[itemIndex] then
                local reward = FormatItem(rData2[itemIndex].r)[1]

				local posX = sx + (i-1)*(itemWidth + midW1)-itemWidth/2
				local posY = cellH-itemWidth/2
                
				-- 奖励
				local icon,iconScale = G_getItemIcon(reward,itemWidth,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

                if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-6)
				end

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
				icon:addChild(numLabel, 1)

                -- 奖励份数
                local limitNum = rData2[itemIndex].numLimit
                local rNumLb = G_addLb(cell, ccp(icon:getPositionX()+itemWidth+10, icon:getPositionY()+25), getlocal("ac_jjjg_rNum"), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
                local rNumLb2 = G_addLb(cell, ccp(rNumLb:getPositionX(), icon:getPositionY()-17), limitNum, G_getLS(20,18), {anchorCcp=ccp(0, 0.5), fColor=G_ColorGreenNew})
            end
        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

-- function acJjjgBossInfoDialog:refreshIconTipVisible()

-- end

function acJjjgBossInfoDialog:dispose()
    G_rp("public/acLzjs/acLzjsImages")

    if self.comboBoxBtn then
        self.comboBoxBtn:dispose()
    end

    if self.callback then
        self.callback()
    end

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
