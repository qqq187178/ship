acNewYearsEveDialogTab1={}

function acNewYearsEveDialogTab1:new( ... )
    local nc={
        bestDamageLabel = nil, --最高伤害标签
        attackNumLabel = nil,--剩余攻击次数标签
        attackBtn = nil,--带部队打击的按钮
        crackerBtn = nil, --爆竹打击按钮
        crackerMultiBtn = nil, --爆竹连击按钮
        saluteAttackBtn = nil,--礼炮打击按钮
        saluteAttackNumLabel = nil, --礼炮打击剩余的攻击次数标签
        tankHpProcessSprite = nil, --坦克当前血量的进度标签
        progressHpSprite = nil,--坦克血量进度条前景色
        hpIndexSprite = nil, --当前坦克夕血量的第几管血的标签
        reviveTimeLabel = nil, --复活时间的标签
        stateCfg = nil,
        tankHp = 0,
        oldAttackTime = 0,
        processBg = nil,
        destoryPaotou={},
        bossState = nil,
        reviveTime = nil,
        tankSprite= nil,
        reviveAnim = nil,
        infoHeight = 150,
        bestDamageNode=nil,
        bestDamagePrompt=nil,
        attackNumPrompt=nil,
        crackerStartY = {300,370},
        damageChangedListener = nil,
        forbidLayer = nil,
        rewardDialog = nil,
        animSpriteTab = {},
        attackFlicker = nil,
        requestCount = 0,
        acEndStr = nil,
        moveBgStarStr = nil,
        needRefresh = false,
        crackerEndPos = {G_VisibleSize.width/2 - 120,G_VisibleSize.width/2 + 120,G_VisibleSize.height/2 - 100,G_VisibleSize.height/2},
    }
    setmetatable(nc,self)
    self.__index=self
    self.parent=nil
    return nc
end

function acNewYearsEveDialogTab1:init(layerNum,parent)
    self.stateCfg = acNewYearsEveVoApi.tankState
    self.tankHp = acNewYearsEveVoApi:getTankHp()
    self.bossState,self.reviveTime= acNewYearsEveVoApi:checkTankState()

    local version = acNewYearsEveVoApi:getAcVo().version
    self.vStr="_v2"
    if version and version==1 then
        self.vStr=""
    end

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initShenHe()
    self:initTableView()

    local function damageChanged(event,data)
        if self then
            self:refreshAcView()
            self:showDamgeChangeLabel()
            -- print("======== refresh boss damge value ========")
            -- print("======== current hp ======== ",acNewYearsEveVoApi:getTankHp())
        end
    end
    self.damageChangedListener = damageChanged
    eventDispatcher:addEventListener("newyeareva.damageChanged",damageChanged)

    return self.bgLayer
end

function acNewYearsEveDialogTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    self:initAcInfo()
    self:initTankInfo()
    self:initAttackBtns()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
end

function acNewYearsEveDialogTab1:initAcInfo()
    local function nilFunc( ... )
        -- body
    end

    if(G_isIphone5() == true or G_isIphoneX() == true) then
       self.infoHeight = 200
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local introduceBg =CCSprite:create("public/activity_common_title_bkg.jpg")
    -- local introduceBg = LuaCCScale9Sprite:createWithSpriteFrameName("groupSelf.png",CCRect(0, 0, 602, 10),nilFunc)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    introduceBg:setAnchorPoint(ccp(0.5,1))
    -- introduceBg:setContentSize(CCSizeMake(G_VisibleSize.width - 70, self.infoHeight))
    -- introduceBg:setOpacity(0)
    introduceBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height - 160))
    self.bgLayer:addChild(introduceBg,1)

    local fuSp=CCSprite:createWithSpriteFrameName("acNewYearsEve_img.png")
    fuSp:setAnchorPoint(ccp(0,0))
    fuSp:setPosition(ccp(50,G_VisibleSize.height - 280))
    self.bgLayer:addChild(fuSp,1)

    local version = acNewYearsEveVoApi:getAcVo().version
    if version and version==1 then
        fuSp:setVisible(true)
    else
        fuSp:setVisible(false)
    end

    local lineSp1=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp1:setAnchorPoint(ccp(0.5,0.5))
    lineSp1:setScaleX((G_VisibleSizeWidth-50)/lineSp1:getContentSize().width)
    lineSp1:setPosition(ccp(G_VisibleSizeWidth/2,introduceBg:getPositionY()-introduceBg:getContentSize().height+2))
    self.bgLayer:addChild(lineSp1,1)

    local bgWidth = introduceBg:getContentSize().width
    local bgHeight = introduceBg:getContentSize().height

    local strSize2 = 25
    if G_getCurChoseLanguage() =="in" then
        strSize2 =22
    end
    local descStr=getlocal("activity_equipSearch_time_end")
    local acEndStr=GetTTFLabelWrap(descStr,35,CCSizeMake(bgWidth-100,30),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    acEndStr:setAnchorPoint(ccp(0.5,0.5))
    acEndStr:setColor(G_ColorYellow)
    acEndStr:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-600))
    self.bgLayer:addChild(acEndStr,2)
    self.acEndStr = acEndStr

    local function touchDialog()
    end
    self.touchBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    -- self.touchBkg:setTouchPriority(-(self.layerNum-1)*20-10)
    self.touchBkg:setContentSize(CCSizeMake(550,400))
    self.touchBkg:setAnchorPoint(ccp(0.5,0.5))
    -- self.touchBkg:setOpacity(0.5)
    self.touchBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-600))
    self.bgLayer:addChild(self.touchBkg,1)

    local descStr1=acNewYearsEveVoApi:getTimeStr()
    local descStr2=acNewYearsEveVoApi:getRewardTimeStr()
    local fontSize = 18
    local spaceX = -20
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        fontSize = 22
        spaceX = 0
    end
    local moveBgStarStr = G_LabelRollView(CCSizeMake(bgWidth - 200+spaceX,35),descStr1,fontSize,kCCTextAlignmentLeft,G_ColorGreen,nil,descStr2,G_ColorYellowPro,2,2,2,nil)
    moveBgStarStr:setPosition(ccp(bgWidth - moveBgStarStr:getContentSize().width,bgHeight - moveBgStarStr:getContentSize().height-15))
    introduceBg:addChild(moveBgStarStr,2)
    self.moveBgStarStr = moveBgStarStr

    if acNewYearsEveVoApi:acIsStop()==true then
        -- moveBgStarStr:setVisible(false)
        acEndStr:setVisible(true)
        self.touchBkg:setVisible(true)
    else
        acEndStr:setVisible(false)
        self.touchBkg:setVisible(false)
        -- moveBgStarStr:setVisible(true)
        needRefresh = true
    end

    local desTv, desLabel = G_LabelTableView(CCSizeMake(bgWidth - 200, bgHeight - 50),getlocal("activity_newyearseve_des"..self.vStr),20,kCCTextAlignmentLeft)
    introduceBg:addChild(desTv)
    desTv:setPosition(ccp(bgWidth - desTv:getContentSize().width-5,15))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)

    local function showAcInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        base.setWaitTime=G_getCurDeviceMillTime()
        PlayEffect(audioCfg.mouseClick)
        -- local tabStr={};
        local tabColor ={};
        local td=smallDialog:new()
        
        local dialog,lab=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,{nil,G_ColorRed,nil,nil,nil,nil},nil,nil,base.harmonyversion==1,0.8)
        sceneGame:addChild(dialog,self.layerNum+1)

    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showAcInfo,11,nil,nil)
    infoItem:setScale(0.8)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(20,introduceBg:getContentSize().height-20))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    introduceBg:addChild(infoBtn)
end

