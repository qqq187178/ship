--战争飞艇设置部队界面
warAirShipTroopsPanel={
    
}

function warAirShipTroopsPanel:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warAirShipTroopsPanel:close()
    self.leftIdx=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_rp("public/warAirShip/warAirShip_troops", 1)
    G_ap("public/warAirShip/warAirShip_techTree", 1)
    self = nil
end

-- displayKey：用于展示飞艇，此值非空时，则troopsType为空
function warAirShipTroopsPanel:initMainPanel(parent, layerNum, troopsType, refreshFunc, notTouch, sx, displayKey,isFtyx)
    self.layerNum=layerNum
    self.touchNum=8
    self.refreshFunc = refreshFunc
    self.notTouch=notTouch -- 进展示信息，不进行交互
    self.displayKey = displayKey
    self.isFtyx = isFtyx  --是否从飞艇演习活动中打开

    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    G_ap("public/warAirShip/warAirShip_troops", 1, true)
    G_ap("public/warAirShip/warAirShip_techTree", 1, true)

    self.dialogLayer=CCLayer:create()
    local tHeight=850
    --背景
    local function touch()
    end

    self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("troops_panelBkg.png",CCRect(1,52,1,1),touch)
    self.bgLayer:setContentSize(CCSizeMake(640,740));
    self.bgLayer:setTouchPriority((-(layerNum-1)*20-(self.touchNum+1)))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.bgLayer,layerNum)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-(self.touchNum+1))
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    touchDialogBg:setOpacity(180)
    self.bgLayer:addChild(touchDialogBg,-1);

    local titleLb = GetTTFLabel(getlocal("warAirShip_title"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5));
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2-10,self.bgLayer:getContentSize().height-23));
    self.bgLayer:addChild(titleLb,2);

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("troops_quit.png","troops_quit.png","troops_quit.png",close,nil,nil,nil);
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setPosition(0, 0)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-(self.touchNum+7))
    self.closeBtn:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)


    self.thisW=G_getW(self.bgLayer)
    self.thisH=G_getH(self.bgLayer)


    self.troopsType=troopsType
    -- self.airTb=warAirShipTroopsVoApi:getAllShip_sort()
    self.airTb=warAirShipTroopsVoApi:getAllFightAirShip()
    self.leftIdx=warAirShipTroopsVoApi:getTempAirShipId(troopsType) or warAirShipTroopsVoApi:getBestAirShipId(troopsType) -- 选中的第几个飞艇
    self.leftIdx=self:getShipIdx()

	local function tvCallBack1(...)
        return self:main_eventHandler(...)
    end

    local hd= LuaEventHandler:createHandler(tvCallBack1)
    self.mainTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.thisH),nil)
    self.mainTv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.mainTv,2)

    return self.bgLayer
end

function warAirShipTroopsPanel:main_eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, self.thisH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local contentBkg=G_addScale9Sp(cell, ccp(0, 0), "ac_common_infoBkg2.png", CCRect(50,40,1,1), CCSizeMake(self.thisW, self.thisH), {anchorCcp=ccp(0,0), opacity=0} )

        self:initAirShip(contentBkg)

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function warAirShipTroopsPanel:updateUI()
	if self.mainTv then
		if self.airShipTv then
			self.tvPos=self.airShipTv:getRecordPoint()
		end
	    self.mainTv:reloadData()
	end
end

function warAirShipTroopsPanel:getShipIdx()
    local sid=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
    for k,v in pairs(self.airTb) do
        if v.sInfo.sid==sid then
            return k
        end
    end
    return 1
end

