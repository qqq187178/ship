
-- 深海秘宝 秘宝主界面 
relicMainDialog=commonDialog:new()

function relicMainDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/relic/relicImage1")
    G_ap("public/relic/relicImage3")
    G_ap("public/relic/relicPicImage1")
    G_ap("public/relic/relicPicImage2")
    return nc
end

function relicMainDialog:dispose()

    eventDispatcher:removeEventListener("relic.main.refresh",self.refreshListener)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/relic/relicImage1")
    G_rp("public/relic/relicImage3")
    G_rp("public/relic/relicPicImage1")
    G_rp("public/relic/relicPicImage2")
    G_rj("public/relic/relic_bkg_1.jpg")
end

function relicMainDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)

    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/relic/relic_bkg_1.jpg", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})

    local titleLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_getPy(bkgSp)-43), getlocal("relic_tower"), G_getLS(24,18), 170, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", isBold=true})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_getPy(bkgSp)-45), 4, "relic_info_",{touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=1})

    local bottomBgSp = G_addSp(self.bgLayer, ccp(G_SW/2,0), "relic_bottomBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
    G_addSp(bottomBgSp, ccp(G_getW(bottomBgSp)/2,G_getH(bottomBgSp)/2), "relic_bottomLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local function btnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            relicVoApi:showTotalAttSD(self.layerNum+1,self)
        elseif tag == 12 then
            relicVoApi:showGameDialog(self.layerNum+1)
        elseif tag == 13 then
            G_goto(GT_build, self.layerNum+1, nil, {bid=127, noCloseAll=true})
        end
    end

    -- 总属性加成
    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), nil, "relic_btnAtt.png","relic_btnAtt.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(45, G_getPy(bkgSp)-45)
    btnItem1:setTag(11)

    -- 玩法 旋涡探宝
    local btnItem2 = GetButtonItem6("relic_btnGame.png",btnHandler)
    btnMenu:addChild(btnItem2)
    btnItem2:setAnchorPoint(ccp(0.5,0.5))
    btnItem2:setPosition(160, 55)
    btnItem2:setTag(12)
    G_addWrapLb(btnItem2, ccp(G_getW(btnItem2)/2, 16), getlocal("relic_game_title"), G_getLS(20,16), 300, {anchorCcp=ccp(0.5, 1),childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(173,148,113)})

    -- 建筑升级 潜艇整备
    local btnItem3 = GetButtonItem6("relic_btnBuild.png",btnHandler)
    btnMenu:addChild(btnItem3)
    btnItem3:setAnchorPoint(ccp(0.5,0.5))
    btnItem3:setPosition(G_SW-160, G_getPy(btnItem2))
    btnItem3:setTag(13)
    G_addWrapLb(btnItem3, ccp(G_getW(btnItem3)/2, 16), getlocal("relic_build_title"), G_getLS(20,16), 300, {anchorCcp=ccp(0.5, 1),childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(173,148,113)})

    local collectBgSp = G_addSp(self.bgLayer, ccp(G_SW-25,G_SH-175), "relic_labelBg1.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=1})

    self.collectLb = G_addWrapLb(collectBgSp, ccp(G_getW(collectBgSp)-5, G_getH(collectBgSp)/2), getlocal("relic_collect",{relicVoApi:getRelicNum(), SizeOfTable(relicVoApi:getCfg("relicList"))}), G_getLS(20,16), 150, {anchorCcp=ccp(1, 0.5),childNum=1, lbType="right", lbTypeV="center", fColor=G_newYellowColor})

    self:initRelicTower()

    local function refreshListener(event,data)
        if self:checkCanRefresh() == true then
            if G_isNull(self.collectLb) == false then
                self.collectLb:setString(getlocal("relic_collect",{relicVoApi:getRelicNum(), SizeOfTable(relicVoApi:getCfg("relicList"))}))
            end
            if data and data.towerFlag == true then
                self:initRelicTower()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("relic.main.refresh",refreshListener)
end

function relicMainDialog:initRelicTower()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.relicLayer) == false then
        self.relicLayer:removeFromParentAndCleanup(true)
        self.relicLayer = nil
    end

    self.relicLayer = CCLayer:create()
    self.relicLayer:setPosition(0,0)
    self.bgLayer:addChild(self.relicLayer)

    local addPosTb = relicVoApi:getTowerPosTb()
    for towerId, v in pairs(addPosTb) do
        
        local relicKey = relicVoApi:getTowerEquipId(towerId)

        local function clickHandler(p1,p2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag == 11 or tag == 12 then
                relicVoApi:showInfoSD(self.layerNum+1,self,nil,towerId)
            elseif tag == 13 then
                relicVoApi:showInfoSD(self.layerNum+1,self,relicKey,towerId)
            end
        end

        if relicKey == -1 then
            G_addSp(self.relicLayer, ccp(v.x,G_SH-(1136-v.y)), "relic_btnLock.png", {layerNum=self.layerNum, touchNum=6, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=2, tag=11})
        elseif relicKey == 0 then
            local addSp = G_addSp(self.relicLayer, ccp(v.x,G_SH-(1136-v.y)), "relic_btnAdd.png", {layerNum=self.layerNum, touchNum=6, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=2, tag=12})
        else
            local relicSp = G_addSp(self.relicLayer, ccp(v.x,G_SH-(1136-v.y)), relicVoApi:getRelicPic(relicKey), {layerNum=self.layerNum, touchNum=6, scale=0.6, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=3, tag=13})
            local relicLv = relicVoApi:getRelicLevel(relicKey)
            local lvBgSp = G_addSp(self.relicLayer, ccp(G_getPx(relicSp),G_getPy(relicSp)-80), "relic_lvBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2, G_getH(lvBgSp)/2), G_LV()..relicLv, 20, 80, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(254,244,164)})
        end

    end
end

function relicMainDialog:initTableView()
    
end

function relicMainDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    -- if G_isNull(self.rewardBtnItem) == false then
    --     if trioWarVoApi:checkCanReward() == true then
    --         G_addRedPointSp(self.rewardBtnItem,ccp(48,48))
    --     else
    --         G_removeRedPointSp(self.rewardBtnItem)
    --     end
    -- end

end


