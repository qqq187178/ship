-- 军团宴会 请求、赠送记录
acAllianceDinnerLogSD=newSmallDialog:new()

function acAllianceDinnerLogSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acAllianceDinnerLogSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.logData = acAllianceDinnerVoApi:getGiveOrReceiveLog()

    self.noDataLb = G_addLb(self.bgLayer, getCenterPoint(self.bgLayer), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(false)

    local function refreshFunc()
        self.logData = acAllianceDinnerVoApi:getGiveOrReceiveLog()
        self:initLogInfo()
    end
    acAllianceDinnerVoApi:requestInitData(refreshFunc)
end

function acAllianceDinnerLogSD:initLogInfo()
    if self == nil then
        do return end
    end
    -- 一行描述
    local descLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height-55), getlocal("activity_xinchunhongbao_repordMax",{10}), G_getLS(20,18), {anchorCcp=ccp(0.5, 1), childNum=1, fColor=G_subTitleColor})
    
    if #self.logData <= 0 then
        self.noDataLb:setVisible(true)
    end
    local tvW = self.bgSize.width
    local tvY = 70
    local cellH = 100
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.logData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local bgH = cellH - 5
            local cellBg = G_addScale9Sp(cell, ccp(tvW/2, cellH), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(tvW-20, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})

            local logInfo = self.logData[index + 1]
            local dishId = logInfo[4]
            local nameStr = logInfo[3] -- 对方的名字
            local giveOrReceiveFlag = logInfo[1] -- 1 赠送 2 获得

            local titleBgStr = "ac_ADinner_giveBg.png"
            local titleStr = getlocal("ac_znjy_lb11")
            if giveOrReceiveFlag == 2 then
                titleBgStr = "ac_ADinner_receiveBg.png"
                titleStr = getlocal("ac_znjy_lb10")
            end

            -- 标题
            local titleBgSp = G_addSp(cellBg, ccp(G_getW(cellBg), G_getH(cellBg)-5), titleBgStr, {anchorCcp=ccp(1, 1), childNum=1})
            local titleLb = G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)-10, G_getH(titleBgSp)-15), titleStr, G_getLS(20,16), 180, {anchorCcp=ccp(1, 0.5), lbType="right"})

            -- 玩家名字
            local playerNameLb = G_addLb(cellBg, ccp(110, G_getH(cellBg)/2), nameStr, G_getLS(20,18), {anchorCcp=ccp(0, 0.5), childNum=1})

            -- 料理图标
            local dishBg = G_addSp(cellBg, ccp(50, G_getH(cellBg)/2), "ac_ADinner_dishBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
            dishBg:setScale(90/G_getH(dishBg))

            local dishCfg = acAllianceDinnerVoApi:getDishCfg(dishId)
            local dishInfo = FormatItem(dishCfg.prop)[1]
            local iconSize = 80
            local itemIcon, iconScale = G_getItemIcon(dishInfo,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            itemIcon:setPosition(ccp(dishBg:getPositionX(), dishBg:getPositionY()))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20)
            cellBg:addChild(itemIcon, 2)

            -- 时间
            -- local timeStr = G_getDataTimeStr(logInfo[5])
            -- local timeLb = G_addLb(cellBg, ccp(G_getW(cellBg)-10, titleLb:getPositionY()), timeStr, G_getLS(20,18), {anchorCcp=ccp(1, 0.5), childNum=1, fColor=ccc3(162, 163, 164)})

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, descLb:getPositionY() - G_getH(descLb) - 10 - tvY)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    self.bgLayer:addChild(tv, 1)

    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnClose = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, 45), getlocal("fight_close"), "newUI_btn5.png", "newUI_btn5.png", closeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=5})

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.bgSize.height), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(tvW, G_getH(descLb) + 10 + 55), {anchorCcp=ccp(0, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4})

    local touchBlockBot=G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(tvW, tvY), {anchorCcp=ccp(0, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=4})

end