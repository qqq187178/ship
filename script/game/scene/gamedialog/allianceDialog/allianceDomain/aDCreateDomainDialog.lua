--公海领地建筑升级
aDCreateDomainDialog=smallDialog:new()
function aDCreateDomainDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 600    

    nc.needRemovePlist = false

    return nc
end

function aDCreateDomainDialog:init(layerNum,costTb,operateCallBack)

    self.layerNum=layerNum

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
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

    local areaPosx = allianceDomainVoApi:getAreaPos()
    local operateType = 2 -- 对领地的操作类型 1=申请 2=搬家 3=恢复
    if allianceDomainVoApi:getAreaStatus()==0 then
        operateType = 3
    elseif areaPosx==nil then
        operateType = 1
    end

    local titleStr = getlocal("allianceDomain_main_build")
    if operateType==2 then
        titleStr = getlocal("allianceDomain_main_move")
    elseif operateType==3 then
        titleStr = getlocal("allianceDomain_main_recovery")
    end
    local titleLb=GetTTFLabel(titleStr,titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    --上部分
    local function touchHander()
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg = CCSprite:create("public/allianceDomain/aD_smallContentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.bgLayer:addChild(upBg)

    -- local buildStr = allianceDomainVoApi:getBuildingIconByTypeAndLv(self.buildType,self.lastLv)
    -- local buildIcon = CCSprite:createWithSpriteFrameName(buildStr)
    -- buildIcon:setPosition(ccp(self.dialogWidth/2, upBg:getPositionY() - upBg:getContentSize().height/2))
    -- self.bgLayer:addChild(buildIcon)

    if CCSprite:createWithSpriteFrameName("aD_black.png")==nil then
        G_ap("public/allianceDomain/allianceDomainImage2")

        self.needRemovePlist = true
    end

    --下部分
    self.exBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),touchHander)
    self.exBg:setAnchorPoint(ccp(0.5,0))
    self.exBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-250))
    self.exBg:setPosition(ccp(self.dialogWidth/2,0))
    self.bgLayer:addChild(self.exBg)

    local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    requireBg:setAnchorPoint(ccp(0.5,1))
    requireBg:setPosition(ccp(self.exBg:getContentSize().width/2,self.exBg:getContentSize().height-10))
    self.exBg:addChild(requireBg)

    local requireStr = getlocal("resourceRequire")
    if costTb then
        requireStr = getlocal("allianceDomain_select_cost_title_"..operateType)
    end
    local requireTitle = GetTTFLabel(requireStr,20)
    requireTitle:setAnchorPoint(ccp(0.5,0.5))
    requireTitle:setPosition(getCenterPoint(requireBg))
    requireBg:addChild(requireTitle)

    local canOperate = true -- 可以操作

    local fontSize = 23
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local posY = requireBg:getPositionY()-requireBg:getContentSize().height-40
    if operateType==1 and costTb==nil then -- 申请的时候，需要判断军团等级

        local needLvLb=GetTTFLabelWrap(getlocal("help5_t2_t1"),fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        needLvLb:setAnchorPoint(ccp(0.5,0.5))
        needLvLb:setPosition(ccp(120,posY))
        self.exBg:addChild(needLvLb)

        local levelLb = GetTTFLabel(G_LV()..allianceVoApi:getSelfAlliance().level.."/"..G_LV()..allianceCity.allianceLevel,fontSize)
        levelLb:setAnchorPoint(ccp(0.5,0.5))
        levelLb:setPosition(ccp(220+20+levelLb:getContentSize().width/2,posY))
        self.exBg:addChild(levelLb)

        local p1Sp
        if allianceCity.allianceLevel<=allianceVoApi:getSelfAlliance().level then
            levelLb:setColor(ccc3(75,226,125))
            p1Sp=CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
        else
            levelLb:setColor(ccc3(249,78,65))
            p1Sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
            canOperate = false
        end
        p1Sp:setAnchorPoint(ccp(0.5,0.5))
        p1Sp:setPosition(ccp(self.dialogWidth-70,posY))
        self.exBg:addChild(p1Sp)

        posY = posY - needLvLb:getContentSize().height - 15
    end

    local needValueTb = {}

    if costTb then
        needValueTb = costTb
    else
        local domainMainBuildVo = allianceDomainVoApi:getBuildiingVoByBId("b1")
        local needValue = 0
        if operateType==1 then
            needValue = allianceCity.buildCost
        elseif operateType==2 then
            needValue = allianceCity.moveCost
            if domainMainBuildVo and domainMainBuildVo.level and domainMainBuildVo.level>0 then
                needValue = needValue*domainMainBuildVo.level
            end
        elseif operateType==3 then  
            needValue = allianceCity.recoveryCost
            if domainMainBuildVo and domainMainBuildVo.level and domainMainBuildVo.level>0 then
                needValue = needValue*domainMainBuildVo.level
            end
            -- 如果繁荣度足够，那么建造费用免费（合服之后免费）
            if allianceDomainVoApi:checkDevelopEnough()==true then
                needValue = 0
            end
        end
        table.insert(needValueTb,{type=2,value=needValue})
    end

    local typeStr = {getlocal("gem"),getlocal("alliance_funds")}
    local hasNumTb = {playerVoApi:getGems(),allianceVoApi:getAlliancePoint()} 
    for k,v in pairs(needValueTb) do

        if k==2 then
            local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            requireBg:setAnchorPoint(ccp(0.5,1))
            requireBg:setPosition(ccp(self.exBg:getContentSize().width/2,posY))
            self.exBg:addChild(requireBg)

            local requireTitle = GetTTFLabel(getlocal("allianceDomain_select_cost_title_4"),20)
            requireTitle:setAnchorPoint(ccp(0.5,0.5))
            requireTitle:setPosition(getCenterPoint(requireBg))
            requireBg:addChild(requireTitle)

            posY = posY-requireBg:getContentSize().height-40
        end

        -- 三种操作都需要军团资金
        local needMoneyLb=GetTTFLabelWrap(typeStr[v.type],fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        needMoneyLb:setAnchorPoint(ccp(0.5,0.5))
        needMoneyLb:setPosition(ccp(120,posY))
        self.exBg:addChild(needMoneyLb)

        local moneyLb = GetTTFLabel(FormatNumber(hasNumTb[v.type]).."/"..FormatNumber(v.value),fontSize)
        moneyLb:setAnchorPoint(ccp(0.5,0.5))
        moneyLb:setPosition(ccp(220+20+moneyLb:getContentSize().width/2,posY))
        self.exBg:addChild(moneyLb)

        local p1Sp
        if v.value<=hasNumTb[v.type] then
            moneyLb:setColor(ccc3(75,226,125))
            p1Sp=CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
        else
            moneyLb:setColor(ccc3(249,78,65))
            p1Sp=CCSprite:createWithSpriteFrameName("aD_iconFault.png")
            canOperate = false
        end
        p1Sp:setAnchorPoint(ccp(0.5,0.5))
        p1Sp:setPosition(ccp(self.dialogWidth-70,posY))
        self.exBg:addChild(p1Sp)

        posY = posY - needMoneyLb:getContentSize().height - 15
    end

    local btnStr = getlocal("allianceDomain_select_area")
    if costTb then
        btnStr = getlocal("confirm")
    end
    local function btnClick()
        PlayEffect(audioCfg.mouseClick)
        if canOperate==true then
            self:close()
            if operateCallBack then
                operateCallBack()
            else
                G_closeAllCommonDialog()
                allianceDomainVoApi:createHandler()
            end            
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_dayRecharge_no"),28)
        end
    end
    self.btnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnClick,11,btnStr,fontSize)
    local upgradeMenu=CCMenu:createWithItem(self.btnItem)
    upgradeMenu:setPosition(ccp(self.exBg:getContentSize().width/2,60))
    upgradeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.exBg:addChild(upgradeMenu)

    -- 搬家需要显示CD时间
    if operateType==2 and allianceDomainVoApi:getBaseMoveCdTime()>0 then

        local timeStr = GetTimeStrForFleetSlot(allianceDomainVoApi:getBaseMoveCdTime())
        timeStr = getlocal("allianceDomain_move_cd",{timeStr})
        self.cdTimeLabel = GetTTFLabel(timeStr,25)
        self.cdTimeLabel:setAnchorPoint(ccp(0.5,0))
        self.cdTimeLabel:setPosition(ccp(self.exBg:getContentSize().width/2,110))
        self.cdTimeLabel:setColor(G_ColorRed)
        self.exBg:addChild(self.cdTimeLabel)

        self.btnItem:setEnabled(false)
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

    base:addNeedRefresh(self)

    self:showAllianceBase()
end

function aDCreateDomainDialog:showAllianceBase()

    local cityBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    cityBg:setContentSize(CCSizeMake(self.dialogWidth,300))
    cityBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2+140))
    cityBg:setOpacity(0)
    cityBg:setScale(0.65)
    self.bgLayer:addChild(cityBg)

    local posX
    local posY = 300
    
    local zTb = {{4,4,"b4",2},{6,6,"b6",1},{5,5,"b5",3},
                 {8,6,"b7",5},{1,1,"b1",4},{7,6,"b8",6},
                 {2,3,"b3",8},{9,6,"b9",7},{3,2,"b2",9},
                }
    for i=1,9 do
        local areaSp = CCSprite:createWithSpriteFrameName("ad_build_floor_"..zTb[i][1]..".png")
        areaSp:setAnchorPoint(ccp(0.5,0.5))
        cityBg:addChild(areaSp,i)
        if i % 3 == 0 then
            areaSp:setFlipX(true)
        end

        if posX == nil then
            posX = self.dialogWidth/2 - areaSp:getContentSize().width
            posY = posY - areaSp:getContentSize().height/2
        end
        areaSp:setPosition(posX,posY)

        local btype = zTb[i][2]
        local bid = zTb[i][3]
        local buildVo = allianceDomainVoApi:getBuildiingVoByBId(bid)
        if (buildVo and buildVo.level>0) or bid=="b1" then
            local moveX,moveY = allianceDomainVoApi:getAllianceBuildPosDiff(bid)
            if btype ~= 6 then
                local pic = allianceDomainVoApi:getBuildingIconByTypeAndLv(btype)
                local buildSp = CCSprite:createWithSpriteFrameName(pic)
                buildSp:setAnchorPoint(ccp(0.5,0.5))
                buildSp:setPosition(areaSp:getContentSize().width/2+moveX,areaSp:getContentSize().height/2+moveY)
                areaSp:addChild(buildSp,10+i)
            end
        else
            local adBuildStatus = allianceDomainVoApi:getBuildingStatus(bid)
            local moveX,moveY = allianceDomainVoApi:getAllianceBuildPosDiff(bid,status)
            if adBuildStatus==2 then -- 可升级
            elseif adBuildStatus==1 then -- 可建造
                local pic = allianceDomainVoApi:getBuildingIconByTypeAndLv(btype)
                local buildSp = CCSprite:createWithSpriteFrameName(pic)
                buildSp:setPosition(areaSp:getContentSize().width/2+moveX,areaSp:getContentSize().height/2+moveY)
                areaSp:addChild(buildSp,10+i)
                buildSp:setColor(ccc3(255,255,255))
                buildSp:setOpacity(130)
            end
        end
        
        if i % 3 == 0 then
            posX = self.dialogWidth/2 - areaSp:getContentSize().width
            posY = posY - areaSp:getContentSize().height
        else
            posX = posX + areaSp:getContentSize().width
        end
    end
end

function aDCreateDomainDialog:tick()
    local timeStr = allianceDomainVoApi:getBaseMoveCdTime()
    if timeStr>0 then
        timeStr = GetTimeStrForFleetSlot(timeStr)
        timeStr = getlocal("allianceDomain_move_cd",{timeStr})
        if self.cdTimeLabel then
            self.cdTimeLabel:setString(timeStr)
        end
    else
        if self.cdTimeLabel then
            self.cdTimeLabel:removeFromParentAndCleanup(true)
            self.cdTimeLabel = nil
        end
        if self.btnItem and self.btnItem:isEnabled()==false then
            self.btnItem:setEnabled(true)
        end
    end
end

function aDCreateDomainDialog:dispose()
    if self.needRemovePlist==true then
        G_rp("public/allianceDomain/allianceDomainImage2")
        self.needRemovePlist = nil
    end

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_smallContentBg.jpg")
    
    self.dialogWidth = nil
    self.dialogHeight=nil    

    self = nil
end




