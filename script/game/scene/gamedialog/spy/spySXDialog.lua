-- 间谍系统 间谍审讯界面
spySXDialog=commonDialog:new()

function spySXDialog:new(spyIdx)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    nc.spyIdx = spyIdx -- 间谍id
    nc.answerStatus = 0

    G_ap("public/spy/spyImages")
    G_ap("public/spy/spyRoleSxImage")
    G_ap("public/spy/spyActionImage")

    return nc
end

function spySXDialog:dispose()
    
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("spy.main.refresh",{}) 
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.layerNum = nil
    self = nil

    G_rp("public/spy/spyImages")
    G_rp("public/spy/spyRoleSxImage")
    G_rp("public/spy/spyActionImage")
    G_rj("public/spy/spy_sxBg.jpg")
    G_rj("public/spy/spy_sxBg2.png")
    G_rj("public/spy/spy_sxCage.png")
end

function spySXDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self.spyCfg = spyVoApi:getSpyCfg(self.spyIdx)
    self.skillId = self.spyCfg.skill

    -- 底图
    G_addSp_noPlist(self.bgLayer, "public/spy/spy_sxBg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- i
    local paramTb = {nil,{self.spyCfg.question},nil,{self.spyCfg.times}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-44, G_SH-128), 4, "spy_sx_info_",{touchNum=5, childNum=3, paramTb=paramTb})
    -- 间谍基本信息
    self:addSpyBaseInfo()

    -- 审讯进度
    self.botBg = G_addSp_noPlist(self.bgLayer, "public/spy/spy_sxBg2.png", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5, 0), childNum=3, touchNum=4, layerNum=self.layerNum})
    G_addLb(self.botBg, ccp(G_getW(self.botBg)/2, G_getH(self.botBg)-36), getlocal("spy_sx_title"), G_getLS(22, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2}) -- 标题
    G_addLb(self.botBg, ccp(G_getW(self.botBg)/2, G_getH(self.botBg)-83), getlocal("spy_sx_schDesc"), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=2}) -- 进度标题

    self:refreshSchNode()
end

