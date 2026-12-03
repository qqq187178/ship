-- 活动海钓时光 渔具升级
acHdsgGearUpgradeSD=newSmallDialog:new()

function acHdsgGearUpgradeSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.operateFlag = nil

	return nc
end

function acHdsgGearUpgradeSD:disposeOther()
    if self.operateFlag == true then
        if self.operateCb then
            self.operateCb()
        end
    end
end

function acHdsgGearUpgradeSD:initOtherParams(params)
    if params and params.operateCb then
        self.operateCb = params.operateCb
    end
end

function acHdsgGearUpgradeSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local gearList = acHdsgVoApi:getCfg("fishingGear")
    for k, v in pairs(gearList) do
        self:initGearInfo(k)
    end

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 43), getlocal("ac_hdsg_gearTip2"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end

function acHdsgGearUpgradeSD:initGearInfo(gearIdx)
    
    local node = tolua.cast(self.bgLayer:getChildByTag(100 + gearIdx), "CCNode")
    if node ~= nil then
        node:removeFromParentAndCleanup(true)
        node = nil
    end
        
    node = CCNode:create()
    node:setTag(100 + gearIdx)
    node:setPosition(ccp(10+(gearIdx-1)*175, 65))
    self.bgLayer:addChild(node)

    local cfg = acHdsgVoApi:getCfg("fishingGear")[gearIdx]

    local gearBgSp = G_addSp(node, ccp(0, 0), "acHdsg_gearBg2.png", {noTouch=true, anchorCcp=ccp(0, 0), childNum=1})

    local lv = acHdsgVoApi:getGearLv(gearIdx)
    G_addWrapLb(gearBgSp, ccp(12, G_getH(gearBgSp)-20), getlocal("ac_hdsg_gear"..gearIdx).." "..G_LV()..lv, G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local iconSp = G_addSp(gearBgSp, ccp(G_getW(gearBgSp)/2, G_getH(gearBgSp)-90), "acHdsg_gearIcon_"..gearIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local cfg = cfg[lv] or cfg[1]
    local descLb = G_addWrapLb(gearBgSp, ccp(G_getW(gearBgSp)/2, G_getH(gearBgSp)-160), getlocal("ac_hdsg_gearDesc"..gearIdx,{cfg.v}), G_getLS(20,16), G_getW(gearBgSp)-10, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center"})

    local descBgSp = G_addSp(gearBgSp, ccp(G_getPx(descLb), G_getPy(descLb)), "newUI_label_blackBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    descBgSp:setScale(150/G_getW(descBgSp))

    if acHdsgVoApi:checkGearMaxLv(gearIdx) == true then

        G_addWrapLb(gearBgSp, ccp(G_getW(gearBgSp)/2, 33), getlocal("alliance_lvmax"), G_getLS(20,16), G_getW(gearBgSp)-10, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_subTitleColor})

    -- 前置渔具等级达成条件
    elseif acHdsgVoApi:getGearLv(cfg.e) >= cfg.elv then

        local propItem = G_clone(acHdsgVoApi:getGearUpgradeCostItem())
        propItem.num = cfg.c

        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if acHdsgVoApi:getPropNum(propItem.key) < cfg.c then
                G_showTipsDialog(getlocal("crazytank_material_notenough",{propItem.name}))
                do return end
            end
            local function rCallBack()
                G_showTipsDialog(getlocal("mecha_upgrade_prompt4"))
                self:initGearInfo(gearIdx)
                local needRefreshTb = acHdsgVoApi:checkGearUnlockUp(gearIdx)
                for k, v in pairs(needRefreshTb) do
                    self:initGearInfo(v)
                end
                self.operateFlag = true
            end
            acHdsgVoApi:requestGearUpgrade(rCallBack, gearIdx, 1)
        end
        
        local btnItem1 = G_addBtn(gearBgSp, self.layerNum, ccp(G_getW(gearBgSp)/2, 20), getlocal("upgradeBuild"), "acHdsg_btnGearLvUp.png", "acHdsg_btnGearLvUp.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16)})

        local propBgSp = G_addScale9Sp(gearBgSp, ccp(G_getW(gearBgSp)/2, 20+G_getH(btnItem1)/2+1), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(160, 27), {anchorCcp=ccp(0.5, 0), childNum=1,opacity=180})
        -- G_addSp(gearBgSp, ccp(G_getW(gearBgSp)/2, 20+G_getH(btnItem1)/2+1), "acHdsg_gearNumBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
        
        G_addItem(propBgSp, self.layerNum, ccp(0,G_getH(propBgSp)/2), 40, propItem, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propBgSp, ccp(92, G_getH(propBgSp)/2), getlocal("ac_redbagback_lb3",{acHdsgVoApi:getPropNum(propItem.key),cfg.c}), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center"})
        if acHdsgVoApi:getPropNum(propItem.key) < cfg.c then
            numLb:setColor(G_ColorRedFlower)
        else
            numLb:setColor(G_ColorEquipGreen)
        end
    else
        G_addWrapLb(gearBgSp, ccp(G_getW(gearBgSp)/2, 33), getlocal("ac_hdsg_gearTips",{getlocal("ac_hdsg_gear"..cfg.e),cfg.elv}), G_getLS(20,16), G_getW(gearBgSp)-10, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})
    end
end