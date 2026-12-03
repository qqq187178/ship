-- 福利折扣
acJlbyTab1=commonDialog:new()

function acJlbyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acJlbyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJlbyTab1:refreshTop()
    if self.topBkg then
        self.topBkg:removeFromParentAndCleanup(true)
        self.topBkg = nil
    end

    local acVo = acJlbyVoApi:getAcVo()
    local acCfg = acVo.acCfg

    local sy = G_VisibleSizeHeight- 80
    local taskNeed = acCfg.recharge
    local taskSchedule = acVo.gb-acVo.rt*taskNeed
    local canDrawNum = math.floor(taskSchedule/taskNeed)

    self.topBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_SH-220), "ac_jlby_banner.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local topBkg = self.topBkg
    G_addWrapLb(topBkg, ccp(45, G_getH(topBkg)*0.5), getlocal("activity_jlby_gb", {taskSchedule,taskNeed}), 18, 235, {anchorCcp=ccp(0, 0.5),lbType="left"})

    local rd = FormatItem(acCfg.reward, true, true) or {}
    local itemW1 = 70
    local posXTb = G_getIconSequencePosx(1,80,280,#rd)
    for k,v in pairs(rd) do
        local showFangDaJing, touchPriority = G_checkItemIsShowFdj(v)
        G_addItem(topBkg, self.layerNum, ccp(posXTb[k],30), itemW1, v, {showFdj=showFangDaJing, touchNum=touchPriority, anchorCcp=ccp(0,0),touchNum=2,isShowNum=true})
    end

    local function goBuyFun()
        local layerNum = self.layerNum
        self:close()
        G_goToDialog("gb", layerNum, true)
    end

    local function drawFun()
        local function getTechDataCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.jlby then
                    acJlbyVoApi:updateData(sData.data.jlby)
                    FormatItem2(sData.data.reward, true, true)
                    self:updateUI()
                end
            end
        end
        socketHelper:jlby_reward(canDrawNum, getTechDataCallback)
    end
    if canDrawNum>0 then
        G_addBtn(topBkg, self.layerNum, ccp(545, G_getH(topBkg)*0.5), getlocal("ac_allianceshare_lab4", {canDrawNum}), "newUI_btn6.png", "newUI_btn6.png", drawFun, {anchorCcp=ccp(0.5, 0.5), childNum=10})
    else
        G_addBtn(topBkg, self.layerNum, ccp(545, G_getH(topBkg)*0.5), getlocal("recharge"), "newUI_btn4.png", "newUI_btn4.png", goBuyFun, {anchorCcp=ccp(0.5, 0.5), childNum=10})
    end
end

function acJlbyTab1:initTableView()
    local acVo = acJlbyVoApi:getAcVo()
    local acCfg = acVo.acCfg
    self.bkgJpg = G_addSp_noPlist(self.bgLayer, "public/ac_jlby_bkg.jpg", ccp(G_SW*0.5, G_is5x(G_SH-200, G_SH-80)), {anchorCcp=ccp(0.5, 1), childNum=0})
    self.fdjSp = G_addSp(self.bkgJpg, ccp(470, G_getH(self.bkgJpg)-695), "ac_jlby_fdj.png", {anchorCcp=ccp(0, 0), childNum=1})

    -- 抽奖记录
    local function showLog()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallFunc(recordSData)
            local record={}
            for k,v in pairs(recordSData) do
                local reward = v[3]
                local drawNum = v[2] -- 抽奖次数

                local color = {G_ColorWhite}
                local titleStr = getlocal("ac_jlby_btn_lb", {drawNum})
                table.insert(record,{award=reward,desc=titleStr,time=v[1],colorTb=color})
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog_jlby("TankInforPanel.png",CCSizeMake(540, 758),CCRect(130, 50, 1, 1),getlocal("ac_lpbx_record_title"),record,false,self.layerNum+1,confirmHandler,true,20)
        end

        local function getTechDataCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.report then
                    getCallFunc(sData.data.report)
                end
            end
        end
        socketHelper:jlby_log(getTechDataCallback)
    end
    local sy = G_VisibleSizeHeight- 80 - 312
    local btnLog = G_addBtn(self.bgLayer, self.layerNum, ccp(10, sy), "", "adj_icon_record.png", "adj_icon_record.png", showLog, {anchorCcp=ccp(0, 0.5), childNum=2, touchNum=4})

    -- 奖励预览
    local function showPreview()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local rCfg = {}
        for k,v in pairs(FormatItem(acCfg.p1, true, true)) do
            table.insert(rCfg, v)
        end
        -- for k,v in pairs(FormatItem(acCfg.p2)) do
        --     table.insert(rCfg, v)
        -- end
        local ptb = {}
        ptb.okBtnStr = getlocal("confirm")
        ptb.okFunc = function () end
        ptb.showProNum = true
        ptb.noFormat = true

        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), "", rCfg, getlocal("ac_jjhd_award"), 4, ptb)
    end
    G_addSp(self.bgLayer, ccp(G_SW-10, sy), "adj_icon_rewardPreview.png", {anchorCcp=ccp(1, 0.5), childNum=4, touchNum=4, layerNum=self.layerNum+1, callFun=showPreview})

    self:refreshTop()
    self:refreshBtn()
