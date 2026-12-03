--战争飞艇技能升级界面
warAirShipTFLvPanel=smallDialog:new()

function warAirShipTFLvPanel:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function warAirShipTFLvPanel:init(layerNum, info, onlyShow, upgradeCallBack)
    G_ap("public/warAirShip/warAirShip_obs_bkg1")
    self.isTouch=nil
    self.info=info
    self.upgradeCallBack = upgradeCallBack
    self.layerNum=layerNum
    self.onlyShow = onlyShow

    self.thisW=540
	self.thisH=660
    if self.onlyShow == true then
        self.thisH=440
    end

    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    local function close()
        self:close()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-12,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("warAirShip_streng_tf_title"),G_t4)
    titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
    dialogBg:addChild(titleLb,1)

    local skillId=info.cfg.bindSid
    self.skillLv=info.skillLv
    local skillCfg=airshipCfg.talent[skillId]
    local skillMaxLv = SizeOfTable(skillCfg.descType)
    local needShowLv = math.min(self.skillLv+1, skillMaxLv)
    local skillName=getlocal("airship_skill_name_"..skillId)
    local skillDesc=warAirShipStrengApi:getTFDesc(skillId, needShowLv)
    local skillIconPic=warAirShipStrengApi:getHxIconPic(skillId)
    local quality=skillCfg.quality

    local backSprie=G_addSp(self.bgLayer, ccp(5,self.thisH - 50), "warAirShip_obs_bkg1.png", {anchorCcp=ccp(0,1), chilNum=1} )
    local iconBkg=G_addSp(backSprie, ccp(60,G_getH(backSprie)*0.5), G_iconBkg_new_tb[quality], {anchorCcp=ccp(0.5,0.5), childNum=3})
    local icon=G_addSp(iconBkg, G_getC(iconBkg), skillIconPic, {anchorCcp=ccp(0.5,0.5), childNum=3})
    local nameLb=G_addLb(backSprie, ccp(120, G_getH(backSprie)*0.5+35), skillName, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    -- 等级
    local maxLv = warAirShipVoApi:getTalentLvLimit(skillId, self.info.sid)
    local lvStr = getlocal("world_war_level", {G_LV()..self.skillLv.."/"..G_LV()..maxLv})  
    self.lvLb=G_addLb(backSprie, ccp(120, G_getH(backSprie)*0.5), lvStr, 20, {anchorCcp=ccp(0,0.5)})

    -- 强度值
    local strengthValue = warAirShipStrengApi:getTalentStrength(skillId, self.skillLv)
    local strengthValueStr = getlocal("warAirShip_streng_qd", {strengthValue})
    self.strengthLb = G_addLb(backSprie, ccp(120, G_getH(backSprie)*0.5-35), strengthValueStr, 20, {anchorCcp=ccp(0,0.5)})

    local cbkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50-G_getH(backSprie)), "warAirShip_obs_line.png", {anchorCcp=ccp(0.5, 1)})
    G_addLb(cbkg, ccp(G_getW(cbkg)*0.5, G_getH(cbkg)*0.5), getlocal("warAirShip_streng_tf_title2"), 20, {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- 技能等级信息
    local function showLvDetail()
        warAirShipVoApi:showTalentLvInfoSD(self.layerNum, skillId, self.skillLv)
    end
    local btnLvInfo = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-30, G_getH(backSprie)-30), "", "new_info_btn.png", "new_info_btn_down.png", showLvDetail, {anchorCcp=ccp(0.5, 0.5), touchNum=5})

    self:updateSkillDesc(skillId, self.skillLv, skillMaxLv)

    local canLv=self:addNeedContent(dialogBg, skillCfg)

    local function strengFun()
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_success"),30)
                if self.upgradeCallBack then
                    self.upgradeCallBack()
                end
                self.skillLv=self.skillLv+1
                self:refreshUI(dialogBg, skillCfg)
                eventDispatcher:dispatchEvent("airship.refresh.qd")
            end
        end
        socketHelper:airship_upweapon(info.cfg.bindSid, initDataFun)
    end
    self.strengBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,20), getlocal("warAirShip_btn_qh"), "newUI_btn1.png", "newUI_btn1.png", strengFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    self.sureBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,20), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", close, {anchorCcp=ccp(0.5,0)})
    if canLv and info.noHas==nil and onlyShow==nil then
        self.strengBtn:setAnchorPoint(ccp(0.5,0))
        self.sureBtn:setAnchorPoint(ccp(0.5,99))
    else
        self.strengBtn:setAnchorPoint(ccp(0.5,99))
        self.sureBtn:setAnchorPoint(ccp(0.5,0))
    end
    if onlyShow == true then
        self.sureBtn:setAnchorPoint(ccp(0.5,99))
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    return self.dialogLayer
end

