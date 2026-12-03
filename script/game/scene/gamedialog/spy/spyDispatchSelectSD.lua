-- 派遣 选择间谍
spyDispatchSelectSD=newSmallDialog:new()

function spyDispatchSelectSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectCellIdx = nil

    G_ap("public/spy/spyRoleImage")
	return nc
end

-- 同步其它参数 重写此方法就行
function spyDispatchSelectSD:initOtherParams(params)
    if params and params.infoIdx then
        self.infoIdx = params.infoIdx
    end
    if params and params.operateCb  then
        self.operateCb = params.operateCb
    end
end

function spyDispatchSelectSD:disposeOther()
    G_rp("public/spy/spyRoleImage")
    self.selectCellIdx = nil
end

function spyDispatchSelectSD:initContent()

    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 120), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-20, self.dialogHeight-65-120), {anchorCcp=ccp(0.5, 0), childNum=1})

    local infoData = spyVoApi:getBoxInfoData(self.infoIdx)
    local infoCfg = spyVoApi:getCfg("box")[infoData[1]]

    self.spyList = spyVoApi:getCanTrainSpyList()
    self.rowNum = 3
    self.tvNum = math.ceil(#self.spyList/self.rowNum)
    local tvY = 0
    local tvH = G_getH(tvBg)
    self.cellWidth = G_getW(tvBg)
    self.cellHeight = 250
    self.cellBgTb = {}
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,tvY)
    self.tv:setMaxDisToBottomOrTop(50)
    tvBg:addChild(self.tv,2)

    -- 没有属性的提示
    local noDataLb = G_addLb(tvBg, ccp(self.dialogWidth/2, tvH/2 + tvY), getlocal("spy_dispatch_prompt1"), G_t4, {anchorCcp=ccp(0.5, 0.5),childNum=2})
    noDataLb:setVisible(self.tvNum <= 0)

    self.selectCellIdx = nil

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.selectCellIdx == nil then
            G_showTipsDialog(getlocal("spy_dispatch_prompt3",{infoCfg.people}))
            do return end
        end
        
        local spys = {}
        local selectSpyIdx = self.spyList[self.selectCellIdx]
        table.insert(spys, selectSpyIdx)

        if infoCfg.power then
            local power = spyVoApi:getSpyStrength(selectSpyIdx)
            if power < infoCfg.power then
                G_showTipsDialog(getlocal("spy_dispatch_prompt4"))
                do return end
            end
        end
        
        local function rCallBack()
            if self.operateCb then
                self.operateCb()
            end
            self:close()
        end
        spyVoApi:spySendSpy(rCallBack, self.infoIdx, spys)
    end
    local btnPic, btnName = "newUI_btn4.png", getlocal("spy_dispatch")
    local btnItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), btnName, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=5})
    btnItem:setPosition(self.dialogWidth/2,55)

    if infoCfg.power then
        G_addWrapLb(self.bgLayer, ccp(G_getPx(btnItem), G_getPy(btnItem)+G_getH(btnItem)/2+5), getlocal("spy_dispatch_prompt2",{infoCfg.power}), G_getLS(20,16), self.dialogWidth-50,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1, fColor=G_weakWarningColor})
    end
end

function spyDispatchSelectSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight) 
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local posXTb = G_getIconSequencePosx(2,(self.cellWidth-20)/self.rowNum,self.cellWidth/2,self.rowNum)

        local function clickCellBg(p1,p2,tag)
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self:refreshSelect(tag)
            end
        end

        for i = 1, self.rowNum, 1 do
            local cellIdx = idx * self.rowNum + i
            local spyIdx = self.spyList[cellIdx]
            if spyIdx then
                local spyCfg = spyVoApi:getSpyCfg(spyIdx)
                local spyInfo = spyVoApi:getSpyInfo(spyIdx)
                if spyInfo then
                    
                    local cellBg = G_addSp(cell, ccp(posXTb[i], self.cellHeight/2), "spy_selectCellBg"..spyCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=100+spyIdx})
                    local touchSp = G_addSp(cellBg, getCenterPoint(cellBg), "spy_selectCellBg"..spyCfg.quality..".png", {layerNum=self.layerNum, touchNum=3, callFun=clickCellBg, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=1000+cellIdx})
                    touchSp:setVisible(false)
                    self.cellBgTb[cellIdx] = cellBg

                    local roleSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2,5), "spy_main_role"..spyCfg.index..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
                    roleSp:setScale(160/G_getH(roleSp))

                    G_addSp(cellBg, ccp(33,200), "spy_quality"..spyCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5, scale=0.4})

                    local lvBg = G_addSp(cellBg, ccp(G_getW(cellBg)/2,15), "spy_selectLvBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})

                    G_addLb(lvBg, ccp(G_getW(lvBg)-10, G_getH(lvBg)/2), getlocal("warAirShip_streng_qd",{spyVoApi:getSpyStrength(spyIdx)}), 20, {anchorCcp=ccp(1,0.5), childNum=1, isBold=true})

                    local selectFlagSp = G_addSp(cellBg, ccp(37,35), "spy_selectFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5, tag=11})
                    selectFlagSp:setVisible(false)

                    local dispatchFlagSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)/2-20), "spy_dispatchFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
                    dispatchFlagSp:setVisible(spyVoApi:checkSpyIsDispatched(spyIdx))
                    G_addWrapLb(dispatchFlagSp, ccp(G_getW(dispatchFlagSp)/2, G_getH(dispatchFlagSp)/2), getlocal("superEquip_battle"), 20, 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                end
            end
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end

function spyDispatchSelectSD:refreshSelect(tag)

    local function refreshStatus(idx,flag)
        local cellBg = self.cellBgTb[idx]
        if G_isNull(cellBg) == false then
            local selectFlagSp = tolua.cast(cellBg:getChildByTag(11),"CCSprite")
            if selectFlagSp then
                selectFlagSp:setVisible(flag)
            end
        end
    end
   
    local cellIdx = tag - 1000
    local spyIdx = self.spyList[cellIdx]
    if spyIdx and spyVoApi:checkSpyIsDispatched(spyIdx) == true then
        do return end
    end

    if self.selectCellIdx ~= cellIdx then
        refreshStatus(self.selectCellIdx,false)
        self.selectCellIdx = cellIdx
        refreshStatus(self.selectCellIdx,true)
    end
end