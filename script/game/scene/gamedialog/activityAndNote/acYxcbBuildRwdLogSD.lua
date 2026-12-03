
-- 活动 元宵城堡 城堡奖励领取详情
acYxcbBuildRwdLogSD=newSmallDialog:new()

function acYxcbBuildRwdLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acYxcb/acYxcbBuildImage")
    return nc
end

function acYxcbBuildRwdLogSD:initOtherParams(params)

    if params and params.buildData then
        self.buildData = params.buildData
    end

end

function acYxcbBuildRwdLogSD:disposeOther()
    base:removeFromNeedRefresh(self)
    G_rp("public/acYxcb/acYxcbBuildImage")
end

function acYxcbBuildRwdLogSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg=nil

    G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-55), "acYxcb_rwdBg4.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=0})

    local pic = "acYxcb_build_"..acYxcbVoApi:getVersion()..".png"
    local iconSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-170), pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local ownBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-270), "acYxcb_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local params = {}
    params.posX = 45
    params.headWidth = 60
    params.posY = G_getH(ownBgSp)/2 + params.headWidth/2
    params.parent = ownBgSp
    params.pic = self.buildData.pic or 211
    params.border = self.buildData.bpic or ""
    params.add = self.buildData.apic or ""
    G_addPhotoCommon(params)

    G_addWrapLb(ownBgSp, ccp(G_getW(ownBgSp)/2,G_getH(ownBgSp)/2), self.buildData.nickname, G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local logData = acYxcbVoApi:getBuildRwdLog(self.buildData.x, self.buildData.y)
    local cellWidth,cellHeight = self.dialogWidth-16, 94
    local cellNum = SizeOfTable(logData)
    local listTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local cellIdx = idx + 1
            local cellData = logData[cellIdx]
            
            if cellData then

                local cellBgSp = nil
                if G_checkIsSameNumber(cellData[1], playerVoApi:getUid()) == true then
                    cellBgSp = G_addSp(cell, ccp(cellWidth/2, cellHeight/2), "acYxcb_rwdCellBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                else
                    cellBgSp = G_addScale9Sp(cell, ccp(cellWidth/2, cellHeight/2), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(514, 88), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                end

                local params = {}
                params.posX = 30
                params.headWidth = 70
                params.posY = G_getH(cellBgSp)/2 + params.headWidth/2
                params.parent = cellBgSp
                params.pic = cellData[3] or 211
                params.border = cellData[4] or ""
                params.add = cellData[5] or ""
                G_addPhotoCommon(params)

                G_addWrapLb(cellBgSp, ccp(120,G_getH(cellBgSp)/2), cellData[2], G_getLS(20,16), 220, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                local rwdBgSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp)-65, G_getH(cellBgSp)/2), "acYxcb_rwdBg3.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

                local rwdItem = FormatItem(cellData[6], nil, true)[1]
                G_addItem(rwdBgSp,self.layerNum,ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)/2), 100, rwdItem, {anchorCcp=ccp(0.5,0.5), touchNum=3, childNum=1, isShowNum=true, isNoBg=true, callFun=checkTvScroll})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,G_getPy(ownBgSp)-G_getH(ownBgSp)/2-25-60),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(8,60)
    listTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(listTv)

    local leftNum = acYxcbVoApi:getCfg("rewardLimit") - cellNum
    G_addWrapLb(self.bgLayer, ccp(20,30), getlocal("acYxcb_buildRwdNum",{leftNum}), G_getLS(20,16), self.dialogWidth/2-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_weakWarningColor})

    self.leftTimeLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-20,30), "", G_getLS(20,16), self.dialogWidth/2-20, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    base:addNeedRefresh(self)
end

function acYxcbBuildRwdLogSD:tick()
    
    if self:checkLayerValid() == false then
        do return end
    end

    if G_isNull(self.leftTimeLb) == false then
        local leftTime = 0
        if self.buildData.det > base.serverTime then -- 建造完成，消失倒计时
            leftTime = self.buildData.det - base.serverTime
        end
        if leftTime > 0 then
            self.leftTimeLb:setString(getlocal("ac_dybjj_lb8",{GetTimeStrForFleetSlot(leftTime)}))
        else
            self.leftTimeLb:setString(getlocal("acYxcb_buildIsOver"))
        end
    end
end



