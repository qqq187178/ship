
acLhljBoxAddShipSD= {}

function acLhljBoxAddShipSD:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.proLbArr = {}
    return nc
end

--设置对话框里的tableView
function acLhljBoxAddShipSD:init(layerNum,parent)
    local node = CCLayer:create()
    self.bgLayer = node
    self.layerNum=layerNum
    self.parent=parent
    self.bgLayer.ctrl = self
    self:initBg()
    self:initView()
    return self.bgLayer
end

function acLhljBoxAddShipSD:initBg()
    local blackMask = G_addBlackLayer(self.bgLayer, 200)
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local closeFunc = function()
        eventDispatcher:dispatchEvent("LhljBox.message", {type = "close.equipView"})
        self:dispose()
    end
  
    local close = G_addSp(self.bgLayer,ccp(G_SW - 47,455),"ac_lhlj_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,0)})
    G_addSp(close,ccp(31,4),"ac_lhlj_close2.png",{anchorCcp=ccp(0,0)})
    self.close = close
end

function acLhljBoxAddShipSD:initView()

    self.vo = acLhljBoxVoApi:getVo()
    self.cfg = acLhljBoxVoApi:getCfg()

    self.troopID = self.vo.lastlottery[1].troopID
    self.troopCfg = acLhljBoxVoApi:getTroopsCfgById(self.troopID)

    self:initNewEquipNode()
end

---------------------------------------------------以下是新装备----------------------------------------------

function acLhljBoxAddShipSD:initNewEquipNode()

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

    self.attrTb2 = acLhljBoxVoApi:getShipAttr(self.troopID)

    G_addSp_noPlist(node, "public/acLhlj/ac_lhlj_chge_eqip_bg1.png", ccp(0,0), {anchorCcp=ccp(0,0)})
    
    local titleBg = G_addSp(node,ccp(mw / 2,mh + 3),"ac_lhlj_equip_tbg2.png",{anchorCcp = ccp(0.5,1)})

    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("ac_lhlj_ship_de_title"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local conbg = G_addScale9Sp(node, ccp(mw / 2,mh - 50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,265), {anchorCcp = ccp(0.5,1)})
    
    local bgPic = acLhljBoxVoApi:getEquipInfoQuaityBg(self.troopCfg.quality)
    local eq_bg = G_addSp(node,ccp(111,mh - 62),bgPic,{anchorCcp = ccp(0.5,1)})

    local epic = acLhljBoxVoApi:getShipInfoPic(self.troopID)
    local eqIcon = G_addSp(eq_bg,ccp(G_getW(eq_bg) / 2,G_getH(eq_bg) / 2),epic,{scale = 0.75,anchorCcp = ccp(0.5,0.5)})

    local lv_bg = G_addSp(eq_bg,ccp(G_getW(eq_bg),G_getH(eq_bg) - 6),"ac_lhlj_levle_bg8.png",{anchorCcp = ccp(1,1)})

    -- local lv_lb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"LVx" .. self.troopCfg.lv, G_LhljShipNumFontSrc, 18, {tag = 88,anchorCcp = ccp(0.5, 0.5)})
    
    local lv_lb = G_addSp(lv_bg,ccp(G_getW(lv_bg) / 2,G_getH(lv_bg) / 2),"ac_lhlj_ship_lmlv_" .. self.troopCfg.lv ..".png",{anchorCcp = ccp(0.5,0.5)})

    -- local lv_lb = G_addLb(lv_bg,ccp(G_getW(lv_bg) / 2 + 10,G_getH(lv_bg) / 2),"lv." .. self.troopCfg.lv,18,{anchorCcp = ccp(0.5,0.5)})

    local eq_nbg = G_addScale9Sp(node, ccp(190,G_getPy(eq_bg)), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(329.5,34.5), { anchorCcp = ccp(0,1)})

    local name = acLhljBoxVoApi:getShipName(self.troopID)
    -- local nameStr, color = acLhljBoxVoApi:getEquipNameAndColor(self.newEquip[1], self.newEquip[3])
    local eq_lb = G_addWrapLb(eq_nbg,ccp(22,G_getH(eq_nbg) / 2),name,G_getLS(18,16),G_getW(eq_nbg), {fColor = ccc3(36,152,192),anchorCcp=ccp(0,0.5), lbType="left"})
    

    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(329.5,203),nil)
    self.tv2:setPosition(ccp(188,136))
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-10)
    node:addChild(self.tv2,1)

    local arr = {338,356}
    
    local addFunc = function()
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and G_table_contains(arr,crazyTankGuideMgr.curStep))then
            crazyTankGuideMgr:hidingGuild()
        end
        self:addShipHandle()
    end
    local add_btn = G_addSp(node,ccp(mw / 2,36),"ac_lhlj_btn_blue.png",{clickWait = true,callFun = addFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    local add_title = G_addWrapLb(add_btn,getCenterPoint(add_btn),getlocal("ac_lhlj_ship_add_btn"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    
    for k,v in ipairs(arr) do
        if not crazyTankGuideMgr:checkGuide(v) then
            crazyTankGuideMgr:setGuideStepField(v,add_btn)
            crazyTankGuideMgr:showGuide(v)
            break
        end
    end
end

function acLhljBoxAddShipSD:eventHandler2(handler,fn,idx,cel)
    local mW = 329
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.attrTb2) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(mW,30)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local mh = 30
        local k = idx + 1
        local eak = acLhljBoxVoApi.eak
        local cellData = self.attrTb2
        if cellData then
            local line = G_addSp(cell,ccp(0,mh),"ac_lhlj_row_line.png",{anchorCcp = ccp(0,1)})
            local title = G_addWrapLb(cell,ccp(15,mh / 2),getlocal(string.format("crazytank_property_%s",cellData[k].key), {""}),G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
            local desc = G_addWrapLb(cell,ccp(mW - 40,mh / 2),acLhljBoxVoApi:formatAttributeValue(cellData[k].key, cellData[k].value),G_getLS(16,14),160, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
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

function acLhljBoxAddShipSD:showNodeAni(able)
    local y = able and 0 or -519
    local move = CCMoveTo:create(0.3,ccp(0,y))
    local seq = G_getActionSequence({move})
    self.bgLayer:runAction(seq)
end

function acLhljBoxAddShipSD:dispose()
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg1.png")
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg2.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acLhljBoxAddShipSD:addShipHandle(callback)
    local temp = G_clone(self.vo.lastlottery)
    acLhljBoxVoApi:sockRequest("equip.addShip", {}, function (data)
        local shipData = nil
        if SizeOfTable(temp) > 1 then
            shipData = {ship = temp,reward = data}
        end
        eventDispatcher:dispatchEvent("LhljBox.message",{type = "equip.addShip",shipData = shipData})
        if callback and type(callback) == "function" then
            callback()
        end

        if data.reward then
            self.parent:playTreasureBoxLotteryRewardsAnim(data.reward)
            self.parent:refreshTopView()
        end
        G_showTipsDialog(getlocal("ac_lhlj_ship_add_tips"))
        self:dispose()
    end)
end


