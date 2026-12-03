-- 异星战略 资源转换
alienArmsResDialogTab1={}

function alienArmsResDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.numCfg = nil
    nc.freeFlag = nil--当前是否显示为免费，刷新时需要重置按钮文字
    nc.freeBtnItem = nil--刷新时需要重置按钮文字的按钮
    nc.freeBtnItemxitu = nil
    nc.freeIcon = nil
    nc.freeCost = nil

    nc.freeIconxitu = nil
    nc.freeCostxitu = nil

    nc.lastGetType = nil--上一次抽取的消费方式
    nc.lastGetIndex= nil--上一次抽取的index

    nc.addParticleTb=nil --添加的粒子
    nc.rewardLayer = nil --获取面板
    nc.costLbTb={}
    nc.showFlag=false
    nc.freeIconTb={}
    nc.freeBtnTb={}
    nc.freeTipSpTb={}
    nc.lotteryBgH = 252
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acWqyf2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	return nc
end

function alienArmsResDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    self:initBg()
    self:initR5Get()
    self:initGemGet()
    local hd= LuaEventHandler:createHandler(function(...) do return end end)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)

	return self.bgLayer
end

function alienArmsResDialogTab1:initBg()

    -- self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local actionBg=CCSprite:create("public/acWqyf_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    actionBg:setAnchorPoint(ccp(0.5,1))
    actionBg:setScaleX((G_VisibleSizeWidth-50)/actionBg:getContentSize().width)
    self.bgScaleY = (self.parent.panelLineBg:getContentSize().height-10)/actionBg:getContentSize().height
    actionBg:setScaleY(self.bgScaleY)
    actionBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170)
    self.bgLayer:addChild(actionBg)
    self.actionBg=actionBg

    local ssx=100
    local ssy=G_VisibleSizeHeight-250
    G_addHistoryBtn(7,self.bgLayer,self.layerNum,ssx,ssy+15)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward("alienArms",true)
            rewardData = FormatItem(rewardData)
            rewardData = rewardData[1]
            local str1 = getlocal("sh_alienArms_get_info_1",{rewardData.name})
            local str2 = getlocal("sh_alienArms_get_info_2")
            local str3 = getlocal("sh_alienArms_get_info_3")
            tabStr = {str1,str2,str3}
        else
            for i=1,3 do
                table.insert(tabStr,getlocal("alienArms_lottery_info"..i))
            end
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(G_VisibleSizeWidth-75,ssy)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    local rect=CCSizeMake(100,100)
    local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),showInfo)
    addTouchBg:setTouchPriority(-(self.layerNum-1)*20-4)
    addTouchBg:setContentSize(rect)
    addTouchBg:setOpacity(0)
    addTouchBg:setPosition(infoBtn:getPosition())
    self.bgLayer:addChild(addTouchBg)
    self.bgLayer:addChild(infoBtn)

    local function showAWInfo(hd,fn,idx)

    end
    local awSp = LuaCCSprite:createWithSpriteFrameName("alienArms_lotteryBox.png",showAWInfo)
    awSp:setAnchorPoint(ccp(0.5,0.5))
    awSp:setPosition(G_VisibleSizeWidth/2,actionBg:getPositionY()-445*self.bgScaleY+70)
    awSp:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(awSp,2)
    self.awSp=awSp
    self:addEffs(actionBg:getPositionY()-445*self.bgScaleY)

    self.rewardNode = CCNode:create()
    self.rewardNode:setPosition(0,0)
    self.awSp:addChild(self.rewardNode)

    self:refreshReward()

    self.eventHandler = function()
        self:refreshReward()
    end
   
    eventDispatcher:addEventListener("alienArms.selectRes",self.eventHandler)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-8)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,8)
    self.touchDialogBg=touchDialogBg

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("alienArms",true)
        rewardData = FormatItem(rewardData)
        rewardData = rewardData[1]
        local shenHedescLb=GetTTFLabel(getlocal("sh_alienArms_get_shenHeDesc",{rewardData.name}),22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
        if G_isIphone5()==false and G_isIphoneX()==false then
            shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight/2-175))
        else
            shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight/2-260))
        end
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb)
    end
