
-- 秘宝 建筑升级属性预览小界面
relicBuildUpDisplaySD=newSmallDialog:new()

function relicBuildUpDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function relicBuildUpDisplaySD:initOtherParams(params)
    
end

function relicBuildUpDisplaySD:disposeOther()
    
end

function relicBuildUpDisplaySD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local qualityBgSp = G_addSp(self.bgLayer, ccp(15,self.dialogHeight-55), "relic_month_colorBg1.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    G_addWrapLb(qualityBgSp, getCenterPoint(qualityBgSp), getlocal("relic_buildUp_qualityWord"), G_getLS(20,16), G_getW(qualityBgSp), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})

    local curLv = relicVoApi:getBuildLv()
    local nextLv = curLv + 1
    if relicVoApi:checkBuildMaxLv() == true then
        nextLv = nil
    end

    local curLvBgSp = G_addSp(self.bgLayer, ccp(G_getPx(qualityBgSp)+G_getW(qualityBgSp)+5,G_getPy(qualityBgSp)), "relic_month_lvBg1.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    G_addWrapLb(curLvBgSp, getCenterPoint(curLvBgSp), getlocal("current_level_2")..G_LV()..curLv, G_getLS(20,16), G_getW(curLvBgSp), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})

    if nextLv ~= nil then
        local nextLvBgSp = G_addSp(self.bgLayer, ccp(G_getPx(curLvBgSp)+G_getW(curLvBgSp)-12,G_getPy(qualityBgSp)), "relic_month_lvBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

        G_addWrapLb(nextLvBgSp, getCenterPoint(nextLvBgSp), getlocal("nextLevelStr")..G_LV()..nextLv, G_getLS(20,16), G_getW(nextLvBgSp), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})
    end

    local cfg = relicVoApi:getCfg("bulidList")[curLv] or relicVoApi:getCfg("bulidList")[1]
    local nextCfg = nil
    if nextLv then
        nextCfg = relicVoApi:getCfg("bulidList")[nextLv]
    end
    if cfg and cfg.rt then
        local posY = G_getPy(qualityBgSp)-G_getH(qualityBgSp)-5
        for k, v in pairs(cfg.rt) do
            local bgSp1 = G_addSp(self.bgLayer, ccp(G_getPx(qualityBgSp),posY), "relic_month_colorBg2.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

            posY = posY - G_getH(bgSp1) - 5

            G_addWrapLb(bgSp1, getCenterPoint(bgSp1), getlocal("plane2_color_"..k), G_getLS(20,16), G_getW(bgSp1), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", fColor=G_tenderPropColor[k]})

            local bgSp2 = G_addScale9Sp(self.bgLayer, ccp(G_getPx(bgSp1)+G_getW(bgSp1)+8,G_getPy(bgSp1)), "relic_month_cellBg"..k..".png", CCRect(0, 0, 40, 36), CCSizeMake(240, 36), {anchorCcp=ccp(0,1), childNum=1})

            local buffValue = curLv == 0 and 0 or v
            local buffValueStr = buffValue > 0 and (buffValue*100).."%" or (buffValue*100)
            G_addWrapLb(bgSp2, getCenterPoint(bgSp2), buffValueStr, 20, G_getW(bgSp2), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})

            if nextCfg and nextCfg.rt and nextCfg.rt[k] then
                local bgSp3 = G_addScale9Sp(self.bgLayer, ccp(G_getPx(bgSp2)+G_getW(bgSp2)+5,G_getPy(bgSp1)), "relic_month_cellBg"..k..".png", CCRect(0, 0, 40, 36), CCSizeMake(160, 36), {anchorCcp=ccp(0,1), childNum=1})

                G_addWrapLb(bgSp3, getCenterPoint(bgSp3), (nextCfg.rt[k]*100).."%", 20, G_getW(bgSp3), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})
            end
        end
    end

    if cfg and cfg.t and cfg.t > 0 then
        local specialEffectLb = G_addWrapLb(self.bgLayer, ccp(420, 55), getlocal("relic_buildUp_specialEffect"), G_getLS(22,18), 400, {anchorCcp=ccp(1, 0.5),childNum=1, lbType="right", lbTypeV="center", fColor=G_weakWarningColor})

        G_addLb(self.bgLayer, ccp(G_getPx(specialEffectLb), G_getPy(specialEffectLb)), "+"..cfg.t, G_getLS(22,18), {anchorCcp=ccp(0, 0.5),childNum=1, lbType="left", lbTypeV="center", fColor=G_ColorBlue})
    end
end



