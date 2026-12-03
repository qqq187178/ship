-- 欧米伽小队信息页签
omegaTeamMainTab1 = {}

function omegaTeamMainTab1:new(parentLayer)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentLayer = parentLayer
    if parentLayer then
        self.landData = parentLayer.landData
        self.layerNum = parentLayer.layerNum
    end

    return nc
end

function omegaTeamMainTab1:init()
    self.bgLayer = CCLayer:create()
    self.botHeight = 200
    self:initUI()
    local recoverTimer = omegaTeamVoApi:getBossAtkRecoverTimer()
    -- if (recoverTimer and recoverTimer < 0) or (not omegaTeamVoApi:hasInitialized()) then

    -- todo
    if true then
        local function getCallBack()
            if self and self.refreshAttackNumUI then
                self:refreshAttackNumUI()
            end
        end

        omegaTeamVoApi:requestInit(getCallBack)
    end
    return self.bgLayer
end

function omegaTeamMainTab1:initUI()
    -- local topBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 160), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW - 10, 140), {anchorCcp=ccp(0.5, 1), childNum=1})
    local topBg = G_addSp_noPlist(self.bgLayer, "public/omegaTeam/omg_banner_bkg.jpg", ccp(G_SW*0.5, G_SH-155), {anchorCcp=ccp(0.5,1), childNum=1})
    
    self.bossIndex = self.landData.omegaTeamInfo.b[1]
    self.bossType = self.landData.omegaTeamInfo.b[2]
    self.bossGroup = self.landData.omegaTeamInfo.b[4]
    
    local iconSp = CCSprite:createWithSpriteFrameName(omegaTeamVoApi:getBossIconPic(self.bossType))
    iconSp:setAnchorPoint(ccp(0, 0.5))
    iconSp:setScale(90 / iconSp:getContentSize().width)
    iconSp:setPosition(ccp(25, topBg:getContentSize().height / 2))
    topBg:addChild(iconSp)
    iconSp:setOpacity(0)
    
    local lbX = 135
    local fontSize = G_getLS(20, 18)
    local troopsNameLb = GetTTFLabel(omegaTeamVoApi:getOmegaTeamBossName(self.bossType), fontSize)
    troopsNameLb:setAnchorPoint(ccp(0, 0))
    troopsNameLb:setPosition(ccp(lbX, iconSp:getPositionY() + 15))
    troopsNameLb:setColor(G_subTitleColor)
    topBg:addChild(troopsNameLb)
    
    local first = 1000 --初始值1000先手值

    local boss = omegaTeamVoApi:getOmegaTeamCfg().Boss[self.bossGroup][self.bossIndex]
    if boss then
        first = first + boss.att.first
    end
    local firstValueLb = GetTTFLabel(getlocal("firstValue") .. ": "..first, fontSize)
    firstValueLb:setAnchorPoint(ccp(0, 0))
    firstValueLb:setPosition(ccp(troopsNameLb:getPositionX(), iconSp:getPositionY() - 45))
    topBg:addChild(firstValueLb)
    
    -- i
    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:showInfo()
    end
    local infoBtn = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoBtn:setAnchorPoint(ccp(1, 1))

    local infoMenu = CCMenu:createWithItem(infoBtn)
    infoMenu:setPosition(ccp(G_getW(topBg) - 5, G_getH(topBg)-5))
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    topBg:addChild(infoMenu,1)

    -- 进攻奖励
    local rewardLbX = G_getW(topBg) - 100
    local rewardLb = G_addLb(topBg, ccp(rewardLbX, 5), getlocal("omegaTeam_lb2"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=1, fColor=G_ColorWhite})

    -- 进攻奖励预览（奖励箱子）
    local function onClickReward(tag, obj)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end

        -- 奖励预览弹板
        PlayEffect(audioCfg.mouseClick)
        local rewardTb = omegaTeamVoApi:getBossAttackReward(self.bossType)
        omegaTeamVoApi:showRewardPreviewSD(self.layerNum + 1, getlocal("ac_ryml_tab1"), rewardTb)
    end
    local rewardBox = G_addSp(topBg, ccp(rewardLbX, rewardLb:getPositionY() + G_getH(rewardLb)), "omg_rewardBox.png", {scale=1, anchorCcp=ccp(0.5, 0), callFun=onClickReward, touchNum=4, layerNum=self.layerNum})    

    -- 小队阵容标题
    local sy = topBg:getPositionY() - topBg:getContentSize().height - 2
    local titleBg = G_addSp(self.bgLayer, ccp(G_SW*0.5, sy), "new_build_bkg4.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleLb = G_addLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2 + 3), getlocal("omegaTeam_lb8"), 22, {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 小队信息
    local offsetPosY = 2
    local beginY = titleBg:getPositionY() - titleBg:getContentSize().height - offsetPosY
    self:showEnemyTroopsInfo(beginY)
    
    -- 进攻次数部分
    local curAttackNum = omegaTeamVoApi:getBossCurAttackNum() -- 当前剩余进攻次数
    local maxAttackNum = omegaTeamVoApi:getBossMaxSaveAttackNum() -- 最大进攻次数（可以回复进攻次数的上限）

    local fontSize = G_getLS(20, 18)

    local atkNumBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_is5x(120, 70)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=0} )
    local lbY = 45

    local attackNumLb1 = G_addLb(atkNumBg, ccp(G_SW/2, lbY), getlocal("omegaTeam_lb4", {tostring(curAttackNum), maxAttackNum}), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    attackNumLb1:setColor((curAttackNum > 0) and G_ColorGreen or G_ColorRed)
    attackNumLb1:setAnchorPoint(ccp(0, 0.5))
    attackNumLb1:setPositionX(G_SW/2 - G_getW(attackNumLb1)/2)
    self.attackNumLb1 = attackNumLb1

    -- 购买攻击次数
    local function buyAttFunc()
        if omegaTeamVoApi:getBossCurAttackNum() < maxAttackNum then
            local needGold = omegaTeamVoApi:getBossAttackOfBuyCost()
            local rewardAtkNum = omegaTeamVoApi:getBossAttackOfBuyNum()

            local function requestCallback()
                playerVoApi:setGems(playerVoApi:getGems() - needGold)
                self:refreshAttackNumUI()
            end

            local function buyFunc()
                omegaTeamVoApi:requestBuyAttackNum(requestCallback)
            end

            G_checkGem(needGold,getlocal("omegaTeam_lb6",{needGold, rewardAtkNum}),self.layerNum,buyFunc)
        end
    end
    local buyBtn = G_addSp(atkNumBg, ccp(attackNumLb1:getPositionX() + G_getW(attackNumLb1) + 10, attackNumLb1:getPositionY()), "newUI_plusBtn.png", {scale=1, anchorCcp=ccp(0, 0.5), callFun=buyAttFunc, touchNum=4, layerNum=self.layerNum})
    self.buyBtn = buyBtn
    self.buyBtn:setVisible(curAttackNum < maxAttackNum)

    -- 回复下次攻击次数剩余时间
    local recoverTimer = omegaTeamVoApi:getBossAtkRecoverTimer()
    local lbStr = ""
    if recoverTimer then
        lbStr = getlocal("omegaTeam_lb5") .. GetTimeStr(recoverTimer)
    end

    local recoverTimeLb = G_addWrapLb(atkNumBg, ccp(attackNumLb1:getPositionX(), 5), lbStr, fontSize, G_SW - 20, {anchorCcp=ccp(0, 0), childNum=1, lbType="left", fColor=ccc3(197, 130, 98)})
    self.recoverTimeLb = recoverTimeLb

    -- 进攻按钮
    local function onClickAttack(tag, obj)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local curAttackNum = omegaTeamVoApi:getBossCurAttackNum()
        local atkNum
        if tag == 101 then
            atkNum = 1
        elseif tag == 102 then
            local maxAttackNum = omegaTeamVoApi:getBossMaxAttackNum()
            atkNum = (curAttackNum == 0 or curAttackNum > maxAttackNum) and maxAttackNum or curAttackNum
        end
        if atkNum then
            if curAttackNum < atkNum then
                local needGold = omegaTeamVoApi:getBossAttackOfBuyCost()
                local rewardAtkNum = omegaTeamVoApi:getBossAttackOfBuyNum()

                local function confirmFunc()
                    local function requestCallback()
                        playerVoApi:setGems(playerVoApi:getGems() - needGold)
                        self:refreshAttackNumUI()
                    end
        
                    local function buyFunc()
                        omegaTeamVoApi:requestBuyAttackNum(requestCallback)
                    end
        
                    G_checkGem(needGold,getlocal("omegaTeam_lb6",{needGold, rewardAtkNum}),self.layerNum,buyFunc)

                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmFunc,getlocal("dialog_title_prompt"),getlocal("backstage65016") .. getlocal("omegaTeam_lb6", {needGold, rewardAtkNum}),nil,self.layerNum+1)

                return
            end
            local function onAttack()
                local function closeCallFunc()
                end

                print("----->>> 攻击欧米伽小队:", atkNum)
                require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
                local td = tankAttackDialog:new(self.landData.type, self.landData, self.layerNum + 1, nil, nil, {atkNum=atkNum, closeCallBack=closeCallFunc})
                local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
                local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
                sceneGame:addChild(dialog, self.layerNum + 1)
                self.parentLayer:close()

            end
            if atkNum > 1 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onAttack,getlocal("dialog_title_prompt"),getlocal("omegaTeam_lb14"),nil,self.layerNum+1)
            else
                onAttack()
            end
        end
    end    
    local attackNumMax = omegaTeamVoApi:getBossMaxAttackNum()
    local attackNumN = (curAttackNum == 0 or curAttackNum > attackNumMax) and attackNumMax or curAttackNum
    local btnPosY = G_is5x(45, 5)
    local attackBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth / 2 - 70, btnPosY), getlocal("omegaTeam_lb3", {1}), "newUI_btn1.png", "newUI_btn1.png", onClickAttack, {anchorCcp=ccp(1, 0), touchNum=4, tag=101, childNum=1})
    local attackBtnN = G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth / 2 + 70, btnPosY), getlocal("omegaTeam_lb3", {attackNumN}), "newUI_btn2.png", "newUI_btn2.png", onClickAttack, {anchorCcp=ccp(0, 0), touchNum=4, tag=102, childNum=1, lbTag=10})
    self.attackBtnNLabel = tolua.cast(attackBtnN:getChildByTag(10), "CCLabelTTF")