-- 显示战争飞艇
function warAirShipTroopsPanel:initAirShip(cell)
    local sid= self.displayKey or self.airTb[self.leftIdx].sInfo.sid
    self.curShipInfo=warAirShipStrengApi:getInfoById(sid)

    local bkgSp=G_addSp(self.bgLayer, ccp(0,self.thisH-47), "troops_airship_bkg.png", {anchorCcp=ccp(0,1), childNum=1})
    
    if self:checkIsDisplay() == false then
        local midx=32
        local tvY=40
        -- arrow
        local leftArrowSp=G_addSp(bkgSp, ccp(midx, tvY), "warAirShip_troops_arrow1.png", {anchorCcp=ccp(0.5,0.5),childNum=10} )
        leftArrowSp:setRotation(-90)
        local rifhtArrowSp=G_addSp(bkgSp, ccp(self.thisW-midx, tvY), "warAirShip_troops_arrow2.png", {anchorCcp=ccp(0.5,0.5),childNum=10} )
        rifhtArrowSp:setRotation(-90)
    	-- left tv
        self.tvH=80
        self.airShipCellW=105
        self.airShipW=#self.airTb*self.airShipCellW
        local function tvCallBack(...)
            return self:airSip_eventHandler(...)
        end

        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.airShipTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.thisW-100, self.tvH),nil)
        self.airShipTv:setTableViewTouchPriority(-(self.layerNum-1)*20-(self.touchNum+2))
        self.airShipTv:setPosition(ccp(50,0))
        bkgSp:addChild(self.airShipTv,2)
        self.airShipTv:setMaxDisToBottomOrTop(80)

        if self.tvPos then
    		self.airShipTv:recoverToRecordPoint(self.tvPos)
    	end
    end

    -- airship
    local airshipSp = G_showAirShip(self.curShipInfo.sid)
    -- local airShipWidth = self:checkIsDisplay() == true and 300 or 260
    -- local posX = self:checkIsDisplay() == true and 215 or 235
    -- local posY = self:checkIsDisplay() == true and self.tvH*0.605 or self.tvH*0.6
    airshipSp:setScale(320/G_getW(airshipSp))
    airshipSp:setAnchorPoint(ccp(0.5,0.5))
    airshipSp:setPosition(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5)
    if warAirShipVoApi:getSkinIdByAid(self.curShipInfo.sid) and tonumber(warAirShipVoApi:getSkinIdByAid(self.curShipInfo.sid)) == 3 then
        airshipSp:setScale(320/G_getW(airshipSp)*0.87)
        airshipSp:setPosition(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+8)
    end
    bkgSp:addChild(airshipSp,2)

    -- tf icon
    local function tfFun()
        warAirShipVoApi:showTFLvPanel(self.layerNum, self.curShipInfo, true)
    end

    if self.curShipInfo.cfg.bindSid~=nil then
        local quality=airshipCfg.talent[self.curShipInfo.cfg.bindSid].quality
        local skillBkg=G_addSp(bkgSp, ccp(G_getW(bkgSp)-120, G_getH(bkgSp)-160), G_iconBkg_new_tb[quality], {anchorCcp=ccp(0,0)})
        local skillIcon=G_addSp(skillBkg, G_getC(skillBkg), self.curShipInfo.skillIcon or "blueBg.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=self.touchNum+1, callFun=tfFun})
    end

    local nameBkg=G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)-30), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5)})
    self.nameLb=G_addLb(nameBkg, G_getC(nameBkg), self.curShipInfo.airShipName, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    local qdStr=getlocal("warAirShip_streng_qd", {self.curShipInfo.qdNum})
    self.qdLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)-20, G_getH(bkgSp)-30), qdStr, G_getLS(22,18), {anchorCcp=ccp(1,0.5)})

    -- hx 飞艇装备的技能
    local dragTb=warAirShipVoApi:getDragTb(self.curShipInfo.sid)

    local function clkFun(a,b,tag)
        warAirShipVoApi:showHXLvInfo(self.layerNum, "s"..tag, self.curShipInfo.sid, nil, "sure")
    end

    local skillTb = {}
    for k,v in pairs(dragTb) do
        table.insert(skillTb, k)
    end

    for i=1,self.curShipInfo.cfg.sNumLimit do
        local ns=i
        local sy=G_getH(cell)-290
        local bgStr = "iconBg_gray.png"
        if skillTb[i] then
            local sid = skillTb[i]
            local skillCfg = warAirShipVoApi:getCfgByPid(sid)
            bgStr = G_iconBkg_new_tb[skillCfg.quality]
            G_addSp(cell, ccp((ns-1)*55+430, sy+30), warAirShipStrengApi:getHxIconPic(sid), {childNum=2, anchorCcp=ccp(0.5,0.5), scale=0.5, layerNum=self.layerNum, touchNum=self.touchNum+1, callFun=clkFun, tag=tonumber(RemoveFirstChar(sid))})
        end

        G_addSp(cell, ccp((ns-1)*55+430, sy+30), bgStr, {anchorCcp=ccp(0.5,0.5), scale=0.5, childNum=1})

    end

    local sxStrTb,defStrTb=warAirShipStrengApi:getTechSXTb(self.curShipInfo.techTreeCfg, self.curShipInfo.sid)
    local allDescStrTb={}
    for k,v in pairs(sxStrTb) do
        table.insert(allDescStrTb, v.str)
    end
    for k,v in pairs(defStrTb) do
        table.insert(allDescStrTb, v)
    end

    local dhIdx=math.ceil(#sxStrTb/2)

    local sxBkg = LuaCCScale9Sprite:createWithSpriteFrameName("troops_bkg2.png",CCRect(15, 10, 2, 2),function()end)
    sxBkg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30, 260))
    sxBkg:setAnchorPoint(ccp(0.5,0))
    sxBkg:setPosition(self.bgLayer:getContentSize().width/2, 80)
    cell:addChild(sxBkg,2)

    local bgWidth = sxBkg:getContentSize().width
    local bgHeight = sxBkg:getContentSize().height

    local skillTitleBg=CCSprite:createWithSpriteFrameName("troops_titleBkg.png")
    skillTitleBg:setAnchorPoint(ccp(0.5,1))
    skillTitleBg:setPosition(bgWidth/2,bgHeight)
    sxBkg:addChild(skillTitleBg,1)

    local skillTitlelb = GetTTFLabelWrap(getlocal("warAirShip_tech_title"),G_getLS(20,18),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    skillTitlelb:setAnchorPoint(ccp(0.5,1))
    skillTitlelb:setPosition(ccp(skillTitleBg:getContentSize().width/2, skillTitleBg:getContentSize().height))
    skillTitleBg:addChild(skillTitlelb)

    if #allDescStrTb > 0 then
        -- G_addLabelView(sxBkg, self.layerNum+1, ccp(2,0), CCSizeMake(G_getW(sxBkg)-4, G_getH(sxBkg)-50), allDescStr, {fontsize=G_getLS(20,18), anchorCcp=ccp(0,0)})
        local tvLen=math.ceil(#allDescStrTb/2)
        local tvH=36

        
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return tvLen
            elseif fn=="tableCellSizeForIndex" then
                if idx>=dhIdx-1 then
                    tvH=G_getLS(66, 90)
                end
                return  CCSizeMake(G_getW(bkgSp), tvH)
            elseif fn=="tableCellAtIndex" then
                local cells=CCTableViewCell:new()
                cells:autorelease()

                local i=idx*2+1
                G_addWrapLb(cells, ccp(5, tvH*0.5), allDescStrTb[i], G_getLS(20,16), 310, {anchorCcp=ccp(0, 0.5)})
                if i+1<=#allDescStrTb then
                    G_addWrapLb(cells, ccp(325, tvH*0.5), allDescStrTb[i+1], G_getLS(20,16), 310, {anchorCcp=ccp(0, 0.5)})
                end

                return cells
            end
        end

        local hd=LuaEventHandler:createHandler(tvCallBack)
        local descTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(bkgSp), G_getH(sxBkg)-50),nil)
        descTv:setTableViewTouchPriority(-(self.layerNum-1)*20-(self.touchNum+2))
        descTv:setPosition(ccp(0,10))
        sxBkg:addChild(descTv,2)
        descTv:setMaxDisToBottomOrTop(80)
    else
        G_addWrapLb(sxBkg, ccp(30, G_getH(sxBkg)*0.5), getlocal("airship_lb_upgradeNoAttribute"), G_getLS(20,16), self.thisW-60, {anchorCcp=ccp(0, 0.5), lbType="center"})
    end
    
    if self:checkIsDisplay() == false then
        -- btn
        local function sureFun()
            local sid=self.airTb[self.leftIdx].sInfo.sid
            warAirShipTroopsVoApi:setTempAirShipId(self.troopsType, sid)
            self:updateUI()
            if self.refreshFunc then
                self.refreshFunc(sid)
            end
        end

        -- 卸下
        local function unload()
            warAirShipTroopsVoApi:setTempAirShipId(self.troopsType, nil)
            -- warAirShipTroopsVoApi:setAirShipId(self.troopsType, nil)
            self:updateUI()
            if self.refreshFunc then
                self.refreshFunc()
            end
        end

        local sid=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
        local isOut=warAirShipTroopsVoApi:isOut(self.airTb[self.leftIdx].sInfo.sid)

        local function selectFun()
            if #allDescStrTb <= 0 then
                if self.curShipInfo.quality <= 1 then
                    G_showTipsDialog(getlocal("ac_ftyx_fthy_select_tips1"))
                    return
                end
            end
            if isOut == true then -- 已派出的
                G_showTipsDialog(getlocal("ac_ftyx_fthy_select_tips2"))
            else
                if self.refreshFunc then
                    self.refreshFunc(self.curShipInfo.sid)
                end
                self:close()
            end
        end
        if self.isFtyx then
            local btnFight = G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("ac_yjxd_select"), "newUI_btn4.png", "newUI_btn4.png", selectFun, {anchorCcp=ccp(0.5,0), touchNum=self.touchNum+1})
        else
            if isOut == true then -- 已派出的
                G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("superEquip_battle"), "newUI_btn4.png", "newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,0), enabled=false})
            elseif self:checkCanFight(self.curShipInfo.sid) == false then
                G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("warAirShip_lb_canNotFight"), "newUI_btn4.png", "newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,0), enabled=false})
            else
                -- 临时的推荐出战的
                if self.curShipInfo.sid==sid  then -- 已出战
                    if self.notTouch == true then
                        G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("warAirShip_fight_btn_ycz"), "newUI_btn4.png", "newUI_btn4.png", unload, {anchorCcp=ccp(0.5,0), touchNum=self.touchNum+1, enabled=false})
                    else
                        G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("accessory_unware"), "newUI_btn6.png", "newUI_btn6.png", unload, {anchorCcp=ccp(0.5,0), touchNum=self.touchNum+1})
                    end
                else -- 空闲的
                    local btnFight = G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5,10), getlocal("warAirShip_fight_btn_cz"), "newUI_btn4.png", "newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,0), touchNum=self.touchNum+1})
                    if self.notTouch == true then
                        btnFight:setEnabled(false)
                    end
                end
            end
        end
    end
