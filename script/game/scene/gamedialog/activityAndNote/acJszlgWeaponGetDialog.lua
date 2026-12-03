-- 活动 军事展览馆 获得武器的展示弹板
acJszlgWeaponGetDialog=commonDialog:new()

function acJszlgWeaponGetDialog:new(weaponId, isFirst)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    nc.weaponId=weaponId
    nc.isFirst=isFirst

    G_ap("public/acJszlg/acJszlgEff")

    return nc
end

function acJszlgWeaponGetDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self.weaponCfg = acJszlgVoApi:getWeaponCfg(self.weaponId)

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

function acJszlgWeaponGetDialog:initContent()
    -- 背景
    local weaponQuality = self.weaponCfg.quality
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg"..weaponQuality..".png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=2, layerNum=self.layerNum, opacity=255})
    
    G_addOneEff(contentBkg, ccp(G_getW(contentBkg)/2, G_getH(contentBkg)+62), 9, "ac_jszlg_bgEff"..weaponQuality.."_",{startIdx=0,delay=0.1,childNum=2,isblend=false,scale=2.0, anchorCcp=ccp(0.5, 1)})

    -- 确认按钮
    local function goFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnGO = G_addBtn(contentBkg, self.layerNum, ccp(G_getW(contentBkg)/2, 30), getlocal("ac_jszlg_lb_btnGo"), "newUI_btn5.png", "newUI_btn5.png", goFunc, {anchorCcp=ccp(0.5, 0), childNum=3, touchNum = 3})

    self:addWeaponInfo()
end

function acJszlgWeaponGetDialog:addWeaponInfo()
    
    local UIPanel=G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg1.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    UIPanel:setOpacity(0)
    self.UIPanel=UIPanel

    -- 首次获得的提示
    if self.isFirst == true then
        local bgStr = "ac_jszlg_firstBg.png"
        local firstTitleBg = G_addSp(UIPanel, ccp(115, G_getH(UIPanel)-45), bgStr, {anchorCcp=ccp(0, 1), childNum=1})
        G_addLb(firstTitleBg, ccp(20, G_getH(firstTitleBg)/2), getlocal("ac_jszlg_lb_first"), G_getLS(18, 16), {anchorCcp=ccp(0, 0.5), childNum=1})
    end

    -- 该次合成获得的奖励
    local rewardTbCommon = FormatItem(self.weaponCfg.r, nil, true)
    local rewardTbFirst = FormatItem(self.weaponCfg.firstR, nil, true)
    local showRTb = {}
    if self.isFirst == true then
        for k, v in pairs(rewardTbFirst) do
            table.insert(showRTb, {firstFlag=1, rInfo=v})
        end
    end
    for k, v in pairs(rewardTbCommon) do
        table.insert(showRTb, {firstFlag=0, rInfo=v})
    end

    -- 武器名字
    local weaponName = acJszlgVoApi:getWeaponName(self.weaponId)
    local nameLb = G_addWrapLb(UIPanel, ccp(470, G_getH(UIPanel)-28), weaponName, G_getLS(40, 32), 320, {anchorCcp=ccp(0.5, 1), lbType="center", isBold=true, childNum=2})

    -- 武器图标
    local weaponIconStr = acJszlgVoApi:getWeaponIconStr(self.weaponId)
    local weaponIcon = G_addSp(UIPanel, ccp(G_getW(UIPanel)/2, nameLb:getPositionY() - 15), weaponIconStr, {anchorCcp=ccp(0.5, 1),childNum=1})

    -- 奖励展示
    local iconX = 90
    local iconSize = 100
    local iconInterval = 15
    local iconY = 175
    for k, v in pairs(showRTb) do
        local firstFlag = v.firstFlag
        local itemInfo = v.rInfo

        -- 图标
        local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(ccp(iconX, iconY))
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        UIPanel:addChild(itemIcon,1)
        if itemInfo.type=="p" then
            G_showPropDetail2(itemInfo.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
        end

        -- 数量
        local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..itemInfo.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})

        -- 首次
        if firstFlag == 1 then
            local firstLbBg = G_addSp(UIPanel, ccp(iconX+iconSize/2, iconY+iconSize/2+10), "ac_jszlg_firstGet.png", {anchorCcp=ccp(0.5, 0),childNum=2})
            local firstLb = G_addWrapLb(firstLbBg, getCenterPoint(firstLbBg), getlocal("first_join_all_title1"), G_getLS(20, 12), iconSize, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=1})
        end

        iconX = iconX + (iconSize+iconInterval) 
    end

    -- 确认按钮
    local function confirmFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnConfirm = G_addBtn(UIPanel, self.layerNum, ccp(G_getW(UIPanel)/2, 55), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5), childNum=3, touchNum = 3})

end

function acJszlgWeaponGetDialog:tick()
    local vo=acJszlgVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end

function acJszlgWeaponGetDialog:dispose()
    G_rp("public/acJszlg/acJszlgEff")
    G_rj("public/acJszlg/ac_jszlg_bkg"..self.weaponCfg.quality..".png")
    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end