end

-- 欧米伽小队部队信息展示
function omegaTeamMainTab1:showEnemyTroopsInfo(beginY)

    -- 页签按钮    
    self.allTabs={}
    local tabBtn=CCMenu:create()
    local tabStrTb = {getlocal("fleetInfoTitle2"),getlocal("heroTitle")}
    self.allTabNum = SizeOfTable(tabStrTb)
    local btnW1=(G_SW - 6)/#tabStrTb
    local midW1=2
    local sx=G_getCenterSx(G_SW, btnW1, #tabStrTb, 2)
    local picName,picNameDown = "omg_subTab.png", "omg_subTabDown.png"
    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), beginY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(btnW1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabBtnItem))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    self.bgLayer:addChild(tabBtn, 2)
    
    self:initTabContent(beginY - G_getH(self.allTabs[1]) - 5 - self.botHeight)

    self:tabClick(1)

end

-- 部队的详细信息
function omegaTeamMainTab1:initTabContent(layerHeight)
	local fontSize = G_getLS(20,18)
    if self.layerTb==nil then
		self.layerTb = {}
        local layerWidth = G_SW
        local tvWidth = layerWidth - 4

	    for kk=1,self.allTabNum do

	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(layerWidth, layerHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, self.botHeight)
	        layer:setVisible(false)

            -- tv下面的黑背景
            local blackBgHeight = G_is5x(470, 420)
            local blackBg = G_addScale9Sp(layer, ccp(G_SW/2, layerHeight), "omg_troopsInfo_bg.png", CCRect(105, 40, 1, 1), CCSizeMake(tvWidth, blackBgHeight), {anchorCcp=ccp(0.5, 1), childNum=1} )

	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end

            if kk == 1 then -- 部队
                self:initFleet(blackBg)
            elseif kk == 2 then -- 将领
                self:initHero(blackBg)
			end
	    end
	end
