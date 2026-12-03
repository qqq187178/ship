-- 活动组（圣诞节版本）
acBundleDialog = commonDialog:new()

function acBundleDialog:new(bundleKey, acGroupIdx)
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self

    nc.acGroupIdx = acGroupIdx

    G_ap("public/acGroupImages/acGroup_Christmas")
    
    return nc;
end

function acBundleDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.iconPosTb = self:getIconPosTb()
    self.data = zdyhdzVoApi:getAcList(self.acGroupIdx)

    self:initMainContent()
end

function acBundleDialog:getIconPosTb()
    local sy = 0
    local posCfg = {
        tjlb={ccp(280, G_SH-110+sy), ccp(309, G_SH-235+sy)}, -- {图标位置, 标题框位置}
        pfzm={ccp(485.75, G_SH-294.81+sy), ccp(547, G_SH-384+sy)},
        sznczfl={ccp(266.5, G_SH-407+sy), ccp(182, G_SH-449+sy)},
        jjjg={ccp(479, G_SH-494+sy), ccp(G_is5x(482, 547), G_is5x(G_SH-619+sy, G_SH-519+sy))},
        tthq={ccp(288.5, G_SH-539+sy), ccp(282, G_SH-613+sy)},
        hllx={ccp(288.5, G_SH-539+sy), ccp(282, G_SH-613+sy)},
        activeTask={ccp(104, G_SH-663+sy), ccp(134, G_SH-719+sy)},
        activeShop={ccp(526.5, G_is5x(G_SH-758.5+sy, G_SH-658.5+sy)), ccp(G_is5x(451, 451), G_is5x(G_SH-866+sy, G_SH-746+sy))},
        xsnd={ccp(249.5, G_SH-830.5+sy), ccp(G_is5x(247, 147), G_SH-927+sy)},
        zzjx2={ccp(497.5, G_is5x(G_SH-971.5+sy, G_SH-831.5+sy)), ccp(G_is5x(333, 465), G_is5x(G_SH-1037+sy, G_SH-930+sy))},
        xyc={ccp(379.5, G_is5x(G_SH-688.5+sy, G_SH-638.5+sy)), ccp(G_is5x(362, 300), G_is5x(G_SH-784+sy, G_SH-734+sy))},
    }

    return posCfg
end

