-- 副官轮盘
acFglpDialog = commonDialog:new()

function acFglpDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    G_ap("public/acFglp/acFglp")
    G_ap("public/acfglpEff/acFglpEff")
    G_addFlickerPlist()
    return nc
end 

function acFglpDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.fglp then
            acFglpVoApi:updateData(sData.data.fglp)
            self:initTitle()
        end
    end
    socketHelper:fglp_refresh(realSwitchSubTab)
end

function acFglpDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.lastPosx = 0
    local vo = acFglpVoApi:getAcVo()
    local cfg = vo.acCfg

    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acFglp/ac_fglp_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height


    -- 顶上的banner下边
    G_addSp_noPlist(self.bgLayer, "public/acFglp/ac_fglp_downbg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - bkgH - 80), {anchorCcp=ccp(0.5,1), childNum=1})
    -- 副官半身像
    G_addSp(bkg, ccp(4, 7), "ac_fglp_hero"..(cfg.bannerPic or 1)..".png", {anchorCcp=ccp(0, 0)})

    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setPosition(bkgW/2, bkgH -5)
    bkg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,1))
	timeLabel:setPosition(ccp(bkgW/2, bkgH - 30))
    bkg:addChild(timeLabel)
    

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("fglp")
        local reward = FormatItem(rewardData)[1]
        G_addInfoBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 25, G_getH(bkg) - 35), 4, "sh_ac_fglp_info", {childNum=10, anchorCcp=ccp(1, 0.5), paramTb={{reward.name}, {reward.name}}})
    else
        G_addInfoBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 25, G_getH(bkg) - 35), 4, "ac_fglp_info", {childNum=10, anchorCcp=ccp(1, 0.5), paramTb={}})
    end

    local function handsel() -- 背景宝箱点击事件
        self.boxProgressBg:setVisible(not self.boxProgressBg:isVisible())
    end

    self.boxEnter = LuaCCScale9Sprite:createWithSpriteFrameName("ac_fglp_box_6.png", CCRect(1, 1, 1, 1), handsel)
    self.boxEnter:setPosition(ccp(bkgW - 30, bkgH - 130))
    self.boxEnter:setAnchorPoint(ccp(1,0.5))
    self.boxEnter:setTouchPriority(-(self.layerNum-1)*20-1)
    bkg:addChild(self.boxEnter)


    self.lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	self.lightSp:setAnchorPoint(ccp(0.5,0.5))
	self.lightSp:setPosition(ccp(self.boxEnter:getContentSize().width / 2 + 10 ,self.boxEnter:getContentSize().height/2))
	self.boxEnter:addChild(self.lightSp, -2)

    local lightSp2 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	lightSp2:setAnchorPoint(ccp(0.5,0.5))
	lightSp2:setPosition(ccp(self.lightSp:getContentSize().width / 2,self.boxEnter:getContentSize().height/2))
	self.lightSp:addChild(lightSp2, 1)
    local rotate = CCRotateBy:create(2, 360)
    lightSp2:runAction(CCRepeatForever:create(rotate))
    self.lightSp:setVisible(false)
    

    --活动标题
    local actitleLabel = GetTTFLabel(getlocal("ac_fglp_des_title"),G_getLS(35,20))
    actitleLabel:setFontName("Helvetica-bold")
    actitleLabel:setDimensions(CCSizeMake(220, 0))
	actitleLabel:setAnchorPoint(ccp(1, 0.5))
	actitleLabel:setPosition(bkgW - 200, bkgH - 75)
    actitleLabel:setColor(ccc3(243, 209, 92))
    bkg:addChild(actitleLabel, 2)
    -- 抽奖进度显示

    local numbg = G_addSp(self.boxEnter, ccp(120, 60), "ac_fglp_num_Boxbg.png", {anchorCcp=ccp(0.5, 0.5)})
    local progressStr = vo.totalDraw.."/"..vo.acCfg.times[#vo.acCfg.times] * vo.roundNum
    self.progressLb = GetTTFLabel(progressStr,20)
    self.progressLb:setAnchorPoint(ccp(0.5, 0.5))
	self.progressLb:setPosition(numbg:getContentSize().width / 2, numbg:getContentSize().height / 2)
    numbg:addChild(self.progressLb)

    self.boxProgressBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_fglp_box_bg.png", CCRect(201, 134, 2, 1),function()end)
    self.boxProgressBg:setPosition(ccp(bkgW/2, bkgH - 215))
    self.boxProgressBg:setContentSize(CCSize(640, 134))
    self.boxProgressBg:setOpacity(0)
    self.boxProgressBg:setVisible(false)
    bkg:addChild(self.boxProgressBg, 3)

    self:addBoxProgress()

    if vo.roundNum == 1 then
        self.firstRoundLb = GetTTFLabel(getlocal("ac_fglp_des_double"),G_getLS(20,16))
        self.firstRoundLb:setAnchorPoint(ccp(1, 0.5))
        self.firstRoundLb:setHorizontalAlignment(kCCTextAlignmentRight)
        self.firstRoundLb:setPosition(bkgW - 270, bkgH -110)
        self.firstRoundLb:setDimensions(CCSizeMake(200, 0))
        bkg:addChild(self.firstRoundLb,3)

        self.firstDoubleLb = GetTTFLabel(getlocal("X2"),G_getLS(26,24))
        self.firstDoubleLb:setAnchorPoint(ccp(0, 0.5))
        self.firstDoubleLb:setPosition(bkgW - 270, bkgH - 110)
        self.firstDoubleLb:setColor(ccc3(226, 57, 57))
        bkg:addChild(self.firstDoubleLb,3)
    end

    ---顶部结束

     --底部添加

    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_fglp_botom_bg.png", CCRect(109,182, 2, 1), function()end)
    self.bottomBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 100))
    self.bottomBg:setContentSize(CCSize(640, 182))
    self.bottomBg:setOpacity(0)
    self.bottomBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.bottomBg , 2)

    self:addBottomProgress()
     --底部结束
    -- 中心轮盘
    self.wheelBg = G_addSp(bkg, ccp(bkgW / 2 , -340), "ac_fglp_wheelbg.png", {anchorCcp=ccp(0.5, 0.5)})
    self:addCenter(self.wheelBg)
    self.selectBg = G_addSp(bkg, ccp(bkg:getContentSize().width / 2, bkg:getContentSize().height - 275), "ac_fglp_select.png", {anchorCcp=ccp(0.5, 1)})
    if G_VisibleSizeWidth / G_VisibleSizeHeight == 2/3 then
        self.wheelBg:setScale(0.9)
        self.selectBg:setScale(0.9)
        self.wheelBg:setPosition(ccp(bkgW / 2 , -210))
        self.selectBg:setPosition(ccp(bkg:getContentSize().width / 2, bkg:getContentSize().height - 170))
    end
