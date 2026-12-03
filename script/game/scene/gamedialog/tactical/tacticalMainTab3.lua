--战术组件主面板第三个页签“资源获取”，逻辑参照planeSkillGetDialog
tacticalMainTab3={}

function tacticalMainTab3:new(wID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.numCfg = nil
    self.freeFlag = nil--当前是否显示为免费，刷新时需要重置按钮文字
    self.freeBtnItem = nil--刷新时需要重置按钮文字的按钮
    self.freeBtnItemxitu = nil
    self.freeIcon = nil
    self.freeCost = nil

    self.freeIconxitu = nil
    self.freeCostxitu = nil

    self.addParticleTb=nil --添加的粒子
    self.rewardLayer = nil --获取面板
    self.getTimeTick = nil--给后端发送抽取请求的等待时间
    self.showFlag=false

    self.costLbTb={}--记录花费Lb
    self.freeIconTb={}--记录花费icon
    self.freeBtnTb={}--记录花费按钮
    self.freeTipSpTb={}--记录免费提示图标
    self.showSqhxBuff=false
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    --背景动画
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/killRace/killRaceEffectImage1.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function tacticalMainTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self.numCfg = tacticalVoApi:getGetNumCfg()
    self:initBg()
    self:initR5Get()
    self:initGemGet()

    return self.bgLayer
end

function tacticalMainTab3:initBg()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local actionBg=CCSprite:create("public/tactical/tactical_main_tab1_bg.jpg")
    local bgSp = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    actionBg:setAnchorPoint(ccp(0.5,1))
    actionBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80)

    bgSp:setScaleY((actionBg:getPositionY() - actionBg:getContentSize().height)/bgSp:getContentSize().height)
    bgSp:setAnchorPoint(ccp(0,0))
    bgSp:setPosition(ccp(0,0))
    self.bgLayer:addChild(bgSp)

    self.bgLayer:addChild(actionBg)
    self.actionBg=actionBg

    local acPosX,acPosY = self.actionBg:getContentSize().width/2,self.actionBg:getContentSize().height/2-36
    self:showBgAction(acPosX,acPosY) 
    
    local boxSp = CCSprite:createWithSpriteFrameName("tactical_get_box.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(ccp(actionBg:getContentSize().width*0.5, actionBg:getContentSize().height*0.5-40))
    actionBg:addChild(boxSp)

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,0))
    line:setPosition(ccp(G_VisibleSizeWidth/2,actionBg:getPositionY() - actionBg:getContentSize().height-2))
    self.bgLayer:addChild(line)
    
    local ssy=G_VisibleSizeHeight-200
    G_addHistoryBtn(8,self.bgLayer,self.layerNum,60,ssy)

    if base.harmonyversion==1 then

        G_addRateBtn(self.bgLayer,"tactical",self.layerNum)

        local rewardData = G_getShenHeAward("tactical",true)
        rewardData = FormatItem(rewardData)
        rewardData = rewardData[1]
        local shenHedescLb=GetTTFLabel(getlocal("sh_tactical_get_shenHeDesc",{rewardData.name}),22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
        if G_isIphone5()==true or G_isIphoneX() == true then
            shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,60))
        else
            shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,actionBg:getPositionY() - actionBg:getContentSize().height+60))--60
        end
        -- shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb)
    end
    
    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward("tactical",true)
            rewardData = FormatItem(rewardData)
            rewardData = rewardData[1]
            local str1 = getlocal("sh_tactical_get_info_1",{rewardData.name})
            local str2 = getlocal("sh_tactical_get_info_2")
            local str3 = getlocal("sh_tactical_get_info_3")
            tabStr = {str1,str2,str3}
        else
            for i=1,3 do
                table.insert(tabStr,getlocal("tactical_sub3_info_"..i))
            end
        end
        
        local titleStr=getlocal("activity_baseLeveling_ruleTitle")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-75,ssy))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn)
end

