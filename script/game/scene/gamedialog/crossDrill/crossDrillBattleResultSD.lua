
-- 跨服军演 战斗结算面板
crossDrillBattleResultSD=smallDialog:new()
function crossDrillBattleResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 540
    nc.dialogHeight = 830

    G_ap("public/crossDrill/crossDrillImage2")
    return nc
end

function crossDrillBattleResultSD:init(layerNum,parent,closeCallBack,resultData,isRecord,oldRank)

    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    self.resultData = resultData
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/crossDrill/banner/crossDrill_resultBg"..self:getWin()..".jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(self.dialogWidth/2,self.dialogHeight)
    self.bgLayer:addChild(towerBg)

    local function operatorHandler(troopIdx)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:playBattleHandler(troopIdx)
    end

    local startPosY = self.dialogHeight - 95

    local lineSp = CCSprite:createWithSpriteFrameName("crossDrill_resultLine"..self:getWin()..".png")
    lineSp:setPosition(self.dialogWidth/2,startPosY)
    self.bgLayer:addChild(lineSp,5)

    local flagSp = CCSprite:createWithSpriteFrameName("crossDrill_resultHeader"..self:getWin()..".png")
    flagSp:setAnchorPoint(ccp(0.5,0.5))
    flagSp:setPosition(self.dialogWidth/2,startPosY-10+flagSp:getContentSize().height/2)
    self.bgLayer:addChild(flagSp,4)

    if isRecord ~= true then
        self:initFlagAction(flagSp)
    end

    local lightSp = CCSprite:createWithSpriteFrameName("crossDrill_resultLight"..self:getWin()..".png")
    lightSp:setAnchorPoint(ccp(0.5,0))
    lightSp:setPosition(self.dialogWidth/2,self.dialogHeight)
    self.bgLayer:addChild(lightSp,3)

    local endPosY = 100
    local cellHeight = (startPosY-endPosY)/3
    for troopIdx = 1, 3, 1 do

        local headBg = CCSprite:createWithSpriteFrameName("newUI_titleBkg1.png")
        headBg:setAnchorPoint(ccp(0.5,1))
        headBg:setPosition(self.dialogWidth/2,startPosY)
        headBg:setScaleX(530/headBg:getContentSize().width)
        self.bgLayer:addChild(headBg)
        startPosY = startPosY - cellHeight

        local headLb = GetTTFLabelWrap(getlocal("world_war_battle_num_"..troopIdx),G_getLS(20,16),CCSizeMake(190,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        headLb:setPosition(getCenterPoint(headBg))
        headLb:setScaleX(1/(530/headBg:getContentSize().width))
        headBg:addChild(headLb)

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("crossDrill_resultCell"..self:getWin(troopIdx)..".png",CCRect(0,0,525,10),function()end)
        cellBg:setContentSize(CCSizeMake(cellBg:getContentSize().width,cellHeight-headBg:getContentSize().height))
        cellBg:setAnchorPoint(ccp(0.5,1))
        cellBg:setPosition(self.dialogWidth/2,headBg:getPositionY()-headBg:getContentSize().height)
        self.bgLayer:addChild(cellBg)

        local playItem=GetButtonItem6("crossDrill_play.png",operatorHandler)
        playItem:setAnchorPoint(ccp(0.5,1))
        playItem:setPosition(cellBg:getContentSize().width/2,cellBg:getContentSize().height/2)

        local operatorBtn=CCMenu:createWithItem(playItem)
        operatorBtn:setPosition(0,0)
        operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        cellBg:addChild(operatorBtn,2)
        playItem:setTag(troopIdx)

        local cellWinLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_"..(2-self:getWin(troopIdx))),G_getLS(26,18),CCSizeMake(90,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        cellWinLb:setPosition(playItem:getPositionX(),playItem:getPositionY()+28)
        cellWinLb:setColor(self:getWin(troopIdx)==1 and G_strongWarningColor or G_ColorGray)
        cellBg:addChild(cellWinLb)

        for cellIdx = 1, 2, 1 do
            local fleetPosX = cellIdx == 1 and 5 or 320
            local fleetPosY = cellBg:getContentSize().height - 10
            local fleetInfo = self:getTroop(cellIdx,troopIdx)
            local fleetWidth = 65
            for k, v in pairs(fleetInfo) do
                local fleetSp,fleetNumLb = nil, nil
                if v[1] and v[2] then
                    fleetSp = tankVoApi:getFleetPicSp(v[1],nil,4)
                    fleetNumLb = GetTTFLabelWrap(v[2],20,CCSizeMake(fleetWidth,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
                else
                    fleetSp = CCSprite:createWithSpriteFrameName("crossDrill_empty.png")
                end
                fleetSp:setAnchorPoint(ccp(0,1))
                fleetSp:setPosition(fleetPosX+((k-1)%3)*(fleetWidth+5),fleetPosY)
                fleetSp:setScale(fleetWidth/fleetSp:getContentSize().width)
                cellBg:addChild(fleetSp,1)

                if fleetNumLb then
                    fleetNumLb:setAnchorPoint(ccp(1,0))
                    fleetNumLb:setPosition(fleetSp:getPositionX()+fleetSp:getContentSize().width*fleetSp:getScale()-5,fleetSp:getPositionY()-fleetSp:getContentSize().height*fleetSp:getScale()+3)
                    cellBg:addChild(fleetNumLb,2)
                end

                if k == 3 then
                    fleetPosY = fleetPosY - 20 - fleetWidth
                end
            end
        end
    end

    local function close()
        self:close()
    end

    local okItem=GetButtonItem6("newUI_btn2.png",close,getlocal("confirm"),G_getLS(23,18))
    okItem:setPosition(self.dialogWidth/2,50)

    local operatorBtn=CCMenu:createWithItem(okItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(operatorBtn,3)

    if isRecord ~= true then

        local myGradeSp = CCSprite:createWithSpriteFrameName(crossDrillVoApi:getGradeIconPic(crossDrillVoApi:getMyGrade()))
        myGradeSp:setAnchorPoint(ccp(0,0))
        myGradeSp:setPosition(10,okItem:getPositionY()+5)
        myGradeSp:setScale(30/myGradeSp:getContentSize().height)
        self.bgLayer:addChild(myGradeSp)

        local fontLb = GetTTFLabel(":",20)
        fontLb:setAnchorPoint(ccp(0,0.5))
        fontLb:setPosition(myGradeSp:getPositionX()+myGradeSp:getContentSize().width*myGradeSp:getScale()+5,myGradeSp:getPositionY()+myGradeSp:getContentSize().height/2*myGradeSp:getScale())
        self.bgLayer:addChild(fontLb)

        local changeArrowSp = CCSprite:createWithSpriteFrameName("crossDrill_arrow1.png")
        changeArrowSp:setAnchorPoint(ccp(0,0.5))
        changeArrowSp:setPosition(fontLb:getPositionX()+fontLb:getContentSize().width+5,fontLb:getPositionY())
        changeArrowSp:setScale(0.6)
        self.bgLayer:addChild(changeArrowSp)

        local myRankLb1 = GetTTFLabel(oldRank-crossDrillVoApi:getMyRank(),20)
        myRankLb1:setAnchorPoint(ccp(0,0.5))
        myRankLb1:setPosition(changeArrowSp:getPositionX()+changeArrowSp:getContentSize().width*changeArrowSp:getScale()+5,changeArrowSp:getPositionY())
        self.bgLayer:addChild(myRankLb1)

        local coinSp = crossDrillVoApi:getCoinSp()
        coinSp:setAnchorPoint(ccp(0,0.5))
        coinSp:setPosition(myGradeSp:getPositionX()-8,okItem:getPositionY()-22)
        coinSp:setScale(40/coinSp:getContentSize().height)
        self.bgLayer:addChild(coinSp)

        local fontLb1 = GetTTFLabel(":",20)
        fontLb1:setAnchorPoint(ccp(0,0.5))
        fontLb1:setPosition(coinSp:getPositionX()+coinSp:getContentSize().width*coinSp:getScale()+3,coinSp:getPositionY())
        self.bgLayer:addChild(fontLb1)

        local changeArrowSp = CCSprite:createWithSpriteFrameName("crossDrill_arrow1.png")
        changeArrowSp:setAnchorPoint(ccp(0,0.5))
        changeArrowSp:setPosition(fontLb1:getPositionX()+fontLb1:getContentSize().width+5,fontLb1:getPositionY())
        changeArrowSp:setScale(0.6)
        self.bgLayer:addChild(changeArrowSp)

        local oldOutPut = crossDrillVoApi:getCoinOutput(oldRank)
        local newOutPut = crossDrillVoApi:getCoinOutput()
        local coinGetLb = GetTTFLabel((newOutPut-oldOutPut)..getlocal("schedule_hours"),G_getLS(20,16))
        coinGetLb:setAnchorPoint(ccp(0,0.5))
        coinGetLb:setPosition(changeArrowSp:getPositionX()+changeArrowSp:getContentSize().width*changeArrowSp:getScale()+5,changeArrowSp:getPositionY())
        self.bgLayer:addChild(coinGetLb)
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function crossDrillBattleResultSD:getWin(cellIdx)
    if cellIdx then
        return self.resultData.bresult.br[cellIdx] or 0
    else
        return self.resultData.bresult.win
    end
end

function crossDrillBattleResultSD:initFlagAction(flagSp)
    local flagActionSp = CCSprite:createWithSpriteFrameName("crossDrill_resultAction"..self:getWin().."1.png")
    flagActionSp:setPosition(flagSp:getContentSize().width/2,flagSp:getContentSize().height/2)
    flagActionSp:setScale(2)
    G_setBlendFunc(flagActionSp, GL_SRC_ALPHA, GL_ONE)
    flagSp:addChild(flagActionSp,1)

    local perTime = 0.1
    local flagAction = G_getImageSequenceAnimate("crossDrill_resultAction"..self:getWin(),1,10,perTime,true)
    flagActionSp:runAction(flagAction)

    if self:getWin() == 1 then
        flagSp:setScale(5)
        flagSp:setOpacity(0)

        local scale1 = CCScaleTo:create(perTime*5, 0.95, 0.95)
        local fade1 = CCFadeTo:create(perTime*5, 255)
        local scale2 = CCScaleTo:create(perTime*2, 1, 1)
        local spawn = CCSpawn:createWithTwoActions(scale1,fade1)
        local seq = CCSequence:createWithTwoActions(spawn,scale2)
        flagSp:runAction(seq)
    else
        flagSp:setScale(0)
        flagSp:setOpacity(0)

        local scale1 = CCScaleTo:create(perTime*5, 1.1, 1.1)
        local scale2 = CCScaleTo:create(perTime*2, 1, 1)
        local fade2 = CCFadeTo:create(perTime*2, 255)
        local spawn = CCSpawn:createWithTwoActions(scale2,fade2)
        local seq = CCSequence:createWithTwoActions(scale1,spawn)
        flagSp:runAction(seq)
    end
end

function crossDrillBattleResultSD:getTroop(cellIdx,troopIdx)
    return self.resultData.allTroop[cellIdx][troopIdx]
end

function crossDrillBattleResultSD:playBattleHandler(troopIdx)
    crossDrillVoApi:showReportBattle(self.resultData.bresult.id,troopIdx,self.layerNum+1)
end

function crossDrillBattleResultSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/crossDrill/crossDrillImage2")
end




