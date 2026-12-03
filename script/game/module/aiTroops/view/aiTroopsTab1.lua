--USE_PRINT_R = 1
aiTroopsTab1=commonDialog:new()

function aiTroopsTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.selectData=nil
    self.shipSp=nil
    self.makeExp=0
    self.needUpdate=false
    return nc
end 

function aiTroopsTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function aiTroopsTab1:initTableView()
    local bkg1=G_addSp_noPlist(self.bgLayer, "public/aiTroops/aiBkg3.jpg", ccp(G_SW*0.5,0), {anchorCcp=ccp(0.5,0)})
    bkg1:setScaleX(G_SW/G_getW(bkg1))
    bkg1:setScaleY((G_SH-80)/G_getH(bkg1))

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-100, G_SH-210), 9, "aitroops_tab1_info",{childNum=3,touchNum=5, scale=0.8, anchorCcp=ccp(0.5,0.5),paramTb={{},{3},{},{},{},{},{12},{},{aiTroopsCfg.dayProNum}}})

    self.tvW=G_SW
    self.tvH=G_SH-160
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsTab1:tick()
    local vo=AITroopsFleetVoApi:getAiTroopsVo()

    if self.bgLayer and self.tv then
        if aiTroopsVoApi:canMakeExp()==true and self.makeLb then
            self.makeExp=aiTroopsVoApi:getMakeExp()
            self.makeLb = tolua.cast(self.makeLb,"CCLabelTTF")
            self.makeLb:setString(getlocal("aiTroops_lb85",{self.makeExp, aiTroopsCfg.expStore}))
            self.drawBtn:setEnabled(self.makeExp>0)
        end
        if self.curProduce and vo.allQueue[self.curProduce] and vo.allQueue[self.curProduce].et and self.proSp2 then
            if vo.allQueue[self.curProduce].et>=base.serverTime then
                local maxNum=vo.allQueue[self.curProduce].et-vo.allQueue[self.curProduce].st
                local curNum=base.serverTime-vo.allQueue[self.curProduce].st
                curNum=math.min(curNum, maxNum)
                local timeStr=GetTimeForItemStrState(maxNum-curNum)
                self.proSp2:setScaleX(curNum/maxNum)
                self.proLb2:setString(timeStr)
            end
        end

        if self.curProduce and vo.allQueue[self.curProduce] and vo.allQueue[self.curProduce].et then
            local time=base.serverTime-vo.allQueue[self.curProduce].et
            if time>0 and time<6 then
                self.needUpdate=true
            end
        end
        if self.needUpdate==true then
            self.needUpdate=false
            self:updateUI()
        end
    end
end


