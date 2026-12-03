
-- 军团集结 队伍信息
armyGatherTeamDialog=commonDialog:new()

function armyGatherTeamDialog:new(teamInfo, detailInfo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.teamStatus = nil
    nc.teamInfo = teamInfo 
    nc.detailInfo = detailInfo

    nc.memberStatusTb = {}
    nc.teamLeftTimeLb = nil

    G_ap("public/armyGather/armyGatherImage")
    return nc
end

function armyGatherTeamDialog:initTableView()

    self.panelLineBg:setVisible(false)

    self:initTeamDetailInfo()

    self:initTotalTroop()

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local function refreshListener(event,data)
        if data.sType==131 then -- 队长解散
            if armyGatherVoApi:getGatherTeamInfo(armyGatherVoApi:getTeamId(self.teamInfo))==nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt3"),28)
                self:close2()
            end
        elseif data.sType==132 or data.sType==133 then -- 有人加入或离开
            if data and data.teamId==armyGatherVoApi:getTeamId(self.teamInfo) then
                local promptIdx = 1 -- 加入了新人
                if data.sType==133 then -- 有人离开
                    promptIdx = 2
                    if data.targetUid==playerVoApi:getUid() then
                        promptIdx = 4
                        self:close2()
                    else
                        self:refreshInfo()
                    end
                else
                    self:refreshInfo()
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_roomPrompt"..promptIdx),28)
            end
        else
            if armyGatherVoApi:getGatherTeamInfo(armyGatherVoApi:getTeamId(self.teamInfo))==nil then -- 检查队伍是否解散
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fireLand_gatherEndPrompt",{fireLandVoApi:getConfig("minNums")}),true,self.layerNum)
                self:close2()
            else
                self:refreshInfo()
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("aGather.teamInfo.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("aGather.teamInfo.refresh",refreshListener)
    end
end

function armyGatherTeamDialog:refreshPartnerData()
    self.detailInfo = armyGatherVoApi:getTeamDetailData()
    self.partnerData = self.detailInfo.partner
    self.tvNum = SizeOfTable(self.partnerData)
end

function armyGatherTeamDialog:initTeamDetailInfo()

    self.teamDetailBg = LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_black.png",CCRect(14, 14, 2, 2),function()end)
    self.teamDetailBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, 135))
    self.teamDetailBg:setAnchorPoint(ccp(0.5,1))
    self.teamDetailBg:setIsSallow(false)
    self.teamDetailBg:setTouchPriority(-(self.layerNum-1)*20-5)
    self.teamDetailBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 100)
    self.bgLayer:addChild(self.teamDetailBg)

    local backSprie = self.teamDetailBg
    local cellData = self.teamInfo

    local bgWidth = self.teamDetailBg:getContentSize().width
    local bgHeight = self.teamDetailBg:getContentSize().height

    local lineBg = CCSprite:createWithSpriteFrameName("armyGather_arrowLine.png")
    lineBg:setAnchorPoint(ccp(0.5,1))
    lineBg:setPosition(bgWidth/2,bgHeight-15)
    backSprie:addChild(lineBg)

    local vsIcon = CCSprite:createWithSpriteFrameName("armyGather_vs.png")
    vsIcon:setAnchorPoint(ccp(0.5,0.5))
    vsIcon:setPosition(getCenterPoint(lineBg))
    lineBg:addChild(vsIcon)

    local memberData = cellData.u
    local targetInfo = armyGatherVoApi:formatLandPos(cellData)

    local function clickCellHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            armyGatherVoApi:worldFocusPos(memberData[7][1],memberData[7][2])
        elseif tag == 12 then
            armyGatherVoApi:worldFocusPos(targetInfo.x,targetInfo.y)
        end
    end

    local leftCellBg = LuaCCSprite:createWithSpriteFrameName("armyGather_cell1.png",clickCellHandler)
    leftCellBg:setAnchorPoint(ccp(0,1))
    leftCellBg:setPosition(10,bgHeight+5)
    leftCellBg:setTouchPriority(-(self.layerNum-1)*20-6)
    leftCellBg:setTag(11)
    backSprie:addChild(leftCellBg)

    local rightCellBg = LuaCCSprite:createWithSpriteFrameName("armyGather_cell2.png",clickCellHandler)
    rightCellBg:setAnchorPoint(ccp(1,1))
    rightCellBg:setPosition(bgWidth-10,bgHeight+5)
    rightCellBg:setTouchPriority(-(self.layerNum-1)*20-6)
    rightCellBg:setTag(12)
    backSprie:addChild(rightCellBg)

    local iconHeight = 100
    local iconSp = armyGatherVoApi:getLandSp(self.teamInfo.landType)
    iconSp:setAnchorPoint(ccp(0.5,1))
    iconSp:setPosition(rightCellBg:getContentSize().width/2,rightCellBg:getContentSize().height-5)
    iconSp:setScale(iconHeight/iconSp:getContentSize().height)
    rightCellBg:addChild(iconSp)

    local targetNameLb = GetTTFLabelWrap(armyGatherVoApi:getLandName(self.teamInfo.landType),G_getLS(20,16),CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    targetNameLb:setAnchorPoint(ccp(0.5,1))
    targetNameLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconHeight-3)
    rightCellBg:addChild(targetNameLb)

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
    G_labelAddUnderLine(posLb)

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
    G_labelAddUnderLine(captainPosLb)

    local totalTime = cellData.et - cellData.st
    local leftTime = cellData.et-base.serverTime
    local leftTimeStr
    if leftTime<=0 then
        self.teamStatus = 2
        leftTimeStr = ""
    else
        self.teamStatus = 1
        leftTimeStr = GetTimeStrForFleetSlot(leftTime)
    end

    local leftTimeBar = AddProgramTimer(backSprie,ccp(lineBg:getPositionX(),lineBg:getPositionY() - lineBg:getContentSize().height - 30),11,12,nil,"armyGather_barBg.png","armyGather_bar1.png",13,1,1)
    leftTimeBar:setPercentage((totalTime - leftTime) / totalTime * 100)
    
    self.teamLeftTimeLb = GetTTFLabelWrap(getlocal("armyGather_teamStatus_"..self.teamStatus).." "..leftTimeStr,G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.teamLeftTimeLb:setAnchorPoint(ccp(0.5,0.5))
    self.teamLeftTimeLb:setPosition(lineBg:getPositionX(),lineBg:getPositionY() - lineBg:getContentSize().height - 30)
    self.teamLeftTimeLb.startTime = cellData.st
    self.teamLeftTimeLb.endTime = cellData.et
    self.teamLeftTimeLb.bar = leftTimeBar
    backSprie:addChild(self.teamLeftTimeLb,3)

    local troopNumLb = GetTTFLabelWrap(getlocal("armyGather_troopNum",{armyGatherVoApi:getGatherListCurTroop(memberData[1]), cellData.troopNum}),G_getLS(20,16),CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    troopNumLb:setAnchorPoint(ccp(0.5,1))
    troopNumLb:setPosition(bgWidth/2,leftTimeBar:getPositionY()-leftTimeBar:getContentSize().height/2 - 5)
    troopNumLb:setColor(G_weakWarningColor)
    backSprie:addChild(troopNumLb,2)

end

-- 初始化全体部队
function armyGatherTeamDialog:initTotalTroop()
    local function showTroopDetail()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        armyGatherVoApi:showTroopDetailSD(self.layerNum+1,self,self.detailInfo.totaltroops)
    end

    local totalTroopBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),showTroopDetail)
    totalTroopBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 130))
    totalTroopBg:setAnchorPoint(ccp(0.5,1))
    totalTroopBg:setIsSallow(false)
    totalTroopBg:setTouchPriority(-(self.layerNum-1)*20-5)
    totalTroopBg:setPosition(G_VisibleSizeWidth/2,self.teamDetailBg:getPositionY()-self.teamDetailBg:getContentSize().height - 60)
    totalTroopBg:setOpacity(0)
    self.bgLayer:addChild(totalTroopBg)

    local fleetNum = 6
    local troopData = self.detailInfo.totaltroops
    local fleetWidth = totalTroopBg:getContentSize().width / fleetNum
    local posXTb = G_getIconSequencePosx(1, fleetWidth, 0, fleetNum)
    self.totalFleetNumLb = {}
    for k = 1, fleetNum, 1 do
        local v = troopData and troopData.troops and troopData.troops[k] or nil
        local fleetSp, numStr
        if v and v[1] and v[2] then
            fleetSp = tankVoApi:getFleetPicSp(v[1],function()end,4)
            numStr = getlocal("ac_redbagback_lb3",{FormatNumber(v[2]), FormatNumber(armyGatherVoApi:getTeamTroopMaxNum())})
        else
            fleetSp = CCSprite:createWithSpriteFrameName("armyGather_empty.png")
            numStr = ""
        end

        fleetSp:setAnchorPoint(ccp(0, 1))
        fleetSp:setPosition(posXTb[k]+10, totalTroopBg:getContentSize().height - 5)
        fleetSp:setScale((fleetWidth-20) / fleetSp:getContentSize().width)
        totalTroopBg:addChild(fleetSp)

        local fleetNumLb = GetTTFLabelWrap(numStr,G_getLS(20,16),CCSizeMake(fleetWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        fleetNumLb:setAnchorPoint(ccp(0.5,1))
        fleetNumLb:setPosition(fleetSp:getPositionX() + fleetSp:getContentSize().width*fleetSp:getScale()/2, fleetSp:getPositionY() - fleetSp:getContentSize().height*fleetSp:getScale() - 5)
        totalTroopBg:addChild(fleetNumLb)
        self.totalFleetNumLb[k] = fleetNumLb
    end

    self:refreshPartnerData()
    self:refreshViewFlag()

    local posY1, posY2 = totalTroopBg:getPositionY()-totalTroopBg:getContentSize().height-20,120
    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 125
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,posY1-posY2-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,posY2+5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self:refreshBottomBtn(true)

    local nullStr = getlocal("armyGather_partnerPrompt")
    if self.teamStatus == 2 then
        local tipIdx = self.viewFlag and (7 + self.viewFlag) or 10
        nullStr = getlocal("armyGather_operatePrompt"..tipIdx)
    end

    self.nullLb = GetTTFLabelWrap(nullStr,G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.nullLb:setAnchorPoint(ccp(0.5,0.5))
    self.nullLb:setPosition(G_VisibleSizeWidth/2, posY2+5+(posY1-posY2-10)/2)
    self.bgLayer:addChild(self.nullLb)
    if self.tvNum > 0 then
        self.nullLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyGatherTeamDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local posX = 15
        local headWidth = 80
        local index = idx+1
        local userVo = self.partnerData[index].info
        local troopData = self.partnerData[index].troop

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("armyGather_black.png", CCRect(14, 14, 2, 2),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-10,self.cellHeight-5))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        
        if userVo then

            local userId = userVo[1]
            local userName = userVo[2]
            local userLv = userVo[3]
            local userHeadPic = userVo[4]
            local userHeadBorder = userVo[5]
            local userHeadAdd = userVo[6]
            local userArriveTime = userVo[8] or 0

            local params = {}
            params.posX = posX
            params.posY = bgHeight/2+headWidth/2
            params.headWidth = headWidth
            params.parent = backSprie
            params.pic = userHeadPic
            params.border = userHeadBorder
            params.add = userHeadAdd
            unionDrillVoApi:addPhoto(params)
            
            local nameLb = GetTTFLabelWrap(userName,G_getLS(20,16),CCSizeMake(125,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(posX+headWidth+5,bgHeight/2+headWidth/2+3)
            nameLb:setColor(G_ColorEquipGreen)
            backSprie:addChild(nameLb)

            local memberStatusStr = armyGatherVoApi:getMemberSlotStatus(userArriveTime,true)
            local memberStatusLb = GetTTFLabelWrap(memberStatusStr,G_getLS(20,16),CCSizeMake(nameLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            memberStatusLb:setAnchorPoint(ccp(0,0))
            memberStatusLb:setPosition(nameLb:getPositionX(),bgHeight/2-headWidth/2-3)
            backSprie:addChild(memberStatusLb)
            self.memberStatusTb[index] = memberStatusLb

            local oneRowNum = 3
            local iconWidth = 40
            local numWidth = 60
            local posXTb = G_getIconSequencePosx(1, (iconWidth+10+numWidth), nameLb:getPositionX()+nameLb:getContentSize().width+10, oneRowNum)
            local posY = self.cellHeight - 13
            local totalTroops = self.detailInfo.totaltroops.troops
            for k = 1, 6, 1 do
                local v = totalTroops[k]
                local pv = troopData[k]
                local fleetSp, numStr
                if v and v[1] then
                    fleetSp = tankVoApi:getFleetPicSp(v[1],function()end,4)
                    numStr = FormatNumber(pv and pv[2] or 0)
                else
                    fleetSp = CCSprite:createWithSpriteFrameName("armyGather_empty.png")
                    numStr = ""
                end

                fleetSp:setAnchorPoint(ccp(0, 1))
                fleetSp:setPosition(posXTb[(k-1)%3+1], posY)
                fleetSp:setScale(iconWidth / fleetSp:getContentSize().width)
                backSprie:addChild(fleetSp)

                local fleetNumLb = GetTTFLabelWrap(numStr,G_getLS(20,16),CCSizeMake(numWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                fleetNumLb:setAnchorPoint(ccp(0,0.5))
                fleetNumLb:setPosition(fleetSp:getPositionX() + iconWidth + 5, fleetSp:getPositionY() - iconWidth/2)
                backSprie:addChild(fleetNumLb)
                if k == 3 then
                    posY = posY - 53
                end
            end

            if self.viewFlag~=3 then
                local btnStatus = 0 -- 按钮状态：0=无 1=踢出 2=离开 3=邀请
                local btnPic,btnPic2 = nil,nil,nil,nil
                if self.viewFlag==1 then -- 我是队长
                    btnStatus = 1
                    btnPic = "armyGather_remove.png"
                else
                    if tonumber(userVo[1])==tonumber(playerVoApi:getUid()) then -- 是我自己显示操作
                        btnStatus = 2
                        btnPic = "armyGather_leave.png"
                        btnPic2 = "armyGather_go.png"
                    end
                end

                if btnStatus>0 then

                    local btnMenu = CCMenu:create()
                    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                    btnMenu:setPosition(ccp(0,0))
                    backSprie:addChild(btnMenu)

                    local function operateHandler(tag)
                        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if self:checkCanOperate() == false then
                                do return end
                            end
                            if tag==1 then -- 踢出
                                local function confirm()
                                    local function operateCallBack()
                                        self:refreshInfo()
                                    end
                                    armyGatherVoApi:requestGatherRemovePartner(operateCallBack,userId,self.teamInfo)
                                end
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("armyGather_operatePrompt5",{armyGatherVoApi:getConfig("kickCD")}),nil,99)
                            elseif tag==2 then -- 退出
                                local function confirm()
                                    local function operateCallBack()
                                        self:close()
                                    end
                                    armyGatherVoApi:requestGatherExit(operateCallBack,self.teamInfo)
                                end
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("armyGather_operatePrompt6"),nil,99)
                            elseif tag==3 then -- 前往大地图
                                G_closeAllCommonDialog()
                                if mainUI then
                                    mainUI:changeToWorld()
                                end
                            end
                        end
                    end
                    local operateItem1
                    if btnPic then
                        operateItem1=GetButtonItem6(btnPic,operateHandler)
                        operateItem1:setAnchorPoint(ccp(1,0.5))
                        operateItem1:setPosition(bgWidth-10,bgHeight/2)
                        btnMenu:addChild(operateItem1)
                        operateItem1:setTag(btnStatus)
                    end
                    if btnPic2 then
                        operateItem1:setPositionY(bgHeight*3/4)
                        local operateItem2=GetButtonItem6(btnPic2,operateHandler)
                        operateItem2:setAnchorPoint(ccp(1,0.5))
                        operateItem2:setPosition(bgWidth-10,bgHeight/4)
                        btnMenu:addChild(operateItem2)
                        operateItem2:setTag(3)
                    end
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

function armyGatherTeamDialog:checkCanOperate()
    if armyGatherVoApi:getTeamStatus(self.teamInfo) ~= 1 then
        local str = getlocal("fireLand_aGather_prompt3")
        if self.tvNum and self.tvNum <= 0 then
            local tipIdx = self.viewFlag and (7 + self.viewFlag) or 10
            str = getlocal("armyGather_operatePrompt"..tipIdx)
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
        return false
    end
    return true
end

function armyGatherTeamDialog:operateHandler(oType)
    if self:checkCanOperate() == false then
        do return end
    end
    if oType == 1 then
        local function dissolveCallBack()
            eventDispatcher:dispatchEvent("aGather.teamList.refresh",{})
            self:close()
        end
        armyGatherVoApi:requestGatherDissolve(dissolveCallBack,self.teamInfo)
    elseif oType == 2 then
        armyGatherVoApi:inviteUserHandler(self.teamInfo)
    elseif oType == 3 then
        local targetData = G_clone(self.teamInfo)
        targetData.gatherTeamId = armyGatherVoApi:getTeamId(targetData)
        targetData.troops = G_clone(self.detailInfo.totaltroops and self.detailInfo.totaltroops.troops or {})
        armyGatherVoApi:showAttackEditTroopsDialog(self.layerNum+1, targetData)
    end
end

function armyGatherTeamDialog:refreshBottomBtn(initFlag)

    local oldFlag = self.viewFlag
    self:refreshViewFlag()
    if oldFlag ~= self.viewFlag or initFlag == true then

        if self.btnMenu ~= nil then
            self.btnMenu:removeFromParentAndCleanup(true)
            self.btnMenu = nil
        end

        self.btnMenu = CCMenu:create()
        self.btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
        self.btnMenu:setPosition(ccp(0,0))
        self.bgLayer:addChild(self.btnMenu)

        local function btnHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:operateHandler(tag)
        end

        if self.viewFlag == 1 then
            local dismissItem=GetButtonItem6("newUI_btn2.png",btnHandler,getlocal("armyGather_dismissTeam"),G_getLS(20,16))
            dismissItem:setAnchorPoint(ccp(0.5,0.5))
            dismissItem:setPosition(G_VisibleSizeWidth/4,60)
            self.btnMenu:addChild(dismissItem)
            dismissItem:setTag(1)

            local inviteItem=GetButtonItem6("newUI_btn1.png",btnHandler,getlocal("armyGather_inviteTeam"),G_getLS(20,16))
            inviteItem:setAnchorPoint(ccp(0.5,0.5))
            inviteItem:setPosition(G_VisibleSizeWidth*3/4,60)
            self.btnMenu:addChild(inviteItem)
            inviteItem:setTag(2)
        elseif self.viewFlag == 3 then
            local joinItem=GetButtonItem6("newUI_btn1.png",btnHandler,getlocal("newguide3_join"),G_getLS(20,16))
            joinItem:setAnchorPoint(ccp(0.5,0.5))
            joinItem:setPosition(G_VisibleSizeWidth/2,60)
            self.btnMenu:addChild(joinItem)
            joinItem:setTag(3)
        end
    end
end

-- 刷新队伍状态及剩余时间
function armyGatherTeamDialog:refreshTeamStatusLb()
    -- if self.teamStatusLb then
    --     local status,statusStr,statusLeftTime = fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)
    --     self.teamStatusLb:setString(statusStr.." "..(status==1 and GetTimeStrForFleetSlot(statusLeftTime) or ""))
    -- end
end

-- 刷新成员状态及剩余时间
function armyGatherTeamDialog:refreshMemberStatusLb()
    if self.memberStatusTb then
        for k,v in pairs(self.memberStatusTb) do
            if self.partnerData[k] and self.partnerData[k].info[7] then
                local str = armyGatherVoApi:getMemberSlotStatus(self.partnerData[k].info[8] or 0,true)
                v:setString(str)
            else
                do return end
            end
        end
    end
end

function armyGatherTeamDialog:refreshTv()
    local resetTvPos = true
    if self.tvNum < 4 then
        resetTvPos = false
    end
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    if resetTvPos==true then
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.tvNum > 0 then
        self.nullLb:setVisible(false)
    else
        self.nullLb:setVisible(true)
    end
end

function armyGatherTeamDialog:refreshTotalTroop()
    local troopData = self.detailInfo.totaltroops
    if troopData.troops then
        for k, v in pairs(troopData.troops) do
            if v[1] then
                self.totalFleetNumLb[k]:setString(getlocal("ac_redbagback_lb3",{FormatNumber(v[2]), FormatNumber(armyGatherVoApi:getTeamTroopMaxNum())}))
            end
        end
    end
end

function armyGatherTeamDialog:refreshInfo(noResetData)

    self.pauseTick = true

    if noResetData~=true then
        self:refreshPartnerData()
    end

    self:refreshBottomBtn()    

    self:refreshTotalTroop()

    self:refreshTv()

    -- self:refreshTeamStatusLb()

    if self.viewFlag~=3 then
        if self.joinItem then
            self.joinItem:setEnabled(false)
            self.joinItem:setVisible(false)
        end
        if self.inviteItem then
            self.inviteItem:setEnabled(true)
            self.inviteItem:setVisible(true)
        end
        if self.byeItem then
            self.byeItem:setEnabled(true)
            self.byeItem:setVisible(true)
        end
    else
        if self.joinItem then
            self.joinItem:setEnabled(true)
            self.joinItem:setVisible(true)
        end
        if self.inviteItem then
            self.inviteItem:setEnabled(false)
            self.inviteItem:setVisible(false)
        end
        if self.byeItem then
            self.byeItem:setEnabled(false)
            self.byeItem:setVisible(false)
        end
    end

    self.pauseTick = nil
end

function armyGatherTeamDialog:tick()
    if self.pauseTick==true then
        do return end
    end
    local newStatus = self.teamStatus
    if self.teamLeftTimeLb and tolua.cast(self.teamLeftTimeLb, "CCLabelTTF") then
        local v = self.teamLeftTimeLb
        local totalTime = v.endTime - v.startTime
        local leftTime = v.endTime-base.serverTime
        if v.endTime<=base.serverTime then
            newStatus = 2
            if self.tvNum and self.tvNum <= 0 then
                v:setString("")
            else
                v:setString(getlocal("armyGather_teamStatus_"..newStatus))
            end
        else
            v:setString(getlocal("armyGather_teamStatus_"..newStatus).." "..GetTimeStrForFleetSlot(v.endTime-base.serverTime))
            v.bar:setPercentage((totalTime - leftTime) / totalTime * 100)
        end
    end
    if newStatus ~= self.teamStatus then
        self.teamStatus = newStatus
        self.successFlag = 0
    end
    if self.teamStatus == 2 then
        self:checkGatherIsSuccess()
        do return end
    end
    self:refreshMemberStatusLb()
end

function armyGatherTeamDialog:checkGatherIsSuccess()
    if self.successFlag then
        if self.successFlag < 3 then
            self.successFlag = self.successFlag + 1
        else
            self.successFlag = nil
            self.pauseTick=true
            local function queueCallBack()
                self.pauseTick = nil
                local teamId = armyGatherVoApi:getTeamId(self.teamInfo)
                if teamId == nil or (teamId and armyGatherVoApi:getAllGatherSlot(tostring(teamId)) == nil) then
                    local tipIdx = self.viewFlag and (7 + self.viewFlag) or 10
                    G_closeAllCommonDialog()
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("armyGather_operatePrompt"..tipIdx),nil,4)
                end
            end
            local param3
            if self.teamInfo.landType == G_landType_acYlc_t3 then
                param3 = {isGather = 10}
            elseif self.teamInfo.landType == G_landType_YbtzMonster then
                param3 = {isGather = 13}
            end
            armyGatherVoApi:requestGatherGetQueue(queueCallBack, true, param3)
        end
    end
end

-- 检查集结结束时是否只有队长一个人，是就解散
-- function armyGatherTeamDialog:checkGatherTimeEnd()
--     local status = fireLandVoApi:getTeamStatusAndLeftTime(self.teamInfo)
--     if self.teamStatus~=status then
--         self.teamStatus = status
--         fireLandVoApi:addNeedRefreshGatherList()
--         do return false end
--     end
--     do return true end
-- end

function armyGatherTeamDialog:refreshViewFlag()
    self.viewFlag = 3 -- 查看状态： 1=队长 2=队员 3=其他人
    if armyGatherVoApi:getTeamId(self.teamInfo)==playerVoApi:getUid() then
        self.viewFlag = 1
    else
        if self.partnerData then
            for k,v in pairs(self.partnerData) do
                if v.info[1]==playerVoApi:getUid() then
                    self.viewFlag = 2
                    do break end
                end
            end
        end
    end
end

function armyGatherTeamDialog:close(flag)
    self:close2()
end

function armyGatherTeamDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function armyGatherTeamDialog:dispose()
    eventDispatcher:removeEventListener("aGather.teamInfo.refresh",self.refreshListener)

    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/armyGather/armyGatherImage")
end
