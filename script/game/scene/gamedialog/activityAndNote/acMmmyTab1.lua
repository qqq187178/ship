acMmmyTab1=commonDialog:new()

function acMmmyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end


function acMmmyTab1:dispose()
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
    -- G_rj("public/acMmmy/acMmmy_bkg1.jpg")

end

function acMmmyTab1:init(layerNum,parent)
    self.doTick = false
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acMmmyTab1:addForeverEff()
    local setBlend = true
    local fixPosY = G_is5x(0,-180)
    G_addSp(self.bgLayer,ccp(320, 218+fixPosY),"ac_sykt_seaFro.png",{anchorCcp=ccp(0.5,0.5),childNum=-1})
    -- G_addSp(self.bgLayer,ccp(320, 619.5),"ac_sykt_seaMid.png",{anchorCcp=ccp(0.5,0.5)})
    G_addOneEff(self.bgLayer,ccp(320,593+fixPosY),10,"ac_sykt_sea",{anchorCcp=ccp(0.5,0.5),isblend=setBlend,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=2,childNum=-1})
    G_addSp(self.bgLayer,ccp(320, 877+fixPosY),"ac_sykt_seaBeh.png",{anchorCcp=ccp(0.5,0.5),childNum=-1})

    self.downBoat = G_addSp(self.bgLayer,ccp(166.5, 457),"ac_sykt_downboat.png",{anchorCcp=ccp(0.5,0.5)})
    local dbmove1 = CCMoveBy:create(1,CCPointMake(0,-10))
    local dbmove2 = CCMoveBy:create(1,CCPointMake(0,10))
    local dbrot1 = CCRotateTo:create(0.66, -1)
    local dbrot2 = CCRotateTo:create(0.66, 2)
    local dbrot3 = CCRotateTo:create(0.66, 1)
    local dbarr1 = CCArray:create()
    dbarr1:addObject(dbmove1)
    dbarr1:addObject(dbmove2)
    local dbSeq1 = CCSequence:create(dbarr1)
    local dbarr2 = CCArray:create()
    dbarr2:addObject(dbrot1)
    dbarr2:addObject(dbrot2)
    dbarr2:addObject(dbrot3)
    local dbSeq2 = CCSequence:create(dbarr2)
    local dbaction = CCSpawn:createWithTwoActions(dbSeq1,dbSeq2)
    local dbrep = CCRepeatForever:create(dbaction)
    self.downBoat:runAction(dbrep)

    G_addOneEff(self.bgLayer,ccp(166.5,440),10,"ac_sykt_downBoatSh",{anchorCcp=ccp(0.5,0.5),isblend=setBlend,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=2})

    self.upBoat = G_addSp(self.bgLayer,ccp(233, 763.5),"ac_sykt_upboat.png",{anchorCcp=ccp(0.5,0.5)})
    local ubmove1 = CCMoveBy:create(0.33,CCPointMake(0,-1.5))
    local ubmove2 = CCMoveBy:create(1,CCPointMake(0,6))
    local ubmove3 = CCMoveBy:create(0.67,CCPointMake(0,-4.5))
    local ubrot1 = CCRotateTo:create(0.66, 1.5)
    local ubrot2 = CCRotateTo:create(0.66, 0.5)
    local ubrot3 = CCRotateTo:create(0.66, -1)
    local ubarr1 = CCArray:create()
    ubarr1:addObject(ubmove1)
    ubarr1:addObject(ubmove2)
    ubarr1:addObject(ubmove3)
    local ubSeq1 = CCSequence:create(ubarr1)
    local ubarr2 = CCArray:create()
    ubarr2:addObject(ubrot1)
    ubarr2:addObject(ubrot2)
    ubarr2:addObject(ubrot3)
    local ubSeq2 = CCSequence:create(ubarr2)
    local ubaction = CCSpawn:createWithTwoActions(ubSeq1,ubSeq2)
    local ubrep = CCRepeatForever:create(ubaction)
    self.upBoat:runAction(ubrep)

    G_addSp(self.bgLayer,ccp(366.5, 484.5),"ac_sykt_shadow.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(409, 630),"ac_syjt_yt.png",{anchorCcp=ccp(0.5,0.5)})

    self.leftArm = G_addSp(self.bgLayer,ccp(387.5, 544.5),"ac_sykt_lefthand.png",{anchorCcp=ccp(0.887,0)})
    G_addSp(self.bgLayer,ccp(383, 541.5),"ac_sykt_zbz.png",{anchorCcp=ccp(0.5,0.5)})

    self.rightArm = G_addSp(self.bgLayer,ccp(486.5, 710),"ac_sykt_righthand.png",{anchorCcp=ccp(0.014,0.13)})
    local ybrot1 = CCRotateTo:create(1, -3)
    local ybrot2 = CCRotateTo:create(1, 3)
    local ybseq = CCSequence:createWithTwoActions(ybrot1,ybrot2)
    local ybrep = CCRepeatForever:create(ybseq)
    self.rightArm:runAction(ybrep)

    self.rightline = G_addSp(self.bgLayer,ccp(486.5, 780.5),"ac_sykt_rightLine.png",{anchorCcp=ccp(0.02,0.5)})
    local ylrot1 = CCRotateTo:create(1,22)
    local ylrot2 = CCRotateTo:create(1,27)
    local ylsc1 = CCScaleTo:create(1,1)
    local ylsc2 = CCScaleTo:create(1,1.04)
    local ylseq1 = CCSequence:createWithTwoActions(ylrot1,ylrot2)
    local ylseq2 = CCSequence:createWithTwoActions(ylsc1,ylsc2)
    local ylspa = CCSpawn:createWithTwoActions(ylseq1,ylseq2)
    local ylrep = CCRepeatForever:create(ylspa)
    self.rightline:runAction(ylrep)

    G_addSp(self.bgLayer,ccp(383.5, 810),"ac_sykt_sun.png",{anchorCcp=ccp(0.5,0.5)})

    G_addOneEff(self.bgLayer,ccp(400,396),10,"ac_sykt_zzsh1",{anchorCcp=ccp(0.5,0.5),isblend=setBlend,blendInfo={GL_SRC_ALPHA, GL_ONE}})
    G_addOneEff(self.bgLayer,ccp(542,496),15,"ac_sykt_zzsh2",{anchorCcp=ccp(0.5,0.5),isblend=setBlend,blendInfo={GL_SRC_ALPHA, GL_ONE}})
end


function acMmmyTab1:initTableView()
    local sy=G_SH-178
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1,timeStr2 = acMmmyVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel1)/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 0),childNum=12})
    timeLabel1:setPositionX(G_SW/2 - G_getW(timeLabel11)/2)
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("ac_jtzg_lab4")..":", fontSize, {anchorCcp=ccp(0.5, 1),childNum=12,fColor=G_subTitleColor})
    local timeLabel22 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel2)/2, sy), timeStr2, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    timeLabel2:setPositionX(G_SW/2 - G_getW(timeLabel22)/2)
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 6, "ac_mmmy_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}})
    
    -- G_addSp_noPlist(self.bgLayer,"public/acMmmy/acMmmy_bkg1.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})

    self:addForeverEff()
    self:showOther()
end

function acMmmyTab1:showOther()
    self.doTick = false
    if self ~= nil and self.uiNode ~= nil then
        self.uiNode:stopAllActions()
		self.uiNode:removeFromParentAndCleanup(true)
		self.uiNode = nil
	end

	self.uiNode = CCNode:create()
	self.uiNode:setPosition(0,0)
	self.bgLayer:addChild(self.uiNode,3)

    local vo = acMmmyVoApi:getAcVo()
    local cfg = acMmmyVoApi:getAcCfg()

    local function showProgSD()
        local function closeCF()
            if self.parent and self.parent.update then
                self.parent:update()
            end
        end
        acMmmyVoApi:showProgSD(self.layerNum+1,closeCF)
    end
    local progBoxSp = G_addSp(self.uiNode, ccp(65,G_SH-240), "acMmmy_progBox.png", {anchorCcp=ccp(0.5,0.5), childNum=1, callFun=showProgSD,layerNum=self.layerNum, touchNum=3})
    local pro,cValue,maxValue = 0,math.min((vo.prog or 0),cfg.progList[#cfg.progList].prog),cfg.progList[#cfg.progList].prog
    local showc,showm = cValue,maxValue
    for k, v in pairs(cfg.progList) do
        if not vo.prd or vo.prd["i"..k] ~= 1 then
            if cValue < v.prog then
                cValue = cValue - (cfg.progList[k-1] and cfg.progList[k-1].prog or 0)
                maxValue = cfg.progList[k].prog - (cfg.progList[k-1] and cfg.progList[k-1].prog or 0)
            else
                cValue,maxValue = cfg.progList[k].prog,cfg.progList[k].prog
            end
            showm = cfg.progList[k].prog
            break
        end
    end
    showc = math.min(showc,showm)
    AddProgramTimer(self.uiNode,ccp(65,G_SH-272),11,22,"","acMmmy_prog1.png","acMmmy_prog2.png",33,1,1,nil,20,3)
    local progress = tolua.cast(self.uiNode:getChildByTag(11),"CCProgressTimer")
    progress:setPercentage(100*cValue/maxValue)
    G_addLb(self.uiNode, ccp(65,G_SH-289), showc.."/"..showm, 20, {anchorCcp=ccp(0.5,0.5)})

    local itemNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(FormatItem(cfg.suProp)[1].key)))
    local itemNumSp = G_addSp(self.uiNode, ccp(G_SW-100,G_SH-240), "acMmmy_itemNumBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addSp(itemNumSp, ccp(0,G_getH(itemNumSp)/2), FormatItem(cfg.suProp)[1].pic, {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1, scale=0.5})
    G_addLb(itemNumSp, ccp(G_getW(itemNumSp)/2,G_getH(itemNumSp)/2), itemNum, 20, {anchorCcp=ccp(0.5,0.5)})
    local function touchAddSp()
        local wayTb = cfg.getActive
        local function closeCF()
            if self.parent and self.parent.update then
                self.parent:update()
            end
        end
        local params = {closeCallBack = closeCF,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 570, height = 730, dataTb={acType="mmmy", wayTb=wayTb, noTouch=true}}
        G_acPropGetWaySD(params)
    end
    G_addSp(itemNumSp, ccp(G_getW(itemNumSp),G_getH(itemNumSp)/2), "acMmmy_plus.png", {anchorCcp=ccp(1,0.5), childNum=1, scale=1, callFun=touchAddSp,layerNum=self.layerNum, touchNum=3})

    local bgPosX,bgPosY = 84,250
    self.slotTb = {}
    local totalData = vo.qdata or {}
    for i = 1, 4, 1 do
        self.slotTb[i] = {}
        self.slotTb[i].bg = G_addSp(self.uiNode, ccp(bgPosX,bgPosY), "acMmmy_slotb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
        self.slotTb[i].boxSp = G_addSp(self.uiNode, ccp(bgPosX,bgPosY+17), "acMmmy_box_b1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, scale=0.55})
        self.slotTb[i].rewardEff = G_addOneEff(self.uiNode, ccp(bgPosX,bgPosY),10,"ac_sykt_canReward",{anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
        self.slotTb[i].timeBg = G_addSp(self.uiNode, ccp(bgPosX-6,bgPosY-35), "acMmmy_timeBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3, scale=1})
        self.slotTb[i].timeLb = G_addLb(self.slotTb[i].timeBg, ccp(G_getW(self.slotTb[i].timeBg)/2+15,G_getH(self.slotTb[i].timeBg)/2), "00:00:00", 20, {anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.slotTb[i].timeLb, ccp(-7,11.5), "acMmmy_timeIcon.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1, scale=1})
        self.slotTb[i].timeEff = G_addOneEff(self.uiNode,ccp(bgPosX+10,bgPosY+33),10,"ac_sykt_training",{childNum=2,anchorCcp=ccp(0.5,0.5),isblend=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
        self.slotTb[i].timeEff:setRotation(-23)
        self.slotTb[i].btnSp = G_addSp(self.uiNode, ccp(bgPosX,bgPosY-85.5), "acMmmy_btn3.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=9, scale=1})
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
            if slotData.s ~= 1 then
                if base.serverTime > (vo.et - 86400) then
                    do
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb9"),28)
                        return
                    end
                end
                --未解锁状态 i=4时直购 其他情况钻石购买
                if i == 4 then
                    self:showZG()
                elseif i == 2 or i == 3 then
                    local costGem = cfg.gemQue[i-1]
                    local function buyFunc()
                        local function requestCallBack()
                            if self.parent and self.parent.update then
                                self.parent:update()
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb5"),28)
                            end
                        end
                        acMmmyVoApi:unlockSlotGem(requestCallBack,i,costGem)
                    end
            
                    local tipStr = getlocal("acMmmy_lb3", {costGem})
                    -- G_checkGem(costGem,tipStr,self.layerNum+1, buyFunc)
                    local function callfunc()
                        buyFunc()
                    end
                    local item={u={gems = costGem}}
                    item=FormatItem(item)[1]
                    acMmmyVoApi:showUsePropSD(self.layerNum+1,item,callfunc,tipStr)
                end                
            else
                if not slotData.t then
                    if base.serverTime > (vo.et - 86400) then
                        do
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb9"),28)
                            return
                        end
                    end
                    --派遣
                    local function requestCallBack()
                        if self.parent and self.parent.update then
                            self.parent:update()
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb6"),28)
                        end
                    end
                    acMmmyVoApi:send(requestCallBack,i)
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
                            acMmmyVoApi:accelerate(requestCallBack,i)
                        end
                        local params = {}
                        params.content = getlocal("acMmmy_lb17",{FormatItem(cfg.suProp)[1].name})
                        params.name = "ac_mmmy1"
                        if G_checkNeedPrompt(params.name)==true then
                            local function confirmFunc()
                                accFunc()
                            end
                            G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
                        else
                            accFunc()
                        end
                    else
                        --领取
                        local function requestCallBack()
                            if self.parent and self.parent.update then
                                self.parent:update()
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb8"),28)
                            end
                        end
                        acMmmyVoApi:takeReward(requestCallBack,i)
                    end
                end
            end
        end
        self.slotTb[i].maskSp = G_addSp(self.uiNode, ccp(bgPosX,bgPosY), "acMmmy_sPic.png", {anchorCcp=ccp(0.5,0.5), childNum=8, scale=1, callFun=touchSlotSp,layerNum=self.layerNum, touchNum=3})
        G_addSp(self.slotTb[i].maskSp, ccp(G_getW(self.slotTb[i].maskSp)/2,G_getH(self.slotTb[i].maskSp)/2+20), "acMmmy_lock.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})

        bgPosX = bgPosX + 158
    end

    local function sendAll()
        if base.serverTime > (vo.et - 86400) then
            do
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb9"),28)
                return
            end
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
            do
                return
            end
        end
        local function requestCallBack()
            if self.parent and self.parent.update then
                self.parent:update()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb6"),28)
            end
        end
        acMmmyVoApi:send(requestCallBack)
    end
    local sendBtn = G_addBtn(self.uiNode,self.layerNum,ccp(190,70),getlocal("acMmmy_btn5",{}),"acMmmy_btn2.png","acMmmy_btn2.png",sendAll,{anchorCcp=ccp(0.5,0.5),touchNum=3})
    local sendNum = 0
    if vo.qdata and next(vo.qdata) then
        for k, v in pairs(vo.qdata) do
            if v.s == 1 and not v.t then
                sendNum = sendNum + 1
            end
        end
    end
    if sendNum == 0 then
        sendBtn:setEnabled(false)
    end

    local function accAll()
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
        acMmmyVoApi:accelerate(requestCallBack)
    end
    local function checkAcc()
        local params = {}
        params.content = getlocal("acMmmy_lb20",{FormatItem(cfg.suProp)[1].name})
        params.name = "ac_mmmy2"
        if G_checkNeedPrompt(params.name)==true then
            local function confirmFunc()
                accAll()
            end
            G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
        else
            accAll()
        end
    end

    local accBtn = G_addBtn(self.uiNode,self.layerNum,ccp(G_SW-190,70),getlocal("acMmmy_btn6",{}),"acMmmy_btn8.png","acMmmy_btn8.png",checkAcc,{anchorCcp=ccp(0.5,0.5),touchNum=3})
    G_addSp(self.uiNode, ccp(G_SW-185,115), FormatItem(cfg.suProp)[1].pic, {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1, scale=0.5})
    local needNum = 0
    if vo.qdata and next(vo.qdata) then
        for k, v in pairs(vo.qdata) do
            if v.t and tonumber(v.t) and base.serverTime < tonumber(v.t) then
                needNum = needNum + math.ceil((tonumber(v.t) - base.serverTime)/cfg.suTime)
            end
        end
    end
    local needNumLb = G_addLb(self.uiNode, ccp(G_SW-180,115), needNum, 20, {anchorCcp=ccp(0,0.5)})
    if needNum == 0 or itemNum < needNum then
        needNumLb:setColor(G_ColorRed)
        accBtn:setEnabled(false)
    end
    self.needNumLb = needNumLb
    self.accBtn = accBtn

    local function doauto()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function requestCallBack(costNum)
            if self.parent and self.parent.update then
                self.parent:update()
                if costNum and costNum > 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb11"),28)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb19"),28)
                end
            end
        end
        acMmmyVoApi:doauto(requestCallBack)
    end
    local function checkAcc2()
        local params = {}
        params.content = getlocal("acMmmy_lb18",{FormatItem(cfg.suProp)[1].name})
        params.name = "ac_mmmy3"
        if G_checkNeedPrompt(params.name)==true then
            local function confirmFunc()
                doauto()
            end
            G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
        else
            doauto()
        end
    end

    -- local autoBtn = G_addSp(self.uiNode, ccp(565,77), "acMmmy_btn7.png", {anchorCcp=ccp(0.5,0.5), childNum=8, scale=1, callFun=checkAcc2,layerNum=self.layerNum, touchNum=3})
    -- G_addLb(autoBtn, ccp(G_getW(autoBtn)/2,-2), getlocal("acMmmy_btn7"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    self.doTick = true
    self:tick()
end

function acMmmyTab1:refreshCD()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        local vo = acMmmyVoApi:getAcVo()
        local cfg = acMmmyVoApi:getAcCfg()
        local totalData = vo.qdata or {}

        for i = 1, 4, 1 do
            local slotData = totalData[i] or {}
            if slotData.s ~= 1 then
                --未解锁状态 背景图片根据栏位显示s1或s2 隐藏宝箱图片 显示锁 隐藏倒计时
                self.slotTb[i].bg:setVisible(true)
                self.slotTb[i].boxSp:setVisible(false)
                self.slotTb[i].rewardEff:setVisible(false)
                self.slotTb[i].maskSp:setVisible(true)
                self.slotTb[i].timeBg:setVisible(false)
                self.slotTb[i].timeEff:setVisible(false)
                if i == 4 then
                    self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slots2.png"))
                else
                    self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slots1.png"))
                end
                self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_btn3.png"))
                self.slotTb[i].btnLb:setString(getlocal("acMmmy_btn1"))
            else
                if not slotData.t then
                    --已解锁未派遣 背景图片显示s1 隐藏宝箱图片 隐藏锁 倒计时显示预计时间
                    self.slotTb[i].bg:setVisible(true)
                    self.slotTb[i].boxSp:setVisible(false)
                    self.slotTb[i].rewardEff:setVisible(false)
                    self.slotTb[i].maskSp:setVisible(false)
                    self.slotTb[i].timeBg:setVisible(true)
                    self.slotTb[i].timeEff:setVisible(false)
                    self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slots1.png"))
                    self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_btn6.png"))
                    self.slotTb[i].btnLb:setString(getlocal("acMmmy_btn2"))
                    self.slotTb[i].timeLb:setString(G_getTimeStr(cfg.queTime))
                else
                    if base.serverTime < tonumber(slotData.t) then
                        --已解锁已派遣未完成 背景图片显示s1 隐藏宝箱图片 隐藏锁 显示倒计时
                        self.slotTb[i].bg:setVisible(true)
                        self.slotTb[i].boxSp:setVisible(false)
                        self.slotTb[i].rewardEff:setVisible(false)
                        self.slotTb[i].maskSp:setVisible(false)
                        self.slotTb[i].timeBg:setVisible(true)
                        self.slotTb[i].timeEff:setVisible(true)
                        self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slots1.png"))
                        self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_btn3.png"))
                        self.slotTb[i].btnLb:setString(getlocal("acMmmy_btn3"))
                        self.slotTb[i].timeLb:setString(G_getTimeStr(math.max(0,(tonumber(slotData.t) - base.serverTime))))
                    else
                        --已完成未领取 背景图片显示b1 根据结果品质显示宝箱图片 隐藏锁 隐藏倒计时
                        self.slotTb[i].bg:setVisible(true)
                        self.slotTb[i].boxSp:setVisible(true)
                        self.slotTb[i].rewardEff:setVisible(true)
                        self.slotTb[i].maskSp:setVisible(false)
                        self.slotTb[i].timeBg:setVisible(false)
                        self.slotTb[i].timeEff:setVisible(false)
                        self.slotTb[i].bg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_slotb1.png"))
                        self.slotTb[i].boxSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_box_"..(FormatItem(slotData.cr)[1].key)..".png"))
                        self.slotTb[i].btnSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acMmmy_btn4.png"))
                        self.slotTb[i].btnLb:setString(getlocal("acMmmy_btn4"))
                    end
                end
            end
        end

        local itemNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(FormatItem(cfg.suProp)[1].key)))
        local needNum = 0
        if vo.qdata and next(vo.qdata) then
            for k, v in pairs(vo.qdata) do
                if v.t and tonumber(v.t) and base.serverTime < tonumber(v.t) then
                    needNum = needNum + math.ceil((tonumber(v.t) - base.serverTime)/cfg.suTime)
                end
            end
        end
        if needNum == 0 or itemNum < needNum then
            self.needNumLb:setColor(G_ColorRed)
            self.accBtn:setEnabled(false)
        end
        self.needNumLb:setString(needNum)
    end
end

function acMmmyTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        local vo = acMmmyVoApi:getAcVo()
        local cfg = acMmmyVoApi:getAcCfg()
        self:showOther()
    end
end

function acMmmyTab1:tick()
    if self.doTick == true then
        self:refreshCD()
    end
end

function acMmmyTab1:showZG()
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

    local vo = acMmmyVoApi:getAcVo()
    local cfg = acMmmyVoApi:getAcCfg()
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

    local price = cfg.rChargeCN
    local vip = cfg.vipPointCN
    if G_isGermony() then
        price = cfg.rChargeGEM
        vip = cfg.vipPointGEM
    elseif kingBattleVoApi:getPlatId() == "ship_us" then
        price = cfg.rChargeNA
        vip = cfg.vipPointNA
    end
    local function unlock()
        -- print("解锁高级奖励")
        local six=price
        local parStr=((zgmatchCfg.mmmy+six-1).."_1")
        if G_curPlatName()=="0" then
            --- 直购测试接口 --------
            -- local function realSwitchSubTab(fn,data)
            --     local ret,sData=base:checkServerData(data)
            --     if ret==true and sData.data.mmmy then
            --         G_closeAllCommonDialog()
            --         self:close()
            --     end
            -- end
            -- socketHelper:mmmy_test(parStr,realSwitchSubTab)
            --- 直购测试接口 --------
        else
            if kingBattleVoApi:getPlatId() == "ship_us" then
                G_goZeroPay(price, parStr, newLayerNum)
            else
                G_gotoPay(six,parStr,newLayerNum)
            end
            self:close()
            G_closeAllCommonDialog()
        end
    end

    local vipPic = G_addSp(zgbg,ccp(G_getW(zgbg)/2-25,10),"vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    local vipNum = G_addLb(zgbg,ccp(G_getW(zgbg)/2+25,10),""..vip,20,{anchorCcp=ccp(0.5,0.5)})

    local moneyNum,mType = G_getMoneyName(price)

    local buyBtn = G_addBtn(zgbg,newLayerNum,ccp(G_getW(zgbg)/2,-40),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"acMmmy_btn5.png","acMmmy_btn5.png",unlock,{anchorCcp=ccp(0.5,0.5),touchNum=7})

end