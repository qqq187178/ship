
-- 大洋牛仔 结算小面板
boatRaceResultSD=smallDialog:new()
function boatRaceResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/killRace/killRaceImage.plist")
    spriteController:addTexture("public/killRace/killRaceImage.pvr.ccz")
    return nc
end

function boatRaceResultSD:init(layerNum,parent,closeCallBack)

    self.layerNum=layerNum
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCSprite:createWithSpriteFrameName("boatRace_resultBg.png",function()end)
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogWidth = dialogBg:getContentSize().width
    self.dialogHeight = dialogBg:getContentSize().height

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local isWin = boatRaceVoApi:checkLastRaceIsWin()

    local titleBg = CCSprite:createWithSpriteFrameName("killRace_marry_title.png")
    titleBg:setAnchorPoint(ccp(0.5,0))
    titleBg:setPosition(self.dialogWidth/2,self.dialogHeight+20)
    dialogBg:addChild(titleBg)

    local leftFlagPic = "boatRace_resultLose.png"
    local resultStr = getlocal("oceanExpedition_battle_result_2")
    local titleStr = getlocal("boatRace_betLose")
    if isWin==true then
        local lSignSp = CCSprite:createWithSpriteFrameName("killRace_grade_up_sign.png")
        lSignSp:setAnchorPoint(ccp(1,0.5))
        lSignSp:setPosition(titleBg:getPositionX()-40,titleBg:getPositionY()+titleBg:getContentSize().height/2-3)
        dialogBg:addChild(lSignSp)

        local rSignSp = CCSprite:createWithSpriteFrameName("killRace_grade_up_sign.png")
        rSignSp:setAnchorPoint(ccp(0,0.5))
        rSignSp:setPosition(titleBg:getPositionX()+40,lSignSp:getPositionY())
        rSignSp:setFlipX(true)
        dialogBg:addChild(rSignSp)

        leftFlagPic = "boatRace_resultSuccess.png"
        titleStr = getlocal("boatRace_betSuccess")
        resultStr = getlocal("oceanExpedition_battle_result_1")
    end

    local titleLb=GetTTFLabel(titleStr,G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2)
    titleBg:addChild(titleLb)

    local leftFlagSp = CCSprite:createWithSpriteFrameName(leftFlagPic)
    leftFlagSp:setAnchorPoint(ccp(0,1))
    leftFlagSp:setPosition(0,self.dialogHeight)
    dialogBg:addChild(leftFlagSp)

    local myBetBoat,myBetNum = boatRaceVoApi:getMyBetBoatId()
    local leftFlagLb=GetTTFLabel(resultStr,G_getLS(22,18))
    leftFlagLb:setAnchorPoint(ccp(0,1))
    leftFlagLb:setPosition(21,leftFlagSp:getContentSize().height-18)
    leftFlagSp:addChild(leftFlagLb)
    
    local betIdLb=GetTTFLabel("0"..myBetBoat,50)
    betIdLb:setAnchorPoint(ccp(0,1))
    betIdLb:setPosition(leftFlagLb:getPositionX(),leftFlagLb:getPositionY()-leftFlagLb:getContentSize().height+3)
    leftFlagSp:addChild(betIdLb)

    local boatSp = CCSprite:createWithSpriteFrameName("boatRace_"..myBetBoat..".png")
    boatSp:setAnchorPoint(ccp(0.5,0))
    boatSp:setPosition(98,25)
    dialogBg:addChild(boatSp) 
    boatSp:setRotation(37)

    local iconHeight = 60
    local rewardTb = boatRaceVoApi:getMyReward()
    for k,v in pairs(rewardTb) do
        local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0,1))
        iconSp:setPosition(self.dialogWidth/2-G_getLS(0,55),self.dialogHeight-15-(10+iconHeight)*(k-1))
        dialogBg:addChild(iconSp)

        local fontWith = self.dialogWidth - iconSp:getPositionX() - iconHeight - 20
        local nameLb = GetTTFLabelWrap(v.name,G_getLS(22,16),CCSizeMake(fontWith,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(iconSp:getPositionX()+iconHeight+10,iconSp:getPositionY())
        nameLb:setColor(G_subTitleColor)
        dialogBg:addChild(nameLb)

        local numLb = GetTTFLabelWrap("x"..v.num,G_getLS(22,16),CCSizeMake(fontWith,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        numLb:setAnchorPoint(ccp(0,0))
        numLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconHeight)
        dialogBg:addChild(numLb)
    end

    local betNumBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    betNumBg:setAnchorPoint(ccp(0,0))
    betNumBg:setPosition(self.dialogWidth/2-G_getLS(0,55)-35,15)
    betNumBg:setScaleX((self.dialogWidth-betNumBg:getPositionX())/betNumBg:getContentSize().width)
    betNumBg:setScaleY(0.95)
    dialogBg:addChild(betNumBg)

    local betNumLb = GetTTFLabelWrap(getlocal("boatRace_betLast",{myBetNum or 0}),G_getLS(22,18),CCSizeMake(self.dialogWidth-betNumBg:getPositionX(),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    betNumLb:setAnchorPoint(ccp(0.5,0.5))
    betNumLb:setPosition(betNumBg:getPositionX()+(self.dialogWidth-betNumBg:getPositionX())/2,betNumBg:getPositionY()+betNumBg:getContentSize().height/2*0.95)
    dialogBg:addChild(betNumLb)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        local function getCallBack(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                for k,v in pairs(rewardTb) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                end
                G_showRewardTip(rewardTb, true)
                self:closeNew()
            elseif sData.ret==(-9417) then
                self.closeFlag = true
                self:closeNew()
            end
        end
        socketHelper:boatRaceReward(getCallBack,isWin==true and 1 or 0,boatRaceVoApi:getRaceId(),boatRaceVoApi:getMyBetBoatId())
    end
    local sureItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",sureHandler,nil,getlocal("daily_scene_get"),26)
    sureItem:setAnchorPoint(ccp(0.5,1))
    sureItem:setPosition(self.dialogWidth/2,-80)

    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(sureMenu)

    local lastRaceSpeedTimesLb = GetTTFLabelWrap(getlocal("boatRace_lastSpeedUpTimes",{boatRaceVoApi:getLastRaceSpeedTimes()}),22,CCSizeMake(self.dialogWidth/2-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    lastRaceSpeedTimesLb:setAnchorPoint(ccp(0.5,1))
    lastRaceSpeedTimesLb:setPosition(self.dialogWidth/4,-10)
    dialogBg:addChild(lastRaceSpeedTimesLb)

    local lastRaceTroubleTimesLb = GetTTFLabelWrap(getlocal("boatRace_lastTroubleTimes",{boatRaceVoApi:getLastRaceTroubleTimes()}),22,CCSizeMake(self.dialogWidth/2-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    lastRaceTroubleTimesLb:setAnchorPoint(ccp(0.5,1))
    lastRaceTroubleTimesLb:setPosition(self.dialogWidth*3/4,-10)
    dialogBg:addChild(lastRaceTroubleTimesLb)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2, 2, 2, 2),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    touchDialogBg:setOpacity(180)
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function boatRaceResultSD:closeNew()
    if self.closeCallBack then
        self.closeCallBack(self.closeFlag)
    end
    self:close()
end

function boatRaceResultSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/killRace/killRaceImage.plist")
    spriteController:removeTexture("public/killRace/killRaceImage.pvr.ccz")
end