function acNewYearsEveDialogTab1:initTankInfo()
    local titleW = G_VisibleSizeWidth - 20
    local scaleY = 1
    local scaleX = 0.97
    local tankScale = 0.65
    if(G_isIphone5()== true or G_isIphoneX() == true) then
       scaleY = 1.25
       tankScale = 0.7
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tankBg = CCSprite:create("ship/bossUiIcon_t99998"..self.vStr..".jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    tankBg:setAnchorPoint(ccp(0.5,1))
    tankBg:setScaleX(scaleX)
    tankBg:setScaleY(scaleY)
    tankBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height - 310))
    tankBg:setScaleX( (G_VisibleSize.width-44)/tankBg:getContentSize().width )
    self.bgLayer:addChild(tankBg)
    local bgWidth = tankBg:getContentSize().width*scaleX
    local bgHeight = tankBg:getContentSize().height*scaleY

    
    local fuSp=CCSprite:createWithSpriteFrameName("acNewYearsEve_title_bkg"..self.vStr..".png")
    fuSp:setAnchorPoint(ccp(0.5,1))
    fuSp:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height - 310))
    self.bgLayer:addChild(fuSp,1)

    local tankInfoLayer = CCNode:create()
    tankInfoLayer:setContentSize(CCSizeMake(bgWidth,bgHeight))
    tankInfoLayer:setAnchorPoint(ccp(0.5,1))
    tankInfoLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height - (180 + self.infoHeight)))
    self.bgLayer:addChild(tankInfoLayer,2)

    local nameLabel = GetTTFLabel(getlocal("activity_newyearseve_bossname"..self.vStr),30)
    nameLabel:setAnchorPoint(ccp(0.5,1))
    nameLabel:setPosition(ccp(bgWidth/2,bgHeight - 100))
    nameLabel:setColor(G_ColorYellow)
    tankInfoLayer:addChild(nameLabel)

    -- local tankSprite = CCSprite:createWithSpriteFrameName("t10123_1.png")
    local tankSprite = CCSprite:createWithSpriteFrameName("TankLv1.png")
    tankSprite:setScale(tankScale)
    tankSprite:setPosition(ccp(bgWidth/2 + 5,bgHeight/2 - 15))
    tankInfoLayer:addChild(tankSprite)
    tankSprite:setOpacity(0)
    self.tankSprite = tankSprite

    -- local damageBg = CCSprite:createWithSpriteFrameName("groupSelf.png")
    -- damageBg:setAnchorPoint(ccp(0.5,0.5))
    -- damageBg:setScaleX(4)
    -- damageBg:setScaleY(3)
    -- damageBg:setPosition(ccp(bgWidth/2 + 20,bgHeight - 30))
    -- tankInfoLayer:addChild(damageBg)

    local bestDamageNode = CCNode:create()
    bestDamageNode:setAnchorPoint(ccp(0.5,0.5))
    self.bestDamageNode = bestDamageNode

    local bestDamagePrompt = GetTTFLabel(getlocal("activity_newyearseve_bestdamage_name"),30)
    bestDamagePrompt:setAnchorPoint(ccp(0,0.5))
    bestDamagePrompt:setPosition(ccp(0,15))
    bestDamageNode:addChild(bestDamagePrompt,1)
    self.bestDamagePrompt = bestDamagePrompt

    local bestDamageLabel = GetTTFLabel(FormatNumber(acNewYearsEveVoApi:getMyBestDamage()),30)
    bestDamageLabel:setAnchorPoint(ccp(0,0.5))
    bestDamageLabel:setColor(ccc3(12, 255, 0))
    bestDamageLabel:setPosition(ccp(self.bestDamagePrompt:getContentSize().width,15))
    bestDamageNode:addChild(bestDamageLabel,1)
    self.bestDamageLabel = bestDamageLabel
    
    local bestDamageNodeWidth = bestDamagePrompt:getContentSize().width + bestDamageLabel:getContentSize().width
    bestDamageNode:setContentSize(CCSizeMake(bestDamageNodeWidth,30))
    bestDamageNode:setPosition(ccp(bgWidth/2,G_VisibleSize.height - 330))
    self.bgLayer:addChild(bestDamageNode,1)

    local addH = bgHeight-10
    if G_isIphone5()== true or G_isIphoneX() == true then
        addH = bgHeight + 20
    end
    local processBg = CCSprite:createWithSpriteFrameName("giftBox.png")
    processBg:setAnchorPoint(ccp(0.5,1))
    processBg:setPosition(ccp(bgWidth/2,addH))
    tankInfoLayer:addChild(processBg)
    processBg:setOpacity(0)
    self.processBg = processBg

    local percent,hpIndex = acNewYearsEveVoApi:getHpPercent()
    local barSpriteName = self:getTankHpSpriteName(hpIndex)

    local timerSprite,progressHpSprite = AddProgramTimer(processBg,ccp(processBg:getContentSize().width/2 - 20,processBg:getContentSize().height/2),100,12,"","VipIconYellowBarBg.png",barSpriteName,131,1,1)
    -- function AddProgramTimer(node,point,tagPro,tagLabel,labelText,spriteNameBg,spriteNamePro,tagBg,scaleX,scaleY,barOpacity)
    timerSprite:setPercentage(percent)
    -- timerSprite:setScaleY(1.2)
    self.tankHpProcessSprite = timerSprite
    self.progressHpSprite = progressHpSprite

    local proLab = GetTTFLabel("x"..math.floor(hpIndex),30)
    proLab:setAnchorPoint(ccp(0,0.5))
    proLab:setPosition(ccp(self.tankHpProcessSprite:getContentSize().width + 10,self.tankHpProcessSprite:getContentSize().height/2))
    self.tankHpProcessSprite:addChild(proLab)
    proLab:setColor(G_ColorYellow)
    -- proLab:setScaleY(0.8)
    self.hpIndexSprite = proLab

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
        fontSize=20
    end
    local attackNumPrompt = GetTTFLabel(getlocal("activity_newyearseve_prompt1"..self.vStr),fontSize)
    attackNumPrompt:setAnchorPoint(ccp(0,0))
    attackNumPrompt:setPosition(ccp(10,110))
    tankInfoLayer:addChild(attackNumPrompt)
    self.attackNumPrompt = attackNumPrompt

    local attackNumLabel = GetTTFLabel(getlocal("activity_newyearseve_prompt1_1",{acNewYearsEveVoApi:getFreeAttackCount()}),fontSize)
    attackNumLabel:setAnchorPoint(ccp(0,0))
    attackNumLabel:setPosition(ccp(attackNumPrompt:getContentSize().width+5,110))
    attackNumLabel:setColor(G_ColorYellowPro)
    tankInfoLayer:addChild(attackNumLabel)
    self.attackNumLabel = attackNumLabel

    -- atkNumNode:setContentSize(CCSizeMake(attackNumPrompt:getContentSize().width + attackNumLabel:getContentSize().width,30))
    -- atkNumNode:setPosition(ccp(30,atkNumBg:getContentSize().height/2))


    local function attackBoss()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:attackBoss()
    end
    local attackBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",attackBoss,nil,self.btnLab0,25,nil)
    local attackBtn = CCMenu:createWithItem(attackBtnItem)
    attackBtn:setTouchPriority(-(self.layerNum-1)*20-1)
    attackBtn:setPosition(ccp(bgWidth - attackBtnItem:getContentSize().width/2 - 30,120))
    tankInfoLayer:addChild(attackBtn)
    self.attackBtn = attackBtnItem

    -- local attackLabel = GetTTFLabel(getlocal("city_info_attack"),25)
    -- attackLabel:setAnchorPoint(ccp(0.5,1))
    -- attackLabel:setPosition(ccp(attackBtnItem:getContentSize().width/2,10))
    -- attackLabel:setColor(G_ColorYellowPro)
    -- attackBtnItem:addChild(attackLabel)

    local reviveTimeLabel = GetTTFLabel(getlocal("activity_newyearseve_prompt3",{GetTimeForItemStrState(self.reviveTime)}),30)
    reviveTimeLabel:setAnchorPoint(ccp(0.5,0.5))    
    reviveTimeLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-600))
    self.bgLayer:addChild(reviveTimeLabel,2)
    reviveTimeLabel:setColor(G_ColorYellowPro)
    reviveTimeLabel:setVisible(false)
    self.reviveTimeLabel = reviveTimeLabel

    -- if self.bossState == self.stateCfg.REVIVING then
    --     processBg:setVisible(false)
    --     attackNumLabel:setVisible(false)
    --     attackNumPrompt:setVisible(false)
    --     reviveTimeLabel:setVisible(true)
    -- else
    --     reviveTimeLabel:setVisible(false)
    --     processBg:setVisible(true)
    --     attackNumLabel:setVisible(true)
    --     attackNumPrompt:setVisible(true)
    -- end
    self:refreshAcView()

    local rewardInfoBtnY = G_VisibleSizeHeight-600
    if G_isIphoneX() == true then
        rewardInfoBtnY = bgHeight - 120
    end

    local function showRewardsInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local allRewardContent = acNewYearsEveVoApi:composeRewardPool()
        acNewYearsEveSmallDialog:showRewardItemsWithDiffTitleDialog("PanelPopup.png",CCSizeMake(550,650),nil,false,false,false,false,self.layerNum + 1,allRewardContent,nil)
    end
    local rewardInfoItem = GetButtonItem("SlotInfor.png","SlotInfor.png","SlotInfor.png",showRewardsInfo,11,nil,nil)
    -- rewardInfoItem:setScale(0.8)
    local rewardInfoBtn = CCMenu:createWithItem(rewardInfoItem)
    rewardInfoBtn:setPosition(ccp(30 + rewardInfoItem:getContentSize().width/2,rewardInfoBtnY))
    rewardInfoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tankInfoLayer:addChild(rewardInfoBtn,2)

