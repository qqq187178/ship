-- 活动 元宵城堡 主界面
acYxcbDialog=commonDialog:new()

function acYxcbDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdx = 1 -- 当前选中的灯

    G_ap("public/acYxcb/acYxcbImage")
    G_ap("public/acYxcb/acYxcbPicImage_v"..acYxcbVoApi:getVersion())

    return nc
end

function acYxcbDialog:initTableView()
    self:initContent()
end

function acYxcbDialog:initContent()

    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/acYxcb/acYxcb_bkg1_v"..acYxcbVoApi:getVersion()..".jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    G_addSp(self.bgLayer, ccp(G_SW/2, 0), "acYxcb_bottomBg_v"..acYxcbVoApi:getVersion()..".png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 7, "acYxcb_v"..acYxcbVoApi:getVersion().."_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

    local st1, et1 = acYxcbVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-118), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,0), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)+G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acYxcbVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-122), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    self:initLight()
    self:initBoxSchedule()
    self:initLightSchedule()

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acYxcbVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("acOver"))
            do return end
        end
        
        local num = 99
        local propKey = acYxcbVoApi:getCfg("boxId")[self.selectIdx]
        local ownNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propKey)))
        if ownNum < num then
            num = ownNum
        end

        if num < 1 then
            G_showTipsDialog(getlocal("notenoughprop"))
            do return end
        end

        local function rCallBack()
            self:initLight()
            self:showRewardAction()
            self:refreshOpenBtnLb()
        end
        acYxcbVoApi:requestOpen(rCallBack,self.selectIdx,num)
    end

    local _, __, lb = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, G_SH-615), getlocal("acYxcb_btnOpen"), "acYxcb_btnOpen_v"..acYxcbVoApi:getVersion()..".png","acYxcb_btnOpen_v"..acYxcbVoApi:getVersion()..".png", clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8, fColor=G_ColorBlack, fsize=G_getLS(24, 18)})

    local lbPosY = 31
    if acYxcbVoApi:getVersion() == 2 then
        lbPosY = 49
    end

    lb:setPositionY(lbPosY)

    self.btnLb = lb
end

function acYxcbDialog:refreshOpenBtnLb()
    if G_isNull(self.btnLb) == false and self.selectIdx then
        local num = 99
        local propKey = acYxcbVoApi:getCfg("boxId")[self.selectIdx]
        local ownNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propKey)))
        if ownNum < num then
            num = ownNum
        end
        if num > 0 then
            self.btnLb:setString(getlocal("acYxcb_btnOpen").."x"..num)
        else
            self.btnLb:setString(getlocal("acYxcb_btnOpen"))
        end
    end
end

