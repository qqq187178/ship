
-- 贸易战 主界面 第2页
tradeWarMainDialogTab2={}

function tradeWarMainDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.plistNameTb = {}
    nc.trackSpTb = {}

    
    return nc
end

function tradeWarMainDialogTab2:dispose()

    eventDispatcher:removeEventListener("tradeWar.main.refresh2",self.refreshListener)

    if self.plistNameTb then
        for k,v in pairs(self.plistNameTb) do
            G_rp(v)
        end
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
end

function tradeWarMainDialogTab2:init(layerNum,parent)

    self.layerNum = layerNum
    self.parent = parent

    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:setPosition(0,0)

    local paramTb = {{tradeWarVoApi:getCfg("satarget"),tradeWarVoApi:getCfg("robednum")},{tradeWarVoApi:getCfg("sinclose")[2],tradeWarVoApi:getCfg("robnum")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-190), 3, "tradeWar_robInfo",{touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=3})

    self.tradeNumLb = G_addLb(self.bgLayer, ccp(20, G_SH-190), getlocal("tradeWar_robNum",{tradeWarVoApi:getLeftRobNum(),tradeWarVoApi:getCfg("robnum")}), G_getLS(20,16), {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=3})

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            local robNum = tradeWarVoApi:getRobListRefreshNum()
            local costCfg = tradeWarVoApi:getCfg("robreset")
            local gemsCost = costCfg[robNum + 1] or costCfg[#costCfg]
            local function confirm()
                local function rCallBack()
                    G_showLoginLoading()
                    tradeWarVoApi:addRobListRefreshNum()
                    self:initRobList()
                    G_cancleLoginLoading()
                end
                tradeWarVoApi:requestRefreshRobList(rCallBack,gemsCost)
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_robPrompt1",{gemsCost}),confirm)
        elseif tag == 12 then
            tradeWarVoApi:showReportDialog(self.layerNum+1)
        elseif tag == 13 then
            local gemsCost = tradeWarVoApi:getCfg("robpay")[tradeWarVoApi:getRobNumBuyTimes() + 1]
            if gemsCost == nil then
                G_showTipsDialog(getlocal("tradeWar_robPrompt3"))
                do return end
            end
            local function confirm()
                local function rCallBack()
                    if G_isNull(self.tradeNumLb) == false then
                        self.tradeNumLb:setString(getlocal("tradeWar_robNum",{tradeWarVoApi:getLeftRobNum(),tradeWarVoApi:getCfg("robnum")}))
                    end
                end
                tradeWarVoApi:requestBuyRobNum(rCallBack,gemsCost)
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_robPrompt2",{gemsCost}),confirm)
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(20, 100), nil, "tradeWar_refresh.png","tradeWar_refresh.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0,0.5), childNum=3, touchNum=8, tag=11})
    
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, 100), nil, "adj_icon_record.png","adj_icon_record.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), childNum=3, touchNum=8, tag=12})

    local addBtnItem = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "newUI_plusBtn.png","newUI_plusBtn.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0,0.5), childNum=3, touchNum=8, tag=13})
    addBtnItem:setPosition(G_getPx(self.tradeNumLb)+G_getW(self.tradeNumLb)+15, G_getPy(self.tradeNumLb))

    self:showBgScroll()

    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "tradeWar_blackAlpha1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "tradeWar_blackAlpha2.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    for i = 1, 3, 1 do
        G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80-(i-1)*400), "tradeWar_rob_cut.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
    end

    self:initRobList()

    local function refreshListener(event,data)
        if G_isNull(self.bgLayer) == false then
            G_showLoginLoading()
            self:initRobList()
            G_cancleLoginLoading()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tradeWar.main.refresh2",refreshListener)
    return self.bgLayer
end

