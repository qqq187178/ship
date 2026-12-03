
acLhljBoxChangeEquipNode= {}

function acLhljBoxChangeEquipNode:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.proLbArr = {}
    self.eak = acLhljBoxVoApi.eak
    return nc
end

--设置对话框里的tableView
function acLhljBoxChangeEquipNode:init(layerNum,parent)
    local node = CCLayer:create()
    self.bgLayer = node
    self.layerNum=layerNum
    self.parent=parent
    self.bgLayer.ctrl = self
    self:initBg()
    self:initView()
    return self.bgLayer
end

function acLhljBoxChangeEquipNode:initBg()

    local blackMask = G_addBlackLayer(self.bgLayer, 200)

    local closeFunc = function()
        self:dispose()
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {opacity = 0,layerNum = self.layerNum ,anchorCcp = ccp(0,0)})
  
    local close = G_addSp(self.bgLayer,ccp(G_SW - 47,797),"ac_lhlj_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,0)})
    G_addSp(close,ccp(31,4),"ac_lhlj_close2.png",{anchorCcp=ccp(0,0)})
    self.close = close
end

function acLhljBoxChangeEquipNode:initView()

    self.vo = acLhljBoxVoApi:getVo()
    self.cfg = acLhljBoxVoApi:getCfg()

    local eId = self.vo.lastlottery[1][1]
    self.useindex = acLhljBoxVoApi:getEquipIndexById(eId)

    self.curEquip = self.vo.used[self.useindex]
    self.newEquip = self.vo.lastlottery[1]

    if self.curEquip then
        self:initCurEquipNode()
    else
        self.close:setPositionY(455)
    end

    self:initNewEquipNode()
end

function acLhljBoxChangeEquipNode:initCurEquipNode()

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

    self.attrTb1 = acLhljBoxVoApi:getAccessoryAttr(self.curEquip[4],self.curEquip[5]) or {}

    G_addSp_noPlist(node, "public/acLhlj/ac_lhlj_chge_eqip_bg2.png", ccp(0,0), {anchorCcp=ccp(0,0)})
    
    local titleBg = G_addSp(node,ccp(mw / 2,mh + 3),"ac_lhlj_equip_tbg1.png",{anchorCcp = ccp(0.5,1)})

    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("ac_change_eq_title1"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local conbg = G_addScale9Sp(node, ccp(mw / 2,mh - 50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,265), {anchorCcp = ccp(0.5,1)})

    local bgPic = acLhljBoxVoApi:getEquipInfoQuaityBg(self.curEquip[3])
    local eq_bg = G_addSp(node,ccp(111,mh - 62),bgPic,{anchorCcp = ccp(0.5,1)})

    local epic = acLhljBoxVoApi:getEquipPic(self.curEquip[1])
    local eqIcon = G_addSp(eq_bg,ccp(G_getW(eq_bg) / 2,G_getH(eq_bg) / 2),epic,{anchorCcp = ccp(0.5,0.5)})

    local lv_bg = G_addSp(eq_bg,ccp(G_getW(eq_bg),G_getH(eq_bg) - 6),"ac_lhlj_levle_bg8.png",{anchorCcp = ccp(1,1)})

    -- local lv_lb = G_addLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"lv." .. self.curEquip[2],18,{anchorCcp = ccp(0.5,0.5)})
    local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"LVx" .. self.curEquip[2], G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})


    local eq_nbg = G_addScale9Sp(node, ccp(190,G_getPy(eq_bg)), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(329.5,34.5), { anchorCcp = ccp(0,1)})

    local nameStr, color = acLhljBoxVoApi:getEquipNameAndColor(self.curEquip[1], self.curEquip[3])
    local eq_lb = G_addWrapLb(eq_nbg,ccp(22,G_getH(eq_nbg) / 2),nameStr,G_getLS(18,16),G_getW(eq_nbg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0,0.5), lbType="left"})

    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(329.5,205),nil)
    self.tv1:setPosition(ccp(189,33))
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    node:addChild(self.tv1,1)
end

