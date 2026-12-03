acElslpdDialog = commonDialog:new()

function acElslpdDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    G_ap("public/acElslpd/acElslpd")
    return nc
end

function acElslpdDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.elslpd then
            acElslpdVoApi:updateData(sData.data.elslpd)
            self:initTitle()
        end
    end
    socketHelper:elslpd_refresh(realSwitchSubTab)
end

function acElslpdDialog:initTitle()
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acElslpd/ac_elslpd_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    self.lastPosx = 0

    -- 顶上的banner下边
    G_addSp_noPlist(self.bgLayer, "public/acElslpd/ac_elslpd_downbg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - bkgH - 80), {anchorCcp=ccp(0.5,1), childNum=1})

    local vo = acElslpdVoApi:getAcVo()
    local cfg = acElslpdVoApi:getCfg()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),getlocal("activity_timeLabel")..":"..timeStr,20,{anchorCcp=ccp(0.5,1),childNum=3})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-100), 4, "ac_elslpd_info",{anchorCcp=ccp(0.5,0.5),childNum=3})

    local select = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acElslpdChooseDialog"
        local sd = acElslpdChooseDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,700),self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(bkg,self.layerNum,ccp(50,75),"","ac_elslpd_choose.png","ac_elslpd_choose.png",select,{anchorCcp=ccp(0.5,0.5)})

    local function handsel() -- 背景宝箱点击事件
        self.boxProgressBg:setVisible(not self.boxProgressBg:isVisible())
    end

    self.boxEnter = LuaCCScale9Sprite:createWithSpriteFrameName("ac_elslpd_box6.png", CCRect(1, 1, 1, 1), handsel)
    self.boxEnter:setPosition(ccp(bkgW - 110, bkgH - 150))
    self.boxEnter:setAnchorPoint(ccp(0.5,0.5))
    self.boxEnter:setTouchPriority(-(self.layerNum-1)*20-1)
    bkg:addChild(self.boxEnter)

    local numbg = G_addSp(bkg, ccp(bkgW - 110, bkgH - 220), "ac_elslpd_num_Boxbg.png", {anchorCcp=ccp(0.5, 0.5),scale=1.4})
    local progressStr = vo.totalDraw.."/"..cfg.times[#cfg.times] * vo.roundNum
    self.progressLb = GetTTFLabel(progressStr,20)
    self.progressLb:setAnchorPoint(ccp(0.5, 0.5))
	self.progressLb:setPosition(numbg:getContentSize().width / 2, numbg:getContentSize().height / 2)
    numbg:addChild(self.progressLb)

    self.boxProgressBg = LuaCCSprite:createWithSpriteFrameName("ac_elslpd_box_bg.png", function()end)
    self.boxProgressBg:setPosition(ccp(bkgW/2, bkgH - 290))
    self.boxProgressBg:setVisible(false)
    bkg:addChild(self.boxProgressBg, 3)

    self.bannerNode = CCNode:create()
    self.bannerNode:setPosition(0,0)
    bkg:addChild(self.bannerNode)
    self:addBannerHero()

    self:addBoxProgress()

    G_addWrapLb(bkg,ccp(310,bkgH-80),getlocal("ac_elslpd_bannerLb"),G_getLS(30,22),300,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,249,114),lbType="center"})
    if vo.roundNum == 1 then
        self.firstRoundLb = GetTTFLabel(getlocal("ac_elslpd_des_double"),G_getLS(22,18))
        self.firstRoundLb:setAnchorPoint(ccp(1, 0.5))
        self.firstRoundLb:setHorizontalAlignment(kCCTextAlignmentRight)
        self.firstRoundLb:setPosition(bkgW - 240, bkgH -160)
        self.firstRoundLb:setDimensions(CCSizeMake(200, 0))
        bkg:addChild(self.firstRoundLb,3)

        self.firstDoubleLb = GetTTFLabel(getlocal("X2"),G_getLS(22,18))
        self.firstDoubleLb:setAnchorPoint(ccp(0, 0.5))
        self.firstDoubleLb:setPosition(bkgW - 240, bkgH - 160)
        -- self.firstDoubleLb:setColor(ccc3(226, 57, 57))
        bkg:addChild(self.firstDoubleLb,3)
    end

    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_elslpd_botom_bg.png", CCRect(109,182, 2, 1), function()end)
    self.bottomBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 100))
    self.bottomBg:setContentSize(CCSize(640, 182))
    self.bottomBg:setOpacity(0)
    self.bottomBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.bottomBg , 2)

    self:addBottomProgress()

    self.wheelBg = G_addSp(bkg, ccp(bkgW / 2 , -410), "ac_elslpd_wheelbg.png", {anchorCcp=ccp(0.5, 0.5),noTouch=true})
    self.wheelBg1 = G_addSp(bkg, ccp(bkgW / 2 , -410), "ac_elslpd_wheelbg1.png", {anchorCcp=ccp(0.5, 0.5),noTouch=true})
    self.selectBg = G_addSp(bkg, ccp(bkgW / 2 + 3 , -410), "ac_elslpd_select.png", {anchorCcp=ccp(0.5, 0.33),noTouch=true})
    if G_VisibleSizeWidth / G_VisibleSizeHeight == 2/3 then
        self.wheelBg:setScale(0.9)
        self.wheelBg1:setScale(0.9)
        self.selectBg:setScale(0.9)
        self.wheelBg:setPosition(ccp(bkgW / 2 , -280))
        self.wheelBg1:setPosition(ccp(bkgW / 2 , -280))
        self.selectBg:setPosition(ccp(bkgW / 2 + 3 , -280))
    end
    self.midEff = G_addSp(bkg, ccp(bkgW / 2 + 3 , -410), "ac_elslpd_midEff.png", {anchorCcp=ccp(0.5, 0.5),noTouch=true,childNum=10})
    self.upEff = G_addSp(bkg, ccp(bkgW / 2 , -240), "ac_elslpd_rewardEff.png", {anchorCcp=ccp(0.5, 0.5),noTouch=true,childNum=10})
    self.midEff:setOpacity(0)
    self.upEff:setOpacity(0)
    if G_VisibleSizeWidth / G_VisibleSizeHeight == 2/3 then
        self.midEff:setPosition(ccp(bkgW / 2 + 3 , -280))
        self.upEff:setPosition(ccp(bkgW / 2 , -125))
    end
    self:addCenter(self.wheelBg)

    local log = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local record={}
        for k,v in pairs(vo.record) do
            local reward = FormatItem(v[3],nil,true)
            local color = {G_ColorWhite}
            local titleS = ""
            if v[5] == 1 then--
                titleS = getlocal("ac_elslpd_roulette_one")
            elseif v[5] == 10 then
                titleS = getlocal("ac_elslpd_roulette_ten")
            end
            table.insert(record,{award=reward,desc=titleS,time=v[1],colorTb=color})
        end
        local function confirmHandler()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
    end
    local btnY = G_SH-496
    if G_VisibleSizeHeight == 960 then
        btnY = G_SH-420
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(580,btnY),"","ac_elslpd_record_list.png","ac_elslpd_record_list.png",log,{anchorCcp=ccp(0.5,0.5),childNum=2})
end

