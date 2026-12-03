--抽零件的面板
planeOverLoadGetDialog=commonDialog:new()

function planeOverLoadGetDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.lastGetType = nil--上一次抽取的消费方式
    nc.lastGetIndex= nil--上一次抽取的index

    nc.rewardLayer = nil --获取面板
    nc.costLbTb={}
    nc.showFlag=false
    nc.freeIconTb={}
    nc.freeBtnTb={}
    nc.freeTipSpTb={}
    nc.lotteryBgH = 400
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acWqyf2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
	return nc
end

function planeOverLoadGetDialog:initTableView()
	self.panelLineBg:setVisible(false)
    self:initBg()
    self:initR5Get()
    self:initGemGet()
end

function planeOverLoadGetDialog:initBg()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local actionBg=CCSprite:create("public/plane/planeOLlotteryBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    actionBg:setAnchorPoint(ccp(0.5,1))
    self.bgScaleY = G_is5x(1.6,1.3) 
    actionBg:setScaleY(self.bgScaleY)
    actionBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
    self.bgLayer:addChild(actionBg)
    self.actionBg=actionBg

    local bottomBg=LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_bottomBg.png",CCRect(0,55,640,5),function()end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.lotteryBgH))
    bottomBg:setAnchorPoint(ccp(0,0))
    bottomBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(bottomBg)

    self.lotteryBgH = actionBg:getPositionY() - actionBg:getContentSize().height*self.bgScaleY
    local ssy=self.lotteryBgH+50
    G_addHistoryBtn(10,self.bgLayer,self.layerNum,G_VisibleSizeWidth-40,ssy)
    G_addRateBtn(self.bgLayer,"planeOL",self.layerNum,G_VisibleSizeWidth-170,ssy)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward("planeOL",true)
            rewardData = FormatItem(rewardData)
            rewardData = rewardData[1]
            local str1 = getlocal("sh_planeOL_get_info_1",{rewardData.name})
            local str2 = getlocal("sh_planeOL_get_info_2")
            local str3 = getlocal("sh_planeOL_get_info_3")
            tabStr = {str1,str2,str3}
        else
            for i=1,2 do
                table.insert(tabStr,getlocal("plane2_lottery_info"..i))
            end
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(G_VisibleSizeWidth-35,G_VisibleSizeHeight-120)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn)

    local function showAWInfo(hd,fn,idx)

    end
    local awSpY = actionBg:getPositionY()-actionBg:getContentSize().height * self.bgScaleY * 0.5
    local awSp = LuaCCSprite:createWithSpriteFrameName("alienArms_lotteryBox.png",showAWInfo)
    awSp:setAnchorPoint(ccp(0.5,0.5))
    awSp:setPosition(G_VisibleSizeWidth/2,awSpY)
    awSp:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(awSp,2)
    
    local mvTo6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSpY+60))
    local mvBack6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSpY))
    local seq6=CCSequence:createWithTwoActions(mvTo6,mvBack6)
    awSp:runAction(CCRepeatForever:create(seq6))

    self.awSp=awSp

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-8)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,8)
    self.touchDialogBg=touchDialogBg

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("planeOL",true)
        rewardData = FormatItem(rewardData)
        rewardData = rewardData[1]
        local shenHedescLb=GetTTFLabel(getlocal("sh_planeOL_get_shenHeDesc",{rewardData.name}),G_t5)
        shenHedescLb:setAnchorPoint(ccp(0.5,1))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,self.lotteryBgH-25))
        self.bgLayer:addChild(shenHedescLb)
    end
end

