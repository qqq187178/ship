acAliencardTab1 ={}
function acAliencardTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acAliencardTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.awardSpTb={}
    self.isPlaying=false
    self:initTableView()
    return self.bgLayer
end

function acAliencardTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg=CCSprite:create("public/acAliencardBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- upBg:setScaleY((G_VisibleSizeHeight-190)/upBg:getContentSize().height)
    upBg:setAnchorPoint(ccp(0.5,0))
    upBg:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
    self.bgLayer:addChild(upBg)

    if G_isIphone5() == false and G_isIphoneX() == false then
        upBg:setScaleY((G_VisibleSizeHeight-190)/upBg:getContentSize().height)
    end

    local function touchFun()
        if self.lightSp then
            self.lightSp:stopAllActions()
            self.lightSp:removeFromParentAndCleanup(true)
            self.lightSp=nil
        end
        if self.callFun then
            self.callFun()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchFun)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    self:initShenHe()
    self:initTitle()
    self:initBtn()
    self:initMid()
    self:updateUI()
    self:checkFreeBtn()
end

function acAliencardTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acAliencardVoApi:getAcVo()
    if vo then
      local timeStr=acAliencardVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_aliencard_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)
end

function acAliencardTab1:initBtn()
    local vo=acAliencardVoApi:getAcVo()
    self.isToday=acAliencardVoApi:isFree()
    local function clickBoxHandler()
        local titlestr=getlocal("ac_snowman_lab3")
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
        local award = FormatItem(vo.showAward[1],true,true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,titlestr,"TankInforPanel.png",CCSizeMake(600, 650),CCRect(130, 50, 1, 1),award,nil,btnStr,sureFun,false)

        -- G_showReward2(vo.showAward, self.layerNum + 1, CCSizeMake(600, 650), true, getlocal("ac_snowman_lab3"))
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(77, G_VisibleSizeHeight - 390)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.8)
    
    local awardLb = GetTTFLabel(getlocal("activity_bzdh_award"), 20)
    awardLb:setAnchorPoint(ccp(G_getLS(0.5,0), 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(77, G_VisibleSizeHeight - 390))

    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end

                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        if v[3] and v[3] == 1 then
                            desc=self.btnLb1
                        else
                            desc=self.btnLb2
                        end
                        reward = {}
                        if v[4] then
                            table.insert(reward, FormatItem(v[4][1])[1])
                        end
                        for m, n in pairs(v[2]) do
                            if n.se then
                                n.se2 = n.se
                                n.se = nil
                            end
                            table.insert(reward, FormatItem(n)[1])
                        end
                        local colorTb = {nil, G_ColorYellowPro, nil}
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:aliencard_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 80, G_VisibleSizeHeight - 390)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(G_VisibleSizeWidth - 80, G_VisibleSizeHeight - 390))


    --xxxxxxxx
    local oneGemSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemSp)
    oneGemSp:setPosition(ccp(165, 125))
    self.oneGemSp=oneGemSp
    
    local oneCostLb = GetTTFLabel(tostring(vo.cost1), 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165, 125))
    self.oneCostLb = oneCostLb

    local function clkHandler(num)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local vo=acAliencardVoApi:getAcVo()
        local costNum = num==1 and vo.cost1 or vo.cost2

        if num~=1 and acAliencardVoApi:isFree() == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Gqlh_has_free"), 30)
            do return end
        end

        if num==1 then
            self:daDian(1)
        else
            self:daDian(2)
        end

        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        local function touchBuy()
            local function xpzpLotteryCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.aliencard then
                    playerVoApi:setGems(playerVoApi:getGems() - vo.cost2)
                    acAliencardVoApi:updata(sData.data.aliencard)

                    local showReward=G_clone(sData.data.aliencard.reward)
                    if base.harmonyversion==1  and sData.data.aliencard.hReward then
                        table.insert(showReward,sData.data.aliencard.hReward[1])
                    end

                    FormatItem2(showReward,true,false)--添加,不显示
                    self.showReward=showReward
                    self.showReward2=G_clone(sData.data.aliencard.reward)
                    self:playEff()
                end
            end
            local free = 0
            if(acAliencardVoApi:isFree() == true)then
                free = 1
            end
            socketHelper:aliencard_lottery(num, free, xpzpLotteryCallback)
        end

        if playerVo.gems < tonumber(costNum) and acAliencardVoApi:isFree() == false then
            local lastNum = tonumber(costNum) - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {costNum, playerVo.gems, lastNum}), nil, self.layerNum + 1)
        else
            touchBuy()
        end
    end

    local function clkFun1()
        clkHandler(1)
    end
    local oneCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", clkFun1, 6, self.btnLb1, 22, 7)
    oneCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    oneCostBtn:setScale(0.9)
    self.oneCostBtn = oneCostBtn
    local oneCostMenu = CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    oneCostMenu:setPosition(ccp(170, 75))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470, 125))
    
    local tenCostLb = GetTTFLabel(tostring(vo.cost2), 22)
    tenCostLb:setAnchorPoint(ccp(0, 0.5))
    tenCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470, 125))
    self.tenCostLb = tenCostLb

    local function clkFun2()
        clkHandler(5)
    end    
    local multiCostBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", clkFun2, 8, self.btnLb2, 22, 9)
    multiCostBtn:setAnchorPoint(ccp(0.5, 0.5))
    multiCostBtn:setScale(0.9)
    self.multiCostBtn = multiCostBtn
    local multiCostMenu = CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiCostMenu:setPosition(ccp(480, 75))
    self.bgLayer:addChild(multiCostMenu)
