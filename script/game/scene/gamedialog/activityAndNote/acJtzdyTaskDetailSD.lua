
-- 军团总动员 任务详情
acJtzdyTaskDetailSD=newSmallDialog:new()

function acJtzdyTaskDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJtzdyTaskDetailSD:dispose()
    base:removeFromNeedRefresh(self)
end

function acJtzdyTaskDetailSD:initOtherParams(params)
    if params.taskData then
        self.taskData = params.taskData
    end
    if params.taskIdx then
        self.taskIdx = params.taskIdx
    end
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function acJtzdyTaskDetailSD:initContent()

    local mainBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(self.conW-12,self.conH-70), {anchorCcp=ccp(0.5,1), childNum=1})

    local taskIsMine = self.taskData[1]
    local taskKey = self.taskData[2]
    local taskStatus = acJtzdyVoApi:getTaskStatus(self.taskData)
    local taskTime = self.taskData[4] or 0
    local taskCfg = acJtzdyVoApi:getTaskCfg(taskKey)
    local taskValue = self.taskData[5] or 0
    local cellBg = G_addSp(mainBg, ccp(15, G_getH(mainBg)/2), acJtzdyVoApi:getTaskCellPic(self.taskData), {noTouch=true,anchorCcp=ccp(0,0.5), childNum=1})
    local taskIconSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)-60), acJtzdyVoApi:getTaskIconPic(self.taskData), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    local descLb = G_addWrapLb(mainBg, ccp(G_getPx(cellBg)+G_getW(cellBg)+20, G_getPy(cellBg)+G_getH(cellBg)/2-10), acJtzdyVoApi:getTaskDesc(self.taskData), G_getLS(22,18), 320, {anchorCcp=ccp(0, 1),lbType="left",lbTypeV="top",childNum=2})
    if taskIsMine == 1 then -- 专属任务标识
        local mineBg = G_addSp(cellBg, ccp(3,55), "acJtzdy_taskMineBg.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=10})
        G_addWrapLb(mineBg, ccp(G_getW(mineBg)/2, G_getH(mineBg)/2), getlocal("ac_jtzdy_taskType1"), G_getLS(20,16), G_getW(mineBg), {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=2})
    end

    if taskStatus == 0 or taskStatus == 2 then
        G_addLb(cellBg, ccp(G_getW(cellBg)/2,27), getlocal("ac_jtzdy_scoreAdd",{taskCfg.score}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5),childNum=2})
    elseif taskStatus == 1 then
        G_addLb(cellBg, ccp(G_getW(cellBg)/2,14), getlocal("super_weapon_challenge_troops_schedule",{taskValue,taskCfg.value}), 18, {anchorCcp=ccp(0.5,0.5),childNum=2})
        self.taskProBar = AddProgramTimer(cellBg,ccp(73, 40),211,222,"","acJtzdy_lvBarBg.png","acJtzdy_lvBar.png",233,nil,nil,nil,17)
        self.taskProBarLb = tolua.cast(self.taskProBar:getChildByTag(222), "CCLabelTTF")
        local taskLeftTime, taskTotalTime = acJtzdyVoApi:getLeftTime(self.taskData)
        if self.taskProBar and G_isNull(self.taskProBar) == false then
            self.taskProBar:setPercentage((taskTotalTime-taskLeftTime)/taskTotalTime*100)
        end
        if self.taskProBarLb and G_isNull(self.taskProBarLb) == false then
            self.taskProBarLb:setString(GetTimeStrForFleetSlot(taskLeftTime))
        end
        G_addLb(mainBg, ccp(G_getPx(descLb),G_getPy(cellBg)-G_getH(cellBg)/2+10), getlocal("ac_jtzdy_scoreAdd",{taskCfg.score}), G_getLS(20,16), {fColor=G_newGoldColor,anchorCcp=ccp(0,0),childNum=2})
    end

    local function clickHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if taskStatus == 0 and acJtzdyVoApi:checkHasTasking() == true then
            G_showTipsDialog(getlocal("ac_jtzdy_taskPrompt2"))
            do return end
        end
        if taskStatus == 0 and acJtzdyVoApi:getTaskPropNum() < 1 then
            acJtzdyVoApi:showBuyTaskTimes(self.layerNum+1,self)
            do return end
        end
        local function requestCallBack()
            if taskStatus == 2 and self.parent.parent and self.parent.parent.bgLayer and G_isNull(self.parent.parent.bgLayer) == false then
                self:showAction(taskIconSp)
            else
                if self.operateCallBack then
                    self.operateCallBack()
                end
                self:close()
            end
        end
        acJtzdyVoApi:requestTaskOperate(requestCallBack,taskStatus,self.taskIdx)
    end
    local btnStr = getlocal("ac_jtzdy_taskBtn"..taskStatus)
    local btnPic = "newUI_btn5.png"
    if taskStatus == 1 then
        btnPic = "newUI_btn15.png"
    elseif taskStatus == 2 then
        btnPic = "newUI_btn6.png"
    end
    local btn1 = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, clickHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    btn1:setPosition(self.conW/2,35)

    if taskIsMine == 1 and taskStatus == 0 then
        btn1:setPositionX(self.conW/4+10)

        local function cancelHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if taskIsMine == 1 and taskStatus == 0 then
                local function requestCallBack()
                    if self.operateCallBack then
                        self.operateCallBack()
                    end
                    self:close()
                end
                acJtzdyVoApi:requestTaskOperate(requestCallBack,1,self.taskIdx)
            end
        end
        local btn2 = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), getlocal("ac_jtzdy_taskBtn1"), "newUI_btn15.png", "newUI_btn15.png", cancelHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
        btn2:setPosition(self.conW*3/4-10,G_getPy(btn1))
    end

    base:addNeedRefresh(self)
