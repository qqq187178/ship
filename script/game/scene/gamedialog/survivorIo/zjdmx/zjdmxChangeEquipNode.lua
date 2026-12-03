
zjdmxChangeEquipNode= {}

function zjdmxChangeEquipNode:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.proLbArr = {}
    self.eak = zjdmxVoApi:getCfg().sort
    return nc
end

--设置对话框里的tableView
function zjdmxChangeEquipNode:init(layerNum,parent)
    local node = CCLayer:create()
    self.bgLayer = node
    self.layerNum=layerNum
    self.parent=parent
    self.bgLayer.ctrl = self
    self:initBg()
    self:initView()
    return self.bgLayer
end

function zjdmxChangeEquipNode:initBg()

    local blackMask = G_addBlackLayer(self.bgLayer, 1)

    local closeFunc = function()
        self:dispose()
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {opacity = 0,layerNum = self.layerNum ,anchorCcp = ccp(0,0)})
  
    local close = G_addSp(self.bgLayer,ccp(G_SW - 47,797),"ac_lhlj_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,0)})
    G_addSp(close,ccp(31,4),"ac_lhlj_close2.png",{anchorCcp=ccp(0,0)})
    self.close = close
end

function zjdmxChangeEquipNode:initView()

    self.vo = zjdmxVoApi:getVo()
    self.cfg = zjdmxVoApi:getCfg()

    local eId = self.vo.lastlottery[1][1]
    self.useindex = zjdmxVoApi:getEquipIndexById(eId)

    self.curEquip = self.vo.used[self.useindex]
    self.newEquip = self.vo.lastlottery[1]

    if self.curEquip then
        self:initCurEquipNode()
    else
        self.close:setPositionY(455)
    end

    self:initNewEquipNode()
end

function zjdmxChangeEquipNode:initCurEquipNode()

    if self.node1 then
        self.node1:removeFromParentAndCleanup(true)
        self.node1 = nil
    end

    local mw,mh = 554,338
    local node = CCNode:create()
    node:setAnchorPoint(ccp(0.5,0))
    node:setContentSize(CCSizeMake(mw, mh))
    node:setPosition(ccp(G_SW / 2,453))
    self.bgLayer:addChild(node,1)
    self.node1 = node

    self.attrTb1 = zjdmxVoApi:getAccessoryAttr(self.curEquip) or {}
    local skillId = zjdmxVoApi:getCfg().eqlsit2[self.curEquip[1]].sid
    if skillId then
        local nameStr = getlocal("zjdmx_skill_name_"..string.sub(skillId, 1, 2))
        local descStr = getlocal("ac_zjdmx_main_ui_equip_desc", {nameStr})
        table.insert(self.attrTb1,#self.attrTb1+1, {key = "skill",value = descStr, sortIdx=99999})
    end
    table.remove(self.attrTb1, 1)

    G_addSp(node,ccp(0,10),"zjdmx_equip_Bkg.png",{anchorCcp = ccp(0,0)})

    local tlb = G_addWrapLb(node,ccp(mw*0.5, mh-16),getlocal("ac_change_eq_title1"),G_getLS(22,20),mw, {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- local conbg = G_addScale9Sp(node, ccp(mw / 2,mh - 50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,265), {anchorCcp = ccp(0.5,1)})
    -- G_addSp(node, ccp(mw / 2,mh - 50), "zjdmx_panel_bkg.png", {anchorCcp = ccp(0.5,1)})

    local bgPic = zjdmxVoApi:getEquipInfoQuaityBg(self.curEquip[3])
    local eq_bg = G_addSp(node,ccp(111,mh - 62),bgPic,{anchorCcp = ccp(0.5,1)})

    local cfg = zjdmxVoApi:getCfg()
    local eidx = cfg.eqlsit2[self.curEquip[1]].p
    if cfg.cSkin[eidx]==1 then
        G_addSp(eq_bg,ccp(0,G_getH(eq_bg)),"zjdmx_euqip_icon_zb.png",{anchorCcp = ccp(0,1), childNum=9})
    end

    local epic = zjdmxVoApi:getEquipPic(self.curEquip[1])
    local eqIcon = G_addSp(eq_bg,ccp(G_getW(eq_bg) / 2,G_getH(eq_bg) / 2),epic,{anchorCcp = ccp(0.5,0.5)})

    local lv_bg = G_addSp(eq_bg,ccp(G_getW(eq_bg),G_getH(eq_bg) - 6),"ac_lhlj_levle_bg8.png",{anchorCcp = ccp(1,1)})

    -- local lv_lb = G_addLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"lv." .. self.curEquip[2],18,{anchorCcp = ccp(0.5,0.5)})
    local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"LVx" .. self.curEquip[2], G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})


    local eq_nbg = G_addScale9Sp(node, ccp(190,G_getPy(eq_bg)), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(329.5,34.5), { anchorCcp = ccp(0,1)})

    local nameStr, color = zjdmxVoApi:getEquipNameAndColor(self.curEquip[1], self.curEquip[3])
    local eq_lb = G_addWrapLb(eq_nbg,ccp(22,G_getH(eq_nbg) / 2),nameStr,G_getLS(18,16),G_getW(eq_nbg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0,0.5), lbType="left"})

    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(329.5,205),nil)
    self.tv1:setPosition(ccp(189,33))
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv1:setMaxDisToBottomOrTop(80)
    node:addChild(self.tv1,1)
