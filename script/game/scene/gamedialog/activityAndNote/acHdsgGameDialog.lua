-- 活动 海钓时光 钓鱼游戏界面
acHdsgGameDialog=commonDialog:new()

function acHdsgGameDialog:new(stageKey)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    nc.pauseTick = true -- tick暂停
    nc.pauseFastTick = true -- 逐帧tick暂停
    nc.gameState = 0 -- 游戏状态 0:准备 1:加速 2:下沉中 3:回收中(钓鱼) 4:加速回收（不可钓鱼）5：结算 
    --（注释：加速期间鱼钩无敌不会钓鱼，下沉期间鱼钩如果碰到鱼则立刻回收，如果有鱼钩保护道具，则需要消耗完保护次数，回收期间玩家操作鱼钩挂鱼，鱼钩挂满了则开始快速回收，快速回收中无法钓鱼，回收结束显示结算）
    nc.stageKey = stageKey

    base.pauseSync = true

    G_ap("public/acHdsg/acHdsgGameImage1")
    G_ap("public/acHdsg/acHdsgGameEffImage1")
    G_ap("public/acHdsg/acHdsgFishPicImage1")
    return nc
end

function acHdsgGameDialog:addFishEffIamge()
    
    self.fishList = acHdsgVoApi:getFishList()
    self.loadEffFishKey = nil

    for k, v in pairs(self.fishList) do
        if G_checkIsSameString(v, "n18") == true or G_checkIsSameString(v, "n19") == true or G_checkIsSameString(v, "n20") == true or G_checkIsSameString(v, "n21") == true then
            if self.loadEffFishKey == nil then
                self.loadEffFishKey = {}
            end
            self.loadEffFishKey[v] = 1
        end
    end

    for k, v in pairs(self.loadEffFishKey) do
        G_ap("public/acHdsg/acHdsgFishEffImage_"..k)
    end
end

function acHdsgGameDialog:initTableView()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    self.bgLayer:setVisible(false)

    self.dialogLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.dialogLayer:setAnchorPoint(ccp(0, 0))
    self.dialogLayer:setPosition(0, 0)

    self:initContent()

    base:addNeedRefresh(self)
end

function acHdsgGameDialog:initContent()

    self:addFishEffIamge()
    
    self:initData()

    self:initUi()

    self:initMap()

    self:initFish()

    self:initHook()

    self:initTouchLayer()

    self:showPrepareAction()
end

