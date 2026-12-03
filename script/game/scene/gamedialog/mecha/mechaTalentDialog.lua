
-- 灭世机甲 天赋
mechaTalentDialog=commonDialog:new()

function mechaTalentDialog:new(mechaId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mechaId = mechaId
    nc.layerTb = {}

    G_ap("public/mecha/mechaImage_talent")
    G_ap("public/mecha/mechaImage_talent2")
    G_ap("public/mecha/mechaImage_talent3")
    -- G_ap("public/acZzjx/acZzjx")
    return nc
end

function mechaTalentDialog:dispose()

    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/mecha/mechaImage_talent")
    G_rp("public/mecha/mechaImage_talent2")
    G_rp("public/mecha/mechaImage_talent3")
    -- G_rp("public/acZzjx/acZzjx")
    G_rj("public/mecha/mecha_talentBg.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
end

function mechaTalentDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function mechaTalentDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaTalentDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_talentBg.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "mecha_talent_info", {clickHandler=clickInfoHandler,touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    self.selectIdx = 1

    local function refreshItemStatus(idx)
        self.oldSelectIdx = self.selectIdx
        local item1 = tolua.cast(self.contentBg:getChildByTag(self.oldSelectIdx + 10), "LuaCCSprite")
        if item1 then
            local sp = tolua.cast(item1:getChildByTag(100), "CCSprite")
            if sp then
                sp:setVisible(false)
            end
        end
        local item2 = tolua.cast(self.contentBg:getChildByTag(idx + 10), "LuaCCSprite")
        if item2 then
            local sp = tolua.cast(item2:getChildByTag(100), "CCSprite")
            if sp then
                sp:setVisible(true)
            end
        end
    end

    local function clickControlHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idx = tag - 10
        if self.selectIdx ~= idx then
            refreshItemStatus(idx)
            self.selectIdx = idx
            self:showSelectLayer()
        end
    end

    G_addSp(self.contentBg, ccp(G_SW/2,G_SH-390), "mecha_talent_coreBg_"..self.mechaId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addSp(self.contentBg, ccp(G_SW/2,G_SH-390), "mecha_talent_coreIcon_"..self.mechaId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addOneEff(self.contentBg, ccp(G_SW/2,G_SH-390), 10, "mecha_partUp_action", {delay = 0.1, childNum=3, scale=2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local pos = ccp(G_SW/2,G_SH-195)
    local posTb = {pos, ccp(pos.x+160,pos.y-90),ccp(pos.x+160,pos.y-280),ccp(pos.x,pos.y-370),ccp(pos.x-160,pos.y-280),ccp(pos.x-160,pos.y-90)}
    local cfg = mechaVoApi:getCfg("mechaTalent")[self.mechaId]
    for k,v in pairs(cfg) do
        local bgSp = G_addSp(self.contentBg, ccp(posTb[k].x, posTb[k].y), "mecha_talent_iconBorder_"..self.mechaId..".png", {tag=10+k, layerNum=self.layerNum, touchNum=6, callFun=clickControlHandler, anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addSp(bgSp, getCenterPoint(bgSp), "mecha_talent_icon_"..v[1].type..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local selectSp = G_addSp(bgSp, getCenterPoint(bgSp), "mecha_talent_iconSelect.png", {tag=100, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        selectSp:setVisible(k == self.selectIdx)

        G_addSp(bgSp, ccp(108,28), "mecha_talentPos"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
        local lvBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2,5), "mecha_talentLvBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=5})
        lvBgSp:setScaleX(2)
        G_addWrapLb(bgSp, ccp(G_getPx(lvBgSp),G_getPy(lvBgSp)-G_getH(lvBgSp)/2), G_LV()..mechaVoApi:getTalentSkillLv(k), 20, G_getW(lvBgSp)*2, {isBold=true,anchorCcp=ccp(0.5,0.5), childNum=6, lbType="center", lbTypeV="center"})
    end

    self:initBottomContent()

    local function gotoControlHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tmp = self.layerNum
        self:close()
        mechaVoApi:showControlDialog(tmp)
    end
    local btnItem, btnMenu, btnLb = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-195), getlocal("mecha_func_btn4"), "mecha_talent_gotoControl.png","mecha_talent_gotoControl.png", gotoControlHandler, {fsize=G_getLS(20,16),textWidth=115, textPosType=1, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
    btnLb:setPositionY(G_getPy(btnLb)+10)
    G_addSp(btnLb, getCenterPoint(btnLb), "mecha_funcBtn_bg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1.2})

    -- G_addSp(self.contentBg, ccp(G_SW*0.5, 0), "ac_zzjx_contentBg_v1.jpg", {anchorCcp=ccp(0.5, 0), childNum = 0})
end

function mechaTalentDialog:initBottomContent()
    self.bottomBg = G_addSp_noPlist(self.contentBg, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, 0), {anchorCcp=ccp(0.5, 0), childNum=3})
    G_addWrapLb(self.bottomBg, ccp(G_getW(self.bottomBg)/2,G_getH(self.bottomBg)-20), getlocal("skill_detail_title"), G_getLS(22,18), 200, {isBold=true,anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    G_addScale9Sp(self.bottomBg, ccp(G_getW(self.bottomBg)/2,G_getH(self.bottomBg)-50), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(G_getW(self.bottomBg),G_getH(self.bottomBg)-135), {anchorCcp=ccp(0.5,1), childNum=1})
    self:showSelectLayer()
end

function mechaTalentDialog:showSelectLayer()

    if self.oldSelectIdx and self.layerTb[self.oldSelectIdx] then
        self.layerTb[self.oldSelectIdx]:setPositionX(-99999)
        self.layerTb[self.oldSelectIdx]:setVisible(false)
    end

    local layer = self.layerTb[self.selectIdx]
    if layer == nil then
        layer = CCLayer:create()
        layer:setPosition(0,0)
        self.bottomBg:addChild(layer, 4)
        self.layerTb[self.selectIdx] = layer

        self:initSkillContent(layer, self.selectIdx)
    end

    layer:setPositionX(0)
    layer:setVisible(true)
end

function mechaTalentDialog:initSkillContent(layer, idx)
    local cfg = mechaVoApi:getCfg("mechaTalent")[self.mechaId][idx]
    local bgWidth, bgHeight = G_getW(self.bottomBg), G_getH(self.bottomBg)

    local bgSp = G_addSp(layer, ccp(20, bgHeight-50), "mecha_talent_iconBorder_"..self.mechaId..".png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})
    G_addSp(bgSp, getCenterPoint(bgSp), "mecha_talent_icon_"..cfg[1].type..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    local skillPowerStr = getlocal("warAirShip_streng_qd",{FormatNumber(mechaVoApi:getTalentSkillPower(self.mechaId, idx))})
    local skillPowerLb = G_addWrapLb(layer, ccp(G_getPx(bgSp)+G_getW(bgSp)/2,G_getPy(bgSp)-G_getH(bgSp)+8), skillPowerStr, G_getLS(20,16), 150, {fColor=G_newGoldColor, anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top"})
    local curLv = mechaVoApi:getTalentSkillLv(idx)
    local skillNameStr = G_LV() .. curLv .. " " .. mechaVoApi:getTalentSkillNameStr(self.mechaId, idx)
    local skillNameLb = G_addWrapLb(layer, ccp(G_getPx(bgSp)+G_getW(bgSp)+17,G_getPy(bgSp)-12), skillNameStr, G_getLS(22,18), 450, {fColor=ccc3(149,228,255), anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})
    local skillDescStr = mechaVoApi:getTalentSkillDescStr(self.mechaId, idx)
    local skillDescLb = G_addWrapLb(layer, ccp(G_getPx(skillNameLb)+3,G_getPy(skillNameLb)-G_getH(skillNameLb)-G_getLS(15,10)), skillDescStr, G_getLS(20,16), 420, {anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})
    if mechaVoApi:getDeviceCfg(idx, curLv + 1) ~= nil then
        local nextDescStr = mechaVoApi:getTalentSkillNextDescStr(self.mechaId, idx)
        local nextLvEffectLb = G_addWrapLb(layer, ccp(G_getPx(skillDescLb),G_getPy(skillDescLb)-G_getH(skillDescLb)-G_getLS(15,10)), nextDescStr, G_getLS(20,16), 450, {fColor=ccc3(42,234,123), anchorCcp=ccp(0,1), childNum=2, lbType="left", lbTypeV="top"})
    end

    local talent2List = mechaVoApi:getTalentSkillBuffList(self.mechaId, idx)
    if talent2List then
        local function clickHandler(p1,p2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local buffIdx = tag - 10
            mechaVoApi:showTalentBuffSD(self.layerNum+1,self,self.mechaId,idx,buffIdx)
        end

        local len = #talent2List
        for k,v in pairs(talent2List) do
            local unlock, needLv = mechaVoApi:checkTalentSkillBuffActive(self.mechaId, idx, k)
            local pic = unlock == true and 1 or 0
            local buffSp = G_addSp(layer, ccp(bgWidth-20-80*(len-k), 20), "mecha_talent_buffIcon"..pic..".png", {tag=10+k, layerNum=self.layerNum, touchNum=6, callFun=clickHandler, anchorCcp=ccp(1,0), childNum=1})
            local lvLb = G_addWrapLb(buffSp, ccp(G_getW(buffSp)/2,6), G_LV()..needLv, 18, G_getW(buffSp), {anchorCcp=ccp(0.5,1), childNum=2, lbType="center", lbTypeV="top"})
            if pic == 1 then
                lvLb:setColor(ccc3(42,234,123))
            else
                lvLb:setColor(G_ColorRedFlower)
            end
        end
    end
end

function mechaTalentDialog:refreshLayer()
    local layer = self.layerTb[self.selectIdx]
    if G_isNull(layer) == false then
        layer:removeAllChildrenWithCleanup(true)
        self:initUpgradeContent(layer, self.selectIdx)
    end
end

function mechaTalentDialog:initTableView()
    
end