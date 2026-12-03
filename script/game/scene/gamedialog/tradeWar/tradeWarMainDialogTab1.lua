
-- 贸易战 主界面 第1页
tradeWarMainDialogTab1={}

function tradeWarMainDialogTab1:new(showType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showType = showType -- 显示个人还是军团护航 1=个人 2=军团
    nc.layerTb = {} -- 个人or军团护航的主layer 1=个人 2=军团
    nc.queueLayerTb = {} -- 个人or军团护航的队列layer 1=个人 2=军团
    nc.queuePosTb = {ccp(145,G_SH-400),ccp(320,G_SH-485),ccp(500,G_SH-570),ccp(145,G_SH-690),ccp(320,G_SH-770)}
    nc.listTb={} --所有的船皮肤
    nc.pQueueStatus = {}
    nc.aTradeStatus = nil
    nc.doubleFlagSpTb = {}

    return nc
end

function tradeWarMainDialogTab1:dispose()

    eventDispatcher:removeEventListener("tradeWar.main.refresh1",self.refreshListener)

    if self.listTb then
        for k, v in pairs(self.listTb) do
            spriteController:removePlist(k)
            spriteController:removeTexture(v)
            print("remove plist....", k, v)
        end
        self.listTb = nil
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rj("public/tradeWar/tradeWar_bkg_"..tradeWarVoApi:getMyTradeSkinType()..".jpg")
    if tradeWarVoApi:getMyTradeSkinType() ~= tradeWarVoApi:getMyAllianceTradeSkinType() then
        G_rj("public/tradeWar/tradeWar_bkg_"..tradeWarVoApi:getMyAllianceTradeSkinType()..".jpg")
    end
end

function tradeWarMainDialogTab1:init(layerNum,parent)

    self.layerNum = layerNum
    self.parent = parent

    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:setPosition(0,0)

    if self.showType == 2 and allianceVoApi:checkIsHasAlliance() == false then
        self.showType = 1
    end

    if self.showType == 1 then
        self:initPersonal()
    else
        self:initAlliance()
    end

    local function refreshListener(event,data)
        if G_isNull(self.bgLayer) == false and data then
            if data.tab == 1 then
                if data.rType == "troop" then
                    G_showLoginLoading()
                    self:initTroop()
                    G_cancleLoginLoading()
                else
                    G_showLoginLoading()
                    self:initPersonalQueue()
                    G_cancleLoginLoading()
                end
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tradeWar.main.refresh1",refreshListener)
    return self.bgLayer
end

function tradeWarMainDialogTab1:switchLayer()

    if self.showType == 1 then
        if allianceVoApi:checkIsHasAlliance() == false then
            G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
            do return end
        end
    end

    local layer = self.layerTb[self.showType]
    if G_isNull(layer) == false then
        layer:setPositionX(99999)
    end
    self.showType = 3 - self.showType

    if self.layerTb[self.showType] == nil then
        if self.showType == 1 then
            self:initPersonal()
        else
            self:initAlliance()
        end
    end

    local layer = self.layerTb[self.showType]
    if G_isNull(layer) == false then
        layer:setPositionX(0)
    end
end

-- 个人护航
function tradeWarMainDialogTab1:initPersonal()

    local pLayer = self.layerTb[1]
    if G_isNull(pLayer) == true then

        pLayer = CCLayer:create()
        pLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        pLayer:setPosition(0,0)
        self.bgLayer:addChild(pLayer, 1)
        self.layerTb[1] = pLayer

        G_addSp_noPlist(pLayer, "public/tradeWar/tradeWar_bkg_"..tradeWarVoApi:getMyTradeSkinType()..".jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
        
        local paramTb = {nil,tradeWarVoApi:getCfg("sindouble"),{tradeWarVoApi:getCfg("sinclose")[1]%24,tradeWarVoApi:getCfg("sinclose")[2]},{tradeWarVoApi:getCfg("limseize"),tradeWarVoApi:getCfg("sinclose")[2]}}
        G_addInfoBtn(pLayer, self.layerNum, ccp(G_SW-20, G_SH-190), 5, "tradeWar_pTradeInfo",{touchNum=8,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=1})

        self.tradeNumLb = G_addWrapLb(pLayer, ccp(20, G_SH-190), getlocal("tradeWar_pTradeNum",{tradeWarVoApi:getPersonTradeLeftNum(),tradeWarVoApi:getPersonTradeMaxNum()}), G_getLS(20,16), 500,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=1})

        local titleBg = G_addSp(pLayer, ccp(G_SW/2,G_SH-190), "tradeWar_pTitleBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("tradeWar_pTradeTitle"), G_getLS(20,16), G_getW(titleBg),{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

        local function selectRwdTypeHandler()
            local function closeCallBack()
                local list = tradeWarVoApi:getPersonTradeList()
                if list == nil or #list <= 0 then
                    local function cb()
                        self:initPersonalQueue()
                    end
                    tradeWarVoApi:requestPersonTradeRefresh(cb, 0)
                end
            end
            tradeWarVoApi:showSelectPersonTradeRwdSD(self.layerNum+1,self,closeCallBack)
        end

        local function clickHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag == 11 then
                selectRwdTypeHandler()
            elseif tag == 12 then
                tradeWarVoApi:showReportDialog(self.layerNum+1)
            elseif tag == 13 then
                self:switchLayer()
            end
        end
        G_addBtn(pLayer, self.layerNum, ccp(20, 100), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0,0.5), childNum=2, touchNum=6, tag=11})
        
        G_addBtn(pLayer, self.layerNum, ccp(G_SW-20, 100), nil, "adj_icon_record.png","adj_icon_record.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=2, touchNum=6, tag=12})

        local btnItem, btnMenu = G_addBtn(pLayer, self.layerNum, ccp(0,0), nil, "newUI_arrow_right.png","newUI_arrow_right.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=12, touchNum=8, tag=13, scale=1.2})
        btnItem:setPosition(G_SW-45, G_SH/2)
        self.personalArrowBtnItem = btnItem

        local move1 = CCMoveTo:create(0.3,ccp(G_SW-35, G_SH/2))
        local move2 = CCMoveTo:create(0.3,ccp(G_SW-45, G_SH/2))
        local fade1 = CCFadeTo:create(0.3,180)
        local fade2 = CCFadeTo:create(0.3,255)
        local spawn1 = CCSpawn:createWithTwoActions(move1,fade1)
        local spawn2 = CCSpawn:createWithTwoActions(move2,fade2)
        local seq = CCSequence:createWithTwoActions(spawn1,spawn2)
        btnItem:runAction(CCRepeatForever:create(seq))

        if tradeWarVoApi:checkSelectPersonTradeRwdType() == false then
            selectRwdTypeHandler()
        else
            self:initPersonalQueue()
        end
    end
end

function tradeWarMainDialogTab1:initPersonalQueue()

    local showType = 1
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    if G_isNull(self.queueLayerTb[showType]) == false then
        self.queueLayerTb[showType]:removeFromParentAndCleanup(true)
        self.queueLayerTb[showType] = nil
    end

    local qLayer = CCLayer:create()
    qLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    qLayer:setPosition(0,0)
    layer:addChild(qLayer, 1)
    self.queueLayerTb[showType] = qLayer

    local function clickCellHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local id = tag - 10
        local data = tradeWarVoApi:getPersonTradeData(id)
        if data ~= nil then
            tradeWarVoApi:showTradeInfoSD(self.layerNum+1,self,data)
        end
    end

    local maxNum = tradeWarVoApi:getPersonTradeMaxNum()
    for i = 1, maxNum, 1 do
        
        local status = tradeWarVoApi:getPersonTradeQueueStatus(i)
        local queueData = tradeWarVoApi:getPersonTradeData(i)
        if queueData then
            local cellBgSp = G_addSp(qLayer, self.queuePosTb[i], "tradeWar_statusCircle_"..queueData.tid..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=10+i})

            local addY = 0
            if tradeWarVoApi:getUseSkinId()==12 or tradeWarVoApi:getUseSkinId()==13 then
                addY = 40
            end

            local tradeSp = tradeWarVoApi:getSkinSpByCfgId(tradeWarVoApi:getUseSkinId())
            tradeSp:setScale(0.53)
            tradeSp:setPosition(G_getW(cellBgSp)/2,G_getH(cellBgSp)/2+addY)
            tradeSp:setTag(21)
            cellBgSp:addChild(tradeSp,1)

            local touchSp = G_addScale9Sp(cellBgSp, ccp(G_getW(cellBgSp)/2,G_getH(cellBgSp)/2), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(G_getW(cellBgSp), G_getH(cellBgSp)), {anchorCcp=ccp(0.5,0.5), childNum=1,touchNum=6, layerNum=self.layerNum, callFun=clickCellHandler, tag=10+i})
            touchSp:setVisible(false)

            G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2,G_getH(cellBgSp)+addY), "tradeWar_statusIcon_"..status..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1, tag=22})

            local lbBgSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2,-20), "tradeWar_statusBg"..status..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1, tag=23})
                
            G_addWrapLb(cellBgSp, ccp(G_getPx(lbBgSp),G_getPy(lbBgSp)-G_getH(lbBgSp)/2), tradeWarVoApi:getPersonTradeQueueStatusStr(i), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", tag=24})

            if status == 0 and tradeWarVoApi:checkIsDoubleTime() == true then
                local doubleBgSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp), G_getH(cellBgSp)), "tradeWar_doubleBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=10})
                G_addSp(doubleBgSp, ccp(G_getW(doubleBgSp)/2, 24), "tradeWar_doubleFlag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                
                G_addShake(doubleBgSp)
                
                table.insert(self.doubleFlagSpTb, doubleBgSp)
            end

            self.pQueueStatus[i] = status
        end
    end
end

function tradeWarMainDialogTab1:refreshAllianceTradeSea()
    
    local showType = 2
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    local seaBgLayer = tolua.cast(layer:getChildByTag(104), "CCLayer")
    if seaBgLayer ~= nil then
        seaBgLayer:removeFromParentAndCleanup(true)
        seaBgLayer = nil
    end

    seaBgLayer = CCLayer:create()
    seaBgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    seaBgLayer:setPosition(0,0)
    seaBgLayer:setTag(104)
    layer:addChild(seaBgLayer, 0)

    local bgSp1 = G_addSp_noPlist(seaBgLayer, "public/tradeWar/tradeWar_map_"..tradeWarVoApi:getMyAllianceTradeSkinType()..".jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    G_addSp_noPlist(seaBgLayer, "public/tradeWar/tradeWar_map_"..tradeWarVoApi:getMyAllianceTradeSkinType()..".jpg", ccp(G_SW/2,G_getPy(bgSp1)-G_getH(bgSp1)), {anchorCcp=ccp(0.5,1), childNum=0})

    if tradeWarVoApi:getMyAllianceTradeSkinType() == 2 then
        for i = 1, 5, 1 do
            G_addSp(seaBgLayer, ccp(G_SW/2,G_SH-80-(i-1)*250), "tradeWar_track.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=0})
        end
    end

    G_addSp(seaBgLayer, ccp(G_SW/2,G_getPy(bgSp1)), "tradeWar_blackAlpha1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=0})
    G_addSp(seaBgLayer, ccp(G_SW/2,0), "tradeWar_blackAlpha2.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=0})

end

-- 军团火车护航
function tradeWarMainDialogTab1:initAlliance()

    local showType = 2
    local aLayer = self.layerTb[showType]
    if G_isNull(aLayer) == true then

        aLayer = CCLayer:create()
        aLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        aLayer:setPosition(0,0)
        self.bgLayer:addChild(aLayer, 1)
        self.layerTb[showType] = aLayer

        self.aTradeStatus = tradeWarVoApi:getAllianceTradeStatus()

        self:refreshAllianceTradeSea()

        self.aTradeNumLb = G_addWrapLb(aLayer, ccp(20, G_SH-190), getlocal("tradeWar_aTradeNum",{tradeWarVoApi:getAllianceTradeLeftNum(),tradeWarVoApi:getCfg("fanum")}), G_getLS(20,16), 180,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=1})

        self.aTradeStatusLb = G_addWrapLb(aLayer, ccp(G_SW-20, G_SH-220), " ", G_getLS(20,16), 240,{anchorCcp=ccp(1,1),lbType="right",lbTypeV="top",childNum=1})

        local paramTb = {{tradeWarVoApi:getCfg("sinclose")[2],tradeWarVoApi:getCfg("fanum")}}
        G_addInfoBtn(aLayer, self.layerNum, ccp(G_SW-20, G_getPy(self.aTradeNumLb)), 5, "tradeWar_aTradeInfo",{touchNum=8,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=1})

        local titleBg = G_addSp(aLayer, ccp(G_SW/2,G_SH-190), "tradeWar_aTitleBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
        G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("tradeWar_aTradeTitle"), G_getLS(20,16), G_getW(titleBg),{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

        local function clickHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:switchLayer()
        end
        local btnItem, btnMenu = G_addBtn(aLayer, self.layerNum, ccp(0,0), nil, "newUI_arrow_left.png","newUI_arrow_left.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=12, touchNum=8, scale=1.2})
        btnItem:setPosition(45, G_SH/2)

        local move1 = CCMoveTo:create(0.3,ccp(35, G_SH/2))
        local move2 = CCMoveTo:create(0.3,ccp(45, G_SH/2))
        local fade1 = CCFadeTo:create(0.3,180)
        local fade2 = CCFadeTo:create(0.3,255)
        local spawn1 = CCSpawn:createWithTwoActions(move1,fade1)
        local spawn2 = CCSpawn:createWithTwoActions(move2,fade2)
        local seq = CCSequence:createWithTwoActions(spawn1,spawn2)
        btnItem:runAction(CCRepeatForever:create(seq))

        self:initAllianceTradeInfo()
        self:initTrain()
        self:initTroop()
        self:initTrainBtn()

        local function rewardHandler(data)
            tradeWarVoApi:syncAllianceTradeRewardData(data)
            self:initReward()
        end

        if self.aTradeStatus == 3 then -- 如果已出发，则需要请求被掠夺数据
            local aTradeData = tradeWarVoApi:getAllianceTradeData()
            local params = {aid=playerVoApi:getPlayerAid(),zid=base.curZoneID,gaid=playerVoApi:getPlayerAid(),bs=aTradeData.trade.bs}
            tradeWarVoApi:request2GetAllianceTradeInfo(rewardHandler, params)
        else
            rewardHandler()
        end
    end
end

-- 军团护航列车长信息
function tradeWarMainDialogTab1:initAllianceTradeInfo()

    local showType = 2
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    local contentLayer = tolua.cast(layer:getChildByTag(100), "CCLayer")
    if contentLayer ~= nil then
        contentLayer:removeFromParentAndCleanup(true)
        contentLayer = nil
    end

    contentLayer = CCLayer:create()
    contentLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    contentLayer:setPosition(0,0)
    contentLayer:setTag(100)
    layer:addChild(contentLayer, 1)

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tradeWarVoApi:getAllianceTradeStatus() ~= 0 then
            do return end
        end
        if allianceVoApi:checkIsAllianceManager() == false then
            do return end
        end
        local function selectCallBack()
            G_showLoginLoading()
            self:initAllianceTradeInfo()
            G_cancleLoginLoading()
        end
        tradeWarVoApi:showSelectLeaderSD(self.layerNum+1,self,selectCallBack)
    end

    local leaderBgSp = G_addSp(contentLayer, ccp(25,G_SH-220), "tradeWar_leaderBg.png", {layerNum=self.layerNum, anchorCcp=ccp(0,1), childNum=1, touchNum=6, callFun=clickHandler})
    G_addSp(leaderBgSp, ccp(10,G_getH(leaderBgSp)-5), "tradeWar_leader.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
    if tradeWarVoApi:getAllianceTradeStatus() == 0 then
        G_addSp(leaderBgSp, ccp(G_getW(leaderBgSp),G_getH(leaderBgSp)), "tradeWar_replace.png", {layerNum=self.layerNum, anchorCcp=ccp(1,1), childNum=10, touchNum=6, callFun=clickHandler})
    end

    if tradeWarVoApi:getAllianceTradeStatus() < 4 then
        local leaderInfo = tradeWarVoApi:getCurSelectLeaderInfo()
        if leaderInfo then

            local params = {}
            params.posX = 15
            params.headWidth = 65
            params.posY = G_getH(leaderBgSp) - 10
            params.parent = leaderBgSp
            params.pic = leaderInfo[3]
            params.border = leaderInfo[4] or ""
            params.add = leaderInfo[5] or ""
            G_addPhotoCommon(params)

            local nameLb = G_addWrapLb(leaderBgSp, ccp(90, params.posY), leaderInfo[2], G_getLS(18,16), 150,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=1})
            G_addWrapLb(leaderBgSp, ccp(G_getPx(nameLb), params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(leaderInfo[7])}), G_getLS(18,16), G_getW(nameLb),{anchorCcp=ccp(0,0),lbType="left",lbTypeV="bottom",childNum=1})
        else
            G_addWrapLb(leaderBgSp, ccp(90, G_getH(leaderBgSp)/2), getlocal("tradeWar_aTradeSelectLeader"), G_getLS(20,16), 165,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=1})
        end
    end

    self.startPosY = G_SH - G_is5x(300,225)
end

-- 军团护航车厢信息
function tradeWarMainDialogTab1:initTrain()
    local showType = 2
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    local trainLayer = tolua.cast(layer:getChildByTag(101), "CCLayer")
    if trainLayer ~= nil then
        trainLayer:removeFromParentAndCleanup(true)
        trainLayer = nil
    end

    trainLayer = CCLayer:create()
    trainLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    trainLayer:setPosition(0,0)
    trainLayer:setTag(101)
    layer:addChild(trainLayer, 1)

    local trainPic = "tradeWar_ship.png"
    local trainDiffY = 0
    if tradeWarVoApi:getMyAllianceTradeSkinType() == 2 then
        trainPic = "tradeWar_train.png"
        trainDiffY = 100
    end

    local shipSp = G_addSp(trainLayer, ccp(G_SW/2,self.startPosY+trainDiffY), trainPic, {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
    -- if tradeWarVoApi:getMyAllianceTradeSkinType() == 1 then
    --     G_addSp(trainLayer, ccp(G_getPx(shipSp)+G_getW(shipSp)*0.078,G_getPy(shipSp)), "tradeWar_wave.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    -- end

    local xDiff = G_getW(shipSp)*0.078
    self.photBgPosY = {G_getPy(shipSp)-100,G_getPy(shipSp)-215,G_getPy(shipSp)-320,G_getPy(shipSp)-425,G_getPy(shipSp)-535}
    if tradeWarVoApi:getMyAllianceTradeSkinType() == 2 then
        xDiff = 4
        self.photBgPosY = {G_getPy(shipSp)-200,G_getPy(shipSp)-315,G_getPy(shipSp)-460,G_getPy(shipSp)-605,G_getPy(shipSp)-745}
    end
    local personNum = tradeWarVoApi:getCfg("bossnum")[1] + tradeWarVoApi:getCfg("highnum")[1]
    for i = 1, personNum, 1 do
        local photoBgSp = G_addSp(trainLayer, ccp(G_getPx(shipSp)+xDiff,self.photBgPosY[i]), "tradeWar_photoBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

        if tradeWarVoApi:getAllianceTradeStatus() < 4 then
            local userInfo = tradeWarVoApi:getBoxUserInfo(i)
            if userInfo ~= nil then
                local params = {}
                params.headWidth = 60
                params.posX = G_getW(photoBgSp)/2 - params.headWidth/2
                params.posY = G_getH(photoBgSp)/2 + params.headWidth/2
                params.parent = photoBgSp
                params.pic = userInfo[3]
                params.border = userInfo[4] or ""
                params.add = userInfo[5] or ""
                G_addPhotoCommon(params)

                if i == 1 then
                    G_addSp(photoBgSp, ccp(G_getW(photoBgSp)/2,G_getH(photoBgSp)+5), "tradeWar_leader2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
                end

                local function showUserInfoHandler()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
        
                    if tradeWarVoApi:getAllianceTradeStatus() ~= 3 then -- 只有出发了，才确定车厢人员
                        do return end
                    end
        
                    local userInfo = tradeWarVoApi:getBoxUserInfo(i)
                    if userInfo == nil then
                        do return end
                    end
                    
                    local uid = userInfo[1]
                    local nickName = userInfo[2]
                    local pic = {userInfo[3],userInfo[4],userInfo[5]}
                    local textTb = {{nickName,nil,G_subTitleColor},{getlocal("buffLv",{userInfo[6]})},{getlocal("activity_fightRank_fight_num",{FormatNumber(userInfo[7])})}}
                    smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png", CCSizeMake(550, 450), CCRect(0, 0, 400, 400), CCRect(168, 86, 10, 10), leftStr, leftHandler, rightStr, rightHandler, getlocal("player_message_info_title"), textTb, nil, self.layerNum+1, 1, itemTab, nil, protected, pic,nil,nil,nil,nil,nil,nil,nil,nickName,uid)
                end
                local touchSp = G_addScale9Sp(photoBgSp, ccp(G_getW(photoBgSp)/2,G_getH(photoBgSp)/2), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(G_getW(photoBgSp), G_getH(photoBgSp)), {anchorCcp=ccp(0.5,0.5), childNum=1,touchNum=6, layerNum=self.layerNum, callFun=showUserInfoHandler})
                touchSp:setVisible(false)

            elseif tradeWarVoApi:getMySelectBoxIdx() == (i - 1) then
                G_addSp(photoBgSp, ccp(G_getW(photoBgSp)/2,G_getH(photoBgSp)/2), "tradeWar_selectFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            else
                local function signUpHandler()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if tradeWarVoApi:getAllianceTradeStatus() ~= 2 then
                        G_showTipsDialog(getlocal("tradeWar_aTradePrompt4"))
                        do return end
                    end
                    if tradeWarVoApi:checkLeaderIsSelected(playerVoApi:getUid()) == true then
                        G_showTipsDialog(getlocal("tradeWar_aTradePrompt7"))
                        do return end
                    end
                    if tradeWarVoApi:getMySelectBoxIdx() ~= nil then
                        G_showTipsDialog(getlocal("tradeWar_aTradePrompt6"))
                        do return end
                    end
                    local boxIdx = i - 1
                    local function confirm()
                        local function signUpCallBack()
                            G_showLoginLoading()
                            self:initTrain()
                            G_cancleLoginLoading()
                        end
                        tradeWarVoApi:requestAllianceTradeSignUp(signUpCallBack,boxIdx)
                    end
                    G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_aTradePrompt3",{boxIdx}),confirm)
                end
                G_addSp(photoBgSp, ccp(G_getW(photoBgSp)/2,G_getH(photoBgSp)/2), "tradeWar_addFlag.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, callFun=signUpHandler, touchNum=5})
            end
            if i > 1 and tradeWarVoApi:getAllianceTradeStatus() == 2 then
                local userSignNumBg = G_addSp(trainLayer, ccp(G_getPx(photoBgSp),G_getPy(photoBgSp)-G_getH(photoBgSp)/2-5), "tradeWar_signNumBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=3})
                G_addWrapLb(userSignNumBg, ccp(23, G_getH(userSignNumBg)/2), tradeWarVoApi:getTrainBoxSignNum(i-1), G_getLS(19,16), 45,{anchorCcp=ccp(0,0.5),lbType="center",lbTypeV="center",childNum=1})
            end
        end
    end
end

-- 军团护航车厢奖励
function tradeWarMainDialogTab1:initReward()
    local showType = 2
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    local rewardLayer = tolua.cast(layer:getChildByTag(102), "CCLayer")
    if rewardLayer ~= nil then
        rewardLayer:removeFromParentAndCleanup(true)
        rewardLayer = nil
    end

    rewardLayer = CCLayer:create()
    rewardLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    rewardLayer:setPosition(0,0)
    rewardLayer:setTag(102)
    layer:addChild(rewardLayer, 10)

    local function clickRwdHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tradeWarVoApi:getAllianceTradeStatus() ~= 1 then
            G_showTipsDialog(getlocal("tradeWar_aTradePrompt5"))
            do return end
        end
        local boxIdx = tag - 10
        local function selectCallBack(selectTb)
            G_showLoginLoading()
            self:initReward()
            G_cancleLoginLoading()
        end
        tradeWarVoApi:showSelectTrainRwdSD(self.layerNum+1,self,selectCallBack,boxIdx)
    end

    local personNum = tradeWarVoApi:getCfg("bossnum")[1] + tradeWarVoApi:getCfg("highnum")[1]
    for i = 1, personNum, 1 do

        local rwdBgSp = G_addSp(rewardLayer, ccp(360, self.photBgPosY[i]), "tradeWar_aRwdBg.png", {layerNum=self.layerNum, anchorCcp=ccp(0,0.5), childNum=1, touchNum=5, callFun=clickRwdHandler, tag=10+i})

        if tradeWarVoApi:getAllianceTradeStatus() == 1 then
            G_addSp(rwdBgSp, ccp(G_getW(rwdBgSp),G_getH(rwdBgSp)), "tradeWar_replace.png", {layerNum=self.layerNum, anchorCcp=ccp(1,1), childNum=10, touchNum=8, callFun=clickRwdHandler, tag=10+i})
        end

        local rwdTb = tradeWarVoApi:getTrainBoxSelectRwdTb(i)
        if rwdTb and tradeWarVoApi:getAllianceTradeStatus() < 4 then
            local posXTb = G_getIconSequencePosx(1,58,25,#rwdTb)
            for k, v in pairs(rwdTb) do
                local itemSp = G_addItem(rwdBgSp, self.layerNum, ccp(posXTb[k],G_getH(rwdBgSp)/2), 50, v, {anchorCcp=ccp(0,0.5),touchNum=6,
                isShowNum=true,numSize=18,showFdj=true})

                if v.robFlag == true then
                    G_addSp(itemSp, ccp(G_getW(itemSp)/2, G_getH(itemSp)/2), "tradeWar_robFlag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
                end
            end
        else
            G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2+10, G_getH(rwdBgSp)/2), getlocal("tradeWar_trainSelectRwdNot"), G_getLS(19,16), 220,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
        end
    end
end

-- 军团护航车厢部队
function tradeWarMainDialogTab1:initTroop()
    local showType = 2
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    local troopLayer = tolua.cast(layer:getChildByTag(103), "CCLayer")
    if troopLayer ~= nil then
        troopLayer:removeFromParentAndCleanup(true)
        troopLayer = nil
    end

    troopLayer = CCLayer:create()
    troopLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    troopLayer:setPosition(0,0)
    troopLayer:setTag(103)
    layer:addChild(troopLayer, 10)

    local function clickTroopHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tradeWarVoApi:getAllianceTradeStatus() ~= 1 then
            G_showTipsDialog(getlocal("tradeWar_aTradePrompt5"))
            do return end
        end
        local troopIdx = tag - 10
        tradeWarVoApi:showAllianceSetTroopDialog(self.layerNum+1,1,troopIdx)
    end

    for i = 1, 3, 1 do
        local troopBgSp = G_addSp(troopLayer, ccp(15, self.startPosY-100-(i-1)*170), "tradeWar_troopBg.png", {layerNum=self.layerNum, anchorCcp=ccp(0,1), childNum=1, touchNum=5, callFun=clickTroopHandler, tag=10+i})
        G_addWrapLb(troopBgSp, ccp(10, G_getH(troopBgSp)-5), getlocal("tradeWar_aTradeTroopPos",{i}), G_getLS(20,16), G_getW(troopBgSp)-20,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=10})

        if tradeWarVoApi:getAllianceTradeStatus() == 1 then
            G_addSp(troopBgSp, ccp(G_getW(troopBgSp), G_getH(troopBgSp)), "tradeWar_replace.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=10})
        end

        local posXTb = G_getIconSequencePosx(2,G_getW(troopBgSp)/3,G_getW(troopBgSp)/2,3)
        local troopInfo = tradeWarVoApi:getAllianceTradeTroopInfo(i)
        for k = 1, 6, 1 do
            local cellBgSp = G_addSp(troopBgSp, ccp(posXTb[(k-1)%3+1],G_getH(troopBgSp)-70-(k > 3 and 60 or 0)), "troops_boatBkg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.45})

            if tradeWarVoApi:getAllianceTradeStatus() < 4 then
                if troopInfo and troopInfo.fleetInfo and troopInfo.fleetInfo[k] and #troopInfo.fleetInfo[k]>0 then
                    local id = tonumber(troopInfo.fleetInfo[k][1]) or tonumber(RemoveFirstChar(troopInfo.fleetInfo[k][1]))
                    local noSkin = tradeWarVoApi:checkLeaderIsSelected(playerVoApi:getUid()) == false
                    local fleetSp, plistInfo = tankVoApi:getFleetPicSp2(id,nil,noSkin)
                    fleetSp:setPosition(G_getW(cellBgSp)/2,G_getH(cellBgSp)/2+5)
                    fleetSp:setScale(0.85)
                    cellBgSp:addChild(fleetSp,1)
                    
                    G_addLb(cellBgSp, ccp(G_getW(cellBgSp),0), troopInfo.fleetInfo[k][2], 18/cellBgSp:getScale(), {anchorCcp=ccp(1,0), childNum=2})

                    if plistInfo then
                        self.listTb[plistInfo.plist] = plistInfo.png
                    end
                end
            end
        end
    end
end

function tradeWarMainDialogTab1:initTrainBtn()

    local showType = 2
    local layer = self.layerTb[showType]
    if G_isNull(layer) == true then
        do return end
    end

    if self.trainBtn ~= nil then
        self.trainBtn:removeFromParentAndCleanup(true)
        self.trainBtn = nil
    end

    if tradeWarVoApi:checkLeaderIsSelected(playerVoApi:getUid()) == false and allianceVoApi:checkIsAllianceManager() == false then
        do return end
    end

    local status, leftTime = tradeWarVoApi:getAllianceTradeStatus()
    if status > 1 then
        do return end
    elseif status == 1 and tradeWarVoApi:checkLeaderIsSelected(playerVoApi:getUid()) == false then
        do return end
    end

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if status == 0 then
            if tradeWarVoApi:checkCanAllianceTrade() == false then
                G_showTipsDialog(getlocal("tradeWar_aTradePrompt12",{tradeWarVoApi:getCfg("unionlv")}))
                do return end
            end
            if tradeWarVoApi:getTrainLeaderUid() == nil then
                G_showTipsDialog(getlocal("tradeWar_aTradePrompt1"))
                do return end
            end
            -- 没有免费次数，需要使用道具
            if tradeWarVoApi:getAllianceTradeLeftFreeNum() <= 0 then
                local propItem = FormatItem(tradeWarVoApi:getCfg("faprop"),nil,true)[1]
                if bagVoApi:getItemNumId(propItem.id) < propItem.num then
                    G_showTipsDialog(getlocal("noenough_prop1"))
                    do return end
                end
            end
            local function cb()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                G_showLoginLoading()
                self:refreshAllianceTradeSea()
                self:initAllianceTradeInfo()
                self:initTrain()
                self:initReward()
                self:initTroop()
                self:initTrainBtn()
                G_cancleLoginLoading()

                -- 私聊通知列车长
                local leaderInfo = tradeWarVoApi:getCurSelectLeaderInfo()
                if leaderInfo then
                    tradeWarVoApi:sendChatToAllianceTradeLeader(leaderInfo[1],leaderInfo[2])
                end
            end
            tradeWarVoApi:requestAllianceTradeCreate(cb,tradeWarVoApi:getTrainLeaderUid())
        elseif status == 1 then
            if leftTime < 180 then
                G_showTipsDialog(getlocal("tradeWar_aTradePrompt11"))
                do return end
            end
            if tradeWarVoApi:checkAllianceTradePrepareOk() == false then
                G_showTipsDialog(getlocal("backstage39018"))
                do return end
            end
            local function confirm()
                local function rCallBack()
                    local function actionCallBack()
                        G_showLoginLoading()
                        self:initTrain()
                        self:initReward()
                        self:initTroop()
                        self:initTrainBtn()
                        G_cancleLoginLoading()
                        tradeWarVoApi:sendChatToAllianceForSignup()
                    end
                    tradeWarMainDialogTab1:showCountDownAction(actionCallBack)
                end
                tradeWarVoApi:requestAllianceTradePrepareOver(rCallBack)
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_aTradePrompt10"),confirm)
        end
    end

    local btnPic = "newUI_btn18.png"
    if G_is5x(1,0) == 0 and status == 1 then
        btnPic = "newUI_btn4.png"
    end
    local btnName = status == 0 and getlocal("tradeWar_aTradeBtnStart") or getlocal("tradeWar_aTradeBtn1") 
    local btnItem, btnMenu = G_addBtn(layer, self.layerNum, ccp(0,0), btnName, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=10, touchNum=8})
    btnItem:setPosition(155, G_isIphoneX()==true and 150 or 80)
    self.trainBtn = btnMenu

    if status == 0 and tradeWarVoApi:getAllianceTradeLeftFreeNum() <= 0 then
        local propItem = FormatItem(tradeWarVoApi:getCfg("faprop"),nil,true)[1]
        if propItem then
            local costSp = G_addItem(btnItem, self.layerNum, ccp(G_getW(btnItem)/2-15,G_getH(btnItem)+15), 40, propItem, {anchorCcp=ccp(1,0.5),touchNum=6,isShowNum=false, childNum=10, isNoBg=true})
            G_addLb(btnItem, ccp(G_getPx(costSp)+5,G_getPy(costSp)), FormatNumber(bagVoApi:getItemNumId(propItem.id)).."/"..propItem.num, 20, {anchorCcp=ccp(0,0.5), childNum=10, lbType="left", lbTypeV="center", fColor=bagVoApi:getItemNumId(propItem.id)<propItem.num and G_ColorRedFlower or G_ColorWhite})
        end
    elseif status == 1 and tradeWarVoApi:checkTrainIsUpgrade() == false then -- 添加升级列车按钮
        local function upgradeHandler()
            tradeWarVoApi:showTrainUpgradeSD(self.layerNum+1,self)
        end
        local upgradeItem = GetButtonItem6(btnPic,upgradeHandler,getlocal("tradeWar_aTradeBtnUpgrade"),G_getLS(22,16))
        upgradeItem:setPosition(G_SW-G_getPx(btnItem), G_getPy(btnItem))
        btnMenu:addChild(upgradeItem)

        if G_is5x(1,0) == 0 then
            btnItem:setPositionX(80)
            btnItem:setScale(0.8)
            upgradeItem:setPositionX(220)
            upgradeItem:setScale(0.8)
        end
    end
end

function tradeWarMainDialogTab1:showCountDownAction(callBack,flag)
    
    if self.parent == nil then
        do return end
    end

    if G_isNull(self.parent.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    if G_isNull(self.acLayer) == false then
        self.acLayer:removeFromParentAndCleanup(true)
        self.acLayer = nil
    end

    self.acLayer = CCLayer:create()
    self.acLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.acLayer:setPosition(0,0)
    self.parent.dialogLayer:addChild(self.acLayer, 30)
    
    G_addScale9Sp(self.acLayer, ccp(0,0), "BlackBg.png", CCRect(2, 2, 1, 1), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,0), childNum=1, touchNum=10, layerNum=self.layerNum, opacity=150})

    local circleSp = G_addSp(self.acLayer, ccp(G_SW/2,G_SH/2), "tradeWar_eff_end1_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1,scale=2})

    local circleEff1 = G_getImageSequenceAnimate("tradeWar_eff_end1_",1,10,0.1)
    local circleEff2 = G_getImageSequenceAnimate("tradeWar_eff_end1_",1,10,0.1)
    local circleEff3 = G_getImageSequenceAnimate("tradeWar_eff_end1_",1,10,0.1)
    circleSp:runAction(G_getActionSequence({circleEff1, circleEff2, circleEff3}))

    local numSp1 = G_addSp(self.acLayer, ccp(G_SW/2,G_SH/2), "tradeWar_eff_endNum_3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10,scale=0.01})
    local numSp2 = G_addSp(self.acLayer, ccp(G_SW/2,G_SH/2), "tradeWar_eff_endNum_2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10,scale=0.01})
    local numSp3 = G_addSp(self.acLayer, ccp(G_SW/2,G_SH/2), "tradeWar_eff_endNum_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10,scale=0.01})

    local function cb1()
        if G_isNull(self.bgLayer) == true then
            do return end
        end
        if G_isNull(self.acLayer) == false then
            self.acLayer:removeFromParentAndCleanup(true)
            self.acLayer = nil
        end
        if callBack then
            callBack()
        end
    end
    
    local numSeq1 = G_getActionSequence({CCFadeTo:create(0.1,1.1), CCScaleTo:create(0.1,0.9), CCScaleTo:create(0.3,1), CCDelayTime:create(0.5), CCFadeTo:create(0.01,0)})
    local numSeq2 = G_getActionSequence({CCDelayTime:create(1), CCScaleTo:create(0.1,1.1), CCScaleTo:create(0.1,0.9), CCScaleTo:create(0.3,1), CCDelayTime:create(0.5), CCFadeTo:create(0.01,0)})
    local numSeq3 = G_getActionSequence({CCDelayTime:create(2), CCScaleTo:create(0.1,1.1), CCScaleTo:create(0.1,0.9), CCScaleTo:create(0.3,1), CCDelayTime:create(0.5), CCFadeTo:create(0.01,0)})
    numSp1:runAction(numSeq1)
    numSp2:runAction(numSeq2)
    numSp3:runAction(numSeq3)

    local arrowSp1 = G_addSp(self.acLayer, ccp(G_SW*1.5,G_SH/2-60), "tradeWar_eff_endArrow_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5,scale=2})
    local arrowSp2 = G_addSp(self.acLayer, ccp(-G_SW/2,G_SH/2), "tradeWar_eff_endArrow_2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=6,scale=2})
    G_addOneEff(arrowSp2, getCenterPoint(arrowSp2), 10, "tradeWar_eff_end2_", {delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addWrapLb(arrowSp2, ccp(155, 165), getlocal("tradeWar_countDownWord"..flag), G_getLS(48,28)/2, 160,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=5})

    arrowSp1:runAction(G_getActionSequence({CCDelayTime:create(2.7), CCMoveTo:create(0.2,ccp(G_SW/2,G_SH/2))}))
    arrowSp2:runAction(G_getActionSequence({CCDelayTime:create(2.8), CCMoveTo:create(0.2,ccp(G_SW/2,G_SH/2)), CCDelayTime:create(3), CCCallFunc:create(cb1)}))
    
end

function tradeWarMainDialogTab1:tick()
    if G_isNull(self.bgLayer) == true then
        do return end
    end

    -- 刷新队列状态
    for i = 1, 2, 1 do
        local qLayer = self.queueLayerTb[i]
        if G_isNull(qLayer) == false then
            local maxNum = tradeWarVoApi:getPersonTradeMaxNum()
            for qId = 1, maxNum, 1 do
                local cellBgSp = tolua.cast(qLayer:getChildByTag(10+qId), "CCSprite")
                if cellBgSp then 
                    local status = tradeWarVoApi:getPersonTradeQueueStatus(qId)
                    if self.pQueueStatus[qId] == 1 and status == 2 then
                        self.pQueueStatus[qId] = status
                        local iconSp = tolua.cast(cellBgSp:getChildByTag(22), "CCSprite")
                        if iconSp then
                            G_changeSprite(iconSp, "tradeWar_statusIcon_"..status..".png")
                        end
                    end
                    local lb = tolua.cast(cellBgSp:getChildByTag(24), "CCLabelTTF")
                    if lb then
                        lb:setString(tradeWarVoApi:getPersonTradeQueueStatusStr(qId))                         
                    end
                end
            end
        end
    end

    if G_isNull(self.personalArrowBtnItem) == false then
        if tradeWarVoApi:checkShowSignUpTip() == true then
            G_addRedPointSp(self.personalArrowBtnItem,ccp(31,44),1/self.personalArrowBtnItem:getScale())
        else
            G_removeRedPointSp(self.personalArrowBtnItem)
        end
    end

    if G_isNull(self.tradeNumLb) == false then
        self.tradeNumLb:setString(getlocal("tradeWar_pTradeNum",{tradeWarVoApi:getPersonTradeLeftNum(),tradeWarVoApi:getPersonTradeMaxNum()}))
    end

    if self.doubleFlagSpTb then
        if tradeWarVoApi:checkIsDoubleTime() == false then
            for k, v in pairs(self.doubleFlagSpTb) do
                if G_isNull(v) == false then
                    v:removeFromParentAndCleanup(true)
                end
            end
            self.doubleFlagSpTb = {}
        end
    end

    local status, leftTime = tradeWarVoApi:getAllianceTradeStatus()

    -- 刷新军团护航状态
    if G_isNull(self.aTradeStatusLb) == false then
        self.aTradeStatusLb:setString(getlocal("tradeWar_aTradeStatus_"..status,{GetTimeStrForFleetSlot(leftTime)}))
    end

    if (self.aTradeStatus == 1 and status == 2) or (status == 1 and leftTime < 1) then
        print("从备车切换到选座状态")
        self.aTradeStatus = status
        local function cb()
            local function rCallBack()
                G_showLoginLoading()
                self:initAllianceTradeInfo()
                self:initTrain()
                self:initReward()
                self:initTroop()
                self:initTrainBtn()
                G_cancleLoginLoading()
            end
            tradeWarVoApi:requestInitData(rCallBack,true)
        end
        self:showCountDownAction(cb,1)
        do return end
    end

    if (self.aTradeStatus == 2 and (status == 3 or status == 4)) or (status == 2 and leftTime < 1) then
        print("从选座切换到运送状态")
        self.aTradeStatus = status
        local function cb()
            local function rCallBack()
                G_showLoginLoading()
                self:initAllianceTradeInfo()
                self:initTrain()
                self:initReward()
                self:initTroop()
                self:initTrainBtn()
                G_cancleLoginLoading()
            end
            tradeWarVoApi:requestInitData(rCallBack,true)
        end
        self:showCountDownAction(cb,2)
        do return end
    end
    
    if self.aTradeStatus == 3 and status == 4 then -- 切换状态
        print("从运送切换结束状态")
        self.aTradeStatus = status
        G_showLoginLoading()
        self:initAllianceTradeInfo()
        self:initTrain()
        self:initReward()
        self:initTroop()
        self:initTrainBtn()
        G_cancleLoginLoading()
        do return end
    end

    self.aTradeStatus = status
end