function tradeWarMainDialogTab2:showBgScroll()
    local height = 1000
    for i = 1, 3, 1 do -- 3张长图循环
        for j = 1, 2, 1 do -- j=海洋 2=陆地
            local bgSp = G_addSp_noPlist(self.bgLayer, "public/tradeWar/tradeWar_map_"..j..".jpg", ccp(G_SW/2,(i-1)*height), {anchorCcp=ccp(2-j,0), childNum=0, noTouch=true, tag=100*j+i})

            if j == 2 then
                for n = 1, 4, 1 do
                    local sp = G_addSp(bgSp, ccp(G_getW(bgSp)/2-85,(n-1)*250), "tradeWar_track.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=0})
                    sp:setVisible(false)
                    table.insert(self.trackSpTb,sp)
                end
            end

            -- self:bgPlayScrollAction(bgSp)
        end
    end
end

-- function tradeWarMainDialogTab2:bgPlayScrollAction(bgSp)

--     if G_isNull(self.bgLayer) == true then
--         do return end
--     end

--     if G_isNull(bgSp) == true then
--         do return end
--     end

--     bgSp:stopAllActions()

--     local height = 1000
--     local speed = 30
--     local endPosY = -1 * height
--     local distance = G_getPy(bgSp) - endPosY
--     local time = distance / speed
--     local move1 = CCMoveTo:create(time, ccp(G_getPx(bgSp), endPosY))
--     local acFunc = CCCallFunc:create(function()
--         if G_isNull(bgSp) == false then
--             bgSp:setPositionY(2*height)
--             self:bgPlayScrollAction(bgSp)
--         end 
--     end)
--     local seq = CCSequence:createWithTwoActions(move1, acFunc)
--     bgSp:runAction(seq)
-- end

function tradeWarMainDialogTab2:initRobList()
    
    if G_isNull(self.robLayer) == false then
        self.robLayer:removeFromParentAndCleanup(true)
        self.robLayer = nil
    end

    self.robLayer = CCLayer:create()
    self.robLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.robLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.robLayer, 0)

    for k, v in pairs(self.trackSpTb) do
        if G_isNull(v) == false then
            v:setVisible(false)
        end
    end

    self.robList = tradeWarVoApi:getRobList()
    self.robNum = SizeOfTable(self.robList)

    local startIdx = 1
    local bigFlag = {0, 0} -- 海洋，陆地 大船标识
    for i = 1, 2, 1 do
        local v = self.robList[i]
        if v and v[9] == 2 then -- 是大船
            if v[8] then -- 海洋or陆地
                bigFlag[tradeWarVoApi:getTradeSkinType(v[8])] = 1
            end
            self:initAllianceTarget(v,i)
            startIdx = startIdx + 1
        end
    end

    local typeNum = {0, 0} -- 海域，陆地 小船数量
    for i = startIdx, self.robNum, 1 do
        local v = self.robList[i]
        if v then
            if v[8] then
                typeNum[tradeWarVoApi:getTradeSkinType(v[8])] = typeNum[tradeWarVoApi:getTradeSkinType(v[8])] + 1
            end
            self:initPersonTarget(v,typeNum[tradeWarVoApi:getTradeSkinType(v[8])],bigFlag,i)
        end
    end
    
end

function tradeWarMainDialogTab2:getFormatData(tData)
    local bRet = {}
    bRet.serverId = tData[1]
    bRet.uid = tData[2]
    bRet.slot = tData[3] -- 下标，军团默认为1
    bRet.endTime = tData[4] -- 结束时间
    bRet.name = alienWeaponTradeVoApi:getRobotNameStr(tData[5])
    bRet.utype = tData[6] -- 1=玩家 2=npc
    bRet.robNum = tData[7] -- 被抢次数
    bRet.skinId = tData[8] -- 皮肤id
    bRet.isBig = tData[9] == 2 -- 1=小船 2=大船
    bRet.pic = tData[10] -- 头像
    bRet.bpic = tData[11] -- 头像框
    bRet.apic = tData[12] -- 挂件
    bRet.color = tData[13] -- 任务品质
    bRet.userList = tData[14] -- 玩家列表（军团护航才有，只有2~5节车厢的，没有列车长的数据）
    return bRet
end

