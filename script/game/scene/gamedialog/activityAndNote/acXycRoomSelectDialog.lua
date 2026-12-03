-- 许愿池 选择房间弹板
acXycRoomSelectDialog=commonDialog:new()

function acXycRoomSelectDialog:new(callback)
    local nc={
    }

    nc.callback=callback
    
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acXyc/acXycImages")
    return nc
end


function acXycRoomSelectDialog:dispose()
    G_rp("public/acXyc/acXycImages")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acXycRoomSelectDialog:reqRoomData(tabParam)
    local tabID = self.selectRoomTab
    if tabParam then
        tabID = tabParam
    end

    local beginIdx = (tabID-1)*self.eachTabCount + 1
    local endIdx = math.min(self.maxRoomNum, tabID*self.eachTabCount)

    local function getCallBack(roomData)
        self.roomData = roomData

        if G_checkCanRrefreshAfterRequest(self) == true then
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
    acXycVoApi:getRoomData(beginIdx, endIdx, getCallBack)
end

function acXycRoomSelectDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.maxRoomNum = acXycVoApi:getTotalRoomNum() -- 当前的房间总数
    self.eachTabCount = acXycVoApi:getAcCfg("showNums") -- 每个页签房间数目
    self.tabRows = 2 -- 页签行数
    self.roomCellCount = 2 -- 每行房间数
    self.cellHeight = 110
    self.roomData = {}
    local tabBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_xyc_topTabBg.png", {anchorCcp=ccp(0.5, 1), childNum=0, layerNum=self.layerNum, touchNum=5})
    local tv1Y = G_SH-200 -- 页签tv
    local tvY = 20 -- 房间tv

    -- 当前处在那个分组
    local curRoomId = acXycVoApi:getCurRoomId()
    local curTab = math.ceil(curRoomId/self.eachTabCount)
    self.selectRoomTab = curTab

    -- 房间tv（竖向）
    local tvH = tv1Y - 5 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.tv,1)

    -- 页签tv（横向）
    self.tv1H = 120
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(G_SW, self.tv1H),nil)
    self.tv1:setPosition(ccp(0,tv1Y))
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv1, 2)

    -- 请求房间数剧
    self:reqRoomData()
end

function acXycRoomSelectDialog:eventHandler1(handler,fn,idx,cel)
    local itemWidth = 80
    local tabW = 202
    local tabInterval = 0
    local tabTotalCount = math.ceil(self.maxRoomNum/self.eachTabCount)
    local tatalColumns = math.ceil(tabTotalCount/self.tabRows)

    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local width = G_SW + math.max(tatalColumns-3, 0) * (tabW+tabInterval)
        tmpSize = CCSizeMake(math.max(G_SW, width), self.tv1H)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local beginX = 115
		for i = 1, tatalColumns, 1 do
            for ii = 1, self.tabRows, 1 do
                local tabIdx = (i-1)*self.tabRows+ii
                if tabIdx <= tabTotalCount then
                    local param1 = (tabIdx-1)*self.eachTabCount + 1
                    local param2 = math.min(self.maxRoomNum, tabIdx*self.eachTabCount)
                    local tabStr = getlocal("local_war_report_alliance_player_name", {param1, param2})
                    local btnX = beginX + (i-1)*(tabW+tabInterval)
                    local btnY = self.tv1H - 27 - (ii-1)*60
    
                    local btnPic = self.selectRoomTab == tabIdx and "ac_xyc_roomTabDown.png" or "ac_xyc_roomTab.png"
                    local function tabTouch(tag, obj)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
    
                        self.selectRoomTab = tag
    
                        local recordPoint=self.tv1:getRecordPoint()
                        self.tv1:reloadData()
                        self.tv1:recoverToRecordPoint(recordPoint)                       

                        self:reqRoomData(tag)
                    end
                    G_addBtn(cell, self.layerNum, ccp(btnX, btnY), tabStr, btnPic, btnPic, tabTouch, {anchorCcp=ccp(0.5, 0.5), touchNum=6, tag=tabIdx})
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acXycRoomSelectDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 304

    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.roomData)/self.roomCellCount)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(G_SW, cellH)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for i = 1, self.roomCellCount, 1 do
            local roomIdx = (self.selectRoomTab - 1)*self.eachTabCount + idx * self.roomCellCount + i
            local dataKey = "i"..roomIdx

            if self.roomData[dataKey] then
                local roomInfo = self.roomData[dataKey]
                local bgY = cellH
                local bgX = 170 + (i-1) * 300
                local roomBg = G_addSp(cell, ccp(bgX, bgY), "ac_xyc_roomCellBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})

                -- 标题
                local rBgW, rBgH = G_getW(roomBg), G_getH(roomBg)
                local titleLb = G_addLb(roomBg, ccp(40, rBgH-23), getlocal("ac_xyc_lb_roomTitle", {roomIdx}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

                -- 人数
                local pNum = roomInfo.pNum
                local lb_p = G_addLb(roomBg, ccp(rBgW-15, titleLb:getPositionY()), pNum, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=1})
                local icon_p = G_addSp(roomBg, ccp(lb_p:getPositionY()-G_getW(lb_p), lb_p:getPositionY()), "ac_xyc_people.png", {anchorCcp=ccp(1, 0.5), childNum=1})
                -- 奖励
                local iconPos = {ccp(116, rBgH-72), ccp(174, rBgH-72), ccp(88, rBgH-150), ccp(145, rBgH-150), ccp(203, rBgH-150), ccp(60, rBgH-224), ccp(118, rBgH-224), ccp(174, rBgH-224), ccp(231, rBgH-224)}
                -- 剩余奖励数量
                local rTb = FormatItem(acXycVoApi:getAcCfg("pool"), nil, true)
                local lnTb = roomInfo.pool -- 剩余奖励数量
            
                for k, v in pairs(rTb) do
                    local ln = lnTb[k] or 0
                    local rq = acXycVoApi:getAcPropCfg(v.key).quality -- 缩略图品质
                    local iconMin = G_addSp(roomBg, iconPos[k], "ac_xyc_q"..rq..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, isGray=(ln<=0)})
                    local lbLeft = G_addLb(iconMin, ccp(G_getW(iconMin)/2, -12), ln, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
                    lbLeft:setColor(ln<=0 and G_ColorRed or G_ColorWhite)
                end

                -- 前往按钮
                local function jump(a, b, tag)
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function joinCallBack()
                        acXycVoApi:showDialog(self.layerNum+1, nil, nil, true)
                        self:close()
                    end
                    acXycVoApi:joinRoom(tag, joinCallBack)
                end
                G_addSp(roomBg, ccp(rBgW-30, 25), "ac_xyc_back.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, callFun=jump, layerNum=self.layerNum, touchNum=3, tag=roomIdx, flipX=true})
            end
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acXycRoomSelectDialog:refreshUI()
    -- local acVo = acXycVoApi:getAcVo()
    -- if acVo ~= nil and activityVoApi:isStart(acVo) == true and G_checkCanRrefreshAfterRequest(self) == true then

    -- end
end

function acXycRoomSelectDialog:tick()
    local vo = acXycVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end