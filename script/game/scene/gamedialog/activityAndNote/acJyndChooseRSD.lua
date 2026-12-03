-- 吉运扭蛋 选择奖励的弹板
acJyndChooseRSD=newSmallDialog:new()

function acJyndChooseRSD:new(confirmFun)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.confirmCallBack = confirmFun
    nc.rewardShowTb = {}

	return nc
end

function acJyndChooseRSD:initContent()
    self.selectRTb = {} -- 已经选择的奖励信息 {"idx1"=1, "idx2"=2}

    -- banner
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acJynd/ac_jynd_bkg2.png", ccp(self.dialogWidth/2, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 需要选择奖励的位置
    local posRewardInfo, emptyPosNum, needChoosePos = acJyndVoApi:getPosRewardInfo()
    self.needChoosePos = needChoosePos

    for k, v in pairs(self.needChoosePos) do
        local rIndex = acJyndVoApi:getSelR(v)
        if rIndex then
            self.selectRTb["idx"..v] = rIndex
        else
            self.selectRTb["idx"..v] = nil
        end
    end

    -- tv
    self.eachLineNum = 4
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb

	self:initRewardInfo()

    -- 确认选择按钮
    local function btnTouch(tag, object)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasEmpty = false
        if #self.needChoosePos > 0 then
            for k, v in pairs (self.needChoosePos) do
                if self.selectRTb["idx"..v] == nil then
                    hasEmpty = true
                    do break end
                end
            end
        end
        if hasEmpty == true then
            G_showTipsDialog(getlocal("ac_concharge_lab4"))
            do return end
        end

        if self.confirmCallBack then
            self.confirmCallBack(self.selectRTb)
            self:close()
        end
    end

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 20), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", btnTouch, {anchorCcp=ccp(0.5, 0), touchNum=4})
end

function acJyndChooseRSD:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 95
    local otherH = 60
    for i = 1, #self.needChoosePos, 1 do
        local rData = self:getRewardData(self.needChoosePos[i])
        if SizeOfTable(rData) > 0 then
            local lineNum = math.ceil(SizeOfTable(rData)/self.eachLineNum)
            local eachH = lineNum*eachLineH + otherH
            table.insert(bkgHTb, eachH-10)

            cellH = cellH + eachH
        end 
    end
    return cellH, bkgHTb
end

function acJyndChooseRSD:initRewardInfo()
    local tvY = 75
    local tvH = self.dialogHeight - 200 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv1,2)

    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(15, 15, 1, 1), CCSizeMake(524, tvH), {anchorCcp=ccp(0.5, 1), childNum=1})
end

function acJyndChooseRSD:getRewardData(posIndex)
	if self.rewardShowTb[posIndex] ~= nil then
		do return self.rewardShowTb[posIndex] end
	end

	local rewardTb = {}
    local posCfg = acJyndVoApi:getPosCfg(posIndex)

	local rewardListCfg = posCfg.r
	if rewardListCfg then
		rewardTb = FormatItem(rewardListCfg, nil, true)
	end
	self.rewardShowTb[posIndex] = rewardTb
	return rewardTb
end

function acJyndChooseRSD:eventHandler(handler,fn,idx,cel)
    local groupInterval = 10
    local iconH = 95
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        for i = 1, #self.needChoosePos, 1 do
            local posIdx = self.needChoosePos[i]
            local bkgH = self.bkgHTb[i]
            local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, bgY), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(524, bkgH), {anchorCcp=ccp(0.5, 1), childNum=1})
            -- 标题
            local titleBg = G_addSp(rBg, ccp(G_getW(rBg)/2, bkgH), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=1})
            local titleStr = getlocal("ac_jynd_lbTitleBubble", {posIdx})
            G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            -- 奖励展示
            local showTb = self:getRewardData(posIdx)
            local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
            local midW1=40
            local itemWidth = 80
            local sx = (self.dialogWidth - (itemWidth*self.eachLineNum) - midW1 * (self.eachLineNum - 1))/2
            local posY = bkgH - 45 - itemWidth/2

            -- 选中的是哪个奖励
            local chooseIdx = self.selectRTb["idx"..posIdx]

            local function showInfo(a, b, tag)
                if tag == chooseIdx then -- 取消选中
                    self.selectRTb["idx"..posIdx] = nil
                else 
                    self.selectRTb["idx"..posIdx] = tag
                end
                local recordPoint = self.tv1:getRecordPoint()
                self.tv1:reloadData()
                self.tv1:recoverToRecordPoint(recordPoint)
            end

            for j = 1, lineNum, 1 do
                for ii = 1, self.eachLineNum, 1 do
                    local rIndex = (j-1)*self.eachLineNum+ii
                    if showTb[rIndex] then
                        local rewardData = showTb[rIndex]
                        local posX = sx + (ii-1)*(itemWidth + midW1)
        
                        local icon,iconScale = G_getItemIcon(rewardData,itemWidth,true,self.layerNum)
                        icon:setTouchPriority(-(self.layerNum-1)*20-4)
                        icon:setAnchorPoint(ccp(0, 0.5))
                        icon:setPosition(posX, posY)
                        rBg:addChild(icon, 1)
        
                        if rewardData.type=="p" then
                            G_showPropDetail2(rewardData.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
                        end
        
                        local numLabel = GetTTFLabel("x"..FormatNumber(rewardData.num), 20/iconScale)
                        numLabel:setAnchorPoint(ccp(1, 0))
                        numLabel:setPosition(posX+itemWidth - 5, posY - itemWidth/2 + 5)
                        rBg:addChild(numLabel, 2)

                        -- 选择框
                        local touchSp = G_addScale9Sp(cell, ccp(posX+itemWidth+15, posY+itemWidth/2+15), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50, 50), {anchorCcp=ccp(1, 1), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rewardData.index, touchNum=7, childNum=3})
                        G_addSp(touchSp, getCenterPoint(touchSp), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), scale=0.8})
                        if chooseIdx == rewardData.index then -- 选中的
                            G_addSp(touchSp, getCenterPoint(touchSp), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), scale=0.8})            
                        end
                    end
                end

                posY = posY - iconH
            end
            bgY = bgY - bkgH - 10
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

function acJyndChooseRSD:dispose()
    G_rj("public/acJynd/ac_jynd_bkg2.png")
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end