function spySXDialog:addSpyBaseInfo()
    if self.infoLayer and G_isNull(self.infoLayer) == false then
        self.infoLayer:removeFromParentAndCleanup(true)
        self.infoLayer = nil
    end
    local nodeW, nodeH = G_SW, G_SH
    local infoLayer = CCLayer:create()
    infoLayer:setContentSize(CCSizeMake(nodeW, nodeH))
    infoLayer:setPosition(0,0)
    local nameStr, picStr = spyVoApi:getSpyNameStr(self.spyIdx), "spy_sx_role"..self.spyIdx..".png"
    -- 形象
    self.roleSp = G_addSp(infoLayer, ccp(nodeW/2, nodeH-250), picStr, {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    -- 铁门
    G_addSp_noPlist(infoLayer, "public/spy/spy_sxCage.png", ccp(nodeW*0.5, nodeH-80), {anchorCcp=ccp(0.5, 1), childNum=2})
    -- 名字
    local nameBg = G_addSp(infoLayer, ccp(nodeW/2, nodeH-177), "spy_spyNameBg.png", {anchorCcp=ccp(0.5, 0), childNum=3})
    local nameLb = G_addWrapLb(nameBg,ccp(G_getW(nameBg)/2, G_getH(nameBg)/2),nameStr,G_getLS(20,16),200, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center"})
    -- 品质
    local quality = self.spyCfg.quality
    local qSp = G_addSp(infoLayer, ccp(100, nodeH-155), "spy_quality"..quality..".png", {anchorCcp=ccp(0.5, 0.5), childNum=5})
    if quality == 5 then
        G_addOneEff(qSp, ccp(88,G_getH(qSp)-72), 10, "spy_eff_quality"..quality.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
    -- 技能
    local cData, sData = spyVoApi:getSkillInfo(self.skillId)
    local skillBg = G_addSp(infoLayer, ccp(85, G_getPy(self.roleSp)-G_is5x(450,370)), "spy_skillIcon_bg.png", {anchorCcp=ccp(0.5, 0), childNum=3})
    local function showSkillInfo()
        self:addInfoPanel()
    end
    G_addSp(skillBg, getCenterPoint(skillBg), cData[1], {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=2, scale=0.8, callFun=showSkillInfo})

    self.infoLayer = infoLayer
    self.bgLayer:addChild(self.infoLayer, 1)
end

function spySXDialog:addInfoPanel()
    if self.skillPanel and G_isNull(self.skillPanel) == false then
        do return end
    end

    self.skillPanel = CCLayer:create()
    self.skillPanel:setAnchorPoint(ccp(0,0))
    self.skillPanel:setPosition(0, 0)
    self.bgLayer:addChild(self.skillPanel, 2)

    local cData, sData = spyVoApi:getSkillInfo(self.skillId)
    local lbSize = G_getLS(20,16)

    local function removePanel()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:removeInfoPanel()
    end
    local panelBg = G_addScale9Sp(self.skillPanel, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=3, callFun=removePanel})
    --技能底板
    local skillDescBg = G_addScale9Sp(self.skillPanel, ccp(145, G_SH-805), "spy_skillDesc.png", CCRect(0, 139, 405, 1), CCSizeMake(405, 200), {anchorCcp=ccp(0, 0), childNum=3, layerNum=self.layerNum, touchNum=4, callFun=function()end})
    
    -- 图标
    local iconW = 70
    local skillIcon = G_addSp(skillDescBg, ccp(60, G_getH(skillDescBg)-55), cData[1], {anchorCcp=ccp(0.5, 0.5), noTouch=true})
    skillIcon:setScale(iconW/G_getW(skillIcon))

    local lv = sData[1] == 0 and 1 or sData[1]
    -- 名字
    local nameStr, descStr, unlockDescStr = spyVoApi:getSkillNameAndDesc(self.skillId, lv)
    G_addWrapLb(skillDescBg,ccp(G_getPx(skillIcon)+iconW/2+15, G_getPy(skillIcon)+iconW/2-10), nameStr, lbSize,240, {fColor=G_subTitleColor,anchorCcp=ccp(0,1),lbType="left"})
    -- 等级
    local lbX = G_getPx(skillIcon)-iconW/2
    local lvLb = G_addLb(skillDescBg, ccp(lbX, G_getPy(skillIcon)-iconW/2-24), G_LV()..lv, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2})
    if lv <= 0 then -- 解锁条件
        G_addWrapLb(skillDescBg,ccp(G_getPx(lvLb)+G_getW(lvLb)+5, G_getPy(lvLb)), unlockDescStr, lbSize, 330, {fColor=ccc3(227, 139, 105),anchorCcp=ccp(0, 0.5),lbType="left"})
    end
    -- 描述
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(skillDescBg)-lbX*2, 70), descStr, lbSize, kCCTextAlignmentLeft)
    skillDescBg:addChild(desTv)
    desTv:setPosition(lbX, 5)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(40)
    desLabel:setFontSize(lbSize)
end

function spySXDialog:removeInfoPanel()
    if self.skillPanel and G_isNull(self.skillPanel) == false then
        self.skillPanel:removeFromParentAndCleanup(true)
        self.skillPanel = nil
    end
end

