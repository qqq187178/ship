
heroInfoDialog={}

function heroInfoDialog:new(heroVo, isDisplay, gotoFun, refreshFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.gotoFun=gotoFun
    nc.heroVo=heroVo
    nc.refreshFun=refreshFun
    nc.isDisplay=isDisplay -- 是否为图鉴展示用
    return nc
end

function heroInfoDialog:init(layerNum)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end


    self.refreshListener = function(event, data)
        self:refresh()
    end
    eventDispatcher:addEventListener("heroAdjutant.inif.refresh", self.refreshListener)
    
    self:initTableView()
    return self.bgLayer
end

function heroInfoDialog:dispose()
    if self.refreshListener then
        eventDispatcher:removeEventListener("heroAdjutant.inif.refresh", self.refreshListener)
        self.refreshListener = nil
    end
end

function heroInfoDialog:initTableView()
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)

    if self.isDisplay==nil then
        self.heroVo=heroVoApi:getHeroByHid(self.heroVo.hid)
    end
    local bkgSy=self:initTop()
    self:initMid(bkgSy)
    self:initBottom()
end

function heroInfoDialog:initTop()
    local hid = self.heroVo.hid
    local sid = heroListCfg[hid].fusionId
    local productOrder = self.heroVo.productOrder

    local bkgSy=G_SH-300
    local heroBkg=heroVoApi:getHeroIcon2(hid, productOrder, self.panel, nil, self.isDisplay and self.heroVo)
    heroBkg:setAnchorPoint(ccp(0.5,0.5))
    heroBkg:setPosition(G_SW*0.5, bkgSy)
    
    if self.isDisplay==true then
        return bkgSy
    end

    local lSp=G_addSp(self.panel, ccp(G_getPx(heroBkg)-G_getW(heroBkg)*0.5, G_getPy(heroBkg)-10), "hero_info_line.png", {anchorCcp=ccp(1,0.5), childNum=0})
    local rSp=G_addSp(self.panel, ccp(G_getPx(heroBkg)+G_getW(lSp)+G_getW(heroBkg)*0.5, G_getPy(heroBkg)-10), "hero_info_line.png", {anchorCcp=ccp(0,0.5), childNum=0})
    rSp:setScaleX(-1)


    local lbP=ccp(G_SW*0.5, G_getPy(heroBkg)+G_getH(heroBkg)*0.5+25)
    if self.heroVo.productOrder<=heroFeatCfg.fusionLimit then
        local soulNum=heroVoApi:getSoulNumListBySid(sid)
        G_addLb(self.panel, lbP, getlocal("soulNum",{soulNum}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    elseif self.isDisplay ~= true and heroVoApi:isHeroMaxLv(hid, productOrder) and productOrder<heroVoApi:getHeroMaxProduct() then
        G_addWrapLb(self.panel, lbP, getlocal("hero_honor_breakToLvlup"), G_getLS(22,18), 300, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    end

    local maxNum,per,curNum = heroVoApi:getHeroLeftExp(self.heroVo)  
    local timeStr=curNum.."/"..maxNum
    if curNum>=maxNum then
        timeStr=""
    end
    local proBkgSp,proSp,proLb=G_addPro(self.panel, ccp(0,0), "hero_info_pro.png", "hero_info_proBkg.png", curNum, maxNum, {anchorCcp=ccp(0.5,0.5), proStr=timeStr})
    proBkgSp:setPosition(G_SW*0.5-G_getW(proBkgSp)*0.5+10, G_getPy(heroBkg)-G_getH(heroBkg)*0.5-15)
    G_addLb(proBkgSp, ccp(-5, G_getH(proBkgSp)*0.5), getlocal("newUI_hero_desc_exp"), 20, {anchorCcp=ccp(1,0.5)})

    local function heroOperationFun()
        if self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder] then
            if base.bs==1 then
                local function showUpgrade2()
                    require "luascript/script/game/scene/gamedialog/heroDialog/heroUpgrade2Dialog"
                    local td=heroUpgrade2Dialog:new()
                    td:init(self.heroVo,self,self.layerNum+1)
                end
                showUpgrade2()
                
            else
                require "luascript/script/game/scene/gamedialog/heroDialog/heroUpgradeDialog"
                local td=heroUpgradeDialog:new(self.heroVo,self,self.layerNum+1)

                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroUpgrade"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        else
            if(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo))then
                if self.gotoFun then
                    self.gotoFun()
                end
            else
                if self.heroVo.productOrder>=math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("throughMaxLv"),30)
                    return
                end
                require "luascript/script/game/scene/gamedialog/heroDialog/heroBreakthroughDialog"
                local td=heroBreakthroughDialog:new(self.heroVo,self,self.layerNum+1)

                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroBreakthrough"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        end
    end

    local btnStr = getlocal("breakthrough")
    if self.heroVo.level<heroCfg.heroLevel[self.heroVo.productOrder] then
        btnStr = getlocal("upgradeBuild")
    end

    -- 将领突破到红色品质不能再突破的的时候隐藏突破按钮
    if self.heroVo.level>=heroCfg.heroLevel[self.heroVo.productOrder] and not(heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo)) and self.heroVo.productOrder>=math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4) then
    else
        G_addBtn(self.panel, self.layerNum, ccp(G_SW*0.5, G_getPy(proBkgSp)-50), btnStr, "newUI_btn4.png", "newUI_btn4.png", heroOperationFun, {anchorCcp=ccp(0.5,0.5)})

        -- if heroVoApi:checkHeroCanUpgrade(self.heroVo.hid)==true or heroVoApi:checkIfWaitToHonored(self.heroVo) == true then
        --     G_addSp(self.panel, posTb, "IconTip.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=1.3})
        -- end
    end
    return bkgSy
end

function heroInfoDialog:initMid(bkgSy)
    local atb=heroVoApi:getAddBuffTb(self.heroVo)
  
    local tb={atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
              hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
              hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
              eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
              cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
              res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
              first={icon="positiveHead.png",lb={getlocal("firstValue"),}},
              critDmg={icon="skill_110.png",lb={getlocal("property_critDmg"),}},
              decritDmg={icon="skill_111.png",lb={getlocal("property_decritDmg"),}},
             }
    self.adTb = {}
    for k,v in pairs(heroListCfg[self.heroVo.hid].heroAtt) do
        table.insert( self.adTb, k )
    end

    local equipOpenLv=base.heroEquipOpenLv or 30
    if self.isDisplay ~= true and base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv then
        local newAllAttList={}
        self.equipAttList,newAllAttList = heroEquipVoApi:getAttListByHid(self.heroVo.hid,nil,self.heroVo.productOrder)
        for k,v in pairs(newAllAttList) do
            local ifHas = false
            for kk,vv in pairs(self.adTb) do
                if vv==v.key then
                    ifHas=true
                    break
                end
            end
            if ifHas==false then
                table.insert( self.adTb, v.key )
            end
        end
        self.lbTb2={}
        self:initAdjutant(bkgSy)
    end

    if self.isDisplay ~= true and heroAdjutantVoApi:isOpen() == true and heroAdjutantVoApi:isCanEquipAdjutant(self.heroVo) then
        local adjAttTb
        adjAttTb, self.adjAttTb = heroAdjutantVoApi:getExtraProperty(self.heroVo.hid, 1)
        for k, v in pairs(adjAttTb) do
            local ifHas = false
            for kk, vv in pairs(self.adTb) do
                if vv == v.key then
                    ifHas = true
                    break
                end
            end
            if ifHas == false then
                table.insert(self.adTb, v.key)
            end
        end
        if self.lbTb2 == nil then
            self.lbTb2 = {}
        end
    end
    self.lbTb1={}

    local fsize = 50
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=40
    end
    local xOffset = 0
    if G_getCurChoseLanguage() =="nl" then
        xOffset=10
    end

    local sy=G_SH-520
    local bkgSp=G_addScale9Sp(self.panel, ccp(5, sy), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW-10, 200), {anchorCcp=ccp(0, 1)})
    for i=1,#self.adTb do  
        local attackSp = CCSprite:createWithSpriteFrameName(tb[self.adTb[i]].icon)
        if self.adTb[i]=="first" then
            attackSp=GetBgIcon(tb[self.adTb[i]].icon,nil,nil,55)
            attackSp:setOpacity(0)
        end
        local iconScale= 36/attackSp:getContentSize().width
        attackSp:setAnchorPoint(ccp(0,0.5))
        local width=i%2
        local chanWidth=230
        if width==0 then
            width=2
            chanWidth=chanWidth+30
        end
        local posTb=ccp(-180+chanWidth*width-xOffset,G_getH(bkgSp)-math.ceil(i/2)*39+18)
        attackSp:setPosition(posTb)
        bkgSp:addChild(attackSp,2)
        attackSp:setScale(iconScale)

        if self.adTb[i]=="first" then
            local iconBkg=G_addSp(bkgSp, posTb, "blueBg.png", {anchorCcp=ccp(0,0.5), scale=0.36, childNum=3})
            local icon=G_addSp(bkgSp, ccp(posTb.x+3, posTb.y), tb[self.adTb[i]].icon, {anchorCcp=ccp(0,0.5), childNum=4})
            icon:setScale(30/G_getW(icon))
        end

        local strLb1=GetTTFLabel(tb[self.adTb[i]].lb[1],fsize)
        if self.adTb[i]=="first" then
            strLb1=GetTTFLabel(tb[self.adTb[i]].lb[1],fsize)
        end
        strLb1:setColor(G_attributeColor)
        strLb1:setAnchorPoint(ccp(0,0.5))
        strLb1:setPosition(ccp(attackSp:getContentSize().width+10,attackSp:getContentSize().height/2))
        attackSp:addChild(strLb1)

        local strLb2
        if atb[self.adTb[i]] then
          strLb2=GetTTFLabel("+"..atb[self.adTb[i]].."%",fsize)
          strLb2:setAnchorPoint(ccp(0,0.5))
          strLb2:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
          attackSp:addChild(strLb2)
          self.lbTb1[i]=strLb2
          -- strLb2:setColor(G_ownedColor)
        end

        local strLb3, lb3Value
        local equipOpenLv=base.heroEquipOpenLv or 30
        if self.isDisplay ~= true and base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv and self.equipAttList and SizeOfTable(self.equipAttList) then
            if self.equipAttList[self.adTb[i]] then
                strLb3=GetTTFLabel("+"..self.equipAttList[self.adTb[i]].value.."%",fsize)
                if self.adTb[i]=="first" then
                    strLb3=GetTTFLabel("+"..self.equipAttList[self.adTb[i]].value,fsize)
                end
                strLb3:setAnchorPoint(ccp(0,0.5))
                if strLb2 then
                    strLb3:setPosition(ccp(strLb2:getPositionX()+strLb2:getContentSize().width+5,attackSp:getContentSize().height/2))
                else
                    strLb3:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
                end
                attackSp:addChild(strLb3)
                self.lbTb2[i]=strLb3
                strLb3:setColor(G_ownedColor)
                lb3Value = self.equipAttList[self.adTb[i]].value

            end
        end
        if self.isDisplay ~= true and heroAdjutantVoApi:isOpen() == true and heroAdjutantVoApi:isCanEquipAdjutant(self.heroVo) then
            if self.adjAttTb[self.adTb[i]] then
                if lb3Value then
                    strLb3:setString("+" .. lb3Value + self.adjAttTb[self.adTb[i]] .. "%")
                    if self.adTb[i] == "first" then
                        strLb3:setString("+" .. lb3Value + self.adjAttTb[self.adTb[i]])
                    end
                else
                    strLb3=GetTTFLabel("+"..self.adjAttTb[self.adTb[i]].."%",strSize2)
                    if self.adTb[i]=="first" then
                        strLb3=GetTTFLabel("+"..self.adjAttTb[self.adTb[i]],20/iconScale)
                    end
                    strLb3:setAnchorPoint(ccp(0,0.5))
                    txtWidth=txtWidth+strLb3:getContentSize().width*iconScale+5
                    attackSp:addChild(strLb3)
                    self.lbTb2[i]=strLb3
                    strLb3:setColor(G_ColorGreen)
                end
            end
        end
    end