function acYxcbDialog:showRewardAction()

    -- 宝箱经验
    local boxItem = FormatItem(acYxcbVoApi:getCfg("upProp"), nil, true)[1]
    -- 灯笼经验
    local lightItem = FormatItem(acYxcbVoApi:getCfg("progressProp"), nil, true)[1]

    local function showAc(sp, pos1, pos2, delayT, cb)

            if G_isNull(sp) == true then
                do return end
            end
            local acDelay1 = CCDelayTime:create(delayT)
            local acMove1 = CCMoveTo:create(0.4, pos1)
            local acMove2 = CCMoveTo:create(0.4, pos2)
            local function acCb2()
                if G_isNull(sp) == false then
                    local acScale1 = CCScaleTo:create(0.8, 0.6)
                    local acRotate1 = CCRotateTo:create(0.8, 180)
                    local acOpacity1 = CCFadeTo:create(0.2, 255)
                    sp:runAction(CCSpawn:createWithTwoActions(acScale1, acRotate1))
                    sp:runAction(acOpacity1)
                end
            end
            local acFunc2 = CCCallFunc:create(acCb2)
            local function acCb1()
                if G_isNull(sp) == false then
                    sp:removeFromParentAndCleanup(true)
                    sp = nil
                    if cb ~= nil then
                        cb()
                    end
                    
                end
            end
            local acFunc1 = CCCallFunc:create(acCb1)
            local acSeq1 = G_getActionSequence({acDelay1, acFunc2, acMove1, acMove2, acFunc1})
            sp:runAction(acSeq1)
        end

    if G_isNull(self.boxBtnItem) == false then
        local boxPos = ccp(G_getPx(self.boxBtnItem), G_getPy(self.boxBtnItem))

        local boxSp1 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-265), boxItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
        local boxSp2 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-265), boxItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
        local boxSp3 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-265), boxItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})

        local function refreshCb1()
            local function acCallBack()
                self:initBoxSchedule()
            end
            G_addOneEff(self.bgLayer, boxPos, 8, "acYxcb_eff_light_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=acCallBack})
        end
        showAc(boxSp1, ccp(450, G_SH-455), boxPos, 0, refreshCb1)
        showAc(boxSp2, ccp(500, G_SH-420), boxPos, 0.2)
        showAc(boxSp3, ccp(400, G_SH-485), boxPos, 0.4)
    end

    local lightPos = ccp(580, G_SH-650)
    if acYxcbVoApi:getVersion() == 2 then
        lightPos = ccp(580, G_SH-605)
    end

    local function refreshCb2()
        local function acCallBack()
            self:initLightSchedule()
        end
        G_addOneEff(self.bgLayer, lightPos, 8, "acYxcb_eff_light_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=acCallBack, scale=0.75})
    end

    local lightSp1 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-265), lightItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
    local lightSp2 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-265), lightItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
    local lightSp3 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-265), lightItem.pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})

    showAc(lightSp1, ccp(400, G_SH-450), lightPos, 0.2, refreshCb2)
    showAc(lightSp2, ccp(500, G_SH-375), lightPos, 0.4)
    showAc(lightSp3, ccp(450, G_SH-405), lightPos, 0.6)

end

