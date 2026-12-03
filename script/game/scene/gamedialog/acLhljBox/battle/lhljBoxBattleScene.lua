local lhljBoxBattleScene = class("lhljBoxBattleScene")

local TankCtrl = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljTankCtrl")

local speed = 0.5

function lhljBoxBattleScene:ctor()

end

function lhljBoxBattleScene:getInstance()
    if not self.scene then
        self.scene = lhljBoxBattleScene:create()
    end
    return self.scene
end

function lhljBoxBattleScene:playGroundMusic(isOver)
    -- local curFlag = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    -- if curFlag == 2 then --打开音乐
    --     SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
    --     local music = isOver and audioCrazypetCfg.backGround or audioCrazypetCfg.battleMusicGround
    --     PlayBackGroundEffect(music)
    -- end    
end

function lhljBoxBattleScene:init(data, layerNum)
    -- self:playGroundMusic()
    
    self.layerNum = layerNum
    self.isOver = false

    self.battleData = data.report.d
    self.isWin = tonumber(data.report.r)
    self.reward = data.reward
    self.curdamage = data.damge
    self.isPreview = data.isPreview --是否是预览
    self.battleType = data.btype or 1 --战斗类型，1：关卡，副本boss，2：竞技场 3:Boss 4:战役
    self.points = data.points --竞技场玩家信息和积分详情
    self.players = data.report.p   --key 1数据代表敌方 2数据代表我方 --[1]名字   [2]等级 [3] 1先手 or 0后手  [4]先手值(速度)
    self.playerFleet = data.report.t  --1 我方 2 敌方 和p 相反
    self.isIngame = true
    self.playerInstance = {{},{}}
    self.selectBeAttEffIdTb = {}
    self.hasReward = false
    if self.reward and next(self.reward) then
        self.hasReward = true
        G_takeReward(FormatItem(self.reward), nil, false)
    end

   
    self.battleFastTickScheduler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function (dt)
        self:fastTick(dt)
    end, 0, false)

    self.battleTickScheduler = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function (...)
        return self:tick()
    end, 1, false)

   
    G_ap("public/acLhlj/acLhljBattleEff2") 
    G_ap("public/crazytank/crazytank_battleimgs2")  --战斗特效 --闪避 --暴击
    -- G_ap("public/crazytank/crazytank_battleimgs")
    -- G_ap("public/crazytank/crazytank_battleimgs2") 

    -- if G_isRjoygnml() or G_isCrazyna() then
    --     G_ap("public/crazytank/CTB_Mount_Icon_Imgs_other")
    -- elseif G_isGermany() then
    --     G_ap("public/crazytank/CTB_Mount_Icon_Imgs_de")
    -- elseif G_isChina() then
    --     G_ap("public/crazytank/CTB_Mount_Icon_Imgs")
    -- else
    --     G_ap("public/crazytank/CTB_Mount_Icon_Imgs")
    -- end
    
    
    for areaId, ptb in pairs(self.players) do
        -- if ptb.ap and ptb.ap > 0 and areaId == 1 then
        --     G_addingOrRemovingAirShipImage(true, ptb.ap)
        -- end
        -- for tidx, tv in pairs(ptb.t) do
        --     G_ap(string.format("public/crazytank/CTB_Tk%d_Area%d_Imgs", tonumber(tv[1]), tonumber(areaId)))
        -- end

        -- if ptb.eb and tonumber(ptb.eb) and tonumber(ptb.eb) > 1 then
        --     self.selectBeAttEffIdTb[areaId] = ptb.eb
        -- else
        --     self.selectBeAttEffIdTb[areaId] = nil
        -- end
    end

    -- if self.selectBeAttEffIdTb[1] then
    --     G_ap(string.format("public/crazytank/ct_beAttEff_%d", tonumber(self.selectBeAttEffIdTb[1])),1,true)
    -- end
    -- if self.selectBeAttEffIdTb[2] then
    --     G_ap(string.format("public/crazytank/ct_beAttEff_%d", tonumber(self.selectBeAttEffIdTb[2])),1,true)
    -- end

    self.bgLayer = CCLayer:create()
    self.bgLayer:setAnchorPoint(ccp(0, 0))
    self.bgLayer:setPosition(ccp(0, 0))
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:setBSwallowsTouches(true)
   
    local battleMapPic = self.battleType
    if self.battleType == 3 or self.battleType == 4 then
        battleMapPic = 1
    end
    battleMapPic = 1

    self.battleMap = G_addSp_noPlist(self.bgLayer, string.format("public/acLhlj/ac_lhlj_battle_bg%d.jpg", battleMapPic),ccp(G_SW / 2, G_SH), {anchorCcp = ccp(0.5,1)})

    G_addOneEff(self.battleMap,ccp(G_SW/ 2,G_SH / 2), 15, "ac_lhlj_battle_eff_hm_", {opacity = 200,scale = 2,delay = 0.1,isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 0})

    -- local returnFunc = function ( ... )
    --     self:closeBattleScene()
    -- end
    -- local exit = G_addSp(self.bgLayer,ccp(0,G_SH -100),"ac_lhlj_return.png",{callFun = returnFunc,layerNum = self.layerNum,anchorCcp=ccp(0,1)})

    local mapW, mapH = G_getW(self.battleMap), G_getH(self.battleMap)

    local roundBg = G_addSp(self.battleMap, ccp(G_SW / 2, mapH - 12), "lhlj_battle_round_bg.png", {anchorCcp = ccp(0.5, 1)})

    self.roundLb = G_addLb(roundBg, getCenterPoint(roundBg), getlocal("plat_war_cur_round", {1}), 22, {anchorCcp = Anchor.MiddleCenter})

    G_addScale9Sp2(self.bgLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end

        if self.isPreview then
            self:closeBattleScene()
        else
            if self:isCanSkipBattle() then
                self:battleOver(self.layerNum + 1)
            end
        end

    end, opacity = 255 * 0, priority = -(self.layerNum - 1) * 20 - 1})
    
    local skipBg = G_addSp(self.bgLayer, ccp(G_SW / 2, 80), "lhlj_battle_skip_bg.png", {childNum = 3,anchorCcp = ccp(0.5, 0)})

    local skipBattleTipLb = G_addLb(skipBg,getCenterPoint(skipBg), getlocal("crazytank_battleskipTip"), G_getLS(22, 20), {childNum = 1,anchorCcp = Anchor.MiddleCenter})
    self.skipBattleTipLb = skipBg
     
    self.skipBattleTipLb:setVisible(false)

    sceneGame:addChild(self.bgLayer, self.layerNum)

    local ft = 1 / 30 * speed

    for areaId, ptb in pairs (self.playerFleet) do
        for tidx, tv in pairs(ptb) do
            if next(tv) then
                local tank = TankCtrl:getInstance():createTank(tv[1], tv[2], areaId, tidx, self.battleType, tv[3])
                tank:doMarch()
                self.playerInstance[areaId][tv[1]] = tank
            end
        end
    end

    local function vsAction(...)
        --vs 动画
        self:initVsNode()
    end

    self.bgLayer:setScale(1.2)
    
    local ccfun = CCCallFunc:create(vsAction)
    local scaleto = CCScaleTo:create(1.5, 1, 1)
    local seq = CCSequence:createWithTwoActions(scaleto, ccfun)
    self.bgLayer:runAction(seq)

    --坦克进场动画执行完后开始解析战斗过程
    --1.5秒坦克进场 + 1.7秒 vs动画 + 0.6秒的缓冲时间
    local t = 1.5 + 1.7 + 0.6
    self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(t), CCCallFunc:create(function (...)
        -- G_DelayTime(self.vsLayer,function() 
        --     self.vsLayer:setVisible(false)
        -- end)
        self:startBattle()
    end)))

    -- --坦克进场0.2秒后执行开始战斗的特效
    -- self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.2 * speed), CCCallFunc:create(function (...)
    --     self:playStartBattleEff()
    -- end)))

    -- if self.battleType == 3 then
    --     if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 201 then
    --         crazyTankGuideMgr:hidingGuild()
    --     end
    -- end
