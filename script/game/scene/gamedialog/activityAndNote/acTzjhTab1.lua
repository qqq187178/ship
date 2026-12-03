acTzjhTab1=commonDialog:new()

function acTzjhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end


function acTzjhTab1:dispose()
    G_rj("public/acTzjh/acTzjh_bkg1.jpg")

    if self ~= nil and self.ZGNode ~= nil then
        self.ZGNode:stopAllActions()
		self.ZGNode:removeFromParentAndCleanup(true)
		self.ZGNode = nil
	end

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

function acTzjhTab1:init(layerNum,parent)
    self.doTick = false
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acTzjhTab1:initTableView()
    -- 背景
    G_addSp_noPlist(self.bgLayer,"public/acTzjh/acTzjh_bkg1.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1), childNum=0})

    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1,timeStr2 = acTzjhVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel1)/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 0),childNum=12})
    timeLabel1:setPositionX(G_SW/2 - G_getW(timeLabel11)/2)
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("ac_jtzg_lab4")..":", fontSize, {anchorCcp=ccp(0.5, 1),childNum=12,fColor=ccc3(243, 209, 92)})
    local timeLabel22 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel2)/2, sy), timeStr2, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    timeLabel2:setPositionX(G_SW/2 - G_getW(timeLabel22)/2)
    -- i
    local cfg = acTzjhVoApi:getAcCfg()

    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local moneyNum = cfg.chargeNumCN
    if G_checkPlatIsUs()==true then
        moneyNum = cfg.chargeNumNA
    elseif G_isZhCN() == false then
        moneyNum = cfg.chargeNumGEM
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 9, "ac_tzjh_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={{cfg.queTime/3600}, nil, nil, nil, {moneyNum, cfg.queTime1/3600, mType}}, childNum=12, labelCanScroll=true})

    -- 奖励预览、奖励记录
    local btnY = G_SH-270
    local function btnTouch(tag, obj)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 预览
            acTzjhVoApi:showRewardSD(self.layerNum+1)
        elseif tag == 2 then -- 记录
            local function callback(log)
                -- local log = {
                --     {2, {u={{gems=10,index=1}}}, 1814294751},
                --     {1, {u={{gems=10,index=1}}}, 1814294751},
                --     {3, {u={{gems=10,index=1}}}, 1814294751},
                -- }
                acTzjhVoApi:showLogSD(log, self.layerNum+1)
            end
            acTzjhVoApi:requestLog(callback)
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(42,btnY),nil,"adj_icon_rewardPreview.png","adj_icon_rewardPreview.png",btnTouch,{anchorCcp=ccp(0.5,0.5),touchNum=3,tag=1})
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-42,btnY),nil,"adj_icon_record.png","adj_icon_record.png",btnTouch,{anchorCcp=ccp(0.5,0.5),touchNum=3,tag=2})

    self:showOther()
end

