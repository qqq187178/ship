-- 火焰岛主界面
fireLandMainDialog=commonDialog:new()

function fireLandMainDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")

    spriteController:addPlist("public/killRace/killRaceImage.plist")
    spriteController:addTexture("public/killRace/killRaceImage.pvr.ccz")
    
    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:addPlist("public/peakArena/peakArenaImage.plist")
    spriteController:addTexture("public/peakArena/peakArenaImage.pvr.ccz")

    spriteController:addPlist("public/acZlhk/acZlhkImages.plist")
    spriteController:addTexture("public/acZlhk/acZlhkImages.pvr.ccz")

	return nc
end

function fireLandMainDialog:dispose()

    base:removeFromNeedRefresh(self)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    spriteController:removePlist("public/fireLand/fireLandImage.plist")
    spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")

    spriteController:removePlist("public/killRace/killRaceImage.plist")
    spriteController:removeTexture("public/killRace/killRaceImage.pvr.ccz")

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:removePlist("public/peakArena/peakArenaImage.plist")
    spriteController:removeTexture("public/peakArena/peakArenaImage.pvr.ccz")

    spriteController:removePlist("public/acZlhk/acZlhkImages.plist")
    spriteController:removeTexture("public/acZlhk/acZlhkImages.pvr.ccz")

    spriteController:removeTexture("public/fireLand/fireLand_buildBg.jpg")
end

function fireLandMainDialog:initTableView()

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/fireLand/fireLand_buildBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-83)
    self.bgLayer:addChild(topBg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        fireLandVoApi:showInfoAndRewardDialog(self.layerNum+1,self)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    infoItem:setPosition(15,G_VisibleSizeHeight-120)
    infoItem:setScale(0.9)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,5)

    self:initContent()

	return self.bgLayer
end