end

function lhljBoxBattleScene:getBattleMap()
    return self.battleMap
end

function lhljBoxBattleScene:startBattle()
    self.fighting = true
    self.fireIndex = 1
    self.roundIndex = 1
    self.maxRoundCount = #self.battleData or 0
    -- self.maxFireIndex = #self.battleData[self.roundIndex] or 0
    
    self:handleData()
end

function lhljBoxBattleScene:toNextRound()
    if self.isOver then
        do return end
    end
    if self.maxRoundCount <= self.roundIndex then
        do return end
    end

    self.roundIndex = self.roundIndex + 1
    self.fireIndex = 1
    -- self.maxFireIndex = #self.battleData[self.roundIndex]
    
    -- for k, v in pairs(self.playerInstance[2]) do
    --     if tankCfg.tankCfg.isBossType[string.format("t%d", k)] then
    --         if v:getBoxNum() > 0 then
    --             v:recycleBox()
    --             isShowAni = true
    --         end
    --     end
    -- end

    self:handleData()

    self.roundLb:setString(getlocal("plat_war_cur_round", {self.roundIndex}))
end

function lhljBoxBattleScene:toNextFire()
    if self.isOver then
        do return end
    end
    if self.roundIndex >= self.maxRoundCount and self.fireIndex >= self.maxFireIndex then
        if self.isPreview then
            self:closeBattleScene()
        else
            self:battleOver(self.layerNum + 1)
        end
        do return end
    end

    if self.fireIndex >= self.maxFireIndex then
        self:toNextRound()
        do return end
    end

    self.fireIndex = self.fireIndex + 1

    self:handleFireData()
end

function lhljBoxBattleScene:battleOver(layerNum)
    self.fighting = false
    local params = {
        isWin = self.isWin,
        closeCallBack =  function()
            self:closeBattleScene()
        end,
        dataTb = {
            reward = self.reward or {},
            points = self.points or {},
        }
    }

    if self.battleType == 4 then    --竞技场
        acLhljBoxVoApi:showArenaBattleResult(self.layerNum,params)
    else
        acLhljBoxVoApi:showBattleResult(self.layerNum,params)
    end
    self:realBattleOver(layerNum)
        
    -- if self.battleType == 4 then
    --     local tankCfg = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleCfg")
    --     local isShowAni = false
    --     for k, v in pairs(self.playerInstance[2]) do
    --         if tankCfg.tankCfg.isBossType[string.format("t%d", k)] then
    --             if v:getBoxNum() > 0 then
    --                 v:recycleBox()
    --                 isShowAni = true
    --             end
    --         end
    --     end

    --     local function doRealClose()
    --         self:realBattleOver(layerNum)
    --     end
    --     local callFunc=CCCallFunc:create(doRealClose)
    --     local delay=CCDelayTime:create(1)
    --     local acArr=CCArray:create()
    --     acArr:addObject(delay)
    --     acArr:addObject(callFunc)
    --     local seq=CCSequence:create(acArr)
    --     if isShowAni == true then
    --         self.bgLayer:runAction(seq)
    --     else
    --         doRealClose()
    --     end
    -- else
    --     self:realBattleOver(layerNum)
    -- end
end