end

-- 抽奖按钮
function acJlbyTab1:refreshBtn()
    local acVo = acJlbyVoApi:getAcVo()
    local acCfg = acVo.acCfg

    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_is5x(100, 35)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 140), {anchorCcp=ccp(0.5, 0), opacity=0, childNum=3})
    self.bottomBg = bottomBg
    local costProp = FormatItem(acCfg.prop)[1]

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

        if acJlbyVoApi:isFree()==true and tag==10 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ainlt_lb11"),30)
            return
        end

        local needNum = tag
        local function drawFunc(costGems)
            local function getTechDataCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data and sData.data.jlby then
                        acJlbyVoApi:updateData(sData.data.jlby)
                        playerVoApi:setGems(playerVoApi:getGems()-(costGems or 0))
                        self:playEff(sData.data.reward, tag)

                        G_dadian2("ac_jlby_lottery_"..tag, 1)
                    end
                end
            end
            socketHelper:jlby_lottery(tag, getTechDataCallback)
        end

        if (tag==1 and acJlbyVoApi:isFree()==false and acVo.a9<1) or (tag==10 and acVo.a9 < 10) then -- 道具数量不够
            local needGems = (tonumber(tag)-acVo.a9)*acCfg.dim
            local function okHandler()
                drawFunc(needGems)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("ac_jlby_cost_enough",{needGems}),nil,self.layerNum+1)
            do return end
        end
        drawFunc()
    end

    local btnY = 0
    -- 单次抽奖按钮
    local onceBtnStr = getlocal("ac_jlby_btn_lb", {1})
    local btnOnce, onceMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 - 125, btnY), onceBtnStr, "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=1, ftag=11})

    if acJlbyVoApi:isFree() then
        G_addLb(self.bottomBg, ccp(G_SW/2 - 125, btnY+65), getlocal("daily_lotto_tip_2"), 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorEquipGreen})
    else
        G_addItem(self.bottomBg, self.layerNum, ccp(G_SW/2 - 125, btnY+65), 35, costProp, {anchorCcp=ccp(1,0.5),touchNum=2,isNoBg=true})
        local lb = G_addLb(self.bottomBg, ccp(G_SW/2 - 125, btnY+65), acVo.a9.."/1", 20, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=acVo.a9<1 and G_ColorRed})
    end

    -- 多次抽奖按钮
    local btnMult, mulMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 + 125, btnY), getlocal("ac_jlby_btn_lb", {10}), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=10, ftag=11})

    G_addItem(self.bottomBg, self.layerNum, ccp(G_SW/2 + 125-10, btnY+65), 35, costProp, {anchorCcp=ccp(1,0.5),touchNum=2,isNoBg=true})
    local lb = G_addLb(self.bottomBg, ccp(G_SW/2 + 125-10, btnY+65), acVo.a9.."/10", 20, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=acVo.a9<10 and G_ColorRed})
end