end

function heroInfoDialog:initAdjutant(bkgSy)
    local scale=0.5
    local aw=273*scale
    local ah=341*scale
    local posTb={ccp(5+aw*0.5, bkgSy+ah*0.5-20), ccp(G_SW-5-aw*0.5, bkgSy+ah*0.5-20), ccp(5+aw*0.5, bkgSy-ah*0.5-35), ccp(G_SW-5-aw*0.5, bkgSy-ah*0.5-35)}
    local adjData = heroAdjutantVoApi:getAdjutant(self.heroVo.hid)
    local adjIconStartPosX
    local adjIconScapeW = 20
    for i = 1, 4 do
        local adjId, adjActivateState, adjCurLv, adjIconCallFunc
        if adjData and adjData[i] then
            if adjData[i][1] == 1 then
                  adjActivateState = true
                  adjIconCallFunc = function()
                      heroAdjutantVoApi:showAdjutantInfoDialog(self.layerNum + 1, self.heroVo, self)
                  end
            end
            if adjData[i][3] then
                adjId = adjData[i][3]
                adjCurLv = adjData[i][4]
                adjIconCallFunc = function()
                    heroAdjutantVoApi:showInfoSmallDialog(self.layerNum + 1, {adjId, adjCurLv, 3, self.heroVo, i})
                end
            end
        end
        local needStarLv = heroAdjutantVoApi:getAdjutantCfg().needHeroStar[i]
        if (not adjActivateState) and self.heroVo.productOrder >= needStarLv then
            adjIconCallFunc = function()
                heroAdjutantVoApi:showAdjutantInfoDialog(self.layerNum + 1, self.heroVo, self)
            end
        end
        local adjIcon = heroAdjutantVoApi:getAdjutantIcon(adjId, adjActivateState, true, adjIconCallFunc, true, i)
        adjIcon:setScale(scale)
        if adjIconStartPosX == nil then
            adjIconStartPosX = (G_VisibleSizeWidth - (adjIcon:getContentSize().width * adjIcon:getScale() * 4 + (4 - 1) * adjIconScapeW)) / 2
        end
        adjIcon:setAnchorPoint(ccp(0.5, 0.5))
        adjIcon:setPosition(posTb[i])
        adjIcon:setTouchPriority( - (self.layerNum - 1) * 20 - 4)
        adjIcon:setTag(30000 + i)
        self.panel:addChild(adjIcon)
        if adjId and adjCurLv then
            heroAdjutantVoApi:setAdjLevel(adjIcon, adjId, adjCurLv)
        else
            local tipsStr, tipsLabelColor
            if adjActivateState == true then --可装配
                tipsStr = getlocal("skill_equip_empty2")
                tipsLabelColor = G_ColorGreen
            else
                if self.heroVo.productOrder >= needStarLv then --可激活
                    tipsStr = getlocal("heroAdjutant_activateTips")
                    tipsLabelColor = G_ColorGreen
                else --将领星级达到x星可解锁
                    tipsStr = getlocal("heroAdjutant_starUnlockTips", nil, {needStarLv})
                    tipsLabelColor = G_ColorRed
                end
            end
            local tipsLabel = GetTTFLabelWrap(tipsStr, G_getLS(32,26), CCSizeMake(adjIcon:getContentSize().width - 6, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
            tipsLabel:setPosition(adjIcon:getContentSize().width / 2, 90)
            tipsLabel:setColor(tipsLabelColor)
            adjIcon:addChild(tipsLabel)
        end
    end
end

function heroInfoDialog:initBottom()
    local bkgSp=G_addScale9Sp(self.panel, ccp(0, 0), "hero_info_bkg2.png", CCRect(320, 80, 1, 1), CCSizeMake(G_SW, G_is5x(412,200)), {anchorCcp=ccp(0, 0)})
    -- G_addScale9Sp(self.panel, ccp(0, 45), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW-10, G_is5x(322,100)), {anchorCcp=ccp(0, 0), childNum=0})

    G_addLb(bkgSp, ccp(G_SW*0.5, G_getH(bkgSp)-10), getlocal("plane_skill_info"), 20, {anchorCcp=ccp(0.5,1)})

    local sbSkillNum=SizeOfTable(heroListCfg[self.heroVo.hid].skills)
    local nbSkillNum=0
    
    if heroVoApi:heroHonorIsOpen()==true and self.heroVo and self.heroVo.hid and self.isDisplay ~= true then
        nbSkillNum=#heroVoApi:getUsedRealiseSkill(self.heroVo.hid)
    end

    local function skillLvUpFun(a,b,tag)
        require "luascript/script/game/scene/gamedialog/heroDialog/heroSkillUpgradeDialog"
        local td = heroSkillUpgradeDialog:new()
        local sid=heroListCfg[self.heroVo.hid].skills[tag][1]
        td:init(self.heroVo, sid, self.layerNum+1, self, tag) 
    end

    local function skillResetFun(a,b,tag)
        heroVoApi:showHeroRealiseDialog(self.heroVo,self.layerNum+1,self)
    end

    local function skillInfoFun(a,b,tag)
        skillLvUpFun(a,b,tag)
    end

    local oldW=100
    local iconW=100
    local sy=G_getH(bkgSp)-80
    local lx=120
    local mix=50
    local posTb={ccp(lx, sy), ccp(lx+iconW+mix, sy), ccp(lx+(iconW+mix)*2, sy), ccp(lx, sy-iconW-mix), ccp(lx+iconW+mix, sy-120), ccp(lx+(iconW+mix)*2, sy-120)}
    local skillLen = sbSkillNum+nbSkillNum

    if G_is5x(true,false)==false then
        iconW=80
        sy=G_getH(bkgSp)*0.5+50
        lx=30
        mix=20
        posTb={ccp(lx, sy), ccp(lx+iconW+mix, sy), ccp(lx+(iconW+mix)*2, sy), ccp(lx+(iconW+mix)*3, sy), ccp(lx+(iconW+mix)*4, sy+35), ccp(lx+(iconW+mix)*5, sy+35)}
    end

    local scale=iconW/100
    for i=1,skillLen do
        if i<=sbSkillNum then
            local sid=heroListCfg[self.heroVo.hid].skills[i][1]
            local lvStr,value,isMax,skillLv = heroVoApi:getHeroSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder,nil,nil,nil,self.isDisplay == true and self.heroVo or nil)
            local iconPic = heroVoApi:getSkillIconBySid(sid)
            local iconSp=G_addSp(bkgSp, posTb[i], iconPic, {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=2, callFun=skillInfoFun, tag=i, scale=scale})
            G_addLb(iconSp, ccp(oldW-5, oldW-5), lvStr, 22, {anchorCcp=ccp(1,1)})
            if(isMax~=true)then
                G_addSp(iconSp, ccp(oldW+5, -5), "hero_info_skill_levelup.png", {anchorCcp=ccp(1,0), layerNum=self.layerNum, touchNum=3, callFun=skillLvUpFun, tag=i})
            end

            if i>self.heroVo.productOrder then
                local maskBkg=G_addScale9Sp(bkgSp, posTb[i], "BlackAlphaBg.png", CCRect(19, 19, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0,1)} )
                G_addWrapLb(maskBkg, ccp(2,G_getH(maskBkg)*0.5), getlocal("starUnlock",{i}), G_getLS(20,16), iconW-4, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorRed})
            end
        else
            local pos=ccp(posTb[i].x, posTb[i].y-35)
            local sid=self.heroVo.honorSkill[i-sbSkillNum][1]
            local lvStr,value,isMax,skillLv = heroVoApi:getHeroHonorSkillLvAndValue(self.heroVo.hid,sid,self.heroVo.productOrder)
            local iconPic = heroVoApi:getSkillIconBySid(sid)
            local iconSp=G_addSp(bkgSp, pos, iconPic, {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=2, callFun=skillResetFun, tag=i, scale=scale})
            G_addLb(iconSp, ccp(oldW-5, oldW-5), lvStr, 22, {anchorCcp=ccp(1,1)})
            G_addSp(iconSp, ccp(oldW+5, -5), "hero_info_skill_refresh.png", {anchorCcp=ccp(1,0), layerNum=self.layerNum, touchNum=3, callFun=skillResetFun, tag=i})
        end
    end
end

function heroInfoDialog:refresh(adjPoint)
    self:initTableView()
    if self.refreshFun then
        self.refreshFun(self.heroVo)
    end
end

function heroInfoDialog:updateUI(heroVo)
    if self.isDisplay==nil then
        self.heroVo=heroVo
        self:initTableView()
    end
end

