TDMapScene=commonDialog:new()

function TDMapScene:new(layerNum, chapterId, infoIdx, idx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- require "luascript/script/game/towerDefense/core/TDGlobal"
    require "luascript/script/game/towerDefense/core/TDCell"
    require "luascript/script/game/towerDefense/core/TDCellVo"
    require "luascript/script/game/towerDefense/core/TDCellVoApi"
    require "luascript/script/game/towerDefense/core/TDMap"
    require "luascript/script/game/towerDefense/core/TDMapScene"
    require "luascript/script/game/towerDefense/core/TDMapSceneVoApi"
    require "luascript/script/game/towerDefense/core/TDMapVo"
    require "luascript/script/game/towerDefense/core/TDMapVoApi"
    require "luascript/script/game/towerDefense/core/TDMonster"
    require "luascript/script/game/towerDefense/core/TDMonsterVo"
    require "luascript/script/game/towerDefense/core/TDMonsterVoApi"
    require "luascript/script/game/towerDefense/core/TDTower"
    require "luascript/script/game/towerDefense/core/TDTowerVo"
    require "luascript/script/game/towerDefense/core/TDTowerVoApi"
    require "luascript/script/game/towerDefense/core/TDBirthplaceCtr"

    require "luascript/script/game/towerDefense/ui/TDFightResultDialog"

    self.layerNum=layerNum
    self.chapterId=chapterId
    self.mapDataCfg=require ("luascript/script/game/towerDefense/mapData/map/map"..chapterId)

    TDMapSceneVoApi:initMapData(self.mapDataCfg, self.chapterId, infoIdx, idx)

    self.tickTime=0
    self.curRidNum=1
    return nc
end

function TDMapScene:showDialog(layerNum, chapterId, infoIdx, idx)
    G_closeAllCommonDialog()
    local openDialog=TDMapScene:new(layerNum, chapterId, infoIdx, idx)
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function TDMapScene:initTableView()
    G_ap("public/towerDefence/tdMapCell")
    G_ap("public/towerDefence/tdSelectChapter", 1, true)

    G_ap("public/towerDefence/tdEff", 1, true)
    G_ap("public/towerDefence/tdEff2", 1, true)
    G_ap("public/towerDefence/tdMap")
    G_ap("public/towerDefence/tdTowerFire", 1, true)

    local idTb=TDTowerVoApi:getMapMonsterIdTb(self.chapterId)
    for k,v in pairs(idTb) do
        G_ap("public/towerDefence/monster/monster_m"..k)
    end

    local useTowerIdTb=nil
    if TDMapSceneVoApi:getIsOther()~=nil then
        useTowerIdTb=TDMapSceneVoApi:getTdCfg().towerTypeNum
    else
        useTowerIdTb=TDSelectChapterVoApi:getUseTowerb()
    end
    for k,v in pairs(useTowerIdTb) do
        G_ap("public/towerDefence/tower/tower_t"..v)
    end

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    self.scene=G_getLayer()
    self.fightLayer=G_getLayer()
    self.bkgLayer=G_getLayer()
    self.effLayer=G_getLayer()
    self.UiLayer=G_getLayer()

    -- self.monsterMag=xxlMonsterMag:new()
    -- self.soliderMag=xxlSoliderMag:new()

    self.playBtn=nil
    self.pauseBtn=nil
    self.speedSp=nil

    self.bgLayer:setOpacity(0)
    G_setP(self.closeBtn, ccp(9999,0))
    self.bgLayer:addChild(self.scene)

    self:initMap()
    self:initScene()
    self:initLine()

    self:start()

    self:showGuid()

    return self.scene
end

function TDMapScene:showGuid()
    if TDMapSceneVoApi:getIsOther()==nil and TDGuideMgr.isGuiding == true then
        TDGuideMgr:toNextStep()
        local step=TDGuideMgr:getCurStep()
        if step==TDGuideMgr.stepNum_chapterStart then
            self.going=false
            self:initClkSp(step)
        end
    end
end

function TDMapScene:initClkSp(step)
    if self.clkSp1 then
        self.clkSp1:removeFromParentAndCleanup(true)
        self.clkSp1=nil
    end
    local function callFun()
        if self.clkSp1 then
            self.clkSp1:removeFromParentAndCleanup(true)
            self.clkSp1=nil
            self:showGuid()
        end
    end
    local clickRect=TDGuidCfg[step].clickRect
    self.clkSp1=G_addScale9Sp(sceneGame, ccp(clickRect.origin.x, clickRect.origin.y), "td_map_ui_bkg.png", CCRect(2,2,1,1), CCSizeMake(clickRect.size.width, clickRect.size.height), {anchorCcp=ccp(0,0), setOpacity=255, callFun=callFun, layerNum=self.layerNum, chilNum=99} )
end

function TDMapScene:dispose()
    G_rp("public/towerDefence/tdMapCell")
    G_rp("public/towerDefence/tdSelectChapter", 1)

    G_rp("public/towerDefence/tdEff", 1)
    G_rp("public/towerDefence/tdEff2", 1)
    G_rp("public/towerDefence/tdMap")
    G_rp("public/towerDefence/tdTowerFire", 1)

    local idTb=TDTowerVoApi:getMapMonsterIdTb(self.chapterId)
    for k,v in pairs(idTb) do
        G_rp("public/towerDefence/monster/monster_m"..k)
    end


    local useTowerIdTb=nil
    if TDMapSceneVoApi:getIsOther()~=nil then
        useTowerIdTb=TDMapSceneVoApi:getTdCfg().towerTypeNum
    else
        useTowerIdTb=TDSelectChapterVoApi:getUseTowerb()
    end
    for k,v in pairs(useTowerIdTb) do
        G_rp("public/towerDefence/tower/tower_t"..v)
    end

    if self.clkSp1 then
        self.clkSp1:removeFromParentAndCleanup(true)
        self.clkSp1=nil
        self:showGuid()
    end
    self.going=false
    TDMapSceneVoApi:dispose()

    self.scene=nil
    self.fightLayer=nil
    self.bkgLayer=nil
    self.effLayer=nil
    self.UiLayer=nil

    self.playBtn=nil
    self.pauseBtn=nil
    self.speedSp=nil

    self.bgLayer:removeAllChildrenWithCleanup(true)
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self=nil

end

function TDMapScene:initLine()
    local pathTb=TDMapVoApi:getPathTb()
    for k,v in pairs(pathTb) do
        for k2,v2 in pairs(v) do
            v2:showLine(v[k2+1])
        end
    end
end

function TDMapScene:close()
    self:close2()
    TDSoundMag:stopAllSound()
    StopBackGroundMusic()
    PlayBackGroundEffect(audioCfg.backGround)
end

function TDMapScene:initScene()
    self.scene:addChild(self.bkgLayer, 1)
    self.scene:addChild(self.fightLayer, 2)
    self.scene:addChild(self.effLayer, 3)
    self.scene:addChild(self.UiLayer,  4)

    -- ui
    local topBkg=G_addScale9Sp(self.UiLayer, ccp(0, G_SH), "td_map_ui_bkg.png", CCRect(25,25,1,1), CCSizeMake(G_SW,50), {anchorCcp=ccp(0,1)} )
    local topW=G_getW(topBkg)
    local topH=G_getH(topBkg)

    local btnX=G_SW-138
    local btnY=G_SH-86
    
    local function closeHandler()
        if TDMapSceneVoApi:getIsOther()~=nil then
            self:close()
            G_closeAllCommonDialog()
            infoStationVoApi:showMainDialog(self.layerNum)
            do return end
        end

        if TDGuideMgr:canClose(self.chapterId)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("td_lb18"),30)
            do return end
        end
        TDSoundMag:stopAllSound()
        self.going=false
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.towerDefence then
                TDSelectChapterVoApi:update(sData.data.towerDefence)
                
                self:close()
                G_closeAllCommonDialog()

                require "luascript/script/game/towerDefense/core/TDMapScene"
                TDMapScene:showDialog(self.layerNum, self.chapterId)
            end
        end
        
        local function repertFun()
            socketHelper:towerDefence_start(self.chapterId%10000, self.chapterId>10000 and 2 or 1, realSwitchSubTab)
        end
        local function quitFun()
            TDGuideMgr:endNewGuid()
            self:close()
            G_closeAllCommonDialog()
            TDSelectChapterDialog:showDialog(self.layerNum, self.chapterId)
        end
        local function closeFun()
            self.going=true
            self.playBtn:setPosition(9999,btnY)
            self.pauseBtn:setPosition(G_SW-20,btnY)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),quitFun,getlocal("dialog_title_prompt"),getlocal("td_lb15"),nil,self.layerNum+1,nil,nil,repertFun,getlocal("confirm"),getlocal("td_lb3"), true, nil, nil, closeFun)
    end
    G_addBtn(self.UiLayer, self.layerNum, ccp(G_SW, G_SH), "", "td_sel_ui_closeBtn1.png", "td_sel_ui_closeBtn2.png", closeHandler, {anchorCcp=ccp(1,1)})

    -- -------
    local function speedFun()
        local curSpeed=TDMapSceneVoApi:getSpeed()
        if TDMapSceneVoApi:getIsOther()~=nil then
            if curSpeed==1 then
                curSpeed=2
            elseif curSpeed==2 then
                curSpeed=4
            else
                curSpeed=1
            end

            TDMapSceneVoApi:setSpeed(curSpeed)
            do return end
        end

        if TDGuideMgr:canClose(self.chapterId)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("td_lb18"),30)
            do return end
        end
        self:showGuid()
        
        local speedCfg=towerDefenceCfg.speedUp
        local playerLv=playerVoApi:getPlayerLevel()
        local playerVip=playerVoApi:getVipLevel()
        local lastCid=TDSelectChapterVoApi:getLastChapterIdTb(1)
        local sTb={speedCfg[1].speed, speedCfg[2].speed, speedCfg[3].speed}
        if curSpeed==sTb[1] then
            if playerLv>=speedCfg[2].needPlayerLv then
                curSpeed=sTb[2]
            else
                curSpeed=sTb[1]
                local tipStr=getlocal("td_lb22", {speedCfg[2].needPlayerLv, speedCfg[2].needLv})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            end
        elseif curSpeed==sTb[2] then
            if playerVip>=speedCfg[3].needVip or playerLv>=speedCfg[3].needPlayerLv and lastCid>=speedCfg[3].needLv then
                curSpeed=sTb[3]
            else
                curSpeed=sTb[1]
                local tipStr=getlocal("td_lb14", {speedCfg[3].needVip, speedCfg[3].needPlayerLv, speedCfg[3].needLv})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            end
        else
            curSpeed=sTb[1]
        end
        TDMapSceneVoApi:setSpeed(curSpeed)
    end
    
    self.speedSp=G_addSp(self.UiLayer, ccp(btnX,btnY), "td_map_ui_speed1.png", {layerNum=self.layerNum+1, touchNum=5, callFun=speedFun, anchorCcp=ccp(0.5,0.5)})

    -- -------
    local btnX=G_SW-20
    local function playHandler()
        -- SimpleAudioEngine:sharedEngine():pauseAllSounds()
        -- SimpleAudioEngine:sharedEngine():resumeAllEffects()
        self.going=true
        self.playBtn:setPosition(9999,btnY)
        self.pauseBtn:setPosition(btnX,btnY)
    end
    local menu,btn=G_addBtn(self.UiLayer, self.layerNum, ccp(btnX,btnY), "", "td_map_ui_play.png", "td_map_ui_play.png", playHandler, {anchorCcp=ccp(1,0.5), childNum=2})
    self.playBtn=btn
    G_setP(self.playBtn, ccp(9999,btnY))
    
    local function pauseHandler()
        TDSoundMag:stopAllSound()
        -- SimpleAudioEngine:sharedEngine():pauseAllEffects()
        self.going=false
        self.pauseBtn:setPosition(9999,btnY)
        self.playBtn:setPosition(btnX,btnY)
    end
    local menu2,btn2=G_addBtn(self.UiLayer, self.layerNum, ccp(btnX,btnY), "", "td_map_ui_pause.png", "td_map_ui_pause.png", pauseHandler, {anchorCcp=ccp(1,0.5), childNum=2})
    self.pauseBtn=btn2

    -- --------------
    local cy=topH*0.5
    G_addSp(topBkg, ccp(20,cy), "td_map_ui_icon1.png", {anchorCcp=ccp(0,0.5)})
    self.bsLb=G_addLb(topBkg, ccp(80,cy), "0/0", 22, {anchorCcp=ccp(0,0.5)})

    G_addSp(topBkg, ccp(200,cy), "td_map_ui_icon2.png", {anchorCcp=ccp(0,0.5)})
    self.resLb=G_addLb(topBkg, ccp(260,cy), TDMapSceneVoApi:getResNum(), 22, {anchorCcp=ccp(0,0.5)})

    local mapHp=TDMapSceneVoApi:getCurChapterCfg().maxHp
    G_addSp(topBkg, ccp(360,cy), "td_map_ui_icon3.png", {anchorCcp=ccp(0,0.5)})
    self.mapHpLb=G_addLb(topBkg, ccp(420,cy), mapHp.."/"..mapHp, 22, {anchorCcp=ccp(0,0.5)})

    self.towerInfoBkg=G_addScale9Sp(self.UiLayer, ccp(0, 0), "td_map_ui_bkg.png", CCRect(25,25,1,1), CCSizeMake(G_SW,50), {anchorCcp=ccp(0,0)} )
    self.towerInfoBkg:setVisible(false)
    local tw=G_getW(self.towerInfoBkg)
    local th=G_getH(self.towerInfoBkg)

    self.tiIconSp=G_addSp(self.towerInfoBkg, ccp(35,th*0.5), "td_icon_1.png", {anchorCcp=ccp(0,0.5)})
    self.tiLb1=G_addLb(self.towerInfoBkg, ccp(80,th*0.5), "", G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    self.tiLb2=G_addLb(self.towerInfoBkg, ccp(300,th*0.5), "", G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    self.tiLb3=G_addLb(self.towerInfoBkg, ccp(450,th*0.5), "", G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    -- self.djsLb=G_addLb(self.UiLayer, ccp(10,G_SH-80), getlocal("td_lb5",{0}), G_getLS(22,18), {anchorCcp=ccp(0,1)})
end

function TDMapScene:setSpeed(speed)
    self.speedSp:initWithSpriteFrameName("td_map_ui_speed"..speed..".png")
end

function TDMapScene:initMap()
    local mapLayer=G_getLayer()
    G_setP(mapLayer, ccp(0, 0))
    G_setA(mapLayer, ccp(0, 0))
    self.fightLayer:addChild(mapLayer,1)
    TDMapSceneVoApi:initMap(mapLayer, self.layerNum, self.mapDataCfg, self)
    self.mapLayer=mapLayer
end

function TDMapScene:buildFun(cell, tdId)
    local vo=cell.vo
    local tdCfg=towerDefenceCfg.casemateList[tdId]
    local posTb=ccp(vo.sx, vo.sy)
    local tdsp=TDTowerVoApi:getTower(tdCfg, posTb, cell)
    cell:setTower(tdsp)
    TDMapSceneVoApi:addTdsp(tdsp)
end

function TDMapScene:start()
    if TDMapSceneVoApi:getIsOther()==nil and TDGuideMgr.isGuiding==true then
        TDGuideMgr.isFirst=true
        local cell1=TDMapSceneVoApi:getBuildCellTb()[6]
        self:buildFun(cell1, 5)
    end

    TDBirthplaceCtr:init()
    self.going=true
end

function TDMapScene:tick2()
    if self.going==false then
        return
    end

    local tickFun=TDMapSceneVoApi:getTickFun()
    if tickFun then
        tickFun()
    end
    TDBirthplaceCtr:tick()
    local curBNum=TDBirthplaceCtr:getCurBNum()
    local maxBNum=TDBirthplaceCtr:getMaxBNum()
    self.bsLb:setString(curBNum.."/"..maxBNum)

    local djsNum=TDBirthplaceCtr:getNextStartTime() or 0
    if djsNum==1 and curBNum+1==maxBNum then
        self:playBossEff()
    end

    self:updateChildNum()
end

function TDMapScene:playBossEff()
    TDSoundMag:playSound(1)
    local curSpeed=TDMapSceneVoApi:getSpeed()
    local playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18,9,10,11,12,13,14,15,16,17,18}
    G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH*0.6), 54, "td_boss_show_eff", {anchorCcp=ccp(0.5,0.5), delay=0.08/curSpeed, chilNum=100, isOne=true, isblend=false, playTb=playTb, scale=1.28})
