aiTroopsInfoDialog= smallDialog:new()

function aiTroopsInfoDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    nc.thisW = G_SW
    nc.thisH = G_SH
    return nc
end 

function aiTroopsInfoDialog:init(layerNum, callBack, aiVo)
    self.layerNum = layerNum+1
    self.callBack=callBack
    self.aiVo=aiVo

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    local bgPic = G_getPanelBgPicName("panelBg.png",params)
    local bgRect = G_getPanelBgRect(CCRect(168, 86, 10, 10),params)

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName(bgPic, bgRect, function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal(aiVo.name), 25)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.thisW/2, self.thisH-40))
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.callBack then
            self.callBack(self.aiVo)
        end
        return self:close()
    end
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
    local closeBtnItem = GetButtonItem(btnPic1,btnPic2,btnPic2, close)
    closeBtnItem:setAnchorPoint(ccp(0,0))
    closeBtnItem:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width+5,self.thisH-closeBtnItem:getContentSize().height))


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function aiTroopsInfoDialog:initTableView()
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-120), 7, "aitroops_aiInfo_info",{childNum=3, touchNum=5, scale=0.8, anchorCcp=ccp(0.5,0.5),paramTb={{},{50},{25},{getlocal("serverCompetition_ship_color_2")},{25},{25}}})

    self.tvW=G_SW
    self.tvH=G_SH-80
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), nil, CCSizeMake(self.tvW, self.tvH-25), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsInfoDialog:tvHandler(cell,idx,cellH)
    local bkg = G_addSp_noPlist(cell, "public/aiTroops/ai_bkg"..self.aiVo.aiCfg.quality..".jpg", ccp(self.tvW*0.5,self.tvH), {anchorCcp=ccp(0.5,1)})
    G_addSp(bkg, ccp(G_getW(bkg)*0.5, 0), "ai_title_line.png" , {anchorCcp=ccp(0.5,0)})
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local shipx=180
    local shipy=180

    -- 还原按钮
    local function resetFun()
        if aiTroopsGuideMgr.isGuiding then
        else
            local function resetCallFun(aiVo, needRefresh)
                if aiVo then
                    self.aiVo=aiVo
                end
                if self.callBack and needRefresh then
                    self.callBack(self.aiVo)
                end
                -- self:updateUI()
                self:close()
            end
            local sd=aiTroopsResetDialog:new()
            sd:init(self.layerNum, resetCallFun, self.aiVo)
        end
    end
    local resetBtn=G_addBtn(bkg, self.layerNum, ccp(shipx, 70), getlocal("superEquip_revert_btn"), "ac_common_btn17.png", "ac_common_btn18.png", resetFun, {anchorCcp=ccp(0.5, 1)})

    if self.aiVo.qhLv <= 0 and self.aiVo.lv <= 1 and self.aiVo.aiCfg.quality <= 1 then -- 如果AI部队本身就是绿色1级的话还原按钮就不显示
        resetBtn:setEnabled(false)
        resetBtn:setVisible(false)
        shipy = 160
    end

    G_addSp(bkg, ccp(shipx,shipy), self.aiVo.infoIcon , {scale=0.7,anchorCcp=ccp(0.5,0.5)})
    G_addOneEff(bkg, ccp(shipx,shipy+20), 10, "ai_ship_light", {scale=1.42, delay=0.1})

    local cfg=aiTroopsCfg.aiList[self.aiVo.aid]
    local infoTb=AT_getCfgById(nil, cfg.aid)
    -- local bkg=G_addSp(cell, ccp(20,self.tvH-200), "xxl_p_itemBkg"..cfg.quality..".png" , {})
    G_addSp(bkg, ccp(25, bkgH-25), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    G_addLb(bkg, ccp(25, bkgH-25), self.aiVo.qhLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addLb(bkg, ccp(55, bkgH-25), G_LV()..self.aiVo.lv, 22, {anchorCcp=ccp(0,0.5)})

    -- G_addWrapLb(bkg, ccp(bkgW*0.5, bkgH-60), self.aiVo.name, G_getLS(22,18), bkgW-10, {fColor=G_ColorYellow,anchorCcp=ccp(0.5,0.5)})
    G_addLb(bkg, ccp(10, bkgH-80), getlocal("alliance_boss_degree", {self.aiVo:getQD()}), 20, {anchorCcp=ccp(0,0.5)})

    -- G_addInfoBtn(bkg, self.layerNum, ccp(bkgW-35, bkgH-35), 3, "best_ai_info_",{touchNum=5, scale=0.8})
    -- pro
    local allTb=AT_getAll()
    for k,v in pairs(allTb) do
        self:getPro(cell, k, v)
    end
    -- btn
    local btnY=G_SH-490
    local function callFun(aiVo)
        self.aiVo=aiVo
        self:updateUI()
    end
    local function showUpgrade(idx)
        if aiTroopsGuideMgr.isGuiding then
        else
            local sd=aiTroopsUpgradeDialog:new()
            sd:init(self.layerNum, callFun, self.aiVo, idx)
        end
    end
    local function levelFun()
        print("level")
        showUpgrade(1)
    end
    local levelBtn=G_addBtn(cell, self.layerNum, ccp(140, btnY), getlocal("aiTroops_lb5"), "ai_skill_btn2.png", "ai_skill_btn.png", levelFun, {anchorCcp=ccp(0.5,0)})
    -- levelBtn:setEnabled(self.aiVo:isMax(1)==false)

    local function strengFun()
        print("strengFun")
        showUpgrade(2)
    end
    local strengBtn=G_addBtn(cell, self.layerNum, ccp(320, btnY), getlocal("aiTroops_lb6"), "ai_skill_btn2.png", "ai_skill_btn.png", strengFun, {anchorCcp=ccp(0.5,0)})
    -- strengBtn:setEnabled(self.aiVo:isMax(2)==false)

    local function tpFun()
        print("tpFun")
        showUpgrade(3)
    end
    local tpBtn=G_addBtn(cell, self.layerNum, ccp(500, btnY), getlocal("aiTroops_lb7"), "ai_skill_btn2.png", "ai_skill_btn.png", tpFun, {anchorCcp=ccp(0.5,0)})
    -- tpBtn:setEnabled(self.aiVo:isMax(3)==false and self.aiVo.aiCfg.needLv<=self.aiVo.lv)

    local bkgH=160
    local sy=btnY-bkgH
    self:getSkillCard(cell, 0, bkgH, sy) --默认技能
    sy=sy-bkgH
    if self.aiVo.skillId~=0 then
        self:getSkillCard(cell,1,bkgH, sy) --特殊技能
    else
        self:getSkillCardLock(cell,1,bkgH, sy) --还未解锁技能
    end

    local msy=sy-5
    local bkgH=120
    local jbTb=self.aiVo:getJBData()
    local totalH=math.max(#jbTb*bkgH+80, 320)
    local moveSp=G_addScale9Sp(cell, ccp(10,msy), "ai_jb_bkg.png", CCRect(50,60,1,1), CCSizeMake(self.tvW-20, totalH), {anchorCcp=ccp(0,1)} )
    local mw=G_getW(moveSp)
    local mh=totalH
    G_addLb(moveSp, ccp(mw*0.5, mh-10), getlocal("aiTroops_lb23"), 22, {anchorCcp=ccp(0.5,1)})
    local sy=totalH-50
    for k,v in pairs(jbTb) do
        self:getJbCard(moveSp, jbTb[k], bkgH, sy) --羁绊
        sy=sy-bkgH
    end
    if #jbTb<1 then
        G_addWrapLb(moveSp, ccp(mw*0.5, mh-G_is5x(150,60)), getlocal("aiTroops_lb78"), G_getLS(22,16), mw-30, {lbType="center", anchorCcp=ccp(0.5,1)})
    end

    if msy-320<0 and #jbTb>0 then
        local upBtn
        local downBtn
        local function upFun()
            upBtn:setVisible(false)
            downBtn:setVisible(true)
            moveSp:setPosition(ccp(10, totalH))
        end
        upBtn=G_addBtn(cell, self.layerNum, ccp(self.tvW*0.5, 20), "", "ai_jb_arrow_up.png", "ai_jb_arrow_up.png", upFun, {anchorCcp=ccp(0.5,0), childNum=10, touchNum=5})
        local function downFun()
            upBtn:setVisible(true)
            downBtn:setVisible(false)
            moveSp:setPosition(ccp(10, msy))
        end
        downBtn=G_addBtn(cell, self.layerNum, ccp(self.tvW*0.5, 20), "", "ai_jb_arrow_down.png", "ai_jb_arrow_down.png", downFun, {anchorCcp=ccp(0.5,0), childNum=10, touchNum=5})
        downBtn:setVisible(false)
    end
end

function aiTroopsInfoDialog:getPro(cell, idx, pName)
    local sx=360
    local sy=G_SH-135
    local bkgH=40
    local bkg=G_addScale9Sp(cell, ccp(sx, sy-bkgH*idx), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW-sx-10,bkgH), {anchorCcp=ccp(0,0), opacity=0} )
    local icon=G_addSp(bkg, ccp(0,bkgH*0.5), "ai_skill_icon_"..pName..".png", {anchorCcp=ccp(0,0.5), scale=1})
    
    local baseNum=AITroopsFleetVoApi:getCurPro(self.aiVo, pName)*100
    local nameStr=getlocal("aiTroops_lb9", {getlocal("property_"..pName), baseNum})
    local nameLb=G_addLb(bkg, ccp(50, 20), nameStr, 16, {fColor=G_ColorGreen, anchorCcp=ccp(0,0)})

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ai_skill_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(baseNum/aiTroopsCfg.maxValue);
    loadingProgress:setPosition(50, 12);
    bkg:addChild(loadingProgress,5)

    local loadingBg = CCSprite:createWithSpriteFrameName("ai_skill_proBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(50, 12);
    bkg:addChild(loadingBg,4);

end

function aiTroopsInfoDialog:getSkillCardLock(cell,idx,cellH,sy)
    local bkg=G_addScale9Sp(cell, ccp(10, sy), "ai_bkg4.png", CCRect(16,60,1,1), CCSizeMake(G_SW-20,cellH-5), {anchorCcp=ccp(0,0)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(10,bkgH*0.4), "ai_tab1_wenhao.png", {scale=1.2, anchorCcp=ccp(0,0.5)})
    local lockLb=G_addLb(bkg, ccp(10, bkgH-30), getlocal("aiTroops_lb66"), 20, {anchorCcp=ccp(0,0.5)})
    G_addLb(bkg, ccp(15+G_getW(lockLb), bkgH-30), getlocal("aiTroops_lb67"), 20, {fColor=G_ColorRed,anchorCcp=ccp(0,0.5)})
    G_addWrapLb(bkg, ccp(120, bkgH*0.4), getlocal("aiTroops_lb92"), G_getLS(20,16), bkgW-300, {fColor=G_ColorRed, anchorCcp=ccp(0,0.5)})
    
    -- G_addScale9Sp(cell, ccp(10, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,0), opacity=120} )
    return bkg
end

function aiTroopsInfoDialog:getSkillCardLock2(cell,idx,cellH,sy)
    local bkg=G_addScale9Sp(cell, ccp(10, sy), "ai_bkg4.png", CCRect(16,60,1,1), CCSizeMake(G_SW-20,cellH-5), {anchorCcp=ccp(0,0)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(10,bkgH*0.4), "ai_tab1_wenhao.png", {scale=1.2, anchorCcp=ccp(0,0.5)})
    local lockLb=G_addLb(bkg, ccp(10, bkgH-30), getlocal("aitroops_skillName"), 20, {anchorCcp=ccp(0,0.5)})
    G_addLb(bkg, ccp(15+G_getW(lockLb), bkgH-30), getlocal("aiTroops_lb67"), 20, {fColor=G_ColorRed,anchorCcp=ccp(0,0.5)})
    G_addWrapLb(bkg, ccp(120, bkgH*0.4), getlocal("aiTroops_lb73"), G_getLS(20,16), bkgW-300, {fColor=G_ColorRed, anchorCcp=ccp(0,0.5)})
    
    -- G_addScale9Sp(cell, ccp(10, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,0), opacity=120} )
    return bkg
end

function aiTroopsInfoDialog:getSkillCard(cell,idx,cellH,sy)
    local skillInfo=self.aiVo:getSkillData(idx)
    local skillLevel=skillInfo.lv
    local skillId=skillInfo.skillId
    local skillName=skillInfo.name
    local skillDesc=skillInfo.desc
    if skillLevel==-1 then
        self:getSkillCardLock2(cell,idx,cellH,sy)
        do return end
    end

    local bkg=G_addScale9Sp(cell, ccp(10, sy), "ai_bkg4.png", CCRect(16,60,1,1), CCSizeMake(G_SW-20,cellH-5), {anchorCcp=ccp(0,0)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(20,bkgH*0.4), G_iconBgTb[skillInfo.quality], {scale=0.8, anchorCcp=ccp(0,0.5)})
    local icon=G_addSp(bkg, ccp(10,bkgH*0.4), skillInfo.cfg.icon, {anchorCcp=ccp(0,0.5)})
    local nameLb=G_addWrapLb(bkg, ccp(10, bkgH-30), skillName, G_getLS(20,16), bkgW-10, {fColor=G_ColorAiTb[skillInfo.quality], anchorCcp=ccp(0,0.5)})
    local descLb=G_addWrapLb(bkg, ccp(120, bkgH*0.4), skillDesc, G_getLS(20,16), bkgW-300, {anchorCcp=ccp(0,0.5)})
    local function callFun(aiVo)
        self.aiVo=aiVo
        self:updateUI()
    end
    local function xilianFun()
        local sd=aiTroopsXiLianDialog:new()
        sd:init(self.layerNum, callFun, self.aiVo)
    end
    if idx==1 then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, cellH*0.5), getlocal("aiTroops_lb8"), "ac_common_btn5.png", "ac_common_btn6.png", xilianFun, {anchorCcp=ccp(1,0.5)})
    end

    if skillInfo.lv==0 then
        local maskSp=G_addScale9Sp(bkg, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,0), childNum=10} )
        G_addScale9Sp(maskSp, ccp(bkgW*0.5, bkgH*0.5), "allianceHeaderBg.png", CCRect(20, 20, 1, 1), CCSizeMake(bkgW-30, 36), {anchorCcp=ccp(0.5,0.5)} )
        G_addWrapLb(maskSp, ccp(bkgW*0.5, bkgH*0.5), getlocal("aiTroops_lb74"), G_getLS(20,16), bkgW-50, {fColor=G_ColorRed, anchorCcp=ccp(0.5,0.5), lbType="center"})
    end
    return bkg
