-- 装扮宝库 抽奖页签
acZbbkTab1=commonDialog:new()

function acZbbkTab1:new(poolData, selectPool)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.poolData = poolData
    nc.selectPool = selectPool

    G_ap("public/acBsky/acBsky")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function acZbbkTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.poolSelectInfo=nil -- 触发宝库的抽奖信息

    self.verStr = ""
    local acVo = acZbbkVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.verStr = "_v"..acVo.appear
    end

    if self.poolData.selflist then -- 自己的宝库
        self.selfList = self.poolData.selflist
    end

    if self.poolData.list then -- 公共的宝库
        self.allList = self.poolData.list
    end

    self.curTreasureID=1 -- 默认id是1的主题宝库

    if self.selectPool and self.selectPool[1] then
        local newTreasureInfo = self:getLastTreasureInfo(self.selectPool[1])
        if newTreasureInfo then
            self.poolSelectInfo = newTreasureInfo
            self.curTreasureID = self.selectPool[3]
        else
            -- 宝库当前已经没有了（被抽到了大奖）
            G_showTipsDialog(getlocal("ac_zbbk_tipsRewardBeFund"))
        end
    end

    self:initTableView()

    return self.bgLayer
end

-- 更新宝库的最新抽奖信息
function acZbbkTab1:getLastTreasureInfo(treasureKey)
    local poolInfo
    if self.allList then -- 公共宝库
        for k, v in pairs(self.allList) do
            if v[1] == treasureKey then
                poolInfo = v
                do break end
            end
        end 
    end
    return poolInfo
end

