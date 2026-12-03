--指挥官勋章升级/突破面板
medalUpgradeSDialog=smallDialog:new()

function medalUpgradeSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.medalId = nil
    self.doType = nil--1 升级  2突破
    self.layerNum = nil
    self.nameLb = nil
    self.medalIcon = nil
    self.maxLv = nil
    self.breakthroughLb = nil
    self.oneItem = nil
    self.moreItem = nil
    return nc
end

function medalUpgradeSDialog:init(medalId,layerNum)
    self.layerNum=layerNum
    self.medalId=medalId--勋章ID

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=600,820
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    self.nameLb=GetTTFLabelWrap("",G_t2,CCSizeMake(bgWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(self.nameLb)
    self.nameLb:setPosition(bgWidth/2,bgHeight-23)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(bgWidth-closeBtnItem:getContentSize().width,bgHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    
    if self.medalId == nil or self.medalId == 0 then
        do return end
    end

    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    if medalVo == nil then
        do return end
    end

    local posY = bgHeight-50

    -- ship 背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg = CCSprite:create("public/medal/medalBigBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(bgWidth/2,posY)
    self.bgLayer:addChild(upBg)
    upBg:setScale((bgWidth-8)/upBg:getContentSize().width)

    local iconY = posY - 100
    
    self.medalIcon = medalVoApi:getMedalIcon(self.medalId,nil,true)
    self.medalIcon:setAnchorPoint(ccp(0.5,0.5))
    self.medalIcon:setPosition(ccp(bgWidth/2,iconY))
    self.bgLayer:addChild(self.medalIcon)

    local medalName = medalVoApi:getMedalName(self.medalId)
    local nameLb = GetTTFLabel(medalName,G_t5)
    nameLb:setAnchorPoint(ccp(0.5,0.5))
    nameLb:setPosition(ccp(bgWidth/2,iconY + self.medalIcon:getContentSize().height/2 + nameLb:getContentSize().height/2 + 10))
    self.bgLayer:addChild(nameLb)

    if medalVo:checkIfPosed() == true then
        local posedLb = GetTTFLabel("("..getlocal("skill_equiped")..")",G_t13)
        posedLb:setAnchorPoint(ccp(0,0.5))
        posedLb:setPosition(ccp(nameLb:getPositionX() + nameLb:getContentSize().width/2 + 5,nameLb:getPositionY()))
        self.bgLayer:addChild(posedLb)
    end
    
    local downY = iconY - self.medalIcon:getContentSize().height/2 - 5
    local posCfg = medalVo:getCfgPos()
    if posCfg then
        local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..posCfg..".png")
        posIcon:setAnchorPoint(ccp(0.5,1))
        posIcon:setPosition(ccp(bgWidth/2,downY))
        self.bgLayer:addChild(posIcon)

        downY = downY - posIcon:getContentSize().height - 5
    end

    --满级提示文本
    self.maxLv=GetTTFLabel(getlocal("alliance_lvmax"),G_t4)
    self.maxLv:setAnchorPoint(ccp(0.5,0.5))
    self.maxLv:setPosition(bgWidth/2,bgHeight/2)
    self.bgLayer:addChild(self.maxLv)
    self.maxLv:setVisible(false)

    --升级经验进度
    local timerSprite,progressSp = AddProgramTimer(self.bgLayer,ccp(bgWidth/2,downY-18),301,302,"","seMaster_barBg.png","seMaster_barGreen.png",303)
    timerSprite:setVisible(false)
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(303),"CCSprite")
    timerSpriteBg:setVisible(false)

    --突破文本
    self.breakthroughLb=GetTTFLabel(getlocal("medal_breakthrough_tip"),G_t5)
    self.breakthroughLb:setAnchorPoint(ccp(0.5,0.5))
    self.breakthroughLb:setPosition(bgWidth/2,downY-18)
    self.bgLayer:addChild(self.breakthroughLb)
    self.breakthroughLb:setVisible(false)

    downY = downY - 40
    local attBgHeight = downY - 376
    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),function()end)
    leftBg:setContentSize(CCSizeMake(bgWidth/2-25,attBgHeight))
    leftBg:setAnchorPoint(ccp(0,1))
    leftBg:setPosition(ccp(5,downY))
    self.bgLayer:addChild(leftBg)
    leftBg:setTag(101)

    local titleLbLeft = GetTTFLabelWrap("",G_t4,CCSizeMake(leftBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLbLeft:setAnchorPoint(ccp(0.5,0.5))
    titleLbLeft:setPosition(ccp(leftBg:getContentSize().width/2,leftBg:getContentSize().height-20))
    leftBg:addChild(titleLbLeft)
    titleLbLeft:setTag(2)

    local directSp = CCSprite:createWithSpriteFrameName("acc_right_director.png")
    directSp:setPosition(ccp(bgWidth/2,downY-attBgHeight/2))
    self.bgLayer:addChild(directSp)
    directSp:setTag(102)

    local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),function()end)
    rightBg:setContentSize(CCSizeMake(bgWidth/2-25,attBgHeight))
    rightBg:setAnchorPoint(ccp(1,1))
    rightBg:setPosition(ccp(bgWidth-5,downY))
    self.bgLayer:addChild(rightBg)
    rightBg:setTag(103)

    local titleLbRight = GetTTFLabelWrap("",G_t4,CCSizeMake(rightBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLbRight:setAnchorPoint(ccp(0.5,0.5))
    titleLbRight:setPosition(ccp(rightBg:getContentSize().width/2,rightBg:getContentSize().height-20))
    rightBg:addChild(titleLbRight)
    titleLbRight:setTag(2)

    -- 升级或图片消耗
    local costBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    costBg:setContentSize(CCSizeMake(bgWidth-10,266))
    costBg:setAnchorPoint(ccp(0.5,0))
    costBg:setPosition(bgWidth/2,100)
    costBg:setOpacity(180)
    costBg:setTag(100)
    self.bgLayer:addChild(costBg)

    local costTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    costTitleBg:setAnchorPoint(ccp(0.5,1))
    costTitleBg:setPosition(costBg:getContentSize().width/2,costBg:getContentSize().height)
    costBg:addChild(costTitleBg)

    local costTitleLb = GetTTFLabel("",G_t11)
    costTitleLb:setAnchorPoint(ccp(0.5,0.5))
    costTitleLb:setPosition(costTitleBg:getPositionX(),costTitleBg:getPositionY()-costTitleBg:getContentSize().height/2+5)
    costBg:addChild(costTitleLb)
    costTitleLb:setTag(2)

    local function oneUpgradeFunc(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:gotoUpgrade()
    end
    local function moreUpgradeFunc(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:gotoUpgrade(true)
    end
    self.oneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",oneUpgradeFunc,nil,getlocal("hero_upgrade_x",{1}),G_t8)
    self.moreItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",moreUpgradeFunc,nil,getlocal("hero_upgrade_x",{1}),G_t8,11)
    local upgradeMenu=CCMenu:create()
    upgradeMenu:addChild(self.oneItem)
    upgradeMenu:addChild(self.moreItem)
    upgradeMenu:setTouchPriority(-(layerNum-1)*20-4)
    upgradeMenu:alignItemsHorizontallyWithPadding(100)
    upgradeMenu:setPosition(bgWidth/2,40)
    upgradeMenu:setTag(111) 
    self.bgLayer:addChild(upgradeMenu)

    local function breakFunc(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function breakCallback()
            self:update()
        end
        medalVoApi:breakThroughMedal(self.medalId,breakCallback)
    end
    local breakItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",breakFunc,1,getlocal("breakthrough"),G_t8)
    local breakMenu=CCMenu:createWithItem(breakItem)
    breakMenu:setTouchPriority(-(layerNum-1)*20-4)
    breakMenu:setPosition(bgWidth/2,40)
    breakMenu:setTag(222)
    self.bgLayer:addChild(breakMenu)

    self:update()

    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--刷新属性信息
function medalUpgradeSDialog:updateAttPage(pageBg,isNext)
    if pageBg == nil then
        do return end
    end
    local pageAttBg = tolua.cast(pageBg:getChildByTag(1),"LuaCCScale9Sprite")
    if pageAttBg then
        pageAttBg:removeFromParentAndCleanup(true)
        pageAttBg = nil
    end
    pageAttBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    pageAttBg:setContentSize(CCSizeMake(pageBg:getContentSize().width,pageBg:getContentSize().height-40))
    pageAttBg:setAnchorPoint(ccp(0,0))
    pageAttBg:setPosition(ccp(0,0))
    pageBg:addChild(pageAttBg)
    pageAttBg:setTag(1)
    pageAttBg:setOpacity(0)
    
    local titleStr = ""
    if isNext == true then
        if self.doType == 1 then
            titleStr = getlocal("newhero_level_up_next")
        else
            titleStr = getlocal("medal_breakthrough_next")
        end
    else
        if self.doType == 1 then
            titleStr = getlocal("newhero_level_up_cur")
        else
            titleStr = getlocal("medal_breakthrough_cur")
        end
    end
    local titleLb = tolua.cast(pageBg:getChildByTag(2),"CCLabelTTF")
    titleLb:setString(titleStr)

    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    local attTb
    local strong
    local valueSize = G_t5
    if isNext == true then
        if self.doType == 1 then
            attTb = medalVoApi:getMedalAttByLvAndRank(medalVo:getCfgId(), medalVo:getLevel()+1, medalVo:getRank())
            strong = medalVoApi:getMedalStrong(medalVo:getCfgId(), medalVo:getLevel()+1, medalVo:getRank())
        else
            attTb = medalVoApi:getMedalAttByLvAndRank(medalVo:getCfgId(), medalVo:getLevel(), medalVo:getRank()+1)
            strong = medalVoApi:getMedalStrong(medalVo:getCfgId(), medalVo:getLevel(), medalVo:getRank()+1)
        end
        valueSize = G_t13
    else
        attTb = medalVo:getAtt()
        strong = medalVo:getStrong()
    end
    local showNum = 1
    for i=1,SizeOfTable(attTb) do
        if attTb[i] > 0 then
            showNum = showNum + 1
        end
    end

    local lineSpace = pageAttBg:getContentSize().height/showNum
    local startY = pageAttBg:getContentSize().height - lineSpace/2
    for i=0,SizeOfTable(attTb) do
        if i == 0 then
            local typeLb=GetTTFLabelWrap(getlocal("plane_power")..":",G_t4,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            typeLb:setAnchorPoint(ccp(0,0.5))
            typeLb:setPosition(ccp(10,startY))
            pageAttBg:addChild(typeLb)

            local valueLb=GetTTFLabelWrap(tostring(strong),valueSize,CCSizeMake(pageAttBg:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            valueLb:setAnchorPoint(ccp(0,0.5))
            valueLb:setPosition(ccp(130,startY))
            pageAttBg:addChild(valueLb)
            startY = startY - lineSpace
        elseif attTb[i] > 0 then
            local attrStr,pic = medalVoApi:getAttrByType(i)
            local typeLb=GetTTFLabelWrap(attrStr..":",G_t4,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            typeLb:setAnchorPoint(ccp(0,0.5))
            typeLb:setPosition(ccp(10,startY))
            pageAttBg:addChild(typeLb)

            local valueLb=GetTTFLabelWrap(string.format("%.2f",attTb[i] * 100).."%",valueSize,CCSizeMake(pageAttBg:getContentSize().width-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            valueLb:setAnchorPoint(ccp(0,0.5))
            valueLb:setPosition(ccp(130,startY))
            pageAttBg:addChild(valueLb)
            startY = startY - lineSpace
        end
    end
end

function medalUpgradeSDialog:gotoUpgrade(isMore)
    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    local maxTimes = medalVo:getMaxUpgradeTimes()
    if maxTimes > 0 then
        local function upgradeCallback()
            self:update()
        end
        if isMore then
            medalVoApi:upgradeMedal(self.medalId,maxTimes,upgradeCallback)
        else
            medalVoApi:upgradeMedal(self.medalId,1,upgradeCallback)
        end
    end
end

function medalUpgradeSDialog:update()
    local medalVo = medalVoApi:getMedalVoById(self.medalId)
    if medalVo == nil then
        do return end
    end
    local leftBg = tolua.cast(self.bgLayer:getChildByTag(101),"LuaCCScale9Sprite")
    local directSp = tolua.cast(self.bgLayer:getChildByTag(102),"CCSprite")
    local rightBg = tolua.cast(self.bgLayer:getChildByTag(103),"LuaCCScale9Sprite")
    local costBg = tolua.cast(self.bgLayer:getChildByTag(100),"LuaCCScale9Sprite")
    local breakMenu = tolua.cast(self.bgLayer:getChildByTag(222),"CCMenu")
    local upgradeMenu = tolua.cast(self.bgLayer:getChildByTag(111),"CCMenu")

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(301),"CCProgressTimer")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(303),"CCSprite")

    local newDoType = 1
    if medalVo:checkIfCanEvolution() == true then
        newDoType = 2
    end
    local isToMax = false--是否已满级
    local isChangeType = false--是否切换场景
    if newDoType ~= self.doType then
        isChangeType = true
        self.doType = newDoType
    end
    if self.doType == 1 and medalVo:checkIfToMaxLv() == true then
        isToMax = true
    elseif self.doType == 2 and medalVo:checkIfToMaxRank() == true then
        isToMax = true
    end

    if isChangeType == true then
        if self.doType == 1 then
            self.nameLb:setString(getlocal("upgradeBuild"))
            upgradeMenu:setPosition(self.bgLayer:getContentSize().width/2,50)
            breakMenu:setPosition(99999,0)
        else
            self.nameLb:setString(getlocal("breakthrough"))
            breakMenu:setPosition(self.bgLayer:getContentSize().width/2,50)
            upgradeMenu:setPosition(99999,0)
        end
    end

    if self.medalIcon then
        local posx,posy = self.medalIcon:getPosition()

        self.medalIcon:removeFromParentAndCleanup(true)
        self.medalIcon = nil

        self.medalIcon = medalVoApi:getMedalIcon(self.medalId,nil,true)
        self.medalIcon:setAnchorPoint(ccp(0.5,0.5))
        self.medalIcon:setPosition(posx,posy)
        self.bgLayer:addChild(self.medalIcon)
    end

    if isToMax == true then
        self.maxLv:setVisible(true)
        timerSprite:setVisible(false)
        timerSprite:setVisible(false)
        self.breakthroughLb:setVisible(false)
        leftBg:setVisible(false)
        directSp:setVisible(false)
        rightBg:setVisible(false)
        costBg:setVisible(false)
        upgradeMenu:setPosition(99999,0)
        breakMenu:setPosition(99999,0)
        do return end
    end

    self.maxLv:setVisible(false)
    
    local costContentBg = tolua.cast(costBg:getChildByTag(1),"LuaCCScale9Sprite")
    local costTitleLb = tolua.cast(costBg:getChildByTag(2),"CCLabelTTF")
    if isChangeType == true then
        if costContentBg then
            costContentBg:removeFromParentAndCleanup(true)
            costContentBg = nil
        end
        costContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        costContentBg:setContentSize(CCSizeMake(costBg:getContentSize().width,costBg:getContentSize().height-40))
        costContentBg:setAnchorPoint(ccp(0,0))
        costContentBg:setPosition(ccp(0,0))
        costBg:addChild(costContentBg)
        costContentBg:setTag(1)
        costContentBg:setOpacity(0)

        if self.doType == 1 then
            costTitleLb:setString(getlocal("medal_exp"))

            local expIcon = CCSprite:createWithSpriteFrameName("medal_exp.png")
            expIcon:setAnchorPoint(ccp(0.5,0.5))
            expIcon:setScale(1.5)
            expIcon:setPosition(ccp(costContentBg:getContentSize().width/2,costContentBg:getContentSize().height/2+40))
            costContentBg:addChild(expIcon)

            local expHadAndCostLb = GetTTFLabel(getlocal("medal_exp_hadAndCost"),G_t5)
            expHadAndCostLb:setAnchorPoint(ccp(0.5,0.5))
            expHadAndCostLb:setPosition(expIcon:getPositionX(),expIcon:getPositionY() - expIcon:getContentSize().height * 1.5 * 0.5)
            costContentBg:addChild(expHadAndCostLb)

            local expLb = GetTTFLabel("",G_t5)
            expLb:setAnchorPoint(ccp(0.5,1))
            expLb:setPosition(expIcon:getPositionX(),expHadAndCostLb:getPositionY() - expHadAndCostLb:getContentSize().height * 0.5 - 10)
            costContentBg:addChild(expLb)
            expLb:setTag(11)
        else
            costTitleLb:setString(getlocal("breakthrough"))
            local breakCost = medalVo:getBreakCost()
            breakCost = FormatItem(breakCost)
            local startX = 130 + (costContentBg:getContentSize().width-130 - 140 * math.min(3,SizeOfTable(breakCost)-1))/2 + 70
            local iconX = startX
            local iconY = costContentBg:getContentSize().height/2 + 70
            local index = 1
            local iconWithLbTb = {}
            for k,v in pairs(breakCost) do
                local needNum = v.num

                local hadNum = 0
                if v.eType == "mf" then
                    local fragmentVo = medalVoApi:getMedalFragmentVoById(v.key)
                    if fragmentVo then
                        hadNum = fragmentVo:getNum()
                    end
                elseif v.eType == "mp" then
                    local propVo = medalVoApi:getMedalPropVo(v.key)
                    if propVo then
                        hadNum = propVo:getNum()
                    end
                end

                v.num = hadNum
                
                local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                costContentBg:addChild(icon)

                if v.eType == "mf" then
                    icon:setPosition(80, costContentBg:getContentSize().height/2)
                else
                    icon:setPosition(iconX, iconY)
                    if index % 3 == 0 then
                        iconX = startX 
                        iconY = iconY - 115
                    else
                        iconX = iconX + 140
                    end
                    index = index + 1
                end

                

                local numLabel=GetTTFLabel(getlocal("scheduleChapter",{FormatNumber(hadNum),FormatNumber(needNum)}),G_t13)
                numLabel:setAnchorPoint(ccp(0.5,0))
                numLabel:setPosition(icon:getPositionX(), icon:getPositionY()-70)
                costContentBg:addChild(numLabel)
                
                if hadNum < needNum then
                    numLabel:setColor(G_ColorRed)
                end
                if v.eType ~= "mf" then
                    table.insert(iconWithLbTb,{icon,numLabel})
                end
            end
            if index < 5 then
                for k,v in pairs(iconWithLbTb) do
                    local icon = tolua.cast(v[1],"CCSprite")
                    local numLabel = tolua.cast(v[2],"CCLabelTTF")
                    icon:setPosition(icon:getPositionX(), icon:getPositionY()-70)
                    numLabel:setPosition(icon:getPositionX(), icon:getPositionY()-70)
                end
            end
        end
    end
    
    leftBg:setVisible(true)
    directSp:setVisible(true)
    rightBg:setVisible(true)
    self:updateAttPage(leftBg,false)
    self:updateAttPage(rightBg,true)

    if self.doType == 1 then
        timerSprite:setVisible(true)
        timerSpriteBg:setVisible(true)
        self.breakthroughLb:setVisible(false)
        local exp = medalVoApi:getTotalExp()
        local needExp = medalVoApi:getNextLvNeedExp(medalVo:getCfgQuality(),medalVo:getLevel()+1)
        local percentStr=exp.."/"..needExp
        local percent=math.floor((exp/needExp)*100)
        if percent>100 then
            percent=100
        end
        timerSprite:setPercentage(percent)
        tolua.cast(timerSprite:getChildByTag(302),"CCLabelTTF"):setString(percentStr)

        local expLb = tolua.cast(costContentBg:getChildByTag(11),"CCLabelTTF")
        if expLb then
            expLb:setString(percentStr)
        end

        local maxUpgradeTimes = medalVo:getMaxUpgradeTimes() --当前最大可升级次数
        local moreItemLb = tolua.cast(self.moreItem:getChildByTag(11),"CCLabelTTF")
        moreItemLb:setString(getlocal("hero_upgrade_x",{math.max(1,maxUpgradeTimes)}))
        if maxUpgradeTimes < 1 then
            if expLb then
                expLb:setColor(G_ColorRed)
            end
            self.oneItem:setEnabled(false)
            self.moreItem:setEnabled(false)
        else
            if expLb then
                expLb:setColor(G_ColorWhite)
            end
            self.oneItem:setEnabled(true)
            self.moreItem:setEnabled(true)
        end
    else
        timerSprite:setVisible(false)
        timerSpriteBg:setVisible(false)
        self.breakthroughLb:setVisible(true)
    end
end

function medalUpgradeSDialog:dispose()
    self.medalId = nil
    self.doType = nil--1 升级  2突破
    self.layerNum = nil
    self.nameLb = nil
    self.medalIcon = nil
    self.maxLv = nil
    self.breakthroughLb = nil
    self.oneItem = nil
    self.moreItem = nil
end


