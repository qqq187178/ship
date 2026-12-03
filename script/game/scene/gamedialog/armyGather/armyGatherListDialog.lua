
-- 新版军团集结 队伍列表
armyGatherListDialog=commonDialog:new()

function armyGatherListDialog:new(gatherType)
    local nc={
        gatherType = gatherType,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/armyGather/armyGatherImage")
    G_ap("public/acYlc/acYlc")

    return nc
end

function armyGatherListDialog:initTableView()

	if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local posY1,posY2 = 170, 25
    if self.gatherType and self.gatherType == G_landType_acYlc_t3 then
        posY1,posY2 = 170,25
        local titleSp = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-83), "acYlc_tBg1.png", {anchorCcp=ccp(0.5,1), childNum=1,scale=1})
        G_addLb(titleSp, ccp(30, G_getH(titleSp)/2), getlocal("acYlc_title_v1"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    end
    self.panelLineBg:setVisible(false)

    self.teamLeftTimeLb = {}
    -- self.memberStatusTb = {}
    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 200
    self.dataList = armyGatherVoApi:getGatherList()
    self.tvNum = SizeOfTable(self.dataList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,posY2+5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.promptLb = GetTTFLabelWrap(getlocal("fireLand_aGather_prompt1"),G_t4,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.promptLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    if self.tvNum>0 then
    	self.promptLb:setVisible(false)
    end
    self.bgLayer:addChild(self.promptLb)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-posY1)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,posY2)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    -- local function showInfoHandler()
    --     if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     local strTb = {getlocal("fireLand_aGather_listInfo1"),getlocal("fireLand_aGather_listInfo2",{armyGatherVoApi:getConfig("teamLimit")}),getlocal("fireLand_aGather_listInfo3"),getlocal("fireLand_aGather_listInfo4"),getlocal("fireLand_aGather_listInfo5"),}
    --     tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    -- end
    -- local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    -- infoItem:setAnchorPoint(ccp(0,0.5))
    -- infoItem:setPosition(25,70)

    if self.gatherType and self.gatherType == G_landType_acYlc_t3 then
        local maxLb = GetTTFLabel(getlocal("acYlc_lb14",{acYlcVoApi:getAcVo().ss,acYlcVoApi:getCfg("shiprewardtimes")}),G_getLS(22, 18))
        maxLb:setAnchorPoint(ccp(0.5,1))
        maxLb:setPosition(G_VisibleSizeWidth / 2,G_VisibleSizeHeight - 130)
        self.bgLayer:addChild(maxLb)
    else
        self.teamMaxLb = GetTTFLabel("",G_getLS(22, 18))
        self.teamMaxLb:setAnchorPoint(ccp(0.5,1))
        self.teamMaxLb:setPosition(G_VisibleSizeWidth / 2,G_VisibleSizeHeight - 130)
        self.bgLayer:addChild(self.teamMaxLb)
        local function tipTouch()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local infoTb = {" "}
            for k = 1, 9 do
                table.insert(infoTb, getlocal("armyGather_funcInfo"..k))
                table.insert(infoTb, " ")
            end
            local tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite}
            infoTb = G_reverseTable(infoTb)
            tabColor = G_reverseTable(tabColor)
            local sd=smallDialog:new()
            local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,infoTb,G_getLS(22,18),tabColor)
            sceneGame:addChild(dialogLayer,self.layerNum+1)
            dialogLayer:setPosition(ccp(0,0))
        end
        self.tipBtnItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",tipTouch,11,nil,nil)
        self.tipBtnItem:setAnchorPoint(ccp(0,0.5))
        self.tipBtnItem:setPosition(self.teamMaxLb:getPositionX()+self.teamMaxLb:getContentSize().width/2+10,self.teamMaxLb:getPositionY()-self.teamMaxLb:getContentSize().height/2)
        local tipMenu = CCMenu:createWithItem(self.tipBtnItem)
        tipMenu:setAnchorPoint(ccp(0,0))
        tipMenu:setPosition(ccp(0,0))
        tipMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        self.bgLayer:addChild(tipMenu,2)
    end

    self:refreshTeamNum()

    self:refreshGatherPower()

    -- local function showGatherInfo()
    -- 	if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     armyGatherVoApi:showAllianceGatherEventDialog(self.layerNum+1)
    -- end
    -- local gatherItem = GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",showGatherInfo,1,getlocal("alliance_event_event"),G_getLS(20,16))
    -- gatherItem:setAnchorPoint(ccp(1,0.5))
    -- gatherItem:setPosition(G_VisibleSizeWidth-25,infoItem:getPositionY())

    -- local infoMenu = CCMenu:createWithItem(infoItem)
    -- infoMenu:addChild(gatherItem)
    -- infoMenu:setPosition(0,0)
    -- infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    -- self.bgLayer:addChild(infoMenu)

    local function refreshListener(event,data)
        self:refreshTv()
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("aGather.teamList.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("aGather.teamList.refresh",refreshListener)
    end
end

function armyGatherListDialog:refreshTeamNum()
    if self.teamMaxLb then
        self.teamMaxLb:setString(getlocal("armyGather_teamNum",{#self.dataList,armyGatherVoApi:getTeamMaxNum()}))
        if self.tipBtnItem then
            self.tipBtnItem:setPosition(self.teamMaxLb:getPositionX()+self.teamMaxLb:getContentSize().width/2+10,self.teamMaxLb:getPositionY()-self.teamMaxLb:getContentSize().height/2)
        end
    end
end

function armyGatherListDialog:refreshTv()

    self.pauseTick = true

	self.dataList = armyGatherVoApi:getGatherList()
    self.tvNum = SizeOfTable(self.dataList)
    local resetTvPos = true
    if self.tvNum<4 then
        resetTvPos = false
    end
    
    self.teamLeftTimeLb = {}
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    if resetTvPos==true then
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.tvNum>0 then
        self.promptLb:setVisible(false)
    else
    	self.promptLb:setVisible(true)
    end

    self:refreshTeamNum()

    self.pauseTick = nil
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyGatherListDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        local cellData = self.dataList[index]
        if cellData then

            local function cellClick(hd,fn,idx)
                if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    armyGatherVoApi:showTeamDialog(self.layerNum+1,armyGatherVoApi:getTeamId(cellData),cellData.landType)
                end
            end
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_black.png",CCRect(14, 14, 2, 2),cellClick)
            backSprie:setContentSize(CCSizeMake(self.cellWidth-20, 135))
            backSprie:setAnchorPoint(ccp(0.5,1))
            backSprie:setTag(1000+idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(self.cellWidth/2,self.cellHeight-6)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local lineBg = CCSprite:createWithSpriteFrameName("armyGather_arrowLine.png")
            lineBg:setAnchorPoint(ccp(0.5,1))
            lineBg:setPosition(bgWidth/2,bgHeight-15)
            backSprie:addChild(lineBg)

            local vsIcon = CCSprite:createWithSpriteFrameName("armyGather_vs.png")
            vsIcon:setAnchorPoint(ccp(0.5,0.5))
            vsIcon:setPosition(getCenterPoint(lineBg))
            lineBg:addChild(vsIcon)

            local leftCellBg = CCSprite:createWithSpriteFrameName("armyGather_cell1.png")
            leftCellBg:setAnchorPoint(ccp(0,1))
            leftCellBg:setPosition(10,bgHeight+5)
            backSprie:addChild(leftCellBg)

            local rightCellBg = CCSprite:createWithSpriteFrameName("armyGather_cell2.png")
            rightCellBg:setAnchorPoint(ccp(1,1))
            rightCellBg:setPosition(bgWidth-10,bgHeight+5)
            backSprie:addChild(rightCellBg)

            local iconHeight = 100
            local iconSp = armyGatherVoApi:getLandSp(cellData.landType)
            iconSp:setAnchorPoint(ccp(0.5,1))
            iconSp:setPosition(rightCellBg:getContentSize().width/2,rightCellBg:getContentSize().height-5)
            iconSp:setScale(iconHeight/iconSp:getContentSize().height)
            rightCellBg:addChild(iconSp)

            local targetNameLb = GetTTFLabelWrap(armyGatherVoApi:getLandName(cellData.landType),G_getLS(20,16),CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            targetNameLb:setAnchorPoint(ccp(0.5,1))
            targetNameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight-3)
            rightCellBg:addChild(targetNameLb)

            local memberData = cellData.u
            local targetInfo = armyGatherVoApi:formatLandPos(cellData)

            local ccp1 = ccp(playerVoApi:getMapX(), playerVoApi:getMapY())
            local ccp2 = ccp(targetInfo.x,targetInfo.y)
            local distanceLb1 = GetTTFLabelWrap(getlocal("armyGather_distance",{math.ceil(ccpDistance(ccp1, ccp2))}),G_getLS(20,16),CCSizeMake(targetNameLb:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            distanceLb1:setAnchorPoint(ccp(0.5,1))
            distanceLb1:setPosition(targetNameLb:getPositionX(),targetNameLb:getPositionY()-targetNameLb:getContentSize().height)
            distanceLb1:setColor(G_PropertyColor23)
            rightCellBg:addChild(distanceLb1)

            local posLb = GetTTFLabel(getlocal("collect_scene_loc",{targetInfo.x,targetInfo.y}),G_getLS(20,16))
            posLb:setAnchorPoint(ccp(0.5,1))
            posLb:setPosition(distanceLb1:getPositionX(),distanceLb1:getPositionY()-distanceLb1:getContentSize().height)
            rightCellBg:addChild(posLb)

            local params = {}
            params.posX = leftCellBg:getContentSize().width/2-iconHeight/2
            params.posY = leftCellBg:getContentSize().height-5
            params.headWidth = iconHeight
            params.parent = leftCellBg
            params.pic = memberData[4]
            params.border = memberData[5] or ""
            params.add = memberData[6] or ""
            unionDrillVoApi:addPhoto(params)

            local captainNameLb = GetTTFLabelWrap(memberData[2],G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            captainNameLb:setAnchorPoint(ccp(0.5,1))
            captainNameLb:setPosition(params.posX+iconHeight/2,params.posY-iconHeight-3)
            leftCellBg:addChild(captainNameLb)

            local ccp3 = ccp(playerVoApi:getMapX(), playerVoApi:getMapY())
            local ccp4 = ccp(memberData[7][1], memberData[7][2])
            local distanceLb2 = GetTTFLabelWrap(getlocal("armyGather_distance",{math.ceil(ccpDistance(ccp3, ccp4))}),G_getLS(20,16),CCSizeMake(targetNameLb:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            distanceLb2:setAnchorPoint(ccp(0.5,1))
            distanceLb2:setPosition(captainNameLb:getPositionX(),captainNameLb:getPositionY()-captainNameLb:getContentSize().height)
            distanceLb2:setColor(G_PropertyColor23)
            leftCellBg:addChild(distanceLb2)

            local captainPosLb = GetTTFLabel(getlocal("collect_scene_loc",{memberData[7][1],memberData[7][2]}),G_getLS(20,16))
            captainPosLb:setAnchorPoint(ccp(0.5,1))
            captainPosLb:setPosition(distanceLb2:getPositionX(),distanceLb2:getPositionY()-distanceLb2:getContentSize().height)
            leftCellBg:addChild(captainPosLb)

            local totalTime = cellData.et - cellData.st
            local leftTime = cellData.et-base.serverTime
            local teamStatus
            local leftTimeStr
            if leftTime<=0 then
                teamStatus = 2
                leftTimeStr = ""
            else
                teamStatus = 1
                leftTimeStr = GetTimeStrForFleetSlot(leftTime)
            end

            local leftTimeBar = AddProgramTimer(backSprie,ccp(lineBg:getPositionX(),lineBg:getPositionY() - lineBg:getContentSize().height - 30),11,12,nil,"armyGather_barBg.png","armyGather_bar1.png",13,1,1)
            leftTimeBar:setPercentage((totalTime - leftTime) / totalTime * 100)
            
            local leftTimeLb = GetTTFLabelWrap(getlocal("armyGather_teamStatus_"..teamStatus).." "..leftTimeStr,G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
            leftTimeLb:setPosition(lineBg:getPositionX(),lineBg:getPositionY() - lineBg:getContentSize().height - 30)
            leftTimeLb.startTime = cellData.st
            leftTimeLb.endTime = cellData.et
            leftTimeLb.teamStatus = teamStatus
            leftTimeLb.bar = leftTimeBar
            backSprie:addChild(leftTimeLb,3)

            local troopNumLb = GetTTFLabelWrap(getlocal("armyGather_troopNum",{armyGatherVoApi:getGatherListCurTroop(memberData[1]), cellData.troopNum}),G_getLS(20,16),CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            troopNumLb:setAnchorPoint(ccp(0.5,1))
            troopNumLb:setPosition(bgWidth/2,leftTimeBar:getPositionY()-leftTimeBar:getContentSize().height/2 - 5)
            troopNumLb:setColor(G_weakWarningColor)
            backSprie:addChild(troopNumLb,2)

            if leftTime>0 then
                table.insert(self.teamLeftTimeLb,leftTimeLb)
            end

            -- if G_checkIsSameNumber(memberData[1],playerVoApi:getUid())==true then
            --     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("fireLand_selfHeader.png")
            --     if frame then
            --         titleBg:setDisplayFrame(frame)
            --     end
            -- end

        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function armyGatherListDialog:tick()
    if self.pauseTick==true then
        do return end
    end

    self:refreshGatherPower()

    if self.teamLeftTimeLb then
        local needRemove = {}
        for k,v in pairs(self.teamLeftTimeLb) do
            local totalTime = v.endTime - v.startTime
            local leftTime = v.endTime-base.serverTime
            if v.endTime<=base.serverTime then
                if v.teamStatus ~= 2 then -- 需要刷新数据
                    -- armyGatherVoApi:addNeedRefreshGatherList()
                end
                v:setString(getlocal("armyGather_teamStatus_2"))
                table.insert(needRemove,k)
            else
                v:setString(getlocal("armyGather_teamStatus_"..v.teamStatus).." "..GetTimeStrForFleetSlot(v.endTime-base.serverTime))
                v.bar:setPercentage((totalTime - leftTime) / totalTime * 100)
            end
        end
        local function sortHandler(a,b)
            return a>b
        end
        table.sort(needRemove,sortHandler)
        for k,v in pairs(needRemove) do
            table.remove(self.teamLeftTimeLb,v)
        end
    end
end

function armyGatherListDialog:refreshGatherPower()
    if self.gatherType and self.gatherType == G_landType_acYlc_t3 then
        return
    end

    local leftTime, totalTime, powerNum = armyGatherVoApi:getCdTimeAndValue()

    local function checkMax()
        if armyGatherVoApi:checkPowerMax() then
            self.powerCdBar:setPercentage(100)
            self.cdTimeLb:setString(getlocal("armyGather_powerMax"))
            self.powerNumLb:setString(getlocal("ac_redbagback_lb3",{armyGatherVoApi:getPowerCurNum(), armyGatherVoApi:getPowerMaxNum()}))
            return true
        end
    end

    if self.powerCdBar == nil then
        self.powerCdBar = AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth / 2,self.teamMaxLb:getPositionY() + self.teamMaxLb:getContentSize().height),11,12," ","armyGather_barBg.png","armyGather_bar2.png",13,1,1,nil,18,2)
        self.cdTimeLb = tolua.cast(self.powerCdBar:getChildByTag(12),"CCLabelTTF")

        self.powerCdBar:setPercentage(armyGatherVoApi:getPowerCurNum() / armyGatherVoApi:getPowerMaxNum() * 100)
        self.cdTimeLb:setString(getlocal("armyGather_powerCd", {GetTimeStrForFleetSlot(leftTime), powerNum}))

        local powerFontLb = GetTTFLabel(getlocal("armyGather_powerNum"),G_getLS(22, 18))
        powerFontLb:setAnchorPoint(ccp(1, 0.5))
        powerFontLb:setPosition(self.powerCdBar:getPositionX() - self.powerCdBar:getContentSize().width / 2 - 10, self.powerCdBar:getPositionY())
        self.bgLayer:addChild(powerFontLb)

        G_addSp(self.bgLayer, ccp(powerFontLb:getPositionX()-powerFontLb:getContentSize().width-5,powerFontLb:getPositionY()), "armyGather_power.png", {anchorCcp=ccp(1,0.5)})

        self.powerNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{armyGatherVoApi:getPowerCurNum(), armyGatherVoApi:getPowerMaxNum()}),G_getLS(22, 18))
        self.powerNumLb:setAnchorPoint(ccp(0, 0.5))
        self.powerNumLb:setPosition(self.powerCdBar:getPositionX() + self.powerCdBar:getContentSize().width / 2 + 10, powerFontLb:getPositionY())
        self.bgLayer:addChild(self.powerNumLb)

        local function addPowerHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if armyGatherVoApi:checkPowerMax() == true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyGather_buyPrompt2"),28)
                do return end
            end
            if armyGatherVoApi:checkCanBuyEnergy() == false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienMonster_prompt3"),28)
                do return end
            end
            local costGems = armyGatherVoApi:getBuyCostGems()
            local function buyHandler()
                local function buyCallBack()
                    self:refreshGatherPower()
                end
                armyGatherVoApi:requestGatherBuyEnergy(buyCallBack,costGems)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("armyGather_buyPrompt1",{costGems, armyGatherVoApi:getConfig("buyGet")}),nil,self.layerNum+1)
        end

        self.addPowerItem = GetButtonItem6("ac_common_plus.png",addPowerHandler)
        self.addPowerItem:setAnchorPoint(ccp(1,0.5))
        self.addPowerItem:setPosition(G_VisibleSizeWidth-25, self.powerNumLb:getPositionY())
        self.addPowerItem:setScale(0.8)

        local addMenu = CCMenu:createWithItem(self.addPowerItem)
        addMenu:setPosition(0, 0)
        addMenu:setTouchPriority(-(self.layerNum-1)*20-8)
        self.bgLayer:addChild(addMenu)

        checkMax()
    else
        if checkMax() ~= true then
            if leftTime < 0 then
                leftTime, totalTime, powerNum = armyGatherVoApi:getCdTimeAndValue()
            end
            self.powerCdBar:setPercentage(armyGatherVoApi:getPowerCurNum() / armyGatherVoApi:getPowerMaxNum() * 100)
            self.cdTimeLb:setString(getlocal("armyGather_powerCd", {GetTimeStrForFleetSlot(leftTime), powerNum}))
            self.powerNumLb:setString(getlocal("ac_redbagback_lb3",{armyGatherVoApi:getPowerCurNum(), armyGatherVoApi:getPowerMaxNum()}))
        end
    end

end

function armyGatherListDialog:dispose()
    eventDispatcher:removeEventListener("aGather.teamList.refresh",self.refreshListener)
    
	if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/fireLand/fireLandImage")
    G_rp("public/armyGather/armyGatherImage")
    G_rp("public/acYlc/acYlc")

end