end

--水晶消耗
function alienArmsResDialogTab1:initR5Get()
    local bgWidth=(G_VisibleSizeWidth-70)/2
    local function nilFunc()
    end
    local background=LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),nilFunc)
    background:setContentSize(CCSizeMake(bgWidth,self.lotteryBgH))
    background:setAnchorPoint(ccp(0,0))
    background:setPosition(ccp(30,30))
    self.bgLayer:addChild(background,2)

    local bgSize=background:getContentSize()
    local costOne = alienArmsVoApi:getLotteryCost(2,1)-- 获取当前使用稀土抽取1次的消耗
    local function getOneByMoney()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(2,1) 
    end
    local btnStr=getlocal("alienArms_lottery_btn1",{alienArmsVoApi:getLotteryCfgNum(2,1)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeSkill__getBtn",{alienArmsVoApi:getLotteryCfgNum(2,1)})
    end
    local freeBtnItemxitu=GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",getOneByMoney,nil,costOne>0 and btnStr or getlocal("daily_lotto_tip_2"),G_getLS(24,20),6)
    local oneBtn=CCMenu:createWithItem(freeBtnItemxitu)
    freeBtnItemxitu:setScale(0.8)
    oneBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2+45))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    background:addChild(oneBtn,2)

    local freexituTipSp=G_createTipSp(freeBtnItemxitu)
    if costOne==0 then
        freexituTipSp:setVisible(true)
    end

    local freeIconxitu=CCSprite:createWithSpriteFrameName("alien_mines1_1.png")
    freeIconxitu:setAnchorPoint(ccp(0,0.5))
    freeBtnItemxitu:addChild(freeIconxitu,2)

    local freeCostxitu=GetTTFLabel(FormatNumber(costOne),25)
    freeCostxitu:setAnchorPoint(ccp(0,0.5))
    if alienArmsVoApi:getCoinNum(2,1)<costOne then
        freeCostxitu:setColor(G_ColorRed)
    else
        freeCostxitu:setColor(G_ColorYellowPro)
    end
    freeBtnItemxitu:addChild(freeCostxitu,2)
    freeCostxitu:setTag(21)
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
    btnStr=getlocal("alienArms_lottery_btn1",{alienArmsVoApi:getLotteryCfgNum(2,2)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeSkill__getBtn",{alienArmsVoApi:getLotteryCfgNum(2,2)})
    end
    local manyItem=GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",getManyByMoney,nil,btnStr,G_getLS(24,20))
    local manyBtn=CCMenu:createWithItem(manyItem)
    manyItem:setScale(0.8)
    manyBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2-75))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    background:addChild(manyBtn,2)
    
    local iconGold2=CCSprite:createWithSpriteFrameName("alien_mines2_2.png")
    iconGold2:setAnchorPoint(ccp(0,0.5))
    manyItem:addChild(iconGold2,2)
    
    local costMany=alienArmsVoApi:getLotteryCost(2,2)-- 获取当前使用稀土抽取多次的消耗
    local costLbMany=GetTTFLabel(FormatNumber(costMany),25)
    costLbMany:setAnchorPoint(ccp(0,0.5))
    if alienArmsVoApi:getCoinNum(2,2) < costMany then
        costLbMany:setColor(G_ColorRed)
    else
        costLbMany:setColor(G_ColorYellowPro)
    end
    manyItem:addChild(costLbMany,2)
    costLbMany:setTag(22)
    local width2=iconGold2:getContentSize().width+costLbMany:getContentSize().width
    iconGold2:setPosition(ccp(manyItem:getContentSize().width/2-width2/2,manyItem:getContentSize().height+iconGold2:getContentSize().height/2))
    costLbMany:setPosition(ccp(iconGold2:getPositionX() + iconGold2:getContentSize().width,iconGold2:getPositionY()))
    self.costLbTb[2]={freeCostxitu,costLbMany}
    self.freeIconTb[2]={freeIconxitu,iconGold2}
    self.freeBtnTb[2]={freeBtnItemxitu,manyItem}
    self.freeTipSpTb[2]=freexituTipSp
