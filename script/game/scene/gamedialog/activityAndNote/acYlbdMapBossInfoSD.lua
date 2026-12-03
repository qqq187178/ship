-- 银龙部队 地图上boss信息弹板
acYlbdMapBossInfoSD=newSmallDialog:new()

function acYlbdMapBossInfoSD:new(island, mData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.thisW = 460
    nc.thisH = 490

    nc.island = island
    nc.mData = mData

    nc.plistTb = {} -- 涂装资源
    nc.effectPlist = {} -- 涂装特效资源

    nc.pageIdx = 1

    G_ap("public/infoStation")
    G_ap("public/acYlbd/acYlbdImages")

	return nc
end

function acYlbdMapBossInfoSD:disposeOther()
    
    G_rp("public/infoStation")
    G_rp("public/acYlbd/acYlbdImages")

    -- 移除相关涂装的资源
    for k,v in pairs(self.plistTb) do
        spriteController:removePlist(v.plist)
        spriteController:removeTexture(v.png)
    end
    self.plistTb = {}

    for k,v in pairs(self.effectPlist) do
        spriteController:removePlist(v.plist)
        spriteController:removeTexture(v.png)
    end
    self.effectPlist = {}
end

-- 当前血量剩余百分比
function acYlbdMapBossInfoSD:countBloodPer()
    local mCfg = acYlbdVoApi:getAcCfg("")
end

function acYlbdMapBossInfoSD:initContent()
    self.bgLayer:setOpacity(0)

    local bQ=self.mData.q -- 品质
    self.bQ = bQ
    local bLv=self.mData.lv
    local per=self.mData.isDie or 0 -- 血量
    local escapeTS = self.mData.et -- 逃跑时间
    local pos = {self.island.x, self.island.y}
    local energyNum, nextRecoverTime, maxEnergyNum = acYlbdVoApi:getEnergy()

    local bossCfg = acYlbdVoApi:getAcCfg("joinRList")[bQ][4]

    -- 背景
    self.sdBg = LuaCCScale9Sprite:createWithSpriteFrameName("infoStation_pb"..(bQ)..".png", CCRect(460, 50, 1, 1), function()end)
    self.sdBg:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.sdBg:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.sdBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.sdBg, 2)

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    self.closeBtnItem, self.closeBtn = G_addBtn(self.sdBg, self.layerNum, ccp(self.thisW-10, self.thisH-10), "", "newUI_closeBtn.png","newUI_closeBtn.png", close, {anchorCcp=ccp(1, 1)})

    local titleStr = getlocal("ac_ylbd_lb_bossName2", {bLv})
    local titleLb = G_addLb(self.sdBg,ccp(280, self.thisH-23),titleStr,20,{anchorCcp=ccp(0.5, 0.5), childNum=1, boldFlag=true})

    -- boss形象
    self:addBossSp()

    -- 血量进度条
    AddProgramTimer(self.sdBg,ccp(83, self.thisH-175),112,12,"","ac_ylbd_bar1Bg.png","ac_ylbd_bar1.png",131,1.5,1,nil,18)
    local bloodBar = self.sdBg:getChildByTag(112)
    bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
    bloodBar:setPercentage(per*100)

    local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
    progressLb:setString(getlocal("ac_ghost_lb3", {per*100}))
    progressLb:setPositionY(G_getH(bloodBar)/2)

    -- 坐标
    local posLb = G_addLb(self.sdBg, ccp(G_getW(self.sdBg)-10, self.thisH-55), getlocal("search_base_report_desc_4", pos), G_getLS(20, 18), {anchorCcp=ccp(1, 1), childNum=3})
    -- 逃跑时间
    self.leftTimeLb = G_addWrapLb(self.sdBg, ccp(posLb:getPositionX()-10, self.thisH-180), "", G_getLS(20, 16), 185, {anchorCcp=ccp(1, 0),lbType="right",childNum=2})
    if escapeTS > base.serverTime then
        local timeStr = GetTimeStrWithMinUnit(escapeTS - base.serverTime)
        self.leftTimeLb:setString(timeStr)
    end
    -- 奖励
    self:addRewardContent(self.sdBg)

    -- 进攻按钮
    local btnY = 70
    local function showAttack()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local finderAid = self.mData.aid -- 发现者的军团id
        local selfAid = nil
        local selfAlliance = allianceVoApi:getSelfAlliance()
        if selfAlliance and selfAlliance.aid then
            selfAid = selfAlliance.aid
        end
        if selfAid == nil then
            G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
            do return end
        elseif selfAid then
            if G_checkIsSameString(selfAid, finderAid) == false then -- 不是同一个军团的
                G_showTipsDialog(getlocal("ac_ylbd_tips_canNotAttack"))
                do return end
            end
        end

        local canNotGo, getLimit = acYlbdVoApi:checkHasAttackSlotVo(self.island.id)
        if getLimit == true then
            G_showTipsDialog(getlocal("ac_ylbd_tips_slotLimit", {acYlbdVoApi:getAcCfg("attackLimit")}))
            do return end
        elseif canNotGo == true then
            G_showTipsDialog(getlocal("ac_ylbd_tips_slotExist"))
            do return end
        end

        self:close()
        require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
        local td = tankAttackDialog:new(self.island.type, self.island, 4)
        local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
        sceneGame:addChild(dialog, 4)
    end
    self.btnAtk = G_addBtn(self.sdBg, self.layerNum, ccp(self.thisW*0.5, btnY), getlocal("RankScene_attack"), "newUI_btn4.png","newUI_btn4.png", showAttack, {anchorCcp=ccp(0.5,0.5)})
    
    -- 兵力值
    self.energyLb = G_addLb(self.sdBg, ccp(G_getW(self.sdBg)/2, btnY+45), getlocal("ac_ylbd_lb_energy", {energyNum, acYlbdVoApi:getAcCfg("maxEnergy")}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    -- 加号（购买兵力值）
    local function addFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local energyNum, nextRecoverTime, maxEnergyNum = acYlbdVoApi:getEnergy()
        if energyNum >= maxEnergyNum then
            G_showTipsDialog(getlocal("ac_ylbd_tips_energyMax"))
            do return end
        end

        local gemCost = acYlbdVoApi:getBuyEnergyCost()
        local function reqCallback()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:tick() -- 刷新兵力值展示
            end
        end
        local function onConfirm()
            acYlbdVoApi:buyEnergy(reqCallback, gemCost)
        end
        local tipStr = getlocal("ac_ylbd_tips_energyBuy", {gemCost, acYlbdVoApi:getAcCfg("buyEnergy")})
        G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
    end
    local addBtn, addMenu = G_addBtn(self.sdBg, self.layerNum, ccp(self.energyLb:getPositionX()+G_getW(self.energyLb)/2+10, self.energyLb:getPositionY()), "", "newUI_plus1.png", "newUI_plus1.png", addFunc, {anchorCcp=ccp(0, 0.5), scale=0.5, touchNum=4, tag=11})
    self.addMenu = addMenu
    -- 下点兵力值恢复时间
    local timeStr = ""
    if energyNum < maxEnergyNum then
        timeStr = getlocal("ac_ylbd_lb_energyRe", {GetTimeStrWithMinUnit(nextRecoverTime)})
    end
    self.energyTimeLb = G_addWrapLb(self.sdBg, ccp(G_getW(self.sdBg)/2, 25), timeStr, G_getLS(20, 16), G_getW(self.sdBg)-20, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2,fColor=ccc3(227, 139, 105)})

    self.btnAtk:setEnabled(per>0 and escapeTS > base.serverTime and energyNum > 0)
end

function acYlbdMapBossInfoSD:addRewardContent()
    if self.rContentBg then
        self.rContentBg:removeFromParentAndCleanup(true)
        self.rContentBg = nil
    end
    self.rContentBg = CCLayer:create()
    self.rContentBg:setPosition(ccp(0, 130))
    self.rContentBg:setContentSize(CCSizeMake(G_getW(self.sdBg), 150))
    self.sdBg:addChild(self.rContentBg)

    local bgW = G_getW(self.rContentBg)
    local bgH = G_getH(self.rContentBg)

    local mCfgTB = acYlbdVoApi:getAcCfg("joinRList")[self.bQ]
    local mCfg = mCfgTB[self.pageIdx]

    -- 血量标题
    local titleStr = getlocal("ac_ylbd_lb_bloodPer", {mCfg.rate[1]*100, mCfg.rate[2]*100})
    local rTitleBg = G_addScale9Sp(self.rContentBg, ccp(bgW*0.5, bgH), "infoStation_bkg5.png", CCRect(12, 12, 1, 1), CCSizeMake(bgW-10, 35), {anchorCcp=ccp(0.5, 1)} )
    G_addLb(rTitleBg, getCenterPoint(rTitleBg), titleStr, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local reward = FormatItem(mCfg.r,nil,true)
    local rLen = #reward
    local itemWidth = 80
    local midW1 = 8
    local sx = (bgW - itemWidth*rLen - midW1*(rLen-1))/2+itemWidth/2
    local posY = 10 + itemWidth/2
    for k, v in pairs(reward) do
        local posX = sx + (k-1)*(itemWidth + midW1)

        local icon,iconScale = G_getItemIcon(v,itemWidth,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(posX, posY)
        self.rContentBg:addChild(icon, 1)

        if v.type=="p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
        end

        local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(ccp(icon:getPositionX()+itemWidth/2-5, icon:getPositionY()-itemWidth/2+5))
        self.rContentBg:addChild(numLabel, 2)
    end

    -- 左右切换按钮
    local function changePage(a, b, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 左
            self.pageIdx = self.pageIdx - 1
        elseif tag == 2 then -- 右
            self.pageIdx = self.pageIdx + 1
        end
        self:addRewardContent()
    end

    if self.pageIdx > 1 then -- 左
        local arrowL = G_addSp(self.rContentBg, ccp(30, posY), "newUI_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=changePage, tag=1})
        arrowL:setFlipX(true)
    end

    if self.pageIdx < #mCfgTB then -- 右
        G_addSp(self.rContentBg, ccp(bgW-30, posY), "newUI_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=changePage, tag=2})
    end
end

function acYlbdMapBossInfoSD:addBossSp()
    local function bgTouch()
    end
    local shipContainer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), bgTouch)
    shipContainer:setContentSize(CCSizeMake(150, 150))
    shipContainer:setAnchorPoint(ccp(0, 1))
    shipContainer:setPosition(0, self.thisH+20)
    shipContainer:setOpacity(0)
    self.sdBg:addChild(shipContainer, 2)

    local skinShowCfg = acYlbdVoApi:getAcCfg("showBoatSkinMap")
    local shipPosTb = {
        {ccp(84, G_getH(shipContainer)-25)}, 
        {ccp(100, G_getH(shipContainer)-80)},
        {ccp(140, G_getH(shipContainer)-115)}
    }
    for k, skinId in pairs(skinShowCfg) do
        local skinCfg = boatSkinVoApi:getSkinCfg(skinId)

        self.plistTb[skinCfg.shipId] = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
        local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skinId,nil, true)

        local tankSp = CCSprite:createWithSpriteFrameName(skinPic)
        local hideFlag = boatSkinVoApi:checkHideSkin(skinCfg.shipId)
        if hideFlag == nil or hideFlag~=1 then
            self.effectPlist[skinId] = boatSkinVoApi:addSkinEffect(nil,3,tankSp,nil,nil,skinId)
        end

        tankSp:setPosition(shipPosTb[k][1])
        tankSp:setScale(200 / tankSp:getContentSize().width)
        shipContainer:addChild(tankSp)
    end

end

function acYlbdMapBossInfoSD:tick()
    local escapeTS = self.mData.et
    if self.leftTimeLb then
        local timeStr = ""
        if escapeTS > base.serverTime then
            timeStr = GetTimeStrWithMinUnit(escapeTS - base.serverTime)
        end
        self.leftTimeLb:setString(timeStr)
    end
    if self.btnAtk then
        local energyNum = acYlbdVoApi:getEnergy()
        local per = self.mData.isDie
        self.btnAtk:setEnabled(per>0 and escapeTS > base.serverTime and energyNum > 0)
    end

    if self.energyTimeLb then
        local energyNum, nextRecoverTime, maxEnergyNum = acYlbdVoApi:getEnergy()
        self.energyLb:setString(getlocal("ac_ylbd_lb_energy", {energyNum, acYlbdVoApi:getAcCfg("maxEnergy")}))

        -- 下点兵力值恢复时间
        local timeStr = ""
        if energyNum < maxEnergyNum then
            timeStr = getlocal("ac_ylbd_lb_energyRe", {GetTimeStrWithMinUnit(nextRecoverTime)})
        end

        -- if self.addMenu then
        --     self.addMenu:setPositionX(energyNum >= maxEnergyNum and 99999 or (self.energyLb:getPositionX()+G_getW(self.energyLb)/2+10))
        -- end
        self.energyTimeLb:setString(timeStr)
    end    
end