function acZbbkTab1:initTableView()
    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acZbbkVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").."\n"..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=12})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 5, "ac_zbbk_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {acZbbkVoApi:getAcCfg("giftcard")}}})

    -- 道具
    self:refreshItemNode()

    -- 宝库展示的部分
    self:refreshMainContent()

    -- 抽奖按钮的部分
    self:addBottomInfo()

    -- 我的宝库按钮
    local function showPoolList()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 获取宝库列表
        local function getCallBack(retData)
            local function closeCallFunc()
                self:refreshPropRed()
            end
            local function changePoolCallFunc(poolSelectData)
                if poolSelectData then
                    self.poolSelectInfo = poolSelectData
                    self.curTreasureID = poolSelectData[3]
                end
                self:updateUI()
            end
            acZbbkVoApi:showPoolListSD(self.layerNum+1, changePoolCallFunc, 2, retData, closeCallFunc)    
        end
        self:getTreasureList(getCallBack)
    end
    local btnSelfPool = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 65, G_SH-355), "", "ac_zbbk_poolEnter.png", "ac_zbbk_poolEnter.png", showPoolList, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
    local lbBg = G_addSp(btnSelfPool, ccp(G_getW(btnSelfPool)/2, G_getH(btnSelfPool)-55), "ac_zbbk_txtBg.png", {anchorCcp=ccp(0.5, 1), opacity=255, childNum=1})
    G_addWrapLb(lbBg, getCenterPoint(lbBg), getlocal("ac_zbbk_btnMyPool"), G_getLS(20,18), G_getW(lbBg), {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    self.propRed = G_addSp(btnSelfPool, ccp(btnSelfPool:getContentSize().width - 10, btnSelfPool:getContentSize().height-10), "newNumBg.png",{scale=1}) -- 有礼券奖励的红点
    self:refreshPropRed()
end

-- 获取宝库列表
function acZbbkTab1:getTreasureList(callFunc)
    local function getCallBack(retData)
        if retData.selflist then -- 自己的宝库
            self.selfList = retData.selflist
        end
    
        if retData.list then -- 公共的宝库
            self.allList = retData.list
        end

        if callFunc then
            callFunc(retData)
        end  
    end
    acZbbkVoApi:getPoolList(getCallBack)
end
-- 刷新礼券红点展示
function acZbbkTab1:refreshPropRed()
    if self.propRed then
        local hasR = false
        for k, v in pairs(self.selfList) do
            local curGetTime = acZbbkVoApi:getShopItemGetTime(v[1])
            local drawTime = v[4]
            if drawTime > curGetTime then
                hasR = true
                do break end
            end
        end
        self.propRed:setVisible(hasR)
    end
end

function acZbbkTab1:refreshMainContent()
    if self.mainBg and tolua.cast(self.mainBg, "LuaCCSprite") then
        self.mainBg:removeFromParentAndCleanup(true)
        self.mainBg = nil
    end

    local bgPath = "public/acZbbk/ac_zbbk_tab1Bkg1.jpg"
    local treasureCfg = acZbbkVoApi:getTreasureCfg(self.curTreasureID)
    local superRInfo
    if treasureCfg and treasureCfg.superR then
        superRInfo = FormatItem(treasureCfg.superR)[1]
    end
    local showIconPic = superRInfo.pic
    if treasureCfg.treasureType == 1 then -- 主题宝库
        bgPath = "public/acZbbk/ac_zbbk_tab1Bkg2"..self.verStr..".jpg"
    end

    local mainBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
    self.mainBg = mainBg
    local mainBgH = G_getH(mainBg)

    -- 宝库展示背景
    local treasureBg = G_addSp_noPlist(mainBg, bgPath, ccp(G_SW/2, mainBgH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 选中的光圈
    local lightSpPosInfo = {
        ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-810),
        ccp(G_getW(treasureBg)/2 - 195, G_getH(treasureBg)-695),
        ccp(G_getW(treasureBg)/2 + 195, G_getH(treasureBg)-695),
        ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-800)
    }
    local lightSp = G_addSp(treasureBg, lightSpPosInfo[1], "ac_zbbk_selectFarme.png", {anchorCcp=ccp(0.5, 0), opacity=0, childNum=2})
    
    local function showDecBack(a, b, tag)
        local backDec = treasureBg:getChildByTag(100)
        if backDec and tolua.cast(backDec, "") then
            backDec:removeFromParentAndCleanup(true)
            backDec = nil
        end

        local showRData = FormatItem(acZbbkVoApi:getAcCfg("showP1"), nil, true)
        local showItem -- 展示奖励信息
        local lightPos
        local spScale = 1
        if tag > 1000 then
            showItem = showRData[tag-1000]
            lightPos = lightSpPosInfo[tag-1000]
            spScale = 0.8
        else
            local treasureID = tag
            local treasureCfg = acZbbkVoApi:getTreasureCfg(treasureID)
            if treasureCfg and treasureCfg.superR then
                showItem = FormatItem(treasureCfg.superR)[1]
            end
            lightPos = lightSpPosInfo[4]
        end

        backDec = G_addScale9Sp(treasureBg, ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-410), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(100, 100), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, tag=100})

        if showItem then
            local pCfg = propCfg[showItem.key]
            if pCfg and pCfg.useGetBaseskin then -- 基地皮肤
                local showSkinId = pCfg.useGetBaseskin.id
                self:addShowSkin(backDec, getCenterPoint(backDec), ccp(0.5, 0.5), showSkinId, 1.4, true)
            elseif pCfg and pCfg.useGetBoatSkin then -- 涂装
                local showSkinId = pCfg.useGetBoatSkin.id[1]
                self:addBoatSkin(backDec, getCenterPoint(backDec), ccp(0.5, 0.5), showSkinId, 0.6, false)
            end

            -- 加个道具
            local itemShow, iconScale = G_getItemIcon(showItem, 100, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            itemShow:setTouchPriority(-(self.layerNum-1)*20-4)
            itemShow:setAnchorPoint(ccp(0.5, 0.5))
            itemShow:setPosition(ccp(180, 0))
            itemShow:setOpacity(0)
            backDec:addChild(itemShow, 1)
            G_addSp(backDec, ccp(itemShow:getPositionX(), itemShow:getPositionY()), "ac_zbbk_magnifier2.png", {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=2})
        end

        lightSp:setOpacity(255)
        lightSp:setPosition(lightPos)
        lightSp:setScale(spScale)
    end
    -- 图标底
    local iconBg = G_addScale9Sp(mainBg, ccp(75, mainBgH-215), "ac_zbbk_selectBg.png", CCRect(8,33,1,1), CCSizeMake(232, 90), {anchorCcp=ccp(0, 1), childNum=2, opacity=255})    
    -- 宝库图标
    local function switchFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallFunc(retData)
            if retData.selflist then -- 自己的宝库
                self.selfList = retData.selflist
            end
        
            if retData.list then -- 公共的宝库
                self.allList = retData.list
            end

            local function switchCallBack(poolSelectData)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                    if poolSelectData then
                        self.poolSelectInfo = poolSelectData
                        self.curTreasureID = poolSelectData[3]
                    end
                    self:refreshMainContent()
                    -- 按钮
                    self:addBottomInfo()
                end
            end
    
            acZbbkVoApi:showSwitchPoolSD(self.layerNum+1, switchCallBack, retData.selflist, retData.list, self.curTreasureID)    
        end

        acZbbkVoApi:getPoolList(getCallFunc)
    end
    local showBoxIcon = G_addSp(iconBg, ccp(0, G_getH(iconBg)/2), showIconPic, {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=1, touchNum=3, layerNum=self.layerNum, callFun=switchFunc})
    -- 切换图标
    G_addSp(iconBg, ccp(0, 5), "ac_zbbk_btnSwitch.png", {anchorCcp=ccp(0, 0.5), opacity=255, childNum=2, touchNum=3, layerNum=self.layerNum, callFun=switchFunc})
    -- 限量宝库tb
    local showTb = acZbbkVoApi:getLimitTreasureTb()
    local showIconY = G_getH(iconBg) - 10
    local iconBeginX = showBoxIcon:getPositionX()+G_getW(showBoxIcon)/2 + 10
    local iconSize = 50
    for k, v in pairs(showTb) do
        local showR = FormatItem(v.superR)[1] -- 展示奖励信息

        local showIcon, iconScale = G_getItemIcon(showR, iconSize, true, self.layerNum)
        showIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        showIcon:setAnchorPoint(ccp(0, 1))
        showIcon:setPosition(ccp(iconBeginX+(k-1)*55, showIconY))
        iconBg:addChild(showIcon, 1)

        local canDrawFlag, pInfo = self:getCanDrawFlag(v.treasureID)
        local leftN = acZbbkVoApi:getTreasureLeftNum(v.treasureID)
        local leftShow = leftN and leftN or v.numLimit -- 剩余宝库数量

        -- 切换宝库
        local function changePool()
            if v.treasureType ~= 1 and canDrawFlag == false then
                G_showTipsDialog(getlocal("ac_zbbk_tipsNoFind"))
                do return end
            end

            local function sureFunc()
                if pInfo then
                    self.poolSelectInfo = pInfo
                end
                self.curTreasureID = v.treasureID

                self:refreshMainContent()
                -- 按钮
                self:addBottomInfo()
            end

            -- 确认弹板
            acZbbkVoApi:showRewardPreSD(self.layerNum+1, v.treasureID, sureFunc, false, pInfo)
        end
        G_addScale9Sp(iconBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(iconSize, iconSize), {anchorCcp=ccp(0, 1), childNum=1, opacity=0, layerNum=self.layerNum, touchNum=4, callFun=changePool})

        -- local numLb=G_addLb(iconBg, ccp(showIcon:getPositionX()+iconSize-5, showIconY-iconSize/2+5), "x"..showR.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
        -- 宝库剩余数量
        local leftNumLb = G_addLb(iconBg, ccp(showIcon:getPositionX()+iconSize/2, showIconY-iconSize-2), getlocal("ac_xhlb_lb6", {leftShow}), G_getLS(16, 14), {anchorCcp=ccp(0.5, 1), childNum=2})
    end


    local function showSuperR() -- 宝库奖励预览弹板
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acZbbkVoApi:showRewardPreSD(self.layerNum+1, self.curTreasureID, nil, true)
    end

    local proY = 200
    local boxPic
    if treasureCfg and treasureCfg.superR then
        local rFormatInfo = FormatItem(treasureCfg.superR)[1]
        boxPic = rFormatInfo.pic
    end

    -- 进度值
    if treasureCfg.treasureType == 1 then
        local maxPoint = acZbbkVoApi:getAcCfg("maxPoint")
        local curPoint = acZbbkVoApi:getCurDrawSch() -- 当前进度
        
        -- 标题
        G_addLb(treasureBg, ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-245), getlocal("ac_zbbk_lbTreasureTitle"..self.verStr), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})

        -- 抽奖保底进度
        AddProgramTimer(mainBg,ccp(G_SW/2, proY),11,12,nil,"ac_zbbk_barBg.png","ac_zbbk_bar.png",13,1,1,nil,nil,3)
        local proBar = tolua.cast(mainBg:getChildByTag(11),"CCProgressTimer")
        local minPercentage = math.min(curPoint/maxPoint,1)
        proBar:setPercentage(minPercentage*100)

        -- 进度描述
        local descLb = G_addWrapLb(mainBg, ccp(G_SW/2, proY-30), getlocal("ac_zbbk_lbBarDes"), G_getLS(20,18), G_SW-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=4, fColor=ccc3(227, 139, 105)})
        local descBg = G_addScale9Sp(mainBg, ccp(descLb:getPositionX(), descLb:getPositionY()-G_getH(descLb)/2), "ac_zbbk_txtBg.png", CCRect(42,12,1,1), CCSizeMake(500, G_getH(descLb)+10), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        
        -- 探索值
        local numLb = G_addLb(mainBg, ccp(proBar:getPositionX()-G_getW(proBar)/2+5, proY+15), getlocal("ac_zbbk_lbBarValue", {curPoint, maxPoint}), G_getLS(20, 18), {anchorCcp=ccp(0, 0), childNum=4})
        local numLbBg = G_addScale9Sp(mainBg, ccp(numLb:getPositionX()-5, numLb:getPositionY()+G_getH(numLb)/2), "ac_zbbk_txtBg2.png", CCRect(30,10,1,1), CCSizeMake(180, G_getH(descLb)+10), {anchorCcp=ccp(0, 0.5), childNum=3})
        -- 宝箱
        if boxPic then
            G_addSp(mainBg, ccp(proBar:getPositionX()+G_getW(proBar)/2+10, proY), boxPic, {anchorCcp=ccp(1, 0.5), childNum=4, touchNum=4, layerNum=self.layerNum, callFun=showSuperR, scale=0.5})
        end

        -- 展示的装扮内容
        local posCfg = {
            ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-780),
            ccp(G_getW(treasureBg)/2 - 195, G_getH(treasureBg)-665),
            ccp(G_getW(treasureBg)/2 + 195, G_getH(treasureBg)-665),
        }
        local showRData = FormatItem(acZbbkVoApi:getAcCfg("showP1"), nil, true)
        for i = 1, SizeOfTable(showRData), 1 do
            -- 装扮底座
            local seatSp = G_addSp(treasureBg, posCfg[i], "ac_zbbk_iconSeat.png", {anchorCcp=ccp(0.5, 0), childNum=4, touchNum=3, layerNum=self.layerNum, callFun=showDecBack, scale=0.8, tag=i+1000})
            local formatData = showRData[i]
            local pCfg = propCfg[formatData.key]
            if pCfg and pCfg.useGetBaseskin then -- 基地皮肤
                local showSkinId = pCfg.useGetBaseskin.id
                self:addShowSkin(seatSp, ccp(G_getW(seatSp)/2, 75), ccp(0.5, 0), showSkinId, 1.2, true)
            elseif pCfg and pCfg.useGetBoatSkin then -- 涂装
                local showSkinId = pCfg.useGetBoatSkin.id[1]
                self:addBoatSkin(seatSp, ccp(G_getW(seatSp)/2, 70), ccp(0.5, 0), showSkinId, 0.7, true)
            end
        end
        showDecBack(nil, nil, 1001)
    else -- 触发宝库（返厂宝库）
        -- 宝库拥有者名字
        local nameInfo = self.poolSelectInfo and self.poolSelectInfo[2] or ""
        if nameInfo ~= "" then
            G_addLb(treasureBg, ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-245), getlocal("alienWeapon_shareOwner", {nameInfo}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
        end
        -- 展示的装扮内容

        -- 装扮底座
        local seatSp = G_addSp(treasureBg, ccp(G_getW(treasureBg)/2, G_getH(treasureBg)-760), "ac_zbbk_iconSeat.png", {anchorCcp=ccp(0.5, 0), childNum=4, touchNum=3, layerNum=self.layerNum, callFun=showDecBack, tag=treasureCfg.treasureID})
        if treasureCfg.superR then
            local formatData = FormatItem(treasureCfg.superR)[1]
            local pCfg = propCfg[formatData.key]
            if pCfg and pCfg.useGetBaseskin then -- 基地皮肤
                local showSkinId = pCfg.useGetBaseskin.id
                local skinPos = ccp(G_getW(seatSp)/2, 75)
                if showSkinId == 42 then
                    skinPos = ccp(G_getW(seatSp)/2-15, 75)
                end
                self:addShowSkin(seatSp, skinPos, ccp(0.5, 0), showSkinId, 1.2, true)
            end
        end

        -- 探索次数
        local boxBg = G_addScale9Sp(mainBg, ccp(G_getW(mainBg)/2, proY), "ac_zbbk_txtBg.png", CCRect(42,12,1,1), CCSizeMake(270, 24), {anchorCcp=ccp(0.5, 0.5), childNum=4})
        local boxSp = G_addSp(boxBg, ccp(0, G_getH(boxBg)/2), boxPic, {anchorCcp=ccp(0, 0.5), childNum=4, touchNum=4, layerNum=self.layerNum, callFun=showSuperR, scale=0.5})
        local exploreNum = self.poolSelectInfo and self.poolSelectInfo[4] or 0
        G_addLb(boxBg, ccp(boxSp:getPositionX()+G_getW(boxSp)*0.5+15, G_getH(boxBg)/2), getlocal("ac_zbbk_lbExploreNum", {exploreNum}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
        -- 一行描述
        local getP = acZbbkVoApi:getShopPropInfo()
        local getNum = acZbbkVoApi:getAcCfg("giftcard")
        G_addWrapLb(boxBg, ccp(G_getW(boxBg)/2, -20), getlocal("ac_zbbk_lbExploreGet", {getP.name, getNum}), G_getLS(20,18), G_SW-20, {anchorCcp=ccp(0.5, 1),lbType="center", fColor=ccc3(227, 139, 105)})

        showDecBack(nil, nil, treasureCfg.treasureID)
    end
    G_addScale9Sp(mainBg, ccp(G_SW/2, proY), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(G_SW, 70), {anchorCcp=ccp(0.5, 0.5), childNum=2})
end

-- 添加基地皮肤
function acZbbkTab1:addShowSkin(parent, pos, anchorCcp, skinId, scale, showEff)
    local skinCfg = baseSkinVoApi:getSkinCfgById(skinId)
    local baseIcon = G_addSp(parent, pos, skinCfg.pic, {anchorCcp=anchorCcp, scale=scale, childNum=1})
    if skinCfg.id and showEff == true then
        local skinCfgId = skinCfg.id
        G_getMainBuildAddSkin(skinCfgId,baseIcon)
        if skinCfgId == 35 or skinCfgId == 36 or skinCfgId == 37 or skinCfgId == 39 or skinCfgId == 40 or skinCfgId == 42 or skinCfgId == 45 or skinCfgId == 46 or skinCfgId == 47 or skinCfgId == 48 then
            baseIcon:setOpacity(0)
        end
    end
end

-- 添加涂装
function acZbbkTab1:addBoatSkin(parent, pos, anchorCcp, skinId, scale, withEff)
    local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
    self.plistTb = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
    local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skinId)
    local fleetBigSp = G_addSp(parent, pos, skinPic, {anchorCcp=anchorCcp, scale=scale, childNum=1})
    local hideFlag = boatSkinVoApi:checkHideSkin(skinCfg.shipId)
    if (hideFlag == nil or hideFlag~=1) and (withEff == true) then
        self.effectPlist = boatSkinVoApi:addSkinEffect(nil,3,fleetBigSp,nil,nil,skinId)
    end
end

-- 判断宝库被触发了没
function acZbbkTab1:getCanDrawFlag(treasureID)
    local canDrawFlag = false
    local poolInfo
    -- if self.selfList then -- 自己的可能包含已经关闭的就不判断了（公共宝库里面有所有的可以抽奖的宝库）
    --     for k, v in pairs(self.selfList) do
    --         if v[3] == treasureID then
    --             canDrawFlag = true
    --             poolInfo = v
    --             do break end
    --         end
    --     end
    -- end
    if poolInfo == nil and self.allList then -- 公共宝库
        for k, v in pairs(self.allList) do
            if v[3] == treasureID then
                canDrawFlag = true
                poolInfo = v
                do break end
            end
        end 
    end
    return canDrawFlag, poolInfo
end

-- 更新某个宝库的数据
function acZbbkTab1:updateSelfTreasure(treasureInfo)
    if self.selfList and treasureInfo then -- 自己的
        for k, v in pairs(self.selfList) do
            if G_checkIsSameString(v[1], treasureInfo[1]) == true then
                v[4] = treasureInfo[4]
                do break end
            end
        end
    end

    if self.allList and treasureInfo then
        for k2, v2 in pairs(self.allList) do
            if G_checkIsSameString(v2[1], treasureInfo[1]) == true then
                v2[4] = treasureInfo[4]
                do break end
            end
        end
    end

end

-- 道具数量展示
function acZbbkTab1:refreshItemNode()
    if self.itemBg and tolua.cast(self.itemBg, "LuaCCScale9Sprite") then
        self.itemBg:removeFromParentAndCleanup(true)
        self.itemBg = nil
    end

    local itemBg = G_addScale9Sp(self.bgLayer, ccp(G_SW-35, G_SH-200), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(108, 100), {anchorCcp=ccp(1, 1), opacity=0, childNum=3})
    self.itemBg = itemBg
    local iconSize = 60

    local numBg = G_addSp(itemBg, ccp(G_getW(itemBg)/2, G_getH(itemBg)-32), "item_numBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
    numBg:setRotationY(180)

    local numBg2 = G_addSp(itemBg, ccp(G_getW(itemBg)/2, numBg:getPositionY()-50), "item_numBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
    numBg2:setRotationY(180)

    -- 折扣券
    local shopProp = acZbbkVoApi:getShopPropInfo()
    local itemSp1, iconScale = G_getItemIcon(shopProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemSp1:setTouchPriority(-(self.layerNum-1)*20-3)
    itemSp1:setAnchorPoint(ccp(0.5, 0.5))
    itemSp1:setPosition(ccp(10, numBg:getPositionY()))
    itemBg:addChild(itemSp1, 1)

    local ownNum1 = acZbbkVoApi:getAcItemNum(shopProp.key)
    local itemNumLb=G_addLb(itemBg, ccp(itemSp1:getPositionX()+iconSize/2 + 5, itemSp1:getPositionY()), "x"..FormatNumber(ownNum1), 20, {anchorCcp=ccp(0,0.5), childNum=1})

    -- 抽奖道具
    local drawProp = acZbbkVoApi:getDrawPropInfo()
    local itemSp2, iconScale = G_getItemIcon(drawProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemSp2:setTouchPriority(-(self.layerNum-1)*20-3)
    itemSp2:setAnchorPoint(ccp(0.5, 0.5))
    itemSp2:setPosition(ccp(10, numBg2:getPositionY()))
    itemBg:addChild(itemSp2, 1)

    local ownNum2 = acZbbkVoApi:getAcItemNum(drawProp.key)
    local itemNumLb=G_addLb(itemBg, ccp(itemSp1:getPositionX()+iconSize/2 + 5, itemSp2:getPositionY()), "x"..FormatNumber(ownNum2), 20, {anchorCcp=ccp(0,0.5)})

    -- 加号（获取方式）
    local function showGetSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 任务展示弹板
        self:showGetWay()
    end
    local btnAdd = G_addBtn(itemBg,self.layerNum,ccp(itemNumLb:getPositionX()+G_getW(itemNumLb)+10, itemSp2:getPositionY()),"","newUI_plus1.png","newUI_plus1.png",showGetSD,{scale=0.6,anchorCcp=ccp(0,0.5)})

    local rFlag =acZbbkVoApi:checkHasTaskR()
    if rFlag == true then
        G_addSp(btnAdd, ccp(G_getW(btnAdd) - 5, G_getH(btnAdd) - 5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5)})
    end
end

function acZbbkTab1:showGetWay()
    local function updateFunc()
        self:updateUI()
    end
    acZbbkVoApi:showGetTaskSD(self.layerNum+1, updateFunc)
end

-- 抽奖按钮
function acZbbkTab1:addBottomInfo()
    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 140), {anchorCcp=ccp(0.5, 0), opacity=0, childNum=3})
    self.bottomBg = bottomBg
    local drawProp = acZbbkVoApi:getDrawPropInfo()

    local freeNum = acZbbkVoApi:getFreeDrawNum(self.curTreasureID) -- 免费抽奖次数
    local treasureCfg = acZbbkVoApi:getTreasureCfg(self.curTreasureID)

    -- 抽奖按钮
    local function btnHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local drawItemOwnNum = acZbbkVoApi:getAcItemNum(drawProp.key)
        local needNum = 1
        if tag == 2 then
            needNum = acZbbkVoApi:getAcCfg("drawTimes")
        end
        if drawItemOwnNum < needNum and freeNum <= 0 then -- 道具数量不够
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {drawProp.name}))
            self:showGetWay()
            do return end
        end
        if treasureCfg.treasureType == 1 and freeNum > 0 and needNum > 1 then
            G_showTipsDialog(getlocal("ac_ainlt_lb11"))
            do return end
        end

        local function drawFunc()
            local function reqCallBack(zbbkData)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                    if treasureCfg.treasureType ~= 1 then -- 触发宝库                        
                        local realnum = zbbkData.realnum -- 实际抽奖次数
                        if realnum and realnum == 0 then -- 大奖被抽中了
                            local function getCallBack()
                                local function closeCallFunc()
                                    self.curTreasureID=1
                                    self.poolSelectInfo = nil
        
                                    self:updateUI()
                                end
                                -- 刷新宝库列表
                                acZbbkVoApi:showRetSD(self.layerNum+1, closeCallFunc, needNum-realnum)    
                            end
                            self:getTreasureList(getCallBack)
                        else
                            local retNum = needNum - realnum -- 返还的道具数量 bigflag
                            self:showDrawEff(zbbkData, retNum, treasureCfg)
                        end
                    else
                        self:showDrawEff(zbbkData, nil, treasureCfg)
                    end
                end
            end
            if treasureCfg.treasureType == 1 then -- 主题宝库
                acZbbkVoApi:draw(needNum, reqCallBack)
            else -- 触发宝库
                acZbbkVoApi:drawOther(self.poolSelectInfo[1], needNum, reqCallBack, self.curTreasureID)
            end
        end
        drawFunc()
    end

    local btnY = G_is5x(25, 25)
    local itemInfo = acZbbkVoApi:getDrawPropInfo()
    local ownNum = acZbbkVoApi:getAcItemNum(itemInfo.key)
    -- 单次抽奖按钮
    local onceBtnStr = getlocal("ac_zbbk_btnExplore", {1})
    local btnPic1, btnPic2 = "newUI_btn8.png", "newUI_btn8.png"
    if freeNum > 0 then
        onceBtnStr = getlocal("daily_lotto_tip_2")
        btnPic1, btnPic2 = "newUI_btn10.png", "newUI_btn10.png"
    end
    local btnOnce, onceMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 - 135, btnY), onceBtnStr, btnPic1, btnPic2, btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=1, ftag=11})

    -- 多次抽奖按钮
    local btnMult, mulMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 + 135, btnY), getlocal("ac_zbbk_btnExplore", {acZbbkVoApi:getAcCfg("drawTimes")}), "newUI_btn7.png", "newUI_btn7.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=2, ftag=11})

    -- 消耗展示
    local iconSize = 40
    for i = 1, 2, 1 do
        local needNum = 1
        if i == 1 and freeNum > 0 then
        else
            local nodeW = 0
            local nodeX
            local nodeY = 100
            local costNode = CCNode:create()
            costNode:setAnchorPoint(ccp(0.5,0.5))

            if i == 1 then
                needNum = 1
                nodeX = onceMenu:getPositionX()
            elseif i == 2 then
                needNum = acZbbkVoApi:getAcCfg("drawTimes")
                nodeX = mulMenu:getPositionX()
            end
            self.bottomBg:addChild(costNode, 3)
    
    
            local ownStr = "x"..(needNum)
            -- 代币图标
            local drawItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            drawItemIcon:setAnchorPoint(ccp(0, 0.5))
            drawItemIcon:setPosition(ccp(nodeW, 0))
            costNode:addChild(drawItemIcon, 1)
            nodeW = nodeW + iconSize
            -- 代币拥有数量
            local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(ownNumLb)
            costNode:setContentSize(CCSizeMake(nodeW,1))
            costNode:setPosition(ccp(nodeX, nodeY))
            if ownNum < needNum then
                ownNumLb:setColor(G_ColorRed)
            end
        end
    end

    local btnScale = 225/G_getW(btnOnce)
    btnOnce:setScale(btnScale)
    btnMult:setScale(btnScale)

    local lb1 = btnOnce:getChildByTag(11)
    if lb1 and tolua.cast(lb1,"CCLabelTTF") then
        lb1:setScale(1/btnScale)
    end
    local lb2 = btnMult:getChildByTag(11)
    if lb2 and tolua.cast(lb2,"CCLabelTTF") then
        lb2:setScale(1/btnScale)
    end

    -- 抽奖记录按钮
    local function showDrawRecord()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallFunc(record)
            acZbbkVoApi:showDrawRecordSD(self.layerNum+1, record)
        end

        acZbbkVoApi:getDrawRecord(getCallFunc)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-5, onceMenu:getPositionY()+G_getH(btnOnce)/2), "", "adj_icon_record.png", "adj_icon_record.png", showDrawRecord, {anchorCcp=ccp(1, 0.5), childNum=2, touchNum=4})
