
-- 灭世机甲 部位强化升级界面
mechaPartUpLevelDialog=commonDialog:new()

function mechaPartUpLevelDialog:new(mechaId,operateCallBack,mp)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mechaId = mechaId
    nc.mp = mp -- 部位id
    nc.direct = 1 -- 默认显示第一个方向
    nc.layerTb = {}
    nc.operateFlag = nil
    nc.operateCallBack = operateCallBack

    G_ap("public/mecha/mechaImage_partUp_"..mechaId)
    G_ap("public/mecha/mechaImage_partUp_effUp")
    return nc
end

function mechaPartUpLevelDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    G_rp("public/mecha/mechaImage_partUp_"..self.mechaId)
    G_rp("public/mecha/mechaImage_partUp_effUp")

    self = nil

    G_rj("public/mecha/mecha_partUpBg2.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
end

function mechaPartUpLevelDialog:close()
    if self.operateFlag == true then
        self.operateCallBack()
    end
    self:close2()
end

function mechaPartUpLevelDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaPartUpLevelDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.contentBg and G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_partUpBg2.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "mecha_partUp_info", {clickHandler=clickInfoHandler,touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    -- 是否显示进阶界面
    self.isGrade = mechaVoApi:checkPartUpCanGrade(self.mechaId,self.mp)

    if G_isNull(self.titleLabel) == false then
        self.titleLabel:setString(self.isGrade == true and getlocal("mecha_partUp_advance") or getlocal("mecha_func_btn1"))
    end

    self:initBody()
end

function mechaPartUpLevelDialog:initBody()
    G_addSp(self.contentBg, ccp(331,G_SH-445), "mecha_partUp_part"..self.mp.."_"..self.mechaId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    self.partEffSp = G_addSp(self.contentBg, ccp(G_SW/2,G_SH-445), "mecha_partUp_effUp1.png", {scale=2, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
    G_setBlendFunc(self.partEffSp, GL_SRC_ALPHA, GL_ONE)
    self.partEffSp:setOpacity(0)
    if self.isGrade == false then
        self:initDirectBtn()
    end
    self:initBottomContent()
end

function mechaPartUpLevelDialog:initDirectBtn()

    if self.partBtnLayer and G_isNull(self.partBtnLayer) == false then
        self.partBtnLayer:removeFromParentAndCleanup(true)
        self.partBtnLayer = nil
    end

    self.partBtnLayer=CCLayer:create()
    self.partBtnLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.partBtnLayer:setAnchorPoint(ccp(0,0))
    self.partBtnLayer:setPosition(0,0)
    self.contentBg:addChild(self.partBtnLayer, 2)

    local directSpTb = {}
    local function refreshIconSp(direct, flag)
        local bgSp = directSpTb[direct]
        if G_isNull(bgSp) == false then
            G_changeSprite(bgSp, "mecha_partUp_circle"..flag..".png")
            local iconSp = tolua.cast(bgSp:getChildByTag(101),"CCSprite")
            if iconSp then
                G_changeSprite(iconSp, "mecha_partUp_fun"..direct..flag..".png")
            end
            local lineSp = tolua.cast(bgSp:getChildByTag(102),"CCSprite")
            if lineSp then
                G_changeSprite(lineSp, "mecha_partUp_line"..flag..".png")
            end
        end
    end

    local function clickDirectHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local new = tag - 10
        if self.direct ~= new then
            refreshIconSp(self.direct, 1)
            self.oldDirect = self.direct
            self.direct = new
            refreshIconSp(self.direct, 2)
            self:showSelectLayer()
        end
    end

    self.directBar = {}
    self.directBarLb = {}
    local directList = mechaVoApi:getPartUpCfg(self.mechaId, self.mp)
    local posTb = {ccp(76,G_SH-237),ccp(54,G_SH-513),ccp(570,G_SH-300),ccp(578,G_SH-553)}
    for k,v in pairs(directList) do
        local flag = self.direct == k and 2 or 1
        local partIconBg = G_addSp(self.partBtnLayer, posTb[k], "mecha_partUp_circle"..flag..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})
        G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partUp_fun"..k..flag..".png", {tag=101, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local touchSp = G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partUp_circle"..flag..".png", {tag=10+k,layerNum=self.layerNum, touchNum=6, callFun=clickDirectHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
        touchSp:setVisible(false)
        directSpTb[k] = partIconBg

        local lineSp = G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partUp_line"..flag..".png", {tag=102, noTouch=true, anchorCcp=ccp(0,1), childNum=-1})
        if k == 2 then
            lineSp:setAnchorPoint(ccp(0,0))
            lineSp:setFlipY(true)
        elseif k == 3 then
            lineSp:setAnchorPoint(ccp(1,1))
            lineSp:setFlipX(true)
        elseif k == 4 then
            lineSp:setAnchorPoint(ccp(1,0))
            lineSp:setFlipX(true)
            lineSp:setFlipY(true)
        end
        lineSp:setPosition(getCenterPoint(partIconBg))

        local bar = AddProgramTimer(self.partBtnLayer,ccp(posTb[k].x + 5*(k>3 and -1 or 1), posTb[k].y-G_getH(partIconBg)/2-5),211,222,nil,"mecha_partUp_barBg2.png","mecha_partUp_bar2.png",233,nil,nil,nil,nil,1)
        bar:setPercentage(0)
        self.directBar[k] = bar
        
        local barLb = G_addWrapLb(self.partBtnLayer, ccp(posTb[k].x, G_getPy(bar)-10), "", G_getLS(20,16), 100, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        self.directBarLb[k] = barLb

        self:refreshBar(k)
    end
end

-- function mechaPartUpLevelDialog:initSkillList()
--     local posY = 315
--     self.skillListCfg = mechaVoApi:getPartUpAdvanceCfg(self.mechaId,self.mp,"skill")
--     local skillMaxNum = #self.skillListCfg
--     local posXTb = G_getIconSequencePosx(2,105,G_SW/2,skillMaxNum)

--     self.skillIdx = 1
--     local selectSp = G_addSp(self.contentBg, ccp(posXTb[self.skillIdx],posY+G_getLS(30,40)), "mecha_partUp_skillSelect.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=8})

--     local function clickSkillHandler(p1,p2,tag)
--         if G_checkClickEnable()==false then
--             do return end
--         else
--             base.setWaitTime=G_getCurDeviceMillTime()
--         end
--         PlayEffect(audioCfg.mouseClick)
--         print("tag == ",tag)
--         local idx = tag - 10
--         if self.skillIdx ~= idx then
--             self.skillIdx = idx
--             if G_isNull(selectSp) == false then
--                 selectSp:setPositionX(posXTb[self.skillIdx])
--             end
--         else
--             mechaVoApi:showPartUpSkillDetailSD(self.layerNum+1,self,self.skillListCfg[self.skillIdx])
--         end
--     end

--     for i,skillKey in pairs(self.skillListCfg) do
--         G_addSp(self.contentBg, ccp(posXTb[i],posY+G_getLS(30,40)), mechaVoApi:getPartUpSkillIconPic(skillKey), {tag=10+i, layerNum=self.layerNum, touchNum=6, callFun=clickSkillHandler, anchorCcp=ccp(0.5,0), childNum=6})
--         G_addWrapLb(self.contentBg, ccp(posXTb[i],posY+G_getLS(15,20)), mechaVoApi:getPartUpSkillName(skillKey), G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0.5), childNum=7, lbType="center", lbTypeV="center"})
--     end

--     local tipBgSp = G_addSp(self.contentBg, ccp(G_SW/2,posY+G_getLS(30,40)+102), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=9})
--     tipBgSp:setScaleX(G_SW / G_getW(tipBgSp))
--     G_addWrapLb(self.contentBg, ccp(G_getPx(tipBgSp),G_getPy(tipBgSp)+G_getH(tipBgSp)/2), getlocal("mecha_partUp_prompt2"), G_getLS(22,18), 500, {fColor=G_subTitleColor, anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center"})
-- end

function mechaPartUpLevelDialog:initBottomContent()
    self.bottomBg = G_addSp_noPlist(self.contentBg, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, 0), {anchorCcp=ccp(0.5, 0), childNum=5})
    local bgWidth, bgHeight = G_getW(self.bottomBg), G_getH(self.bottomBg)
    self.subTitleLb = G_addWrapLb(self.bottomBg, ccp(bgWidth/2,bgHeight-20), (self.isGrade == true and getlocal("mecha_partUp_advance") or getlocal("mecha_func_btn1")), G_getLS(24,20), 210, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    self:showSelectLayer()
end

function mechaPartUpLevelDialog:showSelectLayer()

    if self.oldDirect and self.layerTb[self.oldDirect] then
        self.layerTb[self.oldDirect]:setPositionX(-99999)
        self.layerTb[self.oldDirect]:setVisible(false)
    end

    local layer = self.layerTb[self.direct]
    if layer == nil then
        layer = CCLayer:create()
        layer:setPosition(0,0)
        self.bottomBg:addChild(layer, 4)
        self.layerTb[self.direct] = layer

        self:initUpgradeContent(layer, self.direct)
    end

    layer:setPositionX(0)
    layer:setVisible(true)
end

function mechaPartUpLevelDialog:getBottomStrList(direct)
    local bRet = {}
    if self.isGrade == true then
        local cfg = mechaVoApi:getPartUpAdvanceCfg(self.mechaId,self.mp,"attr")
        for k,v in pairs(cfg) do
            table.insert(bRet, {getlocal("property_"..k), 0, v})
        end
        local str1 = getlocal("plane_power")
        local str2 = mechaVoApi:getPartUpPowerOfDirect(self.mechaId,self.mp,direct)
        local num = mechaVoApi:getMechaCompletePartUp(self.mechaId) + 1
        if num > 5 then
            num = 5
        end
        local str3 = str2 + mechaVoApi:getPartUpAdvanceCfg(self.mechaId,num,"strength")
        table.insert(bRet, {str1, str2, str3})
    else
        local curLv = mechaVoApi:getPartUpDirectLv(self.mechaId,self.mp,direct)
        local nextLv = curLv + 1
        local maxLv = mechaVoApi:getPartUpDirectMaxLv(self.mechaId,self.mp,direct)
        local str1 = getlocal("mecha_partUp_directSchedule",{getlocal("mecha_partUp_direct"..direct)})
        local curPercent = curLv / maxLv
        local str2 = curPercent == 0 and curPercent or (curPercent * 100) .. "%"
        local str3 = ((nextLv / maxLv) * 100) .. "%"
        table.insert(bRet, {str1, str2, str3})
        -- 用1级的配置来遍历，因为1级的配置肯定是非空的
        local tmpLvCfg = mechaVoApi:getPartUpDirectCfg(self.mechaId,self.mp,direct)[1]
        local curLvCfg = mechaVoApi:getPartUpDirectCfg(self.mechaId,self.mp,direct)[curLv]
        local nextLvCfg = mechaVoApi:getPartUpDirectCfg(self.mechaId,self.mp,direct)[nextLv]
        local sortIdx = {dmgrate=1,hprate=2,spValue=3}
        local tmp = {}
        for k,v in pairs(tmpLvCfg.attr1) do
            str1 = mechaVoApi:getPartUpAttKeyName(k,self.mechaId)
            str2 = curLvCfg == nil and 0 or mechaVoApi:formatUpgradeAtt(curLvCfg.attr1[k],k)
            str3 = nextLvCfg == nil and 0 or mechaVoApi:formatUpgradeAtt(nextLvCfg.attr1[k],k)
            table.insert(tmp, {str1, str2, str3, k})
        end
        local function sortFunc(a, b)
            if a and b and a[4] and b[4] then
                return sortIdx[a[4]] < sortIdx[b[4]]
            end
            return false
        end
        table.sort(tmp, sortFunc)
        for k,v in pairs(tmp) do
            table.insert(bRet, v)
        end
        str1 = getlocal("plane_power")
        str2 = mechaVoApi:getPartUpPowerOfDirect(self.mechaId,self.mp,direct,curLv)
        str3 = mechaVoApi:getPartUpPowerOfDirect(self.mechaId,self.mp,direct,nextLv)
        table.insert(bRet, {str1, str2, str3})
    end
    return bRet
end

function mechaPartUpLevelDialog:initUpgradeContent(layer, direct)

    local bgWidth, bgHeight = G_getW(self.bottomBg), G_getH(self.bottomBg)
    local posY = bgHeight - 50
    local attData = self:getBottomStrList(direct)
    local cellHeight = 40
    local isMax = mechaVoApi:checkPartUpDirectLvMax(self.mechaId,self.mp,direct)
    for k,v in pairs(attData) do
        if k % 2 == 1 then
            G_addScale9Sp(layer, ccp(bgWidth/2,posY), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(bgWidth, cellHeight), {anchorCcp=ccp(0.5,1), childNum=1})
        end

        -- local lbType = "left"
        -- if self.isGrade == true then
        --     lbType = "center"
        -- end
        local nameLb = G_addWrapLb(layer, ccp(25,posY-cellHeight/2), v[1], G_getLS(20,16), 330, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})    
        local curValueLb = G_addWrapLb(layer, ccp(G_getPx(nameLb)+G_getW(nameLb)+10,G_getPy(nameLb)), v[2], G_getLS(20,18), 80, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})    
        local arrowSp = G_addSp(layer, ccp(G_getPx(curValueLb)+G_getW(curValueLb)+10, G_getPy(nameLb)), "newUI_arrow2.png", {scale=0.5, noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
        local nextValueLb = G_addWrapLb(layer, ccp(G_getPx(arrowSp)+G_getW(arrowSp)*arrowSp:getScale()+10,G_getPy(nameLb)), v[3], G_getLS(20,18), 80, {fColor=G_ColorEquipGreen,anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})    

        if self.isGrade == false and isMax == true then
            arrowSp:setVisible(false)
            nextValueLb:setPositionX(G_getPx(curValueLb)+G_getW(curValueLb)+10)
            nextValueLb:setString(getlocal("donatePointMax"))
            nextValueLb:setColor(G_ColorEquipGreen)
        end

        posY = posY - cellHeight
    end

    local curLv = mechaVoApi:getPartUpDirectLv(self.mechaId,self.mp,direct)
    local nextLv = curLv + 1
    if isMax == true then
        nextLv = nil
    end
    local costTb = nil
    local btnStr = getlocal("upgrade")
    if nextLv then -- 能升级
        costTb = mechaVoApi:getPartUpDirectCost(self.mechaId,self.mp,direct,nextLv)
    elseif self.isGrade == true then
        costTb = mechaVoApi:getPartUpAdvanceCost(self.mechaId,self.mp)
        btnStr = getlocal("superEquip_btn_one_advance")
    else -- 满级
        btnStr = getlocal("alliance_lvmax")
    end

    local isEnough = true
    if costTb then
        local iconHeight = 70
        if self.isGrade == false then
            iconHeight = 40
        end
        local costBgSp = G_addScale9Sp(layer, ccp(bgWidth/2,70), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(bgWidth, iconHeight+5), {anchorCcp=ccp(0.5,0), childNum=1})
        local costNum = #costTb
        local iconWidth = 100
        if self.isGrade == false then
            iconWidth = 155
        end
        local posXTb = G_getIconSequencePosx(2,iconWidth,bgWidth/2,costNum)
        if self.isGrade == false then
            costBgSp:setOpacity(0)
        else
            costBgSp:setAnchorPoint(ccp(0.5,1))
            costBgSp:setPositionY(posY)
        end
        for k,v in pairs(costTb) do
            local itemSp,itemScale,itemNumLb = G_addItem(costBgSp, self.layerNum, ccp(posXTb[k],G_getH(costBgSp)/2), iconHeight, v, {touchNum=6, numSize=18, anchorCcp=ccp(0.5,0.5), isShowNum=true, isHideInfoPanelNum=true})
            local hasNum = mechaVoApi:getStorePropList(v.key)
            itemNumLb:setString(getlocal("ac_redbagback_lb3",{FormatNumber(hasNum), FormatNumber(v.num)}))
            if hasNum < v.num then
                isEnough = false
                itemNumLb:setColor(G_ColorRedFlower)
            end
            if self.isGrade == false then
                itemSp:setPositionX(posXTb[k]-37)
                itemNumLb:setAnchorPoint(ccp(0,0.5))
                itemNumLb:setPosition(G_getW(itemSp)+10,G_getH(itemSp)/2)
            else
                itemNumLb:setPositionY(2)
                G_addSp(itemNumLb, ccp(G_getW(itemNumLb),G_getH(itemNumLb)/2), "item_numBg.png", {scale=0.85, noTouch=true, anchorCcp=ccp(1,0.5), childNum=-1})
            end
        end
    end

    local function clickUpHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if mechaVoApi:getMechaStatus(self.mechaId) == 3 then
            G_showTipsDialog(getlocal("backstage37024"))
            do return end
        end

        if isEnough == false then
            G_showTipsDialog(getlocal("noenough_prop1"))
            do return end
        end

        local function requestCallBack()
            self.operateFlag = true
            local newGrade = mechaVoApi:checkPartUpCanGrade(self.mechaId,self.mp)
            G_showLoginLoading()
            if self.isGrade == false and newGrade == true then
                self.isGrade = newGrade
                self:showGradeLayer()
            elseif self.isGrade == true then
                self:close()
                G_cancleLoginLoading()
                do return end
            else
                self:refreshBar(direct)
            end
            self:refreshLayer()
            self:showUpEffect()
            G_cancleLoginLoading()
        end
        if self.isGrade == true then
            mechaVoApi:requestPartGrade(requestCallBack,self.mechaId,self.mp)
        else
            mechaVoApi:requestPartUp(requestCallBack,self.mechaId,self.mp,direct)
        end
    end
    local btnItem = G_addBtn(layer, self.layerNum, ccp(bgWidth/2, 35), btnStr, "newUI_btn5.png","newUI_btn5.png", clickUpHandler, {fsize=G_getLS(20,16),textWidth=150, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
    if self.isGrade == false and isMax == true then
        btnItem:setEnabled(false)
    end
end

function mechaPartUpLevelDialog:refreshBar(direct)
    local bar = self.directBar[direct]
    local barLb = self.directBarLb[direct]
    local percent = mechaVoApi:getPartUpDirectPercent(self.mechaId,self.mp,direct)
    if G_isNull(bar) == false then
        bar:setPercentage(percent)
    end
    if G_isNull(barLb) == false then
        local str = percent .. "%"
        -- if percent > 0 then
        --     str = str 
        -- end
        barLb:setString(getlocal("mecha_partUp_direct"..direct).."\n"..str)
    end
end

function mechaPartUpLevelDialog:refreshLayer()
    local layer = self.layerTb[self.direct]
    if G_isNull(layer) == false then
        layer:removeAllChildrenWithCleanup(true)
        self:initUpgradeContent(layer, self.direct)
    end
end

function mechaPartUpLevelDialog:showGradeLayer()
    if self.partBtnLayer and G_isNull(self.partBtnLayer) == false then
        self.partBtnLayer:removeFromParentAndCleanup(true)
        self.partBtnLayer = nil
    end
    if G_isNull(self.titleLabel) == false then
        self.titleLabel:setString(self.isGrade == true and getlocal("mecha_partUp_advance") or getlocal("mecha_func_btn1"))
    end
    if G_isNull(self.subTitleLb) == false then
        self.subTitleLb:setString(self.isGrade == true and getlocal("mecha_partUp_advance") or getlocal("mecha_func_btn1"))
    end
    -- self:initSkillList()
end

function mechaPartUpLevelDialog:showUpEffect()
    if G_isNull(self.partEffSp) == true then
        do return end
    end
    self.partEffSp:stopAllActions()
    local anim = G_getImageSequenceAnimate("mecha_partUp_effUp",1,13,0.1,false)
    local fadeIn = CCFadeIn:create(0.01)
    local fadeOut = CCFadeOut:create(0.01)
    local seq = G_getActionSequence({fadeIn,anim,fadeOut})
    self.partEffSp:runAction(seq)
end

function mechaPartUpLevelDialog:initTableView()
    
end