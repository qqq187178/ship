acSuperEquipLimitTab1=commonDialog:new()

function acSuperEquipLimitTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acSuperEquipLimitTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initShenHe()
    self.isUpdata = false
    self.maskSpList = {}
    self:initView()
    return self.bgLayer
end

function acSuperEquipLimitTab1:initView()
    self.redPoint1=G_addSp(self.bgLayer, ccp(G_SW/2-10,G_SH-100), "newNumBg.png",{childNum=5})
    self.redPoint2=G_addSp(self.bgLayer, ccp(G_SW/2+70,G_VisibleSizeHeight-798), "newNumBg.png",{childNum=5})
    self.isToday=acSuperEquipLimitVoApi:isToday()
    local function touchReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
        local award = FormatItem(acSuperEquipLimitVoApi:getAwardShow(),nil, true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),award)
    end

    local sh = 520
    if G_isIphone5()==false and G_isIphoneX() == false then
        sh=480
    end
    -- local awardBtn=GetButtonItem("olympic_worldBtnadd.png","olympic_worldBtnadd.png","olympic_worldBtnadd.png",touchReward,nil,getlocal("BossBattle_lookReward"),25,11)
    --奖励预览
    local awardBtn=GetButtonItem("acSuperEquipLimit_preview.png","acSuperEquipLimit_preview.png","acSuperEquipLimit_preview.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(0,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(G_VisibleSizeWidth-80,G_VisibleSizeHeight-420))
    self.bgLayer:addChild(awardMenu)

    -- local lastLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),25)
    -- lastLb:setAnchorPoint(ccp(0.5,0))
    -- lastLb:setPosition(ccp(awardMenu:getPositionX(),awardMenu:getPositionY()-20))
    -- self.bgLayer:addChild(lastLb)

    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 判断是不是免费
        local freeFlag=acSuperEquipLimitVoApi:isFree()
        self:clkHandler(1,freeFlag)
    end
    local function onceTrainHandlerConfirm()
        if acSuperEquipLimitVoApi:isFree() == true then
            onceTrainHandler()
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onceTrainHandler,getlocal("dialog_title_prompt"),getlocal("acSuperEquipLimit_tip1",{acSuperEquipLimitVoApi:getCostOne()}),nil,self.layerNum+2)
        end
    end
    local oneTrainBtn=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",onceTrainHandlerConfirm,nil,self.btnLab1,22,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth/2-150,45))
    self.bgLayer:addChild(oneTrainMenu)
    self.oneTrainBtn=oneTrainBtn

    self.freeBtn = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth/2-150,45), "newUI_btn3.png", {anchorCcp=ccp(0.5,0)})
    G_addLb(self.freeBtn, getCenterPoint(self.freeBtn), getlocal("daily_lotto_tip_2"), 25, {anchorCcp=ccp(0.5,0.5)})

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCost=acSuperEquipLimitVoApi:getCostOne()
    local oneCostLb=GetTTFLabel(tostring(oneCost),25)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width/2,oneTrainBtn:getContentSize().height))

    local function tenTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:clkHandler(10,false)
    end
    local function tenTrainHandlerConfirm()
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tenTrainHandler,getlocal("dialog_title_prompt"),getlocal("acSuperEquipLimit_tip1",{acSuperEquipLimitVoApi:getCostTen()}),nil,self.layerNum+2)
    end
    local tenTrainBtn=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",tenTrainHandlerConfirm,nil,self.btnLab2,22,11)
    tenTrainBtn:setAnchorPoint(ccp(0.5,0))
    local tenTrainMenu=CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth/2+150,45))
    self.bgLayer:addChild(tenTrainMenu)
    self.tenTrainBtn=tenTrainBtn

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCost=acSuperEquipLimitVoApi:getCostTen()
    local tenCostLb=GetTTFLabel(tostring(tenCost),25)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))

    -- local freeFlag=acSuperEquipLimitVoApi:isFree()
    -- if freeFlag==true then
    --     if self.oneTrainBtn and self.tenTrainBtn then
    --         tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
    --         if self.oneCostNode then
    --             self.oneCostNode:setVisible(false)
    --         end
    --         self.tenTrainBtn:setEnabled(false)
    --     end
    -- end

    self:initSuperEquip()
    self:addChoujiangjilu()
    self:updateUI()
