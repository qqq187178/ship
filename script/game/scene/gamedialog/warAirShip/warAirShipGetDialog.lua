-- 战争飞艇 获取奖励
warAirShipGetDialog=commonDialog:new()

function warAirShipGetDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warAirShipGetDialog:dispose()
    self.refreshInterval = nil
    self.refreshFlag = nil
    self.refreshTs = nil
    if self.sp1 then
        self.sp1:stopAllActions()
        self.sp1:removeFromParentAndCleanup(true)
        self.sp1=nil
    end
    if self.sp2 then
        self.sp2:stopAllActions()
        self.sp2:removeFromParentAndCleanup(true)
        self.sp2=nil
    end
    if self.sp3 then
        self.sp3:stopAllActions()
        self.sp3:removeFromParentAndCleanup(true)
        self.sp3=nil
    end
    if self.effBkg then
        self.effBkg:stopAllActions()
        self.effBkg:removeFromParentAndCleanup(true)
        self.effBkg=nil
    end
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rj("public/warAirShip/warAirShip_store_bkg.jpg")
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_rp("public/warAirShip/warAirShip_store", 1)
    G_rp("public/warAirShip/warAirShip_get", 1)
    G_rp("public/warAirShip/warAirShip_get2", 1)
end

function warAirShipGetDialog:initTableView()
    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    G_ap("public/warAirShip/warAirShip_store", 1, true)
    G_ap("public/warAirShip/warAirShip_get", 1, true)
    G_ap("public/warAirShip/warAirShip_get2", 1, true)

    self.refreshInterval=60
    self.refreshFlag = false
    self.refreshTs = base.serverTime

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.effBkg=G_addSp_noPlist(self.bgLayer, "public/warAirShip/warAirShip_store_bkg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addScale9Sp(self.bgLayer, ccp(0,0), "warAirShip_listBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW,260), {anchorCcp=ccp(0,0), childNum=1} )
    local midBkg=G_addSp(self.bgLayer, ccp(0,260), "warAirShip_store_titleBkg.png", {anchorCcp=ccp(0,0), childNum=1})

    self:initTop(midBkg)
    self:initBtn()
    self:updateUI()
    self:showEffs()
end

