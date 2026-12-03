-- 联合对抗 奖励展示
acLhkdRewardArrSD=newSmallDialog:new()

function acLhkdRewardArrSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.rewardShowTb = {}

	return nc
end

function acLhkdRewardArrSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
	self.tv = nil
    
    -- 背景图
    if self.dataTb.bgPic and self.dataTb.bgRect then
        G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight), self.dataTb.bgPic, self.dataTb.bgRect, CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp=ccp(0.5, 1), childNum=0})
    end
    -- 关闭按钮
    if self.dataTb.closePic then
        if self.closeBtn then
            self.closeBtn:setVisible(false)
        end
        if self.closeBtnItem then
            self.closeBtnItem:setEnabled(false)
        end
    
        local function close()
            PlayEffect(audioCfg.mouseClick)
            self:closeNew()
        end
    
        local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-15,self.dialogHeight-10), "", "ac_lhdk_closeBtn.png", "ac_lhdk_closeBtn.png", close, {anchorCcp=ccp(1, 1), childNum=2, touchNum=10})
        self.closeBtnItem = btnClose
        self.closeBtn = btnMenu
    end

    if self.dataTb.titleY and self.titleLb then
        self.titleLb:setPosition(self.dialogWidth/2, self.dataTb.titleY)
    end

    self.eachLineNum = 4
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb

	self:initRewardInfo()
end

function acLhkdRewardArrSD:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 125
    local otherH = 60
    for i = 1, 3, 1 do
        local rData = self:getRewardData(i)
        if SizeOfTable(rData) > 0 then
            local lineNum = math.ceil(SizeOfTable(rData)/self.eachLineNum)
            local eachH = lineNum*eachLineH + otherH
            table.insert(bkgHTb, eachH-10)

            cellH = cellH + eachH
        end 
    end
    return cellH, bkgHTb
end

function acLhkdRewardArrSD:initRewardInfo()

    local tvY = 30
    local tvH = self.dialogHeight - 50 - 10 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

end

function acLhkdRewardArrSD:getRewardData(groupIndex)
	if self.rewardShowTb[groupIndex] ~= nil then
		do return self.rewardShowTb[groupIndex] end
	end

	local vo = acLhdkVoApi:getAcVo()
	local rewardTb = {}

    if vo == nil or activityVoApi:isStart(vo) == false or acLhdkVoApi == nil then
        do return rewardTb end
    end

	local rewardListCfg
	if groupIndex == 1 then -- 进球奖励
		rewardListCfg = acLhdkVoApi:getAcCfg("winPool")
	elseif groupIndex == 2 then -- 没进球奖励
		rewardListCfg = acLhdkVoApi:getAcCfg("failPool")
    elseif groupIndex == 3 then -- 助力奖励
		rewardListCfg = acLhdkVoApi:getAcCfg("helpPool")
	end

	if rewardListCfg then
		rewardTb = FormatItem(rewardListCfg, nil, true)
	end
	self.rewardShowTb[groupIndex] = rewardTb
	return rewardTb
end

function acLhkdRewardArrSD:eventHandler(handler,fn,idx,cel)
    local groupInterval = 10
    local iconH = 125
    local strArr = {
        getlocal("ac_lhdk_lbSDTab1"),
        getlocal("ac_lhdk_lbSDTab2"),
        getlocal("ac_lhdk_lbSDTab3")
    }

    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.bgSize.width, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        for i = 1, 3, 1 do
            local bkgH = self.bkgHTb[i]
            local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, bgY), "ac_lhdk_darkBg.png", CCRect(15, 15, 1, 1), CCSizeMake(524, bkgH), {anchorCcp=ccp(0.5, 1), childNum=1})
            local titleBg = G_addScale9Sp(rBg, ccp(G_getW(rBg)/2, bkgH), "ac_lhdk_titleBkg.png", CCRect(17, 17, 1, 1), CCSizeMake(G_getW(rBg), 35), {anchorCcp=ccp(0.5, 1), childNum=1})
            G_addLb(titleBg, getCenterPoint(titleBg), strArr[i], G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            -- 奖励展示
            local showTb = self:getRewardData(i)
            local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
            local midW1=20
            local itemWidth = 100
            local sx = (self.dialogWidth - (itemWidth*self.eachLineNum) - midW1 * (self.eachLineNum - 1))/2
            local posY = bkgH - 50 - itemWidth/2

            for j = 1, lineNum, 1 do
                for ii = 1, self.eachLineNum, 1 do
                    local rIndex = (j-1)*self.eachLineNum+ii
                    if showTb[rIndex] then
                        local rewardData = showTb[rIndex]
                        local posX = sx + (ii-1)*(itemWidth + midW1)
        
                        local icon,iconScale = G_getItemIcon(showTb[rIndex],itemWidth,true,self.layerNum)
                        icon:setTouchPriority(-(self.layerNum-1)*20-4)
                        icon:setAnchorPoint(ccp(0, 0.5))
                        icon:setPosition(posX, posY)
                        rBg:addChild(icon, 1)
        
                        if rewardData.type=="p" then
                            G_showPropDetail2(rewardData.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
                        end
        
                        local numLabel = GetTTFLabel("x"..FormatNumber(rewardData.num), 20/iconScale)
                        numLabel:setAnchorPoint(ccp(1, 0))
                        numLabel:setPosition(icon:getContentSize().width - 10, 5)
                        icon:addChild(numLabel, 1)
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