end

function acSuperEquipLimitTab1:initSuperEquip()
    local sh = 520
    if G_isIphone5()==true or G_isIphoneX() == true then
        sh = 520
    end

    local function nilFun()
    end
    --bkg 装备背景框
    local bg = "acSuperEquipLimit_showEquip.png"
    print(acSuperEquipLimitVoApi:getVersion())
    if acSuperEquipLimitVoApi:getVersion() == 8 then
        bg = "acSuperEquipLimit_showEquip_v8.png"
    end

    local bkg = LuaCCSprite:createWithSpriteFrameName(bg,nilFun)
    bkg:setPosition(ccp(G_SW/2,G_VisibleSizeHeight-sh))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(bkg)
    self.superEquipBkg = bkg

    local equipId = acSuperEquipLimitVoApi:getTargetAward()
    local iconName = "superEquip_icon_"..equipId..".png"
    local equipIcon = LuaCCSprite:createWithSpriteFrameName(iconName,nilFun)
    equipIcon:setPosition(ccp(bkg:getPositionX(),bkg:getPositionY()+40))
    equipIcon:setAnchorPoint(ccp(0.5,0.5))
    equipIcon:setScale(260/equipIcon:getContentSize().width)
    self.bgLayer:addChild(equipIcon)

    local equipName1 = superEquipVoApi:getEquipName(equipId)
    local getLab21 = GetTTFLabel(equipName1,G_getLS(25,15))
    getLab21:setAnchorPoint(ccp(0.5,1))
    getLab21:setColor(G_ColorYellowPro)
    getLab21:setPosition(ccp(bkg:getPositionX(),bkg:getPositionY()-135))
    self.bgLayer:addChild(getLab21)

    local starNum = superEquipVoApi:getEquipCfgById(equipId).color
    for i=1,starNum do
        local starSize = 30 -- 星星大小
        local starSpace = 10 
        local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
        starSp:setScale(starSize/starSp:getContentSize().width)
        starSp:setPosition(ccp(68+i*(starSize+starSpace),80))
        bkg:addChild(starSp)
    end

    for i=1,9 do
        local mask = "acSuperEquipLimit_lock.png"
        if acSuperEquipLimitVoApi:getVersion() == 8 then
            mask = "acSuperEquipLimit_lock_v8.png"
        end
        
        local maskSp=CCSprite:createWithSpriteFrameName(mask)
        maskSp:setAnchorPoint(ccp(0,1))
        maskSp:setOpacity(200)
        local sx = bkg:getPositionX()+maskSp:getContentSize().width*((i-1)%3) - 168
        local sy = bkg:getPositionY()-maskSp:getContentSize().height*(math.floor((i-1)/3)) + 170
        maskSp:setPosition(ccp(sx,sy))
        self.bgLayer:addChild(maskSp)
        self.maskSpList[i] = maskSp
    end

    local function clkHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local canDraw = acSuperEquipLimitVoApi:canDraw_equip()
        if canDraw then
            self:drawEquip()
        else
            self:showEquip()
        end

    end
    local drawBtn=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",clkHandler,nil,getlocal("superEquipLimit_tab1_drawBtn"),25,11)
    drawBtn:setAnchorPoint(ccp(0.5,0))
    local drawMenu=CCMenu:createWithItem(drawBtn)
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    drawMenu:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-840))
    self.bgLayer:addChild(drawMenu)
    self.drawBtn=drawBtn

    local showBtn=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",clkHandler,nil,getlocal("superEquipLimit_tab1_showBtn"),25,11)
    showBtn:setAnchorPoint(ccp(0.5,0))
    local showMenu=CCMenu:createWithItem(showBtn)
    showMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    showMenu:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-840))
    self.bgLayer:addChild(showMenu)
    self.showBtn=showBtn

    local sh = 30
    if G_isIphone5()==true or G_isIphoneX() == true then
        sh = 80
    end

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 18
    elseif G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage()=="ru" then
        fontSize = 15
    end

    local getLab = GetTTFLabel(getlocal("superEquipLimit_tab1_getLab",{starNum}),fontSize)
    getLab:setAnchorPoint(ccp(0.5,1))
    getLab:setPosition(ccp(G_SW/2, G_SH-720))
    self.bgLayer:addChild(getLab)

    local equipName = superEquipVoApi:getEquipName(equipId)
    local getLab2 = GetTTFLabel(equipName,fontSize)
    getLab2:setAnchorPoint(ccp(0.5,1))
    getLab2:setColor(G_ColorYellowPro)
    getLab2:setPosition(ccp(getLab:getPositionX()+getLab:getContentSize().width/2-getLab2:getContentSize().width/2, getLab:getPositionY()))
    self.bgLayer:addChild(getLab2)
    getLab:setPosition(ccp(G_SW/2, G_SH-720))
    getLab2:setPosition(ccp(G_SW/2, getLab:getPositionY()-25))

    -- local getlb2 = getlocal("superEquipLimit_tab1_getLab",{starNum}) .. superEquipVoApi:getEquipName(equipId)
    -- G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH-720), getlb2, fontSize, G_SW-30, {anchorCcp=ccp(0.5,1),lbType="center"})


    -- if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
    --     getLab2:setPosition(ccp(50, getLab:getPositionY()-20))
    -- end