function lhljBoxBattleScene:realBattleOver(layerNum)
    if self.isOver then
        do return end
    end
    if self.battleOverLayer and tolua.cast(self.battleOverLayer) == "CCLayer" then
        do return end
    end

    self.isOver = true
    self.fighting = false
    self.isCanClose = false

    self.battleOverLayer = CCLayer:create()

    -- local pic = "crazytank_failBg.png"
    -- if self.isWin == 1 then
    --     pic = "crazytank_successBg.png"
    --     G_ap("public/crazytank/crazytank_battleover_imgs")
    -- end

    -- if self.isWin == 1 then
    --     PlayEffect(audioCrazypetCfg.battleWin) 
    -- else
    --     PlayEffect(audioCrazypetCfg.battleLose)
    -- end

    -- G_addScale9Sp(self.battleOverLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    --     if G_checkClickEnable() == false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime = G_getCurDeviceMillTime()
    --     end

    --     if self.isCanClose then
    --         if self.isWin == 1 then
    --             self:closeBattleScene()

    --             crazytankVoApi:sockRequest("get", {}, function (...)
    --                 eventDispatcher:dispatchEvent("crazytank_checkpointrefresh", {})
    --                 eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
    --                 eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    --             end)
    --         else
    --             self:closeBattleScene()
    --         end
    --     end

    -- end, opacity = 255 * 0.7, priority = -(layerNum - 1) * 20 - 1})

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local overBg = G_addSp_noPlist(self.battleOverLayer, string.format("public/crazytank/%s", pic), getCenterPoint(self.battleOverLayer), {anchorCcp = Anchor.MiddleCenter})
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- local statusFontSize = G_getLS(36, 32)

    -- if self.battleType == 4 then
    --     local needData = crazytankVoApi:getActiveVo().bossData
    --     local curMaxDamage = needData[1] or 0
    --     local showText = getlocal("crazyboss_lb3",{FormatNumber(self.curdamage)})
    --     if self.curdamage >= curMaxDamage then
    --         showText = getlocal("crazyboss_lb4",{FormatNumber(self.curdamage)})
    --         G_addRichLabel(overBg, ccp(G_getW(overBg)/2, 82), showText, {anchorCcp=ccp(0.5,1), color = { nil, G_ColorGreen, nil }, fw = 450, ft = G_getLS(20, 16), kAlignment = kCCTextAlignmentCenter})
    --     else
    --         G_addWrapLb(overBg, ccp(G_getW(overBg)/2, 70), showText, G_getLS(20, 18), G_getW(overBg)-40,{anchorCcp = Anchor.MiddleCenter, zorder = 3, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    --     end

    --     if self.hasReward then
    --         if #crazytankVoApi:FormatItem(self.reward) == 0 then
    --             G_addWrapLb(overBg, ccp(G_getW(overBg)/2, 170), getlocal("resourceWar_lb39"), G_getLS(20, 18), G_getW(overBg)-40,{anchorCcp = Anchor.MiddleCenter, zorder = 3, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    --         end    
    --     end
    -- end
   
    -- if self.isWin == 1 then
    --     local sx, sy = G_getW(overBg) * 0.5, G_getH(overBg)

    --     local ft = 1 / 30

    --     local topBg = G_addSp(overBg, ccp(sx, sy * 0.5), "ctb_success_topbg.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true, zorder = 2})

    --     local huizhangSp = G_addSp(overBg, ccp(sx, sy * 0.5), "ctb_success_hzicon.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true, zorder = 3})

    --     local huizhangAnimSp = G_addSp(overBg, ccp(sx, sy - 160), "ctb_success_hzicon.png", {anchorCcp = ccp(0.5, 393 / 553), noTouch = true, scale = 1.6, opacity = 0, zorder = 3})
    --     local statusLb = G_addLb(overBg, ccp(sx, sy - 160), getlocal("fight_content_result_win"), statusFontSize, {anchorCcp = Anchor.MiddleCenter, bold = true, zorder = 5})
    --     statusLb:setVisible(false)

    --     local hzScaleArr = CCArray:create()
    --     hzScaleArr:addObject(CCEaseSineInOut:create(CCScaleTo:create(7 * ft, 1.7)))
    --     hzScaleArr:addObject(CCEaseSineInOut:create(CCScaleTo:create((10 - 7) * ft, 0.95)))
    --     hzScaleArr:addObject(CCEaseSineInOut:create(CCScaleTo:create((15 - 10) * ft, 1)))
    --     huizhangAnimSp:runAction(CCSequence:create(hzScaleArr))

    --     local hzFadeArr = CCArray:create()
    --     hzFadeArr:addObject(CCEaseSineInOut:create(CCFadeTo:create(7 * ft, 0.65 * 255)))
    --     hzFadeArr:addObject(CCEaseSineInOut:create(CCFadeTo:create((15 - 7) * ft, 255)))
    --     hzFadeArr:addObject(CCEaseSineInOut:create(CCFadeTo:create((20 - 15) * ft, 0)))
    --     huizhangAnimSp:runAction(CCSequence:create(hzFadeArr))

    --     statusLb:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(15 * ft), CCCallFunc:create(function (...)
    --         statusLb:setVisible(true)
    --     end)))

    --     local flipX = false
    --     for k = 1, 2 do
    --         flipX = (k == 2) and true or false

    --         local gunSp1 = G_addSp(overBg, ccp((k == 2) and 356 or 284, sy - 132), "ctb_success_gun1.png", {anchorCcp = ccp((k == 2) and (356 / 640) or (284 / 640), 421 / 553), noTouch = true, flipX = flipX, scale = 0})
    --         local gunSp2 = G_addSp(overBg, ccp((k == 2) and 375 or 265, sy - 150), "ctb_success_gun2.png", {anchorCcp = ccp((k == 2) and (375 / 640) or (265 / 640), 403 / 553), noTouch = true, flipX = flipX, scale = 0})
    --         local gunSp3 = G_addSp(overBg, ccp((k == 2) and 382 or 257, sy - 173), "ctb_success_gun3.png", {anchorCcp = ccp((k == 2) and (383 / 640) or (257 / 640), 380 / 553), noTouch = true, flipX = flipX, scale = 0})

    --         local arr1 = CCArray:create()
    --         arr1:addObject(CCDelayTime:create(7 * ft))
    --         arr1:addObject(CCEaseSineInOut:create(CCScaleTo:create((12 - 7) * ft, 1.1)))
    --         arr1:addObject(CCEaseSineInOut:create(CCScaleTo:create((27 - 12) * ft, 1)))
    --         gunSp1:runAction(CCSequence:create(arr1))

    --         local arr2 = CCArray:create()
    --         arr2:addObject(CCDelayTime:create(10 * ft))
    --         arr2:addObject(CCEaseSineInOut:create(CCScaleTo:create((15 - 10) * ft, 1.1)))
    --         arr2:addObject(CCEaseSineInOut:create(CCScaleTo:create((30 - 15) * ft, 1)))
    --         gunSp2:runAction(CCSequence:create(arr2))

    --         local arr3 = CCArray:create()
    --         arr3:addObject(CCDelayTime:create(13 * ft))
    --         arr3:addObject(CCEaseSineInOut:create(CCScaleTo:create((18 - 13) * ft, 1.1)))
    --         arr3:addObject(CCEaseSineInOut:create(CCScaleTo:create((33 - 18) * ft, 1)))
    --         gunSp3:runAction(CCSequence:create(arr3))

    --         local labaSp1 = G_addSp(overBg, ccp((k == 2) and 374 or 265, sy - 175), "ctb_success_laba.png", {anchorCcp = ccp((k == 2) and (374 / 640) or (266 / 640), 378 / 553), noTouch = true, flipX = flipX, scale = 0})
    --         local labaSp2 = G_addSp(overBg, ccp((k == 2) and 415.5 or 223.5, sy - 177), "ctb_success_laba.png", {anchorCcp = ccp((k == 2) and (375 / 640) or (265 / 640), 376 / 553), noTouch = true, flipX = flipX, scale = 0})

    --         local labaArr1 = CCArray:create()
    --         labaArr1:addObject(CCDelayTime:create(7 * ft))
    --         labaArr1:addObject(CCEaseSineInOut:create(CCScaleTo:create((12 - 7) * ft, 1.2)))
    --         labaArr1:addObject(CCEaseSineInOut:create(CCScaleTo:create((21 - 12) * ft, 1)))
    --         labaSp1:runAction(CCSequence:create(labaArr1))

    --         local labaArr2 = CCArray:create()
    --         labaArr2:addObject(CCDelayTime:create(10 * ft))
    --         labaArr2:addObject(CCEaseSineInOut:create(CCScaleTo:create((15 - 10) * ft, 1.2 * 0.85)))
    --         labaArr2:addObject(CCEaseSineInOut:create(CCScaleTo:create((23 - 15) * ft, 0.85)))
    --         labaSp2:runAction(CCSequence:create(labaArr2))
    --     end

    --     overBg:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(10 * ft), CCCallFunc:create(function (...)
    --         for k = 1, 2 do
    --             flipX = (k == 2) and true or false
    --             local caidaiSp = G_addSp(overBg, ccp((k == 2) and 523 or 107, sy - 75), "ctb_success_cd1.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true, flipX = flipX, rotate = (k == 2) and - 40 or 40})
    --             G_setBlendFunc(caidaiSp, GL_SRC_ALPHA, GL_ONE)
    --             G_playFrame(caidaiSp, {frmn = 10, perdelay = 0.1, frname = "ctb_success_cd", callback = function (...)
    --                 caidaiSp:removeFromParentAndCleanup(true)
    --                 caidaiSp = nil
    --             end})
    --         end
    --     end)))

    --     overBg:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(15 * ft), CCCallFunc:create(function (...)
    --         for k = 1, 2 do
    --             flipX = (k == 2) and true or false
    --             local caidaiSp = G_addSp(overBg, ccp((k == 2) and 591 or 46, sy - 102), "ctb_success_cd1.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true, flipX = flipX, rotate = (k == 2) and - 25 or 25})
    --             G_setBlendFunc(caidaiSp, GL_SRC_ALPHA, GL_ONE)
    --             G_playFrame(caidaiSp, {frmn = 10, perdelay = 0.1, frname = "ctb_success_cd", callback = function (...)
    --                 caidaiSp:removeFromParentAndCleanup(true)
    --                 caidaiSp = nil
    --             end})
    --         end
    --     end)))

    --     local glowSp1 = G_addSp(overBg, ccp(sx, sy - 160), "ctb_success_glow1.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true, scale = 0.5, opacity = 0, zorder = 4})
    --     G_setBlendFunc(glowSp1, GL_SRC_ALPHA, GL_ONE)

    --     local scaleArr1 = CCArray:create()
    --     scaleArr1:addObject(CCDelayTime:create(7 * ft))
    --     scaleArr1:addObject(CCEaseSineInOut:create(CCScaleTo:create((10 - 7) * ft, 1)))
    --     glowSp1:runAction(CCSequence:create(scaleArr1))

    --     local fadeArr1 = CCArray:create()
    --     fadeArr1:addObject(CCDelayTime:create(7 * ft))
    --     fadeArr1:addObject(CCEaseSineInOut:create(CCFadeTo:create((10 - 7) * ft, 255)))
    --     fadeArr1:addObject(CCEaseSineInOut:create(CCFadeTo:create((20 - 10) * ft, 0)))
    --     fadeArr1:addObject(CCCallFunc:create(function (...)
    --         glowSp1:removeFromParentAndCleanup(true)
    --         glowSp1 = nil
    --     end))
    --     glowSp1:runAction(CCSequence:create(fadeArr1))

    --     local glowSp2 = G_addSp(overBg, ccp(sx, sy - 115), "ctb_success_glow2.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true, scale = 1, opacity = 0})
    --     G_setBlendFunc(glowSp2, GL_SRC_ALPHA, GL_ONE)

    --     local fadeArr2 = CCArray:create()
    --     fadeArr2:addObject(CCDelayTime:create(7 * ft))
    --     fadeArr2:addObject(CCEaseSineInOut:create(CCFadeTo:create((12 - 7) * ft, 255)))
    --     fadeArr2:addObject(CCEaseSineInOut:create(CCFadeTo:create((31 - 12) * ft, 0)))
    --     fadeArr2:addObject(CCCallFunc:create(function (...)
    --         glowSp2:removeFromParentAndCleanup(true)
    --         glowSp2 = nil
    --     end))
    --     glowSp2:runAction(CCSequence:create(fadeArr2))

    --     local glowSp3 = G_addSp(overBg, ccp(sx, sy - 165), "ctb_success_glow3.png", {anchorCcp = ccp(257.5 / 515, 0), noTouch = true, scale = 0.55, opacity = 0, zorder = 4})
    --     G_setBlendFunc(glowSp3, GL_SRC_ALPHA, GL_ONE)

    --     local scaleArr3 = CCArray:create()
    --     scaleArr3:addObject(CCDelayTime:create(7 * ft))
    --     scaleArr3:addObject(CCEaseSineInOut:create(CCScaleTo:create((31 - 7) * ft, 1)))
    --     glowSp3:runAction(CCSequence:create(scaleArr3))

    --     local fadeArr3 = CCArray:create()
    --     fadeArr3:addObject(CCDelayTime:create(7 * ft))
    --     fadeArr3:addObject(CCEaseSineInOut:create(CCFadeTo:create((12 - 7) * ft, 255)))
    --     fadeArr3:addObject(CCEaseSineInOut:create(CCFadeTo:create((31 - 12) * ft, 0)))
    --     fadeArr3:addObject(CCCallFunc:create(function (...)
    --         glowSp3:removeFromParentAndCleanup(true)
    --         glowSp3 = nil
    --     end))
    --     glowSp3:runAction(CCSequence:create(fadeArr3))

    --     overBg:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(20 * ft), CCCallFunc:create(function (...)
    --         local glowSp4 = G_addSp(overBg, ccp(sx, sy * 0.5), "ctb_success_glow4.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true, opacity = 0})
    --         G_setBlendFunc(glowSp4, GL_SRC_ALPHA, GL_ONE)

    --         local fadeArr4 = CCArray:create()
    --         fadeArr4:addObject(CCEaseSineInOut:create(CCFadeTo:create(20 * ft, 255)))
    --         fadeArr4:addObject(CCEaseSineInOut:create(CCFadeTo:create(20 * ft, 0)))
    --         fadeArr4:addObject(CCEaseSineInOut:create(CCFadeTo:create(20 * ft, 255)))
    --         fadeArr4:addObject(CCEaseSineInOut:create(CCFadeTo:create(20 * ft, 0)))
    --         fadeArr4:addObject(CCCallFunc:create(function (...)
    --             glowSp4:removeFromParentAndCleanup(true)
    --             glowSp4 = nil
    --         end))

    --         glowSp4:runAction(CCSequence:create(fadeArr4))
    --     end)))

    --     local rewardpy, rewardSize, rewardpw, roffsety = sy - 290, 75, 140, 45
    --     if self.battleType == 2 then
    --         rewardpy = rewardpy - 110
    --         roffsety = 25
    --     end
    --     G_addLb(overBg, ccp(sx, rewardpy), getlocal("award"), G_getLS(22, 20), {anchorCcp = Anchor.MiddleCenter, zorder = 3})
    --     for k = 1, 2 do
    --         flipX = (k == 2) and true or false
    --         G_addSp(overBg, ccp((k == 2) and (sx + rewardpw) or (sx - rewardpw), rewardpy), "ctb_success_rewardtitle.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true, flipX = flipX, zorder = 2})
    --     end

    --     if self.hasReward then
    --         local checkpointRewardList = crazytankVoApi:FormatItem(self.reward, nil, true)
    --         local rnum = #checkpointRewardList
    --         local rx = G_getCenterSx(G_SW, rewardSize, rnum, 10)
    --         for k, v in pairs(checkpointRewardList) do
    --             local icon = G_getItemIcon2(v, rewardSize, true, layerNum + 1)
    --             icon:setAnchorPoint(ccp(0.5, 0.5))
    --             icon:setPosition(ccp(rx + (k - 1) * (rewardSize + 10), rewardpy - roffsety - rewardSize * 0.5))
    --             overBg:addChild(icon)
    --         end
    --         G_showRewardTip(checkpointRewardList)
    --     end
    -- else


    --     local priority = -(layerNum - 1) * 20 - 4

    --     G_addLb(overBg, ccp(G_getW(overBg) * 0.5, G_getH(overBg) - 154), getlocal("fight_content_result_defeat"), statusFontSize, {anchorCcp = Anchor.MiddleCenter, bold = true})

    --     if self.battleType ~= 2 then
    --         local strongTipLb = G_addWrapLb(overBg, ccp(G_getW(overBg) * 0.5, G_getH(overBg) - 276), getlocal("crazytank_battlefail_tip"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    --         local sx, sy = G_getW(overBg) * 0.5, G_getPy(strongTipLb) - G_getH(strongTipLb) * 0.5 - 15
    --         local tx, tsize, twidth = 56, G_getLS(20, 17), 180

    --         --装备引导
    --         local equipydBg = G_addSp(overBg, ccp(0, 0), "ctbfailyd_equip_tip.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
    --             self:closeTowerDialog()
    --             self:closeBattleScene()
    --             crazytankVoApi:jumpToFunction("equip", 5)

    --         end, priority = priority, clickWait = true})

    --         G_setP(equipydBg, ccp(sx, sy - G_getH(equipydBg) * 0.5))

    --         local equipydLb = G_addWrapLb(equipydBg, ccp(tx, G_getH(equipydBg) * 0.5), getlocal("crazytank_battlefailyd_equip"), tsize, twidth, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    --         sy = sy - G_getH(equipydBg) - 5

    --         --飞艇升级改造引导
    --         if crazytankVoApi:isFuncOpen(4) then
    --             local airshipydBg = G_addSp(overBg, ccp(0, 0), "ctbfailyd_airship_tip.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
    --                 self:closeTowerDialog()
    --                 self:closeBattleScene()
    --                 crazytankVoApi:jumpToFunction("airship", 5)

    --             end, priority = priority, clickWait = true})

    --             G_setP(airshipydBg, ccp(sx, sy - G_getH(airshipydBg) * 0.5))

    --             local airshipydLb = G_addWrapLb(airshipydBg, ccp(tx, G_getH(airshipydBg) * 0.5), getlocal("crazytank_battlefailyd_airship"), tsize, twidth, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    --             sy = sy - G_getH(airshipydBg) - 5
    --         end

    --         --将领培养引导
    --         if crazytankVoApi:isFuncOpen(12) then
    --             local heroydBg = G_addSp(overBg, ccp(0, 0), "ctbfailyd_hero_tip.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
    --                 self:closeTowerDialog()
    --                 self:closeBattleScene()
    --                 crazytankVoApi:jumpToFunction("mount", 5)

    --             end, priority = priority, clickWait = true})

    --             G_setP(heroydBg, ccp(sx, sy - G_getH(heroydBg) * 0.5))

    --             local heroydLb = G_addWrapLb(heroydBg, ccp(tx, G_getH(heroydBg) * 0.5), getlocal("crazytank_battlefailyd_hero"), tsize, twidth, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    --             sy = sy - G_getH(heroydBg) - 5
    --         end
    --     end

    --     if self.battleType == 3 then --失败 关闭引导
    --         if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 201 then
    --             crazyTankGuideMgr:endNewGuid()
    --         end
    --     end
    -- end

    -- --竞技场
    -- if self.battleType == 2 then
    --     local sx, sy, offsetx = G_SW * 0.5, 217, 100
    --     if self.isWin == 1 then
    --         sy = sy + 40
    --     end
    --     if self.points and next(self.points) then
    --         for k, v in pairs(self.points) do
    --             local photoSp = crazytankVoApi:createPlayerHead(v[2], v[5])
    --             photoSp:setScale(65 / G_getW(photoSp))
    --             photoSp:setAnchorPoint(ccp(0.5, 0.5))
    --             photoSp:setPosition(ccp((k == 1) and (sx - offsetx) or (sx + offsetx), sy))
    --             overBg:addChild(photoSp)

    --             local nameStr = v[1]
    --             if nameStr and type(nameStr) == "number" and nameStr < 1000 then
    --                 local tmpTb = crazytankVoApi:getPvpAIPlayerInfo(nameStr)
    --                 nameStr = tmpTb[4]
    --             end


    --             local nameLb = G_addWrapLb(overBg, ccp(G_getPx(photoSp), G_getPy(photoSp) + G_getH(photoSp, true) * 0.5 + 10), nameStr, G_getLS(22, 20), 120, {anchorCcp = ccp(0.5, 0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom, fColor = G_ColorYellowPro2})

    --             local beforeScore, diffScore = v[3] or 0, v[4] or 0

    --             local scoreSp = G_addSp(overBg, ccp(0, 0), "crazytank_cup.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})

    --             local scoreLb = G_addLb(overBg, ccp(0, 0), beforeScore, 18, {anchorCcp = Anchor.MiddleLeft})

    --             local diffScoreLb = G_addLb(overBg, ccp(0, 0), "", 18, {anchorCcp = Anchor.MiddleLeft})

    --             if diffScore > 0 then
    --                 diffScoreLb:setColor(G_ColorGreen)
    --                 diffScoreLb:setString(string.format("(+%d)", diffScore))
    --             else
    --                 diffScoreLb:setColor(G_ColorRed)
    --                 diffScoreLb:setString(string.format("(%d)", diffScore))
    --             end

    --             local w = G_getW(scoreSp, true) + G_getW(scoreLb) + G_getW(diffScoreLb)
    --             G_setP(scoreSp, ccp(G_getPx(photoSp) - w * 0.5, G_getPy(photoSp) - G_getH(photoSp, true) * 0.5 - 25))
    --             G_setP(scoreLb, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true), G_getPy(scoreSp)))
    --             G_setP(diffScoreLb, ccp(G_getPx(scoreLb) + G_getW(scoreLb), G_getPy(scoreSp)))
    --         end

    --         G_addSp(overBg, ccp(sx, sy), "crazytank_vs.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.45})
    --     end
    -- end

    -- self.battleOverLayer:setAnchorPoint(ccp(0, 0))
    -- self.battleOverLayer:setPosition(ccp(0, 0))
    -- sceneGame:addChild(self.battleOverLayer, layerNum)

    -- self.battleOverLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.1), CCCallFunc:create(function (...)
    --     self.isCanClose = true
    -- end)))

    -- local clickLb = G_addArrowPrompt(overBg, nil, -70)

    -- if self.battleType == 3 then
    --     if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 201 then
    --         crazyTankGuideMgr:setGuideStepField(202, clickLb)
    --         crazyTankGuideMgr:displayGuild()
    --         crazyTankGuideMgr:toNextStep()
    --     end
    -- end
    -- if self.isWin ~= 1 then
    --     if crazyTankGuideMgr.isGuiding then
    --     else
    --         if crazytankVoApi:checkIsShowNewJoinDialog() then
    --             crazytankVoApi:openNewJoinDialog(self.layerNum + 2)
    --             crazytankVoApi:addNewJoinDialogCount()
    --             eventDispatcher:dispatchEvent("crazytank_closeSelf")
    --             self:closeTowerDialog()
    --             self:closeBattleScene()
    --         end
    --     end
    -- end
end

function lhljBoxBattleScene:handleData()
      -- 方法：合并相同前缀的数据，并保持顺序
    local function mergeSamePrefixData(data)
        local tempCategories = {}
        local finalTable = {}

        for _, value in ipairs(data) do
            local prefix = value:sub(1, 3)

            -- 如果当前前缀不存在于 tempCategories 中，创建一个新的表
            if not tempCategories[prefix] then
                tempCategories[prefix] = {}
                -- 保持顺序，先将空表插入到 finalTable 中
                table.insert(finalTable, {key = prefix, values = tempCategories[prefix]})
            end

            -- 将当前数据插入到相应的前缀表中
            table.insert(tempCategories[prefix], value)
        end

        return finalTable
    end

    -- 调用方法并打印结果
    self.formatBattleData = {}
    self.formatBattleData = mergeSamePrefixData(self.battleData[self.roundIndex])
    
    self.maxFireIndex = SizeOfTable(self.formatBattleData)
    
    self:handleFireData()
end

function lhljBoxBattleScene:handleFireData(firedata)
    local firedata = self.formatBattleData[self.fireIndex]
    local betype = string.sub(firedata.key, 1, 1)

    print('roundIndex, fireIndex, firedata ==== ', self.roundIndex, self.fireIndex, firedata)
    --如果是7号位航母 战斗串第四位是 剩余血量 普通战舰第四位是 剩余数量

    if betype == 'g' then --回复血量
        local recover_str = string.sub(firedata, 2, #firedata - 1)
        local arr = Split(recover_str, '@')
        local area, pos, addhp, curhp
        for m = 1, math.floor((#arr) / 3) do
            area, pos = crazytankMath:getTankAreaAndPosById(tonumber(arr[(m - 1) * 3 + 1]))
            addhp = tonumber(arr[(m - 1) * 3 + 2])
            curhp = tonumber(arr[(m - 1) * 3 + 3])
            TankCtrl:getInstance():getTank(area, pos):recoverHP(addhp, curhp)
        end
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.5 * speed), CCCallFunc:create(function (...)

            self:toNextFire()

        end)))
    elseif betype == '#' then --回合结束处理数据的串，比如处理攻击力下降、自燃、撕裂等效果
        local roundstr = string.sub(firedata, 2, #firedata - 1)
        local arr = Split(roundstr, '|')
        if arr and next(arr) then
            for k, str in pairs(arr) do
                local srr = Split(str, '@')
                local stype = string.sub(srr[1], 1, 1)
                if stype == 'i' or stype == 'j' then
                    local area, pos = crazytankMath:getTankAreaAndPosById(tonumber(RemoveFirstChar(srr[1])))
                    local zrhp = tonumber(srr[2])
                    local hp = tonumber(srr[3])
                    local targetTank = TankCtrl:getInstance():getTank(area, pos)
                    if hp and targetTank and targetTank.updateHP and type(targetTank.updateHP) == "function" then
                        targetTank:showDiffHpAnim(zrhp, false)
                        targetTank:updateHP(hp)
                    end
                end
            end
        end
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.5 * speed), CCCallFunc:create(function (...)

            self:toNextFire()

        end)))
    elseif betype == 'z' then

        local checkEff = function(data,bdata)
            if data and data ~= '@' then
                local earr = Split(data, ',')
                if earr then
                    bdata.eff = {}
                    for k,v in pairs(earr) do
                        if v == 'a' then            --暴击
                            bdata.isCrit = true
                        elseif v == 'b' then        --闪避
                            bdata.isEvade = true
                        elseif v == 'c' then        --格挡
                            bdata.isBlock = true
                        end
                    end
                end
            end
        end
        local numberStr = string.sub(firedata.key, 2)
        local tempDefenderList = {}
        local attacker_area, attacker_pos = crazytankMath:getTankAreaAndPosById(tonumber(numberStr))
        local attacker_firedata = {roundIndex = self.roundIndex, fireIndex = self.fireIndex, target_area = defender_area, target_pos = defender_pos}
        -- checkEff(arr[5],attacker_firedata)

        for k, v in pairs(firedata.values) do
            local atk_str = string.sub(v, 2, #v)
            local arr = Split(atk_str, '-')
            -- local attacker_area, attacker_pos = crazytankMath:getTankAreaAndPosById(tonumber(arr[1]))
            local defender_area, defender_pos = crazytankMath:getTankAreaAndPosById(tonumber(arr[2]))
    
            local defender_firedata = {
                roundIndex = self.roundIndex, 
                fireIndex = self.fireIndex, 
                attacker_area = attacker_area, 
                attacker_pos = attacker_pos,
                defender_area = defender_area,
                defender_pos = defender_pos,
                -- isCrit = true,
                -- isEvade = true,
                -- isBlock = true,
            }
    
            defender_firedata.curhp = tonumber(arr[4])
            defender_firedata.dmg = tonumber(arr[3])
           
            checkEff(arr[6],defender_firedata)
            table.insert(tempDefenderList,defender_firedata)
        end
        local attackerTank = TankCtrl:getInstance():getTank(attacker_area, attacker_pos)
        attackerTank:fire(attacker_firedata, tempDefenderList)
    elseif betype == 'f' then --f开头，说明上次被攻击击晕后，轮着被击晕者出手占位串，碰到此类型的串，则取消被击晕效果
        local beDazed_area, beDazed_pos = crazytankMath:getTankAreaAndPosById(tonumber(RemoveFirstChar(firedata)))
        local beDazedTank = TankCtrl:getInstance():getTank(beDazed_area, beDazed_pos)
        beDazedTank:relieveDaze()

        --被击晕着轮着他开火本次不能开火，则进入下一个攻击串
        self:toNextFire()
    end
end

function lhljBoxBattleScene:showHeroTalk(areaId, talkType, talkPos)
    -- do return end
    -- local hid = 0
    -- for pk, ptb in pairs(self.players) do
    --     if pk == areaId then
    --         hid = ptb.h or 0
    --         do break end
    --     end
    -- end

    -- if hid > 0 then
    --     local heroTalkBg = G_addScale9Sp(self.battleMap, getCenterPoint(self.battleMap), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(self.battleMap), G_getH(self.battleMap)), {anchorCcp = ccp(0.5, 0.5), opacity = 0.5 * 255, zorder = 30})

    --     local zorder, scale, offset = 50, 0.8, 30
    --     if areaId == 1 then
    --         talkPos.x = talkPos.x + offset
    --         talkPos.y = talkPos.y + offset
    --     else
    --         talkPos.x = talkPos.x - offset
    --         talkPos.y = talkPos.y + offset
    --     end

    --     local pmLunkSp = G_addSp(heroTalkBg, talkPos, "crazytank_dhk_line.png", {anchorCcp = ccp(1, 0), zorder = zorder, scale = scale})
    --     local screenBg = G_addSp(heroTalkBg, ccp(G_getPx(pmLunkSp) - G_getW(pmLunkSp), G_getPy(pmLunkSp) + G_getH(pmLunkSp)), string.format("crazytank_a%d_pm.png", areaId), {anchorCcp = ccp(1, 15 / 99), zorder = zorder, scale = scale})
    --     local heroSp = G_addSp(screenBg, ccp(G_getW(screenBg) * 0.5, 65), string.format("crazytank_mount_icon%d.png", hid), {anchorCcp = ccp(0.5, 0.5)})
    --     local talkTextSp = G_addSp(screenBg, ccp(14, 17), string.format("CTB_WZ_Area%d_%s.png", areaId, talkType), {anchorCcp = ccp(0, 0.5), scale = 0.6})

    --     heroTalkBg:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5), CCCallFunc:create(function (...)

    --         heroTalkBg:removeFromParentAndCleanup(true)
    --         heroTalkBg = nil

    --     end)))
    -- end