end

--金币消耗
function alienArmsResDialogTab1:initGemGet()
    local bgWidth=(G_VisibleSizeWidth-70)/2
    local function nilFunc()
    end
    local background=LuaCCScale9Sprite:createWithSpriteFrameName("plane_content_bg.png",CCRect(24,24,2,2),nilFunc)
    background:setContentSize(CCSizeMake(bgWidth,self.lotteryBgH))
    background:setAnchorPoint(ccp(0,0))
    background:setPosition(ccp(30+bgWidth+10,30))
    self.bgLayer:addChild(background,2)

    local bgSize=background:getContentSize()

    local textSize=25
    local costOne=alienArmsVoApi:getLotteryCost(1,1)---- 获取当前使用钻石抽取1次的消耗
    local function getOneByGem()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(1,1)
        -- 引导下一步
        -- if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
        --     if otherGuideMgr.curStep==62 then
        --         otherGuideMgr:toNextStep(63)
        --     end
        -- end
    end
    
    local btnStr=getlocal("alienArms_lottery_btn2",{alienArmsVoApi:getLotteryCfgNum(1,1)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeSkill__getBtn",{alienArmsVoApi:getLotteryCfgNum(1,1)})
    end
    local freeBtnItem=GetButtonItem("newUI_btn7.png","newUI_btn7.png","newUI_btn7.png",getOneByGem,nil,costOne>0  and btnStr or getlocal("daily_lotto_tip_2"),G_getLS(24,20),6)
    local oneBtn=CCMenu:createWithItem(freeBtnItem)
    freeBtnItem:setScale(0.8)
    oneBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2+45))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    background:addChild(oneBtn,2)

    local freegoldTipSp=G_createTipSp(freeBtnItem)
    if costOne==0 then
        freegoldTipSp:setVisible(true)
    end

    local freeIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    freeIcon:setAnchorPoint(ccp(0,0.5))
    freeBtnItem:addChild(freeIcon,2)
    
    
    local freeCost=GetTTFLabel(tostring(costOne),25)
    freeCost:setAnchorPoint(ccp(0,0.5))
    if alienArmsVoApi:getCoinNum(1,1) < costOne then
        freeCost:setColor(G_ColorRed)
    else
        freeCost:setColor(G_ColorYellowPro)
    end
    freeBtnItem:addChild(freeCost,2)
    freeCost:setTag(11)
    local width1=freeIcon:getContentSize().width+freeCost:getContentSize().width
    freeIcon:setPosition(ccp(freeBtnItem:getContentSize().width/2-width1/2,freeBtnItem:getContentSize().height+freeIcon:getContentSize().height/2))
    freeCost:setPosition(ccp(freeIcon:getPositionX() + freeIcon:getContentSize().width,freeIcon:getPositionY()))

    self.baodiLb = G_addWrapLb(background,ccp(bgSize.width/2,bgSize.height/2+160),alienArmsVoApi:getBaodiStr(),G_getLS(20,16),bgSize.width,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local function getManyByGem()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:btnClickToGet(1,2)
    end
    btnStr=getlocal("alienArms_lottery_btn2",{alienArmsVoApi:getLotteryCfgNum(1,2)})
    if base.harmonyversion==1 then
        btnStr=getlocal("sh_planeSkill__getBtn",{alienArmsVoApi:getLotteryCfgNum(1,2)})
    end
    local manyItem=GetButtonItem("newUI_btn7.png","newUI_btn7.png","newUI_btn7.png",getManyByGem,2,btnStr,G_getLS(24,20))
    local manyBtn=CCMenu:createWithItem(manyItem)
    manyItem:setScale(0.8)
    manyBtn:setPosition(ccp(bgSize.width/2,bgSize.height/2-75))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    background:addChild(manyBtn,2)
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
    
    local costMany = alienArmsVoApi:getLotteryCost(1,2)---- 获取当前使用钻石抽取多次的消耗
    local costLbMany=GetTTFLabel(tostring(costMany),25)
    costLbMany:setAnchorPoint(ccp(0,0.5))
    if alienArmsVoApi:getCoinNum(1,2) < costMany then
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
end

--玩家点击按钮后，往后台发送请求
function alienArmsResDialogTab1:btnClickToGet(costType,numIndex)
    self:disposeActionLayer()
    self:disposeRewardLayer()
    local hasNum = alienArmsVoApi:getCoinNum(costType,numIndex)
    local cost =  alienArmsVoApi:getLotteryCost(costType,numIndex) -- 获取当前使用金币/水晶抽取1次/多次的消耗
    if cost>0 then
        if hasNum<cost then
            if costType==1 then
                local function onGotoRecharge()
                    if(self.rewardLayer)then
                        self:disposeRewardLayer()
                    end
                    G_closeAllCommonDialog()
                end
                GemsNotEnoughDialog(nil,nil,cost - hasNum,self.layerNum+2,cost,onGotoRecharge)
                do return end
            elseif costType==2 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("aw_stone_shop_no_prop",{getlocal("alien_tech_res_name_"..numIndex)}),nil,self.layerNum+1) 
                do return end
            end
        end
    end
    local num = alienArmsVoApi:getLotteryCfgNum(costType,numIndex)
    self.lastGetType = costType
    self.lastGetIndex = numIndex

    local function lotteryCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            alienArmsVoApi:setCoinNum(costType,numIndex,hasNum-cost)
            local rewardTb = {}
            for k,v in pairs(sData.data.reward) do
                local award = FormatItem(v)
                award = award[1]
                table.insert(rewardTb,award)
            end
            eventDispatcher:dispatchEvent("alienArms.bag.refresh")
            self:playEffect_hand(rewardTb,self.layerNum+1,costType,numIndex)
            self:update()--刷新面板
        end
    end
    local param,action = alienArmsVoApi:getLotteryNum(costType,numIndex)
    socketHelper:alienArmsLottery(lotteryCallBack,(costType==1 and 2 or 1),action,cost)
