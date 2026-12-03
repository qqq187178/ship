-- 礼花工坊 总工坊升级界面
acLhgfMainUpDialog=commonDialog:new()

function acLhgfMainUpDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc
    
    return nc
end

function acLhgfMainUpDialog:dispose()
    G_rj("public/acLhgf/ac_lhgf_banner2.png")
    G_rj("public/acLhgf/ac_lhgf_banner3.png")
    G_rj("public/acLhgf/ac_lhgf_requireBg.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acLhgfMainUpDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local mainLvCfg = acLhgfVoApi:getAcCfg("headquarter")
    local maxLv = #mainLvCfg
    self.mainLvCfg = mainLvCfg
    self.maxLv = maxLv

    local curMainLv = acLhgfVoApi:getMainLv()

    -- banner
    local bannerSp1 = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_banner2.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.bannerSp1 = bannerSp1
    local bannerSp2 = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_banner3.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.bannerSp2 = bannerSp2

    self.bannerSp1:setVisible(curMainLv < maxLv)
    self.bannerSp2:setVisible(curMainLv >= maxLv)

    -- G_addSp(bannerSp, ccp(110, 135), "warDirector_build.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=showMainInfo})

    self:addTopInfo() -- 工坊等级展示

    local botBg = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_requireBg.png", ccp(G_SW/2, G_SH-435), {anchorCcp=ccp(0.5, 1), childNum=2})
    self.botBg = botBg

    local title1X = 249
    local title2X = 430
    local title_need = G_addLb(self.botBg,ccp(title1X, G_getH(botBg)-18), getlocal("resourceRequire"),20,{anchorCcp=ccp(0.5, 0.5), childNum=2})
    local title_cur = G_addLb(self.botBg,ccp(title2X, G_getH(botBg)-18), getlocal("ac_wcguess_lb6"),20,{anchorCcp=ccp(0.5, 0.5), childNum=2})

    self.title1X = title1X
    self.title2X = title2X

    self:refreshBottomInfo() -- 升级需要的指标信息
end

function acLhgfMainUpDialog:addTopInfo()
    local curMainLv = acLhgfVoApi:getMainLv() -- 当前等级

    local buildPic = acLhgfVoApi:getMainBuildPic()
    local picY = G_SH - 270
    -- 当前等级
    local curX = curMainLv < self.maxLv and 145 or G_SW/2
    local curSp = G_addSp(self.bgLayer, ccp(curX, picY), buildPic, {anchorCcp=ccp(0.5,0.5), childNum=2})
    local lvBg = G_addSp(curSp, ccp(G_getW(curSp)/2, G_getH(curSp)), "ac_lhgf_txtBg4.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local curLvLb = G_addLb(lvBg, getCenterPoint(lvBg), getlocal("ac_lhgf_lbMainName", {curMainLv}), G_getLS(22, 20),{anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(255, 247, 191)})

    self.curSp = curSp
    self.curLvLb = curLvLb
    -- 下一等级
    if curMainLv < self.maxLv then
        local nextX = G_SW - 145

        local nextSp = G_addSp(self.bgLayer, ccp(nextX, picY), buildPic, {anchorCcp=ccp(0.5,0.5), childNum=2})
        local lvBg = G_addSp(nextSp, ccp(G_getW(nextSp)/2, G_getH(nextSp)), "ac_lhgf_txtBg4.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local nextLvLb = G_addLb(lvBg, getCenterPoint(lvBg), getlocal("ac_lhgf_lbMainName", {curMainLv+1}), G_getLS(22, 20),{anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(255, 247, 191)})
        self.arrowSp = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-230), "newUI_arrow2.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        self.nextSp = nextSp
        self.nextLvLb = nextLvLb
    end
end

-- 升级需要的指标数据
function acLhgfMainUpDialog:refreshBottomInfo()
    if self.botNode and G_isNull(self.botNode) == false then
        self.botNode:removeFromParentAndCleanup(true)
        self.botNode = nil
    end
    local nodeW, nodeH = G_SW, G_SH
    self.botNode = CCNode:create()
    self.botNode:setAnchorPoint(ccp(0.5, 0.5))
    self.botNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.botNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(self.botNode, 2)

    local mainLv = acLhgfVoApi:getMainLv()
    local nextLv = mainLv + 1

    local iconX = 126

    local cellH = 65
    local cellBeginY = nodeH - 435 - 40

    -- 标题

    self.subFacInfo = {
        f1={showIcon="ac_lhgf_material1.png", numColor=ccc3(255, 247, 207)},
        f2={showIcon="ac_lhgf_material2.png", numColor=ccc3(212, 229, 255)},
        f3={showIcon="ac_lhgf_material3.png", numColor=ccc3(255, 255, 255)},
        f4={showIcon="ac_lhgf_material4.png", numColor=ccc3(255, 247, 207)},
        f5={showIcon="ac_lhgf_material5.png", numColor=ccc3(223, 211, 254)},
    }

    local subFacCfg = acLhgfVoApi:getAcCfg("branch")
    local subFacNum = #subFacCfg

    local curMainCfg 
    if mainLv > 0 then
        curMainCfg = self.mainLvCfg[mainLv]
    end
    local nextMainCfg
    if mainLv < self.maxLv then
        nextMainCfg = self.mainLvCfg[nextLv]
    end

    local canUpGrade = true
    for i = 1, subFacNum, 1 do
        local showCfg = self.subFacInfo["f"..i]
        -- 背景
        local cellBg = G_addScale9Sp(self.botNode, ccp(nodeW/2, cellBeginY - (i-1)*cellH), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(G_SW, cellH), {anchorCcp=ccp(0.5, 1)})
        cellBg:setOpacity(i%2 == 0 and 255 or 0)
        -- 图标
        local showSp = G_addSp(cellBg, ccp(iconX, G_getH(cellBg)/2), showCfg.showIcon, {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})

        -- 指标需求
        local requireNum
        local curNum = acLhgfVoApi:getSubQuotaValue(i)
        if mainLv < self.maxLv then
            requireNum = nextMainCfg.num[i]
        end
        local lb_need = G_addLb(cellBg,ccp(self.title1X, showSp:getPositionY()), requireNum or "--",20,{anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=showCfg.numColor})
        local lb_cur = G_addLb(cellBg,ccp(self.title2X, showSp:getPositionY()), curNum,20,{anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=showCfg.numColor})
    
        if requireNum and requireNum > curNum then
            canUpGrade = false
            lb_cur:setColor(ccc3(137, 137, 137))
        end
    end

    -- 升级按钮
    local btnY = G_is5x(nodeH-975, 30)
    local descLb = G_addWrapLb(self.botNode, ccp(G_SW/2, btnY + 75), getlocal("ac_lhgf_lbProExtra"), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5, 0), lbType="center", lbTypeV="center", childNum=1, fColor=ccc3(244, 135, 57)})

    if mainLv < self.maxLv then
        local function upgrade()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if acLhgfVoApi:isRewardTime(true) == true then
                do return end
            end
    
            if canUpGrade == false then
                G_showTipsDialog(getlocal("ac_lhgf_tips_cannotUp"))
                do return end
            end

            local function upgradeCallback()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    -- 升级特效
                    local newMainLv = acLhgfVoApi:getMainLv()
                    if newMainLv >= self.maxLv then
                        G_addOneEff(self.curSp, ccp(G_getW(self.curSp)/2, G_getH(self.curSp)/2), 9, "ac_lhgf_mainUpEff", {delay = 0.1, isOne=true, anchorCcp=ccp(0.5, 0.5), childNum=4, startIdx = 0,scale=1/0.88, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    else
                        G_addOneEff(self.nextSp, ccp(G_getW(self.nextSp)/2, G_getH(self.nextSp)/2), 9, "ac_lhgf_mainUpEff", {delay = 0.1, isOne=true, anchorCcp=ccp(0.5, 0.5), childNum=4, startIdx = 0,scale=1/0.88, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end

                    self:updateUI()
                    if self.callFunc then
                        self.callFunc()
                    end
                end
            end

            acLhgfVoApi:upMain(upgradeCallback)
        end
        G_addBtn(self.botNode, self.layerNum, ccp(G_SW/2, btnY), getlocal("ac_lhgf_lbUpMain"), "newUI_btn5.png", "newUI_btn5.png", upgrade, {touchNum=4, anchorCcp=ccp(0.5, 0.5), childNum=3})
    else
        G_addLb(self.botNode,ccp(G_SW/2, btnY), getlocal("alliance_lvmax"),20,{anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(137, 137, 137)})
    end
    -- 小工坊产出加成
    local proNode = CCNode:create()
    proNode:setAnchorPoint(ccp(0.5, 0.5))
    proNode:setPosition(ccp(G_SW/2, btnY+50))

    local nodeH = 1
    local nodeW = 0

    local moneyIcon = G_addSp(proNode, ccp(0, nodeH/2), acLhgfVoApi:getCoinPic(), {anchorCcp=ccp(0, 0.5), childNum=1, scale=0.35})
    nodeW = nodeW + 40
    -- 当前增加额度
    local curAddNum = 0
    if curMainCfg and curMainCfg.up then
        curAddNum = curMainCfg.up * 60
    end
    local curAddLb = G_addLb(proNode,ccp(nodeW, moneyIcon:getPositionY()), getlocal("ac_lhgf_lbRate", {curAddNum}),20,{anchorCcp=ccp(0, 0.5), childNum=2})
    nodeW = nodeW + G_getW(curAddLb) + 10
    if nextMainCfg then
        local arrowSp = G_addSp(proNode, ccp(nodeW, moneyIcon:getPositionY()), "newUI_arrow2.png", {anchorCcp=ccp(0,0.5), childNum=3, scale=0.5})
        nodeW = nodeW + 50

        local nextAddNum = nextMainCfg.up*60
        local nextAdd = G_addLb(proNode,ccp(nodeW, moneyIcon:getPositionY()), getlocal("ac_lhgf_lbRate", {nextAddNum}),20,{anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorGreenNew})

        nodeW = nodeW + G_getW(nextAdd)
    end
    
    proNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.botNode:addChild(proNode, 4)
end

function acLhgfMainUpDialog:tick()
   
end

function acLhgfMainUpDialog:updateUI()
    local curMainLv = acLhgfVoApi:getMainLv()

    if self.bannerSp1 and G_isNull(self.bannerSp1) == false then
        self.bannerSp1:setVisible(curMainLv < self.maxLv)
    end
    if self.bannerSp2 and G_isNull(self.bannerSp2) == false then
        self.bannerSp2:setVisible(curMainLv >= self.maxLv)
    end

    if curMainLv >= self.maxLv then
        if self.nextSp and G_isNull(self.nextSp) == false then
            self.nextLvLb:setVisible(false)
            self.nextSp:setVisible(false)
        end
        if self.curSp and G_isNull(self.curSp) == false then
            self.curSp:setPositionX(G_SW/2)
        end
    else
        if self.nextLvLb and G_isNull(self.nextLvLb) == false then
            self.nextLvLb:setString(getlocal("ac_lhgf_lbMainName", {curMainLv+1}))
        end
    end
    if self.curLvLb and G_isNull(self.curLvLb) == false then
        self.curLvLb:setString(getlocal("ac_lhgf_lbMainName", {curMainLv}))
    end
    
    if self.arrowSp and G_isNull(self.arrowSp) == false then
        self.arrowSp:setVisible(curMainLv < self.maxLv)
    end
    
    self:refreshBottomInfo()
end