--稀土消耗
function tacticalMainTab3:initR5Get()
    local bgSize=CCSizeMake(G_VisibleSizeWidth,self.actionBg:getPositionY() - self.actionBg:getContentSize().height)
   
    local costOne = tacticalVoApi:getResourcesCost(2,1)-- 获取当前使用稀土抽取1次的消耗
    local function getOneByMoney()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(2,1) 
    end
    local btnStr=getlocal("tactical_getBtnLb",{self.numCfg[2][1]})
    local freeBtnItemxitu=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",getOneByMoney,nil,costOne>0 and btnStr or getlocal("daily_lotto_tip_2"),25,6)
    local oneBtn=CCMenu:createWithItem(freeBtnItemxitu)
    oneBtn:setPosition(ccp(bgSize.width/2-180,bgSize.height/2+45))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(oneBtn)

    local freexituTipSp=G_createTipSp(freeBtnItemxitu)
    if costOne==0 then
        freexituTipSp:setVisible(true)
    end

    local freeIconxitu=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
    freeIconxitu:setAnchorPoint(ccp(0,0.5))
    freeBtnItemxitu:addChild(freeIconxitu,2)

    local freeCostxitu=GetTTFLabel(FormatNumber(costOne),25)
    freeCostxitu:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGold()<costOne then
        freeCostxitu:setColor(G_ColorRed)
    else
        freeCostxitu:setColor(G_ColorYellowPro)
    end
    freeBtnItemxitu:addChild(freeCostxitu,2)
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
    btnStr=getlocal("tactical_getBtnLb",{self.numCfg[2][2]})
    local manyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getManyByMoney,nil,btnStr,25)
    local manyBtn=CCMenu:createWithItem(manyItem)
    manyBtn:setPosition(ccp(bgSize.width/2-180,bgSize.height/2-75))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(manyBtn)
    
    local iconGold2=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
    iconGold2:setAnchorPoint(ccp(0,0.5))
    manyItem:addChild(iconGold2,2)
    
    local costMany=tacticalVoApi:getResourcesCost(2,2)-- 获取当前使用稀土抽取多次的消耗
    local costLbMany=GetTTFLabel(FormatNumber(costMany),25)
    costLbMany:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGold() < costMany then
        costLbMany:setColor(G_ColorRed)
    else
        costLbMany:setColor(G_ColorYellowPro)
    end
    manyItem:addChild(costLbMany,2)
    local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
    iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
    costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
    
    self.costLbTb[2]={freeCostxitu,costLbMany}
    self.freeIconTb[2]={freeIconxitu,iconGold2}
    self.freeBtnTb[2]={freeBtnItemxitu,manyItem}
    self.freeTipSpTb[2]=freexituTipSp
end

--金币消耗
function tacticalMainTab3:initGemGet()
    local bgSize=CCSizeMake(G_VisibleSizeWidth,self.actionBg:getPositionY() - self.actionBg:getContentSize().height)

    local textSize=25
    local costOne=tacticalVoApi:getResourcesCost(1,1)---- 获取当前使用钻石抽取1次的消耗
    local function getOneByGem()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(1,1)
    end
    
    local btnStr=getlocal("tactical_getBtnLb",{self.numCfg[1][1]})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_tactical__getBtn",{self.numCfg[1][1]})
    end
    local freeBtnItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",getOneByGem,nil,costOne>0  and btnStr or getlocal("daily_lotto_tip_2"),textSize,6)
    local oneBtn=CCMenu:createWithItem(freeBtnItem)
    oneBtn:setPosition(ccp(bgSize.width/2+180,bgSize.height/2+45))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(oneBtn)

    local freegoldTipSp=G_createTipSp(freeBtnItem)
    if costOne==0 then
        freegoldTipSp:setVisible(true)
    end

    local freeIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    freeIcon:setAnchorPoint(ccp(0,0.5))
    freeBtnItem:addChild(freeIcon,2)
    
    
    local freeCost=GetTTFLabel(tostring(costOne),25)
    freeCost:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGems() < costOne then
        freeCost:setColor(G_ColorRed)
    else
        freeCost:setColor(G_ColorYellowPro)
    end
    freeBtnItem:addChild(freeCost,2)
    freeCost:setTag(11)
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
    btnStr=getlocal("tactical_getBtnLb",{self.numCfg[1][2]})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_tactical__getBtn",{self.numCfg[1][2]})
    end
    local manyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getManyByGem,2,btnStr,textSize)
    local manyBtn=CCMenu:createWithItem(manyItem)
    manyBtn:setPosition(ccp(bgSize.width/2+180,bgSize.height/2-75))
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
    manyItem:addChild(iconGold2,2)
    
    local costMany = tacticalVoApi:getResourcesCost(1,2)---- 获取当前使用钻石抽取多次的消耗
    local costLbMany=GetTTFLabel(tostring(costMany),25)
    costLbMany:setAnchorPoint(ccp(0,0.5))
    if playerVoApi:getGems() < costMany then
        costLbMany:setColor(G_ColorRed)
    else
        costLbMany:setColor(G_ColorYellowPro)
    end
    manyItem:addChild(costLbMany,2)
    costLbMany:setTag(12)
    local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
    iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
    costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
    
    self.costLbTb[1]={freeCost,costLbMany}
    self.freeIconTb[1]={freeIcon,iconGold2}
    self.freeBtnTb[1]={freeBtnItem,manyItem}
    self.freeTipSpTb[1]=freegoldTipSp

    self:checkBuff()