function acBundleDialog:initMainContent()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)
    self.bgLayer:reorderChild(self.closeBtn,7)

    if self.closeBtn then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.closeCallFunc then
            self.closeCallFunc()
        end
        self:close()
    end
    self.closeBtnItem, self.closeBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(601.5, G_SH-32), nil, "Chris_btnClose.png", "Chris_btnClose.png", close, {anchorCcp=ccp(0.5, 0.5), childNum=4, touchNum=6})

    ----------------背景图--------------------
    local bkgStr = "public/acGroupImages/acGroup_Christmas_mainBG.jpg"
    local bkg = G_addSp_noPlist(self.UIBkg, bkgStr, ccp(G_SW/2,G_SH), {anchorCcp=ccp(0.5,1)})
    ----------------背景图--------------------


    ----------------活动入口--------------------
    for k, v in pairs(self.data) do
        local cellData = v

        local function closeCallFunc()
            self:updateUI()
        end
        local function enterIconFun()
            local showTitleKey = v.title[1]
            if G_isGermony() and SizeOfTable(v.title) > 1 then
                showTitleKey = v.title[2]
            end
            local sFlag = zdyhdzVoApi:showDialog(v.acCfg,v.cfg,showTitleKey,self.layerNum+1,closeCallFunc)
        end
        local acKey = cellData.acCfg

        local lbY=35
        local iconZorder = 2
        if acKey == "jjjg" then
            iconZorder = 3
        elseif acKey == "activeShop" then
            iconZorder = 4
        elseif acKey == "zzjx2" then
            iconZorder = 5
        elseif acKey == "xsnd" then
            iconZorder = 5
        end
        -- 活动||功能入口、动画
        local enterIcon = G_addSp(self.UIBkg, self.iconPosTb[acKey][1], "iconChris_"..acKey..".png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=enterIconFun,childNum=iconZorder})
        if acKey == "xsnd" or acKey == "tjlb" or acKey == "pfzm" then
            enterIcon:setOpacity(0)
        end
        self:addIconEff(acKey, iconZorder+1)
        -- 名字底
        local nameBg = G_addSp(self.UIBkg, self.iconPosTb[acKey][2], "Chris_lbBg.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=4,callFun=enterIconFun,childNum=iconZorder+1})
        local nameKey = zdyhdzVoApi:getAcNameByKey(acKey)
        local acLable = G_addWrapLb(nameBg, ccp(G_getW(nameBg)/2, G_getH(nameBg)/2+3), getlocal(nameKey), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center", fColor=ccc3(64, 91, 114), isBold=true})

        local hasReward = false
        local voApi = activityVoApi:getVoApiByType(acKey)
        if voApi and voApi.canReward and voApi:canReward() == true then
            hasReward = true
        end
        if hasReward == true then
            G_addSp(nameBg, ccp(120, G_getH(nameBg)-5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5)})
        end
    end
    ----------------活动入口--------------------
end

-- 入口特效
function acBundleDialog:addIconEff(acKey, effZorder)
    local efffPos = {
        sznczfl = {ccp(265, G_SH-395)},
        activeShop = {ccp(545, G_is5x(G_SH-748, G_SH-648)), ccp(526.5, G_is5x(G_SH-758.5, G_SH-658.5))},
        activeTask = {ccp(100, G_SH-650)},
        xsnd = {ccp(242, G_SH-816)},
        tjlb={ccp(280, G_SH-110)},
        pfzm={ccp(495.75, G_SH-294.81)}
    }
    if acKey == "sznczfl" then
        G_addOneEff(self.UIBkg,efffPos[acKey][1],9,"acChrEff_scfl",{delay=0.15 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5),childNum=3})
    elseif acKey == "activeShop" then
        G_addOneEff(self.UIBkg,efffPos[acKey][1],9,"acChrEff_shopEff1_",{delay=0.2 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5),childNum=effZorder})
        -- 礼包出口动画
        local giftEffSp = G_addSp(self.UIBkg, efffPos[acKey][2], "acChrEff_shopEff2_0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=effZorder})
        
        local aniSeq1 = G_getImageSequenceAnimate("acChrEff_shopEff2_", 0, 5, 2/6)

        local aniSeq2 = G_getImageSequenceAnimate("acChrEff_shopEff2_", 5, 5, 0.5)
        local fadeEff1 = CCFadeOut:create(0.5)
        local spawn1 = G_getActionSpawn({aniSeq2, fadeEff1})

        local aniSeq3 = G_getImageSequenceAnimate("acChrEff_shopEff2_", 6, 8, 0.5/3)
        local aniSeq4 = G_getImageSequenceAnimate("acChrEff_shopEff2_", 8, 8, 3)

        local function showSp()
            giftEffSp:setOpacity(255)
        end
        giftEffSp:runAction(CCRepeatForever:create(G_getActionSequence({aniSeq1, spawn1, CCCallFunc:create(showSp), aniSeq3, aniSeq4})))
    elseif acKey == "jjjg" then
        -- 男孩
        local boySp = G_addSp(self.UIBkg, ccp(481, G_SH-494), "acChrEff_jjjgEff_boy_0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=effZorder})
        local boySeq1 = G_getImageSequenceAnimate("acChrEff_jjjgEff_boy_", 0, 0, 1)
        local boySeq2 = G_getImageSequenceAnimate("acChrEff_jjjgEff_boy_", 0, 19, 1.5/20)
        local boySeq3 = G_getImageSequenceAnimate("acChrEff_jjjgEff_boy_", 19, 19, 3.5)
        boySp:runAction(CCRepeatForever:create(G_getActionSequence({boySeq1, boySeq2, boySeq3})))

        -- 辫子
        local girl1Sp = G_addSp(self.UIBkg, ccp(479, G_SH-494), "acChrEff_jjjgEff_girl1_0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=effZorder})
        local girl1Seq1 = G_getImageSequenceAnimate("acChrEff_jjjgEff_girl1_", 0, 0, 2)
        local girl1Seq2 = G_getImageSequenceAnimate("acChrEff_jjjgEff_girl1_", 0, 19, 1.5/20)
        local girl1Seq3 = G_getImageSequenceAnimate("acChrEff_jjjgEff_girl1_", 19, 19, 2.5)
        girl1Sp:runAction(CCRepeatForever:create(G_getActionSequence({girl1Seq1, girl1Seq2, girl1Seq3})))

        -- 卷发女孩
        local girl2Sp = G_addSp(self.UIBkg, ccp(479, G_SH-494), "acChrEff_jjjgEff_girl2_0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=effZorder})
        local girl2Seq1 = G_getImageSequenceAnimate("acChrEff_jjjgEff_girl2_", 0, 0, 1.5)
        local girl2Seq2 = G_getImageSequenceAnimate("acChrEff_jjjgEff_girl2_", 0, 19, 1.5/20)
        local girl2Seq3 = G_getImageSequenceAnimate("acChrEff_jjjgEff_girl2_", 19, 19, 3)
        girl2Sp:runAction(CCRepeatForever:create(G_getActionSequence({girl2Seq1, girl2Seq2, girl2Seq3})))

        -- 雪球
        local ballShowCfg={
            {timeDelay=1.8, beginPos=ccp(476, G_SH-558), endPos=ccp(485, G_SH-485)},
            {timeDelay=2.27, beginPos=ccp(422, G_SH-540), endPos=ccp(460, G_SH-450)},
            {timeDelay=2.8, beginPos=ccp(530, G_SH-530), endPos=ccp(450, G_SH-415)}
        }
        for i = 1, 3, 1 do
            local ballSp = G_addSp(self.UIBkg, ballShowCfg[i].beginPos, "acChrEff_jjjgEff_ball.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=effZorder, scale=0.5})
            local moveAction = CCMoveTo:create(0.3, ballShowCfg[i].endPos)
            local scaleAction = CCScaleTo:create(0.3, 1)
            local moveSpawn = G_getActionSpawn({moveAction, scaleAction})

            local function showBall()
                ballSp:setOpacity(255)
            end
            local function showBoom()
                ballSp:setOpacity(0)
                ballSp:setPosition(ballShowCfg[i].beginPos)
                ballSp:setScale(0.5)

                G_addOneEff(self.UIBkg,ballShowCfg[i].endPos,8,"acChrEff_jjjgEff_attack",{delay=0.1 ,startIdx=0, isblend=false,isOne=true,anchorCcp=ccp(0.5,0.5),childNum=4, isRemove=true})
            end
            ballSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(ballShowCfg[i].timeDelay), CCCallFunc:create(showBall), moveSpawn, CCCallFunc:create(showBoom), CCDelayTime:create(6-(ballShowCfg[i].timeDelay+0.3))})))
        end

    elseif acKey == "activeTask" then
        local glowSp1 = G_addSp(self.UIBkg, efffPos[acKey][1], "acChrEff_TaskEff1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0})
        glowSp1:runAction(CCRepeatForever:create(G_getActionSequence({
            CCDelayTime:create(1), CCFadeIn:create(0.5), CCFadeOut:create(0.5), CCFadeIn:create(0.5), CCFadeOut:create(0.5), CCFadeIn:create(0.5), CCFadeOut:create(0.1), CCFadeIn:create(0.1), CCFadeOut:create(0.1), CCFadeIn:create(0.1), CCFadeOut:create(0.6),CCDelayTime:create(1.5)
        })))
        G_setBlendFunc(glowSp1, GL_SRC_ALPHA, GL_ONE)

        local glowSp2 = G_addSp(self.UIBkg, efffPos[acKey][1], "acChrEff_TaskEff2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=4, opacity=0})
        glowSp1:runAction(CCRepeatForever:create(G_getActionSequence({
            CCDelayTime:create(1.5), CCFadeIn:create(0.5), CCFadeOut:create(0.5), CCFadeIn:create(0.5), CCFadeOut:create(0.5),CCDelayTime:create(2.5)
        })))
        G_setBlendFunc(glowSp2, GL_SRC_ALPHA, GL_ONE)
    elseif acKey == "xsnd" then
        G_addOneEff(self.UIBkg,efffPos[acKey][1],9,"acChrEff_xsndEff_",{delay=0.15,startIdx=0, isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5),childNum=3})
    elseif acKey == "tjlb" then
        local effSpeed = 0.6
        local playTb = {0,1,2,3,4,5,6,7,8,9,9,8,7,6,5,4,3,2,1,0}
        local effSp = G_addOneEff(self.UIBkg,efffPos[acKey][1],20,"acChrEff_tjlbEff_",{delay=0.4*effSpeed ,startIdx=1, isblend=false,isOne=false,anchorCcp=ccp(0.5,0.5),childNum=3,playTb=playTb})

        local function resetPos()
            effSp:setPosition(efffPos[acKey][1])
        end

        effSp:runAction(CCRepeatForever:create(G_getActionSequence({
            CCMoveTo:create(1*effSpeed, ccp(285, G_SH-115)), 
            CCMoveTo:create(1*effSpeed, ccp(290, G_SH-110)), 
            CCMoveTo:create(1*effSpeed, ccp(295, G_SH-115)), 
            CCMoveTo:create(1*effSpeed, ccp(300, G_SH-110)), 
            CCMoveTo:create(1*effSpeed, ccp(295, G_SH-115)), 
            CCMoveTo:create(1*effSpeed, ccp(290, G_SH-110)), 
            CCMoveTo:create(1*effSpeed, ccp(285, G_SH-115)), 
            CCMoveTo:create(1*effSpeed, ccp(280, G_SH-110)), 
        })))
    elseif acKey == "pfzm" then
        local skinCfg = baseSkinVoApi:getSkinCfgById(92)
        local baseIcon = G_addSp(self.UIBkg,efffPos[acKey][1], skinCfg.pic, {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=1})
        if skinCfg.id then
            G_getMainBuildAddSkin(skinCfg.id,baseIcon, 100, false)
            if skinCfg.id == 92 then
                baseIcon:setScaleX(-1.0)
                baseIcon:setScaleY(1.0)
            end
            baseIcon:setOpacity(0)
        end
    end
    
end

function acBundleDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self,ptb) == false then
        return
    end
    self:initMainContent()

end

function acBundleDialog:dispose()
    local bkgStr = "public/acGroupImages/acGroup_Christmas_mainBG.jpg"
    G_rj(bkgStr)

    G_rp("public/acGroupImages/acGroup_Christmas")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end