function acYxcbDialog:initLight()

    if self:checkCanRefresh() == false then
        do return end
    end
    
    if G_isNull(self.lightNode) == false then
        self.lightNode:removeFromParentAndCleanup(true)
        self.lightNode = nil
    end

    self.lightNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=1})

    if self.selectIdx ~= nil then
        
        local bigLightPosX, bigLightPosY = G_SW/2+10, G_SH-320

        if acYxcbVoApi:getVersion() == 2 then
            bigLightPosX = G_SW/2 - 5
            bigLightPosY = G_SH-285
        end

        local function showLightRwdHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local propKey = acYxcbVoApi:getCfg("boxId")[self.selectIdx]
            local rwdTb = G_rewardFromPropCfg(propKey, true)
            -- 宝箱经验
            local boxItem = FormatItem(acYxcbVoApi:getCfg("upProp"), nil, true)[1]
            -- 灯笼经验
            local lightItem = FormatItem(acYxcbVoApi:getCfg("progressProp"), nil, true)[1]
            G_showReward5(self.layerNum+1, CCSizeMake(530, 500), getlocal("acYxcb_rwdDisplayTitle",{boxItem.name, lightItem.name}), rwdTb, getlocal("ac_zbjlds_rewardDisplay"), 4, {noFormat=true, showProNum=true})
        end

        G_addTouchSprite(self.lightNode, ccp(bigLightPosX, bigLightPosY), "acYxcb_light_"..self.selectIdx.."_2_v"..acYxcbVoApi:getVersion()..".png", {layerNum=self.layerNum, touchNum=6, callFun=showLightRwdHandler, anchorCcp=ccp(0.5,0.5), childNum=3, tag=101})

        if acYxcbVoApi:getVersion() == 2 then
            G_addSp(self.lightNode, ccp(bigLightPosX+5, bigLightPosY-40), "acYxcb_lightEff_v"..acYxcbVoApi:getVersion()..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})
        end
    end

    local function clickLightHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isNull(self.lightNode) == true then
            do return end
        end

        local idx = tag - 200
        if self.selectIdx == idx then
            do return end
        end

        if self.selectIdx ~= idx then

            local oldSp = tolua.cast(self.lightNode:getChildByTag(200+self.selectIdx), "CCSprite")
            if oldSp then
                G_changeSprite(oldSp, "acYxcb_light_"..self.selectIdx.."_1_v"..acYxcbVoApi:getVersion()..".png")

                if acYxcbVoApi:getVersion() == 2 then
                    local bgSp = tolua.cast(oldSp:getChildByTag(41), "CCSprite")
                    if bgSp then
                        G_changeSprite(bgSp, "acYxcb_selectBg1_v"..acYxcbVoApi:getVersion()..".png")
                    end

                    local selectEffSp = tolua.cast(oldSp:getChildByTag(42), "CCSprite")
                    if selectEffSp then
                        selectEffSp:setVisible(false)
                    end
                end
            end

            local newSp = tolua.cast(self.lightNode:getChildByTag(200+idx), "CCSprite")
            if newSp then
                G_changeSprite(newSp, "acYxcb_light_"..idx.."_2_v"..acYxcbVoApi:getVersion()..".png")
                if acYxcbVoApi:getVersion() == 2 then
                    local bgSp = tolua.cast(newSp:getChildByTag(41), "CCSprite")
                    if bgSp then
                        G_changeSprite(bgSp, "acYxcb_selectBg2_v"..acYxcbVoApi:getVersion()..".png")
                    end

                    local selectEffSp = tolua.cast(newSp:getChildByTag(42), "CCSprite")
                    if selectEffSp then
                        selectEffSp:setVisible(true)
                    end
                end
            end

            local sp = tolua.cast(self.lightNode:getChildByTag(101), "CCSprite")
            if sp then
                G_changeSprite(sp, "acYxcb_light_"..idx.."_2_v"..acYxcbVoApi:getVersion()..".png")
            end

            self.selectIdx = idx

            self:refreshOpenBtnLb()
        end
    end

    local lightNum = #acYxcbVoApi:getCfg("boxId")
    local posXTb = G_getIconSequencePosx(2,G_SW/lightNum,G_SW/2,lightNum)
    local posYTb = {G_SH-860, G_SH-860, G_SH-860, G_SH-860}
    local lightScale = 0.64
    local numLbColor = G_ColorBlack
    if acYxcbVoApi:getVersion() == 2 then
        lightScale = 0.42
        numLbColor = G_ColorWhite
        posYTb = {G_SH-730, G_SH-790, G_SH-790, G_SH-730}
    end
    for k, v in pairs(acYxcbVoApi:getCfg("boxId")) do
        
        local lightSp = G_addTouchSprite(self.lightNode, ccp(posXTb[k],posYTb[k]), "acYxcb_light_"..k.."_"..(self.selectIdx==k and 2 or 1).."_v"..acYxcbVoApi:getVersion()..".png", {layerNum=self.layerNum, touchNum=6, callFun=clickLightHandler, anchorCcp=ccp(0.5,0.5), childNum=3, tag=200+k, scale=lightScale})

        local numBgPosX, numBgPosY = G_getW(lightSp)/2-5, G_getH(lightSp)
        if acYxcbVoApi:getVersion() == 2 then
            numBgPosX = G_getW(lightSp)/2-10
            numBgPosY = -90
        end
        local numBgSp = G_addSp(lightSp, ccp(numBgPosX, numBgPosY), "acYxcb_numBg_v"..acYxcbVoApi:getVersion()..".png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1, tag=36, scale=1/lightScale})

        G_addWrapLb(numBgSp, ccp(G_getW(numBgSp)/2, G_getH(numBgSp)/2), bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v))), G_getLS(20,16), G_getW(numBgSp)-10, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=numLbColor})

        if acYxcbVoApi:getVersion() == 2 then

            G_addSp(lightSp, ccp(G_getW(lightSp)/2, G_getH(lightSp)/2-10), "acYxcb_selectBg"..(self.selectIdx==k and 2 or 1).."_v"..acYxcbVoApi:getVersion()..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=-1, tag=41, scale=1/lightScale})

            local selectEffSp = G_addSp(lightSp, ccp(G_getW(lightSp)/2, G_getH(lightSp)/2), "acYxcb_selectEff_v"..acYxcbVoApi:getVersion()..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=42, scale=1/lightScale})
            selectEffSp:setVisible(self.selectIdx == k)
        end
    end

    self:refreshOpenBtnLb()
end

