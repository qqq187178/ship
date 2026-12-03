--公海领地仓库面板
aDBagSDialog=smallDialog:new()

function aDBagSDialog:new(bid,data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=620
    self.dialogWidth=600

    self.buildId = bid--仓库唯一标识
    self.btype = 2 --仓库类型
    self.bLevel = nil--仓库等级
    self.titleLb = nil
    self.data = data

    self.resNumLbTb = {}
    self.allotItem = nil

    G_ap("public/allianceDomain/allianceDomainImage2")
    G_ap("public/allianceDomain/allianceDomainMiniMap")
        
    --地形图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
    return nc
end

function aDBagSDialog:init(layerNum)
	self.layerNum=layerNum

    local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
    self.bLevel=buildVo.level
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
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleStr = allianceDomainVoApi:getBuildingNameByType(self.btype,self.bLevel)
    self.titleLb=GetTTFLabel(titleStr,26)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(self.titleLb)
    self.titleLb:setColor(ccc3(183,247,255))

    local function touchBlack()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBlack)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",
        getlocal("allianceDomain_type2_info6"),"\n",
        getlocal("allianceDomain_type2_info5",{(allianceDomainVoApi:getCollectResValue() * 100).."%%"}),"\n",
        getlocal("allianceDomain_type2_info4",{(allianceCity.fullLimit * 100).."%%"}),"\n",
        getlocal("allianceDomain_type2_info3",{allianceCity.allotPeopleMax,(allianceCity.oneMax * 100).."%%"}),"\n",
        getlocal("allianceDomain_type2_info2"),"\n",
        getlocal("allianceDomain_type2_info1"),
        "\n"}
        local tabColor={nil,G_ColorYellowPro,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(50,self.dialogHeight - 46 - 50))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(infoBtn)

    local fontSize,fontColor = 20,ccc3(101,227,254)
    local posX = 250
    local posY = self.dialogHeight-115

    local bPic = allianceDomainVoApi:getBuildingIconByTypeAndLv(self.btype,self.bLevel)
    local buildIcon = CCSprite:createWithSpriteFrameName(bPic)
    buildIcon:setAnchorPoint(ccp(0.5,0.5))
    -- buildIcon:setScale(100/math.max(buildIcon:getContentSize().width,buildIcon:getContentSize().height))
    buildIcon:setPosition(ccp(150,posY-20))
    dialogBg:addChild(buildIcon)

    if allianceDomainVoApi:checkIsDomainWarStart()==true then
        posY=posY+30
    end

    --载重量
    local icon = CCSprite:createWithSpriteFrameName("aD_icon1.png")
    icon:setPosition(ccp(posX,posY))
    dialogBg:addChild(icon)

    local loadName=GetTTFLabel(getlocal("sample_tech_name_24")..":",fontSize)
    loadName:setAnchorPoint(ccp(0,0.5))
    loadName:setPosition(ccp(posX+icon:getContentSize().width/2,posY))
    dialogBg:addChild(loadName)
    loadName:setColor(fontColor)

    local load = allianceDomainVoApi:getBuildLoad(self.bLevel)
    self.loadValue=GetTTFLabel("+"..(string.format("%.2f",load * 100)).."%",fontSize)
    self.loadValue:setAnchorPoint(ccp(0,0.5))
    self.loadValue:setPosition(ccp(loadName:getPositionX()+loadName:getContentSize().width,posY))
    dialogBg:addChild(self.loadValue)
    self.loadValue:setColor(ccc3(75,226,125))

    -- 基地坐标
    if self.data then
        posY = posY - 40
        
        icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)
        
        local posNameLb = GetTTFLabel(getlocal("city_info_coordinate")..":",fontSize)
        posNameLb:setAnchorPoint(ccp(0,0.5))
        posNameLb:setPosition(posX + icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(posNameLb)
        posNameLb:setColor(fontColor)

        local posLb = GetTTFLabel("("..self.data.x..","..self.data.y..")",fontSize)
        posLb:setAnchorPoint(ccp(0,0.5))
        posLb:setPosition(posNameLb:getPositionX() + posNameLb:getContentSize().width,posY)
        self.bgLayer:addChild(posLb)
        posLb:setColor(ccc3(75,226,125))
    end

    if allianceDomainVoApi:checkIsDomainWarStart()==true then

        posY = posY - 40
        -- 基地耐久
        icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)
        
        local durableLb = GetTTFLabel(getlocal("allianceDomain_hp")..":",fontSize)
        durableLb:setAnchorPoint(ccp(0,0.5))
        durableLb:setPosition(posX + icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(durableLb)
        durableLb:setColor(fontColor)

        self.durableValueLb = GetTTFLabel("",fontSize)
        self.durableValueLb:setAnchorPoint(ccp(0,0.5))
        self.durableValueLb:setPosition(durableLb:getPositionX() + durableLb:getContentSize().width,posY)
        self.bgLayer:addChild(self.durableValueLb)
        self.durableValueLb:setColor(ccc3(75,226,125))

        if self.data then
            posY = posY - 40
            -- 地形
            icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
            icon:setPosition(ccp(posX,posY))
            self.bgLayer:addChild(icon)
            
            local landType=worldBaseVoApi:getGroundType(self.data.x,self.data.y)
            local seaTypeLb = GetTTFLabel(getlocal("BossBattle_ground")..":",fontSize)
            seaTypeLb:setAnchorPoint(ccp(0,0.5))
            seaTypeLb:setPosition(posX + icon:getContentSize().width/2,posY)
            self.bgLayer:addChild(seaTypeLb)
            seaTypeLb:setColor(fontColor)

            local seaTypeValueLb = GetTTFLabel(getlocal("world_ground_name_"..landType),fontSize)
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
    end

    posY = self.dialogHeight-240
    local function touchHander()
    end
    local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),touchHander)
    exBg:setAnchorPoint(ccp(0.5,0))
    exBg:setContentSize(CCSize(self.dialogWidth-4,posY-100))
    exBg:setPosition(ccp(self.dialogWidth/2,100))
    dialogBg:addChild(exBg)

    posY = exBg:getContentSize().height-10
    local resBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    resBg:setAnchorPoint(ccp(0.5,1))
    resBg:setPosition(ccp(exBg:getContentSize().width/2,posY))
    exBg:addChild(resBg)

    local resTitle = GetTTFLabel(getlocal("allianceDomain_Res"),20)
    resTitle:setAnchorPoint(ccp(0.5,0.5))
    resTitle:setPosition(ccp(resBg:getContentSize().width/2,resBg:getContentSize().height/2+5))
    resBg:addChild(resTitle)
    
    posY = posY - resBg:getContentSize().height - 10
    local tipLb = GetTTFLabelWrap(getlocal("allianceDomain_Res_saveTip",{(allianceCity.fullLimit*100).."%%"}),20,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(exBg:getContentSize().width/2,posY))
    exBg:addChild(tipLb)

    posY = posY - tipLb:getContentSize().height - 10

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX((self.dialogWidth-20)/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,posY))
    exBg:addChild(lineSp)

    local showResources = allianceDomainVoApi:getAllResources(self.buildId)
    
    local canAllotFlag = false

    for i=1,SizeOfTable(showResources) do
        local rData = showResources[i]
        print("~~~~~~~~~showResources: ", rData[1],rData[2],rData[3])
        local rType = rData[1]
        local rName,rPic = allianceDomainVoApi:getResourceNameByType(rType)

        if(i%2~=0)then
            posX=20
            posY=posY-40
        else
            posX=dialogBg:getContentSize().width/2
        end

        local nameLb=GetTTFLabelWrap(rName..":",fontSize,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(ccp(posX,posY))
        exBg:addChild(nameLb)

        local numLb=GetTTFLabel(getlocal("scheduleChapter",{FormatNumber(rData[2]),FormatNumber(rData[3])}),fontSize)
        numLb:setAnchorPoint(ccp(0,0.5))
        numLb:setPosition(ccp(posX+nameLb:getContentSize().width,posY))
        exBg:addChild(numLb)
        if rData[2]>(rData[3]*allianceCity.fullLimit) then
            numLb:setColor(ccc3(75,226,125))
            -- 是否可分配，只需要检测前四种资源
            if i<=4 then
                canAllotFlag = true
            end
        else
            numLb:setColor(ccc3(249,78,65))
        end

        table.insert(self.resNumLbTb,numLb) 
    end

    --资源分配按钮
    local function onClickAllot()
        PlayEffect(audioCfg.mouseClick)
        if allianceDomainVoApi:checkIsLeader()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_allot_prompt"),30)
            do return end
        end
        if canAllotFlag==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_Res_saveTip",{(allianceCity.fullLimit*100).."%%"}),30)
            do return end
        end

        local function requestCallBack(givedList)
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDAllotMemberSDialog"
            self.bagSmallDialog=aDAllotMemberSDialog:new(givedList)
            self.bagSmallDialog:init(layerNum+1)
        end
        allianceDomainVoApi:getAllotMemberList(requestCallBack)
    end
    local fsiz=24
      if G_isLongLanguage()==true then
        fsiz=20
      end
    self.allotItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickAllot,2,getlocal("allianceDomain_bag_allot"),fsiz,11)
    self.allotItem:setPosition(ccp(self.dialogWidth/2,50))
    local btnLb = tolua.cast(self.allotItem:getChildByTag(11),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(205,253,255))
    end
    local allotBtn=CCMenu:createWithItem(self.allotItem)

    if allianceDomainVoApi:checkIsDomainWarStart()==true and self.data then
        self.allotItem:setPosition(ccp(self.dialogWidth/4,40))
        -- 驻防部队按钮
        local function onHelpTroopShop()
            PlayEffect(audioCfg.mouseClick)
            allianceDomainVoApi:ShowTroopListSmallDialog(layerNum+1,self,self.data)
        end
        local helpTroopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onHelpTroopShop,2,getlocal("alliance_list_check_info"),24,11)
        helpTroopItem:setScale(0.95)
        helpTroopItem:setPosition(ccp(self.dialogWidth*3/4,40))
        btnLb = tolua.cast(helpTroopItem:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(205,253,255))
        end 
        allotBtn:addChild(helpTroopItem)
    end

    allotBtn:setPosition(0,0)
    allotBtn:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(allotBtn)
        
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    local function refreshListener(event,data)
        self:refreshResNum()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("allianceDomain.allot.refresh",refreshListener)
    
    local function refreshDurableLb(nowDura)
        if self.durableValueLb then
            local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
            local maxDura = allianceDomainVoApi:getBuildMaxDurable(self.btype,buildVo.level)
            local showDura = maxDura-nowDura
            self.durableValueLb:setString(showDura.."/"..maxDura)
            if showDura<=0 then
                self.durableValueLb:setColor(G_ColorRed)
            end
        end
    end
    allianceDomainVoApi:requestBuildDurable(refreshDurableLb,self.buildId)
