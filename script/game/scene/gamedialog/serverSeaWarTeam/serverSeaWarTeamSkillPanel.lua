-- 海域争霸技能界面
serverSeaWarTeamSkillPanel=newSmallDialog:new()

function serverSeaWarTeamSkillPanel:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectId = nil
    nc.equipSkillTb = nil
    nc.iconArrowList = {}
    nc.skillIconTb = nil
    nc.useSkillCallBack = nil

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage2")

    return nc
end

function serverSeaWarTeamSkillPanel:disposeOther()
    base:removeFromNeedRefresh(self)

    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage2")
end

function serverSeaWarTeamSkillPanel:initOtherParams(params)
    if params then
        if params.useSkillCallBack then
            self.useSkillCallBack = params.useSkillCallBack
        end
        if params.sswtRoad then
            self.curRoad = params.sswtRoad
            self.tType = serverSeaWarTeamVoApi:getTypeByRoad(self.curRoad)
        end
    end
end

function serverSeaWarTeamSkillPanel:initContent()
    self.skillList=serverSeaWarTeamVoApi:getCfg("skillList")
    if serverSeaWarTeamVoApi:checkIsPrepare()==true then
        self.operateType = 1 -- 装备技能
        self:initContent_showEquipSkill()
    else
        self.operateType = 2 -- 使用技能
        self:initContent_showSelectSkill()
    end

    local paramTb = {nil,nil,nil,serverSeaWarTeamVoApi:getCfg("recoverEnergy")}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(self.conW-45, self.conH-40), 5, "serverSeaWarTeam_skill_aInfo",{paramTb=paramTb, childNum=20, touchNum=7})

    self:initBottomContent()

    base:addNeedRefresh(self)
end