function acYxcbDialog:initBoxSchedule()
    
    if self:checkCanRefresh() == false then
        do return end
    end
    
    if G_isNull(self.boxNode) == false then
        self.boxNode:removeFromParentAndCleanup(true)
        self.boxNode = nil
    end

    self.boxNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=1})

    local cur, max = acYxcbVoApi:getBoxSchedule()

    local barPosY = G_SH-560
    if acYxcbVoApi:getVersion() == 2 then
        barPosY = G_SH-520
    end

    local barSp = AddProgramTimer(self.boxNode,ccp(G_SW/2,barPosY),11,22,nil,"acYxcb_bar_1.png","acYxcb_bar_2.png",33)
    barSp:setPercentage((cur/max)*100)

    G_addWrapLb(self.boxNode, ccp(G_getPx(barSp), G_getPy(barSp)+G_getH(barSp)/2), getlocal("ac_redbagback_lb3",{cur, max}), 20, 200, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center", lbTypeV="bottom", tag=37})

    local function clickBtnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acYxcbVoApi:showBoxRwdSD(self.layerNum+1,self)
    end

    self.boxBtnItem = G_addBtn(self.boxNode, self.layerNum, ccp(0,0), nil, "acYxcb_box.png","acYxcb_box.png", clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8})
    self.boxBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    self.boxBtnItem:setPosition(G_getPx(barSp)+G_getW(barSp)/2-30, G_getPy(barSp))
end

function acYxcbDialog:initLightSchedule()
    
    if self:checkCanRefresh() == false then
        do return end
    end
    
    if G_isNull(self.lightBarNode) == false then
        self.lightBarNode:removeFromParentAndCleanup(true)
        self.lightBarNode = nil
    end

    self.lightBarNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=1})

    local cur, max = acYxcbVoApi:getLightSchedule()

    local barPosY = G_SH-650
    if acYxcbVoApi:getVersion() == 2 then
        barPosY = G_SH-605
    end

    local barSp = AddProgramTimer(self.lightBarNode,ccp(580,barPosY),101,102,nil,"acYxcb_bar_3.png","acYxcb_bar_4.png",103,nil,nil,nil,nil,1)
    barSp:setRotation(-90)
    barSp:setPercentage((cur/max)*100)

    G_addWrapLb(self.lightBarNode, ccp(G_getPx(barSp), G_getPy(barSp)-G_getH(barSp)/2-4), getlocal("ac_redbagback_lb3",{cur, max}), 20, 120, {anchorCcp=ccp(0.5, 0.5), childNum=11, lbType="center", lbTypeV="center"})

    local rwdItem = acYxcbVoApi:getLightRwdItem()
    if rwdItem then
        G_addItem(self.lightBarNode,self.layerNum,ccp(G_getPx(barSp), G_getPy(barSp)), 80, rwdItem,{anchorCcp=ccp(0.5,0.5),touchNum=3, childNum=12, isNoBg=true})
    end

    if cur >= max then
        local function rewardHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rCallBack()
                self:initLight()
                self:initLightSchedule()
            end
            acYxcbVoApi:requestLightRwd(rCallBack,max)
        end
        local rwdBtnSp = G_addSp(self.lightBarNode, ccp(G_getPx(barSp), G_getPy(barSp)), "acYxcb_bar_3.png", {layerNum=self.layerNum, touchNum=8, callFun=rewardHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})
        rwdBtnSp:setVisible(false)
    end
end

function acYxcbDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.boxBtnItem) == false then
        if acYxcbVoApi:checkBoxCanReward() == true then
            G_addRedPointSp(self.boxBtnItem, ccp(79,45))
        else
            G_removeRedPointSp(self.boxBtnItem)
        end
    end

end

function acYxcbDialog:dispose()
    -- eventDispatcher:removeEventListener("acFyjh.main.refresh",self.refreshListener)
    G_rp("public/acYxcb/acYxcbImage")
    G_rp("public/acYxcb/acYxcbPicImage_v"..acYxcbVoApi:getVersion())
    G_rj("public/acYxcb/acYxcb_bkg1_v"..acYxcbVoApi:getVersion()..".jpg")
    -- base.pauseSync = false
    -- base:removeFromNeedRefresh(self)
end