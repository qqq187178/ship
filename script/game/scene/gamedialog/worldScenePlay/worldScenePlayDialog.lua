-- 世界地图玩法的小面板
worldScenePlayDialog=smallDialog:new()

function worldScenePlayDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = 1
    nc.layerNum = nil -- 层级
    nc.bgSize = nil

    nc.allTabs = nil

    nc.lbTb = nil
    nc.tv = nil

    nc.acLayer = nil
    nc.acBgSize = nil

    nc.myCityPoint = nil
    nc.buildingPoint = nil

    nc.buildingPoint2 = nil
    
    nc.myCity = nil
    nc.buildingSp = nil
    nc.buildingSp2 = nil

    nc.shipSp = {}
    nc.shipState = {}--所有船的状态（0行进中 1到达目的地）
    nc.shipPoint = {}

    nc.shipJian = 20

    --新版战斗
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    --旧版战斗
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_image_battle.plist")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/near_search_image.plist")
    return nc
end


--layerNum:层次
function worldScenePlayDialog:init(layerNum)

    self.layerNum = layerNum
    self.bgSize=CCSizeMake(560,660)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+70))
    self.dialogLayer:addChild(self.bgLayer,2)

    -- 点击阴影区域关闭面板
    local function touchBackSpFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(touchDialogBg,1)

    local fontSize = 30
    local titleLb=GetTTFLabel(getlocal("worldScenePlay_title"),fontSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-8))
    dialogBg:addChild(titleLb)

    self.allTabs={}
    local tabBtn=CCMenu:create()
    local btnNum = 4
    if base.isRebelOpen == 0 then
        btnNum = 3
    end

    for i=1,btnNum do
        local function tabClick()
            return self:tabClick(i)
        end
        local tabBtnItem = CCMenuItemImage:create("near_tab_btn.png","near_tab_btn_down.png","near_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:setScale(0.9)
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(20+(self.bgSize.width - 40) * 0.125 * (i * 2 - 1),self.bgSize.height-60-tabBtnItem:getContentSize().height/2))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[i]=tabBtnItem

        local lb=GetTTFLabelWrap(getlocal("worldScenePlay_btn"..i),20,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(layerNum-1)*20-4)
    tabBtn:setPosition(ccp(0,0))
    dialogBg:addChild(tabBtn)

    local blueLineSp = LuaCCScale9Sprite:createWithSpriteFrameName("near_blue_line.png",CCRect(4,3,2,2),function()end)
    blueLineSp:setContentSize(CCSizeMake(self.bgSize.width-34,blueLineSp:getContentSize().height))
    blueLineSp:setAnchorPoint(ccp(0.5,1))
    blueLineSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-108))
    dialogBg:addChild(blueLineSp)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tmpSp=CCSprite:create("public/worldScenePlay_acBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tmpSp:setAnchorPoint(ccp(0.5,1))
    tmpSp:setPosition(ccp(self.bgSize.width/2, self.bgSize.height - 110))
    dialogBg:addChild(tmpSp)

    local blueLineSp2 = CCSprite:createWithSpriteFrameName("battle_result_line.png")
    blueLineSp2:setScaleX((self.bgSize.width - 40)/blueLineSp2:getContentSize().width)
    blueLineSp2:setAnchorPoint(ccp(0.5,0.5))
    blueLineSp2:setPosition(ccp(self.bgSize.width/2,self.bgSize.height - 111 - tmpSp:getContentSize().height))
    dialogBg:addChild(blueLineSp2)
    

    local function nilFunc()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("worldScenePlay_bg.png",CCRect(24, 24, 2, 2),nilFunc)
    local rect=CCSizeMake(self.bgSize.width-50,220)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(25,20))
    dialogBg:addChild(touchDialogBg)

    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-70,200),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(35,30))
    dialogBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)


    self:tabClick(1)

    return self.dialogLayer
end


function worldScenePlayDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_ColorWhite)
            end
        else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                tabBtnLabel:setColor(G_TabLBColorGreen)
            end
        end
    end
    self:switchTab()
end


