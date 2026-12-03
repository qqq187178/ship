-- 活动 军事展览馆 获得武器配方的展示界面
acJszlgWeaponFormulaInfoDialog=commonDialog:new()

function acJszlgWeaponFormulaInfoDialog:new(propId)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    nc.propId=propId

    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acJszlg/ac_jszlg_weaponImages1")
    G_ap("public/acJszlg/ac_jszlg_weaponImages2")

    return nc
end

function acJszlgWeaponFormulaInfoDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self:initContent()

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc, opacity=180})

end

function acJszlgWeaponFormulaInfoDialog:initContent()

    local UIPanel=G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg5.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2})
	
    local pCfg = acJszlgVoApi:getAcCfg("propList")[self.propId]
	local unlockWeaponID = pCfg.eid
    local unlockPropKey = pCfg.acProp
    local weaponIconStr = acJszlgVoApi:getWeaponIconStr(unlockWeaponID)
    local weaponName = acJszlgVoApi:getWeaponName(unlockWeaponID)
    
    local acVo = acJszlgVoApi:getAcVo()
    local makeRecord = {}
    if acVo and acVo.list and acVo.list then
        makeRecord = acVo.list[unlockWeaponID] or {}
    end

    -- 描述
    G_addWrapLb(UIPanel, ccp(G_getW(UIPanel)/2, G_getH(UIPanel)-30), getlocal("ac_jszlg_lb_unlockSuccess", {weaponName}), G_getLS(20,16), 452, {anchorCcp=ccp(0.5, 1), childNum=0, lbType="center"})

    local weaponCfgInfo = acJszlgVoApi:getWeaponCfg(unlockWeaponID)
    local needMaterialInfo = weaponCfgInfo and weaponCfgInfo.need or nil
    local iconY = 72
    -- 武器图标
    local weaponIcon = G_addSp(UIPanel, ccp(G_getW(UIPanel)-190, iconY), weaponIconStr, {anchorCcp=ccp(0.5, 0.5),childNum=2, scale=0.45})

    local propList = acJszlgVoApi:getAcCfg("acProp")
    local propInfo = FormatItem(propList, nil, true)

    local iconSize = 80
    local iconX = 90
    local needLbY = iconY - iconSize/2 + 5
    -- 材料1
    local propIcon1,iconScale=G_getItemIcon(propInfo[1], iconSize, true, self.layerNum)
    propIcon1:setAnchorPoint(ccp(0, 0.5))
    propIcon1:setPosition(ccp(iconX, iconY))
    propIcon1:setTouchPriority(-(self.layerNum-1)*20-3)
    UIPanel:addChild(propIcon1,1)

    local numlb1 = G_addLb(propIcon1, ccp(G_getW(propIcon1)-5, 5), "???", 16/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
    if propInfo[1].key == unlockPropKey then
        local function effEnd()
            numlb1:setString("x"..needMaterialInfo[1][1])
        end
        G_addOneEff(propIcon1, getCenterPoint(propIcon1), 9, "ac_jszlg_numUnlock_",{startIdx=0,delay=0.1,isOne=true,childNum=2,callBack=effEnd,isblend=false, scale=1/iconScale})
    else
        -- 判断这条数量解锁了没
        if makeRecord[1] and makeRecord[1] ~= -1 then
            numlb1:setString("x"..makeRecord[1])
        end
    end

    iconX = iconX + 90 + 5

    -- 加号
    local spAdd = G_addSp(UIPanel, ccp(iconX, iconY), "ac_jszlg_plus.png", {anchorCcp=ccp(0, 0.5),childNum=1})
    iconX = iconX + G_getW(spAdd) + 5

    -- 材料2
    local propIcon2=G_getItemIcon(propInfo[2], iconSize, true, self.layerNum)
    propIcon2:setAnchorPoint(ccp(0, 0.5))
    propIcon2:setPosition(ccp(iconX, iconY))
    propIcon2:setTouchPriority(-(self.layerNum-1)*20-3)
    UIPanel:addChild(propIcon2,1)

    local numlb2 = G_addLb(propIcon2, ccp(G_getW(propIcon2)-5, 5), "???", 16/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
    if propInfo[2].key == unlockPropKey then
        local function effEnd()
            numlb2:setString("x"..needMaterialInfo[2][1])
        end
        G_addOneEff(propIcon2, getCenterPoint(propIcon2), 9, "ac_jszlg_numUnlock_",{startIdx=0,delay=0.1,isOne=true,childNum=2,callBack=effEnd,isblend=false, scale=1/iconScale})
    else
        -- 判断这条数量解锁了没
        if makeRecord[2] and makeRecord[2] ~= -1 then
            numlb2:setString("x"..makeRecord[2])
        end
    end

    iconX = iconX + 90 + 5

    -- 箭头
    local spArrow = G_addSp(UIPanel, ccp(iconX, iconY), "ac_jszlg_arrow.png", {anchorCcp=ccp(0, 0.5),childNum=1})
end

function acJszlgWeaponFormulaInfoDialog:update()
    self:refreshUI()
end

function acJszlgWeaponFormulaInfoDialog:tick()
    local vo=acJszlgVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end

function acJszlgWeaponFormulaInfoDialog:dispose()
    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acJszlg/ac_jszlg_weaponImages1")
    G_rp("public/acJszlg/ac_jszlg_weaponImages2")
    G_rj("public/acJszlg/ac_jszlg_bkg5.png")
    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end