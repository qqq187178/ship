-- 间谍属性总览弹板
spyTotalAttSD=newSmallDialog:new()

function spyTotalAttSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

-- 同步其它参数 重写此方法就行
function spyTotalAttSD:initOtherParams(params)

    if params.totalPower then
        self.totalPower = params.totalPower
    else
        self.totalPower = spyVoApi:getTotalStrength()
    end

    if params.attList then
        self.attList = params.attList
    else
        self.attList = spyVoApi:getSysAtt()
    end
end

function spyTotalAttSD:disposeOther()

end

function spyTotalAttSD:initContent()
    self.attFormat = G_formatAttInfo(self.attList,true)
    self.attNum = #self.attFormat
    self.cellHeight = 35
    -- 总强度
    local topLb = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth/2, self.dialogHeight - 55),getlocal("reactor_power", {self.totalPower}),G_getLS(20,16), self.dialogWidth-20, {fColor = G_weakWarningColor,lbType="center",anchorCcp=ccp(0.5, 1)})
    -- 属性信息
    local tvY = 25
    local tvH = G_getPy(topLb) - G_getH(topLb) - 10 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,tvY)
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv,2)
    -- 没有属性的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvH/2 + tvY), getlocal("serverWarLocal_noData"), 20, {anchorCcp=ccp(0.5, 0.5)})
    noDataLb:setVisible(self.attNum <= 0)
end

function spyTotalAttSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.attNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.dialogWidth, self.cellHeight) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1
        local nStr = self.attFormat[cellIdx].nStr
        local vStr = self.attFormat[cellIdx].vStr
        local lbBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), cellIdx%2 == 1 and "newUI_bkg3.png" or "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth - 30, self.cellHeight), {anchorCcp=ccp(0.5, 1)})

        local nLb = G_addLb(lbBg, ccp(50, G_getH(lbBg)/2), nStr, G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
        local vLb = G_addLb(lbBg, ccp(360, G_getPy(nLb)), vStr, G_getLS(20,16), {anchorCcp=ccp(0, 0.5), fColor=G_ColorGreenNew})
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then

    end
end