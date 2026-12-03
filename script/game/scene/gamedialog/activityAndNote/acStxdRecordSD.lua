-- 沙滩小店 收入记录弹板
acStxdRecordSD=newSmallDialog:new()

function acStxdRecordSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acStxdRecordSD:initContent()
    self.showTb = {}
    self.otherLog = {}
    self.myLog = {}
    self.cellHight = 60
    self.cellWidth = self.dialogWidth - 15

    if self.dataTb then
        self.otherLog = self.dataTb.otherLog or {} -- 别人来自己店里的
        self.myLog = self.dataTb.selfLog or {} -- 去别人店的
    end
    self.shopPropInfo = acStxdVoApi:getShopPropInfo()
    self.sellPropInfo = acStxdVoApi:getSellPropInfo()

    local tvBgInfo = {{}, {30}}
    for i = 1, 2, 1 do
        local bgY = i == 1 and self.dialogHeight-305 or 30
        local bgH = 254
        local tvBg = G_addScale9Sp(self.bgLayer,ccp(self.dialogWidth/2, bgY),"newUI_bkg20.png",CCRect(14,14,1,1),CCSizeMake(self.cellWidth, bgH),{anchorCcp=ccp(0.5, 0), childNum=1})
        -- 标题
        local bgPic = i == 1 and "newUI_titleBkg4.png" or "newUI_titleBkg5.png"
        local titleStr = getlocal("ac_stxd_sellRecord"..i)
        local titleBg = G_addSp(tvBg, ccp(0, G_getH(tvBg)), bgPic, {anchorCcp=ccp(0, 1)})
        G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), titleStr, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
        -- tv
        local tvY = 10
        local tvH = bgH - G_getH(titleBg) - 10 - tvY
    
        local function callBack(...)
            if i == 1 then
                return self:eventHandler_other(...)
            elseif i == 2 then
                return self:eventHandler_self(...)
            end
        end
        local hd = LuaEventHandler:createHandler(callBack)
        local recordTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_getW(tvBg), tvH), nil)
        recordTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
        recordTv:setAnchorPoint(ccp(0, 0))
        recordTv:setPosition(ccp(0, tvY))
        recordTv:setMaxDisToBottomOrTop(80)
        tvBg:addChild(recordTv, 1)

        local recordNum = SizeOfTable(self.otherLog)
        if i == 2 then
            recordNum = SizeOfTable(self.myLog)
        end
        if (recordNum <= 0) then
            G_addLb(tvBg, ccp(G_getW(tvBg)/2, (G_getH(tvBg)-G_getH(titleBg))/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
        end
    end
end

function acStxdRecordSD:eventHandler_other(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.otherLog
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.cellWidth, self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1
        local name = self.otherLog[rIndex][1]
        local pNum = self.otherLog[rIndex][4]
        local coinNum = self.otherLog[rIndex][2]
        self:initCellContent(cell, name, pNum, coinNum)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then
    end
end

function acStxdRecordSD:eventHandler_self(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.myLog
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.cellWidth, self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1
        local name = self.myLog[rIndex][1]
        local pNum = self.myLog[rIndex][4]
        local coinNum = self.myLog[rIndex][2]
        self:initCellContent(cell, name, pNum, coinNum, true)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acStxdRecordSD:initCellContent(parent, name, pNum, coinNum, isSelf)
    local txtBg = G_addScale9Sp(parent,ccp(self.cellWidth/2, self.cellHight),"newUI_bkg.png",CCRect(0,0,0,0),CCSizeMake(self.cellWidth-15, self.cellHight-5),{anchorCcp=ccp(0.5, 1), childNum=1})
    local pTb = {name, pNum, self.sellPropInfo.name, coinNum, self.shopPropInfo.name}
    local descStr = getlocal("ac_stxd_sellDesc1", pTb)
    if isSelf == true then
        descStr = getlocal("ac_stxd_sellDesc2", pTb)
    end
    G_addWrapLb(txtBg, ccp(15, G_getH(txtBg)/2), descStr, G_getLS(18, 16), G_getW(txtBg)-20, {anchorCcp=ccp(0, 0.5),lbType="left"})
end

function acStxdRecordSD:dispose()
    self.layerNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end