function warAirShipTFLvPanel:updateSkillDesc(skillId, curLv, maxLv)
    if self.descLbView then
        self.descLbView:removeFromParentAndCleanup(true)
        self.descLbView = nil
    end
    local descTB = {}
    local skillDesc = getlocal("current_level", {""})
    table.insert(descTB, skillDesc)
    -- 当前
    local curDesc = warAirShipStrengApi:getTFDesc(skillId, curLv)
    table.insert(descTB, curDesc)
    table.insert(descTB, "\n")
    -- 下一级
    local nextLv = math.min(curLv+1, maxLv)

    -- 技能描述
    if curLv >= maxLv or self.onlyShow == true or true then
        self.descLbView=G_addLabelView(self.bgLayer, self.layerNum, ccp(10, self.thisH - 400), CCSizeMake(self.thisW-20, 205), curDesc, {fontsize=G_getLS(20,16), fColor=ccc3(255,255,255), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentCenter, lbType="center"})
    else
        local nextDesc = warAirShipStrengApi:getTFDesc(skillId, nextLv)
        table.insert(descTB, getlocal("warAirShip_lb_nextLv"))
        table.insert(descTB, nextDesc)

        self.descLbView=G_addLabelView(self.bgLayer, self.layerNum, ccp(10, self.thisH - 400), CCSizeMake(self.thisW-20, 205), descTB, {fontsize=G_getLS(20,16), fColor=ccc3(255,255,255), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentCenter, lbType="left"})
    end
end

function warAirShipTFLvPanel:refreshUI(dialogBg, skillCfg)
    -- 等级
    local maxLv = warAirShipVoApi:getTalentLvLimit(skillCfg.sid, self.info.sid) 
    local lvStr = getlocal("world_war_level", {G_LV()..self.skillLv.."/"..G_LV()..maxLv})  
    self.lvLb:setString(lvStr)
    -- 强度
    local strengthValue = warAirShipStrengApi:getTalentStrength(skillCfg.sid, self.skillLv)
    local strengthValueStr = getlocal("warAirShip_streng_qd", {strengthValue})
    self.strengthLb:setString(strengthValueStr)

    local skillMaxLv = SizeOfTable(skillCfg.descType)
    local needShowLv = math.min(self.skillLv+1, skillMaxLv)
    local skillDesc=warAirShipStrengApi:getTFDesc(skillCfg.sid, needShowLv)
    self:updateSkillDesc(skillCfg.sid, self.skillLv, skillMaxLv)
    local canLv=self:addNeedContent(dialogBg, skillCfg)
    if canLv and self.info.noHas==nil then
        self.strengBtn:setAnchorPoint(ccp(0.5,0))
        self.sureBtn:setAnchorPoint(ccp(0.5,99))
    else
        self.strengBtn:setAnchorPoint(ccp(0.5,99))
        self.sureBtn:setAnchorPoint(ccp(0.5,0))
    end
end

function warAirShipTFLvPanel:addNeedContent(dialogBg, skillCfg)
    if self.onlyShow == true then
        do return end
    end
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end

    local slv=self.skillLv
    local bkg=G_addScale9Sp(dialogBg, ccp(5,100), "warAirShip_tech_contenntBkg.png", CCRect(2,2,1,1), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,0), chilNum=1} )
    self.bkg=bkg
    local mBkg2=G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("warAirShip_streng_xqcl"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), fColor=G_subTitleColor})
    
    local canLv=true
    local bw=G_getW(bkg)
    local bh=G_getH(bkg)
    local maxLv = warAirShipVoApi:getTalentLvLimit(skillCfg.sid, self.info.sid)     
    if slv>=maxLv then
        canLv=false
        G_addWrapLb(bkg, ccp(10, bh*0.5), getlocal("warAirShip_streng_talentLvMax"), G_getLS(20,16), bw-20, {anchorCcp=ccp(0,0.5), lbType="center"})
    else
        local needTb=skillCfg.needC[slv+1]
        local itemTb=FormatItem(needTb)

        local iw=100
        local mid=10
        local lx=G_getCenterSx(bw, iw, #itemTb, mid)
        for k,v in pairs(itemTb) do
            local hasNum=warAirShipVoApi:getNumByPid(v.key)
            local sx=lx+(iw+mid)*(k-1)
            G_addItem(bkg, self.layerNum, ccp(sx ,bh*0.5), 80, v, {anchorCcp=ccp(0.5,0.5), touchNum=3})
            local lbColor=(hasNum>=v.num and G_ColorEquipGreen or G_ColorRed)
            G_addLb(bkg, ccp(sx ,bh*0.5-50), FormatNumber(hasNum).."/"..FormatNumber(v.num), 20, {anchorCcp=ccp(0.5,0.5), fColor=lbColor})
            if hasNum<v.num then
                canLv=false
            end
        end
    end
    return canLv
end

function warAirShipTFLvPanel:dispose()
    G_rp("public/warAirShip/warAirShip_obs_bkg1")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end