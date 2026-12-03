greatRouteIslandDetailDialog=commonDialog:new()

function greatRouteIslandDetailDialog:new(landId,landType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.landId = landId
    nc.landType = landType

    if landType==2 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/t99999Image.plist")
    elseif landType==3 or landType==6 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/nbSkill.plist")--信息条背景（nbSkillBorder1.png）
    end

    return nc
end

--设置或修改每个Tab页签
function greatRouteIslandDetailDialog:resetTab()
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-100)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+60))

    self.posXStart = 45
    self.posYDiff = G_is5x(G_getLS(25,15),10)
    if G_isIOS()==false then
        self.posYDiff = 10
    end
    self.fontWidth = G_getLS(125,150)
end

function greatRouteIslandDetailDialog:initTopContent()

    local titleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(25,G_VisibleSizeHeight-105)
    self.bgLayer:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("greatRoute_island_info_title"),G_t5,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(20,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb,1)

    local fontLb1 = GetTTFLabelWrap(getlocal("greatRoute_island_statusFont2"),G_getLS(20,16),CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    fontLb1:setAnchorPoint(ccp(0,1))
    fontLb1:setPosition(self.posXStart,titleBg:getPositionY()-titleBg:getContentSize().height-self.posYDiff)
    fontLb1:setColor(G_subTitleColor)
    self.bgLayer:addChild(fontLb1,1)

    local fontLb2 = GetTTFLabelWrap(getlocal("greatRoute_island_statusFont3"),G_getLS(20,16),CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    fontLb2:setAnchorPoint(ccp(0,1))
    fontLb2:setPosition(self.posXStart,fontLb1:getPositionY()-fontLb1:getContentSize().height-self.posYDiff)
    fontLb2:setColor(G_subTitleColor)
    self.bgLayer:addChild(fontLb2,1)

    local landCfg = greatRouteVoApi:getIslandCfg(self.landId)
    local fontLb3 = GetTTFLabelWrap(getlocal("greatRoute_island_info_"..self.landType.."1",{landCfg.passNeed}),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    fontLb3:setAnchorPoint(ccp(0,0.5))
    fontLb3:setPosition(fontLb1:getPositionX()+fontLb1:getContentSize().width,fontLb1:getPositionY()-fontLb1:getContentSize().height/2)
    self.bgLayer:addChild(fontLb3,1)

    local fontLb4 = GetTTFLabelWrap(getlocal("greatRoute_island_info_"..self.landType.."2"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    fontLb4:setAnchorPoint(ccp(0,0.5))
    fontLb4:setPosition(fontLb2:getPositionX()+fontLb2:getContentSize().width,fontLb2:getPositionY()-fontLb2:getContentSize().height/2)
    self.bgLayer:addChild(fontLb4,1)
end

function greatRouteIslandDetailDialog:initCenterContent()

    local titleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(25,G_VisibleSizeHeight-(G_isIOS()==true and 255 or 265))
    self.bgLayer:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("super_weapon_challenge_reward_preview"),G_t5,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(20,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb,1)

    local fontLb1 = GetTTFLabelWrap(getlocal("greatRoute_island_reward"..self.landType.."1"),G_getLS(20,16),CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    fontLb1:setAnchorPoint(ccp(0,1))
    fontLb1:setPosition(self.posXStart,titleBg:getPositionY()-titleBg:getContentSize().height-self.posYDiff)
    fontLb1:setColor(G_subTitleColor)
    self.bgLayer:addChild(fontLb1,1)

    local fontLb2 = GetTTFLabelWrap(getlocal("greatRoute_island_reward"..self.landType.."2"),G_getLS(20,16),CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    fontLb2:setAnchorPoint(ccp(0,1))
    fontLb2:setPosition(self.posXStart,fontLb1:getPositionY()-fontLb1:getContentSize().height-self.posYDiff)
    fontLb2:setColor(G_subTitleColor)
    self.bgLayer:addChild(fontLb2,1)

    local spWidth = 45
    local pointSp11 = CCSprite:createWithSpriteFrameName("greatRoute_pointIcon.png")
    pointSp11:setAnchorPoint(ccp(0,0.5))
    pointSp11:setPosition(fontLb1:getPositionX()+fontLb1:getContentSize().width,fontLb1:getPositionY()-fontLb1:getContentSize().height/2)
    pointSp11:setScale(spWidth/pointSp11:getContentSize().width)
    self.bgLayer:addChild(pointSp11,1)

    local landCfg = greatRouteVoApi:getIslandCfg(self.landId)
    local fontLb11 = GetTTFLabelWrap("x"..landCfg.perScore,G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-150-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    fontLb11:setAnchorPoint(ccp(0,0.5))
    fontLb11:setPosition(pointSp11:getPositionX()+spWidth+5,pointSp11:getPositionY())
    self.bgLayer:addChild(fontLb11,1)

    -- local pointSp22 = CCSprite:createWithSpriteFrameName("greatRoute_pointIcon.png")
    -- pointSp22:setAnchorPoint(ccp(0,0.5))
    -- pointSp22:setPosition(,)
    -- pointSp22:setScale(spWidth/pointSp22:getContentSize().width)
    -- self.bgLayer:addChild(pointSp22,1)

    local fontLb22 = GetTTFLabelWrap("x"..landCfg.aliScore..G_getLS(""," ")..getlocal("greatRoute_eventAddPoint2"),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-150-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    fontLb22:setAnchorPoint(ccp(0,0.5))
    fontLb22:setPosition(fontLb2:getPositionX()+fontLb2:getContentSize().width+5,fontLb2:getPositionY()-fontLb2:getContentSize().height/2)
    self.bgLayer:addChild(fontLb22,1)

    local endPosY = fontLb2:getPositionY()-fontLb2:getContentSize().height-self.posYDiff
    if greatRouteVoApi:checkHasEnemy(self.landType)==true then
        local fontLb3 = GetTTFLabelWrap(getlocal("greatRoute_island_reward"..self.landType.."3"),G_getLS(20,16),CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        fontLb3:setAnchorPoint(ccp(0,1))
        fontLb3:setPosition(self.posXStart,endPosY)
        fontLb3:setColor(G_subTitleColor)
        self.bgLayer:addChild(fontLb3,1)

        local pointSp33 = CCSprite:createWithSpriteFrameName("greatRoute_pointIcon.png")
        pointSp33:setAnchorPoint(ccp(0,0.5))
        pointSp33:setPosition(fontLb3:getPositionX()+fontLb3:getContentSize().width,fontLb3:getPositionY()-fontLb3:getContentSize().height/2)
        pointSp33:setScale(spWidth/pointSp33:getContentSize().width)
        self.bgLayer:addChild(pointSp33,1)

        local fontLb33 = GetTTFLabelWrap("x"..landCfg.killScore,G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-150-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        fontLb33:setAnchorPoint(ccp(0,0.5))
        fontLb33:setPosition(pointSp33:getPositionX()+spWidth+5,pointSp33:getPositionY())
        self.bgLayer:addChild(fontLb33,1)

        endPosY = fontLb3:getPositionY()-fontLb3:getContentSize().height-self.posYDiff

        if self.landType==6 then -- 矿场需要提示文字
            local fontLb4 = GetTTFLabelWrap(getlocal("greatRoute_island_enemy_prompt",{((landCfg.invadeDecrease or 0)*100).."%%"}),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            fontLb4:setAnchorPoint(ccp(0,1))
            fontLb4:setPosition(self.posXStart,endPosY)
            self.bgLayer:addChild(fontLb4,1)

            endPosY = fontLb4:getPositionY()-fontLb4:getContentSize().height-self.posYDiff
        end
    end
    return endPosY
end

function greatRouteIslandDetailDialog:initBottomContent(startPosY)

    local titleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
    titleBg:setAnchorPoint(ccp(0,1))
    titleBg:setPosition(25,startPosY)
    self.bgLayer:addChild(titleBg)

    local titleStr = getlocal("greatRoute_island_enemy_title")
    if self.landType==5 then
        titleStr = getlocal("greatRoute_landEvent_title")
    end
    local titleLb = GetTTFLabelWrap(titleStr,G_t5,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(20,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb,1)

    local posY = titleBg:getPositionY()-titleBg:getContentSize().height-(self.posYDiff)
    local endPosY = titleBg:getPositionY()-titleBg:getContentSize().height-self.posYDiff
    self.enemyNum = 0
    if self.landType==5 then
        for i=1,5 do

            -- 后边的解释
            local fontLb1 = GetTTFLabelWrap(getlocal("greatRoute_landEvent_desc"..i.."2"),G_t5,CCSizeMake(G_VisibleSizeWidth-100-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            fontLb1:setAnchorPoint(ccp(0,1))
            fontLb1:setPosition(self.posXStart+self.fontWidth,posY)
            self.bgLayer:addChild(fontLb1,1)

            -- 前面的文字
            local fontLb2 = GetTTFLabelWrap(getlocal("greatRoute_landEvent_desc"..i.."1"),G_t4,CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            fontLb2:setAnchorPoint(ccp(0,0.5))
            fontLb2:setPosition(self.posXStart,fontLb1:getPositionY()-fontLb1:getContentSize().height/2)
            self.bgLayer:addChild(fontLb2,1)

            posY = posY - fontLb1:getContentSize().height - (self.posYDiff)
        end
    elseif self.landType==2 then

        local bossFleetIcon=CCSprite:createWithSpriteFrameName("t99999_1.png")
        local bossScale = 0.7
        bossFleetIcon:setScale(bossScale)
        bossFleetIcon:setAnchorPoint(ccp(0.5,1))
        bossFleetIcon:setPosition(G_VisibleSizeWidth/2,titleBg:getPositionY()-titleBg:getContentSize().height-self.posYDiff)
        self.bgLayer:addChild(bossFleetIcon)

        local landCfg = greatRouteVoApi:getIslandCfg(self.landId)
        self.fontWidth = 140    
        -- boss等级
        local fontLb1 = GetTTFLabelWrap(getlocal("greatRoute_island_bossLv"),G_t4,CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        fontLb1:setAnchorPoint(ccp(0,1))
        fontLb1:setPosition(self.posXStart,bossFleetIcon:getPositionY()-bossFleetIcon:getContentSize().height*bossScale-(self.posYDiff))
        self.bgLayer:addChild(fontLb1,1)

        local fontLb2 = GetTTFLabelWrap(landCfg.bossLevel,G_t5,CCSizeMake(G_VisibleSizeWidth-100-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        fontLb2:setAnchorPoint(ccp(0,0.5))
        fontLb2:setPosition(self.posXStart+self.fontWidth,fontLb1:getPositionY()-fontLb1:getContentSize().height/2)
        self.bgLayer:addChild(fontLb2,1)

        -- boss血量
        local fontLb3 = GetTTFLabelWrap(getlocal("greatRoute_island_bossHp"),G_t4,CCSizeMake(self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        fontLb3:setAnchorPoint(ccp(0,1))
        fontLb3:setPosition(self.posXStart,fontLb1:getPositionY()-fontLb1:getContentSize().height-(self.posYDiff))
        self.bgLayer:addChild(fontLb3,1)

        local fontLb4 = GetTTFLabelWrap(FormatNumber(greatRouteVoApi:getBossHp(landCfg.bossLevel)),G_t5,CCSizeMake(G_VisibleSizeWidth-100-self.fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        fontLb4:setAnchorPoint(ccp(0,0.5))
        fontLb4:setPosition(self.posXStart+self.fontWidth,fontLb3:getPositionY()-fontLb3:getContentSize().height/2)
        self.bgLayer:addChild(fontLb4,1)
    elseif self.landType==4 then
        local landCfg = greatRouteVoApi:getIslandCfg(self.landId)
        local gameCfg = greatRouteVoApi:getMiniGameCfg(landCfg.miniGame)
        local descLb = GetTTFLabelWrap(getlocal("greatRoute_gameDesc"..gameCfg.type,{gameCfg.require}),G_t15,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(50,posY)
        self.bgLayer:addChild(descLb,1)

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local gameDescBg = CCSprite:create("public/greatRoute/greatRouteInfoBg"..gameCfg.type..".jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        gameDescBg:setAnchorPoint(ccp(0.5,1))
        gameDescBg:setPosition(G_VisibleSizeWidth/2,descLb:getPositionY()-descLb:getContentSize().height - self.posYDiff)
        self.bgLayer:addChild(gameDescBg)

        if gameCfg.type==1 then
            local infoLb1 = GetTTFLabelWrap(getlocal("greatRoute_gameGuide"..gameCfg.type.."1"),G_t5,CCSizeMake(240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            infoLb1:setAnchorPoint(ccp(0,1))
            infoLb1:setPosition(25,220)
            gameDescBg:addChild(infoLb1,1)

            local infoLb2 = GetTTFLabelWrap(getlocal("greatRoute_gameGuide"..gameCfg.type.."2"),G_t5,CCSizeMake(240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            infoLb2:setAnchorPoint(ccp(0,1))
            infoLb2:setPosition(350,60)
            gameDescBg:addChild(infoLb2,1)
        elseif gameCfg.type==2 then
            local infoLb1 = GetTTFLabelWrap(getlocal("greatRoute_gameGuide"..gameCfg.type.."1"),G_t5,CCSizeMake(240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            infoLb1:setAnchorPoint(ccp(0,0))
            infoLb1:setPosition(362,326)
            gameDescBg:addChild(infoLb1,1)

            local infoLb2 = GetTTFLabelWrap(getlocal("greatRoute_gameGuide"..gameCfg.type.."2"),G_t5,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            infoLb2:setAnchorPoint(ccp(0,0))
            infoLb2:setPosition(19,212)
            gameDescBg:addChild(infoLb2,1)

            local infoLb3 = GetTTFLabelWrap(getlocal("greatRoute_gameGuide"..gameCfg.type.."3"),G_t5,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            infoLb3:setAnchorPoint(ccp(0,0))
            infoLb3:setPosition(137,45)
            gameDescBg:addChild(infoLb3,1)
        end

    elseif self.landType==3 or self.landType==6 then
        self.enemyList = greatRouteVoApi:getEnemyList(self.landType,self.landId)
        self.enemyNum = #self.enemyList
    end

    return endPosY
end

--设置对话框里的tableView
function greatRouteIslandDetailDialog:initTableView()
    
    self:initTopContent()
    local endPosY = self:initCenterContent()
    endPosY = self:initBottomContent(endPosY)

    if self.landType==3 or self.landType==6 then
        self.tvBgWidth = G_VisibleSizeWidth-50
        self.cellHeight = 150
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tvHeight = endPosY-30
        self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,tvHeight),nil)
        self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.listTv:setPosition(ccp(25,35))
        self.bgLayer:addChild(self.listTv)
        self.listTv:setMaxDisToBottomOrTop(80)

        self.noNumLb = GetTTFLabelWrap(getlocal("greatRoute_enemy_prompt"..self.landType),G_t4,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
        self.noNumLb:setPosition(G_VisibleSizeWidth/2,65+tvHeight/2)
        self.bgLayer:addChild(self.noNumLb,1)
        if self.enemyNum>0 then
            self.noNumLb:setVisible(false)
        end
    end

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function greatRouteIslandDetailDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.enemyNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local shelfData = self.enemyList[idx+1]
        if shelfData then

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),function ()end)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth-8,self.cellHeight-6))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(ccp(4,6))
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local pic = shelfData.pic or 1
            local picBox = {"",""}
            if shelfData.bic and shelfData.aic then
                picBox[1] = {shelfData.bic}
                picBox[2] = {shelfData.aic}
            end
            local playerUid = 0
            if shelfData.uid then
                playerUid = shelfData.uid
            end
            local photoSp = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"changePicBg.png",nil,playerUid,"changePicBgBox.png")
            photoSp:setAnchorPoint(ccp(0,0.5))
            photoSp:setPosition(20,bgHeight/2)
            local photoWidth = 100
            photoSp:setScale(photoWidth/photoSp:getContentSize().height)
            backSprie:addChild(photoSp)

            local strPosx = photoSp:getPositionX()+photoWidth+10
            local nameStr = shelfData.nickName
            if shelfData.serverId then
                nameStr = "S"..shelfData.serverId.." "..nameStr
            end
            -- 名称
            local lbName=GetTTFLabelWrap(nameStr,G_t4,CCSizeMake(bgWidth - 230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            lbName:setAnchorPoint(ccp(0,0.5))
            lbName:setPosition(strPosx,photoSp:getPositionY()+photoWidth/2)
            backSprie:addChild(lbName)

            if self.landType==6 then
                local aNameLb = GetTTFLabelWrap(getlocal("alliance_list_scene_name")..":"..shelfData.allianceName,G_t5,CCSizeMake(bgWidth - 230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                aNameLb:setAnchorPoint(ccp(0,0.5))
                aNameLb:setPosition(strPosx,bgHeight/2)
                backSprie:addChild(aNameLb)
            end

            local powerStr = getlocal("alliance_info_power")..FormatNumber(shelfData.power)
            if self.landType==3 then
                powerStr = G_LV()..shelfData.level
            end
            local powerLb = GetTTFLabelWrap(powerStr,G_t5,CCSizeMake(bgWidth - 230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            powerLb:setAnchorPoint(ccp(0,0.5))
            powerLb:setPosition(strPosx,photoSp:getPositionY()-photoWidth/2)
            backSprie:addChild(powerLb)

            -- 兑换方法
            local function detailHandler()
                if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if self.landType==3 then
                        greatRouteVoApi:showTroopInfoSmallDialog(self.layerNum+1,self,shelfData,self.landId)
                    elseif self.landType==6 then
                        greatRouteVoApi:showTroopInfoSmallDialog(self.layerNum+1,self,playerUid,self.landId,shelfData.serverId)
                    end
                end
            end
            local detailItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",detailHandler,nil,getlocal("alliance_list_check_info"),28)
            detailItem:setAnchorPoint(ccp(1,0.5))
            detailItem:setScale(0.85)
            detailItem:setPosition(bgWidth-20,bgHeight/2)
            local exchangeBtn=CCMenu:createWithItem(detailItem)
            exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
            exchangeBtn:setPosition(0,0)
            backSprie:addChild(exchangeBtn)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function greatRouteIslandDetailDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    if self.landType==2 then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/t99999Image.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("ship/t99999Image.pvr.ccz")
    elseif self.landType==3 or self.landType==6 then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/nbSkill.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/nbSkill.pvr.ccz")

        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")
    end

    self = nil    
end
