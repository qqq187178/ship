-- 战争传记 主界面
warTaleDialog=commonDialog:new()

function warTaleDialog:new(layerNum,isTask,taskType)
    G_ap("public/warTale/warTale1")
    G_ap("public/warTale/warTaleEff")

    G_ap("public/warTale/warTaleDAni")

    local nc={
        -- randomC=1,
        randomT=5,
        layerNum = layerNum,
        isTask = isTask,
		taskType = taskType,
    }
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil

    return nc
end

function warTaleDialog:dispose()
    -- if self.activateCardBuyListener then
	-- 	eventDispatcher:removeEventListener("user.pay",self.activateCardBuyListener)
	-- 	self.activateCardBuyListener = nil
	-- end
    -- if self.powerChangeListener then
    --     eventDispatcher:removeEventListener("user.power.change", self.powerChangeListener)
    --     self.powerChangeListener = nil
    -- end
    self.curSel = nil
    self.aniFlag = false
    self = nil
    G_rp("public/warTale/warTale1")
    G_rp("public/warTale/warTaleEff")

    G_rp("public/warTale/warTaleDAni")

end

function warTaleDialog:initTableView()
	if self.panelShadeBg then
        self.panelShadeBg:setVisible(true)
    end

    -- self.powerChangeListener = function(eventKey, eventData)
    --     G_showNumberChange(eventData[1], eventData[2])
    -- end
    -- eventDispatcher:addEventListener("user.power.change", self.powerChangeListener)

    -- local function listener(event,data)
    --     G_SyncData()
    --     warTaleVoApi:refreshData(function ()
    --         self:initDraw()
    --     end)
    -- end
    -- self.activateCardBuyListener=listener
    -- eventDispatcher:addEventListener("user.pay",self.activateCardBuyListener)

    local showNum = 1
    for k = 1, 4, 1 do
        if warTaleVoApi:getSubTaleIsUnlocked(k) == true then
            showNum = k
        end
    end
    self.randomC = showNum -- 最后按个可以点进去的传记入口

    local cfg = warTaleVoApi:getCfg()
    local bkg1 = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_bkg1.jpg", ccp(G_SW/2, G_SH - 80), {anchorCcp=ccp(0.5, 1), childNum=2})
    G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_bkg0.jpg", ccp(G_SW/2, 0), {anchorCcp=ccp(0.5, 0), childNum=1})

    local otherBtnY = G_getH(bkg1)-610
    local otherLbY = G_getH(bkg1)-638

    -- 记录
    local function showLogs()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        warTaleVoApi:showLogDialog(self.layerNum+1)
    end
    local recordSp = G_addSp(bkg1, ccp(400,otherBtnY), "warTale_btn_log.png", {anchorCcp=ccp(0.5,0.5),callFun=showLogs,layerNum=self.layerNum,touchNum=11})
    G_addWrapLb(recordSp, ccp(G_getW(recordSp)/2, -2), getlocal("resourceWar_log_Lb1"), G_getLS(20, 16), G_getW(recordSp)+30,{lbType = "center",anchorCcp = ccp(0.5, 1),childNum=1,fColor=ccc3(77,78,79)})

    -- 礼包
    local function showZGShop()
        local function callBack()
            self:initDraw()
        end
        warTaleVoApi:showZGShopDialog(self.layerNum+1,callBack)
    end
    local zgSp = G_addSp(bkg1, ccp(G_getLS(478, 500) ,otherBtnY), "warTale_btn_zg.png", {anchorCcp=ccp(0.5,0.5),callFun=showZGShop,layerNum=self.layerNum,touchNum=11})
    G_addOneEff(zgSp, ccp(G_getW(zgSp)/2, G_getH(zgSp)/2), 9, "warTale_giftEff_", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,childNum=3})
    self.zgRedP = G_addSp(zgSp, ccp(G_getW(zgSp),G_getH(zgSp)), "newNumBg.png", {scale=0.8,childNum=3,anchorCcp=ccp(0,1)})
    local zgStr = getlocal("activity_shareHappiness_sub2_gift")
    if G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008"  or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" 
    or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
        zgStr = getlocal("buy")
    end
    G_addWrapLb(zgSp, ccp(G_getW(zgSp)/2, -2), zgStr, G_getLS(20, 16), G_getW(zgSp)+80,{lbType = "center",anchorCcp = ccp(0.5, 1),childNum=1,fColor=ccc3(77,78,79)})

    if warTaleVoApi:getZKState() == 2 or (warTaleVoApi:checkHasRewardByGiftId(1) or warTaleVoApi:checkHasRewardByGiftId(2)) then
        self.zgRedP:setVisible(true)
    else
        self.zgRedP:setVisible(false)
        -- showZGShop()
    end
    
    self.dBtn = {{},{},{},{},{},{}}
    self.subTaleRedPointTb = {}
    self.needRefreshList = {0,0,0,0}
    local function showDetail(idx)
        if idx == nil or warTaleVoApi:getSubTaleIsUnlocked(idx) == true then
            if self.aniFlag == false then
                local function setAniFlagTrue()
                    self.aniFlag = true
                    self.curSel = idx
                    self:playBtnAni(self.curSel)
                    -- self:initStat()
                end
                local function setAniFlagFalse()
                    self.aniFlag = false
                end
                local function callFunc()
                    if idx then
                        local function callBack()
                            self:initStat()
                            self:initDraw()
                            self:refreshSubTaleRP()
                        end
                        warTaleVoApi:showSubTaleDialog(idx,self.layerNum+1,callBack)
                    end
                end
                local totalTime = {2,1,32/30,1}
                local callFunc1 = CCCallFunc:create(setAniFlagTrue)
                local delay1 = CCDelayTime:create(1/3)
                local callFunc2 = CCCallFunc:create(callFunc)
                local delay2 = CCDelayTime:create((idx and totalTime[idx] or 2)-1/3)
                local callFunc3 = CCCallFunc:create(setAniFlagFalse)
                local acArr = CCArray:create()
                acArr:addObject(callFunc2)
                acArr:addObject(callFunc1)
                acArr:addObject(delay1)
                -- acArr:addObject(callFunc2)
                acArr:addObject(delay2)
                acArr:addObject(callFunc3)
                local seq = CCSequence:create(acArr)
                self.bgLayer:runAction(seq)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb3",{cfg.Tree[idx].need}), 30)
        end
        
    end
    local posTb = {ccp(0,G_getH(bkg1)),ccp(G_SW,G_getH(bkg1)),ccp(0,G_getH(bkg1)-560),ccp(G_SW-192,G_getH(bkg1)-560)}
    local nameLbPosTb = {ccp(65,G_getH(bkg1)-200),ccp(G_SW-65,G_getH(bkg1)-200),ccp(65,G_getH(bkg1)-555),ccp(G_SW-65,G_getH(bkg1)-555)}
    local anchorTb = {ccp(0,1),ccp(1,1),ccp(0,0),ccp(0,0)}
    local lbWidth = 85
    for i = 1, 4, 1 do
        local function show1()
            -- if self.needRefreshList[i] == 1 then
            --     for ii = 1, warTaleVoApi:getQuaNum(), 1 do
            --         warTaleVoApi:refreshCarList(i,ii)
            --     end
            --     self.needRefreshList[i] = 0
            -- end
            showDetail(i)
        end
        self.dBtn[i][1] = G_addSp(bkg1, posTb[i], "warTale_btn_T"..i..".png", {scale=1,anchorCcp=anchorTb[i],callFun=show1,layerNum=self.layerNum,touchNum=5})
        -- self.dBtn[i][2] = G_addSp(bkg1, posTb[i], "warTale_btn_T"..i..".png", {scale=1,anchorCcp=anchorTb[i]})

        local subNameBg = G_addSp(bkg1, nameLbPosTb[i], "warTale_subNameBg.png", {childNum=4, scale=1,anchorCcp=ccp(0.5, 0.5)})
        G_addWrapLb(subNameBg, getCenterPoint(subNameBg), getlocal("warTale_subName"..i), G_getLS(20, 18), G_getW(subNameBg)-10,{lbType = "center",anchorCcp = ccp(0.5, 0.5),childNum=1})
        self.subTaleRedPointTb[i] = G_addSp(subNameBg, ccp(G_getW(subNameBg)/2+30,G_getH(subNameBg)), "newNumBg.png", {scale=0.8,childNum=2,anchorCcp=ccp(0.5,0.5)})
        self.subTaleRedPointTb[i]:setVisible(false)
    end

    -- 刷新子传记红点展示
    self:refreshSubTaleRP()

    -- 飞机的螺旋桨
    self.propeller = G_addSp(self.dBtn[3][1], ccp(120,235), "warTale_planeEff_1.png", {anchorCcp=ccp(0.5,0.5), scale=2})
    -- 望远镜上的光效
    self.telGlowSp = G_addSp(self.dBtn[4][1], ccp(75, 57), "warTale_telGlow.png", {anchorCcp=ccp(0.5,0.5), scale=2, opacity=0})

    self.curSel = nil
    self.aniFlag = false
    self.dAniFlag = true --默认播放抽卡动画

    local iPadPosY = 150

    -- 关卡
    local function clickLevel()
        local function closeCallFunc()
            self:initDraw()
        end
        warTaleVoApi:showLevelDialog(self.layerNum+1, self, closeCallFunc)
        -- self:close()
    end
    local levelSp = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-100, G_SH-837), "", "warTale_btn_st.png", "warTale_btn_st.png", clickLevel, {childNum=3,anchorCcp=ccp(0,0)})
    self.dBtn[5][1] = levelSp
    local levelNameBg = G_addSp(bkg1, ccp(G_SW-40, G_getH(bkg1)-787), "warTale_subNameBg.png", {childNum=4, scale=1,anchorCcp=ccp(0.5, 0.5)})
    local tempNameLb = G_addLb(levelNameBg, getCenterPoint(levelNameBg), getlocal("RankScene_star"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)})

    self.redPoint = G_addSp(tempNameLb, ccp(G_getW(tempNameLb),G_getH(tempNameLb)), "newNumBg.png", {scale=0.8,childNum=9,anchorCcp=ccp(0.5,0.5)})
    self.redPoint:setVisible(false)

    -- 商店
    local function clickShop()
        warTaleVoApi:showShopDialog(self.layerNum+1)
    end
    local btnMarket = G_addBtn(self.bgLayer, self.layerNum, ccp(110, G_SH-837), "", "warTale_btn_shop.png", "warTale_btn_shop.png", clickShop, {childNum=3,anchorCcp=ccp(1,0)})
    local shopNameBg = G_addSp(bkg1, ccp(42, G_getH(bkg1)-787), "warTale_subNameBg.png", {childNum=4, scale=1,anchorCcp=ccp(0.5, 0.5)})
    G_addWrapLb(shopNameBg, getCenterPoint(shopNameBg), getlocal("market"), G_getLS(20, 18), G_getW(shopNameBg)-10,{lbType = "center",anchorCcp = ccp(0.5, 0.5)})
    self.dBtn[6][1] = btnMarket

    self.pointerSp = G_addSp(self.dBtn[6][1], ccp(100, 70), "warTale_shopEffSp1.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.shopGlowSp = G_addSp(self.dBtn[6][1], ccp(100, 70), "warTale_shopEffSp2.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=2})
    self.shopGlowSp:setOpacity(0.1*255)
    -- 属性总览按钮
    local function showTvalue()
        warTaleVoApi:showTvalueDialog(self.layerNum+1)
    end
    local spOverview = G_addSp(bkg1, ccp(310,G_getH(bkg1)-487), "warTale_buffView.png", {anchorCcp=ccp(1, 0.5),childNum=10,callFun=showTvalue,layerNum=self.layerNum,touchNum=5})
    G_addLb(spOverview, ccp(53,G_getH(spOverview)/2), getlocal("world_war_sub_title21"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)})
    G_addScale9Sp(bkg1, ccp(G_SW/2,G_getH(bkg1)-294), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(200,240), {opacity=0,anchorCcp=ccp(0.5,0.5),childNum=10,callFun=showTvalue,layerNum=self.layerNum,touchNum=5})

    self:initStat()
    self:initDraw()

    -- 引导部分
    if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 168) then
        otherGuideMgr:toNextStep()
    elseif(otherGuideMgr:checkGuide(161)==false)then
        otherGuideMgr:showGuide(161)
	end

    if otherGuideMgr and otherGuideMgr.isGuiding then
    else
        showDetail(self.curSel)
    end

    if warTaleVoApi:getZKState() ~= 2 and self.taskType and self.taskType == "mee" then
		showZGShop()
    elseif warTaleVoApi:getZKState() ~= 2 and self.taskType and (self.taskType == "meg") then
        warTaleVoApi:showShopDialog(self.layerNum+1)
    elseif warTaleVoApi:getZKState() ~= 2 and self.taskType and (self.taskType == "meh") then
        warTaleVoApi:showShopDialog(self.layerNum+1,2)
	end