end

function tacticalMainTab3:checkBuff()
    local buffData = G_findBuffData("b11")

    if self.addSp1 then
        self.addSp1:removeFromParentAndCleanup(true)
        self.addSp1=nil
    end
    if self.addLb1 then
        self.addLb1:removeFromParentAndCleanup(true)
        self.addLb1=nil
    end
    if self.addSp2 then
        self.addSp2:removeFromParentAndCleanup(true)
        self.addSp2=nil
    end
    if self.addLb2 then
        self.addLb2:removeFromParentAndCleanup(true)
        self.addLb2=nil
    end
    if buffData and self.costLbTb and self.costLbTb[1] and self.costLbTb[1][1] then
        self.showSqhxBuff=true
        local oneLb=self.costLbTb[1][1]
        local tenLb=self.costLbTb[1][2]
        local oneCost = tacticalVoApi:getResourcesCost(1,1)
        local tenCost = tacticalVoApi:getResourcesCost(1,2)
        local oneParent=oneLb:getParent()
        local tenParent=tenLb:getParent()
        if oneCost>0 then
            local oldX=oneLb:getPositionX()
            local oldY=oneLb:getPositionY() 
            local costNum=math.ceil(oneCost*(1-buffData.rate))
            self.addSp1=G_addSp(oneParent, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=oneLb:getContentSize().width/4})
            self.addLb1=G_addLb(oneParent, ccp(oldX+60, oldY), costNum, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
        end

        local oldX=tenLb:getPositionX()
        local oldY=tenLb:getPositionY() 
        local costNum=math.ceil(tenCost*(1-buffData.rate))
        self.addSp2=G_addSp(tenParent, ccp(oldX, oldY), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=tenLb:getContentSize().width/4})
        self.addLb2=G_addLb(tenParent, ccp(oldX+60, oldY), costNum, G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
    end
end

function tacticalMainTab3:showBgAction(centerPosX,centerPosY)
    for k=1,3 do
        local picName = ""
        local startScale = 0.7
        local endScale = 1.08
        local time = 1.5
        local startOpacity = 150
        if k==1 then -- 外部圆圈
            picName = "kr_effect_circle.png"
        elseif k==2 then -- 内部小方形框
            startOpacity = 255
            startScale = 0.5
            endScale = 1.1
            time = 1.5
            picName = "kr_effect_rect.png"
        elseif k==3 then -- 内部大方形框
            startScale = 1
            endScale = 1.5
            time = 1.5
            picName = "kr_effect_rect.png"
        end
        local circleSp = CCSprite:createWithSpriteFrameName(picName)
        circleSp:setAnchorPoint(ccp(0.5,0.5))
        circleSp:setPosition(ccp(centerPosX,centerPosY))
        circleSp:setScale(startScale)
        circleSp:setOpacity(0)
        self.actionBg:addChild(circleSp)

        local circleFadeTo1 = CCFadeTo:create(time/2,startOpacity)
        local circleFadeTo2 = CCFadeTo:create(time/2,0)
        local fadeSeq = CCSequence:createWithTwoActions(circleFadeTo1,circleFadeTo2)
        local circleScale = CCScaleTo:create(time,endScale,endScale)
        local circleSpawn = CCSpawn:createWithTwoActions(fadeSeq,circleScale)
        local function resetCircleScale()
            if circleSp then
                circleSp:setOpacity(0)
                circleSp:setScale(startScale)
            end
        end
        local circleCallFunc = CCCallFunc:create(resetCircleScale)
        local circleSeq = CCSequence:createWithTwoActions(circleSpawn,circleCallFunc)
        local circleRepeat = CCRepeatForever:create(circleSeq)
        circleSp:runAction(circleRepeat)
    end

    local unitTime = 0.14
    local actionSp
    local pzArr
    local nameStr
    local frame
    local animation
    local animate
    local repeatForever

    for k=1,4 do -- 方形四角
        local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_1_1.png")
        actionSp:setAnchorPoint(ccp(0.5,0.5))
        if k==1 then -- 左上角
            actionSp:setPosition(ccp(centerPosX-65,centerPosY+65))
        elseif k==2 then -- 右上角
            actionSp:setPosition(ccp(centerPosX+65,centerPosY+65))
            actionSp:setFlipX(true)
        elseif k==3 then -- 左下角
            actionSp:setPosition(ccp(centerPosX-65,centerPosY-65))
            actionSp:setFlipY(true)
        else -- 右下角
            actionSp:setPosition(ccp(centerPosX+65,centerPosY-65))
            actionSp:setFlipX(true)
            actionSp:setFlipY(true)
        end
        actionSp:setOpacity(150)
        self.actionBg:addChild(actionSp)
        
        pzArr=CCArray:create()
        for kk=1,10 do
            nameStr = "kr_effect_1_"..kk..".png"
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(unitTime)
        animate=CCAnimate:create(animation)
        repeatForever=CCRepeatForever:create(animate)
        actionSp:runAction(repeatForever)
    end

    for k=1,4 do -- 外部大箭头
        local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_2_1.png")
        actionSp:setAnchorPoint(ccp(0.5,0.5))
        if k==1 then -- 上
            actionSp:setPosition(ccp(centerPosX,centerPosY+145))
        elseif k==2 then -- 下
            actionSp:setPosition(ccp(centerPosX,centerPosY-145))
            actionSp:setFlipY(true)
        elseif k==3 then -- 左
            actionSp:setPosition(ccp(centerPosX-145,centerPosY))
            actionSp:setRotation(-90)
        else -- 右
            actionSp:setPosition(ccp(centerPosX+145,centerPosY))
            actionSp:setRotation(90)
        end
        actionSp:setOpacity(150)
        self.actionBg:addChild(actionSp)
        
        pzArr=CCArray:create()
        for kk=1,10 do
            nameStr = "kr_effect_2_"..kk..".png"
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(unitTime)
        animate=CCAnimate:create(animation)
        repeatForever=CCRepeatForever:create(animate)
        actionSp:runAction(repeatForever)
    end

    for k=1,4 do -- 内部小箭头
        local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_3_1.png")
        actionSp:setAnchorPoint(ccp(0.5,0.5))
        if k==1 then -- 上
            actionSp:setPosition(ccp(centerPosX,centerPosY+95))
            actionSp:setRotation(90)
        elseif k==2 then -- 下
            actionSp:setPosition(ccp(centerPosX,centerPosY-95))
            actionSp:setRotation(-90)
        elseif k==3 then -- 左
            actionSp:setPosition(ccp(centerPosX-95,centerPosY))
        else -- 右
            actionSp:setPosition(ccp(centerPosX+95,centerPosY))
            actionSp:setFlipX(true)
        end
        actionSp:setOpacity(150)
        self.actionBg:addChild(actionSp)
        
        pzArr=CCArray:create()
        for kk=1,10 do
            nameStr = "kr_effect_3_"..kk..".png"
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(unitTime)
        animate=CCAnimate:create(animation)
        repeatForever=CCRepeatForever:create(animate)
        actionSp:runAction(repeatForever)
    end

    for k=1,4 do -- 半弧线四角
        local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_4_1.png")
        actionSp:setAnchorPoint(ccp(0.5,0.5))
        if k==1 then -- 左上角
            actionSp:setPosition(ccp(centerPosX-120,centerPosY+120))
            actionSp:setRotation(-41)
        elseif k==2 then -- 右上角
            actionSp:setPosition(ccp(centerPosX+120,centerPosY+120))
            actionSp:setRotation(49)
        elseif k==3 then -- 左下角
            actionSp:setPosition(ccp(centerPosX-120,centerPosY-120))
            actionSp:setRotation(41)
            actionSp:setFlipY(true)
        else -- 右下角
            actionSp:setPosition(ccp(centerPosX+120,centerPosY-120))
            actionSp:setRotation(-41)
            actionSp:setFlipY(true)
            actionSp:setFlipX(true)
        end
        actionSp:setOpacity(150)
        self.actionBg:addChild(actionSp)  
        
        pzArr=CCArray:create()
        for kk=1,10 do
            nameStr = "kr_effect_4_"..kk..".png"
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(unitTime)
        animate=CCAnimate:create(animation)
        repeatForever=CCRepeatForever:create(animate)
        actionSp:runAction(repeatForever)
    end
end

--玩家点击按钮后，往后台发送请求
function tacticalMainTab3:btnClickToGet(costType,numIndex)
    self:disposeActionLayer()
    self:disposeRewardLayer()
    local cost =  tacticalVoApi:getResourcesCost(costType,numIndex) -- 获取当前使用金币/水晶抽取1次/多次的消耗
    local buffData = G_findBuffData("b11")
    if buffData and costType == 1 then
        cost=math.ceil(cost*(1-buffData.rate))
    end
    if cost > 0 then
        if costType == 1 and playerVoApi:getGems() < cost then
            local function onGotoRecharge()
                if(self.rewardLayer)then
                    self:disposeRewardLayer()
                end
                if self.parent then--刷新所有面板
                    self.parent:close()
                end
            end

            GemsNotEnoughDialog(nil,nil,cost - playerVoApi:getGems(),self.layerNum+2,cost,onGotoRecharge)
            do return end
        elseif costType == 2 and playerVoApi:getGold() < cost then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9101"),nil,self.layerNum+1) 
            do return end
        end
    end
    local num = tacticalVoApi:getGetNumCfg()[costType][numIndex]

    
    local function callback(award)
        self.getTimeTick = 1
        self:showGetReward(award, self.layerNum+1,num,costType,cost)
        if self.parent then--刷新所有面板
            self.parent:update()
        end
    end
    tacticalVoApi:lotteryResources(costType,num,cost,callback)
end



function tacticalMainTab3:showGetReward(item,layerNum,num,costType,cost)
    self:showActionLayer(item,layerNum,num,costType,cost)
end

function tacticalMainTab3:showActionLayer(item,layerNum,num,costType,cost)
    if self.actionLayer then
        do return end
    end
    local function touchHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.shadeLayer==nil or self.showFlag==false then
            self:disposeActionLayer()
            self:showRewardLayer(item,layerNum,num,costType,cost)
        end
    end
    local actionLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,4,4),touchHandler)
    actionLayer:setAnchorPoint(ccp(0.5,0))
    actionLayer:setOpacity(0)
    actionLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    actionLayer:setPosition(G_VisibleSizeWidth/2,0)
    actionLayer:setTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(actionLayer)
    self.actionLayer=actionLayer

    self.addParticleTb={}
    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.actionLayer:addChild(particleS)
        table.insert(self.addParticleTb,particleS)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.actionLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.actionLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback3()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.actionLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end
    local function showReward()
        self:showRewardLayer(item,layerNum,num,costType,cost)
    end
    local acArr=CCArray:create()
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    local callFunc3=CCCallFunc:create(callback3)
    local callFunc4=CCCallFunc:create(showReward)
    acArr:addObject(CCDelayTime:create(0.5))
    acArr:addObject(callFunc1)
    acArr:addObject(callFunc2)
    acArr:addObject(CCDelayTime:create(0.5))
    acArr:addObject(callFunc3)
    acArr:addObject(callFunc4)
    local seq=CCSequence:create(acArr)
    self.actionLayer:runAction(seq)
