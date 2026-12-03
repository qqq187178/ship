oceanExpeditionTeamsDialog=commonDialog:new()

function oceanExpeditionTeamsDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = {}
    nc.listTv = nil
    nc.tvNum = 0

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverCompetition/serverCompetitionImage.plist")
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionTeamsDialog:resetTab()
    
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-115))


end

--设置对话框里的tableView
function oceanExpeditionTeamsDialog:initTableView()
    
    self.showData = oceanExpeditionVoApi:getMyServerTeams()
    self.tvNum = SizeOfTable(self.showData)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 150
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-130-self.cellHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    local masterInfo = oceanExpeditionVoApi:getMasterInfo()

    local masterBg = LuaCCScale9Sprite:createWithSpriteFrameName("oe_cell_gold_bg.png",CCRect(45, 45, 10, 10),function()end)
    masterBg:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight-6))
    masterBg:setAnchorPoint(ccp(0.5,1))
    masterBg:setTouchPriority(-(self.layerNum-1)*20-1)
    masterBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-102))
    self.bgLayer:addChild(masterBg,1)

    local pic = masterInfo.pic or 1
    local picBox = {masterInfo.bic or "",masterInfo.aic or ""}
    local masterUid = masterInfo.uid or 0
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"changePicBg.png",nil,masterUid,"changePicBgBox.png")
    photoSp:setAnchorPoint(ccp(0,0.5))
    photoSp:setPosition(20,masterBg:getContentSize().height/2)
    local photoWidth = 100
    photoSp:setScale(photoWidth/photoSp:getContentSize().height)
    masterBg:addChild(photoSp)

    local fontWidth = 300

    local masterLb = GetTTFLabelWrap(getlocal("oceanExpedition_member_role_1"),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    masterLb:setAnchorPoint(ccp(0,1))
    masterLb:setPosition(photoSp:getPositionX()+photoWidth+20,photoSp:getPositionY()+photoWidth/2)
    masterBg:addChild(masterLb) 

    local nameLb = GetTTFLabelWrap(masterInfo.nickname or getlocal("alliance_info_content"),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setPosition(masterLb:getPositionX(),photoSp:getPositionY())
    masterBg:addChild(nameLb) 

    local forceLb = GetTTFLabelWrap(getlocal("showAttackRank")..":"..FormatNumber(masterInfo.fc or 0),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    forceLb:setAnchorPoint(ccp(0,0))
    forceLb:setPosition(masterLb:getPositionX(),photoSp:getPositionY()-photoWidth/2)
    masterBg:addChild(forceLb)

    local function showBuffInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        oceanExpeditionVoApi:showBuffEffectSmallDialog(self.layerNum+1,self,1)
    end
    local buffItem = GetButtonItem6("oe_buff_icon_2.png",showBuffInfo)
    buffItem:setAnchorPoint(ccp(0.5,0.5))
    buffItem:setPosition(masterBg:getContentSize().width-90,masterBg:getContentSize().height/2)

    local buffMenu = CCMenu:createWithItem(buffItem)
    buffMenu:setPosition(0,0)
    buffMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    masterBg:addChild(buffMenu)

    local function refreshListener(event,data)
        if self.bgLayer~=nil and self.bgLayer:isVisible()==true then
            if self.listTv then
                self.listTv:reloadData()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("oe.teams.refresh",refreshListener)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionTeamsDialog:eventHandler(handler,fn,idx,cel)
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

        local teamFlagBg,teamFlagIcon = allianceFlagVoApi:getFlagOnWorldScene(cellData[1][1],cellData[1][2],cellData[1][3],cellData[1][4])
        teamFlagBg:setAnchorPoint(ccp(0,0.5))
        teamFlagBg:setPosition(25,bgHeight/2-10)
        local flagScale = 120/teamFlagBg:getContentSize().height
        teamFlagBg:setScale(flagScale)
        backSprie:addChild(teamFlagBg)

        teamFlagIcon:setPosition(teamFlagBg:getContentSize().width/2,teamFlagBg:getContentSize().height/2)
        teamFlagBg:addChild(teamFlagIcon)

        local poleSp = CCSprite:createWithSpriteFrameName("alliancePole.png")
        poleSp:setAnchorPoint(ccp(0.5,1))
        poleSp:setPosition(teamFlagBg:getContentSize().width/2,teamFlagBg:getContentSize().height+12)
        teamFlagBg:addChild(poleSp,-1)

        local fontWidth = 300

        local teamNameLb = GetTTFLabelWrap(getlocal("oceanExpedition_member_team_"..(idx+1)),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        teamNameLb:setAnchorPoint(ccp(0,1))
        teamNameLb:setPosition(teamFlagBg:getPositionX()+teamFlagBg:getContentSize().width*flagScale+25,bgHeight-15)
        backSprie:addChild(teamNameLb) 

        local nameLb = GetTTFLabelWrap(getlocal("oceanExpedition_member_role_2")..":"..(cellData[2]=="" and getlocal("alliance_info_content") or cellData[2]),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(teamNameLb:getPositionX(),bgHeight/2)
        backSprie:addChild(nameLb) 

        local memberNumLb = GetTTFLabelWrap(getlocal("alliance_scene_button_member")..":"..cellData[3].."/"..oceanExpeditionCfg.tpNum,G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        memberNumLb:setAnchorPoint(ccp(0,0))
        memberNumLb:setPosition(teamNameLb:getPositionX(),15)
        backSprie:addChild(memberNumLb)

        local function lookHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            oceanExpeditionVoApi:showServerTeamInfoDialog(self.layerNum+1,idx+1)
        end
        local lookItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",lookHandler,nil,getlocal("alliance_list_check_info"),25)
        lookItem:setAnchorPoint(ccp(1,0.5))
        lookItem:setPosition(bgWidth-25,bgHeight/2)
        lookItem:setScale(0.8)

         -- 是否已经申请过这个队伍
        local hasApply = oceanExpeditionVoApi:checkApplyByTeamId(idx+1)
        local lookMenu = CCMenu:createWithItem(lookItem)
        if oceanExpeditionVoApi:getMyJob()==3 then

            local function applyHandler()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if hasApply==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_6"),28)
                    do return end
                end
                local function applyCallBack(needClose)
                    if needClose==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_8"),28)
                        self:close()
                        eventDispatcher:dispatchEvent("oe.mainTab.refresh")
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_7"),28)
                        if self.listTv then
                            self.listTv:reloadData()
                        end
                    end
                end
                oceanExpeditionVoApi:requestApplyTeam(applyCallBack,idx+1)
            end
            local btnStr = getlocal("oceanExpedition_team_join_1")
            if hasApply==true then
                btnStr = getlocal("oceanExpedition_team_join_2")
            end
            local applyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",applyHandler,nil,btnStr,25)
            applyItem:setAnchorPoint(ccp(1,0.5))
            applyItem:setPosition(bgWidth-25,bgHeight/4)
            applyItem:setScale(0.8)

            lookItem:setPositionY(bgHeight*3/4)

            if hasApply==true then
                applyItem:setEnabled(false)
            end

            lookMenu:addChild(applyItem)
        end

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

function oceanExpeditionTeamsDialog:dispose()

    eventDispatcher:removeEventListener("oe.teams.refresh",self.refreshListener)
    
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverCompetition/serverCompetitionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverCompetition/serverCompetitionImage.pvr.ccz")
end