end

-- 添加抽奖记录
function acSuperEquipLimitTab1:addChoujiangjilu()
    local function callback()
        local function showNoRecord()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
        end
        local log = acSuperEquipLimitVoApi:getAwardHistory()
        if log==nil or log[1]==nil then
            showNoRecord()
            do return end
        end
        local record={}
        for k,v in pairs(log) do
            if v[1] and v[1].p then
                for m,n in pairs(v[1].p) do
                    if m=="sp_s1" then
                        v[1].p.p3331=n
                        v[1].p.sp_s1=nil
                    end
                end
            end
            reward=FormatItem(v[1])
            table.insert(record,{award=reward,desc=reward[1].name,time=v[2],colorTb={G_ColorYellowPro}})
        end
        -- local function sortFunc(a,b)
        --     if a and b and a.time and b.time then
        --         return tonumber(a.time)>tonumber(b.time)
        --     end
        -- end
        -- table.sort(record,sortFunc)
        local recordCount=SizeOfTable(record)
        if recordCount==0 then
            showNoRecord()
            do return end
        end
        local function confirmHandler()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
    end
    -- local logBackSprite = LuaCCScale9Sprite:createWithSpriteFrameName("hengBkg.png",CCRect(40, 40, 2, 2),callback)
    -- logBackSprite:setRotation(180)
    -- logBackSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 80))
    -- logBackSprite:setTouchPriority(-(self.layerNum-1)*20-1)
    -- logBackSprite:setAnchorPoint(ccp(0,0))
    -- logBackSprite:setPosition(ccp(30, 160))    
    -- self.bgLayer:addChild(logBackSprite)

    -- local eventStr = getlocal("activity_huoxianmingjiang_log_tip0")
    -- local color = G_ColorWhite
    -- self.recentLog = GetTTFLabelWrap(eventStr, 25, CCSizeMake(450,0), kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- self.recentLog:setColor(color)
    -- self.recentLog:setAnchorPoint(ccp(0.5,0.5))
    -- logBackSprite:addChild(self.recentLog)
    -- self.recentLog:setPosition(ccp(logBackSprite:getContentSize().width*0.5+20,logBackSprite:getContentSize().height*0.5))

    -- local logString = ""
    -- local color = G_ColorWhite
    -- self.recentLog2 = GetTTFLabelWrap(logString, 25, CCSizeMake(450,0), kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- self.recentLog2:setColor(color)
    -- self.recentLog2:setAnchorPoint(ccp(0.5,0.5))
    -- logBackSprite:addChild(self.recentLog2)
    -- self.recentLog2:setPosition(ccp(logBackSprite:getContentSize().width*0.5+20,logBackSprite:getContentSize().height*0.5))

    local heroInfoItem = GetButtonItem("acSuperEquipLimit_record.png","acSuperEquipLimit_record.png","acSuperEquipLimit_record.png",callback,11,nil,nil)
    -- heroInfoItem:setScale(0.8)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setAnchorPoint(ccp(0,0))
    heroMenu:setPosition(ccp(G_SW-80,G_SH-500))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)
end

function acSuperEquipLimitTab1:showEquip()
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
    local smallDialog=superEquipInfoDialog:new()
    local equipId = acSuperEquipLimitVoApi:getTargetAward()
    smallDialog:init(self.layerNum+ 1,equipId,4)
end

function acSuperEquipLimitTab1:drawEquip()
    local function callFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.limitsequip then
                acSuperEquipLimitVoApi:updata(sData.data.limitsequip)
            end
            local award = acSuperEquipLimitVoApi:getEquipAward()
            award={se2=award}
            local reward = FormatItem(award)[1]
            G_addPlayerAward(reward.type,reward.key,reward.id,reward.num)
            self:showAward({reward},true)
        end
    end
    socketHelper:limitsequip(2,0,"",callFun)
end

function acSuperEquipLimitTab1:startMaskEffect(maskSp)
    local pzFrameName="acSELimit_effect1.png"
    local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
    local pzArr=CCArray:create()
    for kk=1,11 do
        local nameStr="acSELimit_effect"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    local function callbackFun( ... )
        metalSp:removeFromParentAndCleanup(true)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    local compfunc = CCCallFunc:create(callbackFun)
    local sArr =CCArray:create()
    sArr:addObject(animate)
    sArr:addObject(compfunc)
    local seq = CCSequence:create(sArr)

    local sx=maskSp:getPositionX()+50
    local sy=maskSp:getPositionY()-50
    metalSp:setAnchorPoint(ccp(0.5,0.5))
    metalSp:setPosition(sx,sy)
    metalSp:runAction(seq)
    metalSp:setScaleX(0.8)
    metalSp:setScaleY(0.75)
    self.bgLayer:addChild(metalSp,11)

    local function endFun()
        maskSp:setOpacity(200)
        maskSp:setVisible(false)
    end

    maskSp:setVisible(true)
    local fadeIn=CCFadeIn:create(0.1)
    local fadeOut=CCFadeOut:create(0.1)
    local callFunc = CCCallFunc:create(endFun)
    local acArr2 = CCArray:create()
    acArr2:addObject(fadeOut)
    acArr2:addObject(fadeIn)
    acArr2:addObject(fadeOut)
    acArr2:addObject(fadeIn)
    acArr2:addObject(fadeOut)
    acArr2:addObject(fadeIn)
    acArr2:addObject(fadeOut)
    acArr2:addObject(callFunc)

    local seq2 = CCSequence:create(acArr2)
    maskSp:runAction(seq2)
end

function acSuperEquipLimitTab1:disposeRewardLayer()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
    self:clearChildLayer()
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)                   
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function acSuperEquipLimitTab1:clearChildLayer()
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
end

