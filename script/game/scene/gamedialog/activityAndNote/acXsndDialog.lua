-- 小试牛刀
acXsndDialog=commonDialog:new()

function acXsndDialog:new(refreshCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.bannerHeight = nil
    self.refreshCallFunc=refreshCallFunc

    spriteController:addPlist("public/acXsndV2/acXsndV2.plist")
    spriteController:addTexture("public/acXsndV2/acXsndV2.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz.plist")
    spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")
    G_ap("public/acLzjs/acLzjsImages")
    G_ap("public/acFhjtb/acFhjtbImages")


    return nc
end 

function acXsndDialog:initTableView()
    local function realSwitchSubTab()
        if self:checkCanRefresh() == true then
            self:initTitle()
        end
    end
    acXsndVoApi:requestInitData(realSwitchSubTab)
end

function acXsndDialog:initTitle()
    local vo=acXsndVoApi:getAcVo()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    if self.closeBtnItem then
        self.closeBtnItem:setVisible(true)
        self.closeBtnItem:setEnabled(true)
    end
    -- 标题背景
    local function nilFunc()
    end
    local titleBg
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})
    elseif vo and vo.acCfg and (vo.acCfg.version == 2) then
        titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_xsnd_v2_titleBg.png",CCRect(318, 78, 2, 1),function()end);--78
        titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,610))
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(G_SW/2,G_SH)
        self.bgLayer:addChild(titleBg)
        local fillBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_xsnd_v2_fill.png",CCRect(1, 1, 1, 1),function()end);--78
        fillBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_SH - 610))
        fillBg:setAnchorPoint(ccp(0.5,1))
        fillBg:setPosition(G_SW/2,G_SH - 610)
        self.bgLayer:addChild(fillBg)
    elseif vo and vo.acCfg and (vo.acCfg.version == 3) then
        titleBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1)})
    end
    --local titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})

    -- 关闭按钮
    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)
    --     if self.closeCallFunc then
    --         self.closeCallFunc()
    --     end
    --     self:close()
    -- end
    -- local closePic = "ac_xsnd_v2_closeBtn.png"
    -- local closePicDown = "ac_xsnd_v2_closeBtn_down.png"
    -- if vo and vo.acCfg and (vo.acCfg.version == 3) then
    --     closePic = "ac_wyjz_closeBtn2.png"
    --     closePicDown = "ac_wyjz_closeBtn1.png"
    -- end
    -- local closeBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    -- closeBkg:setContentSize(CCSizeMake(50, 50))
    -- closeBkg:setAnchorPoint(CCPointMake(1,1))
    -- closeBkg:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
    -- closeBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- titleBg:addChild(closeBkg, 3)
    -- closeBkg:setOpacity(0)
    -- local closeBtnItem = GetButtonItem(closePic, closePicDown, closePicDown, close, nil, nil, nil);
    -- closeBtnItem:setPosition(0, 0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    -- self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- self.closeBtn:setPosition(ccp(G_getW(titleBg) - 25, G_getH(titleBg)-15))
    -- titleBg:addChild(self.closeBtn, 3)
    -- if vo and vo.acCfg and (vo.acCfg.version == 3) then
    --     self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
    -- end

    -- 标题颜色
    --self.titleLabel:setColor(ccc3(255, 231, 183))

    local vo=acXsndVoApi:getAcVo()

    local sy=G_VisibleSizeHeight-80
    if vo and vo.version == 36 then
        sy = G_SH-70
    end
    local fontSize = G_getLS(20, 14)

    -- banner
    local bannerBkg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_xsnd_banner_Bg.jpg", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
    self.bannerHeight = G_getH(bannerBkg)
    bannerBkg:setOpacity(0)

    -- 底图
    --G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, 0), "ac_newYear2021_contentBg.png", CCRect(320,295,1,1), CCSizeMake(G_VisibleSizeWidth , bannerBkg:getPositionY() - self.bannerHeight), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 活动时间和领奖时间
    local timebg
    if vo and vo.acCfg and (vo.acCfg.version == 6 or vo.acCfg.version == 7 or vo.acCfg.version == 8) then 
        timebg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy), "ac_xsnd_v6_timeBg.png", {anchorCcp=ccp(0.5,1), childNum=3})
    else
        timebg =G_addSp_noPlist(self.bgLayer, "public/acXsndV2/ac_xsnd_v2_timeBg.jpg", ccp(G_VisibleSizeWidth / 2, sy ), {anchorCcp=ccp(0.5,1), childNum=3})
    end
    --local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy ), "ac_jntt_timeBg.png", CCRect(290,16,1,1), CCSizeMake(G_VisibleSizeWidth - 60 , 33), {anchorCcp=ccp(0.5,1), childNum=3} )
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, G_getH(timebg) / 2), getlocal("activity_timeLabel").." : "..acXsndVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
        local timeLb,timeLb2 = G_addAcTime(timebg, vo.st, vo.acEt, ccp(G_SW/2, timebg:getContentSize().height -5), {anchorCcp=ccp(0.5,1), type=1, fsize=22, fColor=G_attributeColor})
        timeLb:setColor(G_attributeColor)
        timeLb2:setColor(G_attributeColor)
    end

    -- i
    local infoStr = "ac_xsnd_info"
    local strKeyTb
    if vo and vo.acCfg and vo.acCfg.version == 3 then
        infoStr = "ac_xsnd_v3_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 6 then
        infoStr = "ac_xsnd_v6_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 7 then
        infoStr = "ac_xsnd_v7_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 8 then
        infoStr = "ac_xsnd_v8_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 9 then
        infoStr = "ac_xsnd_v9_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 10 then
        infoStr = "ac_xsnd_v10_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 11 then
        infoStr = "ac_xsnd_v11_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 12 then
        infoStr = "ac_xsnd_v12_info"
    end
    if vo and vo.acCfg and vo.acCfg.version == 13 then
        infoStr = "ac_xsnd_v13_info"
    end
    if vo and vo.acCfg and vo.acCfg.version >= 14 then
        infoStr = "ac_xsnd_v14_info"
    end
    if vo and vo.acCfg and vo.acCfg.version >= 15 then
        infoStr = "ac_xsnd_v14_info"
        strKeyTb = {nil, "ac_xsnd_v"..vo.version.."_info2"}
    end
    
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg)-5, G_getH(timebg)/2+25), 2, "ac_xsnd_v33_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={}})

    -- 一行说明
    -- local descLb = G_addWrapLb(bannerBkg, ccp(self.boxSp:getPositionX() + G_getW(self.boxSp) + 5, self.boxSp:getPositionY() + G_getH(self.boxSp)/2), getlocal("ac_nqct_lb1"), fontSize, G_getW(bannerBkg) - (self.boxSp:getPositionX() + G_getW(self.boxSp) + 10), {anchorCcp=ccp(0, 0), lbType="left", fColor=ccc3(255, 243, 205), childNum = 3})

    -- buff展示
    local showWidth = 313
    local showHeight = 278
    local sx = 3
    local index = 0
    local showY = G_SH - 135
    local buffList = vo.acCfg.buffList
    local buffTb = {}
    for k,v in pairs(buffList) do
        table.insert(buffTb, {key=k, cfg=v})
    end

    for i = 1, 2 do
        local bkgPic = "public/newYearImages_2021/ac_xsnd_banner_"..index..".jpg"
        if vo and vo.acCfg and vo.acCfg.version == 6 or vo and vo.acCfg and vo.acCfg.version == 7  or vo and vo.acCfg and vo.acCfg.version == 8 then 
            bkgPic = "public/newYearImages_2021/ac_xsnd_banner_v6_"..index..".jpg"
        end
        local showSp = G_addSp_noPlist(self.bgLayer, bkgPic, ccp(sx + index * (showWidth + 5), showY), {anchorCcp=ccp(0, 1), childNum=3, touchNum=4, layerNum=self.layerNum})
        --showSp:setVisible(false)
        local buffBg  = G_addScale9Sp(showSp, ccp(G_getW(showSp)/2, (G_getH(showSp) - 240)), "ac_xsnd_v2_grayBg.png", CCRect(1,1,1,1), CCSizeMake(G_getW(showSp) , G_getLS(35,35)), {anchorCcp=ccp(0.5,0)} )
        for i1 = 1, 2 do -- buff描述
            local buffIndex = (i - 1) * 2 + i1
            local buffCfg = buffTb[buffIndex].cfg
            local buffvalue = buffCfg.value * 100
            if buffCfg.bid == "b91" or buffCfg.bid == "b92" then
                buffvalue = buffCfg.value
            end
            local lbColor = i1 == 1 and G_ColorWhite or ccc3(66, 52, 49)
            local lbY = i1 == 1 and (G_getH(showSp) - 215) or (G_getH(showSp) - 250)
            local  lbX = G_getW(showSp)/2
            if vo and vo.acCfg and (vo.acCfg.version == 6 or vo.acCfg.version == 7 or vo.acCfg.version == 8) then 
                buffBg:setVisible(false)
                lbY = i1 == 1 and (G_getH(showSp) - 130) or (G_getH(showSp) - 160)
                lbX = G_getW(showSp) - 10
                lbColor = ccc3(255,255,255)
                G_addWrapLb(showSp, ccp(lbX, lbY-25), getlocal("activity_xsnd_buff_"..buffCfg.bid, {buffvalue}), fontSize, G_getW(showSp) - 10, {fColor=lbColor, anchorCcp=ccp(1, 0.5), lbType="right"})
            else
                G_addWrapLb(showSp, ccp(lbX, lbY-25), getlocal("activity_xsnd_buff_"..buffCfg.bid, {buffvalue}), fontSize, G_getW(showSp) - 10, {fColor=lbColor, anchorCcp=ccp(0.5, 0), lbType="center"})
            end
        end

        index = index + 1
    end

    local tvH = showY - showHeight - 35
    if vo and vo.acCfg and (vo.acCfg.version == 6 or vo.acCfg.version == 7 or vo.acCfg.version == 8) then 
        tvH = showY - 240
    end
    local cellH = 155
    local len=#vo.acCfg.taskList
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(G_VisibleSizeWidth, tvH), callFun, callFun2, cellH, len, {childNum = 2})
end