end

function acJtzdyTaskDetailSD:showAction(taskIconSp)
    
    local function actionCallBack1()
        local pos = taskIconSp:getParent():convertToWorldSpace(ccp(G_getPx(taskIconSp),G_getPy(taskIconSp)))
        local tmpSp = G_addSp(sceneGame, ccp(pos.x,pos.y), "BlackAlphaBg.png", {noTouch=true, opacity=0, anchorCcp=ccp(0.5,0.5), childNum=99})
        local function removeSelf()
            tmpSp:removeFromParentAndCleanup(true)
            if self.operateCallBack then
                self.operateCallBack()
            end
            self:close()
        end
        local removeFunc = CCCallFunc:create(removeSelf)
        for k = 1, 3, 1 do
            local tmpScaleY = k == 2 and 0.55 or 0.4
            local tmpPos = ccp(G_getW(tmpSp)/2,G_getH(tmpSp)/2)
            local tmpRotate = -97
            if k == 1 then
                tmpPos.x = tmpPos.x - 20
                tmpRotate = -94
            elseif k == 3 then
                tmpPos.x = tmpPos.x + 20
                tmpRotate = -100
            end
            local sp = G_addSp(tmpSp, tmpPos, "acJtzdy_effect2_1.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
            local targetPos = ccp(110,G_SH-200)
            sp:setScaleX((G_getDistance(pos.x,pos.y,targetPos.x,targetPos.y)+25)/G_getW(sp))
            sp:setScaleY(tmpScaleY)
            sp:setRotation(tmpRotate)
            local action = G_getImageSequenceAnimate("acJtzdy_effect2_", 1, 6, 0.07)
            local fadeOut = CCFadeOut:create(0.1)
            local seqArr = {action,fadeOut}
            if k == 3 then
                table.insert(seqArr,removeFunc)
            end
            local seq = G_getActionSequence(seqArr)
            sp:runAction(seq)
        end
    end
    G_addOneEff(taskIconSp, ccp(G_getW(taskIconSp)/2, G_getH(taskIconSp)/2), 5, "acJtzdy_effect1_", {isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, isblend=true, callBack=actionCallBack1, delay = 0.07, scale = 1.3, childNum=1})
end

function acJtzdyTaskDetailSD:tick()
    if self:checkLayerValid() == true then
        local taskLeftTime, taskTotalTime = acJtzdyVoApi:getLeftTime(self.taskData)
        if taskLeftTime and taskLeftTime <= 0 then
            G_showTipsDialog(getlocal("ac_jtzdy_taskStatusChangePrompt"))
            self:close()
            do return end
        end
        if self.taskProBar and G_isNull(self.taskProBar) == false then
            self.taskProBar:setPercentage((taskTotalTime-taskLeftTime)/taskTotalTime*100)
        end
        if self.taskProBarLb and G_isNull(self.taskProBarLb) == false then
            self.taskProBarLb:setString(GetTimeStrForFleetSlot(taskLeftTime))
        end
    end
end