end

function alienArmsResDialogTab1:playEffect_hand(item,layerNum,costType,numIndex)
    if self==nil or self.bgLayer==nil then
        do return end
    end
    if self.touchDialogBg then
        self.touchDialogBg:setPosition(ccp(0,0))
    end

    G_addOneEff(self.awSp,ccp(110,0),10,"alienArms_boxEff",{anchorCcp=ccp(0.5,0),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})

    local effectSp1=CCSprite:createWithSpriteFrameName("dianjiss_0.png")
    local dustArr1=CCArray:create()
    for k1=0,11 do
        local nameStr1="dianjiss_"..k1..".png"
        local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr1)
        dustArr1:addObject(frame1)
    end
    local animation1=CCAnimation:createWithSpriteFrames(dustArr1)
    animation1:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation1)
    -- local repeatForever1=CCRepeatForever:create(animate1)
    effectSp1:setScale(2)
    effectSp1:runAction(animate1)
    effectSp1:setAnchorPoint(ccp(0.5,0))
    effectSp1:setPosition(ccp(G_VisibleSizeWidth*0.5,self.awSp:getPositionY()-150*self.bgScaleY))
    self.bgLayer:addChild(effectSp1,10)

    local function callFun1()
        if self and self.touchDialogBg then
            self.touchDialogBg:setPosition(ccp(9999,0))
        end
        self:showRewardLayer(item,layerNum,numIndex,costType)
    end
    local delayTime = CCDelayTime:create(1.1)
    local callBack1 = CCCallFunc:create(callFun1)
    local acArr = CCArray:create()
    acArr:addObject(delayTime)
    acArr:addObject(callBack1)
    local seq = CCSequence:create(acArr)
    self.bgLayer:runAction(seq)

end