end

function warTaleDialog:refreshSubTaleRP()
    for i = 1, 4, 1 do
        local hasItemCanUnlock = warTaleVoApi:hasCanUnlockItem(i) -- 有可以激活的条目
        local hasTaleR = warTaleVoApi:checkHasSubTaleR(i) -- 有可以领取的传记奖励
        local taleUnlockFlag = warTaleVoApi:getSubTaleIsUnlocked(i)

        self.subTaleRedPointTb[i]:setVisible(taleUnlockFlag == true and (hasItemCanUnlock == true or hasTaleR == true))
    end
end

-- 入口上的动画
function warTaleDialog:playBtnAni(idx,isRandom)
    if isRandom == nil then
        -- for k, v in pairs(self.dBtn) do
        --     if k ~= idx then
        --         v[2]:setVisible(false)
        --     else
        --         v[2]:setVisible(true)
        --     end
        -- end
    end

    local function playFade(sp)
        local fade1 = CCFadeIn:create(0.4)
        local delay = CCDelayTime:create(1.2)
        local fade2 = CCFadeOut:create(0.4)

        sp:runAction(G_getActionSequence({fade1, delay, fade2}))
    end

    local isOne = true
    local function play1() -- 领地
        local parent = self.dBtn[1][1]
        local playTb={1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
        local enterSp = G_addOneEff(parent, ccp(0, G_getH(parent)+12), 20, "warTale_landEff_", {anchorCcp=ccp(0, 1),delay=0.1,startIdx=1,isblend=false,scale=1,isOne=isOne,playTb=playTb})
        playFade(enterSp)
    end

    local function play2() -- 领袖
        local parent = self.dBtn[2][1]
        local playTb={1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
        local enterSp = G_addOneEff(parent, ccp(G_getW(parent),G_getH(parent)+20), 20, "warTale_capEff_", {delay=0.1,startIdx=1,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=isOne,playTb=playTb,anchorCcp=ccp(1, 1)})
        playFade(enterSp)
    end

    local function play3() -- 制空
        local function callFunc1()
            self.propeller:setOpacity(0)
            local parent = self.propeller
            local playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15}
            local enterSp = G_addOneEff(parent, ccp(G_getW(parent)/2,G_getH(parent)/2), 30, "warTale_planeEff_", {delay=1/30,startIdx=1,isblend=false,scale=1,isOne=isOne,playTb=playTb})
            playFade(enterSp)
        end
        local function callFunc2()
            self.propeller:setOpacity(255)
        end
        local callFunc1 = CCCallFunc:create(callFunc1)
        local delay1 = CCDelayTime:create(33/30)
        local callFunc2 = CCCallFunc:create(callFunc2)
        local acArr1 = CCArray:create()
        acArr1:addObject(callFunc1)
        acArr1:addObject(delay1)
        acArr1:addObject(callFunc2)
        local seq1 = CCSequence:create(acArr1)
        self.propeller:runAction(seq1)
    end

    local function play4() -- 未来
        local parent = self.dBtn[4][1]
        -- 序列帧
        local playTb={1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
        local enterSp = G_addOneEff(parent, ccp(-30, 0), 20, "warTale_telEff_", {delay=0.1,startIdx=1,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=isOne,anchorCcp=ccp(0, 0),playTb=playTb})
        playFade(enterSp)
        -- glow
        local effSpeed = 1/30
        if self.telGlowSp then
            local fade1 = CCFadeTo:create(effSpeed*5, 255*0.25)
            local fade2 = CCFadeTo:create(effSpeed*10, 0)
            local fade3 = CCFadeTo:create(effSpeed*10, 255)
            local fade4 = CCFadeTo:create(effSpeed*25, 0)
            self.telGlowSp:runAction(G_getActionSequence({fade1, fade2, fade3, fade4}))
        end
    end

    local function play5() -- 商店
        local parent = self.dBtn[6][1]
        local effSpeed = 1/30
        -- 指针
        if self.pointerSp then
            local rot1 = CCRotateBy:create(effSpeed*10,-10)
            local rot2 = CCRotateBy:create(effSpeed*10, 5)
            local rot3 = CCRotateBy:create(effSpeed*40, 360)
            self.pointerSp:runAction(G_getActionSequence({rot1, rot2, rot3}))
        end

        -- glow
        if self.shopGlowSp then
            G_setBlendFunc(self.shopGlowSp, GL_SRC_ALPHA, GL_ONE)
            local fade1 = CCFadeTo:create(effSpeed*15, 255)
            local fade2 = CCFadeTo:create(effSpeed*15, 0.1*255)
            local fade3 = CCFadeTo:create(effSpeed*15, 255)
            local fade4 = CCFadeTo:create(effSpeed*15, 0.1*255)
            self.shopGlowSp:runAction(G_getActionSequence({fade1, fade2, fade3, fade4}))
        end
    end

    local function play6() -- 关卡
        local parent = self.dBtn[5][1]
        local playTb={1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
        local enterSp1 = G_addOneEff(parent, ccp(G_getW(parent)-55, G_getH(parent)/2), 20, "warTale_levelEff1_", {delay=0.1,startIdx=1,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=isOne,anchorCcp=ccp(1, 0.5),playTb=playTb,childNum=2})
        local enterSp2 = G_addOneEff(parent, ccp(G_getW(parent)-55, G_getH(parent)/2), 20, "warTale_levelEff2_", {delay=0.1,startIdx=1,isblend=false,scale=2,isOne=isOne,anchorCcp=ccp(1, 0.5),playTb=playTb,childNum=1})
        playFade(enterSp1)
        playFade(enterSp2)
    end

    if idx == 1 then
        play1()
    elseif idx == 2 then
        play2()
    elseif idx == 3 then
        play3()
    elseif idx == 4 then
        play4()
    elseif idx == 5 then
        play5()
    elseif idx == 6 then
        play6()
    -- else
    --     play1()
    --     play2()
    --     play3()
    --     play4()
    --     play5()
    --     play6()
    end
end

function warTaleDialog:initStat()
    if self ~= nil and self.statBg ~= nil then
		self.statBg:removeFromParentAndCleanup(true)
		self.statBg = nil
	end

	self.statBg = CCNode:create()
	self.statBg:setPosition(0,0)
	self.bgLayer:addChild(self.statBg,3)

    local scoreLb = G_addLb(self.statBg, ccp(G_SW/2-10, G_SH-224), getlocal("warTale_tScoreLb1",{warTaleVoApi:getTotalScore()}), G_getLS(20, 18), { bold = true,  anchorCcp = ccp(0.5, 0.5), fColor = ccc3(163,95,15) })
    G_addSp(self.statBg, ccp(G_SW/2+G_getW(scoreLb)/2,scoreLb:getPositionY()), "warTale_star0.png", {anchorCcp=ccp(0,0.5)})

    local lineAnchorTb = {ccp(0,0.5),ccp(0,0.5),ccp(0,0.5),ccp(0,0.5),ccp(1,0.5),ccp(1,0.5),ccp(1,0.5),ccp(1,0.5)}
    local statLbPosTb = {ccp(G_SW/2+130,G_SH-331),ccp(G_SW/2+165,G_SH-336),ccp(G_SW/2+165,G_SH-410),ccp(G_SW/2+130,G_SH-460),ccp(G_SW/2-130,G_SH-460),ccp(G_SW/2-165,G_SH-410),ccp(G_SW/2-165,G_SH-336),ccp(G_SW/2-130,G_SH-331)}
    
    local statLbPosTb = {ccp(G_SW/2+130,G_SH-287),ccp(G_SW/2+165,G_SH-336),ccp(G_SW/2+165,G_SH-410),ccp(G_SW/2+130,G_SH-460),ccp(G_SW/2-130,G_SH-460),ccp(G_SW/2-165,G_SH-410),ccp(G_SW/2-165,G_SH-336),ccp(G_SW/2-130,G_SH-287)}
    local statTextTb = {getlocal("tankBlood"),getlocal("help5_t2_t15"),getlocal("help5_t2_t13"),getlocal("superEquip_attUp_armor"),getlocal("superEquip_attUp_arp"),getlocal("help5_t2_t12"),getlocal("help5_t2_t14"),getlocal("tankAtk"),}
    local skvTb = {"life","decritical","avoid","armor","arp","accurate","critical","dmg",}
    local proRotateTb = {-22.5+45*7,-22.5,-22.5+45*1,-22.5+45*2,-22.5+45*3,-22.5+45*4,-22.5+45*5,-22.5+45*6}
    for i = 1, 8, 1 do --右上角开始顺时针
        -- 属性背景
        G_addSp(self.statBg, statLbPosTb[i], "warTale_statBg.png", {scale=1,childNum = 2, anchorCcp = ccp(0.5,0.5)})
        local temp1 = G_addLb(self.statBg, statLbPosTb[i], statTextTb[i]..": ", G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5)})
        local temp2 = G_addLb(self.statBg, statLbPosTb[i], G_keepAttributeValue(skvTb[i], warTaleVoApi:getStatAddValueFromServer(nil,skvTb[i])[1], 2, true, true), G_getLS(20, 18), {childNum = 3, anchorCcp = ccp(0, 0.5)})
        temp1:setPositionX(statLbPosTb[i].x - (G_getW(temp1) + G_getW(temp2))/2)
        temp2:setPositionX(statLbPosTb[i].x - (G_getW(temp1) + G_getW(temp2))/2 + G_getW(temp1))

        local proTb = {{3,60},{30,70},{75,80}}
        local statProgress = AddProgramTimer(self.statBg, ccp(G_SW/2,G_SH-375), i*10+1, i*10+2, "", nil, "warTale_statPer.png", i*10+3, scaleX, scaleY, barOpacity, changeRage, labelSize, barPos, 4, newMidPoint,bgzOrder)
        statProgress:setPercentage(0)
        statProgress:setAnchorPoint(ccp(0,0.5))
        statProgress:setRotation(proRotateTb[i])
        local cur = warTaleVoApi:getStatAddValueFromServer(nil,skvTb[i])[2]
        local total = 100
        if cur > 0 and cur <= proTb[1][1] then -- <= 3%
            statProgress:setPercentage(proTb[1][2]*cur/proTb[1][1])
        elseif cur > proTb[1][1] and cur <= proTb[2][1] then -- 3% ~ 30%
            statProgress:setPercentage(proTb[1][2] + (proTb[2][2]-proTb[1][2])*(cur-proTb[1][1])/(proTb[2][1]-proTb[1][1]))
        elseif cur > proTb[2][1] and cur <= proTb[3][1] then -- 30% ~ 75%
            statProgress:setPercentage(proTb[2][2] + (proTb[3][2]-proTb[2][2])*(cur-proTb[2][1])/(proTb[3][1]-proTb[2][1]))
        elseif cur > proTb[3][1] then -- > 75%
            statProgress:setPercentage(proTb[3][2] + (100-proTb[3][2])*(cur-proTb[3][1])/(total-proTb[3][1]))
        end
    end
end

function warTaleDialog:initDraw()
    if self.zgRedP then
        if warTaleVoApi:getZKState() == 2 or (warTaleVoApi:checkHasRewardByGiftId(1) or warTaleVoApi:checkHasRewardByGiftId(2)) then
            self.zgRedP:setVisible(true)
        else
            self.zgRedP:setVisible(false)
        end
    end

    if self ~= nil and self.drawBg ~= nil and tolua.cast(self.drawBg, "CCNode") then
		self.drawBg:removeFromParentAndCleanup(true)
		self.drawBg = nil
	end

	self.drawBg = CCNode:create()
	self.drawBg:setPosition(0,0)
	self.bgLayer:addChild(self.drawBg,3)

    -- 奖励展示标题
    G_addLb(self.drawBg, ccp(G_SW/2-110, G_SH-690), getlocal("ac_jjhd_award"), G_getLS(24, 18), {childNum=1,anchorCcp = ccp(0.5, 0.5),fColor = ccc3(45,39,31)})

    local cfg = warTaleVoApi:getCfg()
    local vo = warTaleVoApi:getVo()

    -- 获得额外奖励的剩余抽奖次数
    local numLbY = G_is5x(G_SH-1065, G_SH-630)
    G_addWrapLb(self.drawBg, ccp(G_SW/2,numLbY), getlocal("warTale_lb25",{cfg.extraN-vo.lNum}), G_getLS(18, 16), G_SW-120,{childNum=1,anchorCcp = ccp(0.5, 0.5),lbType = "center",fColor = ccc3(0,0,0)})

    local temp = {}
    if vo.xyList then
        temp[vo.xyList] = 1
        self.xyItem = FormatItem({me=temp})[1]
    end
    local showItem = (warTaleVoApi:getOptDrawIsUnlocked() == true) and FormatItem(cfg.cxyPool[warTaleVoApi:getDrawPool()][1], nil, true) or FormatItem(cfg.cptPool[warTaleVoApi:getDrawPool()][1], nil, true)
    local mulTime = 5 --五连抽

    local firstItemPos = ccp(165,G_SH-774)
    local itemBgPosTb = {ccp(268,G_SH-774),ccp(380,G_SH-774),ccp(488,G_SH-774),ccp(165,G_SH-880),ccp(268,G_SH-880),ccp(380,G_SH-880),ccp(488,G_SH-880),}
    if G_is5x(1, 2) == 2 then
        firstItemPos = ccp(165,G_SH-760)
        itemBgPosTb = {ccp(268,G_SH-760),ccp(380,G_SH-760),ccp(488,G_SH-760),ccp(165,G_SH-835),ccp(268,G_SH-835),ccp(380,G_SH-835),ccp(488,G_SH-835),}
    end
    local function showXyList()
        local function callBack(param)
            vo.xyList = param.key
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    warTaleVoApi:updateData(sData.data)
                    self:initDraw()
                end
            end	
            socketHelper:warTaleSetXY(param.key,socketCallback)
        end
        warTaleVoApi:showXylistDialog(self.layerNum+1,callBack)
    end
    local bgW = G_is5x(75, 50)
    local xyBg = G_addSp(self.drawBg, firstItemPos, "iconBg_orange.png", {anchorCcp=ccp(0.5,0.5),childNum=1,callFun=showXyList,layerNum=self.layerNum,touchNum=8})
    xyBg:setScale(bgW/G_getW(xyBg))

    if self.xyItem == nil then
        G_addSp(self.drawBg, firstItemPos, "adj_icon_add.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
    else
        xyBg:setOpacity(0)
        -- G_addItem(self.drawBg, self.layerNum, , , , {anchorCcp=ccp(0.5,0.5),touchNum=1,childNum=2})

        local itemIcon = G_getItemIcon(self.xyItem, bgW, true, self.layerNum)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-1)
        itemIcon:setAnchorPoint(ccp(0.5, 0.5))
        itemIcon:setPosition(firstItemPos)
        self.drawBg:addChild(itemIcon, 2)

        local itemNumLb = G_addLb(self.drawBg, ccp(itemIcon:getPositionX()+bgW/2-5,itemIcon:getPositionY()-bgW/2+5), "x"..self.xyItem.num, 20, {anchorCcp = ccp(1, 0),childNum=3})
    end
    if warTaleVoApi:getOptDrawIsUnlocked() == false then
        local function showHint()
            local temp,idx = warTaleVoApi:getOptDrawIsUnlocked()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb34", {getlocal("warTale_subName"..idx)}), 30)
        end
        G_addScale9Sp(self.drawBg, firstItemPos, "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(bgW, bgW), {anchorCcp=ccp(0.5,0.5),childNum=3,callFun=showHint,layerNum=self.layerNum,touchNum=9})
        G_addSp(self.drawBg, firstItemPos, "newUI_lock.png", {anchorCcp=ccp(0.5,0.5),childNum=4})
    end

    for i = 1, 7, 1 do
        local proTb = cfg.cptPool[1][2][1]
        local pIdx = i
        if warTaleVoApi:getOptDrawIsUnlocked() == true then
            proTb = cfg.cxyPool[warTaleVoApi:getDrawPool()][2][1]
            pIdx = i+1
        end
        local itemBg = G_addSp(self.drawBg, itemBgPosTb[i], "iconBg_gray.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        if showItem[i] then
            itemBg:setOpacity(0)
            local itemIcon = G_getItemIcon(showItem[i], bgW, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            itemIcon:setPosition(getCenterPoint(itemBg))
            itemBg:addChild(itemIcon, 2)

            local itemNumLb = G_addLb(itemBg, ccp(itemIcon:getPositionX()+bgW/2-5,itemIcon:getPositionY()-bgW/2+5), "x"..showItem[i].num, 20, {anchorCcp = ccp(1, 0),childNum=3})

            -- 一个百分比
            G_addLb(itemBg, ccp(G_getW(itemBg)/2,itemIcon:getPositionY()-bgW/2), proTb[pIdx].."%", 20, {anchorCcp = ccp(0.5, 1),childNum=4,fColor = ccc3(45,39,31)})
        end
    end
    if warTaleVoApi:getOptDrawIsUnlocked() == true then
        G_addLb(self.drawBg, ccp(firstItemPos.x,firstItemPos.y-bgW/2-2), cfg.cxyPool[warTaleVoApi:getDrawPool()][2][1][1].."%", 20, {anchorCcp = ccp(0.5, 1),childNum=5,fColor = ccc3(45,39,31)})
    end

    -- 抽奖按钮
    local drawBtnY = G_is5x(G_SH-1013, 25)
    local function draw(num)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local tempNum = num
        if num > 1 then
            local tepNum = self:getZjbpCost()
            if tepNum then
                tempNum = tepNum
            end
          
        end
        if warTaleVoApi:checkDrawCost(tempNum) == true then
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then                
                    bagVoApi:useItemNumId(FormatItem(warTaleVoApi:getCfg().cs)[1].id,tempNum)
                    warTaleVoApi:updateData(sData.data)
                    self:initDraw()
                    if self.dAniFlag == true then
                        local reward = {}
                        local addReward = {}
                        local totalReward = {}
                        local indexI = 1
                        for k, v in pairs(sData.data.reward) do
                            for kk, vv in pairs(v) do
                                for kkk, vvv in pairs(vv) do
                                    local temp = {}
                                    temp[kkk] = vvv
                                    temp.index = indexI
                                    indexI = indexI + 1
                                    if totalReward[kk] == nil then
                                        totalReward[kk] = {}
                                    end
                                    table.insert(totalReward[kk],temp)
                                    if k <= num then
                                        if reward[kk] == nil then
                                            reward[kk] = {}
                                        end
                                        table.insert(reward[kk],temp)
                                    end
                                    if k > num then
                                        if addReward[kk] == nil then
                                            addReward[kk] = {}
                                        end
                                        table.insert(addReward[kk],temp)
                                    end
                                    if string.sub(kkk,1,1) == "c" then
                                        self.needRefreshList[tonumber(string.sub(kkk,2,2))] = 1
                                    end
                                end
                            end
                        end
                        self:showAniP1(reward,addReward,totalReward)
                    else
                        FormatItem2(sData.data.reward,true,true)
                    end

                    self:refreshSubTaleRP()

                    G_dadian2("zzzj_draw",num)
                end
            end	
            if self.xyItem == nil and warTaleVoApi:getOptDrawIsUnlocked() == true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warTale_lb16"), 30)
            else
                socketHelper:warTaleLottery(num,socketCallback)
            end
        else--提示道具不足 打开直购界面
            local function showZGShop()
                local function callBack()
                    self:initDraw()
                end
                warTaleVoApi:showZGShopDialog(self.layerNum+1,callBack)
            end
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_newTech_pNotEnought"), 30)
            showZGShop()
        end
    end
    local function sinD()
        draw(1)
    end
    local function mutD()
        draw(mulTime)
    end
    local sBtn = G_addBtn(self.drawBg, self.layerNum, ccp(G_SW/2-140,drawBtnY), getlocal("warTale_Dbtn_lb1",{1}), "warTale_btn_lottery.png", "warTale_btn_lottery.png", sinD, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=9,lbTag=74751})
    local mBtn = G_addBtn(self.drawBg, self.layerNum, ccp(G_SW/2+140,drawBtnY), getlocal("warTale_Dbtn_lb1",{5}), "warTale_btn_lottery.png", "warTale_btn_lottery.png", mutD, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=9,lbTag=74751})

    -- 道具消耗以及拥有数量
    local nodeY = G_getH(sBtn) + 15
    local drawProp, pOwnNum = warTaleVoApi:getDrawPropInfo()
    local iconSize = 40

    local function addCostNode(parent, drawNum)
         -- 多抽消耗  --如果传记比拼活动开启中 5连抽可以减少消耗道具
        if drawNum > 1 then
            local tepNum = self:getZjbpCost()
            if tepNum then
                drawNum = tepNum
            end
        end
        local nodeW = 0

        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        parent:addChild(costNode, 3)
    
        local drawIcon = G_getItemIcon(drawProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        drawIcon:setTouchPriority(-(self.layerNum-1)*20-2)
        drawIcon:setAnchorPoint(ccp(0, 0.5))
        drawIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(drawIcon, 2)
        nodeW = nodeW + iconSize + 5
    
        local needLb = G_addLb(costNode, ccp(nodeW, 0), "x"..getlocal("ac_redbagback_lb3", {pOwnNum, drawNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
        nodeW = nodeW + G_getW(needLb)
        if drawNum > pOwnNum then
            needLb:setColor(G_notOwnedColor)
        end
    
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(parent)/2, G_getH(parent)+20))
    end

    -- 单抽消耗
    addCostNode(sBtn, 1)
    addCostNode(mBtn, mulTime)


    -- if G_is5x(0,1) == 1 then
    --     G_addItem(self.drawBg, self.layerNum, ccp(G_SW/2-108,G_SH-910), 30, FormatItem(warTaleVoApi:getCfg().cs)[1], {anchorCcp=ccp(1,0.5),touchNum=1})
    --     G_addLb(self.drawBg, ccp(G_SW/2-102,G_SH-910), "x1", 18, {childNum=1,anchorCcp = ccp(0, 0.5),fColor = ccc3(45,39,31)})
    --     G_addItem(self.drawBg, self.layerNum, ccp(G_SW/2+110,G_SH-910), 30, FormatItem(warTaleVoApi:getCfg().cs)[1], {anchorCcp=ccp(1,0.5),touchNum=1})
    --     G_addLb(self.drawBg, ccp(G_SW/2+113,G_SH-910), "x"..mulTime, 18, {childNum=1,anchorCcp = ccp(0, 0.5),fColor = ccc3(45,39,31)})

    --     local templb = G_addLb(self.drawBg, ccp(G_SW-22,G_SH-800), ":"..bagVoApi:getItemNumId(tonumber(RemoveFirstChar(FormatItem(warTaleVoApi:getCfg().cs)[1].key))), 20, {childNum=1,anchorCcp = ccp(1, 0.5),fColor = ccc3(45,39,31)})
    --     G_addItem(templb, self.layerNum, ccp(-5,G_getH(templb)/2), 30, FormatItem(warTaleVoApi:getCfg().cs)[1], {anchorCcp=ccp(1,0.5),touchNum=1})
    -- else
    --     G_addItem(self.drawBg, self.layerNum, ccp(G_SW/2-108,G_SH-994), 40, FormatItem(warTaleVoApi:getCfg().cs)[1], {anchorCcp=ccp(1,0.5),touchNum=1})
    --     G_addLb(self.drawBg, ccp(G_SW/2-102,G_SH-994), "x1", 22, {childNum=1,anchorCcp = ccp(0, 0.5),fColor = ccc3(45,39,31)})
    --     G_addItem(self.drawBg, self.layerNum, ccp(G_SW/2+102,G_SH-994), 40, FormatItem(warTaleVoApi:getCfg().cs)[1], {anchorCcp=ccp(1,0.5),touchNum=1})
    --     G_addLb(self.drawBg, ccp(G_SW/2+108,G_SH-994), "x"..mulTime, 22, {childNum=1,anchorCcp = ccp(0, 0.5),fColor = ccc3(45,39,31)})

    --     local templb = G_addLb(self.drawBg, ccp(G_SW/2-10,G_SH-1030), getlocal("youhua_useHase",{bagVoApi:getItemNumId(tonumber(RemoveFirstChar(FormatItem(warTaleVoApi:getCfg().cs)[1].key)))}), G_getLS(20, 18), {childNum=1,anchorCcp = ccp(0.5, 0.5),fColor = ccc3(45,39,31)})
    --     G_addItem(templb, self.layerNum, ccp(G_getW(templb)+5,G_getH(templb)/2), 30, FormatItem(warTaleVoApi:getCfg().cs)[1], {anchorCcp=ccp(0,0.5),touchNum=1})
    -- end
end

function warTaleDialog:tick()
    self.randomT = self.randomT + 1
    if self.randomT > 5 then
        self.randomT = 0
        self:playBtnAni(self.randomC,true)
        self.randomC = self.randomC + 1
        if self.randomC > 6 then
            self.randomC = 1
        end
    end
    if self.redPoint then
        local vo = warTaleVoApi:getVo()
        if vo.stuTimes > 0 then
            self.redPoint:setVisible(true)
        else
            self.redPoint:setVisible(false)
        end
    end
end

function warTaleDialog:getZjbpCost()
    local num
    local vo = activityVoApi:getActivityVo("zjbp")
    if vo and activityVoApi:isStart(vo) then
        if acZjbpVoApi:acIsStop()==false then
            num = vo.acCfg.cost
        end
    end
    return num
end

function warTaleDialog:showAniP1(reward,addReward,totalReward)
    if self ~= nil and self.aniNode1 ~= nil then
        self.aniNode1:stopAllActions()
		self.aniNode1:removeFromParentAndCleanup(true)
		self.aniNode1 = nil
	end
    self.aniNode1 = CCNode:create()
	self.aniNode1:setPosition(0,0)
	self.bgLayer:addChild(self.aniNode1,9)

    local blackBg = G_addScale9Sp(self.aniNode1, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0,0), opacity = 0, touchNum = 5,layerNum=self.layerNum+1,childNum=0})
    local function openBag()
        self:showAniP2(reward,addReward,totalReward)
        self.aniNode1:removeFromParentAndCleanup(true)
        self.aniNode1 = nil
    end
    local bag = G_addSp(self.aniNode1, ccp(G_SW/2,G_SH/2), "warTaleAni_bag.png", {touchNum = 6,layerNum=self.layerNum+1,anchorCcp = ccp(0.5,0.5),opacity = 0,childNum=0,callFun=openBag,scale=2})
    local bagGlow = G_addSp(bag, ccp(G_getW(bag)/2-6,G_getH(bag)/2-37), "warTaleAni_glow.png", {anchorCcp = ccp(0.5,0.5)})
    local lbClick = G_addLb(bag, ccp(G_getW(bag)/2-17,G_getH(bag)/2-85), getlocal("warTale_lb26"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5),fColor=ccc3(255,255,255)})
    
    lbClick:setRotation(6)
    local function addFade(sp)
        local fadeG1 = CCFadeTo:create(0.5, 55)
        local fadeG2 = CCFadeTo:create(0.5, 255)
        local seqG = CCSequence:createWithTwoActions(fadeG1, fadeG2)
        local repeatEverG = CCRepeatForever:create(seqG)
        sp:runAction(repeatEverG)
    end
    addFade(bagGlow)
    addFade(lbClick)


    -- 文字下面的转圈效果
    -- local glow1 = G_addSp(lbClick, getCenterPoint(lbClick), "warTale_turnSp1.png", {anchorCcp = ccp(0.5,0.5), childNum=-2})
    -- local glow2 = G_addSp(lbClick, getCenterPoint(lbClick), "warTale_turnSp2.png", {anchorCcp = ccp(0.5,0.5), childNum=-1})

    -- local rotateAc=CCRotateBy:create(2, 360)
    -- glow2:runAction(CCRepeatForever:create(rotateAc))

    -- local rotTime = 0.15
    -- lbClick:runAction(CCRepeatForever:create(G_getActionSequence({
    --     CCDelayTime:create(0.2),
    --     CCRotateTo:create(rotTime, 15),
    --     CCRotateTo:create(rotTime, -15), 
    --     CCRotateTo:create(rotTime, 10),
    --     CCRotateTo:create(rotTime, -10),
    --     CCRotateTo:create(rotTime, 0)
    -- })))

    bag:runAction(CCSpawn:createWithTwoActions(CCFadeTo:create(0.2, 255),CCScaleTo:create(0.2, 1)))
    blackBg:runAction(CCFadeTo:create(0.3, 200))
end

function warTaleDialog:showAniP2(reward,addReward,totalReward)
    if self ~= nil and self.aniNode2 ~= nil then
		self.aniNode2:removeFromParentAndCleanup(true)
		self.aniNode2 = nil
	end
    self.aniNode2 = CCNode:create()
	self.aniNode2:setPosition(0,0)
	self.bgLayer:addChild(self.aniNode2,9)

    local function endAni()
        self.aniNode2:stopAllActions()
        self.aniNode2:removeFromParentAndCleanup(true)
        self.aniNode2 = nil
        FormatItem2(totalReward,true,true)
    end
    local blackBg = G_addScale9Sp(self.aniNode2, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {callFun = endAni,anchorCcp = ccp(0,0), opacity = 200, touchNum = 6,layerNum=self.layerNum+1,childNum=0})
    local bag = G_addSp(self.aniNode2, ccp(G_SW/2,G_SH/2), "warTaleAni_bagOpen.png", {anchorCcp = ccp(0.5,0.5)})

    local function showPaperOut()
        G_addOneEff(bag, ccp(G_getW(bag)/2+30,G_getH(bag)/2+350), 4, "warTaleAni_paperOut_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=true})
    end
    local function showPaperInM()
        G_addOneEff(bag, ccp(G_getW(bag)/2-34,G_getH(bag)/2+145), 7, "warTaleAni_paperInM_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=true})
    end
    local function showPaperInL()
        G_addOneEff(bag, ccp(G_getW(bag)/2-43,G_getH(bag)/2+137), 7, "warTaleAni_paperInL_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=true})
    end
    local function showPaperInR()
        local pAni = G_addOneEff(bag, ccp(G_getW(bag)/2+47,G_getH(bag)/2+137), 7, "warTaleAni_paperInL_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=true})
        pAni:setFlipX(true)
    end
    local paper = G_addSp(bag, ccp(G_getW(bag)/2,G_getH(bag)/2), "warTaleAni_paper.png", {childNum=1,anchorCcp = ccp(0.5,0.5), opacity = 0})

    local fps = 30
    local waitTime = 1

    blackBg:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(90/fps+waitTime),CCFadeTo:create(15/fps, 0)))
    bag:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(90/fps+waitTime),CCFadeTo:create(15/fps, 0)))

    local callFunc1 = CCCallFunc:create(showPaperOut)
    local delay1 = CCDelayTime:create(5/fps)
    local callFunc2 = CCCallFunc:create(showPaperInL)
    local callFunc3 = CCCallFunc:create(showPaperInR)
    local callFunc4 = CCCallFunc:create(showPaperInM)
    local delay2 = CCDelayTime:create(4/fps)
    local acArr1 = CCArray:create()
    acArr1:addObject(callFunc1)
    acArr1:addObject(delay1)
    acArr1:addObject(callFunc1)
    acArr1:addObject(delay1)
    acArr1:addObject(callFunc1)
    acArr1:addObject(delay2)
    acArr1:addObject(callFunc2)
    acArr1:addObject(delay1)
    acArr1:addObject(callFunc3)
    acArr1:addObject(delay1)
    acArr1:addObject(callFunc4)
    self.aniNode2:runAction(CCSequence:create(acArr1))
    
    local function endAni2()
        FormatItem2(totalReward,true,false)
        self.aniNode2:stopAllActions()
        self.aniNode2:removeFromParentAndCleanup(true)
        self.aniNode2 = nil
    end
    local delayp1 = CCDelayTime:create(30/fps)
    local fadep1 = CCFadeTo:create(5/fps, 255)
    local delayp2 = CCDelayTime:create(55/fps+waitTime)
    local fadep2 = CCFadeTo:create(15/fps, 0)
    local delayp3 = CCDelayTime:create(10/fps)
    local callFuncp1 = CCCallFunc:create(endAni2)
    local acArrp = CCArray:create()
    acArrp:addObject(delayp1)
    acArrp:addObject(fadep1)
    acArrp:addObject(delayp2)
    acArrp:addObject(fadep2)
    acArrp:addObject(delayp3)
    acArrp:addObject(callFuncp1)
    paper:runAction(CCSequence:create(acArrp))

    local iconSize = 50

    if addReward and FormatItem(addReward) and FormatItem(addReward)[1] then
        local extraReward = FormatItem(addReward)[1]
        local addRewardBg = G_addSp(paper, ccp(G_getW(paper)/2,-0), "warTale_addRewardBg.png", {anchorCcp = ccp(0.5,1), opacity = 255})
        local itemBg = G_addSp(addRewardBg, ccp(G_getW(addRewardBg)/2+70,G_getH(addRewardBg)/2-10), "warTaleAni_itemBg.png", {anchorCcp = ccp(0.5,0.5), opacity = 0})
        G_addLb(addRewardBg, ccp(40,G_getH(addRewardBg)-28), getlocal("ac_zjzb_lb7"), G_getLS(18, 16), {childNum=4,anchorCcp = ccp(0, 0.5)})
        local function showGlow()
            local bgGlow = G_addOneEff(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), 9, "warTaleAni_cardIn_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,isOne=true})
        end
        local delayp1 = CCDelayTime:create(35/fps + (#FormatItem(reward)+1)*5/fps)
        local spwanp1 = CCSpawn:createWithTwoActions(CCMoveBy:create(10/fps, ccp(-70, 0)),CCFadeTo:create(10/fps, 255))
        local callFuncp1 = CCCallFunc:create(showGlow)
        local delayp2 = CCDelayTime:create(35/fps+waitTime)
        local fadep2 = CCFadeTo:create(15/fps, 0)
        local acArrp = CCArray:create()
        acArrp:addObject(delayp1)
        acArrp:addObject(spwanp1)
        acArrp:addObject(callFuncp1)
        acArrp:addObject(delayp2)
        acArrp:addObject(fadep2)
        itemBg:runAction(CCSequence:create(acArrp))

        local itemNameLb = G_addLb(itemBg, ccp(85,G_getH(itemBg)/2), extraReward.name, G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
        itemNameLb:setOpacity(0)
        itemNameLb:setColor(G_ColorWhite)
        local fadeLb1 = CCFadeTo:create(10/fps, 255)
        local acArrLb = CCArray:create()
        acArrLb:addObject(delayp1)
        acArrLb:addObject(fadeLb1)
        acArrLb:addObject(delayp2)
        acArrLb:addObject(fadep2)
        itemNameLb:runAction(CCSequence:create(acArrLb))

        local card, iconScale = G_getItemIcon(extraReward,50)
        card:setAnchorPoint(ccp(0, 0.5))
        card:setPosition(ccp(20,G_getH(itemBg)/2))
        local itemNum = G_addLb(card, ccp(G_getW(card)-5, 5), "x"..extraReward.num, G_getLS(20, 18)/iconScale, {childNum=2,anchorCcp = ccp(1, 0)})
        card:setVisible(false)

        itemBg:addChild(card, 1)
        local function showItem()
            card:setVisible(true)
        end
        local posTb = {ccp(50,G_SH/2+310),ccp(G_SW/2+210,G_SH/2+310),ccp(50,G_SH/2-150),ccp(G_SW/2+210,G_SH/2-150)}
        local posTb1 = {ccp(80,G_SH-150),ccp(G_SW-80,G_SH-153),ccp(80,G_SH-640),ccp(G_SW-80,G_SH-640)}

        local function showGlow()
            G_addOneEff(self.bgLayer, posTb1[tonumber(string.sub(extraReward.key,2,2))], 7, "warTaleAni_cardG_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=true})
            card:setVisible(false)
        end
        local function closeItem()
            card:setVisible(false)
        end
        local callFunci1 = CCCallFunc:create(showItem)
        local callFunci2 = CCCallFunc:create(showGlow)
        local callFunci3 = CCCallFunc:create(closeItem)
        if extraReward.eType == "c" and tonumber(string.sub(extraReward.key,2,2)) and ccpAdd(posTb[tonumber(string.sub(extraReward.key,2,2))],ccp(-150,-40)) then
            local moveToi1 = CCMoveTo:create(0.5, ccpAdd(posTb[tonumber(string.sub(extraReward.key,2,2))],ccp(-150,-40)));
            local acArri = CCArray:create()
            acArri:addObject(delayp1)
            acArri:addObject(callFunci1)
            acArri:addObject(delayp2)
            acArri:addObject(moveToi1)
            acArri:addObject(callFunci2)
            card:runAction(CCSequence:create(acArri))
        else
            local delayp3 = CCDelayTime:create(0.5+35/fps+waitTime)
            local acArri = CCArray:create()
            acArri:addObject(delayp1)
            acArri:addObject(callFunci1)
            acArri:addObject(delayp3)
            acArri:addObject(callFunci3)
            card:runAction(CCSequence:create(acArri))
        end
    end

    for k, v in pairs(FormatItem(reward)) do
        local itemBg = G_addSp(paper, ccp(G_getW(paper)/2+70,G_getH(paper)-120-100*(k-1)), "warTaleAni_itemBg.png", {anchorCcp = ccp(0.5,0.5), opacity = 0})

        local function showGlow()
            local bgGlow = G_addOneEff(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), 9, "warTaleAni_cardIn_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,isOne=true})
        end
        local delayp1 = CCDelayTime:create(35/fps + k*5/fps)
        local spwanp1 = CCSpawn:createWithTwoActions(CCMoveBy:create(10/fps, ccp(-70, 0)),CCFadeTo:create(10/fps, 255))
        local callFuncp1 = CCCallFunc:create(showGlow)
        local delayp2 = CCDelayTime:create(35/fps+waitTime)
        local fadep2 = CCFadeTo:create(15/fps, 0)
        local acArrp = CCArray:create()
        acArrp:addObject(delayp1)
        acArrp:addObject(spwanp1)
        acArrp:addObject(callFuncp1)
        acArrp:addObject(delayp2)
        acArrp:addObject(fadep2)
        itemBg:runAction(CCSequence:create(acArrp))

        local itemNameLb = G_addLb(itemBg, ccp(85,G_getH(itemBg)/2), v.name, G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
        itemNameLb:setColor(G_ColorWhite)
        itemNameLb:setOpacity(0)
        local fadeLb1 = CCFadeTo:create(10/fps, 255)
        local acArrLb = CCArray:create()
        acArrLb:addObject(delayp1)
        acArrLb:addObject(fadeLb1)
        acArrLb:addObject(delayp2)
        acArrLb:addObject(fadep2)
        itemNameLb:runAction(CCSequence:create(acArrLb))

        local card, iconScale = G_getItemIcon(v,50)
        card:setAnchorPoint(ccp(0, 0.5))
        card:setPosition(ccp(20,G_getH(itemBg)/2))
        card:setVisible(false)
        itemBg:addChild(card, 1)

        local itemNum = G_addLb(card, ccp(G_getW(card)-5, 5), "x"..v.num, G_getLS(20, 18)/iconScale, {childNum=2,anchorCcp = ccp(1, 0)})

        local function showItem()
            card:setVisible(true)
        end
        local posTb = {ccp(50,G_SH/2+310),ccp(G_SW/2+210,G_SH/2+310),ccp(50,G_SH/2-150),ccp(G_SW/2+210,G_SH/2-150)}
        local posTb1 = {ccp(80,G_SH-150),ccp(G_SW-80,G_SH-153),ccp(80,G_SH-640),ccp(G_SW-80,G_SH-640)}

        local function showGlow()
            G_addOneEff(self.bgLayer, posTb1[tonumber(string.sub(v.key,2,2))], 7, "warTaleAni_cardG_", {childNum=2,delay=0.1,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,isOne=true})
            card:setVisible(false)
        end
        local function closeItem()
            card:setVisible(false)
        end
        local callFunci1 = CCCallFunc:create(showItem)
        local callFunci2 = CCCallFunc:create(showGlow)
        local callFunci3 = CCCallFunc:create(closeItem)
        if v.eType == "c" and tonumber(string.sub(v.key,2,2)) and ccpAdd(posTb[tonumber(string.sub(v.key,2,2))],ccp(-150,-730+100*k)) then
            local moveToi1 = CCMoveTo:create(0.5, ccpAdd(posTb[tonumber(string.sub(v.key,2,2))],ccp(-150,-730+100*k)));
            local acArri = CCArray:create()
            acArri:addObject(delayp1)
            acArri:addObject(callFunci1)
            acArri:addObject(delayp2)
            acArri:addObject(moveToi1)
            acArri:addObject(callFunci2)
            card:runAction(CCSequence:create(acArri))
        else
            local delayp3 = CCDelayTime:create(0.5+35/fps+waitTime)
            local acArri = CCArray:create()
            acArri:addObject(delayp1)
            acArri:addObject(callFunci1)
            acArri:addObject(delayp3)
            acArri:addObject(callFunci3)
            card:runAction(CCSequence:create(acArri))
        end
    end
end

--显示面板,加效果 重写此方法，则moveTo完成后再加载数据
-- function warTaleDialog:show()
--     -- self.bgLayer:setScaleY(100/self.bgLayer:getContentSize().height)
--     local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
--     local function callBack()
--         self.bgLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))

--         self:hideMainUI()

--         base:cancleWait()

--         -- show的动画完成后，需要执行的代码
--         if self and self.showCompleted then
--             self:showCompleted()
--         end
--     end
--     base.allShowedCommonDialog=base.allShowedCommonDialog+1
--     table.insert(base.commonDialogOpened_WeakTb,self)
--     local callFunc=CCCallFunc:create(callBack)
--     local acArr = CCArray:create()
--     -- acArr:addObject(moveTo)
--     acArr:addObject(callFunc)
--     local seq=CCSequence:create(acArr)
--     self.bgLayer:runAction(seq)
-- end