function acHdsgGameDialog:initData()

    self.mapNum = 6 -- 地图块数量
    self.mapSpeed = acHdsgVoApi:getCfg("hSpd") -- 地图每帧移动像素
    self.metreLen = acHdsgVoApi:getCfg("px") -- 换算关系，1米等于多少像素
    self.maxDeep = acHdsgVoApi:getCfg("sl") * self.metreLen - G_SH -- 海底最大深度(像素)，超过这个深度，地图就会停止移动
    self.hookLedLightDeepMetre = acHdsgVoApi:getGamePropValue(1) -- 鱼钩照明灯的开始深度（米）
    self.hookProtectLimitNum = acHdsgVoApi:getCfg("bDef") + acHdsgVoApi:getGamePropValue(2) -- 鱼钩使用保护的次数(基础免费2次)
    self.fishTipsStarLv = acHdsgVoApi:getGamePropValue(3) -- 多少星级的垂钓物才会提示
    -- print("三大参数 ==== ",self.hookLedLightDeepMetre,self.hookProtectLimitNum,self.fishTipsStarLv)
    if self.fishTipsStarLv < 1 then
        self.fishTipsStarLv = nil
    end
    self.fishCdTime = 2 -- 垂钓物触发鱼钩保护的冷却时间（秒）

    self.gearLimitTb = {}
    self.gearLimitTb2 = {}
    local gearCfg = acHdsgVoApi:getCfg("fishingGear")
    for k, v in pairs(gearCfg) do
        if G_checkIsSameString(self.stageKey, "s2") == true then
            self.gearLimitTb[k] = v[#v].v
            self.gearLimitTb2[k] = v[#v].s
        else
            -- k=1 : 鱼钩最大深度，到达这个深度，鱼钩就会被拉回
            -- k=2 : 垂钓物最大数量，达到这个数量就拉回
            -- k=3 : 鱼钩快速下降的深度（无敌状态，不勾任何垂钓物）
            local value1, value2 = acHdsgVoApi:getGearValue(k)
            self.gearLimitTb[k] = value1
            self.gearLimitTb2[k] = value2
        end
    end

    -- -- 测试参数
    -- self.gearLimitTb[1] = 200
    -- self.gearLimitTb[2] = 5
    -- self.gearLimitTb[3] = 20

    self.curDeep = 0 -- 当前深度（像素）
    self.fishBoxTb = {} -- 已经钓到的垂钓物key
    self.hookProtectUseNum = 0 -- 鱼钩已使用的保护次数
    self.curDeepMetreMax = 0 -- 此次达到最大深度
    self.fishDeepTb = {} -- 所有垂钓物  [string(深度)]={垂钓物key，垂钓物sprite}
    self.fishCdTb = {} -- 垂钓物碰撞检测CD（触发减少保护次数的垂钓物需要标记保护时间）
    self.deleteBubbleEffNum = 0 -- 删除气泡特效的次数，防止重复走循环换逻辑

    self:computeHookChangeSpeedRange()
end

-- 计算鱼钩加速下沉到达的缓慢变速区间
function acHdsgGameDialog:computeHookChangeSpeedRange()
    self.hookChangeSpeedRange = {{}, {}, 0} -- 深度，速度, 当前变速次数
    local endMetre = self.gearLimitTb[3]
    local startMetre = endMetre * acHdsgVoApi:getCfg("reSpd")
    local speed = acHdsgVoApi:getCfg("hSpd")
    local fastSpeed = speed * self.gearLimitTb2[3] -- 下沉冲刺速度
    local times = acHdsgVoApi:getCfg("times")
    for i = 1, times, 1 do
        local m = ((endMetre - startMetre) / (times - 1)) * (i - 1) + startMetre
        local s = fastSpeed - (((fastSpeed - speed) / times) * i)
        table.insert(self.hookChangeSpeedRange[1], m)
        table.insert(self.hookChangeSpeedRange[2], s)
    end
end

function acHdsgGameDialog:initUi()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    self.mainLayer=CCLayer:create()
    self.mainLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.mainLayer:setAnchorPoint(ccp(0, 0))
    self.mainLayer:setPosition(0, 0)
    self.dialogLayer:addChild(self.mainLayer, 10)

    G_addSp(self.mainLayer, ccp(G_SW/2, G_SH), "acHdsg_game_topBlack.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=0})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if tag == 11 then
            if self.gameState == 0 then
                do return end
            end
            self:pauseGame()
        end
    end

    local pauseBtnItem, btnMenu = G_addBtn(self.mainLayer, self.layerNum, ccp(0, 0), nil, "acHdsg_game_btnPause.png", "newUI_closeBtn3.png", btnHandler, {useBtn6=true, touchNum=8, childNum=10, anchorCcp=ccp(0, 0), tag=11})
    pauseBtnItem:setAnchorPoint(ccp(1,1))
    pauseBtnItem:setPosition(G_SW-20, G_SH-15)

    local gearBgSp = G_addSp(self.mainLayer, ccp(10, G_SH-10), "acHdsg_game_resMainBg.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=10})
    
    self.gearCurTb = {}
    self.gearLbTb = {}
    local iconWidth = 40
    local cfg = acHdsgVoApi:getCfg("fishingGear")
    for k, v in pairs(cfg) do

        local iconPic = "acHdsg_gearIcon_"..k..".png"
        self.gearCurTb[k] = 0
        local cur, max = self.gearCurTb[k],self.gearLimitTb[k]

        if k == 3 then -- 第三个更换成保护次数
            iconPic = "item_prop_8466.png"
            cur = self.hookProtectLimitNum - self.hookProtectUseNum
            max = self.hookProtectLimitNum
        end

        local iconSp = G_addSp(gearBgSp, ccp(15, G_getH(gearBgSp)-8-(k-1)*iconWidth), iconPic, {noTouch=true, anchorCcp=ccp(0, 1), childNum=2})
        iconSp:setScale(iconWidth / G_getW(iconSp))

        local numBgSp = G_addSp(gearBgSp, ccp(G_getPx(iconSp)+iconWidth/2, G_getPy(iconSp)-iconWidth/2), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1})
        numBgSp:setScaleX(130/G_getW(numBgSp))
        
        local gearStr = getlocal("ac_redbagback_lb3",{cur, max})
        self.gearLbTb[k] = G_addWrapLb(gearBgSp, ccp(G_getPx(iconSp)+iconWidth+7, G_getPy(numBgSp)), gearStr, G_getLS(20,16), 110, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=3})
    end
end

function acHdsgGameDialog:refreshGearInfo()
    
    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if self.gearLbTb == nil then
        do return end
    end

    for k, v in pairs(self.gearLbTb) do
        if G_isNull(v) == false then
            local cur, max = self.gearCurTb[k],self.gearLimitTb[k]
            if k == 3 then -- 第三个更换成保护次数
                cur = self.hookProtectLimitNum - self.hookProtectUseNum
                max = self.hookProtectLimitNum
            end
            local gearStr = getlocal("ac_redbagback_lb3",{cur, max})
            v:setString(gearStr)
        end
    end
end

function acHdsgGameDialog:initMap()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.mapLayer) == true then
        self.mapLayer=CCLayer:create()
        self.mapLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.mapLayer:setAnchorPoint(ccp(0, 0))
        self.mapLayer:setPosition(0, 0)
        self.dialogLayer:addChild(self.mapLayer, 1)

        -- 0~833 834-1666 1667-2500
        local mapHeightTb = {833, 833, 834}

        local effPosTb1 = {
            {{ccp(610, 200),0.75,true,10},{ccp(50, 250),0.75,true,-10},{ccp(585, 640),0.75,false,0}}, 
            {{ccp(620, 1350),0.5,true,10},{ccp(60, 1020),0.5,false,25},{ccp(60, 1615),0.85,true,0}}, 
            {{ccp(620, 1850),1,false,-20},{ccp(0, 2500),0.75,true,-25},{ccp(590, 2150),0.6,false,0}}
        }

        local effPosTb2 = {
            {{ccp(130, 700),1,true,-15},{ccp(620, 850),1,true,30},{ccp(620, 320),1,false,-15},{ccp(0, 0),1,false,15}}, 
            {{ccp(0, 1650),1,false,15},{ccp(580, 1400),1,true,30},{ccp(-50, 1110),1,true,-15}}, 
            {{ccp(600, 2150),1,true,25},{ccp(150, 2300),1,false,15}}
        }

        local function getRealPosY(posY, idx)
            local y = posY
            if idx > 1 then
                for i=idx, 2, -1 do
                    y = y - mapHeightTb[i-1]
                end
            end
            return y
        end

        local posY = 0 + math.floor(self.mapNum / 3) * 1150
        for i=1, self.mapNum, 1 do

            local idx = (i-1)%3 + 1  -- 1~3

            local mapSp = G_addSp_noPlist(self.mapLayer, "public/acHdsg/acHdsg_map"..idx..".jpg", ccp(0, posY), {noTouch=true, anchorCcp=ccp(0, 1), childNum=0, tag=1000+i})

            local whiteSp = G_addSp(mapSp, ccp(0, 0), "acHdsg_eff_bgWhite.png", {noTouch=true, anchorCcp=ccp(0, 0), childNum=0, tag=333})
            whiteSp:setScaleX(G_getW(mapSp)/G_getW(whiteSp))
            whiteSp:setScaleY(G_getH(mapSp)/G_getH(whiteSp))
            whiteSp:setVisible(false)

            for k, v in pairs(effPosTb1[idx]) do
                local x, y = v[1].x, getRealPosY(v[1].y, idx)
                local effSp = G_addOneEff(mapSp, ccp(x, mapHeightTb[idx]-y), 10, "acHdsg_eff_bubble_1_", {delay = 0.1, scale = 2*v[2], anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}})
                effSp:setFlipX(v[3])
                effSp:setRotation(v[4])
                effSp:setTag(100+k)
            end

            for k, v in pairs(effPosTb2[idx]) do
                local x, y = v[1].x, getRealPosY(v[1].y, idx)
                local effSp = G_addOneEff(mapSp, ccp(x, mapHeightTb[idx]-y), 10, "acHdsg_eff_bubble_2_", {delay = 0.1, scale = 2*v[2], anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}})
                effSp:setFlipX(v[3])
                effSp:setRotation(v[4])
                effSp:setTag(200+k)
            end
            
            posY = posY - G_getH(mapSp)
        end
    end
end