function alienArmsResDialogTab1:addEffs(awSy)
    local effectSp1=CCSprite:createWithSpriteFrameName("rrrew_0.png")
    local dustArr1=CCArray:create()
    for k1=0,9 do
        local nameStr1="rrrew_"..k1..".png"
        local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr1)
        dustArr1:addObject(frame1)
    end
    local animation1=CCAnimation:createWithSpriteFrames(dustArr1)
    animation1:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation1)
    local repeatForever1=CCRepeatForever:create(animate1)
    effectSp1:runAction(repeatForever1)
    effectSp1:setAnchorPoint(ccp(0.5,0.5))
    effectSp1:setPosition(G_VisibleSizeWidth/2,awSy)
    self.bgLayer:addChild(effectSp1)

    local lignt_left = LuaCCSprite:createWithSpriteFrameName("diand_0.png",function()end)
    lignt_left:setAnchorPoint(ccp(0.5,0.5))
    lignt_left:setPosition(G_VisibleSizeWidth*0.5-102,awSy-157*self.bgScaleY)
    self.bgLayer:addChild(lignt_left)

    local fadeOut2=CCTintTo:create(1,150,150,150)
    local fadeIn2=CCTintTo:create(1,255,255,255)
    local seq2=CCSequence:createWithTwoActions(fadeOut2,fadeIn2)
    lignt_left:runAction(CCRepeatForever:create(seq2))

    local lignt_right = LuaCCSprite:createWithSpriteFrameName("diand_0.png",function()end)
    lignt_right:setAnchorPoint(ccp(0.5,0.5))
    lignt_right:setPosition(G_VisibleSizeWidth*0.5+98,lignt_left:getPositionY())
    self.bgLayer:addChild(lignt_right)

    local fadeOut3=CCTintTo:create(1,150,150,150)
    local fadeIn3=CCTintTo:create(1,255,255,255)
    local seq3=CCSequence:createWithTwoActions(fadeOut3,fadeIn3)
    lignt_right:runAction(CCRepeatForever:create(seq3))

    local effectSp4=CCSprite:createWithSpriteFrameName("dianliu_0.png")
    local dustArr4=CCArray:create()
    for k4=0,14 do
        local nameStr4="dianliu_"..k4..".png"
        local frame4 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr4)
        dustArr4:addObject(frame4)
    end
    local animation4=CCAnimation:createWithSpriteFrames(dustArr4)
    animation4:setDelayPerUnit(0.15)
    local animate4=CCAnimate:create(animation4)
    local repeatForever4=CCRepeatForever:create(animate4)
    effectSp4:runAction(repeatForever4)
    effectSp4:setAnchorPoint(ccp(0.5,0.5))
    effectSp4:setPosition(ccp(G_VisibleSizeWidth*0.5+145,awSy-138*self.bgScaleY))
    self.bgLayer:addChild(effectSp4)

    local effectSp5=CCSprite:createWithSpriteFrameName("dianliu_0.png")
    effectSp5:setFlipX(true)
    local dustArr5=CCArray:create()
    for k5=0,14 do
        local nameStr5="dianliu_"..k5..".png"
        local frame5 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr5)
        dustArr5:addObject(frame5)
    end
    local animation5=CCAnimation:createWithSpriteFrames(dustArr5)
    animation5:setDelayPerUnit(0.15)
    local animate5=CCAnimate:create(animation5)
    local repeatForever5=CCRepeatForever:create(animate5)
    effectSp5:runAction(repeatForever5)
    effectSp5:setAnchorPoint(ccp(0.5,0.5))
    effectSp5:setPosition(ccp(G_VisibleSizeWidth*0.5-140,effectSp4:getPositionY()))
    self.bgLayer:addChild(effectSp5)

    local mvTo6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+50*self.bgScaleY))
    local mvBack6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,awSy+70*self.bgScaleY))
    local seq6=CCSequence:createWithTwoActions(mvTo6,mvBack6)
    self.awSp:runAction(CCRepeatForever:create(seq6))
end

