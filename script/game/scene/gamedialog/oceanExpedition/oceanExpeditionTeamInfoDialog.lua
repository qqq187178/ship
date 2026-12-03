oceanExpeditionTeamInfoDialog=commonDialog:new()

function oceanExpeditionTeamInfoDialog:new(teamId,loadPlist)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.teamId = teamId
    nc.showData = {}
    nc.listTv = nil
    nc.tvNum = 0

    self.loadPlist = loadPlist
    if self.loadPlist==true then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverCompetition/serverCompetitionImage.plist")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acGerrecall.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionTeamInfoDialog:resetTab()
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.tvBgHeight = G_VisibleSizeHeight-115
    if oceanExpeditionVoApi:getStatus()==5 then
        self.tvBgHeight = G_VisibleSizeHeight-115-85
    end
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.tvBgHeight))
end

function oceanExpeditionTeamInfoDialog:refreshData()
    self.teamInfo = oceanExpeditionVoApi:getMyServerTeamInfo(self.teamId)
    self.showData = self.teamInfo.memberList or {}
    self.tvNum = SizeOfTable(self.showData)
    self.teamFlag = self.teamInfo.flag
end

function oceanExpeditionTeamInfoDialog:refreshTv()
    self:refreshData()
    if self.listTv then
        self.listTv:reloadData()
    end
end

