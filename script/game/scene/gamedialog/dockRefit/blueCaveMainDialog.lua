
-- 海底蓝洞 主界面
blueCaveMainDialog=commonDialog:new()

function blueCaveMainDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/dockRefit/blueCaveImage")
    return nc
end

function blueCaveMainDialog:dispose()
    eventDispatcher:removeEventListener("blueCave.main.refresh",self.refreshListener)
    -- base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    base.pauseSync = false

    G_rp("public/dockRefit/blueCaveImage")
    G_rj("public/dockRefit/dockRefit_bkg2.jpg")
end

function blueCaveMainDialog:resetTab()

    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self:initContent()

    base.pauseSync = true
end

function blueCaveMainDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/dockRefit/dockRefit_bkg2.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    local paramTb = {}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 6, "blueCave_mainInfo",{touchNum=8,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    G_addWrapLb(self.contentBg, ccp(25, G_SH-120), getlocal("blueCave_resetTimeDesc",{blueCaveVoApi:getCfg("weekEnd"),blueCaveVoApi:getCfg("weekReset")}), 22, 400,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1})

    self:initEnemyTroopInfo()
    self:initAttackBtn()
    if blueCaveVoApi:checkShowSelectBuff() == true then
        blueCaveVoApi:showSelectBuffSD(self.layerNum+1,self)
    end

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print(tag)
        if tag == 11 then
            blueCaveVoApi:showSetTroopDialog(self.layerNum+1)
        elseif tag == 12 then
            blueCaveVoApi:showBuffDisplaySD(self.layerNum+1,self)
        elseif tag == 13 then
            blueCaveVoApi:showRewardDisplaySD(self.layerNum+1,self,2)
        elseif tag == 14 then
            blueCaveVoApi:showRankDialog(self.layerNum+1)
        elseif tag == 15 then
            blueCaveVoApi:showOwnBuffSD(self.layerNum+1,self)
        end
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2-180, 70), getlocal("blueCave_funcBtn1"), "crossDrill_troop.png","crossDrill_troop.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2-60, 70), getlocal("blueCave_funcBtn2"), "adj_icon_buff.png","adj_icon_buff.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2+60, 70), getlocal("blueCave_funcBtn3"), "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=13, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW/2+180, 70), getlocal("blueCave_funcBtn4"), "adj_icon_rank.png","adj_icon_rank.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=14, anchorCcp=ccp(0.5,0.5), touchNum=8})
    
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-35, G_SH-265), nil, "blueCave_buffInfo.png","blueCave_buffInfo.png", clickHandler, {useBtn6=true, tag=15, anchorCcp=ccp(0.5,0.5), touchNum=8})

    -- base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            self:refresh()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("blueCave.main.refresh",refreshListener)
end

