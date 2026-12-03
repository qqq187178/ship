-- 活动 飞鹰计划 主界面
acFyjhDialog=commonDialog:new()

function acFyjhDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acFyjh/acFyjhImage1")
    base.pauseSync = true
    return nc
end

function acFyjhDialog:initTableView()
    local function rCallBack()
        self:initContent()
        base:addNeedRefresh(self)
        local function rankCallBack()
            self:initMiniRank()
        end
        acFyjhVoApi:requestRankList(rankCallBack)
    end
    acFyjhVoApi:requestGet(rCallBack)
end

function acFyjhDialog:initContent()

    self.panelLineBg:setVisible(false)

    G_addSp_noPlist(self.bgLayer, "public/acFyjh/acFyjh_bkg1.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local paramTb = {nil,nil,{acFyjhVoApi:getCfg("rankLimit")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 4, "acFyjh_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

    local st1, et1 = acFyjhVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-118), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,0), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)+G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acFyjhVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-122), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        elseif tag == 12 then
            acFyjhVoApi:showRwdDisplaySD(self.layerNum+1,self)
        end
    end

    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("activity_tjlb_title"), "tjlb_enterIcon.png","tjlb_enterIcon.png", clickBtnHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(G_SW-60, 200)

    local btnItem2 = GetButtonItem6("adj_icon_rewardPreview.png",clickBtnHandler)
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)
    btnItem2:setAnchorPoint(ccp(0.5,1))
    btnItem2:setPosition(G_SW-50, G_SH-180)

    self:initGameBtn()

    local function refreshListener(event,data)
        if G_isNull(self.bgLayer) == false then
            G_showLoginLoading()
            self:initGameBtn()
            G_cancleLoginLoading()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("acFyjh.main.refresh",refreshListener)
end

function acFyjhDialog:initGameBtn()

    if G_isNull(self.gameMenu) == false then
        self.gameMenu:removeFromParentAndCleanup(true)
        self.gameMenu = nil
    end

    local costItem = acFyjhVoApi:getCostItem()

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acFyjhVoApi:showGameDialog(self.layerNum+1)
        elseif tag == 12 then
            require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
            acFhjtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "fyjh", acFyjhVoApi:getCfg("getActive"))
        end
    end

    local btnItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("acFyjh_gameBtn"), "newUI_btn5.png","newUI_btn5.png", clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8, tag=11})
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    btnItem:setPosition(G_SW/2, 200)
    self.gameMenu = btnMenu

    local ownNum = FormatNumber(acFyjhVoApi:getPropNum(costItem.key))
    local numLb = G_addLb(btnItem, ccp(G_getW(btnItem)/2,G_getH(btnItem)+20), ownNum, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})

    local itemSp = G_addItem(btnItem, self.layerNum, ccp(G_getPx(numLb)-G_getW(numLb)/2-5,G_getPy(numLb)), 40, costItem, {anchorCcp=ccp(1,0.5),touchNum=3,childNum=1,isHideInfoPanelNum=true,isNoBg=true})

    local btnItem2 = GetButtonItem6("newUI_plusBtn.png",clickBtnHandler)
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)
    btnItem2:setAnchorPoint(ccp(0,0.5))
    btnItem2:setPosition(G_SW/2+G_getW(numLb)/2+10, G_getPy(btnItem)+G_getH(btnItem)/2+20)

    -- G_addLb(btnItem, ccp(G_getW(btnItem)/2,-10), acFyjhVoApi:getCurMapNameStr(), G_getLS(20,16), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=G_weakWarningColor})
end

function acFyjhDialog:initMiniRank()
    
    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.miniRankBgSp) == false then
        self.miniRankBgSp:removeFromParentAndCleanup(true)
        self.miniRankBgSp = nil    
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acFyjhVoApi:showRankDialog(self.layerNum+1)
    end

    self.miniRankBgSp = G_addSp(self.bgLayer, ccp(0, G_SH-180), "acFyjh_miniRankBg.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=10})
    local touchSp = G_addScale9Sp(self.miniRankBgSp, ccp(G_getW(self.miniRankBgSp)/2,G_getH(self.miniRankBgSp)/2), "BlackBg.png",CCRect(4, 4, 2, 2), CCSizeMake(G_getW(self.miniRankBgSp), G_getH(self.miniRankBgSp)), {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=6, callFun=clickHandler})
    touchSp:setVisible(false)

    local bgWidth, bgHeight = G_getW(self.miniRankBgSp), G_getH(self.miniRankBgSp)

    G_addWrapLb(self.miniRankBgSp, ccp(bgWidth/2,bgHeight-20), getlocal("ac_fyjh_miniRankTitle"), G_getLS(20,16), bgWidth-10, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})

    local cellHeight = 60
    local posY = bgHeight- 40
    for i = 1, 3, 1 do

        local rankData = acFyjhVoApi:getRankList(i)

        local rankSp = G_addSp(self.miniRankBgSp, ccp(25, posY-cellHeight/2-(i-1)*cellHeight), "top"..i..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.65})

        if rankData == nil then
            G_addWrapLb(self.miniRankBgSp, ccp(bgWidth/2,G_getPy(rankSp)), getlocal("email_zanwu"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})
        else
            local params = {}
            params.posX = 50
            params.headWidth = 50
            params.posY = G_getPy(rankSp) + params.headWidth/2
            params.parent = self.miniRankBgSp
            params.pic = rankData[4]
            params.border = rankData[5] or ""
            params.add = rankData[6] or ""
            G_addPhotoCommon(params)

            local nameLb = G_addWrapLb(self.miniRankBgSp, ccp(105,G_getPy(rankSp)+1), rankData[3], G_getLS(18,15), 115, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom", fColor=G_ColorWhite})

            G_addWrapLb(self.miniRankBgSp, ccp(G_getPx(nameLb),G_getPy(rankSp)-1), getlocal("lldj_task_point",{FormatNumber(rankData[7])}), G_getLS(18,15), G_getW(nameLb), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_ColorEquipGreen})
        end
        
        G_addSp(self.miniRankBgSp, ccp(bgWidth/2, posY-i*cellHeight), "acFyjh_rankLine.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end

    G_addWrapLb(self.miniRankBgSp, ccp(bgWidth/2,18), getlocal("ac_fyjh_miniRankDesc"), G_getLS(20,16), bgWidth-10, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end

function acFyjhDialog:tick()
    if self:checkCanRefresh() == true and G_isNull(self.miniRankBgSp) == false then
        if acFyjhVoApi:checkRankCanReward() == true then
            G_addRedPointSp(self.miniRankBgSp)
        else
            G_removeRedPointSp(self.miniRankBgSp)
        end
    end
end

function acFyjhDialog:dispose()
    eventDispatcher:removeEventListener("acFyjh.main.refresh",self.refreshListener)
    G_rp("public/acFyjh/acFyjhImage1")
    G_rj("public/acFyjh/acFyjh_bkg1.jpg")
    base.pauseSync = false
    base:removeFromNeedRefresh(self)
end