-- 异种入侵 特权界面
acYzrqPriDialog=commonDialog:new()

function acYzrqPriDialog:new(gid, callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc_getR = callFunc

    return nc
end

function acYzrqPriDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setOpacity(0)
    end

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})

    -- 礼包展示
    self:initContent()

end

function acYzrqPriDialog:initContent()
    local contentBg = G_addSp_noPlist(self.bgLayer, "public/acYzrq/ac_yzrq_giftBg.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum, opacity=255})
    self.contentBg = contentBg

    local lbX = 425
    -- 特权标题
    local titleLb = G_addWrapLb(contentBg, ccp(lbX, G_getH(contentBg)-135), getlocal("ac_yzrq_priTitle"), G_getLS(46, 22), 330, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", isBold=true, fColor=ccc3(255, 247, 203)})
    titleLb:setRotationX(10)
    -- 充值描述
    local curSch = acYzrqVoApi:getChargeSche()
    local needSch = acYzrqVoApi:getAcCfg("Amount")
    local schLb = G_addWrapLb(contentBg, ccp(lbX, G_getH(contentBg)-170), getlocal("ac_yzrq_priSch", {curSch, needSch}), G_getLS(18, 16), 330, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})
    -- 奖励展示
    local rewardCfg = acYzrqVoApi:getAcCfg("VReward")
    local rTb = FormatItem(rewardCfg)
    local iconW = 100
    local iconY = 195
    local iconInterval = 16
    local beginX = (300 - (#rTb)*100 - (#rTb-1)*iconInterval)/2 + iconW/2 + 260
    for k, v in pairs(rTb) do
        -- 道具图标、数量
        local touchIcon = G_getItemIcon(v,iconW,true,self.layerNum)
        touchIcon:setAnchorPoint(ccp(0.5,0.5))
        touchIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        touchIcon:setPosition(ccp(beginX + (k-1)*(iconW+iconInterval), iconY))
        contentBg:addChild(touchIcon, 1)

        if v.type == "p" then
            G_showPropDetail2(v.key, touchIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 5)
        end

        local numLb = G_addLb(contentBg, ccp(touchIcon:getPositionX()+iconW/2-5, touchIcon:getPositionY()-iconW/2+5), "x"..v.num, 20, {anchorCcp=ccp(1, 0)})
    end

    -- 特权描述
    local EReward = FormatItem(acYzrqVoApi:getAcCfg("EReward"))[1]
    G_addWrapLb(contentBg, ccp(lbX, iconY-iconW/2-18), getlocal("ac_yzrq_priDesc", {EReward.num, EReward.name}), G_getLS(18, 16), 260, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center",fColor=ccc3(66, 47, 26)})

    -- 关闭界面的描述
    G_addLb(contentBg, ccp(G_getW(contentBg)/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

    -- 刷新按钮展示
    self:refreshChargeBtn()
end

function acYzrqPriDialog:refreshChargeBtn()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBg = G_addScale9Sp(self.contentBg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.contentBg), G_getH(self.contentBg)), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.btnBg = btnBg

    local btnX, btnY = 410, 47

    -- 按钮
    local function btnHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local rStatus = acYzrqVoApi:getPriRewardStatus()
        if rStatus == 0 then
            G_goToDialog("gb", self.layerNum, true)
            self:close()
        elseif rStatus == 1 then
            local function refreshFunc()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:refreshChargeBtn()
                    if self.callFunc_getR then
                        self.callFunc_getR()
                    end
                end
            end
            acYzrqVoApi:getPriReward(refreshFunc)
        end
    end

    local rStatus = acYzrqVoApi:getPriRewardStatus() -- 0 进度不够 1 可领奖 2 领完奖励了
    local btnPic = "ac_yzrq_btnCharge.png"
    local btnStr = getlocal("activity_pjdhk_down_btn")
    local lbColor = ccc3(74, 38, 0)
    if rStatus == 1 then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("daily_scene_get")
        lbColor = G_ColorWhite
    elseif rStatus == 2 then
        btnStr = getlocal("activity_hadReward")
    end
    local funcBtn = G_addBtn(self.btnBg, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic, btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, lbTag=111})
    local btnLb = tolua.cast(funcBtn:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(lbColor)
        if rStatus ~= 1 then
            btnLb:setPositionY(33)
        end
    end

    if rStatus == 2 then
        funcBtn:setEnabled(false)
    end
end

function acYzrqPriDialog:hideMainUI()
end

function acYzrqPriDialog:dispose()
    G_rj("public/acYzrq/ac_yzrq_giftBg.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
