-- 佣兵挑战 个人挑战页签
ybtzChallengeTab1=commonDialog:new()

function ybtzChallengeTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self


    return nc
end

function ybtzChallengeTab1:dispose()
    G_rj("public/acJyxz/ac_jyxz_tab1Bg.jpg")


    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function ybtzChallengeTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function ybtzChallengeTab1:initTableView()
    local showBanner = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mainBg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    -- banner
    self.bannerSp = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(showBanner), G_getH(showBanner)), {anchorCcp=ccp(0.5, 1), childNum=5, opacity=0})
    -- banner特效
    local glowSp = G_addOneEff(self.bgLayer, ccp(G_SW/2, G_SH-388), 9, "ybtz_eff_glow", {childNum=1,startIdx=0,anchorCcp=ccp(0.5, 0.5), scale=2.0, isblend=false})
    local lightningShowCfg = {
        {0, {0, 3}, ccp(320, G_SH-388), -40},
        {1, {10, 14}, ccp(320, G_SH-388), -40},
    }
    for k, v in pairs(lightningShowCfg) do
        local lightningSp = G_addSp(self.bgLayer, v[3], "ybtz_eff_aLightning"..k.."_"..v[2][1]..".png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
        G_setBlendFunc(lightningSp, GL_SRC_ALPHA, GL_ONE)
        lightningSp:setVisible(false)
        local actionSeq = G_getImageSequenceAnimate("ybtz_eff_aLightning"..k.."_", v[2][1], v[2][2], 0.1)
        local function showSp()
            lightningSp:setVisible(true)
        end
        local function hideSp()
            lightningSp:setVisible(false)
        end
        lightningSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(v[1]), CCCallFunc:create(showSp), actionSeq, CCCallFunc:create(hideSp), CCDelayTime:create(2-v[1]-0.1*(v[2][2]-v[2][1]+1))})))
    end

    G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mainBg2.png", ccp(G_SW*0.5, self.bannerSp:getPositionY()-G_getH(self.bannerSp)), {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_decoBot.png", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5, 0), childNum=1})
    -- 标题
    local titleBg = G_addSp(self.bannerSp, ccp(0, G_getH(self.bannerSp)-98-79), "ybtz_mainTitleBg.png", {anchorCcp=ccp(0, 0.5),childNum=2})
    local titlePos = ccp(190, G_getH(titleBg)/2)
    local titleLb = G_addWrapLb(titleBg, titlePos, getlocal("ybtz_lb_mainTitle"), G_getLS(34,20), 380, {anchorCcp=ccp(0.5, 0.5),bold=true, lbType="center", fColor=ccc3(253, 243, 229), childNum = 2})
    local titleLb1 = G_addWrapLb(titleBg, ccp(titlePos.x+2, titlePos.y-2), getlocal("ybtz_lb_mainTitle"), G_getLS(34,20), 380, {anchorCcp=ccp(0.5, 0.5),bold=true, lbType="center", fColor=ccc3(52, 46, 41), childNum = 1})

    titleLb:setRotationX(15)
    titleLb1:setRotationX(15)
    -- 时间
    local sy=G_SH-100-79
    local fontSize = G_getLS(20, 18)
    local timeStr1 = ybtzVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 2})
    -- 介绍
    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("ybtz_info1"),
            getlocal("ybtz_info2"),
            getlocal("ybtz_info3"),
            getlocal("ybtz_info4"),
            getlocal("ybtz_info5"),
            getlocal("ybtz_info6"),
            getlocal("ybtz_info7"),
            getlocal("ybtz_info8"),
            getlocal("ybtz_info9"),
            getlocal("ybtz_info10"),
            getlocal("ybtz_info11", {FormatNumber(ybtzVoApi:getBCfg(1).min)}),
            getlocal("ybtz_info12"),
            getlocal("ybtz_info13"),
        }
        -- tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
        ybtzVoApi:showIntroduction(self.layerNum+1, strTb, "ybtz", getlocal("ladder_help_subtitle_1_2"))
    end
    local btnX = G_getW(self.bannerSp)-G_getLS(45, 100)
    local btnY = 65
    local btn_introduce = G_addBtn(self.bannerSp, self.layerNum, ccp(btnX, btnY), "", "ybtz_btnI.png", "ybtz_btnI.png", showInfoHandler, {anchorCcp=ccp(0.5, 0.5), scale=1, touchNum=6, fsize=G_getLS(20, 18), childNum=1})
    local btnLb = G_addWrapLb(self.bannerSp, ccp(btnX, btnY-G_getH(btn_introduce)/2+15), getlocal("activity_des_title"), G_getLS(20, 16), 100, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})

    -- 集结入口
    local function massHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        armyGatherVoApi:showListDialog(self.layerNum + 1,nil,G_landType_YbtzMonster)
    end
    local massBtnX = btnX-110
    local btn_mass = G_addBtn(self.bannerSp, self.layerNum, ccp(massBtnX, btnY), "", "ybtz_btnG.png", "ybtz_btnG.png", massHandler, {anchorCcp=ccp(0.5, 0.5), scale=1, touchNum=6, fsize=G_getLS(20, 18), childNum=1})
    local btnLbMass = G_addWrapLb(self.bannerSp, ccp(massBtnX, btnY-G_getH(btn_mass)/2+15), getlocal("armyGather_slotStatus_9"), G_getLS(20, 16), 100, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
    
    self:initTop()
    self:initBottom()
end

function ybtzChallengeTab1:initTop()
    local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()


    -- 下点兵力值恢复时间
    local timeStr = " "
    if energyNum < maxEnergyNum then
        timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
    end
    self.energyTimeLb = G_addWrapLb(self.bannerSp, ccp(20, 17), timeStr, G_getLS(20, 16), 400, {anchorCcp=ccp(0, 0.5),lbType="left",childNum=2})


    local iconY = self.energyTimeLb:getPositionY()+G_getH(self.energyTimeLb)+20
    local iconNumBg = G_addSp(self.bannerSp, ccp(130, iconY), "item_numBg.png", {anchorCcp=ccp(1, 0.5),childNum=2})
    -- 体力值
    local iconSize = 40
    local energyProp = ybtzVoApi:getEnergyPInfo()
    local energyIcon = G_addItem(self.bannerSp,self.layerNum,ccp(5, iconY),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.energyLb = G_addLb(self.bannerSp, ccp(energyIcon:getPositionX()+iconSize, iconY), getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})

    if energyNum <= 0 then
        self.energyLb:setColor(G_ColorRed)
    elseif energyNum >= maxEnergyNum then
        self.energyLb:setColor(G_ColorGreenNew)
    end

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

        if ybtzVoApi:isRewardTime(true) == true then
            do return end
        end

        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        if energyNum >= maxEnergyNum then
            G_showTipsDialog(getlocal("ybtz_tips_energyMax"))
            do return end
        end

        local gemCost = ybtzVoApi:getBuyEnergyCost()
        local function reqCallback()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:tick() -- 刷新兵力值展示
            end
        end
        local function onConfirm()
            ybtzVoApi:buyEnergy(reqCallback, gemCost)
        end
        local tipStr = getlocal("ybtz_tips_energyBuy", {gemCost, ybtzVoApi:getCfg("buy")})
        G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
    end
    local addBtn, addMenu = G_addBtn(self.bannerSp, self.layerNum, ccp(iconNumBg:getPositionX()-2, iconY), "", "newUI_plus1.png", "newUI_plus1.png", addFunc, {anchorCcp=ccp(0, 0.5), scale=0.5, touchNum=4})
    self.addMenu = addMenu
end

-- 侦查 || 挑战、进攻信息、奖励预览
function ybtzChallengeTab1:initBottom()
    local curGrade = ybtzVoApi:getSelectGrade()
    local isUnlock = ybtzVoApi:checkMGradeUnlock(curGrade)
    local mLv = ybtzVoApi:getCurMLv()
    local mCfg = ybtzVoApi:getMCfg(curGrade, mLv) -- 小怪配置
    local rTb = FormatItem(mCfg.r, nil, true)
    local recommendP = mCfg.force

    -- 奖励展示
    local rBg = G_addSp(self.bgLayer, ccp(G_SW/2, self.bannerSp:getPositionY()-G_getH(self.bannerSp)-9), "ybtz_rTitle.png", {anchorCcp=ccp(0.5, 1),childNum=2})
    self.rBg = rBg
    local titleLb = G_addWrapLb(rBg, ccp(G_getW(rBg)/2, G_getH(rBg)-23), getlocal("ybtz_lb_rTitle"), G_getLS(20, 16), G_getW(rBg) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 2})
    local itemNum = #rTb
    local eachLineNum = math.min(itemNum, 5)
    local iconSpaceX = 20
    local iconSpaceY = 20
    local iconW = 80

    local iconBeginX = (G_getW(rBg)-(iconSpaceX+iconW)*itemNum+iconSpaceX)/2+iconW/2
    for i = 1, itemNum, 1 do
        if rTb[i] then
            local iconX = iconBeginX + (i-1)*(iconSpaceX+iconW)
            G_addItem(rBg, self.layerNum, ccp(iconX, 20+iconW/2), iconW, rTb[i], {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true,layerNum=self.layerNum})
        end
    end
    -- 等级展示
    local q = ybtzVoApi:getGradeQualityIdx(curGrade)
    local gName = ybtzVoApi:getMGradeName(curGrade)
    local gradeBg = G_addSp(self.bgLayer, ccp(10, rBg:getPositionY()-G_getH(rBg)-19), "ybtz_mLvBg"..q..".png", {anchorCcp=ccp(0, 1),childNum=3})
    local gradeNameLb = G_addLb(gradeBg, ccp(10, G_getH(gradeBg)/2), gName, G_getLS(20, 16), {anchorCcp = ccp(0, 0.5),childNum=2})
    local lvLb = G_addLb(gradeBg, ccp(gradeNameLb:getPositionX()+G_getW(gradeNameLb)+10, gradeNameLb:getPositionY()), G_LV()..mLv, G_getLS(20, 16), {anchorCcp = ccp(0, 0.5),childNum=2})
    -- 怪形象
    G_addSp(self.bgLayer, ccp(0, rBg:getPositionY()-G_getH(rBg)-19), "ybtz_mPic1.png", {anchorCcp=ccp(0, 1),childNum=2})
    -- 推荐战力
    local lbY = rBg:getPositionY()-G_getH(rBg)-G_is5x(185, 125)
    local recommendLb = G_addLb(self.bgLayer, ccp(450, lbY), getlocal("alienTower_proposePower", {FormatNumber(recommendP)}), G_getLS(20,16), {anchorCcp=ccp(1, 0.5), childNum=4, fColor=ccc3(227, 139, 105)})
    self.recommendLb = recommendLb
    -- 奖励预览、进攻信息
    local btnY = rBg:getPositionY()-G_getH(rBg)-40
    local btnBeginX = G_SW-48
    local redSp -- 奖励按钮红点
    local function btnHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 奖励预览
            local function rewardCallFunc() -- 领奖回调
                local hasMR = ybtzVoApi:checkHasMR()
                redSp:setVisible(hasMR)
            end
            ybtzVoApi:showMonsterRewardSD(curGrade, self.layerNum+1, rewardCallFunc)
        elseif tag == 2 then -- 进攻信息
            ybtzVoApi:showMonsterListSD(self.layerNum+1)
        end
    end
    local btnReward = G_addBtn(self.bgLayer, self.layerNum, ccp(btnBeginX, btnY), "", "ybtz_btnR2.png", "ybtz_btnR2.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=4, tag=1})
    redSp = G_addSp(btnReward, ccp(G_getW(btnReward), G_getH(btnReward)), "newNumBg.png", {childNum = 1,anchorCcp=ccp(1, 1)})

    local hasMR = ybtzVoApi:checkHasMR()
    redSp:setVisible(hasMR)

    G_addBtn(self.bgLayer, self.layerNum, ccp(btnBeginX-70, btnY), "", "ybtz_btnA.png", "ybtz_btnA.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=4, tag=2})
    -- 侦查||前往按钮
    self:refreshBtn()

end

function ybtzChallengeTab1:refreshBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW-95, self.recommendLb:getPositionY()))
	self.bgLayer:addChild(self.btnNode, 4)

    local hasM, det = ybtzVoApi:checkHasMonster()

	local function refreshFunc()
		if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

        -- 领奖期
        if ybtzVoApi:isRewardTime(true) == true then
            do return end
        end

        if hasM == true then
            local mPos = ybtzVoApi:getMPos()
            if mainUI:changeToWorld()==true and mPos then
                worldScene:focus(mPos.x, mPos.y)
            end
            G_closeAllCommonDialog()
        else
            local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()

            -- 召唤地图小怪
            local function reqCallFunc()
                local mPos = ybtzVoApi:getMPos()
                local hasM, det = ybtzVoApi:checkHasMonster()
                local x, y = mPos.x, mPos.y
                local mid = nil
                worldBaseVoApi:addMapObj(x, y, G_landType_YbtzMonster, mid, det)

                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:refreshBtn()
                    self:tick()
                end
            end
            ybtzVoApi:searchMonster(reqCallFunc)
        end
	end

    local killedLv = ybtzVoApi:getCurKilledMLv() -- 当前已经击杀的最大等级的小怪
    local curGrade = ybtzVoApi:getSelectGrade()
    local mCfg = ybtzVoApi:getMCfg(curGrade) -- 小怪配置

	local btnPic = "ybtz_btnS.png"
    local btnStr = getlocal("scout_btn")
	if hasM == true and det > base.serverTime then
        btnStr = getlocal("activity_heartOfIron_goto")
    elseif killedLv >= #mCfg then
        btnStr = getlocal("elite_challenge_raid_3")
	end
	local btnRefresh = G_addBtn(self.btnNode, self.layerNum, ccp(0, 0), btnStr, btnPic, btnPic, refreshFunc, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=4, lbTag=111})
    local btnLb = tolua.cast(btnRefresh:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(0, 0, 0))
    end
    if killedLv >= #mCfg then
        btnRefresh:setEnabled(false)
    end
    if hasM and det and det > base.serverTime then
        self.leftTimeLb = G_addWrapLb(btnRefresh, ccp(G_getW(btnRefresh)/2, -5), "", G_getLS(18, 16), G_getW(btnRefresh)+20, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
        local timeStr = GetTimeStrForFleetSlot(det - base.serverTime)
        self.leftTimeLb:setString(getlocal("ybtz_lb_escape", {timeStr}))
    end
end

function ybtzChallengeTab1:tick()
    if self.leftTimeLb then
        local hasM, det = ybtzVoApi:checkHasMonster()
        local mPos = ybtzVoApi:getMPos()
        if hasM and det > 0 then
            if det and det > base.serverTime then
                local timeStr = GetTimeStrForFleetSlot(det - base.serverTime)
                self.leftTimeLb:setString(getlocal("ybtz_lb_escape", {timeStr}))
            else
                ybtzVoApi:resetMDet()
                self:refreshBtn()

                if mPos then
                    if worldScene.clayer~=nil then
                        worldScene:worldBaseTick()
                    end
                    worldBaseVoApi:removeBaseVo(mPos.x,mPos.y)
                end
            end
        end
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
end