end

function warAirShipTroopsPanel:airSip_eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.airShipW, self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function tabFun(a,b,tag)
            if self.airShipTv:getScrollEnable()==true and self.airShipTv:getIsScrolled()==false then
                print(a,b,tag)
                self.leftIdx=tag
                self:updateUI()
            end
        end

        for k,v in pairs(self.airTb) do
            local sx=self.airShipCellW*(k-0.5)
            local sy=self.tvH*0.5

            local bkgPic="warAirShip_troops_sipBkg"..v.sInfo.quality..".png"
            local bkgSp=G_addSp(cell, ccp(sx, sy), bkgPic, {anchorCcp=ccp(0.5,0.5), childNum=1})

            local aSp = G_showAirShip(v.sInfo.sid, nil, true, true, tabFun)
            local scale=math.min(self.airShipCellW/G_getW(aSp), self.tvH/G_getH(aSp))
            aSp:setScale(scale)
            aSp:setAnchorPoint(ccp(0.5,0.5))
            aSp:setTag(k)
            aSp:setPosition(sx, sy)
            aSp:setTouchPriority(-(self.layerNum-1)*20-(self.touchNum+1))
            cell:addChild(aSp,3)

            local isOut=warAirShipTroopsVoApi:isOut(v.sInfo.sid)
            if isOut then
                G_addSp(cell, ccp(30, sy+20), "warAirShip_troops_fight.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
            end

            local curId=warAirShipTroopsVoApi:getTempAirShipId(self.troopsType)
            if v.sInfo.sid==curId then
                G_addSp(cell, ccp(sx+30, sy-20), "warAirShip_troops_gou.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
            end
        end

        return cell
    end
end

-- 保存多支预设部队的战斗中判断某架飞艇是不是可以上阵
function warAirShipTroopsPanel:checkCanFight(asId)
    local canFight = true
    local canNotUseTb = warAirShipTroopsVoApi:getCanNotUse(self.troopsType)
    for k, v in pairs(canNotUseTb) do
        if asId == v then
            canFight = false
            do break end
        end
    end
    return canFight
end

function warAirShipTroopsPanel:checkIsDisplay()
    if self.troopsType == nil and self.displayKey ~= nil then
        return true
    else
        return false
    end
end