end

function lhljBoxBattleScene:getHeroId(areaId)
    -- for pk, ptb in pairs(self.players) do
    --     if pk == areaId then
    --         return ptb.h or 0 
    --     end
    -- end
    -- return 0
end

function lhljBoxBattleScene:tick()
    if self.fighting == true and self:isCanSkipBattle() then
        self.skipBattleTipLb:setVisible(true)
    elseif self.fighting == true and self.isPreview then
        self.skipBattleTipLb:setVisible(true)
    end
end

function lhljBoxBattleScene:fastTick(dt)
    if self.isOver then
        do return end
    end

    if self.fighting == false then
        do return end
    end

    if not self.lastRoundIndex then
        self.lastRoundIndex = self.roundIndex
    end

    local tankTb = TankCtrl:getInstance():getAllTanks()
    for areaid, tanks in pairs(tankTb) do
        for stationid, tank in pairs(tanks) do
            if tank and tank.fastTick then
                tank:fastTick(dt)
                if self.lastRoundIndex ~= self.roundIndex then
                    if tank.refreshTankDebuffs and type(tank.refreshTankDebuffs) == "function" then
                        tank:refreshTankDebuffs()
                    end
                end
            end
        end
    end

    self.lastRoundIndex = self.roundIndex
end

function lhljBoxBattleScene:getCurrentRoundIndex()
    return self.roundIndex
