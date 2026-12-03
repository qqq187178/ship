-- 携友共进 奖励预览
acXygjRewardDisplaySD=newSmallDialog:new()

function acXygjRewardDisplaySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.rewardShowTb = {}

	return nc
end

function acXygjRewardDisplaySD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
	self.tv = nil

    self.eachLineNum = 5
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb

	self:initRewardInfo()
end

function acXygjRewardDisplaySD:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 100
    local otherH = 60
    for i = 1, 2, 1 do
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

function acXygjRewardDisplaySD:initRewardInfo()

    local tvY = 30
    local tvH = self.dialogHeight - 50 - 10 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,2)

end

function acXygjRewardDisplaySD:getRewardData(groupIndex)
	if self.rewardShowTb[groupIndex] ~= nil then
		do return self.rewardShowTb[groupIndex] end
	end

	local rewardListCfg
	if groupIndex == 1 then -- 大奖
		rewardListCfg = acXygjVoApi:getCfg("rp3")
	elseif groupIndex == 2 then -- 小奖
		rewardListCfg = acXygjVoApi:getCfg("pool")
	end

	if rewardListCfg then
		rewardTb = FormatItem(rewardListCfg, nil, true)
	end
	self.rewardShowTb[groupIndex] = rewardTb
	return rewardTb
end

function acXygjRewardDisplaySD:eventHandler(handler,fn,idx,cel)
    local iconH = 100
    local strArr = {
        getlocal("acXygj_rewardTitle1"),
        getlocal("acXygj_rewardTitle2"),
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
        for i = 1, 2, 1 do
            local bkgH = self.bkgHTb[i]
            local bgPic, titleBgPic
            if i == 1 then
                bgPic, titleBgPic = "acXygj_rwdBg2.png", "acXygj_rwdTitle2.png"
            else
                bgPic, titleBgPic = "newUI_bkg9.png", "newUI_titleBkg3.png"
            end
            local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, bgY), bgPic, CCRect(15, 15, 1, 1), CCSizeMake(524, bkgH), {anchorCcp=ccp(0.5, 1), childNum=1})
            local titleBg = G_addSp(rBg, ccp(G_getW(rBg)/2, bkgH), titleBgPic, {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
            G_addLb(titleBg, getCenterPoint(titleBg), strArr[i], G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            -- 奖励展示
            local showTb = self:getRewardData(i)
            local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
            local midW1=20
            local itemWidth = 80
            local sx = 20
            local posY = bkgH - 50 - itemWidth/2

            for j = 1, lineNum, 1 do
                for ii = 1, self.eachLineNum, 1 do
                    local rIndex = (j-1)*self.eachLineNum+ii
                    if showTb[rIndex] then
                        local rewardData = showTb[rIndex]
                        local posX = sx + (ii-1)*(itemWidth + midW1)
                        G_addItem(rBg, self.layerNum, ccp(posX,posY), 85, showTb[rIndex], {touchNum=3,isShowNum=true,anchorCcp=ccp(0,0.5),childNum=1})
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