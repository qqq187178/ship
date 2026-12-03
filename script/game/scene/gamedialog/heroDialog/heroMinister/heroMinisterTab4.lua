heroMinisterTab4 ={}
function heroMinisterTab4:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function heroMinisterTab4:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function heroMinisterTab4:initTableView()
    local sy=G_SH-130
    -- local bkg=G_addSp_noPlist(self.bgLayer, "public/heroMinister_tab1Bkg.jpg", ccp(G_SW*0.5, G_SH-75), {anchorCcp=ccp(0.5,1), childNum=0, opacity=0})
    -- bkg:setVisible(true)
    local bkgH=440

    local function history( ... )
        print("history")
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                
                G_cancleLoginLoading()
                if sData.data.report and #sData.data.report==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                        local reward={}
                        if v[3] then
                            reward = FormatItem(v[3])
                        end
                        if v[4] and SizeOfTable(v[4])>0 then
                            table.insert(reward, 1, FormatItem(v[4][1])[1])
                        end
                        local desc=getlocal("heroMiniSter_lb68",{v[2]})
                        if base.harmonyversion == 1 then
                            desc=getlocal("sh_activity_yxclt_multi",{v[2]})
                        end
                     
                        local colorTb={nil,G_ColorYellowPro,nil}
                        table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:minister_log(getDataback)
    end

    local midSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-75-bkgH), "hero_get_titleBkg_blue.png", {anchorCcp=ccp(0.5,1)})
    G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW-50,G_getPy(midSp)+5), "", "minister_history.png", "minister_history.png", history, {touchNum=5, anchorCcp=ccp(0.5,0)})

    local bottomSP=G_addScale9Sp(self.bgLayer, ccp(0, 0), "hero_info_bkg2.png", CCRect(320, 80, 1, 1), CCSizeMake(G_SW, G_SH-75-bkgH-G_getH(midSp)), {anchorCcp=ccp(0, 0)})

    self.tvW=G_SW
    self.tvH=G_getPy(midSp)+35
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end