end

function acFglpDialog:addBoxProgress()

    local vo = acFglpVoApi:getAcVo()
    local cfg = vo.acCfg

    local boxNode = LuaCCScale9Sprite:createWithSpriteFrameName("ac_fglp_box_bg.png", CCRect(201, 134, 2, 1),function()end)
    boxNode:setPosition(ccp(self.boxProgressBg:getContentSize().width / 2, self.boxProgressBg:getContentSize().height / 2))
    boxNode:setContentSize(CCSize(640, 134))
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
    
    local barX,barY = self.boxProgressBg:getContentSize().width*0.5, self.boxProgressBg:getContentSize().height*0.5 - 5
    local barScaleX = 1.0
    local barName1 = "ac_fglp_pro_bg.png"
    local barName2 = "ac_fglp_pro_bar.png"
    AddProgramTimer(self.boxProgressBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(self.boxProgressBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)
    
    local function showRewardFun(p1, p2, tag)
        if self.boxProgressBg:isVisible() == false then
            return
        end
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.drawList[2][tag].r}, getlocal("ac_fglp_roulette",{vo.acCfg.times[tag] + vo.acCfg.times[#vo.acCfg.times]* (vo.roundNum - 1)}))
    end
    
    local function drawFun(p1,p2,tag)
        if self.boxProgressBg:isVisible() == false then
            return
        end
        local function drawCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fglp then
                acFglpVoApi:updateData(sData.data.fglp)
                FormatItem2(sData.data.fglp.reward, true, true)
                G_dadian2("ac_fglp_jindubaoxiang_"..tag,1)
                self:updateUI()
            end
        end
        socketHelper:fglp_getDrawReward(tag, drawCallback)
    end
    
    self.lightSp:setVisible(false)
    for i=1, #vo.acCfg.times do -- 宝箱展示
        local need = vo.acCfg.times[i]  +  vo.acCfg.times[#vo.acCfg.times] * (vo.roundNum - 1)
        local bx = (i - 1) * 130
        local boxY = self.boxProgressBg:getContentSize().height / 2 + 10
    
        local boxPic="ac_fglp_box_"..(i + 1)..".png"
    
        local btn = nil
        if need > vo.totalDraw or vo.drawList[i] > 0 then
            btn = G_addSp(self.boxProgressBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum= 1})
        else
            btn = G_addSp(self.boxProgressBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0, 0.5), callFun = drawFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum= 1})
            if i == #vo.acCfg.times then
                G_addSp(btn, ccp(120, 120), "ac_fglp_ligth_top.png", {anchorCcp=ccp(0.5, 0.5)})
                G_addSp(btn, ccp(120, 130), "ac_fglp_light_back.png", {anchorCcp=ccp(0.5, 0.5), childNum = -1})
            else
                G_addSp(btn, ccp(50, 40), "ac_fglp_ligth_top.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.42})
                G_addSp(btn, ccp(50, 45), "ac_fglp_light_back.png", {anchorCcp=ccp(0.5, 0.5), childNum = -1, scale = 0.42})
            end
            self.lightSp:setVisible(true)
        end
        if i == #vo.acCfg.times then 
            btn:setScale(0.42) 
            btn:setPosition(ccp(btn:getPositionX(), btn:getPositionY() + 10))   
        end


        if need > vo.totalDraw then
            btn:setColor(G_ColorGray) 
        end

        if  vo.drawList[i] > 0 then 
            G_addSp(self.boxProgressBg, ccp(bx + 75, boxY - 35), "ac_fglp_right.png", {anchorCcp=ccp(1, 0.5)})
        else
            G_addLb(self.boxProgressBg, ccp(bx + 75, boxY - 35), need, 20, {fColor=fColor, anchorCcp=ccp(1,0.5), childNum = 6}) -- 需要数量
        end
    end
end

function acFglpDialog:addCenter(parentNode)
    self.wheel = G_addSp(parentNode, ccp(parentNode:getContentSize().width / 2 , parentNode:getContentSize().height/2), "ac_fglp_wheel.png", {anchorCcp=ccp(0.5, 0.5)})
    local vo = acFglpVoApi:getAcVo()
    local cfg = vo.acCfg

    local rd = FormatItem(cfg.p1, nil, true)
    local itemW1 = 50
    local midW1 = 10
    local sx = 60

    for k,v in pairs(rd) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(cfg.loc[k][1], cfg.loc[k][2]))
        icon:setRotation(cfg.angle[k])
        self.wheel:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
    end
end

function acFglpDialog:addBottomProgress()

    local vo = acFglpVoApi:getAcVo()
    local cfg = vo.acCfg

    local downNode = LuaCCScale9Sprite:createWithSpriteFrameName("ac_fglp_botom_bg.png", CCRect(109, 182, 2, 1),function()end)
    downNode:setPosition(ccp(self.bottomBg:getContentSize().width / 2, self.bottomBg:getContentSize().height / 2))
    downNode:setContentSize(CCSize(640, 182))
    self.bottomBg:addChild(downNode)


    local bottwidth = self.bottomBg:getContentSize().width
    local bottheight = self.bottomBg:getContentSize().height
    --累计充值文本
    local totalLb = GetTTFLabel(getlocal("ac_fglp_total_gems"),18)
	totalLb:setAnchorPoint(ccp(1, 0.5))
	totalLb:setPosition(bottwidth/2 + 10, bottheight -20)
    self.bottomBg:addChild(totalLb)
    -- 钻石图标 
    G_addSp(self.bottomBg, ccp(bottwidth /2 + 30 , bottheight -20), "IconGold.png", {anchorCcp=ccp(0.5, 0.5)})
    --充值总数
    local totalNumLb = GetTTFLabel(vo.totalGem,18)
	totalNumLb:setAnchorPoint(ccp(0, 0.5))
	totalNumLb:setPosition(bottwidth/2 + 50, bottheight -20)
    self.bottomBg:addChild(totalNumLb)

     -- 进度条
     local rechargeValue = vo.totalGem
     local minGems,maxGems = 0, vo.acCfg.payList[#vo.acCfg.payList].gems
     local stageNum = 6
     local function gerNexNum(i)
         if i < 1 then
             return 0
         end
         return vo.acCfg.payList[i].gems
     end
     
     local function getPer()
         local pW = 100/(stageNum -1)
         local per = 0
         for i = 2, stageNum do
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
     
     local barX,barY = self.bottomBg:getContentSize().width*0.5, self.bottomBg:getContentSize().height*0.5 + 20
     local barScaleX = 1.0
     local barName1 = "ac_fglp_pro_bg.png"
     local barName2 = "ac_fglp_pro_bar.png"
     AddProgramTimer(self.bottomBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
     local rechargeBar = tolua.cast(self.bottomBg:getChildByTag(11),"CCProgressTimer")
     rechargeBar:setPercentage(percent*100)
     
     local function showRewardFun(p1, p2, tag)
         G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.payList[tag].r}, getlocal("activity_happyday_award"))
     end
     
     local function drawFun(p1, p2, tag)
         local function rechargeCallback(fn, data)
             local ret, sData = base:checkServerData(data)
             if ret == true and sData.data.fglp then
                 acFglpVoApi:updateData(sData.data.fglp)
                 FormatItem2(sData.data.fglp.reward, true, true)
                 G_dadian2("ac_fglp_recharge_"..tag,1)
                 self:updateUI()
             end
         end
         socketHelper:fglp_getChargeReward(tag, rechargeCallback)
     end
     
     for i=1, #vo.acCfg.payList do -- 充值进度
         local need = vo.acCfg.payList[i].gems
         local bx = (i - 1) * 110
         local boxY = self.bottomBg:getContentSize().height / 2 + 30
     
         local boxPic="ac_fglp_ticket_"..i..".png"
     
         local btn = nil
         if need > vo.totalGem or vo.payList[i] > 0 then
             btn = G_addSp(self.bottomBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0, 0.5), callFun = showRewardFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum= 1})
         else
            btn = G_addSp(self.bottomBg, ccp(bx, boxY), boxPic, {anchorCcp=ccp(0, 0.5), callFun = drawFun, childNum=5, tag = i, layerNum = self.layerNum,touchNum= 1})
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp:setAnchorPoint(ccp(0.5,0.5))
	        lightSp:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp, -2)
            lightSp:setScale(0.5)

            local lightSp2 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
	        lightSp2:setAnchorPoint(ccp(0.5,0.5))
	        lightSp2:setPosition(ccp(btn:getContentSize().width / 2,btn:getContentSize().height/2))
	        btn:addChild(lightSp2, -1)
            lightSp2:setScale(0.5)
            local rotate = CCRotateBy:create(2, 360)
            lightSp2:runAction(CCRepeatForever:create(rotate))
         end
         G_addSp(self.bottomBg, ccp(bx + 40, boxY - 45), "ac_fglp_num_bg.png", {anchorCcp=ccp(0.5, 0.5)})
         G_addLb(self.bottomBg, ccp(bx + 40, boxY - 45), need, 20, {fColor=fColor, anchorCcp=ccp(0.5,0.5), childNum = 6}) -- 需要数量
         if need > vo.totalGem  then 
            btn:setColor(G_ColorGray)
         end
     end
     --三个按钮

     --充值按钮
     local function callBackRe()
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
    if vo.totalGem < vo.acCfg.payList[#vo.acCfg.payList].gems then
        G_addBtn(self.bottomBg, self.layerNum, ccp(bottwidth/2, 5), getlocal("ac_fglp_recharge"), "ac_fglp_rechrge_btn.png", "ac_fglp_rechrge_btn_down.png", callBackRe, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 15})
    end
        --单抽
    local function callBackSimple()
        --判断所需物品数量是否充足
        local function sureCallBack()
            local function simpleCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fglp then
                    acFglpVoApi:updateData(sData.data.fglp)
                end
                -- playerVoApi:setGems(playerVoApi:getGems() - vo.acCfg.gem)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:fglp_draw(0, simpleCallBack)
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
        if vo.freeNum <= 0 and (vo.item == nil or vo.item <= 0) and playerVo.gems >= vo.acCfg.gem then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{vo.acCfg.gem}),nil,self.layerNum+1)
        elseif vo.freeNum <= 0 and (vo.item == nil or vo.item <= 0) and playerVo.gems < vo.acCfg.gem then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{vo.acCfg.gem}),nil,self.layerNum+1)
        else 
            local function simpleCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fglp then
                    acFglpVoApi:updateData(sData.data.fglp)
                end
                G_dadian2("ac_fglp_simple",1)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:fglp_draw(0, simpleCallBack)
        end
    end
    local btnstr1 = "ac_fglp_roulette_one"
    if base.harmonyversion == 1 then
        btnstr1 = "sh_activity_equipSearch_once_btn"
    end
    local onceBtn = G_addBtn(self.bottomBg, self.layerNum, ccp(160, bottheight + 5), getlocal(btnstr1), "BigBtnGreen.png", "BigBtnGreen_Down.png", callBackSimple, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 15})

     --十连抽
    local function callBackSimple()
        --判断所需物品数量是否充足
        local function sureCallBack()
            local function tenCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fglp then
                    acFglpVoApi:updateData(sData.data.fglp)
                end

                -- playerVoApi:setGems(playerVoApi:getGems() - vo.acCfg.gemTen)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addTenUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:fglp_draw(1, tenCallBack)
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
        if (vo.item == nil or vo.item <= 9) and playerVo.gems >= vo.acCfg.gemTen then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{vo.acCfg.gemTen}),nil,self.layerNum+1)
        elseif (vo.item == nil or vo.item <= 9) and playerVo.gems < vo.acCfg.gemTen then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{vo.acCfg.gemTen}),nil,self.layerNum+1)
        else 
            local function tenCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fglp then
                    acFglpVoApi:updateData(sData.data.fglp)
                end
                G_dadian2("ac_fglp_ten",1)
                if ret == true and sData.data.reward  and sData.data.poses then
                    self:addTenUiEffect(sData.data.reward, sData.data.poses)    
                end
            end
            socketHelper:fglp_draw(1, tenCallBack)
        end
    end
    local btnstr2 = "ac_fglp_roulette_ten"
    if base.harmonyversion == 1 then
        btnstr2 = "sh_activity_equipSearch_ten_btn"
    end
    local tenBtn = G_addBtn(self.bottomBg, self.layerNum, ccp(bottwidth - 160, bottheight + 5), getlocal(btnstr2), "BtnRecharge.png", "BtnRecharge_Down.png", callBackSimple, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 15})
    -- 按钮上方文本
    local onceStr
    local  onceIconName
    if  vo.freeNum > 0 then 
        onceStr = getlocal("daily_lotto_tip_2")
    elseif vo.item ~= nil and vo.freeNum <= 0  and vo.item > 0 then 
        onceStr = "1".."/"..vo.item 
        onceIconName = "ac_fglp_ticket_0.png"
    elseif  (vo.item == nil or vo.item <= 0) and vo.freeNum <= 0  and  playerVo.gems >= 0 then 
        onceStr = vo.acCfg.gem.."/"..FormatNumber(playerVo.gems)
        onceIconName = "IconGold.png"
    end
    local useIcon 
    if vo.freeNum <= 0 then 
        useIcon =  G_addSp(onceBtn, ccp(onceBtn:getContentSize().width/2 - 30, onceBtn:getContentSize().height + 15), onceIconName, {anchorCcp=ccp(1, 0.5)})
    end

    if onceIconName == "ac_fglp_ticket_0.png" then
        useIcon:setScale(0.5)
    end

    local onceLb = GetTTFLabel(onceStr,18)
	onceLb:setAnchorPoint(ccp(0, 0.5))
	onceLb:setPosition(onceBtn:getContentSize().width/2 - 20, onceBtn:getContentSize().height + 15)
    onceBtn:addChild(onceLb)

    --另一个按钮
    local tenStr
    local  tenIconName
    if vo.item ~= nil and vo.item >= 10 then 
        tenStr = "10".."/"..vo.item 
        tenIconName = "ac_fglp_ticket_0.png"
    elseif (vo.item == nil or vo.item < 10)  and playerVo.gems >= 0 then 
        tenStr = vo.acCfg.gemTen.."/"..FormatNumber(playerVo.gems)
        tenIconName = "IconGold.png"
    end

    local tenUseIcon = G_addSp(tenBtn, ccp(tenBtn:getContentSize().width/2 - 30, tenBtn:getContentSize().height + 15), tenIconName, {anchorCcp=ccp(1, 0.5)})

    if tenIconName == "ac_fglp_ticket_0.png" then
        tenUseIcon:setScale(0.5)
    end

    local tenLb = GetTTFLabel(tenStr,18)
	tenLb:setAnchorPoint(ccp(0, 0.5))
	tenLb:setPosition(tenBtn:getContentSize().width/2 -20, tenBtn:getContentSize().height + 15)
    tenBtn:addChild(tenLb)

    G_addHistoryBtn(13, self.bottomBg, self.layerNum, G_VisibleSizeWidth - 40, self.bottomBg:getContentSize().height + 130,"ac_fglp_record_list.png",getlocal(""), true)