function acElslpdDialog:addBannerHero()
    self.bannerNode:removeAllChildrenWithCleanup(true)
    local vo = acElslpdVoApi:getAcVo()
    local cfg = vo.acCfg
    if vo.choose ~= 0 then
        local hero = FormatItem(cfg.choiceList[vo.choose].r)[1]
        local icon = heroVoApi:getHeroIcon(hero.key,1,false,nil,false,false,nil,nil,nil)
        icon:setPosition(105,125)
        self.bannerNode:addChild(icon)
        G_addSp(self.bannerNode,ccp(105,20),"ac_elslpd_nameBar.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        G_addLb(self.bannerNode,ccp(105,20),hero.name,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    else
        G_addSp(self.bannerNode,ccp(105,125),"ac_elslpd_noChoose.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        G_addSp(self.bannerNode,ccp(105,20),"ac_elslpd_nameBar.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        G_addLb(self.bannerNode,ccp(105,20),"",G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.bannerNode,ccp(170,190),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    end
end

function acElslpdDialog:addBoxProgress()
    local vo = acElslpdVoApi:getAcVo()
    local cfg = vo.acCfg

    local boxNode = LuaCCSprite:createWithSpriteFrameName("ac_elslpd_box_bg.png", function()end)
    boxNode:setPosition(ccp(self.boxProgressBg:getContentSize().width / 2, self.boxProgressBg:getContentSize().height / 2))
    self.boxProgressBg:addChild(boxNode)
    -- 进度条
    local rechargeValue = vo.totalDraw
    if vo.totalDraw >= vo.acCfg.times[#vo.acCfg.times] * vo.roundNum  and vo.drawList[#vo.drawList] <= 0 then 
        rechargeValue = vo.acCfg.times[#vo.acCfg.times] * vo.roundNum
    end
    local minGems,maxGems = 0 + vo.acCfg.times[#vo.acCfg.times]* (vo.roundNum - 1), vo.acCfg.times[#vo.acCfg.times]* vo.roundNum
    local stageNum = 5
    local function gerNexNum(i)
        if i < 1 then
            return 0
        end
        return vo.acCfg.times[i] + vo.acCfg.times[#vo.acCfg.times] * (vo.roundNum - 1)
    end
    
    local function getPer()
        local pW = 100/(stageNum -1)
        local per = 0
        for i = 2, stageNum  do
            local preNum = gerNexNum(i-1)
            local curNum = gerNexNum(i)
                
            if rechargeValue >= curNum then
                per = per + pW
            else
                per = per + (rechargeValue - preNum) / (curNum - preNum)*pW
                return per
            end
        end
        return per
    end
    local percent = getPer()
    if rechargeValue >= maxGems then
        percent = 1
    elseif rechargeValue > minGems then
        --percent = (rechargeValue - minGems)/(maxGems - minGems)
        percent = percent/ 100
    end
    
    local barX,barY = self.boxProgressBg:getContentSize().width*0.5, self.boxProgressBg:getContentSize().height*0.5
    local barScaleX = 1.0
    local barName1 = "ac_elslpd_pro_bg.png"
    local barName2 = "ac_elslpd_pro_bar.png"
    AddProgramTimer(self.boxProgressBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(self.boxProgressBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)
    

    
    -- local function drawFun(p1,p2,tag)
    --     if self.boxProgressBg:isVisible() == false then
    --         return
    --     end
    --     local function drawCallback(fn, data)
    --         local ret, sData = base:checkServerData(data)
    --         if ret == true and sData.data.elslpd then
    --             acElslpdVoApi:updateData(sData.data.elslpd)
    --             FormatItem2(sData.data.elslpd.reward, true, true)
    --             G_dadian2("ac_elslpd_jindubaoxiang_"..tag,1)
    --             self:updateUI()
    --         end
    --     end
    --     socketHelper:elslpd_getDrawReward(tag, drawCallback)
    -- end
    
    for i=1, #vo.acCfg.times do -- 宝箱展示
        local need = vo.acCfg.times[i]  +  vo.acCfg.times[#vo.acCfg.times] * (vo.roundNum - 1)
        local bx = (i - 1) * 140
        local boxY = self.boxProgressBg:getContentSize().height / 2 + 15
    
        local boxPic="ac_elslpd_box"..i..".png"
        if vo.drawList[i] > 0 then
            boxPic="ac_elslpd_box_"..i..".png"
        end
    
        local btn = nil
        local function showRewardFun(p1, p2)
            if self.boxProgressBg:isVisible() == false then
                return
            end
    
            require "luascript/script/game/scene/gamedialog/activityAndNote/acElslpdRewardDialog"
            local sd = acElslpdRewardDialog:new()
            local state = 1
            if need > vo.totalDraw or vo.drawList[i] > 0 then
                state = 0
            end
            local round = 2
            if vo and vo.roundNum == 1 then
                round = 1
            end
            local dialog = sd:init(self.layerNum+1,CCSizeMake(532,304),self,FormatItem(cfg.drawList[2][i].r,nil,true),state,i,round == 1)
            sceneGame:addChild(dialog,self.layerNum+1)
            -- G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.drawList[2][tag].r}, getlocal("ac_elslpd_roulette",{vo.acCfg.times[tag] + vo.acCfg.times[#vo.acCfg.times]* (vo.roundNum - 1)}))
        end
        if need > vo.totalDraw or vo.drawList[i] > 0 then
            btn = G_addSp(self.boxProgressBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum= 1,scale=0.5})
        else
            btn = G_addSp(self.boxProgressBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum= 1,scale=0.5})
            -- if i == #vo.acCfg.times then
            --     G_addSp(btn, ccp(120, 120), "ac_elslpd_ligth_top.png", {anchorCcp=ccp(0.5, 0.5)})
            --     G_addSp(btn, ccp(120, 130), "ac_elslpd_light_back.png", {anchorCcp=ccp(0.5, 0.5), childNum = -1})
            -- else
            --     G_addSp(btn, ccp(50, 40), "ac_elslpd_ligth_top.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.42})
            --     G_addSp(btn, ccp(50, 45), "ac_elslpd_light_back.png", {anchorCcp=ccp(0.5, 0.5), childNum = -1, scale = 0.42})
            -- end
        end
        -- if i == #vo.acCfg.times then 
        --     btn:setScale(0.42) 
        --     btn:setPosition(ccp(btn:getPositionX(), btn:getPositionY() + 10))   
        -- end


        if need > vo.totalDraw then
            btn:setColor(G_ColorGray) 
        end

        if  vo.drawList[i] > 0 then 
            G_addSp(self.boxProgressBg, ccp(bx + 75, boxY - 35), "ac_elslpd_right.png", {anchorCcp=ccp(1, 0.5),noTouch=true})
        else
            G_addLb(self.boxProgressBg, ccp(bx + 75, boxY - 35), need, 20, {fColor=fColor, anchorCcp=ccp(1,0.5), childNum = 6}) -- 需要数量
        end
    end

    if acElslpdVoApi:canReward() then
        self.boxEnter:stopAllActions()
        self.boxEnter:setRotation(0)
        E_addEff1(self.boxEnter)
    else
        self.boxEnter:stopAllActions()
        self.boxEnter:setRotation(0)
    end
end

function acElslpdDialog:addCenter(parentNode)
    parentNode:removeAllChildrenWithCleanup(true)
    self.wheel = G_addSp(parentNode, ccp(parentNode:getContentSize().width / 2 , parentNode:getContentSize().height/2), "ac_elslpd_wheel.png", {anchorCcp=ccp(0.5, 0.5),noTouch=true})
    local vo = acElslpdVoApi:getAcVo()
    local cfg = vo.acCfg

    local rd = FormatItem(cfg.p1, nil, true)
    -- if vo.choose ~= 0 then
    --     local chooseItem = FormatItem(cfg.choiceList[vo.choose].r1)[1]
    --     table.insert(rd,1,chooseItem)
    -- else
    --     local nullItem = {name="null"}
    --     table.insert(rd,1,nullItem)
    -- end
    local itemW1 = 60
    local midW1 = 10
    local sx = 60

    for k,v in pairs(rd) do
        if v.name == "null" then
            G_addSp(self.wheel,ccp(cfg.loc[k][1],cfg.loc[k][2]),"ac_elslpd_wenhao.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        else
            local item = G_addItem(self.wheel,self.layerNum,ccp(cfg.loc[k][1],cfg.loc[k][2]),itemW1,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
            item:setRotation(cfg.angle[k])
            if v.type == "p" then
                G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0)
            end
        end
    end
end

function acElslpdDialog:addBottomProgress()
    local vo = acElslpdVoApi:getAcVo()
    local cfg = vo.acCfg

    local bottwidth = self.bottomBg:getContentSize().width
    local bottheight = self.bottomBg:getContentSize().height
    local downNode = LuaCCScale9Sprite:createWithSpriteFrameName("ac_elslpd_botom_bg.png", CCRect(109, 182, 2, 1),function()end)
    downNode:setPosition(ccp(self.bottomBg:getContentSize().width / 2, self.bottomBg:getContentSize().height / 2))
    downNode:setContentSize(CCSize(640, 182))
    downNode:setOpacity(0)
    self.bottomBg:addChild(downNode)

    local function callBackSimple()
        if vo.choose == 0 then
            G_showTipsDialog(getlocal("ac_elslpd_chooseFirst"))
            do return end
        end

        --判断所需物品数量是否充足
        local function sureCallBack()
            local function simpleCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.elslpd then
                    acElslpdVoApi:updateData(sData.data.elslpd)
                end
                playerVoApi:setGems(playerVoApi:getGems() - vo.acCfg.gem)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:elslpd_draw(0, simpleCallBack)
        end
        local function rechargeSureCallBack()
            --去充值界面
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            local laylerNum = 25
            vipVoApi:showRechargeDialog(laylerNum)    
        end
        if vo.freeNum <= 0 and playerVo.gems >= vo.acCfg.gem then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{vo.acCfg.gem}),nil,self.layerNum+1)
        elseif vo.freeNum <= 0 and playerVo.gems < vo.acCfg.gem then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{vo.acCfg.gem}),nil,self.layerNum+1)
        else 
            local function simpleCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.elslpd then
                    acElslpdVoApi:updateData(sData.data.elslpd)
                end
                G_dadian2("ac_elslpd_simple",1)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:elslpd_draw(0, simpleCallBack)
        end
    end
    local btnstr1 = "ac_elslpd_roulette_one"
    local btnImg1 = "BigBtnGreen.png"
    if base.harmonyversion == 1 then
        btnstr1 = "sh_activity_equipSearch_once_btn"
    end
    if vo.freeNum > 0 then
        btnImg1 = "newUI_btn10.png"
    end
    local onceBtn = G_addBtn(self.bottomBg, self.layerNum, ccp(160, 15), getlocal(btnstr1), btnImg1, btnImg1, callBackSimple, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 15})

     --十连抽
    local function callBackSimple()
        if vo.choose == 0 then
            G_showTipsDialog(getlocal("ac_elslpd_chooseFirst"))
            do return end
        end
        --判断所需物品数量是否充足
        local function sureCallBack()
            local function tenCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.elslpd then
                    acElslpdVoApi:updateData(sData.data.elslpd)
                end

                playerVoApi:setGems(playerVoApi:getGems() - vo.acCfg.gemTen)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addTenUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:elslpd_draw(1, tenCallBack)
        end
        local function rechargeSureCallBack()
            --去充值界面
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            local laylerNum = 25
            vipVoApi:showRechargeDialog(laylerNum)    
        end
        if playerVo.gems >= vo.acCfg.gemTen then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{vo.acCfg.gemTen}),nil,self.layerNum+1)
        elseif playerVo.gems < vo.acCfg.gemTen then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{vo.acCfg.gemTen}),nil,self.layerNum+1)
        else 
            local function tenCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.elslpd then
                    acElslpdVoApi:updateData(sData.data.elslpd)
                end
                G_dadian2("ac_elslpd_ten",1)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addTenUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:elslpd_draw(1, tenCallBack)
        end
    end
    local btnstr2 = "ac_elslpd_roulette_ten"
    if base.harmonyversion == 1 then
        btnstr2 = "sh_activity_equipSearch_ten_btn"
    end
    local tenBtn = G_addBtn(self.bottomBg, self.layerNum, ccp(bottwidth - 160, 15), getlocal(btnstr2), "BtnRecharge.png", "BtnRecharge_Down.png", callBackSimple, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 15})
    -- 按钮上方文本
    local onceStr
    local  onceIconName
    if  vo.freeNum > 0 then 
        onceStr = getlocal("daily_lotto_tip_2")
    elseif vo.freeNum <= 0  and  playerVo.gems >= 0 then 
        onceStr = vo.acCfg.gem.."/"..FormatNumber(playerVo.gems)
        onceIconName = "IconGold.png"
    end
    local useIcon 
    if vo.freeNum <= 0 then 
        useIcon =  G_addSp(onceBtn, ccp(onceBtn:getContentSize().width/2 - 30, onceBtn:getContentSize().height + 15), onceIconName, {anchorCcp=ccp(1, 0.5)})
    end

    if onceIconName == "ac_elslpd_ticket_0.png" then
        useIcon:setScale(0.5)
    end

    local onceLb = GetTTFLabel(onceStr,18)
	onceLb:setAnchorPoint(ccp(0, 0.5))
	onceLb:setPosition(onceBtn:getContentSize().width/2 - 20, onceBtn:getContentSize().height + 15)
    onceBtn:addChild(onceLb)

    --另一个按钮
    local tenStr
    local  tenIconName 
    tenStr = vo.acCfg.gemTen.."/"..FormatNumber(playerVo.gems)
    tenIconName = "IconGold.png"

    local tenUseIcon = G_addSp(tenBtn, ccp(tenBtn:getContentSize().width/2 - 30, tenBtn:getContentSize().height + 15), tenIconName, {anchorCcp=ccp(1, 0.5)})

    if tenIconName == "ac_elslpd_ticket_0.png" then
        tenUseIcon:setScale(0.5)
    end

    local tenLb = GetTTFLabel(tenStr,18)
	tenLb:setAnchorPoint(ccp(0, 0.5))
	tenLb:setPosition(tenBtn:getContentSize().width/2 -20, tenBtn:getContentSize().height + 15)
    tenBtn:addChild(tenLb)

    -- G_addHistoryBtn(13, self.bottomBg, self.layerNum, G_VisibleSizeWidth - 40, self.bottomBg:getContentSize().height + 130,"ac_elslpd_record_list.png",getlocal(""), true)
end

-- 添加特效
function acElslpdDialog:addUiEffect(reward, posTb)
    local rewards={}
	local multiple = 1
	if reward[1] then
		for k,v in pairs(reward) do
	        local item=FormatItem(v)
	        table.insert(rewards,item[1])
	    end
	else
		rewards=FormatItem(reward)
	end
	for m,n in pairs(rewards) do
		n.num=n.num*multiple
	end
	for m,n in pairs(rewards) do
    	G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
    end

    local function handsel() --背景点击事件
        self.wheelBg:stopAllActions()
        if reward ~= nil then
            FormatItem2(reward, false, true)
        end
        self:updateUI()
    end
    if self.touchDialogBg == nil then 
        self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),handsel)
        self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-20)
        local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
        self.touchDialogBg:setContentSize(rect)
        self.touchDialogBg:setOpacity(0)
        self.touchDialogBg:setAnchorPoint(ccp(0,0))
        self.touchDialogBg:setPosition(ccp(0,0))
        self.bgLayer:addChild(self.touchDialogBg,20)
    end

    local rot1 = CCRotateTo:create(0.66,-10)
    local rot2 = CCRotateTo:create(0.66,6)
    local rot3 = CCRotateTo:create(0.66,-5)
    local rot4 = CCRotateTo:create(0.66,0)
    local zzArr = CCArray:create()
    zzArr:addObject(rot1)
    zzArr:addObject(rot2)
    zzArr:addObject(rot3)
    zzArr:addObject(rot4)
    local zzSeq = CCSequence:create(zzArr)
    self.selectBg:runAction(zzSeq)
    local fad1 = CCFadeTo:create(0.2,255)
    local fad2 = CCFadeTo:create(0.8,0)
    local midSeq = CCSequence:createWithTwoActions(fad1,fad2)
    self.midEff:runAction(midSeq)

    local rotate = CCRotateBy:create(0.2, 360)
    local rotate1 = CCRotateBy:create(0.5, 360)
    local rotate2 = CCRotateBy:create(0.8, 360)
    local rotate3 = CCRotateBy:create(1, 360)
    local rotate4 = CCRotateBy:create(1.5, 360)
    local rot = 45
    if posTb ~= nil and #posTb > 0 then
        local offxet = posTb[1] - self.lastPosx + 1
        if self.lastPosx == 0 then
            offxet = posTb[1] - self.lastPosx
        end
        if offxet < 0 then
            offxet = 8 - self.lastPosx + posTb[1] +1
        end
         rot = 45 * (offxet - 1)
    end 
    self.lastPosx = posTb[1]
    local rotate5 = CCRotateBy:create(2, 360- rot)
    local acArr=CCArray:create()
    acArr:addObject(rotate)
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    local seq=CCSequence:create(acArr)

    local function callrefresh()
        local fad1 = CCFadeTo:create(0.33,255)
        local fad2 = CCFadeTo:create(0.5,0)
        local upSeq = CCSequence:createWithTwoActions(fad1,fad2)
        self.upEff:runAction(upSeq)

        if reward ~= nil then
            FormatItem2(reward, false, true)
        end
        self:updateUI()
    end
    local callFunc=CCCallFunc:create(callrefresh)

    self.wheelBg:runAction(G_getActionSequence({seq, CCDelayTime:create(1.2),callFunc}))
