
-- 王者之争3v3 荣誉对决 战斗结算小界面
trioWarBattleResultSD=newSmallDialog:new()

function trioWarBattleResultSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/crossDrill/crossDrillImage2")
    return nc
end

function trioWarBattleResultSD:disposeOther()

    G_rp("public/crossDrill/crossDrillImage2")
    G_rj("public/tradeWar/tradeWar_result_bg"..self:getWin()..".png")

end

function trioWarBattleResultSD:initOtherParams(params)
    if params and params.resultData then
        self.resultData = params.resultData
    end
end

function trioWarBattleResultSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtn:removeFromParentAndCleanup(true)

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    layer:setPosition(0,0)
    self.bgLayer:addChild(layer)

    local isRecord = self.resultData.isReplay == true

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

    local topBgSp = G_addSp(layer, ccp(self.dialogWidth/2,startPosY), "trioWar_vsBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    local vsSp = G_addSp(topBgSp, ccp(G_getW(topBgSp)/2,75), "trioWar_vs.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    startPosY = G_getPy(topBgSp) - G_getH(topBgSp) - 5

    G_addWrapLb(topBgSp, ccp(90, G_getPy(vsSp)), self.resultData.myName, G_getLS(20,16), 180, {anchorCcp=ccp(0.5,0.5),lbType="center", lbTypeV="center", childNum=1})

    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)-90, G_getPy(vsSp)), self.resultData.enemyName, G_getLS(20,16), 180, {anchorCcp=ccp(0.5,0.5),lbType="center", lbTypeV="center", childNum=1})
    
    local myStarSp = G_addSp(topBgSp, ccp(60, 15), "newUI_star.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
    local preScoreLb1 = G_addLb(topBgSp, ccp(G_getPx(myStarSp)+30, G_getPy(myStarSp)), self.resultData.myScore, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})
    local diffScore1 = self.resultData.myScoreDiff
    local diffScoreStr1 = diffScore1 >= 0 and "+"..diffScore1 or diffScore1
    local diffScoreLb1 = G_addLb(topBgSp, ccp(G_getPx(preScoreLb1)+G_getW(preScoreLb1)+5, G_getPy(preScoreLb1)), diffScoreStr1, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=(diffScore1 >= 0 and G_ColorEquipGreen or G_ColorRedFlower)})

    local enemyStarSp = G_addSp(topBgSp, ccp(380, G_getPy(myStarSp)), "newUI_star.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
    local preScoreLb2 = G_addLb(topBgSp, ccp(G_getPx(enemyStarSp)+30, G_getPy(enemyStarSp)), self.resultData.enemyScore, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})
    local diffScore2 = self.resultData.enemyScoreDiff
    local diffScoreStr2 = diffScore2 >= 0 and "+"..diffScore2 or diffScore2
    local diffScoreLb2 = G_addLb(topBgSp, ccp(G_getPx(preScoreLb2)+G_getW(preScoreLb2)+5, G_getPy(preScoreLb2)), diffScoreStr2, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=(diffScore2 >= 0 and G_ColorEquipGreen or G_ColorRedFlower)})

    local cellWidth = G_getW(layer)
    local cellHeight = 50
    local dataList = self.resultData.br or {1,1,1,1,1,1,1,1,1,1}
    local cellNum = #dataList
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            
            if cellData then

                local rowBgSp = G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "trioWar_resultCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            
                G_addLb(rowBgSp, ccp(20, G_getH(rowBgSp)/2), cellIdx, 20, {anchorCcp=ccp(0.5,0.5), childNum=1})

                local winFlag = cellData == 0 and 2 or 1
                G_addLb(rowBgSp, ccp(120, G_getH(rowBgSp)/2), getlocal("oceanExpedition_battle_result_"..winFlag), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

                G_addLb(rowBgSp, ccp(420, G_getH(rowBgSp)/2), getlocal("oceanExpedition_battle_result_"..(3-winFlag)), 20, {anchorCcp=ccp(0.5,0.5), childNum=1})

                local function clickHandler(tag)
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local troopIdx = tag - 10
                        self:playBattleHandler(troopIdx)
                    end
                end
                local btnItem, btnMenu = G_addBtn(rowBgSp, self.layerNum, ccp(0,0), nil, "trioWar_play.png","trioWar_play.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3, tag=cellIdx+10})
                btnItem:setPosition(260, G_getH(rowBgSp)/2)

            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,G_getPy(topBgSp)-G_getH(topBgSp)-83),nil)
    listTv:setPosition(0,80)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    local function btnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addBtn(layer, self.layerNum, ccp(G_getW(layer)/2,40), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
end

function trioWarBattleResultSD:initFlagAction(flagSp)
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

function trioWarBattleResultSD:getWin()
    return self.resultData.win
end

function trioWarBattleResultSD:playBattleHandler(troopIdx)
    local function rCallBack(report)
        local battleData={data={report=report},isAttacker=self.resultData.rType==1,isReplay=true}
        battleScene:initData(battleData)
    end
    trioWarVoApi:requestRecordDetailData(rCallBack,self.resultData.rid,troopIdx)
end

