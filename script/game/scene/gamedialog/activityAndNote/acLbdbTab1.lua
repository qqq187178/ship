-- 下水试航 页签一：任务
acLbdbTab1=commonDialog:new()

function acLbdbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acLbdbTab1:dispose()
    G_rj("public/ac_lbdb_bkg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acLbdbTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.cellPosTb = {
        {ccp(316,724), ccp(230,724), ccp(401,724), ccp(486,724), ccp(145,724)},
        {ccp(513,651), ccp(416,651), ccp(320,651), ccp(223,651), ccp(126,651)},
        {ccp(533,569), ccp(426,569), ccp(320,569), ccp(213,569), ccp(106,569)},
        {ccp(554,478), ccp(437,478), ccp(320,478), ccp(203,478), ccp(86,478)},
        {ccp(573,375), ccp(446,375), ccp(320,375), ccp(193,375), ccp(66,375)},
    }
    self.scaleTb = {0.65, 0.75, 0.8, 0.9, 1}
    self.scaleTbEff = {0.75, 0.85, 0.9, 0.95, 1}
    
    self:initTableView()
    return self.bgLayer
end

function acLbdbTab1:initTableView()
    local vo = acLbdbVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/ac_lbdb_bkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt-86400, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb2:setColor(G_ColorWhite)

    local paramTb = {{},{},{},{},{},{vo.acCfg.rankLimit}}
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 6, "ac_lbdb_info",{touchNum=9, scale=1, paramTb=paramTb})

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function() print("mask") end);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-8)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect1)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,8);
    self.touchDialogBg=touchDialogBg

    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        if base.serverTime>vo.acEt-86400 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_equipSearch_time_end"),28)
            do return end
        end
        if acLbdbVoApi:getAcVo().cid==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_lbdb_tab1_select_tips"),28)
            do return end
        end

        local cost=0
        local num=1
        if tag==1 then
            cost = vo.acCfg.gem
            num = 1
        elseif tag==2 then
            cost = vo.acCfg.tGem
            num=vo.acCfg.drawNum
        end
        if cost>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,nil)
            return
        end

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.lbdb then
                    self.touchDialogBg:setPositionX(0)

                    
                    local diffGems = playerVoApi:getGems()-cost
                    playerVoApi:setValue("gems",diffGems)
                    local rewardTb = sData.data.lbdb.reward
                    local posTb = sData.data.lbdb.posTb
                    local rdTb = sData.data.lbdb.reward and sData.data.lbdb.reward[1] or {}
                    local function overDataFun()
                        acLbdbVoApi:updateData(sData.data.lbdb)
                        self:updateUI()
                        self.touchDialogBg:setPositionX(99999)
                    end
                    local function overFun()
                        local rd = FormatItem2(sData.data.lbdb.lvReward, true, true)
                        if SizeOfTable(rd)>0 then
                            self:updataTaskPanel(true)
                            E_dealyFun(self.bgLayer, 0.2, function()
                                self:playNextEff(overDataFun)
                            end)
                        else
                            overDataFun()
                        end
                    end
                    if num>1 then
                        self:playNextEff(function()
                            local allRdTb = {}
                            for k,v in pairs(sData.data.lbdb.reward) do
                                for k2,v2 in pairs(v) do
                                    local tbb = FormatItem(v2)
                                    for k3,v3 in pairs(tbb) do
                                        table.insert(allRdTb, v3)
                                    end
                                end
                            end

                            for m,n in pairs(allRdTb) do
                                G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                            end
                            G_showRewardTip(allRdTb,true,nil,nil,nil,self.bgLayer)

                            overDataFun()
                        end)
                    else
                        self:playOneEff(posTb[1][1], function()
                            if rdTb[1] then
                                FormatItem2(rdTb[1], true, true)
                            end
                            if posTb[1][2] then
                                self:playOneEff(posTb[1][2], function()
                                    if rdTb[2] then
                                        FormatItem2(rdTb[2], true, true)
                                    end
                                    overFun()
                                end)
                            else
                                overFun()
                            end
                        end)
                    end
                end
            end
        end

        socketHelper:lbdb_lottery(num,getRawardCallback)
    end

    local btnY = G_SH-950
    local btnItem1=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",btnClick,1,getlocal("ac_lbdb_btn_lb",{1}),18)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-100,btnY))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(1,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2-15,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1 = goldIcon1

    local costLb1 = GetTTFLabel(vo.acCfg.gem, 22)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2-10,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",btnClick,2,getlocal("ac_lbdb_btn_lb",{vo.acCfg.drawNum}),20)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+100,btnY))
    self.bgLayer:addChild(btn2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(1,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2-15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(vo.acCfg.tGem, 22)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2-10,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
    self.costLb2=costLb2

    local freeItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",btnClick,3,getlocal("activity_equipSearch_free_btn"),20)
    freeItem:setAnchorPoint(ccp(0.5,0))
    self.freeItem=freeItem
    local freeBtn=CCMenu:createWithItem(freeItem);
    freeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    freeBtn:setPosition(ccp(G_VisibleSizeWidth/2-100,btnY))
    self.bgLayer:addChild(freeBtn)

    --显示奖励预览
    local function touchReward()
        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), getlocal("ac_lbdb_buy_lb"),vo.acCfg.bp,getlocal("ac_jjhd_award"), 4, {okBtnStr=getlocal("confirm"), showProNum=true, okFunc=function()end})
    end

    local awardBtn=GetButtonItem("common_btn_reward.png","common_btn_reward.png","common_btn_reward.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(0,1))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(10,G_SH-180))
    self.bgLayer:addChild(awardMenu)

    local function callRequest()
         -- 添加抽奖记录
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local function showNoRecord()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                end
                local log = sData.data.report
                if log==nil or log[1]==nil then
                    showNoRecord()
                    do return end
                end

                local record={}
                for k,v in pairs(log) do
                    -- local ad = v[2]
                 --    reward=FormatItem(ad)
                    local reward={}
                    local color = {G_ColorWhite}
                    local titleS = getlocal("ac_lbdb_btn_lb",{1})..getlocal("ac_lbdb_log_lb",{v[4]})
                    if v[2]>1 then
                        titleS = getlocal("ac_lbdb_btn_lb",{vo.acCfg.drawNum})..getlocal("ac_lbdb_log_lb",{v[4]})
                    end
                    for m,n in pairs(v[3]) do
                        table.insert(reward,FormatItem(n)[1])
                    end
                    table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
                end
                -- local function sortFunc(a,b)
                --     if a and b and a.time and b.time then
                --         return tonumber(a.time)>tonumber(b.time)
                --     end
                -- end
                -- table.sort(record,sortFunc)
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
            end
        end
        socketHelper:lbdb_log(callback)
    end

    local heroInfoItem = GetButtonItem("ac_common_img2.png","ac_common_img2.png","ac_common_img2.png",callRequest,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(10,btnY+10))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    G_addWrapLb(self.bgLayer, ccp(70, G_SH-260+20), getlocal("ac_lbdb_tab1_desc"), G_getLS(20,18), 500, {anchorCcp=ccp(0, 0.5),lbType="center"})

    self:updataTaskPanel()
    self:updataCellPanel()
end

function acLbdbTab1:updataTaskPanel(isNext)
    if self.taskPanel then
        self.taskPanel:removeFromParentAndCleanup(true)
        self.taskPanel = nil
    end
    local taskW = 300
    self.taskPanel=G_addScale9Sp(self.bgLayer, ccp(100,G_SH-258), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(taskW,80), {anchorCcp=ccp(0,1), chilNum=2, opacity=0} )
    local vo = acLbdbVoApi:getAcVo()
    local taskProTb = acLbdbVoApi:getTaskColorNumTb()
    local taskCfg = vo.task
    local len = 5
    local iw = 50
    local sx = (taskW-len*iw)*0.5
    for k,v in pairs(taskCfg.color) do
        local needNum = taskCfg.num[k]
        for i=1,needNum do
            sx = sx + iw
            local iconSp = G_addSp(self.taskPanel, ccp(sx, G_getH(self.taskPanel)*0.5+5), "ac_lbdb_t"..v..".png", {anchorCcp=ccp(1,0.5)})
            if isNext==nil and i>taskProTb[v] then
                G_addSp(iconSp, G_getC(iconSp), "ac_lbdb_imask.png", {anchorCcp=ccp(0.5,0.5), scale=0.33})
                local hasBig = false
                for k2,v2 in pairs(vo.bpool) do
                    if v2==6 then
                        hasBig=true
                    end
                end
                if hasBig==false then
                    G_addOneEff(iconSp, G_getC(iconSp), 10, "ac_lbdb_eff_icon", {anchorCcp=ccp(0.5,0.5), delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end
            end
        end
    end

    local taskRdCfgTb = vo.acCfg.levelGroupList
    local taskRd = {}
    for k,v in pairs(taskRdCfgTb) do
        if vo.level>=v.level[1] and vo.level<=v.level[2] then
            taskRd = FormatItem(v.r)[1]
        end
    end
    if taskRd then
        G_addItem(self.taskPanel, self.layerNum, ccp(taskW+50, G_getH(self.taskPanel)*0.5), 60, taskRd, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
    end
end

function acLbdbTab1:updataCellPanel()
    local vo = acLbdbVoApi:getAcVo()

    if self.cellPanel then
        self.cellPanel:removeFromParentAndCleanup(true)
        self.cellPanel = nil
    end
    self.cellPanel=G_addScale9Sp(self.bgLayer, ccp(0,G_SH), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,1), childNum=2, opacity=0} )

    local addH = G_SH-1136
    local posTb = self.cellPosTb
    local scaleTb = self.scaleTb
    for i=1,5 do
        for j=1,5 do
            local cellIdx = (i-1)*5+j
            local colorIdx = vo.bpool[cellIdx]
            local pos = ccp(posTb[i][j].x, posTb[i][j].y+addH)    
            local iconBkg
            local cIdx = 0
            if colorIdx==-1 then
                cIdx = vo.rLog["i"..cellIdx] and vo.rLog["i"..cellIdx][1] or 0
                iconBkg = G_addSp(self.cellPanel, pos, "ac_lbdb_i"..cIdx..".png", {anchorCcp=ccp(0.5,0.5), scale=scaleTb[i]})
                if colorIdx==6 or cIdx==6 then
                else
                    G_addSp(iconBkg, G_getC(iconBkg), "ac_lbdb_imask.png", {anchorCcp=ccp(0.5,0.5)})
                end
            else
                iconBkg = G_addSp(self.cellPanel, pos, "ac_lbdb_i"..colorIdx..".png", {anchorCcp=ccp(0.5,0.5), scale=scaleTb[i]})
            end
            -- 当前格子是大奖
            if colorIdx==6 or cIdx==6 then
                if vo.cid then
                    local rd = FormatItem(vo.acCfg.bReward[vo.cid], true, true)[1]
                    G_addItem(iconBkg, self.layerNum, ccp(G_getW(iconBkg)*0.5, 50), 60, rd, {anchorCcp=ccp(0.5, 0), touchNum=5, isShowNum=true, childNum=5})
                end
                -- 没中过
                if vo.rLog["i"..cellIdx]==nil then
                    G_addSp(iconBkg, ccp(G_getW(iconBkg), 0), "ac_lbdb_turn.png", {anchorCcp=ccp(1, 0), layerNum=self.layerNum, touchNum=3, callFun=function()
                        local td = acLbdbSelectSD:new()
                        td:init(self.layerNum, CCSizeMake(536, 585), colorIdx, function() self:updateUI() end)
                    end})
                else
                    G_addOneEff(iconBkg, G_getC(iconBkg), 10, "ac_lbdb_eff_glowc", {anchorCcp=ccp(0.5,0.5), delay = 0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end
            end
        end
    end
end

function acLbdbTab1:checkCost()
    local vo=acLbdbVoApi:getAcVo()
    local goldNum1=vo.acCfg.gem
    local goldNum2=vo.acCfg.tGem
    local haveCost = playerVoApi:getGems()
    if self.goldIcon1 then
        self.goldIcon1:setVisible(true)
        self.costLb1:setVisible(true)
    end
    if vo.f==nil or vo.f==0 then
        if self.goldIcon1 then
            self.goldIcon1:setVisible(false)
            self.costLb1:setVisible(false)
        end
        if self.freeItem then
            self.freeItem:setVisible(true)
            self.freeItem:setEnabled(true)
        end
        if self.btnItem1 then
            self.btnItem1:setEnabled(false)
            self.btnItem1:setVisible(false)
        end
        if self.btnItem2 then
            self.btnItem2:setEnabled(false)
        end
    else
        if self.freeItem then
            self.freeItem:setEnabled(false)
            self.freeItem:setVisible(false)
        end
        
        if self.btnItem1 then
            self.btnItem1:setEnabled(true)
            self.btnItem1:setVisible(true)
        end
        if self.btnItem2 then
            self.btnItem2:setEnabled(true)
        end

        if self.costLb1 then
            if goldNum1>haveCost then
                self.costLb1:setColor(G_ColorRed)
            else
                self.costLb1:setColor(G_ColorWhite)
            end
        end
        
    end

    if self.costLb2 then
        if goldNum2<=haveCost then
            self.costLb2:setColor(G_ColorWhite)
        else
            self.costLb2:setColor(G_ColorRed)
        end
    end
    
end

function acLbdbTab1:playNextEff(callFun)
    local sy = G_SH-870+261
    G_addOneEff(self.bgLayer, ccp(G_SW*0.5, sy), 10, "ac_lbdb_eff_refresh", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=12, scale=2, isOne=true, isblend=false, callBack=callFun})
end

function acLbdbTab1:playOneEff(cellIdx, callFun)
    local vo = acLbdbVoApi:getAcVo()
    local ii = math.ceil(cellIdx/5)
    local jj = (cellIdx-1)%5+1
    local addH = G_SH-1136
    local pos = ccp(self.cellPosTb[ii][jj].x, self.cellPosTb[ii][jj].y+addH)
    local scale = self.scaleTbEff[ii]
    E_dealyFun(self.bgLayer, 0.3, function()
        if vo.bpool and vo.bpool[cellIdx] and vo.bpool[cellIdx]==6 then
            G_addOneEff(self.bgLayer, pos, 10, "ac_lbdb_eff_glowb", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=14, scale=scale, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            G_addOneEff(self.bgLayer, pos, 10, "ac_lbdb_eff_glowc", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=12, scale=scale, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        else
            G_addOneEff(self.bgLayer, pos, 10, "ac_lbdb_eff_glowa", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=14, scale=scale, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            G_addOneEff(self.bgLayer, pos, 10, "ac_lbdb_eff_glowd", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=13, scale=scale, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    end)
    local playTb = {1,2,3,4,5,5,5,5,5,5}
    G_addOneEff(self.bgLayer, ccp(pos.x+50*scale, pos.y), 10, "ac_lbdb_eff_cz", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=15, scale=scale, playTb=playTb, callBack=callFun, isOne=true, isblend=false})
end

function acLbdbTab1:updateUI()
    local acVo = acLbdbVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            self:checkCost()
            self:updataTaskPanel()
            self:updataCellPanel()
        end
    end
end