end

-- 舰队信息
function omegaTeamMainTab1:initFleet(parent)
    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local fleetScale = 0.5
    local sx = 5
    local interval = 5
    local minHeight = G_is5x(130, 110)
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = math.min(minHeight, (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum) 
    local troopsData = omegaTeamVoApi:getBossShipInfo(self.bossGroup, self.bossIndex)
    local beginY = parentHeight - 35
    for i = 1, 6 do
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (beginY - sx - 2 * (bgHeight + interval)) or (beginY - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 船下面的底板
        local fleetBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})

        local fleetId
        if troopsData[i] and troopsData[i][1] then
            fleetId = tonumber(RemoveFirstChar(troopsData[i][1]))
        end
        if tankCfg[fleetId] then
            -- 船的图标
            local strShip = boatSkinVoApi:getFleetPicWithSkin(4,"a"..fleetId, nil, true)
            local fleetSp = G_addSp(fleetBkg, ccp(10, bgHeight/2), strShip, {anchorCcp=ccp(0, 0.5), childNum=3, scale=fleetScale})

            -- 船的名字
            local nameStr = getlocal(tankCfg[fleetId].name)
            local nameLb = G_addWrapLb(fleetBkg, ccp(fleetSp:getPositionX() + G_getW(fleetSp)*fleetScale + 15, fleetSp:getPositionY() + G_getH(fleetSp)/2 * fleetScale), nameStr, fontSize, 160, {anchorCcp=ccp(0, 1), childNum=1, lbType="left"})

            local colcfg=colorCfg[nameStr]
            if colcfg~=nil then
                nameLb:setColor(colcfg)
            end
            -- 船的数量
            G_addLb(fleetBkg, ccp(nameLb:getPositionX(), fleetSp:getPositionY() - G_getH(fleetSp)/2 * fleetScale), troopsData[i][2], fontSize, {anchorCcp=ccp(0, 0), childNum=1})

        end
    end