end

function acNewYearsEveDialogTab1:initAttackBtns()
    local strSize2 = 22
    local strSize3 = 19
    local strSize4 = 25
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
        strSize3 =25
    end
    if G_getCurChoseLanguage() =="it" or G_getCurChoseLanguage() =="fr" then
        strSize2 =25
        strSize3 =22
        strSize4 =22
    end
    local function crackerAttack()
        if G_checkClickEnable()==false then
        do
            return
        end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local hasAttacked = acNewYearsEveVoApi:hasAttacked()

        if hasAttacked == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_prompt12"..self.vStr),30)            
            return
        end
        self:crackerAttack()
    end
    local function crackerMultiAttack()
        if G_checkClickEnable()==false then
        do
            return
        end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local hasAttacked = acNewYearsEveVoApi:hasAttacked()
        if hasAttacked == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_prompt12"..self.vStr),30)            
            return
        end   
        self:crackerMultiAttack()
    end
    local function saluteAttack()
        if G_checkClickEnable()==false then
        do
            return
        end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local hasAttacked = acNewYearsEveVoApi:hasAttacked()
        if hasAttacked == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_prompt12"..self.vStr),30)            
            return
        end
        self:saluteAttack()
    end

    local crackerCost,crackerMultiCost,saluteCost = acNewYearsEveVoApi:getAttackCostNum()
    local saluteRemainAtkNum,saluteTotalAtkNum = acNewYearsEveVoApi:getSaluteAttackNum()
    local remainAttackStr = "(" .. saluteRemainAtkNum .. "/" .. saluteTotalAtkNum .. ")"
    local crackerBtn,btnItem1,crackerCostIcon,crackerAttackNumLabel = self:createAttackButton(self.bgLayer,"BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnGraySmall_Down.png",crackerAttack,100,getlocal("activity_newyearseve_btnname1"..self.vStr),strSize2,nil,nil,nil,true,crackerCost)
    crackerBtn:setAnchorPoint(ccp(0,0.5))
    crackerBtn:setPosition(ccp(120,70))
    self.crackerBtn = btnItem1
    local crackerMultiBtn,btnItem2,multiCostIcon,multiAttackNumLabel = self:createAttackButton(self.bgLayer,"BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnGraySmall_Down.png",crackerMultiAttack,100,getlocal("activity_newyearseve_btnname2"..self.vStr),strSize3,nil,nil,nil,true,crackerMultiCost)
    crackerMultiBtn:setPosition(ccp(G_VisibleSize.width/2,70))
    self.crackerMultiBtn = btnItem2
    local saluteAttackBtn,btnItem3,saluteCostIcon,saluteAttackNumLabel = self:createAttackButton(self.bgLayer,"BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnGraySmall_Down.png",saluteAttack,100,getlocal("activity_newyearseve_btnname3"..self.vStr),strSize4,nil,nil,nil,true,saluteCost,true,remainAttackStr)
    saluteAttackBtn:setAnchorPoint(ccp(1,0.5))
    saluteAttackBtn:setPosition(ccp(G_VisibleSize.width - 120,70))
    self.saluteAttackBtn = btnItem3
    self.saluteAttackNumLabel = saluteAttackNumLabel

    self.shBtn1=G_getShenHe_btn1(2,self.btnLab1,self.btnLab11,0,crackerAttack)
    self.shBtn1.btn:setAnchorPoint(ccp(0.5,0.5))
    self.menuDesc1=CCMenu:createWithItem(self.shBtn1.btn)
    self.menuDesc1:setTouchPriority(-(self.layerNum-1)*20-3)
    self.menuDesc1:setPosition(ccp(120,70))
    self.bgLayer:addChild(self.menuDesc1,2)

    self.shBtn2=G_getShenHe_btn1(2,self.btnLab2,self.btnLab22,0,crackerMultiAttack)
    self.shBtn2.btn:setAnchorPoint(ccp(0.5,0.5))
    self.menuDesc2=CCMenu:createWithItem(self.shBtn2.btn)
    self.menuDesc2:setTouchPriority(-(self.layerNum-1)*20-3)
    self.menuDesc2:setPosition(ccp(G_VisibleSize.width/2,70))
    self.bgLayer:addChild(self.menuDesc2,2)

    self.shBtn3=G_getShenHe_btn1(2,self.btnLab3,self.btnLab33,0,saluteAttack)
    self.shBtn3.btn:setAnchorPoint(ccp(0.5,0.5))
    self.menuDesc3=CCMenu:createWithItem(self.shBtn3.btn)
    self.menuDesc3:setTouchPriority(-(self.layerNum-1)*20-3)
    self.menuDesc3:setPosition(ccp(G_VisibleSize.width - 120,70))
    self.bgLayer:addChild(self.menuDesc3,2)

    self:refreshAttackBtns(self.bossState)

    self:updataShenHe()
end