function fireLandMainDialog:initContent()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    local targetInfo = fireLandVoApi:getLandInfo(G_landType_fireLand)

    local buildIconSp = fireLandVoApi:getLandSp(G_landType_fireLand)
    buildIconSp:setAnchorPoint(ccp(0,0.5))
    buildIconSp:setPosition(35,G_VisibleSizeHeight-180)
    self.contentBg:addChild(buildIconSp)

    local function focusHandler()
        self:close()
        if mainUI then
            mainUI:changeToWorld()
        end
        worldScene:focus(targetInfo.x,targetInfo.y)
    end
    local buildTouchSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),focusHandler)
    buildTouchSp:setContentSize(CCSizeMake(buildIconSp:getContentSize().width+50,buildIconSp:getContentSize().height+50))
    buildTouchSp:setPosition(buildIconSp:getPositionX()+buildIconSp:getContentSize().width/2,buildIconSp:getPositionY()-30)
    buildTouchSp:setTouchPriority(-(self.layerNum-1)*20-5)
    buildTouchSp:setVisible(false)
    self.contentBg:addChild(buildTouchSp)

    local posLb = GetTTFLabel(getlocal("collect_scene_loc",{targetInfo.x,targetInfo.y}),G_t5)
    posLb:setAnchorPoint(ccp(0.5,1))
    posLb:setPosition(buildIconSp:getPositionX()+buildIconSp:getContentSize().width*buildIconSp:getScale()/2,buildIconSp:getPositionY()-buildIconSp:getContentSize().height*buildIconSp:getScale()/2)
    self.contentBg:addChild(posLb)

    local lineLb = GetTTFLabel("___",G_t5)
    lineLb:setAnchorPoint(ccp(0.5,0))
    lineLb:setPosition(posLb:getPositionX(),posLb:getPositionY()-posLb:getContentSize().height-5)
    lineLb:setScaleX(posLb:getContentSize().width/lineLb:getContentSize().width)
    self.contentBg:addChild(lineLb)

    self.fireLandStatusLb = GetTTFLabelWrap("",G_getLS(18,16),CCSizeMake(buildTouchSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.fireLandStatusLb:setAnchorPoint(ccp(0.5,1))
    self.fireLandStatusLb:setPosition(posLb:getPositionX(),posLb:getPositionY()-posLb:getContentSize().height-5)
    self.fireLandStatusLb:setColor(G_ColorEquipGreen)
    self.contentBg:addChild(self.fireLandStatusLb)

    local startDate,endDate = fireLandVoApi:getOpenDate()
    local startTime,endTime,zeroTime = fireLandVoApi:getBattleOpenTime()
    local activityFontStr = getlocal("activity_timeLabel").."\n"..getlocal("dailyAnswer_tab1_time",{G_getDateStr(startDate,true,true),G_getDateStr(endDate,true,true)})
    activityFontStr = activityFontStr.."      "..getlocal("dailyAnswer_tab1_time",{GetTimeStrHourAndMin(startTime-zeroTime),GetTimeStrHourAndMin(endTime-zeroTime)})
    local activityFontLb = GetTTFLabelWrap(activityFontStr,G_getLS(20,16),CCSizeMake(380,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    activityFontLb:setAnchorPoint(ccp(0.5,1))
    activityFontLb:setPosition(430,G_VisibleSizeHeight-105)
    activityFontLb:setColor(G_subTitleColor)
    self.contentBg:addChild(activityFontLb)

    local labelViewPosX = 250
    local labelViewPosY = G_VisibleSizeHeight-253
    G_addLabelView(self.contentBg, self.layerNum, ccp(labelViewPosX,labelViewPosY), 
        CCSizeMake(360,160-activityFontLb:getContentSize().height-15), getlocal("fireLand_desc",{fireLandVoApi:getConfig("openTime")[1],fireLandVoApi:getConfig("openTime")[2]}), {fontsize=G_getLS(20,16)})

    local function operateHandler(tag)
        PlayEffect(audioCfg.mouseClick)
        if tag==101 then
            fireLandVoApi:showFireLandReportDialog(self.layerNum+1)
        else
            fireLandVoApi:showFireLandExchangeSD(self.layerNum+1,self)
        end
    end

    local reportItem=GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",operateHandler,nil,getlocal("fireLand_reportBtn"),G_getLS(20,16))
    reportItem:setAnchorPoint(ccp(0,1))
    reportItem:setPosition(labelViewPosX+25,labelViewPosY-15)

    local exchangeItem=GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",operateHandler,nil,getlocal("fireLand_exchangeBtn"),G_getLS(20,16))
    exchangeItem:setAnchorPoint(ccp(0,1))
    exchangeItem:setPosition(reportItem:getPositionX()+reportItem:getContentSize().width+60,reportItem:getPositionY())

    local btnMenu=CCMenu:createWithItem(reportItem)
    btnMenu:addChild(exchangeItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    self.contentBg:addChild(btnMenu,2)
    reportItem:setTag(101)
    
    local function initTv1(parent,dataTb)
        local cellWidth = parent:getContentSize().width-50
        local cellNum = SizeOfTable(dataTb)
        if cellNum>0 then

            local function getCellHeight(num)
                local height = 50 + 115 + 10
                if num>1 then
                    height = height + math.ceil((num - 1)/2) * (115 + 10)
                end
                return height
            end

            local listTv
            -- 显示部队列表
            local function showTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return cellNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(cellWidth,getCellHeight(#dataTb[idx+1].u))
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local cellData = dataTb[idx+1]
                    
                    local cellHeight = getCellHeight(#cellData.u)

                    local headerBg = CCSprite:createWithSpriteFrameName("fireLand_fontBg.png")
                    headerBg:setAnchorPoint(ccp(0,1))
                    headerBg:setPosition(0,cellHeight)
                    cell:addChild(headerBg)

                    local dateLb = GetTTFLabel(G_getDateStr(cellData.ts),20)
                    dateLb:setAnchorPoint(ccp(1,0.5))
                    dateLb:setPosition(cellWidth-15,headerBg:getContentSize().height/2)
                    headerBg:addChild(dateLb)

                    local teamNameStr = ""
                    if cellData.aname then
                        teamNameStr = getlocal("char_bracke_useful",{cellData.aname})
                    end
                    if cellData.p==1 then
                        teamNameStr = teamNameStr..getlocal("fireLand_personalKill")
                    else
                        teamNameStr = teamNameStr..getlocal("fireLand_aGather_captain",{cellData.u[1][2]})
                    end
                    local teamNameLb = GetTTFLabelWrap(teamNameStr,G_getLS(20,16),CCSizeMake(dateLb:getPositionX()-dateLb:getContentSize().width-15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    teamNameLb:setAnchorPoint(ccp(0,0.5))
                    teamNameLb:setPosition(15,headerBg:getContentSize().height/2)
                    teamNameLb:setColor(G_subTitleColor)
                    headerBg:addChild(teamNameLb)

                    local startPosX = 5
                    local startPosY = headerBg:getPositionY()-headerBg:getContentSize().height-10
                    local iconHeight = 90
                    for k,v in pairs (cellData.u) do

                        local memberBg = CCSprite:createWithSpriteFrameName(k==1 and "fireLand_captainCell.png" or "fireLand_memberCell.png")
                        memberBg:setAnchorPoint(ccp(0,1))
                        if k==1 then
                            memberBg:setPosition(startPosX,startPosY)
                        else
                            memberBg:setPosition(startPosX+(k%2)*(cellWidth/2-1),startPosY-math.floor(k/2)*(memberBg:getContentSize().height+10))
                        end
                        cell:addChild(memberBg)

                        local params = {}
                        params.posX = 15
                        params.posY = memberBg:getContentSize().height/2 + iconHeight/2
                        params.headWidth = iconHeight
                        params.parent = memberBg
                        params.pic = v[4]
                        params.border = v[5] or ""
                        params.add = v[6] or ""
                        local photoBg = unionDrillVoApi:addPhoto(params)

                        local memberNameLb = GetTTFLabelWrap(v[2],G_getLS(20,16),CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        memberNameLb:setAnchorPoint(ccp(0,0.5))
                        memberNameLb:setPosition(photoBg:getPositionX()+iconHeight/2+10,photoBg:getPositionY())
                        memberBg:addChild(memberNameLb)

                        if cellData.p==1 then -- 个人击杀
                            local personalFlagLb = GetTTFLabelWrap(getlocal("fireLand_personalKill"),G_getLS(20,16),CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                            personalFlagLb:setAnchorPoint(ccp(0,0.5))
                            personalFlagLb:setPosition(memberNameLb:getPositionX(),photoBg:getPositionY()-iconHeight/2+10)
                            personalFlagLb:setColor(G_ColorRedFlower)
                            memberBg:addChild(personalFlagLb)
                        elseif k==1 then
                            local captainFlag = CCSprite:createWithSpriteFrameName("fireLand_captainFlag.png")
                            captainFlag:setAnchorPoint(ccp(0,0.5))
                            captainFlag:setPosition(memberNameLb:getPositionX(),photoBg:getPositionY()+iconHeight/2-10)
                            memberBg:addChild(captainFlag)

                            local captainLb = GetTTFLabelWrap(getlocal("oceanExpedition_member_role_2"),G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                            captainLb:setAnchorPoint(ccp(0,0.5))
                            captainLb:setPosition(captainFlag:getPositionX()+captainFlag:getContentSize().width+5,captainFlag:getPositionY())
                            captainLb:setColor(G_PropertyColor23)
                            memberBg:addChild(captainLb)
                        end
                    end

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd1= LuaEventHandler:createHandler(showTvCallBack)
            listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,parent:getContentSize().height-5-25),nil)
            listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            listTv:setAnchorPoint(ccp(0,0))
            listTv:setPosition(25,30)
            listTv:setMaxDisToBottomOrTop(80)
            parent:addChild(listTv)
        else
            local noCellLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),G_t4,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noCellLb:setAnchorPoint(ccp(0.5,0.5))
            noCellLb:setPosition(getCenterPoint(parent))
            parent:addChild(noCellLb)
        end
    end

    local function initTv2(parent,dataTb)

        local cellWidth,cellHeight = parent:getContentSize().width-50, 80

        local headerBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
        headerBg:setAnchorPoint(ccp(0.5,1))
        headerBg:setPosition(parent:getContentSize().width/2,parent:getContentSize().height+10)
        headerBg:setScaleX(1.2)
        parent:addChild(headerBg)

        local textPosXTb = {60,175,325,425}
        local textWidthTb = {70,190,100,100}
        local headerTextTb = {getlocal("rank"),getlocal("alliance_list_scene_name"),getlocal("BossBattle_damagePoint"),getlocal("fireLand_destroyNum")}
        for headIdx=1,4 do
            local textLb = GetTTFLabelWrap(headerTextTb[headIdx],G_getLS(20,16),CCSizeMake(textWidthTb[headIdx],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            textLb:setAnchorPoint(ccp(0.5,0.5))
            textLb:setPosition(textPosXTb[headIdx]+25,headerBg:getPositionY()-headerBg:getContentSize().height/2)
            textLb:setColor(G_subTitleColor)
            parent:addChild(textLb)
        end

        local cellNum = SizeOfTable(dataTb.rank)
        if cellNum>0 then
            local listTv
            local function showTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return cellNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(cellWidth,cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local cellData = dataTb.rank[idx+1]
                    
                    local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("peakArena_selfCell.png", CCRect(15, 30, 2, 2),function()end)
                    cellBg:setContentSize(CCSizeMake(cellWidth,cellHeight-8))
                    cellBg:setAnchorPoint(ccp(0.5,0.5))
                    cellBg:setPosition(cellWidth/2,cellHeight/2)
                    cell:addChild(cellBg)

                    if idx<3 then
                        local rankBar = CCSprite:createWithSpriteFrameName("acZlhk_rank"..(idx+1)..".png")
                        rankBar:setAnchorPoint(ccp(0,0.5))
                        rankBar:setPosition(0,cellBg:getContentSize().height/2)
                        cellBg:addChild(rankBar)
                    end

                    local textTb = {idx+1,cellData[2],FormatNumber(cellData[3]),FormatNumber(cellData[5])}
                    for k,v in pairs(textTb) do
                        if k==1 then
                            local rankSp
                            if tonumber(v)==1 then
                                rankSp=CCSprite:createWithSpriteFrameName("top1.png")
                            elseif tonumber(v)==2 then
                                rankSp=CCSprite:createWithSpriteFrameName("top2.png")
                            elseif tonumber(v)==3 then
                                rankSp=CCSprite:createWithSpriteFrameName("top3.png")
                            end
                            if rankSp then
                                rankSp:setPosition(textPosXTb[k],cellBg:getContentSize().height/2)
                                cellBg:addChild(rankSp,3)
                            else
                                local rankLabel=GetTTFLabel(v,G_t6)
                                rankLabel:setPosition(textPosXTb[k],cellBg:getContentSize().height/2)
                                cellBg:addChild(rankLabel,2)
                            end
                        else
                            local textLb = GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(textWidthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            textLb:setAnchorPoint(ccp(0.5,0.5))
                            textLb:setPosition(textPosXTb[k],cellBg:getContentSize().height/2)
                            cellBg:addChild(textLb)
                        end
                    end

                    if cellData[4]>0 then
                        local killNumLb = GetTTFLabelWrap(getlocal("fireLand_killNum",{cellData[4]}),G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        killNumLb:setAnchorPoint(ccp(0.5,0.5))
                        killNumLb:setPosition(cellBg:getContentSize().width-75,cellBg:getContentSize().height/2)
                        cellBg:addChild(killNumLb)
                    end

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd1= LuaEventHandler:createHandler(showTvCallBack)
            listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,headerBg:getPositionY()-headerBg:getContentSize().height-10-150),nil)
            listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            listTv:setAnchorPoint(ccp(0,0))
            listTv:setPosition(25,155)
            listTv:setMaxDisToBottomOrTop(80)
            parent:addChild(listTv)
        else
            local noCellLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),G_t4,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noCellLb:setAnchorPoint(ccp(0.5,0.5))
            noCellLb:setPosition(getCenterPoint(parent))
            parent:addChild(noCellLb)
        end

        local myAllianceBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        myAllianceBg:setContentSize(CCSizeMake(cellWidth,120))
        myAllianceBg:setAnchorPoint(ccp(0.5,0))
        myAllianceBg:setPosition(parent:getContentSize().width/2,25)
        myAllianceBg:setOpacity(0)
        parent:addChild(myAllianceBg)

        local aRankLb = GetTTFLabelWrap(getlocal("fireLand_allianceRank",{dataTb.myrank.rank}),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        aRankLb:setAnchorPoint(ccp(0,0.5))
        aRankLb:setPosition(10,myAllianceBg:getContentSize().height/4*3)
        myAllianceBg:addChild(aRankLb)

        local hurtLb = GetTTFLabelWrap(getlocal("new_result_total_hurt")..FormatNumber(dataTb.myrank.dmg),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        hurtLb:setAnchorPoint(ccp(0,0.5))
        hurtLb:setPosition(aRankLb:getPositionX()+aRankLb:getContentSize().width+20,aRankLb:getPositionY())
        myAllianceBg:addChild(hurtLb)

        local nodeTimesLb = GetTTFLabelWrap(getlocal("fireLand_nodeTimes",{dataTb.myrank.destroy}),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nodeTimesLb:setAnchorPoint(ccp(0,0.5))
        nodeTimesLb:setPosition(aRankLb:getPositionX(),myAllianceBg:getContentSize().height/4)
        myAllianceBg:addChild(nodeTimesLb)

        local killTimesLb = GetTTFLabelWrap(getlocal("fireLand_killTimes",{dataTb.myrank.kill}),G_getLS(20,16),CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        killTimesLb:setAnchorPoint(ccp(0,0.5))
        killTimesLb:setPosition(nodeTimesLb:getPositionX()+nodeTimesLb:getContentSize().width+20,nodeTimesLb:getPositionY())
        myAllianceBg:addChild(killTimesLb)

        local function showRewardHandler()
            PlayEffect(audioCfg.mouseClick)
            fireLandVoApi:showFireLandRankRewardDialog(self.layerNum+1,self,{rank=dataTb.myrank.rank})
        end
        local boxSp = LuaCCSprite:createWithSpriteFrameName("serverCompete_first_server.png",showRewardHandler)
        boxSp:setAnchorPoint(ccp(1,0.5))
        boxSp:setPosition(myAllianceBg:getContentSize().width-10,myAllianceBg:getContentSize().height/2)
        boxSp:setTouchPriority(-(self.layerNum-1)*20-6)
        myAllianceBg:addChild(boxSp)

        local flagActionSp1 = CCSprite:createWithSpriteFrameName("serverCompete_first_server_1_1.png")
        flagActionSp1:setAnchorPoint(ccp(0.5,0.5))
        flagActionSp1:setPosition(boxSp:getPositionX()-boxSp:getContentSize().width/2-5,boxSp:getPositionY()-5)
        myAllianceBg:addChild(flagActionSp1)

        local spcArr=CCArray:create()
        for kk=1,8 do
            local nameStr="serverCompete_first_server_1_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)

        local function runStarAction()
            local flagActionSp2 = CCSprite:createWithSpriteFrameName("serverCompete_first_server_1_1.png")
            flagActionSp2:setPosition(flagActionSp1:getContentSize().width-11,flagActionSp1:getContentSize().height)
            flagActionSp1:addChild(flagActionSp2,1)
            local spcArr1=CCArray:create()
            for kk=1,11 do
                local nameStr="serverCompete_first_server_2_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                spcArr1:addObject(frame)
            end
            local animation1=CCAnimation:createWithSpriteFrames(spcArr1)
            animation1:setDelayPerUnit(0.08)
            local animate1=CCAnimate:create(animation1)
            local fadeIn = CCFadeIn:create(0.01)
            local fadeOut = CCFadeIn:create(0.3)
            local acArr = CCArray:create()
            acArr:addObject(fadeIn)
            acArr:addObject(animate1)
            acArr:addObject(fadeOut)
            local function removeSelfHandler()
                if flagActionSp2 then
                    flagActionSp2:removeFromParentAndCleanup(true)
                    flagActionSp2 = nil
                end
            end
            local removeSelfFunc = CCCallFunc:create(removeSelfHandler)
            acArr:addObject(removeSelfFunc)
            local seq = CCSequence:create(acArr)
            flagActionSp2:runAction(seq)
        end
        local runSartFunc = CCCallFunc:create(runStarAction)
        local delayNextTime = CCDelayTime:create(4)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        acArr:addObject(runSartFunc)
        acArr:addObject(delayNextTime)
        local seq = CCSequence:create(acArr)
        local repeatForEver = CCRepeatForever:create(seq)
        flagActionSp1:runAction(repeatForEver)
    end

    local function requestHanlder(tag,parent)
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if self and self.bgLayer then
                    if tag==1 then
                        initTv2(parent,sData.data)
                    else
                        initTv1(parent,sData.data.info)
                    end
                    parent.hasInitTv = true
                end
            end
        end
        if tag==1 then
            socketHelper:fireLandDmgRankA(requestCallBack)
        else
            socketHelper:fireLandKillerList(requestCallBack)
        end
    end
    
    local layerTb = {}
    local tabItemTb = {}
    local selectTabIdx = 0
    local function clickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        for k,v in pairs(tabItemTb) do
            if v:getTag()==tag then
                v:setEnabled(false)
                selectTabIdx=tag
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            else
                v:setEnabled(true)
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end

            if tag==1 then
                self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-90-155))
            else
                self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-90-25))
            end

            for kk,vv in pairs(layerTb) do
                if kk==tag then
                    if vv.hasInitTv==nil then
                        requestHanlder(kk,vv)
                    end
                    vv:setVisible(true)
                else
                    vv:setVisible(false)
                end
            end
        end
    end
    local picName,picNameDown = "tabBtnBig.png","tabBtnBig_Selected.png"
    for k=1,2 do
        local tabItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
        tabItem:setAnchorPoint(ccp(k==1 and 1 or 0,1))
        tabItem:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83-239+5)
        tabItem:registerScriptTapHandler(clickTab)
        btnMenu:addChild(tabItem)
        tabItem:setTag(k)
        tabItemTb[k] = tabItem

        local lb=GetTTFLabelWrap(getlocal("fireLand_tabBtn"..k),G_getLS(22,18),CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabItem))
        tabItem:addChild(lb,1)
        lb:setTag(31)

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,tabItem:getPositionY()-tabItem:getContentSize().height-5))
        layer:setAnchorPoint(ccp(0,0))
        layer:setPosition(0,0)
        self.contentBg:addChild(layer,2)
        table.insert(layerTb,layer)
    end

    clickTab(1)

    base:addNeedRefresh(self)
end

function fireLandMainDialog:tick()
    if self.fireLandStatusLb then
        local status,leftTime = fireLandVoApi:checkShowFireLandIcon()
        local leftTimeStr = getlocal("fireLand_status_"..status)
        if leftTime then
            leftTimeStr = leftTimeStr.." "..GetTimeStrForFleetSlot(leftTime)
        end
        self.fireLandStatusLb:setString(leftTimeStr)
    end
end