end

function aiTroopsInfoDialog:getJbCard(cell, info, cellH, sy)
    local bkg=G_addScale9Sp(cell, ccp(0,sy), "ai_bkg4.png", CCRect(50,40,1,1), CCSizeMake(G_SW-20,cellH-5), {anchorCcp=ccp(0,1), opacity=0} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local function infoHandler()
        local sd=aiTroopsJBInfoDialog:new()
        sd:init(self.layerNum+1, info.desc3Tb)
    end
    G_addSp(bkg, ccp(10,bkgH*0.5), "blueBg.png", {layerNum=self.layerNum+1, touchNum=5, callFun=infoHandler, scale=0.8, anchorCcp=ccp(0,0.5)})
    local icon=G_addSp(bkg, ccp(0,bkgH*0.5), info.icon, {anchorCcp=ccp(0,0.5)})
    G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "ai_info.png", {anchorCcp=ccp(1,1)})
    local descLb1=G_addWrapLb(bkg, ccp(120, bkgH-25), info.desc11, G_getLS(18,14), 500, {anchorCcp=ccp(0,0.5)})
    local descLb2=G_addWrapLb(bkg, ccp(120, bkgH*0.4), info.desc2, G_getLS(18,14), 500, {fColor=info.color, anchorCcp=ccp(0,0.5)})
    
    return bkg
end

function aiTroopsInfoDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsInfoDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
