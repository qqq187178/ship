-- 活动天外来敌 领奖列表
acTwldCoreRewardSD=newSmallDialog:new()

function acTwldCoreRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acTwldCoreRewardSD:disposeOther()
    base:removeFromNeedRefresh(self)
end

function acTwldCoreRewardSD:initOtherParams(params)
    if params and params.coreData then
        self.coreData = params.coreData
    end
end

function acTwldCoreRewardSD:initContent()

    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), "acTwld_rwdTopBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=0})
    
    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-150), "acTwld_corePic.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=0})

    local rwdNum = 0
    if self.coreData and self.coreData.logList then
        rwdNum = #self.coreData.logList
    end
    
    G_addWrapLb(self.bgLayer, ccp(10, 30), getlocal("ac_twld_coreLeftNum",{acTwldVoApi:getCfg("exploreTime")-rwdNum}), G_getLS(20,16), (self.dialogWidth-40)/2, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_weakWarningColor})
    
    local leftTime = self.coreData.endTime - base.serverTime
    self.timeLeftLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-10, 30), getlocal("ac_twld_coreLeftTime",{GetTimeStrForFleetSlot(leftTime)}), G_getLS(20,16), (self.dialogWidth-40)/2, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center", fColor=ccc3(248,52,48)})

    local myLeftNumBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, -15), "acTwld_rwdTitleBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(myLeftNumBgSp, ccp(G_getW(myLeftNumBgSp)/2,G_getH(myLeftNumBgSp)/2), getlocal("ac_twld_myLeftNum",{acTwldVoApi:getCfg("exploreLimit")-acTwldVoApi:getExploreNum()}), G_getLS(20,16), 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center",})

    local tvY = 60
    local tvH = self.dialogHeight - 50 - 260 - tvY

    self.tData = {}
    if self.coreData and self.coreData.logList then
        for k,v in pairs(self.coreData.logList) do
            if G_checkIsSameNumber(v[1], base.curZoneID) == true and G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
                table.insert(self.tData, v)
            end
        end
        for k,v in pairs(self.coreData.logList) do
            if G_checkIsSameNumber(v[1], base.curZoneID) == true and G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
            else
                table.insert(self.tData, v)
            end
        end
    end
    self.tvNum = #self.tData
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth-20, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(10, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

    base:addNeedRefresh(self)
end

function acTwldCoreRewardSD:eventHandler(handler, fn, idx, cel)
    local cellHeight = 95
    local cellWidth = self.dialogWidth-20
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        
        local cellIdx = idx + 1
        local cellData = self.tData[idx + 1]

        if cellData ~= nil then
            local cellBgSp = nil
            if G_checkIsSameNumber(cellData[1], base.curZoneID) == true and G_checkIsSameNumber(cellData[2], playerVoApi:getUid()) == true then
                cellBgSp = G_addSp(cell, ccp(cellWidth/2, cellHeight/2), "acTwld_rwdCellBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            else
                cellBgSp = G_addScale9Sp(cell, ccp(cellWidth/2, cellHeight/2), "newUI_bkg9.png", CCRect(9, 9, 2, 2), CCSizeMake(514, 88), {anchorCcp=ccp(0.5, 0.5), childNum=1})
            end

            local params = {}
            params.posX = 30
            params.headWidth = 70
            params.posY = cellHeight/2 + params.headWidth/2
            params.parent = cellBgSp
            params.pic = cellData[4] or 211
            params.border = cellData[5] or ""
            params.add = cellData[6] or ""
            G_addPhotoCommon(params)

            G_addWrapLb(cellBgSp, ccp(120,cellHeight/2), cellData[3], G_getLS(20,16), 220, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

            local rwdItem = FormatItem(cellData[7], nil, true)[1]
            G_addItem(cellBgSp,self.layerNum,ccp(cellWidth-75, cellHeight/2), 100, rwdItem, {anchorCcp=ccp(0.5,0.5), touchNum=3, childNum=1, isShowNum=true, isNoBg=true, callFun=checkTvScroll}) 
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acTwldCoreRewardSD:tick()
    if self:checkLayerValid() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if G_isNull(self.timeLeftLb) == false then
        local leftTime = self.coreData.endTime - base.serverTime
        if leftTime < 0 then
            self:close()
        else
            self.timeLeftLb:setString(getlocal("ac_twld_coreLeftTime",{GetTimeStrForFleetSlot(leftTime)}))
        end
    end

end