end

function tacticalMainTab3:showRewardLayer(item,layerNum,num,costType,cost)
    if self.rewardLayer then
        do return end
    end
    local strSize2=22
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" then
        strSize2=28
    end
    local function touchHandler()
        if self.shadeLayer and self.showFlag==true then
            self:disposeActionLayer()
            self:disposeRewardLayer()
        end
    end
    local rewardLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,2,2),touchHandler)
    rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    rewardLayer:setAnchorPoint(ccp(0.5,0))
    rewardLayer:setOpacity(0)
    rewardLayer:setPosition(G_VisibleSizeWidth/2,0)
    rewardLayer:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(rewardLayer)
    self.rewardLayer=rewardLayer
    self.rewardParticleTb={}

    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,itemKey,order)
        if parent then
            local color
            if itemKey == "exp" then--战术组件经验
                color = 1
            else
                local eType=string.sub(itemKey,1,1)
                if eType == "r" then
                    color = 5
                elseif eType == "d" then--芯片碎片
                    color = tacticalVoApi:getChipFragmentColorById(itemKey)
                    if color then
                        color = color + 1
                    end
                end
            end

            local colorMap = {"white","green","blue","purple","yellow"}
            if color and colorMap[color] then
                local particleName="public/superEquip/superEquipGet"..colorMap[color]..".plist"
                local starParticleS=CCParticleSystemQuad:create(particleName)
                starParticleS:setPosition(pos)
                parent:addChild(starParticleS,order)
                table.insert(self.rewardParticleTb,starParticleS)
            end
        end
    end

    local function showReward()
        if self.shadeLayer then
            do return end
        end
        local function touchHandler()
        end
        local clipperW=G_VisibleSizeWidth
        local clipperH=G_VisibleSizeHeight
        local shadeLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,4,4),touchHandler)
        shadeLayer:setOpacity(150)
        shadeLayer:setAnchorPoint(ccp(0.5,1))
        shadeLayer:setTouchPriority(-(self.layerNum-1)*20-3)
        shadeLayer:setContentSize(CCSizeMake(clipperW,clipperH))
        shadeLayer:setPosition(self.actionBg:getPosition())
        self.shadeLayer=shadeLayer
        self.rewardLayer:addChild(shadeLayer,1)

        if base.harmonyversion==1 and costType == 1 then
            local rewardData = G_getShenHeAward("tactical",true)
            rewardData = FormatItem(rewardData)
            rewardData = rewardData[1]
            local shenHedescLb=GetTTFLabel(getlocal("sh_tactical_get_tips",{num,rewardData.name}),22)
            shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
            shenHedescLb:setPosition(ccp(clipperW*0.5,clipperH-125))
            shenHedescLb:setColor(G_ColorYellowPro)
            shadeLayer:addChild(shenHedescLb)
        end

        local function showEnd()
            self:disposeActionLayer()
            self.showFlag=true
        end
        local posCfg,iconSc
        if SizeOfTable(item)==1 then
            posCfg = {{G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+160}}
            iconSc= 1.2
        else
            posCfg = {
            {G_VisibleSizeWidth/2 - 200,G_VisibleSizeHeight/2},
            {G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+150},
            {G_VisibleSizeWidth/2 + 200,G_VisibleSizeHeight/2},
            {G_VisibleSizeWidth/2-130,G_VisibleSizeHeight/2-220},
            {G_VisibleSizeWidth/2+130,G_VisibleSizeHeight/2-220}
            }
            iconSc= 1.2
        end

        local index = 1
        local itemKeyTb = {}
        for k,v in pairs(item) do
            local mIcon=G_getItemIcon(v,100,nil,layerNum+1,nil,nil,nil,nil,nil,true)
            -- 装备名称
            local nameColor = G_ColorWhite
            if v.key == "exp" then--战术组件经验
            else
                local eType=string.sub(v.key,1,1)
                if eType == "r" then
                elseif eType == "d" then--芯片碎片
                    color = tacticalVoApi:getChipFragmentColorById(v.key)
                    if color then
                        nameColor = tacticalVoApi:getNameColorByColor(color)
                    end
                end
            end
            
            local nameLb=GetTTFLabelWrap(v.name,G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5,1))
            nameLb:setPosition(ccp(mIcon:getContentSize().width/2,-5))
            mIcon:addChild(nameLb,2)
            if nameColor then
                nameLb:setColor(nameColor)
            end

            mIcon:setTag(index)
            itemKeyTb[index] = v.key
            if mIcon then
                mIcon:setScale(0)
                mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
                self.rewardLayer:addChild(mIcon,20+index)
                local ccMoveTo = CCMoveTo:create(0.2,CCPointMake(posCfg[index][1],posCfg[index][2]))
                local ccScaleTo = CCScaleTo:create(0.2,iconSc)
                local callFunc3=CCCallFuncN:create(showEnd)
                local moveAndScaleArr=CCArray:create()
                moveAndScaleArr:addObject(ccMoveTo)
                moveAndScaleArr:addObject(ccScaleTo)
                local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
                local function addParticle(icon)
                    local tag = icon:getTag()
                    showBgParticle(self.rewardLayer,ccp(icon:getPosition()),itemKeyTb[tag],10+tag)
                end
                local callFunParticle = CCCallFuncN:create(addParticle)
                local iconAcArr=CCArray:create()
                iconAcArr:addObject(moveAndScaleSpawn)
                iconAcArr:addObject(callFunParticle)
                index = index + 1
                if index > SizeOfTable(posCfg) then
                    index = 1
                    iconAcArr:addObject(callFunc3)
                end  
                local seq=CCSequence:create(iconAcArr)
                mIcon:runAction(seq)
            end
        end
    end
    local acArr=CCArray:create()
    local callFunc=CCCallFunc:create(showReward)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)
