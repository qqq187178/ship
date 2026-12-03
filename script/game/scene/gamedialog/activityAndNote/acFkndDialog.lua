acFkndDialog=commonDialog:new()

function acFkndDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.cardInfoOld = {}

    G_ap("public/acFknd")
    G_ap("public/acXrzz/acXrzz")
    G_ap("public/acXzzz/acXzzzEff")
    return nc
end

function acFkndDialog:dispose()
    G_rp("public/acFknd")
    G_rp("public/acXrzz/acXrzz")
    G_rp("public/acXzzz/acXzzzEff")
end

function acFkndDialog:initTableView()
    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            acFkndVoApi:updateData(sData.data.fknd)
            acFkndVoApi:setReportTb(sData.data.report)
            self:initContent()
        end
    end
    socketHelper:fknd_get(callback)
end

function acFkndDialog:initContent()
    local touchBkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()print("touch123")end)
    touchBkgSp:setTouchPriority(-(self.layerNum-1)*20-33)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchBkgSp:setContentSize(rect)
    touchBkgSp:setOpacity(0)
    touchBkgSp:setAnchorPoint(ccp(0,0))
    touchBkgSp:setPosition(ccp(99999,0))
    self.touchBkgSp = touchBkgSp
    self.bgLayer:addChild(touchBkgSp,10)

    G_ap("public/acFknd")
    local vo = acFkndVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/acFkndBkg.jpg", ccp(0,G_SH-70), {anchorCcp=ccp(0,1), childNum=0})

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW*0.5, G_SH - 75), {anchorCcp=ccp(0.5,1), type=1, fsize=20})
    timeLb2:setColor(G_ColorWhite)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-100), 7, "acFknd_info",{touchNum=9, scale=1, paramTb=paramTb})

    local tipsLbBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-300), "acFknd_tipsLbBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addLb(tipsLbBkg, G_getC(tipsLbBkg), getlocal("acFknd_clkTips"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

    if vo.selectRdIdx==nil then
        acFkndVoApi:showSelectRewardSD(self.layerNum+1, function() self:showBlEff() end)
    elseif vo.isStart==false then
        acFkndVoApi:showSelectBLSD(self.layerNum+1, function() self:showBlEff() end)
    end

    local function jumpFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- G_closeAllCommonDialog()

         if tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit then
            if (playerVoApi:getPlayerLevel() < tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit) then
                G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit}))
                do return end
            end
        end
        G_closeAllCommonDialog()
        mainUiQuickBtn:showDailyHappy("tjlb")
    end
    if base.tjlb == 1 then -- 团结礼包开关
        local btn_tjlb = G_addBtn(self.bgLayer, self.layerNum, ccp(20,G_SH - 100), "", "ac_xrzz_iconTjlb.png", "ac_xrzz_iconTjlb.png", jumpFunc, {anchorCcp=ccp(0,1)})
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
        G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb)/2, 0), "acFknd_tjlbLbBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addWrapLb(btn_tjlb, ccp(G_getW(btn_tjlb)/2, 0), getlocal("activity_tjlb_title"), G_getLS(20, 18), 160,{anchorCcp = ccp(0.5, 0.5),childNum=3,lbType = "center"})
    end

    --显示奖励预览
    local function touchReward()
        local titleTb = {}
        local rdTb = {}
        for i=1,5 do
            table.insert(titleTb, getlocal("acFknd_rdTitle", {i}))
            table.insert(rdTb, FormatItem(vo.acCfg["p"..i], true, true))
        end
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, titleTb, rdTb, getlocal("ac_jjhd_award"),nil,nil,true)
    end

    local btnY = G_SH-910
    local awardBtn=GetButtonItem("common_btn_reward.png","common_btn_reward.png","common_btn_reward.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(0,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(10,btnY+88))
    self.bgLayer:addChild(awardMenu)

    local function callRequest()
         -- 添加抽奖记录
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                acFkndVoApi:setReportTb(sData.data.report)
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
                    local reward=FormatItem(v[2], true, true)
                    if reward==nil or reward[1]==nil then
                        reward = FormatItem(vo.acCfg.randMult)
                    end
                    if reward[1].key=="p2" and reward[1].type=="fknd" then
                        reward[1].pic = "acFknd_bl"..v[4]..".png"
                        reward[1].num=1
                    else
                        reward[1].isBig=v[3]
                        reward[1].bl=v[4] or 1
                    end
                    local color = {G_ColorWhite}
                    local titleS = getlocal("acFknd_logTitle",{v[5], vo.acCfg.gem[v[5]]})

                    table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10,nil,nil,function(item, icon, iconBg)
                    local scale = iconBg and iconBg:getScale() or 1
                    if item.isBig then
                        G_addSp(icon, ccp(0, G_getH(icon)), "acFknd_log_big.png", {anchorCcp=ccp(0,1), childNum=6, scale=scale})
                    end
                    if item.bl and item.bl>1 then
                        G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "acFknd_log_bl"..item.bl..".png", {anchorCcp=ccp(1,1), childNum=6, scale=scale})
                    end
                end)
            end
        end
        socketHelper:fknd_getlog(callback)
    end

    local heroInfoItem = GetButtonItem("ac_common_img2.png","ac_common_img2.png","ac_common_img2.png",callRequest,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(10,btnY))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    --显示当前奖励预览
    local function touchReward()
        if vo.isStart==false then
            return
        end
        local vo = acFkndVoApi:getAcVo()
        local rd1 = FormatItem(vo.acCfg.randMult)[1]
        rd1.pic = "acFknd_bl"..vo.selectBlIdx..".png"
        local rd2 = FormatItem(vo.acCfg.choose[vo.selectRdIdx])[1]
        local rdTb = FormatItem(vo.acCfg["p"..vo.selectRdIdx], true, true)
        table.insert(rdTb, rd2)
        table.insert(rdTb, rd1)

        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), "",rdTb,getlocal("acFknd_rdTitle2"), 4, {okBtnStr=getlocal("confirm"), showProNum=true, okFunc=function()end, noFormat=true})
    end

    local awardBtn=GetButtonItem("acFknd_find.png","acFknd_find.png","acFknd_find.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(1,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(580,G_SH-890))
    self.bgLayer:addChild(awardMenu)

    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acFkndVoApi:getJumpFlag()
        local setValue
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            setValue = 1
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        else
            setValue = 0
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        end
        acFkndVoApi:setJumpFlag(setValue)
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-930), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, touchNum=2, layerNum=self.layerNum, callFun=jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(18, 18), {anchorCcp=ccp(0,0.5), childNum=3})

    local temp = acFkndVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end

    self:refreshContent()
