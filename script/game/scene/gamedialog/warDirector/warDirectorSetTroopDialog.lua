
-- 战争指挥部 设置出战部队
warDirectorSetTroopDialog=commonDialog:new()

function warDirectorSetTroopDialog:new(idx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.troopType = G_warDirector_fleetType
    nc.challengeIndex = idx
    self.currentShow = 1

    return nc
end

function warDirectorSetTroopDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    require "luascript/script/config/gameconfig/worldGroundCfg"

    tankVoApi:clearTanksTbByType(self.troopType)
    heroVoApi:clearTroops()

    self:initContent()
end

function warDirectorSetTroopDialog:initContent()
    
    local challengeCfg = warDirectorVoApi:getChallengeCfg(self.challengeIndex)

    -- 地形
    local oceanTb = warDirectorVoApi:getChallengeOcean()
    local oceanPosY = G_VisibleSizeHeight-90
    for k=1,2 do

        local cfg = worldGroundCfg[k]

        local oceanNameLb = GetTTFLabelWrap(getlocal("warDirect_ocean"..k,{getlocal(cfg.name)}),G_getLS(23,16),CCSizeMake(G_getLS(150,220),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        oceanNameLb:setAnchorPoint(ccp(0,1))
        oceanNameLb:setPosition(35,oceanPosY)
        self.bgLayer:addChild(oceanNameLb,2)

        local attUp = {}
        for kk,vv in pairs(cfg.attType) do
            local buffKey = G_getBuffKeyById(vv)
            if buffKey then
                attUp[buffKey] = cfg.attValue[kk]
            end    
        end
        -- attUp = superEquipVoApi:getEquipAttUpForShow(attUp)
        local attPosX = oceanNameLb:getPositionX()+oceanNameLb:getContentSize().width
        local buffNum = 1
        for kk,vv in pairs(attUp) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..kk),G_getLS(22,16),CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            attNameLb:setAnchorPoint(ccp(0,0.5))
            attNameLb:setPosition(attPosX+((buffNum+1)%2)*200,oceanNameLb:getPositionY()-oceanNameLb:getContentSize().height/2)
            attNameLb:setColor(G_subTitleColor)
            self.bgLayer:addChild(attNameLb,10)

            local valueStr = nil
            if vv<0 then
                valueStr = redEquipVoApi:getEffectValueStr(kk,vv/100,true)
            else
                valueStr = redEquipVoApi:getEffectValueStr(kk,vv/100)
            end
            local attValueLb = GetTTFLabel(valueStr,G_getLS(22,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY())
            self.bgLayer:addChild(attValueLb,10)

            buffNum = buffNum + 1
        end

        oceanPosY = oceanPosY - oceanNameLb:getContentSize().height - 20
    end

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for i=1,3 do
            table.insert(tabStr,getlocal("warDirect_challengeTroopInfo"..i,warDirectorCfg.main.forceAdd))
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(0,1))
    infoItem:setPosition(310,G_VisibleSizeHeight-280)

    local btnMenu=CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu,2)

    local troopNum = warDirectorVoApi:getChallengeTroopNum()
    local troopNumLb = GetTTFLabelWrap(getlocal("player_troop_level_lb3",{troopNum}),G_getLS(23,16),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    troopNumLb:setAnchorPoint(ccp(0,0.5))
    troopNumLb:setPosition(360,infoItem:getPositionY()-infoItem:getContentSize().height/2)
    self.bgLayer:addChild(troopNumLb,2)

    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,switchTab)

    local posY = infoItem:getPositionY()-infoItem:getContentSize().height-15
    local function diffInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local fleetTmp = tankVoApi:getTanksTbByType(self.troopType)
        local heroTmp = heroVoApi:getTroopsHeroList()
        local equipTmp = superEquipVoApi:getTmpEquip()
        local planeTmp = planeVoApi:getTmpEquip()
        local equipSkillTmp = redEquipVoApi:getTmpEquipSkill()
        local function closeCallBack()
            G_updateSelectTankLayer(self.troopType,self.bgLayer,self.layerNum,self.currentShow,fleetTmp,heroTmp,equipTmp,planeTmp,equipSkillTmp)
        end
        warDirectorVoApi:showChallengeTroopInfoSmallDialog(self.layerNum+1,self,self.challengeIndex,closeCallBack)
    end
    local diffItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",diffInfo,11,nil,nil)
    diffItem:setAnchorPoint(ccp(0,1))
    diffItem:setPosition(35,G_is5x(120, 100))
    btnMenu:addChild(diffItem)

    local diffFontLb = GetTTFLabel(getlocal("warDirect_challengeTroopDiff"),G_getLS(23,16))
    diffFontLb:setAnchorPoint(ccp(0,0.5))
    diffFontLb:setPosition(diffItem:getPositionX()+diffItem:getContentSize().width+10,diffItem:getPositionY()-diffItem:getContentSize().height/2)
    self.bgLayer:addChild(diffFontLb,2)

    local diff = warDirectorVoApi:getChallengeDifficult(challengeCfg.difficult)
    local posX = diffFontLb:getPositionX()+diffFontLb:getContentSize().width+15
    if diff>3 then
        local num = diff-3
        local posXTb = G_getIconSequencePosx(2,28,posX,num)
        for k=1,num do
            local diffSp = CCSprite:createWithSpriteFrameName("warDirect_challenge4.png")
            diffSp:setAnchorPoint(ccp(0,0.5))
            diffSp:setPosition(posXTb[k],diffFontLb:getPositionY())
            self.bgLayer:addChild(diffSp)
        end
    else
        local diffSp = CCSprite:createWithSpriteFrameName("warDirect_challenge"..diff..".png")
        diffSp:setAnchorPoint(ccp(0,0.5))
        diffSp:setPosition(posX,diffFontLb:getPositionY())
        self.bgLayer:addChild(diffSp)
    end

    local function formationHandler()   
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function readCallback(tank,hero)
        end
        smallDialog:showFormationDialog("aD_smallBg.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),true,self.layerNum+1,getlocal("save_formation"),readCallback,self.troopType,self.currentShow,self.bgLayer)
    end
    local formationItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",formationHandler,nil,getlocal("formation"),22)
    formationItem:setPosition(120,G_troopsBtnY)
    btnMenu:addChild(formationItem)

    local function fightHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if warDirectorVoApi:getLeftChallengeTimes()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_challengeTimesPrompt"),30)
            do return end
        end
        self:attackHandler()
    end
    local fightItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",fightHandler,nil,getlocal("alliance_challenge_fight"),22)
    fightItem:setPosition(520,G_troopsBtnY)
    btnMenu:addChild(fightItem)
end

function warDirectorSetTroopDialog:attackHandler(callback)

    local isEable=true
    -- 舰队为空的数量
    local num=0
    local type=self.troopType
    for k,v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v)==0 then
            num=num+1
        end
    end
    if num==6 then
        isEable=false
    end
    if isEable==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceWarNoArmy"),nil,self.layerNum+1,nil)
        do return end
    end

    local function setinfoHandler(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data.warDirector and sData.data.warDirector.warChallenge and sData.data.warDirector.warChallenge.report then
                local function closeHandler(isVictory)
                    self:close()
                    eventDispatcher:dispatchEvent("warDirector.challenge.refresh")
                end
                local battleData={}
                battleData.data={}
                battleData.data.report=sData.data.warDirector.warChallenge.report
                battleData.greatRouteShowReward = closeHandler
                battleData.battleType = G_warDirector_battleType

                -- 打点 阵型1~33 胜利或失败
                local formKey = warDirectorVoApi:getFormKeyByIdx(self.challengeIndex)
                local formId = tonumber(RemoveFirstChar(formKey))
                if formId and formId<=33 then
                    local win = battleData.data.report.w==1 and 1 or 0
                    G_dadian2("warDirectorChallenge_"..formId.."_"..win,1)
                end

                battleScene:initData(battleData)

            end
        end
    end
    local fleetInfo=tankVoApi:getTanksTbByType(self.troopType)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,self.troopType)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr = redEquipVoApi:getTmpEquipSkill()
    local aitroops
    if AITroopsFleetVoApi:isHaveAITroops() then
        local aiTb=AITroopsFleetVoApi:getAITroopsTb()
        aitroops = AITroopsFleetVoApi:getBindFleetAITroopsList(aiTb, fleetInfo, self.troopType)
    end
    local function saveCallback()
        local equipId2 = superEquipVoApi:getMasterIdForBattle(equipId)
        if equipId2 ~= -1 then
            socketHelper:warDirectorAttack(setinfoHandler,fleetInfo,hero,equipId2,planePos,equipSkillStr,self.challengeIndex,aitroops)
        end
    end
    saveCallback()
    
end

function warDirectorSetTroopDialog:dispose()

    tankVoApi:clearTanksTbByType(self.troopType)
    heroVoApi:clearWarDirectHeros()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end