end

function zjdmxChangeEquipNode:eventHandler1(handler,fn,idx,cel)
    local mW = 329
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb1) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local data = self.attrTb1[idx + 1]
        local H = data.isFj and 41 or 35
        tmpSize = CCSizeMake(mW,H)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local eak = self.eak
        local k = idx + 1
        local cellData  =  self.attrTb1[k]
        local mh = cellData.isFj and 41 or 35
        if cellData then
            local th = cellData.isFj and mh - 13 or mh / 2
            local line = G_addSp(cell,ccp(0,mh),"ac_lhlj_row_line.png",{anchorCcp = ccp(0,1)})
            if cellData.key=="skill" then
                G_addWrapLb(cell,ccp(15,th),cellData.value,G_getLS(16,14),310, {fColor = ccc3(207,88,41),anchorCcp=ccp(0,0.5), lbType="left"})
            else
                local str = cellData.isFj and getlocal(string.format("zjdmx_property_%s", cellData.key), {""}) or getlocal("zjdmx_property_" .. cellData.key, {""})
                local title = G_addWrapLb(cell,ccp(15,th),str,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
                local valueLb = cellData.isFj and zjdmxVoApi:formatAttributeValue(cellData.key, cellData.value) or zjdmxVoApi:formatAttributeValue(cellData.key, cellData.value)
                local desc = G_addWrapLb(cell,ccp(mW - 40,mh / 2),valueLb,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
            end
            local line3 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line3.png",{scaleY = mh / 43, anchorCcp = ccp(0,0)})
            local line1 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line4.png",{anchorCcp = ccp(0,0)})
            
            if cellData.isFj then
                local dstr = zjdmxVoApi:getAttributeSimpleDesc(cellData.key)
                local title_des = G_addWrapLb(cell,ccp(15,mh - 35),dstr,G_getLS(14,14),160, {fColor = ccc3(62,146,182),anchorCcp=ccp(0,0.5), lbType="left"})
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

---------------------------------------------------以下是新装备----------------------------------------------

function zjdmxChangeEquipNode:initNewEquipNode()

    if self.node2 then
        self.node2:removeFromParentAndCleanup(true)
        self.node2 = nil
    end

    local mw,mh = 554,435
    local node = CCNode:create()
    node:setAnchorPoint(ccp(0.5,0))
    node:setContentSize(CCSizeMake(mw, mh))
    node:setPosition(ccp(G_SW / 2,15))
    self.bgLayer:addChild(node,1)
    self.node2 = node

    self.attrTb2 = zjdmxVoApi:getAccessoryAttr(self.newEquip) or {}
    local skillId = zjdmxVoApi:getCfg().eqlsit2[self.newEquip[1]].sid
    if skillId then
        local nameStr = getlocal("zjdmx_skill_name_"..string.sub(skillId, 1, 2))
        local descStr = getlocal("ac_zjdmx_main_ui_equip_desc", {nameStr})
        table.insert(self.attrTb2,#self.attrTb2+1, {key = "skill",value = descStr, sortIdx=99999})
    end

    -- G_addSp_noPlist(node, "public/acLhlj/ac_lhlj_chge_eqip_bg1.png", ccp(0,0), {anchorCcp=ccp(0,0)})
    
    G_addSp(node,ccp(0,-16),"zjdmx_equip_newBkg.png",{anchorCcp = ccp(0,0)})

    local tlb = G_addWrapLb(node,ccp(mw*0.5, mh-16),getlocal("ac_change_eq_title2"),G_getLS(22,20),mw, {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    -- G_addSp(node, ccp(mw / 2,mh - 50), "zjdmx_panel_bkg.png", {anchorCcp = ccp(0.5,1)})
    -- local conbg = G_addScale9Sp(node, ccp(mw / 2,mh - 50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,265), {anchorCcp = ccp(0.5,1)})
    
    local bgPic = zjdmxVoApi:getEquipInfoQuaityBg(self.newEquip[3])
    local eq_bg = G_addSp(node,ccp(111,mh - 62),bgPic,{anchorCcp = ccp(0.5,1)})

    local cfg = zjdmxVoApi:getCfg()
    local eidx = cfg.eqlsit2[self.newEquip[1]].p
    if cfg.cSkin[eidx]==1 then
        G_addSp(eq_bg,ccp(0,G_getH(eq_bg)),"zjdmx_euqip_icon_zb.png",{anchorCcp = ccp(0,1), childNum=9})
    end

    local epic = zjdmxVoApi:getEquipPic(self.newEquip[1])
    local eqIcon = G_addSp(eq_bg,ccp(G_getW(eq_bg) / 2,G_getH(eq_bg) / 2),epic,{anchorCcp = ccp(0.5,0.5)})

    local lv_bg = G_addSp(eq_bg,ccp(G_getW(eq_bg),G_getH(eq_bg) - 6),"ac_lhlj_levle_bg8.png",{anchorCcp = ccp(1,1)})

    -- local lv_lb = G_addLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"lv." .. self.newEquip[2],18,{anchorCcp = ccp(0.5,0.5)})

    local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"LVx" .. self.newEquip[2], G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})


    local eq_nbg = G_addScale9Sp(node, ccp(190,G_getPy(eq_bg)), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(329.5,34.5), { anchorCcp = ccp(0,1)})

    local nameStr, color = zjdmxVoApi:getEquipNameAndColor(self.newEquip[1], self.newEquip[3])
    local eq_lb = G_addWrapLb(eq_nbg,ccp(22,G_getH(eq_nbg) / 2),nameStr,G_getLS(18,16),G_getW(eq_nbg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0,0.5), lbType="left"})
    

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(329.5,203),nil)
    self.tv2:setPosition(ccp(188,136))
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv2:setMaxDisToBottomOrTop(80)
    node:addChild(self.tv2,1)

    local posx = mw /2
    if self.curEquip then
        posx = mw /2 + 20 + 95
        -- local allup, up = zjdmxVoApi:equipCompare(self.newEquip, self.curEquip)
        local mcFunc = function()
            if self.newEquip[5]>self.curEquip[5] then
                local function onConfirm()
                    self:saleEquipHandle(1)
                end
                local params = {
                    layerNum = self.layerNum + 5,
                    okCallBack = onConfirm,
                    contertText = getlocal("zjdmx_change_equip_tips"),
                }
                smallDialog:showLhljSureAndCancle(params)
                -- 确认提示
                -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("crazytank_saleequipconfirm"),nil,self.layerNum+2)
            else
                self:saleEquipHandle(1)
            end
        end --
        local mc_btn = G_addSp(node,ccp(mw /2 - 20 - 95 ,0),"ac_lhlj_btn_red.png",{clickWait = true,callFun = mcFunc,layerNum =self.layerNum, anchorCcp=ccp(0.5,0)})
        local mc_title = G_addWrapLb(mc_btn,getCenterPoint(mc_btn),getlocal("crazytank_btn_cs"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
        
    end
    local arr = {354,365}
   
    local zbFunc = function()
        if self.curEquip and self.newEquip[5]<self.curEquip[5] then
            local function onConfirm()
                local isAuto = G_getCache("zjdmx_equip_autoFJ")
                self:useEquipHandle(isAuto=="true" and self.curEquip and function() self:saleEquipHandle(1) end)
            end
            local params = {
                layerNum = self.layerNum + 5,
                okCallBack = onConfirm,
                contertText = getlocal("zjdmx_change_equip_tips2"),
            }
            smallDialog:showLhljSureAndCancle(params)
        else
            local isAuto = G_getCache("zjdmx_equip_autoFJ")
            self:useEquipHandle(isAuto=="true" and self.curEquip and function() self:saleEquipHandle(1) end)
        end
    end
    local zb_btn = G_addSp(node,ccp(posx,0),"ac_lhlj_btn_blue.png",{clickWait = true,callFun = zbFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    local zb_title = G_addWrapLb(zb_btn,getCenterPoint(zb_btn),getlocal("mergeShop_superequip"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    local checkBoxGou
    local function selectFun()
        checkBoxGou:setVisible(not checkBoxGou:isVisible())
        G_setCache("zjdmx_equip_autoFJ", checkBoxGou:isVisible() and "true" or "false")
    end
    local checkBox = G_addSp(node,ccp(300,92),"zjdmx_equip_gouBkg.png",{callFun = selectFun,layerNum =self.layerNum,anchorCcp=ccp(0.5,0.5)})
    checkBoxGou = G_addSp(node,ccp(300,92),"zjdmx_equip_gou.png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(node,ccp(G_getPx(checkBox)+25, G_getPy(checkBox)),getlocal("zjdmx_equip_autoFJ"),G_getLS(18,16),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    checkBoxGou:setVisible(G_getCache("zjdmx_equip_autoFJ")=="true")
end

function zjdmxChangeEquipNode:eventHandler2(handler,fn,idx,cel)
    local mW = 329
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb2) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local data = self.attrTb2[idx + 1]
        local H = data.isFj and 41 or 35
        tmpSize = CCSizeMake(mW,H)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local checkUp = function(up,kIdx)
            local fidx = kIdx-1
            for k,v in pairs(self.newEquip[4][5]) do
                if v[1]==self.attrTb2[kIdx].key then
                    fidx = k+2
                end
            end
            local diffpic = nil
            if up[fidx] == 1 then    --因为第一位塞了个战力
                diffpic = "ac_lhlj_attr_up.png"
            elseif up[fidx] == -1 then
                diffpic = "ac_lhlj_attr_down.png"
            end
            return diffpic
        end
        local k = idx + 1
        -- local eak = self.eak
        local cellData = self.attrTb2[k]
        local mh = cellData.isFj and 41 or 35
        if cellData then
            if k==1 then
                local zdl1 = self.newEquip[5] and self.newEquip[5] or 0
                local zdl2 = self.curEquip and self.curEquip[5] or 0
                local numLb = G_addLb(cell,ccp(mW - 10,mh / 2),  zdl1<zdl2 and (zdl1-zdl2) or "+"..(zdl1-zdl2), 18, {fColor=(zdl1>=zdl2 and ccc3(9,145,89) or ccc3(203,59,59)),anchorCcp=ccp(1,0.5)})
                G_addLb(cell,ccp(mW-12-G_getW(numLb),mh / 2),getlocal("zjdmx_ui_zl"),G_getLS(18,16), {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5)})
                if zdl1>=zdl2 then
                    G_addSp(cell,ccp(0,0),"zjdmx_changeEquip_cellBkg_green.png",{anchorCcp = ccp(0,0), childNum=1})
                else
                    G_addSp(cell,ccp(0,0),"zjdmx_changeEquip_cellBkg_red.png",{anchorCcp = ccp(0,0), childNum=1})
                end
                return cell
            end
            local th = cellData.isFj and mh - 13 or mh / 2
            local str = cellData.isFj and getlocal(string.format("zjdmx_property_%s", cellData.key), {""}) or getlocal("zjdmx_property_" .. cellData.key, {""})
            local allup, up = zjdmxVoApi:equipCompare(self.newEquip, self.curEquip)
            local line = G_addSp(cell,ccp(0,mh),"ac_lhlj_row_line.png",{anchorCcp = ccp(0,1)})
            if cellData.key=="skill" then
                G_addWrapLb(cell,ccp(15,th),cellData.value,G_getLS(16,14),310, {fColor = ccc3(207,88,41),anchorCcp=ccp(0,0.5), lbType="left"})
            else
                local title = G_addWrapLb(cell,ccp(15,th),str,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
                local valueLb = zjdmxVoApi:formatAttributeValue(cellData.key, cellData.value)
                local desc = G_addWrapLb(cell,ccp(mW - 40,mh / 2),valueLb,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})

                local ipimg = checkUp(up,k)
                if ipimg then
                    local upsp = G_addSp(cell,ccp(mW - 10,mh / 2),ipimg,{anchorCcp = ccp(1,0.5)})
                end
            end
            local line3 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line3.png",{scaleY = mh / 43, anchorCcp = ccp(0,0)})
            local line1 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line4.png",{anchorCcp = ccp(0,0)})
            
            
            if cellData.isFj then
                local dstr = zjdmxVoApi:getAttributeSimpleDesc(cellData.key)
                local title_des = G_addWrapLb(cell,ccp(15,mh - 30),dstr,G_getLS(14,14),160, {fColor = ccc3(62,146,182),anchorCcp=ccp(0,0.5), lbType="left"})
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

function zjdmxChangeEquipNode:showNodeAni(able)
    local y = able and 0 or -519
    local move = CCMoveTo:create(0.3,ccp(0,y))
    local seq = G_getActionSequence({move})
    self.bgLayer:runAction(seq)
end

function zjdmxChangeEquipNode:dispose()
    eventDispatcher:dispatchEvent("zjdmx.message", {type = "close.equipView"})
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg1.png")
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg2.png")

    if self.node1 then
        self.node1:removeFromParentAndCleanup(true)
        self.node1 = nil
    end
    if self.node2 then
        self.node2:removeFromParentAndCleanup(true)
        self.node2 = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end


function zjdmxChangeEquipNode:useEquipHandle(callback)
    zjdmxVoApi:sockRequest("equip.use", {}, function (...)
        self.vo = zjdmxVoApi:getVo()

        eventDispatcher:dispatchEvent("zjdmx.message",{type = "equip.use"})
        
        if callback and type(callback) == "function" then
            callback()
        end

        if SizeOfTable(self.vo.lastlottery) > 0 then
            self:initView()
        else
            self:dispose()
        end
    end)
end

--出售或分解装备
function zjdmxChangeEquipNode:saleEquipHandle(ew, callback)
    local ew = 1 
    zjdmxVoApi:sockRequest("equip.sale", {ew = ew}, function (data)
        eventDispatcher:dispatchEvent("zjdmx.message",{type = "equip.sale"})
        if data.reward then
            self.parent:playTreasureBoxLotteryRewardsAnim(data.reward)
        else
            self.parent:refreshTopView()
        end

        if callback and type(callback) == "function" then
           
        end
        self:dispose()
    end)
end


