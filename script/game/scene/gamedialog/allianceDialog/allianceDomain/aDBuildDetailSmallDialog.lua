-- 建筑详情小面板（自己军团查看炮台和查看其他军团的各个建筑）
aDBuildDetailSmallDialog=smallDialog:new()
function aDBuildDetailSmallDialog:new(bid,data,isSelfAlliance)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.dialogWidth = 530
    nc.dialogHeight = data~=nil and 350 or 250

    nc.buildId = bid -- 建筑ID
    nc.data = data
    nc.isSelfAlliance = isSelfAlliance

    G_ap("public/allianceDomain/allianceDomainImage2")

    --地形图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")

    G_ap("public/allianceDomain/allianceDomainMiniMap")
    return nc
end

function aDBuildDetailSmallDialog:init(layerNum)
    if allianceDomainVoApi:checkIsDomainWarStart()==false then
        self.dialogHeight = 250
    end
    self.layerNum=layerNum
    local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
    local lastLv = self.data~=nil and self.data.level or buildVo.level
    self.buildType = allianceBuid.btype[self.buildId]
    if self.buildType == nil then
        do return end
    end
    
    local function nilFunc()
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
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
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(allianceDomainVoApi:getBuildingNameByType(tonumber(RemoveFirstChar(self.buildId)),lastLv),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    if self.isSelfAlliance==true then
        local function showInfo()
            PlayEffect(audioCfg.mouseClick)
            local tabStr={" ",
                getlocal("allianceDomain_paoTa_info5",{(allianceDomainVoApi:getPaoTaDamge(self.buildId)*100).."%%"}),"\n",
                getlocal("allianceDomain_paoTa_info4"),
                " ",
                getlocal("allianceDomain_paoTa_info3"),
                getlocal("allianceDomain_paoTa_info2"),
                getlocal("allianceDomain_paoTa_info1"),
                " "}
            local tabColor={}
            local td=smallDialog:new()
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,tabColor,nil,nil,true)
            sceneGame:addChild(dialog,self.layerNum+1) 
        end
        local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(50,self.dialogHeight - 46 - 50))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(infoBtn)
    end

    local buildCfg = allianceDomainVoApi:getBuildingCfgByType(self.buildType)

    local buildIcon = allianceDomainVoApi:getBuildingIconByTypeAndLv(self.buildType,lastLv)
    local buildSp = CCSprite:createWithSpriteFrameName(buildIcon)
    buildSp:setAnchorPoint(ccp(0.5,0.5))
    local diffY = 0
    if self.buildType==1 then
        buildSp:setScale(0.85)
    elseif self.buildType==6 then
        diffY = -20
    end
    buildSp:setPosition(ccp(135,self.dialogHeight-46-90+diffY))
    self.bgLayer:addChild(buildSp)

    local fontSize,fontColor = 20,ccc3(101,227,254)
    local posX = 250
    local posY = self.dialogHeight - 46 -40

    if self.isSelfAlliance==true then

        if self.data==nil then
            posY = self.dialogHeight/2
        end

        -- 炮台伤害
        local icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)

        local attackLb = GetTTFLabel(getlocal("allianceDomain_cannon_attack"),fontSize)
        attackLb:setAnchorPoint(ccp(0,0.5))
        attackLb:setPosition(posX + icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(attackLb)
        attackLb:setColor(fontColor)

        local attackValueLb = GetTTFLabel(":"..(allianceDomainVoApi:getPaoTaDamge(self.buildId)*100).."%",fontSize)
        attackValueLb:setAnchorPoint(ccp(0,0.5))
        attackValueLb:setPosition(attackLb:getPositionX() + attackLb:getContentSize().width,posY)
        self.bgLayer:addChild(attackValueLb)
        attackValueLb:setColor(ccc3(75,226,125))
    else

        -- 军团名
        local aNameLb = GetTTFLabel(getlocal("alliance_list_scene_alliance_name"),fontSize)
        aNameLb:setAnchorPoint(ccp(0,0.5))
        aNameLb:setPosition(posX,posY)
        self.bgLayer:addChild(aNameLb)
        aNameLb:setColor(fontColor)

        local aNameValueLb = GetTTFLabel(":"..self.data.allianceName,fontSize)
        aNameValueLb:setAnchorPoint(ccp(0,0.5))
        aNameValueLb:setPosition(aNameLb:getPositionX() + aNameLb:getContentSize().width,posY)
        self.bgLayer:addChild(aNameValueLb)
        aNameValueLb:setColor(ccc3(75,226,125))

    end
    
    posY = posY - 40
    -- 基地耐久
    local icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
    icon:setPosition(ccp(posX,posY))
    self.bgLayer:addChild(icon)
    
    local durableLb = GetTTFLabel(getlocal("allianceDomain_hp")..":",fontSize)
    durableLb:setAnchorPoint(ccp(0,0.5))
    durableLb:setPosition(posX + icon:getContentSize().width/2,posY)
    self.bgLayer:addChild(durableLb)
    durableLb:setColor(fontColor)

    self.durableValueLb = GetTTFLabel(getlocal("world_war_landType_unknow"),fontSize)
    self.durableValueLb:setAnchorPoint(ccp(0,0.5))
    self.durableValueLb:setPosition(durableLb:getPositionX() + durableLb:getContentSize().width,posY)
    self.bgLayer:addChild(self.durableValueLb)
    self.durableValueLb:setColor(ccc3(75,226,125))

    if self.data then
        posY = posY - 40
        
        icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)
        -- 坐标
        local aPosLb = GetTTFLabel(getlocal("worldRebel_position"),fontSize)
        aPosLb:setAnchorPoint(ccp(0,0.5))
        aPosLb:setPosition(posX+icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(aPosLb)
        aPosLb:setColor(fontColor)

        local aPosValueLb = GetTTFLabel("("..self.data.x..","..self.data.y..")",fontSize)
        aPosValueLb:setAnchorPoint(ccp(0,0.5))
        aPosValueLb:setPosition(aPosLb:getPositionX() + aPosLb:getContentSize().width,posY)
        self.bgLayer:addChild(aPosValueLb)
        aPosValueLb:setColor(ccc3(75,226,125))

        posY = posY - 40
        -- 地形
        icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)
        
        local landType=worldBaseVoApi:getGroundType(self.data.x,self.data.y)
        local seaTypeLb = GetTTFLabel(getlocal("BossBattle_ground"),fontSize)
        seaTypeLb:setAnchorPoint(ccp(0,0.5))
        seaTypeLb:setPosition(posX + icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(seaTypeLb)
        seaTypeLb:setColor(fontColor)

        local seaTypeValueLb = GetTTFLabel(": "..getlocal("world_ground_name_"..landType),fontSize)
        seaTypeValueLb:setAnchorPoint(ccp(0,0.5))
        seaTypeValueLb:setPosition(seaTypeLb:getPositionX() + seaTypeLb:getContentSize().width,posY)
        self.bgLayer:addChild(seaTypeValueLb)
        seaTypeValueLb:setColor(ccc3(75,226,125))

        local function onShowLandType()
            G_showLandType(self.layerNum+1,self.data.x,self.data.y)
        end
        local landTypeInfoItem=GetButtonItem("rebel_desBtn.png","rebel_desBtn_down.png","rebel_desBtn_down.png",onShowLandType)
        landTypeInfoItem:setScale(0.6)
        landTypeInfoItem:setAnchorPoint(ccp(0,0.5))
        landTypeInfoItem:setPosition(seaTypeValueLb:getPositionX() + seaTypeValueLb:getContentSize().width+5,posY)
        local landTypeInfoBtn=CCMenu:createWithItem(landTypeInfoItem)
        landTypeInfoBtn:setPosition(0,0)
        landTypeInfoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
        self.bgLayer:addChild(landTypeInfoBtn)
    end

    
    -- 自己军团炮台，显示驻防部队按钮
    if self.isSelfAlliance==true then
        if allianceDomainVoApi:checkIsDomainWarStart()==true then
            if self.data then
                local function onHelpTroop()
                    PlayEffect(audioCfg.mouseClick)
                    allianceDomainVoApi:ShowTroopListSmallDialog(layerNum+1,self,self.data)
                end
                local helpTroopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onHelpTroop,2,getlocal("alliance_list_check_info"),24,11)
                helpTroopItem:setScale(0.95)
                helpTroopItem:setPosition(ccp(self.dialogWidth/2,55))
                local btnLb = tolua.cast(helpTroopItem:getChildByTag(11),"CCLabelTTF")
                if btnLb then
                    btnLb:setColor(ccc3(205,253,255))
                end 
                local btnMenu = CCMenu:createWithItem(helpTroopItem)
                btnMenu:setPosition(0,0)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                self.bgLayer:addChild(btnMenu)
            end
        end

        local function refreshDurableLb(nowDura)
            if self.durableValueLb then
                local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
                local maxDura = allianceDomainVoApi:getBuildMaxDurable(self.buildType,buildVo.level)
                local showDura = maxDura-nowDura
                self.durableValueLb:setString(showDura.."/"..maxDura)
                if showDura<=0 then
                    self.durableValueLb:setColor(G_ColorRed)
                end
            end
        end
        if allianceDomainVoApi:checkIsDomainWarStart()==true then
            allianceDomainVoApi:requestBuildDurable(refreshDurableLb,self.buildId)
        else
            refreshDurableLb(0)
        end
    else
        if self.data then
            local costGems = allianceDomainWar.spyCost
            local isSelfOccupy = allianceDomainVoApi:checkBuildOccupyBySelf(self.data.x,self.data.y)
            if isSelfOccupy==true then
                costGems = 0
            end
            local isRequesting = false
            -- 其他军团炮台，显示侦查和进攻
            local function onSearch()
                if isRequesting==true then
                    do return end
                end
                PlayEffect(audioCfg.mouseClick)
                -- 判断我方参战条件
                if allianceDomainVoApi:checkBaseNeedForSelf()==false then
                    do return end
                end
                -- 判断对方参战条件
                if allianceDomainVoApi:checkBaseNeedForOther(self.data)==false then
                    do return end
                end
                local function scoutHandler( ... )
                    local function requestScoutCallBack(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            playerVoApi:setGems(playerVoApi:getGems()-costGems)
                            self:close()
                            if sData.data then
                                allianceDomainVoApi:showAllianceDomainScoutReportDialog(self.layerNum+1,sData.data,true,self.data)
                            end
                        elseif sData.ret==-8435 then -- 建筑已损毁 更新本地损毁列表
                            local mapId = G_getMidByPos(self.data.x,self.data.y)
                            allianceDomainVoApi:setDomainBuildDestroy(mapId)
                        end
                        isRequesting=false
                    end
                    isRequesting = true
                    socketHelper:scoutForDomain(requestScoutCallBack,self.data,costGems)
                end
                if costGems>0 then
                    if costGems>playerVoApi:getGems() then
                        GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),layerNum+1,costGems)
                    else
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),scoutHandler,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_scout_prompt",{costGems}),nil,layerNum+1)
                    end
                else
                    scoutHandler()
                end
            end
            local searchStr = getlocal("scout_btn")
            if isSelfOccupy==true then
                searchStr = getlocal("alliance_list_check_info")
            end
            local searchItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onSearch,2,searchStr,24,11)
            searchItem:setScale(0.95)
            searchItem:setPosition(ccp(self.dialogWidth/4,55))
            local btnLb = tolua.cast(searchItem:getChildByTag(11),"CCLabelTTF")
            if btnLb then
                btnLb:setColor(ccc3(205,253,255))
            end
            if costGems>0 then
                local gemsIconSp=CCSprite:createWithSpriteFrameName("IconGold.png")
                gemsIconSp:setAnchorPoint(ccp(0.5,0.5))
                gemsIconSp:setPosition(searchItem:getPositionX()-35,searchItem:getPositionY()+searchItem:getContentSize().height/2+gemsIconSp:getContentSize().height/2)
                self.bgLayer:addChild(gemsIconSp)

                local costGemsLb=GetTTFLabel(allianceDomainWar.spyCost,G_t11)
                costGemsLb:setAnchorPoint(ccp(0,0.5))
                costGemsLb:setPosition(gemsIconSp:getPositionX()+gemsIconSp:getContentSize().width/2,gemsIconSp:getPositionY())
                if allianceDomainWar.spyCost>playerVoApi:getGems() then
                    costGemsLb:setColor(G_ColorRed)
                end
                self.bgLayer:addChild(costGemsLb)
            end

            -- 进攻
            local function onAttack()
                PlayEffect(audioCfg.mouseClick)
                if allianceDomainVoApi:checkBeforeAttack(self.data)==true then
                    allianceDomainVoApi:showAttackDialog(self.layerNum+1,self.data,1)
                    self:close()
                end
            end
            local attackItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onAttack,2,getlocal("RankScene_attack"),24,11)
            attackItem:setScale(0.95)
            attackItem:setPosition(ccp(self.dialogWidth*3/4,55))
            btnLb = tolua.cast(attackItem:getChildByTag(11),"CCLabelTTF")
            if btnLb then
                btnLb:setColor(ccc3(205,253,255))
            end 
            local btnMenu = CCMenu:createWithItem(searchItem)
            btnMenu:addChild(attackItem)
            btnMenu:setPosition(0,0)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            self.bgLayer:addChild(btnMenu)
        end
    end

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

function aDBuildDetailSmallDialog:dispose()

    self.dialogWidth = nil
    self.dialogHeight=nil 

    self.buildId=nil -- 建筑ID
    self.buildType = nil--建筑类型
    self.data = nil

    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_smallContentBg.jpg")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")

    G_rp("public/allianceDomain/allianceDomainMiniMap")
end