function acNewYearsEveDialogTab1:refreshAttackBtns(state)
    if self.crackerBtn and self.crackerMultiBtn and self.saluteAttackBtn and self.attackBtn then
        if acNewYearsEveVoApi:acIsStop()==true then
            self.crackerBtn:setEnabled(false)
            self.crackerMultiBtn:setEnabled(false)
            self.saluteAttackBtn:setEnabled(false)
            self.attackBtn:setEnabled(false)
            self.shBtn1:setEnabled(false)
            self.shBtn2:setEnabled(false)
            self.shBtn3:setEnabled(false)
            if self.attackFlicker ~= nil then
                G_removeFlicker(self.attackBtn)
                self.attackFlicker = nil
            end
            return
        end

        local hasAttacked = acNewYearsEveVoApi:hasAttacked()
        if state == self.stateCfg.REVIVING then
            if self.crackerBtn:isEnabled() == true then
                self.crackerBtn:setEnabled(false)
                self.shBtn1:setEnabled(false)
            end
            if self.crackerMultiBtn:isEnabled() == true then
                self.crackerMultiBtn:setEnabled(false)
                self.shBtn2:setEnabled(false)
            end
            if self.saluteAttackBtn:isEnabled() == true then
                self.saluteAttackBtn:setEnabled(false)
                self.shBtn3:setEnabled(false)
            end
            if self.attackBtn:isEnabled() == true then
                self.attackBtn:setEnabled(false)
                if self.attackFlicker ~= nil then
                    G_removeFlicker(self.attackBtn)
                    self.attackFlicker = nil
                end
            end
        else
            if self.crackerBtn:isEnabled() == false then
                self.crackerBtn:setEnabled(true)
                self.shBtn1:setEnabled(true)
            end
            if self.crackerMultiBtn:isEnabled() == false then
                self.crackerMultiBtn:setEnabled(true)
                self.shBtn2:setEnabled(true)
            end
            if self.saluteAttackBtn:isEnabled() == false then
                self.saluteAttackBtn:setEnabled(true)
                self.shBtn3:setEnabled(true)
            end

            if self.attackBtn:isEnabled() == false then
                self.attackBtn:setEnabled(true)
            end
            if self.attackFlicker == nil and acNewYearsEveVoApi:getFreeAttackCount() > 0 then
                self.attackFlicker = G_addRectFlickerSec(self.attackBtn,5,10)
            elseif self.attackFlicker ~= nil and acNewYearsEveVoApi:getFreeAttackCount() <= 0 then
                G_removeFlicker(self.attackBtn)
                self.attackFlicker = nil
            end
        end
    end 
end

function acNewYearsEveDialogTab1:createAttackButton(parent,selectNName,selectSName,selectDName,handler,menuItemTag,menuLabelText,labelsize,lbTag,capInSet,fullRect,hasCost,costNum,hasAttackNum,attackNum)
    if parent == nil then
        return nil
    end

    local attackBtnItem = GetButtonItem(selectNName,selectSName,selectDName,handler,menuItemTag,menuLabelText,labelsize,lbTag)
    local attackBtn = CCMenu:createWithItem(attackBtnItem)
    attackBtn:setTouchPriority(-(self.layerNum - 1)*20-1)
    parent:addChild(attackBtn)

    local goldIconSp = nil
    local goldLb = nil
    local remainAttackNumLabel = nil
    local moneyNode = CCNode:create()
    attackBtnItem:addChild(moneyNode)

    if hasCost and hasCost == true then
        goldIconSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIconSp:setAnchorPoint(ccp(0,0.5))
        moneyNode:addChild(goldIconSp)

        goldLb = GetTTFLabel(costNum,25)
        goldLb:setAnchorPoint(ccp(0,0.5))
        moneyNode:addChild(goldLb)

        local moneyLabelWidth = goldIconSp:getContentSize().width + goldLb:getContentSize().width
        moneyNode:setContentSize(CCSizeMake(moneyLabelWidth,goldLb:getContentSize().height))
        goldLb:setPosition(ccp(0,moneyNode:getContentSize().height/2 + 5))
        goldIconSp:setPosition(ccp(goldLb:getContentSize().width,moneyNode:getContentSize().height/2 + 5))

        moneyNode:setAnchorPoint(ccp(0,0.5))
    end

    if hasAttackNum and hasAttackNum == true then
        remainAttackNumLabel = GetTTFLabel(attackNum,25)
        remainAttackNumLabel:setAnchorPoint(ccp(0,0.5))
        remainAttackNumLabel:setColor(G_ColorGreen2)
        
        if moneyNode then
            local labelWidth = moneyNode:getContentSize().width + remainAttackNumLabel:getContentSize().width
            moneyNode:setContentSize(CCSizeMake(labelWidth,moneyNode:getContentSize().height))
            remainAttackNumLabel:setPosition(ccp(goldIconSp:getPositionX() + goldIconSp:getContentSize().width,moneyNode:getContentSize().height/2 + 5))
            moneyNode:addChild(remainAttackNumLabel)
        end  
    end

    moneyNode:setPosition(ccp((attackBtnItem:getContentSize().width - moneyNode:getContentSize().width)/2,attackBtnItem:getContentSize().height+10))

    return attackBtn,attackBtnItem,goldLb,remainAttackNumLabel
end

function acNewYearsEveDialogTab1:refreshAcView()
    if self == nil then
        return
    end
    if self.processBg and self.reviveTimeLabel and self.processBg and self.attackNumLabel and self.attackNumPrompt then
        if acNewYearsEveVoApi:acIsStop()==true then
            self.reviveTimeLabel:setVisible(false)
            self.reviveTimeLabel:getParent():setVisible(false)
            -- self.moveBgStarStr:setVisible(false)
            self.processBg:setVisible(false)
            self.acEndStr:setVisible(true)
            self.touchBkg:setVisible(true)
            self.bgLayer:setVisible(true)
        else
            local state = self.bossState
            if state == self.stateCfg.REVIVING then
                self.reviveTimeLabel:setVisible(true)
                self.touchBkg:setVisible(true)
                self.processBg:setVisible(false)
                self.attackNumLabel:setVisible(false)
                self.attackNumPrompt:setVisible(false)
            else
                self.reviveTimeLabel:setVisible(false)
                self.touchBkg:setVisible(false)
                self.processBg:setVisible(true)
                self.attackNumLabel:setVisible(true)
                self.attackNumPrompt:setVisible(true)
            end
        end
    end
    if self.bestDamageLabel then
        self.bestDamageLabel:setString(FormatNumber(acNewYearsEveVoApi:getMyBestDamage()))
        local contentWidth = self.bestDamagePrompt:getContentSize().width + self.bestDamageLabel:getContentSize().width
        self.bestDamageNode:setContentSize(CCSizeMake(contentWidth,50))
    end

    if self.tankHpProcessSprite and self.processBg and self.processBg:isVisible() == true then
        local percent,hpIndex = acNewYearsEveVoApi:getHpPercent()
        -- print("percent ===== " .. percent .. "hpIndex ======= " .. hpIndex)
        local barSpriteName = self:getTankHpSpriteName(hpIndex)
        local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(barSpriteName)
        if frame1 then
            self.progressHpSprite:setDisplayFrame(frame1)
        end
        self.tankHpProcessSprite:setPercentage(percent)
        self.hpIndexSprite:setString("x"..math.floor(hpIndex))

        local perLb = tolua.cast(self.tankHpProcessSprite:getChildByTag(12),"CCLabelTTF")
        perLb:setString(getlocal("scheduleChapter",{acNewYearsEveVoApi:getTankHp(),acNewYearsEveVoApi:getMaxHp()}))
        -- perLb:setScaleY(0.8)
    end

    if self.saluteAttackNumLabel then
        local saluteRemainAtkNum,saluteTotalAtkNum = acNewYearsEveVoApi:getSaluteAttackNum()
        local remainAttackStr = "(" .. saluteRemainAtkNum .. "/" .. saluteTotalAtkNum .. ")"
        self.saluteAttackNumLabel:setString(remainAttackStr)
    end

    self:refreshAttackNumLabel()
end

function acNewYearsEveDialogTab1:refreshAttackNumLabel()
    if self.attackNumLabel then
        self.attackNumLabel:setString(getlocal("activity_newyearseve_prompt1_1",{acNewYearsEveVoApi:getFreeAttackCount()}))
    end
end

function acNewYearsEveDialogTab1:refreshReviveTimeLabel(remainTime)
    if self.reviveTimeLabel then
        if self.reviveTimeLabel:isVisible() == true then
            local timeStr = GetTimeForItemStrState(remainTime)
            self.reviveTimeLabel:setString(getlocal("activity_newyearseve_prompt3",{timeStr}))
        end
    end
end