function blueCaveMainDialog:initEnemyTroopInfo()
    
    if G_isNull(self.troopLayer) == false then
        self.troopLayer:removeFromParentAndCleanup(true)
        self.troopLayer = nil
    end

    local bgWidth, bgHeight = G_SW-20, 500
    self.troopLayer = CCLayer:create()
    self.troopLayer:setContentSize(CCSizeMake(bgWidth, bgHeight))
    self.troopLayer:setPosition(10, G_SH-G_is5x(305,185)-bgHeight)
    self.contentBg:addChild(self.troopLayer)

    -- G_addScale9Sp(self.troopLayer, ccp(bgWidth/2,bgHeight/2), "dockRefit_borderBg1.png", CCRect(142, 42, 2, 2), CCSizeMake(bgWidth,bgHeight), {anchorCcp=ccp(0.5,0.5), childNum=3})

    G_addWrapLb(self.troopLayer, ccp(bgWidth/2, bgHeight+20), getlocal("blueCave_curDeep",{blueCaveVoApi:getCurLevel()}), 20, 400,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1})

    local function clickFleetHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(sceneGame,tag,self.layerNum+1,true)
    end
    local troopList = blueCaveVoApi:getEmemyTroop()
    local initFlag = false
    local ty = G_getH(self.troopLayer) + 205
    local posTb = {ccp(122,ty-469), ccp(298,ty-555), ccp(472,ty-636), ccp(175,ty-285), ccp(352,ty-372), ccp(526,ty-454)}
    for k, v in pairs(troopList) do
        if v[1] and v[2] then

            G_addSp(self.troopLayer, posTb[k], "troops_boatBkg.png", {anchorCcp=ccp(0.5,0.5),childNum=4})

            local fleetId = tonumber(RemoveFirstChar(v[1]))
            local sp = tankVoApi:getFleetPicSp(fleetId,clickFleetHandler,3,nil,nil,true)
            sp:setTag(fleetId)
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setScale(0.55)
            sp:setPosition(posTb[k])
            sp:setTouchPriority(-(self.layerNum-1)*20-8)
            self.troopLayer:addChild(sp,5)

            local num = v[2]
            local lbColor = colorCfg[getlocal(tankCfg[fleetId].name)]
            local numLb = G_addWrapLb(self.troopLayer, ccp(G_getPx(sp)+60, G_getPy(sp)-40), num, 20, 80,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=5,isBold=true, fColor=lbColor, })

            G_addScale9Sp(self.troopLayer, ccp(G_getPx(numLb),G_getPy(numLb)), "IconBgNum.png", CCRect(5, 5, 1, 1), CCSizeMake(numLb:getContentSize().width+2,numLb:getContentSize().height+6), {anchorCcp=ccp(0.5,0.5), childNum=3})
             
            initFlag = true
        end
    end

    if initFlag == false then
        G_addWrapLb(self.troopLayer, getCenterPoint(self.troopLayer), getlocal("blueCave_noTroops2"), 22, 500,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=5,isBold=true})
    end
    
end

function blueCaveMainDialog:initAttackBtn()
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end

    local posY = G_SH - G_is5x(305,185) - 500
    local bgWidth, bgHeight = G_SW, posY - 130
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(bgWidth, bgHeight))
    self.btnLayer:setPosition(0, posY-bgHeight)
    self.contentBg:addChild(self.btnLayer)

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print(tag)
        if tag == 11 then
            local function requestCallBack()
                self:refresh()
            end
            if blueCaveVoApi:checkDead() == true then
                blueCaveVoApi:requestReset(requestCallBack)
            else
                blueCaveVoApi:requestBattle(requestCallBack,self.layerNum)
            end
        elseif tag == 12 then
            blueCaveVoApi:showRaidSD(self.layerNum+1,self)
        end
    end
    local btnStr = getlocal("blueCave_funcBtn7")
    local btnPic = "blueCave_attackBtn.png"
    if blueCaveVoApi:checkDead() == true then
        btnStr = getlocal("blueCave_funcBtn6")
        btnPic = "blueCave_resetBtn.png"
        G_addWrapLb(self.btnLayer, ccp(bgWidth/2,bgHeight/2-70), getlocal("blueCave_resetPrompt3",{blueCaveVoApi:getLeftResetNum()}), 20, 500,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=5})
    elseif blueCaveVoApi:getTurnAttackNum() > 0 then
        btnStr = getlocal("blueCave_funcBtn5")
    end
    G_addBtn(self.btnLayer, self.layerNum, ccp(bgWidth/2, bgHeight/2+10), btnStr, btnPic, btnPic, clickHandler, {textWidth=120, textPosType=2, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    if blueCaveVoApi:checkCanRaid() == true then
        G_addBtn(self.btnLayer, self.layerNum, ccp(500, bgHeight/2), nil, "blueCave_raid.png","blueCave_raid.png", clickHandler, {useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})    
    end
end

function blueCaveMainDialog:refresh()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == false then
        G_showLoginLoading()
        self:initEnemyTroopInfo()
        self:initAttackBtn()
        if blueCaveVoApi:checkShowSelectBuff() == true then
            blueCaveVoApi:showSelectBuffSD(self.layerNum+1,self)
        end
        G_cancleLoginLoading()
    end
end

function blueCaveMainDialog:initTableView()
end

function blueCaveMainDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
end