end

function lhljBoxBattleScene:closeBattleScene()
    if not self.isIngame then
        do return end
    end
    self:playGroundMusic(true)
    -- if self.battleType == 3 then
    --     if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 202 then
    --         -- eventDispatcher:dispatchEvent("crazytank.tower.select.guide")
    --     end
    -- end
    -- eventDispatcher:dispatchEvent("crazytank.checkpoint.close.guide")

    if self.battleTickScheduler ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.battleTickScheduler)
        self.battleTickScheduler = nil
    end
    if self.battleFastTickScheduler ~= nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.battleFastTickScheduler)
        self.battleFastTickScheduler = nil
    end

    if self.battleOverLayer and tolua.cast(self.battleOverLayer, "CCLayer") then
        self.battleOverLayer:removeFromParentAndCleanup(true)
        self.battleOverLayer = nil
    end

    if self.battleType and tonumber(self.battleType) and tonumber(self.battleType) > 0 then
        CCTextureCache:sharedTextureCache():removeTextureForKey(string.format("public/crazytank/crazytank_battlemap%d.jpg", self.battleType))
    end

    -- local pic = "crazytank_failBg.png"
    -- if self.isWin == 1 then
    --     pic = "crazytank_successBg.png"
    --     G_rp("public/crazytank/crazytank_battleover_imgs")
    -- end
    -- CCTextureCache:sharedTextureCache():removeTextureForKey(string.format("public/crazytank/%s", pic))
    
    -- G_rp("public/acLhlj/acLhljBattleEff1") 
    G_rp("public/acLhlj/acLhljBattleEff2") 
    G_rp("public/crazytank/crazytank_battleimgs2")  --战斗特效 --闪避 --暴击
    -- G_rp("public/crazytank/crazytank_battleimgs")
    -- G_rp("public/crazytank/crazytank_battleimgs2")
    -- if G_isRjoygnml() or G_isCrazyna() then
    --     G_rp("public/crazytank/CTB_Mount_Icon_Imgs_other")
    -- elseif G_isGermany() then
    --     G_rp("public/crazytank/CTB_Mount_Icon_Imgs_de")
    -- elseif G_isChina() then
    --     G_rp("public/crazytank/CTB_Mount_Icon_Imgs")
    -- else
    --     G_rp("public/crazytank/CTB_Mount_Icon_Imgs")
    -- end

    -- if self.selectBeAttEffIdTb[1] then
    --     G_rp(string.format("public/crazytank/ct_beAttEff_%d", tonumber(self.selectBeAttEffIdTb[1])),1)
    -- end
    -- if self.selectBeAttEffIdTb[2] then
    --     G_rp(string.format("public/crazytank/ct_beAttEff_%d", tonumber(self.selectBeAttEffIdTb[2])),1)
    -- end

    -- for areaId, ptb in pairs(self.players) do
    --     if ptb.ap and ptb.ap > 0 and areaId == 1 then
    --         G_addingOrRemovingAirShipImage(false, ptb.ap)
    --     end
    --     for tidx, tv in pairs(ptb.t) do
    --         G_rp(string.format("public/crazytank/CTB_Tk%d_Area%d_Imgs", tonumber(tv[1]), tonumber(areaId)))
    --     end
    -- end

    if self.bgLayer and tolua.cast(self.bgLayer, "CCLayer") then
        self.bgLayer:removeFromParentAndCleanup(true)
    end

    self.selectBeAttEffIdTb = nil
    self.bgLayer        = nil
    self.battleMap      = nil
    self.isOver         = false
    self.fighting       = false
    self.roundIndex     = 1
    self.fireIndex      = 1
    self.isOver         = nil
    self.battleData     = nil
    self.isWin          = nil
    self.reward         = nil
    self.isPreview      = nil
    self.battleType     = nil
    self.points         = nil
    self.players        = nil
    self.isIngame       = nil
    self.playerInstance = {{},{}}
    self.hasReward      = false
