
-- 贸易战 护航信息小界面
tradeWarTradeInfoSD=newSmallDialog:new()

function tradeWarTradeInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showType = 0 -- 显示类型 0=任务未开始 1=任务进行中 2=任务完成 3=掠夺

    G_ap("public/tradeWar/tradeWarInfoImage1")
    G_ap("public/tradeWar/tradeWarInfoImage2")
    return nc
end

function tradeWarTradeInfoSD:dispose()
    base:removeFromNeedRefresh(self)
    G_rp("public/tradeWar/tradeWarInfoImage1")
    G_rp("public/tradeWar/tradeWarInfoImage2")
end

function tradeWarTradeInfoSD:initOtherParams(params)
    if params and params.tradeData then
        self.tradeData = params.tradeData
    end
    if params and params.isRob then
        self.isRob = params.isRob
    end
    self:refreshShowType()
    self.dialogWidth = 551
    self.dialogHeight = 281
    if self.showType == 3 then
        self.dialogHeight = 370
    end
end

function tradeWarTradeInfoSD:refreshShowType()
    self.showType = 0
    if self.tradeData then
        if self.tradeData.trade then -- 护航数据封装在里面，则为掠夺目标数据
            self.userInfo = self.tradeData
            self.tradeData = self.userInfo.trade
            if self.userInfo.pQueueIdx then
                self.tradeData.pQueueIdx = self.userInfo.pQueueIdx
            end
        end
        if self.isRob == true then
            self.showType = 3
        else
            self.showType = tradeWarVoApi:getPersonTradeQueueStatus(self.tradeData.pQueueIdx)
        end
    end
end

function tradeWarTradeInfoSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    if G_isNull(self.titleLb) == false then
        self.titleLb:setPositionY(self.dialogHeight-22)
    end

    self.bgLayer:setPositionY(G_getPy(self.bgLayer) - 100)

    self:initLayer()

    base:addNeedRefresh(self)
end

