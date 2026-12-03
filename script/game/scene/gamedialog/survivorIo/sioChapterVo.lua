sioChapterVo={}
function sioChapterVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.testStr = ""
    self.mapScaleTime = 2 --地图缩放时间 秒
    return nc
end

function sioChapterVo:dispose()
    local cfg=sioFightVoApi:getCfg()
    for k,v in pairs(self.lvCfg.fList) do
        local npcId = cfg.npcList[ cfg.fList[v].npcId ].model
        G_rp("public/sio/monster/monster_m"..npcId)
    end
    local npcId = cfg.npcList[ self.lvCfg.eid ].model
    G_rp("public/sio/monster/monster_m"..npcId)
    self.makeOver=false --本关卡是否出兵结束
    self.curIdx=0
    self.makeList={}
    self.m2WaitNum = 0
    self.m2Time = 0
end

function sioChapterVo:getChapterCfg()
    return self.lvCfg
end

function sioChapterVo:initData(chapterId, mVoList, monsterLayer, uiLayer, cacheTb)
    self.chapterId=chapterId
    self.mVoList=mVoList
    self.monsterLayer=monsterLayer
    self.uiLayer=uiLayer
    self.m2WaitNum = 0
    self.m2Time = 0

    local cfg=sioFightVoApi:getCfg()
    self.lvCfg=cfg.lvList[chapterId]
    self.selectSkillList=G_clone(cfg.selectSkillList[self.lvCfg.selectSkillList])
    -- self.eHpRate= 1 -- eHpRate=敌人血量系数（包括boss）
    -- self.eDmgRate= 1 -- eDmgRate=敌人攻击系数（包括boss）
    -- self.shootTimeRate= 1 -- shootTimeRate=射击子弹的时间间隔系数（包括boss）（需要设定公式，比如是除，还是减之类的
    -- self.speedRate= 1 -- speedRate=子弹移动速度系数（包括boss）（需要设定公式，比如是乘法还是加法
    self.killScore= 1 -- killScore=每个敌军被击杀获得积分系数（包括boss）---
    self.mapId=self.lvCfg.mapId

    self.curIdx=cacheTb and cacheTb.curIdx or 0 --当前第几波
    self.curExp=cacheTb and cacheTb.curExp or 0
    self.playTime=cacheTb and cacheTb.playTime or 0 --游戏时间
    self.killNum=cacheTb and cacheTb.killNum or 0 --击杀数量
    self.scoreNum=cacheTb and cacheTb.scoreNum or 0 --游戏得分
    self.playerLv=cacheTb and cacheTb.playerLv or 1 --玩家等级
    self.makeOver=false --本关卡是否出兵结束
    self.makeList={}
    self.bVoTb={} --本场所有怪物子弹池
    self.playerVo=sioFightVoApi:getPlayerVo()
    self.refRange = cfg.refRange
    self.gameTime = self.lvCfg.time
    self.playTime2=cacheTb and cacheTb.playTime2 or 0 --游戏时间

    for k,v in pairs(self.lvCfg.fList) do
        local npcId = cfg.npcList[ cfg.fList[v].npcId ].model
        G_ap("public/sio/monster/monster_m"..npcId)
    end
    local npcId = cfg.npcList[ self.lvCfg.eid ].model
    G_ap("public/sio/monster/monster_m"..npcId)

    -- self.testStr = string.format("攻%s_血%s_拾取%s\n", self.playerVo:getAttNum(), self.playerVo.cacheTb.curHp, self.playerVo.cacheTb.dr)
end

function sioChapterVo:getBVoTb()
    return self.bVoTb
end

function sioChapterVo:setBVoTb(bVo)
    table.insert(self.bVoTb, bVo)
end