-- 初始化军团护航目标
function tradeWarMainDialogTab2:initAllianceTarget(tData,queueIdx)

    if G_isNull(self.robLayer) == true then
        do return end
    end

    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local slot = tag - 100
        self:clickTargetHandler(slot)
    end

    local data = self:getFormatData(tData)
    local nameBgSp, shipSp
    local skinType = tradeWarVoApi:getTradeSkinType(data.skinId)
    if skinType == 1 then
        shipSp = G_addSp(self.robLayer, ccp(90,G_SH-G_is5x(255,215)), "tradeWar_ship.png", {anchorCcp=ccp(0.578,1), childNum=2, layerNum=self.layerNum, touchNum=6, callFun=clickHandler, tag=100+queueIdx})

        G_addOneEff(shipSp, ccp(50, G_getH(shipSp)*0.53), 10, "tradeWar_eff_wave1_", {delay=0.1, childNum=1, anchorCcp=ccp(38/75, 0.5), isblend=false, scale=2, rotation=-90})
        G_addOneEff(shipSp, ccp(G_getW(shipSp)-22, G_getH(shipSp)*0.53), 10, "tradeWar_eff_wave1_", {delay=0.1, scaleX=-2, scaleY=2, childNum=1, anchorCcp=ccp((75-38)/75, 0.5), isblend=false, rotation=90})

        local posX = G_getW(shipSp) * 0.578
        local params = {}
        params.headWidth = 60
        params.posX = posX - params.headWidth / 2
        params.posY = G_getH(shipSp) - 110 + params.headWidth / 2
        params.parent = shipSp
        params.pic = data.pic or 201
        params.border = data.bpic or ""
        params.add = data.apic or ""
        G_addPhotoCommon(params)

        G_addSp(shipSp, ccp(posX,params.posY), "tradeWar_leader2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        nameBgSp = G_addSp(shipSp, ccp(posX,G_getH(shipSp) - 25), "tradeWar_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, G_getH(nameBgSp)+2), "S-"..data.serverId, G_getLS(18,15), G_getW(nameBgSp),{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, -2), alienWeaponTradeVoApi:getRobotNameStr(data.name or ""), G_getLS(18,15), G_getW(nameBgSp),{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1})
    else

        for k, v in pairs(self.trackSpTb) do
            if G_isNull(v) == false then
                v:setVisible(true)
            end
        end

        shipSp = G_addSp(self.robLayer, ccp(G_SW-85,G_SH-G_is5x(255,215)), "tradeWar_train.png", {layerNum=self.layerNum, touchNum=6, callFun=clickHandler, tag=100+queueIdx, anchorCcp=ccp(0.5,1), childNum=2})

        G_addOneEff(shipSp, ccp(47, 795), 10, "tradeWar_eff_smoke1_", {delay=0.1, childNum=1, anchorCcp=ccp(0.97, 0.5), isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale=2, rotation=-90})

        local posX = G_getW(shipSp) * 0.5
        local params = {}
        params.headWidth = 60
        params.posX = posX - params.headWidth / 2
        params.posY = G_getH(shipSp) - 200 + params.headWidth / 2
        params.parent = shipSp
        params.pic = data.pic or 201
        params.border = data.bpic or ""
        params.add = data.apic or ""
        G_addPhotoCommon(params)

        G_addSp(shipSp, ccp(posX,params.posY), "tradeWar_leader2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        nameBgSp = G_addSp(shipSp, ccp(posX,G_getH(shipSp) - 120), "tradeWar_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})
        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, G_getH(nameBgSp)+2), "S-"..data.serverId, G_getLS(18,15), G_getW(nameBgSp),{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
        G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, -2), alienWeaponTradeVoApi:getRobotNameStr(data.name or ""), G_getLS(18,15), G_getW(nameBgSp),{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1})
    end

    if data.robNum > 0 then
        for i = 1, 3, 1 do
            G_addOneEff(shipSp, ccp(G_getW(shipSp)/2, G_getH(shipSp)*2/7*i), 10, "tradeWar_eff_fire_", {delay = 0.1, scale = 1, childNum=1, anchorCcp=ccp(0.5, 0.5), isblend=false})
        end
    end

    if data.userList and #data.userList > 0 then
        local xDiff = 0
        local photBgPosY = {G_getPy(shipSp)-100,G_getPy(shipSp)-215,G_getPy(shipSp)-320,G_getPy(shipSp)-425,G_getPy(shipSp)-535}
        if skinType == 2 then
            xDiff = 4
            photBgPosY = {G_getPy(shipSp)-200,G_getPy(shipSp)-315,G_getPy(shipSp)-460,G_getPy(shipSp)-605,G_getPy(shipSp)-745}
        end
        for k, v in pairs(data.userList) do
            local userInfo = v[1]
            if userInfo then
                local photoBgSp = G_addSp(self.robLayer, ccp(G_getPx(shipSp)+xDiff,photBgPosY[k+1]), "tradeWar_photoBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

                local params = {}
                params.headWidth = 60
                params.posX = G_getW(photoBgSp)/2 - params.headWidth/2
                params.posY = G_getH(photoBgSp)/2 + params.headWidth/2
                params.parent = photoBgSp
                params.pic = userInfo[3]
                params.border = userInfo[4] or ""
                params.add = userInfo[5] or ""
                G_addPhotoCommon(params)
            end
        end
    end
end

-- 初始化个人护航目标
function tradeWarMainDialogTab2:initPersonTarget(tData, idx, bigFlag, queueIdx)

    if G_isNull(self.robLayer) == true then
        do return end
    end

    local posTb = {
        {
            {{math.random(90,110), G_SH-250}, {math.random(220,230), G_SH-300}, {math.random(90,110), G_SH-550}, {math.random(220,230), G_SH-700}, {math.random(90,110), G_SH-850},},

            {{260, G_SH-235}, {205, G_SH-410}, {255, G_SH-600}, {200, G_SH-780},},
        },
        {
            {{G_SW/2+math.random(90,110), G_SH-250}, {G_SW/2+math.random(220,230), G_SH-350}, {G_SW/2+math.random(90,110), G_SH-550}, {G_SW/2+math.random(220,230), G_SH-650}, {G_SW/2+math.random(90,110), G_SH-850},},

            {{415, G_SH-235}, {390, G_SH-425}, {450, G_SH-600}, {405, G_SH-800},},
        },
    }

    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local slot = tag - 100
        self:clickTargetHandler(slot)
    end

    local data = self:getFormatData(tData)
    local skinType = tradeWarVoApi:getTradeSkinType(data.skinId)
    local pos = posTb[skinType][bigFlag[skinType]+1][idx]
    local sp, plistName = tradeWarVoApi:getMapSkinSp(data.skinId,1,3)
    sp:setAnchorPoint(ccp(0.5,1))
    sp:setPosition(pos[1],pos[2])
    self.robLayer:addChild(sp, 3)
    if plistName then
        table.insert(self.plistNameTb, plistName)
    end

    local touchSp = G_addScale9Sp(sp, getCenterPoint(sp), "newUI_bkg6.png",CCRect(11, 11, 1, 1), CCSizeMake(G_getW(sp)*sp:getScale(), G_getH(sp)*sp:getScale()), {anchorCcp=ccp(0.5,0.5), childNum=-1, layerNum=self.layerNum, touchNum=6, callFun=clickHandler, tag=100+queueIdx})
    touchSp:setVisible(false)

    G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "tradeWar_eff_circle_"..data.color.."_", {delay = 0.1, scale = 1/sp:getScale(), childNum=-1, anchorCcp=ccp(0.5, 0.5), isblend=false, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    
    if data.robNum > 0 then
        G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "tradeWar_eff_fire_", {delay = 0.1, scale = 1/sp:getScale(), childNum=1, anchorCcp=ccp(0.5, 0.5), isblend=false})
    end

    local nameBgSp = G_addSp(sp, ccp(G_getW(sp)/2,G_getH(sp)), "tradeWar_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=2})
    nameBgSp:setScale(1/sp:getScale())

    G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, G_getH(nameBgSp)+2), "S-"..data.serverId, G_getLS(18,15), G_getW(nameBgSp),{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
    G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, -2), data.name, G_getLS(18,15), G_getW(nameBgSp),{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1})

    if tradeWarVoApi:checkUserRobedMine(data.serverId,data.uid) == true then -- 被掠夺标识
        G_addSp(nameBgSp, ccp(G_getW(nameBgSp)-5,G_getH(nameBgSp)/2), "tradeWar_robResult_1.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, scale=0.5})
    end
end

function tradeWarMainDialogTab2:clickTargetHandler(queueIdx)
    local tData = self.robList[queueIdx]
    if tData then
        local data = self:getFormatData(tData)
        if data then
            tradeWarVoApi:showTradeInfoSD(self.layerNum+1,self,data,true)
        end
    end
end

function tradeWarMainDialogTab2:tick()
    if G_isNull(self.bgLayer) == true then
        do return end
    end

    if G_isNull(self.tradeNumLb) == false then
        self.tradeNumLb:setString(getlocal("tradeWar_robNum",{tradeWarVoApi:getLeftRobNum(),tradeWarVoApi:getCfg("robnum")}))
    end
end

function tradeWarMainDialogTab2:fastTick()
    if G_isNull(self.bgLayer) == true then
        do return end
    end

    local height = 1000
    local speed = 1
    local y = {}
    for i = 1, 3, 1 do -- 3张长图循环
        for j = 1, 2, 1 do -- j=海洋 2=陆地
            local bgSp = tolua.cast(self.bgLayer:getChildByTag(100*j+i), "CCSprite")
            if bgSp then
                local nowY = bgSp:getPositionY()
                if nowY < height*(-1) then
                    bgSp:setPositionY(height*2)
                else
                    if y[j] == nil then
                        y[j] = nowY - speed
                    else
                        if nowY <= y[j] then
                            y[j] = y[j] - height
                        else
                            y[j] = y[j] + height
                        end
                    end
                    bgSp:setPositionY(y[j])
                end
            end
        end
    end
end