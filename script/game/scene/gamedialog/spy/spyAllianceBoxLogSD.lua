-- 情报点 联盟宝箱领取日志
spyAllianceBoxLogSD=newSmallDialog:new()

function spyAllianceBoxLogSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

-- 同步其它参数 重写此方法就行
function spyAllianceBoxLogSD:initOtherParams(params)
    if params and params.logData then
        self.logData = params.logData
    end
end

function spyAllianceBoxLogSD:disposeOther()
end

function spyAllianceBoxLogSD:initContent()

    local boxInfo = self.logData.box

    local nameLb = G_addLb(self.contentBg, ccp(self.conW/2, self.conH-30), getlocal("spy_shareName",{boxInfo[3][1]}), 20, {anchorCcp=ccp(0.5,1), childNum=1, isBold=true})
    local iconSp = G_addSp(self.contentBg, ccp(self.conW/2, G_getPy(nameLb)-G_getH(nameLb)-10), "other_pIcon_spy_box.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    local leftNumLb = G_addLb(self.contentBg, ccp(self.conW/2, G_getPy(iconSp)-G_getH(iconSp)-10), getlocal("ac_syzs_lb13",{spyVoApi:getCfg("unionnum")-boxInfo[4]}), 20, {anchorCcp=ccp(0.5,1), childNum=1})
    self.leftTimeLb = G_addLb(self.contentBg, ccp(self.conW/2, G_getPy(leftNumLb)-G_getH(leftNumLb)-10), getlocal("ac_ryml_lb7",{GetTimeStrForFleetSlot(boxInfo[5]-base.serverTime)}), 20, {anchorCcp=ccp(0.5,1), childNum=1})

    self.tvNum = 0
    if self.logData.rlog then
        self.tvNum = SizeOfTable(self.logData.rlog)
    end
    local tvY = 10
    local tvH = G_getPy(self.leftTimeLb)-G_getH(self.leftTimeLb)-20-tvY
    self.cellWidth = self.conW
    self.cellHeight = 100
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,tvY)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv,1)

    -- 没有属性的提示
    local noDataLb = G_addLb(self.contentBg, ccp(self.conW/2, tvH/2 + tvY), getlocal("platWar_noRecord"), G_t4, {anchorCcp=ccp(0.5, 0.5),childNum=2})
    noDataLb:setVisible(self.tvNum <= 0)
end

function spyAllianceBoxLogSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight) 
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.logData.rlog[cellIdx]
        if cellData then
            local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.cellWidth,self.cellHeight-8), {anchorCcp=ccp(0.5,0.5), childNum=1})
            local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)

            local params = {}
            params.posX = 10
            params.headWidth = 70
            params.posY = bgHeight - 11
            params.parent = cellBg
            params.pic = cellData[3]
            params.border = cellData[4] or ""
            params.add = cellData[5] or ""
            G_addPhotoCommon(params)

            G_addWrapLb(cellBg, ccp(110,bgHeight/2), cellData[2], G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

            local rwdItem = FormatItem(cellData[6],nil,true)[1]
            G_addItem(cellBg, self.layerNum, ccp(415,bgHeight/2), 70, rwdItem, {anchorCcp=ccp(0.5,0.5),touchNum=3,showFdj=true})

            G_addLb(cellBg, ccp(465,bgHeight/2), "x"..rwdItem.num, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end

function spyAllianceBoxLogSD:tick()
    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    if self.pauseTick == true then
        do return end
    end
    if G_isNull(self.leftTimeLb) == false then
        local leftTime = self.logData.box[5] - base.serverTime
        if leftTime > 0 then
            self.leftTimeLb:setString(getlocal("ac_ryml_lb7",{GetTimeStrForFleetSlot(leftTime)}))
        else
            self.leftTimeLb:setString(getlocal("serverSeaWarTeam_buffEnd"))
            self.leftTimeLb:setColor(G_ColorRedFlower)
        end
    end
end