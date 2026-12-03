-- 领地玩法 回收队升级界面
mechaGameTeamDialog=commonDialog:new()

function mechaGameTeamDialog:new(closeCallFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    nc.closeCallFunc = closeCallFunc
    return nc
end

function mechaGameTeamDialog:dispose()
    eventDispatcher:removeEventListener("mechaGame.res.sync",self.refreshListener)
    self.refreshListener = nil

    G_rj("public/ac_newBkg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function mechaGameTeamDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})

    -- 代币信息
    self:refreshPropInfo()

    -- 剩余抢夺次数
    local leftSnatchTime, maxRobNum = mechaGameVoApi:getLeftRobTime()
    local leftStr = getlocal("mechaGame_lb_leftRobTime", {leftSnatchTime, maxRobNum})
    self.leftTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW-5, G_SH-108), leftStr, G_getLS(20,16), 300, {anchorCcp=ccp(1, 0.5), childNum=2, lbType="right"})
    
    -- 回收队等级、舰队购买
    self:refreshHouseLvAndPrice()

    -- 下半部分的一个背景
    local bgY = 10
    local bgH = G_SH - bgY - 370
    local downBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, bgY), "mechaGame_botFrame.png", CCRect(314, 80, 1, 1), CCSizeMake(628, bgH), {anchorCcp=ccp(0.5, 0), childNum=2})
    self.downBg = downBg

    -- 空闲船数量的展示部分
    self:refreshFreeShipNum()

    -- tv
    local tvY = 10
    local tvH = bgH-tvY-65
    self.queueInfo = mechaGameVoApi:getQueueInfo() -- 拉资源的队列信息
    self.cellHeight = 175

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_getW(downBg), tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    downBg:addChild(self.tv, 3)
    
    self.noDataLb = G_addLb(downBg, ccp(G_getW(downBg)/2, tvY+tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(SizeOfTable(self.queueInfo)<=0)

    -- 资源状态变化的监听
    local function onRefresh(event,data)
        self:updateUI()
	end
	self.refreshListener=onRefresh
	eventDispatcher:addEventListener("mechaGame.res.sync",self.refreshListener)

end

function mechaGameTeamDialog:eventHandler(handler,fn,idx,cel)
    local cellW = G_getW(self.downBg)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.queueInfo)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(cellW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgH = self.cellHeight - 5
		local cellIdx = idx+1
		local cellData = self.queueInfo[cellIdx]

        -- {
            -- 箱子唯一id、配置id
            -- 左侧被抢夺方uid、名字、头像,
            -- 右侧抢夺方uid、名字、头像,
            -- 左侧船数量,
            -- 右侧船数量,
            -- 是否是自己领地的箱子,
            -- 箱子归属方向（0 被抢夺方 1 抢夺方 -1 没动）,
            -- 拉到目的地的时间戳
        -- }
  
        -- 背景
        local cellBg = G_addScale9Sp(cell, ccp(cellW/2, self.cellHeight), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW - 15, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})
        G_addSp(cellBg, ccp(G_getW(cellBg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})
        
        local btnX = G_getW(cellBg)-55
        local ownerUid = cellData[2][1]
        local isSelf = false
        if ownerUid and G_checkIsSameNumber(ownerUid, playerVoApi:getUid()) == true then
            isSelf = true
        end

        -- 领地标题
        local titleStr = getlocal("mechaGame_lb_titleSelf")
        if isSelf == false then
            titleStr = getlocal("mechaGame_lb_titleOther", {cellData[2][2]})
        end
        local titleBg = G_addSp(cellBg, ccp(2, G_getH(cellBg)-3), "newUI_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=1})
        G_addLb(titleBg, ccp(15, G_getH(titleBg)/2), titleStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})

        -- 箱子、等级、时间
        local bid = cellData[1][2]
        local boxCfg = mechaGameVoApi:getBoxCfg(bid)
        local moveDirection = cellData[7]

        local boxPicStr = mechaGameVoApi:getResPic(bid)
        local boxSp = G_addSp(cellBg, ccp(245, G_getH(cellBg)/2-10), boxPicStr, {anchorCcp=ccp(0.5, 0.5), childNum=2, noTouch=true})

        local bgStr = "newUI_lvBg.png"
        local bgReact = CCRect(22,11,1,8)
        local lbColorTb = {ccc3(103, 237, 113), ccc3(77, 192, 255), ccc3(177, 105, 243)}
        if boxCfg.bgQuality >= 2 then
            bgStr = "mechaGame_lvBg"..boxCfg.bgQuality..".png"
            bgReact = CCRect(5, 10, 1, 1)
        end
        local lvBkg=G_addScale9Sp(boxSp, ccp(G_getW(boxSp)/2, 10), bgStr, bgReact, CCSizeMake(75, 24), {anchorCcp=ccp(0.5, 1), childNum=1})
        G_addLb(lvBkg, G_getC(lvBkg), G_LV()..boxCfg.boxLv, 16, {anchorCcp=ccp(0.5,0.5), fColor=lbColorTb[boxCfg.lvQuality]})

        local headW = 40
        local picY = G_getH(boxSp)/2
        local nameLbY = picY - 50
        -- 被抢夺方
        if cellData[4] > 0 then
            local shipSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2 - 90, G_getH(boxSp)/2), "mechaGame_fleet0.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true, scale=0.7})
            local numBg = G_addSp(shipSp, ccp(G_getW(shipSp)-20, 10), "mechaGame_fleetNumBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
            G_addLb(numBg, getCenterPoint(numBg), getlocal("fireLand_bloodNum", {cellData[4]}), 16, {anchorCcp=ccp(0.5,0.5)})

            -- 头像
            local picX = G_getW(boxSp)/2 - 165
            local params = {posX=picX, posY=picY, headWidth=headW, parent=boxSp, pic=cellData[2][3], border=cellData[2][4], add=cellData[2][5]}
            G_addPhotoCommon(params, true)

            -- 名字
            -- G_addLb(boxSp, ccp(picX, picY - 50), cellData[2][2], 16, {anchorCcp=ccp(0.5,0.5)})
        else
            local noneShipSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2 - 135, G_getH(boxSp)/2), "mechaGame_headFrame.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true, scale=0.4})
            noneShipSp:setScale(headW/G_getW(noneShipSp))
            G_addLb(boxSp, ccp(noneShipSp:getPositionX(), nameLbY), getlocal("mechaGame_lb_noEnemy"), 16, {anchorCcp=ccp(0.5,0.5), childNum=4})
        end

        -- 抢夺方
        if cellData[5] > 0 then
            local shipSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2 + 90, G_getH(boxSp)/2), "mechaGame_fleet1.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true, scale=0.7})
            local numBg = G_addSp(shipSp, ccp(G_getW(shipSp)-10, 10), "mechaGame_fleetNumBg.png", {anchorCcp=ccp(1, 0), childNum=1, noTouch=true})
            G_addLb(numBg, getCenterPoint(numBg), getlocal("fireLand_bloodNum", {cellData[5]}), 16, {anchorCcp=ccp(0.5,0.5)})

            -- 头像
            local picX = G_getW(boxSp)/2 + 165
            local params = {posX=picX, posY=picY, headWidth=headW, parent=boxSp, pic=cellData[3][3], border=cellData[3][4], add=cellData[3][5]}
            G_addPhotoCommon(params, true)

            -- 名字
            -- G_addLb(boxSp, ccp(picX, picY - 50), cellData[3][2], 16, {anchorCcp=ccp(0.5,0.5)})
        else
            local noneShipSp = G_addSp(boxSp, ccp(G_getW(boxSp)/2 + 135, G_getH(boxSp)/2), "mechaGame_headFrame.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true, scale=0.4})
            noneShipSp:setScale(headW/G_getW(noneShipSp))
            G_addLb(boxSp, ccp(noneShipSp:getPositionX(), nameLbY), getlocal("mechaGame_lb_noEnemy"), 16, {anchorCcp=ccp(0.5,0.5), childNum=4})
        end
        -- 时间
        local leftTime = cellData[8] - base.serverTime
        local timeStr = GetTimeStrForFleetSlot(leftTime)
        self["timeLb"..cellIdx] = G_addLb(boxSp, ccp(G_getW(boxSp)/2, -20), timeStr, 16, {anchorCcp=ccp(0.5,0.5)})

        -- 方向
        local arrowPosX
        local arrowPic = ""
        if moveDirection == 0 then
            arrowPosX = G_getW(boxSp)/2 - 220
            arrowPic = "mechaGame_arrow0.png"
        elseif moveDirection == 1 then
            arrowPosX = G_getW(boxSp)/2 + 220
            arrowPic = "mechaGame_arrow1.png"
        end
        if arrowPic ~= "" then
            G_addSp(boxSp, ccp(arrowPosX, G_getH(boxSp)/2), arrowPic, {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
        end

        -- 前往按钮
        if isSelf == false then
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
			local btnGo = G_addBtn(cellBg, self.layerNum, ccp(btnX, G_getH(cellBg)-60), nil, "mechaGame_btnHome.png", "mechaGame_btnHome.png", goFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, scale=0.8})
        end
        -- 召回按钮
        local function callFleet()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function refreshFunc()
                self:updateUI()

                local curUid = mechaGameVoApi:getCurUid()
                local isSelf = (curUid == nil or G_checkIsSameNumber(curUid, playerVoApi:getUid()) == true)
                if self.closeCallFunc then
                    self.closeCallFunc(isSelf)
                end
            end
            mechaGameVoApi:callFleet(refreshFunc, cellData[1][1])
        end
        local btnCallback = G_addBtn(cellBg, self.layerNum, ccp(btnX, 5), getlocal("mechaGame_btn_callback"), "mechaGame_btnCallBack.png", "mechaGame_btnCallBack.png", callFleet, {anchorCcp=ccp(0.5,0), childNum=3, touchNum=4, ftag=111, fsize=G_getLS(16, 14)})
        local btnLb = tolua.cast(btnCallback:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setPositionY(13)
        end
		-- -- 领地标题
		-- local nameStr = ""
		-- if type(cellData[5]) == "table" then
		-- 	nameStr = G_getRobotName(cellData[5][1], cellData[5][2], cellData[5][3])
		-- elseif type(cellData[5]) == "string" then
		-- 	nameStr = cellData[5]
		-- end

		-- local titleStr = getlocal("mechaGame_lb_domainTitle", {nameStr})
		-- if cellData[2] == 2 then
		-- 	titleStr = getlocal("mechaGame_lb_domainTitle1")
		-- end
		-- local titleLb = G_addWrapLb(cellBg, ccp(photoX + photoW/2 + 10, photoY+photoW/2), titleStr, G_getLS(20,18), 300, {anchorCcp=ccp(0, 1), lbType="left"})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function mechaGameTeamDialog:refreshHouseLvAndPrice()
    if self.topLayer then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end
    self.topLayer = CCLayer:create()
    self.topLayer:setAnchorPoint(ccp(0,0))
    self.topLayer:setPosition(0, G_SH-360)
    self.bgLayer:addChild(self.topLayer, 1)

    local lvLimit = mechaGameVoApi:getHouseLvLimit()

    local function btnTouch(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function reqCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:updateUI()
            end
        end

        if tag == 1 then -- 升级
            local mainlv = mechaGameVoApi:getMainLv()
            if mainlv < lvLimit then
                local nextLv = mainlv+1
                local mainCfg = mechaGameVoApi:getMainLvCfg(nextLv)
                local costProp = FormatItem(mainCfg.cost)[1]
                local buyCost = costProp.num
                local ownPNum = mechaGameVoApi:getItemNum(costProp.key)

                if ownPNum >= buyCost then
                    mechaGameVoApi:upgradeHouse(reqCallBack, buyCost, costProp.key)
                else
                    G_showTipsDialog(getlocal("ac_gpsj_lb8", {costProp.name}), 28)
                end
            end
        elseif tag == 2 then -- 买船
            local buyCost = mechaGameVoApi:getBuyShipCost()
            local function confirmFunc()
                mechaGameVoApi:buyShip(reqCallBack, buyCost)
            end
            G_checkGem(buyCost,getlocal("ac_bsjzzz_lb17",{buyCost}),self.layerNum+1,confirmFunc)
        end
    end

    local bgW, bgH = G_SW-20, 105
    local iconX = 10
    local lbX = 110
    local btnX, btnY = bgW - 75, 30
    local btnScale = 0.8
    local nodeY = 75
    
    -- 回收队等级
    local lvBg = G_addScale9Sp(self.topLayer, ccp(G_SW/2, 220), "newUI_bkg20.png", CCRect(13,11,1,1), CCSizeMake(bgW, bgH), {anchorCcp=ccp(0.5,1)})
    local houseSp = G_addSp(lvBg, ccp(iconX, G_getH(lvBg)/2), "mechaGame_houseSelf.png", {anchorCcp=ccp(0, 0.5), childNum=1, scale=0.7, noTouch=true})
    local mainlv = mechaGameVoApi:getMainLv()
    local lvLb = G_addLb(lvBg, ccp(lbX, houseSp:getPositionY()+20), G_LV()..mainlv, G_getLS(20,18), {anchorCcp=ccp(0,0)})

    -- 等级信息弹板
    local function showLvSD()
        -- if G_checkClickEnable()==false then
        --     do
        --         return
        --     end
        -- else
        --     base.setWaitTime=G_getCurDeviceMillTime()
        -- end
        PlayEffect(audioCfg.mouseClick)

        mechaGameVoApi:showHouseLvSD(self.layerNum+1)
    end
    G_addBtn(houseSp, self.layerNum, ccp(G_getW(houseSp)-2, G_getH(houseSp)-2), nil, "new_info_btn.png", "new_info_btn_down.png", showLvSD, {anchorCcp=ccp(1, 1), touchNum=5, childNum=1, fsize=G_getLS(20, 18)})

    -- 箱子等级范围提示
    local rangeCfg = mechaGameVoApi:getMainLvCfg(mainlv).lvRangeShow
    local lbKey = "mechaGame_lb_lvRange1"
    if #rangeCfg > 1 then
        lbKey = "mechaGame_lb_lvRange2"
    end
    local lbRange = G_addWrapLb(lvBg, ccp(lbX, lvLb:getPositionY()-30), getlocal(lbKey, rangeCfg), G_getLS(20,16), 360, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left"})

    -- 价格展示
    if mainlv < lvLimit then
        local nextLv = mainlv+1
        local mainCfg = mechaGameVoApi:getMainLvCfg(nextLv)
        local costProp = FormatItem(mainCfg.cost)[1]
        local buyCost = costProp.num

        -- 升级按钮
        local btnUp = G_addBtn(lvBg, self.layerNum, ccp(btnX, btnY), getlocal("upgradeBuild"), "newUI_btn4.png", "newUI_btn4.png", btnTouch, {anchorCcp=ccp(0.5,0.5), touchNum=5, childNum=3, tag=1, scale=btnScale, fsize=G_getLS(20, 18)/btnScale})

        local upNode = CCNode:create()
        upNode:setAnchorPoint(ccp(0.5,0.5))
        lvBg:addChild(upNode, 2)

        local nodeW1 = 0
        local iconW = 40
        local ownPNum = mechaGameVoApi:getItemNum(costProp.key)
        local itemIcon = G_getItemIcon(costProp, iconW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        itemIcon:setAnchorPoint(ccp(0,0.5))
        itemIcon:setPosition(ccp(nodeW1, 0))
        upNode:addChild(itemIcon, 1)

        nodeW1 = nodeW1 + iconW + 5
    
        local numLb = G_addLb(upNode, ccp(nodeW1, 0), "x"..buyCost, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
        
        if ownPNum < buyCost then
            numLb:setColor(G_ColorRed)
        end
        nodeW1 = nodeW1 + G_getW(numLb)
    
        upNode:setContentSize(CCSizeMake(nodeW1,1))
        upNode:setPosition(btnX, nodeY)
    else
        G_addLb(lvBg, ccp(btnX, G_getH(lvBg)/2), getlocal("infoStation_mInfo_max"), 28, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorGreenNew})
    end

    -- 回收队购买
    local curBuyNum = mechaGameVoApi:getCurBuyShipNum() -- 当前已经购买的船的数量
    local mainLvCfg = mechaGameVoApi:getMainLvCfg()
    local buyLimit = mainLvCfg[mainlv].buyCargo -- 可以购买的船的数量上限

    local buyBg = G_addScale9Sp(self.topLayer, ccp(G_SW/2, lvBg:getPositionY()-G_getH(lvBg)-5), "newUI_bkg20.png", CCRect(13,11,1,1), CCSizeMake(bgW, bgH), {anchorCcp=ccp(0.5,1)})
    local shipBg = G_addSp(buyBg, ccp(iconX, G_getH(buyBg)/2), "iconBg_blue.png", {anchorCcp=ccp(0, 0.5), childNum=1, scale=0.8})
    local shipSp = G_addSp(shipBg, getCenterPoint(shipBg), "mechaGame_fleet0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local shipNumTotal = mechaGameVoApi:getTotalShipNum()
    local numLb = G_addLb(buyBg, ccp(lbX, shipBg:getPositionY()), getlocal("ac_nszb_shop_canBuy", {curBuyNum, buyLimit}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})

    -- 购买按钮
    if curBuyNum < buyLimit then
        local btnBuy = G_addBtn(buyBg, self.layerNum, ccp(btnX, btnY), getlocal("buy"), "newUI_btn4.png", "newUI_btn4.png", btnTouch, {anchorCcp=ccp(0.5,0.5), touchNum=5, childNum=3, tag=2, scale=btnScale, fsize=G_getLS(20, 18)/btnScale})
        local buyCost = mechaGameVoApi:getBuyShipCost()

        local buyNode = CCNode:create()
        buyNode:setAnchorPoint(ccp(0.5,0.5))
        buyBg:addChild(buyNode, 2)

        local nodeW2 = 0
        local gemIcon = G_addSp(buyNode, ccp(nodeW2, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW2 = nodeW2 + G_getW(gemIcon) + 5
    
        local numLb = G_addLb(buyNode, ccp(nodeW2, 0), "x"..buyCost, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
        if playerVoApi:getGems() < buyCost then
            numLb:setColor(G_ColorRed)
        end
        nodeW2 = nodeW2 + G_getW(numLb)
    
        buyNode:setContentSize(CCSizeMake(nodeW2,1))
        buyNode:setPosition(ccp(btnX, nodeY))
    else
        local nextBuyLv, lvNeedCfg = mechaGameVoApi:getNextAddShipNeedLv()
        if nextBuyLv then
            numLb:setAnchorPoint(ccp(0, 0))
            numLb:setPosition(ccp(lbX, shipBg:getPositionY()+20))
            G_addWrapLb(buyBg, ccp(lbX, numLb:getPositionY()-30), getlocal("mechaGame_lb_buyDesc", {nextBuyLv, lvNeedCfg.buyCargo-curBuyNum}), G_getLS(20,16), 360, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left"})
        end
        
    end
end

function mechaGameTeamDialog:refreshPropInfo()
	if self.costNode and G_isNull(self.costNode) == false then
		self.costNode:removeFromParentAndCleanup(true)
		self.costNode = nil
	end
	self.costNode = CCNode:create()
	self.costNode:setAnchorPoint(ccp(0.5,0.5))
	self.bgLayer:addChild(self.costNode, 2)

    local nodeW = 0

    -- 升级道具
    local upProp = mechaGameVoApi:getUpgradeProp()

    local iconW  = 40
    local pIcon = G_getItemIcon(upProp, iconW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    pIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    pIcon:setAnchorPoint(ccp(0,0.5))
    pIcon:setPosition(ccp(nodeW, 0))
    self.costNode:addChild(pIcon, 1)
    nodeW = nodeW + iconW + 5

    local ownNum = mechaGameVoApi:getItemNum(upProp.key)
    local ownNumLb = G_addLb(self.costNode, ccp(nodeW, 0), "x"..ownNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    nodeW = nodeW + G_getW(ownNumLb) + 25

	local gemIcon = G_addSp(self.costNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
	nodeW = nodeW + G_getW(gemIcon) + 5

	local gemOwnNum = playerVoApi:getGems()
	local numLb = G_addLb(self.costNode, ccp(nodeW, 0), "x"..gemOwnNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
	nodeW = nodeW + G_getW(numLb)

	self.costNode:setContentSize(CCSizeMake(nodeW,1))
	self.costNode:setPosition(ccp(nodeW/2+20, G_SH-110))
end

function mechaGameTeamDialog:refreshFreeShipNum()
	if self.shipNode and G_isNull(self.shipNode) == false then
		self.shipNode:removeFromParentAndCleanup(true)
		self.shipNode = nil
	end
	self.shipNode = CCNode:create()
	self.shipNode:setAnchorPoint(ccp(0.5,0.5))
	self.bgLayer:addChild(self.shipNode, 4)

    local nodeW = 0

    -- 船的图标
    local upProp = mechaGameVoApi:getUpgradeProp()
    local shipSp = G_addSp(self.shipNode, ccp(nodeW, 0), "mechaGame_fleet.png", {anchorCcp=ccp(0, 0.5), childNum=1, scale=0.7})

    nodeW = nodeW + 80

    local freeNum = mechaGameVoApi:getFreeFleetNum()
    local freeNumLb = G_addLb(self.shipNode, ccp(nodeW, 0), getlocal("mechaGame_lb_freeNum", {freeNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    nodeW = nodeW + G_getW(freeNumLb) + 25

	local totalNum = mechaGameVoApi:getTotalShipNum()
	local totalNumLb = G_addLb(self.shipNode, ccp(nodeW, 0), getlocal("mechaGame_lb_totalNum", {totalNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
	nodeW = nodeW + G_getW(totalNumLb)

	self.shipNode:setContentSize(CCSizeMake(nodeW,1))
	self.shipNode:setPosition(ccp(nodeW/2+30, G_SH-397))
end

function mechaGameTeamDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        self:refreshPropInfo()
        self:refreshHouseLvAndPrice()
        -- 刷新抢夺次数
        local leftSnatchTime, maxRobNum = mechaGameVoApi:getLeftRobTime()
        local leftStr = getlocal("mechaGame_lb_leftRobTime", {leftSnatchTime, maxRobNum})
        self.leftTimeLb:setString(leftStr)
        
        -- 刷新剩余的船的数量以及船的总数量
        self:refreshFreeShipNum()

        self.queueInfo = mechaGameVoApi:getQueueInfo() -- 拉资源的队列信息
        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        if self.noDataLb then
            self.noDataLb:setVisible(SizeOfTable(self.queueInfo)<=0)
        end
    end
end

function mechaGameTeamDialog:tick()
    for k, v in pairs(self.queueInfo) do
        if self["timeLb"..k] and G_isNull(self["timeLb"..k]) == false then
            local timeStr = ""
            local leftTime = v[8] - base.serverTime
            if leftTime >= 0 then
                timeStr = GetTimeStrForFleetSlot(leftTime)
            else
                self:updateUI()
            end
            self["timeLb"..k]:setString(timeStr)
        end
    end
end