-- function acNewYearsEveDialogTab1:playReviveAnim()
--     if self.tankSprite and self.reviveAnim == nil then
--         self.reviveAnim = CCParticleSystemQuad:create("public/acNewYearEvaAni/tankeguang.plist")
--         self.reviveAnim.positionType=kCCPositionTypeFree
--         self.reviveAnim:setScale(2.5)
--         self.reviveAnim:setPosition(ccp(self.tankSprite:getContentSize().width/2,self.tankSprite:getContentSize().height/2))
--         self.tankSprite:addChild(self.reviveAnim,2)
--     end
-- end

-- function acNewYearsEveDialogTab1:clearReviveAnim()
--     if self.reviveAnim ~= nil then
--         self.reviveAnim:removeFromParentAndCleanup(true)
--         self.reviveAnim = nil
--     end
-- end

function acNewYearsEveDialogTab1:getTankHpSpriteName(hpIndex)
    -- local index = tonumber(math.floor(hpIndex))
    -- local spriteName = "platWarProgress1.png"
    -- if index == 1 then
    --     spriteName = "platWarProgress1.png"
    -- elseif index == 2 then
    --     spriteName = "barCyan.png"
    -- elseif index == 3 then
    --     spriteName = "barGreen.png"
    -- elseif index == 4 then
    --     spriteName = "barOrange.png"
    -- elseif index == 5 then
    --     spriteName = "barPurple.png"
    -- elseif index == 6 then
    --     spriteName = "platWarProgress2.png"
    -- end
    -- return spriteName
    return "VipIconYellowBar.png"
end

function acNewYearsEveDialogTab1:tick()
    local state,remaintime = acNewYearsEveVoApi:checkTankState()
    -- print("state ======== ",state)
    if state ~= self.bossState then
        local function infoCallback(fn,data)
        local ret,sData=base:checkServerData(data)
            if ret==true then
                self.bossState = state
                self.requestCount = 0
                if sData and sData.data then
                    acNewYearsEveVoApi:updateData(sData.data)
                    self:refreshAcView()
                end
                self:refreshAttackBtns(state)
            end
        end
        if self.requestCount < 5 then
            socketHelper:getNewYearEvaInfo(infoCallback)
            self.requestCount = self.requestCount + 1      
        end
    end

    if acNewYearsEveVoApi:acIsStop() == true and self.acEndStr:isVisible()==false then
        self:refreshAcView()
    end

    if state == self.stateCfg.REVIVING and self.reviveTimeLabel then
        if self.reviveTimeLabel:isVisible() == true then
            self:refreshReviveTimeLabel(remaintime)

            -- if acNewYearsEveVoApi:acIsStop() == true then
            --     self:refreshAcView()
            -- end
        end
    end

    if acNewYearsEveVoApi:acIsStop() == false then
        local lastAttackTime = acNewYearsEveVoApi:getLastAttackTime()
        if lastAttackTime then
            local isToday = G_isToday(tonumber(lastAttackTime))
            if isToday == false and tonumber(self.oldAttackTime) ~= tonumber(lastAttackTime) then
                -- print("隔天重置攻击次数")
                acNewYearsEveVoApi:resetAttackNum()
                self:refreshAttackNumLabel()
                if self.saluteAttackNumLabel then
                    local saluteRemainAtkNum,saluteTotalAtkNum = acNewYearsEveVoApi:getSaluteAttackNum()
                    local remainAttackStr = "(" .. saluteRemainAtkNum .. "/" .. saluteTotalAtkNum .. ")"
                    self.saluteAttackNumLabel:setString(remainAttackStr)
                end
                self.oldAttackTime = tonumber(lastAttackTime)
            end
        end
    else
        if self.needRefresh == true then
            self:refreshAcView()
            self.needRefresh = false
        end
    end
end

function acNewYearsEveDialogTab1:showDamgeChangeLabel()
    if self.tankSprite then
      local tankWidth = self.tankSprite:getContentSize().width
      local tankHeight = self.tankSprite:getContentSize().height

      local bossNowHp = acNewYearsEveVoApi:getTankHp()
      if bossNowHp<self.tankHp then
        local damage = self.tankHp-bossNowHp
        self.tankHp = bossNowHp
        local subLifeLb=GetBMLabel(-damage,G_FontSrc,20)
        subLifeLb:setAnchorPoint(ccp(0.5,0.5))
        subLifeLb:setPosition(tankWidth/2,tankHeight/2)
        self.tankSprite:addChild(subLifeLb)

        local function subMvEnd()
          if subLifeLb then
            subLifeLb:removeFromParentAndCleanup(true)
            subLifeLb=nil
          end
        end
        local subMvTo=CCMoveTo:create(0.2,ccp(tankWidth/2,tankHeight/2))
        local delayTime=CCDelayTime:create(0.3)
        local subMvTo2=CCMoveTo:create(0.4,ccp(tankWidth/2,tankHeight))
        local  subfunc=CCCallFuncN:create(subMvEnd)
        local fadeOut=CCFadeTo:create(0.4,0)
        local fadeArr=CCArray:create()
        fadeArr:addObject(subMvTo2)
        fadeArr:addObject(fadeOut)
        local spawn=CCSpawn:create(fadeArr)
        local acArr=CCArray:create()
        acArr:addObject(subMvTo)
        local wzScaleTo=CCScaleTo:create(0.2,1.5)
        local wzScaleBack=CCScaleTo:create(0.2,1.1)
        acArr:addObject(wzScaleTo)
        acArr:addObject(wzScaleBack)
        acArr:addObject(delayTime)
        acArr:addObject(spawn)
        acArr:addObject(subfunc)
        local  subseq=CCSequence:create(acArr)
        subLifeLb:runAction(subseq)
      end
    end
end

function acNewYearsEveDialogTab1:attackBoss()
    local attackEnable,attackCost=acNewYearsEveVoApi:judgeAttackEnable()
    if attackEnable == true and tonumber(attackCost) == 0 then
        --免费攻击，进入战斗页面
        self:attackBossRequest(attackCost)
    elseif attackEnable == true and tonumber(attackCost) > 0 then
        --付费攻击
        --提示玩家购买攻击次数一次
        local function onConfirm()
            --判断金币是否充足
            local isEnough = acNewYearsEveVoApi:isGemsEnough(attackCost)
            if isEnough == true then
                --购买攻击次数一次，并进入战斗页面
                self:attackBossRequest(attackCost)
            else
                --提示金币不足
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)

            end
        end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("activity_newyearseve_prompt2"..self.vStr,{attackCost}),nil,self.layerNum+1)
    elseif attackEnable == false then
        --今日攻击次数已用完
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_prompt4"),30)
    end
end

function acNewYearsEveDialogTab1:crackerAttack()
    local crackerCost,crackerMultiCost,saluteCost = acNewYearsEveVoApi:getAttackCostNum()
    self:firecrackerAttack(1,crackerCost)
end

function acNewYearsEveDialogTab1:crackerMultiAttack()
    local crackerCost,crackerMultiCost,saluteCost = acNewYearsEveVoApi:getAttackCostNum()
    self:firecrackerAttack(2,crackerMultiCost)
end

function acNewYearsEveDialogTab1:saluteAttack()
    local attackedCount,totalCount = acNewYearsEveVoApi:getSaluteAttackNum()
    if tonumber(attackedCount) >= tonumber(totalCount) then
        local isVipTop = acNewYearsEveVoApi:isVipReachTop()
        if isVipTop == true then
            --提示次数已经用完
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_prompt6"..self.vStr),30)
        else
            --提示升级vip
            local function upgradeVip()
                --跳转至充值页面
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),upgradeVip,getlocal("dialog_title_prompt"),getlocal("activity_newyearseve_prompt5"..self.vStr,{playerVoApi:getVipLevel() + 1}),nil,self.layerNum+1)
        end
        return
    end
    local crackerCost,crackerMultiCost,saluteCost = acNewYearsEveVoApi:getAttackCostNum()
    self:firecrackerAttack(3,saluteCost)
end