end

-- 添加特效
function acFglpDialog:addUiEffect(reward, posTb)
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
    local rotate = CCRotateBy:create(0.2, 360)
    local rotate1 = CCRotateBy:create(0.5, 360)
    local rotate2 = CCRotateBy:create(0.8, 360)
    local rotate3 = CCRotateBy:create(1, 360)
    local rotate4 = CCRotateBy:create(1.5, 360)
    local rot = 36
    if posTb ~= nil and #posTb > 0 then
        local offxet = posTb[1] - self.lastPosx + 1
        if self.lastPosx == 0 then
            offxet = posTb[1] - self.lastPosx
        end
        if offxet < 0 then
            offxet = 10 - self.lastPosx + posTb[1] +1
        end
         rot = 36 * (offxet - 1)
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
        if reward ~= nil then
            FormatItem2(reward, false, true)
        end
        self:updateUI()

    end
    local callFunc=CCCallFunc:create(callrefresh)

    local function addeff()
        local function addBoom()
            G_addOneEff(self.selectBg, ccp(self.selectBg:getContentSize().width / 2, self.selectBg:getContentSize().height / 2  - 20), 14, "ac_fglp_eff_ba_", {startIdx = 1,isOne = true,delay = 0.05, scale = 1.25, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
        local boomcallFunc=CCCallFunc:create(addBoom)
        G_addOneEff(self.selectBg, ccp(self.selectBg:getContentSize().width / 2, self.selectBg:getContentSize().height / 2  - 20), 10, "ac_fglp_eff_lp_", {startIdx = 1,isOne = true, delay = 0.05, scale = 2, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        self.wheelBg:runAction(G_getActionSequence({CCDelayTime:create(0.45),boomcallFunc}))
    end

    local effcallFunc=CCCallFunc:create(addeff)
    self.wheelBg:runAction(G_getActionSequence({seq, effcallFunc,CCDelayTime:create(1.2),callFunc}))
end

--十次抽奖特效
function acFglpDialog:addTenUiEffect(reward , posTb)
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
        local function addBoom()
            G_addOneEff(self.selectBg, ccp(self.selectBg:getContentSize().width / 2, self.selectBg:getContentSize().height / 2  - 20), 14, "ac_fglp_eff_ba_", {startIdx = 1,isOne = true,delay = 0.05, scale = 1.25, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
        local boomcallFunc=CCCallFunc:create(addBoom)
        G_addOneEff(self.selectBg, ccp(self.selectBg:getContentSize().width / 2, self.selectBg:getContentSize().height / 2  - 20), 10, "ac_fglp_eff_lp_", {startIdx = 1,isOne = true, delay = 0.05, scale = 2, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        self.wheelBg:runAction(G_getActionSequence({CCDelayTime:create(0.45),boomcallFunc}))
    end

    local effcallFunc=CCCallFunc:create(addeff)
    local delayTime = CCDelayTime:create(1.2)
    local acArrone=CCArray:create()
    -- acArrone:addObject(seq)
    -- acArrone:addObject(effcallFunc)
    -- acArrone:addObject(delayTime)

    --local seqTen = CCSequence:create(acArrone)
    local acArrone=CCArray:create()
    for i = 1 , 10 do 
        acArrone:addObject(seq)
        local rot = 36
        if posTb ~= nil and #posTb > 0 then
            local offxet = posTb[i] - self.lastPosx + 1
            if self.lastPosx == 0 then
                offxet = posTb[i] - self.lastPosx
            end
            if offxet < 0 then
                offxet = 10 - self.lastPosx + posTb[i] +1
            end
            rot = 36 * (offxet - 1)
        end
        self.lastPosx = posTb[i]
        local rate = CCRotateBy:create(1, 360 - rot)
       -- local rate1 = CCRotateTo:create(0.1, 0)
        acArrone:addObject(rate)
        acArrone:addObject(effcallFunc)
        acArrone:addObject(delayTime)
       -- acArrone:addObject(rate1)
    end  
   -- end
    local seqTenarr = CCSequence:create(acArrone)
    self.wheelBg:runAction(G_getActionSequence({seqTenarr,callFunc}))
end 

function acFglpDialog:updateUI()
    local vo = acFglpVoApi:getAcVo()
    local cfg = vo.acCfg


    if vo.roundNum > 1 and self.firstRoundLb ~= nil and  self.firstDoubleLb ~=nil then
        self.firstRoundLb:setVisible(false)
        self.firstDoubleLb:setVisible(false)
    end

    self.wheelBg:setRotation(0)
    if  self.lastPosx > 0 then
        self.wheelBg:setRotation(360 - (36 * (self.lastPosx - 1)))
    end
    if self.touchDialogBg ~= nil then
        self.touchDialogBg:removeFromParentAndCleanup(true)
        self.touchDialogBg = nil 
    end
    local progressStr = vo.totalDraw.."/"..vo.acCfg.times[#vo.acCfg.times] * vo.roundNum
    self.progressLb:setString(progressStr)

    self.boxProgressBg:removeAllChildrenWithCleanup(true)
    self:addBoxProgress()


    self.bottomBg:removeAllChildrenWithCleanup(true)
    self:addBottomProgress()

end

function acFglpDialog:dispose()
    G_rp("public/acFglp/acFglp")
    G_rp("public/acfglpEff/acFglpEff")
    G_removeFlickerPlist()
    self.layerNum = nil
    self.boxEnter = nil
    self.firstRoundLb = nil 
    self.firstDoubleLb = nil
    self.progressLb = nil
    self.boxProgressBg = nil 
    self.wheelBg = nil 
    self.selectBg = nil 
    self.touchDialogBg = nil 
    self.tv = nil
    self.lastPosx = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end