function serverSeaWarTeamSkillPanel:initBottomContent()
    local bottomBkg=G_addScale9Sp(self.contentBg, ccp(5,5), "newUI_bkg9.png", CCRect(12,15,1,1), CCSizeMake(self.conW-10, 100), {anchorCcp=ccp(0,0)} )
    self.nullSelectLb=G_addWrapLb(bottomBkg, ccp(G_getW(bottomBkg)/2,G_getH(bottomBkg)/2), getlocal("serverSeaWarTeam_skillNullPrompt1"), G_t5, G_getH(bottomBkg)-100, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    self.selectIcon=G_addSp(bottomBkg, ccp(5, G_getH(bottomBkg)/2), "seaWar_skillIcon_s1.png", {noTouch=true,anchorCcp=ccp(0,0.5), childNum=1})
    -- self.selectNameLb=G_addWrapLb(bottomBkg, ccp(110,95), "", G_getLS(20,16), 280, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
    self.selectDescLb=G_addWrapLb(bottomBkg, ccp(110,50), "", G_getLS(18,15), 280, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
    self.selectIcon:setVisible(false)
    -- self.selectNameLb:setVisible(false)
    self.selectDescLb:setVisible(false)

    if allianceVoApi:checkIsAllianceManager() == true then
        local function selectHandler()
            if self.selectId == nil then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.selectMaxFlag == true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_skillPrompt3"),28)
                do return end
            end
            local function skillCallBack( ... )
                self:refreshSkillIcon()
            end
            serverSeaWarTeamVoApi:requestSkill(skillCallBack,self.selectId,1)
        end
        self.selectItem = GetButtonItem6("newUI_btn5.png",selectHandler,getlocal("dailyAnswer_tab1_btn"),G_getLS(20,16)/0.7)
        self.selectItem:setAnchorPoint(ccp(1,0))
        self.selectItem:setPosition(G_getW(bottomBkg)-10,G_getH(bottomBkg)/2+5)
        self.selectItem:setVisible(false)
        self.selectItem:setScale(0.7)

        local function cancleHandler()
            if self.selectId == nil then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function skillCallBack( ... )
                self:refreshSkillIcon()
            end
            serverSeaWarTeamVoApi:requestSkill(skillCallBack,self.selectId,0)
        end
        self.cancelItem = GetButtonItem6("newUI_btn4.png",cancleHandler,getlocal("cancel"),G_getLS(20,16)/0.7)
        self.cancelItem:setAnchorPoint(ccp(1,1))
        self.cancelItem:setPosition(G_getPx(self.selectItem),G_getH(bottomBkg)/2-5)
        self.cancelItem:setVisible(false)
        self.cancelItem:setScale(0.7)

        local function useHandler()
            if self.selectId == nil then
                do return end
            end
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if serverSeaWarTeamVoApi:checkCanAttack() == false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt5"),28)
                do return end
            end
            if serverSeaWarTeamVoApi:checkCanUseSkill(self.selectId) == false then
                do return end
            end
            local skillCfg = serverSeaWarTeamVoApi:getSkillCfg("s"..self.selectId)
            if skillCfg.isNeedChoose ~= nil then
                -- 判断是技能使用对方还是己方，如果地图不匹配，提示
                if self.tType ~= skillCfg.isNeedChoose then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_skillMapPrompt"),28)
                    do return end
                end
                if self.useSkillCallBack then
                    self.useSkillCallBack(self.selectId)
                end
            else
                local function requestCallBack()
                end
                serverSeaWarTeamVoApi:requestSkill(requestCallBack, self.selectId, 2, nil, self.curRoad)
            end
            self:close()
        end
        self.useItem = GetButtonItem6("newUI_btn5.png",useHandler,getlocal("use"),G_getLS(20,16)/0.7)
        self.useItem:setAnchorPoint(ccp(1,0.5))
        self.useItem:setPosition(G_getPx(self.selectItem),G_getH(bottomBkg)/2)
        self.useItem:setVisible(false)
        self.useItem:setScale(0.7)

        local selectMenu = CCMenu:create()
        if self.operateType == 1 then
            selectMenu:addChild(self.selectItem)
            selectMenu:addChild(self.cancelItem)
        else
            selectMenu:addChild(self.useItem)
        end
        selectMenu:setPosition(0,0)
        selectMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        bottomBkg:addChild(selectMenu)
    end
end

function serverSeaWarTeamSkillPanel:initContent_showSelectSkill()
    local topBkg=G_addScale9Sp(self.contentBg, ccp(self.conW*0.5, self.conH), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(self.conW-10, 105), {opacity=0,childNum=1,anchorCcp=ccp(0.5,1)} )
    local selectNumLb=G_addLb(topBkg, ccp(10, G_getH(topBkg)-30), getlocal("serverSeaWarTeam_skillEnergy"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    self.energyNumLb=G_addLb(topBkg, ccp(10+G_getW(selectNumLb), G_getPy(selectNumLb)), "", 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})

    local barPosX, barPosY = 235, G_getH(topBkg)-65
    AddProgramTimer(topBkg,ccp(barPosX, barPosY),211,222,"","seaWar_proBkg2.png","seaWar_pro2.png",233)
    self.proSp = tolua.cast(topBkg:getChildByTag(211),"CCProgressTimer")
    self.proSp:setPercentage(serverSeaWarTeamVoApi:getEnergySchedule()*100)
    self.proSp:setScaleX(0.8)
    local proBg = tolua.cast(topBkg:getChildByTag(233),"CCSprite")
    proBg:setScaleX(0.8)

    G_addWrapLb(topBkg, ccp(G_getW(topBkg)/2,0), getlocal("serverSeaWarTeam_skillEnergyCd",serverSeaWarTeamVoApi:getCfg("recoverEnergy")), G_getLS(20,16), G_getW(topBkg)-155, {fColor=G_tabTitleColorSelected,anchorCcp=ccp(0.5,0), childNum=3, lbType="center", lbTypeV="bottom"})

    local centerBkg=G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-115), "newUI_bkg9.png", CCRect(12,15,1,1), CCSizeMake(self.conW-10, 380), {anchorCcp=ccp(0.5,1)} )
    local titleBg = G_addSp(centerBkg,ccp(G_getW(centerBkg)/2, G_getH(centerBkg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(titleBg, getCenterPoint(titleBg), getlocal("serverSeaWarTeam_skillTitle"), G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})

    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("tag == ",tag)
        self:selectSkillIcon(tag)
    end

    self.skillIconTb = {}
    local equipSkillTb = serverSeaWarTeamVoApi:getEquipSkillList()
    self.skillNum = SizeOfTable(equipSkillTb)

    if self.skillNum <= 0 then
        G_addWrapLb(centerBkg, ccp(G_getW(centerBkg)/2,G_getH(centerBkg)/2), getlocal("serverSeaWarTeam_skillNullPrompt2"), G_t5, G_getW(centerBkg)-100, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
        do return end
    end

    local posXTb = G_getIconSequencePosx(1,120,35,4)
    local posY = G_getH(centerBkg) - 95
    local id = 1
    local index = 1
    while (index <= self.skillNum) do
        local key = "s" .. id
        local skillData = equipSkillTb[key]
        if skillData then
            local iconSp = G_addSp(centerBkg, ccp(posXTb[(index-1)%4+1], posY), "seaWar_skillIcon_"..key..".png", {tag=id,layerNum=self.layerNum,touchNum=3,callFun=clickHandler,anchorCcp=ccp(0,0.5), childNum=3})
            local cfg = serverSeaWarTeamVoApi:getSkillCfg(key)
            if cfg.isActive == 1 then
                local energyBg = G_addSp(centerBkg, ccp(G_getPx(iconSp)+G_getW(iconSp)/2,G_getPy(iconSp)-G_getH(iconSp)/2+12), "seaWar_skillEnergyBg.png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=5})
                G_addLb(energyBg, getCenterPoint(energyBg), cfg.needEnergy, 16, {fColor=G_newGoldColor,childNum=2, anchorCcp=ccp(0.5,0.5)})
            end

            G_addWrapLb(centerBkg, ccp(G_getPx(iconSp)+G_getW(iconSp)/2,G_getPy(iconSp)-G_getH(iconSp)/2-5), serverSeaWarTeamVoApi:getSkillNameStr(key), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

            local iconBg = G_addSp(centerBkg, ccp(G_getPx(iconSp)+G_getW(iconSp)/2, G_getPy(iconSp)), "seaWar_skillIcon_bg"..cfg.showType..".png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=2})
            local selectSp = G_addSp(centerBkg, ccp(G_getPx(iconBg),G_getPy(iconBg)), "seaWar_skillSelect.png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=1})
            selectSp:setVisible(false)

            local cdLb = G_addWrapLb(iconSp, getCenterPoint(iconSp), "", G_t5, 110, {isBold=true, anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center"})
            local cdSp = G_addSp(iconSp, getCenterPoint(iconSp), "seaWar_skillBlack1.png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=1})
            cdSp:setVisible(false)
            -- local pro = AddProgramTimer(iconSp,ccp(G_getW(iconSp)/2, 5),411,422,"","seaWar_proBkg3.png","seaWar_pro3.png",433)
            -- local proBg = tolua.cast(iconSp:getChildByTag(433),"CCSprite")
            cdLb:setVisible(false)
            -- pro:setVisible(false)
            -- proBg:setVisible(false)
            iconSp.cdLb = cdLb
            iconSp.cdSp = cdSp
            -- iconSp.pro = pro
            -- iconSp.proBg = proBg
            iconSp.selectSp = selectSp
            

            self.skillIconTb[key] = iconSp

            if index % 4 == 0 then
                posY = posY - 165
            end
            index = index + 1
        end
        id = id + 1
    end

    self:refreshSkillStatus()
end

function serverSeaWarTeamSkillPanel:refreshSkillStatus()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    if self.skillIconTb then
        for key, iconSp in pairs(self.skillIconTb) do
            local status,leftTime = serverSeaWarTeamVoApi:getSkillStatus(key)
            if status == 1 and leftTime > 0 then
                -- iconSp:setColor(ccc3(100,100,100))
                iconSp.cdLb:setString(GetTimeStrForFleetSlot(leftTime))
                local totalTime = serverSeaWarTeamVoApi:getSkillCfg(key).skillCD
                local percent = math.floor((leftTime/totalTime)*10)
                -- iconSp.pro:setPercentage()
                if iconSp.percent ~= percent then
                    iconSp.percent = percent
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_skillBlack"..(10-iconSp.percent)..".png")
                    iconSp.cdSp:setDisplayFrame(frame)
                end
                iconSp.cdLb:setVisible(true)
                iconSp.cdSp:setVisible(true)
                -- iconSp.pro:setVisible(true)
                -- iconSp.proBg:setVisible(true)
            else
                -- iconSp:setColor(G_ColorWhite)
                iconSp.cdLb:setVisible(false)
                iconSp.cdSp:setVisible(false)
                -- iconSp.pro:setVisible(false)
                -- iconSp.proBg:setVisible(false)
            end
        end
    end
end

function serverSeaWarTeamSkillPanel:refreshEnergy()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    if self.energyNumLb then
        self.energyNumLb:setString(serverSeaWarTeamVoApi:getCurEnergy() .. "/" .. serverSeaWarTeamVoApi:getCfg("maxEnergy"))
    end
    if self.proSp then
        self.proSp:setPercentage(serverSeaWarTeamVoApi:getEnergySchedule()*100)
    end
end

function serverSeaWarTeamSkillPanel:initContent_showEquipSkill()

    local topBkg=G_addScale9Sp(self.contentBg, ccp(self.conW*0.5, self.conH), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(self.conW-10, 75), {opacity=0,childNum=1,anchorCcp=ccp(0.5,1)} )
    local selectNumLb=G_addLb(topBkg, ccp(10, G_getH(topBkg)*0.7), getlocal("serverSeaWarTeam_skill_selectNum"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    self.selectNumLb=G_addLb(topBkg, ccp(15+G_getW(selectNumLb), G_getPy(selectNumLb)), "", 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
    
    local timeLb=G_addLb(topBkg, ccp(10, G_getH(topBkg)*0.3), getlocal("serverSeaWarTeam_skill_lastTime"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    self.timeLb=G_addLb(topBkg, ccp(15+G_getW(timeLb), G_getPy(timeLb)), "", 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})

    self:refreshSelectNum()

    self.tvH=0
    local len=#self.skillList
    for i=1,len do
        self.tvH=self.tvH+self:getCellH(i)+5
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight = self.conH-75-110
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,110)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.contentBg:getPositionY()-75, self.contentBg:getPositionY()-75-tvHeight}, 5}
end

function serverSeaWarTeamSkillPanel:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    if self.operateType == 2 then -- 使用技能
        self:refreshEnergy()
        if self.skillNum > 0 then
            self:refreshSkillStatus()
        end
    end
    if self.operateType == 1 then
        self:refreshSelectLeftTime() -- 准备期，装备技能
    end
end

function serverSeaWarTeamSkillPanel:refreshSelectLeftTime()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    if self.timeLb then
        local status,leftTime = serverSeaWarTeamVoApi:getTimeLV()
        self.timeLb:setString(GetTimeStrForFleetSlot(leftTime))
    end
end

function serverSeaWarTeamSkillPanel:selectSkillIcon(id)
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    if self.selectId ~= id then
        self.selectId = id
        self:refreshSkillIconSpSelect()
        self:refreshSkillInfo()
    end
end

function serverSeaWarTeamSkillPanel:refreshSelectNum()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    if self.selectNumLb then
        self.equipSkillTb = serverSeaWarTeamVoApi:getEquipSkillList()
        local num = SizeOfTable(self.equipSkillTb)
        local maxNum = serverSeaWarTeamVoApi:getCfg("skillLimit")
        if num >= maxNum then
            self.selectMaxFlag = true
        else
            self.selectMaxFlag = nil
        end
        self.selectNumLb:setString(getlocal("ac_redbagback_lb3",{num,maxNum}))
    end
end

function serverSeaWarTeamSkillPanel:refreshSkillIcon()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    for k,v in pairs(self.iconArrowList) do
        v:setVisible(serverSeaWarTeamVoApi:getSkillSelected(k))
    end
    self:refreshSkillInfo()
    self:refreshSelectNum()
end

function serverSeaWarTeamSkillPanel:refreshSkillInfo()
    local key = "s"..self.selectId
    -- self.selectNameLb:setString(serverSeaWarTeamVoApi:getSkillNameStr(key))
    self.selectDescLb:setString(serverSeaWarTeamVoApi:getSkillDescStr(key))
    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_skillIcon_"..key..".png")
    self.selectIcon:setDisplayFrame(frame)
    self.selectIcon:setVisible(true)
    -- self.selectNameLb:setVisible(true)
    self.selectDescLb:setVisible(true)
    self.nullSelectLb:setVisible(false)
    if allianceVoApi:checkIsAllianceManager() == true then
        if self.operateType == 1 then
            if self.selectItem then
                self.selectItem:setVisible(true)
                self.selectItem:setEnabled(serverSeaWarTeamVoApi:getSkillSelected(key)==false)
            end
            if self.cancelItem then
                self.cancelItem:setEnabled(serverSeaWarTeamVoApi:getSkillSelected(key)==true)
                self.cancelItem:setVisible(true)
            end
        end

        if self.operateType == 2 then
            if self.useItem then
                local skillCfg = serverSeaWarTeamVoApi:getSkillCfg(key)
                if skillCfg.isActive == 1 then
                    self.useItem:setEnabled(serverSeaWarTeamVoApi:getSkillSelected(key)==true)
                    self.useItem:setVisible(true)
                else
                    self.useItem:setEnabled(false)
                    self.useItem:setVisible(false)
                end
            end
        end
    end
end

function serverSeaWarTeamSkillPanel:getCellH(idx)
    local iconW=100
    local addH=50
    local itemH=iconW+addH
    local hnum=4
    local cfg=self.skillList[idx]
    local bkgH=50+math.ceil(SizeOfTable(cfg)/hnum)*(itemH+G_getLS(10,20))
    return bkgH,iconW,addH,itemH,hnum,cfg
end

function serverSeaWarTeamSkillPanel:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, self.tvH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function clickHandler(p1,p2,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                print("tag == ",tag)
                self:selectSkillIcon(tag)
            end
        end

        local len=#self.skillList
        local sy=self.tvH
        local skillId = 0
        for i=1,len,1 do
            local bkgH,iconW,addH,itemH,hnum,skillCfg=self:getCellH(i)

            local cellBkg=G_addScale9Sp(cell, ccp(5,sy), "newUI_bkg9.png", CCRect(12,15,1,1), CCSizeMake(self.conW-10, bkgH), {anchorCcp=ccp(0,1)} )
            local titleBkg=G_addSp(cellBkg, ccp(0, G_getH(cellBkg)-5), "seaWar_skill_titleBkg"..i..".png", {anchorCcp=ccp(0,1), childNum=1})
            G_addLb(titleBkg, ccp(5, G_getH(titleBkg)*0.5+5), getlocal("serverSeaWarTeam_skill_title"..i), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

            local cfgLen = SizeOfTable(skillCfg)
            for i=1,cfgLen,1 do
                local aidx=i%hnum==0 and hnum or i%hnum
                local bidx=math.ceil(i/hnum)
                local sx=25+(aidx-1)*(iconW+20)
                local sy=G_getH(cellBkg)-addH-bidx*(itemH+G_getLS(10,20))
                skillId = skillId + 1
                local key = "s"..skillId
                local cfg = skillCfg[key]
                if cfg then
                    local icon=G_addSp(cellBkg, ccp(sx, sy+addH+G_getLS(10,20)), "seaWar_skillIcon_"..key..".png", {tag=skillId,layerNum=self.layerNum,touchNum=3,callFun=clickHandler,anchorCcp=ccp(0,0), childNum=2})
                    icon:setScale((iconW)/G_getW(icon))

                    local iconBg = G_addSp(cellBkg, ccp(G_getPx(icon)+iconW/2, G_getPy(icon)+iconW/2), "seaWar_skillIcon_bg"..cfg.showType..".png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=1})
                    iconBg:setScale(iconW/G_getW(iconBg))

                    local selectSp = G_addSp(cellBkg, ccp(G_getPx(iconBg),G_getPy(iconBg)), "seaWar_skillSelect.png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=3})
                    selectSp:setScale(iconBg:getScale())
                    selectSp:setVisible(false)

                    G_addWrapLb(cellBkg, ccp(G_getPx(icon)+G_getW(icon)/2,G_getPy(icon)-5), serverSeaWarTeamVoApi:getSkillNameStr(key), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

                    local checkSp = G_addSp(cellBkg, ccp(sx+iconW-12, G_getPy(icon)+12), "newUI_select1.png", {scale=0.6,noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=3})
                    checkSp:setVisible(serverSeaWarTeamVoApi:getSkillSelected(key))

                    checkSp.selectSp = selectSp
                    self.iconArrowList[key] = checkSp

                    if cfg.isActive == 1 then
                        local energyBg = G_addSp(cellBkg, ccp(G_getPx(icon)+G_getW(icon)/2,G_getPy(checkSp)), "seaWar_skillEnergyBg.png", {noTouch=false,anchorCcp=ccp(0.5,0.5), childNum=5})
                        G_addLb(energyBg, getCenterPoint(energyBg), cfg.needEnergy, 16, {fColor=G_newGoldColor,childNum=2, anchorCcp=ccp(0.5,0.5)})
                    end
                end
            end
            sy=sy-G_getH(cellBkg)-5
        end

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function serverSeaWarTeamSkillPanel:refreshSkillIconSpSelect()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self:checkLayerValid() == false then
        do return end
    end
    local skillKey = "s"..self.selectId
    local targetIconSp = nil
    if self.operateType == 1 then
        if self.iconArrowList and self.iconArrowList[skillKey] then
            targetIconSp = self.iconArrowList[skillKey]
        end
    else
        if self.skillIconTb and self.skillIconTb[skillKey] then
            targetIconSp = self.skillIconTb[skillKey]
        end
    end
    if self.selectSp then
        self.selectSp:setVisible(false)
    end
    if targetIconSp and targetIconSp.selectSp then
        targetIconSp.selectSp:setVisible(true)
        self.selectSp = targetIconSp.selectSp
    end
end