function acLhljBoxChangeEquipNode:eventHandler1(handler,fn,idx,cel)
    local mW = 329
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb1) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local data = self.attrTb1[idx + 1]
        local H = data.isFj and 41 or 30
        tmpSize = CCSizeMake(mW,H)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local eak = self.eak
        local k = idx + 1
        local cellData  =  self.attrTb1[k]
        local mh = cellData.isFj and 41 or 30
        if cellData then
            local th = cellData.isFj and mh - 13 or mh / 2
            local line = G_addSp(cell,ccp(0,mh),"ac_lhlj_row_line.png",{anchorCcp = ccp(0,1)})
            local str = cellData.isFj and getlocal(string.format("crazytank_property_%s", cellData.key), {""}) or getlocal("crazytank_property_" .. cellData.key, {""})
            local title = G_addWrapLb(cell,ccp(15,th),str,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
            
            local valueLb = cellData.isFj and acLhljBoxVoApi:formatAttributeValue(cellData.key, cellData.value) or acLhljBoxVoApi:formatAttributeValue(cellData.key, cellData.value)
            local desc = G_addWrapLb(cell,ccp(mW - 40,mh / 2),valueLb,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
            local line3 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line3.png",{scaleY = mh / 43, anchorCcp = ccp(0,0)})
            local line1 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line4.png",{anchorCcp = ccp(0,0)})
            
            if cellData.isFj then
                local dstr = acLhljBoxVoApi:getAttributeSimpleDesc(cellData.key)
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

---------------------------------------------------以下是新装备----------------------------------------------

function acLhljBoxChangeEquipNode:initNewEquipNode()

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

    self.attrTb2 = acLhljBoxVoApi:getAccessoryAttr(self.newEquip[4],self.newEquip[5]) or {}

    G_addSp_noPlist(node, "public/acLhlj/ac_lhlj_chge_eqip_bg1.png", ccp(0,0), {anchorCcp=ccp(0,0)})
    
    local titleBg = G_addSp(node,ccp(mw / 2,mh + 3),"ac_lhlj_equip_tbg2.png",{anchorCcp = ccp(0.5,1)})

    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("ac_change_eq_title2"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local conbg = G_addScale9Sp(node, ccp(mw / 2,mh - 50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,265), {anchorCcp = ccp(0.5,1)})
    
    local bgPic = acLhljBoxVoApi:getEquipInfoQuaityBg(self.newEquip[3])
    local eq_bg = G_addSp(node,ccp(111,mh - 62),bgPic,{anchorCcp = ccp(0.5,1)})

    local epic = acLhljBoxVoApi:getEquipPic(self.newEquip[1])
    local eqIcon = G_addSp(eq_bg,ccp(G_getW(eq_bg) / 2,G_getH(eq_bg) / 2),epic,{anchorCcp = ccp(0.5,0.5)})

    local lv_bg = G_addSp(eq_bg,ccp(G_getW(eq_bg),G_getH(eq_bg) - 6),"ac_lhlj_levle_bg8.png",{anchorCcp = ccp(1,1)})

    -- local lv_lb = G_addLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"lv." .. self.newEquip[2],18,{anchorCcp = ccp(0.5,0.5)})

    local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"LVx" .. self.newEquip[2], G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})


    local eq_nbg = G_addScale9Sp(node, ccp(190,G_getPy(eq_bg)), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(329.5,34.5), { anchorCcp = ccp(0,1)})

    local nameStr, color = acLhljBoxVoApi:getEquipNameAndColor(self.newEquip[1], self.newEquip[3])
    local eq_lb = G_addWrapLb(eq_nbg,ccp(22,G_getH(eq_nbg) / 2),nameStr,G_getLS(18,16),G_getW(eq_nbg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0,0.5), lbType="left"})
    

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(329.5,203),nil)
    self.tv2:setPosition(ccp(188,136))
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    node:addChild(self.tv2,1)

    local posx = mw /2
    if self.curEquip then
        posx = mw /2 + 20 + 95
        local allup, up = acLhljBoxVoApi:equipCompare(self.newEquip, self.curEquip)
        local mcFunc = function()
            if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==350)then
                crazyTankGuideMgr:toNextStep()
            end
            if allup then
                local function onConfirm()
                    self:saleEquipHandle(1)
                end
                local params = {
                    layerNum = self.layerNum + 5,
                    okCallBack = onConfirm,
                    contertText = getlocal("crazytank_saleequipconfirm"),
                }
                smallDialog:showLhljSureAndCancle(params)
                -- 确认提示
                -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("crazytank_saleequipconfirm"),nil,self.layerNum+2)
            else
                self:saleEquipHandle(1)
            end
        end --
        local mc_btn = G_addSp(node,ccp(mw /2 - 20 - 95 ,36),"ac_lhlj_btn_red.png",{clickWait = true,callFun = mcFunc,layerNum =self.layerNum, anchorCcp=ccp(0.5,0)})
        local mc_title = G_addWrapLb(mc_btn,getCenterPoint(mc_btn),getlocal("crazytank_btn_cs"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
        if not allup and not crazyTankGuideMgr:checkGuide(350) then
            crazyTankGuideMgr:setGuideStepField(350,mc_btn)
            crazyTankGuideMgr:showGuide(350)
        end
    end
    local arr = {354,365}
   
    local zbFunc = function()
        self:useEquipHandle()
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and G_table_contains(arr,crazyTankGuideMgr.curStep))then
            crazyTankGuideMgr:toNextStep()
        end
    end
    local zb_btn = G_addSp(node,ccp(posx,36),"ac_lhlj_btn_blue.png",{clickWait = true,callFun = zbFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    local zb_title = G_addWrapLb(zb_btn,getCenterPoint(zb_btn),getlocal("mergeShop_superequip"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    for k,v in ipairs(arr) do
        if not crazyTankGuideMgr:checkGuide(v) then
            crazyTankGuideMgr:setGuideStepField(v,zb_btn)
            crazyTankGuideMgr:showGuide(v)
            break
        end
    end
end

function acLhljBoxChangeEquipNode:eventHandler2(handler,fn,idx,cel)
    local mW = 329
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb2) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local data = self.attrTb2[idx + 1]
        local H = data.isFj and 41 or 30
        tmpSize = CCSizeMake(mW,H)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local checkUp = function(up,k)
            local diffpic = nil
            local zdl1 = self.newEquip[5] and self.newEquip[5] or 0
            local zdl2 = self.curEquip and self.curEquip[5] or 0
            if k == 1 and zdl1 and zdl2 then --战斗力特殊处理
                if type(zdl1) == "number" and type(zdl2) == "number" then
                    if zdl1 > zdl2 then
                        diffpic = "ac_lhlj_attr_up.png"
                    elseif zdl1 < zdl2 then
                        diffpic = "ac_lhlj_attr_down.png"
                    end
                end
            else
                if up[k - 1] == 1 then    --因为第一位塞了个战力
                    diffpic = "ac_lhlj_attr_up.png"
                elseif up[k -1] == -1 then
                    diffpic = "ac_lhlj_attr_down.png"
                end
            end
            return diffpic
        end
        local k = idx + 1
        local eak = self.eak
        local cellData = self.attrTb2[k]
        local mh = cellData.isFj and 41 or 30
        if cellData then
            local th = cellData.isFj and mh - 13 or mh / 2
            local str = cellData.isFj and getlocal(string.format("crazytank_property_%s", cellData.key), {""}) or getlocal("crazytank_property_" .. cellData.key, {""})
            local allup, up = acLhljBoxVoApi:equipCompare(self.newEquip, self.curEquip)
            local line = G_addSp(cell,ccp(0,mh),"ac_lhlj_row_line.png",{anchorCcp = ccp(0,1)})
            local title = G_addWrapLb(cell,ccp(15,th),str,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
            
            local valueLb = cellData.isFj and acLhljBoxVoApi:formatAttributeValue(cellData.key, cellData.value) or acLhljBoxVoApi:formatAttributeValue(cellData.key, cellData.value)
            local desc = G_addWrapLb(cell,ccp(mW - 40,mh / 2),valueLb,G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
            local line3 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line3.png",{scaleY = mh / 43, anchorCcp = ccp(0,0)})
            local line1 = G_addSp(cell,ccp(0,0),"ac_lhlj_detail_line4.png",{anchorCcp = ccp(0,0)})
            
            local ipimg = checkUp(up,k)
            if ipimg then
                local upsp = G_addSp(cell,ccp(mW - 10,mh / 2),ipimg,{anchorCcp = ccp(1,0.5)})
            end
            if cellData.isFj then
                local dstr = acLhljBoxVoApi:getAttributeSimpleDesc(cellData.key)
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

function acLhljBoxChangeEquipNode:showNodeAni(able)
    local y = able and 0 or -519
    local move = CCMoveTo:create(0.3,ccp(0,y))
    local seq = G_getActionSequence({move})
    self.bgLayer:runAction(seq)
end

function acLhljBoxChangeEquipNode:dispose()
    eventDispatcher:dispatchEvent("LhljBox.message", {type = "close.equipView"})
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg1.png")
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg2.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end


function acLhljBoxChangeEquipNode:useEquipHandle(callback)
    acLhljBoxVoApi:sockRequest("equip.use", {}, function (...)
        self.vo = acLhljBoxVoApi:getVo()

        eventDispatcher:dispatchEvent("LhljBox.message",{type = "equip.use"})
        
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
function acLhljBoxChangeEquipNode:saleEquipHandle(ew, callback)
    local ew = 1 
    acLhljBoxVoApi:sockRequest("equip.sale", {ew = ew}, function (data)
        eventDispatcher:dispatchEvent("LhljBox.message",{type = "equip.sale"})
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


