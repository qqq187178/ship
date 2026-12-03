crazytankBattlePassDialog=commonDialog:new()

function crazytankBattlePassDialog:new(bpType,layerNum)
    local nc={
        bpType = bpType,
        layerNum = layerNum,
        openTime = base.serverTime,
    }
    setmetatable(nc, self)
    self.__index=self
    self.bgLayer = nil
    return nc
end 

function crazytankBattlePassDialog:setPicParam()
    self.picTb = {}
    self.cellHTb = {118,120,120}
    self.posXTb = {{G_SW/2-265,G_SW/2-60,G_SW/2+205},{G_SW/2-261,G_SW/2-60,G_SW/2+210},{G_SW/2-270,G_SW/2-150,G_SW/2+18,G_SW/2+213}}
    self.picTb.banner = "public/crazytank/ctbp_banner"..self.bpType..".jpg"
    self.picTb.zgBtn1 = "ctbp"..self.bpType.."_zgBtn.png"
    self.picTb.zgBtn2 = "ctbp"..self.bpType.."_zgBtnDown.png"
    self.picTb.titleBg = "public/crazytank/ctbp"..self.bpType.."_titleBg.jpg"
    if self.bpType == 3 then
        self.picTb.zgBtn1 = "ctbp3_zgBtn3.png"
        self.picTb.zgBtn2 = "ctbp3_zgBtn3.png"
    end
    self.fieldNumTb = {3,3,4}
end

function crazytankBattlePassDialog:getZgTb()
    if self.bpType == 1 then
        local temp1,temp2 = crazytankVoApi:checkBattlePassState(self.bpType)
        return crazytankVoApi:getCfg().giftCharge[1]
    elseif self.bpType == 2 then
        return crazytankVoApi:getActivityCfg().acpvp1[1]
    elseif self.bpType == 3 then
        return crazytankVoApi:getActivityCfg().rwzl[1]
    end
end

function crazytankBattlePassDialog:getBPRewardCfg()
    if self.bpType == 1 then
        local temp1,temp2 = crazytankVoApi:checkBattlePassState(self.bpType)
        return crazytankVoApi:getActivityCfg().aclvlist
    elseif self.bpType == 2 then
        local temp1,temp2 = crazytankVoApi:checkBattlePassState(self.bpType)
        return crazytankVoApi:getActivityCfg().acpvplist[temp2]
    elseif self.bpType == 3 then
        local temp1,temp2 = crazytankVoApi:checkBattlePassState(self.bpType)
        return crazytankVoApi:getActivityCfg().rwreward[temp2]
    end
end