--设置对话框里的tableView
function oceanExpeditionTeamInfoDialog:initTableView()
    
    self:refreshData()

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 150
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,self.tvBgHeight-130-85-55),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,self.panelLineBg:getPositionY()-self.panelLineBg:getContentSize().height))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    local masterBg = LuaCCScale9Sprite:createWithSpriteFrameName("oe_cell_gold_bg.png",CCRect(45, 45, 10, 10),function()end)
    masterBg:setContentSize(CCSizeMake(self.tvBgWidth,200))
    masterBg:setAnchorPoint(ccp(0.5,1))
    masterBg:setTouchPriority(-(self.layerNum-1)*20-1)
    masterBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-102))
    masterBg:setOpacity(0)
    self.bgLayer:addChild(masterBg,1)

    local flagBg = nil
    local function initTeamFlag()
        if flagBg==nil then
            do return end
        end
        local tmpSp = flagBg:getChildByTag(11)
        if tmpSp then
            tmpSp:removeFromParentAndCleanup(true)
            tmpSp = nil
        end
        local flagTb = self.teamFlag or {1,1,1,1}
        local teamFlagBg,teamFlagIcon = oceanExpeditionTeamFlagVoApi:getFlagOnWorldScene(flagTb[1],flagTb[2],flagTb[3],flagTb[4])
        teamFlagBg:setAnchorPoint(ccp(0.5,0.5))
        teamFlagBg:setPosition(flagBg:getContentSize().width/2,flagBg:getContentSize().height/2)
        teamFlagBg:setScale(flagBg:getContentSize().height/teamFlagBg:getContentSize().height)
        teamFlagBg:setTag(11)
        flagBg:addChild(teamFlagBg)

        teamFlagIcon:setPosition(teamFlagBg:getContentSize().width/2,teamFlagBg:getContentSize().height/2)
        teamFlagBg:addChild(teamFlagIcon)

        local poleSp = CCSprite:createWithSpriteFrameName("alliancePole.png")
        poleSp:setAnchorPoint(ccp(0.5,1))
        poleSp:setPosition(teamFlagBg:getContentSize().width/2,teamFlagBg:getContentSize().height+12)
        teamFlagBg:addChild(poleSp,-1)
    end
    local function changeFlagHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if oceanExpeditionVoApi:getMyJob()~=2 then
            do return end
        end
        local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops()
        if checkFlag>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
        local function saveCallBack()
            self:refreshData()
            initTeamFlag()
        end
        oceanExpeditionTeamFlagVoApi:showSelectAllianceFlagDialog(self.layerNum+1,saveCallBack)
    end
    flagBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 2, 2),changeFlagHandler)
    flagBg:setContentSize(CCSizeMake(150,150))
    flagBg:setAnchorPoint(ccp(0,0.5))
    flagBg:setTouchPriority(-(self.layerNum-1)*20-5)
    flagBg:setPosition(40,masterBg:getContentSize().height/2)
    flagBg:setOpacity(0)
    masterBg:addChild(flagBg,1)

    local function showBuffInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        oceanExpeditionVoApi:showBuffEffectSmallDialog(self.layerNum+1,self,2,self.teamId)
    end
    local buffItem = GetButtonItem6("oe_buff_icon_1.png",showBuffInfo)
    buffItem:setAnchorPoint(ccp(0.5,0.5))
    buffItem:setPosition(masterBg:getContentSize().width-90,masterBg:getContentSize().height/2+15)

    local buffMenu = CCMenu:createWithItem(buffItem)
    buffMenu:setPosition(0,0)
    buffMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    masterBg:addChild(buffMenu)

    if oceanExpeditionVoApi:getMyJob()==2 and oceanExpeditionVoApi:getMyTeamId()==self.teamId then

        local editLb = GetTTFLabelWrap(getlocal("alliance_flag_edit_prompt"),18,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        editLb:setAnchorPoint(ccp(0.5,1))
        editLb:setPosition(ccp(flagBg:getContentSize().width/2,5))
        editLb:setOpacity(0)
        flagBg:addChild(editLb,1)

        local delayTime1 = CCDelayTime:create(1.5)
        local showIn1 = CCFadeIn:create(0.5)
        local delayTime2 = CCDelayTime:create(0.3)
        local showOut1 = CCFadeOut:create(0.5)
        local showIn2 = CCFadeIn:create(0.5)
        local delayTime3 = CCDelayTime:create(0.3)
        local showOut2 = CCFadeOut:create(0.5)
        local delayTime4 = CCDelayTime:create(1.5)
        local acArr = CCArray:create()
        acArr:addObject(delayTime1)
        acArr:addObject(showIn1)
        acArr:addObject(delayTime2)
        acArr:addObject(showOut1)
        acArr:addObject(showIn2)
        acArr:addObject(delayTime3)
        acArr:addObject(showOut2)
        acArr:addObject(delayTime4)
        local seq=CCSequence:create(acArr)
        editLb:runAction(CCRepeatForever:create(seq))
    end

    initTeamFlag()

    local fontWidth = 400

    local teamNameLb = GetTTFLabelWrap(getlocal("oceanExpedition_member_team_"..self.teamId),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    teamNameLb:setAnchorPoint(ccp(0,1))
    teamNameLb:setPosition(flagBg:getPositionX()+flagBg:getContentSize().width+40,flagBg:getPositionY()+flagBg:getContentSize().height/2+15)
    masterBg:addChild(teamNameLb) 

    local memberNumLb = GetTTFLabelWrap(getlocal("alliance_scene_button_member")..":"..self.tvNum.."/"..oceanExpeditionCfg.tpNum,G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    memberNumLb:setAnchorPoint(ccp(0,0.5))
    memberNumLb:setPosition(teamNameLb:getPositionX(),flagBg:getPositionY()+15)
    masterBg:addChild(memberNumLb) 

    local teamRankLb = GetTTFLabelWrap(getlocal("oceanExpedition_team_rank")..":"..self.teamInfo.rank,G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    teamRankLb:setAnchorPoint(ccp(0,0))
    teamRankLb:setPosition(teamNameLb:getPositionX(),flagBg:getPositionY()-flagBg:getContentSize().height/2+15)
    masterBg:addChild(teamRankLb)

    local memberTitleBg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(15, 15, 1, 1),function()end)
    memberTitleBg:setContentSize(CCSizeMake(self.tvBgWidth,50))
    memberTitleBg:setAnchorPoint(ccp(0.5,1))
    memberTitleBg:setPosition(G_VisibleSizeWidth/2,masterBg:getPositionY()-masterBg:getContentSize().height)
    self.bgLayer:addChild(memberTitleBg,1)

    local memberTitleLb = GetTTFLabelWrap(getlocal("oceanExpedition_team_member"),G_t5,CCSizeMake(memberTitleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    memberTitleLb:setAnchorPoint(ccp(0.5,0.5))
    memberTitleLb:setPosition(getCenterPoint(memberTitleBg))
    memberTitleBg:addChild(memberTitleLb)

    local isShowBtn = true
    if oceanExpeditionVoApi:getStatus()~=5 then
        isShowBtn = false
    end 
    local myJob = oceanExpeditionVoApi:getMyJob()
    if myJob==3 and oceanExpeditionVoApi:getMyTeamId()>=100 then
        isShowBtn = false
    end
    if isShowBtn==true then
        local function operateHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops()
            if checkFlag>0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
                self:tabClickColor(self.oldSelectedTabIndex)
                do return end
            end
            if myJob==1 then -- 元帅无权限
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_team_prompt_1"),28)
            elseif myJob==2 then
                oceanExpeditionVoApi:showApplyTeamListSmallDialog(self.layerNum+1,self)
            else
                local function quitCallBack()
                    self:close()
                    eventDispatcher:dispatchEvent("oe.mainTab.refresh")
                end
                oceanExpeditionVoApi:requestQuitTeam(quitCallBack)
            end
        end
        local btnStr = getlocal("oceanExpedition_team_join_3")
        if myJob==3 then
            btnStr = getlocal("oceanExpedition_team_join_4") 
        end
        local operateItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,nil,btnStr,25)
        operateItem:setAnchorPoint(ccp(0.5,0.5))
        operateItem:setPosition(G_VisibleSizeWidth/2,55)
        operateItem:setScale(0.85)

        local lookMenu = CCMenu:createWithItem(operateItem)
        lookMenu:setPosition(0,0)
        lookMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(lookMenu)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionTeamInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
        backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight-6))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setPosition(ccp(self.tvBgWidth/2,self.cellHeight/2))
        cell:addChild(backSprie,1)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local pic = cellData[4]
        local picBox = {cellData[6],cellData[5]}
        local masterUid = cellData[7] or 0
        local photoSp = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"changePicBg.png",nil,masterUid,"changePicBgBox.png")
        photoSp:setAnchorPoint(ccp(0.5,0.5))
        photoSp:setPosition(70,backSprie:getContentSize().height/2)
        local photoWidth = 100
        photoSp:setScale(photoWidth/photoSp:getContentSize().height)
        backSprie:addChild(photoSp)

        local fontWidth = 300

        local posY = bgHeight - 15

        if cellData[2]==2 then
            local teamLeaderLb = GetTTFLabelWrap(getlocal("oceanExpedition_member_role_2"),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            teamLeaderLb:setAnchorPoint(ccp(0,1))
            teamLeaderLb:setPosition(photoSp:getPositionX()+photoWidth/2+25,posY)
            backSprie:addChild(teamLeaderLb) 

            posY = posY - teamLeaderLb:getContentSize().height - 15
        end

        local nameLb = GetTTFLabelWrap(cellData[1],G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(photoSp:getPositionX()+photoWidth/2+25,posY)
        backSprie:addChild(nameLb) 

        local forceLb = GetTTFLabelWrap(getlocal("showAttackRank")..":"..FormatNumber(cellData[3]),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        forceLb:setAnchorPoint(ccp(0,0))
        forceLb:setPosition(nameLb:getPositionX(),15)
        backSprie:addChild(forceLb)

        local function lookHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local handler = nil
            if oceanExpeditionVoApi:checkMeIsTeamLeader()==true and oceanExpeditionVoApi:getMyTeamId()==self.teamId then
                local function removeCallBack()
                    self:refreshTv()
                end
                handler = removeCallBack
            end
            oceanExpeditionVoApi:showMemberTroopDialog(self.layerNum,self.teamId,cellData[7],handler)
        end
        local lookItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lookHandler,nil,getlocal("alliance_list_check_info"),25)
        lookItem:setAnchorPoint(ccp(1,0.5))
        lookItem:setPosition(bgWidth-25,bgHeight/2)
        lookItem:setScale(0.85)

        local lookMenu = CCMenu:createWithItem(lookItem)
        lookMenu:setPosition(0,0)
        lookMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        backSprie:addChild(lookMenu)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function oceanExpeditionTeamInfoDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function oceanExpeditionTeamInfoDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    if self.loadPlist==true then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")

        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverCompetition/serverCompetitionImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverCompetition/serverCompetitionImage.pvr.ccz")
    end
    self.loadPlist = nil

    self = nil    

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acGerrecall.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acGerrecall.plist")

    G_displayAllCommonDialog()
end