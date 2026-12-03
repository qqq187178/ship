acGxzjDialog=commonDialog:new()

function acGxzjDialog:new()
    G_ap("public/acGxzj/acGxzj")
    G_ap("public/acGxzj/acGxzjEff_1")
    G_ap("public/acGxzj/acGxzjEff_2")
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acGxzjDialog:initTableView()

    local function stop()
        if self.playNode ~= nil and tolua.cast(self.playNode,"CCNode") then
            self.playNode:removeFromParentAndCleanup(true)
            self.playNode = nil
            self:updateUI()
        end
    end
    self.toNextLayer=CCLayer:create()
    self.toNextLayer:setTouchPriority(-998)
    self.toNextLayer:registerScriptTouchHandler(stop,false,-998,true)
    self.toNextLayer:setTouchEnabled(true)
    self.bgLayer:addChild(self.toNextLayer,8)

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.gxzj then
            acGxzjVoApi:updateData(sData.data.gxzj)
            self:initTitle()
        end
    end
    socketHelper:gxzj_refresh(realSwitchSubTab)
end

function acGxzjDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.btnTb = {}
    self.bubblePic = {}

    local vo=acGxzjVoApi:getAcVo()
    local cfg=acGxzjVoApi:getCfg()

    local banner = G_addSp_noPlist(self.bgLayer, "public/acGxzj/gxzjBanner.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp_noPlist(self.bgLayer, "public/acGxzj/gxzjBg.jpg", ccp(G_SW/2,G_SH-80-270), {anchorCcp=ccp(0.5,1), childNum=1})
    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(0, -5), "ac_gxzj_bottom.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 140), {anchorCcp=ccp(0,0)} )
    G_addAcTime(banner, vo.st, vo.acEt, ccp(G_SW/2, G_getH(banner) - 20), {anchorCcp=ccp(0.5,0.5), type=4,fColor=ccc3(255,255,255)})
    G_addInfoBtn(banner, self.layerNum, ccp(G_SW-35, G_getH(banner) - 20), 3, "ac_gxzj_info",{anchorCcp=ccp(0.5,0.5),touchNum=5})

    local function gotoCharge()
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    G_addBtn(banner, self.layerNum, ccp(G_SW-25,20), getlocal("ac_anniversary2_btn_gocharge"), "newUI_btn2.png", "newUI_btn2.png", gotoCharge, {anchorCcp=ccp(1,0)})
    self:initNode()
end

function acGxzjDialog:initNode()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)

    local vo=acGxzjVoApi:getAcVo()
    local cfg=acGxzjVoApi:getCfg()

    local lb1 = G_addLb(self.UIBkg, ccp(10,G_SH-270), getlocal("activity_gxzj_lb1"), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    lb1:setDimensions(CCSizeMake(450, 0))
    lb1:setHorizontalAlignment(kCCTextAlignmentLeft)
    G_addLb(self.UIBkg, ccp(10,G_SH-315), getlocal("ac_aiyf_lb2",{vo.chargeGem}), G_getLS(20,16), {anchorCcp=ccp(0,1)})

    --------------------进度条---------------------
    local proBar = AddProgramTimer(self.UIBkg,ccp(G_VisibleSizeWidth/2-20  ,G_SH-230),11,12,nil,"ac_gxzj_topProBg.png", "ac_gxzj_topPro.png",13,1,1)
    local timerSpriteLv = self.UIBkg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")

    local taskProgress = vo.chargeGem
    local per = taskProgress / cfg.chargeList[1].value / #cfg.chargeList * 100
    for k, v in pairs(cfg.chargeList) do
        local numlb = G_addLb(proBar, ccp((k/#cfg.chargeList)*G_getW(proBar),-5), v.value, 20, {anchorCcp=ccp(0.5,1)})
        G_addSp(numlb, ccp(G_getW(numlb)/2,G_getH(numlb)/2), "ac_gxzj_textBg.png", {anchorCcp=ccp(0.5,0.5),childNum=-1})
        local rewardBg = G_addSp(proBar, ccp((k/#cfg.chargeList)*G_getW(proBar),10), "ac_gxzj_rewardBg.png", {anchorCcp=ccp(0.5,0)})
        local rewardBg0 = G_addSp(proBar, ccp((k/#cfg.chargeList)*G_getW(proBar),8), "ac_gxzj_rewardBg0.png", {anchorCcp=ccp(0.5,0)})
        rewardBg0:setVisible(false)
        local sp = G_addSp(rewardBg, ccp(35,G_getH(rewardBg)/2), "ac_gxzj_proCanReward.png", {anchorCcp=ccp(0.5,0.5),scale=1,childNum=-1})
        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        sp:runAction(acForever)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        sp:setBlendFunc(blendFunc)
        sp:setVisible(false)
        local function getReward(object,name,tag)
            if v.value > taskProgress then
                do return end
            end
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            -------
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.gxzj then
                    acGxzjVoApi:updateData(sData.data.gxzj) 
                    FormatItem2(sData.data.gxzj.rewards, true, true)
                    self:updateUI()
                end
            end
            socketHelper:gxzj_getChargeReward(tag-20000,realSwitchSubTab)
            -------
        end
        local isGray
        if vo.chargeList[k] == 1 then
            isGray = true
        end
        local diaPic = G_addSp(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg)/2+6), "ac_gxzj_reward"..k..".png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=11,tag=20000+k,callFun=getReward,isGray=isGray})
        G_addLb(diaPic, ccp(G_getW(diaPic)/2,-5), FormatItem(v.r)[1].num, 18, {anchorCcp=ccp(0.5,0)})
        if vo.chargeList[k] == 1 then
            G_addSp(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg)/2+6), "ac_gxzj_gou.png", {anchorCcp=ccp(0.5,0.5),scale=1.8})
        end
        if k ~= #cfg.chargeList then
            if taskProgress >= v.value and taskProgress < cfg.chargeList[k+1].value then
                per = 100*(k/#cfg.chargeList)+100*((taskProgress-v.value)/(cfg.chargeList[k+1].value-v.value))/#cfg.chargeList
            end
        elseif k == #cfg.chargeList then
            if taskProgress >= v.value then
                per = 100
            end
        end
        if v.value <= taskProgress and isGray ~= true then
            rewardBg0:setVisible(true)
            sp:setVisible(true)
        end
    end

    timerSpriteLv:setPercentage(per)
    --------------------进度条---------------------

    --------------------飞机---------------------
    local totalScore = 0
    local curState = 1
    local showScore = 0
    for k, v in pairs(cfg.rewardList) do
        if vo.score >= totalScore then
            curState = k
            showScore = vo.score - totalScore
        end
        totalScore = totalScore + v.needScore
    end
    if vo.score >= totalScore then
        curState = #cfg.rewardList + 1
        showScore = cfg.rewardList[#cfg.rewardList].needScore
    end
    local partPos = {ccp(460,280),ccp(300,160),ccp(460,140),ccp(254,220),ccp(102,61),ccp(210,150)}
    local rewardPos = {
        {pos=ccp(260,380),scaleX=1},
        {pos=ccp(470,100),scaleX=-1},
        {pos=ccp(600,200),scaleX=-1},
        {pos=ccp(30,270),scaleX=1},
        {pos=ccp(210,40),scaleX=-1},
        {pos=ccp(0,190),scaleX=1},
    }
    local plane = G_addSp(self.UIBkg, ccp(G_SW/2,G_SH-G_is5x(500,420)), "ac_gxzj_plane0.png", {anchorCcp=ccp(0.5,1)})
    for k, v in pairs(cfg.rewardList) do

        local bgPic = "ac_gxzj_boxBg0.png"
        local boxPic = "ac_gxzj_box0.png" --未解锁该阶段
        local boxState = 0
        if curState == k then --已解锁该阶段正在进行  暂时和未解锁一个效果
            bgPic = "ac_gxzj_boxBg0.png"
            boxPic = "ac_gxzj_box0.png"
            boxState = 1
        elseif curState > k and vo.rewardList[k] == 0 then --已解锁该阶段已完成 未领取奖励
            bgPic = "ac_gxzj_boxBg1.png"
            boxPic = "ac_gxzj_box1.png"
            boxState = 2
        elseif curState > k and vo.rewardList[k] == 1 then --已解锁该阶段已完成 已领取奖励
            bgPic = "ac_gxzj_boxBg0.png"
            boxPic = "ac_gxzj_box2.png"
            boxState = 3
        end

        if boxState == 0 or boxState == 1 then
            G_addSp(plane, partPos[k], "ac_gxzj_plane"..k..".png", {anchorCcp=ccp(0.5,0.5)})
        end

        local function boxFun()
            local function callBack()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.gxzj then
                        acGxzjVoApi:updateData(sData.data.gxzj) 
                        FormatItem2(sData.data.gxzj.rewards, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:gxzj_getJinDuReward(k,realSwitchSubTab)
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acGxzjBoxSDialog"
            local td = acGxzjBoxSDialog:new(k,boxState,callBack)
            local params = {layerNum = self.layerNum+2, titleStr = getlocal("activity_tankjianianhua_awardContent"), width = 560, height = 400}
            td:init(params)
        end

        local rewardBg = G_addSp(plane, rewardPos[k].pos, bgPic, {anchorCcp=ccp(0,0.5),childNum=9,scaleX=rewardPos[k].scaleX})--214
        local box = G_addSp(rewardBg, ccp(35,G_getH(rewardBg)/2+5), boxPic, {anchorCcp=ccp(0.5,0.5),childNum=1,layerNum=self.layerNum,touchNum=5,callFun=boxFun})

        if curState == k then
            local proLb = G_addLb(rewardBg, ccp(70,20), getlocal("super_weapon_challenge_troops_schedule",{showScore,v.needScore}), G_getLS(20,16), {anchorCcp=ccp(0,0)})
            proLb:setScaleX(rewardPos[k].scaleX)
            local proBar = AddProgramTimer(rewardBg,ccp(155,15),11,12,nil,"ac_gxzj_proBg.png", "ac_gxzj_pro.png",13,1,1)
            local timerSpriteLv = rewardBg:getChildByTag(11)
            timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            timerSpriteLv:setPercentage(showScore/v.needScore*100)
            if rewardPos[k].scaleX == -1 then
                proLb:setAnchorPoint(ccp(1,0))
                -- proBar:setAnchorPoint(ccp(1,0))
                -- proBar:setScaleX(rewardPos[k].scaleX)
            end
        elseif curState > k then
            if boxState == 2 then
                local sp = G_addSp(rewardBg, ccp(35,G_getH(rewardBg)/2), "ac_gxzj_canReward.png", {anchorCcp=ccp(0.5,0.5),scale=0.4,childNum=-1})
                local acRotate = CCRotateBy:create(1,90)
                local acForever = CCRepeatForever:create(acRotate)
                sp:runAction(acForever)
                local blendFunc = ccBlendFunc:new()
                blendFunc.src = GL_SRC_ALPHA
                blendFunc.dst = GL_ONE
                sp:setBlendFunc(blendFunc)
            end
        end
    end
    
    --------------------飞机---------------------

    for k, v in pairs(cfg.taskList) do
        local taskProgress = vo.task[k][1] - vo.task[k][2]*v.value
        local rewardNum = math.floor(taskProgress/v.value)*v.score
        local enabled = true
        if rewardNum == 0 or curState == (#cfg.rewardList + 1) then
            enabled = false
        end
        local btnPos = {ccp(G_SW/2-190,65),ccp(G_SW/2,65),ccp(G_SW/2+190,65)}
        local function getTaskReward()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.gxzj then
                    acGxzjVoApi:updateData(sData.data.gxzj) 
                    self:play(k,curState,rewardNum)
                end
            end
            socketHelper:gxzj_getTaskReward(k,realSwitchSubTab)
        end
        local btn = G_addBtn(self.UIBkg, self.layerNum, btnPos[k], nil, "ac_gxzj_btn"..k..".png", "ac_gxzj_btn"..k..".png", getTaskReward, {anchorCcp=ccp(0.5,0),enabled=enabled,noGrayItem=true})
        G_addLb(btn, ccp(G_getW(btn)/2,10), v.score, 20, {anchorCcp=ccp(0.5,0),fColor=ccc3(0,0,0)})
        G_addWrapLb(btn, ccp(G_getW(btn)/2,0), getlocal("activity_gxzj_btnlb"..k,{FormatNumber(v.value)}), G_getLS(20,14), 180,{anchorCcp=ccp(0.5,1),fColor=ccc3(183,247,255),lbType="center"})
        self.btnTb[k] = btn

        if rewardNum > 0 and curState < (#cfg.rewardList + 1) then
            local numBg = G_addSp(btn, ccp(155,125), "ac_gxzj_numBg.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=5,callFun=getTaskReward,scale=0})
            local numBg0 = G_addSp(numBg, ccp(G_getW(numBg)/2,G_getH(numBg)/2), "ac_gxzj_numBg0.png", {anchorCcp=ccp(0.5,0.5)})
            G_addLb(numBg, ccp(G_getW(numBg)/2,G_getH(numBg)/2+6), "+"..rewardNum, 20, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(0,0,0)})
            self.bubblePic[k] = numBg
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            numBg0:setBlendFunc(blendFunc)

            local scaleTo31=CCScaleTo:create(0.25, 1.3);
            local scaleTo32=CCScaleTo:create(0.25, 1.0);
            local delay30=CCDelayTime:create(3)
            local scaleTo33=CCScaleTo:create(0.25, 0);
            local delay31=CCDelayTime:create(0.5)
            local acArr3=CCArray:create()
            acArr3:addObject(scaleTo31)
            acArr3:addObject(scaleTo32)
            acArr3:addObject(delay30)
            acArr3:addObject(scaleTo33)
            acArr3:addObject(delay31)
            local seq3=CCSequence:create(acArr3)
            local acForever3 = CCRepeatForever:create(seq3)
            numBg:runAction(acForever3)

            local fade31 = CCFadeTo:create(0.25,255)
            local fade32 = CCFadeTo:create(0.5,0)
            local delay32=CCDelayTime:create(3.5)
            local acArr31=CCArray:create()
            acArr31:addObject(fade31)
            acArr31:addObject(fade32)
            acArr31:addObject(delay32)
            local seq31=CCSequence:create(acArr31)
            local acForever31 = CCRepeatForever:create(seq31)
            numBg0:runAction(acForever31)
        end
    end

end

function acGxzjDialog:play(k,curState,rewardNum)
    if self.playNode ~= nil and tolua.cast(self.playNode,"CCNode") then
        self.playNode:removeFromParentAndCleanup(true)
        self.playNode = nil
    end
    self.playNode = CCNode:create()
    self.playNode:setPosition(0,0)
    self.UIBkg:addChild(self.playNode,2)
    local btnPos = {ccp(G_SW/2-190,105),ccp(G_SW/2,105),ccp(G_SW/2+190,105)}
    local rewardPos = {
        {pos=ccp(313,G_SH-G_is5x(481,401))},
        {pos=ccp(452,G_SH-G_is5x(757,677))},
        {pos=ccp(580,G_SH-G_is5x(656,576))},
        {pos=ccp(85,G_SH-G_is5x(586,506))},
        {pos=ccp(190,G_SH-G_is5x(816,736))},
        {pos=ccp(55,G_SH-G_is5x(666,586))},
        {pos=ccp(999,999)},
    }

    G_addOneEff(self.playNode, btnPos[k], 16, "ac_gxzj_btneff_",{scale=1.65,anchorCcp=ccp(0.5,0.5),delay=0.05,isblend=true,isOne=true,startIdx=-2,blendInfo={GL_SRC_ALPHA,GL_ONE}}) --19图 0.95s
    local function showQuan()
        G_addOneEff(self.playNode, rewardPos[curState].pos, 20, "ac_gxzj_boxeff_",{scale=1.25,anchorCcp=ccp(0.5,0.5),delay=0.05,isblend=true,isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}}) --21图 1.05s
    end

    local function temp2()
        self:updateUI()
    end
    local function showBubble()
        self.bubblePic[k]:setVisible(false)

        local numBg = G_addSp(self.playNode, btnPos[k], "ac_gxzj_numBg.png", {anchorCcp=ccp(-0.7,-0.78),layerNum=self.layerNum,touchNum=5,callFun=getTaskReward})
        local numBg0 = G_addSp(numBg, ccp(G_getW(numBg)/2,G_getH(numBg)/2), "ac_gxzj_numBg0.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(numBg, ccp(G_getW(numBg)/2,G_getH(numBg)/2+6), "+"..rewardNum, 20, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(0,0,0)})
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        numBg0:setBlendFunc(blendFunc)

        local delay30=CCDelayTime:create(0.2)
        local scaleTo33=CCScaleTo:create(0.25, 0);
        local acArr3=CCArray:create()
        acArr3:addObject(delay30)
        acArr3:addObject(scaleTo33)
        local seq3=CCSequence:create(acArr3)
        numBg:runAction(seq3)

        local delay31=CCDelayTime:create(0.2)
        local moveby31 = CCMoveBy:create(1,CCPointMake(-40,-30))
        local acArr31=CCArray:create()
        acArr31:addObject(delay31)
        acArr31:addObject(moveby31)
        local seq31=CCSequence:create(acArr31)
        numBg:runAction(seq31)
    end
    local callFuncShow0=CCCallFunc:create(showBubble)
    local delay1=CCDelayTime:create(1.8)
    local callFuncShow=CCCallFunc:create(showQuan)
    local delay2=CCDelayTime:create(1)
    local callFuncShow1=CCCallFunc:create(temp2)
    local acArrShow=CCArray:create()
    acArrShow:addObject(callFuncShow0)
    acArrShow:addObject(delay1)
    acArrShow:addObject(callFuncShow)
    acArrShow:addObject(delay2)
    acArrShow:addObject(callFuncShow1)
    local seqShow=CCSequence:create(acArrShow)
    self.playNode:runAction(seqShow)

    local ball = G_addOneEff(self.playNode, btnPos[k], 9, "ac_gxzj_ball_",{opacity=0,scale=1.20,anchorCcp=ccp(0.5,0.5),delay=0.05,isblend=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local delayb0=CCDelayTime:create(0.75)
    local fadeb0 = CCFadeTo:create(0.25,255)
    local moveTob0 = CCMoveTo:create(0.8,rewardPos[curState].pos)
    local fadeb1 = CCFadeTo:create(0.25,0)
    local acArrb0 = CCArray:create()
    acArrb0:addObject(delayb0)
    acArrb0:addObject(fadeb0)
    acArrb0:addObject(moveTob0)
    acArrb0:addObject(fadeb1)
    local seqb0 = CCSequence:create(acArrb0)
    ball:runAction(seqb0)


end

function acGxzjDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        return
    end

    local vo = acGxzjVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then
        if self ~= nil then
            self:close()
        end
    elseif self ~= nil then
        self:initNode()
    end

end

function acGxzjDialog:dispose()
    if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
	end
    G_rp("public/acGxzj/acGxzj")
    G_rp("public/acGxzj/acGxzjEff_1")
    G_rp("public/acGxzj/acGxzjEff_2")

end