function acSuperEquipLimitTab1:showAward(item,isBigAward,isUnlock,bottomStr)
    if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
        self.bgLayer:addChild(self.rewardLayer,self.layerNum+1)

        local function callback()
         
        end
        local sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        sceneSp:setAnchorPoint(ccp(0,0))
        sceneSp:setPosition(ccp(0,0))
        sceneSp:setTouchPriority(-(self.layerNum-1)*20-5)
        self.rewardLayer:addChild(sceneSp)
        if G_isIphone5()==true or G_isIphoneX() == true then
            sceneSp:setScaleY(1.2)
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg=LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg",callback)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5,0.5))
        bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.rewardLayer:addChild(bigBg)
        local fadeTo = CCFadeTo:create(1.5, 100)
        local fadeBack = CCFadeTo:create(1.5, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        local seq = CCSequence:create(acArr)
        bigBg:setTouchPriority(-(self.layerNum-1)*20-6)
        bigBg:runAction(CCRepeatForever:create(seq))
        
        
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS)
    end
    self:clearChildLayer()
    self.childLayer = CCLayer:create()
    self.rewardLayer:addChild(self.childLayer)
    self.addParticleTb = {}

    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end

    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS,5)
            table.insert(self.addParticleTb,starParticleS)
        end
    end


    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,equipID,order)
        if parent then
            local equipCfg = superEquipVoApi:getEquipCfgById(equipID)
            local color = 1
            if equipCfg then
                color = equipCfg.color
            end
            local particleName = "public/superEquip/superEquipGetwhite.plist"
            if color == 2 then
                particleName = "public/superEquip/superEquipGetgreen.plist"
            elseif color == 3 then
                particleName = "public/superEquip/superEquipGetblue.plist"
            elseif color == 4 then
                particleName = "public/superEquip/superEquipGetpurple.plist"
            elseif color == 5 then
                particleName = "public/superEquip/superEquipGetyellow.plist"
            end
            local starParticleS = CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.addParticleTb,starParticleS)
        end
    end
    
    
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    

    local acArr=CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(self.rewardLayer:getContentSize().width/2 + 20,self.rewardLayer:getContentSize().height - 120)
        self.childLayer:addChild(titleBg)

        local gsize = 30
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 16
        end

        local lb=GetTTFLabel(getlocal("superEquipLimit_tab1_get_new_title",{item[1].name}),gsize)
        lb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(lb)

        if bottomStr and bottomStr~="" then
          local bottomLb = GetTTFLabel(bottomStr, 22)
          bottomLb:setColor(G_ColorEquipBlue)
          bottomLb:setAnchorPoint(ccp(0.5,0.5))
          bottomLb:setPosition(ccp(titleBg:getContentSize().width*0.5,-60))
          titleBg:addChild(bottomLb)
        end

        local function callback31()
            local function ok( ... )
                self:disposeRewardLayer()
                self.isUpdata=true
                self:updateUI()
            end

            local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",ok,nil,getlocal("coverFleetBack"),25)
            local okBtn=CCMenu:createWithItem(okItem)
            okBtn:setTouchPriority(-(self.layerNum-1)*20-8)
            okBtn:setAnchorPoint(ccp(0.5,0.5))
            okBtn:setPosition(ccp(G_VisibleSizeWidth/2,150))
            self.childLayer:addChild(okBtn,11)
        end
        local gsize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 20
        end

        local mIcon=G_getItemIcon(item[1],gsize,true,self.layerNum)
        if isBigAward==true then
            local iconId = item[1].key
            pic = "superEquip_icon_"..superEquipVoApi:getEquipIconId(iconId)..".png"
            mIcon=CCSprite:createWithSpriteFrameName(pic)

            local playerName = G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
            local activiTitle = getlocal("superEquipLimit_title")
            local equipName = superEquipVoApi:getEquipName(iconId)
            local shwoMessage = getlocal("superEquipLimit_tab1_chat",{playerName, activiTitle, equipName})
            chatVoApi:sendSystemMessage(shwoMessage)
        end
        if mIcon then
            mIcon:setScale(0)
            mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))

            local color = G_ColorWhite
            if item[1].type=="se2" then
                local equipCfg = superEquipVoApi:getEquipCfgById(item[1].key)
                local colorNum = equipCfg.color
                if colorNum == 1 then
                    color = G_ColorWhite
                elseif colorNum==2 then
                    color = G_ColorEquipGreen
                elseif colorNum==3 then
                    color = G_ColorEquipBlue
                elseif colorNum==4 then
                    color = G_ColorEquipPurple
                elseif colorNum==5 then
                    color = G_ColorEquipOrange
                end
            else

            end

            local lb=GetTTFLabel(item[1].name.."*"..item[1].num,30)
            lb:setAnchorPoint(ccp(0.5,0))
            lb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-80)
            lb:setColor(color)
            self.childLayer:addChild(lb)

            local fontS = 30
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontS = 22
            end
            if isUnlock==true then
                local lb2=GetTTFLabel(getlocal("superEquipLimit_tab1_unlock"),fontS)
                lb2:setAnchorPoint(ccp(0.5,0))
                lb2:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-130)
                lb2:setColor(G_ColorYellowPro)
                self.childLayer:addChild(lb2)
            end

            self.childLayer:addChild(mIcon,21)
            local ccMoveTo = CCMoveTo:create(0.2,CCPointMake(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+50))
            local ccScaleTo = CCScaleTo:create(0.2,1.2)
            local callFunc3=CCCallFuncN:create(callback31)
            local moveAndScaleArr=CCArray:create()
            moveAndScaleArr:addObject(ccMoveTo)
            moveAndScaleArr:addObject(ccScaleTo)
            local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
            local function addParticle(icon)
                local tag = icon:getTag()
                showLotteryStarParticle(icon)
                showBgParticle(self.childLayer,ccp(icon:getPosition()),item.key,10+tag)
            end
            local callFunParticle = CCCallFuncN:create(addParticle)
            local iconAcArr=CCArray:create()
            iconAcArr:addObject(moveAndScaleSpawn)
            iconAcArr:addObject(callFunParticle) 
            iconAcArr:addObject(callFunc3)
            local seq=CCSequence:create(iconAcArr)
            mIcon:runAction(seq)
        end
    end
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.5)
    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)

    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    -- acMingjiangpeiyangSmallDialog:showRewardItemDialog("TankInforPanel.png",CCSizeMake(550,450),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),award,false,self.layerNum+1,callFun)