function acJlbyTab1:showTenPanel(rdTb)
    local jtb = FormatItem({jlby=rdTb.jlby})
    rdTb.jlby = nil
    rdTb = FormatItem(rdTb)
    if self.tenBkg then
        self.tenBkg:removeFromParentAndCleanup(true)
        self.tenBkg = nil
    end
    self.tenBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=30, layerNum=self.layerNum, touchNum=10, callFun=function()
            if self.tenBkg then
                self.tenBkg:removeFromParentAndCleanup(true)
                self.tenBkg = nil
            end
        end})
    local iw = 100
    local sx = G_SW*0.5 - ((#rdTb-1)%5)*(iw+20)*0.5
    local sy = G_SH*0.5+200
    G_addSp(self.tenBkg, ccp(G_SW*0.5,sy+90), "ac_jlby_bkg4.png", {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addLb(self.tenBkg, ccp(G_SW*0.5, sy), getlocal("ac_jlby_tips1"), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5)})
    sy = sy - iw - 35
    for i=1,2 do
        for j=1,5 do
            local idx = (i-1)*5 + j
            local sx = sx + (j-1)*(iw+20)
            local sy = sy - (i-1)*(iw+20)
            if rdTb[idx] then
                G_addItem(self.tenBkg, self.layerNum, ccp(sx, sy), iw, rdTb[idx], {anchorCcp=ccp(0.5,0),touchNum=2,isShowNum=true})
            end
        end
    end
    sy = sy - (#rdTb>5 and 200 or 100)

    G_addSp(self.tenBkg, ccp(G_SW*0.5,sy+90), "ac_jlby_bkg4.png", {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addLb(self.tenBkg, ccp(G_SW*0.5, sy), getlocal("ac_jlby_tips2"), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5)})
    sy = sy - 80
    local iw = 50
    local sx = G_SW*0.5 - (#jtb-1)*(iw+20)*0.5 - iw*0.5
    for k,v in pairs(jtb) do
        local ex = sx + (k-1)*(iw+20)
        G_addItem(self.tenBkg, self.layerNum, ccp(ex, sy), iw, v, {anchorCcp=ccp(0,0),touchNum=2,isShowNum=false, isNoBg=true})
        local lb=GetTTFLabel("x"..FormatNumber(v.num),20)
        lb:setAnchorPoint(ccp(0.5, 1))
        lb:setPosition(ex+iw*0.5,sy-5)
        self.tenBkg:addChild(lb)
    end
end

function acJlbyTab1:playEff(rewardTb, tag)
    local allPosTb = {ccp(598, 629), ccp(579, 326), ccp(472, 580), ccp(423, 710), ccp(298, 658), ccp(312, 480), ccp(260, 398), ccp(173, 490), ccp(113, 633), ccp(95, 334)}
    local function overFun()
        if self.bkgJpg then
            self.bkgJpg:stopAllActions()
        end
        if self.fdjSp then
            self.fdjSp:stopAllActions()
        end
        self:removeForbidLayer()
        if tag==1 then
            FormatItem2(rewardTb, true, true)
        else
            self:showTenPanel(rewardTb)
        end
        self:updateUI()
        self.fdjSp:setOpacity(0)
    end
    self:addForbidLayer(overFun)
    local bh = G_getH(self.bkgJpg)
    self.fdjSp:setPosition(ccp(470, bh-695))
    self.fdjSp:setOpacity(255)

    local onePos = allPosTb[math.random(1,10)]
    local function actionEndHandler()
        if tag==1 then
            G_addOneEff(self.bkgJpg, ccp(onePos.x, onePos.y+120), 8, "ac_jlby_eff_sx", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.08, isOne=true, callBack=overFun, childNum=5})
        else
            for k,v in pairs(allPosTb) do
            G_addOneEff(self.bkgJpg, ccp(v.x, v.y+120), 8, "ac_jlby_eff_sx", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.08, childNum=5, isOne=true, childNum=5, callBack=k==#allPosTb and overFun})
        end

        end
        E_fadeOut(self.fdjSp, 0.5)
    end
    local move1 = CCMoveTo:create(0.3, ccp(580, bh-805))
    local move2 = CCMoveTo:create(0.3, ccp(600, bh-780))
    local move3 = CCMoveTo:create(0.3, ccp(150, bh-665))
    local move4 = CCMoveTo:create(0.3, ccp(600, bh-775))
    local move5 = CCMoveTo:create(0.3, ccp(70, bh-705))
    local move6 = CCMoveTo:create(0.3, ccp(430, bh-435))
    local move7 = CCMoveTo:create(0.3, ccp(onePos.x-32, onePos.y+65))
    local actionEndFunc = CCCallFunc:create(actionEndHandler)
    local actionArr = CCArray:create()
    actionArr:addObject(move1)
    actionArr:addObject(move2)
    actionArr:addObject(move3)
    actionArr:addObject(move4)
    actionArr:addObject(move5)
    actionArr:addObject(move6)
    actionArr:addObject(move7)
    actionArr:addObject(actionEndFunc)
    local seq = CCSequence:create(actionArr)
    self.fdjSp:runAction(seq)
end

function acJlbyTab1:addForbidLayer(touchCallBack)
    local function touch()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer == nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acJlbyTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer = nil
    end
end

function acJlbyTab1:tick() 
end

function acJlbyTab1:updateUI()
    self:refreshTop()
    self:refreshBtn()
end

function acJlbyTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