-- "cnum": 10,     // 今日已抽取数量
-- "ex": [ 0,0,0,0 ] // 额外奖励已领取数量
-- "reset": 1627151468,    // 上次每日抽奖数量重置时间
-- "tnum": 100,    // 总抽取数量
function heroMinisterTab4:tvHandler(cell,idx,cellH)
    local vo=heroMinisterVoApi:getLottery()
    local bkg=G_addSp(cell, ccp(G_SW*0.5, cellH-35), "hero_get_titleBkg_blue.png", {anchorCcp=ccp(0.5,1)})
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local descLb=G_addWrapLb(bkg, ccp(20, bkgH*0.5), getlocal("heroMiniSter_lb66",{ministerCfg.extraRewardNeedNums}), G_getLS(20,16), 460, {fColor=G_ColorGreen, anchorCcp=ccp(0,0.5)})

    local function callback()
        self:updateUI()
    end
    local function drawBoxFun()
        heroMinisterVoApi:showReward(self.layerNum+1, callback)
    end
    local maxNum=ministerCfg.extraRewardNeedNums
    local curNum=vo.tnum-maxNum*vo.ex
    local drawNum=math.floor((vo.tnum-maxNum*vo.ex)/maxNum)
    local boxSp=G_addSp(bkg, ccp(bkgW-100, bkgH*0.5), "minister_box.png", {layerNum=self.layerNum, touchNum=3, callFun=drawBoxFun, anchorCcp=ccp(0.5,0.5), scale=0.9})

    if drawNum>0 then
        self:boxEff(boxSp)
        G_addLb(bkg, ccp(bkgW-100, bkgH*0.5-30), getlocal("heroMiniSter_lb80", {drawNum}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    end

    local sy=cellH-G_is5x(300,220)
    G_addScale9Sp(cell, ccp(0, sy), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW, G_is5x(200,160)), {anchorCcp=ccp(0, 0.5), childNum=0})

    local function clkFun(tag)
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                bagVoApi:useItemNumId(5956,tag)

                local award = {}
                if base.harmonyversion == 1 and sData.data.hReward then
                    local rd = FormatItem(sData.data.hReward[1])[1]
                    table.insert(award, rd)
                    G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                end
                local rdTb=FormatItem(sData.data.reward)
                for k, v in pairs(rdTb) do
                    local obj = v
                    table.insert(award, obj)
                    if obj.type == "h" then
                        heroVoApi:addSoul(obj.key, tonumber(obj.num))
                    else
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                end

                self:playEff(tag, sData.data.reward)
            end
        end
        socketHelper:minister_lottery(tag, getDataback)
    end
    local function clkFun2(tag)
        local costNum=ministerCfg.gemsCost*tag
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)

                local diffGems = playerVoApi:getGems()-costNum
                playerVoApi:setValue("gems",diffGems)

                local award = {}
                if base.harmonyversion == 1 and sData.data.hReward then
                    local rd = FormatItem(sData.data.hReward[1])[1]
                    table.insert(award, rd)
                    G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                end
                local rdTb=FormatItem(sData.data.reward)
                for k, v in pairs(rdTb) do
                    local obj = v
                    table.insert(award, obj)
                    if obj.type == "h" then
                        heroVoApi:addSoul(obj.key, tonumber(obj.num))
                    else
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                end

                self:playEff(tag, sData.data.reward)
            end
        end
        
        local function callback()
            socketHelper:minister_lottery(tag, getDataback)
        end
        local tipStr=getlocal("heroMiniSter_lb70", {costNum})
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward("heroMinister", true)
            local reward = FormatItem(rewardData)[1]
            tipStr=getlocal("sh_heroMiniSter_lb70", {costNum, tag, reward.name})
        end
        G_checkGem(costNum,tipStr,self.layerNum+1,callback)
    end
    local hasNum=bagVoApi:getItemNumId(5956)

    local btnStr1=getlocal("heroMiniSter_lb68",{1})
    local btnStr2=getlocal("heroMiniSter_lb68",{10})
    if base.harmonyversion == 1 then
        btnStr1=getlocal("sh_ac_tzdh_designBtn",{1})
        btnStr2=getlocal("sh_ac_tzdh_designBtn",{10})
        local rewardData = G_getShenHeAward("heroMinister", true)
        local reward = FormatItem(rewardData)[1]
        
        local shenHeLb = GetTTFLabel(getlocal("sh_ac_ainlt_desc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_SW*0.5, sy-55))
    end

    sy=sy+30
    if hasNum>=1 then
        G_addSp(cell, ccp(self.tvW*0.25-2, sy+20), "minister_itemIcon.png", {anchorCcp=ccp(1,0.5), scale=0.4})
        G_addLb(cell, ccp(self.tvW*0.25, sy+20), hasNum.."/1", 22, {anchorCcp=ccp(0,0.5)})
        G_addBtn(cell, self.layerNum+1, ccp(self.tvW*0.25,sy), btnStr1, "newUI_btn8.png", "newUI_btn8.png", clkFun, {touchNum=2, anchorCcp=ccp(0.5,1), tag=1})
    else
        local costNum=ministerCfg.gemsCost
        G_addSp(cell, ccp(self.tvW*0.25-2, sy+20), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        G_addLb(cell, ccp(self.tvW*0.25, sy+20), costNum, 22, {anchorCcp=ccp(0,0.5)})
        G_addBtn(cell, self.layerNum+1, ccp(self.tvW*0.25,sy), btnStr1, "newUI_btn8.png", "newUI_btn8.png", clkFun2, {touchNum=2, anchorCcp=ccp(0.5,1), tag=1})
    end

    if hasNum>=10 then
        G_addSp(cell, ccp(self.tvW*0.75-2, sy+20), "minister_itemIcon.png", {anchorCcp=ccp(1,0.5), scale=0.4})
        G_addLb(cell, ccp(self.tvW*0.75, sy+20), hasNum.."/10", 22, {anchorCcp=ccp(0,0.5)})
        G_addBtn(cell, self.layerNum+1, ccp(self.tvW*0.75,sy), btnStr2, "newUI_btn8.png", "newUI_btn8.png", clkFun, {touchNum=2, anchorCcp=ccp(0.5,1), tag=10})
    else
        local costNum=ministerCfg.gemsCost*10
        G_addSp(cell, ccp(self.tvW*0.75-2, sy+20), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        G_addLb(cell, ccp(self.tvW*0.75, sy+20), costNum, 22, {anchorCcp=ccp(0,0.5)})
        G_addBtn(cell, self.layerNum+1, ccp(self.tvW*0.75,sy), btnStr2, "newUI_btn8.png", "newUI_btn8.png", clkFun2, {touchNum=2, anchorCcp=ccp(0.5,1), tag=10})
    end


    local sy=G_is5x(135, 100)
    G_addLb(cell, ccp(G_SW*0.5, sy), getlocal("heroMiniSter_lb67",{vo.cnum, ministerCfg.numsLimit}), G_getLS(22,16), {anchorCcp=ccp(0.5,0.5)})
    local hasLb=G_addLb(cell, ccp(G_SW*0.5, sy+40), "x"..hasNum, 22, {anchorCcp=ccp(0.5,0.5)})
    G_addSp(cell, ccp(G_getPx(hasLb)-G_getW(hasLb)*0.55, sy+40), "minister_itemIcon.png", {anchorCcp=ccp(1,0.5), scale=0.5})
    local function goFun()
        G_goToDialog("heroTrial",self.layerNum+1,true)
    end
    G_addBtn(cell, self.layerNum, ccp(G_getPx(hasLb)+G_getW(hasLb), sy+40), "", "newUI_plusBtn.png", "newUI_plusBtn.png", goFun, {touchNum=2, anchorCcp=ccp(0,0.5)})
end

function heroMinisterTab4:updateUI(noReset)
    if self and self.tv then
        self.tv:reloadData()
    end
end

function heroMinisterTab4:pageEff(node, ptb)
    local zsp=G_addSp(node, ptb.pos[1], "hm_pp.png" , {anchorCcp=ccp(0.5,0.5)})
    zsp:setRotation(ptb.r[1])

    E_moveTo(zsp, ptb.pos[2], ptb.time[1])
    E_rotateTo(zsp, ptb.r[2], ptb.time[1])
    E_moveTo(zsp, ptb.pos[3], ptb.time[2], nil, 0.33)
    E_rotateTo(zsp, ptb.r[3], ptb.time[2], {dealy=0.33})
end

function heroMinisterTab4:playEff(num, reward)
    if self.effNode then
        self.effNode:stopAllActions()
        self.effNode:removeFromParentAndCleanup(true)
        self.effNode=nil

        if self.reward then
            local rewardTmp = FormatItem(self.reward)
            G_showRewardTip(rewardTmp, true)
            self:updateUI()
        end
    end

    self.reward=reward

    local function getPos(x, y)
        return ccp(x, G_SH-y)
    end

    self.effNode=CCNode:create()
    self.effNode:setPosition(0,50)
    self.bgLayer:addChild(self.effNode,99)

    local time=0
    if num==1 then
        local ptb={}
        ptb.pos={getPos(-100,-100), getPos(306,407), getPos(320,407)}
        ptb.time={0.33, 0.1}
        ptb.r={66,3,0}
        self:pageEff(self.effNode, ptb)
        time=0.43
    else
        local ptb1={}
        ptb1.pos={getPos(-100,-100), getPos(306,407), getPos(320,407)}
        ptb1.time={0.33, 0.1}
        ptb1.r={66,3,0}

        local ptb2={}
        ptb2.pos={getPos(780,-100), getPos(331,401), getPos(313,401)}
        ptb2.time={0.33, 0.1}
        ptb2.r={66,3,0}

        local function effFun1()
            self:pageEff(self.effNode, ptb1)
        end
        local function effFun2()
            self:pageEff(self.effNode, ptb2)
        end

        effFun1() --1
        E_dealyFun(self.effNode, 0.1, effFun2) --2
        E_dealyFun(self.effNode, 0.2, effFun1) --3
        E_dealyFun(self.effNode, 0.3, effFun2) --4
        E_dealyFun(self.effNode, 0.4, effFun1) --5
        E_dealyFun(self.effNode, 0.5, effFun2) --6
        E_dealyFun(self.effNode, 0.6, effFun1) --7
        E_dealyFun(self.effNode, 0.7, effFun2) --8
        E_dealyFun(self.effNode, 0.8, effFun1) --9
        E_dealyFun(self.effNode, 0.9, effFun2) --10
        time=0.43+0.9
    end
    
    -- gou
    local function goEffFun()
        G_addOneEff(self.effNode, getPos(396,336), 7, "hm_eff_g",{delay=0.03,isblend=false,isOne=true,isRemove=false})
    end
    time=time+0.07
    E_dealyFun(self.effNode, time, goEffFun)

    local function goEffFun2()
        G_addOneEff(self.effNode, getPos(398,416), 7, "hm_eff_g",{delay=0.03,isblend=false,isOne=true,isRemove=false})
    end
    time=time+0.13
    E_dealyFun(self.effNode, time, goEffFun2)

    -- A
    local function goEffFun3()
        local asp=G_addSp(self.effNode, getPos(396,518), "hm_a.png" , {anchorCcp=ccp(0.5,0.5)})
        asp:setScale(10)
        asp:setOpacity(0)
        E_scaleTo(asp, 1, 0.17)
        E_fadeIn(asp, 0.07)
    end
    time=time+0.03*7
    E_dealyFun(self.effNode, time, goEffFun3)

    local function goEffFun5()
        local asp=G_addSp(self.effNode, getPos(324,486), "hm_shan.png" , {anchorCcp=ccp(0.5,0.5), isOneOne=true})
        asp:setScale(2.7)
        E_scaleTo(asp, 3.2, 0.4)
        E_fadeOut(asp, 0.4)
    end
    time=time+0.2
    E_dealyFun(self.effNode, time, goEffFun5)

    local function goEffFun4()
        G_addOneEff(self.effNode, getPos(324,486), 14, "hm_eff_q",{delay=0.03,isOne=true,scale=2.2})

        local asp=G_addSp(self.effNode, getPos(324,486), "hm_hg.png" , {anchorCcp=ccp(0.5,0.5), isOneOne=true})
        E_scaleTo(asp, 100, 0.13)
        E_scaleTo(asp, 170, 0.24, nil, 0.13)
        E_fadeOut(asp, 0.4)
    end
    time=time+0.4
    E_dealyFun(self.effNode, time, goEffFun4)

    local function goEffFun6()
        if self.reward then
            FormatItem2(self.reward, true, true)
            self:updateUI()
            self.reward=nil
        end
    end
    time=time+0.42
    E_dealyFun(self.effNode, time, goEffFun6)
end

function heroMinisterTab4:boxEff(boxSp)
    local showSp = CCSprite:createWithSpriteFrameName("sign_pointIcon.png")
    showSp:setAnchorPoint(ccp(0.5,0))
    showSp:setPosition(ccp(boxSp:getContentSize().width*0.5,boxSp:getContentSize().height*0.5))
    boxSp:addChild(showSp)

    local r={minister={{p1=3500,index=1}}}
    local awardTab = FormatItem(r)[1]
    local rewardIcon = G_getItemIcon(awardTab,showSp:getContentSize().width-14)
    rewardIcon:setAnchorPoint(ccp(0.5,1))
    rewardIcon:setPosition(showSp:getContentSize().width*0.5,showSp:getContentSize().height-5)
    showSp:addChild(rewardIcon,-1)


    local flickerSp = CCSprite:createWithSpriteFrameName("signTotal_tubiao0.png")
    flickerSp:setAnchorPoint(ccp(0.5,0.5))
    flickerSp:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5+6))
    showSp:addChild(flickerSp)
    flickerSp:setTag(11)
    
    
    local flickerSp2=CCSprite:createWithSpriteFrameName("signTotal_re0.png")
    flickerSp2:setAnchorPoint(ccp(0.5,0.5))
    flickerSp2:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5))
    showSp:addChild(flickerSp2)
    flickerSp2:setTag(22)

    showSp:setScale(0.33)
    flickerSp:setOpacity(0)
    flickerSp2:setOpacity(0)

    local function playAc3(spIcon)
        spIcon:setScale(0.33)
        local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
        if flickerSp then
            flickerSp:setOpacity(0)
        end
        local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
        if flickerSp2 then
            flickerSp2:setOpacity(0)
        end
    end
    local function playAc2(spIcon)
        local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
        if flickerSp then
            flickerSp:stopAllActions()
        end
        local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
        if flickerSp2 then
            flickerSp2:stopAllActions()
        end

        local pzArr=CCArray:create()
        for kk=0,10 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_tubiao"..kk..".png")
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.08)


        local pzArr2=CCArray:create()
        for kk=0,9 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_re"..kk..".png")
            if frame then
                pzArr2:addObject(frame)
            end
        end
        local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
        animation2:setDelayPerUnit(0.08)
        flickerSp:setOpacity(255)
        flickerSp2:setOpacity(255)
        flickerSp:runAction(CCAnimate:create(animation))
        flickerSp2:runAction(CCAnimate:create(animation2))
    end
    local scaleTo1 = CCScaleTo:create(0.25,1.2)
    local delay = CCDelayTime:create(0.5)
    local scaleArr=CCArray:create()
    scaleArr:addObject(scaleTo1)
    scaleArr:addObject(delay)
    local scaleSeq = CCSequence:create(scaleArr)

    local rotate1=CCRotateTo:create(0.25, 11)
    local rotate2 = CCRotateTo:create(0.25,-11)
    local rotate3=CCRotateTo:create(0.25, 0)
    local rotateArr=CCArray:create()
    rotateArr:addObject(rotate1)
    rotateArr:addObject(rotate2)
    rotateArr:addObject(rotate3)
    local rotateSeq = CCSequence:create(rotateArr)
    
    local spawnArr = CCArray:create()
    spawnArr:addObject(scaleSeq)
    spawnArr:addObject(rotateSeq)
    local spawn=CCSpawn:create(spawnArr)
    local seqArr=CCArray:create()
    seqArr:addObject(spawn)
    seqArr:addObject(CCCallFuncN:create(playAc2))
    seqArr:addObject(CCDelayTime:create(1))
    seqArr:addObject(CCCallFuncN:create(playAc3))

    local seq = CCSequence:create(seqArr)
    showSp:runAction(CCRepeatForever:create(seq))
end

function heroMinisterTab4:dispose()
    if self.effNode then
        self.effNode:stopAllActions()
        self.effNode:removeFromParentAndCleanup(true)
        self.effNode=nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.reward=nil
end