end

--关闭塔所有页面
function lhljBoxBattleScene:closeTowerDialog()
    -- if self.battleType == 3 then
    --     eventDispatcher:dispatchEvent("crazytank.tower.chall.close") 
    --     eventDispatcher:dispatchEvent("crazytank.tower.main.close") 
    -- end
end

--是否可以跳过战斗
function lhljBoxBattleScene:isCanSkipBattle()
    --作废，用不上了
    -- if self.fighting and self.roundIndex >= self.maxRoundCount and self.fireIndex >= self.maxFireIndex then
    --     return true
    -- end
    local skipRoundIdx = 1
    -- if crazytankVoApi:isFuncOpen(27) then --挑战boss功能解锁后，3回合后即可跳过战斗
    --     skipRoundIdx = 0
    -- end
    if self.fighting and self.roundIndex >= skipRoundIdx then
        return true
    end
    return false
end

function lhljBoxBattleScene:playStartBattleEff()
    -- G_ap("public/crazytank/crazytank_startbattle_effs")
    -- self.startBattleEffLayer = CCLayer:create()
    -- self.startBattleEffLayer:setAnchorPoint(ccp(0, 0))
    -- self.startBattleEffLayer:setPosition(ccp(0, 0))
    -- self.bgLayer:addChild(self.startBattleEffLayer, 2)
    
    -- local effSp = G_addSp(self.startBattleEffLayer, ccp(G_SW * 0.5, G_SH * 0.5), "CTB_Starteff1.png", {anchorCcp = ccp(0.5, 0.5), scale = 1})
    
    -- G_playFrame(effSp, {frmn = 10, perdelay = 0.1, frname = "CTB_Starteff", callback = function (...)
    --     effSp:removeFromParentAndCleanup(true)
    --     effSp = nil

    --     G_rp("public/crazytank/crazytank_startbattle_effs")
    -- end})

    -- local startBattleLb = G_addLb(effSp, ccp(320, 114), getlocal("crazytank_startbattle"), G_getLS(24, 20), {anchorCcp = ccp(0.5, 0.5), outLine = true, scale = 0})
    -- startBattleLb:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(0.2, 1.2), CCScaleTo:create(0.3, 1.0)))