function alienArmsResDialogTab1:showRewardLayer(item,layerNum,numIndex,costType,cost)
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
    self.bgLayer:addChild(rewardLayer,5)
    self.rewardLayer=rewardLayer
    self.rewardParticleTb={}

    -- if otherGuideMgr.isGuiding==true then
    --     local function confirmFunc()
    --         self:disposeActionLayer()
    --         self:disposeRewardLayer()
    --         -- 引导下一步
    --         if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
    --             if otherGuideMgr.curStep==63 then
    --                 otherGuideMgr:toNextStep(64)
    --             end
    --         end
    --     end
    --     local confirmItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",confirmFunc,nil,getlocal("confirm"),23)
    --     local confirmBtn=CCMenu:createWithItem(confirmItem)
    --     confirmBtn:setPosition(ccp(G_VisibleSizeWidth/2,150))
    --     confirmBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    --     rewardLayer:addChild(confirmBtn,2)
    -- end

    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,sid,order)
        if parent then
            local color=1
            local colorMap = {"white","green","blue","purple","yellow"}
            local particleName="public/superEquip/superEquipGet"..colorMap[color]..".plist"
            local starParticleS=CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.rewardParticleTb,starParticleS)
        end
    end

    local function showReward()
        if self.shadeLayer then
            do return end
        end
        local function touchHandler()
        end
        local clipperW=self.actionBg:getContentSize().width*self.actionBg:getScaleX()
        local clipperH=G_VisibleSizeHeight --self.actionBg:getContentSize().height*self.actionBg:getScaleY()
        local shadeLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(3,3,4,4),touchHandler)
        shadeLayer:setOpacity(180)
        shadeLayer:setAnchorPoint(ccp(0.5,1))
        shadeLayer:setTouchPriority(-(self.layerNum-1)*20-3)
        shadeLayer:setContentSize(CCSizeMake(clipperW,clipperH))
        shadeLayer:setPosition(self.actionBg:getPosition())
        self.shadeLayer=shadeLayer
        self.rewardLayer:addChild(shadeLayer,1)

        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward("alienArms",true)
            rewardData = FormatItem(rewardData)
            rewardData = rewardData[1]
            local shenHedescLb=GetTTFLabel(getlocal("sh_alienArms_get_tips",{numIndex,rewardData.name}),22)
            shenHedescLb:setAnchorPoint(ccp(0.5,0.5))
            shenHedescLb:setPosition(ccp(clipperW*0.5,clipperH-55))
            shenHedescLb:setColor(G_ColorYellowPro)
            shadeLayer:addChild(shenHedescLb)
        end

        local function showEnd()
            -- if otherGuideMgr.isGuiding==true then
            --     do return end
            -- end
            self:disposeActionLayer()
            self.showFlag=true
        end
        local posCfg,iconSc
        local itemLen = SizeOfTable(item)
        if itemLen==1 then
            posCfg = {{G_VisibleSizeWidth/2,G_VisibleSizeHeight/2}}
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
        local skillIdTb = {}

        for k,v in pairs(item) do
            local mIcon=G_getItemIcon(v,100,true,layerNum)
            mIcon:setTouchPriority(-(layerNum-1)*20-5)
            -- 装备名称
            local skillNameLb=GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            skillNameLb:setAnchorPoint(ccp(0.5,1))
            skillNameLb:setPosition(ccp(mIcon:getContentSize().width/2,-5))
            mIcon:addChild(skillNameLb,2)

            local numLb = GetTTFLabel("x"..v.num,23)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(mIcon:getContentSize().width-8,8)
            mIcon:addChild(numLb,3)

            table.insert(skillIdTb,v.key)
            mIcon:setTag(index)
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
                    showBgParticle(self.rewardLayer,ccp(icon:getPosition()),skillIdTb[tag],10+tag)

                    local bigReward = FormatItem(alienArmsCfg.kexuan,nil,true)[alienArmsVoApi:getChooseIdx()]
                    if bigReward and bigReward.type == v.type and bigReward.key == v.key and bigReward.num == v.num then
                        G_addOneEff(mIcon,ccp(-20,-20),10,"alienArms_itemEff",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.2})
                    end
                end
                local callFunParticle = CCCallFuncN:create(addParticle)
                local iconAcArr=CCArray:create()
                iconAcArr:addObject(moveAndScaleSpawn)
                iconAcArr:addObject(callFunParticle)
                index = index + 1
                if k==itemLen then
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