end

function acSuperEquipLimitTab1:clkHandler(num,isFree)
    local myGem = 0
    if num==1 then
        myGem = acSuperEquipLimitVoApi:getCostOne()
    else
        myGem = acSuperEquipLimitVoApi:getCostTen()
    end
    if playerVoApi:getGems()<myGem and isFree==false then
        GemsNotEnoughDialog(nil,nil,myGem-playerVoApi:getGems(),self.layerNum+1,myGem)
        do return end
    end

    local function callFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if num==1 then
                if isFree==false then
                    local useGems = acSuperEquipLimitVoApi:getCostOne()
                    local diffGems = playerVoApi:getGems()-useGems
                    playerVoApi:setValue("gems",diffGems)
                end
            else
                local useGems = acSuperEquipLimitVoApi:getCostTen()
                local diffGems = playerVoApi:getGems()-useGems
                playerVoApi:setValue("gems",diffGems)
            end

            local showMaskNum = 0
            local maskTb1 = acSuperEquipLimitVoApi:getMaskPro(type)
            local maskTb2 = sData.data.limitsequip.se
            for i=1,9 do
                if maskTb1[i] and maskTb2[i] and maskTb1[i]==0 and maskTb2[i]==1 then
                    showMaskNum = showMaskNum + 1
                end
            end

            if sData.data and sData.data.limitsequip then
                acSuperEquipLimitVoApi:updata(sData.data.limitsequip)
            end

            -- sData.data.limitsequip={}
            --   sData.data.limitsequip.hReward={{p={p965=1}}}
            local bottomStr=""
              if base.harmonyversion==1 and sData.data.limitsequip and sData.data.limitsequip.hReward then
                  local rd=FormatItem(sData.data.limitsequip.hReward[1])[1]
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                  bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
              end

            local content = {}
            local msgContent = {}
            if sData.data and sData.data.reward then
                local awardData=sData.data.reward
                for k,v in pairs(awardData) do
                    if v.p and v.p.sp_s1 then
                        --G_dayin(v)
                        v.p={p3331=v.p.sp_s1}
                        --G_dayin(v)
                    end

                    local award = FormatItem(v)[1]
                    local descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
                    table.insert(msgContent,{descStr,G_ColorWhite})
                    table.insert(content,{award=award,point=0,index=award.index})
                    if award.key == "p3331" then
                    else
                        G_addPlayerAward(award.type,award.key,award.id,award.num)
                    end
                end
            end
            if num==1 then
                local reward={content[1].award}
                self:showAward(reward,nil,showMaskNum>0,bottomStr)
            else
                local function sureFun()
                    self.isUpdata=true
                    self:updateUI()
                end

                for k=1,showMaskNum do
                    local showStr1=getlocal("superEquipLimit_tab1_unlock")
                    local award1={pic="LockIconCheckPoint.png",type="",name="",desc=""}
                    local index = math.random(k*2,k*3)
                    table.insert(msgContent, index, {showStr1,G_ColorYellowPro,1})
                    table.insert(content, index, {award=award1,point=0,index=0})
                end
                -- smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,sureFun,true,true,nil,nil,nil,msgContent)
                smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,sureFun,true,true,nil,true,nil,msgContent,nil,nil,nil,nil,nil,true,bottomStr)  
            end
        end
    end
    socketHelper:limitsequip(1,num,"",callFun)
