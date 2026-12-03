
-- 深海秘宝 获得小界面
relicGetSD=newSmallDialog:new()

function relicGetSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function relicGetSD:dispose()

end

function relicGetSD:initOtherParams(params)
    if params and params.relicKey then
        self.relicKey = params.relicKey
    end
    if params and params.saleFlag then -- 是否直接转化为碎片
        self.saleFlag = params.saleFlag
    end
end

function relicGetSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.bgLayer:setPositionY(G_VisibleSizeHeight/2+100)
    self.blackTouchCloseBg:setOpacity(255)

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    local bgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight/2), "relic_rewardBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    local function closeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local touchSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight/2), "relic_rewardBg.png", {layerNum=self.layerNum, touchNum=3, callFun=closeHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
    touchSp:setVisible(false)

    local bgWidth, bgHeight = G_getW(bgSp), G_getH(bgSp)

    G_addWrapLb(bgSp, ccp(bgWidth/2, bgHeight-105), getlocal("ac_bsky_get_title"), G_getLS(40,28), 280,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

    local titleSp = G_addSp(bgSp, ccp(bgWidth/2,bgHeight-170), "relic_rewardTitleBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    local relicNameLb = G_addWrapLb(titleSp, ccp(G_getW(titleSp)/2, 18), relicVoApi:getRelicNameStr(self.relicKey), G_getLS(26,22), 450, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", isBold=true, fColor=relicVoApi:getRelicColor(self.relicKey)})

    local gradeStr = G_LV()..relicVoApi:getRelicLevel(self.relicKey)
    local gradeLb = G_addWrapLb(titleSp, ccp(G_getW(titleSp)/2, -2), gradeStr, G_getLS(22,20), 450, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top", fColor=G_newGoldColor})

    local relicSp = G_addSp(bgSp, ccp(bgWidth/2,bgHeight-300), relicVoApi:getRelicPic(self.relicKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    if self.saleFlag == true then
        local item = relicVoApi:getFragmentItem(self.relicKey)
        G_addWrapLb(bgSp, ccp(bgWidth/2, bgHeight-385), getlocal("relic_prompt5",{item.name.."x"..item.num}), G_getLS(20,16), 450, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="center"})
    end

    local lineSp = G_addSp(bgSp, ccp(bgWidth/2,105), "relic_rewardLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local posY = G_getPy(lineSp) - 30
    local ownAttTb = relicVoApi:getRelicOwnAtt(self.relicKey, 1)
    for k, v in pairs(ownAttTb) do
        local attNameLb = G_addWrapLb(bgSp, ccp(k%2==1 and 80 or 350, posY), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), 90, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        local attValueLb = G_addLb(bgSp, ccp(G_getPx(attNameLb)+G_getW(attNameLb),G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})

        if k%2 == 0 then
            posY = posY - 40
        end
    end

    local showAttTb = relicVoApi:getRelicShowAtt(self.relicKey, 1)
    for k, v in pairs(showAttTb) do
        local attNameLb = G_addWrapLb(bgSp, ccp(k%2==1 and 80 or 350, posY), v[1], G_getLS(20,16), 130, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        local attValueLb = G_addLb(bgSp, ccp(G_getPx(attNameLb)+G_getW(attNameLb),G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(v[3], v[2], nil, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})

        if k%2 == 0 then
            posY = posY - 40
        end
    end
end



