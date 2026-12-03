aDScoutReportDialog=commonDialog:new()

function aDScoutReportDialog:new(reportData,loadPlist,landData,isShare)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.reportData = reportData
    nc.cellNum = 0
    nc.loadPlist = loadPlist
    nc.landData = landData
    nc.isShare = isShare
    if loadPlist==true then
        G_ap("public/allianceDomain/allianceDomainImage2")

        --地形图片
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainMiniMap.plist")
    end

    return nc
end

function aDScoutReportDialog:initTableView()
    if self.reportData==nil then
        do return end
    end
    local landData = self.reportData.land
    if landData==nil then
        do return end
    end
    if self.reportData.list then
        self.cellNum = SizeOfTable(self.reportData.list)
    end

	self.panelLineBg:setVisible(false)

	local headBg = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headBg:setAnchorPoint(ccp(0.5,1))
    headBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    self.bgLayer:addChild(headBg)
    	
    local fontColor = ccc3(140,221,255)
    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    	fontSize = 20
    end

    local headLb = GetTTFLabelWrap(landData.allianceName,fontSize,CCSizeMake(headBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
	headLb:setAnchorPoint(ccp(0.5,0.5))
	headLb:setPosition(getCenterPoint(headBg))
	headLb:setColor(ccc3(101,227,254))
	headBg:addChild(headLb)

	local posX = 75
	local posY = headBg:getPositionY() - headBg:getContentSize().height-15
	
	-- 目标
	local fontLb1 = GetTTFLabel(getlocal("allianceDomain_scout_target")..":",fontSize)
	fontLb1:setAnchorPoint(ccp(0,1))
	fontLb1:setPosition(posX,posY)
	fontLb1:setColor(fontColor)
	self.bgLayer:addChild(fontLb1)

    local targetStr = G_getIslandName(9,landData.name,nil,nil,landData.level)
    local valueLb1 = GetTTFLabelWrap(targetStr,fontSize,CCSizeMake(G_VisibleSizeWidth-fontLb1:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    valueLb1:setAnchorPoint(ccp(0,0.5))
    valueLb1:setPosition(fontLb1:getPositionX()+fontLb1:getContentSize().width+5,fontLb1:getPositionY()-fontLb1:getContentSize().height/2)
    self.bgLayer:addChild(valueLb1)

	posY = posY - fontLb1:getContentSize().height-10

	-- 坐标
	local fontLb2 = GetTTFLabel(getlocal("worldRebel_position"),fontSize)
	fontLb2:setAnchorPoint(ccp(0,1))
	fontLb2:setPosition(posX,posY)
	fontLb2:setColor(fontColor)
	self.bgLayer:addChild(fontLb2)

    local valueLb2 = GetTTFLabelWrap("("..landData.x..","..landData.y..")",fontSize,CCSizeMake(G_VisibleSizeWidth-fontLb2:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    valueLb2:setAnchorPoint(ccp(0,0.5))
    valueLb2:setPosition(fontLb2:getPositionX()+fontLb2:getContentSize().width+5,fontLb2:getPositionY()-fontLb2:getContentSize().height/2)
    self.bgLayer:addChild(valueLb2)

	posY = posY - fontLb2:getContentSize().height-10

	-- 耐久
	local fontLb3 = GetTTFLabel(getlocal("allianceDomain_scout_durable")..":",fontSize)
	fontLb3:setAnchorPoint(ccp(0,1))
	fontLb3:setPosition(posX,posY)
	fontLb3:setColor(fontColor)
	self.bgLayer:addChild(fontLb3)

    local durableStr = allianceBuid.buildValue[allianceBuid.btype[landData.name]].Durable[landData.level]
    durableStr = (durableStr-(self.reportData.dura or 0)).."/"..durableStr
    local valueLb3 = GetTTFLabelWrap(durableStr,fontSize,CCSizeMake(G_VisibleSizeWidth-fontLb3:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    valueLb3:setAnchorPoint(ccp(0,0.5))
    valueLb3:setPosition(fontLb3:getPositionX()+fontLb3:getContentSize().width+5,fontLb3:getPositionY()-fontLb3:getContentSize().height/2)
    self.bgLayer:addChild(valueLb3)

	posY = posY - fontLb3:getContentSize().height-10

	-- 海区
	local fontLb4 = GetTTFLabel(getlocal("BossBattle_ground")..":",fontSize)
	fontLb4:setAnchorPoint(ccp(0,1))
	fontLb4:setPosition(posX,posY)
	fontLb4:setColor(fontColor)
	self.bgLayer:addChild(fontLb4)

    local landType=worldBaseVoApi:getGroundType(landData.x,landData.y)
    local valueLb4 = GetTTFLabel(getlocal("world_ground_name_"..landType),fontSize)
    valueLb4:setAnchorPoint(ccp(0,0.5))
    valueLb4:setPosition(fontLb4:getPositionX()+fontLb4:getContentSize().width+5,fontLb4:getPositionY()-fontLb4:getContentSize().height/2)
    self.bgLayer:addChild(valueLb4)

    local function onShowLandType()
        G_showLandType(self.layerNum+1,landData.x,landData.y)
    end
    local landTypeInfoItem=GetButtonItem("rebel_desBtn.png","rebel_desBtn_down.png","rebel_desBtn_down.png",onShowLandType)
    landTypeInfoItem:setScale(0.6)
    landTypeInfoItem:setAnchorPoint(ccp(0,0.5))
    landTypeInfoItem:setPosition(valueLb4:getPositionX() + valueLb4:getContentSize().width+5,valueLb4:getPositionY())
    local landTypeInfoBtn=CCMenu:createWithItem(landTypeInfoItem)
    landTypeInfoBtn:setPosition(0,0)
    landTypeInfoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(landTypeInfoBtn)

	posY = posY - fontLb4:getContentSize().height-10

	-- 时间
	local fontLb5 = GetTTFLabel(getlocal("allianceDomain_scout_time"),fontSize)
	fontLb5:setAnchorPoint(ccp(0,1))
	fontLb5:setPosition(posX,posY)
	fontLb5:setColor(fontColor)
	self.bgLayer:addChild(fontLb5)

    local valueLb5 = GetTTFLabelWrap(G_getDataTimeStr(self.reportData.time,true,false),fontSize,CCSizeMake(G_VisibleSizeWidth-fontLb5:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    valueLb5:setAnchorPoint(ccp(0,0.5))
    valueLb5:setPosition(fontLb5:getPositionX()+fontLb5:getContentSize().width+5,fontLb5:getPositionY()-fontLb5:getContentSize().height/2)
    self.bgLayer:addChild(valueLb5)

	posY = posY - fontLb4:getContentSize().height-25

    local headBg2 = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headBg2:setAnchorPoint(ccp(0.5,1))
    headBg2:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(headBg2)

    local headLb2 = GetTTFLabelWrap(getlocal("allianceDomain_scout_troop_info"),fontSize,CCSizeMake(headBg2:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
	headLb2:setAnchorPoint(ccp(0.5,0.5))
	headLb2:setPosition(getCenterPoint(headBg2))
	headLb2:setColor(ccc3(101,227,254))
	headBg2:addChild(headLb2)

	posY = posY - headBg2:getContentSize().height-5

	local headStr = {getlocal("allianceDomain_war_mem_idx"),getlocal("alliance_scene_button_info_name"),getlocal("ac_wsjkh_tab3_lb1"),getlocal("alliance_list_scene_operator")}
    self.headPosX = {35,180,330,465}
    for k,v in pairs(headStr) do
        local headTitleLb = GetTTFLabelWrap(v,fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        headTitleLb:setAnchorPoint(ccp(0.5,1))
        headTitleLb:setPosition(50+self.headPosX[k],posY)
        headTitleLb:setColor(ccc3(140,221,255))
        self.bgLayer:addChild(headTitleLb,2)

        if k==4 then
        	posY = posY - headTitleLb:getContentSize().height-10
        end
    end

	local function callback(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-100,posY - 150),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(50,150)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    if self.cellNum<=0 then
        local noRankLb = GetTTFLabelWrap(getlocal("allianceDomain_war_no_troop"),fontSize+2,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        noRankLb:setAnchorPoint(ccp(0.5,0.5))
        noRankLb:setPosition(G_VisibleSizeWidth/2,150+(posY-150)/2)
        self.bgLayer:addChild(noRankLb)
    end

    local shareItem
    if self.isShare~=true then
        local function onShareTroop()
            PlayEffect(audioCfg.mouseClick)
            base.lastSendTime=base.serverTime
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            local message=getlocal("allianceDomain_war_scout_share_message",{targetStr})
            local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)
            params["domainWarScout"]=self.reportData
            local aid=playerVoApi:getPlayerAid()
            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_scout_share_ok"),30)
        end
        shareItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onShareTroop,2,getlocal("read_email_report_share"),24,11)
        shareItem:setScale(0.9)
        shareItem:setPosition(G_VisibleSizeWidth/2-100,55)
        local btnLb = tolua.cast(shareItem:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(205,253,255))
        end 
    end
    local function onAttackTroop()
        PlayEffect(audioCfg.mouseClick)
        if landData then
            if allianceDomainVoApi:checkBeforeAttack(landData)==true then
                allianceDomainVoApi:showAttackDialog(self.layerNum+1,landData,1)
                local function closeSelfAndParent()
                    self:close()
                end
                local delayTime = CCDelayTime:create(0.5)
                local closeFunc = CCCallFunc:create(closeSelfAndParent)
                local seq = CCSequence:createWithTwoActions(delayTime,closeFunc)
                self.bgLayer:runAction(seq)
            end
        end
    end
    local attackItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onAttackTroop,2,getlocal("city_info_attack"),24,11)
    attackItem:setScale(0.9)
    attackItem:setPosition(G_VisibleSizeWidth/2,55)
    local btnLb = tolua.cast(attackItem:getChildByTag(11),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(205,253,255))
    end

    local btnMenu = CCMenu:createWithItem(attackItem)
    if shareItem then
        btnMenu:addChild(shareItem)
        attackItem:setPosition(G_VisibleSizeWidth/2+100,55)
    end
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(btnMenu)
end

function aDScoutReportDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-100,80)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = G_VisibleSizeWidth-100
        local cellHeight = 80
        local fontSize = 22
	    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	    	fontSize = 20
	    end

        local troopVo = self.reportData.list[idx+1]
        if troopVo then
            
            local indexLb = GetTTFLabel(idx+1,fontSize)
            indexLb:setAnchorPoint(ccp(0.5,0.5))
            indexLb:setPosition(self.headPosX[1],cellHeight/2)
            cell:addChild(indexLb)

            local statusPic = "ad_troop_list_attack.png"
            if (idx+1)>allianceDomainWar.captureTroopLimit then
                statusPic = "ad_troop_list_wait.png"
            end
            local statusSp = CCSprite:createWithSpriteFrameName(statusPic)
            statusSp:setAnchorPoint(ccp(0.5,0.5))
            statusSp:setPosition(82,cellHeight/2)
            cell:addChild(statusSp)

            local nameLb = GetTTFLabelWrap(troopVo[1],fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0.5,0.5))
            nameLb:setPosition(self.headPosX[2],cellHeight/2)
            cell:addChild(nameLb)

            local powerLb = GetTTFLabelWrap(troopVo[2],fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            powerLb:setAnchorPoint(ccp(0.5,0.5))
            powerLb:setPosition(self.headPosX[3],cellHeight/2)
            if troopVo[2]~=playerVoApi:getPlayerAname() then
                powerLb:setColor(G_ColorRed)
            end
            cell:addChild(powerLb)

            local function operateHandler()
                if listTv and listTv:getIsScrolled()==true then
                    do return end
                end
                allianceDomainVoApi:ShowTroopDetailSmallDialog(self.layerNum+1,troopVo[3])
            end
            local operateItem=GetButtonItem("aD_small_btn.png","aD_small_btn_down.png","aD_small_btn_down.png",operateHandler,nil,getlocal("alliance_list_check_info"),23)
            operateItem:setAnchorPoint(ccp(0.5,0.5))
            operateItem:setPosition(ccp(self.headPosX[4],cellHeight/2))

            local btnMenu=CCMenu:createWithItem(operateItem)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            btnMenu:setPosition(ccp(0,0))
            cell:addChild(btnMenu,1)
        end

        local lineSp = CCSprite:createWithSpriteFrameName("aD_line.png")
	    lineSp:setScaleX((cellWidth-40)/lineSp:getContentSize().width)
	    lineSp:setAnchorPoint(ccp(0.5,0))
	    lineSp:setPosition(cellWidth/2,0)
	    cell:addChild(lineSp)
        
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function aDScoutReportDialog:dispose()

    if self.loadPlist==true then
        G_rp("public/allianceDomain/allianceDomainImage2")

        --地形图片
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainMiniMap.plist")
    end
    self.reportData = nil
    self.cellNum = nil
    self.loadPlist = nil
    self = nil
end