function warAirShipGetDialog:showEffs()
    local lightSp=G_addSp(self.effBkg, ccp(G_getW(self.effBkg)*0.5, G_getH(self.effBkg)*0.6), "warAirShip_getEff_d.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    -- 140%-175%-140%  一个循环2秒
    E_setBlend(lightSp)
    lightSp:setScale(1.4)
    local scaleToBig =  CCScaleTo:create(1,1.74)
    local scaleToNormal =  CCScaleTo:create(1,1.4)

    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(scaleToNormal)
    
    local seq=CCSequence:create(acArr)
    lightSp:runAction(CCRepeatForever:create(seq))

    local bkgW=G_getW(self.effBkg)
    local bkgH=G_getH(self.effBkg)
    local posTb={ccp(bkgW*0.62, bkgH*0.5-10), ccp(bkgW*0.5, bkgH*0.68), ccp(bkgW*0.35, bkgH*0.5)}

    self.sp1=G_addSp(self.effBkg, posTb[1], "warAirShip_getEff_m1.png", {anchorCcp=ccp(0.5,0.5), scale=1.25})
    self.sp2=G_addSp(self.effBkg, posTb[2], "warAirShip_getEff_n1.png", {anchorCcp=ccp(0.5,0.5), scale=1.25})
    self.sp3=G_addSp(self.effBkg, posTb[3], "warAirShip_getEff_q1.png", {anchorCcp=ccp(0.5,0.5), scale=1.25})

    local function moveDownFun(sp)
        local up=CCMoveBy:create(1,CCPointMake(0,2))
        local down=CCMoveBy:create(1,CCPointMake(0,-2))
        local seq=CCSequence:createWithTwoActions(up,down)
        sp:runAction(CCRepeatForever:create(seq))
    end
    moveDownFun(self.sp1)
    moveDownFun(self.sp2)
    moveDownFun(self.sp3)
    
    local function callFun1()
        G_addOneEff(self.effBkg, posTb[1], 16, "warAirShip_getEff_m", {childNum = 13, delay = 0.05, isOne = true, scale = 1.25})
    end
    local function callFun2()
        G_addOneEff(self.effBkg, posTb[1], 15, "warAirShip_getEff_c", {childNum = 12, delay = 0.05, isOne = true, scale = 1.25})
    end
    local function callFun3()
        G_addOneEff(self.effBkg, posTb[2], 16, "warAirShip_getEff_n", {childNum = 13, delay = 0.05, isOne = true, scale = 1.25})
    end
    local function callFun4()
        G_addOneEff(self.effBkg, posTb[2], 15, "warAirShip_getEff_c", {childNum = 12, delay = 0.05, isOne = true, scale = 1.25})
    end
    local function callFun5()
        G_addOneEff(self.effBkg, posTb[3], 16, "warAirShip_getEff_q", {childNum = 13, delay = 0.05, isOne = true, scale = 1.25})
    end
    local function callFun6()
        G_addOneEff(self.effBkg, posTb[3], 15, "warAirShip_getEff_c", {childNum = 12, delay = 0.05, isOne = true, scale = 1.25})
    end
    
    local acArr=CCArray:create()
    local acDelay1 = CCDelayTime:create(2)
    local acDelay2 = CCDelayTime:create(0.15)
    local acDelay3 = CCDelayTime:create(2)
    local acDelay4 = CCDelayTime:create(0.15)
    local acDelay5 = CCDelayTime:create(2)
    local acDelay6 = CCDelayTime:create(0.15)
    local callFunc1=CCCallFunc:create(callFun1)
    local callFunc2=CCCallFunc:create(callFun2)
    local callFunc3=CCCallFunc:create(callFun3)
    local callFunc4=CCCallFunc:create(callFun4)
    local callFunc5=CCCallFunc:create(callFun5)
    local callFunc6=CCCallFunc:create(callFun6)
    acArr:addObject(acDelay1)
    acArr:addObject(callFunc1)
    acArr:addObject(acDelay2)
    acArr:addObject(callFunc2)

    acArr:addObject(acDelay3)
    acArr:addObject(callFunc3)
    acArr:addObject(acDelay4)
    acArr:addObject(callFunc4)

    acArr:addObject(acDelay5)
    acArr:addObject(callFunc5)
    acArr:addObject(acDelay6)
    acArr:addObject(callFunc6)
    local seq=CCSequence:create(acArr)
    self.effBkg:runAction(CCRepeatForever:create(seq))
end

function warAirShipGetDialog:initTop(midBkg)
    local lotteryInfo=warAirShipVoApi:getLottery()

    local function clkBoxFun()
        local btnStr=getlocal("confirm")
        local titleTb={getlocal("warAirShip_getDialog_yl_zy"), getlocal("warAirShip_getDialog_yl_gem"), getlocal("warAirShip_getDialog_yl_box")}
        local rdTb={airshipCfg.resPool, airshipCfg.gemPool, airshipCfg.extraGemPool}
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 660), btnStr, nil, titleTb, rdTb, getlocal("ac_jjhd_award"))
    end

    local sx=50
    local sy=G_SH-135
    G_addBtn(self.bgLayer, self.layerNum, ccp(sx,sy), "", "ac_common_img1.png", "ac_common_img1.png", clkBoxFun, {anchorCcp=ccp(0.5,0.5), touchNum=2})
    -- local lbBkg=G_addScale9Sp(self.bgLayer, ccp(sx,sy-20), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(102, 30), {anchorCcp=ccp(0.5,0.5), childNum=1} )
    -- G_addWrapLb(lbBkg, ccp(G_getW(lbBkg)*0.5, G_getH(lbBkg)*0.5), getlocal("warAirShip_getDialog_cck"), G_getLS(22,16), 120, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    self.descLb1=G_addWrapLb(midBkg, ccp(20, 66), getlocal("warAirShip_getDialog_desc_up",{lotteryInfo.ln%airshipCfg.needDraw, airshipCfg.needDraw}), G_getLS(20,16), 520, {anchorCcp=ccp(0,0.5), fColor=ccc3(122,188,220)})
    self.numLb=G_addWrapLb(midBkg, ccp(120, 25), getlocal("warAirShip_getDialog_desc_down",{airshipCfg.drawLimit-lotteryInfo.n}), G_getLS(20,16), 320, {anchorCcp=ccp(0,0.5), fColor=ccc3(222,142,117)})


    local canDrawNum=lotteryInfo.b
    local function drawFun()
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)

                self:showBoxEff(sData.data.reward)
            end
        end

        local lotteryInfo=warAirShipVoApi:getLottery()
        if lotteryInfo.b>0 then
            socketHelper:airship_getexrwd(initDataFun)
        end
    end
    
    self.bigRdBtn=G_addSp(midBkg, ccp(G_SW-76,G_getH(midBkg)*0.5-12), "warAirShip_store_box.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=drawFun})
    -- local lbBkg=G_addScale9Sp(midBkg, ccp(G_SW-80,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(102, 30), {anchorCcp=ccp(0.5,0), childNum=1} )
    self.boxNumLb=G_addLb(midBkg, ccp(G_getW(midBkg)-10, 2), "x"..canDrawNum, G_getLS(22,16), {anchorCcp=ccp(1,0)})
end

function warAirShipGetDialog:showBoxEff(reward)
    self.bigRdBtn:initWithSpriteFrameName("warAirShip_store_box.png")
    local function callFun1()
        G_addOneEff(self.bigRdBtn, ccp(G_getW(self.bigRdBtn)*0.5, G_getH(self.bigRdBtn)*0.5), 10, "warAirShip_store_eff_b", {childNum = 12, delay = 0.1, isOne = true})
    end
    local function callFun2()
        self.bigRdBtn:initWithSpriteFrameName("warAirShip_store_box_open.png")
        G_addOneEff(self.bigRdBtn, ccp(G_getW(self.bigRdBtn)*0.5, G_getH(self.bigRdBtn)*0.5), 10, "warAirShip_store_eff_a", {childNum = 12, delay = 0.1, isOne = true})
    end
    local function callFun3()
        FormatItem2(reward, true, true)
        self:updateUI()
    end
    
    local acArr=CCArray:create()
    local acDelay1 = CCDelayTime:create(1)
    local acDelay2 = CCDelayTime:create(1)
    local callFunc1=CCCallFunc:create(callFun1)
    local callFunc2=CCCallFunc:create(callFun2)
    local callFunc3=CCCallFunc:create(callFun3)
    acArr:addObject(callFunc1)
    acArr:addObject(acDelay1)
    acArr:addObject(callFunc2)
    acArr:addObject(acDelay2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.effBkg:runAction(seq)
end

function warAirShipGetDialog:initBtn()
    local function clkFun(tag)
        local lotteryInfo=warAirShipVoApi:getLottery()
        local resCost1,resCost10,resNum,goldCost1,goldCost10,goldNum,costP1,costP10=warAirShipVoApi:getCostTb()
        if (tag==3 and playerVoApi:getGems()<goldCost1 and costP1<1) or (tag==4 and playerVoApi:getGems()<goldCost10 and costP10<10) then
            --钻石不足
            local cost=(tag==3 and goldCost1 or goldCost10)
            GemsNotEnoughDialog(nil,nil,cost - playerVoApi:getGems(),self.layerNum+1,cost)
            do return end
        elseif (tag==1 and playerVoApi:getGold()<resCost1) or (tag==2 and playerVoApi:getGold()<resCost10) then
            -- 稀土不足
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9101"),nil,self.layerNum+1) 
            do return end
        end
        local cNum=(tag==1 or tag==3) and 1 or (tag==2 and 5 or 10)
        if airshipCfg.drawLimit-lotteryInfo.n<cNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_getDialog_tips"),30)
            do return end
        end

        local num=1
        if tag==2 then
            num=resNum
        elseif tag==4 then
            num=goldNum
        end

        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                
                if self:checkCanRefresh() == true and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") and tolua.cast(self.effBkg, "LuaCCSprite") then
                    local function reqFun()
                        local rewardTb = {}

                        -- 正常奖励
                        for k, v in pairs(sData.data.reward) do
                            local commonReward = FormatItem(v)
                            for k1, v1 in pairs(commonReward) do
                                table.insert(rewardTb, v1)
                            end
                        end

                        -- 审核版奖励
                        if sData and sData.data and sData.data.hReward then
                            local haward = sData.data.hReward
                            if base.harmonyversion == 1 and haward and haward[1] then
                                local hReward = FormatItem(haward[1])
                                for k2, v2 in pairs(hReward) do
                                    table.insert(rewardTb, v2)
                                end
                            end
                        end

                        -- 奖励加进背包以及展示
                        for k3, v3 in pairs(rewardTb) do
                            G_addPlayerAward(v3.type, v3.key, v3.id, v3.num)
                        end
                        G_showRewardTip(rewardTb, true)

                        self:updateUI()
                    end
                    E_dealyFun(self.bgLayer, 0.05*16, reqFun)
                    local effPic= (tag==1 or tag==2) and "warAirShip_getEff_a" or "warAirShip_getEff_b"
                    G_addOneEff(self.effBkg, ccp(G_getW(self.effBkg)*0.5, G_getH(self.effBkg)*0.5), 16, effPic, {childNum = 12, delay = 0.05, isOne = true, scale = 2})
                end
            end
        end
        if tag==1 or tag==2 then
            socketHelper:airship_lottery1(num, initDataFun)
        else
            local function callback()
                if tag==3 then
                    socketHelper:airship_lottery2(costP1, goldCost1, num, initDataFun)
                else
                    socketHelper:airship_lottery2(costP10, goldCost10, num, initDataFun)
                end
            end
            local item=nil
            local drawNum = nil
            if tag==3 then
                drawNum = 1
                if costP1>0 then
                    item=warAirShipStrengApi:getItemByPid("p1")
                    item.num=costP1
                else
                    item={}
                    item["u"]={}
                    item["u"]["gems"]=goldCost1
                    item=FormatItem(item)[1]
                end
            else
                drawNum = warAirShipVoApi:getCfg("gemMul")
                if costP10>0 then
                    item=warAirShipStrengApi:getItemByPid("p1")
                    item.num=costP10
                else
                    item={}
                    item["u"]={}
                    item["u"]["gems"]=goldCost10
                    item=FormatItem(item)[1]
                end
            end

            if item and item.num>0 then
                warAirShipVoApi:showUseDialog(self.layerNum, item, callback, drawNum)
            else
                callback()
            end
        end
    end

    local sx1=G_SW*0.25
    local sx2=G_SW*0.75
    local sy2=10
    local sy1=120
    local goldY=78

    local lotteryInfo=warAirShipVoApi:getLottery()
    local resCost1,resCost10,resNum,goldCost1,goldCost10,goldNum,costP1,costP10=warAirShipVoApi:getCostTb()
    
    local btnScale = 0.8
    local fSize = G_getLS(20, 18)

    self.btn1=G_addBtn(self.bgLayer, self.layerNum, ccp(sx1, sy1), getlocal("warAirShip_getBtn_lb_1", {1}), "BigBtnGreen.png","BigBtnGreen_Down.png", clkFun, {anchorCcp=ccp(0.5,0), tag=1, scale=btnScale, fsize=fSize/btnScale})
    G_addSp(self.bgLayer, ccp(sx1-20, sy1+goldY), "resource_gold.png", {anchorCcp=ccp(1,0.5), childNum=1})
    self.costLb1=G_addLb(self.bgLayer, ccp(sx1-15, sy1+goldY), FormatNumber(resCost1), 20, {anchorCcp=ccp(0,0.5), childNum=2})

    self.btn2=G_addBtn(self.bgLayer, self.layerNum, ccp(sx1, sy2), getlocal("warAirShip_getBtn_lb_1", {resNum}), "BtnRecharge.png","BtnRecharge_Down.png", clkFun, {anchorCcp=ccp(0.5,0), tag=2, scale=btnScale, fsize=fSize/btnScale})
    G_addSp(self.bgLayer, ccp(sx1-20, sy2+goldY), "resource_gold.png", {anchorCcp=ccp(1,0.5), childNum=1})
    self.costLb2=G_addLb(self.bgLayer, ccp(sx1-15, sy2+goldY), FormatNumber(resCost10), 20, {anchorCcp=ccp(0,0.5), childNum=2})

    self.btn3=G_addBtn(self.bgLayer, self.layerNum, ccp(sx2, sy1), getlocal("warAirShip_getBtn_lb_2", {1}), "BigBtnGreen.png","BigBtnGreen_Down.png", clkFun, {anchorCcp=ccp(0.5,0), tag=3, scale=btnScale, fsize=fSize/btnScale, lbTag=1000})
    self.costSp3=G_addSp(self.bgLayer, ccp(sx2-35, sy1+goldY), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.costLb3=G_addLb(self.bgLayer, ccp(sx2-15, sy1+goldY), goldCost1, 20, {anchorCcp=ccp(0,0.5), childNum=2})

    self.btn4=G_addBtn(self.bgLayer, self.layerNum, ccp(sx2, sy2), getlocal("warAirShip_getBtn_lb_2", {goldNum}), "BtnRecharge.png","BtnRecharge_Down.png", clkFun, {anchorCcp=ccp(0.5,0), tag=4, scale=btnScale, fsize=fSize/btnScale})
    self.costSp4=G_addSp(self.bgLayer, ccp(sx2-35, sy2+goldY), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.costLb4=G_addLb(self.bgLayer, ccp(sx2-15, sy2+goldY), goldCost10, 20, {anchorCcp=ccp(0,0.5), childNum=2})

    self:updateUI()
end

function warAirShipGetDialog:updateUI()
    local lotteryInfo=warAirShipVoApi:getLottery()
    local resCost1,resCost10,resNum,goldCost1,goldCost10,goldNum,costP1,costP10=warAirShipVoApi:getCostTb()
    
    local costNumTb={resCost1, resCost10, goldCost1, goldCost10}
    local canTb={playerVoApi:getGold()<resCost1, playerVoApi:getGold()<resCost10, playerVoApi:getGems()<goldCost1, playerVoApi:getGems()<goldCost10}
    
    for k,v in pairs(canTb) do
        self["costLb"..k]:setString(FormatNumber(costNumTb[k]))
        self["costLb"..k]:setColor(v and G_ColorRed or G_ColorWhite)
    end

    local lotteryItem = warAirShipStrengApi:getItemByPid("p1")
    local lotteryItemPic = lotteryItem.pic

    self.costSp3:setScale(1)
    self.costSp4:setScale(1)
    if costP1>0 then
        self.costSp3:setScale(0.3)
        self.costSp3:initWithSpriteFrameName(lotteryItemPic)
        self.costLb3:setString(costP1)
    else
        self.costSp3:initWithSpriteFrameName("IconGold.png")
    end

    local hasFreeTime = warAirShipVoApi:checkHasFreeGemLottory()
    local btn3Str = ""
    if hasFreeTime == true then
        btn3Str = getlocal("daily_lotto_tip_2")
        self.costSp3:setVisible(false)
        self.costLb3:setVisible(false)
    else
        btn3Str = getlocal("warAirShip_getBtn_lb_2", {1})
        self.costSp3:setVisible(true)
        self.costLb3:setVisible(true)
    end
    local btnLabel=tolua.cast(self.btn3:getChildByTag(1000),"CCLabelTTF")
    btnLabel:setString(btn3Str)

    if costP10>0 then
        self.costSp4:setScale(0.3)
        self.costSp4:initWithSpriteFrameName(lotteryItemPic)
        self.costLb4:setString(costP10)
    else
        self.costSp4:initWithSpriteFrameName("IconGold.png")
    end

    if costP1==0 and goldCost1==0 then
        self.btn4:setEnabled(false)
    else
        self.btn4:setEnabled(true)
    end

    local lastNum=airshipCfg.drawLimit-lotteryInfo.n
    self.numLb:setString(getlocal("warAirShip_getDialog_desc_down",{lastNum}))

    if lastNum<1 then
        self.btn1:setEnabled(false)
        self.btn2:setEnabled(false)
        self.btn3:setEnabled(false)
        self.btn4:setEnabled(false)
        self.numLb:setColor(G_ColorRed)
    elseif lastNum<resNum then
        self.btn2:setEnabled(false)
        self.btn4:setEnabled(false)
    elseif lastNum<goldNum then
        self.btn4:setEnabled(false)
    end

    self.boxNumLb:setString("x"..lotteryInfo.b)
    self.descLb1:setString(getlocal("warAirShip_getDialog_desc_up",{lotteryInfo.ln%airshipCfg.needDraw, airshipCfg.needDraw}))

    local lotteryInfo=warAirShipVoApi:getLottery()
    self.bigRdBtn:initWithSpriteFrameName(lotteryInfo.b>0 and "warAirShip_store_box.png" or "warAirShip_store_box2.png")
end

function warAirShipGetDialog:tick()
    local isToday = G_isToday(self.refreshTs)
    if isToday == false then
        self.refreshInterval = self.refreshInterval - 1

        local function refreshFunc()
            self.refreshFlag = true
            self.refreshTs = base.serverTime
            local function callFun()
                self:updateUI()
            end
            warAirShipVoApi:reqData(self, callFun)
        end

        if self.refreshFlag == false then
            refreshFunc()
        else
            if self.refreshInterval <= 0 then
                self.refreshInterval = 60
                refreshFunc()
            end
        end
    end
end

