--战争飞艇核心（飞艇武器）升级界面
warAirShipHXLvPanel=smallDialog:new()

function warAirShipHXLvPanel:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.thisW=540
    G_ap("public/warAirShip/warAirShip_streng", 1)
    return nc
end

function warAirShipHXLvPanel:init(layerNum, tid, sid, callFun, btnType)
    local btnType=btnType or ""
    self.isTouch=nil
    self.tid = tid
    self.sid = sid
    self.btnType = btnType


    self.thisH=660
    if self.btnType == "sure" then
        self.thisH=440
    end

    self.layerNum=layerNum
    self.callFun=callFun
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
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-8,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)


    local skillCfg=airshipCfg.skill[tid]
    local skillName,skillDesc=warAirShipVoApi:getSkillDesc(tid)
    local slv=warAirShipVoApi:getWeaponsLvById(tid)
    
    local titleLb=GetTTFLabel(getlocal("warAirShip_streng_fthx"),G_t4)
    titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
    dialogBg:addChild(titleLb,1)

    local backSprie=G_addSp(self.bgLayer, ccp(5,self.thisH - 50), "warAirShip_sd_bkg1.png", {anchorCcp=ccp(0,1), chilNum=1} )
    -- local icon=G_addSp(backSprie, , warAirShipStrengApi:getHxIconPic(tid), {anchorCcp=ccp(0.5,0.5), childNum=3})
    local item=warAirShipStrengApi:getItemByPid(tid)
    local icon=G_addItem(backSprie, self.layerNum, ccp(60,G_getH(backSprie)*0.5), 100, item, {anchorCcp=ccp(0.5,0.5)})
    local nameLb=G_addLb(backSprie, ccp(120, G_getH(backSprie)*0.5+35), skillName, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    -- 等级
    local maxLv = warAirShipVoApi:getWeaponLvLimit(tid)
    local lvStr = getlocal("world_war_level", {G_LV()..slv.."/"..G_LV()..maxLv})  
    self.lvLb=G_addLb(backSprie, ccp(120, G_getH(backSprie)*0.5), lvStr, 20, {anchorCcp=ccp(0,0.5)})
    -- 强度值
    local strengthValue = warAirShipStrengApi:getWeaponStrength(tid)
    local strengthValueStr = getlocal("warAirShip_streng_qd", {strengthValue})
    self.strengthLb = G_addLb(backSprie, ccp(120, G_getH(backSprie)*0.5-35), strengthValueStr, 20, {anchorCcp=ccp(0,0.5)})

    local cbkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50-G_getH(backSprie)), "warAirShip_line.png", {anchorCcp=ccp(0.5, 1)})
    G_addLb(cbkg, ccp(G_getW(cbkg)*0.5, G_getH(cbkg)*0.5), getlocal("warAirShip_streng_jnxg"), 20, {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- 技能等级信息
    local function showLvDetail()
        warAirShipVoApi:showTalentLvInfoSD(self.layerNum, tid, slv, true)
    end
    local btnLvInfo = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-30, G_getH(backSprie)-30), "", "new_info_btn.png", "new_info_btn_down.png", showLvDetail, {anchorCcp=ccp(0.5, 0.5), touchNum=5})


    -- 被装配的状态
    self:initEquipState(backSprie)

    self:updateSkillDesc(tid)

    self:addNeedContent()
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    return self.dialogLayer
end