function acXsndDialog:tvHandler(cell,idx,cellH)
    local fontSize = G_getLS(20, 16)
    local taskIndex = idx + 1
    local vo=acXsndVoApi:getAcVo()
    local rewardCfg = FormatItem(vo.acCfg.dropReward)[1]

    -- 任务数据
    local taskCfg = acXsndVoApi:getAllTaskCfg()[taskIndex]

    -- 任务背景
    local backSprie
    local cPosY = 0
    if vo and vo.acCfg and vo.acCfg.version == 1 then
    elseif vo and vo.acCfg and (vo.acCfg.version == 2) then
        backSprie = G_addSp_noPlist(cell, "public/acXsndV2/ac_xsnd_v2_taskBg.jpg", ccp(13, cellH - 5), {anchorCcp=ccp(0, 1), childNum=1})
    elseif vo and vo.acCfg and (vo.acCfg.version == 3) then
        backSprie = G_addSp(cell, ccp(13, cellH - 5), "ac_wyjz_TextBg.png", {anchorCcp=ccp(0, 1), childNum=1})
    elseif vo and vo.acCfg and (vo.acCfg.version == 4) then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH+5), "ac_xsnd_v4_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        cPosY = 5
    elseif vo and vo.acCfg and (vo.acCfg.version == 5) then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH), "ac_frnd21_TextBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        cPosY = 5
    elseif vo and vo.acCfg and (vo.acCfg.version == 6 or vo.acCfg.version == 7) then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH), "ac_xsnd_v6_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        cPosY = 5
    elseif vo and vo.acCfg and (vo.acCfg.version >= 8) then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH), "ac_xsnd_v8_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        cPosY = 0
    end

    -- 任务名字
    local taskName = getlocal("ac_xsnd_taskName_"..taskCfg.type, {FormatNumber(taskCfg.value)})
    if taskCfg.type == "sc" then
        taskName = getlocal("ac_xsnd_taskName_"..taskCfg.type, {taskCfg.value, getlocal("alienArms_shipColor"..taskCfg.quality)})
    end
    taskName = taskName..getlocal("ac_xsnd_lb1")
    local taskNameLb = G_addWrapLb(backSprie, ccp(15, G_getH(backSprie) - 15 - cPosY), taskName, fontSize, G_getW(backSprie) - 10, {anchorCcp=ccp(0, 0.5), lbType="left", childNum = 3})

    -- 任务奖励
    local icon, iconScale = G_getItemIcon(rewardCfg, 80, true, self.layerNum)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0, 0))
    icon:setPosition(ccp(15, 15 + cPosY))
    backSprie:addChild(icon)
    if rewardCfg.type == "p" then
        G_showPropDetail2(rewardCfg.key,icon,nil,nil,self.layerNum+1,88,-326)
    end
    
    local numLabel = GetTTFLabel("x"..FormatNumber(rewardCfg.num), 20 / iconScale)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(icon:getContentSize().width - 10, 5)
    icon:addChild(numLabel, 1)
    -- 按钮
    local btnStr = getlocal("activity_heartOfIron_goto")
    local lbColor = G_ColorWhite

    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        G_goToDialog(taskCfg.type, self.layerNum + 1, true)
    end
    local btnPosX = 490 + cPosY
    local btnPosY = 55 + cPosY
    local btnItem
    local btnPic1,btnDownPic1 = "ac_xsnd_v2_btn_goto.png", "ac_xsnd_v2_btn_goto_down.png"
    local btnPic2,btnDownPic2 = "ac_xsnd_v2_btn_get.png","ac_xsnd_v2_btn_get_down.png"
    if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
        btnPic1,btnDownPic1 = "BtnOkSmall.png", "BtnOkSmall_Down.png"
        btnPic2,btnDownPic2 = "BtnRechargeSmall.png","BtnRechargeSmall_Down.png"
    end
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version >= 11) then
        btnPic1,btnDownPic1 = "newUI_btn1.png", "newUI_btn1.png"
        btnPic2,btnDownPic2 = "newUI_btn2.png","newUI_btn2.png"
    end

    btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprie:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    btnLabel:setColor(lbColor)
    backSprie:addChild(btnLabel, 1)
end

function acXsndDialog:hideMainUI()
end

function acXsndDialog:updateUI()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    if self:checkCanRefresh() == true then
        if self.tv then 
            self.tv:reloadData()
        end
    end
end

function acXsndDialog:tick()

end

function acXsndDialog:dispose()
    spriteController:removePlist("public/acXsndV2/acXsndV2.plist")
    spriteController:removeTexture("public/acXsndV2/acXsndV2.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")
    G_rp("public/acLzjs/acLzjsImages")
    G_rp("public/acFhjtb/acFhjtbImages")
    self.layerNum = nil
    self.bannerHeight = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