function acTzjhTab1:showOther()
    self.doTick = false
    if self ~= nil and self.uiContainer ~= nil then
        self.uiContainer:stopAllActions()
		self.uiContainer:removeFromParentAndCleanup(true)
		self.uiContainer = nil
	end

	self.uiContainer = G_addSp(self.bgLayer, ccp(G_SW/2, 0), "acTzjh_botBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=3, noTouch=true})

    local bgW, bgH = G_getW(self.uiContainer), G_getH(self.uiContainer)
    local vo = acTzjhVoApi:getAcVo()
    local cfg = acTzjhVoApi:getAcCfg()

    -- 加速道具
    local prop = FormatItem(cfg.suProp)[1]
    local itemNum = vo[prop.key] or 0
    local itemNumSp = G_addSp(self.uiContainer, ccp(G_SW-100, 470), "acTzjh_itemNumBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addSp(itemNumSp, ccp(0,G_getH(itemNumSp)/2), prop.pic, {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1, scale=0.5})
    G_addLb(itemNumSp, ccp(G_getW(itemNumSp)/2,G_getH(itemNumSp)/2), itemNum, 20, {anchorCcp=ccp(0.5,0.5)})
    local function touchAddSp()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callBackFunc()
            self:updateUI()
        end

        acTzjhVoApi:showDailyTaskSD(self.layerNum+1, callBackFunc)
    end
    local btnAdd = G_addSp(itemNumSp, ccp(G_getW(itemNumSp),G_getH(itemNumSp)/2), "newUI_plusBtn.png", {anchorCcp=ccp(1,0.5), childNum=1, scale=1, callFun=touchAddSp,layerNum=self.layerNum, touchNum=3})
    -- 红点
    self.rp = G_addSp(btnAdd, ccp(G_getW(btnAdd), G_getH(btnAdd)), "newNumBg.png",{scale=1, noTouch=true, anchorCcp=ccp(0.5, 0.5)})
    self.rp:setVisible(false)
    -- 当前投资类型
    local pType = acTzjhVoApi:checkSuperPlanUnlock() == true and 2 or 1
    local bg_type=G_addSp(self.uiContainer, ccp(bgW/2 ,bgH + 5), "ac_tzjh_typeBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1, noTouch=true})
    local lbType = G_addLb(bg_type, ccp(G_getW(bg_type)/2, 21), getlocal("ac_tzjh_type", {getlocal("ac_tzjh_plan"..pType)}), 20, {anchorCcp=ccp(0.5,0.5)})

    -- i
    local function showInfo()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:showInfo()
    end
    G_addBtn(bg_type,self.layerNum,ccp(G_getPx(lbType)+G_getW(lbType)/2+10, 21),nil,"ac_tzjh_info.png","ac_tzjh_info.png",showInfo,{anchorCcp=ccp(0,0.5),touchNum=3})

    -- 栏位
    local bgPosX,bgPosY,boxY = 120,250,263
    self.slotTb = {}
    local totalData = vo.qdata or {}
    for i = 1, 3, 1 do
        self.slotTb[i] = {}
        self.slotTb[i].bg = G_addSp(self.uiContainer, ccp(bgPosX,bgPosY), "ac_tzjh_itemBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
        self.slotTb[i].boxSp = G_addSp(self.uiContainer, ccp(bgPosX, boxY - 10), "acTzjh_box1_b1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, scale=1})
        self.slotTb[i].rewardEff = G_addOneEff(self.uiContainer, ccp(bgPosX,bgPosY),10,"ac_sykt_canReward",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
        self.slotTb[i].timeBg = G_addSp(self.uiContainer, ccp(bgPosX-6, boxY), "ac_tzjh_timeBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, scale=1})
        self.slotTb[i].timeLb = G_addLb(self.slotTb[i].timeBg, ccp(G_getW(self.slotTb[i].timeBg)/2+15,G_getH(self.slotTb[i].timeBg)/2), "00:00:00", 20, {anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.slotTb[i].timeLb, ccp(-7,11.5), "acTzjh_time.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1, scale=1})
        -- self.slotTb[i].timeEff = G_addOneEff(self.uiContainer,ccp(bgPosX+10,bgPosY+33),10,"ac_sykt_training",{childNum=2,anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
        -- self.slotTb[i].timeEff:setRotation(-23)
        self.slotTb[i].btnSp = G_addSp(self.uiContainer, ccp(bgPosX,bgPosY-100), "acTzjh_btn3.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=9, scale=1})
        self.slotTb[i].btnLb = G_addLb(self.slotTb[i].btnSp, ccp(G_getW(self.slotTb[i].btnSp)/2,G_getH(self.slotTb[i].btnSp)/2), getlocal("daily_scene_get"), G_getLS(18,16), {anchorCcp=ccp(0.5,0.5)})

        local function touchSlotSp()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local slotData = totalData[i] or {}
            if slotData.s ~= 1 then -- 未解锁
                if acTzjhVoApi:isRewardTime(true) then
                    do return end
                end
                --未解锁状态 i=4时直购 其他情况钻石购买
                if i == 2 or i == 3 then
                    local costGem = cfg.gemQue[i-1]
                    local function buyFunc()
                        local function requestCallBack()
                            if self.parent and self.parent.update then
                                self.parent:update()
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb5"),28)
                            end
                        end
                        acTzjhVoApi:unlockSlotGem(requestCallBack,i,costGem)
                    end

                    local markKey = "acTzjh_unlcokQueue_"..i
                    -- if G_checkNeedPrompt(markKey)==true then
                        local tipStr = getlocal("ac_tzjh_unlockTips", {costGem})
                        -- G_checkGem(costGem,tipStr,self.layerNum+1, buyFunc)
                        local function callfunc()
                            buyFunc()
                        end
                        local item={u={gems = costGem}}
                        item=FormatItem(item)[1]
                        acTzjhVoApi:showUsePropSD(self.layerNum+1,item,callfunc,tipStr,markKey)
                    -- else
                    --     buyFunc()
                    -- end
                end                
            else
                if not slotData.t then
                    if acTzjhVoApi:isRewardTime(true) then
                        do return end
                    end
                    --派遣
                    local function requestCallBack()
                        if self.parent and self.parent.update then
                            self.parent:update()
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        end
                    end
                    acTzjhVoApi:send(requestCallBack,i)
                else
                    if base.serverTime < tonumber(slotData.t) then
                        local function accFunc()
                            --加速
                            local function requestCallBack()
                                if self.parent and self.parent.update then
                                    self.parent:update()
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb7"),28)
                                end
                            end
                            acTzjhVoApi:accelerate(requestCallBack,i)
                        end

                        local needNum = math.ceil((tonumber(slotData.t) - base.serverTime)/cfg.suTime)
                        local ownNum = vo[prop.key] or 0
                        if ownNum < needNum then
                            G_showTipsDialog(getlocal("notenoughprop"))
                        else
                            local params = {}
                            params.content = getlocal("ac_tzjh_speedOne",{needNum, prop.name})
                            params.name = "ac_tzjh1"
                            if G_checkNeedPrompt(params.name)==true then
                                local function confirmFunc()
                                    accFunc()
                                end
                                G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
                            else
                                accFunc()
                            end
                        end
                    else
                        --领取
                        local function requestCallBack()
                            if self.parent and self.parent.update then
                                self.parent:update()
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb8"),28)
                            end
                        end
                        acTzjhVoApi:takeReward(requestCallBack,i)
                    end
                end
            end
        end
        self.slotTb[i].maskSp = G_addScale9Sp(self.slotTb[i].bg, getCenterPoint(self.slotTb[i].bg), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.slotTb[i].bg), G_getH(self.slotTb[i].bg)), {anchorCcp=ccp(0.5,0.5), childNum=8, callFun=touchSlotSp,layerNum=self.layerNum, touchNum=3})
        G_addSp(self.slotTb[i].maskSp, ccp(G_getW(self.slotTb[i].maskSp)/2,G_getH(self.slotTb[i].maskSp)/2+20), "acMmmy_lock.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

        bgPosX = bgPosX + 200
    end

    local btnStr = getlocal("ac_tzjh_btnStartAll") -- 一键开始
    local freeQueueNum = 0
    local finishNum = 0
    local needPNum = 0
    local queueNum = 0

    if vo.qdata and next(vo.qdata) then
        for k, v in pairs(vo.qdata) do
            if v.s == 1 then
                if not v.t then
                    freeQueueNum = freeQueueNum + 1
                elseif tonumber(v.t) then
                    if base.serverTime < tonumber(v.t) then
                        local n = math.ceil((tonumber(v.t) - base.serverTime)/cfg.suTime)
                        needPNum = needPNum + n
                    else
                        finishNum = finishNum + 1
                    end
                end
                queueNum = queueNum + 1
            end
        end
    end
    if freeQueueNum <= 0 then -- 没空闲队列
        if finishNum >= queueNum then -- 都完成了
            btnStr = getlocal("ac_tzjh_btnGetAll") -- 一键领取
        else
            btnStr = getlocal("ac_tzjh_btnSpeedAll") -- 一键加速
        end
    else
        needPNum = 0
    end

    local function accAll()
        local vo = acTzjhVoApi:getAcVo()
        local needNum = 0
        if vo.qdata and next(vo.qdata) then
            for k, v in pairs(vo.qdata) do
                if v.t and tonumber(v.t) and base.serverTime < tonumber(v.t) then
                    needNum = needNum + math.ceil((tonumber(v.t) - base.serverTime)/cfg.suTime)
                end
            end
        end
        if needNum == 0 or itemNum < needNum then
            do
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb10"),28)
                return
            end
        end

        local function requestCallBack()
            if self.parent and self.parent.update then
                self.parent:update()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb7"),28)
            end
        end
        acTzjhVoApi:accelerate(requestCallBack)
    end

    local function sendAll()
        if acTzjhVoApi:isRewardTime(true) then
            do return end
        end
        local sendNum = 0
        if vo.qdata and next(vo.qdata) then
            for k, v in pairs(vo.qdata) do
                if v.s == 1 and not v.t then
                    sendNum = sendNum + 1
                end
            end
        end
        if sendNum == 0 then
            -- 一键加速提示
            if finishNum < queueNum then
                local params = {}
                params.content = getlocal("ac_tzjh_speedAll",{needPNum, prop.name})
                params.name = "ac_tzjh2"
                if G_checkNeedPrompt(params.name)==true then
                    local function confirmFunc()
                        accAll()
                    end
                    G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
                else
                    accAll()
                end
            elseif freeQueueNum <= 0 and finishNum >= queueNum then -- 一键领取
                local function callBack()
                    if self.parent and self.parent.update then
                        self.parent:update()
                    end
                end
                acTzjhVoApi:takeReward(callBack)
            end
            do return end
        end
        local function requestCallBack()
            if self.parent and self.parent.update then
                self.parent:update()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            end
        end
        if acTzjhVoApi:isRewardTime(true) then
            do return end
        end
        acTzjhVoApi:send(requestCallBack)
    end
    local funcBtn, menu, lb = G_addBtn(self.uiContainer,self.layerNum,ccp(190,70),btnStr,"newUI_btn4.png","newUI_btn4.png",sendAll,{anchorCcp=ccp(0.5,0.5),touchNum=3})
    
    self.needSp1 = G_addSp(self.uiContainer, ccp(185,115), FormatItem(cfg.suProp)[1].pic, {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1, scale=0.5})
    local needNumLb = G_addLb(self.uiContainer, ccp(190,115), needPNum, 20, {anchorCcp=ccp(0,0.5)})
    if needPNum > 0 and itemNum < needPNum then
        needNumLb:setColor(G_ColorRed)
        funcBtn:setEnabled(false)
    end
    self.needNumLb = needNumLb
    self.funcBtn = funcBtn
    self.btnLb = lb
    self.needSp1:setVisible(needPNum > 0 and true or false)
    self.needNumLb:setVisible(needPNum > 0 and true or false)
    -- 一键投资
    local function finishAll()
        local function callBack()
            if self.parent and self.parent.update then
                self.parent:update()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            end
        end
        acTzjhVoApi:doauto(callBack)
    end
    local function checkFinishAll()
        if acTzjhVoApi:isRewardTime(true) then
            do return end
        end
        local autoNeed1, inputTime = self:getAutoCost()
        local params = {}
        params.content = getlocal("ac_tzjh_finishAll",{autoNeed1, prop.name, inputTime})
        params.name = "ac_tzjh3"
        if G_checkNeedPrompt(params.name)==true then
            local function confirmFunc()
                finishAll()
            end
            G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
        else
            finishAll()
        end
    end
    local autoNeed = self:getAutoCost()
    local immeBtn = G_addBtn(self.uiContainer,self.layerNum,ccp(G_SW-190,70),getlocal("ac_tzjh_btnInputAll"),"newUI_btn5.png","newUI_btn5.png",checkFinishAll,{anchorCcp=ccp(0.5,0.5),touchNum=3})
    self.needSp2 = G_addSp(self.uiContainer, ccp(G_SW-185,115), FormatItem(cfg.suProp)[1].pic, {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1, scale=0.5})
    local needNumLb2 = G_addLb(self.uiContainer, ccp(G_SW-180,115), autoNeed, 20, {anchorCcp=ccp(0,0.5)})
    if autoNeed > 0 and itemNum < autoNeed then
        needNumLb2:setColor(G_ColorRed)
        immeBtn:setEnabled(false)
    end
    self.needNumLb2 = needNumLb2
    self.immeBtn = immeBtn
    self.needSp2:setVisible(autoNeed > 0 and true or false)
    self.needNumLb2:setVisible(autoNeed > 0 and true or false)

    self.doTick = true
    self:tick()
end

function acTzjhTab1:refreshRedPoint()
    local hasR = acTzjhVoApi:hasDailyTaskR()
    if self.rp and G_isNull(self.rp) == false then
        local rp = tolua.cast(self.rp, "CCSprite")
        rp:setVisible(hasR)
    end
end

-- 一键投资需要消耗的加速道具数量
function acTzjhTab1:getAutoCost()
    local costNum = 0
    local cfg = acTzjhVoApi:getAcCfg()
    local vo = acTzjhVoApi:getAcVo()
    local prop = FormatItem(cfg.suProp, nil, true)[1]
    local itemNum = vo[prop.key] or 0
    local finishTime = 0
    if vo.qdata then
        local needTime = acTzjhVoApi:checkSuperPlanUnlock() == true and cfg.queTime1 or cfg.queTime
        local sCost = math.ceil(needTime/cfg.suTime)

        for k, v in pairs(vo.qdata) do
            if v.s == 1 then
                if v.t and base.serverTime < v.t then
                    local needNum = math.ceil((v.t - base.serverTime) / cfg.suTime)
                    costNum = costNum + needNum
                    finishTime = finishTime + 1
                elseif v.t == nil then
                    costNum = costNum + sCost
                    finishTime = finishTime + 1
                end
            end
        end

        if itemNum - costNum > sCost then
            local loopNum = math.min(math.floor((itemNum - costNum) / sCost), 10000)
            costNum = costNum + sCost * loopNum
            finishTime = finishTime + loopNum
        end
    end

    return costNum, finishTime
end

function acTzjhTab1:refreshCD()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        local vo = acTzjhVoApi:getAcVo()
        local cfg = acTzjhVoApi:getAcCfg()
        local totalData = vo.qdata or {}

        for i = 1, 3, 1 do
            local slotData = totalData[i] or {}
            if slotData.s ~= 1 then
                --未解锁状态 背景图片根据栏位显示s1或s2 隐藏宝箱图片 显示锁 隐藏倒计时
                self.slotTb[i].bg:setVisible(true)
                self.slotTb[i].boxSp:setVisible(false)
                self.slotTb[i].rewardEff:setVisible(false)
                self.slotTb[i].maskSp:setVisible(true)
                self.slotTb[i].timeBg:setVisible(false)
                -- self.slotTb[i].timeEff:setVisible(false)

                self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acTzjh_btn3.png"))
                self.slotTb[i].btnLb:setString(getlocal("ac_tzjh_unlock"))
            else
                if not slotData.t then
                    --已解锁未派遣 背景图片显示s1 隐藏宝箱图片 隐藏锁 倒计时显示预计时间
                    self.slotTb[i].bg:setVisible(true)
                    self.slotTb[i].boxSp:setVisible(false)
                    self.slotTb[i].rewardEff:setVisible(false)
                    self.slotTb[i].maskSp:setVisible(false)
                    self.slotTb[i].timeBg:setVisible(false)
                    -- self.slotTb[i].timeEff:setVisible(false)
                    -- self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slots1.png"))
                    self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acTzjh_btn6.png"))
                    self.slotTb[i].btnLb:setString(getlocal("ac_tzjh_invest"))
                    self.slotTb[i].timeLb:setString(G_getTimeStr(cfg.queTime))
                else
                    if base.serverTime < tonumber(slotData.t) then
                        --已解锁已派遣未完成 背景图片显示s1 隐藏宝箱图片 隐藏锁 显示倒计时
                        self.slotTb[i].bg:setVisible(true)
                        self.slotTb[i].boxSp:setVisible(false)
                        self.slotTb[i].rewardEff:setVisible(false)
                        self.slotTb[i].maskSp:setVisible(false)
                        self.slotTb[i].timeBg:setVisible(true)
                        -- self.slotTb[i].timeEff:setVisible(true)
                        -- self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slots1.png"))
                        self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acTzjh_btn3.png"))
                        self.slotTb[i].btnLb:setString(getlocal("accelerateBuild"))
                        self.slotTb[i].timeLb:setString(G_getTimeStr(math.max(0,(tonumber(slotData.t) - base.serverTime))))
                    else
                        --已完成未领取 背景图片显示b1 根据结果品质显示宝箱图片 隐藏锁 隐藏倒计时
                        self.slotTb[i].bg:setVisible(true)
                        self.slotTb[i].boxSp:setVisible(true)
                        self.slotTb[i].rewardEff:setVisible(true)
                        self.slotTb[i].maskSp:setVisible(false)
                        self.slotTb[i].timeBg:setVisible(false)
                        -- self.slotTb[i].timeEff:setVisible(false)
                        -- self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slotb1.png"))
                        self.slotTb[i].boxSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acTzjh_box1_"..(FormatItem(slotData.cr)[1].key)..".png"))
                        self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acTzjh_btn4.png"))
                        self.slotTb[i].btnLb:setString(getlocal("daily_scene_get"))
                    end
                end
            end
        end
        local prop = FormatItem(cfg.suProp)[1]
        local itemNum = vo[prop.key] or 0
        local needNum = 0
        local needAllNum = self:getAutoCost()
        local finishNum = 0
        local freeQueueNum = 0
        local queueNum = 0
        local btnStr = getlocal("ac_tzjh_btnStartAll") -- 一键开始

        if vo.qdata and next(vo.qdata) then
            for k, v in pairs(vo.qdata) do
                if v.s == 1 then
                    if v.t then
                        if base.serverTime < tonumber(v.t) then
                            local n = math.ceil((tonumber(v.t) - base.serverTime)/cfg.suTime)
                            needNum = needNum + n
                        else
                            finishNum = finishNum + 1
                        end
                    else
                        freeQueueNum = freeQueueNum + 1
                    end
                    queueNum = queueNum + 1
                end
            end
        end
        if freeQueueNum > 0 then
            needNum = 0
        end
        if needNum > 0 and itemNum < needNum then
            self.needNumLb:setColor(G_ColorRed)
            self.funcBtn:setEnabled(false)
        end
        if needAllNum > 0 and itemNum < needAllNum then
            self.needNumLb2:setColor(G_ColorRed)
            self.immeBtn:setEnabled(false)
        end
        self.needNumLb:setString(needNum)
        self.needNumLb2:setString(needAllNum)

        self.needSp1:setVisible(needNum > 0 and true or false)
        self.needNumLb:setVisible(needNum > 0 and true or false)
        self.needSp2:setVisible(needAllNum > 0 and true or false)
        self.needNumLb2:setVisible(needAllNum > 0 and true or false)
        
        if freeQueueNum <= 0 then -- 没空闲队列
            if finishNum >= queueNum then -- 都完成了
                btnStr = getlocal("ac_tzjh_btnGetAll") -- 一键领取
            else
                btnStr = getlocal("ac_tzjh_btnSpeedAll") -- 一键加速
            end
        end
        self.btnLb:setString(btnStr)
    end
end

function acTzjhTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        local vo = acTzjhVoApi:getAcVo()
        local cfg = acTzjhVoApi:getAcCfg()
        self:showOther()
    end
end

function acTzjhTab1:tick()
    if self.doTick == true then
        self:refreshCD()
        self:refreshRedPoint()
    end
end

function acTzjhTab1:showInfo()
    if self ~= nil and self.infoNode ~= nil then
        self.infoNode:stopAllActions()
		self.infoNode:removeFromParentAndCleanup(true)
		self.infoNode = nil
	end
    local cfg = acTzjhVoApi:getAcCfg()
    local newLayerNum = self.layerNum + 2

	self.infoNode = CCNode:create()
	self.infoNode:setPosition(0,0)
	sceneGame:addChild(self.infoNode,newLayerNum)

    local function close()
        if self ~= nil and self.infoNode ~= nil then
            self.infoNode:stopAllActions()
            self.infoNode:removeFromParentAndCleanup(true)
            self.infoNode = nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(100)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.infoNode:addChild(touchDialogBg,1)

    local function touchFunc()
        
    end
    local num, mType = acTzjhVoApi:getTotalChargeNum()
    local infoBg = G_addSp(self.infoNode, ccp(G_SW-10, 435), "acTzjh_infoBg.png", {anchorCcp=ccp(1, 0), childNum=3, callFun=touchFunc,layerNum=newLayerNum, touchNum=3})
    G_addWrapLb(infoBg, ccp(G_getW(infoBg)/2, G_getH(infoBg)-30), getlocal("ac_tzjh_curInvest", {num, mType}), G_getLS(18,16), G_getW(infoBg)-5, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local mNum = cfg.chargeNumCN
    if G_checkPlatIsUs()==true then
        mNum = cfg.chargeNumNA
    elseif G_isZhCN() == false then
        mNum = cfg.chargeNumGEM
    end
    G_addLabelView(infoBg, newLayerNum, ccp(15, 15), CCSizeMake(G_getW(infoBg)-30, 130), getlocal("ac_tzjh_investDesc", {mNum, mType}), {fontsize=G_getLS(18,16), lbType="left",fColor=ccc3(255,255,255), childNum=2})
end

function acTzjhTab1:showZG()
    if self ~= nil and self.ZGNode ~= nil then
        self.ZGNode:stopAllActions()
		self.ZGNode:removeFromParentAndCleanup(true)
		self.ZGNode = nil
	end

    local newLayerNum = self.layerNum + 2

	self.ZGNode = CCNode:create()
	self.ZGNode:setPosition(0,0)
	sceneGame:addChild(self.ZGNode,newLayerNum)

    local function close()
        if self ~= nil and self.ZGNode ~= nil then
            self.ZGNode:stopAllActions()
            self.ZGNode:removeFromParentAndCleanup(true)
            self.ZGNode = nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- touchDialogBg:setOpacity(230)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.ZGNode:addChild(touchDialogBg,1)

    local function touchFunc()
        
    end
    local zgbg = G_addSp(self.ZGNode, ccp(G_SW/2,G_SH/2), "acMmmy_zgbg.png", {anchorCcp=ccp(0.5,0.5), childNum=3, callFun=touchFunc,layerNum=newLayerNum, touchNum=3})

    G_addWrapLb(zgbg, ccp(G_getW(zgbg)/2, 175), getlocal("acMmmy_lb4"), G_getLS(20,18), 570, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

    local vo = acTzjhVoApi:getAcVo()
    local cfg = acTzjhVoApi:getAcCfg()
    if vo.qdata and vo.qdata[4] and vo.qdata[4].s == 1 then
        close()
    end
    local rewardTb = FormatItem(cfg.rcAward)
    local itemW,itemS = 70,15
    local itemPosX,itemPosY = G_getW(zgbg)/2-(#rewardTb*itemW + (#rewardTb - 1)*itemS)/2,103
    for k, v in pairs(rewardTb) do
        G_addItem(zgbg, newLayerNum, ccp(itemPosX,itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
        itemPosX = itemPosX + itemW + itemS
    end
end