end

function acSuperEquipLimitTab1:updateUI()
    if self.parent.bkg then
        self.parent.bkg:setVisible(true)
    end
    local log = acSuperEquipLimitVoApi:getAwardHistory()
    if log~=nil and log[1]~=nil then
        -- self.recentLog2:setVisible(true)
        -- self.recentLog:setVisible(false)
        local name = ""
        local num = 1
        if log[1] and log[1][1] and log[1][2] then
            reward=FormatItem(log[1][1])[1]
            name = reward.name
            num = reward.num
        end
        local logStr = getlocal("superEquipLimit_tab1_history_lab",{name,num})
        -- self.recentLog2:setString(logStr)
    else
        -- self.recentLog2:setVisible(false)
        -- self.recentLog:setVisible(true)
    end

    if self.oneTrainBtn and self.tenTrainBtn then
        self.oneTrainBtn:setEnabled(true)
        self.tenTrainBtn:setEnabled(true)

        local canDraw = acSuperEquipLimitVoApi:canDraw_equip()
        if canDraw then
            self.redPoint1:setVisible(true)
            self.redPoint2:setVisible(true)
            self.drawBtn:setVisible(true)
            self.showBtn:setVisible(false)
            self.oneTrainBtn:setEnabled(false)
            self.tenTrainBtn:setEnabled(false)
            -- G_addRectFlicker(self.drawBtn,2.2,0.8)
        else
            self.redPoint1:setVisible(false)
            self.redPoint2:setVisible(false)
            self.drawBtn:setVisible(false)
            self.showBtn:setVisible(true)
            -- self.oneTrainBtn:setEnabled(true)
            -- self.tenTrainBtn:setEnabled(true)
            -- G_removeFlicker(self.drawBtn)
        end

        local freeFlag=acSuperEquipLimitVoApi:isFree()
        if freeFlag==true then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        else
            self.freeBtn:setVisible(false)
            self.oneCostNode:setVisible(true)
            -- self.tenTrainBtn:setEnabled(true)
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
        end
    end

    local stb = acSuperEquipLimitVoApi:getMaskPro()
    for k,v in pairs(self.maskSpList) do
        if stb[k]==0 then
            self.maskSpList[k]:setVisible(true)
        else
            local isV = self.maskSpList[k]:isVisible()
            self.maskSpList[k]:setVisible(false)
            if isV and self.isUpdata==true then 
                self:startMaskEffect(self.maskSpList[k])
            end
        end
    end
    self.isUpdata=false
end

function acSuperEquipLimitTab1:initShenHe()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acSuperEquipLimitVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_superEqLi_shenHeDesc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,10))
        self.bgLayer:addChild(shenHedescLb)
        
    else
        self.btnLab1=getlocal("superEquipLimit_tab1_btn_lab1")
        self.btnLab2=getlocal("superEquipLimit_tab1_btn_lab2")
        self.shenheLb=""
       
    end
end

function acSuperEquipLimitTab1:tick()
    if  acSuperEquipLimitVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if self.isToday~=nil then
        -- print(acSuperEquipLimitVoApi:isToday())
        if self.isToday~=acSuperEquipLimitVoApi:isToday() then
            -- print("0点刷新")
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.limitsequip then
                    acSuperEquipLimitVoApi:updata(sData.data.limitsequip)
                    self:updateUI()
                    self.isToday=acSuperEquipLimitVoApi:isToday()
                end
            end
            socketHelper:limitsequip(0,1,1,realSwitchSubTab)
        end
    end
end

function acSuperEquipLimitTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
