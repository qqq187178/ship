-- 领地玩法 附近领地界面
mechaGameSearchDialog=commonDialog:new()

function mechaGameSearchDialog:new(closeCallFunc, sData)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    nc.closeCallFunc = closeCallFunc
    nc.sData = sData -- 领地数据
    return nc
end

function mechaGameSearchDialog:dispose()
    G_rj("public/ac_newBkg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function mechaGameSearchDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})
    
    self.lastTS = mechaGameVoApi:getNearListRefreshTS()
    self.refreshCD = mechaGameVoApi:getConfig("searchTime")
    -- tv
    self.nearLimit = mechaGameVoApi:getConfig("searchNum")
    self.enemyLimit = mechaGameVoApi:getConfig("enemyNum")
    self.eachLineH = 145
    self.cellHeight = self:getCellHeight()
    local tvY = 50
    local tvH = G_SH-tvY-80
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv, 2)
    
    -- self.noDataLb = G_addLb(downBg, ccp(G_getW(downBg)/2, tvY+tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    -- self.noDataLb:setVisible(SizeOfTable(self.queueInfo)<=0)
end

function mechaGameSearchDialog:getCellHeight()
    local cellH = 0
    cellH = self.eachLineH*(self.nearLimit+self.enemyLimit)+75*2
    return cellH
end

function mechaGameSearchDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(G_SW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local beginY = self.cellHeight
        local titleX = 30

        local function addCell(data, isEnemy, posY, parent)
            local bgPic = "mechaGame_domainBg0.png"
            if isEnemy == true then
                bgPic = "mechaGame_domainBg1.png"
            end
            local cellBg = G_addSp(parent, ccp(G_SW/2, posY), bgPic, {anchorCcp=ccp(0.5, 1), childNum=1})
            -- 玩家名字
            local playerName = ""
            if type(data[1][2]) == "string" then
                playerName = data[1][2]
            elseif type(data[1][2]) == "table" then
                playerName = G_getRobotName(data[1][2][1], data[1][2][2], data[1][2][3])
            end
            G_addLb(cellBg, ccp(10, G_getH(cellBg) - 20), playerName, 16, {anchorCcp=ccp(0,0.5)})
            -- 头像信息
            local picX, picY = 55, 50
            local params = {posX=picX, posY=picY, headWidth=90, parent=cellBg, pic=data[1][3], border=data[1][4], add=data[1][5]}
            G_addPhotoCommon(params, true)
            -- 箱子信息
            local boxData = data[2]
            if #boxData > 0 then
                local boxBeginX = 145
                local boxY = 40
                for i = 1, #boxData, 1 do
                    local bInfo = boxData[i]
                    if next(bInfo) then
                        local bid = bInfo[2]
                        local boxCfg = mechaGameVoApi:getBoxCfg(bid)

                        local boxPicStr = mechaGameVoApi:getResPic(bid)
                        local boxScale = 0.7
                        local boxSp = G_addSp(cellBg, ccp(boxBeginX, boxY), boxPicStr, {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true, scale=boxScale})

                        local bgStr = "newUI_lvBg.png"
                        local bgReact = CCRect(22,11,1,8)
                        local lbColorTb = {ccc3(103, 237, 113), ccc3(77, 192, 255), ccc3(177, 105, 243)}
                        if boxCfg.bgQuality >= 2 then
                            bgStr = "mechaGame_lvBg"..boxCfg.bgQuality..".png"
                            bgReact = CCRect(5, 10, 1, 1)
                        end
                        local lvBkg=G_addScale9Sp(cellBg, ccp(boxBeginX, boxY-23), bgStr, bgReact, CCSizeMake(55, 24), {anchorCcp=ccp(0.5, 0.5), childNum=3})
                        G_addLb(lvBkg, G_getC(lvBkg), G_LV()..boxCfg.boxLv, 16, {anchorCcp=ccp(0.5,0.5), fColor=lbColorTb[boxCfg.lvQuality]})

                        boxBeginX = boxBeginX + 78
                    end
                end
            end
            -- 前往按钮
            local ownerUid = data[1][1]
			local function goFunc()
				if G_checkClickEnable()==false then
					do
						return
					end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)

				-- 获取别人的领地信息
				local function reqCallBack()
					mechaGameVoApi:setCurUid(ownerUid)

					if self.closeCallFunc then
						self.closeCallFunc(false)
					end
					self:close()
				end
				mechaGameVoApi:getResDetail(ownerUid, reqCallBack)
			end
			local btnGo = G_addBtn(cellBg, self.layerNum, ccp(565, G_getH(cellBg)/2), nil, "mechaGame_btnHome.png", "mechaGame_btnHome.png", goFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, scale=0.85})
        end

        -- 附近领地标题
        local nearTitleBg = G_addSp(cell, ccp(0, beginY), "mechaGame_titleBg1.png", {anchorCcp=ccp(0, 1), childNum=1})
        local titleLb1 = G_addLb(nearTitleBg, ccp(titleX, G_getH(nearTitleBg)/2), getlocal("mechaGame_lb_nearList"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5)})
        beginY = beginY - G_getH(nearTitleBg) - 5
        local nearList = self.sData.data.list or {}
        local nearNum = math.max(self.nearLimit, #nearList)
        for i = 1, nearNum, 1 do
            if nearList[i] and next(nearList[i]) then
                addCell(nearList[i], false, beginY, cell)
            end
            beginY = beginY - self.eachLineH
        end
        -- 刷新按钮
        local btnY = 20
        local btnX = 570

        local function refreshHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self.lastTS = mechaGameVoApi:getNearListRefreshTS()
            self:tick()

            local function refreshCallFunc(sData)
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self.sData = sData

                    if self.tv then
                        self.tv:reloadData()
                    end
                end
            end

            mechaGameVoApi:searchRes(0, refreshCallFunc)
        end
        self.btnRefresh = G_addBtn(nearTitleBg, self.layerNum, ccp(btnX, btnY), getlocal("dailyTaskFlush"), "newUI_btn6.png", "newUI_btn6.png", refreshHandler, {anchorCcp=ccp(0.5,0.5), childNum=5, touchNum=4, ftag=111, fsize=G_getLS(20,18), scale=0.8})
        local btnLb = tolua.cast(self.btnRefresh:getChildByTag(111),"CCLabelTTF")
        btnLb:setScale(1/0.8)

        local leftTime = self.lastTS+self.refreshCD-base.serverTime
        local timeStr = ""
        if leftTime > 0 then
            timeStr = GetTimeStrForFleetSlot(self.lastTS+self.refreshCD-base.serverTime)
            self.btnRefresh:setEnabled(false)
        end
        self.leftTimeLb = G_addWrapLb(nearTitleBg, ccp(btnX, btnY+35), timeStr, G_getLS(20,18), 120, {anchorCcp=ccp(0.5, 0.5), lbType="center"})


        -- 仇人领地标题
        local enemyTitleBg = G_addSp(cell, ccp(0, beginY), "mechaGame_titleBg2.png", {anchorCcp=ccp(0, 1), childNum=1})
        local titleLb1 = G_addLb(enemyTitleBg, ccp(titleX, G_getH(enemyTitleBg)/2), getlocal("mechaGame_lb_enemyList"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5)})
        beginY = beginY - G_getH(enemyTitleBg) - 5
        local enemyList = self.sData.data.elist or {}
        for i = 1, #enemyList, 1 do
            if enemyList[i] and next(enemyList[i]) then
                addCell(enemyList[i], true, beginY, cell)
                beginY = beginY - self.eachLineH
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

