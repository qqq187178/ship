
-- 贸易战 护航详情界面
tradeWarTradeDetailDialog=commonDialog:new()

function tradeWarTradeDetailDialog:new(data,userData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tradeData = data
    nc.userData = userData

    G_ap("public/tradeWar/tradeWarRobDetailImage1")
    G_ap("public/tradeWar/tradeWarRobDetailImage2")
    G_ap("public/tradeWar/tradeWarInfoImage1")
    return nc
end

function tradeWarTradeDetailDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/tradeWar/tradeWarRobDetailImage1")
    G_rp("public/tradeWar/tradeWarRobDetailImage2")
    G_rp("public/tradeWar/tradeWarInfoImage1")
end

function tradeWarTradeDetailDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self:initContent()
end

function tradeWarTradeDetailDialog:formatData(data)
    local bRet = {}
    bRet.uType = data[1]
    bRet.slot = data[2]
    bRet.tid = bRet.uType == 3 and 4 or data[3]
    bRet.troops = data[4]
    bRet.rwdData = data[6]
    bRet.skinId = data[8]
    bRet.time = data[9]
    bRet.robList = data[10]
    bRet.rwdTb = tradeWarVoApi:getTradeDetailRewardTb(data) -- 前端自己处理的奖励
    -- 军团护航日志，需要特殊处理
    if bRet.uType == 3 then
        if data[11] ~= nil then
            if self.userData == nil then
                self.userData = {nickname=data[11][1],pic=data[11][2],bpic=data[11][3],apic=data[11][4],level=data[11][5],fc=data[11][6],zid=base.curZoneID}
            else
                self.userData.nickname = data[11][1]
                self.userData.pic = data[11][2]
                self.userData.bpic = data[11][3]
                self.userData.apic = data[11][4]
                self.userData.level = data[11][5]
                self.userData.fc = data[11][6]
            end
        end
    end
    return bRet
end

function tradeWarTradeDetailDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    self.tradeData = self:formatData(self.tradeData)

    local rwdTb = self.tradeData.rwdTb or {}
    local rowHeight = 70
    local rowNum = 8

    local topBgSp = G_addSp(self.contentBg, ccp(G_SW/2, G_SH-85), "tradeWar_robDetailTop_"..self.tradeData.tid..".png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addSp(topBgSp, ccp(120, 175), "tradeWar_grade"..self.tradeData.tid..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local shipPos = ccp(365, 100) 
    local shipScale = 0.8
    if self.tradeData.uType == 3 then -- 大船 军团护航
        shipScale = 0.7
        shipPos = ccp(G_SW-640*shipScale/2, 410*shipScale/2-10)
        local shipPic = "tradeWar_bigTrade_icon"..tradeWarVoApi:getTradeSkinType(self.tradeData.skinId)..".png"
        G_addSp(topBgSp, shipPos, shipPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=shipScale})
    else
        if self.tradeData.skinId == 16 then
            shipPos.y = 160
        end
        local tradeSp = tradeWarVoApi:getSkinSpByCfgId(self.tradeData.skinId)
        tradeSp:setScale(shipScale)
        tradeSp:setPosition(shipPos)
        topBgSp:addChild(tradeSp,1)
    end
    
    local userInfoBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2, G_getPy(topBgSp)-G_getH(topBgSp)-5), "tradeWar_robDetailInfo.png", CCRect(30,300,560,10), CCSizeMake(620, 150+10+rowHeight*math.ceil(#rwdTb/rowNum)+10), {anchorCcp=ccp(0.5,1)} )

    local params = {}
    params.posX = 45
    params.headWidth = 80
    params.posY = G_getH(userInfoBgSp) - 40
    params.parent = userInfoBgSp
    params.pic = playerVoApi:getPic()
    params.border = ""
    params.add = ""
    if self.userData ~= nil then
        params.pic = self.userData.pic or 201
        params.border = self.userData.bpic
        params.add = self.userData.apic
    else
        local photoBoxTb = playerVoApi:getPicOther()
        local picBox, picAdd
        if photoBoxTb then 
            if photoBoxTb[1] then
                params.border = photoBoxTb[1]
            end
            if photoBoxTb[2] then
                params.add = photoBoxTb[2]
            end
        end
    end
    
    G_addPhotoCommon(params)

    local nameStr = "S"..base.curZoneID.."-"..playerVoApi:getPlayerName()
    if self.userData ~= nil then
        nameStr = "S"..self.userData.zid.."-"..alienWeaponTradeVoApi:getRobotNameStr(self.userData.nickname or "")
    end
    local nameLb = G_addWrapLb(userInfoBgSp, ccp(150,params.posY), nameStr, G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_subTitleColor})

    local level = self.userData ~= nil and self.userData.level or playerVoApi:getPlayerLevel()
    local lvLb = G_addWrapLb(userInfoBgSp, ccp(G_getPx(nameLb),params.posY-params.headWidth/2), getlocal("world_war_level",{level}), G_getLS(20,16), G_getW(nameLb), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local power = self.userData ~= nil and self.userData.fc or playerVoApi:getPlayerPower()
    local powerLb = G_addWrapLb(userInfoBgSp, ccp(G_getPx(nameLb),params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(power)}), G_getLS(20,16), G_getW(nameLb), {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

    local posXTb = G_getIconSequencePosx(2,rowHeight,G_getW(userInfoBgSp)/2,rowNum)
    local posY = G_getH(userInfoBgSp) - 135 - 10
    for k, v in pairs(rwdTb) do
        local sp = G_addItem(userInfoBgSp, self.layerNum, ccp(posXTb[(k-1)%rowNum+1],posY-math.floor((k-1)/rowNum)*rowHeight), rowHeight-10, v, {anchorCcp=ccp(0.5,1),touchNum=6,isShowNum=true})

        if v.robFlag == true then
            G_addSp(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), "tradeWar_robFlag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
        end
    end

    self.robList = self.tradeData.robList or {}
    self.tvNum = #self.robList

    local tvBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2,G_getPy(userInfoBgSp)-G_getH(userInfoBgSp)-5), "tradeWar_robDetailBg.png", CCRect(0, 185, 620, 1), CCSizeMake(620, G_getPy(userInfoBgSp)-G_getH(userInfoBgSp)-5), {anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(tvBgSp, ccp(G_getW(tvBgSp)/2,G_getH(tvBgSp)-23), getlocal("tradeWar_robRecord"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local tvHeight = G_getH(tvBgSp) - 50
    self.cellWidth = G_getW(tvBgSp)
    self.cellHeight = 235
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,0)
    tvBgSp:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(tvBgSp, ccp(G_getW(tvBgSp)/2, tvHeight/2), getlocal("serverWarLocal_noData"), G_t4, 450, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
end

function tradeWarTradeDetailDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.tradeData.robList[cellIdx]
        local zid = cellData[1]
        local uid = cellData[2]
        local nickName = cellData[3]
        local pic = cellData[4]
        local bPic = cellData[5]
        local aPic = cellData[6]
        local level = cellData[7]
        local power = tonumber(cellData[8])
        local robRwd = FormatItem(cellData[9])
        local robTime = cellData[10]

        local bgSp = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "tradeWar_robDetailCell.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addLb(bgSp, ccp(20,G_getH(bgSp)-14), G_getDataTimeStr(base.serverTime,true,false), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        local params = {}
        params.posX = 20
        params.headWidth = 80
        params.posY = G_getH(bgSp) - 35
        params.parent = bgSp
        params.pic = 201
        params.border = ""
        params.add = ""
        G_addPhotoCommon(params)

        local nameLb = G_addWrapLb(bgSp, ccp(120,params.posY), "S"..zid.."-"..nickName.."  "..G_getDateStr(robTime,true,true), G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_subTitleColor})
        local lvLb = G_addWrapLb(bgSp, ccp(G_getPx(nameLb),params.posY-params.headWidth/2), getlocal("world_war_level",{level}), G_getLS(20,16), G_getW(nameLb), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        local powerLb = G_addWrapLb(bgSp, ccp(G_getPx(nameLb),params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(power)}), G_getLS(20,16), G_getW(nameLb), {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

        G_addSp(bgSp, ccp(G_getW(bgSp)-20, params.posY-params.headWidth/2), "tradeWar_robResult_"..(#robRwd ==0 and 0 or 1)..".png", {noTouch=true, anchorCcp=ccp(1, 0.5), childNum=10})

        robRwd = tradeWarVoApi:sortRewardTb(robRwd,self.tradeData.uType)
        if #robRwd > 0 then
            local rowNum = 6
            local posXTb = G_getIconSequencePosx(2,100,611/2,rowNum)
            for k, v in pairs(robRwd) do
                local sp = G_addItem(bgSp, self.layerNum, ccp(posXTb[k],59), 80, v, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=true})
            end
        else
            G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2,59), getlocal("alliance_info_content"), G_t4, 450, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})
        end
        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function tradeWarTradeDetailDialog:refreshTv(recordPos)
    if self and self:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            self.dataList = dockRefitVoApi:getSortWeaponList()
            self.tvNum = math.ceil(#self.dataList/self.rowNum)
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        if G_isNull(self.coinNumLb) == false then
            self.coinNumLb:setString(FormatNumber(kingBattleVoApi:getBetCoinNum(1)))
        end
        G_cancleLoginLoading()
    end
end

function tradeWarTradeDetailDialog:initTableView()
    
end

function tradeWarTradeDetailDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    -- if G_isNull(self.bookBtnItem) == false then
    --     if dockRefitVoApi:checkBookCanReward() == true then
    --         G_addRedPointSp(self.bookBtnItem,ccp(58,62))
    --     else
    --         G_removeRedPointSp(self.bookBtnItem)
    --     end
    -- end
    -- if G_isNull(self.shopBtnItem) == false then
    --     if dockRefitVoApi:checkLotteryCanFreeAndReward() == true then
    --         G_addRedPointSp(self.shopBtnItem,ccp(58,62))
    --     else
    --         G_removeRedPointSp(self.shopBtnItem)
    --     end
    -- end
end