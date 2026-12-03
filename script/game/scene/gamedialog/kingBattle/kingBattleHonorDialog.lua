
-- 王者之争 荣耀厅
kingBattleHonorDialog=commonDialog:new()

function kingBattleHonorDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/kingBattle/kingBattleImage2")
    G_ap("public/kingBattle/kingBattleImage4")
    return nc
end

function kingBattleHonorDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/kingBattle/kingBattleImage2")
    G_rp("public/kingBattle/kingBattleImage4")
    G_rj("public/kingBattle/kingBattle_banner2.png")
end

function kingBattleHonorDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/kingBattle/kingBattle_banner2.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50,G_SH-110), 7, "kingBattle_honorInfo",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=2})

    self:initComboxBtn()
    self:initWinnerContent()
end

function kingBattleHonorDialog:initComboxBtn()
    self.dataList = kingBattleVoApi:getHonorList()
    self.seasonNum = 0
    self.selectSeasonIdx = 1
    local nameList, unlockList = {}, {}
    local function addSeason(k)
        table.insert(nameList, getlocal("kingBattle_honorSeason",{k}))
        table.insert(unlockList, 1)
        self.seasonNum = self.seasonNum + 1
    end
    for k,v in pairs(self.dataList) do
        addSeason(v[1])
    end
    if self.seasonNum < 1 then
        addSeason(1)
    end
    local function selectHandler(selectIdx)
        self.selectSeasonIdx = selectIdx
        self:initWinnerContent()
    end
    
    local listParams = {showProNum = 10, pos = {10, G_SH-130}, parent = self.bgLayer}
    listParams.picName = {"newUI_numBkg.png", "newUI_comboxBtn.png", "newUI_comboxBtn.png"}
    self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, self.selectSeasonIdx, unlockList, 250, nil, nil, 1, listParams)
end

function kingBattleHonorDialog:initWinnerContent()

    if G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg,1)

    local posXTb = G_getIconSequencePosx(2,G_SW/3,G_SW/2,3)
    local tmp = posXTb[1]
    posXTb[1] = posXTb[2]
    posXTb[2] = tmp
    -- 前三军团
    for i=1,3,1 do
        local allianceData = self:getAllianceData(i)
        local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(allianceData, true)
        local bgSp = G_addSp(self.contentBg, ccp(posXTb[i], G_SH-300-40*i), "kingBattle_honor_aBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth, bgHeight = G_getW(bgSp), G_getH(bgSp)
        local rankSp = G_addSp(bgSp, ccp(bgWidth/2, bgHeight-30), "kingBattle_sche_flag"..i..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceInfo[5][1],allianceInfo[5][2],allianceInfo[5][3],allianceInfo[5][4],1)
        if allianceSp then
            local midW=G_getW(allianceSp)*0.5
            local scale=130/G_getH(allianceSp)
            allianceSp:setScale(scale)
            allianceSp:setAnchorPoint(ccp(0.5, 0.5))
            allianceSp:setPosition(bgWidth/2, bgHeight/2+5)
            bgSp:addChild(allianceSp, 1)

            allianceIcon:setAnchorPoint(ccp(0.5,0.5))
            allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
            allianceSp:addChild(allianceIcon,1)

            G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
        end

        local platAndServerLb = G_addWrapLb(bgSp, ccp(G_getPx(allianceSp), G_getPy(allianceSp)+65+25), allianceInfo[1], G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        local nameLb = G_addWrapLb(bgSp, ccp(G_getPx(allianceSp), G_getPy(allianceSp)-65-15), allianceInfo[2], G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
            
        if i == 1 then
            -- 添加边框特效
            local acBorderSp = G_addSp(bgSp, getCenterPoint(bgSp), "kingBattle_flagBorder.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
            G_setBlendFunc(acBorderSp, GL_SRC_ALPHA, GL_ONE)
            acBorderSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.5,100),CCFadeTo:create(0.5,255))))
            -- 底部火焰
            G_addOneEff(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)/2+85), 12, "kingBattle_flagFire", {isblend=false, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=-1})
            -- 底部箭头
            G_addOneEff(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)/2-150), 12, "kingBattle_flagArrow", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
        end
    end

    local posXTb1 = G_getIconSequencePosx(2,G_SW/4,G_SW/2,4)
    -- 三个玩家
    for i=1,4,1 do
        local userData = self:getUserData(i)
        local bgSp = G_addSp(self.contentBg, ccp(posXTb1[i], G_is5x(110,10)), "kingBattle_honor_uBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
        local bgWidth, bgHeight = G_getW(bgSp), G_getH(bgSp)
        local titleLb = G_addWrapLb(bgSp, ccp(bgWidth/2, bgHeight-29), getlocal("kingBattle_honorUserTitle"..i), G_getLS(20,16), 125, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        if userData[1] and userData[2] then
            local platAndServerLb = G_addWrapLb(bgSp, ccp(bgWidth/2, bgHeight-72), kingBattleVoApi:getPlatNameStr(userData[1]) .. "-S" .. userData[2], G_getLS(18,16), 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end
        if userData[5] and userData[6] and userData[7] then
            local params = {}
            params.headWidth = 70
            params.posX = 40
            params.posY = bgHeight-95
            params.parent = bgSp
            params.pic = userData[5]
            params.border = userData[6]
            params.add = userData[7]
            G_addPhotoCommon(params)
        end
        local nameLb = G_addWrapLb(bgSp, ccp(bgWidth/2, bgHeight-(userData[4]==nil and 130 or 175)), userData[4] or getlocal("email_zanwu"), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        if userData[8] then
            local str = getlocal("ac_Hfdz_task_tab2_lb5",{FormatNumber(userData[8])})
            if i == 1 then
                str = getlocal("propInfoNum",{FormatNumber(userData[8])})
            end
            local scoreLb = G_addWrapLb(bgSp, ccp(bgWidth/2, G_getPy(nameLb)-G_getH(nameLb)-5), str, G_getLS(20,16), 130, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        end
    end
end

function kingBattleHonorDialog:getListData(flag,rank)
    local bRet = {}
    if self.dataList and self.dataList[self.selectSeasonIdx] and self.dataList[self.selectSeasonIdx][2] and self.dataList[self.selectSeasonIdx][2][flag] and self.dataList[self.selectSeasonIdx][2][flag][rank] then
        bRet = self.dataList[self.selectSeasonIdx][2][flag][rank]
    end
    return bRet
end

function kingBattleHonorDialog:getAllianceData(rank)
    return self:getListData(1,rank)
end

function kingBattleHonorDialog:getUserData(idx)
    return self:getListData(2,idx)
end

function kingBattleHonorDialog:initTableView() 
end