-- 被装配在了那个飞艇上
function warAirShipHXLvPanel:initEquipState(parent)
    local owerType=warAirShipStrengApi:getHXState(self.tid)
    if owerType ~= nil then -- 已经被装配在了飞艇上
       local airShipName = warAirShipVoApi:getAirShipName(owerType)
       G_addWrapLb(parent, ccp(G_getW(parent) - 10, G_getH(parent)*0.5-35), getlocal("warAirShip_lb_curEquip", {airShipName}), 20, 200, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", fColor=ccc3(243, 209, 92)})
    end
end

function warAirShipHXLvPanel:updateSkillDesc(tid)
    if self.descLbView then
        self.descLbView:removeFromParentAndCleanup(true)
        self.descLbView = nil
    end

    -- 技能信息
    local skillCfg=warAirShipVoApi:getCfg("skill")[tid]
    local curLv = warAirShipVoApi:getWeaponsLvById(tid)
    local maxLv = warAirShipVoApi:getWeaponLvLimit(tid)
    -- local maxLv = SizeOfTable(skillCfg.valueType) 
    local nextLv = math.min(curLv+1, maxLv)

    local descTB = {}
    local skillDesc = getlocal("current_level", {""})
    table.insert(descTB, skillDesc)
    -- 当前
    local skillName, curDesc = warAirShipVoApi:getSkillDesc(tid, curLv)
    table.insert(descTB, curDesc)
    table.insert(descTB, "\n")

    -- 技能描述
    if curLv >= maxLv or self.btnType == "sure" or true then
        self.descLbView=G_addLabelView(self.bgLayer, self.layerNum, ccp(10, self.thisH-400), CCSizeMake(self.thisW-20, 205), curDesc, {fontsize=G_getLS(20,16), fColor=ccc3(255,255,255), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentCenter, lbType="center"})
    else
        -- 下一级
        local skillName, nextDesc  = warAirShipVoApi:getSkillDesc(tid, nextLv)
        table.insert(descTB, getlocal("warAirShip_lb_nextLv"))
        table.insert(descTB, nextDesc)
        self.descLbView=G_addLabelView(self.bgLayer, self.layerNum, ccp(10, self.thisH-400), CCSizeMake(self.thisW-20, 205), descTB, {fontsize=G_getLS(20,16), fColor=ccc3(255,255,255), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentCenter, lbType="left"})
    end
end

function warAirShipHXLvPanel:refresh()
    if self.contentBkg then
        self.contentBkg:removeFromParentAndCleanup(true)
        self.contentBkg=nil
    end

    self:addNeedContent()

    -- 等级
    local skillCfg = warAirShipVoApi:getCfg("skill")[self.tid]
    local maxLv = warAirShipVoApi:getWeaponLvLimit(self.tid)
    local slv=warAirShipVoApi:getWeaponsLvById(self.tid)
    local skillName,skillDesc=warAirShipVoApi:getSkillDesc(self.tid)
    self.lvLb:setString(getlocal("world_war_level", {G_LV()..slv.."/"..maxLv}))
    self:updateSkillDesc(self.tid)

    -- 强度值
    local strengthValueStr = getlocal("warAirShip_streng_qd", {warAirShipStrengApi:getWeaponStrength(self.tid)})
    self.strengthLb:setString(strengthValueStr)
end

function warAirShipHXLvPanel:addNeedContent()
    if self.btnType == "sure" then
        self:addBtn(self.bgLayer, self.thisH-450)
        do return end
    end
    local skillCfg=airshipCfg.skill[self.tid]
    local slv=warAirShipVoApi:getWeaponsLvById(self.tid)
    local skillMaxLv=warAirShipVoApi:getWeaponLvLimit(self.tid)
    self.isEnough = true  -- 升级材料是不是足够的flag

    local contentBkg=G_addScale9Sp(self.bgLayer, ccp(5,100), "warAirShip_tech_contenntBkg.png", CCRect(2,2,1,1), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,0), chilNum=1} )
    self.contentBkg=contentBkg
    local bkg=contentBkg
    local mBkg2=G_addSp(contentBkg, ccp(G_getW(contentBkg)*0.5, G_getH(contentBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("warAirShip_streng_xqcl"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), fColor=G_subTitleColor})

    local bw=G_getW(bkg)
    local bh=G_getH(bkg)
    if slv>=skillMaxLv then
        G_addWrapLb(bkg, ccp(10, bh*0.5), getlocal("warAirShip_streng_weaponLvMax"), G_getLS(20,16), bw-20, {anchorCcp=ccp(0,0.5), lbType="center"})
    else
        local needTb=skillCfg.needC[slv+1]
        local itemTb=FormatItem(needTb, nil, true)
        local iw=110
        local mid=10
        local lx=G_getCenterSx(bw, iw, #itemTb, mid)
        for k,v in pairs(itemTb) do
            local sx=lx+(iw+mid)*(k-1)
            local icon=G_addItem(bkg, self.layerNum, ccp(sx ,bh*0.5), 80, v, {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=false})
            local hasNum=warAirShipVoApi:getNumByPid(v.key)
            local needNum=v.num
            local fcolor=hasNum<needNum and G_ColorRed or G_ColorEquipGreen
            if hasNum < needNum then
                self.isEnough = false
            end
            G_addWrapLb(bkg, ccp(sx, bh*0.5-72), FormatNumber(hasNum).."/"..FormatNumber(needNum), 18, iw, {anchorCcp=ccp(0.5,0), lbType="center", fColor=fcolor})
        end
    end

    self:addBtn(contentBkg, -50)
end

function warAirShipHXLvPanel:addBtn(parent, btnY)
    local function addFun()
        self:close()
        local canAdd=false
        if self.btnType=="add" then
            canAdd=warAirShipVoApi:addMap(self.tid, self.sid)
        end
        if self.callFun then
            self.callFun("add", canAdd)
        end
    end
    
    local function lvFun()
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                if self.callFun then
                    self.callFun("levelup")
                end
                self:refresh()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_tech_success"),30)

                eventDispatcher:dispatchEvent("airship.refresh.qd")
            end
        end
        socketHelper:airship_upweapon(self.tid, initDataFun)
    end
    
    local function removeFun()
        self:close()
        if self.callFun then
            self.callFun("remove")
        end
    end

    local function sureFun()
        self:close()
    end

    local menu=nil
    local btn1=nil
    local lvBtn=nil
    local parentW = G_getW(parent)
    if self.btnType=="add" then
        menu,btn1=G_addBtn(parent, self.layerNum, ccp(parentW*0.25,btnY), getlocal("warAirShip_streng_btn_zp"), "newUI_btn1.png", "newUI_btn1.png", addFun, {anchorCcp=ccp(0.5, 0.5)})
        lvBtn=G_addBtn(parent, self.layerNum, ccp(parentW*0.75,btnY), getlocal("warAirShip_streng_btn_level"), "newUI_btn1.png", "newUI_btn1.png", lvFun, {anchorCcp=ccp(0.5,0.5)})
    elseif self.btnType=="remove" then
        menu,btn1=G_addBtn(parent, self.layerNum, ccp(parentW*0.25,btnY), getlocal("warAirShip_streng_btn_remove"), "newUI_btn1.png", "newUI_btn1.png", removeFun, {anchorCcp=ccp(0.5,0.5)})
        lvBtn=G_addBtn(parent, self.layerNum, ccp(parentW*0.75,btnY), getlocal("warAirShip_streng_btn_level"), "newUI_btn1.png", "newUI_btn1.png", lvFun, {anchorCcp=ccp(0.5,0.5)})
    elseif self.btnType=="levelup" then
        lvBtn=G_addBtn(parent, self.layerNum, ccp(parentW*0.5,btnY), getlocal("warAirShip_streng_btn_level"), "newUI_btn1.png", "newUI_btn1.png", lvFun, {anchorCcp=ccp(0.5,0.5)})
    elseif self.btnType=="sure" then
        -- G_addBtn(parent, self.layerNum, ccp(parentW*0.5,btnY), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", sureFun, {anchorCcp=ccp(0.5,0.5)})
    end

    local skillCfg=airshipCfg.skill[self.tid]
    local slv=warAirShipVoApi:getWeaponsLvById(self.tid)
    local skillMaxLv=warAirShipVoApi:getWeaponLvLimit(self.tid)

    if lvBtn then
        lvBtn:setEnabled(self.isEnough == true)
    end
    
    if slv>=skillMaxLv then
        if lvBtn then
            lvBtn:removeFromParentAndCleanup(true)
            lvBtn=nil
        end
        if btn1 then
            btn1:setPositionX(parentW*0.5)
        else
            local function sureFun()
                self:close()
            end
            G_addBtn(parent, self.layerNum, ccp(parentW*0.5,btnY), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", sureFun, {anchorCcp=ccp(0.5,0.5)})
        end
    end

end

function warAirShipHXLvPanel:dispose()
    
    G_rp("public/warAirShip/warAirShip_streng", 1)
end