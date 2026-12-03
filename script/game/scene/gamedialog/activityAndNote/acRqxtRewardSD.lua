-- 入侵系统 奖励预览
acRqxtRewardSD=newSmallDialog:new()

function acRqxtRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.rewardShowTb = {}

	return nc
end

function acRqxtRewardSD:initContent()
    self.num = #acRqxtVoApi:getAcCfg("wallList")+1
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
	self.tv = nil
    
    self.eachLineNum = 4
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb

	self:initRewardInfo()
end

function acRqxtRewardSD:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 125
    local otherH = 60
    
    for i = 1, self.num, 1 do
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

function acRqxtRewardSD:initRewardInfo()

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

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(240, 60, 1, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0, 0),layerNum=self.layerNum,touchNum=6,opacity=0})
    G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0, 1),layerNum=self.layerNum,touchNum=6,opacity=0})

end

function acRqxtRewardSD:getRewardData(groupIndex)
	if self.rewardShowTb[groupIndex] ~= nil then
		do return self.rewardShowTb[groupIndex] end
	end

	local vo = acRqxtVoApi:getAcVo()
	local rewardTb = {}

    if vo == nil or activityVoApi:isStart(vo) == false or acRqxtVoApi == nil then
        do return rewardTb end
    end

	local rewardListCfg
	if groupIndex == 1 then
		rewardListCfg = acRqxtVoApi:getAcCfg("p1")
	else
        rewardListCfg = acRqxtVoApi:getAcCfg("wallList")[groupIndex-1].r
	end

	if rewardListCfg then
		rewardTb = FormatItem(rewardListCfg, nil, true)
	end
	self.rewardShowTb[groupIndex] = rewardTb
	return rewardTb
end

function acRqxtRewardSD:eventHandler(handler,fn,idx,cel)
    local groupInterval = 10
    local iconH = 125
    local strArr = {
        getlocal("ac_rqxt_lb_rTitle1"),
        getlocal("ac_rqxt_lb_rTitle2"),
        getlocal("ac_rqxt_lb_rTitle3"),
        getlocal("ac_rqxt_lb_rTitle4")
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
        for i = 1, self.num, 1 do
            local bkgH = self.bkgHTb[i]
            local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, bgY), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(524, bkgH), {anchorCcp=ccp(0.5, 1), childNum=1})
            local titleBg = G_addSp(rBg, ccp(G_getW(rBg)/2, G_getH(rBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=1})
            -- G_addScale9Sp(rBg, ccp(G_getW(rBg)/2, bkgH), "newUI_titleBkg3.png", CCRect(17, 17, 1, 1), CCSizeMake(G_getW(rBg), 35), {anchorCcp=ccp(0.5, 1), childNum=1})
            G_addLb(titleBg, getCenterPoint(titleBg), strArr[i], G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

            -- 奖励展示
            local showTb = self:getRewardData(i)
            local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
            local midW1=20
            local itemWidth = 100
            local sx = (G_getW(rBg) - (itemWidth*self.eachLineNum) - midW1 * (self.eachLineNum - 1))/2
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