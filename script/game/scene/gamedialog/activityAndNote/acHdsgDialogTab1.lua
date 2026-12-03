-- 活动 海钓时光 第1页 
acHdsgDialogTab1={}

function acHdsgDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.fastTimes = 0
    nc.runFast = nil

	return nc
end

function acHdsgDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
    self.verStr = ""
    local acVo = acHdsgVoApi:getAcVo()
    if acVo and acVo.version > 1 then
        self.verStr = "_v"..acVo.version
        self.acVersion = acVo.version
    end

	self:initContent()

    if acHdsgVoApi:checkShowGameResult() == true then
        local function cb()
            
        end
        acHdsgVoApi:showResultSD(self.layerNum+1,self,nil,nil,cb)
    end

	return self.bgLayer
end

function acHdsgDialogTab1:initContent()
	
    G_addSp_noPlist(self.bgLayer, "public/acHdsg/acHdsg_bkg1"..self.verStr..".jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local strKeyTb = {}
    if self.acVersion == 2 then
        strKeyTb = {nil, "ac_hdsg_info2_v2", "ac_hdsg_info3_v2", nil, nil, "ac_hdsg_info6_v2", "ac_hdsg_info7_v2", "ac_hdsg_info8_v2", "ac_hdsg_info9_v2"}
    end
    local paramTb = {nil,nil,nil,nil,{acHdsgVoApi:getCfg("propList")[1].v,acHdsgVoApi:getCfg("propList")[2].v},{(acHdsgVoApi:getCfg("mpValue")*100).."%%"},{acHdsgVoApi:getCfg("unlockMult")},nil,nil,nil,{acHdsgVoApi:getCfg("rankLimit")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 11, "ac_hdsg_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, strKeyTb=strKeyTb, childNum=5, labelCanScroll=true})

    local st1, et1 = acHdsgVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-170), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)-G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acHdsgVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_getPy(activeTimeLb) - G_getH(activeTimeLb) - 3), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acHdsgVoApi:showBookSD(self.layerNum+1, self)
        elseif tag == 12 then
            acHdsgVoApi:showTaskSD(self.layerNum+1, self)
        elseif tag == 13 then
            acHdsgVoApi:showRankDialog(self.layerNum+1)
        elseif tag == 14 then
            acHdsgVoApi:showHelpDialog(self.layerNum+1)
        elseif tag == 15 then
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
    end

    local bookBtnItem, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("ac_hdsg_btnBook"), "acHdsg_btnBook.png", "acHdsg_btnBook.png", btnHandler, {useBtn6=true, touchNum=6, childNum=10, textPosType=1, textWidth=100, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    bookBtnItem:setPosition(50, G_SH-265)
    self.btnMenu = btnMenu

    local taskBtnItem = GetButtonItem6("acHdsg_btnTask.png",btnHandler,getlocal("ac_hdsg_btnTask"),G_getLS(20,16),37,100,1)
    taskBtnItem:setPosition(G_SW-50, G_getPy(bookBtnItem))
    btnMenu:addChild(taskBtnItem)
    taskBtnItem:setTag(12)

    local rankBtnItem = GetButtonItem6("adj_icon_rank.png",btnHandler,getlocal("ac_hdsg_btnRank"),G_getLS(20,16),37,100,1)
    rankBtnItem:setPosition(G_SW-50, G_getPy(bookBtnItem)-90)
    btnMenu:addChild(rankBtnItem)
    rankBtnItem:setTag(13)

    -- 海钓助力
    local helpBtnItem = GetButtonItem6("acHdsg_btnHelp.png",btnHandler,getlocal("ac_hdsg_btnHelp"),G_getLS(20,16),37,100,1)
    helpBtnItem:setPosition(55, 570)
    btnMenu:addChild(helpBtnItem)
    helpBtnItem:setTag(14)

    if G_isIPad(1,2) == 1 then
        helpBtnItem:setPositionY(240)
    end

    -- 珍宝箱
    local tjlbBtnItem = GetButtonItem6("acHdsg_btnTjlb.png",btnHandler,getlocal("activity_tjlb_title"),G_getLS(20,16),37,100,1)
    tjlbBtnItem:setPosition(G_SW-55, G_getPy(helpBtnItem))
    btnMenu:addChild(tjlbBtnItem)
    tjlbBtnItem:setTag(15)

    self:initGearInfo()
    self:initBtn()
    self:initGameTips()

    local function refreshListener(event,data)
        if self and self.parent and self.parent:checkCanRefresh() == true then
            self:initGearInfo()
            self:initBtn()
            self:initGameTips()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("acHdsg.mainTab1.refresh",refreshListener)
end

function acHdsgDialogTab1:initGearInfo()

    if G_isNull(self.gearLayer) == false then
        self.gearLayer:removeFromParentAndCleanup(true)
        self.gearLayer = nil
    end
    
    self.gearLayer = CCLayer:create()
    self.gearLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.gearLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.gearLayer, 1)

    local fishPropList = acHdsgVoApi:getCfg("fishingGear")
    local posXTb = G_getIconSequencePosx(2, 200, G_SW/2, #fishPropList)

    local function clickGearHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function closeCb()
            self:initGearInfo()
        end
        acHdsgVoApi:showGearUpgradeSD(self.layerNum+1, self, closeCb)
    end

    for k, v in pairs(fishPropList) do

        local bgSp = G_addSp(self.gearLayer, ccp(posXTb[k], 510-26-5), "acHdsg_gearBg"..self.verStr..".png", {layerNum=self.layerNum, touchNum=6, callFun=clickGearHandler, tag=10+k, anchorCcp=ccp(0.5,1), childNum=1})

        local lv = acHdsgVoApi:getGearLv(k)
        G_addWrapLb(bgSp, ccp(12, G_getH(bgSp)-20), getlocal("ac_hdsg_gear"..k).." "..G_LV()..lv, G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        local iconSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)/2), "acHdsg_gearIcon_"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        local cfg = v[lv] or v[1]
        G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, 20), getlocal("ac_hdsg_gearDesc"..k,{cfg.v}), G_getLS(20,16), G_getW(bgSp)-10, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if acHdsgVoApi:checkGearCanLvUp(k) == true then
            local flagSp = G_addSp(bgSp, ccp(G_getW(bgSp)-22, G_getH(bgSp)-23), "acHdsg_upFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        end
        
    end
end

function acHdsgDialogTab1:initBtn()
    
    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end
    
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.btnLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.btnLayer, 1)

    local titleBgSp = G_addSp(self.btnLayer, ccp(G_SW/2,510), "acHdsg_scoreBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addLb(titleBgSp, getCenterPoint(titleBgSp), getlocal("ac_hdsg_score",{acHdsgVoApi:getScore()}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local bgSp = G_addSp(self.btnLayer, ccp(G_SW/2,0), "acHdsg_bottomBg1"..self.verStr..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    G_addLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-68), getlocal("ac_hdsg_helpProp"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

    -- 助力道具
    local propList = acHdsgVoApi:getCfg("propList")
    local posXTb = G_getIconSequencePosx(2, 145, G_SW/2, #propList)
    self.propSelectTb = {false,false,false}
    for k, v in pairs(propList) do

        local item = FormatItem(v.p, nil, true)[1]
        local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[k],G_getH(bgSp)-143), 80, item, {anchorCcp=ccp(0.5,0.5),touchNum=1,isShowNum=false,showFdj=true,childNum=1})

        local hasNum = bagVoApi:getItemNumId(item.id)
        local numLb = G_addLb(bgSp, ccp(G_getPx(iconSp)+40-3, G_getPy(iconSp)-40+3), "x"..hasNum, 20, {anchorCcp=ccp(1,0), childNum=2})
        if hasNum < 1 then
            numLb:setColor(G_ColorRedFlower)
        end

        local selectSp = G_addSp(iconSp, getCenterPoint(iconSp), "acHdsg_select.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, scale=1/0.8})
        selectSp:setVisible(self.propSelectTb[k])
        
        local function clickHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if bagVoApi:getItemNumId(item.id) > 0 then
                if G_isNull(selectSp) == false then
                    self.propSelectTb[k] = not self.propSelectTb[k]
                    selectSp:setVisible(self.propSelectTb[k])
                    G_showTipsDialog(getlocal("ac_hdsg_propSelectTips"..(self.propSelectTb[k] == true and 1 or 2)))
                end
            else
                local function buyCallBack()
                    G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                    self:initBtn()
                end
                acHdsgVoApi:showBuyHelpPropSD(self.layerNum+1, buyCallBack, k)
            end
        end
        local touchSp = G_addSp(iconSp, getCenterPoint(iconSp), item.pic, {layerNum=self.layerNum, touchNum=6, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
    end

    local function getSelectPropList()
        local bRet = {}
        for k, v in pairs(self.propSelectTb) do
            if v == true then
                table.insert(bRet, k)
            end
        end
        return bRet
    end

    local propItem1 = acHdsgVoApi:getStageCostItem("s1")
    local propItem2 = acHdsgVoApi:getStageCostItem("s2")

    local function btnHandler(tag)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if acHdsgVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("acOver"))
            do return end
        end

        if tag == 11 and acHdsgVoApi:getPropNum(propItem1.key) < propItem1.num then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{propItem1.name}))
            do return end
        end

        if tag == 12 and bagVoApi:getItemNumId(propItem2.id) < propItem2.num then
            G_showTipsDialog(getlocal("crazytank_material_notenough",{propItem2.name}))
            do return end
        end

        local selectPropList = getSelectPropList()
        local stageKey = "s"..(tag - 10)
        local function selectCallBack(selectTimes)
            local pids = nil
            if selectPropList and next(selectPropList) ~= nil then
                pids = {}
                for k, v in pairs(selectPropList) do
                    local cfg = propList[v]
                    local item = FormatItem(cfg.p, nil, true)[1]
                    pids["props_"..item.key] = item.num * selectTimes
                end
            end
            acHdsgVoApi:showGameDialog(self.layerNum+1, stageKey, selectTimes, pids, true)
        end
        if acHdsgVoApi:checkShowGameTimes() == true then
            acHdsgVoApi:showBeforeGameSD(self.layerNum+1, self, stageKey, selectPropList, selectCallBack)
        else
            selectCallBack(1)
        end
    end

    -- 普通海域
    local btnItem1, btnMenu, btnLb1 = G_addBtn(bgSp, self.layerNum, ccp(0, 0), getlocal("ac_hdsg_btnNormal"), "acHdsg_btn1.png", "acHdsg_btn1.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(20,16), tag=11})
    btnItem1:setPosition(G_getW(bgSp)/2+135, 55)
    btnLb1:setColor(ccc3(39,66,106))
    btnLb1:setPositionY(37)

    if propItem1 then

        local hasNum = acHdsgVoApi:getPropNum(propItem1.key)
        local needNum = propItem1.num

        local propNumBgSp1 = G_addSp(btnItem1, ccp(G_getW(btnItem1)/2, G_getH(btnItem1)+10), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp1, self.layerNum, ccp(0,G_getH(propNumBgSp1)/2), 40, propItem1, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp1, ccp(G_getW(propNumBgSp1)/2, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end

        local function showGetWay()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if acHdsgVoApi:getCfg("bLimit") - acHdsgVoApi:getNormalPropBuyTimes() > 0 then
                local function buyCallBack()
                    G_showTipsDialog(getlocal("ac_hhjj_lb14"))
                    self:initBtn()
                end
                acHdsgVoApi:showBuyProp1SD(self.layerNum+1, buyCallBack)
            else
                G_showTipsDialog(getlocal("activity_limitdiscount_upMax"))
            end
        end
        G_addSp(propNumBgSp1, ccp(G_getW(propNumBgSp1), G_getPy(iconSp)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(1,0.5), childNum=1})
    end

    -- 富饶海域
    local btnItem2, btnLb2 = GetButtonItem6("acHdsg_btn2.png",btnHandler,getlocal("ac_hdsg_btnRich"),G_getLS(20,16),37)
    btnItem2:setPosition(G_getW(bgSp)/2-135, G_getPy(btnItem1))
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)
    btnLb2:setColor(ccc3(107,28,3))
    btnLb2:setPositionY(37)

    if propItem2 then

        local hasNum = bagVoApi:getItemNumId(propItem2.id)
        local needNum = propItem2.num

        local propNumBgSp2 = G_addSp(btnItem2, ccp(G_getW(btnItem2)/2, G_getH(btnItem2)+10), "acHdsg_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=10})

        local iconSp = G_addItem(propNumBgSp2, self.layerNum, ccp(0,G_getH(propNumBgSp2)/2), 40, propItem2, {anchorCcp=ccp(0,0.5),touchNum=5,isShowNum=false, isNoBg=true})

        local numLb = G_addWrapLb(propNumBgSp2, ccp(G_getW(propNumBgSp2)/2, G_getPy(iconSp)), getlocal("ac_redbagback_lb3",{hasNum,needNum}), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        if hasNum >= needNum then
            numLb:setColor(G_ColorEquipGreen)
        else
            numLb:setColor(G_ColorRedFlower)
        end

        local function showGetWay()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
            acFhjtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "hdsg", acHdsgVoApi:getCfg("aGet"))
        end
        G_addSp(propNumBgSp2, ccp(G_getW(propNumBgSp2), G_getPy(iconSp)), "newUI_plusBtn.png", {layerNum=self.layerNum, touchNum=6, callFun=showGetWay, anchorCcp=ccp(1,0.5), childNum=1})
    end
end

function acHdsgDialogTab1:initGameTips()

    if self and self.parent and self.parent:checkCanRefresh() == true then

        if acHdsgVoApi:checkGameIsStart() == true then
            if G_isNull(self.gameTipsNode) == true then

                self.gameTipsNode = CCNode:create()
                self.gameTipsNode:setPosition(0,0)
                self.bgLayer:addChild(self.gameTipsNode, 20)

                local bgSp = G_addSp(self.gameTipsNode, ccp(0, 0), "acHdsg_bottomBg2.png", {layerNum=self.layerNum, touchNum=8, anchorCcp=ccp(0,0), childNum=1})
                
                G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-50-140), getlocal("ac_hdsg_gameTips"), G_getLS(22,18), G_getW(bgSp)-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="left", lbTypeV="center", isBold=true})

                local function btnHandler(tag)
                    if not G_checkClickEnable() then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if tag == 11 then
                        acHdsgVoApi:showGameDialog(self.layerNum+1,acHdsgVoApi:getCurStageKey())
                    elseif tag == 12 then
                        local function confirm()
                            local function cancelCb()
                                self:initGameTips()
                            end
                            acHdsgVoApi:requestGameCancel(cancelCb)
                        end
                        G_showSureAndCancle2(self.layerNum+2,getlocal("ac_hdsg_cancelTips"),confirm)
                    end
                end

                local btnItem, btnMenu = G_addBtn(bgSp, self.layerNum, ccp(0,0), getlocal("ac_hdsg_returnGame"), "newUI_btn8.png", "newUI_btn8.png", btnHandler, {useBtn6=true, touchNum=9, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(22,18), tag=11})
                btnItem:setAnchorPoint(ccp(0.5,0.5))
                btnItem:setPosition(G_getW(bgSp)/2, G_getH(bgSp)-50-305)

                local cancelItem = GetButtonItem6("newUI_closeBtn3.png",btnHandler)
                cancelItem:setAnchorPoint(ccp(0.5,0.5))
                cancelItem:setPosition(G_getW(bgSp)-40, G_getH(bgSp)-90)
                btnMenu:addChild(cancelItem)
                cancelItem:setTag(12)
            end
        else
            if G_isNull(self.gameTipsNode) == false then
                self.gameTipsNode:removeFromParentAndCleanup(true)
                self.gameTipsNode = nil
            end
        end
    end