end

function aDBagSDialog:update()
    local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
    if buildVo and buildVo.level ~= self.bLevel then
        self.bLevel=buildVo.level
        
        local titleStr = allianceDomainVoApi:getBuildingNameByType(self.btype,self.bLevel)
        self.titleLb:setString(titleStr)

        local load = allianceDomainVoApi:getBuildLoad(self.bLevel)
        self.loadValue:setString("+"..(string.format("%.2f",load * 100)).."%")
    end
end

-- 刷新资源数
function aDBagSDialog:refreshResNum()
    local showResources = allianceDomainVoApi:getAllResources(self.buildId)
    local canAllotFlag = false
    for k=1,4 do
        local rData = showResources[k]
        if self.resNumLbTb and self.resNumLbTb[k] then
            local numLb = self.resNumLbTb[k]
            numLb:setString(getlocal("scheduleChapter",{FormatNumber(rData[2]),FormatNumber(rData[3])}))
            if numLb and rData[2]>(rData[3]*allianceCity.fullLimit) then
                numLb:setColor(ccc3(75,226,125))
                -- 是否可分配，只需要检测前四种资源
                canAllotFlag = true
            else
                numLb:setColor(ccc3(249,78,65))
            end
        end
    end
    if self.allotItem then
        self.allotItem:setEnabled(canAllotFlag)
    end
end

function aDBagSDialog:dispose()
    eventDispatcher:removeEventListener("allianceDomain.allot.refresh",self.refreshListener)
	self.refreshListener = nil
    allianceDomainVoApi.bagSmallDialog = nil
    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/allianceDomain/allianceDomainMiniMap")
    self.dialogHeight=nil
    self.dialogWidth=nil

    self.buildId = nil--仓库唯一标识
    self.btype = nil --仓库类型
    self.bLevel = nil--仓库等级
    self.titleLb = nil
    self.resNumLbTb = nil
    self.allotItem = nil
    self.data = nil
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")
end