function crazytankBattlePassDialog:initTableView()
    crazytankVoApi:addShowedDialog(self)
    G_ap("public/crazytank/crazytank_battlePassImgs")
    G_ap("public/yellowFlicker", 1)
	-- self.panelLineBg:setVisible(false)
    -- self.panelShadeBg:setVisible(true)
    -- self.panelTopLine:setVisible(false)
    -- self.topShadeBg:setVisible(false)
    if self.panelBottomLine then
        self.panelBottomLine:setVisible(false)
    end

    local titleBg = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, G_SH), "crazytank_newCommonTitleBg.png", {anchorCcp = ccp(0.5,1), zorder = 99})
    G_addSp3(self.bgLayer, ccp(G_SW, G_SH), "crazytank_newCommonCloseBtn.png", {anchorCcp = ccp(1,1), zorder = 99})
    G_addLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("crazytank_battlePass"..self.bpType.."_title"), 32, {anchorCcp = Anchor.MiddleCenter})

    self:initContentLayer()

    self.overDayEventListener = function (event, data)
        if self.bpType == 3 then
            socketHelper:crazyTankTask_refresh(function (fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    crazytankVoApi:updateActiveData(sData.data)

                    self:overDayRefresh()
                end
            end)
        else
            socketHelper:crazyTankBP_refresh(function (fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    crazytankVoApi:updateActiveData(sData.data)

                    self:overDayRefresh()
                end
            end)
        end
    end
    eventDispatcher:addEventListener("overADay", self.overDayEventListener)

    self.refreshListener = function (event, data)
        if data.payment then
            local name = data.payment.name
            local pid = data.payment.pid
            if name == "battlepass" and not self:isClosed() then
                self:initContentLayer()
            end
        end
    end
    eventDispatcher:addEventListener("crazytank.payment", self.refreshListener)
end

function crazytankBattlePassDialog:initContentLayer()
    if self.contentLayer and tolua.cast(self.contentLayer, "CCLayer") then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = CCLayer:create()
    self.contentLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.contentLayer)

    G_addScale9Sp2(self.contentLayer, ccp(G_SW,G_SH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 425), {childNum = 9,anchorCcp = ccp(1,1), opacity = 0, priority = -(self.layerNum-1)*20-8, callFun = function ()end})
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    self:setPicParam()
    local banner = G_addSp_noPlist(self.contentLayer, self.picTb.banner, ccp(G_SW * 0.5, G_SH - 80), {anchorCcp = ccp(0.5, 1)})
    local vo = crazytankVoApi:getActiveVo()
    local cdStr = " "
    if self.bpType == 1 then
        -- if crazytankVoApi:getBattlePassRewardState(self.bpType,#crazytankVoApi:getActivityCfg().aclvlist[vo.bp1Ver],1) == 2 and vo.bp1Ver ~= #crazytankVoApi:getActivityCfg().aclv then
        --     cdStr = " "
        -- else
            cdStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
        -- end
    elseif self.bpType == 2 then
        local time1,time2 = crazytankVoApi:formatDate(vo.bp2StartTime),crazytankVoApi:formatDate(vo.bp2EndTime)
        if time1 and time2 and time1.month and time1.day and time2.month and time2.day then
            cdStr = getlocal("crazytank_battlePass_lb5", {crazytankVoApi:minusDate(G_getDate(base.serverTime),time2)})
        end
    elseif self.bpType == 3 then
        local time1,time2 = crazytankVoApi:formatDate(vo.bp3StartTime),crazytankVoApi:formatDate(vo.bp3EndTime)
        if time1 and time2 and time1.month and time1.day and time2.month and time2.day then
            cdStr = getlocal("crazytank_battlePass_lb5", {crazytankVoApi:minusDate(G_getDate(base.serverTime),time2)})
        end
    end
    self.cdLb = G_addLb(banner, ccp(G_getW(banner)/2, G_getH(banner)-12), cdStr, G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})

    if self.bpType == 1 then
        local levelCfg = crazytankVoApi:getCfg().levelPve
        local tempLb = "0-0"
        if vo.bp1Lv > 0 then
            local arr = Split(levelCfg[vo.bp1Lv].level, ",")
            tempLb = string.format("%d-%d", arr[1], arr[2])
        end
        G_addLb(banner, ccp(60, G_getH(banner)-105), getlocal("crazytank_battlePass1_title"), G_getLS(30, 18), {anchorCcp = ccp(0,0.5)})
        G_addLb(banner, ccp(60, G_getH(banner)-175), getlocal("crazytank_battlePass1_lb1",{tempLb}), G_getLS(18, 16), {anchorCcp = ccp(0,0.5)})
        local temp1,temp2 = crazytankVoApi:checkBattlePassState(self.bpType)
        local saleTb = {"850%","1300%","1800%","1800%","1800%","1800%","1800%"}
        local saleBg = G_addSp3(banner, ccp(580,280), "crazytank_saleBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
        G_addLb(saleBg, ccp(G_getW(saleBg)/2-5,63), getlocal("activity_customRechargeRebate_rebate"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5)})
        G_addLb(saleBg, ccp(G_getW(saleBg)/2,40), saleTb[temp2], 24, {anchorCcp = ccp(0.5,0.5)})
        saleBg:setVisible(false)
        if crazytankVoApi:checkCanZG(self.bpType) == true then
            local function enterRZGSD()
                crazytankVoApi:openRZGSD(self.layerNum+1,function ()
                    self:close()
                end)
            end
            local enterIcon = G_addSp3(banner, ccp(100,110), "ctbp1_RZGBox.png", {callFun = enterRZGSD,anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2,clickWait=true, layerNum = self.layerNum,touchNum = 9})
            G_addOneEff(enterIcon, ccp(G_getW(enterIcon)/2,G_getH(enterIcon)/2+1), 9, "ctbp1_boxAni_", {startIdx=0,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
            G_addLb(banner, ccp(100,60), getlocal("crazytank_battlePass_lb1"), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})
        end
    elseif self.bpType == 2 then
        local total = crazytankVoApi:getActivityCfg().acpvp1[1].lvup
        local lvUpNeedExp = crazytankVoApi:getActivityCfg().acpvpexp[2] - crazytankVoApi:getActivityCfg().acpvpexp[1]
        G_addWrapLb2(banner, ccp(G_getW(banner)/2,G_getLS(60, 70)), getlocal("crazytank_battlePass2_lb1"), G_getLS(18, 16), G_SW-40, {childNum = 4,anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorYellowPro})
        local titleLb = G_addLb(banner, ccp(35, 170), getlocal("crazytank_battlePass2_title"), G_getLS(30, 18), {anchorCcp = ccp(0,0.5)})
        local saleBg = G_addSp3(banner, ccp(85 + G_getW(titleLb), 190), "crazytank_saleBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
        G_addLb(saleBg, ccp(G_getW(saleBg)/2-3,63), getlocal("activity_customRechargeRebate_rebate"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5)})
        G_addLb(saleBg, ccp(G_getW(saleBg)/2,40), "2000%", 24, {anchorCcp = ccp(0.5,0.5)})
        G_addWrapLb2(banner, ccp(40,147), getlocal("crazytank_battlePass_lb4",{total/lvUpNeedExp}), G_getLS(18, 16), 200, {childNum = 4,anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
        G_addWrapLb2(banner, ccp(41,146), getlocal("crazytank_battlePass_lb4",{total/lvUpNeedExp}), G_getLS(18, 16), 200, {childNum = 3,anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, fColor = ccc3(0,0,0)})
        local temp1,temp2,temp3 = crazytankVoApi:getBattlePassPro(self.bpType)
        AddProgramTimer(banner, ccp(475, 260), 10, 11, temp1.."/"..temp2, "ctbp2_proBg.png", "ctbp2_proBar.png",12);
        local tempPro = tolua.cast(banner:getChildByTag(10), "CCProgressTimer")
        tempPro:setPercentage(temp1/temp2*100);
        local lvBg = G_addSp3(banner, ccp(345, 260), "ctbp3_itemIcon.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
        G_addLb(lvBg, ccp(G_getW(lvBg)/2, G_getH(lvBg)/2+5), temp3, 20, {anchorCcp = ccp(0.5,0.5)})
        local function closeSelf()
            self:close()
        end
        local enterIcon = G_addSp3(banner, ccp(610, 260), "ctbp3_goToBtn.png", {callFun = closeSelf,anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2,clickWait=true, layerNum = self.layerNum,touchNum = 9})
    elseif self.bpType == 3 then
        local total = crazytankVoApi:getActivityCfg().rwzl[1].lvup
        local lvUpNeedExp = crazytankVoApi:getActivityCfg().rwexp[2] - crazytankVoApi:getActivityCfg().rwexp[1]
        local anPos = G_isAsia() and Anchor.MiddleCenter or Anchor.LowerCenter
        G_addWrapLb2(banner, ccp(G_getW(banner)/2,105), getlocal("crazytank_battlePass3_lb1"), G_getLS(18, 16), G_SW-40, {childNum = 4,anchorCcp = anPos, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorYellowPro})
        local titleLb = G_addLb(banner, ccp(30, 220), getlocal("crazytank_battlePass3_title"), G_getLS(30, 18), {anchorCcp = ccp(0,0.5)})
        local saleBg = G_addSp3(banner, ccp(80 + G_getW(titleLb), 240), "crazytank_saleBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
        G_addLb(saleBg, ccp(G_getW(saleBg)/2-3,63), getlocal("activity_customRechargeRebate_rebate"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5)})
        G_addLb(saleBg, ccp(G_getW(saleBg)/2,40), "3000%", 24, {anchorCcp = ccp(0.5,0.5)})
        G_addWrapLb2(banner, ccp(68,198), getlocal("crazytank_battlePass_lb4",{total/lvUpNeedExp}), G_getLS(18, 16), 250, {childNum = 4,anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
        G_addWrapLb2(banner, ccp(69,197), getlocal("crazytank_battlePass_lb4",{total/lvUpNeedExp}), G_getLS(18, 16), 250, {childNum = 3,anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, fColor = ccc3(0,0,0)})
        local temp1,temp2,temp3 = crazytankVoApi:getBattlePassPro(self.bpType)
        AddProgramTimer(banner, ccp(475, 260), 10, 11, temp1.."/"..temp2, "ctbp2_proBg.png", "ctbp2_proBar.png",12);
        local tempPro = tolua.cast(banner:getChildByTag(10), "CCProgressTimer")
        tempPro:setPercentage(temp1/temp2*100);
        local lvBg = G_addSp3(banner, ccp(345, 260), "ctbp3_itemIcon.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
        G_addLb(lvBg, ccp(G_getW(lvBg)/2, G_getH(lvBg)/2+5), temp3, 20, {anchorCcp = ccp(0.5,0.5)})
        local function goToTask()
            crazytankVoApi:taskGoto("task",self.layerNum+1)
        end
        local enterIcon = G_addSp3(banner, ccp(610, 260), "ctbp3_goToBtn.png", {callFun = goToTask,anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2,clickWait=true, layerNum = self.layerNum,touchNum = 9})
    end
    local zgTb = self:getZgTb()
    self.giftCfg = zgTb
    -- local zgTb = {spCfg.pid,spCfg.rmb,spCfg.gems}
    -- if G_isGermony() then
    --     zgTb = {spCfg.depid,G_getSevengaMoneyByRechargeId(spCfg.depid),spCfg.gems}
    -- end
    local function buySP()
        if G_curPlatName()=="0" then 
            -- ------- 直购测试接口 --------
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData then
                    self:closeAllView()
                end
            end
            local parStr=(zgmatchCfg.kxz  + self.giftCfg.chargeCN - 1).."_".. self.giftCfg.type
            -- self:refreParentRedPoint()
            socketHelper:ftyx_testpay(parStr,realSwitchSubTab)
            ----- 直购测试接口 --------
        else
            local parStr=(zgmatchCfg.kxz  + self.giftCfg.chargeCN - 1).."_".. self.giftCfg.type
            if G_isZhCN() == false then
                parStr=(zgmatchCfg.kxz + self.giftCfg.chargeDe - 1).."_"..self.giftCfg.type
                -- self:refreParentRedPoint()
                G_goZeroPay(self.giftCfg.chargeDe, parStr, self.layerNum)
                self:closeAllView()
            else
                -- self:refreParentRedPoint()
                vipVoApi:gotoRecharge_forZeroPay(self.giftCfg.chargeCN, parStr)
                self:closeAllView()
            end
        end
    end

    local titleBg = G_addSp_noPlist(self.contentLayer, self.picTb.titleBg, ccp(G_SW * 0.5, G_SH - 428), {anchorCcp = ccp(0.5, 0), childNum = 5})
    G_addLb(titleBg, ccp(self.posXTb[self.bpType][1], G_getH(titleBg)/2), getlocal("crazytank_battlePass"..self.bpType.."_subTitle1"), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})
    G_addLb(titleBg, ccp(self.posXTb[self.bpType][2], G_getH(titleBg)/2), getlocal("crazytank_battlePass_subTitle2"), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})
    local tempLb = G_addLb(titleBg, ccp(self.posXTb[self.bpType][3], G_getH(titleBg)/2), getlocal("crazytank_battlePass_subTitle3"), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})
    if self.posXTb[self.bpType][4] then
        titleBg:setOpacity(0)
        titleBg:setPositionY(G_SH - 405)
        G_addSp_noPlist(self.contentLayer, "public/crazytank/ctbp3_titleBg_1.jpg", ccp(self.posXTb[self.bpType][1], G_SH - 428), {anchorCcp = ccp(0.5, 0), childNum = 4})
        G_addSp_noPlist(self.contentLayer, "public/crazytank/ctbp3_titleBg_2.jpg", ccp(self.posXTb[self.bpType][2], G_SH - 428), {anchorCcp = ccp(0.5, 0), childNum = 4})
        G_addSp_noPlist(self.contentLayer, "public/crazytank/ctbp3_titleBg_3.jpg", ccp(self.posXTb[self.bpType][3], G_SH - 428), {anchorCcp = ccp(0.5, 0), childNum = 4})
        G_addSp_noPlist(self.contentLayer, "public/crazytank/ctbp3_titleBg_4.jpg", ccp(self.posXTb[self.bpType][4], G_SH - 428), {anchorCcp = ccp(0.5, 0), childNum = 4})
        tempLb:setPosition(ccp(self.posXTb[self.bpType][4]+55, G_getH(titleBg)/2+16))
        G_addLb(titleBg, ccp(self.posXTb[self.bpType][3]+40, G_getH(titleBg)/2+16), getlocal("crazytank_battlePass"..self.bpType.."_subTitle4"), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})
    end
    local btnStr1,btnEnable
    -- if G_isMoneyPurchase(zgTb[1]) then
    --     local showMoney = G_getRechargeMoney(zgTb[2], zgTb[1])
    --     if G_isGermony() then
    --         showMoney = G_getRechargeMoney(G_getSevengaMoneyByRechargeId(zgTb[1]))
    --     end
    --     btnStr1 = getlocal("crazytank_giftlist_cz_unlock",{showMoney})
    --     if G_isZhCNorZhTW() == false then
    --         btnStr1 = showMoney
    --     end
    -- else
        local payStr = crazytankVoApi:getGiftRMB(zgTb)
        btnStr1 = payStr --getlocal("crazytank_giftlist_cz_unlock",{getlocal("warTale_lb7",{zgTb})})
    -- end
    btnEnable = true
    if crazytankVoApi:getBattlePassZGState(self.bpType) ~= 0 then
        btnStr1 = getlocal("command_finish_tip")
        btnEnable = false
    end
    self.buyBtnLb = btnStr1
    local btnPos = (self.bpType ~= 3) and ccp(G_SW - 180,G_SH - 345) or ccp(G_SW - 52 ,G_SH - 425)
    local btnfSize = (self.bpType ~= 3) and G_getLS(22,16) or G_getLS(19,16)
    self.buyBtn = G_addBtn(self.contentLayer, self.layerNum, btnPos, btnStr1, self.picTb.zgBtn1, self.picTb.zgBtn2, buySP, {anchorCcp=ccp(0.5,0),lbTag=74751,clickWait = true, touchNum=9,fsize=btnfSize, childNum = 6})
    tolua.cast(self.buyBtn:getChildByTag(74751),"CCLabelTTF"):setColor(ccc3(0,0,0))
    self.buyBtn:setEnabled(btnEnable)
    if self.bpType == 3 then
        local function buyJfReward()
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData and sData.data then
                        -- crazytankVoApi:consumeRes("b1", spCfg.cost.b1)
                        if sData.data.crazytank and crazytankVoApi then
                            crazytankVoApi:formatData(sData.data.crazytank)
                        end
                        crazytankVoApi:updateActiveData(sData.data)
                        self:initContentLayer()
                    end
                end
            end
            local function buyJf()
                socketHelper:crazyTankTask_buyJf(socketCallback)
            end

            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyJf,getlocal("dialog_title_prompt"),getlocal("crazytank_battlePass_lb6",{spCfg.cost.b1}),nil,self.layerNum+1, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil,{isCrazyTank = true})
        end
        local jfStr = (crazytankVoApi:getBattlePassZGState(self.bpType,3) == 0) and spCfg.cost.b1 or getlocal("command_finish_tip")
        local jfBtn = G_addBtn(self.contentLayer, self.layerNum, ccp(G_SW - 262,G_SH - 425), jfStr, "ctbp3_zgBtn3.png", "ctbp3_zgBtn3.png", buyJfReward, {clickWait = true, anchorCcp=ccp(0.5,0),lbTag=74751,touchNum=9,fsize=btnfSize, childNum = 6})
        tolua.cast(jfBtn:getChildByTag(74751),"CCLabelTTF"):setColor(ccc3(0,0,0))
        if crazytankVoApi:getBattlePassZGState(self.bpType,3) == 0 then
            G_addSp3(self.contentLayer, ccp(G_SW - 280,G_SH - 408), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(0.5,0.5),scale = 0.35,childNum = 9})
            tolua.cast(jfBtn:getChildByTag(74751),"CCLabelTTF"):setPositionX(60)
        end
        if crazytankVoApi:getBattlePassZGState(self.bpType,3) == 1 then
            jfBtn:setEnabled(false)
        end
        if spCfg.cost.b1 > crazytankVoApi:getResourceNum("b1") then
            jfBtn:setEnabled(false)
        end
    end

    local cellH = self.cellHTb[self.bpType]
    local len=#self:getBPRewardCfg()
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.contentLayer, ccp(0,10), self.layerNum, CCSizeMake(G_SW,G_SH-440), callFun, callFun2, cellH, len, {childNum = 2,anchorPoint=ccp(0,0),touchNum=6})
end

function crazytankBattlePassDialog:tvHandler(cell,idx,cellH)
    local cfgIdx = idx+1
    local rewardCfg = self:getBPRewardCfg()[cfgIdx]
    if rewardCfg then
        for i = 1, self.fieldNumTb[self.bpType], 1 do
            local rewardState = crazytankVoApi:getBattlePassRewardState(self.bpType,cfgIdx,i-1)
            local function getReward()
                if rewardState == 1 then
                    local function socketCallback(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            crazytankVoApi:updateActiveData(sData.data)
                            if sData.data.crazytank and crazytankVoApi then
                                crazytankVoApi:formatData(sData.data.crazytank)
                            end

                            if sData.data.crazytank.active then
                                crazytankVoApi:updateActiveData(sData.data)
                            end

                            if sData.data.reward then
                                FormatItem2(sData.data.reward, false, true)
                            end
                            if self.tv then
                                local recordPoint = self.tv:getRecordPoint()
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)
                            end
                        end
                    end	
                    if self.bpType == 1 then
                        socketHelper:crazyTankBP_draw(socketCallback)
                    elseif self.bpType == 2 then
                        socketHelper:crazyTankBP_pvpDraw(socketCallback)
                    elseif self.bpType == 3 then
                        socketHelper:crazyTankTask_drawJf(socketCallback)
                    end
                end
            end
            local cellBg = G_addSp_noPlist(cell, "public/crazytank/ctbp"..self.bpType.."_cellBg"..i.."_"..((rewardState == 0) and 0 or 1)..".jpg", ccp(self.posXTb[self.bpType][i],cellH/2), {anchorCcp = ccp(0.5, 0.5),callFun = getReward,layerNum = self.layerNum,touchNum = 4})
            local rewardTb, flickerTb
            if i == 1 then
                local tempLb
                if self.bpType == 1 then
                    local levelCfg = crazytankVoApi:getCfg().levelPve
                    local arr = Split(levelCfg[rewardCfg.num].level, ",")
                    tempLb = string.format("%d-%d", arr[1], arr[2])
                elseif self.bpType == 2 then
                    tempLb = rewardCfg.lv
                elseif self.bpType == 3 then
                    tempLb = rewardCfg.mb
                end
                local lbBg = G_addSp3(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)/2), "ctbp"..self.bpType.."_lvBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
                G_addLb(lbBg, ccp(G_getW(lbBg)/2,G_getH(lbBg)/2), tempLb, 20, {anchorCcp = ccp(0.5,0.5)})
            elseif i == 2 then
                rewardTb = crazytankVoApi:FormatItem(rewardCfg.free)
                flickerTb = rewardCfg.freefl
            elseif i == 3 then
                rewardTb = crazytankVoApi:FormatItem(rewardCfg.gems)
                if self.bpType == 3 then
                    rewardTb = crazytankVoApi:FormatItem(rewardCfg.b1)
                    flickerTb = rewardCfg.b1fl
                else
                    flickerTb = rewardCfg.gemsfl
                end
            elseif i == 4 then
                rewardTb = crazytankVoApi:FormatItem(rewardCfg.gems)
                flickerTb = rewardCfg.gemsfl
            end
            if rewardTb then
                local iconW = 80
                local iconS = 90
                local flickerScale = 0.9
                for k, v in pairs(rewardTb) do
                    local function touchItem()
                        if rewardState == 1 then
                            getReward()
                        else
                            return true --G_showNewPropInfo(self.layerNum+1,true,true,nil,v,false,nil,nil,nil,true)
                        end
                    end
                    local item,iscale = G_addItem(cellBg, self.layerNum, ccp(G_getW(cellBg)/2-(iconS*(#rewardTb-1)+iconW)/2+(k-1)*iconS,G_getH(cellBg)/2), iconW, v, {anchorCcp = ccp(0,0.5),isShowNum=true,touchNum=5,fontSize=18,callFun=touchItem})
                    if rewardState == 0 then
                        -- if i ~= 2 then
                            G_addScale9Sp2(item, getCenterPoint(item), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp = ccp(0.5,0.5), opacity = 255, priority = -(self.layerNum-1)*20-1, callFun = function ()end})
                        -- end
                    elseif rewardState == 2 then
                        G_addScale9Sp2(item, getCenterPoint(item), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp = ccp(0.5,0.5), opacity = 255, priority = -(self.layerNum-1)*20-1, callFun = function ()end})
                        G_addSp3(item, getCenterPoint(item), "ctbp_gou.png", {anchorCcp = ccp(0.5,0.5),scale = 1 / iscale ,childNum = 2})
                    end

                    local rewardIdx = {
                        {1,2,3,4},
                        {1,2,3,4},
                        {1,2,3,2},
                    }
                    if i > 2 and crazytankVoApi:getBattlePassZGState(self.bpType,rewardIdx[self.bpType][i]) == 0 then
                        G_addSp3(item, getCenterPoint(item), "ctbp_lock.png", {anchorCcp = ccp(0.5,0.5),scale = 1 / iscale,childNum = 5})
                    end

                    if flickerTb and flickerTb[k] == 1 then
                        G_addRectFlicker2(item, 1 / iscale, 1 / iscale, 1, "y", nil, 10)
                    end
                end
            end
            if rewardState == 0 then
                G_addScale9Sp2(cellBg, getCenterPoint(cellBg), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(cellBg), G_getH(cellBg)), {anchorCcp = ccp(0.5,0.5), opacity = 100, priority = -(self.layerNum-1)*20-1, callFun = function ()end})
            end
        end
    end
end

function crazytankBattlePassDialog:dispose()
    G_rj(self.picTb.banner)
    G_rp("public/crazytank/crazytank_battlePassImgs")
    G_rp("public/yellowFlicker", 1)
    crazytankVoApi:removeShowedDialog(self)
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources", isneedsync = true})
    eventDispatcher:dispatchEvent("arena.bp2.refresh")

    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    self.overDayEventListener = nil
    eventDispatcher:removeEventListener("crazytank.payment", self.refreshListener)
    self.refreshListener = nil
    
    self = nil
end

function crazytankBattlePassDialog:tick()
    -- self:checkPurchaseCooling(self:getZgTb().pid)
    -- if self.bpType == 1 then
    --     local vo = crazytankVoApi:getActiveVo()
    --     if crazytankVoApi:getBattlePassRewardState(self.bpType,#crazytankVoApi:getActivityCfg().aclvlist[vo.bp1Ver],1) == 2 and vo.bp1Ver ~= #crazytankVoApi:getActivityCfg().aclv then
    --         self.cdLb:setString(getlocal("crazytank_battlePass1_lb2",{GetTimeStr(math.max((G_getWeeTs(self.openTime+86400)-base.serverTime),0))}))
    --     end
    -- end
end

function crazytankBattlePassDialog:overDayRefresh()
    self:initContentLayer()
end

function crazytankBattlePassDialog:closeAllView()
	self:close()
	crazytankScene:dispose()
end

function crazytankBattlePassDialog:setPurchaseCooling(rechargeId)
    -- G_saveMoneyPurchaseCT("ctbp", rechargeId, 300)
    self:checkPurchaseCooling(rechargeId)
end

function crazytankBattlePassDialog:checkPurchaseCooling(rechargeId)
    local buyBtn = self.buyBtn
    if not buyBtn or not tolua.cast(buyBtn, "CCMenuItemSprite") then
        return
    end
    buyBtn = tolua.cast(buyBtn, "CCMenuItemSprite")
    local btnLb = tolua.cast(buyBtn:getChildByTag(74751), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("ctbp", rechargeId)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            buyBtn:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.buyBtnLb)
            buyBtn:setEnabled(true)
            if crazytankVoApi:getBattlePassZGState(self.bpType,2) == 1 then
                buyBtn:setEnabled(false)
            else
                buyBtn:setEnabled(true)
            end
        end
    end
end