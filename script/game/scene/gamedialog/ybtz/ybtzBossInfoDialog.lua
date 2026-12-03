-- 佣兵挑战 地图上boss信息
ybtzBossInfoDialog=commonDialog:new()

function ybtzBossInfoDialog:new(island, bData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.thisW = 460
    nc.thisH = 490

    nc.island = island
    nc.bData = bData


    G_ap("public/ybtz/ybtzImages")

	return nc
end

function ybtzBossInfoDialog:dispose()
    G_rp("public/ybtz/ybtzImages")
    G_rj("public/ybtz/ybtz_bossInfoBg1.png")
    
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function ybtzBossInfoDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    -- 界面关闭
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local function nilFunc()
    end

    self.bgLayer:setOpacity(0)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), close);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    self.bgLayer:addChild(touchDialogBg)

    -- boss 难度
    self.bGrade = math.max(1, self.island.infoStation.id)
    self.bossAid = self.island.infoStation.aid or 0 -- boss所属的军团id


    -- 背景图
    self.bgSp = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_bossInfoBg1.png", ccp(G_SW*0.5, G_SH*0.5+85), {anchorCcp=ccp(0.5, 0.5), childNum=0})

    self:initContent()
end

function ybtzBossInfoDialog:initContent()
    local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()

    local bCfg = ybtzVoApi:getBCfg(self.bGrade) -- boss配置
    local bInfo = ybtzVoApi:getBossInfo()
    self.bPos = bInfo.mapPosTb

    self.expireTime = bInfo.dis or 0

    local bStatus = ybtzVoApi:getBossState(self.bGrade)

    local bgW = G_getW(self.bgSp)
    local bgH = G_getH(self.bgSp)

    -- boss名字
    local bName = ybtzVoApi:getBossName(self.bGrade)
    local titlePos = ccp(G_getW(self.bgSp)/2, 210)
    local titleLb = G_addLb(self.bgSp, titlePos, bName,G_getLS(40,30),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(255, 238, 227), childNum=2})
    local titleLb1 = G_addLb(self.bgSp, ccp(titlePos.x+2, titlePos.y-2), bName,G_getLS(40,30),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(69, 20, 21), childNum=1})
    titleLb:setRotationX(15)
    titleLb1:setRotationX(15)

    -- 难度星级
    local starY = 152
    local dif = bCfg.bdifficulty
    local beginX = (G_getW(self.bgSp) - 40*dif + 3)/2
    for i = 1, dif, 1 do
        G_addSp(self.bgSp, ccp(beginX + (i-1)*40, starY), "ybtz_star.png",{anchorCcp=ccp(0, 0.5), childNum=1, noTouch=true, scale=1})
    end

    -- 血量
    local barY = 65
    local maxHp = bCfg.hp
    local leftHp = bInfo.hp or maxHp
    local leftHp = math.min(maxHp, bInfo.hp)
    local per = tonumber(string.format("%.4f",leftHp/maxHp))*100
    AddProgramTimer(self.bgSp,ccp(bgW/2, barY),112,12,"","ybtz_proBg.png","ybtz_pro.png",131,1,1,nil,18)
    local bloodBar = self.bgSp:getChildByTag(112)
    bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
    bloodBar:setPercentage(per)

    local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
    progressLb:setString(getlocal("ac_ghost_lb3", {per}))
    progressLb:setPositionY(G_getH(bloodBar)/2)

    -- 逃跑时间
    if bStatus == 2 then
        local escapeTS = bInfo.dis or 0
        self.leftTimeLb = G_addWrapLb(self.bgSp, ccp(bgW/2, barY-31), "", G_getLS(20, 16), G_SW-20, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2})
        local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
        local lbStr = getlocal("ybtz_lb_escape1",{timeStr})
        if leftHp <= 0 then
            lbStr = getlocal("ybtz_lb_escape2",{timeStr})
        end
        self.leftTimeLb:setString(lbStr)
    end

    -- 大地图坐标
    if bInfo.mapPosTb and bInfo.mapPosTb[1] then
        local mapPos = bInfo.mapPosTb[1]
        G_addLb(self.bgSp, ccp(bgW/2, starY-42), getlocal("search_base_report_desc_4", {mapPos[1], mapPos[2]}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=G_ColorGreenNew})
    end
    
    -- 体力值
    local iconSize = 40
    local energyProp = ybtzVoApi:getEnergyPInfo()
    local energyIcon = G_addItem(self.bgSp,self.layerNum,ccp(450, -25),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.energyLb = G_addLb(self.bgSp, ccp(energyIcon:getPositionX()+iconSize, energyIcon:getPositionY()), getlocal("ac_redbagback_lb3", {energyNum, maxEnergyNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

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

        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        if energyNum >= maxEnergyNum then
            G_showTipsDialog(getlocal("ybtz_tips_energyMax"))
            do return end
        end

        local gemCost = ybtzVoApi:getBuyEnergyCost()
        local function reqCallback()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:tick() -- 刷新兵力值展示

                self:refreshBtn()
            end
        end
        local function onConfirm()
            ybtzVoApi:buyEnergy(reqCallback, gemCost)
        end
        local tipStr = getlocal("ybtz_tips_energyBuy", {gemCost, ybtzVoApi:getCfg("buy")})
        G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
    end
    local addBtn = G_addBtn(self.bgSp, self.layerNum, ccp(self.energyLb:getPositionX()+G_getW(self.energyLb)+10, self.energyLb:getPositionY()), "", "newUI_plus1.png", "newUI_plus1.png", addFunc, {anchorCcp=ccp(0, 0.5), scale=0.5, touchNum=4, tag=11})
    -- 下点兵力值恢复时间
    local energyTimeStr = ""
    if energyNum < maxEnergyNum then
        energyTimeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
    end
    self.energyTimeLb = G_addWrapLb(self.bgSp, ccp(self.energyLb:getPositionX()+G_getW(self.energyLb)/2, self.energyLb:getPositionY()-G_getH(self.energyLb)/2-5), energyTimeStr, G_getLS(20, 16), 200, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2,fColor=ccc3(227, 139, 105)})

    -- 怪物归属
    local selfAlliance=allianceVoApi:getSelfAlliance()-- 自己的军团

    local canOperate = (selfAlliance ~= nil and G_checkIsSameString(selfAlliance.aid, self.bossAid))

    if canOperate == false then
        G_addWrapLb(self.bgSp, ccp(bgW/2, -65), getlocal("ybtz_lb_noOperate"), G_getLS(20, 16), bgW-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2,fColor=G_ColorRed})
        do return end
    end

    self:refreshBtn()
end

function ybtzBossInfoDialog:hideMainUI()
end

function ybtzBossInfoDialog:refreshBtn()
    if self.btnNode and G_isNull(self.btnNode) == false then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = nil
    end

    self.btnNode = CCNode:create()
    self.btnNode:setAnchorPoint(ccp(0.5, 1))
    self.btnNode:setPosition(ccp(G_getW(self.bgSp)/2, 0))
    self.btnNode:setContentSize(CCSizeMake(G_SW, 240))
    self.bgSp:addChild(self.btnNode)
    
    local mUid = self.island.ownerUid
    local selfUid = playerVoApi:getUid()
    local isSelfMonster = G_checkIsSameString(selfUid, mUid)

    local btnY = 130
    local lbY = -15
    local iconSize = 40

    -- 进攻按钮
    local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
    local energyProp = ybtzVoApi:getEnergyPInfo()

    -- 进攻按钮
    local function showAttack()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 领奖期
        if ybtzVoApi:isRewardTime(true) == true then
            do return end
        end

        local needNum = ybtzVoApi:getCfg("bstr")
        local tempEnergy = ybtzVoApi:getEnergy()
        -- 体力值不够
        if tempEnergy < needNum then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {energyProp.name}))
            do return end
        end

        require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
        local td = tankAttackDialog:new(self.island.type, self.island, 4, nil, nil, {reqCmd="troop.attack.ybtz"})
        local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
        sceneGame:addChild(dialog, 4)
        self:close()
    end
    local btnAtk = G_addBtn(self.btnNode, self.layerNum, ccp(G_getW(self.bgSp)/2, btnY), "", "ybtz_btnAttack.png","ybtz_btnAttack.png", showAttack, {anchorCcp=ccp(0.5,0.5)})
    btnAtk:setEnabled(base.serverTime<self.expireTime)
    self.btnAtk = btnAtk
    local lbAtk = G_addLb(btnAtk, ccp(G_getW(btnAtk)/2, lbY), getlocal("RankScene_attack"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(255, 255, 255)})

    -- 消耗
    local nodeW = 0
    local costNode = CCNode:create()
    costNode:setAnchorPoint(ccp(0.5,0.5))
    btnAtk:addChild(costNode, 3)

    local pCost = ybtzVoApi:getCfg("bstr")

    local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(energyNum), pCost})
    -- 代币图标
    local itemIcon = G_addItem(costNode,self.layerNum,ccp(nodeW, 0),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=1,touchNum=3})

    nodeW = nodeW + iconSize
    -- 代币拥有数量
    local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, tag=100})
    nodeW = nodeW + G_getW(ownNumLb)
    costNode:setContentSize(CCSizeMake(nodeW,1))
    costNode:setPosition(ccp(55, -53))
    if energyNum < pCost then
        ownNumLb:setColor(G_ColorRed)
    end

    self.attItemNode = costNode
