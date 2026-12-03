oceanExpeditionTeamResultDialog=commonDialog:new()

function oceanExpeditionTeamResultDialog:new(teamData,logData,loadPlist)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.teamData = teamData
    nc.showData = logData
    nc.listTv = nil
    nc.tvNum = 0
    nc.loadPlist = loadPlist

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
    if loadPlist==true then
        G_ap("public/allianceDomain/allianceDomainImage2")
    end
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionTeamResultDialog:resetTab()
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-115))
end

--设置对话框里的tableView
function oceanExpeditionTeamResultDialog:initTableView()

    self.tvNum = SizeOfTable(self.showData)

    self.tvBgWidth = G_VisibleSizeWidth-50

    local serverNameBgSp = CCSprite:createWithSpriteFrameName("oe_vs_bg.png")
    serverNameBgSp:setAnchorPoint(ccp(0.5,1))
    serverNameBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-97)
    local nameBgScale = self.tvBgWidth/serverNameBgSp:getContentSize().width
    serverNameBgSp:setScaleX(nameBgScale)
    self.bgLayer:addChild(serverNameBgSp,1)

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 2, 2),function()end)
    backSprie:setContentSize(CCSizeMake(self.tvBgWidth,200))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    backSprie:setPosition(G_VisibleSizeWidth/2,serverNameBgSp:getPositionY()-serverNameBgSp:getContentSize().height)
    backSprie:setOpacity(0)
    self.bgLayer:addChild(backSprie,3)

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local scoreBg=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    scoreBg:setPosition(bgWidth/2,0)
    backSprie:addChild(scoreBg)

    self.teamScore1 = 0
    self.teamScore2 = 0
    self.scoreLb = GetTTFLabelWrap("",25,CCSizeMake(scoreBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.scoreLb:setAnchorPoint(ccp(0.5,0.5))
    self.scoreLb:setPosition(scoreBg:getContentSize().width/2,scoreBg:getContentSize().height/2+2)
    scoreBg:addChild(self.scoreLb)

    local vsSp=CCSprite:createWithSpriteFrameName("oe_vs_flag.png")
    vsSp:setPosition(getCenterPoint(backSprie))
    backSprie:addChild(vsSp)
    local posXTb = {serverNameBgSp:getContentSize().width/4,serverNameBgSp:getContentSize().width*3/4}
    for k,v in pairs(self.teamData) do

        local serverNameLb = GetTTFLabelWrap(GetServerNameByID(v[5] or 0),23,CCSizeMake((serverNameBgSp:getContentSize().width-60)/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        serverNameLb:setAnchorPoint(ccp(0.5,0.5))
        serverNameLb:setPosition(posXTb[k],serverNameBgSp:getContentSize().height/2)
        serverNameLb:setScaleX(1/nameBgScale)
        serverNameBgSp:addChild(serverNameLb)

        local teamId = v[1]
        local flagTb = v[4]
        local teamFlagBg
        local teamNameStr
        -- 队伍名
        local teamNameLb
        if teamId~=nil then
            if teamId==0 then
                teamFlagBg = CCSprite:createWithSpriteFrameName("oe_icon.png")
                teamFlagBg:setScale((bgHeight-50)/teamFlagBg:getContentSize().height)
                teamNameStr = getlocal("oceanExpedition_member_role_1")
            else
                teamFlagBg = oceanExpeditionVoApi:getTeamFlagSp(teamId,flagTb,(bgHeight-50))
                teamNameStr = getlocal("oceanExpedition_member_team_"..teamId)
            end
            backSprie:addChild(teamFlagBg)

            teamNameLb = GetTTFLabelWrap(teamNameStr,G_t5,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            teamNameLb:setAnchorPoint(ccp(0.5,0))
            teamNameLb:setColor(G_ColorGreen)
            backSprie:addChild(teamNameLb)
        else
            teamFlagBg = GetTTFLabelWrap(getlocal("world_war_battle_empty"),G_t5,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            teamFlagBg:setAnchorPoint(ccp(0.5,0.5))
            teamFlagBg:setColor(G_ColorGreen)
            backSprie:addChild(teamFlagBg)
        end

        local resultStr = ""
        if v[2]~=nil then
            resultStr = getlocal("oceanExpedition_battle_result_"..v[2])
        end
        -- 结果
        local resultLb = GetTTFLabelWrap(resultStr,G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        resultLb:setAnchorPoint(ccp(0.5,0.5))
        resultLb:setColor(G_ColorRedFlower)
        if v[2]==1 then
            resultLb:setColor(G_ColorEquipGreen)
        end
        backSprie:addChild(resultLb)

        if k==1 then
            teamFlagBg:setPosition(90,bgHeight/2+10)
            if teamNameLb then
                teamNameLb:setPosition(teamFlagBg:getPositionX(),8)
            end
            resultLb:setPosition(bgWidth/2-75,bgHeight/2)
        else
            teamFlagBg:setPosition(bgWidth-90,bgHeight/2+10)
            if teamNameLb then
                teamNameLb:setPosition(teamFlagBg:getPositionX(),8)
            end
            resultLb:setPosition(bgWidth/2+75,bgHeight/2)
        end
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setContentSize(CCSize(self.tvBgWidth,G_VisibleSizeHeight-350-serverNameBgSp:getContentSize().height))
    blackBg:setPosition(G_VisibleSizeWidth/2,self.panelLineBg:getPositionY()-self.panelLineBg:getContentSize().height)
    self.bgLayer:addChild(blackBg,1)

    self.cellHeight = 180
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,blackBg:getContentSize().height-10),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(25,blackBg:getPositionY()+5)
    self.bgLayer:addChild(self.listTv,2)
    self.listTv:setMaxDisToBottomOrTop(80)

    if self.tvNum<=0 then
        local noNumLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_prompt_3"),G_t4,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noNumLb:setAnchorPoint(ccp(0.5,0.5))
        noNumLb:setPosition(getCenterPoint(blackBg))
        blackBg:addChild(noNumLb,2)
    end

    self.scoreLb:setString(self.teamScore1.." : "..self.teamScore2)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionTeamResultDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local function clickHandler()
            if self and self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if cellData and cellData[3] then
                    local function requestCallBack(battleData)
                        if battleData then
                            battleScene:initData(battleData,self.layerNum+1)
                        end
                    end
                    oceanExpeditionVoApi:requestPersonBattleData(requestCallBack,cellData[3])
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_battle_prompt_3"),28)
                    do return end
                end
            end
        end

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 2, 2),clickHandler)
        backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight-6))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setPosition(ccp(self.tvBgWidth/2,self.cellHeight/2))
        backSprie:setOpacity(0)
        cell:addChild(backSprie,1)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
        lineSp:setScaleX((bgWidth-6)/lineSp:getContentSize().width)
        lineSp:setPosition(bgWidth/2,0)
        backSprie:addChild(lineSp)

        local vsSp=CCSprite:createWithSpriteFrameName("oe_vs_flag.png")
        vsSp:setPosition(getCenterPoint(backSprie))
        backSprie:addChild(vsSp)

        for k=1,2 do
            local userData = cellData[k]
            local pic = userData[3]
            local picBox = {userData[4],userData[5]}
            local photoSp = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"changePicBg.png",nil,userData[1],"changePicBgBox.png")
            photoSp:setAnchorPoint(ccp(0.5,0.5))
            local photoWidth = 100
            photoSp:setScale(photoWidth/photoSp:getContentSize().height)
            backSprie:addChild(photoSp)

            local nameLb = GetTTFLabelWrap(userData[2],20,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            nameLb:setAnchorPoint(ccp(0.5,0))
            nameLb:setColor(G_ColorGreen)
            backSprie:addChild(nameLb) 

            local resultStr = getlocal("oceanExpedition_battle_result_2")
            if userData[8]~=nil then
                resultStr = getlocal("oceanExpedition_battle_result_"..userData[8])
            end
            -- 结果
            local resultLb = GetTTFLabelWrap(resultStr,23,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            resultLb:setAnchorPoint(ccp(0.5,0.5))
            resultLb:setColor(G_ColorRedFlower)
            if userData[8]==1 then
                resultLb:setColor(G_ColorEquipGreen)
                if k==1 then
                    self.teamScore1 = self.teamScore1 + 1
                else
                    self.teamScore2 = self.teamScore2 + 1
                end
            end
            backSprie:addChild(resultLb)

            if k==1 then
                photoSp:setPosition(100,bgHeight/2+15)
                if nameLb then
                    nameLb:setPosition(photoSp:getPositionX(),10)
                end
                resultLb:setPosition(bgWidth/2-75,bgHeight/2)
            else
                photoSp:setPosition(bgWidth-100,bgHeight/2+15)
                if nameLb then
                    nameLb:setPosition(photoSp:getPositionX(),10)
                end
                resultLb:setPosition(bgWidth/2+75,bgHeight/2)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function oceanExpeditionTeamResultDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function oceanExpeditionTeamResultDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    if self.loadPlist==true then
        G_rp("public/allianceDomain/allianceDomainImage2")
    end

    self = nil    
    G_displayAllCommonDialog()

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")
end