end

-- 更新某个触发宝库的数据
function acZbbkTab1:updatePoolData(poolInfo)
    if poolInfo then
        local newPoolId = poolInfo[1]
        for k, v in pairs(self.selfList) do
            if G_checkIsSameString(v[1], newPoolId) == true then
                v = poolInfo
                do break end
            end
        end

        for k2, v2 in pairs(self.allList) do
            if G_checkIsSameString(v2[1], newPoolId) == true then
                v2 = poolInfo
                do break end
            end
        end
    end
end

-- 展示抽奖动画
function acZbbkTab1:showDrawEff(zbbkData, retPropNum, treasureCfg)
    if self.effBg and tolua.cast(self.effBg, "LuaCCSprite") then
        self.effBg:removeFromParentAndCleanup(true)
        self.effBg = nil
    end

    -- 格式化对应奖励
    local rInfo = {}
    local tempR = zbbkData.reward
    for k, v in pairs(tempR) do
        local tempR = FormatItem(v)[1]
        G_addPlayerAward(tempR.type,tempR.key,tempR.id,tempR.num,nil,true)

        table.insert(rInfo, tempR)
    end

    -- 宝库大奖
    local superRInfo
    if treasureCfg then
        superRInfo = FormatItem(treasureCfg.superR)[1]
    end

    local function effEnd()
        G_showRewardTip(rInfo,true)

        if zbbkData.treasure then -- 更新宝库数据
            self.poolSelectInfo = zbbkData.treasure
            self.curTreasureID = zbbkData.treasure[3]
            -- self:updatePoolData(zbbkData.treasure)

            self:updateSelfTreasure(zbbkData.treasure)
        end

        local treasureType = treasureCfg and treasureCfg.treasureType or nil
        if treasureType and treasureType ~= 1 and zbbkData.bigflag == true then -- 触发宝库抽中了大奖
            self.poolSelectInfo = nil
            self.curTreasureID = 1
        end
        self:updateUI()

        if self.effBg and tolua.cast(self.effBg, "LuaCCSprite") then
            self.effBg:removeFromParentAndCleanup(true)
            self.effBg = nil
        end

        -- 有触发宝库没（主题宝库抽奖的时候才会触发）
        if zbbkData.treasurelist and SizeOfTable(zbbkData.treasurelist) > 0 then
            local showData = zbbkData.treasurelist[1]
            self:showShareTreasurePanel(showData)
        end
    end

    local effBg
    if self.parent and self.parent.bgLayer then
        effBg = G_addSp_noPlist(self.parent.bgLayer, "public/acZbbk/ac_zbbk_searchBkg.jpg", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=102, callFun=effEnd, layerNum=self.layerNum, touchNum=10})
    else
        effEnd()
        do return end 
    end

    -- local showBg = G_addSp_noPlist(effBg, "public/acZbbk/ac_zbbk_searchBkg.jpg", getCenterPoint(effBg), {anchorCcp=ccp(0.5, 0.5), callFun=effEnd, layerNum=self.layerNum, childNum=-1, touchNum=10})
    -- showBg:setScaleY(G_SH/G_getH(showBg))
    local blackBg = G_addScale9Sp(effBg, getCenterPoint(effBg), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=-1})

    self.effBg = effBg
    local mirrorSp

    -- 抽奖奖励展示
    local function showDrawResult()
        if mirrorSp then
            mirrorSp:setOpacity(0)
        end
        if effBg then
            effBg:setOpacity(0)
        end
        if blackBg then
            blackBg:setOpacity(100)
        end

        local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
        local bw=G_getW(rBg)
        local bh=G_getH(rBg)
    
        local sx=G_SW*0.5
        local sy=bh-20
        G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(36,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10})

        local rNum = SizeOfTable(rInfo)
        local iconW=100
        local iconY=bh-150
        local iconInterval=10
        local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)

        for k, v in pairs(rInfo) do
            local showIcon, iconScale = G_getItemIcon(v, iconW, false)
            showIcon:setAnchorPoint(ccp(0.5, 0.5))
            showIcon:setPosition(ccp(sxIcon+(k-1)*(iconW+iconInterval), iconY))
            rBg:addChild(showIcon, 1)

            if superRInfo and superRInfo.type == v.type and superRInfo.key == v.key then
                G_addOneEff(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end

            local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..v.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
        end

        G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

        -- 返还的奖励数量
        if retPropNum and retPropNum > 0 then
            -- 返还道具
            local iconSize = 40
            local nodeW = 0
            local nodeX = bw/2
            local nodeY = iconY - iconW/2 - 40
            local itemNode = CCNode:create()
            itemNode:setAnchorPoint(ccp(0.5,0.5))
            rBg:addChild(itemNode, 3)

            local lbRet = G_addLb(itemNode, ccp(nodeW, 0), getlocal("ac_zbbk_lbCongratuate1"), G_getLS(20,18), {anchorCcp=ccp(0, 0.5),childNum=1})
            nodeW = nodeW + G_getW(lbRet)

            -- 代币图标
            local itemInfo = acZbbkVoApi:getDrawPropInfo()
            local drawItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            drawItemIcon:setAnchorPoint(ccp(0, 0.5))
            drawItemIcon:setPosition(ccp(nodeW, 0))
            itemNode:addChild(drawItemIcon, 1)
            nodeW = nodeW + iconSize

            -- 代币返还数量
            local retNumLb = G_addLb(itemNode, ccp(nodeW, 0), "x"..retPropNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(retNumLb)

            itemNode:setContentSize(CCSizeMake(nodeW,1))
            itemNode:setPosition(ccp(nodeX, nodeY))
        end
    end

    -- 放大镜
    mirrorSp = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)-540), "ac_zbbk_magnifier.png", {anchorCcp=ccp(0, 1.1), opacity=255, childNum=1})
    mirrorSp:runAction(G_getActionSequence({CCRotateBy:create(1.5, -360), CCCallFuncN:create(showDrawResult), CCDelayTime:create(1.0)}))