end

function tacticalMainTab3:tick()
    local buffData = G_findBuffData("b11")
    if (buffData==nil and self.showSqhxBuff==true) or (buffData and self.showSqhxBuff==false) then
        self:checkBuff()
    end
    if(base.serverTime==G_getWeeTs(base.serverTime))then
        if(self.getTimeTick)then
            self:disposeActionLayer()
            self:disposeRewardLayer()
        end
        self:update()
    end
    if self.getTimeTick then
        self.getTimeTick = self.getTimeTick + 1
        if self.getTimeTick > 7 then
            self:disposeActionLayer()
            self:disposeRewardLayer()
        end
    end
end

--抽取一次后刷新显示
function tacticalMainTab3:update()
    self:checkBuff()
    for index=1,2 do
        local freeIcon=self.freeIconTb[index][1]
        local oneBtn=self.freeBtnTb[index][1]
        local manyBtn=self.freeBtnTb[index][2]
        local lbTb=self.costLbTb[index]
        local freeTipSp=tolua.cast(self.freeTipSpTb[index],"CCSprite")
        local own=0
        if index==1 then
            own=playerVoApi:getGems()
        else
            own=playerVoApi:getGold()
        end
        for i=1,2 do
            local lotteryBtn=self.freeBtnTb[index][i]
            local costIcon=self.freeIconTb[index][i]
            local lb=lbTb[i]
            lb=tolua.cast(lb,"CCLabelTTF")
            if(lb)then
                local cost=tacticalVoApi:getResourcesCost(index,i)-- 获取当前使用稀土/钻石第i次抽取的消耗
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
                            local btnStr=getlocal("tactical_getBtnLb",{self.numCfg[index][i]})
                            if base.harmonyversion==1 and index == 1 then
                                btnStr=getlocal("sh_tactical__getBtn",{self.numCfg[index][i]})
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
                        local btnStr=getlocal("tactical_getBtnLb",{self.numCfg[index][i]})
                        if base.harmonyversion==1 and index == 1 then
                            btnStr=getlocal("sh_tactical__getBtn",{self.numCfg[index][i]})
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

function tacticalMainTab3:disposeRewardLayer()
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
        self.rewardLayer:stopAllActions()
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer=nil
        self.shadeLayer=nil
    end
    self.getTimeTick=nil
    self.showFlag=false
end

function tacticalMainTab3:disposeActionLayer()
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v=nil
            end 
        end
        self.addParticleTb=nil
    end
    if self.actionLayer then
        self.actionLayer:stopAllActions()
        self.actionLayer:removeFromParentAndCleanup(true)
        self.actionLayer=nil
    end
end

function tacticalMainTab3:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/killRace/killRaceEffectImage1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/killRace/killRaceEffectImage1.pvr.ccz")
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil
    self:disposeActionLayer()
    self:disposeRewardLayer()
    self.numCfg = nil
    self.freeFlag = nil
    self.freeBtnItem = nil
    self.freeBtnItemxitu = nil
    self.costLbTb={}
    self.showFlag=false
    self.freeIconTb={}
    self.freeBtnTb={}
    self.freeTipSpTb={}
    self.rewardParticleTb=nil
    self.showSqhxBuff=false
end