end

function acElslpdDialog:addTenUiEffect(reward , posTb)
    local rewards={}
	local multiple = 1
	if reward[1] then
		for k,v in pairs(reward) do
	        local item=FormatItem(v)
	        table.insert(rewards,item[1])
	    end
	else
		rewards=FormatItem(reward)
	end
	for m,n in pairs(rewards) do
		n.num=n.num*multiple
	end
	for m,n in pairs(rewards) do
    	G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
    end

    local function handsel() --背景点击事件
        self.wheelBg:stopAllActions()
        if reward ~= nil then
            FormatItem2(reward, false, true)
        end
        self:updateUI()
    end
    if self.touchDialogBg == nil then 
        self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),handsel)
        self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-20)
        local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
        self.touchDialogBg:setContentSize(rect)
        self.touchDialogBg:setOpacity(0)
        self.touchDialogBg:setAnchorPoint(ccp(0,0))
        self.touchDialogBg:setPosition(ccp(0,0))
        self.bgLayer:addChild(self.touchDialogBg,20)
    end

    local rotate = CCRotateBy:create(0.1, 360)
    local rotate1 = CCRotateBy:create(0.2, 360)
    local rotate2 = CCRotateBy:create(0.4, 360)
    local rotate3 = CCRotateBy:create(0.5, 360)
    local rotate4 = CCRotateBy:create(0.8, 360)
    --local rotate5 = CCRotateBy:create(1, 36)
    local acArr=CCArray:create()
    acArr:addObject(rotate)
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
   -- acArr:addObject(rotate5)
    local seq=CCSequence:create(acArr)
        

    local function callrefresh()
        if reward ~= nil then
            FormatItem2(reward, false, true)
        end
        self:updateUI()
    end
    local callFunc=CCCallFunc:create(callrefresh)

    local function addeff()
        local rot1 = CCRotateTo:create(0.66,-10)
        local rot2 = CCRotateTo:create(0.66,6)
        local rot3 = CCRotateTo:create(0.66,-5)
        local rot4 = CCRotateTo:create(0.66,0)
        local zzArr = CCArray:create()
        zzArr:addObject(rot1)
        zzArr:addObject(rot2)
        zzArr:addObject(rot3)
        zzArr:addObject(rot4)
        local zzSeq = CCSequence:create(zzArr)
        self.selectBg:runAction(zzSeq)
        local fad1 = CCFadeTo:create(0.2,255)
        local fad2 = CCFadeTo:create(0.8,0)
        local midSeq = CCSequence:createWithTwoActions(fad1,fad2)
        self.midEff:runAction(midSeq)
    end

    local function addeff2()
        local fad1 = CCFadeTo:create(0.33,255)
        local fad2 = CCFadeTo:create(0.5,0)
        local upSeq = CCSequence:createWithTwoActions(fad1,fad2)
        self.upEff:runAction(upSeq)
    end

    local effcallFunc=CCCallFunc:create(addeff)
    local effcallFunc2=CCCallFunc:create(addeff2)
    local delayTime = CCDelayTime:create(1.2)
    local acArrone=CCArray:create()
    -- acArrone:addObject(seq)
    -- acArrone:addObject(effcallFunc)
    -- acArrone:addObject(delayTime)

    --local seqTen = CCSequence:create(acArrone)
    local acArrone=CCArray:create()
    for i = 1 , 10 do 
        acArrone:addObject(effcallFunc)
        acArrone:addObject(seq)
        local rot = 45
        if posTb ~= nil and #posTb > 0 then
            local offxet = posTb[i] - self.lastPosx + 1
            if self.lastPosx == 0 then
                offxet = posTb[i] - self.lastPosx
            end
            if offxet < 0 then
                offxet = 8 - self.lastPosx + posTb[i] +1
            end
            rot = 45 * (offxet - 1)
        end
        self.lastPosx = posTb[i]
        local rate = CCRotateBy:create(1, 360 - rot)
       -- local rate1 = CCRotateTo:create(0.1, 0)
        acArrone:addObject(rate)
        acArrone:addObject(effcallFunc2)
        acArrone:addObject(delayTime)
       -- acArrone:addObject(rate1)
    end  
   -- end
    local seqTenarr = CCSequence:create(acArrone)
    self.wheelBg:runAction(G_getActionSequence({seqTenarr,callFunc}))
end 

function acElslpdDialog:updateUI()
    local vo = acElslpdVoApi:getAcVo()
    local cfg = vo.acCfg


    if vo.roundNum > 1 and self.firstRoundLb ~= nil and  self.firstDoubleLb ~=nil then
        self.firstRoundLb:setVisible(false)
        self.firstDoubleLb:setVisible(false)
    end

    self.wheelBg:setRotation(0)
    if  self.lastPosx > 0 then
        self.wheelBg:setRotation(360 - (45 * (self.lastPosx - 1)))
    end
    if self.touchDialogBg ~= nil then
        self.touchDialogBg:removeFromParentAndCleanup(true)
        self.touchDialogBg = nil 
    end
    local progressStr = vo.totalDraw.."/"..vo.acCfg.times[#vo.acCfg.times] * vo.roundNum
    self.progressLb:setString(progressStr)

    self:addBannerHero()
    self.boxProgressBg:removeAllChildrenWithCleanup(true)
    self:addBoxProgress()

    self:addCenter(self.wheelBg)

    self.bottomBg:removeAllChildrenWithCleanup(true)
    self:addBottomProgress()

end

function acElslpdDialog:dispose()
    G_rp("public/acElslpd/acElslpd")
end