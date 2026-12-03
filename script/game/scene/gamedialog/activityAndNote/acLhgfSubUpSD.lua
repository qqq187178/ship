-- 礼花工坊 小工坊升级弹板
acLhgfSubUpSD=newSmallDialog:new()

function acLhgfSubUpSD:new(upCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.upCallBack = upCallBack

    G_ap("public/newYearImages_2021/newYearImages2_2021",1)

	return nc
end


function acLhgfSubUpSD:disposeOther()
    G_rp("public/newYearImages_2021/newYearImages2_2021",1)
    G_rj("public/acLhgf/ac_lhgf_house"..self.facIdx..".jpg")

    if self.upCallBack then
        self.upCallBack()
    end
end

function acLhgfSubUpSD:initOtherParams(params)
    if params.facIdx then
        self.facIdx = params.facIdx
    end
end

function acLhgfSubUpSD:initContent()
    -- banner
    self.bannerSp = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_house"..self.facIdx..".jpg", ccp(self.dialogWidth/2, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- 线
    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, 153), "mechaCR_line.png", {anchorCcp=ccp(0.5,0.5)})
    self.showFacInfo = {
        f1={showIcon="ac_lhgf_material1.png", numColor=ccc3(255, 247, 207)},
        f2={showIcon="ac_lhgf_material2.png", numColor=ccc3(212, 229, 255)},
        f3={showIcon="ac_lhgf_material3.png", numColor=ccc3(255, 255, 255)},
        f4={showIcon="ac_lhgf_material4.png", numColor=ccc3(255, 247, 207)},
        f5={showIcon="ac_lhgf_material5.png", numColor=ccc3(223, 211, 254)},
    }

    local allfacLvCfg = acLhgfVoApi:getAcCfg("branch")[self.facIdx]
    
    self.allfacLvCfg = allfacLvCfg
    self.maxFacLv = #allfacLvCfg
    self.maxValue = self.allfacLvCfg[self.maxFacLv].num

    local curLv = acLhgfVoApi:getSubFacLv(self.facIdx) -- 当前小工坊等级
    self.curLv = curLv

    self.costProp = FormatItem(self.allfacLvCfg[curLv].cost)[1]

    self:refreshDetailFacInfo()

    -- 奖励预览按钮
    local function showPreview()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local rCfg = acLhgfVoApi:getAcCfg(self.allfacLvCfg[curLv].rpool)
        local ptb = {}
        ptb.showProNum = true
        ptb.okBtnStr = getlocal("confirm")
        ptb.okFunc = function () end
        G_showReward5(self.layerNum+1, CCSizeMake(540, 472),nil,rCfg,getlocal("ac_fhjtb_lb_scheduleRewardTitle"), 4, ptb)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-40, 78), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showPreview, {anchorCcp=ccp(0.5, 0.5), touchNum=5, scale=0.9})

    -- 生产速率展示
    self:addRateNode()
end