function spySXDialog:refreshSchNode()
    if self.trialLayer and G_isNull(self.trialLayer) == false then
        self.trialLayer:removeFromParentAndCleanup(true)
        self.trialLayer = nil
    end
    local nodeW, nodeH = G_getW(self.botBg), G_getH(self.botBg)
    local spyInfo = spyVoApi:getSpyInfo(self.spyIdx)
    local maxSc = spyVoApi:getCfg("scoremax")

    local trialLayer = CCLayer:create()
    trialLayer:setContentSize(CCSizeMake(nodeW, nodeH))
    trialLayer:setPosition(0,0)

    local barX, barY = nodeW/2, nodeH - 109

    -- 进度
    local barScaleX = 1.0
    local barName1 = "spy_sxBarBg.png"
    local barName2 = "spy_sxBar.png"

    local percent = spyInfo.sc/maxSc
    AddProgramTimer(trialLayer,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local trialScoreBar = tolua.cast(trialLayer:getChildByTag(11),"CCProgressTimer")
    trialScoreBar:setPercentage(percent*100)
    local trialScoreLb = G_addLb(trialLayer, ccp(barX+G_getW(trialScoreBar)/2+10, barY), spyInfo.sc.."%", 20, {anchorCcp=ccp(0, 0.5), childNum=2})

    -- 答题部分
    local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(self.spyIdx) -- -1 没抓着 0 没审讯 1 正在审讯中 2 当日审讯结束 3 审讯进度满了
    local btnY = 87
    if trialStatus == 3 then -- 进度满了
        -- 收编
        local function incorporateFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rCallBack()
                spyVoApi:showSpyTrainDiaog(self.spyIdx, self.layerNum) -- 情报员升级、洗练界面
                self:close()
            end
            spyVoApi:trialCollec(rCallBack, self.spyIdx)
            self.operateFlag = true
        end
        local btnIncorporate = G_addBtn(self.infoLayer, self.layerNum, ccp(G_getPx(self.roleSp), G_getPy(self.roleSp)-G_getH(self.roleSp)/3), nil, "spy_eff_get_10.png", "spy_eff_get_10.png", incorporateFunc, {anchorCcp=ccp(0.5, 0.5), childNum=100, touchNum = 5})

        G_addWrapLb(btnIncorporate, ccp(G_getW(btnIncorporate)/2,G_getH(btnIncorporate)/2), getlocal("spy_sx_btnIncorporate"), G_getLS(32, 24), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", childNum=2, isBold=true})

        btnIncorporate:setVisible(false)
        btnIncorporate:setEnabled(false)

        local function showBtn()
            if G_isNull(btnIncorporate) == false then
                btnIncorporate:setVisible(true)
                btnIncorporate:setEnabled(true)
            end
        end

        G_addOneEff(btnIncorporate, ccp(G_getW(btnIncorporate)/2,G_getH(btnIncorporate)/2), 10, "spy_eff_get_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true,callBack=showBtn})

    elseif trialStatus == -1 then
        G_addLb(trialLayer, ccp(nodeW/2, btnY), getlocal("spy_sx_noCatch"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_ColorRed})
    elseif trialStatus == 0 then -- 没开始审讯
        -- 审讯按钮
        local function beginFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            local function refreshFunc()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self.operateFlag = true
                    self:refreshSchNode()
                end
            end
            spyVoApi:trialSpy(self.spyIdx, refreshFunc)
        end
        local btnTrial = G_addBtn(trialLayer, self.layerNum, ccp(nodeW/2, btnY), getlocal("spy_sx_btnTrial"), "newUI_btn7.png", "newUI_btn7.png", beginFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum = 5})
        -- 剩余审讯次数
        G_addLb(btnTrial, ccp(G_getW(btnTrial)/2, 77), getlocal("spy_sx_leftTimes", {leftTrialNum, maxTrialNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=2})
    elseif trialStatus == 1 then -- 审讯中

        local qid, qIdx = spyVoApi:getSpyCurQuestionId(self.spyIdx)

        local btnMenu = CCMenu:create()
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        trialLayer:addChild(btnMenu,2)

        local randIndexTb = spyVoApi:getRandNumTb()
        local rightIdx = spyVoApi:getQuestionRightAnswerIdx(self.spyIdx, qid)
        local function clickQuestion(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if G_isNull(btnMenu) == true then
                do return end
            end

            local btnItem = btnMenu:getChildByTag(tag)
            if btnItem then
                btnItem:setEnabled(false)
            end

            -- G_showLoginLoading(15)
            local function rCallBack()
                self:showAnswerAction(randIndexTb[tag]==rightIdx,btnItem)
                -- G_cancleLoginLoading()
            end
            spyVoApi:trialAnswer(rCallBack, self.spyIdx, qIdx, randIndexTb[tag])
            self.operateFlag = true
        end

        local btnPosY = barY - 50
        for i = 1, 4, 1 do
            local pic1, pic2 = "spy_answerBg_c.png", "spy_answerBg_w.png"
            if rightIdx == randIndexTb[i] then
                pic2 = "spy_answerBg_r.png"
            end
            local btnItem = GetButtonItem(pic1,pic2,pic2,clickQuestion,i,getlocal("spy_sx_question"..qid.."_"..randIndexTb[i]),G_getLS(20,16),nil,nil,nil,nil,true)
            btnItem:setAnchorPoint(ccp(0.5,0.5))
            btnItem:setPosition(barX+math.pow(-1,i)*140,btnPosY)
            btnMenu:addChild(btnItem)
            btnItem:setTag(i)
            
            if i == 2 then
                btnPosY = btnPosY - 60
            end
        end

        local idxLb = G_addLb(trialLayer, ccp(barX, btnPosY-35), getlocal("spy_sx_question_idx",{qIdx,#spyInfo.q}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_newYellowColor})

        G_addWrapLb(trialLayer, ccp(barX, G_getPy(idxLb)-30), getlocal("spy_sx_question_prompt"), G_getLS(20, 16), G_getW(trialLayer)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center", childNum=2, fColor=G_weakWarningColor})

    elseif trialStatus == 2 then -- 没审讯次数了
        G_addLb(trialLayer, ccp(barX, btnY), getlocal("spy_sx_noTimes"), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_ColorRed})
    end

    self.trialLayer = trialLayer
    self.botBg:addChild(self.trialLayer, 1)
end

function spySXDialog:tick()
    local spyInfo = spyVoApi:getSpyInfo(self.spyIdx)
    local trialStatus = spyVoApi:getTrialStatus(self.spyIdx)
    if trialStatus ~= -1 and trialStatus ~= 3 and next(spyInfo) and G_isToday(spyInfo.t) == false then
        spyVoApi:resetTrialTime(self.spyIdx) -- 跨天重置审讯次数
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshSchNode()
        end
    end
end

function spySXDialog:showAnswerAction(isRight,clickBtnItem)
    
    if G_isNull(self.infoLayer) == true then
        do return end
    end

    if G_isNull(self.actionLayer) == true then

        self.actionLayer = CCLayer:create()
        self.actionLayer:setContentSize(CCSizeMake(G_SW,G_SH))
        self.actionLayer:setPosition(0,0)
        self.bgLayer:addChild(self.actionLayer,100)

        G_addScale9Sp(self.actionLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=5, layerNum=self.layerNum, opacity=0, touchNum=9, callFun=function()end})

        local lightSp = G_addSp(clickBtnItem, ccp(G_getW(clickBtnItem)/2,G_getH(clickBtnItem)/2), "spy_answerLight_"..(isRight == true and 1 or 2)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10, opacity=0})

        local fade1 = CCFadeIn:create(0.2)
        local fade2 = CCFadeOut:create(0.2)
        local fade3 = CCFadeIn:create(0.1)
        local fade4 = CCFadeOut:create(0.5)
        local function removeFunc()
            if G_isNull(lightSp) == false then
                lightSp:removeFromParentAndCleanup(true)
                lightSp = nil
            end
        end
        local func = CCCallFunc:create(removeFunc)
        local sq = G_getActionSequence({fade1,fade2,fade3,fade4,func})
        lightSp:runAction(sq)

        if G_isNull(self.roleSp) == false then

            local function acCallBack()
                if G_isNull(self.actionLayer) == false then
                    self.actionLayer:removeFromParentAndCleanup(true)
                    self.actionLayer = nil
                end
                self:refreshSchNode()
            end

            local px, py = G_getPx(self.roleSp), G_getPy(self.roleSp)
            
            if isRight == true then -- 播放正确动画
                G_addOneEff(self.actionLayer, ccp(px,py-G_getH(self.roleSp)/2), 10, "spy_eff_answer_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true, callBack=acCallBack,scale=2})
            else
                -- 鞭子
                G_addOneEff(self.actionLayer, ccp(px,py-G_getH(self.roleSp)/2), 5, "spy_eff_bianzi1_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true, delayTime1=0.2,delayTime2=0.3,callBack=acCallBack,scale=2})
                -- 命中
                G_addOneEff(self.actionLayer, ccp(px,py-G_getH(self.roleSp)/2+100), 5, "spy_eff_bianzi2_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true, delayTime1=0.3})

                local move1 = CCMoveTo:create(0.3, ccp(px-20, py))
                local move2 = CCMoveTo:create(0.1, ccp(px+10, py))
                local move3 = CCMoveTo:create(0.1, ccp(px-10, py))
                local move4 = CCMoveTo:create(0.1, ccp(px, py))
                local sq2 = G_getActionSequence({move1,move2,move3,move4})
                self.roleSp:runAction(sq2)
            end
        end
    end
end