function alienArmsResDialogTab1:tick()
    if(base.serverTime==G_getWeeTs(base.serverTime))then
        self:update()
    end
end

--抽取一次后刷新显示
function alienArmsResDialogTab1:update()
    self.baodiLb:setString(alienArmsVoApi:getBaodiStr())
    for index=1,2 do
        local freeIcon=self.freeIconTb[index][1]
        local oneBtn=self.freeBtnTb[index][1]
        local manyBtn=self.freeBtnTb[index][2]
        local lbTb=self.costLbTb[index]
        local freeTipSp=tolua.cast(self.freeTipSpTb[index],"CCSprite")
        for i=1,2 do
            local own=alienArmsVoApi:getCoinNum(index,i)
            local lotteryBtn=self.freeBtnTb[index][i]
            local costIcon=self.freeIconTb[index][i]
            local lb=lbTb[i]
            lb=tolua.cast(lb,"CCLabelTTF")
            if(lb)then
                local cost=alienArmsVoApi:getLotteryCost(index,i)-- 获取当前使用稀土/钻石第i次抽取的消耗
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
                            local btnStr=getlocal("alienArms_lottery_btn2",{alienArmsVoApi:getLotteryCfgNum(index,i)})
                            if base.harmonyversion==1 then
                                btnStr=getlocal("sh_planeSkill__getBtn",{alienArmsVoApi:getLotteryCfgNum(index,i)})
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
                        local btnStr=getlocal("alienArms_lottery_btn1",{alienArmsVoApi:getLotteryCfgNum(index,i)})
                        if base.harmonyversion==1 then
                            btnStr=getlocal("sh_planeSkill__getBtn",{alienArmsVoApi:getLotteryCfgNum(index,i)})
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

function alienArmsResDialogTab1:refreshReward()
    self.rewardNode:removeAllChildrenWithCleanup(true)
    self.choosedItem = G_addItem(self.rewardNode,self.layerNum,ccp(106,140),100,FormatItem(alienArmsCfg.kexuan,nil,true)[alienArmsVoApi:getChooseIdx()],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    local function showChoose()
        require "luascript/script/game/scene/gamedialog/alienArms/alienArmsResChooseSD"
        local td = alienArmsResChooseSD:new()
        local initData = {layerNum = self.layerNum+1, parent=self, titleStr = getlocal("ac_concharge_lab2"), width = 540, height = 500}
        td:init(initData)
    end
    G_addBtn(self.rewardNode,self.layerNum,ccp(146,180),"","newUI_replaceFlag.png","newUI_replaceFlag.png",showChoose,{anchorCcp=ccp(0.5,0.5)})
end

function alienArmsResDialogTab1:disposeRewardLayer()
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
    self.showFlag=false
end

function alienArmsResDialogTab1:disposeActionLayer()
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

function alienArmsResDialogTab1:dispose()
    self:disposeActionLayer()
    self:disposeRewardLayer()
    eventDispatcher:removeEventListener("alienArms.selectRes",self.eventHandler)

    self.freeFlag = nil
    self.freeBtnItem = nil
    self.freeBtnItemxitu = nil
    self.lastGetType = nil--上一次抽取的消费方式
    self.lastGetIndex= nil--上一次抽取的index
    self.costLbTb={}
    self.showFlag=false
    self.freeIconTb={}
    self.freeBtnTb={}
    self.freeTipSpTb={}
    self.rewardParticleTb=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/acWqyf2.plist")
    spriteController:removeTexture("public/acWqyf2.png")

    spriteController:removeTexture("public/acWqyf_bkg.jpg")
end