end

function ybtzBossInfoDialog:tick()
    if ybtzVoApi:isOpen()==false then
        self:close()
        do return end
    end
    if self.energyTimeLb then
        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        self.energyLb:setString(getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}))
        if energyNum <= 0 then
            self.energyLb:setColor(G_ColorRed)
        elseif energyNum >= maxEnergyNum then
            self.energyLb:setColor(G_ColorGreenNew)
        end
        -- 下点兵力值恢复时间
        local timeStr = " "
        if energyNum < maxEnergyNum then
            timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
        end

        self.energyTimeLb:setString(timeStr)
    end

    if self.attItemNode and G_isNull(self.attItemNode:getChildByTag(100)) == false then
        local costLb = tolua.cast(self.attItemNode:getChildByTag(100), "CCLabelTTF")

        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        local pCost = ybtzVoApi:getCfg("bstr")

        local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(energyNum), pCost})
        costLb:setString(ownStr)

        costLb:setColor(pCost > energyNum and G_ColorRed or G_ColorWhite)
    end

    if self.leftTimeLb then
        if self.expireTime and self.expireTime > 0 then
            if self.expireTime > base.serverTime then
                local timeStr = GetTimeStrForFleetSlot(self.expireTime - base.serverTime)
                local lbStr = getlocal("ybtz_lb_escape", {timeStr})
                self.leftTimeLb:setString(lbStr)

            else
                self.leftTimeLb:setString("")
                if self.btnAtk then
                    self.btnAtk:setEnabled(false)
                end
                if self.bPos and SizeOfTable(self.bPos) > 0 then
                    for k, v in pairs(self.bPos) do
                        if v[1] and v[2] then
                            worldBaseVoApi:removeBaseVo(v[1], v[2])
                        end
                    end
                    if worldScene.clayer~=nil then
                        worldScene:worldBaseTick()
                    end
                end

                self:close()
            end

        end
    end
end