end

function lhljBoxBattleScene:initVsNode()
    if self.vsLayer and  G_isNull(self.vsLayer) == false then
        self.vsLayer:removeFromParentAndCleanup(true)
        self.vsLayer = nil
    end
    self.vsLayer = CCLayer:create()
    self.vsLayer:setAnchorPoint(ccp(0,0))
    self.vsLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.vsLayer)

    local wfData,dfData = self.players[2], self.players[1]
    local name1,lv1,speed1
    local name2,lv2,speed2
    -- if self.battleType == 4 then        --竞技场
    --     --服务器id 用户id 用户名 头像 头像框 挂件 分数 活动等级 军衔 军团名 保护时间
    --     local data1,data2 = self.points[1],self.points[2]
    --     name1,lv1,speed1 = data1[3],data1[8],data1[7]
    --     name2,lv2,speed2 = data2[3],data2[8],data2[7]
    -- else
        name1,lv1,speed1 = wfData[1],wfData[2],wfData[4]
        name2,lv2,speed2 = dfData[1],dfData[2],dfData[4]
    -- end
    if lv2 == 0 then
        name2 = acLhljBoxVoApi:getPvpAIPlayerInfo(dfData[1])
    end

    --关卡 Boss
    if self.battleType == 1 or self.battleType == 3 then
        name2 = getlocal("ac_lhlj_enemy_name" .. self.battleType)
    end

    --我方
    local wf_bg = G_addSp(self.vsLayer,ccp(-160,G_SH - 530),"lhlj_battle_wf_f.png",{anchorCcp = ccp(0.5,0.5)})
    local wf_name = G_addWrapLb(wf_bg, ccp(G_getW(wf_bg)/2,G_getH(wf_bg) - 37),tostring(name1), G_getLS(24,20), G_getW(wf_bg)-40,{anchorCcp = ccp(0.5,1),lbType = "center"})
    local wf_lv = G_addLb(wf_bg, ccp(41,G_getH(wf_bg) - 13),"Lv." ..lv1, 18, {anchorCcp = ccp(0,0.5),fColor = ccc3(249,243,169)})
    local wf_xjsd = G_addSp(wf_bg,ccp(101,G_getH(wf_bg) - 4),"lhlj_battle_xjsd.png",{anchorCcp = ccp(0,1)})
    local wf_zl = G_addLb(wf_bg, ccp(130,G_getH(wf_bg) - 13),speed1, 18, {anchorCcp = ccp(0,0.5)})
    
    --敌方
    local df_bg = G_addSp(self.vsLayer,ccp(800,G_SH - 555),"lhlj_battle_df_f.png",{anchorCcp = ccp(0.5,0.5)})
    local df_name = G_addWrapLb(df_bg, ccp(G_getW(df_bg)/2,G_getH(df_bg) - 38),tostring(name2), G_getLS(24,20), G_getW(df_bg)-40,{anchorCcp = ccp(0.5,1),lbType = "center"})
    local df_lv = G_addLb(df_bg, ccp(100,G_getH(df_bg) - 13),"Lv." ..lv2, 18, {anchorCcp = ccp(0,0.5),fColor = ccc3(249,243,169)})
    local df_xjsd = G_addSp(df_bg,ccp(190,G_getH(df_bg) - 4),"lhlj_battle_xjsd.png",{anchorCcp = ccp(0,1)})
    local df_zl = G_addLb(df_bg, ccp(220,G_getH(df_bg) - 13),speed2, 18, {anchorCcp = ccp(0,0.5)})

    local vsxgl = G_addSp(self.vsLayer,ccp(320,G_SH - 535),"ac_lhlj_battle_open_vsxg_1.png",{anchorCcp = ccp(0.5,0.5)})
    local hq = G_addSp(self.vsLayer,ccp(320,G_SH - 535),"ac_lhlj_battle_open_hq_1.png",{anchorCcp = ccp(0.5,0.5)})
    local vs = G_addSp(self.vsLayer,ccp(320,G_SH - 530),"lhlj_battle_vs1.png",{opacity = 0,anchorCcp = ccp(0.5,0.5)})
    local lzgl = G_addSp(self.vsLayer,ccp(320,G_SH - 535),"ac_lhlj_battle_open_hqg_1.png",{anchorCcp = ccp(0.5,0.5)})
    local vsgl = G_addSp(self.vsLayer,ccp(320,G_SH - 535),"ac_lhlj_battle_open_vsg_1.png",{anchorCcp = ccp(0.5,0.5)})
    
    G_setBlendFunc(vsxgl, GL_SRC_ALPHA, GL_ONE)
    G_setBlendFunc(vsgl, GL_SRC_ALPHA, GL_ONE)

    local delay = CCDelayTime:create(0.9)
    local call = CCCallFunc:create(function()
        vs:setOpacity(255)
    end)
    local delay2 = CCDelayTime:create(0.4)
    local move = CCMoveTo:create(0.4,ccp(320,G_SH - 105))
    local seq = G_getActionSequence({delay,call,delay2,move})
    vs:runAction(seq)

    local showEff = function(sp,img,delay,max,able)
        local ac0 = G_getImageSequenceAnimate("ac_lhlj_opi",1,1,delay)
        local ac1 = G_getImageSequenceAnimate(img,1,max,0.1)
        local ac2 = CCCallFunc:create(function()
            if sp and able then
                sp:removeFromParentAndCleanup(true)
            end
        end)
        local seq = G_getActionSequence({ac0,ac1,ac2})
        sp:runAction(seq)
    end
    showEff(vsxgl,"ac_lhlj_battle_open_vsxg_",0.2,9,true)
    showEff(vsgl,"ac_lhlj_battle_open_vsg_",0.4,9)
    showEff(hq,"ac_lhlj_battle_open_hq_",0.8,9)
    showEff(lzgl,"ac_lhlj_battle_open_hqg_",0.8,9)
    showEff(vs,"lhlj_battle_vs",0.9,1)

    self:moveVsNode(wf_bg,1)
    self:moveVsNode(df_bg,2)