end

function acZbbkTab1:showShareTreasurePanel(treasureInfo)
    if self.sharePanel and tolua.cast(self.sharePanel, "LuaCCScale9Sprite") then
        self.sharePanel:removeFromParentAndCleanup(true)
        self.sharePanel = nil
    end

    local treasureId = treasureInfo[3]
    local poolCfg = acZbbkVoApi:getTreasureCfg(treasureId)
    local award = FormatItem(poolCfg.superR)[1]
    local moveTargetPos = ccp(G_SW - 65, G_SH-355) -- 需要移动到的点
    local sharePanel
    local uiBkg
    local closeLb

    local function shareHandler()
        local hasAlliance=allianceVoApi:isHasAlliance()
        if hasAlliance==false then
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            base.lastSendTime=base.serverTime
            local message=getlocal("ac_zbbk_lbMessage")
            local params=playerVoApi:getPlayerDataForChatMsg(1,2,message)
            params["zbbkShareData"]={treasureInfo=treasureInfo, uid=playerVoApi:getUid(), showPic=award.pic}

            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
        else
            local function sendReportHandle(tag,object)
                base.lastSendTime=base.serverTime
                local channelType=tag or 1
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                local message=getlocal("ac_zbbk_lbMessage")
                local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
                params["zbbkShareData"]={treasureInfo=treasureInfo, uid=playerVoApi:getUid(), showPic=award.pic}

                local aid=playerVoApi:getPlayerAid()
                if channelType==1 then
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                elseif aid then
                    chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
            end
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
            allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
        end
    end
    local function touchClose()
        local function removeBg()
            if self.sharePanel and tolua.cast(self.sharePanel, "LuaCCSprite") then
                self.sharePanel:removeFromParentAndCleanup(true)
                self.sharePanel = nil
            end
        end
        local function hideBg()
            if self.sharePanel and tolua.cast(self.sharePanel, "LuaCCSprite") then
                self.sharePanel:setOpacity(0)
            end
            if closeLb then
                closeLb:setVisible(false)
            end
        end
        if uiBkg then
            local move1 = CCMoveTo:create(0.5, moveTargetPos)
            local scale1 = CCScaleTo:create(0.1,0.1,0.3)
            local acArr=CCArray:create()
            acArr:addObject(move1)
            acArr:addObject(scale1)
            local spawn=CCSpawn:create(acArr)
            uiBkg:runAction(G_getActionSequence({CCCallFuncN:create(hideBg), spawn, CCCallFuncN:create(removeBg)}))
        else
            removeBg()
        end
    end

    if self.parent and self.parent.bgLayer then
        sharePanel = G_addScale9Sp(self.parent.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), anchorCcp=ccp(0.5, 0.5), childNum=101, callFun=touchClose, layerNum=self.layerNum, touchNum=11, opacity=180})
    end
    if sharePanel then
        -- 背景
        uiBkg = G_addSp_noPlist(sharePanel, "public/acZbbk/ac_zbbk_shareBkg.png", ccp(G_getW(sharePanel)/2, G_getH(sharePanel)/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        
        -- 图标底
        local iconBg = G_addSp(uiBkg, ccp(90, G_getH(uiBkg)-40), "ac_zbbk_iconBg.png", {anchorCcp=ccp(0.5, 1), opacity=255, childNum=1})
        -- 大奖图标
        G_addSp(uiBkg, ccp(iconBg:getPositionX(), G_getH(uiBkg)-108), award.pic, {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=2})
        -- 描述
        local lbY = G_getLS(G_getH(uiBkg)-67, G_getH(uiBkg)-20)
        local descLb1 = G_addWrapLb(uiBkg, ccp(190, lbY), getlocal("ac_zbbk_lbCongratuate"), G_getLS(20,18), 440, {anchorCcp=ccp(0, 1),lbType="left"})
        
        local getP = acZbbkVoApi:getShopPropInfo()
        local getNum = acZbbkVoApi:getAcCfg("giftcard")
        local descStr = getlocal("ac_zbbk_lbExploreGet", {getP.name, getNum})

        local descLb2 = G_addWrapLb(uiBkg, ccp(descLb1:getPositionX(), descLb1:getPositionY()-G_getH(descLb1)-10), descStr, G_getLS(20,18), 440, {anchorCcp=ccp(0, 1),lbType="left"})
        -- 分享按钮
        local btnShre = G_addBtn(uiBkg, self.layerNum, ccp(G_getW(uiBkg) - 20, 20), getlocal("read_email_report_share"), "newUI_btn6.png", "newUI_btn6.png", shareHandler, {anchorCcp=ccp(1, 0), childNum=2, touchNum=11})
        -- 关闭提示
        closeLb = G_addLb(uiBkg, ccp(G_getW(uiBkg)/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
    end
    self.sharePanel = sharePanel
end

function acZbbkTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 按钮部分
        self:addBottomInfo()
        -- 刷新道具展示
        self:refreshItemNode()
        -- 刷新主题部分
        self:refreshMainContent()
        -- 刷新我的宝库红点
        self:refreshPropRed()
    end
end

function acZbbkTab1:dispose()
    G_rp("public/acBsky/acBsky")
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    self.layerNum = nil
    if self.effectPlist then
        spriteController:removePlist(self.effectPlist.plist)
        spriteController:removeTexture(self.effectPlist.png)
        self.effectPlist = nil
    end

    if self.plistTb then
        spriteController:removePlist(self.plistTb.plist)
        spriteController:removeTexture(self.plistTb.png)
        self.plistTb = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

