
-- 贸易战 军团掠夺结算小界面
tradeWarAllianceRobResultSD=newSmallDialog:new()

function tradeWarAllianceRobResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/crossDrill/crossDrillImage2")
    return nc
end

function tradeWarAllianceRobResultSD:disposeOther()

    G_rp("public/crossDrill/crossDrillImage2")
    G_rj("public/tradeWar/tradeWar_result_bg"..self:getWin()..".png")

end

function tradeWarAllianceRobResultSD:initOtherParams(params)
    if params and params.resultData then
        self.resultData = params.resultData
    end
end

function tradeWarAllianceRobResultSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtn:removeFromParentAndCleanup(true)

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    layer:setPosition(0,0)
    self.bgLayer:addChild(layer)

    local isRecord = self.resultData.isReplay or false

    G_addSp_noPlist(layer, "public/tradeWar/tradeWar_result_bg"..self:getWin()..".png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5,0.5), childNum=0})

    local startPosY = self.dialogHeight - 95

    local lineSp = CCSprite:createWithSpriteFrameName("crossDrill_resultLine"..self:getWin()..".png")
    lineSp:setPosition(self.dialogWidth/2,startPosY)
    layer:addChild(lineSp,5)

    local flagSp = CCSprite:createWithSpriteFrameName("crossDrill_resultHeader"..self:getWin()..".png")
    flagSp:setAnchorPoint(ccp(0.5,0.5))
    flagSp:setPosition(self.dialogWidth/2,startPosY-10+flagSp:getContentSize().height/2)
    layer:addChild(flagSp,4)

    if isRecord ~= true then
        self:initFlagAction(flagSp)
    end

    local lightSp = CCSprite:createWithSpriteFrameName("crossDrill_resultLight"..self:getWin()..".png")
    lightSp:setAnchorPoint(ccp(0.5,0))
    lightSp:setPosition(self.dialogWidth/2,self.dialogHeight)
    layer:addChild(lightSp,3)

    local topBgSp = G_addSp(layer, ccp(self.dialogWidth/2,startPosY), "tradeWar_result_userBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(topBgSp, getCenterPoint(topBgSp), "tradeWar_result_vs.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    startPosY = G_getPy(topBgSp) - G_getH(topBgSp) - 5

    local params = {}
    params.headWidth = 70
    params.posX = 10
    params.posY = G_getH(topBgSp)/2 + params.headWidth / 2
    params.parent = topBgSp
    params.pic = playerVoApi:getPic()
    local photoBoxTb = playerVoApi:getPicOther()
    params.border = photoBoxTb==nil and "" or photoBoxTb[1]
    params.add = photoBoxTb==nil and "" or photoBoxTb[2]
    G_addPhotoCommon(params)

    G_addWrapLb(topBgSp, ccp(85, params.posY), "S-"..base.curZoneID, G_getLS(19,16), 120,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
    G_addWrapLb(topBgSp, ccp(85, params.posY-params.headWidth/2), playerVoApi:getPlayerName(), G_getLS(19,16), 120,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=1})

    local enemyData = self.resultData.userInfo
    local params2 = {}
    params2.headWidth = params.headWidth
    params2.posX = G_getW(topBgSp) - 10 - params2.headWidth
    params2.posY = params.posY
    params2.parent = topBgSp
    params2.pic = enemyData.pic or 201
    params2.border = enemyData.bpic or ""
    params2.add = enemyData.apic or ""
    G_addPhotoCommon(params2)

    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)-85, params2.posY), "S-"..enemyData.zid, G_getLS(19,16), 120, {anchorCcp=ccp(1,1),lbType="right",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)-85, params2.posY-params2.headWidth/2), enemyData.nickname or "", G_getLS(19,16), 120,{anchorCcp=ccp(1,1),lbType="right",lbTypeV="top",childNum=1})

    local function playBattleHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local troopIdx = tag - 10
        self:playBattleHandler(troopIdx)
    end

    local rowHeight = 52
    for i = 1, 3, 1 do
        
        local rowBgSp = G_addSp(layer, ccp(self.dialogWidth/2,startPosY), "tradeWar_result_rowBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

        startPosY = startPosY - rowHeight

        -- 我方结果
        local isWin = self.resultData.br[i] or 0
        -- 对方结果
        local vsWin = 1 - isWin

        G_addLb(rowBgSp, ccp(20, G_getH(rowBgSp)/2), i, 20, {anchorCcp=ccp(0.5,0.5), childNum=1})

        G_addWrapLb(rowBgSp, ccp(120, G_getH(rowBgSp)/2), getlocal("oceanExpedition_battle_result_"..(2-isWin)), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

        G_addSp(rowBgSp, ccp(G_getW(rowBgSp)/2, G_getH(rowBgSp)/2), "tradeWar_play.png", {layerNum=self.layerNum, touchNum=6, callFun=playBattleHandler, tag=10+i, anchorCcp=ccp(0.5,0.5), childNum=1})

        G_addWrapLb(rowBgSp, ccp(G_getW(rowBgSp)-120, G_getH(rowBgSp)/2), getlocal("oceanExpedition_battle_result_"..(2-vsWin)), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
    end

    startPosY = startPosY - 10

    local rwdTitleLb = G_addWrapLb(layer, ccp(self.dialogWidth/2, startPosY), getlocal("tradeWar_robReward"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=1})

    local rwdBgSp = G_addScale9Sp(layer, ccp(self.dialogWidth/2,G_getPy(rwdTitleLb)-G_getH(rwdTitleLb)-5), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(self.dialogWidth-20, 100), {anchorCcp=ccp(0.5,1), childNum=1})

    local rwdTb = FormatItem(self.resultData.rw, nil, true)
    if #rwdTb > 0 then
        G_addRewardListTableView(rwdBgSp,CCSizeMake(G_getW(rwdBgSp),G_getH(rwdBgSp)),ccp(0,0),self.layerNum,rwdTb,{isShowFDJ=true,isShowNum=true,cellWidth=G_getH(rwdBgSp)})
    else
        G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2,G_getH(rwdBgSp)/2), getlocal("alliance_info_content"), G_t4, 200, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=G_ColorWhite})
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local btnItem, btnMenu = G_addBtn(layer, self.layerNum, ccp(0,0), getlocal("confirm"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=8})
    btnItem:setPosition(self.dialogWidth/2, 40)
end

function tradeWarAllianceRobResultSD:initFlagAction(flagSp)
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

function tradeWarAllianceRobResultSD:getWin()
    return self.resultData.win
end

function tradeWarAllianceRobResultSD:playBattleHandler(troopIdx)
    tradeWarVoApi:playRecordBattle(self.resultData.id,troopIdx)
end