function tradeWarTradeInfoSD:initLayer()

    if G_isNull(self.newLayer) == false then
        self.newLayer:removeFromParentAndCleanup(true)
        self.newLayer = nil
    end

    self.newLayer = CCLayer:create()
    self.newLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.newLayer:setPosition(0,0)
    self.bgLayer:addChild(self.newLayer)

    local gradeLv, shipPic, shipPos, shipScale, pTradeNeedTime
    if self.showType == 3 then
        shipScale = 0.9
        shipPos = ccp(365, 125) 
        if self.userInfo.aid ~= nil then -- 大船 军团护航
            shipPos = ccp(320, 185)
            shipScale = 1
            local cfg = tradeWarVoApi:getCfg("taskList")
            gradeLv = cfg[#cfg].quality
        else
            gradeLv = self.tradeData.tid
        end
    else
        shipScale = 0.9
        shipPos = ccp(365, 125)
        local tradeCfg = tradeWarVoApi:getPersonTradeCfg(self.tradeData.tid)
        gradeLv = tradeCfg.quality
        pTradeNeedTime = tradeWarVoApi:getPersonTradeTime(tradeCfg)
    end

    local skinId = self.showType == 3 and self.tradeData.skin or tradeWarVoApi:getUseSkinId()
    if skinId and skinId==6 or skinId==7 or skinId==15 then
        shipPos.y = 50
        if skinId == 15 then
             shipPos.x = 385
             shipPos.y = 85
        end
    elseif skinId == 16 then
        shipPos.y = 160
        shipScale = 0.8
    end

    local topBgSp = G_addSp(self.newLayer, ccp(self.dialogWidth/2, self.dialogHeight), "tradeWar_infoTop_"..gradeLv..".png", {layerNum=self.layerNum, touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})

    local gradeSp = G_addSp(topBgSp, ccp(155, 210), "tradeWar_grade"..gradeLv..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5})
    if gradeLv == 4 then
        gradeSp:setOpacity(0)

        G_addOneEff(topBgSp, ccp(135, 205), 10, "tradeWar_eff_grade4_", {delay=0.1, childNum=6, anchorCcp=ccp(0.5, 0.5), isblend=false, blendinfo={GL_SRC_ALPHA,GL_ONE}, scale=2, isOne=true})

        gradeSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.55), CCFadeIn:create(0.05)))
    end
    
    if self.showType == 3 and self.userInfo.aid ~= nil then -- 大船单独处理
        local bigSp = G_addSp(topBgSp, shipPos, "tradeWar_bigTrade_icon"..tradeWarVoApi:getTradeSkinType(self.tradeData.skin)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=shipScale})

        if tradeWarVoApi:getTradeSkinType(self.tradeData.skin) == 2 then
            G_addOneEff(bigSp, ccp(250, 130), 10, "tradeWar_eff_train_", {delay=0.1, childNum=-1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale=2})
            G_addOneEff(bigSp, ccp(520,130), 10, "tradeWar_eff_train_", {delay=0.1, childNum=1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale=2})
        end
    else
        local tradeSp = tradeWarVoApi:getSkinSpByCfgId(skinId)
        tradeSp:setScale(shipScale)
        tradeSp:setPosition(shipPos)
        topBgSp:addChild(tradeSp,1)
    end
    
    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then -- 查看剩余部队
            local function cb()
                tradeWarVoApi:showPersonSetTroopDialog(self.layerNum+1,3,self.userInfo)
            end
            if self.userInfo.aid ~= nil then
                for i = 1, 3, 1 do
                    if self.userInfo["tinfo"..i] ~= nil then
                        tradeWarVoApi:setDisplayTroopData(i, self.userInfo["tinfo"..i])
                    end
                end
                tradeWarVoApi:showAllianceSetTroopDialog(self.layerNum+1,3,1,self.userInfo)
            else
                tradeWarVoApi:getTroopInfo(cb,self.userInfo)
            end
        elseif tag == 12 then -- 出发
            if tradeWarVoApi:checkIsTradeTime() == false then
                G_showTipsDialog(getlocal("tradeWar_pTradePrompt2"))
                do return end
            end
            if tradeWarVoApi:getPersonTradeLeftNum() <= 0 then
                G_showTipsDialog(getlocal("tradeWar_pTradePrompt4",{tradeWarVoApi:getCfg("sinclose")[2]}))
                do return end
            end
            tradeWarVoApi:showPersonSetTroopDialog(self.layerNum+1,1,self.tradeData)
            self:close()
        elseif tag == 13 then -- 查看自己的
            if self.showType == 1 then
                local layerNum = self.layerNum + 1
                local data = self.userInfo
                self:close()
                tradeWarVoApi:showTradeMapDialog(layerNum,data)
            elseif self.showType == 3 then -- 查看别人的
                local function rCallBack(cellData)
                    local userData = {nickname=self.userInfo.nickname,zid=self.userInfo.zid,pic=self.userInfo.pic,bpic=self.userInfo.bpic,apic=self.userInfo.apic,level=self.userInfo.level,fc=self.userInfo.fc}
                    tradeWarVoApi:showTradeDetailDialog(self.layerNum+1,cellData,userData)
                end
                local uid = self.userInfo.uid
                if uid == nil and self.userInfo.utype == 3 and self.tradeData.userList then
                    if self.tradeData.userList[1] and self.tradeData.userList[1][1] and self.tradeData.userList[1][1][1] then
                        uid = self.tradeData.userList[1][1][1]
                    end
                end
                local rob = {uid=uid,zid=self.userInfo.zid,slot=self.userInfo.slot,utype=self.userInfo.utype,bs=self.tradeData.bs}
                tradeWarVoApi:request2GetTradeLog(rCallBack,rob)
            end
        elseif tag == 14 then -- 领奖
            local function rCallBack()
                self:close()
                eventDispatcher:dispatchEvent("tradeWar.main.refresh1",{tab=1})
            end
            tradeWarVoApi:requestPersonTradeReward(rCallBack,self.tradeData.pQueueIdx)
        elseif tag == 15 then -- 掠夺
            if tradeWarVoApi:getLeftRobNum() <= 0 then
                G_showTipsDialog(getlocal("tradeWar_robPrompt4"))
                do return end
            end
            local userInfo = G_clone(self.userInfo)
            local layerNum = self.layerNum
            self:close()
            if self.userInfo.aid ~= nil then
                tradeWarVoApi:showAllianceSetTroopDialog(layerNum+1,2,nil,userInfo)
            else
                tradeWarVoApi:showPersonSetTroopDialog(layerNum+1,2,userInfo)
            end
        elseif tag == 16 then -- 刷新任务
            if self.showType ~= 0 then
                do return end
            end
            local costCfg = tradeWarVoApi:getCfg("sinreset")
            local costGems = costCfg[tradeWarVoApi:getPersonTradeRefreshNum(self.tradeData.pQueueIdx) + 1] or costCfg[#costCfg]
            local function confirm()
                local function rCallBack()
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    G_showLoginLoading()
                    self.tradeData = tradeWarVoApi:getPersonTradeData(self.tradeData.pQueueIdx)
                    self:refreshShowType()
                    self:initLayer()
                    G_cancleLoginLoading()
                    eventDispatcher:dispatchEvent("tradeWar.main.refresh1",{tab=1})
                end
                tradeWarVoApi:requestPersonTradeRefresh(rCallBack,self.tradeData.pQueueIdx)
            end
            if costGems and costGems > playerVoApi:getGems() then
                GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+2,costGems)
            else
                G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_pTradePrompt1",{costGems}),confirm)
            end
        end
    end

    local bgPosY = self.dialogHeight-40

    if self.showType == 3 then
        local userInfoBgSp = G_addSp(self.newLayer, ccp(self.dialogWidth/2, bgPosY), "tradeWar_infoUserBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
        
        local pic,bpic,apic,nickName,userLv,userFc
        local aName = self.userInfo.aname
        if self.tradeData.userList then
            local userData = self.tradeData.userList[1][1]
            pic,bpic,apic,nickName,userLv,userFc = userData[3],userData[4],userData[5],userData[2],userData[6],userData[7]
        else
            pic,bpic,apic,nickName,userLv,userFc = self.userInfo.pic,self.userInfo.bpic,self.userInfo.apic,self.userInfo.nickname,self.userInfo.userLv,self.userInfo.fc
        end
        
        local params = {}
        params.posX = 20
        params.headWidth = 80
        params.posY = G_getH(userInfoBgSp)/2 + params.headWidth/2
        params.parent = userInfoBgSp
        params.pic = pic or 201
        params.border = bpic or ""
        params.add = apic or ""
        G_addPhotoCommon(params)

        local nameStr = "S-"..self.userInfo.zid.." "..alienWeaponTradeVoApi:getRobotNameStr(nickName or "")
        if userLv then
            nameStr = nameStr.." "..G_LV()..userLv
        end
        local nameLb = G_addWrapLb(userInfoBgSp, ccp(120,params.posY), nameStr, G_getLS(20,16), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top", fColor=G_subTitleColor})

        local aNameStr = getlocal("alliance_info_content")
        if aName and aName ~= "" then
            aNameStr = aName
        end
        G_addWrapLb(userInfoBgSp, ccp(G_getPx(nameLb),G_getH(userInfoBgSp)/2), getlocal("local_war_history_alliance",{aNameStr}), G_getLS(20,16), G_getW(nameLb), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        G_addWrapLb(userInfoBgSp, ccp(G_getPx(nameLb),params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(tonumber(userFc or 0))}), G_getLS(20,16), G_getW(nameLb), {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})

        G_addBtn(userInfoBgSp, self.layerNum, ccp(G_getW(userInfoBgSp)-20, G_getH(userInfoBgSp)/2), nil, "tradeWar_troop.png","tradeWar_troop.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=1, touchNum=6, tag=11})

        bgPosY = bgPosY - G_getH(userInfoBgSp)-5
    end

    local grayBgSp = G_addScale9Sp(self.newLayer, ccp(self.dialogWidth/2,bgPosY), "tradeWar_infoIconBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-20, 110), {anchorCcp=ccp(0.5, 1), childNum=1})

    local rwdTb = {}
    if self.tradeData.rw then
        rwdTb = tradeWarVoApi:formatAllianceTradeReward(self.tradeData.rw,true)
    elseif self.tradeData.cr then
        rwdTb = tradeWarVoApi:formatPersonTradeReward(self.tradeData)
    end
    local uType = 1
    if self.userInfo and self.userInfo.utype then
        uType = self.userInfo.utype
    end
    rwdTb = tradeWarVoApi:sortRewardTb(rwdTb, uType)
    if self.showType == 0 then
        for k, v in pairs(rwdTb) do
            if tradeWarVoApi:checkIsDoubleTime() == true then
                v.tradeWarDoubleFlag = true
            end
        end
    end

    for k, v in pairs(rwdTb) do
        if tradeWarVoApi:checkIsNewReward(v) == true then
            v.tradeWarNewRwdFlag = true
        end
    end

    G_addRewardListTableView(grayBgSp,CCSizeMake(G_getW(grayBgSp),G_getH(grayBgSp)),ccp(0,0),self.layerNum,rwdTb,{isShowFDJ=true,isShowNum=true,cellWidth=115,isTradeWar=true})

    local btnPic, btnStr, btnTag = "newUI_btn5.png", getlocal("doubleCoverGo"), 12
    if self.showType == 1 or self.showType == 3 then
        btnStr = getlocal("alliance_list_check_info")
        btnTag = 13
    elseif self.showType == 2 then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("daily_scene_get")
        btnTag = 14
    end
    local btnItem = G_addBtn(self.newLayer, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6, tag=btnTag})
    btnItem:setPosition(self.dialogWidth/2, 45)
    
    if self.showType == 3 then

        btnItem:setPositionX(self.dialogWidth/4+20)

        local btnItem2 = G_addBtn(self.newLayer, self.layerNum, ccp(0,0), getlocal("tradeWar_rob"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6, tag=15})
        btnItem2:setPosition(self.dialogWidth*3/4-20, G_getPy(btnItem))

        local timeIconSp = G_addSp(self.newLayer, ccp(G_getPx(btnItem2)-25, G_getPy(btnItem2)+40), "tradeWar_time.png", {noTouch=true, anchorCcp=ccp(1, 0.5), childNum=1})
        self.leftTimeLb = G_addLb(self.newLayer, ccp(G_getPx(timeIconSp)+5,G_getPy(timeIconSp)), GetTimeStrForFleetSlot(self.tradeData.bs - base.serverTime), 20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    elseif self.showType == 0 then -- 未开始，可以刷新任务
        local btnItem2 = G_addBtn(self.newLayer, self.layerNum, ccp(0,0), nil, "tradeWar_refresh.png","tradeWar_refresh.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=1, touchNum=6, tag=16})
        btnItem2:setPosition(self.dialogWidth-20, G_getPy(btnItem))

        G_addWrapLb(self.newLayer, ccp(G_getPx(btnItem),G_getPy(btnItem)+30), getlocal("tradeWar_pTradeNeedTime",{GetTimeStrForFleetSlot(pTradeNeedTime)}), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})
    elseif self.showType == 1 then -- 进行中
        local timeIconSp = G_addSp(self.newLayer, ccp(G_getPx(btnItem)-25, G_getPy(btnItem)+40), "tradeWar_time.png", {noTouch=true, anchorCcp=ccp(1, 0.5), childNum=1})
        self.leftTimeLb = G_addLb(self.newLayer, ccp(G_getPx(timeIconSp)+5,G_getPy(timeIconSp)), GetTimeStrForFleetSlot(self.tradeData.bs - base.serverTime), 20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        local btnItem2 = G_addBtn(self.newLayer, self.layerNum, ccp(0,0), nil, "tradeWar_troop.png","tradeWar_troop.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=1, touchNum=6, tag=11})
        btnItem2:setPosition(self.dialogWidth-20, G_getPy(btnItem))
    end

    self.curStatus = self.showType
end

function tradeWarTradeInfoSD:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.leftTimeLb) == false then
        local endTime = self.tradeData.endTime or self.tradeData.bs
        local leftTime = endTime - base.serverTime
        if leftTime > 0 then
            self.leftTimeLb:setString(GetTimeStrForFleetSlot(leftTime))
        else
            self.leftTimeLb:setString(getlocal("kingBattle_signBtnName7"))
        end

        if self.curStatus == 1 then -- 到达之后，
            local newStatus = tradeWarVoApi:getPersonTradeQueueStatus(self.tradeData.pQueueIdx)
            if newStatus == 2 then
                self.curStatus = newStatus
                self.showType = newStatus
                G_showLoginLoading()
                self:initLayer()
                G_cancleLoginLoading()
            end
        end
    end
end
