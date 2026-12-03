--战争飞艇技能信息界面
warAirShipTechInfoPanel=smallDialog:new()

function warAirShipTechInfoPanel:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.thisW=540
	nc.thisH=580
    nc.parent=parent
	return nc
end

function warAirShipTechInfoPanel:init(layerNum, info, tid, callFun)
    self.tid=tid
    self.info=info
    self.isTouch=nil
    self.layerNum=layerNum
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
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-closeBtnItem:getContentSize().width-22,self.thisH-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn)

    local techCfg=warAirShipStrengApi:getTechCfg(tid)
    local skillName=getlocal("warAirShip_tech_name_"..tid)
    
    local titleLb=GetTTFLabel(skillName,G_t4)
    titleLb:setPosition(ccp(self.thisW/2,self.thisH - 10 - titleLb:getContentSize().height/2))
    dialogBg:addChild(titleLb,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    local skillDesc,totalAddValueStr=warAirShipStrengApi:getTechSX(tid, info.sid)
    local maxLv=techCfg.maxLv
    local bkgPic=techCfg.techType==1 and "warAirShip_hxBkg.png" or "warAirShip_tech_skillBkg.png"
    local bkgPic_max = techCfg.techType==1 and "warAirShip_hxBkg_green.png" or "warAirShip_tech_skillBkg_green.png"
    local techLv=warAirShipStrengApi:getTechLv(info.sid, tid)

    local bkgSp=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-60), "warAirShip_sd_bkg2.png", {anchorCcp=ccp(0.5,1)})
    local iconBkg_max = G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+25), bkgPic_max, {anchorCcp=ccp(0.5,0.5), childNum=1})
    local iconBkg=G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+25), bkgPic, {anchorCcp=ccp(0.5,0.5), childNum=2})

    self.iconBkg = iconBkg
    self.iconBkg_max = iconBkg_max

    self:updateBkgShow()

    local numBkg=G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, 0), "warAirShip_lvBkg.png", {anchorCcp=ccp(0.5,0)})
    self.lvLb=G_addLb(numBkg, ccp(G_getW(numBkg)*0.5, G_getH(numBkg)*0.5), (techLv or 0).."/"..maxLv, 20, {anchorCcp=ccp(0.5,0.5)})

    self.skillIcon=G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+25), techCfg.icon, {anchorCcp=ccp(0.5,0.5), scale=0.8, childNum=3})
    local nameLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-38), skillName, G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    self.skillDescLb=G_addWrapLb(self.bgLayer, ccp(10, self.thisH*0.5+20), getlocal("warAirShip_lb_everyLevel")..skillDesc, G_getLS(20,18), self.thisW-20, {anchorCcp=ccp(0,0.5), lbType="center", childNum=1})

    -- 累计增加的属性值
    if totalAddValueStr then
        self:addTotalAddValueLb(totalAddValueStr)
    end

    local isUnlock = warAirShipStrengApi:techIsUnLock(self.info.sid, self.info.quality, techCfg) -- 这个科技解锁了没
    local canLv, reachMax, isEnough=false, false, true, false
    local isOk=warAirShipStrengApi:techIsUnLock(info.sid, info.quality, techCfg)
    if isOk==false then
        self:addLockContent(dialogBg, techCfg)
    else
        canLv, reachMax, isEnough=self:addNeedContent(dialogBg, techCfg)
    end

    local function strengFun()
        -- 飞艇没解锁的话科技不能升级
        if warAirShipVoApi:getInfoByShipId(self.info.sid).noHas then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_hx_noHas"),30)
            do return end
        end

        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_tech_success"),30)

                G_addOneEff(self.skillIcon, G_getC(self.skillIcon), 12, "warAirShip_st_lvEff", {delay = 0.08, isOne=true})
                self:refreshUI(dialogBg, techCfg)
                
                if callFun then
                    callFun()
                end

                eventDispatcher:dispatchEvent("airship.refresh.qd")

                if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==132)then
                    otherGuideMgr:toNextStep(133)
                end
            end
        end
        socketHelper:airship_uptech(info.sid, tid, initDataFun)
    end
    local btnY = 50
    self.strengBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,btnY), getlocal("warAirShip_btn_sj"), "newUI_btn1.png", "newUI_btn1.png", strengFun, {anchorCcp=ccp(0.5,0.5)})
    local function gotoFunc()
        -- 跳转的逻辑
        self:gotoUpgrade(info.sid, info.quality, techCfg)

        self:close()
    end

    self.sureBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,btnY), getlocal("activity_heartOfIron_goto"), "newUI_btn1.png", "newUI_btn1.png", gotoFunc, {anchorCcp=ccp(0.5,0.5)})

    if canLv then -- 可以直接升级的
        self.strengBtn:setAnchorPoint(ccp(0.5,0.5))
        self.sureBtn:setAnchorPoint(ccp(0.5,99))
    else
        self.strengBtn:setAnchorPoint(ccp(0.5,99))
        if reachMax == true then -- 满级的
            self.sureBtn:setAnchorPoint(ccp(0.5,99))
        else
            if isUnlock == true then -- 已经解锁的
                self.strengBtn:setAnchorPoint(ccp(0.5,0.5))
                self.sureBtn:setAnchorPoint(ccp(0.5,99))
            end
        end
    end

    self.strengBtn:setEnabled(isEnough)

    -- 已满级的提示文字
    self.maxLvLb = G_addLb(self.bgLayer, ccp(self.thisW*0.5, btnY), getlocal("alliance_lvmax"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
    self.maxLvLb:setVisible(reachMax==true)

    -- 引导下一步
    if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==131)then
        otherGuideMgr:toNextStep(132)
    end

    return self.dialogLayer
end

function warAirShipTechInfoPanel:updateBkgShow()
    if self.iconBkg and self.iconBkg_max then
        local techCfg=warAirShipStrengApi:getTechCfg(self.tid)    
        local maxLv=techCfg.maxLv
        local techLv=warAirShipStrengApi:getTechLv(self.info.sid, self.tid) or 0
    
        if techLv >= maxLv then
            self.iconBkg:setOpacity(0)
            self.iconBkg_max:setOpacity(255)
        else
            self.iconBkg:setOpacity(255)
            self.iconBkg_max:setOpacity(0)
        end
    end
end

-- 前往的逻辑 （前往的优先级：建筑等级＞飞艇改造等级＞科技）
function warAirShipTechInfoPanel:gotoUpgrade(sid, quality, techCfg)
    if techCfg.buildingLv and warAirShipVoApi:getBuildLv()<techCfg.buildingLv then -- 建筑等级
        local parentLayerNum = self.layerNum+1
        if self.parent and self.parent.parent then
            parentLayerNum = self.parent.parent.layerNum
            self.parent.parent:close()
        end
        G_goto(GT_build, parentLayerNum, nil, {bid=116, noCloseAll=true})
    elseif techCfg.reformLv and quality<techCfg.reformLv[2] then -- 改造等级
        if self.parent and self.parent.parent then
            self.parent.parent:tabClick(0)
        end
    else
        -- for k,v in pairs(techCfg.preTid) do
        --     local techLv=warAirShipStrengApi:getTechLv(sid, v)
        --     local preCfg=airshipCfg.tech[techCfg.tech][v]
        --     if techLv==nil or techLv<techCfg.preTidLv[k] then -- 前置科技等级不足
        --     end
        -- end
    end
end

function warAirShipTechInfoPanel:refreshUI(dialogBg, techCfg)
    local techLv=warAirShipStrengApi:getTechLv(self.info.sid, techCfg.tid)
    if techLv==nil then
        do return end
    end
    self:updateBkgShow()
    self.lvLb:setString(techLv.."/"..techCfg.maxLv)
    local skillDesc, totalAddValueStr=warAirShipStrengApi:getTechSX(techCfg.tid, self.info.sid)
    if totalAddValueStr then
        self:addTotalAddValueLb(totalAddValueStr)
    end

    local isUnlock = warAirShipStrengApi:techIsUnLock(self.info.sid, self.info.quality, techCfg) -- 这个科技解锁了没
    local canLv, reachMax, isEnough=self:addNeedContent(dialogBg, techCfg)
    if canLv then
        self.strengBtn:setAnchorPoint(ccp(0.5,0.5))
        self.sureBtn:setAnchorPoint(ccp(0.5,99))
    else
        self.strengBtn:setAnchorPoint(ccp(0.5,99))
        if reachMax == true then -- 满级的
            self.sureBtn:setAnchorPoint(ccp(0.5,99))
            self.maxLvLb:setVisible(true)
        else
            if isUnlock == true then -- 已经解锁的
                self.strengBtn:setAnchorPoint(ccp(0.5,0.5))
                self.sureBtn:setAnchorPoint(ccp(0.5,99))
            end
        end
    end

    self.strengBtn:setEnabled(isEnough)
end

function warAirShipTechInfoPanel:addTotalAddValueLb(str)
    if self.totalAddNode and tolua.cast(self.totalAddNode, "CCNode") then
        self.totalAddNode:removeAllChildrenWithCleanup(true)
        self.totalAddNode = nil
    end

    local totalAddNode = CCNode:create()
    totalAddNode:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(totalAddNode, 2)
    totalAddNode:setPosition(ccp(self.thisW/2, self.skillDescLb:getPositionY() - G_getH(self.skillDescLb)/2 - 20))

    local nodeW = 0
    local addLb1 = G_addLb(totalAddNode, ccp(0, 0), getlocal("warAirShip_skillDesc_totalAdd"), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
    nodeW = nodeW + G_getW(addLb1)
    local addLb2 = G_addLb(totalAddNode, ccp(nodeW, 0), ""..str, G_getLS(20,18), {anchorCcp=ccp(0, 0.5), fColor=G_ColorGreenNew})
    nodeW = nodeW + G_getW(addLb2)
    totalAddNode:setContentSize(CCSizeMake(nodeW,1))
    self.totalAddNode=totalAddNode
end

function warAirShipTechInfoPanel:addNeedContent(dialogBg, techCfg)
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end

    local slv=warAirShipStrengApi:getTechLv(self.info.sid, techCfg.tid) or 0
    local bkg=G_addScale9Sp(dialogBg, ccp(5,100), "warAirShip_tech_contenntBkg.png", CCRect(2,2,1,1), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,0), chilNum=1} )
    self.bkg=bkg
    local mBkg2=G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("warAirShip_streng_xqcl"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), fColor=G_subTitleColor})
    
    local canLv=true
    local reachMax=false
    local isEnough=true
    local bw=G_getW(bkg)
    local bh=G_getH(bkg)
    
    if slv>=techCfg.maxLv then
        reachMax=true
        canLv=false
        G_addWrapLb(bkg, ccp(10, bh*0.5), getlocal("warAirShip_streng_techLvMax"), G_getLS(20,16), bw-20, {anchorCcp=ccp(0,0.5), lbType="center"})
    else
        local itemTb=FormatItem(techCfg.need)

        local iw=100
        local mid=10
        local lx=G_getCenterSx(bw, iw, #itemTb, mid)
        for k,v in pairs(itemTb) do
            v.num=v.num*techCfg.factor[slv+1][k]
            local hasNum=warAirShipVoApi:getNumByPid(v.key)
            local sx=lx+(iw+mid)*(k-1)
            G_addItem(bkg, self.layerNum, ccp(sx ,bh*0.5), 80, v, {anchorCcp=ccp(0.5,0.5), touchNum=3})
            local lbColor=(hasNum>=v.num and G_ColorEquipGreen or G_ColorRed)
            G_addLb(bkg, ccp(sx ,bh*0.5-50), FormatNumber(hasNum).."/"..FormatNumber(v.num), 20, {anchorCcp=ccp(0.5,0.5), fColor=lbColor})
            if hasNum<v.num then
                canLv=false
                isEnough = false
            end
        end
    end
    if self.info.noHas==true then -- 没解锁飞艇
        canLv=false
    end
    return canLv, reachMax, isEnough
end

function warAirShipTechInfoPanel:addLockContent(dialogBg, techCfg)
    local bkg=G_addScale9Sp(dialogBg, ccp(5,100), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,0), chilNum=1} )
    local mBkg2=G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("warAirShip_streng_tech_unlock_title"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local bw=G_getW(bkg)
    local bh=G_getH(bkg)
    local preStr=""
    for k,v in pairs(techCfg.preTid) do
        local lv=warAirShipStrengApi:getTechLv(self.info.sid, v) or 0
        if lv<techCfg.preTidLv[k] then
            if preStr~="" then
                preStr=preStr..", "
            end
            preStr=preStr..getlocal("warAirShip_tech_name_"..v).." ("..G_LV()..techCfg.preTidLv[k]..")"
        end
    end

    local unLockStrTb={}
    -- 建筑
    if techCfg.buildingLv and warAirShipVoApi:getBuildLv()<techCfg.buildingLv then
        table.insert(unLockStrTb, getlocal("warAirShip_streng_tech_unlock3", {techCfg.buildingLv}))
    end
    -- 改造
    if techCfg.reformLv and self.info.quality<techCfg.reformLv[2] then
        table.insert(unLockStrTb, getlocal("warAirShip_streng_tech_unlock2", {getlocal("plane2_color_"..techCfg.reformLv[2])}))
    end
    -- 科技
    if preStr~="" then
        table.insert(unLockStrTb, getlocal("warAirShip_streng_tech_unlock1", {preStr}))
    end

    local unLockStr=""
    for k,v in pairs(unLockStrTb) do
        unLockStr=unLockStr..v.."\n"
    end
    G_addWrapLb(bkg, ccp(10, bh*0.5-20), unLockStr, G_getLS(20,16), bw-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorRed})
end

function warAirShipTechInfoPanel:dispose()
    self.skillDescLb = nil
    self.totalAddNode = nil
    if self.bgLayer~=nil then
        self.bgLayer:removeAllChildrenWithCleanup(true)
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    self.iconBkg = nil
    self.iconBkg_max = nil

    self = nil

    if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==133)then
        otherGuideMgr:toNextStep(134)
    end
end