function acLhgfSubUpSD:addRateNode()
    if self.proRateNode then
        self.proRateNode:removeFromParentAndCleanup(true)
        self.proRateNode = nil
    end

    local subfacLv = acLhgfVoApi:getSubFacLv(self.facIdx)
    self.curLv = subfacLv

    local nodeW, nodeH = self.dialogWidth, self.dialogHeight
    self.proRateNode = CCNode:create()
    self.proRateNode:setAnchorPoint(ccp(0.5, 0.5))
    self.proRateNode:setPosition(ccp(self.dialogWidth/2, self.dialogHeight/2))
    self.proRateNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(self.proRateNode, 2)

    -- 生产速率变化
    local rateNode = CCNode:create()
    rateNode:setAnchorPoint(ccp(0.5, 0.5))
    rateNode:setPosition(ccp(nodeW/2, 195))
    local width = 0
    local moneyIcon = G_addSp(rateNode, ccp(0, 0), acLhgfVoApi:getCoinPic(), {anchorCcp=ccp(0, 0.5), childNum=1, scale=0.35})
    width = width + 40
    local curRate = acLhgfVoApi:getSubFacRate(self.facIdx, subfacLv)*60
    local curAdd = G_addLb(rateNode,ccp(width, moneyIcon:getPositionY()), getlocal("ac_lhgf_lbRate", {curRate}),20,{anchorCcp=ccp(0, 0.5), childNum=2})
    width = width + G_getW(curAdd) + 10
    if subfacLv < self.maxFacLv then
        local arrowSp = G_addSp(rateNode, ccp(width, moneyIcon:getPositionY()), "newUI_arrow2.png", {anchorCcp=ccp(0,0.5), childNum=3, scale=0.5})
        width = width + 50

        local moneyIcon2 = G_addSp(rateNode, ccp(width, moneyIcon:getPositionY()), acLhgfVoApi:getCoinPic(), {anchorCcp=ccp(0, 0.5), childNum=1, scale=0.35})
        width = width + 40

        local tatalRate, subRateTb, vipUp, mainUp = acLhgfVoApi:getTotalRate()
        local nextBaseRate = acLhgfVoApi:getSubFacBaseRate(self.facIdx, subfacLv+1)
        local nextAdd1 = G_addLb(rateNode,ccp(width, moneyIcon:getPositionY()), getlocal("ac_lhgf_lbRate", {(nextBaseRate+mainUp)*60}),20,{anchorCcp=ccp(0, 0.5), childNum=2})
        width = width + G_getW(nextAdd1) + 10
        if vipUp > 0 then
            local nextAdd2 = G_addLb(rateNode,ccp(width, moneyIcon:getPositionY()), "+ "..getlocal("ac_lhgf_lbRate", {(nextBaseRate+mainUp)*60*vipUp}),20,{anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorGreenNew})
            width = width + G_getW(nextAdd2) + 10
        end
    end

    rateNode:setContentSize(CCSizeMake(width, 1))
    self.proRateNode:addChild(rateNode)

    local curQuota = acLhgfVoApi:getSubQuotaValue(self.facIdx)
    -- 捐献按钮
    local btnY = 78
    local propNum = acLhgfVoApi:getPropNum(self.costProp.key)

    if propNum > 0 or true then
        local propNum = acLhgfVoApi:getPropNum(self.costProp.key)
        local useNum = 1 -- 单次消耗的数量
        if propNum >= 10 then
            useNum = 10
        end
        local function upgrade()
            self.param1 = curQuota
            self.param2 = subfacLv
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            -- 领奖期
            if acLhgfVoApi:isRewardTime(true) == true then
                do return end
            end

            if self.numEffLayer then
                self.numEffLayer:removeFromParentAndCleanup(true)
                self.numEffLayer = nil
            end
            self.param1 = acLhgfVoApi:getSubQuotaValue(self.facIdx)
            self.param2 = acLhgfVoApi:getSubFacLv(self.facIdx)

            self:refreshUI()    
    
            if propNum <= 0 then -- 道具数量不足
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 5, 5), getlocal("ac_gpsj_lb8", {self.costProp.name}), 28)
                do return end
            else
                local function upgradeCallback(sData)
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self:addRateNode()

                        if sData and sData.reward then
                            FormatItem2(sData.reward, true, true)
                        end
                    end

                    G_addOneEff(self.bannerSp, ccp(G_getW(self.bannerSp)/2, G_getH(self.bannerSp)/2-10), 9, "ac_lhgf_donateEff", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, startIdx = 0,scale=1, isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    if subfacLv >= self.maxFacLv then         
                    else
                        ----- 飘数字的一个动画 ----
                        local numTb = {}
                        if sData.addpoint then
                            numTb = sData.addpoint
                        end
                        self:playNumEff(numTb,sData)
                        ----- 飘数字的一个动画 ----
                    end
                end
                acLhgfVoApi:upSub(upgradeCallback, self.facIdx, useNum)
            end
        end

        local btnStr = getlocal("ac_lhgf_lbUpSub", {useNum})
        local upBtn, upMenu = G_addBtn(self.proRateNode, self.layerNum, ccp(nodeW/2, btnY), btnStr, "newUI_btn5.png", "newUI_btn5.png", upgrade, {anchorCcp=ccp(0.5, 0.5), touchNum=10, lbTag=100})
        local btnLb = tolua.cast(upBtn:getChildByTag(100),"CCLabelTTF")
        btnLb:setString(btnStr)
        self.btnLb = btnLb

        local itemNode = CCNode:create()
        itemNode:setAnchorPoint(ccp(0.5, 0.5))
        itemNode:setPosition(ccp(G_getW(upBtn)/2, 70))

        local width2 = 0
        G_addItem(itemNode, self.layerNum, ccp(width2, 0), 35, self.costProp, {anchorCcp=ccp(0,0.5),childNum=2,showFdj=true,touchNum=3, isNoBg=true})
        width2 = width2 + 40
        local ownLb = G_addLb(itemNode,ccp(width2, 0), FormatNumber(propNum),20,{anchorCcp=ccp(0, 0.5), childNum=3})
        if propNum <= 0 then
            ownLb:setColor(G_ColorRed)
        end
        width2 = width2 + G_getW(ownLb)
        -- 加号
        local function btnFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            if acLhgfVoApi:isRewardTime(true) == true then
                do return end
            end
    
            require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
            local wayTb = acLhgfVoApi:getAcCfg("getActive")
            local td = acFhjtbGetDiceSD:new()
            local function closeCallBack()
                
            end
            local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="lhgf", wayTb=wayTb, noTouch=true}}
            td:init(params)
        end
        local btnAdd = G_addBtn(itemNode, self.layerNum, ccp(ownLb:getPositionX()+G_getW(ownLb), ownLb:getPositionY()), "", "newUI_plusBtn.png", "newUI_plusBtn.png", btnFunc, {anchorCcp=ccp(0, 0.5), scale=1, touchNum=4})
        width2 = width2 + G_getW(btnAdd) + 10

        itemNode:setContentSize(CCSizeMake(width2, 1))
        upBtn:addChild(itemNode)

    -- else
    --     G_addLb(self.proRateNode,ccp(nodeW/2, btnY), getlocal("alliance_lvmax"),20,{anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(137, 137, 137)})
    end