end

-- 将领信息
function omegaTeamMainTab1:initHero(parent)
    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local heroIconScale = 0.5
    local sx = 5
    local interval = 5
    local minHeight = G_is5x(130, 110)
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = math.min(minHeight, (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum) 
    local beginY = parentHeight - 35
    -- 将领数据
    local herosData = omegaTeamVoApi:getBossHeroInfo(self.bossGroup, self.bossIndex)
    for i = 1, 6 do
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (beginY - sx - 2 * (bgHeight + interval)) or (beginY - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 将领头像下面的底板
        local heroBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})
    
        -- 将领ID
        if herosData[i] then
            local heroData = Split(herosData[i][1], "_")
            local heroId = heroData[2] -- 将领ID
            local starNum=tonumber(heroData[3])-- 星级
            local level = 10 -- 将领等级 todo
            local heroCfg = heroVoApi:getHeroListCfg(heroId)
            if heroId and heroCfg then
                -- 将领头像
                local heroSp=heroVoApi:getHeroIcon(heroId, starNum, nil, nil, nil, nil, nil, {showAjt = false})
                heroSp:setScale(heroIconScale)
                heroSp:setAnchorPoint(ccp(0, 0.5))
                heroSp:setPosition(ccp(30, bgHeight/2))
                heroBkg:addChild(heroSp)
        
                -- 将领名字
                local nameStr = getlocal(heroCfg.heroName)
                local nameLb = G_addLb(heroBkg, ccp(heroSp:getPositionX() + G_getW(heroSp)*heroIconScale + 15, heroSp:getPositionY() + G_getH(heroSp)/2 * heroIconScale), nameStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})
    
                -- 将领等级
                -- G_addLb(heroBkg, ccp(nameLb:getPositionX(), heroSp:getPositionY() - G_getH(heroSp)/2 * heroIconScale), G_LV()..level, fontSize, {anchorCcp=ccp(0, 0), childNum=1})
    
            end
        end


    end
