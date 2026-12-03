
-- 灭世机甲 机甲属性总览小界面
mechaAttrDetailSD=newSmallDialog:new()

function mechaAttrDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function mechaAttrDetailSD:dispose()
    G_rj("public/mecha/mecha_attrShow_bg.png")
end

function mechaAttrDetailSD:initOtherParams(params)
    if params.mechaId then
        self.mechaId = params.mechaId -- 1：选择 2：编辑
    end
end

function mechaAttrDetailSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)

    self.contentBg = CCLayer:create()
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg)

    local topBg = CCSprite:create("public/mecha/mecha_attrShow_bg.png")
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(self.dialogWidth/2, self.dialogHeight-50)
    self.contentBg:addChild(topBg, 1)

    local bgWidth, bgHeight = G_getW(topBg), G_getH(topBg)
    local iconPosTb = {ccp(bgWidth/2, bgHeight-30),ccp(bgWidth/2+80, bgHeight-80),ccp(bgWidth/2+55, bgHeight-175),ccp(bgWidth/2-55, bgHeight-175),ccp(bgWidth/2-80, bgHeight-80)}
    local arrowPosTb = {ccp(bgWidth/2+50, bgHeight-40),ccp(bgWidth/2+82, bgHeight-134),ccp(bgWidth/2, bgHeight-185),ccp(bgWidth/2-82, bgHeight-134),ccp(bgWidth/2-50, bgHeight-40)}
    local arrowRotaTb = {0, 80, 140, 220, 295}

    for k,v in pairs(iconPosTb) do
        G_addSp(topBg, v, "mecha_attackType_"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local arrowSp = G_addSp(topBg, arrowPosTb[k], "mecha_attrShow_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        arrowSp:setRotation(-arrowRotaTb[6-k])
    end

    G_addWrapLb(topBg, ccp(bgWidth/2,5), getlocal("mecha_attrShow_desc",{mechaVoApi:getMechaKeZhiValue(self.mechaId)}), G_getLS(20,16), bgWidth-30, {fColor=ccc3(224,234,91),anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})
    -- 最底下的一行描述
    local bgY = 15
    local botBgH = 215
    local botBg = G_addScale9Sp(self.contentBg, ccp(self.dialogWidth/2, bgY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(bgWidth, botBgH), {anchorCcp=ccp(0.5,0), childNum=1} )
    local botTitleBg = G_addSp(botBg, ccp(G_getW(botBg)*0.5,G_getH(botBg)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(botTitleBg, ccp(G_getW(botTitleBg)/2,G_getH(botTitleBg)/2), getlocal("plane_skill_desc_title"), G_getLS(20,16), 210, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})    

    local paramTb = {}
    if self.mechaId == "m3" then
        paramTb[1] = mechaVoApi:getCfg("m3Rate")[1]*100
        paramTb[2] = mechaVoApi:getCfg("m3Rate")[2]*100
    elseif self.mechaId == "m5" then
        paramTb[1] = mechaVoApi:getCfg("m5Rate")[1]
        paramTb[2] = mechaVoApi:getCfg("m5Rate")[2]*100
        paramTb[3] = mechaVoApi:getCfg("m5Rate")[3]*100
        paramTb[4] = mechaVoApi:getCfg("m5Rate")[4]
    end

    local skillDescStr = getlocal("mecha_propertyDesc_"..self.mechaId, paramTb)

    G_addLabelView(botBg, self.layerNum, ccp(50, 5), CCSizeMake(G_getW(botBg)-100, botBgH-G_getH(botTitleBg)-15), skillDescStr, {fontsize=G_getLS(20, 16), lbType="left", childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop})

    -- 第一个技能不选的话加个遮罩
    local skillKey = mechaVoApi:getPartUpSkillList(self.mechaId, 1)
    if not skillKey then
        local maskSp = G_addScale9Sp(botBg, ccp(G_getW(botBg)/2, 0), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_getW(botBg), G_getH(botBg)-G_getH(botTitleBg)), {anchorCcp=ccp(0.5,0), childNum=4, touchNum=6, layerNum=self.layerNum, opacity=180})
        G_addWrapLb(maskSp, getCenterPoint(maskSp), getlocal("mecha_skillUnlockDesc"), G_getLS(20,16), G_getW(maskSp)-10, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRed})    
    end

    -- 属性相关
    local attBg = G_addScale9Sp(self.contentBg, ccp(self.dialogWidth/2, bgY+botBgH+5), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(bgWidth, 215), {anchorCcp=ccp(0.5,0), childNum=1} )
    local titleBg = G_addSp(attBg, ccp(G_getW(attBg)*0.5,G_getH(attBg)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2,G_getH(titleBg)/2), getlocal("seaDrillWar_attrPreview"), G_getLS(20,16), 210, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})    

    local posY = G_getH(attBg) - 40
    local attrValue = mechaVoApi:getMechaAttrValueStr(self.mechaId)
    for i=1,4 do
        local nameLb = G_addWrapLb(attBg, ccp(50,posY), getlocal("mecha_attrShow_str"..i,{getlocal("mecha_upgrade_attackType"..mechaVoApi:getMechaSpType(self.mechaId))}), G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})    
        G_addWrapLb(attBg, ccp(G_getW(attBg)-20,G_getPy(nameLb)-G_getH(nameLb)/2), attrValue[i], G_getLS(20,18), 130, {fColor=G_ColorEquipGreen,anchorCcp=ccp(1,0.5), childNum=1, lbType="center", lbTypeV="center"})    
        posY = G_getPy(nameLb) - G_getH(nameLb) - 15
    end
end

