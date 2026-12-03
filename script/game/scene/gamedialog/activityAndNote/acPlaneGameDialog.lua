
acPlaneGameDialog=commonDialog:new()

function acPlaneGameDialog:new()
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self

    G_ap("public/fleetgo", 1, true)
    G_ap("public/acPlaneGame/acPlaneGame")
    G_ap("public/acPlaneGame/acPlaneGame2")

    return nc
end

function acPlaneGameDialog:dispose()
    acPlaneGameSoundMag:stopAllSound()
    PlayBackGroundEffect(audioCfg.backGround)
    G_rp("public/fleetgo")
    G_rp("public/acPlaneGame/acPlaneGame")
    G_rp("public/acPlaneGame/acPlaneGame2")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acPlaneGameDialog:initTableView()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            local acVo=acPlaneGameVoApi:getAcVo()
            acVo:updateData(sData.data.planegame)

            self:initMainUI()
        end
    end
    socketHelper:planegame_refresh(callback)
end

function acPlaneGameDialog:initMainUI()
    if self.bgLayer==nil then
        self:close()
        return 
    end
    if self.panel then
        self.panel:stopAllActions()
        self.panel:removeFromParentAndCleanup(true)
        self.panel=nil
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0,0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)

    self.acVo=acPlaneGameVoApi:getAcVo()
    self.acCfg=self.acVo.acCfg

    G_addSp_noPlist(self.panel, "public/acPlaneGame/acPlaneGameBkg.jpg", ccp(0, G_SH-80), {anchorCcp=ccp(0, 1), childNum=1})

    local shipBkg=G_addSp(self.panel, ccp(G_SW*0.5, 0), "acPlaneGame2_bkg1.png", {anchorCcp=ccp(0.5,0)})
    local up=CCMoveBy:create(1.5,CCPointMake(0,15))
    local down=CCMoveBy:create(1.5,CCPointMake(0,-15))
    local seq=CCSequence:createWithTwoActions(up,down)
    shipBkg:runAction(CCRepeatForever:create(seq))

    local shipSp=G_addSp(self.panel, ccp(G_SW*0.5, 110), "acPlaneGame2_plane.png", {anchorCcp=ccp(0.5,0)})
    local up=CCMoveBy:create(1.5,CCPointMake(0,15))
    local down=CCMoveBy:create(1.5,CCPointMake(0,-15))
    local seq=CCSequence:createWithTwoActions(up,down)
    shipSp:runAction(CCRepeatForever:create(seq))

    G_addOneEff(self.panel, ccp(0,0), 10, "acPlaneGame_mainUI_effa", {anchorCcp=ccp(0,0), scale=2, delay = 0.1,isblend=false, childNum=200})
    G_addOneEff(self.panel, ccp(0,G_SH-80), 10, "acPlaneGame_mainUI_effb", {anchorCcp=ccp(0,1), scale=2, delay = 0.1,isblend=false, childNum=200})
    G_addOneEff(self.panel, ccp(G_SW,G_SH-320), 10, "acPlaneGame_mainUI_effc", {anchorCcp=ccp(1,1), scale=2, delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=200})
    G_addOneEff(self.panel, ccp(0,G_SH-400), 10, "acPlaneGame_mainUI_effd", {anchorCcp=ccp(0,1), scale=2, delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=200})

    local vo=acPlaneGameVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.panel,ccp(G_SW*0.5,G_SH-120),timeStr,28,{anchorCcp=ccp(0.5,0.5)})

    local buffCfg=self.acCfg.buffList
    local paramTb={{},{},{},{buffCfg["b1"].bValue[1], buffCfg["b2"].bValue[2], buffCfg["b2"].bValue[1]*100, buffCfg["b4"].limit, buffCfg["b5"].bValue[1]*100, buffCfg["b5"].bValue[1]*100*buffCfg["b5"].limit}}
    G_addInfoBtn(self.panel, self.layerNum, ccp(G_SW-50, G_SH-120), 6, "ac_planegame_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    local function taskCallback()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.acVo:updateData(sData.data.planegame)
                local td = planeGameTaskDialog:new()
                local dataTb={}
                local params = {width = 600, height = 680, layerNum = self.layerNum+1, parent = self, titleStr = getlocal("ac_flzb_lb2"), dataTb=dataTb, noTouch=true}
                td:init(params)
            end
        end
        socketHelper:planegame_refresh(callback)
    end
    local sx=G_getLS(60, 80)
    G_addSp(self.panel, ccp(60,50), "acPlaneGame2_taskBtn.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=taskCallback})
    G_addLb(self.panel, ccp(60,60), getlocal("ac_flzb_lb2"), G_getLS(22,16), {anchorCcp=ccp(0.5,1)})

    local function rankCallback()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.acVo:updateData(sData.data)
                local td = planeGameRankDialog:new()
                local dataTb={rank=self.acVo.rank, myrank=self.acVo.myrank, rk=self.acVo.rk}
                local params = {width = 600, height = 680, layerNum = self.layerNum+1, parent = self, titleStr = getlocal("mainRank"), dataTb=dataTb, noTouch=true}
                td:init(params)
            end
        end
        socketHelper:planegame_rank(callback)
    end
    G_addSp(self.panel, ccp(G_SW-60,50), "acPlaneGame2_rankBkg.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=rankCallback})
    G_addLb(self.panel, ccp(G_SW-60,60), getlocal("mainRank"), G_getLS(22,16), {anchorCcp=ccp(0.5,1)})

    local costGem=self.acCfg.cost[ math.min(#self.acCfg.cost, self.acVo.bt+1) ]
    local function buyNumFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                G_dadian2("ac_planeGame_buyCount", 1)
                self.acVo:updateData(sData.data.planegame)

                playerVoApi:setGems(playerVoApi:getGems()-costGem)
                self:initMainUI()
            end
        end

        local function buyFun()
            socketHelper:planegame_buy(costGem, callback)
        end
        G_checkGem(costGem,getlocal("ac_hhjj_lb16",{costGem}),self.layerNum+1,buyFun)
    end
    local lbBkg=G_addScale9Sp(self.panel, ccp(G_SW*0.5-20,50), "acPlaneGame2_lbBkg.png", CCRect(5,14,1,1), CCSizeMake(120,34), {anchorCcp=ccp(0.5,0.5)} )
    local buyBtn=G_addSp(self.panel, ccp(G_getPx(lbBkg)+G_getW(lbBkg)*0.5, G_getPy(lbBkg)), "newUI_plusBtn.png", {anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=buyNumFun})
    if vo.leftNum>=vo.acCfg.playLimit or self.acVo.bt>=#self.acCfg.cost+self.acCfg.playLimit then
        buyBtn:setPositionX(9999)
    end
    G_addLb(lbBkg, G_getC(lbBkg), vo.leftNum.."/"..vo.acCfg.playLimit, 22, {anchorCcp=ccp(0.5,0.5)})

    local function startFun()
        if self.acVo.leftNum<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fleet_go_no_time"),30)
            return
        end
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                G_dadian2("ac_planeGame_startGame", 1)
                self.acVo:updateData(sData.data.planegame)

                local function gotoFight()
                    self.panel:stopAllActions()
                    self.panel:removeFromParentAndCleanup(true)
                    self.panel=nil
                    self:initFightScene()
                end

                local function showCloud()
                    E_dealyFun(self.panel, 0.1, gotoFight)
                    G_addOneEff(self.bgLayer, ccp(0,0), 6, "acPlaneGame_mainUI_effe", {anchorCcp=ccp(0,0), scale=4, delay = 0.1, isblend=false, isOne=true, childNum=200})
                end

                local esp1=G_addOneEff(shipSp, ccp(100,110), 10, "acPlaneGame_mainUI_effg", {anchorCcp=ccp(0.5,1), delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                local esp2=G_addOneEff(shipSp, ccp(150,110), 10, "acPlaneGame_mainUI_effg", {anchorCcp=ccp(0.5,1), delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})

                local function nextFun()
                    E_moveTo(shipSp, ccp(G_getPx(shipSp), G_SH*0.9), 0.5)
                    E_scaleTo(shipSp, 0.2, 0.5)
                    E_scaleTo(esp1, 1, 0.5)
                    E_scaleTo(esp2, 1, 0.5)
                    E_fadeOut(shipSp, 0.5)
                    E_dealyFun(self.panel, 0.5, showCloud)
                end

                E_moveTo(shipSp, ccp(G_getPx(shipSp), G_SH*0.5), 1)
                E_scaleTo(shipSp, 0.35, 1)
                E_scaleTo(esp1, 2, 1)
                E_scaleTo(esp2, 2, 1, nextFun)
                E_moveTo(esp1, ccp(G_getPx(esp1), G_getPx(esp1)+100), 1)
                E_moveTo(esp2, ccp(G_getPx(esp2), G_getPx(esp2)+100), 1)

            end
        end
        socketHelper:planegame_start(callback)
    end
    if acPlaneGameVoApi:acIsStop()==true then
        lbBkg:setVisible(false)
        buyBtn:setPosition(9999,9999)
        G_addLb(self.panel, ccp(G_SW*0.5, 66), getlocal("ac_planegame_over"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    else
        local startBtn=G_addSp(self.panel, ccp(G_SW*0.5, 90), "acPlaneGame2_Btn.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=startFun})
        G_addLb(startBtn, G_getC(startBtn), getlocal("ac_planegame_startBtn"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    end

end

function acPlaneGameDialog:tick()
    if activityVoApi:isStart(self.acVo)==false then
        self:close()
        do return end
    end

    if self.playerBulletCacheSpTb then
        print("lsdjfldsjf.......................", #self.playerBulletCacheSpTb, #self.playerBulletTb, #self.playerBulletCacheSpTb+#self.playerBulletTb)
    end
end

function acPlaneGameDialog:updateUI()

end


function acPlaneGameDialog:initFightScene()
    StopBackGroundMusic()
    -- PlayBackGroundEffect(audioCfg.battleGround)

    self.closeBtn:setPositionX(G_getPx(self.closeBtn)+1000)
    self.titleLabel:setVisible(false)

    self.fightScene = CCLayer:create()
    self.fightScene:setAnchorPoint(ccp(0,0))
    self.fightScene:setContentSize(CCSizeMake(G_SW,G_SH))
    self.fightScene:setPosition(0, 0)
    self.bgLayer:addChild(self.fightScene)

    self.xxBkg1=G_addSp_noPlist(self.fightScene, "public/acPlaneGame/acPlaneGameFightBKg1.jpg", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5,0), childNum=0})
    self.xxBkg2=G_addSp_noPlist(self.fightScene, "public/acPlaneGame/acPlaneGameFightBKg2.jpg", ccp(G_SW*0.5, G_getH(self.xxBkg1)), {anchorCcp=ccp(0.5,0), childNum=0})

    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.scrollLayer:setTouchPriority(-(self.layerNum-1)*20-4)
    self.scrollLayer:setPosition(0,0)
    self.fightScene:addChild(self.scrollLayer)

    self.batchNode = CCSpriteBatchNode:create("public/acPlaneGame/acPlaneGame.pvr.ccz")
    self.fightScene:addChild(self.batchNode,9)

    G_addSp(self.batchNode, ccp(0, G_SH), "acPlaneGame_fightBkg.png", {anchorCcp=ccp(0,1)})
    local bottomMaskSp=G_addSp(self.batchNode, ccp(0, 286), "acPlaneGame_fightBkg.png", {anchorCcp=ccp(0,0)})
    bottomMaskSp:setScaleY(-1)

    self.ship=G_addSp(self.batchNode, ccp(G_SW*0.5, -200), "acPlaneGame_player.png", {anchorCcp=ccp(0.5,0.5), childNum=99})
    self.shipEffPanel=G_addSp(self.ship, G_getC(self.ship), "acPlaneGame_player.png", {anchorCcp=ccp(0.5,0.5)})
    self.shipBox=G_addSp(self.batchNode, ccp(G_SW*0.5, -200), "acPlaneGame_player.png", {anchorCcp=ccp(0.5,0.5)})
    self.shipBox:setVisible(false)

    self.UILayer = CCLayer:create()
    self.fightScene:addChild(self.UILayer,200)

    local function quitFun()
        self.isInit=false
        local function cancelFun()
            self.isInit=true
            if self.touchBkg then
                self.touchBkg:removeFromParentAndCleanup(true)
                self.touchBkg=nil
            end
        end
        local function quitFun()
            cancelFun()
            self:gameStop()
        end
        self.touchBkg=G_addScale9Sp(self.fightScene, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1000, layerNum=self.layerNum+1, touchNum=1})
        self.touchBkg:setOpacity(180)

        local quitBtn=G_addSp(self.touchBkg, ccp(G_SW*.5, G_SH*0.5+5), "acPlaneGame2_btn2.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum+1, callFun=quitFun})
        G_addLb(quitBtn, G_getC(quitBtn), getlocal("ac_planegame_fight_over_btn1"), 22, {anchorCcp=ccp(0.5,0.5)})

        local cancelBtn=G_addSp(self.touchBkg, ccp(G_SW*.5, G_SH*0.5-5), "acPlaneGame2_Btn1.png", {anchorCcp=ccp(0.5,1), layerNum=self.layerNum+1, callFun=cancelFun})
        G_addLb(cancelBtn, G_getC(cancelBtn), getlocal("ac_planegame_fight_over_btn2"), 22, {anchorCcp=ccp(0.5,0.5)})
    end
    self.quitBtn=G_addSp(self.batchNode, ccp(9999,0), "acPlaneGame_quitBtn.png", {anchorCcp=ccp(1,1), childNum=101, layerNum=self.layerNum, callFun=quitFun})
    
    local function clkBuffFun(a,b,tag)
        local buffId="b"..tag
        if self.curBuffTb[buffId].num<1 then
            return
        end
        local buffValue=self.acCfg.buffList[buffId].bValue
        self.curBuffTb[buffId].num=self.curBuffTb[buffId].num-1
        if tag==1 then
            self.shipInfo.isWuDi=true
            self.shipEffPanel:stopAllActions()
            self.shipEffPanel:removeAllChildrenWithCleanup(true)
            G_addOneEff(self.shipEffPanel, G_getC(self.ship), 10, "acPlaneGame_buffa", {delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            self.curBuffTb[buffId].cd=buffValue[1]

            self.buffLb1:setString("x"..self.curBuffTb[buffId].num)
        elseif tag==2 then
            if self.shipInfo.isWuDi==false then
                G_addOneEff(self.shipEffPanel, G_getC(self.ship), 8, "acPlaneGame_buffb", {delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
            self.shipInfo.attAdd = buffValue[1]
            self.curBuffTb[buffId].cd=buffValue[2]
            self.buffLb2:setString("x"..self.curBuffTb[buffId].num)
        end
    end
    local sx=60
    local sy=200
    G_addSp(self.batchNode, ccp(sx, sy), "acPlaneGame_buffSp_b1.png", {anchorCcp=ccp(0.5,0.5), childNum=101, layerNum=self.layerNum+1, callFun=clkBuffFun, tag=2})
    G_addSp(self.batchNode, ccp(sx, sy), "acPlaneGame_buffSp_b2.png", {anchorCcp=ccp(0.5,0.5), childNum=102})
    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("acPlaneGame_buffSp_b3.png"));
    loadingProgress:setType(kCCProgressTimerTypeRadial);
    loadingProgress:setPercentage(100);
    loadingProgress:setPosition(sx, sy)
    self.UILayer:addChild(loadingProgress)
    self.buffPro2=loadingProgress
    G_addSp(self.batchNode, ccp(sx, sy), "acPlaneGame_buffSp_b4.png", {anchorCcp=ccp(0.5,0.5), childNum=104})
    G_addSp(self.batchNode, ccp(sx, sy), "acPlaneGame_buffSp_b5.png", {anchorCcp=ccp(0.5,0.5), childNum=105})
    self.buffLb2=G_addLb(self.UILayer, ccp(sx+50, sy-50), "x0", 25, {anchorCcp=ccp(0,0), childNum=106})

    G_addSp(self.batchNode, ccp(sx, sy+100), "acPlaneGame_buffSp_a1.png", {anchorCcp=ccp(0.5,0.5), childNum=101, layerNum=self.layerNum+1, callFun=clkBuffFun, tag=1})
    G_addSp(self.batchNode, ccp(sx, sy+100), "acPlaneGame_buffSp_a2.png", {anchorCcp=ccp(0.5,0.5), childNum=102})
    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("acPlaneGame_buffSp_a3.png"));
    loadingProgress:setType(kCCProgressTimerTypeRadial);
    loadingProgress:setPercentage(100);
    loadingProgress:setPosition(sx, sy+100)
    self.UILayer:addChild(loadingProgress)
    self.buffPro1=loadingProgress
    G_addSp(self.batchNode, ccp(sx, sy+100), "acPlaneGame_buffSp_a4.png", {anchorCcp=ccp(0.5,0.5), childNum=104})
    G_addSp(self.batchNode, ccp(sx, sy+100), "acPlaneGame_buffSp_a5.png", {anchorCcp=ccp(0.5,0.5), childNum=105})
    self.buffLb1=G_addLb(self.UILayer, ccp(sx+50, sy+100-50), "x0", 25, {anchorCcp=ccp(0,0), childNum=106})

    local sy=G_SH-20
    local limitHp=self.acCfg.player.baseHp
    self.playerUI_hpLb=G_addLb(self.UILayer, ccp(20, sy), limitHp.."/"..limitHp, 22, {anchorCcp=ccp(0,1)})

    sy=sy-G_getH(self.playerUI_hpLb)-5
    AddProgramTimer(self.UILayer,ccp(90, sy),11,22,"","acPlaneGame_hpProBkg.png","acPlaneGame_hpPro.png",33)
    self.playerUI_hpPro= tolua.cast(self.UILayer:getChildByTag(11),"CCProgressTimer")
    self.playerUI_hpPro:setPercentage(100)

    sy=sy-15
    local fightBkgSp=G_addSp(self.UILayer, ccp(20, sy), "acPlaneGame_mainUIBkg.png", {anchorCcp=ccp(0,1)})
    self.playerUI_scoreLb=G_addLb(fightBkgSp, ccp(10, G_getH(fightBkgSp)*0.5+5), getlocal("ac_planegame_fightNum", {0}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    self:gameStart()
end

function acPlaneGameDialog:updatePlayerHP(hitDmg)
    local limitHp=self.acCfg.player.baseHp
    local curHp=self.shipInfo.hp-hitDmg
    curHp=math.max(curHp, 0)
    curHp=math.min(curHp, limitHp)
    self.shipInfo.hp=curHp
    self.playerUI_hpPro:setPercentage(curHp/limitHp*100)
    self.playerUI_hpLb:setString(curHp.."/"..limitHp)
end

function acPlaneGameDialog:playShipStartAction()
    self.ship:setPosition(ccp(G_SW/2-20,-200))
    self.shipBox:setPosition(ccp(G_SW/2-20,-200))

    local function playCallback()
        self.shipBox:setPosition(ccp(G_SW/2-20,200))
    end
    local move1 = CCMoveTo:create(1,CCPointMake(G_SW/2-20,G_SH/2+100))
    local move2 = CCMoveTo:create(2,CCPointMake(G_SW/2-20,200))
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(move2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.ship:runAction(seq)

end

function acPlaneGameDialog:initGameData()
    self.enemies = {}
    self.bulletTb={}
    self.playerBulletTb={}
    self.rewards = {}
    self.gameState = 5 -- 1为游戏中,2为奖励时间,3为进入奖励时间,4为离开奖励时间,5倒计时状态
    self.isInit = false
    self.shipInfo={}
    self.chapterId=0

    self.ROAD_WIDTH = self.acVo.ROAD_WIDTH
    self.speed = self.acCfg.player.moveSpeed --(初)速度 像素/秒
    
    self.rewardLineIdx = 0 --奖励段行索引
    self.REWARD_TIME_CD = 200 -- 奖励段每行距离 像素
    self.rewardTimeCD = self.REWARD_TIME_CD

    self.goalSpeed = 0 -- 目标速度,进入/离开奖励段时使用
    self.speedChangeSpeed = 0 -- 进入/离开奖励段时的加速度 像素/秒
    self.rewardFrameTime = 0 --记录距离上次生成奖励的时间,为了使所有奖励帧动画一致用

    self.enemyWidth = 90
    self.roadPosX = G_SW/2
    self.roadGoalPosX = math.random(self.ROAD_WIDTH/2,G_SW-self.ROAD_WIDTH/2)

    self.startTime = base.serverTime

    self.showBoss=false
    self.fastTickTime=0
    self.canShoot=false
    self.getItemNum=0
    local buffCfg=self.acCfg.buffList
    self.curBuffTb={b1={cd=0, num=0, bValue=buffCfg["b1"].bValue}, b2={cd=0, num=0, bValue=buffCfg["b2"].bValue}}
    self.curChapterGetDragNumTb2={} --获取的掉落数量（buff）
    self.playerBulletCacheSpTb={}

    self.shipInfo={}
    self.shipInfo.isWuDi=false
    self.shipInfo.hp=self.acCfg.player.baseHp
    self.shipInfo.shootTime=self.acCfg.player.shootTime
    self.shipInfo.baseDmg=self.acCfg.player.baseDmg
    self.shipInfo.shootTick=0
    self.shipInfo.bulletId=self.acCfg.player.bulletId
    self.shipInfo.attAdd=0
    self.shipInfo.moveSpeed=self.acCfg.player.moveSpeed
    self.shipInfo.bulletSpeed=self.acCfg.player.bulletSpeed
    
    self.shipInfo.score_total=0
    self.shipInfo.score_curChapter=0
    self.shipInfo.npcDie_total=0
    self.shipInfo.npcDie_curChapter=0
    self.shipInfo.getRdInfo={serverTb={}, getTb={}, itemTb={}}
end

function acPlaneGameDialog:gameStart()
    self:initGameData()
    self:playCountdownAction()
    self:playShipStartAction()

    self.ship:setVisible(true)

    self.isInit = true
end

function acPlaneGameDialog:gameStop()
    self.isInit = false
    self.gameState = 0 
    self.ship:setVisible(false)

    local function gameStopCallback(reward)
        local function playCallback()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.acVo:updateData(sData.data.planegame)
                    local td = planeGameOverDialog:new()
                    local dataTb={rdTb=self.shipInfo.getRdInfo.itemTb, score=self.shipInfo.score_total, getTb=self.shipInfo.getRdInfo.getTb}
                    local params = {width = 600, height = 680, layerNum = self.layerNum+1, parent = self, titleStr = getlocal("ac_planegame_fight_over_title"), dataTb=dataTb, noTouch=true}
                    td:init(params)
                end
            end
            local cid=self.chapterId
            local s1=self.shipInfo.score_total
            local s2=self.shipInfo.score_curChapter
            local p1=self.shipInfo.npcDie_total
            local p2=self.shipInfo.npcDie_curChapter
            local r=self.shipInfo.getRdInfo.serverTb
            socketHelper:planegame_end(cid, s1, s2, p1, p2, r, callback)

            for k,v in pairs(self.enemies) do
                v.sp:removeFromParentAndCleanup(true)
                v=nil
            end
            self.enemies = {}

            for k,v in pairs(self.bulletTb) do
                v.sp:removeFromParentAndCleanup(true)
                v=nil
            end
            self.bulletTb = {}

            for k,v in pairs(self.playerBulletTb) do
                v.sp:removeFromParentAndCleanup(true)
                v=nil
            end
            self.playerBulletTb = {}


            for k,v in pairs(self.rewards) do
                v:removeFromParentAndCleanup(true)
                v=nil
            end
            self.rewards={}

            for k,v in pairs(self.playerBulletCacheSpTb) do
                v:removeFromParentAndCleanup(true)
                v=nil
            end
            self.playerBulletCacheSpTb={}

            self.closeBtn:setPositionX(G_getPx(self.closeBtn)-1000)
            self.titleLabel:setVisible(true)
            self.fightScene:removeFromParentAndCleanup(true)
            self.fightScene=nil
            self:initMainUI()
        end
        self:playBomb(self.ship:getPositionX(),self.ship:getPositionY(),playCallback)
    end

    gameStopCallback(planegameCfg.rp)
end

function acPlaneGameDialog:touchEvent(fn,x,y,touch)
    if(self.gameState~=0 and self.gameState~=5 and self.isInit==true)then
    else
        return
    end

    local pos = ccp(0,0)
    if fn=="began" then
        if(x>pos.x and y>pos.y and x<(pos.x+G_SW) and y<(pos.y+G_SH-73))then
            self.previousPos = ccp(x,y)
            return true
        end
        return false
    elseif fn=="moved" then
        local shipX=G_getPx(self.ship)
        local shipY=G_getPy(self.ship)
        local shipW=G_getW(self.ship)*0.5
        local shipH=G_getH(self.ship)*0.5
        local px=self.previousPos.x

        if shipX+(x-px)-shipW>0 and shipX+(x-px)+shipW<G_SW then
            local tx=shipX+(x-px)
            self.ship:setPositionX(tx)
            self.shipBox:setPositionX(tx)
        end
        
        if shipY+(y-self.previousPos.y)-shipH>0 and shipY+(y-self.previousPos.y)+shipH<G_SH then
            local ty=shipY+(y-self.previousPos.y)
            self.ship:setPositionY(ty)
            self.shipBox:setPositionY(ty)
        end
        
        self.previousPos = ccp(x,y)
    elseif fn=="ended" then
        
    end
end

function acPlaneGameDialog:setRewardAction(sp,isUI)
    local frameInterval = 0.1
    local frameNum = 10
    local firstFrameIdx = math.floor((self.rewardFrameTime-self.rewardFrameTime%0.1)*frameNum%frameNum +1)

    local  rewardArr=CCArray:create()
    for kk=1,frameNum do
        local curFrameIdx = firstFrameIdx+kk
        if(curFrameIdx>frameNum)then
            curFrameIdx = curFrameIdx - frameNum
        end
        local nameStr="fleetgo_reward"..curFrameIdx..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate2)
    sp:runAction(repeatForever)
end

function acPlaneGameDialog:checkBuffIcon(dt)
    local buffId="b1"
    local buffCd=self.curBuffTb[buffId].cd
    if buffCd>0 then
        local newCd=buffCd-dt
        if newCd>0 then
            self.curBuffTb[buffId].cd=newCd
            self.buffPro1:setPercentage(newCd/self.curBuffTb[buffId].bValue[1]*100)
        else
            self.shipInfo.isWuDi=false
            self.shipEffPanel:stopAllActions()
            self.shipEffPanel:removeAllChildrenWithCleanup(true)
            self.curBuffTb[buffId].cd=0
            self.buffPro1:setPercentage(100)
        end
    end

    local buffId="b2"
    local buffCd=self.curBuffTb[buffId].cd
    if buffCd>0 then
        local newCd=buffCd-dt
        if newCd>0 then
            self.curBuffTb[buffId].cd=newCd
            self.buffPro2:setPercentage(newCd/self.curBuffTb[buffId].bValue[2]*100)
        else
            self.shipEffPanel:stopAllActions()
            self.shipEffPanel:removeAllChildrenWithCleanup(true)
            self.shipInfo.attAdd=0
            self.curBuffTb[buffId].cd=0
            self.buffPro2:setPercentage(100)
        end
    end
end

function acPlaneGameDialog:fastTick(dt)
    if(dt<=0 or dt>=1)then
        return 
    end
    
    if self.fightScene==nil or self.isInit~=true then
        return
    end

    self.fastTickTime=self.fastTickTime+dt

    self:checkBuffIcon(dt)
    
    local speed = self.speed
    self.rewardFrameTime = self.rewardFrameTime + dt

    if(self.gameState==4)then -- 减速
        if(self.speed > self.goalSpeed)then
            self.speed = self.speed - dt*self.speedChangeSpeed
            speed = self.speed
        else
            self:nextChapter()
        end
    elseif(self.gameState==3)then --加速
        if(self.speed < self.goalSpeed)then
            self.speed = self.speed + dt*self.speedChangeSpeed
            speed = self.speed
        else
            self.gameState = 2
        end
    elseif(self.gameState==2)then
        self.rewardTimeCD = self.rewardTimeCD - speed*dt
        if(self.rewardTimeCD<0)then
            self.rewardTimeCD = self.REWARD_TIME_CD
            local curRewardStrTb = acPlaneGameVoApi:getGoldList(self.chapterCfg.gPool) --奖励段只出现一遍

            -- 离开奖励段
            if self.rewardLineIdx>=#curRewardStrTb then
                self.gameState = 4
                self.goalSpeed = self.goalSpeed / self.acCfg.goldSpeedRate
                self.speedChangeSpeed = (self.speed-self.goalSpeed)/6

                self.rewardLineIdx = 0
            else
                local str = curRewardStrTb[#curRewardStrTb - self.rewardLineIdx]
                local num = string.len(str)
                for i=1,num do
                    if(string.sub(str,i,i)=="8")then
                        local reward=CCSprite:createWithSpriteFrameName("fleetgo_reward1.png")
                        reward:setAnchorPoint(ccp(0.5,0.5))
                        self.fightScene:addChild(reward)
                        reward:setPosition(self.fightScene:convertToNodeSpace(ccp(G_SW/num*i,G_SH)))
                        table.insert(self.rewards,reward)

                        self:setRewardAction(reward)
                    end
                end
                self.rewardLineIdx = self.rewardLineIdx + 1
            end
        end
    elseif(self.gameState==1)then
        self:makeNpc(dt)
    end

    if(self.gameState~=0)then
         -- 背景移动
        if(self.xxBkg1 and self.xxBkg2)then
            local y1=G_getPy(self.xxBkg1)
            local y2=G_getPy(self.xxBkg2)
            local a1=0
            local a2=0
            if(y1<-self.xxBkg1:getContentSize().height)then
                y1=y2+self.xxBkg1:getContentSize().height
            end
            if(y2<-self.xxBkg2:getContentSize().height)then
                y2=y1+self.xxBkg2:getContentSize().height
            end

            self.xxBkg1:setPositionY(y1-speed*dt)
            self.xxBkg2:setPositionY(y2-speed*dt)
        end

        self:checkMove(dt)
        self:checkRect(dt)
    end

end

function acPlaneGameDialog:nextChapter()
    collectgarbage("collect")

    acPlaneGameSoundMag:stopAllSound()
    acPlaneGameSoundMag:playSound(9, true)

    if self.chapterId>0 then
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.acVo:updateData(sData.data.planegame)
                FormatItem2(sData.data.reward, true)
            end
        end
        local cid=self.chapterId
        local s1=self.shipInfo.score_total
        local s2=self.shipInfo.score_curChapter
        local p1=self.shipInfo.npcDie_total
        local p2=self.shipInfo.npcDie_curChapter
        local r=self.shipInfo.getRdInfo.serverTb
        socketHelper:planegame_end(cid, s1, s2, p1, p2, r, callback)
    end

    self.chapterId=self.chapterId+1
    for k,v in pairs(self.acCfg.lvList) do
        if self.chapterId>=v.lv[1] and self.chapterId<=v.lv[2] then
            self.chapterCfg=v
        end
    end
    self.enemyCD = 0 --生成敌人的cd
    self.enemyIdx = 1 --生成敌人的批次
    self.gameState = 1
    self.showBoss=false
    self.canShoot=true
    self.getBuffNum=0
    self.makeNpcTb=nil
    self.speed = self.acCfg.player.moveSpeed --(初)速度 像素/秒

    self.shipInfo.score_curChapter=0
    self.shipInfo.npcDie_curChapter=0
    self.shipInfo.getRdInfo.serverTb={}

    self.curChapterGetDragNumTb={} --每关获取的掉落数量（物品）

    self.quitBtn:setPosition(G_SW-10, G_SH-20)

end

function acPlaneGameDialog:playBomb(x,y,callback)
    acPlaneGameSoundMag:playSound(4)
    G_addOneEff(self.fightScene, ccp(x,y), 10, "acPlaneGame_bom", {delay = 0.1, isOne=true,isblend=false, callBack=callback})
end

function acPlaneGameDialog:playCountdownAction()
    local nums = {"3","2","1"}
    self.countdownSps={}
    for i=1,3 do
        local countdownSp = CCSprite:createWithSpriteFrameName("fleetgo_cd"..nums[i]..".png")
        countdownSp:setAnchorPoint(ccp(0.5,0.5))
        countdownSp:setPosition(ccp(G_SW*0.5, G_SH/2))
        self.fightScene:addChild(countdownSp,999) 
        countdownSp:setOpacity(0)
        table.insert(self.countdownSps,countdownSp)

        local function playCallback()
            acPlaneGameSoundMag:playSound(1)
            if(i==3)then
                acPlaneGameSoundMag:playSound(9, true)

                for i = #self.countdownSps , 1, -1 do
                    self.countdownSps[i]:removeFromParentAndCleanup(true)
                end
                self.countdownSps=nil

                self:nextChapter()
            end
        end
        local delay=CCDelayTime:create((i-1)*1+1)
        local fadeIn=CCFadeIn:create(0.5)
        local fadeOut=CCFadeOut:create(0.5)
        local callFunc2=CCCallFuncN:create(playCallback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(fadeIn)
        acArr:addObject(fadeOut)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        countdownSp:runAction(seq)
    end
end

function acPlaneGameDialog:initCoinGetAction(x,y)
    local frameInterval = 0.01
    local frameNum = 10

    local sp=CCSprite:createWithSpriteFrameName("fleetgo_reward1.png")
    sp:setAnchorPoint(ccp(0.5,0.5))
    sp:setPosition(self.fightScene:convertToWorldSpace(ccp(x,y)))
    self.fightScene:addChild(sp,1)

    local  rewardArr=CCArray:create()
    for kk=1,frameNum do
        local nameStr="fleetgo_reward"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        rewardArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(rewardArr)
    animation:setDelayPerUnit(frameInterval)
    local animate2=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate2)
    sp:runAction(repeatForever)

    local fade=CCFadeOut:create(0.8)
    local scale=CCScaleTo:create(0.5,1.5)
    local carray2=CCArray:create()
    carray2:addObject(fade)
    carray2:addObject(scale)
    -- carray2:addObject(repeatForever)
    local spawn2=CCSpawn:create(carray2)

    local function playCallback()
        sp:removeFromParentAndCleanup(true)
        sp=nil
    end
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(spawn2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
end

-- 进入奖励段
function acPlaneGameDialog:startGold()
    acPlaneGameSoundMag:stopAllSound()
    acPlaneGameSoundMag:playSound(10, true)
    self.canShoot=false
    self.gameState = 3
    self.goalSpeed = self.speed*self.acCfg.goldSpeedRate
    self.speedChangeSpeed = (self.goalSpeed-self.speed)/2
end

-- 奖励生成
function acPlaneGameDialog:makeReward(parmObj)
    local pic="fleetgo_reward1.png"
    if parmObj.buffId then
        pic="acPlaneGame_buffIcon_"..parmObj.buffId..".png"
    elseif parmObj.itemTb then
        local item=FormatItem(parmObj.itemTb)[1]
        pic=item.pic
        local index=1
        for k,v in pairs(parmObj.itemTb) do
            index=v.index
        end
        parmObj.serverStr=parmObj.itemPoolId.."_"..index
    end
    local reward=CCSprite:createWithSpriteFrameName(pic)
    reward:setAnchorPoint(ccp(0.5,0.5))
    self.fightScene:addChild(reward)
    reward:setPosition(parmObj.sx, parmObj.sy)
    reward.parmObj=parmObj

    table.insert(self.rewards,reward)

    -- self:setRewardAction(reward)
end

function acPlaneGameDialog:addScore(addNum, npcVo)
    self.shipInfo.score_total=self.shipInfo.score_total+addNum
    self.shipInfo.score_curChapter=self.shipInfo.score_curChapter+addNum
    self.playerUI_scoreLb:setString(getlocal("ac_planegame_fightNum", {self.shipInfo.score_total}))

    if npcVo then
        self.shipInfo.npcDie_total=self.shipInfo.npcDie_total+1
        self.shipInfo.npcDie_curChapter=self.shipInfo.npcDie_curChapter+1

        local npcNum=self.shipInfo.getRdInfo.getTb[npcVo.npcId] or 0
        self.shipInfo.getRdInfo.getTb[npcVo.npcId]=npcNum+1
    else
        local goldNum=self.shipInfo.getRdInfo.getTb["gold"] or 0
        self.shipInfo.getRdInfo.getTb["gold"]=goldNum+1
    end
end

-- 死亡后掉落物品
function acPlaneGameDialog:DieItem(npcVo)
    -- npc死亡玩家获得积分
    self:addScore(npcVo.baseScore, npcVo)

    local rRate=self.chapterCfg.rRate
    local bRate=self.chapterCfg.bRate
    local buffLimit=self.chapterCfg.buffLimit

    local parmObj={}
    parmObj.sx=npcVo.sx
    parmObj.sy=npcVo.sy
    
    local random=math.random()
    if npcVo.isBoss and self.chapterCfg.brPool then
        local brPool=self.acCfg.pools[ self.chapterCfg.brPool ]
        local itemTb=self:getRandomPool(brPool)

        parmObj.itemTb=itemTb
        parmObj.itemPoolId=self.chapterCfg.brPool
        self:makeReward(parmObj)
    elseif random<rRate and self.getItemNum<self.acCfg.poolRewardLimit then
        self.getItemNum=self.getItemNum+1
        local rPool=self.chapterCfg.rPool

        for k,v in pairs(rPool) do
            local poolId=v[1]
            local getNum=self.curChapterGetDragNumTb[poolId] or 0
            if getNum<v[2] then
                self.curChapterGetDragNumTb[poolId]=getNum+1
                local itemPool=self.acCfg.pools[poolId]
                parmObj.itemTb=self:getRandomPool(itemPool)
                parmObj.itemPoolId=poolId
                self:makeReward(parmObj)
                return
            end
        end
    elseif random-rRate<bRate then
        local bPool=self.chapterCfg.bPool

        for k,v in pairs(bPool) do
            local poolId=v[1]
            local getNum=self.curChapterGetDragNumTb[poolId] or 0
            if getNum<v[2] then
                self.curChapterGetDragNumTb[poolId]=getNum+1
                local buffPool=self.acCfg.pools[poolId]
                parmObj.buffId=self:randomBuff(buffPool)
               
                if parmObj.buffId then
                    self:makeReward(parmObj)
                end
                return
            end
        end
    end
end

-- 从随机池获取一个buff，如果buff达到上限，继续随机
function acPlaneGameDialog:randomBuff(buffPool)
        
    local findCount=0
    local allNum=0 --被放弃掉的概率，已经达到上限的概率之和
    while findCount<6 do
        findCount=findCount+1
        local buffId=nil
        local rNum=math.random()
        for k,v in pairs(buffPool) do
            if rNum<v[2] then
                local buffId=v[1]
                local getNum=self.curChapterGetDragNumTb2[buffId] or 0
                local limitNum=self.acCfg.buffList[buffId].limit or 99999999
                local isDrop=self.acCfg.buffList[buffId].isDrop

                if getNum<limitNum or isDrop==1 then
                    self.curChapterGetDragNumTb2[buffId]=getNum+1

                    findCount=6
                    return buffId
                else
                    rNum=rNum-v[2]
                end
            else
                rNum=rNum-v[2]
            end
        end
    end
end

function acPlaneGameDialog:checkRect(dt)
    local shipRect=self.shipBox:boundingBox()

    for jjj=#self.playerBulletTb, 1, -1 do
        local bulletSp=self.playerBulletTb[jjj].sp
        local bulletVo=self.playerBulletTb[jjj].vo
        if G_getPy(bulletSp)>G_SH or G_getPx(bulletSp)>G_SW or G_getPx(bulletSp)<0 then -- 离开视野销毁
            self:setBulletSp(bulletSp)
            -- bulletSp:removeFromParentAndCleanup(true)
            table.remove(self.playerBulletTb,jjj)
        end
    end

    for i = #self.enemies, 1, -1 do
        -- 碰撞
        local isDie=false
        local npcSp=self.enemies[i].sp
        local npcVo=self.enemies[i].vo

        if shipRect:intersectsRect(npcSp:boundingBox()) and self.shipInfo.isWuDi==false and npcVo.hitDmgTime==nil then
            local hitDmgTime=npcVo.npcCfg.hitDmgTime
            local hitDmg=npcVo.npcCfg.hitDmg
            self.enemies[i].vo.hitDmgTime=hitDmgTime
            
            self:updatePlayerHP(hitDmg)

            if self.shipInfo.hp<=0 then
                self:gameStop()
                self:playBomb(npcSp:getPositionX(),npcSp:getPositionY())
                return true
            end
        elseif G_getPy(npcSp)<-200 or G_getPx(npcSp)>G_SW+200 or G_getPx(npcSp)<-200 then -- 离开视野销毁
            isDie=true
            npcSp:removeFromParentAndCleanup(true)
            table.remove(self.enemies,i)
        end

        for jjj=#self.playerBulletTb, 1, -1 do
            local bulletSp=self.playerBulletTb[jjj].sp
            local bulletVo=self.playerBulletTb[jjj].vo
            if isDie==false and Math_checkContainsPoint_scale(npcSp:boundingBox(), bulletVo.sx, bulletVo.sy, 0.9) then
                npcVo.hp=npcVo.hp-bulletVo.dmg
                if npcVo.hp<=0 then
                    isDie=true
                    self:DieItem(npcVo)
                    if npcVo.isBoss==true then
                        self:startGold()
                        acPlaneGameSoundMag:playSound(5)
                    end
                    self:playBomb(npcSp:getPositionX(),npcSp:getPositionY())
                    npcSp:removeFromParentAndCleanup(true)
                    table.remove(self.enemies,i)
                else
                    if npcVo.hpSp==nil then
                        local hpBkg=G_addSp(npcSp, ccp(G_getW(npcSp)*0.5, G_getH(npcSp)*0.5), "acPlaneGame_hpPro_monster.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
                        npcVo.hpSp=G_addSp(hpBkg, ccp(2, G_getH(hpBkg)*0.5), "acPlaneGame_hpProBkg_monster.png", {anchorCcp=ccp(0,0.5), childNum=2})

                        --test
                        -- npcVo.hpLb=G_addLb(hpBkg, G_getC(hpBkg), npcVo.hp.."/"..npcVo.limitHp, 28, {anchorCcp=ccp(0.5,0.5), childNum=200})
                    end
                    npcVo.hpSp:setScaleX(npcVo.hp/npcVo.limitHp)
                    -- npcVo.hpLb:setString(npcVo.hp.."/"..npcVo.limitHp)
                    acPlaneGameSoundMag:playSound(3)
                    if npcVo.hitEffTime==nil or self.fastTickTime-npcVo.hitEffTime>0.5 then
                        npcVo.hitEffTime=self.fastTickTime
                        local ex=G_getW(npcSp)*0.5+bulletVo.sx-npcVo.sx
                        local ey=G_getH(npcSp)*0.5+bulletVo.sy-npcVo.sy
                        npcVo.hitEff=G_addOneEff(npcSp, ccp(ex,ey), 8, "acPlaneGame_hitEff", {delay = 0.1, isOne=true,isblend=false})
                    end
                end
                -- bulletSp:removeFromParentAndCleanup(true)
                self:setBulletSp(bulletSp)
                table.remove(self.playerBulletTb,jjj)
            end
        end
    end

    for i = #self.bulletTb, 1, -1 do
        -- 碰撞
        local bulletSp=self.bulletTb[i].sp
        local bulletVo=self.bulletTb[i].vo
        if Math_checkContainsPoint_scale(shipRect, bulletVo.sx, bulletVo.sy, 0.9) and self.shipInfo.isWuDi==false then
            self:updatePlayerHP(self.bulletTb[i].vo.dmg)

            if self.shipInfo.hp<=0 then
                self:gameStop()
                self:playBomb(bulletSp:getPositionX(),bulletSp:getPositionY())
                
                bulletSp:removeFromParentAndCleanup(true)
                table.remove(self.bulletTb,i)
            else
                acPlaneGameSoundMag:playSound(3)
                G_addOneEff(self.shipEffPanel, G_getC(self.ship), 8, "acPlaneGame_hitEff", {delay = 0.1, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                bulletSp:removeFromParentAndCleanup(true)
                table.remove(self.bulletTb,i)
            end
        elseif G_getPy(bulletSp)<0 or G_getPx(bulletSp)>G_SW or G_getPx(bulletSp)<0 then -- 离开视野销毁
            bulletSp:removeFromParentAndCleanup(true)
            table.remove(self.bulletTb,i)
        end
    end


    self.getItemTime=(self.getItemTime or 0)+dt
    for i = #self.rewards, 1, -1 do
        -- 碰撞销毁
        if shipRect:intersectsRect(self.rewards[i]:boundingBox()) then
            if self.rewards[i].parmObj==nil then
                self:initCoinGetAction(self.rewards[i]:getPositionX(),self.rewards[i]:getPositionY())
            end
            self:getReward(self.rewards[i].parmObj)
            self.rewards[i]:removeFromParentAndCleanup(true)
            table.remove(self.rewards,i)
        elseif(self.rewards[i]:getPositionY()<0)then -- 离开视野销毁
            self.rewards[i]:removeFromParentAndCleanup(true)
            table.remove(self.rewards,i)
        end
    end
end

function acPlaneGameDialog:getReward(parmObj)
    if parmObj==nil then
        self:addScore(self.acCfg.goldScore)
        acPlaneGameSoundMag:playSound(6)
        do return end
    end
    acPlaneGameSoundMag:playSound(7)
    if parmObj.itemTb then
        if self.getItemTime<0.5 then
            local function callBack()
                self:getReward(parmObj, dt)
            end
            E_dealyFun(self.fightScene, 0.5, callBack)
            return
        else
            self.getItemTime=0
        end


        local item=FormatItem2(parmObj.itemTb, nil, true)[1]
        local pid=parmObj.serverStr
        local itemNum=self.shipInfo.getRdInfo.serverTb[pid] or 0
        self.shipInfo.getRdInfo.serverTb[pid]=itemNum+1

        local oldItem=self.shipInfo.getRdInfo.itemTb[item.id] or {num=0}
        item.num=item.num+oldItem.num
        self.shipInfo.getRdInfo.itemTb[item.id]=item
    elseif parmObj.buffId then
        local buffId=parmObj.buffId
        local buffCfg=self.acCfg.buffList[buffId]

        if buffId=="b1" and self.curBuffTb[buffId].num<self.acCfg.buffList["b1"].limit then
            self.curBuffTb[buffId].num=self.curBuffTb[buffId].num+1
            self.buffLb1:setString("x"..self.curBuffTb[buffId].num)
        elseif buffId=="b2" and self.curBuffTb[buffId].num<self.acCfg.buffList["b2"].limit then
            self.curBuffTb[buffId].num=self.curBuffTb[buffId].num+1
            self.buffLb2:setString("x"..self.curBuffTb[buffId].num)
        elseif buffId=="b3" then
            G_addOneEff(self.shipEffPanel, G_getC(self.ship), 10, "acPlaneGame_buffc", {delay = 0.1, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            self:updatePlayerHP(-1*self.acCfg.player.baseHp*buffCfg.bValue[1])
        elseif buffId=="b4" then
            self.shipInfo.bulletId=math.min(5, self.shipInfo.bulletId+1)
        elseif buffId=="b5" then
            self.shipInfo.shootTime=self.shipInfo.shootTime*buffCfg.bValue[1]
        end
    end
end

function acPlaneGameDialog:checkMove(dt)
    -- 敌人移动
    for k,v in pairs(self.enemies) do
        local vo=v.vo
        local npcCfg=vo.npcCfg
        local bulletCfg=vo.bulletCfg
        local sx=vo.sx
        local sy=vo.sy
        local tx=sx
        local ty=-100
        local mx=sx
        local my=ty
        local isShoot=true
        if vo.isBoss then
            mx=G_getPx(v.sp)
            my=G_getPy(v.sp)
            if my<G_SH-500 then
                my=my-120*dt
                isShoot=false
            else
                if mx>G_SW-150 then
                    vo.moveN=-1
                elseif mx<150 then
                    vo.moveN=1
                end
                mx=mx+3*(vo.moveN or 1)
            end
        else
            if vo.fType==1 then
                tx=vo.tx
                mx,my=G_moveXY(sx, sy, tx, ty, npcCfg.eSpeed*dt)
            elseif vo.fType==2 then
                tx=vo.tx
                mx,my=G_moveXY(sx, sy, tx, ty, npcCfg.eSpeed*dt)
            elseif vo.fType==3 then
                mx=sx+vo.rSpeed*dt*vo.hf
                my=sy-npcCfg.eSpeed*dt
                -- 左右晃动检查边界
                if mx>vo.rx[2] then
                    vo.hf=-1
                elseif mx<vo.rx[1] then
                    vo.hf=1
                end
            end
        end
        vo.sx=math.ceil(mx)
        vo.sy=math.ceil(my)
        v.sp:setPosition(vo.sx, vo.sy)

        if vo.hitDmgTime then
            vo.hitDmgTime=vo.hitDmgTime-dt
            if vo.hitDmgTime<0 then
                vo.hitDmgTime=nil
            end
        end

        if vo.shootTime and isShoot==true then
            vo.shootTime=vo.shootTime+dt
            if vo.shootTime>=npcCfg.shootTime*self.chapterCfg.shootTimeRate then
                vo.shootTime=vo.shootTime%(npcCfg.shootTime*self.chapterCfg.shootTimeRate)

                for k2,v2 in pairs(bulletCfg) do
                    local shootVo={}
                    shootVo.sx=G_getPx(v.sp)+v2.pos[1]
                    shootVo.sy=G_getPy(v.sp)+v2.pos[2]
                    shootVo.dmg=vo.dmg
                    shootVo.moveSpeed=vo.bulletSpeed
                    shootVo.r=v2.r
                    local bulletSp=G_addSp(self.batchNode, ccp(shootVo.sx, shootVo.sy), "acPlaneGame_s"..v2.picId..".png", {anchorCcp=ccp(0.5,0.5), childNum=0})
                    table.insert(self.bulletTb, {sp=bulletSp, vo=shootVo})
                end
            end
        end
    end 

    -- 敌人子弹移动
    for k,v in pairs(self.bulletTb) do
        local mx=v.vo.sx
        local my=v.vo.sy-v.vo.moveSpeed*dt
        if v.vo.r~=0 and v.vo.r~=90 then
            mx,my=G_moveXY2(v.vo.sx, v.vo.sy, v.vo.r, v.vo.moveSpeed*dt)
        end
        v.vo.sx=mx
        v.vo.sy=my
        v.sp:setPosition(mx, my)
    end

    self.shipInfo.shootTick=self.shipInfo.shootTick+dt
    if self.canShoot==true and self.shipInfo.shootTick>=self.shipInfo.shootTime then
        self.shipInfo.shootTick=self.shipInfo.shootTick%self.shipInfo.shootTime
        local bulletCfg=self.acCfg.bulletPool[ self.shipInfo.bulletId ]
        -- 玩家射击
        for k,v in pairs(bulletCfg) do
            local shootVo={}
            shootVo.sx=G_getPx(self.ship)+v.pos[1]
            shootVo.sy=G_getPy(self.ship)+v.pos[2]
            shootVo.dmg=self.shipInfo.baseDmg*(1+self.shipInfo.attAdd)
            shootVo.moveSpeed=self.shipInfo.bulletSpeed
            shootVo.r=v.r
            local bulletSp=self:getBulletSp(shootVo.sx, shootVo.sy, v.picId)
            if v.r~=0 or v.r~=90 then
                bulletSp:setRotation(90-v.r)
            end
            table.insert(self.playerBulletTb, {sp=bulletSp, vo=shootVo})
        end

        acPlaneGameSoundMag:playSound(2)
    end

    -- 玩家子弹移动
    for k,v in pairs(self.playerBulletTb) do
        local mx=v.vo.sx
        local my=v.vo.sy+v.vo.moveSpeed*dt
        if v.vo.r~=0 and v.vo.r~=90 then
            mx,my=G_moveXY2(v.vo.sx, v.vo.sy, v.vo.r, v.vo.moveSpeed*dt)
        end
        v.vo.sx=mx
        v.vo.sy=my
        v.sp:setPosition(mx, my)
    end

    -- 奖励移动
    for k,v in pairs(self.rewards) do
        v:setPositionY(v:getPositionY()-self.speed*dt)
    end
end

function acPlaneGameDialog:getBulletSp(sx, sy, picId)
    local len=#self.playerBulletCacheSpTb
    if len<1 then
        -- print("new........",#self.playerBulletCacheSpTb)
        return G_addSp(self.batchNode, ccp(sx,sy), "acPlaneGame_s"..picId..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    else
        local sp=self.playerBulletCacheSpTb[len]
        sp:setPosition(sx,sy)
        table.remove(self.playerBulletCacheSpTb, len)
        -- print("pop........",#self.playerBulletCacheSpTb)
        return sp
    end
end

function acPlaneGameDialog:setBulletSp(sp)
    sp:setPosition(9999,9999)
    table.insert(self.playerBulletCacheSpTb, sp)
    -- print("push........",#self.playerBulletCacheSpTb)
end

function acPlaneGameDialog:makeBoss(bossId)
    acPlaneGameSoundMag:playSound(8)
    G_ap("public/towerDefence/tdEff", 1, true)
    -- TDSoundMag:playSound(1)
    local playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18}
    G_addOneEff(self.fightScene, ccp(G_SW*0.5, G_SH*0.6), 38, "td_boss_show_eff", {anchorCcp=ccp(0.5,0.5), delay=0.08, chilNum=100, isOne=true, isblend=false, playTb=playTb, scale=1.28})

    local pools=self.acCfg.pools[ self.chapterCfg.eBossPool ]
    local function callFun()
        self:makeHandler(pools)
    end
    E_dealyFun(self.fightScene, 5, callFun)
end

function acPlaneGameDialog:makeHandler(poolCfg, fp)
    local topY=G_SH-100
    local npcId=self:getRandomPool(poolCfg)
    local npcCfg=self.acCfg.enemyList[npcId]

    local eNum=self.makeNpcTb and self.makeNpcTb.eNum or 1
    local vo={}
    vo.npcCfg=npcCfg
    if fp and fp.fType==1 then
        vo.sx=fp.sx
        vo.sy=topY
        vo.tx=fp.ex
    elseif fp and fp.fType==2 then
        vo.sx=fp.sxTb[eNum]
        vo.sy=topY
        vo.tx=fp.exTb[eNum]
    elseif fp and fp.fType==3 then
        vo.sx=fp.sxTb[eNum]
        vo.sy=topY
        vo.rx=fp.rxTb[eNum]
    else
        vo.sx=G_SW*0.5
        vo.sy=topY
    end

    vo.npcId=npcId
    vo.hp=npcCfg.baseHp*self.chapterCfg.eHpRate
    vo.limitHp=vo.hp
    vo.dmg=npcCfg.baseDmg*self.chapterCfg.eDmgRate
    vo.shootTime= npcCfg.shootTime~=0 and -1*npcCfg.firstShootTime*self.chapterCfg.shootTimeRate or nil
    vo.bulletSpeed=npcCfg.speed*self.chapterCfg.speedRate
    vo.baseScore=npcCfg.baseScore*self.chapterCfg.killScore
    vo.hitDmg=npcCfg.hitDmg
    if fp then
        vo.fType=fp.fType
        vo.rSpeed=fp.rSpeed
    end
    vo.isBoss=fp==nil
    vo.hf=1

    if npcCfg.bulletId and npcCfg.bulletId>0 then
        vo.bulletCfg=self.acCfg.bulletPool[ npcCfg.bulletId ]
    end

    local pic="acPlaneGame_e"..npcCfg.model..".png"
    local npcSp=G_addSp(self.batchNode, ccp(vo.sx, vo.sy), pic, {anchorCcp=ccp(0.5,0.5), childNum=1, scale=npcCfg.size})

    table.insert(self.enemies, {sp=npcSp, vo=vo})
end

-- 根据随机池子，随机出目标，格式{id, 概率}
function acPlaneGameDialog:getRandomPool(pool)
    local rNum=math.random()
    for k,v in pairs(pool) do
        if rNum<v[2] then
            return v[1]
        else
            rNum=rNum-v[2]
        end
    end
end

function acPlaneGameDialog:makeNpc(dt)
    if self.showBoss==true then
        do return end
    end

    self.enemyCD = self.enemyCD - dt

    -- 每一波间隔出npc
    local mtb=self.makeNpcTb

    if mtb and mtb.interval-self.enemyCD>mtb.eNum*mtb.appearTime then
        self.makeNpcTb.eNum=mtb.eNum+1
        self:makeHandler(self.makeNpcTb.poolCfg, self.makeNpcTb.fp)
        if mtb.eNum>=mtb.enemyNums then
            self.makeNpcTb=nil
        end
    end

    -- 创建敌人
    if self.enemyCD<0 then
        -- 获取阵型
        local fId=self.chapterCfg.fPool[self.enemyIdx]
        if fId==nil then
            self.showBoss=true
            self:makeBoss()
            return
        end
        local fPool=self.acCfg.pools[fId]
        local ffid=self:getRandomPool(fPool)
        local fp=self.acCfg.formationList[ffid]

        self.enemyCD=fp.interval
        local poolCfg=self.acCfg.pools[fp.ePool]

        if fp.enemyNums>1 then
            self.makeNpcTb={}
            self.makeNpcTb.enemyNums=fp.enemyNums
            self.makeNpcTb.eNum=1
            self.makeNpcTb.appearTime=fp.appearTime
            self.makeNpcTb.poolCfg=poolCfg
            self.makeNpcTb.interval=fp.interval
            self.makeNpcTb.fp=fp
        end

        self:makeHandler(poolCfg, fp)

        self.enemyIdx=self.enemyIdx+1
    end
end

-------------------------------------------------------------------

planeGameOverDialog=newSmallDialog:new()

function planeGameOverDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function planeGameOverDialog:initContent()
    local vo=acPlaneGameVoApi:getAcVo()
    local score=self.dataTb.score
    self.getTb={}
    for k,v in pairs(self.dataTb.getTb) do
        table.insert(self.getTb, {k, v})
    end
    local function getNumFun(info)
        local type=info[1]
        local getNum=info[2]
        if type=="gold" then
            return vo.acCfg.goldScore*getNum
        else
            local npcCfg=vo.acCfg.enemyList[type]
            return npcCfg and npcCfg.baseScore*getNum
        end
        return 0
    end
    local function sortFun(a,b)
        local npcCfg=vo.acCfg.enemyList[type]
        if getNumFun(a)>getNumFun(b) then
            return true
        end
    end
    table.sort(self.getTb, sortFun)

    local rdTb={}
    for k,v in pairs(self.dataTb.rdTb) do
        table.insert(rdTb, v)
    end

    G_addWrapLb(self.contentBg,ccp(20, self.conH-20), getlocal("ac_planegame_fight_over_desc", {FormatNumber(score)}), G_getLS(22,18), self.conW-40, {anchorCcp=ccp(0,0.5), lbType="center"})

    local reawrdH=135
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-65-reawrdH-50),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,65+reawrdH+10)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local rewardBkg = G_addScale9Sp(self.contentBg, ccp(10,65), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-20, reawrdH), {anchorCcp=ccp(0, 0), childNum=2})
    local rewardTitleBkg = G_addSp(rewardBkg, ccp(G_getW(rewardBkg)*0.5, G_getH(rewardBkg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    G_addLb(rewardTitleBkg, G_getC(rewardTitleBkg), getlocal("award"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

    local rdW=80
    self.rewardTv=nil
    local function eventHandler(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then     
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake((rdW+5)*#rdTb,rdW)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function infoFun()
                if self and self.rewardTv and self.rewardTv:getScrollEnable()==true and self.rewardTv:getIsScrolled()==false then
                    return true
                end
            end

            for k,v in pairs(rdTb) do
                local sx=(k-1)*(rdW+5)
                local icon=G_addItem(cell, self.layerNum, ccp(sx, 0), rdW, v, {anchorCcp=ccp(0,0), touchNum=3, isShowNum=true, callFun=infoFun})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isTvMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isTvMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local function callback( ... )
        return eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callback)
    local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_getW(rewardBkg)-10, rdW),nil)
    rewardTv:setPosition(ccp(5,10))
    rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    rewardBkg:addChild(rewardTv,2)
    rewardTv:setMaxDisToBottomOrTop(120)
    self.rewardTv=rewardTv

    local function closeFun()
        self:close()
    end
    local sureBtn=G_addSp(self.contentBg, ccp(self.conW*0.5, 5), "newUI_btn5.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=closeFun})
    G_addLb(sureBtn, G_getC(sureBtn), getlocal("confirm"), 22,{anchorCcp=ccp(0.5,0.5)})
end

function planeGameOverDialog:eventHandler(handler,fn,idx,cel)
    local cellH=60
    if fn=="numberOfCellsInTableView" then
        return #self.getTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        local sy=G_getH(backSprie)*0.5
        
        local vo=acPlaneGameVoApi:getAcVo()
        local info=self.getTb[idx+1]
        local type=info[1]
        local getNum=info[2]

        local typeStr=""
        local typeColor=nil
        local numStr="x"..getNum
        local pic=""
        local getNumStr=""

        if type=="gold" then
            typeStr=getlocal("ac_planegame_fight_over_type1")
            typeColor=G_ColorEquipGreen
            pic="fleetgo_reward1.png"
            getNumStr="+"..vo.acCfg.goldScore*getNum
        else
            typeStr=getlocal("ac_planegame_fight_over_type2")
            typeColor=G_ColorEquipGreen
            local npcCfg=vo.acCfg.enemyList[type]
            if npcCfg then
                pic="acPlaneGame_e"..npcCfg.model..".png"
                getNumStr="+"..npcCfg.baseScore*getNum
            end
        end

        G_addLb(cell,ccp(50, sy), typeStr,G_getLS(22,18),{anchorCcp=ccp(0,0.5), fColor=typeColor})
        local icon=G_addSp(cell, ccp(220, sy), pic, {anchorCcp=ccp(0.5,0.5)})
        icon:setScale(math.min(60/G_getW(icon), 60/G_getH(icon)))
        G_addLb(cell,ccp(265, sy), numStr,G_t6,{anchorCcp=ccp(0,0.5)})
        G_addLb(cell,ccp(500, sy), getNumStr,G_t6,{anchorCcp=ccp(0,0.5), fColor=G_ColorGreenNew})

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

-------------------------------------------------------------------

planeGameTaskDialog=newSmallDialog:new()

function planeGameTaskDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function planeGameTaskDialog:initContent()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-55),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,50)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    G_addLb(self.contentBg,ccp(self.conW*0.5, 15), getlocal("ac_planegame_task_desc"), G_getLS(22,18),{anchorCcp=ccp(0.5,0)})


    local mh=(G_SH-self.dialogHeight)*0.5
    local function nilFunc()
    end
    G_addScale9Sp(self.bgLayer, ccp(0,self.dialogHeight), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,mh), {anchorCcp=ccp(0, 0), layerNum=self.layerNum,touchNum=4, callFun=nilFunc, chilNum=1, opacity=0} )

    G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,mh), {anchorCcp=ccp(0, 1), layerNum=self.layerNum,touchNum=4, callFun=nilFunc, chilNum=1, opacity=0} )
end


function planeGameTaskDialog:eventHandler(handler,fn,idx,cel)
    local taskList=acPlaneGameVoApi:getAcVo().acCfg.taskList
    local cellH=120
    if fn=="numberOfCellsInTableView" then
        return #taskList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskInfo=acPlaneGameVoApi:getAcVo().task[idx+1]
        local taskCfg=taskList[idx+1]
        local curNum=taskInfo[1]
        local maxNum=taskCfg.value

        local cellBkg=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        local titleSp=G_addSp(cellBkg, ccp(0, G_getH(cellBkg)), "ac_common_titleBkg2.png", {anchorCcp=ccp(0,1)})

        local taskName=getlocal("ac_planegame_task_"..taskCfg.task, {curNum, maxNum})
        G_addLb(titleSp,ccp(20, G_getH(titleSp)*0.5),taskName,G_getLS(22,16),{anchorCcp=ccp(0,0.5)})

        local function drawFun()
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    G_dadian2("ac_planeGame_task", 1)
                    acPlaneGameVoApi:getAcVo():updateData(sData.data.planegame)

                    FormatItem2(sData.data.reward, true, true)

                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
            socketHelper:planegame_taskrwd(taskCfg.index, callback)
        end
        local function gotoFun()
            self:close()
        end
        if taskInfo[2]==1 then
            G_addLb(cellBkg,ccp(G_getW(cellBkg)-80, G_getH(cellBkg)*0.5),getlocal("activity_hadReward"),G_getLS(22,16),{anchorCcp=ccp(0.5,0.5)})
        elseif curNum>=maxNum then
            local btn=G_addSp(cellBkg, ccp(G_getW(cellBkg)-10, G_getH(cellBkg)*0.4), "newUI_btn4.png", {anchorCcp=ccp(1,0.5), layerNum=self.layerNum, callFun=drawFun})
            G_addLb(btn, G_getC(btn), getlocal("daily_scene_get"), 22, {anchorCcp=ccp(0.5,0.5)})
        else
            local btn=G_addSp(cellBkg, ccp(G_getW(cellBkg)-10, G_getH(cellBkg)*0.4), "newUI_btn5.png", {anchorCcp=ccp(1,0.5), layerNum=self.layerNum, callFun=gotoFun})
            G_addLb(btn, G_getC(btn), getlocal("ac_zjzb_lb8"), 22, {anchorCcp=ccp(0.5,0.5)})
        end

        local rTb=FormatItem(taskCfg.r, true, true)
        for k,v in pairs(rTb) do
            local sx=20+(k-1)*65
            local icon=G_addItem(cell, self.layerNum, ccp(sx, 5), 60, v, {anchorCcp=ccp(0,0), touchNum=3, isShowNum=true})
        end

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

-------------------------------------------------------------------
planeGameRewardDialog=newSmallDialog:new()

function planeGameRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function planeGameRewardDialog:initContent()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,15)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end


function planeGameRewardDialog:eventHandler(handler,fn,idx,cel)
    local rankList=acPlaneGameVoApi:getAcVo().acCfg.rankList
    local cellH=80
    if fn=="numberOfCellsInTableView" then
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        
        local sy=G_getH(backSprie)*0.5
        
        local curIdx=idx+1
        local rankTb=rankList[curIdx].rank
        local rd=rankList[curIdx].r
        
        local rankSp
        local cellStr="acPlaneGame2_rankCellBkg4.png"
        if curIdx==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
            cellStr="acPlaneGame2_rankCellBkg1.png"
        elseif curIdx==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
            cellStr="acPlaneGame2_rankCellBkg2.png"
        elseif curIdx==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
            cellStr="acPlaneGame2_rankCellBkg3.png"
        end
        local cellBkg=G_addSp(backSprie, ccp(0,0), cellStr, {anchorCcp=ccp(0,0)})
        cellBkg:setScaleX(G_getW(backSprie)/G_getW(cellBkg))
        cellBkg:setScaleY(G_getH(backSprie)/G_getH(cellBkg))

        if rankSp then
            rankSp:setPosition(50, sy)
            backSprie:addChild(rankSp,3)
        else
            G_addSp(cell, ccp(50, sy), "acPlaneGame2_rankNumBkg.png", {anchorCcp=ccp(0.5,0.5)})
            local numStr=(idx+1<#rankList) and rankTb[1].."-"..rankTb[2] or rankTb[1].."+"
            G_addLb(cell,ccp(50, sy),numStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        end

        local rTb=FormatItem(rd, true, true)
        for k,v in pairs(rTb) do
            local sx=110+(k-1)*75
            local icon=G_addItem(cell, self.layerNum, ccp(sx, sy), 70, v, {anchorCcp=ccp(0,0.5), touchNum=3, isShowNum=true})
        end

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end
-------------------------------------------------------------------
planeGameRankDialog=newSmallDialog:new()

function planeGameRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function planeGameRankDialog:initContent()
    self.rankList=self.dataTb.rank
    self.myRank=self.dataTb.myrank
    local isDrawed=self.dataTb.rk>0

    local vo=acPlaneGameVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.et-24*3600, vo.et)
    local str=G_getLS(getlocal("ac_planegame_rank_jssj", {timeStr}), timeStr)
    local titleBkg=G_addScale9Sp(self.contentBg, ccp(20,self.conH-5), "newUI_bkg.png", CCRect(5,9,1,1), CCSizeMake(self.conW-40, 50), {anchorCcp=ccp(0,1)} )
    G_addLb(titleBkg,G_getC(titleBkg),str,G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})

    local sy=self.conH-100
    G_addLb(self.contentBg,ccp(50, sy),getlocal("ac_planegame_rank_lb1"),G_t6,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.contentBg,ccp(300, sy),getlocal("ac_planegame_rank_lb2"),G_t6,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.contentBg,ccp(500, sy),getlocal("ac_planegame_rank_lb3"),G_t6,{anchorCcp=ccp(0.5,0.5)})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-160-125),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,160)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    G_addInfoBtn(self.contentBg, self.layerNum, ccp(self.conW-5, self.conH-5), 3, "ac_planegame_rank_info",{anchorCcp=ccp(1,1)})

    local myRankBkg=G_addScale9Sp(self.contentBg, ccp(10,100), "acPlaneGame2_rankCellBkg.png", CCRect(516,25,1,1), CCSizeMake(self.conW-20, 58), {anchorCcp=ccp(0,0)} )
    local sy=G_getH(myRankBkg)*0.5
    
    local rankStr=(vo.myrank and vo.myrank>0) and vo.myrank or getlocal("dimensionalWar_out_of_rank")
    local nameStr=playerVoApi:getPlayerName()
    local scoreNum=vo.score or 0
    
    local rankSp
    if tonumber(rankStr)==1 then
        rankSp=CCSprite:createWithSpriteFrameName("top1.png")
    elseif tonumber(rankStr)==2 then
        rankSp=CCSprite:createWithSpriteFrameName("top2.png")
    elseif tonumber(rankStr)==3 then
        rankSp=CCSprite:createWithSpriteFrameName("top3.png")
    end
    if rankSp then
        rankSp:setPosition(50, sy)
        myRankBkg:addChild(rankSp,3)
    else
        if vo.myrank and vo.myrank>0 then
            G_addLb(myRankBkg,ccp(50, sy),rankStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        else
            G_addWrapLb(myRankBkg,ccp(20, sy),rankStr,G_getLS(20,16),180,{anchorCcp=ccp(0,0.5)})
        end
    end

    G_addLb(myRankBkg,ccp(300, sy),nameStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(myRankBkg,ccp(500, sy),scoreNum,G_t6,{anchorCcp=ccp(0.5,0.5)})

    local function showReward()
        local td = planeGameRewardDialog:new()
        local dataTb={}
        local params = {width = 600, height = 680, layerNum = self.layerNum+1, parent = self, titleStr = getlocal("ac_planegame_rankReward_title"), dataTb=dataTb, noTouch=true}
        td:init(params)
    end
    G_addSp(self.bgLayer, ccp(20, 35), "newUI_box.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showReward, scale=1.5})
 
    local function drawFun()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acPlaneGameVoApi:getAcVo():updateData(sData.data.planegame)

                FormatItem2(sData.data.reward, true, true)

                self:close()
            end
        end
        socketHelper:planegame_rankrwd(self.myRank, callback)
    end
    local descLb=G_addLb(self.contentBg,ccp(self.conW*0.5, 80),getlocal("ac_planegame_rank_sztj", {vo.acCfg.rankScore}),G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
    if isDrawed==false and acPlaneGameVoApi:acIsStop()==true and vo.myrank and vo.myrank>0 then
        local drawBtn=G_addSp(self.bgLayer, ccp(self.conW*0.5,20), "newUI_btn5.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, callFun=drawFun})
        G_addLb(drawBtn, G_getC(drawBtn), getlocal("daily_scene_get"), 22,{anchorCcp=ccp(0.5,0.5)})
    else
        descLb:setPositionY(50)
    end
end

function planeGameRankDialog:eventHandler(handler,fn,idx,cel)
    local data = self.rankList or {}
    local cellH=60
    if fn=="numberOfCellsInTableView" then
        return #data
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        
        local sy=G_getH(backSprie)*0.5
        
        local rankStr=idx+1
        local nameStr=data[idx+1][2]
        local scoreNum=data[idx+1][3]
        
        local rankSp
        if tonumber(rankStr)==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rankStr)==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rankStr)==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setPosition(50, sy)
            backSprie:addChild(rankSp,3)
        else
             local numBkg=G_addSp(cell, ccp(60, sy), "acPlaneGame2_rankNumBkg.png", {anchorCcp=ccp(0.5,0.5)})
            G_addLb(numBkg,ccp(G_getW(numBkg)*0.5, sy),rankStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        end

        G_addLb(cell,ccp(300, sy),nameStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        G_addLb(cell,ccp(500, sy),scoreNum,G_t6,{anchorCcp=ccp(0.5,0.5)})

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end


