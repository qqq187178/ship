-- 银龙部队 被分享的列表
acYlbdBossListSD=newSmallDialog:new()

function acYlbdBossListSD:new(closeSDFunc)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tvW = 540
    nc.bossList = acYlbdVoApi:filterInviteList(true)
    nc.oldTs = 0 -- 最早要消失的一条数据
    nc.closeSDFunc = closeSDFunc

	return nc
end

function acYlbdBossListSD:disposeOther()
    if self.closeSDFunc then
        self.closeSDFunc()
    end
end

function acYlbdBossListSD:initContent()
    if #self.bossList > 0 then
        local firstBoss = self.bossList[1] -- 最新的小怪
        if firstBoss and firstBoss[5] and firstBoss[5] > base.serverTime then
            acYlbdVoApi:setLastShareTs(firstBoss[5])
        end
    end
    -- tv
    self.cellHeight = 130

    local tvY = 25
    local tvX = self.dialogWidth/2-self.tvW/2
    
    local tvH = self.dialogHeight - 55 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    -- 没数据的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    noDataLb:setVisible(SizeOfTable(self.bossList) <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acYlbdBossListSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.bossList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local bInfo = self.bossList[cellIdx]

        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(self.tvW-15, self.cellHeight-5), {anchorCcp=ccp(0.5,1),childNum=1})
    
        local btnX = G_getLS(G_getW(cellBg)-67, G_getW(cellBg)-90)
        -- 坐标
        local posStr = getlocal("worldRebel_position").." "..getlocal("city_info_coordinate_style",{bInfo[6][1], bInfo[6][2]})
        local posLb = G_addLb(cellBg, ccp(btnX, G_getH(cellBg)-30), posStr, G_getLS(18, 16), {anchorCcp=ccp(0.5, 0), childNum=3})
        
        -- 逃走时间
        local escapeTS = bInfo[5]
        self["leftTimeLb"..cellIdx] = G_addWrapLb(cellBg, ccp(posLb:getPositionX(), posLb:getPositionY()-2), "", G_getLS(20, 16), 130, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
        if escapeTS > base.serverTime then
            self["leftTimeLb"..cellIdx]:setString(GetTimeStrForFleetSlot(escapeTS - base.serverTime))
        else
            self["leftTimeLb"..cellIdx]:setString(getlocal("disappeared"))
        end

        if self.oldTs == 0 then
            self.oldTs = escapeTS
        else
            self.oldTs = math.min(escapeTS, self.oldTs)
        end

        -- 图标
        local mapBossIcon = G_addSp(cellBg,ccp(53, G_getH(cellBg)/2),"ac_ylbd_otherBoss"..bInfo[4]..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})

        -- 等级
        G_addLb(mapBossIcon, ccp(G_getW(mapBossIcon)/2, G_getH(mapBossIcon)+2), G_LV()..bInfo[3], G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=3})
        
        -- 血量
        local per = bInfo[10]*100
        AddProgramTimer(mapBossIcon,ccp(G_getW(mapBossIcon)/2, -8),112,12,"","ac_ylbd_bar1Bg.png","ac_ylbd_bar1.png",131,1,1,nil,18)
        local bloodBar = mapBossIcon:getChildByTag(112)
        bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
        bloodBar:setPercentage(per)

        local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
        progressLb:setString(getlocal("ac_ghost_lb3", {per}))
        progressLb:setPositionY(G_getH(bloodBar)/2)

        -- 发现者名字
        local nameLb = G_addWrapLb(cellBg, ccp(100, G_getH(cellBg)/2), bInfo[2], G_getLS(20, 18), 280, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2})

        -- 前往按钮
        local function gotoFun()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if bInfo[5] < base.serverTime then -- 到期了
                G_showTipsDialog(getlocal("ac_ylbd_tips_withoutBoss"))
                do return end
            end
            local mid = bInfo[7][1]
            local function callBack() -- boss数据有效的话就跳转
                -- 坐标跳转
                if mainUI:changeToWorld()==true then
                    worldScene:focus(bInfo[6][1], bInfo[6][2])
                end
                self:close()
                G_closeAllCommonDialog()
            end
            local function refreshFunc() -- 刷新列表
                local function requireCallFunc()
                    self.bossList = acYlbdVoApi:filterInviteList(true)
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        if self.tv then
                            self.tv:reloadData()
                        end
                    end
                end
                acYlbdVoApi:otherBossList(requireCallFunc)
            end
            acYlbdVoApi:getMonsterInfo(mid, callBack, refreshFunc)
        end
        local btnGo, btncMenu = G_addBtn(cellBg, self.layerNum, ccp(posLb:getPositionX(), 50), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", gotoFun, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=7, scale=0.8})
        btnGo:setEnabled(escapeTS > base.serverTime)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acYlbdBossListSD:tick()
    for cellIdx = 1, #self.bossList, 1 do
        local bInfo = self.bossList[cellIdx]
        if bInfo and next(bInfo) and self["leftTimeLb"..cellIdx] then
            -- 逃走时间
            local timeStr
            if bInfo[5] > base.serverTime and bInfo[10] > 0 then
                timeStr = GetTimeStrForFleetSlot(bInfo[5] - base.serverTime)
            else
                timeStr = getlocal("disappeared")

            end
            self["leftTimeLb"..cellIdx]:setString(timeStr)
        end
    end

    if self.oldTs > 0 and base.serverTime > self.oldTs then
        self.bossList = acYlbdVoApi:filterInviteList(true)
        if #self.bossList == 0 then
            self.oldTs = 0
        else
            if self and self.tv then
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end