end

function acAliencardTab1:initMid()
    local vo=acAliencardVoApi:getAcVo()
    self.beiSpTb={}
    self.zhengSpTb={}
    self.zhengItemTb={}
    local sx,sy
    local allAwardTb=FormatItem(vo.showAward[1],true,true)
    for iii=1,3 do
        sy=G_VisibleSizeHeight-450-100*iii
        if G_isIphone5() == false and G_isIphoneX() == false then
            sy=sy+55
        end
        for jjj=1,5 do
            local curIdx=(iii-1)*5+jjj
            sx=80+(jjj-1)*100
            local beiSpPic="acAliencard_bei.png"
            if jjj==5 then
                beiSpPic="acAliencard_bei2.png"
            end
            local beiSp = CCSprite:createWithSpriteFrameName(beiSpPic)
            beiSp:setAnchorPoint(ccp(0, 0))
            self.bgLayer:addChild(beiSp)
            beiSp:setPosition(ccp(sx,sy))
            self.beiSpTb[curIdx]=beiSp

            local zhengSp = CCSprite:createWithSpriteFrameName("acAliencard_zheng.png")
            zhengSp:setAnchorPoint(ccp(0, 0))
            self.bgLayer:addChild(zhengSp)
            zhengSp:setPosition(ccp(sx,sy))
            self.zhengSpTb[curIdx]=zhengSp
            zhengSp:setVisible(false)

            if jjj==5 then
                local lbStr="*"..tostring(vo.numPool[iii])
                local lb=GetBMLabel(lbStr,G_FontAlliance,20)
                lb:setAnchorPoint(ccp(0.5,0.5))
                lb:setScale(0.5)
                lb:setPosition(zhengSp:getContentSize().width*0.5,zhengSp:getContentSize().height*0.5)
                zhengSp:addChild(lb)
                self.zhengItemTb[curIdx]={lbStr=lbStr}
            else
                local itemData=allAwardTb[(iii-1)*4+jjj]
                local itemSp = G_getItemIcon(itemData,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
                itemSp:setAnchorPoint(ccp(0.5,0.5))
                itemSp:setTouchPriority(-(self.layerNum-1)*20-2)
                itemSp:setPosition(zhengSp:getContentSize().width*0.5,zhengSp:getContentSize().height*0.5)
                zhengSp:addChild(itemSp,3)
                self.zhengItemTb[curIdx]=itemData
            end
        end
    end

    local sh=260
    if G_isIphone5() == false and G_isIphoneX() == false then
        sh=210
    end
    local bkg1Sp = CCSprite:createWithSpriteFrameName("acAliencard_bkg.png")
    bkg1Sp:setAnchorPoint(ccp(0.5, 0.5))
    bkg1Sp:setPosition(ccp(G_VisibleSizeWidth*0.5,sh))
    bkg1Sp:setScale(1.2)
    bkg1Sp:setScaleX(1.5)
    self.bgLayer:addChild(bkg1Sp)

    self.awardPosTb={}
    for sss=1,5 do
        local chipSp = CCSprite:createWithSpriteFrameName("acAliencard_zheng.png")
        chipSp:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(chipSp,2)
        self.awardPosTb[sss]=ccp(120+(sss-1)*100,sh)
        chipSp:setPosition(self.awardPosTb[sss])
    end
end

function acAliencardTab1:shanguang(posx,posy,callFun)
    local lightSp = CCSprite:createWithSpriteFrameName("acAliencard_flash.png")
    lightSp:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(lightSp)
    lightSp:setPosition(ccp(posx,posy))
    lightSp:setOpacity(0)

    local function lightCallback()
        lightSp:removeFromParentAndCleanup(true)
        if callFun then
            callFun()
        end
    end

    local fade1 = CCFadeIn:create(0.5)
    local fade2 = CCFadeOut:create(0.5)
    local callFunc2 = CCCallFuncN:create(lightCallback)
    local acArr = CCArray:create()
    acArr:addObject(fade1)
    acArr:addObject(fade2)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    lightSp:runAction(seq)
    self.lightSp=lightSp
    self.callFun=callFun
end

function acAliencardTab1:endEff()
    self:updateUI()
    self.isPlaying=false
    self.touchDialogBg:setPosition(ccp(9999,0))
    FormatItem2(self.showReward,false,true)

    local vo=acAliencardVoApi:getAcVo()
    local function getData(idx)
        local data
        local dataIdx=vo.pos[idx]
        if idx==1 then
            data=self.zhengItemTb[dataIdx*5]
        else
            local idx2=dataIdx%4
            if idx2==0 then
                idx2=4
            end
            local idx3=math.floor((dataIdx-1)/4)+1
            local endIdx=(idx3-1)*5+idx2
            print("jjjjjj,,,,,....",idx3,idx2,endIdx)
            data=self.zhengItemTb[endIdx]
        end
        return data
    end
    for k2,v2 in pairs(vo.pos) do
        local data=getData(k2)
        if data.lbStr then
            local lbStr=data.lbStr
            local lb=GetBMLabel(lbStr,G_FontAlliance,20)
            lb:setAnchorPoint(ccp(0.5,0.5))
            lb:setScale(0.5)
            lb:setPosition(self.awardPosTb[k2] or ccp(9999,9999))
            self.bgLayer:addChild(lb,3)
            self.awardSpTb[k2]=lb
        else
            local icon_beer1,iconScale1=G_getItemIcon(data,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
            icon_beer1:setTouchPriority(-(self.layerNum-1)*20-2)
            icon_beer1:setAnchorPoint(ccp(0.5,0.5))
            icon_beer1:setPosition(self.awardPosTb[k2] or ccp(9999,9999))
            self.bgLayer:addChild(icon_beer1,3)
            self.awardSpTb[k2]=icon_beer1
        end
    end
end

function acAliencardTab1:playEff()
    self.isPlaying=true
    self.touchDialogBg:setPosition(ccp(0,0))
    for k3,v3 in pairs(self.zhengSpTb) do
        v3:setVisible(false)
    end

    for k22,v22 in pairs(self.awardSpTb) do
        v22:removeFromParentAndCleanup(true)
        v22=nil
    end
    self.awardSpTb={}

    local playIdx=1
    local vo=acAliencardVoApi:getAcVo()

    local function getSp(idx)
        local sp
        if playIdx==1 then
            sp=self.zhengSpTb[idx*5]
        else
            local idx2=idx%4
            if idx2==0 then
                idx2=4
            end
            local idx3=math.floor((idx-1)/4)+1
            local endIdx=(idx3-1)*5+idx2
            sp=self.zhengSpTb[endIdx]
        end
        return sp
    end

    local function fanFun()
        local idx=vo.pos[playIdx]
        if idx then
            local sp=getSp(idx)
            sp:setVisible(true)
            playIdx=playIdx+1

            local function callFun()
                fanFun()
            end
            if self.isPlaying==true then
                self:shanguang(sp:getPositionX(),sp:getPositionY(),callFun)
            else
                callFun()
            end
        else
            self:endEff()
        end
    end
    fanFun()
end

function acAliencardTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acAliencardVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLb1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLb2=getlocal("sh_active_Tankjianianhua_btnLab",{5})
        self.shenheLb=getlocal("sh_ac_aliencard_tip",{reward.name})

        local sy=150
        if G_isIphone5() == false and G_isIphoneX() == false then
            sy=135
        end
        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr={"\n",getlocal("sh_ac_aliencard_info3"),"\n",getlocal("sh_ac_aliencard_info2",{reward.name}),"\n",getlocal("sh_ac_aliencard_info1",{reward.name})}
    else
        self.btnLb1=getlocal("ac_heroelection_btn1")
        self.btnLb2=getlocal("ac_heroelection_btn2")

        if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" or G_curPlatName()=="0" then
            if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl"
             or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="fr"
              or G_getCurChoseLanguage()=="es" then
                self.btnLb1=getlocal("ac_alencard_de_lb",{1})
                self.btnLb2=getlocal("ac_alencard_de_lb",{5})
            end
        end
        self.shenheLb=""
        self.tabStr={"\n",getlocal("ac_aliencard_info3"),"\n",getlocal("ac_aliencard_info2"),"\n",getlocal("ac_aliencard_info1")}
    end
end

function acAliencardTab1:tick()
    local acVo = acAliencardVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.isToday~=acAliencardVoApi:isFree() then
                self.isToday=acAliencardVoApi:isFree()
                self:checkFreeBtn()
            end
        end
    end
end

function acAliencardTab1:checkFreeBtn()
    if self.oneCostBtn then
        if acAliencardVoApi:isFree()==true then
            tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            self.oneCostLb:setVisible(false)
            self.oneGemSp:setVisible(false)
            self.multiCostBtn:setEnabled(false)
        else
            tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF"):setString(self.btnLb1)
            self.oneGemSp:setVisible(true)
            self.oneCostLb:setVisible(true)
            self.multiCostBtn:setEnabled(true)
        end
    end
end

function acAliencardTab1:updateUI()
    self:checkFreeBtn()
end

function acAliencardTab1:daDian(type)
    -- 单抽奖的次数（ac_fiveone_1）
    -- 多倍抽奖的次数（ac_fiveone_2）

    local events={}
    if type==1 then
        events={ac_fiveone_1={type=1,value=1}}
    elseif type==2 then
        events={ac_fiveone_2={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acAliencardTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