function acNewYearsEveDialogTab1:attackBossRequest(attackCost)
    local attackEnable = acNewYearsEveVoApi:checkNoTroops()
    if attackEnable == false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("arena_noTroops"),nil,self.layerNum+1,nil)
        return
    end

    local isReturn = false--消息是否返回
    local attackTroops,heros,emblemID,planePos,equipSkillStr,aiTb,airShipId = acNewYearsEveVoApi:getTroopsData()
    -- local emblemID=superEquipVoApi:getTmpEquip(30)
    local function attackCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        isReturn = true
        self:removeForbidLayer()
        if ret==true then
            if sData.data then
                acNewYearsEveVoApi:updateData(sData.data)
                self:attackCallBack(sData.data)
                --更新玩家本地金币数
                if attackCost > 0 then
                    local curGems = playerVoApi:getGems()
                    curGems = curGems - attackCost
                    playerVoApi:setGems(curGems)
                end
                if sData.data.eva then
                    local bossDamage=sData.data.eva[6]-(sData.data.eva[2]-sData.data.eva[3])
                    if sData.data.sn and sData.data.sn == true then
                        -- print("发送玩家超越排行榜的公告")
                        acNewYearsEveVoApi:sendDamageNote(bossDamage)
                    end
                end
            end
            --初始化战报数据
            if sData.data.report then
                local attackData={data=sData.data,isAttacker=true,isReport=false,destoryPaotou=self.destoryPaotou}
                -- BossBattleSceneNew:initData(attackData,2)
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("allianceWar/warMap.plist")
                require "luascript/script/game/scene/gamedialog/activityAndNote/acNewYearsEveFightScene"
                -- require "luascript/script/game/scene/gamedialog/Boss/BossBattleDialogTab1"
                -- require "luascript/script/game/scene/gamedialog/Boss/BossBattleDialogTab2"
                -- require "luascript/script/game/scene/gamedialog/Boss/BossBattleDialogTab3"
                acNewYearsEveFightScene:initData(attackData,30,self.layerNum)
            end
        end
    end

    --发送带部队攻击年兽的协议
    socketHelper:attackEvaTank(heros,attackTroops,attackCost,attackCallBack,emblemID,planePos,airShipId)
    self:addForbidLayer(nil)

    local function callFun()
        print(isReturn)
        if isReturn==false then
            self:removeForbidLayer()
        end
    end
    local callBack = CCCallFuncN:create(callFun)
    local delay = CCDelayTime:create(2)
    local acArr1=CCArray:create()
    acArr1:addObject(delay)
    acArr1:addObject(callBack)
    local finalAc =CCSequence:create(acArr1)
    self.bgLayer:runAction(finalAc)
end

function acNewYearsEveDialogTab1:firecrackerAttack(attackType,attackCost)
    -- print("method ===== ".. attackType .. " attackCost ==== " .. attackCost)
    --判断金币是否充足

    -- self:playSaluteAnim(nil)
    -- do return end
    local isEnough = acNewYearsEveVoApi:isGemsEnough(attackCost)
    if isEnough == true then
        local function attackCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data then
                    acNewYearsEveVoApi:updateData(sData.data)
                    self:attackCallBack(sData.data)

                    if sData.data.reward then
                        local bossDamage=sData.data.eva[6]-(sData.data.eva[2]-sData.data.eva[3])
                        local content,rewardList = acNewYearsEveVoApi:getBattleRewards(bossDamage,sData.data.reward,sData.data.kill,sData.data)
              
                        --本地添加奖励
                        for index,item in pairs(rewardList) do
                            G_addPlayerAward(item.type,item.key,item.id,item.num,false,true)   
                        end

                        local function showRewardsDialog()
                            local function showRewardsTip()
                                --显示获取到的奖励的飘窗
                                G_showRewardTip(rewardList, true)
                                 --清除遮挡层
                                self:removeForbidLayer()
                                self.rewardDialog = nil
                            end
                            if self.rewardDialog == nil then
                               self.rewardDialog = acNewYearsEveSmallDialog:showRewardItemsWithDiffTitleDialog("PanelPopup.png",CCSizeMake(550,650),nil,false,true,true,true,self.layerNum + 1,content,showRewardsTip)
                            end
                        end
                        self:addForbidLayer(showRewardsDialog)
                        if attackType == 1 then
                            self:playOneCrackerAnim(showRewardsDialog)
                        elseif attackType == 2 then
                            self:playMultiCrackerAnim(showRewardsDialog)
                        elseif attackType == 3 then
                            self:playSaluteAnim(showRewardsDialog)    
                        end
                    end
                    --更新玩家本地金币数
                    -- print("扣除金币")
                    local curGems = playerVoApi:getGems()
                    curGems = curGems - attackCost
                    playerVoApi:setGems(curGems)
                end        
            end
        end
        --发送爆竹连击抽奖的协议
        socketHelper:firecrackerAttack(attackType,attackCallBack)
    else
        --提示金币不足
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)

    end
end

function acNewYearsEveDialogTab1:attackCallBack(data)
    if data then
      local params={}
      if data.eva then
        if data.eva[3] then
            params.damage = data.eva[3]
        end
      end
      if params.damage > 0 then
          chatVoApi:sendUpdateMessage(32,params)
      end
      self.destoryPaotou = acNewYearsEveVoApi:getDestoryPaotouByHP((data.eva[2]-data.eva[3]),data.eva[6])
      if self.destoryPaotou and type(self.destoryPaotou)=="table" and SizeOfTable(self.destoryPaotou)>0 then
        local isKill = false
        local paotouCfg = acNewYearsEveVoApi:getTankPaotouCfg()
        for k,v in pairs(self.destoryPaotou) do
          if paotouCfg[v] == 6 then
            isKill = true
          else
            local message={key="BossBattle_destory_chatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_newyearseve_bossname"..self.vStr)}}
            chatVoApi:sendSystemMessage(message)
          end
        end
        if isKill==true then
            local message={key="BossBattle_kill_chatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_newyearseve_bossname"..self.vStr)}}
            chatVoApi:sendSystemMessage(message)
        end
      end

      local state = acNewYearsEveVoApi:checkTankState()
      self:refreshAttackBtns(state)
      self:refreshAcView()
    end
end

function acNewYearsEveDialogTab1:playOneCrackerAnim(animEndCallBack)
    self.animSpriteTab = {}
    self:playCrackerAnim(-35,349,320,G_VisibleSize.height - 572,0,1,1,animEndCallBack)
end

function acNewYearsEveDialogTab1:playMultiCrackerAnim(animEndCallBack)
    local num = 0
    local posTab = {}
    repeat
        local startY = math.random(self.crackerStartY[1],self.crackerEndPos[2])
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        local startX = -35
        local index = math.random(1,2)
        if index == 2 then
            startX = G_VisibleSize.width + 35
        end
        local pos = {}
        table.insert(pos,startX)
        table.insert(pos,startY)
        table.insert(pos,endX)
        table.insert(pos,endY)
        table.insert(posTab,pos)

        num = num + 1
    until(num>=10)

    self.animSpriteTab = {}
    for i=1,10 do
        local delaytime = 0
        if i < 4 then
            delaytime = 0.3
        elseif i < 6 then
                delaytime = 0.5
        elseif i < 8 then
            delaytime = 0.6
        end
        self:playCrackerAnim(posTab[i][1],posTab[i][2],posTab[i][3],posTab[i][4],delaytime,2,i,animEndCallBack)
    end
end