end

function acLhgfSubUpSD:refreshDetailFacInfo()
    if self.facNode then
        self.facNode:removeFromParentAndCleanup(true)
        self.facNode = nil
    end
    local nodeW, nodeH = self.dialogWidth, self.dialogHeight
    self.facNode = CCNode:create()
    self.facNode:setAnchorPoint(ccp(0.5, 0.5))
    self.facNode:setPosition(ccp(self.dialogWidth/2, self.dialogHeight/2))
    self.facNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(self.facNode, 2)

    subfacLv = acLhgfVoApi:getSubFacLv(self.facIdx) -- 当前小工坊等级

    -- 当前指标值
    local curQuota = acLhgfVoApi:getSubQuotaValue(self.facIdx)
    local quotaBg = G_addSp(self.facNode, ccp(nodeW/2, 335), "ac_lhgf_txtBg5.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    
    local showCfg = self.showFacInfo["f"..self.facIdx]
    local iconSp = G_addSp(quotaBg, ccp(36, G_getH(quotaBg)/2), showCfg.showIcon, {anchorCcp=ccp(1,0.5), childNum=1, scale=0.55})
    self.quotaLb = G_addLb(quotaBg, ccp(G_getW(quotaBg)/2, iconSp:getPositionY()), curQuota, G_getLS(20, 18),{anchorCcp=ccp(0, 0.5), childNum=2, fColor=showCfg.numColor})

    -- 提升等级还需要的额度
    local descStr = ""
    local per
    if subfacLv >= self.maxFacLv then
        descStr = getlocal("donatePointMax")
        per = 100
    else
        local nextLv = subfacLv + 1
        local requireQuota = self.allfacLvCfg[nextLv].num
        descStr = getlocal("ac_lhgf_lbSubUpNeed", {(requireQuota-curQuota)})

        per = curQuota/requireQuota*100
    end
    self.needLeftLb = G_addWrapLb(self.facNode,ccp(nodeW/2, quotaBg:getPositionY()-48), descStr, G_getLS(20,18), nodeW-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", childNum=1, fColor=ccc3(244, 135, 57)})
    -- 进度条
    local barY = quotaBg:getPositionY()-88
    AddProgramTimer(self.facNode, ccp(nodeW/2,barY), 101, 102, " ", "ac_lhgf_proBg.png", "ac_lhgf_pro.png", 103, 1.15,nil,nil,nil, 5)
    local timerSprite = tolua.cast(self.facNode:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.facNode:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(per)
    self.proBar = timerSprite
    -- self.proStr = timerLabel

    -- local str = ""
    -- if subfacLv >= self.maxFacLv then
    --     str = getlocal("tactical_lvToMax")
    -- else
    --     str = "("..getlocal("scheduleChapter", {curQuota*60, self.allfacLvCfg[subfacLv+1].num*60})..")"
    -- end
    -- self.proStr:setString(str)
end

-- 飘字的小动画
function acLhgfSubUpSD:playNumEff(numTb,sData)
    if self.numEffLayer then
        do return end
    end
    local showNum = SizeOfTable(numTb)
    local numSpTb = {}

    local function clickRewardLayer()
        if self.numEffLayer then
            self.numEffLayer:removeFromParentAndCleanup(true)
            self.numEffLayer = nil

            self.param1 = acLhgfVoApi:getSubQuotaValue(self.facIdx)
            self.param2 = acLhgfVoApi:getSubFacLv(self.facIdx)
            
            self:refreshUI()
        end
    end
    self.showRewardEndFlag = false
    self.numEffLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.numEffLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogWidth))
    self.numEffLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.numEffLayer:setPosition(self.dialogWidth / 2, self.dialogHeight / 2)
    self.numEffLayer:setOpacity(0)
    self.numEffLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    self.bgLayer:addChild(self.numEffLayer, 100)

    for k, v in pairs(numTb) do
        local numBg2 = G_addScale9Sp(self.numEffLayer, ccp(400, 285), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(200, 40), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})

        if v > 1 then
            local scaleValue = 1.5
            local num = v
            local spPic = "ac_nqct_num_"
            local len = string.len(num)
            local xSp = G_addSp(numBg2, ccp(0,G_getH(numBg2)/2), spPic.."11.png", {anchorCcp=ccp(0, 0.5)}) -- "x"
            local sx = xSp:getPositionX() + G_getW(xSp)
            for i=1,len do
                local picStr=spPic..string.sub(num, i, i)..".png"
                local sp2=G_addSp(numBg2, ccp(sx,G_getH(numBg2)/2), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
                sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
            end

            -- 暴击俩字
            G_addLb(numBg2, ccp(0, G_getH(numBg2)), getlocal("sample_skill_name_103"), 16, {anchorCcp=ccp(0.5, 0), fColor=G_strongWarningColor})
        end
        numBg2:setScale(0.5)
        numBg2:setVisible(false)
        table.insert(numSpTb, {sp1 = numBg2, num = v})
    end

    local function numHandler()
        local delayTmp = 0
        local time1, time2, time3 = 0.13, 0.12, 0.3
        for k, v in pairs(numSpTb) do
            local acList1, acList2
            local numDelayTime = CCDelayTime:create(delayTmp)

            local delay = CCDelayTime:create(time3)
            local iconScale2 = CCScaleTo:create(time2, 1)
            local iconScale3 = CCScaleTo:create(time1, 1.5)
            local function clean2()
                if v.sp1 then
                    v.sp1:removeFromParentAndCleanup(true)
                    v.sp1 = nil
                end
            end
            local function show()

                self.param1 = self.param1 + v.num
                if self.param2 >= self.maxFacLv then
                    self.param2 = self.maxFacLv - 1
                end
                local proPer = self.param1/self.allfacLvCfg[self.param2+1].num
                if proPer > 1 then
                    proPer = 1
                end
                -- local str = ""
                -- if self.param2 == self.maxFacLv then
                --     str = getlocal("tactical_lvToMax")
                -- else
                --     str = "("..getlocal("scheduleChapter", {self.param1*60, self.allfacLvCfg[self.param2+1].num*60})..")"
                -- end
                -- self.proStr:setString(str)
                if self.quotaLb and G_isNull(self.quotaLb) == false then
                    local v = acLhgfVoApi:getSubQuotaValue(self.facIdx) -- 当前指标
                    local showMax = math.min(v, self.maxValue)
                    self.quotaLb:setString(math.min(showMax, self.param1))
                end
                self.proBar:setPercentage(proPer*100)
                if proPer == 1 and self.param2 < self.maxFacLv then
                    self.param2 = self.param2 + 1
                end

                local tempCurLv = acLhgfVoApi:getSubFacLv(self.facIdx, self.param1)
                if self.curLv ~= tempCurLv then
                    self:addRateNode()
                end
                local descStr = ""
                if tempCurLv < self.maxFacLv then
                    local needQuota = self.allfacLvCfg[tempCurLv+1].num
                    descStr = getlocal("ac_lhgf_lbSubUpNeed", {needQuota - self.param1}) 
                else
                    descStr = getlocal("donatePointMax")
                end
                if self.needLeftLb and G_isNull(self.needLeftLb) == false then
                    self.needLeftLb:setString(descStr)
                end

                if v.sp1 then
                    v.sp1:setVisible(true)
                 end
            end
            local showFunc = CCCallFunc:create(show)
            local cleanFunc2 = CCCallFunc:create(clean2)

            acList2 = {numDelayTime, showFunc, iconScale3, iconScale2, delay, cleanFunc2}
            if k == showNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true
                    clickRewardLayer()
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList2, iconShowFunc)
            end

            local iconSeq2 = G_getActionSequence(acList2)
            v.sp1:runAction(iconSeq2)

            delayTmp = delayTmp + (time1 + time2) + time3
        end
    end
    local numFunc = CCCallFunc:create(numHandler)
    local numSeq = G_getActionSequence({numFunc})
    self.numEffLayer:runAction(numSeq)
end

-- 升级刷新
function acLhgfSubUpSD:refreshUI()
    if G_checkCanRrefreshAfterRequest(self)==true then
        self:refreshDetailFacInfo()
    end
end