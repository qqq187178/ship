
-- 火焰岛 军团集结列表
allianceGatherListDialog=commonDialog:new()

function allianceGatherListDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")
    return nc
end

function allianceGatherListDialog:initTableView()

	if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local posY1,posY2 = 93,150
    self.panelLineBg:setVisible(false)

    self.teamLeftTimeLb = {}
    self.memberStatusTb = {}
    self.cellWidth = G_VisibleSizeWidth-40
    self.cellHeight = 200
    self.dataList = fireLandVoApi:getGatherList()
    self.tvNum = SizeOfTable(self.dataList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,posY2+5))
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

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("fireLand_aGather_listInfo1"),getlocal("fireLand_aGather_listInfo2",{fireLandVoApi:getConfig("teamLimit")}),getlocal("fireLand_aGather_listInfo3"),getlocal("fireLand_aGather_listInfo4"),getlocal("fireLand_aGather_listInfo5"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    infoItem:setPosition(25,70)

    self.teamMaxLb = GetTTFLabelWrap("",G_t4,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.teamMaxLb:setAnchorPoint(ccp(0,0.5))
    self.teamMaxLb:setPosition(infoItem:getPositionX()+infoItem:getContentSize().width+10,infoItem:getPositionY())
    self.bgLayer:addChild(self.teamMaxLb)
    self:refreshTeamNum()

    local function showGatherInfo()
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        fireLandVoApi:showAllianceGatherEventDialog(self.layerNum+1)
    end
    local gatherItem = GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",showGatherInfo,1,getlocal("alliance_event_event"),G_getLS(20,16))
    gatherItem:setAnchorPoint(ccp(1,0.5))
    gatherItem:setPosition(G_VisibleSizeWidth-25,infoItem:getPositionY())

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:addChild(gatherItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu)

    local function refreshListener(event,data)
        self:refreshTv()
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("aGather.teamList.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("aGather.teamList.refresh",refreshListener)
    end
end

function allianceGatherListDialog:refreshTeamNum()
    if self.teamMaxLb then
        self.teamMaxLb:setString(getlocal("fireLand_aGather_max",{#self.dataList,fireLandVoApi:getConfig("teamLimit")}))
    end
end

function allianceGatherListDialog:refreshTv()

    self.pauseTick = true

	self.dataList = fireLandVoApi:getGatherList()
    local resetTvPos = false
    if self.tvNum<3 then
        resetTvPos = true
    end
    self.tvNum = SizeOfTable(self.dataList)

    self.teamLeftTimeLb = {}
    self.memberStatusTb = {}
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    if resetTvPos==false then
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
function allianceGatherListDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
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
                    fireLandVoApi:showAllianceGatherTeamDialog(self.layerNum+1,cellData.id)
                end
            end
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("fireLand_gatherCell.png",CCRect(20, 20, 10, 10),cellClick)
            backSprie:setAnchorPoint(ccp(0.5,0))
            backSprie:setTag(1000+idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(self.cellWidth/2,2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local titleBg = CCSprite:createWithSpriteFrameName("fireLand_otherHeader.png")
            titleBg:setAnchorPoint(ccp(0,0))
            titleBg:setPosition(0,bgHeight)
            backSprie:addChild(titleBg)

            local leftTime = cellData.et-base.serverTime
            local teamStatus
            local leftTimeStr
            local flagPic 
            if leftTime<=0 then
                flagPic = "fireLand_ship.png"
                teamStatus = 2
                leftTimeStr = getlocal("fireLand_aGather_status2")
            else
                flagPic = "fireLand_time.png"
                teamStatus = 1
                leftTimeStr = GetTimeStrForFleetSlot(leftTime)
            end

            local teamStatusLb = GetTTFLabelWrap(getlocal("fireLand_aGather_teamType"..teamStatus),G_getLS(20,16),CCSizeMake(titleBg:getContentSize().width/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            teamStatusLb:setAnchorPoint(ccp(0,0.5))
            teamStatusLb:setPosition(20,titleBg:getContentSize().height/2)
            titleBg:addChild(teamStatusLb)

            local leftTimeLb = GetTTFLabelWrap(leftTimeStr,G_getLS(20,16),CCSizeMake(90,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            leftTimeLb:setAnchorPoint(ccp(1,0.5))
            leftTimeLb:setPosition(titleBg:getContentSize().width-50,titleBg:getContentSize().height/2)
            leftTimeLb.endTime = cellData.et
            leftTimeLb.teamStatus = teamStatus
            titleBg:addChild(leftTimeLb)
            if leftTime>0 then
                table.insert(self.teamLeftTimeLb,leftTimeLb)
            end

            local leftFlagSp = CCSprite:createWithSpriteFrameName(flagPic)
            leftFlagSp:setAnchorPoint(ccp(1,0.5))
            leftFlagSp:setPosition(leftTimeLb:getPositionX()-leftTimeLb:getContentSize().width-5,leftTimeLb:getPositionY())
            titleBg:addChild(leftFlagSp)

            local iconSp = fireLandVoApi:getLandSp(G_landType_fireLand)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(20,bgHeight/2)
            iconSp:setScale(110/iconSp:getContentSize().height)
            backSprie:addChild(iconSp)

            local targetInfo = fireLandVoApi:getLandInfo(cellData.landType)
            local posLb = GetTTFLabel(getlocal("collect_scene_loc",{targetInfo.x,targetInfo.y}),G_t4)
            posLb:setAnchorPoint(ccp(0.5,0))
            posLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()/2,5)
            backSprie:addChild(posLb)

            local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("fireLand_teamBg.png",CCRect(0, 0, 2, 26),function()end)
            nameBg:setAnchorPoint(ccp(0,1))
            nameBg:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()+20,bgHeight-10)
            backSprie:addChild(nameBg)

            local captainStr = getlocal("fireLand_aGather_captain",{cellData.u[1][2]}).."  "..getlocal("ac_yurenjie_lab17",{#cellData.u,fireLandVoApi:getConfig("massNumLimit")})
            local captainLb = GetTTFLabelWrap(captainStr,G_getLS(20,16),CCSizeMake(nameBg:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            captainLb:setAnchorPoint(ccp(0,0.5))
            captainLb:setPosition(15,nameBg:getContentSize().height/2)
            nameBg:addChild(captainLb)

            local memberPosX = nameBg:getPositionX()
            local memberPosY = nameBg:getPositionY() - nameBg:getContentSize().height - 10
            local iconHeight = 80
            self.memberStatusTb[index] = {}
            for k=1,fireLandVoApi:getConfig("massNumLimit") do

            	if cellData.u and cellData.u[k] then
            		local memberData = cellData.u[k]
            		local params = {}
                    params.posX = memberPosX+(k-1)*(iconHeight+10)
                    params.posY = memberPosY
                    params.headWidth = iconHeight
                    params.parent = backSprie
                    params.pic = memberData[4]
                    params.border = memberData[5] or ""
                    params.add = memberData[6] or ""
                    unionDrillVoApi:addPhoto(params)

                    local statusStr = fireLandVoApi:getMemberSlotStatus(memberData[7] or 0)
                    local statusLb = GetTTFLabelWrap(statusStr,16,CCSizeMake(iconHeight,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    statusLb:setAnchorPoint(ccp(0.5,0))
                    statusLb:setPosition(params.posX+params.headWidth/2,3)
                    backSprie:addChild(statusLb)
                    if k>1 then
                        self.memberStatusTb[index][k] = statusLb
                    end

                    local lvLb = GetTTFLabel(G_LV()..memberData[3],G_getLS(20,16))
                    lvLb:setAnchorPoint(ccp(1,0))
                    lvLb:setPosition(params.posX+params.headWidth-3,params.posY-params.headWidth+3)
                    backSprie:addChild(lvLb)

                    if G_checkIsSameNumber(memberData[1],playerVoApi:getUid())==true then
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("fireLand_selfHeader.png")
                        if frame then
                            titleBg:setDisplayFrame(frame)
                        end
                    end
            	else
            		local memberSp = CCSprite:createWithSpriteFrameName("fireLand_selectShip.png")
		            memberSp:setAnchorPoint(ccp(0,1))
		            memberSp:setPosition(memberPosX+(k-1)*(iconHeight+10),memberPosY)
		            memberSp:setScale(iconHeight/memberSp:getContentSize().height)
		            backSprie:addChild(memberSp)

                    local addSp = CCSprite:createWithSpriteFrameName("fireLand_add.png")
                    addSp:setPosition(getCenterPoint(memberSp))
                    memberSp:addChild(addSp)
            	end

            end

        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function allianceGatherListDialog:tick()
    if self.pauseTick==true then
        do return end
    end
    if self.memberStatusTb then
        for k,v in pairs(self.memberStatusTb) do
            local cellData = self.dataList[k]
            if cellData then
                for kk,vv in pairs(v) do
                    local memberData = cellData.u[kk]
                    if memberData==nil then
                        do return end
                    else
                        local str = fireLandVoApi:getMemberSlotStatus(memberData[7] or 0)
                        vv:setString(str)
                    end
                end
            end
        end
    end
    if self.teamLeftTimeLb then
        local needRemove = {}
        for k,v in pairs(self.teamLeftTimeLb) do
            if v.endTime<=base.serverTime then
                if v.teamStatus ~= 2 then -- 需要刷新数据
                    fireLandVoApi:addNeedRefreshGatherList()
                end
                v:setString(getlocal("fireLand_aGather_status2"))
                table.insert(needRemove,k)
            else
                v:setString(GetTimeStrForFleetSlot(v.endTime-base.serverTime))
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

function allianceGatherListDialog:dispose()
    eventDispatcher:removeEventListener("aGather.teamList.refresh",self.refreshListener)
    
	if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/fireLand/fireLandImage.plist")
    spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")
end