function acNewYearsEveDialogTab1:playCrackerAnim(startX,startY,endX,endY,delaytime,crackerType,crackerIndex,animEndCallBack)
    local crackerSprite = CCSprite:createWithSpriteFrameName("newYearCracker"..self.vStr..".png")
    table.insert(self.animSpriteTab,crackerSprite)
    if startX > 0 then
        crackerSprite:setRotation(270)
    end
    crackerSprite:setPosition(ccp(startX,startY))
    self.bgLayer:addChild(crackerSprite)
    local acArr=CCArray:create()
    local bezier = ccBezierConfig()
    -- bezier.controlPoint_1 = ccp(117, G_VisibleSize.height - 386)
    -- bezier.controlPoint_2 = ccp(246,G_VisibleSize.height -462)
    local ex=endX+50  
    local ey=endY+150
    bezier.controlPoint_1 = ccp(startX,startY)
    bezier.controlPoint_2 = ccp(startX+(ex-startX)*0.5 - 100, startY+(ey-startY)*0.5 + 200)
    bezier.endPosition = ccp(endX + 30,endY)
    local bezierForward = CCBezierTo:create(1, bezier)
    local rotateAc = CCRotateTo:create(1,1080)
    local delay = CCDelayTime:create(tonumber(delaytime))
    acArr:addObject(bezierForward)
    acArr:addObject(rotateAc)
    local swpanAc = CCSpawn:create(acArr)
    local function baozha()
        local yanhua01 = CCParticleSystemQuad:create("public/acNewYearEvaAni/baozhufireworks1"..self.vStr..".plist")
        yanhua01.positionType=kCCPositionTypeFree
        yanhua01:setPosition(ccp(endX,endY))
        self.bgLayer:addChild(yanhua01,2)

        crackerSprite:removeFromParentAndCleanup(true)
        self:removeAnimSpriteFromTab(crackerSprite)
        crackerSprite = nil
        table.insert(self.animSpriteTab,crackerSprite)

        -- local numLb=GetBMLabel("+200%",G_FontAlliance)

        local crackerLight = GetBMLabel("-10000",G_FontSrc,18)
        -- crackerLight:setScale(0.5)
        -- crackerLight:setOpacity(0)
        crackerLight:setVisible(false)
        crackerLight:setPosition(ccp(endX,endY))
        self.bgLayer:addChild(crackerLight)



        local acArr1=CCArray:create()
        local fadeAc = CCFadeOut:create(0.5)
        local scaleAc = CCScaleTo:create(0.5,2.0)
        acArr1:addObject(fadeAc)
        acArr1:addObject(scaleAc)
        -- local delay = CCDelayTime:create(0.5)
        -- acArr1:addObject(delay)
        local swpanAc1 = CCSpawn:create(acArr1)
        local function clearLight()
            crackerLight:removeFromParentAndCleanup(true)
            self:removeAnimSpriteFromTab(crackerLight)
            crackerLight = nil
            if animEndCallBack then
                if crackerType == 1 and crackerIndex == 1 then
                    animEndCallBack()
                elseif crackerType == 2 and crackerIndex == 10 then
                    animEndCallBack()
                end
            end
        end
        local callBack = CCCallFuncN:create(clearLight)
        local finalAc =CCSequence:createWithTwoActions(swpanAc1,callBack)
        crackerLight:runAction(finalAc)
    end

    local baozhaCallBack = CCCallFuncN:create(baozha)
    local acArray = CCArray:create()
    acArray:addObject(delay)
    acArray:addObject(swpanAc)
    acArray:addObject(baozhaCallBack)
    local  subseq=CCSequence:create(acArray)
    crackerSprite:runAction(subseq)
end

function acNewYearsEveDialogTab1:playSaluteAnim(callback)
    local acArr=CCArray:create()
    local function showyanhua1()
        local yanhua01 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuafirewoks2"..self.vStr..".plist")
        yanhua01.positionType=kCCPositionTypeFree
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        yanhua01:setPosition(ccp(endX - yanhua01:getContentSize().width/2,endY - yanhua01:getContentSize().height/2))
        self.bgLayer:addChild(yanhua01,2)
        table.insert(self.animSpriteTab,yanhua01)
    end
    local yanhuaCallFunc1=CCCallFunc:create(showyanhua1)
    acArr:addObject(yanhuaCallFunc1)

    local yanhuaDelay2=CCDelayTime:create(0.5)
    acArr:addObject(yanhuaDelay2)
    local function showyanhua2()
        local yanhua02 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuafirewoks3"..self.vStr..".plist")
        yanhua02.positionType=kCCPositionTypeFree
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        yanhua02:setPosition(ccp(endX - yanhua02:getContentSize().width/2,endY - yanhua02:getContentSize().height/2))       
        self.bgLayer:addChild(yanhua02,2)
        table.insert(self.animSpriteTab,yanhua02)
    end
    local yanhuaCallFunc2=CCCallFunc:create(showyanhua2)
    acArr:addObject(yanhuaCallFunc2)

    local function showyanhua3()
        local yanhua01 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuafirewoks2"..self.vStr..".plist")
        yanhua01.positionType=kCCPositionTypeFree
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        yanhua01:setPosition(ccp(endX - yanhua01:getContentSize().width/2,endY - yanhua01:getContentSize().height/2))
        self.bgLayer:addChild(yanhua01,2)
        table.insert(self.animSpriteTab,yanhua01)
    end
    local yanhuaCallFunc3=CCCallFunc:create(showyanhua3)
    acArr:addObject(yanhuaCallFunc3)

    local yanhuaDelay4=CCDelayTime:create(0.5)
    acArr:addObject(yanhuaDelay4)
    local function showyanhua4()
        local yanhua02 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuafirewoks3"..self.vStr..".plist")
        yanhua02.positionType=kCCPositionTypeFree
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        yanhua02:setPosition(ccp(endX - yanhua02:getContentSize().width/2,endY - yanhua02:getContentSize().height/2))       
        self.bgLayer:addChild(yanhua02,2)
        table.insert(self.animSpriteTab,yanhua02)
    end
    local yanhuaCallFunc4=CCCallFunc:create(showyanhua4)
    acArr:addObject(yanhuaCallFunc4)

    local function showyanhua5()
        local yanhua01 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuafirewoks2"..self.vStr..".plist")
        yanhua01.positionType=kCCPositionTypeFree
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        yanhua01:setPosition(ccp(endX - yanhua01:getContentSize().width/2,endY - yanhua01:getContentSize().height/2))
        self.bgLayer:addChild(yanhua01,2)
        table.insert(self.animSpriteTab,yanhua01)
    end
    local yanhuaCallFunc5=CCCallFunc:create(showyanhua5)
    acArr:addObject(yanhuaCallFunc5)

    local yanhuaDelay6=CCDelayTime:create(0.5)
    acArr:addObject(yanhuaDelay6)
    local function showyanhua6()
        local yanhua02 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuafirewoks3"..self.vStr..".plist")
        yanhua02.positionType=kCCPositionTypeFree
        local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
        local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
        yanhua02:setPosition(ccp(endX - yanhua02:getContentSize().width/2,endY - yanhua02:getContentSize().height/2))       
        self.bgLayer:addChild(yanhua02,2)
        table.insert(self.animSpriteTab,yanhua02)
    end
    local yanhuaCallFunc6=CCCallFunc:create(showyanhua6)
    acArr:addObject(yanhuaCallFunc6)

    -- local yanhuaDelay3=CCDelayTime:create(0.5)
    -- acArr:addObject(yanhuaDelay3)
    -- local function showyanhua3()
    --     local yanhua03 = CCParticleSystemQuad:create("public/acNewYearEvaAni/yanhuazi.plist")
    --     yanhua03.positionType=kCCPositionTypeFree
    --     local endX = math.random(self.crackerEndPos[1],self.crackerEndPos[2])
    --     local endY = math.random(self.crackerEndPos[3],self.crackerEndPos[4])
    --     yanhua03:setPosition(ccp(endX - yanhua03:getContentSize().width/2,endY - yanhua03:getContentSize().height/2))       
    --     self.bgLayer:addChild(yanhua03,2)
    --     table.insert(self.animSpriteTab,yanhua03)
    -- end
    -- local yanhuaCallFunc3=CCCallFunc:create(showyanhua3)
    -- acArr:addObject(yanhuaCallFunc3)
    if callback then
        local yanhuaCallFunc4=CCCallFunc:create(callback)
        acArr:addObject(yanhuaCallFunc4)
    end
    local sequence=CCSequence:create(acArr)
    self.bgLayer:runAction(sequence)