end

function omegaTeamMainTab1:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx)
end

function omegaTeamMainTab1:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, self.botHeight))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999999,self.botHeight))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
end

function omegaTeamMainTab1:showInfo()
    local asCfg = omegaTeamVoApi:getOmegaTeamCfg()    
    local strTb = {
        getlocal("omegaTeam_worldBossTabOne_i_desc1"),
        getlocal("omegaTeam_worldBossTabOne_i_desc2"),
        getlocal("omegaTeam_worldBossTabOne_i_desc3"),
        getlocal("omegaTeam_worldBossTabOne_i_desc4", {asCfg.bMax, asCfg.bCD}),
        getlocal("omegaTeam_worldBossTabOne_i_desc5", {asCfg.bLoc / 3600}),
        getlocal("omegaTeam_worldBossTabOne_i_desc6", {asCfg.bTurn})
    }
    
    tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
end

function omegaTeamMainTab1:refreshAttackNumUI()
    if self then
        local maxAttackSaveNum = omegaTeamVoApi:getBossMaxSaveAttackNum()
        local maxAttackNum = omegaTeamVoApi:getBossMaxAttackNum()
        local curAttackNum = omegaTeamVoApi:getBossCurAttackNum()
        local attackNumLb1 = tolua.cast(self.attackNumLb1, "CCLabelTTF")
        local buyBtn = tolua.cast(self.buyBtn, "CCSprite")
        if attackNumLb1 then
            attackNumLb1:setString(getlocal("omegaTeam_lb4", {tostring(curAttackNum), maxAttackSaveNum}))
            attackNumLb1:setColor((curAttackNum > 0) and G_ColorGreen or G_ColorRed)
            if buyBtn then
                buyBtn:setPositionX(attackNumLb1:getPositionX() + attackNumLb1:getContentSize().width + 10)
                if curAttackNum >= maxAttackSaveNum then
                    buyBtn:setVisible(false)
                else
                    buyBtn:setVisible(true)
                end
            end
        end
        local attackBtnNLabel = tolua.cast(self.attackBtnNLabel, "CCLabelTTF")
        if attackBtnNLabel then
            local curMaxAttackNum = curAttackNum
            if curAttackNum == 0 or curAttackNum > maxAttackNum then
                curMaxAttackNum = maxAttackNum
            end
            attackBtnNLabel:setString(getlocal("omegaTeam_lb3", {curMaxAttackNum}))
        end
    end
end

function omegaTeamMainTab1:tick()
    if self then
        if self.recoverTimeLb then
            local recoverTimer = omegaTeamVoApi:getBossAtkRecoverTimer()
            if recoverTimer then
                if recoverTimer >= 0 then
                    self.recoverTimeLb:setString(getlocal("omegaTeam_lb5") .. GetTimeStr(recoverTimer))
                else
                    omegaTeamVoApi:requestInit(function() self:refreshAttackNumUI() end, false)
                end
            else
                self.recoverTimeLb:setString("")
            end
        end
    end
end

function omegaTeamMainTab1:dispose()
    G_rj("public/omegaTeam/omg_banner_bkg.jpg")

    self.bossGroup = nil
    self.bossIndex = nil
    self.bossType = nil
    self.botHeight = nil
    self.attackNumLb1 = nil
    self.buyBtn = nil
    self.attackBtnNLabel = nil
    self.recoverTimeLb = nil
    for k, v in pairs(self.allTabs) do
        if self.allTabs[k] then
            self.allTabs[k] = nil
        end
    end
    self.allTabs = nil

    for k1, v1 in pairs(self.layerTb) do
        if self.layerTb[k1] then
            self.layerTb[k1] = nil
        end
    end
    self.layerTb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
    self.allTabNum = nil
    self = nil
end
