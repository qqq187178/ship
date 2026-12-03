aiTroopsUpgradeDialog = smallDialog:new()
function aiTroopsUpgradeDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 600
    nc.thisH = 800
    

    return nc
end

function aiTroopsUpgradeDialog:init(layerNum, callBack, aiVo, idx)
    
    self.layerNum = layerNum+1
    self.callBack=callBack
    self.aiVo=aiVo
    self.curSidx=idx --1升级 2强化 3突破
    self.titleStr=getlocal("aiTroops_lb24")

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(self.titleStr, 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if callBack then
            callBack(self.aiVo)
        end
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function aiTroopsUpgradeDialog:initTableView()
    self.tvW=self.thisW
    self.tvH=self.thisH-50
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        if self.curSidx==1 then
            self:tvHandler(cell,idx,cellH)
        elseif self.curSidx==2 then
            self:tvHandler2(cell,idx,cellH)
        else
            self:tvHandler3(cell,idx,cellH)
        end
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(2,0), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsUpgradeDialog:initTab(cell)
    local function tabHandler(tag)
        self.curSidx=tag
        self:updateUI()
    end
    local colorGray=ccc3(211,211,211)
    local btnSy=self.tvH-9
    local btnPic= self.curSidx==1 and "ac_common_btn10.png" or "ac_common_btn9.png"
    local levelBtn=G_addBtn(cell, self.layerNum, ccp(self.tvW*0.2, btnSy), getlocal("aiTroops_lb5"), btnPic, btnPic, tabHandler, {touchNum=5, anchorCcp=ccp(0.5,1), tag=1, lbTag=101})
    tolua.cast(levelBtn:getChildByTag(101),"CCLabelTTF"):setColor(self.curSidx==1 and G_ColorWhite or colorGray)

    local btnPic2= self.curSidx==2 and "ac_common_btn10.png" or "ac_common_btn9.png"
    local strengBtn=G_addBtn(cell, self.layerNum, ccp(self.tvW*0.5, btnSy), getlocal("aiTroops_lb6"), btnPic2, btnPic2, tabHandler, {touchNum=5, anchorCcp=ccp(0.5,1), tag=2, lbTag=102})
    tolua.cast(strengBtn:getChildByTag(102),"CCLabelTTF"):setColor(self.curSidx==2 and G_ColorWhite or colorGray)

    local btnPic3= self.curSidx==3 and "ac_common_btn10.png" or "ac_common_btn9.png"
    local tpBtn=G_addBtn(cell, self.layerNum, ccp(self.tvW*0.8, btnSy), getlocal("aiTroops_lb7"), btnPic3, btnPic3, tabHandler, {touchNum=5, anchorCcp=ccp(0.5,1), tag=3, lbTag=103})
    tolua.cast(tpBtn:getChildByTag(103),"CCLabelTTF"):setColor(self.curSidx==3 and G_ColorWhite or colorGray)
end

function aiTroopsUpgradeDialog:tvHandler(cell,idx,cellH)
    self:initTab(cell)

    local tvBkg=G_addSp_noPlist(cell, "public/aiTroops/aiBkg.jpg", ccp(self.tvW*0.5-2, self.tvH-50), {anchorCcp=ccp(0.5,1)})
    tvBkg:setScaleX((self.tvW-10)/G_getW(tvBkg))
    tvBkg:setScaleY(528/G_getH(tvBkg))
    local tvBkgW=G_getW(tvBkg)
    local tvBkgH=G_getH(tvBkg)
    
    local allTb=AT_getAll()
    local aiCfg=self.aiVo.aiCfg
    local levelCfg=self.aiVo.levelList
    local strenCfg=self.aiVo.strenList
    local curLevel=self.aiVo.lv
    local lvLimit=self.aiVo.levelList.lvLimit
    local isLimit=curLevel>=lvLimit

    --top
    local sy=G_getH(tvBkg)-20
    G_addSp(tvBkg, ccp(25, sy), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    G_addLb(tvBkg, ccp(25, sy), self.aiVo.qhLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addLb(tvBkg, ccp(55, sy), G_LV()..curLevel, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(tvBkg, ccp(135, sy), self.aiVo.name, G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    G_addSp(tvBkg, ccp(self.thisW*0.4, sy-80), self.aiVo.infoIcon , {scale=0.65, anchorCcp=ccp(0.5,0.5)})

    local sx=220
    sy=sy-140
    G_addLb(tvBkg, ccp(sx, sy), G_LV()..curLevel, 22, {anchorCcp=ccp(0.5,0.5), childNum=3})
    if isLimit==true then
        G_addSp(tvBkg, ccp(sx+60, sy), "ai_max.png" , {anchorCcp=ccp(0.5,0.5)})
    else
        G_addSp(tvBkg, ccp(sx+50, sy), "ai_arrow3.png" , {anchorCcp=ccp(0.5,0.5)})
        G_addLb(tvBkg, ccp(sx+100, sy), G_LV()..(curLevel+1), 22, {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5), childNum=3})
    end

    -- property
    sy=sy-130
    local fs=G_getLS(20, 16)
    local pBkg=G_addScale9Sp(cell, ccp(8, sy), "ai_bkg3.png", CCRect(2, 2, 2, 2), CCSizeMake(self.tvW-20,320), {anchorCcp=ccp(0,0)} )
    local pW=G_getW(pBkg)
    local pH=G_getH(pBkg)
    G_addSp(pBkg, ccp(pW*0.5, pH), "ai_titleBkg.png" , {anchorCcp=ccp(0.5,1)})
    G_addLb(pBkg, ccp(pW*0.5, pH-20), getlocal("aiTroops_lb46"), G_getLS(25,22), {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5)})
    local pxTb={320, 10}
    for k,v in pairs(allTb) do
        local px=pxTb[k%2+1]
        local py=pH-math.ceil(k/2)*35-50
        local baseNum=AITroopsFleetVoApi:getCurPro(self.aiVo, v)*100
        local nextNum=AITroopsFleetVoApi:getNextPro(self.aiVo, v, self.curSidx)*100

        local nameStr=getlocal("aiTroops_lb9", {getlocal("property_"..v), baseNum})
        local nameLb=G_addLb(pBkg, ccp(px, py), nameStr, fs, {anchorCcp=ccp(0,0.5)})
        if isLimit==false then
            local addx=G_getLS(0,60)
            G_addSp(pBkg, ccp(px+120+addx, py), "ai_arrow2.png" , {anchorCcp=ccp(0,0.5)})
            local addStr=tostring(nextNum).."%"
            local addLb=G_addLb(pBkg, ccp(px+138+addx, py), addStr, fs, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
        end
    end

   
    -- mid
    local needItem=FormatItem(aiTroopsCfg.lvUpProp[1].r)[1]
    local showStr=getlocal("aiTroops_lb47",{self.aiVo.aiCfg.needLv})
    if isLimit==true then
        showStr=getlocal("aiTroops_lb49")
    end
    if self.aiVo.aiCfg.needLv == nil then
        showStr = ""
    end
    G_addWrapLb(pBkg, ccp(pW*0.5, 100), showStr, G_getLS(22,18), self.tvW-20, {childNum=5, fColor=G_ColorGreen, anchorCcp=ccp(0.5,0.5), lbType="center"})
    local hasNum=aiTroopsVoApi:getAiNum(needItem.key)
    local hasLb=G_addLb(pBkg, ccp(pW*0.5-30, 35), getlocal("aiTroops_lb27", {FormatNumber(hasNum)}), G_getLS(22,18), {childNum=5, fColor=G_ColorGreen, anchorCcp=ccp(0.5,0.5)})
    G_addItem(pBkg, self.layerNum, ccp(pW*0.5+G_getW(hasLb)*0.5+5, 35), 50, needItem, {isNoBg=true, anchorCcp=ccp(0,0.5), touchNum=5})

    if isLimit==true then
        return
    end
    -- btn
    local levelCostCfg=aiTroopsCfg.lelvelExp[1]
    local costOne=levelCostCfg[self.aiVo.lv]
    local canLv=hasNum>=costOne
    local fColor=canLv and G_ColorWhite or G_ColorRed

    local bcfg=G_getAiBuff("b2")
    if bcfg and bcfg.cfg and bcfg.lastNum>0 then
        if self.aiVo.lv<bcfg.cfg.lv and bcfg.cfg.buffLimit-bcfg.useNum>0 then
            costOne=math.ceil(costOne*(1-bcfg.cfg.param))
        end
    end

    G_addItem(cell, self.layerNum, ccp(self.tvW*0.25, 80), 50, needItem, {isNoBg=true, anchorCcp=ccp(1,0.5), touchNum=5})
    G_addLb(cell, ccp(self.tvW*0.25, 80), FormatNumber(costOne), 22, {fColor=fColor, anchorCcp=ccp(0,0.5)})
    local function levelFun(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                G_log("old....lv, qhlv, quality", self.aiVo.lv, self.aiVo.qhLv, self.aiVo.quality)
                for k,v in pairs(sData.data.aitroop.troops) do
                    if k==self.aiVo.aid then
                        self.aiVo=aiVo:new(k, v)
                    end
                end
                G_log("new....lv, qhlv, quality", self.aiVo.lv, self.aiVo.qhLv, self.aiVo.quality)

                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb18"),30)
                self:updateUI()

                self:playUpEff(cell, 1)
            end
        end
        socketHelper:aitroop_upgrade(aiCfg.aid, tag, realSwitchSubTab)
    end
    G_addBtn(cell, self.layerNum, ccp(self.tvW*0.25,15), getlocal("aiTroops_lb48", {1}), "ac_common_btn7.png", "ac_common_btn8.png", levelFun, {enabled=canLv, touchNum=5, anchorCcp=ccp(0.5,0), tag=1})
    
    
    local lvLimit=self.aiVo.levelList.lvLimit
    local lvCur=self.aiVo.lv
    local upLv=0
    local costExp=0
    local lix=0
    for i=self.aiVo.lv,#levelCostCfg do
        if hasNum>costExp+levelCostCfg[i] then
            local addExp=levelCostCfg[i]
            if bcfg and bcfg.cfg and bcfg.lastNum>lix then
                if i<bcfg.cfg.lv and bcfg.cfg.buffLimit-bcfg.useNum>0 then
                    addExp=math.ceil(addExp*(1-bcfg.cfg.param))
                    lix=lix+1
                end
            end
            costExp=costExp+addExp
            upLv=upLv+1
        end
    end
    
    upLv=math.max(math.min(lvLimit-lvCur, upLv),1)
    local costAll=costExp==0 and costOne or costExp
    local canLv=hasNum>=costAll
    local fColor=canLv and G_ColorWhite or G_ColorRed
    G_addItem(cell, self.layerNum, ccp(self.tvW*0.75, 80), 50, needItem, {isNoBg=true, anchorCcp=ccp(1,0.5), touchNum=5})
    G_addLb(cell, ccp(self.tvW*0.75, 80), FormatNumber(costAll), 22, {fColor=fColor, anchorCcp=ccp(0,0.5)})
    G_addBtn(cell, self.layerNum, ccp(self.tvW*0.75,15), getlocal("aiTroops_lb48", {upLv}), "ac_common_btn7.png", "ac_common_btn8.png", levelFun, {enabled=canLv, touchNum=5, anchorCcp=ccp(0.5,0), tag=upLv})
end

function aiTroopsUpgradeDialog:tvHandler2(cell,idx,cellH)
    self:initTab(cell)

    local tvBkg=G_addSp_noPlist(cell, "public/aiTroops/aiBkg.jpg", ccp(self.tvW*0.5-2, self.tvH-50), {anchorCcp=ccp(0.5,1)})
    tvBkg:setScaleX((self.tvW-10)/G_getW(tvBkg))
    tvBkg:setScaleY(528/G_getH(tvBkg))
    
    local allTb=AT_getAll()
    local aiCfg=self.aiVo.aiCfg
    local levelCfg=self.aiVo.levelList
    local strenCfg=self.aiVo.strenList
    local curLevel=self.aiVo.qhLv
    local lvLimit=self.aiVo.strenList.strenLimit
    local isLimit=curLevel>=lvLimit

    --top
    local sy=G_getH(tvBkg)-20
    G_addSp(tvBkg, ccp(25, sy), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    G_addLb(tvBkg, ccp(25, sy), curLevel, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addLb(tvBkg, ccp(55, sy), G_LV()..self.aiVo.lv, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(tvBkg, ccp(135, sy), self.aiVo.name, G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    G_addSp(tvBkg, ccp(self.thisW*0.4, sy-80), self.aiVo.infoIcon , {scale=0.65, anchorCcp=ccp(0.5,0.5)})

    local sx=220
    sy=sy-140
    G_addLb(tvBkg, ccp(sx, sy), G_LV()..curLevel, 22, {anchorCcp=ccp(0.5,0.5), childNum=3})
    if isLimit==true then
        G_addSp(tvBkg, ccp(sx+60, sy), "ai_max.png" , {anchorCcp=ccp(0.5,0.5)})
    else
        G_addSp(tvBkg, ccp(sx+50, sy), "ai_arrow3.png" , {anchorCcp=ccp(0.5,0.5)})
        G_addLb(tvBkg, ccp(sx+100, sy), G_LV()..(curLevel+1), 22, {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5), childNum=3})
    end

    -- property
    sy=isLimit and sy-130 or sy-180
    local fs=G_getLS(20, 16)
    local pBkg=G_addScale9Sp(cell, ccp(8, sy), "ai_bkg3.png", CCRect(2, 2, 2, 2), CCSizeMake(self.tvW-20,isLimit and 320 or 370), {anchorCcp=ccp(0,0)} )
    local pW=G_getW(pBkg)
    local pH=G_getH(pBkg)
    G_addSp(pBkg, ccp(pW*0.5, pH), "ai_titleBkg.png" , {anchorCcp=ccp(0.5,1)})
    G_addLb(pBkg, ccp(pW*0.5, pH-20), getlocal("aiTroops_lb46"), G_getLS(25,22), {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5)})
    local pxTb={320, 10}
    for k,v in pairs(allTb) do
        local px=pxTb[k%2+1]
        local py=pH-math.ceil(k/2)*35-20
        local baseNum=AITroopsFleetVoApi:getCurPro(self.aiVo, v)*100
        local nextNum=AITroopsFleetVoApi:getNextPro(self.aiVo, v, self.curSidx)*100

        local nameStr=getlocal("aiTroops_lb9", {getlocal("property_"..v), baseNum})
        local nameLb=G_addLb(pBkg, ccp(px, py), nameStr, fs, {anchorCcp=ccp(0,0.5)})
        if isLimit==false then
            local addx=G_getLS(0,60)
            G_addSp(pBkg, ccp(px+120+addx, py), "ai_arrow2.png" , {anchorCcp=ccp(0,0.5)})
            local addStr=tostring(nextNum).."%"
            local addLb=G_addLb(pBkg, ccp(px+138+addx, py), addStr, fs, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
        end
    end

   
    -- mid
    local needItem=FormatItem(aiTroopsCfg.lvUpProp[1].r)[1]
    local showStr=getlocal("aiTroops_lb50",{self.aiVo.aiCfg.needLv})
    if isLimit==true then
        showStr=getlocal("aiTroops_lb49")
    end

    local sy=isLimit and 60 or 210
    local tipLb=G_addLb(pBkg, ccp(pW*0.35, sy), showStr, G_getLS(22,18), {fColor=G_ColorGreen, anchorCcp=ccp(0.5,0.5)})

    local sx=pW*0.35+G_getW(tipLb)*0.5+30
    G_addLb(pBkg, ccp(sx, sy), G_LV()..curLevel, 22, {anchorCcp=ccp(0.5,0.5), childNum=3})
    if isLimit==true then
        G_addSp(pBkg, ccp(sx+60, sy), "ai_max.png" , {anchorCcp=ccp(0.5,0.5)})
        return
    else
        G_addSp(pBkg, ccp(sx+50, sy), "ai_arrow3.png" , {anchorCcp=ccp(0.5,0.5)})
        G_addLb(pBkg, ccp(sx+100, sy), G_LV()..(curLevel+1), 22, {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5), childNum=3})
    end

     if isLimit==false then
        local sy=180
        local showStr=getlocal("aiTroops_lb102",{self.aiVo.aiCfg.needLv})
        local tipLb=G_addLb(pBkg, ccp(pW*0.35, sy), showStr, G_getLS(22,18), {fColor=G_ColorGreen, anchorCcp=ccp(0.5,0.5)})

        local curNum,nextNum
        local sx=pW*0.35+G_getW(tipLb)*0.5+30
        local acg=self.aiVo.defSkillCfg.percent
        if acg then
            curNum=(self.aiVo.qhLv==0 and 0 or (self.aiVo.defSkillCfg.percent[self.aiVo.qhLv][1]*100)).."%"
            nextNum=(self.aiVo.defSkillCfg.percent[self.aiVo.qhLv+1][1]*100).."%"
        else
            curNum=self.aiVo.qhLv==0 and 0 or FormatNumber(self.aiVo.defSkillCfg.value[self.aiVo.qhLv][1])
            nextNum=FormatNumber(self.aiVo.defSkillCfg.value[self.aiVo.qhLv+1][1])
        end
        
        G_addLb(pBkg, ccp(sx, sy), curNum, 22, {anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addSp(pBkg, ccp(sx+50, sy), "ai_arrow3.png" , {anchorCcp=ccp(0.5,0.5)})
        G_addLb(pBkg, ccp(sx+100, sy), nextNum, 22, {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5), childNum=3})
    end

    -- btn
    local hasNum=aiTroopsVoApi:getAiNum(needItem.key)
    sy=sy-30
    G_addSp(pBkg, ccp(pW*0.5, sy-30), "ai_titleBkg.png" , {anchorCcp=ccp(0.5,1)})
    G_addLb(pBkg, ccp(pW*0.5, sy-50), getlocal("aiTroops_lb51"), G_getLS(25,22), {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5)})

    local nBkg=G_addScale9Sp(cell, ccp(10, 10), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(self.tvW-20,sy), {anchorCcp=ccp(0,0)} )
    local nBkgW=G_getW(nBkg)
    local needTb=FormatItem(strenCfg.strenNeed[curLevel+1])

    local itemW1=80
    local midW1=50
    local len1=#needTb
    local sx=G_getCenterSx(nBkgW, itemW1, len1, midW1)
    local isOk=true
    for k,v in pairs(needTb) do
        local hasNum=aiTroopsVoApi:getAiNum(v.key)
        local showNumStr=FormatNumber(hasNum).."/"..FormatNumber(v.num)
        local lbColor
        if hasNum<v.num then
            lbColor=G_ColorRed
            isOk=false
        end
        G_addItem(nBkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1),165), itemW1, v, {anchorCcp=ccp(0.5,0.5), touchNum=5})
        G_addLb(nBkg, ccp(sx+(k-1)*(itemW1+midW1),110), showNumStr, 20, {fColor=lbColor, anchorCcp=ccp(0.5,0.5)})
    end

    local function upgradeFun( ... )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                G_log("old....lv, qhlv, quality", self.aiVo.lv, self.aiVo.qhLv, self.aiVo.quality)
                for k,v in pairs(sData.data.aitroop.troops) do
                    if k==self.aiVo.aid then
                        self.aiVo=aiVo:new(k, v)
                    end
                end
                G_log("new....lv, qhlv, quality", self.aiVo.lv, self.aiVo.qhLv, self.aiVo.quality)

                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb19"),30)
                self:updateUI()
                self:playUpEff(cell, 2)
            end
        end
        
        if self.aiVo.qhLv>=self.aiVo.aiCfg.strenLimit[2] then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb77"),30)
        elseif isOk==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb22"),30)
        else
            socketHelper:aitroop_aistren(aiCfg.aid, 1, realSwitchSubTab)
        end
    end
    G_addBtn(nBkg, self.layerNum, ccp(nBkgW*0.5,10), getlocal("upgrade"), "ac_common_btn7.png", "ac_common_btn8.png", upgradeFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
end

function aiTroopsUpgradeDialog:tvHandler3(cell,idx,cellH)
    self:initTab(cell)

    local allTb=AT_getAll()
    local aiCfg=self.aiVo.aiCfg
    local levelCfg=self.aiVo.levelList
    local strenCfg=self.aiVo.strenList
    local curLevel=self.aiVo.qhLv
    local lvLimit=self.aiVo.strenList.strenLimit
    local isLimit=self.aiVo.id%10==5

    local bkgStr=isLimit==true and "aiBkg.jpg" or "aiBkg2.jpg"
    local tvBkg=G_addSp_noPlist(cell, "public/aiTroops/"..bkgStr, ccp(self.tvW*0.5-2, self.tvH-50), {anchorCcp=ccp(0.5,1)})
    tvBkg:setScaleX((self.tvW-10)/G_getW(tvBkg))
    tvBkg:setScaleY(528/G_getH(tvBkg))

    --top
    local sy=G_getH(tvBkg)-20
    G_addSp(tvBkg, ccp(25, sy), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    G_addLb(tvBkg, ccp(25, sy), self.aiVo.qhLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addLb(tvBkg, ccp(55, sy), G_LV()..self.aiVo.lv, 22, {anchorCcp=ccp(0,0.5)})
    G_addLb(tvBkg, ccp(135, sy), self.aiVo.name, G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    if isLimit==true then
        G_addSp(tvBkg, ccp(self.thisW*0.4, sy-90), self.aiVo.infoIcon , {scale=0.65, anchorCcp=ccp(0.5,0.5)})
    else
        G_addSp(tvBkg, ccp(self.thisW*0.21, sy-100), "ai_tp_bkg"..self.aiVo.aiCfg.quality..".jpg" , {scale=1, anchorCcp=ccp(0.5,0.5)})
        G_addSp(tvBkg, ccp(self.thisW*0.21, sy-100), self.aiVo.icon , {scale=1, anchorCcp=ccp(0.5,0.5)})
        -- G_addLb(tvBkg, ccp(self.thisW*0.2, sy-135), getlocal("aiTroops_lb68"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
        
        local nextIcon=aiVo:new(self.aiVo.aiCfg.nextId, {}).icon
        G_addSp(tvBkg, ccp(self.thisW*0.66, sy-100), "ai_tp_bkg"..(self.aiVo.aiCfg.quality+1)..".jpg" , {scale=1, anchorCcp=ccp(0.5,0.5)})
        G_addSp(tvBkg, ccp(self.thisW*0.66, sy-100), nextIcon , {scale=1, anchorCcp=ccp(0.5,0.5)})
        -- G_addLb(tvBkg, ccp(self.thisW*0.65, sy-135), getlocal("aiTroops_lb69"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

        -- G_addSp(tvBkg, ccp(self.thisW*0.43, sy-90), "ai_arrow4.png" , {anchorCcp=ccp(0.5,0.5)})
        self:playArrow(tvBkg, self.thisW*0.38, sy-95)
    end

    -- property
    sy=isLimit and sy-270 or sy-320
    local fs=G_getLS(20, 16)
    local pBkg=G_addScale9Sp(cell, ccp(8, sy), "ai_bkg3.png", CCRect(2, 2, 2, 2), CCSizeMake(self.tvW-20, isLimit and 320 or 370), {anchorCcp=ccp(0,0)} )
    local pW=G_getW(pBkg)
    local pH=G_getH(pBkg)
    G_addSp(pBkg, ccp(pW*0.5, pH), "ai_titleBkg.png" , {anchorCcp=ccp(0.5,1)})
    G_addLb(pBkg, ccp(pW*0.5, pH-20), getlocal("aiTroops_lb46"), G_getLS(25,22), {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5)})
    local pxTb={320, 10}
    for k,v in pairs(allTb) do
        local px=pxTb[k%2+1]
        local py=pH-math.ceil(k/2)*35-50
        local baseNum=AITroopsFleetVoApi:getCurPro(self.aiVo, v)*100
        local nextNum=AITroopsFleetVoApi:getNextPro(self.aiVo, v, self.curSidx)*100

        local nameStr=getlocal("aiTroops_lb9", {getlocal("property_"..v), baseNum})
        local nameLb=G_addLb(pBkg, ccp(px, py), nameStr, fs, {anchorCcp=ccp(0,0.5)})
        if isLimit==false then
            local addx=G_getLS(0,60)
            G_addSp(pBkg, ccp(px+120+addx, py), "ai_arrow2.png" , {anchorCcp=ccp(0,0.5)})
            local addStr=tostring(nextNum).."%"
            local addLb=G_addLb(pBkg, ccp(px+138+addx, py), addStr, fs, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
        end
    end

    -- mid
    local needItem=FormatItem(aiTroopsCfg.lvUpProp[1].r)[1]
    if isLimit==true then
        G_addLb(pBkg, ccp(pW*0.5, 70), getlocal("aiTroops_lb49"), G_getLS(22,18), {fColor=G_ColorGreen, anchorCcp=ccp(0.5,0.5)})
        return
    end
    -- btn
    local hasNum=aiTroopsVoApi:getAiNum(needItem.key)
    sy=190
    G_addSp(pBkg, ccp(pW*0.5, sy), "ai_titleBkg.png" , {anchorCcp=ccp(0.5,1)})
    G_addLb(pBkg, ccp(pW*0.5, sy-20), getlocal("aiTroops_lb51"), G_getLS(25,22), {fColor=G_ColorYellow, anchorCcp=ccp(0.5,0.5)})

    local nBkg=G_addScale9Sp(cell, ccp(10, 10), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(self.tvW-20,sy), {anchorCcp=ccp(0,0)} )
    local nBkgW=G_getW(nBkg)
    local needTb=FormatItem(aiCfg.tupoNeed)

    local itemW1=80
    local midW1=50
    local len1=#needTb
    local sx=G_getCenterSx(nBkgW, itemW1, len1, midW1)
    local isOk=true
    for k,v in pairs(needTb) do
        local hasNum=aiTroopsVoApi:getAiNum(v.key)
        local showNumStr=FormatNumber(hasNum).."/"..FormatNumber(v.num)
        local lbColor
        if hasNum<v.num then
            lbColor=G_ColorRed
            isOk=false
        end
        G_addItem(nBkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1),165), itemW1, v, {anchorCcp=ccp(0.5,0.5), touchNum=5})
        G_addLb(nBkg, ccp(sx+(k-1)*(itemW1+midW1),110), showNumStr, 20, {fColor=lbColor, anchorCcp=ccp(0.5,0.5)})
    end

    local function tupoFun( ... )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                AITroopsFleetVoApi:updateVo(sData.data)

                G_log("old....lv, qhlv, aid", self.aiVo.lv, self.aiVo.qhLv, self.aiVo.aid)
                for k,v in pairs(sData.data.aitroop.troops) do
                    G_log("a.b.c..", k, "a"..(self.aiVo.id+1))
                    if k=="a"..(self.aiVo.id+1) then
                        self.aiVo=aiVo:new(k, v)
                    end
                end
                G_log("new....lv, qhlv, aid", self.aiVo.lv, self.aiVo.qhLv, self.aiVo.aid)

                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb20"),30)
                self:updateUI()
                self:playUpEff(cell, 3)
            end
        end
        if isOk==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb22"),30)
        elseif self.aiVo.aiCfg.needLv>self.aiVo.lv then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb64"),30)
        else
            socketHelper:aitroop_break(aiCfg.aid, realSwitchSubTab)
        end
    end
    G_addBtn(nBkg, self.layerNum, ccp(nBkgW*0.5,10), getlocal("breakthrough"), "ac_common_btn7.png", "ac_common_btn8.png", tupoFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
end

function aiTroopsUpgradeDialog:playArrow(parent, sx, sy)
    self.mvTb={}
    local startX=sx
    for i=1,3 do
        self.mvTb[i]={}
        local sp1=CCSprite:createWithSpriteFrameName("accessoryArrow1.png")
        sp1:setPosition(startX + (i - 1)*36,sy)
        parent:addChild(sp1)
        self.mvTb[i][1]=sp1
        local sp2=CCSprite:createWithSpriteFrameName("accessoryArrow2.png")
        sp2:setOpacity(0)
        sp2:setPosition(startX + (i - 1)*36,sy)
        parent:addChild(sp2)
        self.mvTb[i][2]=sp2
    end
    self.actionSp=0
    local function onActionEnd()
        self.actionSp=self.actionSp + 1
        if(self.actionSp>3)then
            self.actionSp=1
        end
        local fadeOut=CCFadeOut:create(0.5)
        local delay=CCDelayTime:create(0.5)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeIn:create(0.5)
        local acArr2=CCArray:create()
        acArr2:addObject(fadeIn)
        acArr2:addObject(delay)
        acArr2:addObject(fadeOut)
        local seq2=CCSequence:create(acArr2)
        self.mvTb[self.actionSp][2]:runAction(seq2)
        local acArr=CCArray:create()
        acArr:addObject(fadeOut)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeIn)
        local seq=CCSequence:create(acArr)
        self.mvTb[self.actionSp][1]:runAction(seq)
    end
    onActionEnd()
end

function aiTroopsUpgradeDialog:playUpEff(parent, idx)
    local sx=self.tvW*0.5
    local sy=self.thisH-330
    local parent=self.bgLayer
    local sp=G_addSp(parent, ccp(sx, sy), "ai_tp_bkg.png" , {anchorCcp=ccp(0.5,0.5), childNum=10})
    local showStr=getlocal("aiTroops_lb"..(17+idx))
    local lb=G_addLb(sp, ccp(G_getW(sp)*0.5, G_getH(sp)*0.5), showStr, G_getLS(30,22), {anchorCcp=ccp(0.5,0.5)})
    E_fadeIn(sp, 0.5, nil)
    E_fadeIn(lb, 0.5, nil)

    G_addOneEff(parent, ccp(sx, sy), 10, "ai_level_eff", {childNum=12, delay=0.07, isOne=true, scale=2})

    local function hideFun( ... )
        E_fadeOut(sp, 0.5, nil)
        E_fadeOut(lb, 0.5, nil)
    end
    E_dealyFun(sp, 1.5, hideFun)
end

function aiTroopsUpgradeDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        if G_checkCanRrefreshAfterRequest(self) == false then
            do return end
        end
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsUpgradeDialog:dispose()
    self.thisW = nil
    self.thisH = nil
end