function aiTroopsTab1:tvHandler(cell,idx,cellH)
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    local isMakeLimit=vo.speed.p>=aiTroopsCfg.dayProNum
    self.needUpdate=false

    local bkg2=G_addSp(cell, ccp(self.tvW*0.5,self.tvH), "ai_tab1_bkg1.png", {anchorCcp=ccp(0.5,1)})
    local bkg3=G_addSp(cell, ccp(self.tvW*0.5,self.tvH-G_is5x(380,320)), "yh_aiTroops_bkg.png", {anchorCcp=ccp(0.5,1)})
    local bkg2W=G_getW(bkg2)
    local bkg2H=G_getH(bkg2)
    local bkg3W=G_getW(bkg3)
    local bkg3H=G_getH(bkg3)

    G_addSp(bkg2, ccp(G_getW(bkg2)*0.5, G_getH(bkg2)*0.5+30), "aitroops_t23_info.png", {anchorCcp=ccp(0.5,0.5)})
    local qPosTb=ccp(500, 80)

    local quan1=G_addSp(bkg2, qPosTb, "ai_quan1.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(quan1, 360, 10, {isForever=true, isRevert=true})

    local quan2=G_addSp(bkg2, qPosTb, "ai_quan2.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(quan2, 360, 10, {isForever=true})

    local quan3=G_addSp(bkg2, qPosTb, "ai_quan3.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(quan3, 360, 10, {isForever=true, isRevert=true})

    local curState=1 --1待生产 2有队列在生产中 3全生产完待领取
    local curProduce = 0
    local canReward=false
    local canSpeed = false

    for k, v in pairs(vo.allQueue) do
        if v.et and v.et<=base.serverTime then
            curProduce = k
            curState=3
            canReward = true
        elseif v.et and v.et>base.serverTime then
            curState=2
            curProduce = k
            self.curProduce = curProduce
            canSpeed = true
            break
        end
    end

    local function drawFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                local rd=aiTroopsCfg.produceProp[1].r
                rd.at[1].exp=self.makeExp
                FormatItem2(rd, false, true)
                self:updateUI()
            end
        end
        socketHelper:aitroop_getexp(realSwitchSubTab)
    end

    local isFirst=not G_getCache("ai_troops_jh1")
    local function jhFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb11"),30)
                self:updateUI()
                if isFirst==true and aiTroopsGuideMgr.isGuiding == false then
                    self:showTips("aiTroops_lb88")
                end

                if aiTroopsGuideMgr.isGuiding == true then
                    aiTroopsGuideMgr:toNextStep()
                end
            end
        end
        if isFirst==true and aiTroopsGuideMgr.isGuiding == false then
            self:showTips("aiTroops_lb87")
            G_setCache("ai_troops_jh1", "first")
            do return end
        end
        socketHelper:aitroop_actexp(realSwitchSubTab)
    end
    local btnPos=ccp(bkg2W*0.5, G_is5x(-8,130))
    local drawBtn
    if aiTroopsVoApi:canMakeExp()==true then
        self.makeLb=G_addLb(bkg2, ccp(btnPos.x, btnPos.y), getlocal("aiTroops_lb85",{self.makeExp, aiTroopsCfg.expStore}), 25, {fColor=G_ColorEquipGreen ,anchorCcp=ccp(0.5,0)})
        drawBtn=G_addBtn(bkg2, self.layerNum, btnPos, getlocal("ac_anniversary2_btn_get"), "ai_tab1_btn_lv.png", "ai_tab1_btn_lv.png", drawFun, {anchorCcp=ccp(0.5,1)})
    else
        drawBtn=G_addBtn(bkg2, self.layerNum, btnPos, getlocal("aiTroops_lb10"), "ai_tab1_btn_lv.png", "ai_tab1_btn_lv.png", jhFun, {anchorCcp=ccp(0.5,1)})
    end
    self.drawBtn=drawBtn

    G_addLb(bkg2, ccp(40,bkg2H-70), getlocal("aiTroops_lb12",{FormatNumber(vo.exp)}), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    G_addWrapLb(bkg2, ccp(40, 40), getlocal("aiTroops_lb60"), G_getLS(22,18), bkg2W-120, {anchorCcp=ccp(0,0)})

    local function exFun()
        local tCfg=self.selectData[2]
        local aiCfg=self.selectData[3]
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                tankVoApi:addTank(tonumber(tCfg.sid), -1*aiTroopsCfg.shipNum, true)

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb13"),30)
                self:updateUI()

                if aiTroopsGuideMgr.isGuiding == true then
                    aiTroopsGuideMgr:toNextStep()
                end
            end
        end
        local vo=AITroopsFleetVoApi:getAiTroopsVo()
        local ixs=aiCfg.index
        local pNum=0
        if vo.fp==0 then
            ixs=1
            pNum=1
        end
        socketHelper:aitroop_probox("a"..tCfg.sid, ixs, pNum, realSwitchSubTab)
    end

    local function selectShipFun()
        if isMakeLimit==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb96"),30)
            return
        end
        local function callBack(info)
            self.selectData=info
            exFun()
        end
        aiTroopsVoApi:showSelectDialog(self.layerNum+1,callBack)
    end

    local function showRewardFun(idx)
        local cfg
        if vo.allQueue[curProduce] and vo.allQueue[curProduce].i then
            cfg=aiTroopsCfg.shipGroup[vo.allQueue[curProduce].i]
        end
        if idx and type(idx) == "number" then
            cfg=aiTroopsCfg.shipGroup[vo.allQueue[idx].i]
        end
        local getExp=cfg.r.at[1].exp
        rdTb=aiTroopsCfg[cfg.pool][1].reward
        
        local award = FormatItem(rdTb,nil,true)
        local sd=aiShowRewardDialog:new()
        sd:init(self.layerNum+1,award,getlocal("aiTroops_lb45", {getExp}))
    end

    local btnCcp=ccp(G_getW(bkg3)-100, 35)
    if isMakeLimit==false then
        G_addLb(bkg3, ccp(G_getW(bkg3)*0.5, 150), getlocal("aiTroops_lb75"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    end

    if curState==1 then
    elseif curState==2 then
        self:initEff(bkg3)
        local cfg=aiTroopsCfg.shipGroup[vo.allQueue[curProduce].i]
        G_addSp(bkg3, ccp(bkg3W*0.5,280), "ai_box"..cfg.quality..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showRewardFun})
        local maxNum=vo.allQueue[curProduce].et-vo.allQueue[curProduce].st
        local curNum=base.serverTime-vo.allQueue[curProduce].st
        curNum=math.min(curNum, maxNum)
        local timeStr=GetTimeForItemStrState(maxNum-curNum)
        self.bkgSp2,self.proSp2,self.proLb2=G_addPro(bkg3, ccp(bkg3W*0.5-190,190), "ai_tab1_pro.png", "ai_tab1_proBkg.png", curNum, maxNum, {anchorCcp=ccp(0.5,1), childNum=2, proStr=timeStr})
        self.proLb2:setPosition(ccp(G_getW(self.bkgSp2)*0.5,30))
    elseif curState==3 then
        local cfg=aiTroopsCfg.shipGroup[vo.allQueue[curProduce].i]
        G_addSp(bkg3, ccp(bkg3W*0.5,260), "ai_box"..cfg.quality..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showRewardFun})
        G_addLb(bkg3, ccp(bkg3W*0.5, 185), getlocal("aiTroops_lb17"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    end

    local function addBoxAnimation(giftBox)--箱子摇晃的动画
        local time = 0.1
        local rotate1=CCRotateTo:create(time, 30)
        local rotate2=CCRotateTo:create(time, -30)
        local rotate3=CCRotateTo:create(time, 20)
        local rotate4=CCRotateTo:create(time, -20)
        local rotate5=CCRotateTo:create(time, 0)
        local delay=CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        giftBox:runAction(repeatForever)
    end

    --队列中的4个位置
    for i = 1, 4, 1 do
        local usePic = "yh_aiTroops_fleetBkg.png"
        local callFun = selectShipFun
        local function nilFun()
            showRewardFun(i)
        end
        if vo.allQueue[i] then
            callFun = nilFun
        end
        local choosePic = G_addSp(bkg3, ccp(80+(i-1)*140,82), usePic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=callFun})
        if vo.allQueue[i] then
            local cfg = aiTroopsCfg.shipGroup[vo.allQueue[i].i]
            local boxSp = G_addSp(choosePic, ccp(G_getW(choosePic)/2,G_getH(choosePic)/2), "ai_box"..cfg.quality..".png", {anchorCcp=ccp(0.5,0.5),scale=0.5})
            if vo.allQueue[i].et > base.serverTime then
                if i == curProduce then
                    G_addRectFlicker(choosePic,1.2,1.2,ccp(55,55),nil)
                    G_addLb(choosePic, ccp(G_getW(choosePic)/2, -1), getlocal("chuanwu_scene_process"), G_getLS(18,14), {anchorCcp=ccp(0.5,1)})
                else
                    G_addLb(choosePic, ccp(G_getW(choosePic)/2, -1), getlocal("aiTroops_yhlb1"), G_getLS(18,14), {anchorCcp=ccp(0.5,1)})
                end
            else
                addBoxAnimation(boxSp)
                G_addLb(choosePic, ccp(G_getW(choosePic)/2, -1), getlocal("canReward"), G_getLS(18,14), {anchorCcp=ccp(0.5,1),fColor=G_PropertyColor18})
            end
        end

        if i~=4 then--3个小箭头
            G_addSp(bkg3, ccp(150+(i-1)*140,82), "yh_aiTroops_left.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=callFun})
        end
    end

    local function speedFun()
        local costNum,timeNum=aiTroopsVoApi:getSpeedCost(curProduce)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                playerVoApi:setGems(playerVoApi:getGems()-costNum)

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb15"),30)
                self:updateUI()
            end
        end
        local function callFun()
            if self.curProduce and vo.allQueue[self.curProduce] and vo.allQueue[self.curProduce].et and vo.allQueue[self.curProduce].et > base.serverTime then
                socketHelper:aitroop_speed(self.curProduce, costNum, realSwitchSubTab)
            end
        end
        if aiTroopsGuideMgr.isGuiding == true then
        elseif vo.speed.n>=aiTroopsCfg.dayProNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb91"),30)
        else
            G_checkGem(costNum,getlocal("aiTroops_lb63",{timeNum,costNum}),self.layerNum,callFun)
        end
    end

    local function drawBoxFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                FormatItem2(sData.data.reward, false, true)
                
                if aiTroopsGuideMgr.isGuiding == true then
                    aiTroopsGuideMgr:toNextStep()
                end
                self:updateUI()
            end
        end
        socketHelper:aitroop_getbox(1, realSwitchSubTab)
    end

    local getBtn = G_addBtn(bkg3, self.layerNum, ccp(170, -50), nil, "ai_tab1_btn_lv.png", "ai_tab1_btn_lv.png", drawBoxFun, {anchorCcp=ccp(0,0),enabled=canReward})
    local getBtnLb = G_addLb(getBtn, ccp(G_getW(getBtn)/2,G_getH(getBtn)/2), getlocal("ac_lphm_lab4"), G_getLS(22,16), {anchorCcp=ccp(0.5,0.5)})
    G_addBtn(bkg3, self.layerNum, ccp(G_getW(bkg3)-100, -50), getlocal("aiTroops_lb14"), "ai_tab1_btn_huang.png", "ai_tab1_btn_huang.png", speedFun, {anchorCcp=ccp(0.5,0),enabled=canSpeed})
    getBtn:setScaleX(-1)
    getBtnLb:setScaleX(-1)

    local function tjFun()
        local sd=aiTroopsShowDialog:new()
        sd:init(self.layerNum+1)
    end
    G_addBtn(bkg3, self.layerNum, ccp(60,G_getH(bkg3)-82), "", "ai_tab1_tj.png", "ai_tab1_tj.png", tjFun, {childNum=10, anchorCcp=ccp(0.5,0)})
    G_addLb(bkg3, ccp(60,G_getH(bkg3)-82), getlocal("aiTroops_lb56"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local function limitFun()
        local function callFun()
            self:updateUI()
        end
        local sd=aiTroopsQiangDuDialog:new()
        sd:init(self.layerNum, callFun)
    end
    G_addBtn(bkg3, self.layerNum, ccp(G_getW(bkg3)-60,G_getH(bkg3)-82), "", "ai_tab1_limit.png", "ai_tab1_limit.png", limitFun, {childNum=10, anchorCcp=ccp(0.5,0)})

    if self:isShowTip()==true then
        G_addSp(bkg3, ccp(G_getW(bkg3)-38, G_getH(bkg3)-30), "NumBg.png", {anchorCcp=ccp(0.5,0.5)})
    end

    local tipStr=isMakeLimit==true and getlocal("aiTroops_lb96") or getlocal("aiTroops_lb95", {vo.speed.p, aiTroopsCfg.dayProNum})
    local tipColor=isMakeLimit==true and G_ColorRed
    G_addWrapLb(bkg3, ccp(bkg3W*0.5, bkg3H-35), tipStr, G_getLS(22,18), 500, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=tipColor})
end

function aiTroopsTab1:isShowTip()
    local saveIdx=G_getCache("aiTroopsRed") or 0
    if saveIdx=="" then
        saveIdx=0
    end
    local totalQD=aiTroopsVoApi:getAllQd()
    local curIdx=0
    for k,v in pairs(aiTroopsCfg.shipUnlock) do
        if totalQD>=v.unlockQd then
            curIdx=k
        end
    end
    if curIdx>tonumber(saveIdx) then
        return true
    end
    return false
end

function aiTroopsTab1:showTips(str)
    local sd=smallDialog:new()
    local tabStr={"\n", "\n", getlocal(str), "\n", "\n"}
    local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 500),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(22,18))
    sceneGame:addChild(dialogLayer,self.layerNum+1)
    dialogLayer:setPosition(ccp(0,0))
end

function aiTroopsTab1:initEff(parent)
    local bkgW=G_getW(parent)
    local bkgH=G_getH(parent)
    local cPosTb=ccp(287, 270)
    local cPosTb2=ccp(287, 280)

    -- zhuan00：时间0-4s，顺时针旋转：0-360，正常模式
    local zhuan00=G_addSp(parent, cPosTb, "ai_tab1_eff_zhuan1.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(zhuan00, 360, 4, {isForever=true})

    -- zhuan01：时间0-4s，逆时针旋转：360-0，正常模式
    local zhuan01=G_addSp(parent, cPosTb, "ai_tab1_eff_zhuan2.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(zhuan01, 360, 4, {isForever=true, isRevert=true})

    -- zhuan02：时间0-4s，顺时针旋转：0-360，正常模式
    local zhuan02=G_addSp(parent, cPosTb, "ai_tab1_eff_zhuan3.png", {anchorCcp=ccp(0.5,0.5)})
    E_rotateBy(zhuan02, 360, 4, {isForever=true})

    -- kuang1：时间0-1s-2s-3s-4s：透明度：100%-0-100%-0-100%，正常模式
    local kuang1=G_addSp(parent, cPosTb2, "ai_tab1_eff_kuang1.png", {anchorCcp=ccp(0.5,0.5)})
    local acArr=CCArray:create()
    local fadeOut=CCFadeOut:create(1)
    local fadeIn=CCFadeIn:create(1)
    acArr:addObject(fadeOut)
    acArr:addObject(fadeIn)
    local seq=CCSequence:create(acArr)
    kuang1:runAction(CCRepeatForever:create(seq))

    -- kuang2：时间0-0.33-1.33-2.33-3.33-4 透明度：63%-43%-100%-43%-100%-63%，正常模式
    local kuang2=G_addSp(parent, cPosTb2, "ai_tab1_eff_kuang2.png", {anchorCcp=ccp(0.5,0.5)})
    kuang2:setOpacity(0)
    local acArr=CCArray:create()
    local fade1 = CCFadeTo:create(0.33,255*0.63)
    local fade2 = CCFadeTo:create(1,255*0.43)
    local fade3 = CCFadeTo:create(1,255)
    local fade4 = CCFadeTo:create(1,255*0.43)
    local fade5 = CCFadeTo:create(1,255)
    local fade6 = CCFadeTo:create(0.33,255*0.63)
    acArr:addObject(fade1)
    acArr:addObject(fade2)
    acArr:addObject(fade3)
    acArr:addObject(fade4)
    acArr:addObject(fade5)
    acArr:addObject(fade6)
    local seq=CCSequence:create(acArr)
    kuang2:runAction(CCRepeatForever:create(seq))

    -- 然后另一个缩放变化成-1,1
    -- 时间：      0-0.4-1.2-1.6-2-2.4-2.8-3.6-4
    -- 显示图序号：   3- 2 - 1 - 2 -3- 4 - 5 - 4 -3
    local playTb={3,2,1,2,3,4,5,4}
    local xx=G_addOneEff(parent, ccp(202, 210), 8, "ai_tab1_eff_tiao",{delay=0.4, playTb=playTb, anchorCcp=ccp(0,0), isblend=false})
    xx:setScaleX(-1)

    -- tiao序列动态，正常模式：
    -- 时间：          0-0.4-0.8-1.2-1.6-2.4-2.8-3.2-4
    -- 显示图序号：   1- 2 - 3 - 4 - 5 - 4 - 3 - 2 -1
    local playTb={1,2,3,4,5,4,3,2}
    G_addOneEff(parent, ccp(370, 210), 8, "ai_tab1_eff_tiao",{delay=0.4, anchorCcp=ccp(0,0), playTb=playTb, isblend=false})

    -- -- 完成：glow0放上去，oneone模式
    -- local glow0=G_addSp(parent, cPosTb, "ai_tab1_eff_glow0.png", {anchorCcp=ccp(0.5,0.5)})
    -- local blendFunc=ccBlendFunc:new()
    -- blendFunc.src=GL_ONE
    -- blendFunc.dst=GL_ONE
    -- glow0:setBlendFunc(blendFunc)

    -- glow1：时间0-0.67-1.33-2-2.67-3.33-4 透明度：100%-50%-100%-50%-100%-50%-100%，在最上层的oneone模式
    local glow1=G_addSp(parent, cPosTb2, "ai_tab1_eff_glow1.png", {anchorCcp=ccp(0.5,0.5)})
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE
    glow1:setBlendFunc(blendFunc)

    local acArr=CCArray:create()
    local fade1 = CCFadeTo:create(0.67,255*0.5)
    local fade2 = CCFadeTo:create(0.67,255)
    acArr:addObject(fade1)
    acArr:addObject(fade2)
    local seq=CCSequence:create(acArr)
    glow1:runAction(CCRepeatForever:create(seq))
end

function aiTroopsTab1:updateUI()
    if self ~= nil and self.tv ~= nil then
        if G_checkCanRrefreshAfterRequest(self.parent) == false then
            do return end
        end
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsTab1:dispose()
    self.curProduce=nil
    self.selectData=nil
    self.shipSp=nil
    self.makeExp=0
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
