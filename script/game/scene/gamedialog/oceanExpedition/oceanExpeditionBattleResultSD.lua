-- 远洋出征 战斗结果小面板
oceanExpeditionBattleResultSD=smallDialog:new()
function oceanExpeditionBattleResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 750

    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function oceanExpeditionBattleResultSD:init(layerNum,parent,resultData,roundIdx)

    self.layerNum=layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height+3))
    dialogBg:addChild(closeBtn)

    local headerSp = CCSprite:createWithSpriteFrameName("SuccessHeader.png")
    headerSp:setPosition(self.dialogWidth/2,self.dialogHeight+15)
    headerSp:setScale(0.8)
    dialogBg:addChild(headerSp,2)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-70))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-51))
    dialogBg:addChild(blackBg)

    local serverNameBgSp = CCSprite:createWithSpriteFrameName("oe_vs_bg.png")
    serverNameBgSp:setAnchorPoint(ccp(0.5,1))
    serverNameBgSp:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    local nameBgScale = blackBg:getContentSize().width/serverNameBgSp:getContentSize().width
    serverNameBgSp:setScaleX(nameBgScale)
    blackBg:addChild(serverNameBgSp,1)

    local serverList = resultData[1] or {}
    local posXTb = {serverNameBgSp:getContentSize().width/4,serverNameBgSp:getContentSize().width*3/4}
    for k,v in pairs(serverList) do
        local serverNameLb = GetTTFLabelWrap(GetServerNameByID(v),23,CCSizeMake((serverNameBgSp:getContentSize().width-60)/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        serverNameLb:setAnchorPoint(ccp(0.5,0.5))
        serverNameLb:setPosition(posXTb[k],serverNameBgSp:getContentSize().height/2)
        serverNameLb:setScaleX(1/nameBgScale)
        serverNameBgSp:addChild(serverNameLb)
    end

    local scoreLb = GetTTFLabelWrap("",25,CCSizeMake(60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    scoreLb:setAnchorPoint(ccp(0.5,0.5))
    scoreLb:setPosition(getCenterPoint(serverNameBgSp))
    scoreLb:setScaleX(1/nameBgScale)
    serverNameBgSp:addChild(scoreLb)

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(self.dialogWidth/2,serverNameBgSp:getPositionY()-serverNameBgSp:getContentSize().height-20)
    blackBg:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result"),23,CCSizeMake(titleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+5)
    titleBg:addChild(titleLb)

    local listData = resultData[2] or {}
    local cellWidth = self.dialogWidth 
    local cellHeight = 170
    local cellNum = SizeOfTable(listData)

    local serverScore1 = 0
    local serverScore2 = 0

    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellData = listData[idx+1]

            local function clickHandler()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if cellData[1] and cellData[1][1] and cellData[2][1] then
                        oceanExpeditionVoApi:showTeamResultDialog(self.layerNum+1,roundIdx,serverList[1],serverList[2],cellData)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_battle_prompt_3"),28)
                        do return end
                    end
                end
            end

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 2, 2),clickHandler)
            backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:setPosition(cellWidth/2,cellHeight/2)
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

            for k,v in pairs(cellData) do
                local teamId = v[1]
                local score = v[3] or 0
                if k==1 then
                    serverScore1 = serverScore1 + score
                else
                    serverScore2 = serverScore2 + score
                end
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

                local resultStr = getlocal("oceanExpedition_battle_result_2")
                if v[2]~=nil then
                    resultStr = getlocal("oceanExpedition_battle_result_"..v[2])
                end
                -- 结果
                local resultLb = GetTTFLabelWrap(resultStr,G_getLS(23,18),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth,blackBg:getContentSize().height-10-40-60),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,120))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    scoreLb:setString(serverScore1.." : "..serverScore2)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,blackBg:getPositionY()-100)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,blackBg:getPositionY()-blackBg:getContentSize().height)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function oceanExpeditionBattleResultSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end