end

function acNewYearsEveDialogTab1:addForbidLayer(touchCallBack)
    local function touch()
       self:stopAllAnimSpriteActions()
       self.bgLayer:stopAllActions()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer == nil then
        -- self.forbidLayer = CCLayer:create()
        -- self.forbidLayer:setContentSize(G_VisibleSize)
        -- self.forbidLayer:setTouchEnabled(true)
        -- -- self.forbidLayer:setBSwallowsTouches(true)
        -- -- self.forbidLayer:setTouchPriority(-(self.layerNum - 1)*20-)
        -- self.forbidLayer:registerScriptTouchHandler(touch,false,-(self.layerNum - 1)*20-8,true)
        -- self.bgLayer:addChild(self.forbidLayer,1000)
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acNewYearsEveDialogTab1:removeForbidLayer()
    if self.forbidLayer then
        -- self.forbidLayer:unregisterScriptTouchHandler()
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer = nil
    end
end

function acNewYearsEveDialogTab1:stopAllAnimSpriteActions()
    for k,animSprite in pairs(self.animSpriteTab) do
        if animSprite ~= nil then
            animSprite:removeFromParentAndCleanup(true)
            animSprite = nil
        end
    end
    self.animSpriteTab = {}
end

function acNewYearsEveDialogTab1:removeAnimSpriteFromTab(sprite)
    for k,animSprite in pairs(self.animSpriteTab) do
        if animSprite ~= nil and animSprite == sprite then
            table.remove(self.animSpriteTab,k)
        end
    end
end

function acNewYearsEveDialogTab1:initShenHe()
    local function getRewardStr(rewardTb)
        local rewardStr=""
        if rewardTb then
            local award = FormatItem(rewardTb,false,true)
            rewardStr = G_showRewardTip(award,false,true)
        end
        return rewardStr
    end
    local customRewards = acNewYearsEveVoApi:getCustomRewards()
    local specialRewards = acNewYearsEveVoApi:getSpecialRewards()
    local serverRewards = acNewYearsEveVoApi:getAllServerRewards()
    local customRewardStr = getRewardStr(customRewards)
    local specialRewardStr = getRewardStr(specialRewards)
    local serverRewardStr = getRewardStr(serverRewards)

    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acNewYearsEveVoApi.name)
        local reward = FormatItem(rewardData)[1]
        local specialReward=G_getShenHeAward_special(acNewYearsEveVoApi.name)
        self.btnLab0=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLab1=getlocal("sh_feixutansuo_btn_lb0",{reward.name,1})
        self.btnLab11=getlocal("sh_active_xsjl_btn_lab1")
        self.btnLab2=getlocal("sh_feixutansuo_btn_lb0",{reward.name,10})
        self.btnLab22=getlocal("sh_active_xsjl_btn_lab2")
        self.btnLab3=getlocal("sh_feixutansuo_btn_lb0",{specialReward.name,specialReward.num})
        self.btnLab33=getlocal("sh_active_xsjl_btn_lab3")

        self.shenheLb=getlocal("sh_active_xsjl_shenHeDesc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,25)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,3)

        self.tabStr = {getlocal("sh_activity_newyearseve_rule_11"..self.vStr),"\n",serverRewardStr,"\n",getlocal("activity_newyearseve_rank_desc5"),"\n",getlocal("sh_activity_newyearseve_rule_10"..self.vStr),"\n",getlocal("sh_activity_newyearseve_rule_9"..self.vStr),"\n",getlocal("sh_activity_newyearseve_rule_8"..self.vStr,{acNewYearsEveVoApi:getReviveHour()}),"\n",getlocal("sh_activity_newyearseve_rule_7"..self.vStr,{1,specialReward.name}),"\n",getlocal("sh_activity_newyearseve_rule_6"..self.vStr,{10,reward.name}),"\n",getlocal("sh_activity_newyearseve_rule_5"..self.vStr,{1,reward.name}),"\n",getlocal("sh_activity_newyearseve_rule_4"..self.vStr),"\n",getlocal("sh_activity_newyearseve_rule_3"..self.vStr),"\n",getlocal("sh_activity_newyearseve_rule_2"..self.vStr),"\n",getlocal("sh_activity_newyearseve_rule_1")}
    else
        self.btnLab0=getlocal("city_info_attack")
        self.btnLab1=""
        self.btnLab2=""
        self.btnLab3=""
        self.shenheLb=""
        
        self.tabStr = {serverRewardStr,"\n",getlocal("activity_newyearseve_rank_desc5"),"\n",getlocal("activity_newyearseve_rule_10"..self.vStr),"\n",getlocal("activity_newyearseve_rule_9"..self.vStr),"\n",getlocal("activity_newyearseve_rule_8"..self.vStr,{acNewYearsEveVoApi:getReviveHour()}),"\n",getlocal("activity_newyearseve_rule_7"..self.vStr),"\n",getlocal("activity_newyearseve_rule_6"..self.vStr),"\n",getlocal("activity_newyearseve_rule_5"..self.vStr),"\n",getlocal("activity_newyearseve_rule_4"..self.vStr),"\n",getlocal("activity_newyearseve_rule_3"..self.vStr),"\n",getlocal("activity_newyearseve_rule_2"..self.vStr),"\n",getlocal("activity_newyearseve_rule_1")}
    end
end

function acNewYearsEveDialogTab1:updataShenHe()
    if base.harmonyversion==1 then
        -- self.crackerBtn:setEnabled(false)
        -- self.crackerMultiBtn:setEnabled(false)
        -- self.saluteAttackBtn:setEnabled(false)
        self.menuDesc1:setVisible(true)
        self.menuDesc2:setVisible(true)
        self.menuDesc3:setVisible(true)
    else
        -- self.crackerBtn:setEnabled(true)
        -- self.crackerMultiBtn:setEnabled(true)
        -- self.saluteAttackBtn:setEnabled(true)
        self.menuDesc1:setVisible(false)
        self.menuDesc2:setVisible(false)
        self.menuDesc3:setVisible(false)
    end
end


function acNewYearsEveDialogTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self.bestDamageLabel = nil --最高伤害标签
    self.attackNumLabel = nil--剩余攻击次数标签
    self.attackBtn = nil--带部队打击的按钮
    self.crackerBtn = nil--爆竹打击按钮
    self.crackerMultiBtn = nil--爆竹连击按钮
    self.saluteAttackBtn = nil--礼炮打击按钮
    self.saluteAttackNumLabel = nil --礼炮打击剩余的攻击次数标签
    self.tankHpProcessSprite = nil --坦克当前血量的进度标签
    self.progressHpSprite = nil--坦克血量进度条前景色
    self.hpIndexSprite = nil --当前坦克夕血量的第几管血的标签
    self.reviveTimeLabel = nil --复活时间的标签
    self.stateCfg = nil
    self.tankHp = 0
    self.oldAttackTime = 0
    self.processBg = nil
    self.destoryPaotou={}
    self.bossState = nil
    self.reviveTime = nil
    self.tankSprite = nil
    self.reviveAnim = nil
    self.attackNumPrompt=nil
    self.bestDamagePrompt=nil
    self.bestDamageNode=nil
    self.crackerStartY = {300,370}
    self.crackerEndPos = {200,440,400,800}
    self.forbidLayer = nil
    self.rewardDialog = nil
    self.requestCount = 0
    self.acEndStr = nil
    self.moveBgStarStr = nil
    self.needRefresh = false
    eventDispatcher:removeEventListener("newyeareva.damageChanged",self.damageChangedListener)
    self.damageChangedListener = nil
end