end

function lhljBoxBattleScene:moveVsNode(sp,type)
    local posArr = {
        {ccp(-160,530),ccp(199,530),ccp(209,530),ccp(199,530),ccp(199,530),ccp(199,105)},
        {ccp(800,555),ccp(441,555),ccp(431,555),ccp(441,555),ccp(441,555),ccp(441,130)}
    }
    local moveTo1 = CCMoveTo:create(0,ccp(posArr[type][1].x,G_SH - posArr[type][1].y))
    local moveTo2 = CCMoveTo:create(0.2,ccp(posArr[type][2].x,G_SH - posArr[type][2].y))
    local moveTo3 = CCMoveTo:create(0.03,ccp(posArr[type][3].x,G_SH - posArr[type][3].y))
    local moveTo4 = CCMoveTo:create(0.1,ccp(posArr[type][4].x,G_SH - posArr[type][4].y))
    local moveTo5 = CCMoveTo:create(1,ccp(posArr[type][5].x,G_SH - posArr[type][5].y))
    local moveTo6 = CCMoveTo:create(0.4,ccp(posArr[type][6].x,G_SH - posArr[type][6].y))
    local seq = G_getActionSequence({moveTo1,moveTo2,moveTo3,moveTo4,moveTo5,moveTo6})
    sp:runAction(seq)
end

return lhljBoxBattleScene
