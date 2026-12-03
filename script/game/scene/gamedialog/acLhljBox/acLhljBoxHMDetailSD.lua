-- 联合利剑 航母属性详情、装配弹板
acLhljBoxHMDetailSD=newSmallDialog:new()

function acLhljBoxHMDetailSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLhljBoxHMDetailSD:disposeOther()

end

function acLhljBoxHMDetailSD:initOtherParams(params)
    if params.otherParams then
        self.otherParams = params.otherParams
    else
        self.otherParams = {}
    end
end

function acLhljBoxHMDetailSD:initContent()

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_box_up_bg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 关闭按钮
    local titleBg = G_addSp(bg,ccp(bgW / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("serverSeaWarTeam_reportDetail"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    -- 船基础信息（图标、名字、品质）
    self.troopId = self.otherParams.tid
    self.troopCfg = acLhljBoxVoApi:getTroopsCfgById(self.troopId)
    self.attrTb = acLhljBoxVoApi:getShipDetailData(self.troopId)[4]

    self:addBaseInfo()

    -- 属性信息
    self:addAttInfo()

    -- 技能数据
    self:addSkills()

    -- 装配按钮
    local btnY = 80
    local function equipFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==334 then
            crazyTankGuideMgr:hidingGuild()
        end
        if self.otherParams.confirmFunc then
            self.otherParams.confirmFunc()
        end
        self:close()
    end
    local btnStr = self.otherParams.btnStr or getlocal("confirm")
    local btnPic = "ac_lhlj_btn_yellow.png"
    local equipBtn = G_addBtn(self.panelBg, self.layerNum, ccp(self.bgW/2, btnY), btnStr, btnPic, btnPic, equipFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
    local btnLb = tolua.cast(equipBtn:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(51, 51, 51))
    end

    if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==333)then
        crazyTankGuideMgr:toNextStep()
    end
end

function acLhljBoxHMDetailSD:addBaseInfo()
    local conbg = G_addScale9Sp(self.panelBg, ccp(self.bgW/2, self.bgH-50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,210), {anchorCcp = ccp(0.5,1)})
    
    local bgPic = acLhljBoxVoApi:getEquipInfoBg(self.troopCfg.quality)
    local eq_bg = G_addSp(conbg,ccp(150, G_getH(conbg) - 10),bgPic,{anchorCcp = ccp(0.5, 1)})

    local epic = acLhljBoxVoApi:getShipInfoPic(self.troopId)
    local eqIcon = G_addSp(eq_bg,getCenterPoint(eq_bg),epic,{scale = 1,anchorCcp = ccp(0.5,0.5)})
    -- 名字
    local name = acLhljBoxVoApi:getShipName(self.troopId)
    local eq_lb = G_addWrapLb(conbg,ccp(G_getPx(eq_bg)+G_getW(eq_bg)/2+20, G_getH(conbg)-60),name,G_getLS(18,16), 180, {fColor = ccc3(37,57,64),anchorCcp=ccp(0, 1), lbType="left", childNum=2})
    local eq_nbg = G_addScale9Sp(eq_lb, getCenterPoint(eq_lb), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(210, G_getH(eq_lb)+20), {childNum=-1, anchorCcp = ccp(0.5, 0.5)})

    -- 角标
    if self.troopCfg.tType == 8 then
        local shipLv = self.troopCfg.lv
        G_addSp(conbg, ccp(G_getPx(eq_bg)+G_getW(eq_bg)/2+213, G_getPy(eq_bg)+10),"ac_lhlj_hm_t"..shipLv..".png",{noTouch=true, childNum=1, anchorCcp=ccp(1, 1)})
    end

end

function acLhljBoxHMDetailSD:addAttInfo()
    local tvBg = G_addScale9Sp(self.panelBg, ccp(self.bgW/2, G_getH(self.panelBg) - 253), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(490,178), { anchorCcp = ccp(0.5,1)})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_getW(tvBg),170),nil)
    self.tv:setPosition(ccp(0, 4))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tvBg:addChild(self.tv,1)
end

function acLhljBoxHMDetailSD:eventHandler(handler,fn,idx,cel)
    local cellW = 490
    local cellH = 42
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(490, cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local k = idx + 1
        local cellData  =  self.attrTb[idx + 1]

        if cellData then
            local line1 = G_addSp(cell,ccp(10,0),"ac_lhlj_detail_line1.png",{anchorCcp = ccp(0,0)})
            local line2 = G_addSp(cell,ccp(10,0),"ac_lhlj_detail_line2.png",{anchorCcp = ccp(0,1)})
            local line3 = G_addSp(cell,ccp(10,0),"ac_lhlj_detail_line3.png",{anchorCcp = ccp(0,0)})
            
            local title = G_addWrapLb(cell,ccp(50, cellH/2),getlocal(string.format("crazytank_property_%s", cellData.key), {""}),G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
            local desc = G_addWrapLb(cell,ccp(cellW - 45, cellH/2),acLhljBoxVoApi:formatAttributeValue(cellData.key, cellData.value),G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
            if k == SizeOfTable(self.attrTb) then
                line2:setVisible(false)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acLhljBoxHMDetailSD:addSkills()
    if not(self.troopCfg.buffs) or SizeOfTable(self.troopCfg.buffs) <= 0 then
        do return end
    end
    local skillBg = G_addScale9Sp(self.panelBg, ccp(self.bgW/2, self.bgH-440), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(490, 108), {anchorCcp = ccp(0.5,1), childNum=1})
    local iconY = skillBg:getPositionY() - G_getH(skillBg)/2
    local iconW = 90
    local iconSpace = 20
    local beginX = 70 + iconW/2

    local buffs = self.troopCfg.buffs
    local function touchIcon(a, b, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        local bid = buffs[tag]
        local lbX = self.panelBg:getPositionX()-G_getW(self.panelBg)/2+beginX+(tag-1)*(iconW+iconSpace)
        local lbY = self.panelBg:getPositionY()-G_getH(self.panelBg)/2+iconY+52
        self:showBuffTips(bid, lbX, lbY)
    end
    for k, v in pairs(buffs) do
        local bIconPic, name, desc = acLhljBoxVoApi:getHMBuffInfo(v)
        local bIcon = G_addSp(self.panelBg, ccp(beginX + (k-1)*(iconW+iconSpace), iconY), bIconPic, {anchorCcp = ccp(0.5, 0.5), layerNum=self.layerNum, callFun=touchIcon, touchNum=3, tag=k})
        bIcon:setScale(iconW/G_getW(bIcon))
    end
end

function acLhljBoxHMDetailSD:showBuffTips(bid, lbX, lbY)
    local bIconPic, name, desc = acLhljBoxVoApi:getHMBuffInfo(bid)
    local descPanel
    local function closeTips()
        descPanel:removeFromParentAndCleanup(true)
        descPanel=nil
    end
    descPanel = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 3, layerNum=self.layerNum, anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=5, callFun = closeTips})

    local lbW = 220
    local descLb = G_addWrapLb(descPanel,ccp(lbX, lbY), desc, 16, lbW, {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5, 0), lbType="left", lbTypeV="bottom", childNum=2})
    local nameLb = G_addLb(descPanel, ccp(lbX-lbW/2, lbY+G_getH(descLb)+3), name, 18, {fColor = ccc3(37,57,64), anchorCcp = ccp(0, 0), childNum=2, bold=true})

    local bgH = G_getH(descLb)+3+G_getH(nameLb)+30
    local lbBg = G_addScale9Sp(descPanel, ccp(lbX, lbY - 15), "ac_lhlj_hm_buffDescBg.png", CCRect(34, 34, 1, 1), CCSizeMake(lbW+40, bgH), {childNum = 1, anchorCcp = ccp(0.5, 0)})
end