--水晶消耗
function planeOverLoadGetDialog:initR5Get()
    local bgWidth=(G_VisibleSizeWidth-70)/2
    local costOne = planeOverLoadVoApi:getPartCost(2,1)-- 获取当前使用稀土抽取1次的消耗
    local function getOneByMoney()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(2,1) 
    end
    local btnStr=getlocal("superEquip_getBtnLb",{planeOverLoadVoApi:getLotteryCfgNum(2,1)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeOL__getBtn",{planeOverLoadVoApi:getLotteryCfgNum(2,1)})
    end
    local freeBtnItemxitu=GetButtonItem6("newUI_btn7.png",getOneByMoney,costOne>0 and btnStr or getlocal("daily_lotto_tip_2"),G_t5,6)
    local oneBtn=CCMenu:createWithItem(freeBtnItemxitu)
    oneBtn:setPosition(ccp(30+bgWidth/2,self.lotteryBgH/2+75))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(oneBtn)

    local freexituTipSp=G_createTipSp(freeBtnItemxitu)
    if costOne==0 then
        freexituTipSp:setVisible(true)
    end

    local freeIconxitu=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
    freeIconxitu:setAnchorPoint(ccp(0,0.5))
    freeBtnItemxitu:addChild(freeIconxitu,2)

    local freeCostxitu=GetTTFLabel(FormatNumber(costOne),G_t5)
    freeCostxitu:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGold()<costOne then
        freeCostxitu:setColor(G_ColorRed)
    else
        freeCostxitu:setColor(G_ColorYellowPro)
    end
    freeBtnItemxitu:addChild(freeCostxitu)
    local width1=freeIconxitu:getContentSize().width+freeCostxitu:getContentSize().width
    freeIconxitu:setPosition(ccp(freeBtnItemxitu:getContentSize().width/2-width1/2,freeBtnItemxitu:getContentSize().height+freeIconxitu:getContentSize().height/2))
    freeCostxitu:setPosition(ccp(freeIconxitu:getPositionX() + freeIconxitu:getContentSize().width,freeIconxitu:getPositionY()))
    
    local function getManyByMoney()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(2,2)
    end
    btnStr=getlocal("superEquip_getBtnLb",{planeOverLoadVoApi:getLotteryCfgNum(2,2)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeOL__getBtn",{planeOverLoadVoApi:getLotteryCfgNum(2,2)})
    end
    local manyItem=GetButtonItem6("newUI_btn7.png",getManyByMoney,btnStr,G_t5)
    local manyBtn=CCMenu:createWithItem(manyItem)
    manyBtn:setPosition(ccp(30+bgWidth/2,self.lotteryBgH/2-75))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(manyBtn)
    
    local iconGold2=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
    iconGold2:setAnchorPoint(ccp(0,0.5))
    manyItem:addChild(iconGold2)
    
    local costMany=planeOverLoadVoApi:getPartCost(2,2)-- 获取当前使用稀土抽取多次的消耗
    local costLbMany=GetTTFLabel(FormatNumber(costMany),G_t5)
    costLbMany:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGold() < costMany then
        costLbMany:setColor(G_ColorRed)
    else
        costLbMany:setColor(G_ColorYellowPro)
    end
    manyItem:addChild(costLbMany)
    local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
    iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
    costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
    
    self.costLbTb[2]={freeCostxitu,costLbMany}
    self.freeIconTb[2]={freeIconxitu,iconGold2}
    self.freeBtnTb[2]={freeBtnItemxitu,manyItem}
    self.freeTipSpTb[2]=freexituTipSp
end

--金币消耗
function planeOverLoadGetDialog:initGemGet()
    local bgWidth=(G_VisibleSizeWidth-70)/2
    local costOne=planeOverLoadVoApi:getPartCost(1,1)---- 获取当前使用钻石抽取1次的消耗
    local function getOneByGem()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(1,1)
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==109)then
            otherGuideMgr:toNextStep(110)
        end
    end
    
    local btnStr=getlocal("superEquip_getBtnLb",{planeOverLoadVoApi:getLotteryCfgNum(1,1)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeOL__getBtn",{planeOverLoadVoApi:getLotteryCfgNum(1,1)})
    end
    local freeBtnItem=GetButtonItem6("newUI_btn8.png",getOneByGem,costOne>0  and btnStr or getlocal("daily_lotto_tip_2"),G_t5,6)
    local oneBtn=CCMenu:createWithItem(freeBtnItem)
    oneBtn:setPosition(ccp(40+bgWidth+bgWidth/2,self.lotteryBgH/2+75))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(oneBtn)

    local freegoldTipSp=G_createTipSp(freeBtnItem)
    if costOne==0 then
        freegoldTipSp:setVisible(true)
    end

    local freeIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    freeIcon:setAnchorPoint(ccp(0,0.5))
    freeBtnItem:addChild(freeIcon)
    
    
    local freeCost=GetTTFLabel(tostring(costOne),G_t5)
    freeCost:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGems() < costOne then
        freeCost:setColor(G_ColorRed)
    else
        freeCost:setColor(G_ColorYellowPro)
    end
    freeBtnItem:addChild(freeCost)
    local width1=freeIcon:getContentSize().width+freeCost:getContentSize().width
    freeIcon:setPosition(ccp(freeBtnItem:getContentSize().width/2-width1/2,freeBtnItem:getContentSize().height+freeIcon:getContentSize().height/2))
    freeCost:setPosition(ccp(freeIcon:getPositionX() + freeIcon:getContentSize().width,freeIcon:getPositionY()))

    local function getManyByGem()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(1,2)
    end
    btnStr=getlocal("superEquip_getBtnLb",{planeOverLoadVoApi:getLotteryCfgNum(1,2)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeOL__getBtn",{planeOverLoadVoApi:getLotteryCfgNum(1,2)})
    end
    local manyItem=GetButtonItem6("newUI_btn8.png",getManyByGem,btnStr,G_t5)
    local manyBtn=CCMenu:createWithItem(manyItem)
    manyBtn:setPosition(ccp(40+bgWidth+bgWidth/2,self.lotteryBgH/2-75))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(manyBtn)
    if(costOne==0)then
        local btnLb=tolua.cast(freeBtnItem:getChildByTag(6),"CCLabelTTF")
        btnLb:setColor(G_ColorYellowPro)
        freeIcon:setVisible(false)
        freeCost:setVisible(false)

        manyItem:setEnabled(false)
    else
        manyItem:setEnabled(true)
    end

    local iconGold2=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold2:setAnchorPoint(ccp(0,0.5))
    manyItem:addChild(iconGold2)
    
    local costMany = planeOverLoadVoApi:getPartCost(1,2)---- 获取当前使用钻石抽取多次的消耗
    local costLbMany=GetTTFLabel(tostring(costMany),G_t5)
    costLbMany:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGems() < costMany then
        costLbMany:setColor(G_ColorRed)
    else
        costLbMany:setColor(G_ColorYellowPro)
    end
    manyItem:addChild(costLbMany)
    local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
    iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
    costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
    
    self.costLbTb[1]={freeCost,costLbMany}
    self.freeIconTb[1]={freeIcon,iconGold2}
    self.freeBtnTb[1]={freeBtnItem,manyItem}
    self.freeTipSpTb[1]=freegoldTipSp
end

--玩家点击按钮后，往后台发送请求
function planeOverLoadGetDialog:btnClickToGet(costType,numIndex)
    self:disposeRewardLayer()
    local cost =  planeOverLoadVoApi:getPartCost(costType,numIndex) -- 获取当前使用金币/水晶抽取1次/多次的消耗
    if cost>0 then
        if costType==1 and playerVoApi:getGems() < cost then
            local function onGotoRecharge()
                G_closeAllCommonDialog()
            end
            GemsNotEnoughDialog(nil,nil,cost - playerVoApi:getGems(),self.layerNum+2,cost,onGotoRecharge)
            do return end
        elseif costType==2 and playerVoApi:getGold() < cost then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9101"),nil,self.layerNum+1) 
            do return end
        end
    end
    self.lastGetType = costType
    self.lastGetIndex = numIndex

    local function lotteryCallBack(rewardTb)
        self:playEffect_hand(rewardTb,self.layerNum+1,costType,numIndex)
        self:update()--刷新面板
    end
    local param,action = planeOverLoadVoApi:getLotteryNum(costType,numIndex)
    planeOverLoadVoApi:lotteryPart(costType,action,cost,lotteryCallBack)
end

function planeOverLoadGetDialog:playEffect_hand(item,layerNum,costType,numIndex)
    if self==nil or self.bgLayer==nil then
        do return end
    end
    if self.touchDialogBg then
        self.touchDialogBg:setPosition(ccp(0,0))
    end

    local effectSp1=CCSprite:createWithSpriteFrameName("dianjiss_0.png")
    local dustArr1=CCArray:create()
    for k1=0,11 do
        local nameStr1="dianjiss_"..k1..".png"
        local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr1)
        dustArr1:addObject(frame1)
    end
    local animation1=CCAnimation:createWithSpriteFrames(dustArr1)
    animation1:setDelayPerUnit(0.1)
    
    local function removeEffectSp( ... )
        if effectSp1 then
            effectSp1:stopAllActions()
            effectSp1:removeFromParentAndCleanup(true)
            effectSp1 = nil
        end
        if self and self.touchDialogBg then
            self.touchDialogBg:setPosition(ccp(9999,0))
        end
        self:showRewardLayer(item,layerNum,numIndex,costType)
    end
    local acArr = CCArray:create()
    acArr:addObject(CCAnimate:create(animation1))
    acArr:addObject(CCCallFuncN:create(removeEffectSp))
    effectSp1:setScale(2)
    effectSp1:runAction(CCSequence:create(acArr))
    effectSp1:setAnchorPoint(ccp(0.5,0))
    effectSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,self.awSp:getPositionY()-150*self.bgScaleY))
    self.bgLayer:addChild(effectSp1,10)
end

function planeOverLoadGetDialog:showRewardLayer(item,layerNum,numIndex,costType,cost)
    if self.rewardLayer then
        do return end
    end
    self.rewardParticleTb={}
    local rewardSpTb = {}
    local colorTb = {}
    local particleFlagTb = {}--是否添加过特效
    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,color,order)
        if parent and color > 1 then
            local colorMap = {"white","green","blue","purple","yellow"}
            local particleName="public/superEquip/superEquipGet"..colorMap[color]..".plist"
            local starParticleS=CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.rewardParticleTb,starParticleS)
        end
    end

    local function touchHandler()
        if self.showFlag==true then
            if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==110)then
                otherGuideMgr:toNextStep(111)
            end
            self:disposeRewardLayer() 
        else
            if rewardSpTb then
                for k,v in pairs(rewardSpTb) do
                    if v then
                        v:stopAllActions()
                        v:setScale(1)
                        if particleFlagTb[k] and particleFlagTb[k] == 1 then
                            showBgParticle(self.rewardLayer,ccp(v:getPosition()),colorTb[k],10+k)
                        end
                    end
                end
                rewardSpTb = nil
                self.showFlag = true 
            end
        end
    end
    self.rewardLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,2,2),touchHandler)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5,0))
    self.rewardLayer:setOpacity(180)
    self.rewardLayer:setPosition(G_VisibleSizeWidth/2,0)
    self.rewardLayer:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.rewardLayer,21)
    

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("planeOL",true)
        rewardData = FormatItem(rewardData)
        rewardData = rewardData[1]
        local numCfg = planeOverLoadVoApi:getLotteryCfgNum(costType,numIndex)
        local shenHedescLb=GetTTFLabelWrap(getlocal("sh_planeOL_get_tips",{numCfg,rewardData.name}),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-120))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.rewardLayer:addChild(shenHedescLb)
    end

    local function showEnd()
        self.showFlag=true
        if rewardSpTb then
            for k,v in pairs(rewardSpTb) do
                if v then
                    v:stopAllActions()
                end
            end
            rewardSpTb = nil
        end
    end
    local itemLen = SizeOfTable(item)
    local posX,posY
    local spaceW = (G_VisibleSizeWidth - 40)/3
    local spaceH = 180

    local index = 1
    local hangIndex = 1
    local lieIndex = 1
    local color=1
    local reward
    for k,v in pairs(item) do
        reward = FormatItem(v)[1]
        local mIcon=G_getItemIcon(reward,100,true,layerNum)
        color=1
        local olType=string.sub(reward.key,1,1)
        if olType == "c" then--零件
            color = planeOverLoadVoApi:getPartColorById(reward.key)
        elseif olType == "f" then--零件碎片
            color = planeOverLoadVoApi:getPartFColorById(reward.key)
        elseif olType == "g" then--过载装置
            local cfgId=Split(reward.key,"_")[1]
            if cfgId then
                color = planeOverLoadVoApi:getDeviceColorById(cfgId)
            end
        end
        -- 道具名字名称
        local skillNameLb=GetTTFLabelWrap(reward.name,G_getLS(20,16),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        skillNameLb:setAnchorPoint(ccp(0.5,1))
        skillNameLb:setPosition(ccp(mIcon:getContentSize().width/2,-5))
        mIcon:addChild(skillNameLb)
        skillNameLb:setColor(planeOverLoadVoApi:getNameColorByIndex(color))

        local numLb = GetTTFLabel("x"..reward.num,G_getLS(20,16))
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(mIcon:getContentSize().width-8,8)
        mIcon:addChild(numLb)

        colorTb[index]=color
        rewardSpTb[index] = mIcon
        particleFlagTb[index] = 1
        mIcon:setTag(index)
        mIcon:setScale(0)
        if itemLen == 1 then
            posX = G_VisibleSizeWidth * 0.5
            posY = G_VisibleSizeHeight * 0.5
        else
            posX = 20+(lieIndex-1)*spaceW + spaceW * 0.5
            posY = G_VisibleSizeHeight - 240 - spaceH*(hangIndex-1)
            if index==10 then
                posX = G_VisibleSizeWidth * 0.5
            end
        end
        mIcon:setPosition(posX,posY)
        self.rewardLayer:addChild(mIcon,20+index)
        local ccScaleTo1 = CCScaleTo:create(0.2,1.2)
        local ccScaleTo2 = CCScaleTo:create(0.2,1)
        local callFunc3=CCCallFuncN:create(showEnd)
        local function addParticle(icon)
            local tag = icon:getTag()
            showBgParticle(self.rewardLayer,ccp(icon:getPosition()),colorTb[tag],10+tag)
            particleFlagTb[tag] = 0
        end
        local callFunParticle = CCCallFuncN:create(addParticle)
        local iconAcArr=CCArray:create()
        iconAcArr:addObject(CCDelayTime:create((index-1)*0.7))
        iconAcArr:addObject(ccScaleTo1)
        iconAcArr:addObject(ccScaleTo2)
        iconAcArr:addObject(callFunParticle)
        index = index + 1
        lieIndex = lieIndex + 1
        if lieIndex > 3 then
            lieIndex = 1
            hangIndex = hangIndex + 1
        end
        if index>itemLen then
            iconAcArr:addObject(callFunc3)
        end  
        local seq=CCSequence:create(iconAcArr)
        mIcon:runAction(seq)
    end
end

function planeOverLoadGetDialog:tick()
    if(base.serverTime==G_getWeeTs(base.serverTime))then
        self:update()
    end
end

--抽取一次后刷新显示
function planeOverLoadGetDialog:update()
    for index=1,2 do
        local freeIcon=self.freeIconTb[index][1]
        local oneBtn=self.freeBtnTb[index][1]
        local manyBtn=self.freeBtnTb[index][2]
        local lbTb=self.costLbTb[index]
        local freeTipSp=tolua.cast(self.freeTipSpTb[index],"CCSprite")
        for i=1,2 do
            local own=0
	    	if index==1 then
	    		own=playerVoApi:getGems()
	    	else
	    		own=playerVoApi:getGold()
	    	end
            local lotteryBtn=self.freeBtnTb[index][i]
            local costIcon=self.freeIconTb[index][i]
            local lb=tolua.cast(lbTb[i],"CCLabelTTF")
            if(lb)then
                local cost=planeOverLoadVoApi:getPartCost(index,i)-- 获取当前使用稀土/钻石第i次抽取的消耗
                if index==2 then
                    lb:setString(tostring(FormatNumber(cost)))
                else
                    lb:setString(tostring(cost))
                end
                if own<cost then
                    lb:setColor(G_ColorRed)
                else
                    lb:setColor(G_ColorYellowPro)
                end
                if index==1 and i==1 then
                    local btnLb=tolua.cast(oneBtn:getChildByTag(6),"CCLabelTTF")    
                    if cost==0 then
                        if btnLb then
                            btnLb:setString(getlocal("daily_lotto_tip_2"))
                            btnLb:setColor(G_ColorYellowPro)
                        end
                        freeIcon:setVisible(false)
                        lb:setVisible(false)
                        manyBtn:setEnabled(false)
                        if freeTipSp then
                            freeTipSp:setVisible(true)
                        end
                    else
                        if btnLb then
                            local btnStr=getlocal("superEquip_getBtnLb",{planeOverLoadVoApi:getLotteryCfgNum(index,i)})
                            if base.harmonyversion==1 then
                                btnStr=getlocal("sh_planeOL__getBtn",{planeOverLoadVoApi:getLotteryCfgNum(index,i)})
                            end
                            btnLb:setString(btnStr)
                            btnLb:setColor(G_ColorWhite)
                        end
                        lb:setString(tostring(cost))
                        freeIcon:setVisible(true)
                        lb:setVisible(true)
                        manyBtn:setEnabled(true)
                        if freeTipSp then
                            freeTipSp:setVisible(false)
                        end
                    end
                else
                    local btnLb=tolua.cast(lotteryBtn:getChildByTag(6),"CCLabelTTF")
                    if btnLb then
                        local btnStr=getlocal("superEquip_getBtnLb",{planeOverLoadVoApi:getLotteryCfgNum(index,i)})
                        if base.harmonyversion==1 then
                            btnStr=getlocal("sh_planeOL__getBtn",{planeOverLoadVoApi:getLotteryCfgNum(index,i)})
                        end
                        btnLb:setString(btnStr)
                        btnLb:setColor(G_ColorWhite)
                    end
                    local width=costIcon:getContentSize().width+lb:getContentSize().width
                    costIcon:setPositionX(lotteryBtn:getContentSize().width/2-width/2)
                    lb:setPositionX(costIcon:getPositionX()+costIcon:getContentSize().width)
                end     
            end
        end
    end
end

function planeOverLoadGetDialog:disposeRewardLayer()
    if self.rewardParticleTb then
        for k,v in pairs(self.rewardParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.rewardParticleTb=nil
    end
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer=nil
    end
    self.showFlag=false
end

function planeOverLoadGetDialog:dispose()
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==111)then
        otherGuideMgr:toNextStep(112)
    end
    spriteController:removePlist("public/acWqyf2.plist")
    spriteController:removeTexture("public/acWqyf2.png")

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:removeTexture("public/plane/planeOLlotteryBg.jpg")
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")

    self:disposeRewardLayer()
    self.lastGetType = nil--上一次抽取的消费方式
    self.lastGetIndex= nil--上一次抽取的index
    self.costLbTb=nil
    self.showFlag=nil
    self.freeIconTb=nil
    self.freeBtnTb=nil
    self.freeTipSpTb=nil
    self.lotteryBgH = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