function acHdsgGameDialog:initFish()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    
    if G_isNull(self.gameNode) == true then

        self.gameNode = CCLayer:create()
        self.gameNode:setAnchorPoint(ccp(0, 0))
        self.gameNode:setPosition(0, G_SH)
        self.dialogLayer:addChild(self.gameNode, 5)

        local fishBatchNode = CCSpriteBatchNode:create("public/acHdsg/acHdsgFishPicImage1.pvr.ccz")
        self.gameNode:addChild(fishBatchNode,1)

        local minX, maxX = 100, G_SW - 100
        -- 先初始化咸鱼币
        local coinDiff = acHdsgVoApi:getGameCoinDiff()
        local maxMetre = self.gearLimitTb[1] or acHdsgVoApi:getCfg("sl")
        local coinNum = math.ceil(maxMetre / coinDiff)
        local coinKey = "n1"
        for i=1, coinNum, 1 do
            local deep = i * coinDiff
            self.fishDeepTb[tostring(deep)] = {coinKey}

            local cfg = acHdsgVoApi:getFishCfg(coinKey)
            local posX = math.random(minX, maxX)
            local coinSp = G_addSp(fishBatchNode, ccp(posX, 0 - (deep * self.metreLen)), acHdsgVoApi:getFishPhotoStr(coinKey, nil, true), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            coinSp:setAnchorPoint(ccp(cfg.l[1]/G_getW(coinSp), cfg.l[2]/G_getH(coinSp)))
            self.fishDeepTb[tostring(deep)][2] = coinSp

            -- if G_curPlatName() == "0" then
                -- G_addScale9Sp(coinSp, ccp(cfg.l[1], cfg.l[2]), "acHdsg_game_redRect.png", CCRect(0, 0, 22, 21), CCSizeMake(cfg.b[1], cfg.b[2]), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=100})
                -- G_addLb(self.gameNode, ccp(G_SW-75, G_getPy(coinSp)), deep.."米", 50, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_ColorRedFlower})
            -- end
        end

        if self.fishList == nil then
            do return end
        end

        for k, v in pairs(self.fishList) do
            local deep = acHdsgVoApi:getFishRandDeep(v, self.fishDeepTb)
            if deep ~= nil then
                self.fishDeepTb[tostring(deep)] = {v}

                local cfg = acHdsgVoApi:getFishCfg(v)
                local posX = math.random(minX, maxX)
                local parentSp = cfg.s >= 4 and self.gameNode or fishBatchNode
                local fishSp = G_addSp(parentSp, ccp(posX, 0 - (deep * self.metreLen)), acHdsgVoApi:getFishPhotoStr(v, nil, true), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                fishSp:setAnchorPoint(ccp(cfg.l[1]/G_getW(fishSp), cfg.l[2]/G_getH(fishSp)))
                self.fishDeepTb[tostring(deep)][2] = fishSp

                if cfg.s >= 4 then
                    local acFish = G_getImageSequenceAnimate("acHdsg_eff_"..v.."_1_", 1, 10, 0.2)
                    fishSp:runAction(CCRepeatForever:create(acFish))

                    G_addOneEff(fishSp, ccp(G_getW(fishSp)/2, G_getH(fishSp)/2), 10, "acHdsg_eff_"..v.."_2_", {delay = 0.2, scale = 2, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end

                -- if G_curPlatName() == "0" then
                    -- G_addScale9Sp(fishSp, ccp(cfg.l[1], cfg.l[2]), "acHdsg_game_redRect.png", CCRect(0, 0, 22, 21), CCSizeMake(cfg.b[1], cfg.b[2]), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=100})
                    -- G_addLb(self.gameNode, ccp(G_SW-75, G_getPy(fishSp)), deep.."米", 50, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_ColorRedFlower})
                -- end

                self:fishStartMove(fishSp, v)
            end
        end
    end
end

function acHdsgGameDialog:fishStartMove(fishSp, fishKey)
    if G_isNull(fishSp) == true then
        do return end
    end
    local minX, maxX = 0, G_SW
    local cfg = acHdsgVoApi:getFishCfg(fishKey)
    local posX = G_getPx(fishSp)
    if cfg.mt and cfg.mt > 0 then
        -- 在右侧，脸朝左=1，在左侧，脸朝右=2
        local directType = posX >= G_SW/2 and 1 or 2
        local speed = cfg.mt
        -- 初始朝向
        local xFlipFlag = directType == 2
        fishSp:setScaleX(xFlipFlag == true and -1 or 1)
        local tPos = ccp(directType == 1 and minX or maxX, G_getPy(fishSp))
        local acTime = math.abs(tPos.x - posX) / speed
        local acMove = CCMoveTo:create(acTime, tPos)
        local function acHandler()
            if G_isNull(fishSp) == false then

                local acFunc1 = CCCallFunc:create(function()
                    if G_isNull(fishSp) == false then
                        fishSp:setScaleX(xFlipFlag == true and 1 or -1)
                    end
                end)
                local px, py = G_getPx(fishSp), G_getPy(fishSp)
                local tPos1 = ccp(directType == 1 and maxX or minX, py)
                local acTime1 = math.abs(tPos1.x - px) / speed
                local acMove1 = CCMoveTo:create(acTime1, tPos1)

                local acFunc2 = CCCallFunc:create(function()
                    if G_isNull(fishSp) == false then
                        fishSp:setScaleX(xFlipFlag == true and -1 or 1)
                    end
                end)
                local tPos2 = ccp(directType == 1 and minX or maxX, py)
                local acTime2 = math.abs(tPos2.x - tPos1.x) / speed
                local acMove2 = CCMoveTo:create(acTime2, tPos2)
                local acSeq = G_getActionSequence({acFunc1, acMove1, acFunc2, acMove2})
                fishSp:runAction(CCRepeatForever:create(acSeq))
            end
        end
        local acFunc = CCCallFunc:create(acHandler)
        local acSeq = G_getActionSequence({acMove, acFunc})
        fishSp:runAction(acSeq)
    end
end

-- 初始化鱼钩
function acHdsgGameDialog:initHook()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    
    if G_isNull(self.hookSp) == true then

        self.hookSp = G_addSp(self.dialogLayer, ccp(G_SW/2, G_SH-300), "acHdsg_game_hook.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=2})

        local lineSp = G_addSp(self.hookSp, ccp(G_getW(self.hookSp)/2, G_getH(self.hookSp)), "acHdsg_game_hookLine.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
        lineSp:setScaleY(G_SH/G_getH(lineSp))

        local sprintSp = G_addOneEff(self.hookSp, ccp(G_getW(self.hookSp)/2, 0), 10, "acHdsg_gameEff_hook", {delay = 0.1, scale = 1.2, anchorCcp=ccp(0.5, 0.4), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, tag=666})
        sprintSp:setVisible(false)

        -- 是否有照明灯
        if self.hookLedLightDeepMetre > 0 then
            
            local ledSp = G_addSp(self.hookSp, ccp(G_getW(self.hookSp)/2, G_getH(self.hookSp)), "acHdsg_game_led.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=2, tag=555})

            local ledLightSp = G_addSp(ledSp, ccp(G_getW(ledSp)/2, 15), "acHdsg_game_ledLight.png", {noTouch=true, anchorCcp=ccp(265/561, 1), childNum=-1})
            ledLightSp:setOpacity(255*0.3)
            G_setBlendFunc(ledLightSp, GL_SRC_ALPHA, GL_ONE)
        end

        if self.hookProtectLimitNum > 0 then
            local protectSp = G_addSp(self.hookSp, ccp(G_getW(self.hookSp)/2, 25), "acHdsg_eff_protect.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=444, scale=1})
            G_setBlendFunc(protectSp, GL_SRC_ALPHA, GL_ONE)
            protectSp:runAction(CCRepeatForever:create(CCRotateBy:create(1, 360)))
        end

        -- if G_curPlatName() == "0" then
        --     G_addScale9Sp(self.hookSp, ccp(G_getW(self.hookSp)/2, 0), "acHdsg_game_redRect.png", CCRect(0, 0, 22, 21), CCSizeMake(G_getW(self.hookSp), 35), {anchorCcp=ccp(0.5, 0), childNum=10, opacity=100})
        -- end
    end
end

function acHdsgGameDialog:initTouchLayer()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    
    self.touchLayer = CCLayer:create()
    self.touchLayer:setVisible(true)
    self.touchLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.touchLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.touchLayer:setTouchPriority(-(self.layerNum-1)*20-4)
    self.touchLayer:setPosition(0,0)
    self.dialogLayer:addChild(self.touchLayer)

end

function acHdsgGameDialog:touchEvent(fn,x,y,touch)

    if self.gameState ~= 1 and self.gameState ~= 2 and self.gameState ~= 3 then
        do return end
    end

    if G_isNull(self.touchLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    local pos = ccp(0, 0)
    local rect = CCSizeMake(G_SW, G_SH-100)
    if fn=="began" then
        if(x>pos.x and y>pos.y and x<(pos.x+rect.width) and y<(pos.y+rect.height))then
            self.previousPos = ccp(x,y)
            self.originX = self.touchLayer:getPositionX()
            return true
        end
        return false
    elseif fn=="moved" then
         
        if( self.hookSp:getPositionX()+(x-self.previousPos.x)-self.hookSp:getContentSize().width/2>50 and
            self.hookSp:getPositionX()+(x-self.previousPos.x)+self.hookSp:getContentSize().width/2<(G_SW-50)
            )then
            self.hookSp:setPositionX(self.hookSp:getPositionX()+(x-self.previousPos.x))
        end
        
        self.previousPos = ccp(x,y)
    elseif fn=="ended" then
        
    end
end

function acHdsgGameDialog:showHookSprintHandler()

    if G_isNull(self.hookSp) == true then
        do return end
    end

    -- 切换状态  加速中
    self.gameState = 1

    local sprintSp = tolua.cast(self.hookSp:getChildByTag(666), "CCSprite")
    if G_isNull(sprintSp) == false then
        sprintSp:setVisible(true)
    end
    
    local acMove1 = CCMoveTo:create(0.5, ccp(G_SW/2, G_SH/2))
    self.hookSp:runAction(acMove1)

    self:setSpeed(self.mapSpeed * self.gearLimitTb2[3])
end

function acHdsgGameDialog:stopHookSprintHandler()

    if self.gameState ~= 1 then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    local sprintSp = tolua.cast(self.hookSp:getChildByTag(666), "CCSprite")
    if G_isNull(sprintSp) == false then
        sprintSp:setVisible(false)
    end
    
    local acMove1 = CCMoveTo:create(1, ccp(G_getPx(self.hookSp), G_SH-300))
    self.hookSp:runAction(acMove1)

    self:setSpeed(acHdsgVoApi:getCfg("hSpd"))

    -- 切换状态 鱼钩下沉中
    self.gameState = 2
end

function acHdsgGameDialog:showPrepareAction()

    if G_isNull(self.mainLayer) == true then
        do return end
    end

    local numBgSp = G_addSp(self.mainLayer, ccp(G_SW/2, G_SH/2), "acHdsg_game_leftNumBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})

    local numSp = G_addSp(numBgSp, ccp(G_getW(numBgSp)/2, G_getH(numBgSp)/2), "acHdsg_game_leftNum3.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local acDelay1 = CCDelayTime:create(1)
    local acFunc1 = CCCallFunc:create(function()
        if G_isNull(numSp) == false then
            G_changeSprite(numSp, "acHdsg_game_leftNum2.png")
        end
    end)
    local acDelay2 = CCDelayTime:create(1)
    local acFunc2 = CCCallFunc:create(function()
        if G_isNull(numSp) == false then
            G_changeSprite(numSp, "acHdsg_game_leftNum1.png")
        end
    end)
    local acDelay3 = CCDelayTime:create(1)
    local acFunc3 = CCCallFunc:create(function()
        if G_isNull(numBgSp) == false then
            numBgSp:removeFromParentAndCleanup(true)
        end
        self:showStartAction()
    end)
    local acSeq = G_getActionSequence({acDelay1, acFunc1, acDelay2, acFunc2, acDelay3, acFunc3})
    numSp:runAction(acSeq)
end

function acHdsgGameDialog:showStartAction()
    self:showHookSprintHandler()
    self:playGame()
end

function acHdsgGameDialog:pauseGame(flag)
    
    self.pauseTick = true
    self.pauseFastTick = true

    if flag ~= true then
        self:showPauseHandler()
    end
end

function acHdsgGameDialog:playGame()
    
    if G_isNull(self.pauseNode) == false then
        self.pauseNode:removeFromParentAndCleanup(true)
        self.pauseNode = nil
    end

    self.pauseTick = false
    self.pauseFastTick = false


end

function acHdsgGameDialog:showPauseHandler()
    
    if G_isNull(self.pauseNode) == false then
        self.pauseNode:removeFromParentAndCleanup(true)
        self.pauseNode = nil
    end

    self.pauseNode = CCNode:create()
    self.pauseNode:setPosition(0, 0)
    self.dialogLayer:addChild(self.pauseNode, 100)

    local bgSp = G_addScale9Sp(self.pauseNode, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=9})

    local titleBgSp = G_addSp(bgSp, ccp(G_SW/2, G_getH(bgSp)/2+135), "acHdsg_game_pauseTitleBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("ac_hdsg_pauseGame"), G_getLS(40,26), 180, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1, fColor=ccc3(255,255,212)})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if tag == 11 then
            self:playGame()
        elseif tag == 12 then
            eventDispatcher:dispatchEvent("acHdsg.mainTab1.refresh")
            self:close()
        end
    end

    local goOnBtnItem, btnMenu = G_addBtn(bgSp, self.layerNum, ccp(0, 0), nil, "acHdsg_game_btnPlay.png", "acHdsg_game_btnPlay.png", btnHandler, {useBtn6=true, touchNum=10, childNum=1, anchorCcp=ccp(0, 0), tag=11})
    goOnBtnItem:setAnchorPoint(ccp(0.5,0.5))
    goOnBtnItem:setPosition(G_SW/2+105, G_SH/2)

    local exitBtnItem = GetButtonItem6("acHdsg_game_btnExit.png",btnHandler)
    exitBtnItem:setPosition(G_SW/2-105, G_getPy(goOnBtnItem))
    btnMenu:addChild(exitBtnItem)
    exitBtnItem:setTag(12)
end

function acHdsgGameDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    self:refreshFishTipsBubble()
    self:hideNoUseFish()
end

function acHdsgGameDialog:fastTick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.pauseFastTick == true then
        do return end
    end

    -- 优先级 高
    self:refreshMapPos()
    self:checkCollision()
    if self.gameState == 2 then -- 下沉中，判断深度，鱼线不够就开始回拉
        if self:checkHookCanWork(1) == false then
            self:startBackHandler()
        end
    elseif self.gameState == 3 then -- 回拉中，判断挂鱼数量，满了就开始快速回拉
        if self:checkHookCanWork(2) == false then
            self:startBackSprintHandler()
        end
    end
    self:checkGameEnd()

    -- 优先级 中
    self:checkFishGoToHook()
    -- self:refreshHookLedLight()

    -- 优先级 低
    self:refreshGearInfo()
    self:refreshDark()
end

function acHdsgGameDialog:setSpeed(speed, flag)
    if flag == true then -- 缓慢变速
        if G_isNull(self.mainLayer) == false then

            self.mainLayer:stopAllActions()

            local needTime = acHdsgVoApi:getCfg("needTime") -- 变速过程所需总时长
            local times = acHdsgVoApi:getCfg("times") -- 分几次变速
            local per = (speed - self.mapSpeed) / times -- 每次变速值
            local seqArr = {}
            for i=1, times, 1 do
                local acDelay = CCDelayTime:create(needTime / times)
                local acFunc = CCCallFunc:create(function()
                    self.mapSpeed = self.mapSpeed + per
                end)
                table.insert(seqArr, acDelay)
                table.insert(seqArr, acFunc)
            end
            local seq = G_getActionSequence(seqArr)
            self.mainLayer:runAction(seq)
        end
    else
        if G_isNull(self.mainLayer) == false then
            self.mainLayer:stopAllActions()
        end
        self.mapSpeed = speed
    end
end

function acHdsgGameDialog:refreshMapPos()

    if self.mapPosFlag == true then
        do return end
    end

    self.mapPosFlag = true

    for i=1, self.mapNum, 1 do
        local mapSp = tolua.cast(self.mapLayer:getChildByTag(1000 + i), "CCSprite")
        if mapSp then
            if self.gameState >= 3 then -- 回收中
                if G_getPy(mapSp) < 0 then
                    local lastIdx = (i + 1) > self.mapNum and 1 or i + 1
                    local lastMapSp = tolua.cast(self.mapLayer:getChildByTag(1000 + lastIdx), "CCSprite")
                    if lastMapSp then
                        mapSp:setPosition(0, G_getPy(lastMapSp) + G_getH(lastMapSp) - 1)
                    end
                end
            else
                -- 下沉中，如果在可视范围外，则移动到最下方
                if G_getPy(mapSp) > (G_SH + G_getH(mapSp)) then
                    local lastIdx = (i - 1) < 1 and self.mapNum or i - 1
                    local lastMapSp = tolua.cast(self.mapLayer:getChildByTag(1000 + lastIdx), "CCSprite")
                    if lastMapSp then
                        if self.deleteBubbleEffNum < self.mapNum then
                            self.deleteBubbleEffNum = self.deleteBubbleEffNum + 1
                            for i = 1, 9, 1 do
                                local effSp1 = tolua.cast(mapSp:getChildByTag(100 + i), "CCSprite")
                                if effSp1 then
                                    effSp1:removeFromParentAndCleanup(true)
                                end
                                local effSp2 = tolua.cast(mapSp:getChildByTag(200 + i), "CCSprite")
                                if effSp2 then
                                    effSp2:removeFromParentAndCleanup(true)
                                end
                            end
                        end
                        mapSp:setPosition(0, G_getPy(lastMapSp) - G_getH(lastMapSp))
                    end
                end
            end
            mapSp:setPosition(0, G_getPy(mapSp) + self.mapSpeed)
        end
    end

    self.curDeep = self.curDeep + self.mapSpeed

    if G_isNull(self.gameNode) == false then
        self.gameNode:setPosition(0, G_getPy(self.gameNode) + self.mapSpeed)
    end

    if self.gearCurTb then
        local m = self:getMetre()
        if m < 0 then
            m = 0
        end
        self.gearCurTb[1] = m
        if self.gameState == 1 and self.gearLimitTb and self.gearLimitTb[3] then
            -- 检查是否需要变速
            self:HookChangeSpeedCheck()
            if m >= self.gearLimitTb[3] then
                self.gearCurTb[3] = self.gearLimitTb[3]
            else
                self.gearCurTb[3] = m
            end
        end
    end

    self.mapPosFlag = false
end

function acHdsgGameDialog:HookChangeSpeedCheck()

    if self.hookChangeSpeedRange == nil then
        do return end
    end 

    if self.gameState ~= 1 then
        do return end
    end

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    local times = acHdsgVoApi:getCfg("times")
    if self.hookChangeSpeedRange[3] and self.hookChangeSpeedRange[3] < times then
        local metre = self:getMetre()
        if metre >= self.hookChangeSpeedRange[1][self.hookChangeSpeedRange[3] + 1] then
            self.hookChangeSpeedRange[3] = self.hookChangeSpeedRange[3] + 1
            self:setSpeed(self.hookChangeSpeedRange[2][self.hookChangeSpeedRange[3]])
        end
    elseif self.hookChangeSpeedRange[3] == times then
        self.hookChangeSpeedRange = nil
        self:stopHookSprintHandler()
    end
end

function acHdsgGameDialog:getMetre()
    return math.floor(self.curDeep / self.metreLen)
end

-- 随深度变化 增加遮黑层
function acHdsgGameDialog:refreshDark()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if self.hookLedLightDeepMetre > 0 then -- 有灯，不变黑
        do return end
    end

    local function changeDarkHandler(targetOpacity)
        if G_isNull(self.darkNode) == true then
            self.darkNode = CCLayer:create()
            self.darkNode:setAnchorPoint(ccp(0, 0))
            self.darkNode:setPosition(0, 0)
            self.dialogLayer:addChild(self.darkNode, 99)

            local bgSp = G_addScale9Sp(self.darkNode, ccp(0, 0), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=1, tag=777, opacity=0})
        end

        local bgSp = tolua.cast(self.darkNode:getChildByTag(777), "CCScale9Sprite")
        if bgSp then
            bgSp:stopAllActions()
            bgSp:runAction(CCFadeTo:create(2, targetOpacity))
        end
    end

    local changeMetre = acHdsgVoApi:getCfg("fov")
    if (self.gameState == 1 or self.gameState == 2) and self:getMetre() >= changeMetre then -- 下沉到变黑深度
        if self.darkOpacity == nil then
            self.darkOpacity = 150
            changeDarkHandler(150)
        end
    elseif self.gameState >= 3 and self:getMetre() < changeMetre then -- 回收到变黑深度
        if self.darkOpacity ~= nil then
            self.darkOpacity = nil
            changeDarkHandler(0)
        end
    end
end

function acHdsgGameDialog:getFishWithDeepMetre(minDeep, maxDeep)
    if self.fishDeepTb and next(self.fishDeepTb) ~= nil then
        local bRet = nil
        local diff = minDeep > maxDeep and -1 or 1
        for i = minDeep, maxDeep, diff do
            if self.fishDeepTb[tostring(i)] ~= nil then
                if bRet == nil then
                    bRet = {}
                end
                table.insert(bRet, tostring(i))
            end
        end
        return bRet
    end
end

function acHdsgGameDialog:checkHookProtect()
    if self.hookProtectUseNum < self.hookProtectLimitNum then
        self.hookProtectUseNum = self.hookProtectUseNum + 1
        return true
    end
    return false
end

-- 判断碰撞，是否有鱼撞钩
function acHdsgGameDialog:checkCollision()

    -- 下沉或回收中才判断碰撞，钓鱼
    if self.gameState ~= 2 and self.gameState ~= 3 then
        do return end
    end

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.gameNode) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    -- 鱼钩的深度
    local curDeepMetre = math.floor((self.curDeep + (G_SH - G_getPy(self.hookSp))) / self.metreLen)
    local minDeepMetre = curDeepMetre -- 检测起始深度
    local maxDeepMetre = 0 -- 检测终止深度
    if self.gameState == 2 then -- 下沉 往下检测
        maxDeepMetre = curDeepMetre + 1
    elseif self.gameState == 3 then -- 回收 往上检测
        maxDeepMetre = curDeepMetre - 1
    end
    -- print("检车深度 ========== ", curDeepMetre, maxDeepMetre)
    -- 取出这俩深度的所有鱼跟鱼钩检测碰撞
    local fishTb = self:getFishWithDeepMetre(curDeepMetre, maxDeepMetre)
    if fishTb and next(fishTb) ~= nil then -- 钩子附近有鱼

        local hookPos = ccp(G_getPx(self.hookSp), G_getPy(self.hookSp))
        local hookPosGL = self.dialogLayer:convertToWorldSpace(hookPos)
        local hookSize = CCSizeMake(54,34)
        local hookRect = CCRectMake(hookPosGL.x-hookSize.width/2, hookPosGL.y, hookSize.width, hookSize.height)

        -- print("hookPosGL == ", hookPosGL.x, hookPosGL.y, hookRect.x, hookRect.y, hookRect.width, hookRect.height)

        if self.fishDeepTb and next(self.fishDeepTb) ~= nil then
            for k, metreStr in pairs(fishTb) do
                local fishData = self.fishDeepTb[tostring(metreStr)]
                if fishData then
                    local fishKey = fishData[1]
                    local fishSp = fishData[2]
                    if G_isNull(fishSp) == false then
                        local fishPos = ccp(G_getPx(fishSp), G_getPy(fishSp))
                        local fishPosGL = self.gameNode:convertToWorldSpace(fishPos)
                        local fishCfg = acHdsgVoApi:getFishCfg(fishKey)
                        local fishSize = CCSizeMake(fishCfg.b[1], fishCfg.b[2])
                        local fishRect = CCRectMake(fishPosGL.x-fishSize.width/2, fishPosGL.y-fishSize.height/2, fishSize.width, fishSize.height)

                        -- print("fishPos == ", fishKey, fishPosGL.x, fishPosGL.y, fishRect.x, fishRect.y, fishRect.width, fishRect.height)
                        -- print("fishCfg == ", fishCfg.l[1], fishCfg.l[2], fishCfg.b[1], fishCfg.b[2])

                        -- 此垂钓物没有碰撞检测cd时间，或者cd时间到了
                        if self.fishCdTb[tostring(metreStr)] == nil or (base.serverTime - self.fishCdTb[tostring(metreStr)]) > self.fishCdTime then
                            -- 碰撞，判断是否钓到此鱼
                            if Math_checkIntersectsRect(hookRect, fishRect) == true then
                                -- 钓鱼处理
                                local function getFishHandler()
                                    -- 记录钓到的鱼key
                                    table.insert(self.fishBoxTb, fishKey)
                                    fishSp:removeFromParentAndCleanup(true)
                                    fishSp = nil

                                    local newFishSp = G_addSp(self.hookSp, ccp(G_getW(self.hookSp)/2, 0), acHdsgVoApi:getFishPhotoStr(fishKey, nil, true), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                                    newFishSp:setAnchorPoint(ccp(fishCfg.g[1]/G_getW(newFishSp), fishCfg.g[2]/G_getH(newFishSp)))
                                    newFishSp:setRotation(fishCfg.c)

                                    if self.gearCurTb and self.gearCurTb[2] then
                                        self.gearCurTb[2] = #self.fishBoxTb
                                        if self.gearLimitTb and self.gearLimitTb[2] and self.gearCurTb[2] >= self.gearLimitTb[2] then
                                            self.gearCurTb[2] = self.gearLimitTb[2]
                                        end
                                    end
                                end
                                if self.gameState == 2 then -- 下沉中，需要判断保护次数
                                    if self:checkHookProtect() == true then -- 保护次数减1，不钓鱼
                                        self.fishCdTb[tostring(metreStr)] = base.serverTime
                                        self:showHookProtectAction()
                                    else
                                        -- 没保护次数，钓鱼，并且开始回收
                                        getFishHandler()
                                        self:startBackHandler()
                                    end
                                elseif self.gameState == 3 then -- 回收中，需要判断鱼钩最大挂鱼数量
                                    if self:checkHookCanWork(2) == true then -- 鱼钩还可以挂鱼
                                        getFishHandler()
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- 检查鱼是否在鱼钩附近，如果是，鱼需要游向鱼钩
function acHdsgGameDialog:checkFishGoToHook()

    -- 只有下沉和回收状态下，鱼才需要游向鱼钩
    if self.gameState ~= 2 and self.gameState ~= 3 then
        do return end
    end
    
    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    -- 鱼钩的深度
    local hookMetre = math.floor((self.curDeep + (G_SH - G_getPy(self.hookSp))) / self.metreLen)
    -- -- 下沉时往下找，回收时往上找
    -- local maxMetre = self.gameState == 2 and (hookMetre + 1) or (hookMetre - 1)
    -- local forDiff = self.gameState == 2 and 1 or -1

    local fishTb = {}
    local fishInfo = self.fishDeepTb[tostring(hookMetre)]
    if fishInfo then
        local fishKey = fishInfo[1]
        local fishSp = fishInfo[2]
        local fishCfg = acHdsgVoApi:getFishCfg(fishKey)
        if fishCfg and fishCfg.mt and fishCfg.i and G_isNull(fishSp) == false then
            self:showFishFastMove(tostring(hookMetre))
            fishTb[tostring(hookMetre)] = 1
        end
    end

    if self.fishFastMoveTb ~= nil then
        for metre, v in pairs(self.fishFastMoveTb) do
            if v == 1 then
                if fishTb and fishTb[tostring(metre)] == 1 then
                else
                    if self.fishDeepTb then
                        local fishInfo = self.fishDeepTb[tostring(metre)]
                        if fishInfo ~= nil then
                            local fishKey = fishInfo[1]
                            local fishSp = fishInfo[2]
                            if G_isNull(fishSp) == false then
                                self.fishFastMoveTb[tostring(metre)] = nil
                                fishSp:stopAllActions()
                                self:fishStartMove(fishSp, fishKey)
                            end
                        end
                    end
                end
            end
        end
    end
end

function acHdsgGameDialog:showFishFastMove(fishMetre)

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    if self.fishDeepTb == nil then
        do return end
    end

    local fishInfo = self.fishDeepTb[tostring(fishMetre)]
    if fishInfo == nil then
        do return end
    end

    local fishKey = fishInfo[1]
    local fishSp = fishInfo[2]

    if G_isNull(fishSp) == true then
        do return end
    end

    local cfg = acHdsgVoApi:getFishCfg(fishKey)
    if cfg.mt and cfg.i then

        if self.fishFastMoveTb == nil then
            self.fishFastMoveTb = {}
        end

        if self.fishFastMoveTb[tostring(fishMetre)] == 1 then
            do return end
        end

        self.fishFastMoveTb[tostring(fishMetre)] = 1

        local fishPosX = G_getPx(fishSp)
        local fishPosY = G_getPy(fishSp)
        local hookPosX = G_getPx(self.hookSp)

        -- 脸朝向 2=左 1=右
        local directType = fishPosX > hookPosX and 2 or 1
        fishSp:setScaleX(math.pow(-1, directType))

        fishSp:stopAllActions()

        local speed = cfg.mt * cfg.i
        local acTime = math.abs(hookPosX - fishPosX) / speed
        local acMove = CCMoveTo:create(acTime, ccp(hookPosX, fishPosY))
        local function acHandler()
            if G_isNull(fishSp) == false then
                fishSp:stopAllActions()
                self:fishStartMove(fishSp, fishKey)
            end
        end
        local acFunc = CCCallFunc:create(acHandler)
        local acSeq = G_getActionSequence({acMove, acFunc})
        fishSp:runAction(acSeq)
    end
end

-- function acHdsgGameDialog:refreshHookLedLight()

--     if self.hookLedLightDeepMetre <= 0 then
--         do return end
--     end

--     if G_isNull(self.dialogLayer) == true then
--         do return end
--     end

--     if G_isNull(self.hookSp) == true then
--         do return end
--     end

--     -- 灯失效了移除灯光，恢复黑暗
--     if self:checkLedLightValid() == false then
--         local ledSp = tolua.cast(self.hookSp:getChildByTag(555), "CCSprite")
--         if ledSp then
--             ledSp:removeFromParentAndCleanup(true)
--             ledSp = nil
--         end
--     end
-- end

-- 检查鱼钩是否还可以工作 idx: 1=检查深度 2=检查挂鱼数量
function acHdsgGameDialog:checkHookCanWork(idx)

    -- 下沉中，检车深度
    if idx == 1 and self.gameState ~= 2 then
        do return end
    end

    -- 回收中，检查挂鱼数量
    if idx == 2 and self.gameState ~= 3 then
        do return end
    end

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    if self.gearCurTb and self.gearLimitTb then
        if self.gearCurTb[idx] and self.gearLimitTb[idx] and self.gearCurTb[idx] >= self.gearLimitTb[idx] then
            return false
        end
    end

    return true
end

function acHdsgGameDialog:startBackHandler()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    self:pauseGame(true)

    self.curDeepMetreMax = self:getMetre()

    self.gameState = 3
    self:setSpeed(0 - self.mapSpeed)

    if G_isNull(self.hookSp) == false then
        local acMove = CCMoveTo:create(0.5, ccp(G_getPx(self.hookSp), 300))
        local acFunc = CCCallFunc:create(function()
            self:playGame()
        end)
        local acSeq = G_getActionSequence({acMove, acFunc})
        self.hookSp:runAction(acSeq)

        self:removeHookProtectSp()
    end

    self.fishCdTb = {}
end

-- 开始加速回收
function acHdsgGameDialog:startBackSprintHandler()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    self.gameState = 4
    self.mapSpeed = acHdsgVoApi:getCfg("hSpd") -- 恢复初始速度
    local speed = (0 - self.mapSpeed) * self.gearLimitTb2[1]
    self:setSpeed(speed)

    if G_isNull(self.hookSp) == false then
        self.hookSp:runAction(CCMoveTo:create(0.3, ccp(G_getPx(self.hookSp), G_SH/2)))
    end
end

function acHdsgGameDialog:checkGameEnd()
    
    if self.gameState ~= 3 and self.gameState ~= 4 then
        do return end
    end

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    if self.curDeep < 1 then

        -- print("游戏结束")

        self:pauseGame(true)

        local function toEndHandler()
            self:showGameResult()
        end

        if G_isNull(self.hookSp) == false then
            local acMove = CCMoveTo:create(0.5, ccp(G_SW/2, G_SH+20))
            local acFunc = CCCallFunc:create(function()
                self.hookSp:removeFromParentAndCleanup(true)
                self.hookSp = nil
                toEndHandler()
            end)
            local seq = CCSequence:createWithTwoActions(acMove, acFunc)
            self.hookSp:runAction(seq)
        else
            toEndHandler()
        end
    end
end

function acHdsgGameDialog:showGameResult()
    local record = {hd=acHdsgVoApi:getHistoryDeep()} -- 记录数据，需要长期保留
    local tempData = {} -- 临时数据，领奖后清除

    -- 此次钓到的鱼
    tempData.f = {}
    for k, v in pairs(self.fishBoxTb) do
        if tempData.f[v] == nil then
            tempData.f[v] = 1
        else
            tempData.f[v] = tempData.f[v] + 1
        end
    end

    -- 此次达到最大深度
    tempData.cd = self.curDeepMetreMax 

    -- 是否是新纪录
    if record.hd < self.curDeepMetreMax then
        tempData.new = 1
        record.hd =  self.curDeepMetreMax 
    end

    -- 金鱼银鱼buff
    tempData.b = {}
    local buffKeyCfg = acHdsgVoApi:getCfg("bpProp")
    local buffValueCfg = acHdsgVoApi:getCfg("bpMul")
    for k, v in pairs(buffKeyCfg) do
        if acHdsgVoApi:getPropNum(v) > 0 then
            tempData.b.t = k
            if tempData.b.v == nil then
                tempData.b.v = buffValueCfg[k]
            else
                tempData.b.v = tempData.b.v + buffValueCfg[k]
            end
        end
    end

    -- 几倍奖励
    tempData.m = acHdsgVoApi:getGameTimes()

    -- 首次钓到的鱼
    tempData.ff = acHdsgVoApi:getFirstFishList(tempData.f)

    local function rewardCallBack()
        eventDispatcher:dispatchEvent("acHdsg.mainTab1.refresh")
        self:close()
    end
    acHdsgVoApi:showResultSD(self.layerNum+1, self, record, tempData, rewardCallBack)
end

function acHdsgGameDialog:hideNoUseFish()

    if self.gameState < 3 then
        do return end
    end

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    local metre = math.ceil((self.curDeep + G_SH) / self.metreLen) + 1
    if self.fishDeepTb then
        for k, v in pairs(self.fishDeepTb) do
            if tonumber(k) > metre then
                if G_isNull(v[2]) == false then
                    v[2]:removeFromParentAndCleanup(true)
                end
            end
        end
    end
end

-- 刷新垂钓物提示气泡
function acHdsgGameDialog:refreshFishTipsBubble()

    if self.gameState and self.gameState > 3 then
        if self.fishTipsSpTb ~= nil and next(self.fishTipsSpTb) ~= nil then
            for k, v in pairs(self.fishTipsSpTb) do
                if G_isNull(v) == false then
                    v:removeFromParentAndCleanup(true)
                end
            end
            self.fishTipsSpTb = nil
        end
        do return end
    end
    
    if self.gameState ~= 3 then
        do return end
    end

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if self.fishTipsStarLv == nil then
        do return end
    end

    local metre = self:getMetre()

    if self.fishNeedTipsTb == nil then
        self.fishNeedTipsTb = {}
        for k, v in pairs(self.fishDeepTb) do
            local fishKey = v[1]
            local fishSp = v[2]
            if G_isNull(fishSp) == false then
                local cfg = acHdsgVoApi:getFishCfg(fishKey)
                local deep = tonumber(k) or cfg.m
                if cfg.s >= self.fishTipsStarLv and deep < metre then
                    if self.fishNeedTipsTb[fishKey] == nil then
                        self.fishNeedTipsTb[fishKey] = {}
                    end
                    table.insert(self.fishNeedTipsTb[fishKey], k)
                end
            end
        end

        local function sortHandler(a, b)
            if a and b then
                return a >= b
            end
            return false
        end

        for k, v in pairs(self.fishNeedTipsTb) do
            table.sort(v, sortHandler)
        end
    end

    if self.fishTipsSpTb == nil then
        self.fishTipsSpTb = {}
    end

    for fishKey, tb in pairs(self.fishNeedTipsTb) do
        for k, v in pairs(tb) do
            if tonumber(v) < metre and self.fishDeepTb[v] then
                if self.fishTipsSpTb[v] == nil then

                    local tipsSp = G_addSp(self.mainLayer, ccp(10, G_SH), "acHdsg_game_bubble.png", {noTouch=true, anchorCcp=ccp(1, 1), childNum=1})

                    G_addWrapLb(tipsSp, ccp(35, 35), metre-v, G_getLS(24,20), 60, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,tag=37,fColor=ccc3(255,255,142)})

                    if G_isNull(self.fishDeepTb[v][2]) == false then
                        tipsSp:setPositionX(G_getPx(self.fishDeepTb[v][2]))
                    end
                    
                    self.fishTipsSpTb[v] = tipsSp
                else
                    local tipsSp = self.fishTipsSpTb[v]
                    if G_isNull(tipsSp) == false then
                        if G_isNull(self.fishDeepTb[v][2]) == false then
                            tipsSp:setPositionX(G_getPx(self.fishDeepTb[v][2]))
                        end
                        local lb = tolua.cast(tipsSp:getChildByTag(37), "CCLabelTTF")
                        if lb then
                            lb:setString(metre-v)
                        end
                    end
                end
                do break end
            else
                if G_isNull(self.fishTipsSpTb[v]) == false then
                    self.fishTipsSpTb[v]:removeFromParentAndCleanup(true)
                    self.fishTipsSpTb[v] = nil
                end
            end
        end
    end
end

-- 显示保护次数减少动画
function acHdsgGameDialog:showHookProtectAction()

    if self.gameState ~= 2 and self.gameState ~= 3 then
        do return end
    end
    
    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    for i=1, self.mapNum, 1 do
        local mapSp = tolua.cast(self.mapLayer:getChildByTag(1000 + i), "CCSprite")
        if mapSp then
            local wditeSp = tolua.cast(mapSp:getChildByTag(333), "CCSprite")
            if wditeSp then
                wditeSp:setVisible(true)
                wditeSp:setOpacity(0)
                local acFade1 = CCFadeTo:create(0.1, 255*0.5)
                local acFade2 = CCFadeTo:create(0.2, 0)
                local acFunc = CCCallFunc:create(function()
                    if G_isNull(wditeSp) == false then
                        wditeSp:setVisible(false)
                    end
                end)
                local acSeq = G_getActionSequence({acFade1, acFade2, acFunc})
                wditeSp:runAction(acSeq)
            end
        end
    end

    local protectSp = tolua.cast(self.hookSp:getChildByTag(444), "CCSprite")
    if protectSp then
        local acFade1 = CCFadeTo:create(0.2, 0)
        local acFade2 = CCFadeTo:create(0.2, 255)
        local acFunc = CCCallFunc:create(function()
            if G_isNull(protectSp) == false then
                -- 没次数了
                if self.hookProtectUseNum >= self.hookProtectLimitNum then
                    protectSp:removeFromParentAndCleanup(true)
                    protectSp = nil
                end
            end
        end)
        local acSeq = G_getActionSequence({acFade1, acFade2, acFunc})
        protectSp:runAction(acSeq)
    end
end

function acHdsgGameDialog:removeHookProtectSp()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.hookSp) == true then
        do return end
    end

    local protectSp = tolua.cast(self.hookSp:getChildByTag(444), "CCSprite")
    if protectSp then
        local acFade1 = CCFadeTo:create(0.3, 0)
        local acFunc = CCCallFunc:create(function()
            if G_isNull(protectSp) == false then
                protectSp:removeFromParentAndCleanup(true)
                protectSp = nil
            end
        end)
        local acSeq = G_getActionSequence({acFade1, acFunc})
        protectSp:runAction(acSeq)
    end
end

function acHdsgGameDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function acHdsgGameDialog:dispose()
    G_displayAllCommonDialog()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    if G_isNull(self.mainLayer) == false then
        self.mainLayer:removeFromParentAndCleanup(true)
        self.mainLayer=nil
    end

    if self.loadEffFishKey then
        for k, v in pairs(self.loadEffFishKey) do
            G_rp("public/acHdsg/acHdsgFishEffImage_"..k)
        end
    end

    self = nil

    G_rj("public/acHdsg/acHdsg_bkg3.jpg")
    G_rj("public/acHdsg/acHdsg_map1.jpg")
    G_rj("public/acHdsg/acHdsg_map2.jpg")
    G_rj("public/acHdsg/acHdsg_map3.jpg")
    G_rp("public/acHdsg/acHdsgGameImage1")
    G_rp("public/acHdsg/acHdsgGameEffImage1")
    G_rp("public/acHdsg/acHdsgFishPicImage1")

    base.pauseSync = false
end