end

function acFkndDialog:refreshContent()
    if self.contentPanel and tolua.cast(self.contentPanel, "CCNode") then
        self.contentPanel:removeAllChildrenWithCleanup(true)
        self.contentPanel = nil
    end
    self.contentPanel = CCNode:create()
    self.bgLayer:addChild(self.contentPanel)

    local vo = acFkndVoApi:getAcVo()
    -- gem
    local sy = G_SH-160
    local gemBkg = G_addSp(self.contentPanel, ccp(G_SW*0.5, sy), "acFknd_goldBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local hasGemLb = G_addLb(self.contentPanel, ccp(G_SW*0.5-10, sy), getlocal("youhua_useHase", {playerVoApi:getGems()}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    local gemIcon=G_addSp(self.contentPanel, ccp(G_getPx(hasGemLb)+G_getW(hasGemLb)*0.5+5, sy), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=2})

    -- pro
    sy = sy - 60
    local proBkg = G_addSp(self.contentPanel, ccp(G_SW*0.5, sy), "acFknd_proBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local phy = G_getH(proBkg)*0.5
    local numBkg = G_addSp(proBkg, ccp(0, phy), "acFknd_numbkg.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
    local nx = G_getW(numBkg)*0.5
    self.cjNumLb = G_addLb(numBkg, ccp(nx, G_getH(numBkg)*0.5), vo.v, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    G_addWrapLb(numBkg, ccp(nx, 0), getlocal("acFknd_cjNum"), 18, 100,{anchorCcp = ccp(0.5, 1),childNum=3,lbType = "center", fColor=ccc3(190,255,255)})

    local function clkBoxFun(a,b,tag)
        local isDraw = false
        for k,v in pairs(vo.tr) do
            if tonumber(v)==tag then
                isDraw=true
            end
        end

        local needNum = vo.acCfg.progressReward[tag].value
        if vo.v>=needNum and isDraw==false then
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fknd then
                    acFkndVoApi:updateData(sData.data.fknd)
                    FormatItem2(sData.data.fknd.r, true, true)
                    acFkndVoApi:setReportTb(sData.data.report)
                    self:update()
                end
            end
            socketHelper:fknd_reward(tag, requestCallBack)
        else
            local rd = vo.acCfg.progressReward[tag].r
            G_showReward5(self.layerNum+1, CCSizeMake(540, 320), "",rd,getlocal("ac_yrj_lb_poolTitle"), 4, {okBtnStr=getlocal("confirm"), showProNum=true, okFunc=function()end})
        end
    end
    self.proSp = G_addSp(proBkg, ccp(2,2), "acFknd_pro.png", {anchorCcp=ccp(0,0), childNum=1})
    local proLen = #vo.acCfg.progressReward
    local isScale = false
    local lastNum = 0
    local oneW = G_getW(self.proSp)/proLen
    for i=1,proLen do
        local px = oneW*i
        local py = 6
        local isDraw = false
        for k,v in pairs(vo.tr) do
            if tonumber(v)==i then
                isDraw=true
            end
        end
        local needNum = vo.acCfg.progressReward[i].value
        if vo.v>=needNum and isDraw==false then
            local guangSp = G_addSp(proBkg, ccp(px+10, py-10), "AperturePhoto.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.6})
            local rotateBy = CCRotateBy:create(4,360)
            local reverseBy = rotateBy:reverse()
            guangSp:runAction(CCRepeatForever:create(reverseBy))
        end
        local lastW = oneW*(i-1)
        if vo.v<needNum and isScale==false then
            isScale = true
            local curW = (vo.v-lastNum)/(needNum - lastNum)*oneW
            local scaleX = (lastW+curW)/G_getW(self.proSp)
            self.proSp:setScaleX(math.min(scaleX, 1))
        else
            lastNum = needNum
        end
        local boxSp = G_addSp(proBkg, ccp(px, py), isDraw and "acFknd_box_open.png" or "acFknd_box_noOpen.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=5, callFun=clkBoxFun, tag=i})
        local boxLbBkg = G_addSp(boxSp, ccp(G_getW(boxSp), 0), "acFknd_group.png", {anchorCcp=ccp(1,0), childNum=1})
        G_addLb(boxLbBkg, ccp(G_getW(boxLbBkg)-5, G_getH(boxLbBkg)*0.5), needNum, 20, {anchorCcp=ccp(1, 0.5)})
    end

    sy = sy - 150
    local curCostBkg = G_addSp(self.contentPanel, ccp(G_SW*0.5-10, sy), "acFknd_blBkg2.png", {anchorCcp=ccp(1,0), childNum=1})
    local curCostLb=G_addLb(curCostBkg, ccp(G_getW(curCostBkg)*0.5-20, G_getH(curCostBkg)*0.5), getlocal("acFknd_curCost", {vo.acCfg.gem[vo.c+1] or 0}), 20, {anchorCcp=ccp(0.5, 0.5)})
    G_addSp(curCostLb, ccp(G_getW(curCostLb)+2, G_getH(curCostLb)*0.5), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=2})

    local curBLBkg = G_addSp(self.contentPanel, ccp(G_SW*0.5+10, sy), "acFknd_blBkg2.png", {anchorCcp=ccp(0,0), childNum=1})
    G_addLb(curBLBkg, G_getC(curBLBkg), getlocal("acFknd_curBL", {acFkndVoApi:getNextBl()}), 20, {anchorCcp=ccp(0.5, 0.5)})
    self.curBlPos = ccp(G_SW*0.5+10+G_getW(curBLBkg)*0.5, sy)

    local function resetFun()
        acFkndVoApi:showSelectRewardSD(self.layerNum+1, function()
            -- for k,v in pairs(self.eggSpTb) do
            --     self:resetFun(k, v.rd, k==#self.eggSpTb and function() self:update() end)
            -- end
            self:showBlEff()
        end)
    end
    local function selectFun()
        if vo.selectRdIdx==nil then
            acFkndVoApi:showSelectRewardSD(self.layerNum+1, function() self:showBlEff() end)
        elseif vo.isStart==false then
            acFkndVoApi:showSelectBLSD(self.layerNum+1, function() self:showBlEff() end)
        end
    end
    local btnX = G_SW*0.5
    local btnY = G_SH-836
    if vo.isStart==true then
        local resetBtn,menu,btnLb = G_addBtn(self.contentPanel, self.layerNum, ccp(btnX, btnY), getlocal("acFknd_btn1"), "acFknd_btn_yellow.png", "acFknd_btn_yellow.png", resetFun, {anchorCcp=ccp(0.5,1)})
        btnLb:setColor(ccc3(118,61,19))
        btnLb:setPositionY(G_getPy(btnLb)+6)
        G_addSp(self.contentPanel, ccp(btnX, btnY+15), "acFknd_goldBkg2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        if acFkndVoApi:isGetBig()==true then
            G_addLb(self.contentPanel, ccp(btnX, btnY+15), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
        else
            G_addSp(self.contentPanel, ccp(btnX-20, btnY+15), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
            G_addLb(self.contentPanel, ccp(btnX+10 , btnY+15), acFkndVoApi:getResetRdCost(), 20, {anchorCcp=ccp(0.5, 0.5)})
        end
    elseif vo.isStart==false then
        local resetBtn,menu,btnLb = G_addBtn(self.contentPanel, self.layerNum, ccp(btnX, btnY), getlocal("acFknd_btn2"), "acFknd_btn_green.png", "acFknd_btn_green.png", selectFun, {anchorCcp=ccp(0.5,1)})
        btnLb:setPositionY(G_getPy(btnLb)+6)
    end

    local function clkFun(a,b,tag)
        local vo = acFkndVoApi:getAcVo()
        if vo.isStart==false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acFknd_clkNoSelect"), 30)
            return
        end
        
        print(a,b,tag)
        local rd = acFkndVoApi:getReportByIdx(tag)
        if rd then
            return
        end
        local costGem = vo.acCfg.gem[vo.c+1] or 0

        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fknd then
                acFkndVoApi:updateData(sData.data.fknd)
                FormatItem2(sData.data.fknd.reward, true, true)
                acFkndVoApi:setReportTb(sData.data.report)
                playerVoApi:setGems(playerVoApi:getGems()-costGem)
                G_dadian2("ac_fknd_cj", 1)
                local rd = FormatItem(sData.data.fknd.reward)[1]
                
                local temp = acFkndVoApi:getJumpFlag()
                if temp == nil or temp == "" or tonumber(temp) == 0 then
                    self:showOpenEff(tag, rd, function() 
                        self:update()
                        if rd.key=="p2" and rd.type=="fknd" then
                            G_addOneEff(self.bgLayer, ccp(self.curBlPos.x+20, self.curBlPos.y+20), 10, "acFknd_eff_open", {delay = 0.1, childNum=20, startIdx = 1,isOne = true, isblend=false, scale=0.6})
                        end
                    end)
                else
                    if rd.key=="p2" and rd.type=="fknd" then
                        G_addOneEff(self.bgLayer, ccp(self.curBlPos.x+20, self.curBlPos.y+20), 10, "acFknd_eff_open", {delay = 0.1, childNum=20, startIdx = 1,isOne = true, isblend=false, scale=0.6})
                    end
                    self:update()
                end
            end
        end
        
        local function buyFun()
            socketHelper:fknd_lottery(tag, requestCallBack)
        end
        if costGem>0 then
            G_checkGem(costGem,getlocal("acFknd_cjTips",{costGem}),self.layerNum+1,buyFun,nil,nil,"acFknd_clkEgg"..G_getWeeTs(base.serverTime))
        else
            buyFun()
        end
            
    end
    self.eggSpTb = {}
    local posTb = {ccp(438, 396), ccp(319, 396), ccp(199, 396), ccp(476, 537), ccp(370, 537), ccp(265, 537), ccp(158, 537), ccp(438, 678), ccp(319, 678), ccp(200, 678)}
    for i=1,10 do
        local px = posTb[i].x
        local py = posTb[i].y+(G_SH-1136)
        local qSp = G_addSp(self.contentPanel, ccp(px, py), "acFknd_egg_all.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.64})
        qSp:setOpacity(0)
        local mx,my = G_getW(qSp)*0.5, G_getH(qSp)*0.5
        local diSp = G_addSp(qSp, ccp(mx,my), "acFknd_eff_down0.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local gaiSp = G_addSp(qSp, ccp(mx,my), "acFknd_eff_down12.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        local yuanSp = G_addSp(qSp, ccp(mx,my), "acFknd_eff_up11.png", {anchorCcp=ccp(0.5,0.5), childNum=4, layerNum=self.layerNum, touchNum=3, callFun=clkFun, tag=i})

        local rd = acFkndVoApi:getReportByIdx(i)
        local icon,scale,numLabel,iconBg
        if rd then
            local isShowNum,isHideInfoPanelNum,isHideHasNum=true,nil,nil
            if rd.key=="p2" and rd.type=="fknd" then
                isShowNum=false
                isHideInfoPanelNum=true
                isHideHasNum=true
            end
            icon,scale,numLabel,iconBg = G_addItem(qSp, self.layerNum, ccp(mx,my+20), 136, rd, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=isShowNum, isHideInfoPanelNum=isHideInfoPanelNum, isHideHasNum=isHideHasNum})
            yuanSp:setOpacity(0)
            if iconBg then
                iconBg:setOpacity(0)
            end
            local scale = iconBg and iconBg:getScale() or 1
            if rd.isBig then
                G_addSp(icon, ccp(0, G_getH(icon)), "acFknd_log_big.png", {anchorCcp=ccp(0,1), childNum=6, scale=scale})
            end
            if rd.bl and rd.bl>1 then
                G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "acFknd_log_bl"..rd.bl..".png", {anchorCcp=ccp(1,1), childNum=6, scale=scale})
            end
        end
        table.insert(self.eggSpTb, {qSp=qSp, rd=rd, spTb={diSp, gaiSp, yuanSp, icon}})
    end
end

function acFkndDialog:update()
    self:refreshContent()
end

function acFkndDialog:showBlEff()
    local temp = acFkndVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
    else
        self:update()
        return
    end

    self.touchBkgSp:setPosition(ccp(0,0))

    local vo = acFkndVoApi:getAcVo()
    local rd1 = FormatItem(vo.acCfg.randMult)[1]
    rd1.pic = "acFknd_bl"..vo.selectBlIdx..".png"
    local rd2 = FormatItem(vo.acCfg.choose[vo.selectRdIdx])[1]
    local rdTb = FormatItem(vo.acCfg["p"..vo.selectRdIdx], true, true)
    table.insert(rdTb, rd2)
    table.insert(rdTb, rd1)

    local function overFun()
        self.touchBkgSp:setPosition(ccp(9999,0))
        self:update()
    end
    for i=1,10 do
        self:resetFun(i, i==10 and overFun)
    end
end

function acFkndDialog:showOpenEff(idx, rd, overFun, isAll)
    local temp = acFkndVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
    else
        self:update()
        return
    end
    local vo = acFkndVoApi:getAcVo()
    self.touchBkgSp:setPosition(ccp(0,0))
    local qSp = self.eggSpTb[idx].qSp
    local mx,my = G_getW(qSp)*0.5, G_getH(qSp)*0.5

    -- qSp:removeAllChildrenWithCleanup(true)
    
    E_dealyFun(self.bgLayer, 0.01, function()
        for k,v in pairs(self.eggSpTb[idx].spTb) do
            v:setVisible(false)
        end
    end)
    local playTb={6,7,8,9,10,11,12}
    G_addOneEff(qSp, ccp(mx,my), 6, "acFknd_eff_down", {delay = 0.1, childNum=10, startIdx = 1,isOne = true, isblend=false, playTb=playTb})
    local playTb={6,7,8,9,10,11,12}
    G_addOneEff(qSp, ccp(mx,my), 6, "acFknd_eff_up", {delay = 0.1, childNum=12, startIdx = 1,isOne = true, isblend=false, playTb=playTb})
    if isAll==true and idx==10 or isAll==nil then
        G_addOneEff(qSp, ccp(mx,my), 10, "acFknd_eff_open", {delay = 0.1, childNum=20, startIdx = 1,isOne = true, isblend=false})
    end
    E_dealyFun(self.bgLayer, 0.6, function()
        local diSp = G_addSp(qSp, ccp(mx,my), "acFknd_eff_down0.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        local icon,scale,numLabel,iconBg = G_addItem(qSp, self.layerNum, ccp(mx,my+20), 136, rd, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
        if iconBg then
            iconBg:setOpacity(0)
        end
        local scale = iconBg and iconBg:getScale() or 1
        if rd.isBig then
            G_addSp(icon, ccp(0, G_getH(icon)), "acFknd_log_big.png", {anchorCcp=ccp(0,1), childNum=6, scale=scale})
        end
        if rd.bl and rd.bl>1 then
            G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "acFknd_log_bl"..rd.bl..".png", {anchorCcp=ccp(1,1), childNum=6, scale=scale})
        end
        local diSp2 = G_addSp(qSp, ccp(mx,my), "acFknd_eff_down12.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
        local gaiSp = G_addSp(qSp, ccp(mx,my), "acFknd_eff_up11.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
        E_moveTo(gaiSp, ccp(mx,my+15), 0.2)
        E_fadeOut(gaiSp, 0.2)
        E_dealyFun(self.bgLayer, 0.8, function()
            if isAll then
                self:resetFun(idx, rd, overFun)
            else
                self.touchBkgSp:setPosition(ccp(9999,0))
                if overFun then
                    overFun()
                end
            end
        end)
    end)
end

function acFkndDialog:resetFun(idx, overFun)
    local vo = acFkndVoApi:getAcVo()
    self.touchBkgSp:setPosition(ccp(0,0))
    local qSp = self.eggSpTb[idx].qSp
    local rd = self.eggSpTb[idx].rd
    local spTb = self.eggSpTb[idx].spTb
    local mx,my = G_getW(qSp)*0.5, G_getH(qSp)*0.5
    local sx,sy = G_getPx(qSp), G_getPy(qSp)
    local diSp1 = spTb[2]
    local diSp2 = spTb[3]

    if rd then
        diSp2:setPositionY(my+15)
        E_moveTo(diSp2, ccp(mx,my), 0.2)
        E_fadeIn(diSp2, 0.2)
    else
        -- local diSp1 = G_addSp(qSp, ccp(mx,my), "acFknd_eff_down12.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        -- local diSp2 = G_addSp(qSp, ccp(mx,my), "acFknd_eff_up11.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    end
    E_dealyFun(qSp, 0.2, function()
        -- qSp:removeAllChildrenWithCleanup(true)
        -- local diSp1 = G_addSp(qSp, ccp(mx,my), "acFknd_eff_down12.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        -- local diSp2 = G_addSp(qSp, ccp(mx,my), "acFknd_eff_up11.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        spTb[1]:removeFromParentAndCleanup(true)
        if spTb[4] then
            spTb[4]:removeFromParentAndCleanup(true)
        end
        local playTb={1,2,3,4,5,6,7,8,9,10,10,9,8,7,6,5,4,3,2,1}
        G_addOneEff(qSp, ccp(mx,my), 20, "acFknd_eff_reset", {delay = 0.1, childNum=12, startIdx = 1,isOne = true, isblend=false,playTb=playTb})
        E_dealyFun(qSp, 0.5, function()
            E_moveTo(qSp, ccp(sx,sy+15), 0.2)
            E_fadeOut(diSp1, 0.2)
            E_fadeOut(diSp2, 0.2)
        end)
        E_dealyFun(qSp, 1.5, function()
            E_moveTo(qSp, ccp(sx,sy), 0.2)
            E_fadeIn(diSp1, 0.2)
            E_fadeIn(diSp2, 0.2)
            self.touchBkgSp:setPosition(ccp(9999,0))
            if overFun then
                overFun()
            end
        end)
    end)
end