function sioChapterVo:initUI(uiLayer, fScene)
    self.uiLayer=uiLayer
    self.fScene=fScene
    self.uiLayerNum=self.fScene.layerNum+2

    local lvBkg=G_addSp(uiLayer, ccp(25, G_SH-30), "zjdmx_fight_ui_lbBkg.png", {anchorCcp = ccp(0, 0.5), childNum = 99})
    G_addSp(lvBkg, ccp(0, 15), "zjdmx_fight_ui_icon_ship.png", {anchorCcp = ccp(0.5, 0.5)})
    self.lvLb=G_addLb(lvBkg, ccp(40, 15), G_LV().."1", 22, {anchorCcp = ccp(0.5, 0.5)})

    local killBkg=G_addScale9Sp(uiLayer, ccp(180, G_SH-30), "zjdmx_fight_ui_lbBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(120, 24), {anchorCcp = ccp(0, 0.5)})
    G_addSp(killBkg, ccp(0, 15), "zjdmx_fight_ui_icon_monster.png", {anchorCcp = ccp(0.5, 0.5)})
    self.killLb=G_addLb(killBkg, ccp(35, 15), "0", 22, {anchorCcp = ccp(0, 0.5)})

    local timeBkg=G_addSp(uiLayer, ccp(G_SW*0.5, G_SH-120), "zjdmx_fight_mainUI_topBkg.png", {anchorCcp = ccp(0.5, 0.5)})
    G_addSp(timeBkg, ccp(G_getW(timeBkg)*0.5-65, G_getH(timeBkg)*0.5), "zjdmx_fight_ui_icon_time.png", {anchorCcp = ccp(0.5, 0.5)})
    self.timeLb=G_addLb(timeBkg, ccp(G_getW(timeBkg)*0.5+5, G_getH(timeBkg)*0.5), "00:00", 30, {anchorCcp = ccp(0.5, 0.5), bold=true, ccc3(255,198,191)})

    AddProgramTimer(uiLayer, ccp(G_SW*0.25, G_SH-75), 74751, 11, "", "zjdmx_fight_ui_proBkg.png", "zjdmx_fight_ui_proBlue.png", 11,nil,nil,nil,nil,18,nil,5)
    local ccprogress = uiLayer:getChildByTag(74751)
    ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    ccprogress:setPercentage(100)
    self.hpSp = ccprogress
    self.hpLb=G_addLb(uiLayer, ccp(G_SW*0.25, G_SH-75), "0", 20, {anchorCcp = ccp(0.5, 0.5), childNum=999})
    self:updateHp(self.playerVo:getMaxHp(), self.playerVo:getMaxHp())

    AddProgramTimer(uiLayer, ccp(G_SW*0.75, G_SH-75), 74752, 11, "", "zjdmx_fight_ui_proBkg.png", "zjdmx_fight_ui_proGreen.png", 11,nil,nil,nil,nil,18,nil,5)
    local ccprogress = uiLayer:getChildByTag(74752)
    ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    ccprogress:setPercentage(0)
    self.expSp = ccprogress
    self.expLb=G_addLb(uiLayer, ccp(G_SW*0.75, G_SH-75), getlocal("zjdmx_fight_exp_lb", {0}), 20, {anchorCcp = ccp(0.5, 0.5), childNum=999})

    local function pauseFun()
        local fightVo=sioFightVoApi:getFgithVo()
        fightVo:pause()
        sioFightVoApi:showPausePanel(self.uiLayerNum)
        -- local mapVo=sioFightVoApi:getMapVo()
        -- local moveLayer = sioFightVoApi:getMoveLayer()
        -- local allScaleNum = -0.1 --总缩放值
        -- self.curMapScaleTime = self.mapScaleTime --缩放总时长
        -- self.mapScaleSpeed = allScaleNum / self.mapScaleTime --每秒缩放速度
    end
    G_addSp(uiLayer, ccp(G_SW-20,G_SH-10), "zjdmx_fight_mainUI_pauseBtn.png", {anchorCcp = ccp(1, 1), layerNum = self.uiLayerNum, callFun = pauseFun})
end

function sioChapterVo:updateHp(curHp, maxHp)
    curHp = math.ceil(curHp)
    maxHp = math.ceil(maxHp)
    self.hpSp:setPercentage(curHp/maxHp*100)
    self.hpLb:setString(getlocal("zjdmx_fight_hp_lb", {curHp, maxHp}))
end

-- function sioChapterVo:updateTestUi()
--     if self.testLb==nil then
--         self.testLb=G_addWrapLb(self.uiLayer, ccp(5, G_SH-230), "testInfo", 22, 300,{anchorCcp = ccp(0, 1)})

--         local checkBox
--         local function clickHandler()
--             PlayEffect(audioCfg.mouseClick)
--             self.isYouHua = not sioFightVoApi:getIsYouHua()
--             sioFightVoApi:setIsYouHua(self.isYouHua)
--             checkBox:setVisible(self.isYouHua)
--             if self.mVoList then
--                 for k,v in pairs(self.mVoList) do
--                     if v.shSp then
--                         v.shSp:removeFromParentAndCleanup(true)
--                         v.shSp=nil
--                     end
--                     if v.wbkg then
--                         v.wbkg:removeFromParentAndCleanup(true)
--                         v.wbkg=nil
--                     end
--                 end
--             end
--         end
--         checkBox=LuaCCSprite:createWithSpriteFrameName("common_select1.png",clickHandler)
--         checkBox:setTouchPriority(-(self.uiLayerNum - 1) * 20 - 20)
--         checkBox:setPosition(30,G_SH-200)
--         checkBox:setVisible(sioFightVoApi:getIsYouHua())
--         self.uiLayer:addChild(checkBox,2)

--         local uncheckBox=LuaCCSprite:createWithSpriteFrameName("common_select2.png",clickHandler)
--         uncheckBox:setPosition(checkBox:getPosition())
--         uncheckBox:setTouchPriority(-(self.uiLayerNum - 1) * 20 - 20)
--         self.uiLayer:addChild(uncheckBox,1)
--         G_addLb(self.uiLayer, ccp(50, G_SH-200), "启用优化", 22, {anchorCcp = ccp(0, 0.5)})
--     end
-- end

-- function sioChapterVo:updateTestLb()
--     if self.testLb then
--         local testStr="怪物数量:"..#self.mVoList.."\n"
--         testStr = testStr.."当前第"..self.curIdx.."波\n"
--         testStr = testStr..self.testStr
--         self.testLb:setString(testStr)
--     else
--         self:updateTestUi(dt)
--     end
-- end

-- 第二种刷怪方式，定时检测，保持场上一直有怪
function sioChapterVo:checkMakeMonster2()
    if self.curIdx==self.boosFid or self.makeOver==true then
        return
    end
    local needLen = self.lvCfg.drv - #self.mVoList
    if needLen>0 then
        self.m2WaitNum = needLen
    end
end

function sioChapterVo:tick()
    self.playTime=self.playTime+1
    self.playTime2=self.playTime2+1
    if self.gameTime+1<= self.playTime2 then
        self:gameOver(2)
        return
    end
    if self.playTime==1 then
        self:checkMakeMonster2() --一上来默认刷一波先
    end
    self.timeLb:setString(GetTimeStrForFleetSlot2(math.max(self.gameTime-self.playTime2, 0)))
    if self.playTime2%self.lvCfg.drt==0 then
        self:checkMakeMonster2()
    end

    for i=self.curIdx+1,#self.makeFTb do
        local cfg = self.makeFTb[i]
        if cfg.aTime and cfg.aTime<self.playTime then
            -- self.testStr = self.testStr.."时间到了，开始第"..i.."波,time"..cfg.aTime.."_playTime_"..self.playTime.."\n"
            self:addMakeList(self.makeFTb[i])
        end
    end

    -- 波次怪刷完了，进行下一波
    if #self.makeList<1 and self.makeOver==false then
        local isAllM2 = true
        for k,v in pairs(self.mVoList) do
            if v.isM2==false or v.isM2==nil then
                isAllM2=false
            end
        end
        if isAllM2==true then
            -- self.testStr = self.testStr.."怪物都杀完了，开始下一波\n"
            self:addMakeList()
        end
    end
end

function sioChapterVo:addKillNum(addNum)
    self.killNum=self.killNum+addNum
    self.killLb:setString(self.killNum)
end

function sioChapterVo:addScoreNum(addNum)
    self.scoreNum=self.scoreNum+addNum
    -- self.scoreLb:setString(getlocal("sio_fight_ui_score", {self.scoreNum}))
end

function sioChapterVo:addPlayerLv(addNum)
    self.playerLv=self.playerLv+addNum
    self.lvLb:setString(G_LV()..self.playerLv)
end

function sioChapterVo:fastTick(dt)
    sioDropVoApi:fastTick(dt)

    if self.curMapScaleTime and self.curMapScaleTime>0 then
        local mapVo=sioFightVoApi:getMapVo()
        local moveLayer = sioFightVoApi:getMoveLayer()
        local curScale = moveLayer:getScale()
        self.curMapScaleTime = self.curMapScaleTime - dt
        mapVo:scaleMap(curScale+self.mapScaleSpeed*dt)
    end

    local len=#self.bVoTb
    for i=len,1,-1 do
        local v=self.bVoTb[i]
        local isRemove=v:move(dt, self.playerVo)
        if isRemove==true or (v.isUsing~=nil and v.isUsing==false) then
            table.remove(self.bVoTb, i)
        end
    end
    -- self:updateTestLb()

    if self.m2WaitNum>0 then
        self.m2Time = self.m2Time + dt
        local rTime = self.lvCfg.drt/self.lvCfg.drv
        if self.m2Time<rTime then
            return
        end
        local needLen = math.floor(self.m2Time/rTime)
        self.m2Time = self.m2Time % rTime
        local fid=self.lvCfg.fList[self.curIdx]
        local px,py = self.playerVo.x,self.playerVo.y
        for i=1,needLen do
            local r = math.random(0,360)
            local sx,sy = G_moveXY2(px,py, r, math.random(self.refRange[1],self.refRange[2]))
            local mVo=sioFightPool:getMonsterVo(sx, sy, self.lvCfg.eid, self.monsterLayer, fid, r, true)
            table.insert(self.mVoList, mVo)
            self.m2WaitNum = self.m2WaitNum - 1
        end
    end
end

function sioChapterVo:updateExp(addNum)
    addNum = self.playerVo:getExpAdd(addNum)
    local expTb=self.lvCfg.upExp
    -- if self.playerLv>=self.lvCfg.upLimit then
    --     return
    -- end
    self.curExp = self.curExp + addNum
    local needExp=expTb[self.playerLv] or expTb[#expTb]
    local proNum = (self.curExp/needExp)
    if proNum>1 then
        proNum=proNum-1
        self.curExp=self.curExp-needExp
        self:levelUp()
    end
    proNum = math.min(proNum*100, 100)
    -- if self.playerLv>=self.lvCfg.upLimit then
    --    proNum = 100
    -- end
    self.expSp:setPercentage(proNum)
    self.expLb:setString(getlocal("zjdmx_fight_exp_lb", {math.floor(proNum)}))
    
end

function sioChapterVo:levelUp()
    self:addPlayerLv(1)
    sioFightVoApi:showSelectSkillPanel()
end

function sioChapterVo:allMonsterBeAtt(num)
    for k,v in pairs(self.mVoList) do
        v:beAtt(num)
    end
end

function sioChapterVo:getAllMakeList()
    local cfg=sioFightVoApi:getCfg()
    self.makeFTb = {}
    for k,v in pairs(self.lvCfg.fList) do
        local cfg = G_clone(cfg.fList[v])
        cfg.fid = v
        table.insert(self.makeFTb, cfg)
    end
    -- self.testStr = self.testStr.."第"..self.chapterId.."关,总波数:"..(#self.makeFTb).."\n开始刷第1波\n"
    self:addMakeList()
end

function sioChapterVo:addMakeList(mCfg)
    local cfg=sioFightVoApi:getCfg()
    self.curIdx=self.curIdx+1
    local mCfg=mCfg or self.makeFTb[self.curIdx]
    if mCfg==-1 then
        return
    end

    local vo={}
    vo.aTime=mCfg.aTime
    vo.interval=mCfg.interval
    vo.npcId=mCfg.npcId
    vo.radius=mCfg.radius
    vo.num=mCfg.num
    vo.fid=mCfg.fid
    vo.makeTime=0
    vo.makeOver=false
    table.insert(self.makeList, vo)
    -- self.testStr = self.testStr.."添加怪fid："..vo.fid.."视角"..mCfg.fovSize.."\n"

    if mCfg.fovSize then
        local mapVo=sioFightVoApi:getMapVo()
        local moveLayer = sioFightVoApi:getMoveLayer()
        local allScaleNum = mCfg.fovSize - moveLayer:getScale() --总缩放值
        self.curMapScaleTime = self.mapScaleTime --缩放总时长
        self.mapScaleSpeed = allScaleNum / self.mapScaleTime --每秒缩放速度
    end

    if cfg.npcList[mCfg.npcId].type==3 then
        self.boosFid = self.curIdx
        self.m2WaitNum = 0
        self:killAllMonster()
    end
    if self.playTime>0 then
        self:saveFightData()
        if mCfg.isShowFx then
            self:showChapterPreEff(mCfg.isShowFx==2)
        end
    end

    self.playTime = mCfg.aTime

    self.makeFTb[self.curIdx] = -1
end

function sioChapterVo:showChapterPreEff(isBoss)
    local function removeFun()
        if self.glowSp1 then
            self.glowSp1:removeFromParentAndCleanup(true)
            self.glowSp1 = nil
        end
        if self.glowSp2 then
            self.glowSp2:removeFromParentAndCleanup(true)
            self.glowSp2 = nil
        end
        if self.ygLb then
            self.ygLb:removeFromParentAndCleanup(true)
            self.ygLb = nil
        end
        if self.bkgSp then
            self.bkgSp:removeFromParentAndCleanup(true)
            self.bkgSp = nil
        end
    end
    removeFun()
    local aw = 0
    local sy = G_SH*0.65
    local function addEff_glow(sp)
        sp:setOpacity(0)
        sp:setPosition(-320,sy)
        E_moveTo(sp, ccp(320,sy), 0.2)
        E_fadeIn(sp, 0.2)
        E_fadeOut(sp, 0.3, nil, 0.2)
    end
    local function addEff_lb(sp)
        sp:setVisible(true)
        sp:setScale(3)
        sp:setPosition(320,sy)
        E_scaleTo(sp, 0.75, 0.2)
        E_scaleTo(sp, 1, 0.1, nil, 0.2)
        E_moveTo(sp, ccp(960+aw,sy), 0.2, nil, 0.6)
    end

    local glowSp1,glowSp2,ygLb,bkgSp
    glowSp1=G_addSp(self.uiLayer, ccp(960+aw, sy), "zjdmx_fight_ygEff_1.png", {anchorCcp = ccp(0.5, 0.5),childNum=5})
    E_moveTo(glowSp1, ccp(320,sy), 0.2)
    E_fadeOut(glowSp1, 0.1, nil, 0.2)
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    glowSp1:setBlendFunc(blendFunc)

    glowSp2=G_addSp(self.uiLayer, ccp(G_SW*0.5, sy), "zjdmx_fight_ygEff_"..(isBoss and 2 or 3)..".png", {anchorCcp = ccp(0.5, 0.5),childNum=3})
    addEff_glow(glowSp2)
    local blendFunc2=ccBlendFunc:new()
    blendFunc2.src=GL_SRC_ALPHA
    blendFunc2.dst=GL_ONE
    glowSp2:setBlendFunc(blendFunc2)

    ygLb=G_addLb(self.uiLayer, ccp(G_SW*0.5, sy), getlocal("zjdmx_fight_boss_chapter"..(isBoss and 2 or 1)), 32, {anchorCcp = ccp(0.5, 0.5),childNum=10,isBold=true})
    ygLb:setVisible(false)
    E_dealyFun(ygLb, 0.1, function() addEff_lb(ygLb) end)
    bkgSp=G_addSp(self.uiLayer, ccp(-320-aw, sy), "zjdmx_fight_ygEff_bkg"..(true and 2 or 1)..".png", {anchorCcp = ccp(0.5, 0.5),childNum=1, opacity=0})
    self.bkgSp = bkgSp
    self.glowSp1 = glowSp1
    self.glowSp2 = glowSp2
    self.ygLb = ygLb
    E_moveTo(bkgSp, ccp(320,sy), 0.2)
    E_fadeIn(bkgSp, 0.2)
    E_moveTo(bkgSp, ccp(960+aw,sy), 0.3, removeFun, 0.7)
end

-- return true 此波是否刷完了
function sioChapterVo:makeMonster(dt)
    for k,v in pairs(self.makeList) do
        -- if v.aTime>0 then
        --     self.makeList[k].aTime=v.aTime-dt
        -- else
            self.makeList[k].makeTime=v.makeTime+dt
            if self.makeList[k].makeTime>=v.interval then
                self.makeList[k].makeTime=v.makeTime-v.interval
                self:make(self.makeList[k])
            end
        -- end
    end

    for i=#self.makeList,1,-1 do
        if self.makeList[i].makeOver==true then
            table.remove(self.makeList, i)
        end
    end

    if #self.makeList<1 then
        if self.curIdx>=SizeOfTable(self.makeFTb) then
            self.makeOver=true
        else
            -- self.testStr = self.testStr.."怪物都刷完了，开始下一波\n"
            -- self:addMakeList()
        end
    end

end

-- return true 此波是否刷完了 [左 上 右 下]
function sioChapterVo:make(makeVo)
    local function addMonster(sx, sy, rNum)
        local mVo=sioFightPool:getMonsterVo(sx, sy, makeVo.npcId, self.monsterLayer, makeVo.fid, rNum)
        table.insert(self.mVoList, mVo)
    end

    local playerVo=sioFightVoApi:getPlayerVo()
    local px=playerVo.x
    local py=playerVo.y
    local sx,sy=0,0

    -- left
    if makeVo.radius[1]>0 and makeVo.num[1]>0 then
        makeVo.num[1]=makeVo.num[1]-1
        sx=px-makeVo.radius[1]
        sy=math.random(py-G_SH*0.5, py+G_SH*0.5)
        addMonster(sx, sy, 90)
    end
    -- up
    if makeVo.radius[2]>0 and makeVo.num[2]>0 then
        makeVo.num[2]=makeVo.num[2]-1
        sy=py+makeVo.radius[2]
        sx=math.random(px-G_SW*0.5, px+G_SW*0.5)
        addMonster(sx, sy, 360)
    end
    -- right
    if makeVo.radius[3]>0 and makeVo.num[3]>0 then
        makeVo.num[3]=makeVo.num[3]-1
        sx=px+makeVo.radius[1]
        sy=math.random(py-G_SH*0.5, py+G_SH*0.5)
        addMonster(sx, sy, 270)
    end
    -- down
    if makeVo.radius[4]>0 and makeVo.num[4]>0 then
        makeVo.num[4]=makeVo.num[4]-1
        sy=py-makeVo.radius[1]
        sx=math.random(px-G_SW*0.5, px+G_SW*0.5)
        addMonster(sx, sy, 180)
    end

    if makeVo.num[1]==0 and makeVo.num[2]==0 and makeVo.num[3]==0 and makeVo.num[4]==0 then
        makeVo.makeOver=true
    end
end

function sioChapterVo:gameOver(isWin)
    sioFightVoApi:getFightScene().isDispose = true
    sioFightVoApi:getFgithVo():pause()
    sioFightVoApi:showResultPanel(self.uiLayerNum, isWin, self.playerVo:getCacheTb().killNum+1)
end

function sioChapterVo:killAllMonster()
    local mLen = #self.mVoList
    for i=mLen,1,-1 do
        local v=self.mVoList[i]
        if sioFightVoApi:isBoss(v) then
        else
            v:die()
            table.remove(self.mVoList, i)
        end
    end
end

function sioChapterVo:saveFightData()
    local cacheTb = self.playerVo:getCacheTb()
    cacheTb.chapterId = self.chapterId
    cacheTb.curIdx = math.max(0, self.curIdx-1)
    cacheTb.curExp = self.curExp
    cacheTb.playTime = self.playTime
    cacheTb.playTime2 = self.playTime2
    cacheTb.killNum = self.killNum
    cacheTb.scoreNum = self.scoreNum
    cacheTb.playerLv = self.playerLv
    local cjson=G_Json.encode(cacheTb)
    G_setCache("sioFightCache", cjson)
end
