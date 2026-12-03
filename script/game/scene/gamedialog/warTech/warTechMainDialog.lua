-- 天梯科技 入口界面
warTechMainDialog=commonDialog:new()

function warTechMainDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warTechMainDialog:dispose()
    G_rj("public/warTech/warTech_mainBg.jpg")
    G_rj("public/warTech/warTech_enter1.png")
    G_rj("public/warTech/warTech_enter2.png")

    self.planeBg = nil
    self.contentBg = nil
    self.planPowerLb = nil
    self.attBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil   
end

function warTechMainDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/warTech/warTech_mainBg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 玩法说明 i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-30, G_SH-115), 4, "warTech_lb_info", {scale=1, childNum=4})

    local enterX = {170, G_SW-170}
    local enterY = G_SH-500
    local titleY = enterY - 275
    --  1 内政科技 2 大战科技
    local function enterTouch(a, b, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callBack()
            self:refreshSch()
        end
        warTechVoApi:showTreeDialog(self.layerNum+1, tag, callBack)
    end

    for i = 1, 2, 1 do
        -- 背景
        local enterStr = "public/warTech/warTech_enter"..i..".png"
        local enterBg = G_addSp_noPlist(self.bgLayer, enterStr, ccp(enterX[i], enterY), {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=enterTouch, tag=i})
        -- 科技升级进度
        local curSch = warTechVoApi:getStudyPoint(i)
        local maxSch = warTechVoApi:getTechTotalLv(i)
        local schStr = getlocal("ac_redbagback_lb3", {curSch, maxSch})
        if i == 2 then
            local totalLv1 = warTechVoApi:getStudyPoint(1)
            local needLv = warTechVoApi:getConfig("tech2Unlock")
            if totalLv1 < needLv then
                schStr = getlocal("warTech_lb_unlockDesc", {totalLv1, needLv})
            end
        end
        self["schLb"..i] = G_addWrapLb(self.bgLayer, ccp(enterBg:getPositionX(), enterY-205), schStr, G_getLS(20, 18), G_getW(enterBg)-10, {anchorCcp=ccp(0.5, 0.5), childNum=4, fColor=ccc3(183, 247, 255), lbType="center"})

        -- 文字底
        G_addSp(self.bgLayer, ccp(enterBg:getPositionX(), self["schLb"..i]:getPositionY()), "newUI_label_blackBg.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=3})

        -- 标题
        local titleStr = getlocal("warTech_lb_techTitle"..i)
        local titleBg = G_addSp(self.bgLayer, ccp(enterBg:getPositionX(), titleY), "newUI_bkg23.png", {anchorCcp=ccp(0.5, 0.5), childNum=true, childNum=3})
        
        G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(28, 20), {anchorCcp = ccp(0.5, 0.5), childNum=1})

        -- 一行描述
        G_addLb(self.bgLayer, ccp(titleBg:getPositionX(), titleBg:getPositionY()-40), getlocal("eliteShip_clickEnter"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5), childNum=4, fColor=ccc3(148, 156, 157)})
        
    end

    -- local addNum = warTechVoApi:getTroopsAddNum_battle(G_FIGHT_TYPE_ServerSea1)
    -- local attTb, addN = warTechVoApi:getAttTb(G_FIGHT_TYPE_ServerSea1)
    
end

function warTechMainDialog:refreshSch()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    for i = 1, 2, 1 do
        if self["schLb"..i] and G_isNull(self["schLb"..i]) == false then
            local curSch = warTechVoApi:getStudyPoint(i)
            local maxSch = warTechVoApi:getTechTotalLv(i)
            local schStr = getlocal("ac_redbagback_lb3", {curSch, maxSch})
            if i == 2 then
                local totalLv1 = warTechVoApi:getStudyPoint(1)
                local needLv = warTechVoApi:getConfig("tech2Unlock")
                if totalLv1 < needLv then
                    schStr = getlocal("warTech_lb_unlockDesc", {totalLv1, needLv})
                end
            end
            self["schLb"..i]:setString(schStr)
        end
    end
end

function warTechMainDialog:tick()
    
end