end

function acHdsgDialogTab1:tick()
    if self and self.parent and self.parent:checkCanRefresh() == true then
        if G_isNull(self.btnMenu) == false then
            for i = 11, 14, 1 do
                local btnItem = tolua.cast(self.btnMenu:getChildByTag(i), "CCMenuItemSprite")
                if btnItem then
                    local addFlag = false
                    if i == 11 then
                        addFlag = acHdsgVoApi:checkBookCanFirstRwd()
                    elseif i == 12 then
                        addFlag = acHdsgVoApi:checkTaskListCanReward()
                    elseif i == 13 then
                        addFlag = acHdsgVoApi:checkRankCanReward()
                    elseif i == 14 then
                        addFlag = acHdsgVoApi:checkHelpCanReward()
                    end
                    if addFlag == true then
                        G_addRedPointSp(btnItem, ccp(G_getW(btnItem)-12,G_getH(btnItem)-10))
                    else
                        G_removeRedPointSp(btnItem)
                    end
                end
            end
        end
    end
end

function acHdsgDialogTab1:dispose()

    eventDispatcher:removeEventListener("acHdsg.mainTab1.refresh",self.refreshListener)

    -- base:removeFromNeedRefresh(self)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	
	self = nil

    G_rj("public/acHdsg/acHdsg_bkg1.jpg")
end