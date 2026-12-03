zjdmxEquipDetailSD=newSmallDialog:new()

function zjdmxEquipDetailSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.noTouchBg = true
    
	return nc
end

function zjdmxEquipDetailSD:initOtherParams(params)
    self.pos = params.pos
    self.isShip = params.isShip
end

function zjdmxEquipDetailSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local mw,mh = 554,580

    local ename,level,quaity,attrTb,power = self.dataTb[1],self.dataTb[2],self.dataTb[3],self.dataTb[4],self.dataTb[5]
    if self.isShip then
        self.attrTb = attrTb --zjdmxVoApi:getEquipAttrTb(attrTb)
    else
        self.attrTb = zjdmxVoApi:getAccessoryAttr(self.dataTb)
        local skillId = zjdmxVoApi:getCfg().eqlsit2[self.dataTb[1]].sid
        if skillId then
            local nameStr = getlocal("zjdmx_skill_name_"..string.sub(skillId, 1, 2))
            local descStr = getlocal("ac_zjdmx_main_ui_equip_desc", {nameStr})
            table.insert(self.attrTb,#self.attrTb+1, {key = "skill",value = descStr, sortIdx=99999})
        end
    end

    local closeFunc = function()
        self:close()
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 1,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})
  

    local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH - 224), "zjdmx_panel_bkg2.png", CCRect(5,5, 1, 1), CCSizeMake(mw,mh), { anchorCcp = ccp(0.5,1)})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})

    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("planeRefit_attributeDetails"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local mid_black = G_addScale9Sp(bg, ccp(mw / 2,G_getH(bg) - 253), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(466,278), { anchorCcp = ccp(0.5,1)})

    local conbg = G_addSp(bg, ccp(mw / 2,mh - 49), "zjdmx_panel_bkg.png", {anchorCcp = ccp(0.5,1)})

    local pic = zjdmxVoApi:getEquipInfoBg(quaity)
    local eq_f = G_addSp(conbg,ccp(10,G_getH(conbg) - 16),pic,{anchorCcp = ccp(0,1)})

    local epic 
    if self.isShip then
        epic = zjdmxVoApi:getShipInfoPic(self.dataTb[1])
    else
        epic = zjdmxVoApi:getEquipPic(ename)
    end
    local eqIcon = G_addSp(eq_f,ccp(G_getW(eq_f) / 2,G_getH(eq_f) / 2),epic,{anchorCcp = ccp(0.5,0.5)})

    local sp_pos = G_addSp(eq_f,ccp(6,G_getH(eq_f) - 6),"ac_lhlj_tx_f.png",{anchorCcp = ccp(0,1)})

    local tlb = G_addWrapLb(sp_pos,getCenterPoint(sp_pos),getlocal("ac_eq_info_pos",{self.pos}),G_getLS(16,16),G_getW(sp_pos), {anchorCcp=ccp(0.5,0.5), lbType="center"})

    local nbg = G_addScale9Sp(conbg, ccp(290,G_getH(conbg) - 54), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(207.5,35.5), { anchorCcp = ccp(0,1)})

    local nameStr, color = zjdmxVoApi:getEquipNameAndColor(ename, quaity)
    if self.isShip then
        nameStr = zjdmxVoApi:getShipName(ename)
        sp_pos:setVisible(false)
    end
    local eq_lb = G_addWrapLb(nbg,ccp(22,G_getH(nbg) / 2),nameStr,G_getLS(18,16),G_getW(nbg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0,0.5), lbType="left"})

    local lv_bg = G_addSp(conbg,ccp(G_getW(conbg) - 16,G_getH(conbg) - 30),"ac_lhlj_levle_bg8.png",{anchorCcp = ccp(1,1)})

    if self.isShip then
        local lv_lb = G_addSp(lv_bg,ccp(G_getW(lv_bg) / 2,G_getH(lv_bg) / 2),"ac_lhlj_ship_lmlv_" .. level ..".png",{anchorCcp = ccp(0.5,0.5)})
    else
        local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"LVx" .. level, G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})
    end
    

    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(464,266),nil)
    self.tv1:setPosition(ccp(9,4))
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-10)
    mid_black:addChild(self.tv1,1)
end

function zjdmxEquipDetailSD:eventHandler1(handler,fn,idx,cel)
    local mW = 464
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(mW,42)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local mh = 42
        local k = idx + 1
        local cellData  =  self.attrTb[idx + 1]
        if cellData then
            local line1 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line1.png",{anchorCcp = ccp(0,0)})
            local line2 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line2.png",{anchorCcp = ccp(0,1)})
            local line3 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line3.png",{anchorCcp = ccp(0,0)})
            
            if cellData.key=="skill" then
                G_addWrapLb(cell,ccp(15,mh / 2), cellData.value, G_getLS(16,14),500, {fColor = ccc3(207,88,41),anchorCcp=ccp(0,0.5), lbType="left"})
            else
                local title = G_addWrapLb(cell,ccp(15,mh / 2),getlocal(string.format("zjdmx_property_%s", cellData.key), {""}),G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
                local desc = G_addWrapLb(cell,ccp(mW - 40,mh / 2),zjdmxVoApi:formatAttributeValue(cellData.key, cellData.value),G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
                if k == SizeOfTable(self.attrTb) then
                    line2:setVisible(false)
                end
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

function zjdmxEquipDetailSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




