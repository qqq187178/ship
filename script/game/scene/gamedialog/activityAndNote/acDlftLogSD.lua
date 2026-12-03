-- 点亮飞艇活动 抽奖Log展示弹板
acDlftLogSD=newSmallDialog:new()

function acDlftLogSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acDlftLogSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.logData = acDlftVoApi:getRewardLog()

    self.noDataLb = G_addLb(self.bgLayer, getCenterPoint(self.bgLayer), getlocal("ac_dlft_lb_noLog"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(false)

    self:initLogInfo(self.logData)
end

function acDlftLogSD:initLogInfo()
    -- 一行描述
    local descLb = G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, 20), getlocal("activity_xinchunhongbao_repordMax",{10}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0), childNum=1})
    
    if #self.logData <= 0 then
        self.noDataLb:setVisible(true)
    end
    local tvW = self.bgSize.width
    local tvY = descLb:getPositionY() + G_getH(descLb) + 5
    local cellH = 135
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.logData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local bgH = cellH - 5
            local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg3.png",CCRect(14,14,1,1),function()end)
            cellBg:setContentSize(CCSizeMake(tvW - 10, bgH))
            cellBg:setAnchorPoint(ccp(0.5, 1))
            cellBg:setPosition(tvW/2,cellH)
            cell:addChild(cellBg)

            local logInfo = self.logData[index + 1]
            -- 标题
            local titleStr = getlocal("ac_dlft_lb_rewardLogTitle", {1})
            local titleLb = G_addLb(cellBg, ccp(15, bgH - 15), titleStr, G_getLS(20,18), {anchorCcp=ccp(0, 0.5), childNum=1})
            
            -- 时间
            local timeStr = G_getDataTimeStr(logInfo[2])
            local timeLb = G_addLb(cellBg, ccp(G_getW(cellBg)-10, titleLb:getPositionY()), timeStr, G_getLS(20,18), {anchorCcp=ccp(1, 0.5), childNum=1, fColor=ccc3(162, 163, 164)})
            
            -- 奖励图标
            local beginX = 10
            local posY = 50
            local rdTb = FormatItem(logInfo[1])
            local iconSize = 80
            for k,v in pairs(rdTb) do
                local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
                itemIcon:setAnchorPoint(ccp(0, 0.5))
                itemIcon:setPosition(ccp(beginX, posY))
                cellBg:addChild(itemIcon, 1)

                local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(itemIcon:getContentSize().width-5,5)
                itemIcon:addChild(numLb)

                beginX=beginX+iconSize+5
            end
            

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, self.bgSize.height - tvY - 55)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    self.tv = tv
    self.bgLayer:addChild(tv, 1)

end