function worldScenePlayDialog:switchTab()
    if self.bgLayer==nil then
        do return end
    end

    if self.selectedTabIndex==nil then
        self.selectedTabIndex=1
    end
    
    self:startPlay()
        

    --显示说明文字
    self.lbTb = {}
    local maxNum
    if self.selectedTabIndex==2 then
        maxNum = 3
    else
        maxNum = 2
    end
    for i=1,maxNum do
        local desLb = GetTTFLabelWrap(getlocal("worldScenePlay_desc"..self.selectedTabIndex.."_"..i),24,CCSizeMake(self.bgSize.width-70,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        self.lbTb[i] = desLb
    end
    if self.tv then
        self.tv:reloadData()
    end
end


function worldScenePlayDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.lbTb then
            return SizeOfTable(self.lbTb)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(self.bgSize.width-70,20)
        if self.lbTb then
            local desLb = self.lbTb[idx+1]
            if desLb then
                tmpSize=CCSizeMake(self.bgSize.width-70,desLb:getContentSize().height)
            end
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.lbTb then
            local desLb = self.lbTb[idx+1]
            if desLb then
                desLb:setAnchorPoint(ccp(0,0))
                desLb:setColor(ccc3(163, 213, 255))
                desLb:setPosition(ccp(0,0))
                cell:addChild(desLb)
            end
        end    
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end



--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function worldScenePlayDialog:startPlay()
    if self.shipSp then
        for k,v in pairs(self.shipSp) do
            local shipSp = tolua.cast(v,"CCSprite")
            if shipSp then
                shipSp:stopAllActions()
                shipSp:removeFromParentAndCleanup(true)
                shipSp = nil
            end
        end
    end
    self.shipSp = {}

    if self.acLayer~=nil then
        self.acLayer:removeAllChildrenWithCleanup(true)
        self.acLayer:removeFromParentAndCleanup(true)
        self.acLayer = nil
    end

    self.myCity = nil
    self.buildingSp = nil

    self.shipState = {}--所有船的状态（0行进中 1到达目的地）
    self.shipPoint = {}

    self.acLayer=CCLayer:create()
    self.acBgSize = CCSizeMake(self.bgSize.width,self.bgSize.height-50)
    self.acLayer:setContentSize(self.acBgSize)

    self.myCityPoint = ccp(self.acBgSize.width-100,self.acBgSize.height-120)
    self.buildingPoint = ccp(100,300) 

    
    local shipRotation
    if self.selectedTabIndex == 3 then
        self.buildingPoint = ccp(self.acBgSize.width-100,300)
        self.buildingPoint2 = ccp(100,self.acBgSize.height-120)
        shipRotation = -55
    end

    self:addBuildings()

    self:playAnimation(false,shipRotation)

    self.bgLayer:addChild(self.acLayer) 
end


function worldScenePlayDialog:addBuildings()
    self.myCity = CCSprite:createWithSpriteFrameName("world_island_6_1.png")
    local buildingPic = "world_island_6_1.png"
    local buildingScale = 0.7
    local iconScale = 1.3
    local iconPic = "worldScenePlay_1.png"
    local particleName
    if self.selectedTabIndex == 1 then
        buildingPic = "world_island_1.png"
    elseif self.selectedTabIndex == 2 then
    elseif self.selectedTabIndex == 3 then
        iconPic = "main_ui_join_alliance.png"
        iconScale = 0.7

        local myCityIcon = CCSprite:createWithSpriteFrameName("main_ui_join_alliance.png")
        myCityIcon:setAnchorPoint(ccp(0.5,0.5))
        myCityIcon:setPosition(self.myCity:getContentSize().width-40, self.myCity:getContentSize().height/2 -20)
        self.myCity:addChild(myCityIcon)
        myCityIcon:setTag(self.selectedTabIndex+3)
        myCityIcon:setScale(iconScale)

        if self.buildingPoint2 then
            self.buildingSp2 = CCSprite:createWithSpriteFrameName("world_island_6_1.png")
            self.buildingSp2:setScale(0.7)
            self.acLayer:addChild(self.buildingSp2,3)
            self.buildingSp2:setPosition(self.buildingPoint2)

            local icon = CCSprite:createWithSpriteFrameName("worldScenePlay_1.png")
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(self.buildingSp2:getContentSize().width-40, self.buildingSp2:getContentSize().height/2-20)
            self.buildingSp2:addChild(icon)
            icon:setTag(self.selectedTabIndex+2)
            icon:setScale(1.3)
        end
    elseif self.selectedTabIndex == 4 then
        buildingPic = "info_WeaponLv1.png"
        iconPic = "info_WeaponLv1.png"
        iconScale = 1
        buildingScale = 0.3
        particleName = "public/rebel/rebelFire.plist"
    end

    self.buildingSp = CCSprite:createWithSpriteFrameName(buildingPic)
    local icon = CCSprite:createWithSpriteFrameName(iconPic)
    icon:setScale(iconScale)--50/icon:getContentSize().width
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(self.buildingSp:getContentSize().width-40, self.buildingSp:getContentSize().height/2 - 20)
    self.buildingSp:addChild(icon)
    icon:setTag(self.selectedTabIndex+1)

    self.myCity:setScale(0.7)
    self.buildingSp:setScale(buildingScale)
    self.acLayer:addChild(self.myCity,1)
    self.acLayer:addChild(self.buildingSp,2)
    self.myCity:setPosition(self.myCityPoint)
    self.buildingSp:setPosition(self.buildingPoint)

    if particleName then
        -- 图标加粒子特效
        local rebelParticle = CCParticleSystemQuad:create(particleName)
        rebelParticle:setPositionType(kCCPositionTypeGrouped)
        rebelParticle:setPosition(ccp(self.buildingSp:getContentSize().width/2,self.buildingSp:getContentSize().height/2 - 10))
        self.buildingSp:addChild(rebelParticle)
        rebelParticle:setTag(1)
    end

    if self.buildingSp.setCascadeColorEnabled then
        self.buildingSp:setCascadeColorEnabled(true)
    end
end

--播放动画(是返回动画还是前往动画)isHelp 友军被攻打
function worldScenePlayDialog:playAnimation(isReturn,shipRotation,isHelp)
    local startPoint,endPoint
    if isReturn == true then
        startPoint = self.buildingPoint
        endPoint = self.myCityPoint
    else
        startPoint = self.myCityPoint
        endPoint = self.buildingPoint
    end

    if self.selectedTabIndex == 3 and isHelp == true then
        startPoint = self.buildingPoint
        endPoint = self.buildingPoint2
    end
    -- openGL实现路线渲染系统
    local tankLineSp
    if G_isShowLineSprite()==true then
        tankLineSp = LineSprite:create("boatImage/pressedPkg/tank_slot_line.png")
        tankLineSp:setColor(G_ColorGreenLine)
        tankLineSp:setSpeed(0.13)
        self.acLayer:addChild(tankLineSp,4)
        tankLineSp:setLine(startPoint,endPoint)
    end

    -- 添加行军路线的图标
    local px,py
    local yOff = self.shipJian
    local xOff
    if startPoint.x == endPoint.x then
        xOff = yOff
    else
        xOff = (startPoint.y - endPoint.y)/(startPoint.x - endPoint.x) * yOff
    end
    local jvliX = 80
    if self.selectedTabIndex == 3 and isHelp == true then
        jvliX = 240
    end
    local jvliY = (startPoint.y - endPoint.y)/(startPoint.x - endPoint.x) * jvliX 

    for i=1,3 do
        -- 图标背景
        local shipIcon
        if self.shipSp[i] then
            shipIcon = tolua.cast(self.shipSp[i],"CCSprite") 
            shipIcon:setVisible(true)
            shipIcon:setFlipX(false)
            shipIcon:setRotation(0)
        else
            shipIcon = CCSprite:createWithSpriteFrameName("worldScenePlay_2.png")
            shipIcon:setAnchorPoint(ccp(0.5,0.5))
            self.acLayer:addChild(shipIcon,5)
            self.shipSp[i] = shipIcon
        end
        if shipRotation then
            shipIcon:setRotation(shipRotation)
        end
        shipIcon:setOpacity(50)

        if i == 2 then
            px = 0
        else
            px = 20
        end
         
        if startPoint.x == endPoint.x then
            if i == 2 then
                py = 0
            else
                py = 10
            end
            px = (i-2) *6
        else
            py = (startPoint.y - endPoint.y)/(startPoint.x - endPoint.x) * px
        end

        local acArr=CCArray:create()
        --播放进攻动画
        local function toNextStep()
            if isReturn == true then
                self.shipState[i] = 6
                for k,v in pairs(self.shipState) do
                    if v ~= 6 then
                        do return end
                    end
                end
                if tankLineSp~=nil then
                    tankLineSp:removeFromParentAndCleanup(true)
                    tankLineSp = nil
                end
                for k,v in pairs(self.shipSp) do
                    local shipSp = tolua.cast(v,"CCSprite")
                    shipSp:setVisible(false)
                end
                if self.selectedTabIndex == 3 then

                else
                    self:showGetReward()
                end
            else
                self.shipState[i] = 1
                for k,v in pairs(self.shipState) do
                    if v ~= 1 then
                        do return end
                    end
                end
                if tankLineSp~=nil then
                    tankLineSp:removeFromParentAndCleanup(true)
                    tankLineSp = nil
                end
                if self.selectedTabIndex == 3 and isHelp ~= true then
                    self:addGarrisonIcon()--添加驻军图标
                else
                    for ii=1,SizeOfTable(self.shipState) do
                        self:startFire(ii)
                    end
                end
            end
        end
        
        if self.selectedTabIndex == 3 and isHelp ~= true then
            shipIcon:setPosition(ccp(startPoint.x+20 * (i - 2) + px,startPoint.y + py))

            self.shipPoint[i] = ccp(endPoint.x+20 * (i - 2) + px,endPoint.y + py)    
            -- 前进动画
            local moveTo = CCMoveTo:create(2,self.shipPoint[i])

            local acArrF = CCArray:create()
            local fadeIn = CCFadeTo:create(0.2,255)
            local delay = CCDelayTime:create(1.6)
            local fadeOut = CCFadeTo:create(0.2,0)
            acArrF:addObject(fadeIn)
            acArrF:addObject(delay)
            acArrF:addObject(fadeOut)
            local seq = CCSequence:create(acArrF)

            acArr:addObject(moveTo)
            acArr:addObject(seq)
        else
            if isReturn == true then
                shipIcon:setPosition(ccp(startPoint.x+xOff * (i - 2) - px,startPoint.y+yOff * (2 - i) - py))
                self.shipPoint[i] = ccp(endPoint.x+xOff * (i - 2) - px,endPoint.y+yOff * (2 - i) - py)
            else
                shipIcon:setPosition(ccp(startPoint.x+xOff * (i - 2) + px,startPoint.y+yOff * (2 - i) + py))
                self.shipPoint[i] = ccp(endPoint.x+xOff * (i - 2) + jvliX + px,endPoint.y+yOff * (2 - i) +jvliY + py)
            end
            -- 前进动画
            local moveTo = CCMoveTo:create(2,self.shipPoint[i])
            local fadeIn = CCFadeTo:create(0.2,255)
            acArr:addObject(moveTo)
            acArr:addObject(fadeIn)   
        end
        local fadeWithMove=CCSpawn:create(acArr)
        local nextStep = CCCallFunc:create(toNextStep)
        local seq = CCSequence:createWithTwoActions(fadeWithMove,nextStep)
        self.shipState[i] = (isReturn == true) and 5 or 0
        shipIcon:runAction(seq)      
    end
end

function worldScenePlayDialog:startFire(fireIndex)
    local shipStopPoint = self.shipPoint[fireIndex]

    local tankFireFrameName="newFire1_1.png" --开火动画
    local tankFireSp=CCSprite:createWithSpriteFrameName(tankFireFrameName)

    local fireArr=CCArray:create()
    for kk=1,20 do
        local nameStr="newFire1_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        fireArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(fireArr)

    animation:setDelayPerUnit(0.05)

    local animate=CCAnimate:create(animation)
    self.acLayer:addChild(tankFireSp,10) --开火动画

    local function removeFireSp()
        tankFireSp:stopAllActions()
        tankFireSp:removeFromParentAndCleanup(true)
        tankFireSp=nil
        self.shipState[fireIndex] = 2
        for k,v in pairs(self.shipState) do
            if v ~= 2 then
                do return end
            end
        end
        self:addBeAttackedAc()
    end
    if self.selectedTabIndex == 3 then
        tankFireSp:setPosition(ccp(shipStopPoint.x - 30,shipStopPoint.y + 18))
        tankFireSp:setRotation(25)
    else
        tankFireSp:setPosition(ccp(shipStopPoint.x - 30,shipStopPoint.y - 14))
        tankFireSp:setRotation(-35)
    end
    tankFireSp:setScale(0.5)

    local  ffunc=CCCallFuncN:create(removeFireSp)
    local  fseq=CCSequence:createWithTwoActions(animate,ffunc)
    tankFireSp:runAction(fseq)    
end


function worldScenePlayDialog:addGarrisonIcon()
    local garrisonIcon = tolua.cast(self.buildingSp:getChildByTag(34),"CCSprite")
    if garrisonIcon then
        garrisonIcon:removeFromParentAndCleanup(true)
        garrisonIcon = nil
    end
    garrisonIcon = CCSprite:createWithSpriteFrameName("worldScenePlay_5.png")
    garrisonIcon:setAnchorPoint(ccp(0.5,0.5))
    garrisonIcon:setPosition(self.buildingSp:getContentSize().width/2, self.buildingSp:getContentSize().height - 10)
    self.buildingSp:addChild(garrisonIcon)
    garrisonIcon:setScale(1.3)
    garrisonIcon:setTag(34)

    -- self:playAnimation(false,45,true)

    -- do return end



    local startPoint = self.buildingPoint2
    local endPoint = self.buildingPoint

    -- openGL实现路线渲染系统
    local tankLineSp
    if G_isShowLineSprite()==true then
        tankLineSp = LineSprite:create("boatImage/pressedPkg/tank_slot_line.png")
        tankLineSp:setColor(G_ColorGreenLine)
        tankLineSp:setSpeed(0.13)
        self.acLayer:addChild(tankLineSp,4)
        tankLineSp:setLine(startPoint,endPoint)
    end
    
    local enemyShipState = {}
    self.enemyShipSp = {}
    local yOff = self.shipJian
    local xOff = (startPoint.y - endPoint.y)/(startPoint.x - endPoint.x) * yOff
    -- 添加行军路线的图标
    local px,py
    for i=1,3 do
        if i == 2 then
            px = 0
        else 
            px = 20
        end
        py = (startPoint.y - endPoint.y)/(startPoint.x - endPoint.x) * px

        -- 图标背景
        local shipIcon
        shipIcon = CCSprite:createWithSpriteFrameName("worldScenePlay_2.png")
        shipIcon:setAnchorPoint(ccp(0.5,0.5))
        -- shipIcon:setScale(0.3)
        self.acLayer:addChild(shipIcon,5)
        self.enemyShipSp[i] = shipIcon
        shipIcon:setPosition(ccp(startPoint.x+xOff * (i - 2) + px,startPoint.y+yOff * (2 - i) + py))
        -- shipIcon:setRotation(-90)
        shipIcon:setFlipX(true)
        shipIcon:setOpacity(50)

        local acArr=CCArray:create()
        --播放进攻动画
        local function toNextStep()
            enemyShipState[i] = 1
            shipIcon:stopAllActions()
            for k,v in pairs(enemyShipState) do
                if v ~= 1 then
                    do return end
                end
            end
            if tankLineSp~=nil then
                tankLineSp:removeFromParentAndCleanup(true)
                tankLineSp = nil
            end
            self:playAnimation(false,45,true)
        end

        --所有的船在目标点相隔jvliX的地方停止
        local jvliX = 200
        local jvliY = (startPoint.y - endPoint.y)/(startPoint.x - endPoint.x) * jvliX

        local shipPoint = ccp(endPoint.x+xOff * (i - 2) - jvliX + px,endPoint.y+yOff * (2 - i) - jvliY + py)
        -- 前进动画
        local moveTo = CCMoveTo:create(2,shipPoint)
        local fadeIn = CCFadeTo:create(0.2,255)
        acArr:addObject(moveTo)
        acArr:addObject(fadeIn) 
        local fadeWithMove=CCSpawn:create(acArr)
        local nextStep = CCCallFunc:create(toNextStep)
        local seq = CCSequence:createWithTwoActions(fadeWithMove,nextStep)
        shipIcon:runAction(seq)
        enemyShipState[i] = 0   
    end
end

function worldScenePlayDialog:addBeAttackedAc()
    local mzSp=CCSprite:createWithSpriteFrameName("newHitShip1_1.png")
    local  mzArr=CCArray:create()
    for kk=1,21 do
        local nameStr="newHitShip1_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        mzArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(mzArr)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    if self.selectedTabIndex == 3 then
        if self.enemyShipSp and self.enemyShipSp[2] then
            local shipSp = tolua.cast(self.enemyShipSp[2],"CCSprite")
            if shipSp then
                mzSp:setPosition(shipSp:getPosition())
            end
        else
            mzSp:setPosition(self.buildingPoint2)
        end
    else
        mzSp:setPosition(self.buildingPoint)
    end
    self.acLayer:addChild(mzSp,20)

    local function removeHitSp()
        mzSp:stopAllActions()
        mzSp:removeFromParentAndCleanup(true)
        mzSp=nil
        self:gotoCenter()
    end
    local  ffunc=CCCallFuncN:create(removeHitSp)
    local  fseq=CCSequence:createWithTwoActions(animate,ffunc)
    mzSp:runAction(fseq)
end


function worldScenePlayDialog:gotoCenter()
    if self.enemyShipSp then
        for k,v in pairs(self.enemyShipSp) do
            local shipSp = tolua.cast(v,"CCSprite")
            if shipSp then
                shipSp:stopAllActions()
                shipSp:removeFromParentAndCleanup(true)
                shipSp = nil
            end
        end
        self.enemyShipSp = nil
    end

    if self.selectedTabIndex == 4 then
        local fadeOut = CCFadeTo:create(0.2,0)
        self.buildingSp:runAction(fadeOut)  

        local particleSp = self.buildingSp:getChildByTag(1)
        if particleSp then
            particleSp:removeFromParentAndCleanup(true)
        end
    end

    for i=1,SizeOfTable(self.shipSp) do
        local shipSp = tolua.cast(self.shipSp[i],"CCSprite")
        if self.selectedTabIndex == 3 and self.shipState[i] == 2 then
            shipSp:setRotation(0)
            shipSp:setFlipX(true)
        end
        --播放进攻动画
        local function removeShipSp()
            self.shipState[i] = 4
            shipSp:stopAllActions()
            shipSp:setVisible(false)
            for k,v in pairs(self.shipState) do
                if v ~= 4 then
                    do return end
                end
            end
            if self.selectedTabIndex == 1 then
                self:playCollectAc()
            elseif self.selectedTabIndex == 2 then 
                self:playAnimation(true)
            elseif self.selectedTabIndex == 3 then
                if self.buildingSp then
                    local garrisonIcon = tolua.cast(self.buildingSp:getChildByTag(34),"CCSprite")
                    if garrisonIcon then
                        garrisonIcon:removeFromParentAndCleanup(true)
                        garrisonIcon = nil
                    end
                end
                self:playAnimation(false,-55)
            elseif self.selectedTabIndex == 4 then
                -- self:playAnimation(false)
                self:showGetReward()
            end
        end
        local yOff = self.shipJian
        local xOff
        if self.selectedTabIndex == 4 then
            xOff = (shipSp:getPositionY() - self.myCityPoint.y)/(shipSp:getPositionX() - self.myCityPoint.x) * yOff
            self.shipPoint[i] = ccp(self.myCityPoint.x +xOff * (i - 2),self.myCityPoint.y+yOff* (2 - i))
        else
            xOff = (shipSp:getPositionY() - self.buildingPoint.y)/(shipSp:getPositionX() - self.buildingPoint.x) * yOff
            self.shipPoint[i] = ccp(self.buildingPoint.x +xOff * (i - 2),self.buildingPoint.y+yOff* (2 - i))
        end
        -- 前进动画
        local moveTo = CCMoveTo:create(1,self.shipPoint[i])
        local fadeOut = CCFadeTo:create(1,50)
        local acArr=CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(fadeOut)
        local fadeOutWithMove=CCSpawn:create(acArr)
        local removeSp = CCCallFunc:create(removeShipSp)
        local seq = CCSequence:createWithTwoActions(fadeOutWithMove,removeSp)
        self.shipState[i] = 3
        shipSp:runAction(seq)
    end
end

--播放采集动画
function worldScenePlayDialog:playCollectAc()
    local time = 0.14
    local chuizi = CCSprite:createWithSpriteFrameName("worldScenePlay_4.png")
    chuizi:setAnchorPoint(ccp(1,0))
    self.buildingSp:addChild(chuizi)
    local rotate1=CCRotateTo:create(time, -90)
    local rotate2=CCRotateTo:create(time, 0)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    chuizi:runAction(repeatForever)
    chuizi:setPosition(ccp(self.buildingSp:getContentSize().width - 30,self.buildingSp:getContentSize().height - 30)) 

    local animArr=CCArray:create()
    for kk=0,6 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mei_"..kk..".png")
        animArr:addObject(frame)
    end
    local buildAnimSp=CCSprite:createWithSpriteFrameName("mei_0.png")
    buildAnimSp:setAnchorPoint(ccp(0.5,0.5))
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.2)
    local animate=CCAnimate:create(animation)

    local function returnHome()
        chuizi:stopAllActions()
        chuizi:removeFromParentAndCleanup(true)
        chuizi = nil

        buildAnimSp:stopAllActions()
        buildAnimSp:removeFromParentAndCleanup(true)
        buildAnimSp=nil
        self:playAnimation(true)
    end
    self.buildingSp:addChild(buildAnimSp)
    local returnFun = CCCallFunc:create(returnHome)
    local seq = CCSequence:createWithTwoActions(animate,returnFun)
    buildAnimSp:runAction(seq)  
    buildAnimSp:setPosition(ccp(self.buildingSp:getContentSize().width/2-30,self.buildingSp:getContentSize().height/2+3))  
end

function worldScenePlayDialog:showGetReward()
    local rIcon = CCSprite:createWithSpriteFrameName("worldScenePlay_3.png")
    rIcon:setAnchorPoint(ccp(0.5,0.5))
    self.myCity:addChild(rIcon)   
    -- rIcon:setScale(1.2)
    rIcon:setPosition(ccp(self.myCity:getContentSize().width/2,20))

    local acArr = CCArray:create()
    local function removeAnim()
        rIcon:stopAllActions()
        rIcon:removeFromParentAndCleanup(true)
        rIcon = nil
        if self.selectedTabIndex == 4 then
            self.buildingSp:stopAllActions()
            local fadeIn = CCFadeTo:create(0.2,255)
            self.buildingSp:runAction(fadeIn)

            -- 图标加粒子特效
            local rebelParticle = CCParticleSystemQuad:create("public/rebel/rebelFire.plist")
            rebelParticle:setPositionType(kCCPositionTypeGrouped)
            rebelParticle:setPosition(ccp(self.buildingSp:getContentSize().width/2,self.buildingSp:getContentSize().height/2 - 10))
            self.buildingSp:addChild(rebelParticle)
            rebelParticle:setTag(1)

        end
        self:playAnimation(false)
    end
    local func = CCCallFunc:create(removeAnim)
    local moveTo = CCMoveTo:create(1,ccp(rIcon:getPositionX(),self.myCity:getContentSize().height))
    acArr:addObject(moveTo)
    acArr:addObject(func)
    local seq=CCSequence:create(acArr)
    rIcon:runAction(seq)
end

function worldScenePlayDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/worldScenePlay_acBg.png")

    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")
    --旧版战斗图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/new_image_battle.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/new_image_battle.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/near_search_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/near_search_image.pvr.ccz")

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end

    self.selectedTabIndex = nil
    self.layerNum = nil -- 层级
    self.bgSize = nil

    self.allTabs = nil

    self.lbTb = nil
    self.tv = nil

    self.acLayer = nil
    self.acBgSize = nil

    self.myCityPoint = nil
    self.buildingPoint = nil

    self.buildingPoint2 = nil
    
    self.myCity = nil
    self.buildingSp = nil
    self.buildingSp2 = nil

    self.shipSp = nil
    self.shipState = nil--所有船的状态（0行进中 1到达目的地）
    self.shipPoint = nil

    self.shipJian = nil
    self = nil   
end