end

function TDMapScene:updateChildNum()
    local mTb=TDMapSceneVoApi:getMspTb()
    local function sortfunction(a,b)
        if a and a.vo and b and b.vo then
            return a.vo.sy<b.vo.sy
        end
    end
    table.sort(mTb, sortfunction)
    TDMapSceneVoApi:setMspTb(mTb)

    local parentSp=TDMapVoApi:getMapMainNode()
    for k,v in pairs(mTb) do
        if v and v.vo and v.mNode then
            v.vo.childNum=(10000-k)*2
            parentSp:reorderChild(v.mNode, v.vo.childNum)
        end
    end

end

function TDMapScene:updateResNum(resNum)
    self.resLb:setString(resNum)
end

function TDMapScene:updateMapHp(mapHp)
    if self.mapHpLb then
        local maxMapHp=TDMapSceneVoApi:getCurChapterCfg().maxHp
        self.mapHpLb:setString(mapHp.."/"..maxMapHp)
    end
end

function TDMapScene:showTowerInfo(towerVo)
    local tType=towerVo.type
    local tLv=towerVo.lv
    self.towerInfoBkg:setVisible(true)
    self.tiIconSp:initWithSpriteFrameName("td_icon_"..tType..".png")
    self.tiLb1:setString(getlocal("td_name"..tType)..G_LV()..tLv)
    if towerVo.type==4 then
        local dmgStr=(towerVo.dmg[1]*5).."~"..(towerVo.dmg[3]*5)
        self.tiLb2:setString(getlocal("td_lb_sx2", {dmgStr}))
    else
        self.tiLb2:setString(getlocal("td_lb_sx2", {towerVo.dmg*5}))
    end
    self.tiLb3:setString(getlocal("td_lb_sx3", {towerVo.attackRange}))
end

function TDMapScene:hideTowerInfo()
    self.towerInfoBkg:setVisible(false)
end

function TDMapScene:fastTick(dt)
    dt=dt*TDMapSceneVoApi:getSpeed()
    self.tickTime=self.tickTime+dt
    if self.tickTime>=1 then
        self.tickTime=self.tickTime-1
        self:tick2()
    end

    TDMapVoApi:towerCanLevelUp()

    if self.going==false then
        return
    end


    TDBirthplaceCtr:fastTick(dt)

    local isAllDie=true
    local mTb=TDMapSceneVoApi:getMspTb()
    for k,v in pairs(mTb) do
        v:move(dt)
        if v.isDie~=true then
            isAllDie=false
        end
    end

    if isAllDie==true and TDBirthplaceCtr:isGameOver() then
        local starNum=TDMapSceneVoApi:getStarNum()
        TDMapSceneVoApi:gameOver(starNum>0, self.layerNum)
    end

    local tdTb=TDMapSceneVoApi:getTdspTb()
    for k2,v2 in pairs(tdTb) do
        v2:work(dt)
    end

end





