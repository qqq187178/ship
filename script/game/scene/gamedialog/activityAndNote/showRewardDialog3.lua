-- 奖励预览弹板
showRewardDialog3=newSmallDialog:new()

function showRewardDialog3:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.tvW = 540

	return nc
end

function showRewardDialog3:disposeOther()

end

function showRewardDialog3:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    if params.bottomDeco then
        self.bottomDeco = params.bottomDeco
    end

    if params.closeBtnPic then
        self.closeBtnPic = params.closeBtnPic
    end

    if params.tvW then
        self.tvW = params.tvW
    end
end

function showRewardDialog3:initContent()
    local beginY = self.dialogHeight - 55
    local rCfg = self.dataTb and self.dataTb.rCfg or {}
    self.rInfo = FormatItem(rCfg, nil, true)

    -- 确定按钮
    local function sureFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.dataTb.btnCallFunc then
            self.dataTb.btnCallFunc()
        end

        self:close()
    end
    local btnStr = getlocal("confirm")
    local btnPic = "newUI_btn5.png"
    if self.dataTb.btnStr then
        btnStr = self.dataTb.btnStr
    end
    local btnC, btncMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), btnStr, btnPic, btnPic, sureFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=8})
    if self.dataTb.btnEnabled ~= nil then
        btnC:setEnabled(self.dataTb.btnEnabled)
    end

    -- 上边的一行描述
    if self.dataTb.topDesc then
        local topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, beginY), self.dataTb.topDesc, G_getLS(20,18), self.dialogWidth - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

        beginY = beginY - G_getH(topDescLb) - 5
    end

    -- tv
    self.cellHeight = 128
    local tvX = self.dialogWidth/2-self.tvW/2

    local tvY = btncMenu:getPositionY()+G_getH(btnC)/2+15
    local tvH = beginY - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function showRewardDialog3:eventHandler(handler,fn,idx,cel)
    local iconH = 95

    if fn=="numberOfCellsInTableView" then
        return #self.rInfo
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1

        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(self.tvW/2, self.cellHeight), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.tvW-5, self.cellHeight-5), {anchorCcp=ccp(0.5,1), childNum=1})

        local iconSize = 80
        local iconX = 40
        local iconY = G_getH(cellBg)/2
        -- 道具图标
        local showR = self.rInfo[rIndex]
        local icon,iconScale = G_getItemIcon(showR,iconSize,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(iconX, iconY)
        cellBg:addChild(icon, 1)

        if showR.type=="p" then
            G_showPropDetail2(showR.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
        end

        -- 数量
        local lbX = iconX+iconSize+20
        G_addLb(cellBg, ccp(lbX, iconY-25), getlocal("propInfoNum",{showR.num}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2})
        
        -- 名字
        G_addWrapLb(cellBg, ccp(lbX, iconY+25), showR.name, G_getLS(20,18), G_getW(cellBg)-lbX-10, {anchorCcp=ccp(0, 0.5),lbType="left"})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end