function mechaGameSearchDialog:updateUI()
    -- if G_checkCanRrefreshAfterRequest(self) == true then
    --     self:refreshPropInfo()
    --     self:refreshHouseLvAndPrice()
    --     -- 刷新抢夺次数
    --     local leftSnatchTime, maxRobNum = mechaGameVoApi:getLeftRobTime()
    --     local leftStr = getlocal("mechaGame_lb_leftRobTime", {leftSnatchTime, maxRobNum})
    --     self.leftTimeLb:setString(leftStr)
        
    --     -- 刷新剩余的船的数量以及船点的总数量
    --     self:refreshFreeShipNum()

    --     self.queueInfo = mechaGameVoApi:getQueueInfo() -- 拉资源的队列信息
    --     if self.tv then
    --         local recordPoint=self.tv:getRecordPoint()
    --         self.tv:reloadData()
    --         self.tv:recoverToRecordPoint(recordPoint)
    --     end

    --     if self.noDataLb then
    --         self.noDataLb:setVisible(SizeOfTable(self.queueInfo<=0))
    --     end
    -- end
end

function mechaGameSearchDialog:tick()
    self.lastTS = mechaGameVoApi:getNearListRefreshTS()
    self.refreshCD = mechaGameVoApi:getConfig("searchTime")
    if self.leftTimeLb then
        local leftTime = self.lastTS + self.refreshCD - base.serverTime
        if leftTime >= 0 then
            self.leftTimeLb:setString(GetTimeStrForFleetSlot(leftTime))
        else
            self.leftTimeLb:setString("")
        end
        if self.btnRefresh then
            self.btnRefresh:setEnabled(leftTime <= 0)
        end
    end
end