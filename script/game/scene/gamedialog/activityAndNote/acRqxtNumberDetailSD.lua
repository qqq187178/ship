-- 入侵系统 数字
acRqxtNumberDetailSD=newSmallDialog:new()

function acRqxtNumberDetailSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.showTb = {}

	return nc
end

function acRqxtNumberDetailSD:initContent()
    self.num = 2
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    self.eachLineNum = 6
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb

	self:initRewardInfo()
end

function acRqxtNumberDetailSD:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 90
    local otherH = 60
    
    for i = 1, self.num, 1 do
        local rData = self:getNumberData(i)
        local eachH
        if SizeOfTable(rData) > 0 then
            local lineNum = math.ceil(SizeOfTable(rData)/self.eachLineNum)
            eachH = lineNum*eachLineH + otherH
            table.insert(bkgHTb, eachH-10)
        else
            eachH = 120
            table.insert(bkgHTb, eachH-10)
        end 
        cellH = cellH + eachH
    end
    return cellH, bkgHTb
end

function acRqxtNumberDetailSD:initRewardInfo()



    local strArr = {
        {getlocal("ac_rqxt_lb_numTitle1", {SizeOfTable(self:getNumberData(1))}), 20, 320},
        {getlocal("ac_rqxt_lb_numTitle2", {SizeOfTable(self:getNumberData(2))}), 350, 320},
    }

    for i = 1, 2, 1 do
        local rBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, strArr[i][2]), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(524, strArr[i][3]), {anchorCcp=ccp(0.5, 0), childNum=1})
        local titleBg = G_addSp(rBg, ccp(G_getW(rBg)/2, G_getH(rBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=1})
        G_addLb(titleBg, getCenterPoint(titleBg), strArr[i][1], G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

        local tvY = 15
        local tvH = G_getH(rBg) - 45 - tvY
        local function callBack(...)
            if i == 1 then
                return self:eventHandler1(...)
            else
                return self:eventHandler2(...)
            end
            
        end
        local hd1= LuaEventHandler:createHandler(callBack)
        local tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.bgSize.width, tvH),nil)
        tv:setPosition(ccp(0, G_getPy(rBg) + tvY))
        tv:setMaxDisToBottomOrTop(80)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
        self.bgLayer:addChild(tv,2)
    end
end

function acRqxtNumberDetailSD:getNumberData(groupIndex)
	if self.showTb[groupIndex] ~= nil then
		do return self.showTb[groupIndex] end
	end

	local vo = acRqxtVoApi:getAcVo()
	local rewardTb = {}

    if vo == nil or activityVoApi:isStart(vo) == false or acRqxtVoApi == nil then
        do return rewardTb end
    end

    local n_light, n_dark = acRqxtVoApi:getNumInfo()

	if groupIndex == 1 then -- 未注入的
		numTb = n_dark or {}
	else
        numTb = n_light or {}
	end

	self.showTb[groupIndex] = numTb
	return numTb
end

function acRqxtNumberDetailSD:eventHandler1(handler,fn,idx,cel)
    local cellH = self.bkgHTb[1]-50
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.bgSize.width, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconH = 90

        local vo = acRqxtVoApi:getAcVo()

            -- 数字展示
            local showTb = self:getNumberData(1)
            if #showTb > 0 then
                local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
                local midW1=10
                local itemWidth = 78
                local sx = (self.dialogWidth - (itemWidth*self.eachLineNum) - midW1 * (self.eachLineNum - 1))/2 + 39
                local posY = cellH - itemWidth/2

                for j = 1, lineNum, 1 do
                    for ii = 1, self.eachLineNum, 1 do
                        local rIndex = (j-1)*self.eachLineNum+ii
                        if showTb[rIndex] then
                            local number = showTb[rIndex]
                            local needLight = vo.map["n"..number] == 1
                            local posX = sx + (ii-1)*(itemWidth + midW1)
            
                            local bgStr = needLight == true and "ac_rqxt_statue11.png" or "ac_rqxt_statue10.png"
                            local bgSp = G_addSp(cell, ccp(posX, posY), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=2})

                            -- 数字
                            local nNode = CCNode:create()
                            nNode:setAnchorPoint(ccp(0.5, 0.5))
                            nNode:setPosition(ccp(G_getW(bgSp)/2, G_getH(bgSp)/2))
                            local nodeW = 0
                            local nStr = tostring(number)
                            local len = string.len(nStr)
                            for k=1,len do
                                local scaleValue = 1
                                local spPic = needLight == true and "ac_rqxt_num2_" or "ac_rqxt_num1_"
                                local picStr=spPic..string.sub(nStr, k, k)..".png"
                                local sp2=G_addSp(nNode, ccp(nodeW, 1), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
                                nodeW = nodeW+G_getW(sp2)
                            end
                            nNode:setContentSize(CCSizeMake(nodeW, 1))
                            bgSp:addChild(nNode)
                        end
                    end

                    posY = posY - iconH
                end
            else
                G_addWrapLb(cell,ccp(self.dialogWidth/2, cellH/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),self.dialogWidth-20,{anchorCcp=ccp(0.5,0.5),lbType="center"})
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

function acRqxtNumberDetailSD:eventHandler2(handler,fn,idx,cel)
    local cellH = self.bkgHTb[2]-50
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.bgSize.width, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconH = 90

        local vo = acRqxtVoApi:getAcVo()

            -- 数字展示
            local showTb = self:getNumberData(2)
            if #showTb > 0 then
                local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
                local midW1=10
                local itemWidth = 78
                local sx = (self.dialogWidth - (itemWidth*self.eachLineNum) - midW1 * (self.eachLineNum - 1))/2 + 39
                local posY = cellH - itemWidth/2

                for j = 1, lineNum, 1 do
                    for ii = 1, self.eachLineNum, 1 do
                        local rIndex = (j-1)*self.eachLineNum+ii
                        if showTb[rIndex] then
                            local number = showTb[rIndex]
                            local needLight = vo.map["n"..number] == 1
                            local posX = sx + (ii-1)*(itemWidth + midW1)
            
                            local bgStr = needLight == true and "ac_rqxt_statue11.png" or "ac_rqxt_statue10.png"
                            local bgSp = G_addSp(cell, ccp(posX, posY), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=2})

                            -- 数字
                            local nNode = CCNode:create()
                            nNode:setAnchorPoint(ccp(0.5, 0.5))
                            nNode:setPosition(ccp(G_getW(bgSp)/2, G_getH(bgSp)/2))
                            local nodeW = 0
                            local nStr = tostring(number)
                            local len = string.len(nStr)
                            for k=1,len do
                                local scaleValue = 1
                                local spPic = needLight == true and "ac_rqxt_num2_" or "ac_rqxt_num1_"
                                local picStr=spPic..string.sub(nStr, k, k)..".png"
                                local sp2=G_addSp(nNode, ccp(nodeW, 1), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
                                nodeW = nodeW+G_getW(sp2)
                            end
                            nNode:setContentSize(CCSizeMake(nodeW, 1))
                            bgSp:addChild(nNode)
                        end
                    end

                    posY = posY - iconH
                end
            else
                G_addWrapLb(cell,ccp(self.dialogWidth/2, cellH/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),self.dialogWidth-20,{anchorCcp=ccp(0.5,0.5),lbType="center"})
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